import AppKit

/// The coordinator can exercise the entire task loop against an isolated desktop in tests.
@MainActor
protocol Desktop: AnyObject {
    var screenAccess: Bool { get }
    var controlAccess: Bool { get }
    func front() -> WindowTarget?
    func check(_ target: WindowTarget) throws
    func open(_ destination: Destination) async throws -> WindowTarget
    func observe(_ target: WindowTarget) async throws -> Data
    func stop()
    func query(model: String, request: String, frame: Data, context: String, target: WindowTarget) async throws
        -> ModelResult
    func resolve(_ plan: Proposal, target: WindowTarget) throws -> Step
}

@MainActor
struct Step {
    let label: String
    let apply: () throws -> Bool
    let verified: () -> Bool
}

@MainActor
final class MacDesktop: Desktop {
    private var live: LiveWindow?
    var screenAccess: Bool { CGPreflightScreenCaptureAccess() }
    var controlAccess: Bool { AXIsProcessTrusted() }
    func front() -> WindowTarget? { WindowTarget.current() }
    func check(_ target: WindowTarget) throws { try target.check() }

    func open(_ destination: Destination) async throws -> WindowTarget {
        let workspace = NSWorkspace.shared
        if destination == .appearance {
            guard workspace.open(URL(string: "x-apple.systempreferences:com.apple.Appearance-Settings.extension")!)
            else {
                throw Problem.changed
            }
        } else {
            guard
                let url = destination.bundles.compactMap({ workspace.urlForApplication(withBundleIdentifier: $0) })
                    .first
            else { throw Problem(t("App unavailable.", "未找到应用。")) }
            _ = try await workspace.openApplication(at: url, configuration: .init())
        }
        for _ in 0..<25 {
            try await Task.sleep(for: .milliseconds(160))
            if let window = front(), destination.bundles.contains(window.bundle) {
                try await Task.sleep(for: .milliseconds(400))
                guard let current = front(), current.pid == window.pid else { throw Problem.changed }
                try check(current)
                return current
            }
        }
        throw Problem(t("Open a document in the requested app and try again.", "请在目标应用中打开文档后重试。"))
    }

    func observe(_ target: WindowTarget) async throws -> Data {
        try check(target)
        if live == nil {
            let stream = LiveWindow()
            live = stream
            try await stream.start(target)
        }
        try Task.checkCancellation()
        guard let live else { throw CancellationError() }
        return try await live.image()
    }

    func stop() {
        live?.stop()
        live = nil
    }

    func query(model: String, request: String, frame: Data, context: String, target: WindowTarget) async throws
        -> ModelResult
    {
        try check(target)
        let controls = await Controls.scan(pid: target.pid, bundle: target.bundle, frame: target.frame)
        try Task.checkCancellation()
        try check(target)
        guard let key = try KeychainStore().read() else {
            throw Problem(t("Add an API key in Settings.", "请在设置中添加密钥。"))
        }
        try Task.checkCancellation()
        try check(target)
        let result = try await OpenRouter(key: key, model: model).ask(
            request, image: frame,
            context: context + "\nSupported controls (x,y): " + controls.description)
        return ModelResult(plan: controls.grounded(result.plan), cost: result.cost)
    }

    func resolve(_ plan: Proposal, target: WindowTarget) throws -> Step {
        let action = try Action.resolve(plan, in: target)
        return Step(label: action.label, apply: { try action.perform(plan, in: target) }, verified: action.checkResult)
    }
}
