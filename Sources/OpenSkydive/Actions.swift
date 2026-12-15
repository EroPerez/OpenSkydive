import AppKit

/// One locally validated change to a previously observed accessibility element.
@MainActor
struct Action {
    let label: String
    let element: AXUIElement
    let before: String
    private let apply: () -> AXError
    private let verified: () -> Bool

    static let unavailable = Problem(
        t(
            "This control can’t be verified. Use the marker to complete the step yourself.",
            "无法核对这个控件，请按标注手动操作。"))

    nonisolated static let pressRoles: Set<String> = [
        "AXRadioButton", "AXButton", "AXCheckBox", "AXPopUpButton", "AXTab", "AXMenuButton", "AXMenuItem",
        "AXDisclosureTriangle",
    ]
    nonisolated static func allowsPress(bundle: String, role: String, name: String) -> Bool {
        guard pressRoles.contains(role) else { return false }
        switch bundle.lowercased() {
        case "com.apple.systempreferences":
            return ["Dark", "Light", "Auto", "深色", "浅色", "自动"].contains(name)
        case "com.apple.calculator":
            return [
                "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "−", "×", "÷", "=", ".", "%", "plus", "minus",
                "equals", "percent", "decimal", "divide", "multiply", "加", "减", "等于", "乘", "除", "百分比", "点",
            ].contains(name)
        case "com.apple.notes", "com.apple.textedit":
            return [
                "New Note", "新建备忘录", "新建笔记", "Bold", "Italic", "Underline", "粗体", "斜体", "下划线",
                "Checklist", "核对清单", "Format", "格式", "Search", "搜索", "Show Folders", "显示文件夹",
            ].contains(name)
        case "com.apple.iwork.numbers", "com.apple.iwork.keynote", "com.apple.numbers", "com.apple.keynote":
            return [
                "Chart", "Chart Type", "Legend", "Format", "Change Chart Type", "图表", "图表类型",
                "更改图表类型", "图例", "格式", "Bar", "Column", "2D Bar", "2D Column", "Line", "柱形图",
                "条形图", "折线图", "位置", "底部", "右侧", "下方", "Bottom", "Right", "Position", "Below",
                "Style", "样式", "Axis", "坐标轴", "Series", "序列", "Text", "文本", "Arrange", "排列",
            ].contains(name)
        case "com.apple.preview", "com.apple.finder", "com.apple.safari":
            return [
                "Next Page", "Previous Page", "Zoom In", "Zoom Out", "Show Sidebar", "Hide Sidebar",
                "下一页", "上一页", "放大", "缩小", "显示边栏", "隐藏边栏",
            ].contains(name)
        default: return false
        }
    }

    static func resolve(_ plan: Proposal, in target: WindowTarget) throws -> Action {
        guard AXIsProcessTrusted() else { throw unavailable }
        let app = target.application
        if plan.kind == .insert, let text = plan.text {
            guard ["com.apple.TextEdit", "com.apple.Notes"].contains(target.bundle),
                let window: AXUIElement = app.read(kAXFocusedWindowAttribute),
                let input: AXUIElement = app.read(kAXFocusedUIElementAttribute),
                let owner: AXUIElement = input.read(kAXWindowAttribute), CFEqual(owner, window),
                input.read(kAXRoleAttribute) as String? == "AXTextArea", !input.secure,
                let range: AXValue = input.read(kAXSelectedTextRangeAttribute),
                let value: String = input.read(kAXValueAttribute), value.utf16.count <= 100_000
            else { throw unavailable }
            var selection = CFRange()
            guard AXValueGetValue(range, .cfRange, &selection), selection.length == 0,
                (0...value.utf16.count).contains(selection.location)
            else { throw unavailable }
            let after = (value as NSString).replacingCharacters(
                in: NSRange(location: selection.location, length: 0), with: text)
            return Action(
                label: t("Insert at the cursor", "在光标处插入"), element: input,
                before: "\(selection.location):\(value)",
                apply: { AXUIElementSetAttributeValue(input, kAXSelectedTextAttribute as CFString, text as CFString) },
                verified: { input.read(kAXValueAttribute) as String? == after })
        }
        guard let point = plan.mark?.point(in: target.frame), target.frame.contains(point) else { throw unavailable }
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(app, Float(point.x), Float(point.y), &hit) == .success else {
            throw unavailable
        }
        for _ in 0..<10 {
            guard let node = hit, !node.secure else { break }
            let role: String = node.read(kAXRoleAttribute) ?? ""
            if plan.kind == .press {
                let name = node.controlName
                if node.supportsPress(bundle: target.bundle, role: role, name: name) {
                    guard name.lowercased() == plan.control?.lowercased(),
                        node.read(kAXEnabledAttribute) as Bool? != false
                    else { throw unavailable }
                    let old: NSNumber? = node.read(kAXValueAttribute)
                    let selected: Bool? = node.read(kAXSelectedAttribute)
                    let expanded: Bool? = node.read(kAXExpandedAttribute)
                    return Action(
                        label: t("Click “\(name)”", "点按“\(name)”"), element: node,
                        before:
                            "\(old?.stringValue ?? "")/\(String(describing: selected))/\(String(describing: expanded))",
                        apply: { AXUIElementPerformAction(node, kAXPressAction as CFString) },
                        verified: {
                            if let old, let now: NSNumber = node.read(kAXValueAttribute), now != old { return true }
                            if let now: Bool = node.read(kAXExpandedAttribute), now != expanded { return true }
                            if let now: Bool = node.read(kAXSelectedAttribute), now != selected { return true }
                            if target.bundle == "com.apple.systempreferences" {
                                let appearance = UserDefaults.standard.string(forKey: "AppleInterfaceStyle")
                                if ["Dark", "深色"].contains(name) { return appearance == "Dark" }
                                if ["Light", "浅色"].contains(name) { return appearance != "Dark" }
                            }
                            return false
                        })
                }
            } else if plan.kind == .scrollDown || plan.kind == .scrollUp,
                let bar: AXUIElement = node.read(kAXVerticalScrollBarAttribute),
                let position: Double = bar.read(kAXValueAttribute)
            {
                let down = plan.kind == .scrollDown
                let next = min(1, max(0, position + (down ? 0.2 : -0.2)))
                guard next != position else { throw unavailable }
                return Action(
                    label: down ? t("Scroll down", "向下滚动") : t("Scroll up", "向上滚动"),
                    element: bar, before: String(position),
                    apply: { AXUIElementSetAttributeValue(bar, kAXValueAttribute as CFString, NSNumber(value: next)) },
                    verified: {
                        guard let value: Double = bar.read(kAXValueAttribute) else { return false }
                        return down ? value > position : value < position
                    })
            }
            hit = node.read(kAXParentAttribute)
        }
        throw unavailable
    }

    func perform(_ plan: Proposal, in target: WindowTarget) throws -> Bool {
        let current = try Self.resolve(plan, in: target)
        guard CFEqual(element, current.element), current.label == label, current.before == before else {
            throw Problem.changed
        }
        try target.check()
        guard AXIsProcessTrusted() else { throw Self.unavailable }
        return current.apply() == .success
    }

    func checkResult() -> Bool { verified() }
}
