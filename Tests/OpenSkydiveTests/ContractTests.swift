import AppKit
import Testing

@testable import OpenSkydive

struct ContractTests {
    @Test func visionRequest() throws {
        let router = OpenRouter(key: "synthetic-key", model: "provider/custom-model:free")
        let request = try router.request(instruction: "Find it", image: Data([1, 2, 3]), context: "test")
        #expect(request.url?.absoluteString == "https://openrouter.ai/api/v1/chat/completions")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer synthetic-key")
        let data = try #require(request.httpBody)
        let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(body["model"] as? String == router.model)
        let messages = try #require(body["messages"] as? [[String: Any]])
        let content = try #require(messages.last?["content"] as? [[String: Any]])
        #expect((content.last?["image_url"] as? [String: String])?["url"] == "data:image/jpeg;base64,AQID")
        #expect(!String(decoding: data, as: UTF8.self).contains(router.key))
    }

    @Test func visionModelIDs() {
        let ids = OpenRouter.presets.map(\.id)
        #expect(!ids.isEmpty)
        #expect(Set(ids).count == ids.count)
        #expect(ids.allSatisfy(OpenRouter.validModel))
        #expect(OpenRouter.validModel("~openai/gpt-astra-latest"))
        #expect(!OpenRouter.validModel("~~openai/gpt-astra-latest"))
        for bad in ["", "/model", "https://example.com", "a/b\nc", "a/b\n"] { #expect(!OpenRouter.validModel(bad)) }
    }

    @Test func boundedOutput() throws {
        let response = try JSONSerialization.data(withJSONObject: [
            "choices": [
                [
                    "message": [
                        "content":
                            #"{"kind":"guide","mark":{"x":500,"y":250,"shape":"arrow"},"reply":"Here"}"#
                    ]
                ]
            ], "usage": ["cost": 0.015],
        ])
        let result = try OpenRouter.decode(response, status: 200)
        #expect(result.cost == 0.015)
        #expect(
            result.plan.mark?.point(in: CGRect(x: -500, y: 100, width: 200, height: 800)) == CGPoint(x: -400, y: 300))
        for status in [301, 401, 402, 429, 500] {
            #expect(throws: Problem.self) { try OpenRouter.decode(response, status: status) }
        }
        for invalid in [
            #"{"kind":"guide","mark":{"x":500,"y":1200},"reply":"Here"}"#,
            #"{"kind":"guide","reply":"Here"}"#,
            #"{"kind":"send","reply":"go"}"#,
            #"{"kind":"open","destination":"terminal","reply":"go"}"#,
            #"{"kind":"press","reply":"go","text":"hidden"}"#,
            #"{"kind":"insert","reply":"go","text":""}"#,
        ] { #expect(throws: Problem.self) { try Proposal.parse(invalid) } }
    }

    @Test func mailRequiresOneAddress() {
        for address in ["", "Maya", "one@example.com,two@example.com", "one@example.com\nBcc: two@example.com"] {
            #expect(!Draft(recipient: address, subject: "Hi", body: "Test").valid)
        }
        #expect(Draft(recipient: "maya+test@example.com", subject: "Hi", body: "Test").valid)
    }

    @MainActor @Test func protectedTargets() {
        #expect(Controls.isAppearanceGroup(["浅色", "深色", "自动"]))
        #expect(!Controls.isAppearanceGroup(["默认", "深色", "透明", "色调"]))
        #expect(SensitiveApps.contains(bundleID: "com.apple.Passwords"))
        #expect(!Action.allowsPress(bundle: "com.apple.mail", role: "AXButton", name: "Send"))
        #expect(Action.allowsPress(bundle: "com.apple.Numbers", role: "AXButton", name: "图例"))
        #expect(!Action.allowsPress(bundle: "com.apple.Notes", role: "AXButton", name: "Delete"))
        #expect(Intent("Show me where to click") == .guidance)
        #expect(Intent("帮我打开深色模式") == .perform)
        #expect(Destination.explicitOpen("Open Notes") == .notes)
        #expect(Destination.explicitOpen("Open Notes and Mail") == nil)
    }

    @MainActor @Test func overlayBounds() {
        let frame = CGRect(x: -1280, y: -155, width: 1280, height: 960)
        for anchor in -1...1 {
            let panel = Overlay.bounds(size: CGSize(width: 364, height: 78), visible: frame, anchor: anchor)
            #expect(frame.contains(panel) && panel.maxY == frame.maxY)
        }
    }

    @Test func isolatedKeychain() throws {
        let store = KeychainStore(service: "run.openskydive.tests." + UUID().uuidString)
        defer { try? store.remove() }
        #expect(try store.read() == nil)
        try store.set("first")
        try store.set("second")
        #expect(try store.read() == "second")
        try store.remove()
        #expect(try store.read() == nil)
    }
}
