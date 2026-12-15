import AppKit
import Testing

@testable import OpenSkydive

@MainActor
private final class Fixture: Desktop {
    var screenAccess = true
    var controlAccess = true
    var window = WindowTarget(
        pid: -1, bundle: "fixture", id: 7, frame: CGRect(x: 0, y: 0, width: 300, height: 200), title: "sample")
    var plans: [Proposal] = []
    var requests: [String] = []
    var contexts: [String] = []
    var applied: [String] = []
    var opened: [Destination] = []
    var observations = 0
    var stops = 0
    var verifies = true
    var delayed = false
    var gate: CheckedContinuation<Void, Never>?

    func front() -> WindowTarget? { window }
    func check(_ target: WindowTarget) throws {
        guard target == window, screenAccess else { throw Problem.changed }
    }
    func open(_ destination: Destination) async throws -> WindowTarget {
        opened.append(destination)
        return window
    }
    func observe(_ target: WindowTarget) async throws -> Data {
        try check(target)
        observations += 1
        return Data([UInt8(observations)])
    }
    func stop() { stops += 1 }
    func query(model: String, request: String, frame: Data, context: String, target: WindowTarget) async throws
        -> ModelResult
    {
        requests.append(request)
        contexts.append(context)
        guard !plans.isEmpty else { throw Problem.invalid }
        let plan = plans.removeFirst()
        if delayed {
            delayed = false
            await withCheckedContinuation { gate = $0 }
        }
        return ModelResult(plan: plan, cost: 0.01)
    }
    func resolve(_ plan: Proposal, target: WindowTarget) throws -> Step {
        Step(
            label: plan.reply,
            apply: {
                self.applied.append(plan.reply)
                return true
            }, verified: { self.verifies })
    }

    func session(_ replies: [Proposal], defaults: UserDefaults = .standard) -> Session {
        plans = replies
        let session = Session(desktop: self, defaults: defaults)
        session.configured = true
        session.pace = .fast
        return session
    }
}

@MainActor
struct AgentTests {
    private let action = Proposal(kind: .press, reply: "Bars", mark: Mark(x: 40, y: 60), text: nil, draft: nil)
    private let next = Proposal(kind: .press, reply: "Legend", mark: Mark(x: 50, y: 70), text: nil, draft: nil)
    private let done = Proposal(kind: .answer, reply: "Done", mark: nil, text: nil, draft: nil)

    private func until(_ predicate: () -> Bool) async throws {
        for _ in 0..<200 {
            if predicate() { return }
            try await Task.sleep(for: .milliseconds(20))
        }
        throw Problem("Timed out")
    }

    @Test func actsAndChecksEachStep() async throws {
        let desktop = Fixture()
        let session = desktop.session([action, next, done])
        session.submit("Change this chart")
        try await until { session.phase == .result }
        #expect(desktop.applied == ["Bars", "Legend"])
        #expect(desktop.observations == 3)
        #expect(desktop.contexts.last?.contains("Bars; Legend") == true)
        #expect(session.reportedCosts == 3)
    }

    @Test func correctionsKeepVerifiedWork() async throws {
        let desktop = Fixture()
        let session = desktop.session([action, next, done])
        session.submit("Use bars and move the legend below")
        try await until { desktop.requests.count == 2 }
        session.submit("Put the legend on the right")
        try await until { session.phase == .result }
        try await Task.sleep(for: .milliseconds(480))
        #expect(desktop.applied == ["Bars"])
        #expect(desktop.contexts.last?.contains("Bars") == true)
    }

    @Test func questionCannotExecuteModelAction() async throws {
        let desktop = Fixture()
        let session = desktop.session([action])
        session.submit("柱形图在哪儿改？")
        try await until { session.phase == .result }
        #expect(desktop.applied.isEmpty && session.action == nil)
        #expect(session.marker == action.mark)
    }

    @Test func staleProviderCannotResumeAfterStop() async throws {
        let desktop = Fixture()
        desktop.delayed = true
        let session = desktop.session([action])
        session.submit("Change the chart")
        try await until { desktop.gate != nil }
        session.stop()
        desktop.gate?.resume()
        try await Task.sleep(for: .milliseconds(550))
        #expect(desktop.applied.isEmpty)
        #expect(session.phase == .ready)
        #expect(session.marker == nil)
    }

    @Test func freshFrameAfterTakeover() async throws {
        let desktop = Fixture()
        let session = desktop.session([action, done])
        session.submit("Change the chart")
        try await until { desktop.requests.count == 1 }
        session.pause()
        #expect(session.phase == .paused)
        session.resume()
        try await until { session.phase == .result }
        #expect(desktop.observations == 2)
        #expect(desktop.applied.isEmpty)
    }

    @Test func missingReceiptStopsLoop() async throws {
        let desktop = Fixture()
        desktop.verifies = false
        let session = desktop.session([action, next])
        session.submit("Change the chart")
        try await until { session.phase == .result }
        #expect(desktop.applied == ["Bars"])
        #expect(desktop.requests.count == 1)
    }

    @Test func unresolvedVisualCheckCannotReplay() async throws {
        let desktop = Fixture()
        desktop.verifies = false
        var press = action
        press.control = "Legend"
        var repeated = press
        repeated.verified = true
        let session = desktop.session([press, repeated])
        session.submit("Change chart")
        try await until { session.phase == .result }
        #expect(desktop.requests.count == 2)
        #expect(desktop.applied == ["Bars"])
        #expect(desktop.contexts.last?.contains("Last attempted control: Legend") == true)
    }

    @Test func stalePartialCannotNavigate() async throws {
        let desktop = Fixture()
        let session = desktop.session([])
        session.voice.onSpeech("Open Calculator", false)
        session.stop()
        session.voice.onSpeech("Open Calculator", true)
        try await Task.sleep(for: .milliseconds(710))
        #expect(desktop.opened.isEmpty && desktop.requests.isEmpty)
    }

    @Test func permissionsAndTargetRechecked() async throws {
        let desktop = Fixture()
        let session = desktop.session([action, next])
        desktop.screenAccess = false
        session.submit("Change the chart")
        #expect(session.phase == .access && desktop.observations == 0)
        desktop.screenAccess = true
        session.submit("Change the chart")
        try await until { desktop.requests.count == 1 }
        desktop.controlAccess = false
        try await until { session.phase == .result }
        desktop.controlAccess = true
        session.submit("Change the chart")
        try await until { desktop.requests.count == 2 }
        desktop.window = WindowTarget(pid: -1, bundle: "fixture", id: 8, frame: desktop.window.frame, title: "sample")
        try await until { session.phase == .result }
        #expect(desktop.applied.isEmpty)
    }

    @Test func onlyRequestedAppsOpen() async throws {
        let desktop = Fixture()
        let open = Proposal(destination: .mail, kind: .open, reply: "Mail", mark: nil, text: nil, draft: nil)
        let session = desktop.session([open])
        session.submit("Open Calculator")
        try await until { session.phase == .result }
        #expect(desktop.opened == [.calculator])
    }

    @Test func checkpointBeforeNextFrame() async throws {
        let desktop = Fixture()
        let session = desktop.session([action, done])
        session.checkpoint = 1
        session.submit("Change chart")
        try await until { session.phase == .checkpoint }
        #expect(desktop.observations == 1)
        session.resume()
        try await until { session.phase == .result }
        #expect(desktop.observations == 2)
        #expect(desktop.applied == ["Bars"])
    }

    @Test func singleUseTextReview() async throws {
        let desktop = Fixture()
        let insert = Proposal(kind: .insert, reply: "Text", mark: nil, text: "sample", draft: nil)
        let session = desktop.session([insert, done])
        session.submit("Insert sample")
        try await until { session.phase == .review }
        #expect(desktop.applied.isEmpty)
        session.approve()
        session.approve()
        try await until { session.phase == .result }
        #expect(desktop.applied == ["Text"])
    }

    @Test func draftRevisionUsesManualEdits() async throws {
        let desktop = Fixture()
        let mail = Draft(recipient: "", subject: "Sample", body: "Meet at dawn")
        let plan = Proposal(kind: .draft, reply: "Review", mark: nil, text: nil, draft: mail)
        let session = desktop.session([plan, plan])
        session.submit("Draft an email")
        try await until { session.phase == .review }
        session.draft?.body = "Turn left at the lighthouse"
        session.submit("Shorten it")
        try await until { session.phase == .review }
        #expect(desktop.contexts.last?.contains("lighthouse") == true)
        session.stop()
        session.approve()
        #expect(session.draft == nil && desktop.applied.isEmpty)
    }

    @Test func guideOnlyBlocksEarlyNavigationAndModelActions() async throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let desktop = Fixture()
        desktop.controlAccess = false
        let open = Proposal(destination: .calculator, kind: .open, reply: "Open", mark: nil, text: nil, draft: nil)
        let insert = Proposal(kind: .insert, reply: "Insert", mark: nil, text: "sample", draft: nil)
        let mail = Draft(recipient: "", subject: "Sample", body: "Review")
        let draft = Proposal(kind: .draft, reply: "Draft", mark: nil, text: nil, draft: mail)
        let session = desktop.session([open, insert, draft, action], defaults: defaults)
        session.setGuideOnly(true)
        #expect(Session(defaults: defaults).guideOnly)
        session.voice.onSpeech("Open Calculator", false)
        try await Task.sleep(for: .milliseconds(730))
        session.voice.onSpeech("Open Calculator", true)
        try await until { session.phase == .result }
        for request in ["Insert sample", "Draft an email", "Change this chart"] {
            session.submit(request)
            try await until { session.phase == .result }
            #expect(session.proposal == nil && session.action == nil && session.draft == nil)
        }
        #expect(desktop.requests.count == 4)
        #expect(desktop.contexts.allSatisfy { $0.contains("Guidance only") })
        #expect(session.marker == action.mark)
        #expect(desktop.applied.isEmpty && desktop.opened.isEmpty)
    }

    @Test func exclusionsBlockSourceAndDestinationBeforeCapture() async throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let desktop = Fixture()
        let session = desktop.session([done], defaults: defaults)
        session.exclude("FiXtUrE", enabled: true)
        #expect(Session(defaults: defaults).excludedApps == ["fixture"])
        session.submit("Where is this?")
        #expect(session.phase == .result && desktop.observations == 0)
        session.exclude("fixture", enabled: false)
        session.exclude("com.apple.Calculator", enabled: true)
        session.voice.onSpeech("Open Calculator", false)
        try await Task.sleep(for: .milliseconds(730))
        session.voice.onSpeech("Open Calculator", true)
        try await until { session.phase == .result }
        #expect(desktop.opened.isEmpty && desktop.requests.isEmpty && desktop.observations == 0)
        session.submit("Where is this?")
        try await until { session.phase == .result }
        #expect(desktop.requests.count == 1)
    }

    @Test(arguments: [true, false])
    func changingPrivacyCancelsPendingPlan(guideOnly: Bool) async throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let desktop = Fixture()
        desktop.delayed = true
        let session = desktop.session([action], defaults: defaults)
        session.submit("Change this chart")
        try await until { desktop.gate != nil }
        if guideOnly { session.setGuideOnly(true) } else { session.exclude("fixture", enabled: true) }
        desktop.gate?.resume()
        try await Task.sleep(for: .milliseconds(520))
        #expect(session.phase == .ready && session.marker == nil)
        #expect(desktop.applied.isEmpty && session.request.isEmpty)
    }
}
