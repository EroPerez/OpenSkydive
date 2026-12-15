import AVFoundation
import AppKit
import Speech

enum Pace: Int, CaseIterable {
    case deliberate = 5000
    case balanced = 3000
    case fast = 1200
    var title: String {
        switch self {
        case .deliberate: t("Deliberate", "从容")
        case .balanced: t("Balanced", "均衡")
        case .fast: t("Fast", "快速")
        }
    }
}

@MainActor
@Observable
final class Session {
    enum Phase { case ready, working, paused, checkpoint, review, result, access }
    var phase = Phase.ready
    var entry = ""
    var compact = false
    var focusID = 0
    var message = ""
    var voiceNotice = ""
    var voice = Voice()
    var shortcut = Shortcut.controlSpace
    var conflict = false
    var model = OpenRouter.presets[0].id
    var locale = t("en-US", "zh-CN")
    var pace = Pace.balanced
    var checkpoint = 10
    var calls = 0
    var usage: String {
        let count = t("\(calls) of \(checkpoint) requests", "本轮 \(calls)/\(checkpoint) 次请求")
        guard reportedCosts > 0 else { return count }
        return count + " · " + t("Reported", "累计已报告") + String(format: " $%.5f", cost)
    }
    var configured = false
    var sample = false
    var bars = false
    enum Legend { case top, bottom, right }
    var legend = Legend.top
    var instructions = ""
    var keepFocus = false
    private(set) var guideOnly = false
    private(set) var excludedApps: Set<String> = []
    private let defaults: UserDefaults
    var tint = "orange"
    var cost = 0.0
    var reportedCosts = 0
    var marker: Mark?
    var currentApp = ""
    private let desktop: Desktop
    private var steps: [String] = []
    private var switched: Set<Destination> = []
    private var previousRequest = ""
    private var partialWork: Task<Void, Never>?
    var highlighting = false
    var draft: Draft?
    private(set) var proposal: Proposal?
    private(set) var action: Step?
    private(set) var request = ""
    private(set) var target: WindowTarget?
    private var context = ""
    private var worker: Task<Void, Never>?
    private var revision = 0
    private var expires = Date.distantPast
    private var lastEscape = -Double.infinity
    private var speechTarget: WindowTarget?
    private var hearing = false
    private var ignoreSpeech = false
    private var dispatched = false
    private var sharing: NSSharingService?
    var draw: (CGPoint?) -> Void = { _ in }
    var refresh: () -> Void = {}
    var showSettings: () -> Void = {}
    var hide: () -> Void = {}
    var focus: () -> Void = {}
    var releaseFocus: () -> Void = {}
    var openSample: () -> Void = {}
    var hotKey = HotKey()
    var holdToTalk = false {
        didSet {
            hotKey.holdEnabled = holdToTalk
            defaults.set(holdToTalk, forKey: "holdToTalk")
        }
    }
    var keychain = KeychainStore()

    init(desktop: Desktop = MacDesktop(), defaults: UserDefaults = .standard) {
        self.desktop = desktop
        self.defaults = defaults
        guideOnly = defaults.bool(forKey: "guideOnly")
        excludedApps = Set(defaults.stringArray(forKey: "excludedApps") ?? [])
        voice.onSpeech = { [weak self] text, final in self?.speech(text, final: final) }
        voice.onFailure = { [weak self] notice in
            self?.partialWork?.cancel()
            self?.hearing = false
            self?.ignoreSpeech = false
            self?.speechTarget = nil
            self?.voiceNotice = notice
            self?.refresh()
        }
    }

    func load() {
        holdToTalk = defaults.bool(forKey: "holdToTalk")
        shortcut = Shortcut(rawValue: defaults.string(forKey: "shortcut") ?? "") ?? .controlSpace
        if let saved = defaults.string(forKey: "model") {
            model = saved
            configured = true
        }
        locale = defaults.string(forKey: "locale") ?? locale
        pace = Pace(rawValue: defaults.integer(forKey: "pace")) ?? .balanced
        checkpoint = defaults.object(forKey: "checkpoint") as? Int ?? checkpoint
        keepFocus = defaults.bool(forKey: "keepFocus")
        instructions = defaults.string(forKey: "instructions") ?? ""
        tint = defaults.string(forKey: "tint") ?? "orange"
        register(shortcut)
    }

    func register(_ value: Shortcut) {
        shortcut = value
        conflict = !hotKey.register(value)
        defaults.set(value.rawValue, forKey: "shortcut")
    }

    func setGuideOnly(_ enabled: Bool) {
        guard enabled != guideOnly else { return }
        stop()
        guideOnly = enabled
        defaults.set(enabled, forKey: "guideOnly")
    }

    func exclude(_ bundle: String, enabled: Bool) {
        let id = bundle.lowercased()
        guard !id.isEmpty, excludedApps.contains(id) != enabled else { return }
        stop()
        if enabled { excludedApps.insert(id) } else { excludedApps.remove(id) }
        defaults.set(excludedApps.sorted(), forKey: "excludedApps")
    }

    private func excluded(_ window: WindowTarget?) -> Bool {
        guard let window else { return false }
        return excludedApps.contains(window.bundle.lowercased()) || SensitiveApps.contains(bundleID: window.bundle)
    }

    private func canOpen(_ destination: Destination) -> Bool {
        !guideOnly && !destination.bundles.contains { excludedApps.contains($0.lowercased()) }
    }

    private static let excludedNotice = t(
        "This app is excluded. Switch apps or check Settings.", "此应用已被排除，请切换应用或检查设置。")

    func toggleVoice() {
        voiceNotice = ""
        if voice.active {
            disconnect()
            focus()
        } else {
            voice.start(locale: locale)
        }
        refresh()
    }

    func beginHold() {
        guard !voice.active, phase != .checkpoint, sample || configured else { return }
        voiceNotice = ""
        voice.start(locale: locale, hold: true)
        beginSpeech()
        refresh()
    }

    func disconnect() {
        partialWork?.cancel()
        voice.stop()
        hearing = false
        ignoreSpeech = false
        speechTarget = nil
        voiceNotice = ""
    }

    private func beginSpeech() {
        hearing = true
        speechTarget = sample ? nil : desktop.front()
        guard !ignoreSpeech, phase != .paused, phase != .checkpoint else { return }
        if dispatched {
            steps.append(Self.uncertain)
            dispatched = false
        }
        rememberDraft()
        invalidate()
    }

    private func speech(_ text: String, final: Bool) {
        if !hearing { beginSpeech() }
        partialWork?.cancel()
        if !final, !sample, !ignoreSpeech, !voice.held, desktop.screenAccess, !excluded(speechTarget),
            let destination = Destination.explicitOpen(text), canOpen(destination), !switched.contains(destination)
        {
            partialWork = Task { [revision] in
                try? await Task.sleep(for: .milliseconds(650))
                guard !Task.isCancelled, revision == self.revision, speechTarget == desktop.front() else { return }
                do {
                    switched.insert(destination)
                    let window = try await desktop.open(destination)
                    guard revision == self.revision, hearing else { return }
                    speechTarget = window
                } catch { return }
            }
        }
        if final {
            hearing = false
            defer {
                ignoreSpeech = false
                speechTarget = nil
            }
            guard !ignoreSpeech else { return }
            if let destination = Destination.explicitOpen(text), switched.contains(destination),
                let front = desktop.front(), destination.bundles.contains(front.bundle)
            {
                speechTarget = front
            }
            guard sample || (speechTarget != nil && speechTarget == desktop.front()) else {
                return finish(Problem.changed.message)
            }
            submit(text, spoken: true)
        }
        refresh()
    }

    private func invalidate() {
        revision += 1
        partialWork?.cancel()
        desktop.stop()
        marker = nil
        worker?.cancel()
        worker = nil
        action = nil
        proposal = nil
        draft = nil
        draw(nil)
        highlighting = false
        phase = .ready
        message = ""
    }

    func stop() {
        if voice.held { disconnect() }
        ignoreSpeech = hearing
        invalidate()
        request = ""
        previousRequest = ""
        context = ""
        steps = []
        switched = []
        currentApp = ""
        target = nil
        lastEscape = -.infinity
        if dispatched { message = Self.uncertain }
        dispatched = false
        refresh()
    }

    func reset() {
        hotKey.cancel()
        disconnect()
        stop()
        entry = ""
        sample = false
        bars = false
        legend = .top
    }

    func escape(at time: Double) {
        if !entry.isEmpty {
            entry = ""
            lastEscape = -.infinity
        } else if time - lastEscape <= 1 {
            stop()
        } else {
            lastEscape = time
        }
    }

    func pause() {
        guard phase == .working || phase == .review else { return }
        if dispatched { return stop() }
        rememberDraft()
        invalidate()
        phase = .paused
        message = t("Paused. Resume to check the window again.", "已暂停。继续时将重新查看窗口。")
        refresh()
    }

    func resume() {
        guard phase == .paused || phase == .checkpoint else { return }
        if !sample && (target == nil || target != desktop.front()) {
            stop()
            return finish(Problem.changed.message)
        }
        if phase == .checkpoint { calls = 0 }
        if sample {
            submit(request)
        } else {
            invalidate()
            start()
        }
    }

    func monitorTarget() {
        if voice.listening
            && (AVAudioApplication.shared.recordPermission != .granted
                || SFSpeechRecognizer.authorizationStatus() != .authorized)
        {
            disconnect()
        }
        guard let target, !dispatched, !hearing else { return }
        if !desktop.screenAccess || target != desktop.front()
            || (phase == .review && (expires < Date() || (action != nil && !desktop.controlAccess)))
        {
            stop()
            finish(Problem.changed.message)
        }
    }

    func sendEntry() {
        guard !entry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let text = entry
        entry = ""
        if !keepFocus { releaseFocus() }
        submit(text)
    }

    private func rememberDraft() {
        if let draft, let data = try? JSONEncoder().encode(draft) {
            context = "Draft under revision: " + String(decoding: data, as: UTF8.self)
        }
    }

    func submit(_ raw: String, spoken: Bool = false) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let command = text.lowercased().trimmingCharacters(in: .punctuationCharacters)
        if ["clear", "clear pointer", "clear drawing", "stop", "cancel", "清除", "清除标注", "停止", "取消"].contains(command) {
            return stop()
        }
        if !spoken {
            if voice.held { disconnect() }
            ignoreSpeech = hearing
        }
        if let mark = marker, let target, phase == .result,
            ["color", "colour", "颜色", "标注", "标记"].contains(where: command.contains)
        {
            let palette = ["blue": "蓝", "pink": "粉", "orange": "橙"]
            if let match = palette.first(where: { command.contains($0.key) || command.contains($0.value) }) {
                tint = match.key
                draw(mark.point(in: target.frame))
                return
            }
        }
        if command == "resume" || command == "继续" {
            if phase == .paused { return resume() }
        }
        rememberDraft()
        let prior = request
        if dispatched {
            steps.append(Self.uncertain)
            dispatched = false
        }
        invalidate()
        request = text
        if sample {
            phase = .working
            return practice(command)
        }
        guard configured else { return showSettings() }
        guard desktop.screenAccess else {
            phase = .access
            message = t("Allow Screen Recording, then try again.", "请允许录屏权限后重试。")
            return refresh()
        }
        let current = desktop.front()
        if excluded(current) {
            stop()
            return finish(Self.excludedNotice)
        }
        previousRequest = current == target ? prior : ""
        if current != target {
            context = ""
        } else if !prior.isEmpty {
            context = String(
                (context + "\nPrevious user request: \(prior.prefix(2000)). Steps: \(steps.joined(separator: ", ")).")
                    .suffix(12000))
        }
        steps = []
        switched = []
        target = current
        start()
    }

    private func start() {
        phase = .working
        refresh()
        worker = Task { [revision] in
            defer { if revision == self.revision { desktop.stop() } }
            do {
                try Task.checkCancellation()
                if !guideOnly, let destination = Destination.explicitOpen(request), !switched.contains(destination),
                    destination == .appearance || !destination.bundles.contains(target?.bundle ?? "")
                {
                    try await navigate(destination)
                }
                try await run()
            } catch {
                guard revision == self.revision else { return }
                finish(error.localizedDescription)
            }
        }
    }

    private func navigate(_ destination: Destination) async throws {
        guard canOpen(destination) else { throw Problem(Self.excludedNotice) }
        let followUp = destination == .appearance && destination.named(in: previousRequest)
        guard Intent(request) == .perform, destination.named(in: request) || followUp,
            switched.insert(destination).inserted
        else { throw Problem.changed }
        desktop.stop()
        target = nil
        draw(nil)
        message = t("Opening the requested app…", "正在打开指定应用…")
        let next = try await desktop.open(destination)
        try Task.checkCancellation()
        target = next
        steps.append("Opened \(destination.rawValue)")
    }

    private func run() async throws {
        let intent: Intent = guideOnly ? .guidance : Intent(request)
        var awaitingVisualCheck: String?
        while let window = target {
            try Task.checkCancellation()
            guard !excluded(window) else { throw Problem(Self.excludedNotice) }
            if awaitingVisualCheck != nil && (calls >= checkpoint || steps.count >= 12) {
                throw Problem(Self.uncertain)
            }
            if calls >= checkpoint {
                phase = .checkpoint
                message = t(
                    "\(calls) requests made. Continue with another \(checkpoint)?",
                    "已请求 \(calls) 次。继续允许接下来的 \(checkpoint) 次？")
                disconnect()
                return refresh()
            }
            if steps.count >= 12 {
                return finish(t("Step limit reached. Check the app before continuing.", "已达到步骤上限，请检查结果后继续。"))
            }
            currentApp = NSRunningApplication(processIdentifier: window.pid)?.localizedName ?? window.bundle
            let image = try await desktop.observe(window)
            try Task.checkCancellation()
            try desktop.check(window)
            calls += 1
            let evidence = """
                App: \(window.bundle). Preferences: \(instructions.prefix(1000)).
                \(context.suffix(12000))
                \(awaitingVisualCheck.map { "Last attempted control: \($0). You MUST verify its expected effect is now visible. Include verified:true only with positive evidence. Otherwise return an answer with verified:false. Never retry." } ?? "")
                Steps taken for this request: \(steps.joined(separator: "; ")).
                \(intent == .guidance ? "Guidance only. Return guide or answer. Point to the next visible control and explain what the user can do manually. Never claim to have acted." : "")
                """
            let result = try await desktop.query(
                model: model, request: request, frame: image, context: evidence, target: window)
            try Task.checkCancellation()
            if let price = result.cost, price >= 0 {
                cost += price
                reportedCosts += 1
            }
            try desktop.check(window)
            let plan = result.plan
            if let last = awaitingVisualCheck {
                guard plan.verified == true, plan.kind != .press || plan.control != last else {
                    throw Problem(Self.uncertain)
                }
                steps.append(last)
                awaitingVisualCheck = nil
            }
            marker = plan.mark
            draw(plan.mark?.point(in: window.frame))
            message = plan.reply
            if intent == .guidance || plan.kind == .answer || plan.kind == .guide {
                if intent == .guidance && plan.kind != .answer && plan.kind != .guide {
                    return finish(t("No action taken. ", "未执行操作。") + plan.reply)
                }
                context = "Previous reply: " + plan.reply
                return finish(plan.reply)
            }
            if plan.kind == .open, let destination = plan.destination {
                try await navigate(destination)
                continue
            }
            proposal = plan
            expires = Date().addingTimeInterval(90)
            if plan.kind == .draft {
                draft = plan.draft
                if let recipient = draft?.recipient, !request.localizedCaseInsensitiveContains(recipient),
                    !previousRequest.localizedCaseInsensitiveContains(recipient), !context.contains(recipient)
                {
                    draft?.recipient = ""
                }
                phase = .review
                return refresh()
            }
            guard desktop.controlAccess else {
                phase = .access
                message += "\n" + t("Allow Accessibility to perform this action.", "请允许辅助功能后再执行操作。")
                return refresh()
            }
            let step = try desktop.resolve(plan, target: window)
            if intent != .perform || plan.kind == .insert {
                action = step
                phase = .review
                return refresh()
            }
            if try await !perform(step, in: window) {
                guard plan.kind == .press, let control = plan.control else { throw Problem(Self.uncertain) }
                let after = try await desktop.observe(window)
                try Task.checkCancellation()
                guard image != after else { throw Problem(Self.uncertain) }
                awaitingVisualCheck = control
            }
        }
        finish(t("Switch to the window you want help with.", "请先切换到需要帮助的应用窗口。"))
    }

    private static let uncertain = t("Action issued. Inspect the app before trying again.", "已尝试操作，请先检查应用中的结果。")

    private func perform(_ step: Step, in window: WindowTarget) async throws -> Bool {
        message = step.label
        refresh()
        try await Task.sleep(for: .milliseconds(pace.rawValue / 3))
        try Task.checkCancellation()
        try desktop.check(window)
        guard !guideOnly, desktop.controlAccess, !hearing else { throw Problem.changed }
        guard try step.apply() else { throw Problem(Self.uncertain) }
        dispatched = true
        draw(nil)
        for _ in 0..<5 {
            try await Task.sleep(for: .milliseconds(180))
            guard desktop.controlAccess, desktop.front() == window else { break }
            if step.verified() {
                dispatched = false
                steps.append(step.label)
                message = t("Checking the result…", "正在核对结果…")
                return true
            }
        }
        dispatched = false
        guard desktop.controlAccess, desktop.front() == window else { throw Problem(Self.uncertain) }
        return false
    }

    func approve() {
        guard !guideOnly, phase == .review, let target, !hearing else { return }
        let action = action
        let mail = draft
        invalidate()
        do {
            guard expires >= Date() else { throw Problem.changed }
            try desktop.check(target)
            if let mail {
                guard mail.valid, let service = NSSharingService(named: .composeEmail),
                    service.canPerform(withItems: [mail.body])
                else {
                    return finish(t("Check the address and default mail app.", "请检查邮箱地址和默认邮件应用。"))
                }
                service.recipients = [mail.recipient]
                service.subject = mail.subject
                sharing = service
                service.perform(withItems: [mail.body])
                stop()
                return finish(t("Review and send manually in your mail app.", "请在邮件应用中核对并手动发送。"))
            }
            guard let action else { throw Action.unavailable }
            phase = .working
            worker = Task { [revision] in
                defer { if revision == self.revision { desktop.stop() } }
                do {
                    guard try await perform(action, in: target) else { throw Problem(Self.uncertain) }
                    try await run()
                } catch {
                    guard revision == self.revision else { return }
                    finish(error.localizedDescription)
                }
            }
        } catch { finish(error.localizedDescription) }
    }

    private func finish(_ text: String) {
        phase = .result
        message = text
        refresh()
    }

    private func practice(_ command: String) {
        func mentions(_ words: [String]) -> Bool { words.contains(where: command.contains) }
        if mentions(["where", "show", "哪", "怎么", "如何", "指", "?", "？"]) || request.hasSuffix("?")
            || request.hasSuffix("？")
        {
            highlighting = true
            return finish(t("Use Chart Type above the plot.", "在图表上方的“图表类型”里切换。"))
        }
        let change = mentions(["bar", "柱"])
        let moveRight = mentions(["right", "右"])
        let below = mentions(["bottom", "below", "下"])
        guard change || moveRight || below else {
            return finish(t("Try “Use bars and move the legend below”.", "试试“改成柱形图，图例放下方”。"))
        }
        if change { bars = true }
        if change && below && !moveRight {
            message = t("Bars applied. Moving the legend below…", "已改为柱形图，即将移动图例…")
            refresh()
            worker = Task { [revision] in
                try? await Task.sleep(for: .milliseconds(pace.rawValue))
                guard revision == self.revision else { return }
                legend = .bottom
                finish(t("Legend moved below.", "图例已移到下方。"))
            }
        } else {
            if moveRight || below { legend = moveRight ? .right : .bottom }
            finish(t("Chart updated.", "图表已更新。"))
        }
    }
}
