import AVFoundation
import AppKit
import Speech
import SwiftUI
import UniformTypeIdentifiers

enum Access: String, CaseIterable {
    case screen = "ScreenCapture"
    case control = "Accessibility"
    case mic = "Microphone"
    case speech = "SpeechRecognition"

    var title: String {
        switch self {
        case .screen: t("Screen Recording", "屏幕录制")
        case .control: t("Accessibility", "辅助功能")
        case .mic: t("Microphone", "麦克风")
        case .speech: t("Speech Recognition", "语音识别")
        }
    }

    @MainActor func open() {
        if self == .screen, !CGPreflightScreenCaptureAccess() { _ = CGRequestScreenCaptureAccess() }
        NSWorkspace.shared.open(
            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_\(rawValue)")!)
    }

    var granted: Bool {
        switch self {
        case .screen: CGPreflightScreenCaptureAccess()
        case .control: AXIsProcessTrusted()
        case .mic: AVAudioApplication.shared.recordPermission == .granted
        case .speech: SFSpeechRecognizer.authorizationStatus() == .authorized
        }
    }

    var needsRequest: Bool {
        switch self {
        case .mic: AVAudioApplication.shared.recordPermission == .undetermined
        case .speech: SFSpeechRecognizer.authorizationStatus() == .notDetermined
        default: false
        }
    }

    @MainActor func request() async {
        switch self {
        case .mic: _ = await AVAudioApplication.requestRecordPermission()
        case .speech:
            await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { @Sendable _ in continuation.resume() }
            }
        default: open()
        }
    }
}

struct GuideToggle: View {
    let session: Session

    var body: some View {
        Toggle(t("Guide only", "只引导，不操作"), isOn: Binding(get: { session.guideOnly }, set: session.setGuideOnly))
    }
}

struct Wing: View {
    @Environment(\.colorScheme) var scheme
    var body: some View {
        Image(
            nsImage: Bundle.main.image(forResource: scheme == .dark ? "icon-dark" : "icon")
                ?? NSApp.applicationIconImage
        )
        .resizable().interpolation(.high).clipShape(Circle())
        .overlay(Circle().strokeBorder(.white.opacity(0.45), lineWidth: 1))
    }
}

struct Settings: View {
    @Bindable var session: Session
    let save: () -> Void
    @State private var key = ""
    @State private var model = ""
    @State private var custom = ""
    @State private var feedback = ""
    @State private var testing: Task<Void, Never>?
    @State private var granted = Set(Access.allCases.filter(\.granted))
    private var selected: String { model.isEmpty ? custom.trimmingCharacters(in: .whitespacesAndNewlines) : model }
    private var trimmed: String { key.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Wing().frame(width: 56, height: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text("OpenSkydive").font(.title.bold())
                    Text(t("Ask where to click, then decide what to change.", "先问在哪儿改，再决定怎么改。")).foregroundStyle(
                        .secondary)
                }
                Spacer()
                Button(t("Try offline", "离线体验"), action: session.openSample)
            }.padding(.horizontal, 24).padding(.vertical, 14)
            Form {
                Section {
                    GuideToggle(session: session)
                } footer: {
                    Text(
                        t(
                            "Point out the next step without opening apps, clicking or typing. Uses OpenRouter.",
                            "只标出下一步，不打开应用、不点击、不输入。仍会调用 OpenRouter。"))
                }
                Section {
                    SecureField(
                        t("API key", "API 密钥"), text: $key,
                        prompt: Text(session.configured ? t("Saved in Keychain", "已存入钥匙串") : "sk-or-…")
                    )
                    .textFieldStyle(.roundedBorder)
                    Picker(t("Vision model", "视觉模型"), selection: $model) {
                        ForEach(OpenRouter.presets) { Text($0.name).tag($0.id) }
                        Text(t("Custom…", "自定义…")).tag("")
                    }
                    .help(selected)
                    if model.isEmpty {
                        TextField(t("Model ID", "模型 ID"), text: $custom, prompt: Text("provider/model"))
                            .textFieldStyle(.roundedBorder)
                    }
                    HStack {
                        Link(t("Get a key", "获取密钥"), destination: URL(string: "https://openrouter.ai/keys")!)
                        Link(t("Models & prices", "模型和价格"), destination: URL(string: "https://openrouter.ai/models")!)
                        Spacer()
                        if session.configured {
                            Button(t("Forget key", "移除密钥"), role: .destructive) {
                                do {
                                    cancelTest()
                                    try session.keychain.remove()
                                    session.configured = false
                                    UserDefaults.standard.removeObject(forKey: "model")
                                    key = ""
                                } catch { feedback = error.localizedDescription }
                            }
                        }
                        Button(t("Test model", "测试模型"), action: test).disabled(testing != nil || !canUse)
                    }
                    if session.reportedCosts > 0 {
                        LabeledContent(
                            t("Reported cost this launch (USD)", "本次启动已报告费用（美元）"),
                            value: String(format: "$%.5f", session.cost))
                    }
                    Stepper(
                        t("Check in every \(session.checkpoint) requests", "每 \(session.checkpoint) 次请求确认一次"),
                        value: $session.checkpoint, in: 1...100)
                } header: {
                    Text("OpenRouter")
                } footer: {
                    Text(
                        t(
                            "While working, each step sends the front window image (including covered areas), app ID, request, preferences and recent context to OpenRouter and its providers. Close sensitive content first. Tests send a sample image. Both may incur charges.",
                            "执行期间，每一步都会将前台窗口图片（含被遮挡部分）、应用 ID、指令、自定义偏好和近期上下文发给 OpenRouter 及其服务商。请先关闭敏感内容。测试只发送示例图，两种请求都可能计费。"
                        ))
                }
                Section {
                    TextField(
                        t("Custom instructions", "自定义指令"), text: $session.instructions,
                        prompt: Text(t("Keep answers short", "回答尽量简短")), axis: .vertical
                    )
                    .lineLimit(1...3)
                    .onChange(of: session.instructions) {
                        session.instructions = String(session.instructions.prefix(1000))
                    }
                    Toggle(t("Keep keyboard focus after submitting", "提交后保留输入焦点"), isOn: $session.keepFocus)
                    Picker(t("Drawing color", "标注颜色"), selection: $session.tint) {
                        Text(t("Orange", "橙色")).tag("orange")
                        Text(t("Blue", "蓝色")).tag("blue")
                        Text(t("Pink", "粉色")).tag("pink")
                    }
                    Picker(
                        t("Show or hide", "显示或隐藏"), selection: Binding(get: { session.shortcut }, set: session.register)
                    ) {
                        ForEach(Shortcut.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    if session.conflict {
                        Text(t("Shortcut in use. Choose another or use the menu bar.", "快捷键已被占用，请换一个或使用菜单栏。"))
                            .foregroundStyle(.orange)
                    }
                    Toggle(t("Hold shortcut to talk, release to submit", "按住快捷键说话，松开提交"), isOn: $session.holdToTalk)
                        .disabled(session.conflict)
                    Picker(t("On-device speech", "本机语音识别"), selection: $session.locale) {
                        Text("English (US)").tag("en-US")
                        Text("普通话").tag("zh-CN")
                    }
                    Picker(t("Action speed", "操作速度"), selection: $session.pace) {
                        ForEach(Pace.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                } header: {
                    Text(t("Controls", "操作"))
                }
                Section {
                    ForEach(Access.allCases, id: \.self) { access in
                        LabeledContent(access.title) {
                            if granted.contains(access) {
                                Label(t("Allowed", "已允许"), systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                            } else if access.needsRequest {
                                Button(t("Request access", "请求授权")) {
                                    Task {
                                        await access.request()
                                        granted = Set(Access.allCases.filter(\.granted))
                                    }
                                }
                            } else {
                                Button(t("Not enabled · Open Settings", "未启用 · 前往系统设置")) { access.open() }
                                    .buttonStyle(.link)
                            }
                        }
                    }
                } header: {
                    Text(t("Permissions", "权限"))
                } footer: {
                    Text(
                        t(
                            "Use Screen Recording for guidance and Accessibility for actions. ⌘D in the input switches voice on or off. When listening, speech is submitted after a pause. No audio is uploaded.",
                            "屏幕引导需要录屏权限，操作需要辅助功能权限。输入时按 ⌘D 开关语音。聆听时停顿后会自动提交文字，音频不上传。"))
                }
                Section {
                    ForEach(session.excludedApps.sorted(), id: \.self) { id in
                        HStack {
                            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().frame(
                                    width: 22, height: 22)
                                Text(FileManager.default.displayName(atPath: url.path)).help(id)
                            } else {
                                Text(id)
                            }
                            Spacer()
                            Button(t("Remove", "移除")) { session.exclude(id, enabled: false) }
                        }
                    }
                    Button(t("Choose an app…", "选择应用…"), action: chooseExcludedApp)
                } header: {
                    Text(t("Excluded apps", "排除的应用"))
                } footer: {
                    Text(
                        t(
                            "These apps are never captured. Changes take effect immediately. Built-in protections stay on.",
                            "不截取这些应用的窗口。更改立即生效，内置的敏感应用保护始终开启。"))
                }
            }.formStyle(.grouped)
            Divider()
            HStack {
                if testing != nil { ProgressView().controlSize(.small) }
                Text(feedback).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                Spacer()
                Button(t("Save & show control", "保存并显示悬浮窗"), action: commit)
                    .keyboardShortcut(.defaultAction).disabled(!canUse || testing != nil)
            }.padding(.horizontal, 20).frame(height: 62)
        }
        .frame(width: 570, height: 680)
        .onAppear {
            model = OpenRouter.presets.contains(where: { $0.id == session.model }) ? session.model : ""
            custom = model.isEmpty ? session.model : ""
        }
        .onChange(of: selected) { cancelTest() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            granted = Set(Access.allCases.filter(\.granted))
        }
        .onChange(of: key) { cancelTest() }
        .onDisappear {
            cancelTest()
            key = ""
        }
    }

    private var canUse: Bool {
        OpenRouter.validModel(selected) && (!trimmed.isEmpty || session.configured)
            && !trimmed.contains(where: \.isWhitespace)
    }

    private func chooseExcludedApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            guard let id = Bundle(url: url)?.bundleIdentifier, !SensitiveApps.contains(bundleID: id) else { continue }
            session.exclude(id, enabled: true)
        }
    }

    private func cancelTest() {
        testing?.cancel()
        testing = nil
        feedback = ""
    }

    private func test() {
        feedback = t("Testing with the app icon…", "正在用应用图标测试…")
        testing = Task {
            defer { if !Task.isCancelled { testing = nil } }
            do {
                let secret = try trimmed.isEmpty ? session.keychain.read() ?? "" : trimmed
                guard let icon = Bundle.main.image(forResource: "icon")?.tiffRepresentation,
                    let data = NSBitmapImageRep(data: icon)?.representation(using: .jpeg, properties: [:])
                else { throw Problem.invalid }
                _ = try await OpenRouter(key: secret, model: selected).ask(
                    "Describe this icon in three words.", image: data, context: "")
                guard !Task.isCancelled else { return }
                feedback = t("Vision request succeeded.", "视觉请求成功。")
            } catch { if !Task.isCancelled { feedback = error.localizedDescription } }
        }
    }

    private func commit() {
        do {
            if !trimmed.isEmpty {
                try session.keychain.set(trimmed)
            } else if try session.keychain.read() == nil {
                session.configured = false
                feedback = t("Enter an API key.", "请输入 API 密钥。")
                return
            }
            session.model = selected
            session.configured = true
            let defaults = UserDefaults.standard
            defaults.set(session.keepFocus, forKey: "keepFocus")
            defaults.set(session.instructions, forKey: "instructions")
            defaults.set(session.tint, forKey: "tint")
            defaults.set(selected, forKey: "model")
            defaults.set(session.locale, forKey: "locale")
            defaults.set(session.pace.rawValue, forKey: "pace")
            defaults.set(session.checkpoint, forKey: "checkpoint")
            key = ""
            save()
        } catch { feedback = error.localizedDescription }
    }
}
