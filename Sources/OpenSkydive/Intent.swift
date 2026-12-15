import Foundation

/// The model cannot grant itself permission to edit or switch applications.
enum Intent {
    case guidance, perform, confirm

    init(_ text: String) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let help = [
            "where ", "how ", "what ", "show me", "explain", "guide me", "tell me", "don't", "do not",
            "在哪", "哪里", "哪儿", "如何", "怎么", "告诉我", "不要", "别动", "标出", "指出", "教我",
        ]
        if help.contains(where: value.contains) {
            self = .guidance
            return
        }
        let verbs = [
            "click ", "turn ", "use ", "change ", "put ", "switch ", "move ", "make ", "scroll ", "open ",
            "select ", "go to ", "type ", "insert ", "write ", "set ", "format ", "add ", "keep ", "apply ",
            "打开", "点", "选择", "改", "设", "切换", "移", "换", "滚", "向上", "向下", "输入", "插入", "开启", "启用", "帮我", "把", "将",
        ]
        let prefixes = ["please ", "can you ", "could you ", "请", "麻烦", "帮我", "please can you "]
        var action = value
        for prefix in prefixes where action.hasPrefix(prefix) { action.removeFirst(prefix.count) }
        if verbs.contains(where: action.hasPrefix) {
            self = .perform
        } else if value.contains("?") || value.contains("？") {
            self = .guidance
        } else {
            self = .confirm
        }
    }
}

enum Destination: String, CaseIterable, Codable {
    case appearance, notes, textEdit, calculator, numbers, keynote, mail

    var bundles: [String] {
        switch self {
        case .appearance: ["com.apple.systempreferences"]
        case .notes: ["com.apple.Notes"]
        case .textEdit: ["com.apple.TextEdit"]
        case .calculator: ["com.apple.calculator"]
        case .numbers: ["com.apple.Numbers", "com.apple.iWork.Numbers"]
        case .keynote: ["com.apple.Keynote", "com.apple.iWork.Keynote"]
        case .mail: ["com.apple.mail"]
        }
    }

    private var names: [String] {
        switch self {
        case .appearance: ["appearance", "dark mode", "light mode", "外观", "深色模式", "浅色模式"]
        case .notes: ["notes", "备忘录"]
        case .textEdit: ["textedit", "文本编辑"]
        case .calculator: ["calculator", "计算器"]
        case .numbers: ["numbers"]
        case .keynote: ["keynote", "演讲"]
        case .mail: ["mail", "邮件"]
        }
    }

    func named(in text: String) -> Bool {
        let lower = text.lowercased()
        return names.contains { name in
            if !name.utf8.allSatisfy({ $0 < 128 }) { return lower.contains(name) }
            return lower.range(of: "\\b" + name + "\\b", options: .regularExpression) != nil
        }
    }

    static func explicitOpen(_ text: String) -> Destination? {
        guard Intent(text) == .perform else { return nil }
        let lower = text.lowercased()
        guard ["open ", "switch to ", "打开", "切换到"].contains(where: lower.hasPrefix) else { return nil }
        let matches = allCases.filter { $0.named(in: text) }
        return matches.count == 1 ? matches.first : nil
    }
}
