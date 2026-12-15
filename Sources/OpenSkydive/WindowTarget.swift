// Secure field and AX access adapted from UllrAI/SayKuku (Apache-2.0).
import AppKit
import Carbon.HIToolbox

extension AXUIElement {
    func read<T>(_ attribute: String) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, attribute as CFString, &value) == .success else { return nil }
        return value as? T
    }

    var secure: Bool {
        let role: String = read(kAXRoleAttribute) ?? ""
        let subrole: String = read(kAXSubroleAttribute) ?? ""
        return role == "AXSecureTextField" || subrole.lowercased().contains("secure")
    }
}

@MainActor
struct WindowTarget: Equatable {
    let pid: pid_t
    let bundle: String
    let id: CGWindowID
    let frame: CGRect
    let title: String

    var application: AXUIElement {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        return app
    }

    var protected: Bool {
        if SensitiveApps.contains(bundleID: bundle) || IsSecureEventInputEnabled() { return true }
        guard AXIsProcessTrusted(), let field: AXUIElement = application.read(kAXFocusedUIElementAttribute)
        else { return false }
        return field.secure
    }

    static func current() -> WindowTarget? {
        guard let app = NSWorkspace.shared.frontmostApplication, app != NSRunningApplication.current,
            let bundle = app.bundleIdentifier,
            let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]],
            let window = list.first(where: {
                $0[kCGWindowOwnerPID as String] as? pid_t == app.processIdentifier
                    && $0[kCGWindowLayer as String] as? Int == 0
                    && ($0[kCGWindowAlpha as String] as? Double ?? 0) > 0
            }),
            let id = window[kCGWindowNumber as String] as? CGWindowID,
            let bounds = window[kCGWindowBounds as String] as? NSDictionary,
            let frame = CGRect(dictionaryRepresentation: bounds), frame.width > 60, frame.height > 40
        else { return nil }
        return WindowTarget(
            pid: app.processIdentifier, bundle: bundle, id: id, frame: frame,
            title: window[kCGWindowName as String] as? String ?? "")
    }

    func check() throws {
        guard CGPreflightScreenCaptureAccess(), Self.current() == self else { throw Problem.changed }
        guard !protected else {
            throw Problem(t("Protected app or password field. Switch windows.", "受保护的应用或密码框，请切换窗口。"))
        }
    }
}
