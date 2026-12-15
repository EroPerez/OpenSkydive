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
    var beginHold: () -> Void = {}
    var endHold: () -> Void = {}
    var holdEnabled = false
    private var pending: Task<Void, Never>?
    private var held = false

    func press() {
        guard pending == nil else { return }
        guard holdEnabled else { return toggle() }
        pending = Task {
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            held = true
            beginHold()
        }
    }

    func release() {
        guard pending != nil else { return }
        let wasHeld = held
        cancel()
        if wasHeld { endHold() } else { toggle() }
    }

    func cancel() {
        pending?.cancel()
        pending = nil
        held = false
    }

    func register(_ shortcut: Shortcut) -> Bool {
        cancel()
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = nil
        guard !shortcut.reserved else { return false }
        if handler == nil {
            var types = [kEventHotKeyPressed, kEventHotKeyReleased].map {
                EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32($0))
            }
            let status = InstallEventHandler(
                GetApplicationEventTarget(),
                { _, event, context in
                    guard let context, let event else { return OSStatus(eventNotHandledErr) }
                    let hotKey = Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue()
                    let pressed = GetEventKind(event) == UInt32(kEventHotKeyPressed)
                    MainActor.assumeIsolated {
                        if pressed { hotKey.press() } else { hotKey.release() }
                    }
                    return noErr
                }, types.count, &types, Unmanaged.passUnretained(self).toOpaque(), &handler)
            guard status == noErr else { return false }
        }
        return RegisterEventHotKey(
            UInt32(shortcut.key), UInt32(shortcut.modifiers),
            EventHotKeyID(signature: 0x4F53_4B59, id: 1),
            GetApplicationEventTarget(), OptionBits(kEventHotKeyExclusive), &hotKey) == noErr
    }
}
