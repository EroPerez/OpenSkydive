// Floating panel setup and screen anchoring adapted from UllrAI/SayKuku (Apache-2.0).
import SwiftUI

private final class InputPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

@MainActor
final class Overlay {
    private let panel = InputPanel(
        contentRect: NSRect(x: 0, y: 0, width: 380, height: 100),
        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    private let marker = NSPanel(
        contentRect: NSRect(x: 0, y: 0, width: 58, height: 58),
        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    private let closeMark = NSPanel(
        contentRect: NSRect(x: 0, y: 0, width: 23, height: 23),
        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    private var screen: NSScreen?
    private var anchor = UserDefaults.standard.integer(forKey: "anchor")
    private var size = CGSize(width: 380, height: 100)
    var visible: Bool { panel.isVisible }
    var frame: CGRect { panel.frame }

    init(session: Session) {
        for window in [panel, marker, closeMark] {
            window.level = .floating
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = false
            window.hidesOnDeactivate = false
            window.isReleasedWhenClosed = false
            window.becomesKeyOnlyIfNeeded = true
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            window.isRestorable = false
        }
        panel.title = "OpenSkydive"
        marker.ignoresMouseEvents = true
        closeMark.contentView = NSHostingView(
            rootView:
                Button { [weak session] in
                    session?.draw(nil)
                } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 19)).symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .black.opacity(0.8))
                }.buttonStyle(.plain).accessibilityLabel(t("Clear drawing", "清除标注")))
        let view = NSHostingView(
            rootView: Control(
                session: session, drag: { [weak self] in self?.snap() },
                resize: { [weak self] in self?.resize($0) }))
        view.sizingOptions = []
        panel.contentView = view
        session.focus = { [weak self, weak session] in
            self?.panel.makeKey()
            session?.focusID += 1
        }
        session.releaseFocus = { [weak self] in
            self?.panel.makeFirstResponder(nil)
            self?.panel.resignKey()
        }
        session.draw = { [weak self, weak session] point in
            guard let self else { return }
            self.marker.orderOut(nil)
            self.closeMark.orderOut(nil)
            guard let point, let primary = NSScreen.screens.first, self.visible, let session else { return }
            let center = CGPoint(x: point.x, y: primary.frame.maxY - point.y)
            guard let screen = NSScreen.screens.first(where: { $0.frame.contains(center) }) else { return }
            let below = center.y < screen.visibleFrame.minY + 130
            let content = Annotation(mark: session.marker, tint: session.tint, above: below)
            self.marker.contentView = NSHostingView(rootView: content)
            self.marker.setFrame(CGRect(x: center.x - 128, y: center.y - 112, width: 256, height: 224), display: true)
            self.marker.orderFrontRegardless()
            self.closeMark.setFrameOrigin(
                CGPoint(
                    x: max(screen.frame.minX, center.x - 44),
                    y: min(screen.visibleFrame.maxY - 23, center.y + 20)))
            self.closeMark.orderFrontRegardless()
        }
        session.refresh = { [weak self, weak session] in
            guard let self, let session, visible, !session.message.isEmpty else { return }
            NSAccessibility.post(
                element: panel, notification: .announcementRequested,
                userInfo: [.announcement: session.message, .priority: NSAccessibilityPriorityLevel.medium.rawValue])
        }
    }

    func show() {
        screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
        place()
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
        marker.orderOut(nil)
        closeMark.orderOut(nil)
    }

    private func snap() {
        guard let current = NSScreen.screens.first(where: { $0.frame.contains(NSEvent.mouseLocation) }) else { return }
        screen = current
        let fraction = (NSEvent.mouseLocation.x - current.frame.minX) / current.frame.width
        anchor = fraction < 0.33 ? -1 : fraction > 0.67 ? 1 : 0
        UserDefaults.standard.set(anchor, forKey: "anchor")
        place()
    }

    private func resize(_ next: CGSize) {
        guard next != size else { return }
        size = next
        place()
    }

    private func place() {
        guard let frame = (screen ?? NSScreen.main)?.visibleFrame else { return }
        panel.setFrame(Self.bounds(size: size, visible: frame, anchor: anchor), display: true)
    }

    static func bounds(size: CGSize, visible: CGRect, anchor: Int) -> CGRect {
        let x = anchor == -1 ? visible.minX : anchor == 1 ? visible.maxX - size.width : visible.midX - size.width / 2
        return CGRect(x: x.rounded(), y: visible.maxY - size.height, width: size.width, height: size.height)
    }
}

private struct Annotation: View {
    let mark: Mark?
    let tint: String
    let above: Bool
    var body: some View {
        let color: Color = tint == "pink" ? .pink : tint == "blue" ? .blue : .orange
        ZStack {
            switch mark?.shape {
            case .arrow:
                Image(systemName: "arrow.up.left").font(.system(size: 35, weight: .heavy)).offset(x: 15, y: 15)
            case .box:
                RoundedRectangle(cornerRadius: 9).stroke(lineWidth: 4).frame(width: 90, height: 40)
            default:
                Circle().stroke(lineWidth: 4).frame(width: 48, height: 48)
            }
            if let note = mark?.note, !note.isEmpty {
                Text(note).foregroundStyle(.white).font(.system(size: 14, weight: .medium)).lineLimit(3)
                    .padding(9).background(.black.opacity(0.86), in: RoundedRectangle(cornerRadius: 11))
                    .frame(maxWidth: 220).offset(y: above ? -70 : 70)
            }
        }.foregroundStyle(color).shadow(color: .black.opacity(0.4), radius: 2)
            .frame(width: 256, height: 224)
    }
}

private struct Control: View {
    @Bindable var session: Session
    let drag: () -> Void
    let resize: (CGSize) -> Void
    @FocusState private var typing: Bool
    @State private var hovering = false
    @Environment(\.accessibilityReduceTransparency) private var solid
    @Environment(\.colorSchemeContrast) private var contrast

    private var status: String {
        if session.phase == .paused { return t("Paused", "已暂停") }
        if session.phase == .working { return t("Working", "处理中") }
        if session.voice.connecting { return t("Connecting…", "连接中…") }
        if session.voice.finishing { return t("Transcribing…", "正在转写…") }
        if session.voice.held { return t("Release to submit", "松开提交") }
        if session.voice.listening { return t("Listening", "聆听中") }
        if session.phase == .review { return t("Review", "请核对") }
        if session.sample { return t("Practice", "离线练习") }
        return session.guideOnly ? t("Guide only", "只引导") : t("Ask", "提问")
    }

    private func button(_ symbol: String, _ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 16, weight: .medium)).frame(width: 26, height: 30)
                .contentShape(Rectangle())
        }.buttonStyle(.plain).help(title).accessibilityLabel(title)
    }

    @ViewBuilder private func surface(_ radius: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if solid || contrast == .increased {
            content().background(Color(nsColor: .windowBackgroundColor), in: shape)
                .overlay(shape.strokeBorder(.secondary, lineWidth: 1))
        } else if #available(macOS 26, *) {
            content().glassEffect(.regular, in: shape)
        } else {
            content().background(.regularMaterial, in: shape).overlay(
                shape.strokeBorder(.white.opacity(0.3), lineWidth: 1))
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            surface(25) {
                HStack(spacing: 3) {
                    Button {
                        session.focus()
                    } label: {
                        Wing().frame(width: 38, height: 38)
                    }
                    .buttonStyle(.plain).accessibilityLabel(t("Type a request", "输入指令"))
                    .simultaneousGesture(DragGesture(minimumDistance: 7).onEnded { _ in drag() })
                    if session.compact {
                        Text(status).font(.system(size: 13, weight: .medium)).padding(.horizontal, 5)
                            .onTapGesture { session.focus() }
                    } else {
                        TextField(
                            session.sample ? t("Try “bars below”", "试试“改成柱形图”") : t("Ask about this window", "询问当前窗口"),
                            text: $session.entry
                        )
                        .textFieldStyle(.plain).font(.system(size: 15)).padding(.leading, 6)
                        .focused($typing).onSubmit(session.sendEntry)
                        .frame(width: 162)
                        if !session.entry.isEmpty {
                            button("arrow.up.circle.fill", t("Submit", "提交"), session.sendEntry).foregroundStyle(.blue)
                        } else {
                            button("chevron.up", t("Collapse", "收起")) {
                                session.compact = true
                                session.releaseFocus()
                            }
                        }
                    }
                    button(
                        session.voice.active ? "waveform" : "mic",
                        session.voice.active ? t("Disconnect voice", "断开语音") : t("Connect voice", "连接语音"),
                        session.toggleVoice
                    )
                    .foregroundStyle(session.voice.active ? Color.blue : Color.primary)
                    if session.phase != .ready || session.voice.active {
                        button("stop.circle.fill", t("Stop task", "停止任务"), session.stop)
                    }
                    Menu {
                        if !session.sample {
                            Text(session.usage)
                            GuideToggle(session: session)
                        }
                        Button(t("Settings…", "设置…"), action: session.showSettings)
                        Button(t("Clear session", "清除会话")) {
                            session.stop()
                            session.entry = ""
                        }
                        Button(t("Hide control", "隐藏悬浮窗"), action: session.hide)
                        Button(t("Quit", "退出")) { NSApp.terminate(nil) }
                    } label: {
                        Image(systemName: "ellipsis").frame(width: 23, height: 30)
                    }
                    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().accessibilityLabel(t("More", "更多"))
                }.padding(.leading, 5).padding(.trailing, 12).frame(height: 48)
                    .overlay(alignment: .topLeading) {
                        if hovering {
                            Button(action: session.hide) {
                                Image(systemName: "xmark.circle.fill").font(.system(size: 16))
                                    .symbolRenderingMode(.palette).foregroundStyle(.white, .black.opacity(0.75))
                            }.buttonStyle(.plain).help(t("Hide control", "隐藏悬浮窗"))
                        }
                    }
                    .onHover { hovering = $0 }
            }
            if session.phase != .ready || !session.message.isEmpty || session.voice.active
                || (session.guideOnly && !session.sample && !session.compact)
                || !session.voiceNotice.isEmpty
            {
                surface(19) {
                    VStack(alignment: .leading, spacing: 9) {
                        if session.guideOnly && !session.sample {
                            Label(t("Guide only · You make the changes", "只引导 · 由你来操作"), systemImage: "eye")
                                .font(.callout.weight(.medium)).foregroundStyle(.blue)
                        }
                        if session.phase == .working || session.voice.active {
                            HStack {
                                if session.phase == .working { ProgressView().controlSize(.small) }
                                Text(status).fontWeight(.medium)
                                if !session.currentApp.isEmpty {
                                    Text(session.currentApp).foregroundStyle(.secondary).lineLimit(1)
                                }
                                if session.voice.listening && status != t("Listening", "聆听中") {
                                    Label(t("Listening", "聆听中"), systemImage: "waveform").foregroundStyle(.blue)
                                }
                                Spacer()
                            }
                        }
                        if !session.voice.partial.isEmpty {
                            Text(session.voice.partial).foregroundStyle(.secondary).lineLimit(3)
                        }
                        if !session.voiceNotice.isEmpty { Text(session.voiceNotice) }
                        if !session.message.isEmpty {
                            HStack(alignment: .top, spacing: 5) {
                                ViewThatFits(in: .vertical) {
                                    Text(session.message).fixedSize(horizontal: false, vertical: true)
                                    ScrollView { Text(session.message) }.frame(height: 112)
                                }.frame(maxHeight: 112, alignment: .topLeading).textSelection(.enabled)
                                Spacer(minLength: 0)
                                button("xmark", t("Clear", "清除")) { session.stop() }
                            }
                        }
                        actions
                    }.frame(width: 315, alignment: .leading).padding(14)
                }
            }
        }
        .shadow(color: .black.opacity(0.13), radius: 6, y: 2)
        .padding(10).fixedSize()
        .onGeometryChange(for: CGSize.self) {
            $0.size
        } action: {
            resize($0)
        }
        .onChange(of: session.entry) { old, new in
            if old.isEmpty && !new.isEmpty && session.phase == .working { session.pause() }
        }
        .onChange(of: session.focusID) {
            session.compact = false
            DispatchQueue.main.async { typing = true }
        }
    }

    @ViewBuilder private var actions: some View {
        switch session.phase {
        case .paused, .checkpoint:
            Button(t("Resume", "继续"), action: session.resume).buttonStyle(.borderedProminent)
        case .access:
            let access: Access = session.target == nil ? .screen : .control
            Button(access.title) { access.open() }
        case .review:
            if let draft = Binding($session.draft) {
                TextField(t("Recipient email", "收件人邮箱"), text: draft.recipient)
                TextField(t("Subject", "主题"), text: draft.subject)
                TextEditor(text: draft.body).font(.body).frame(height: 114)
                Text(t("No attachments. Send manually from your mail app.", "无附件。请在邮件应用中手动发送。"))
                    .font(.caption).foregroundStyle(.secondary)
                Button(t("Open draft in Mail", "打开邮件草稿"), action: session.approve)
                    .buttonStyle(.borderedProminent).disabled(!draft.wrappedValue.valid)
            } else if let action = session.action {
                if let text = session.proposal?.text {
                    ScrollView { Text(text).textSelection(.enabled) }.frame(height: 96)
                }
                Button(action.label, action: session.approve).buttonStyle(.borderedProminent)
            }
        default: EmptyView()
        }
    }
}
