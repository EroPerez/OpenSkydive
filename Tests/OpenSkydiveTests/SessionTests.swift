import Foundation
import Testing

@testable import OpenSkydive

@MainActor
struct SessionTests {
    @Test func correctionWins() async throws {
        let session = Session()
        session.sample = true
        session.pace = .fast
        session.submit("Where can I change to bars?")
        #expect(session.highlighting && !session.bars)
        session.submit("改成柱形图，图例放下方")
        #expect(session.bars && session.phase == .working)
        session.submit("右侧")
        try await Task.sleep(for: .milliseconds(1350))
        #expect(session.bars && session.legend == .right)
        #expect(session.phase == .result)
    }
}

@MainActor
struct InteractionTests {
    @Test func escapeConsumesDraftFirst() {
        let session = Session()
        session.sample = true
        session.submit("bars below")
        session.entry = "draft"
        session.escape(at: 3)
        #expect(session.entry.isEmpty)
        session.escape(at: 3.2)
        #expect(session.phase == .working)
        session.escape(at: 4)
        #expect(session.phase == .ready)
    }

    @Test func pausedWorkWaitsForResume() async throws {
        let session = Session()
        session.sample = true
        session.pace = .fast
        session.submit("bars below")
        session.pause()
        try await Task.sleep(for: .milliseconds(1400))
        #expect(session.bars && session.legend == .top)
        session.resume()
        try await Task.sleep(for: .milliseconds(1400))
        #expect(session.legend == .bottom)
    }

    @Test func partialSpeechInterruptsAndStopDiscardsLateFinal() async throws {
        let session = Session()
        session.sample = true
        session.pace = .fast
        session.submit("bars below")
        session.voice.onSpeech("right", false)
        session.stop()
        session.voice.onSpeech("right", true)
        try await Task.sleep(for: .milliseconds(1400))
        #expect(session.bars && session.legend == .top)
    }

    @Test func onlyUniqueAXNamesAdjustCoordinates() {
        let item = Controls.Item(name: "Legend", mark: Mark(x: 400, y: 700))
        let plan = Proposal(
            control: "Legend", kind: .guide, reply: "Here", mark: Mark(x: 120, y: 200), text: nil, draft: nil)
        #expect(Controls(items: [item]).grounded(plan).mark == item.mark)
        #expect(Controls(items: [item, item]).grounded(plan) == plan)
    }

    @Test func shortcutDistinguishesTapHoldAndCancellation() async throws {
        let key = HotKey()
        var events: [String] = []
        key.toggle = { events.append("toggle") }
        key.beginHold = { events.append("start") }
        key.endHold = { events.append("end") }
        key.press()
        #expect(events == ["toggle"])
        key.release()
        key.holdEnabled = true
        key.press()
        key.release()
        key.press()
        key.press()
        try await Task.sleep(for: .milliseconds(450))
        #expect(events == ["toggle", "toggle", "start"])
        key.release()
        key.release()
        key.press()
        key.cancel()
        key.release()
        try await Task.sleep(for: .milliseconds(450))
        #expect(events == ["toggle", "toggle", "start", "end"])
    }

    @Test func releaseBeforeMicrophoneConnectsDoesNotSubmit() {
        let session = Session()
        session.sample = true
        session.entry = "draft"
        session.beginHold()
        #expect(session.voice.connecting && session.voice.held)
        session.voice.release()
        #expect(!session.voice.active && !session.voice.held)
        #expect(session.request.isEmpty && session.entry == "draft")
        session.beginHold()
        session.stop()
        session.voice.release()
        #expect(!session.voice.active && session.phase == .ready && session.voiceNotice.isEmpty)
    }
}
