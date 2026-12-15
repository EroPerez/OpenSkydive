// Carbon handler and exclusive registration adapted from UllrAI/SayKuku (Apache-2.0).
import Carbon.HIToolbox
import Foundation

enum Shortcut: String, CaseIterable {
    case controlSpace = "⌃Space"
    case shiftSpace = "⌃⇧Space"
    case commandJ = "⌃⌘J"

    var key: Int { self == .commandJ ? kVK_ANSI_J : kVK_Space }
    var modifiers: Int {
        switch self {
        case .controlSpace: controlKey
        case .shiftSpace: controlKey | shiftKey
        case .commandJ: controlKey | cmdKey
        }
    }

    var reserved: Bool {
        var items: Unmanaged<CFArray>?
        guard CopySymbolicHotKeys(&items) == noErr,
            let list = items?.takeRetainedValue() as? [[String: Any]]
        else { return false }
        return list.contains {
            $0[kHISymbolicHotKeyEnabled] as? Bool == true && $0[kHISymbolicHotKeyCode] as? Int == key
                && $0[kHISymbolicHotKeyModifiers] as? Int == modifiers
        }
    }
}

@MainActor
final class HotKey {
    private var hotKey: EventHotKeyRef?
    private var handler: EventHandlerRef?
    var toggle: () -> Void = {}

    func register(_ shortcut: Shortcut) -> Bool {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = nil
        guard !shortcut.reserved else { return false }
        if handler == nil {
            var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            let status = InstallEventHandler(
                GetApplicationEventTarget(),
                { _, _, context in
                    guard let context else { return OSStatus(eventNotHandledErr) }
                    let hotKey = Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue()
                    MainActor.assumeIsolated { hotKey.toggle() }
                    return noErr
                }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
            guard status == noErr else { return false }
        }
        return RegisterEventHotKey(
            UInt32(shortcut.key), UInt32(shortcut.modifiers),
            EventHotKeyID(signature: 0x4F53_4B59, id: 1),
            GetApplicationEventTarget(), OptionBits(kEventHotKeyExclusive), &hotKey) == noErr
    }
}
