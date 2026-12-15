import AppKit

/// Only expose names of supported controls that intersect the captured window.
/// Expensive AX traversal runs off the UI thread and is bounded per observation.
struct Controls: Sendable {
    struct Item: Sendable, Equatable {
        let name: String
        let mark: Mark
    }

    let items: [Item]

    static func isAppearanceGroup(_ names: Set<String>) -> Bool {
        names.isSuperset(of: ["Light", "Dark", "Auto"]) || names.isSuperset(of: ["浅色", "深色", "自动"])
    }

    var description: String {
        items.map { "\($0.name) @ \(Int($0.mark.x)),\(Int($0.mark.y))" }.joined(separator: " | ")
    }

    func grounded(_ proposal: Proposal) -> Proposal {
        guard let label = proposal.control, proposal.kind == .press || proposal.kind == .guide else { return proposal }
        let matches = items.filter { $0.name.lowercased() == label.lowercased() }
        guard matches.count == 1, let match = matches.first else { return proposal }
        var plan = proposal
        plan.mark = Mark(shape: plan.mark?.shape, note: plan.mark?.note, x: match.mark.x, y: match.mark.y)
        return plan
    }

    static func scan(pid: pid_t, bundle: String, frame: CGRect) async -> Controls {
        guard AXIsProcessTrusted() else { return Controls(items: []) }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.12)
        guard let window: AXUIElement = app.read(kAXFocusedWindowAttribute) else { return Controls(items: []) }
        var queue = [window]
        var index = 0
        var items: [Item] = []
        let deadline = ContinuousClock.now + .milliseconds(400)
        while index < queue.count, index < 240, ContinuousClock.now < deadline, !Task.isCancelled {
            let node = queue[index]
            index += 1
            let role: String = node.read(kAXRoleAttribute) ?? ""
            if ["AXTextArea", "AXTextField", "AXSecureTextField", "AXWebArea", "AXTable"].contains(role) { continue }
            if Action.pressRoles.contains(role) {
                let name = node.controlName
                if node.supportsPress(bundle: bundle, role: role, name: name),
                    node.read(kAXEnabledAttribute) as Bool? != false,
                    let point = node.center, frame.contains(point)
                {
                    let mark = Mark(
                        x: (point.x - frame.minX) * 1000 / frame.width,
                        y: (point.y - frame.minY) * 1000 / frame.height)
                    items.append(Item(name: name, mark: mark))
                }
            }
            if queue.count < 240, let children: [AXUIElement] = node.read(kAXChildrenAttribute) {
                queue.append(contentsOf: children.prefix(240 - queue.count))
            }
        }
        return Controls(items: items)
    }
}

extension AXUIElement {
    func supportsPress(bundle: String, role: String, name: String) -> Bool {
        guard Action.allowsPress(bundle: bundle, role: role, name: name) else { return false }
        if bundle == "com.apple.systempreferences" {
            // The icon style picker also has a Dark button. Only the appearance group has all three.
            guard let group: AXUIElement = read(kAXParentAttribute),
                let siblings: [AXUIElement] = group.read(kAXChildrenAttribute)
            else { return false }
            return Controls.isAppearanceGroup(Set(siblings.prefix(12).map(\.controlName)))
        }
        return true
    }

    var controlName: String {
        for key in [kAXTitleAttribute, kAXDescriptionAttribute, kAXHelpAttribute] {
            if let name: String = read(key), !name.isEmpty { return name }
        }
        return ""
    }

    var center: CGPoint? {
        var point = CGPoint.zero
        var size = CGSize.zero
        guard let origin: AXValue = read(kAXPositionAttribute), let dimensions: AXValue = read(kAXSizeAttribute),
            AXValueGetValue(origin, .cgPoint, &point), AXValueGetValue(dimensions, .cgSize, &size),
            size.width > 0, size.height > 0
        else { return nil }
        return CGPoint(x: point.x + size.width / 2, y: point.y + size.height / 2)
    }
}
