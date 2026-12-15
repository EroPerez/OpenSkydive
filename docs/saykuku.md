# Adapting SayKuku for OpenSkydive

[Mac design previews](design.md) · [Architecture](architecture.md) · [Product requirements](PRD.md)

The native client adapts [UllrAI/SayKuku at 9abcf66](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab). The pinned Apache-2.0 source was downloaded and adapted selectively. See [NOTICE](../NOTICE), [LICENSE](../LICENSE) and [build instructions](mac.md).

| Source in SayKuku | [OpenSkydive implementation](../Sources/OpenSkydive) |
| --- | --- |
| UI/FloatingOverlayController.swift | Overlay.swift keeps nonactivating panels and changes placement, keyboard focus, resizing and annotations. |
| Shortcuts/ShortcutController.swift | Shortcut.swift uses exclusive Carbon registration, checks system conflicts and omits Fn gestures. |
| Voice/AudioCapture.swift | Voice.swift adapts the engine tap lifecycle for on-device Speech. PCM conversion, recording files and the hosted audio pipeline are removed. |
| Voice/SensitiveApps.swift and Voice/TextInteraction.swift | SensitiveApps.swift and WindowTarget.swift keep the protected app, secure input and AX checks. Actions.swift uses checked AX operations without pasteboard fallback. |
| Persistence/KeychainStore.swift | KeychainStore.swift uses only the current bundle service and one OpenRouter account. No legacy migration. |

The app identifiers are `run.openskydive.dev` and `run.openskydive.app`. Each has its own defaults and Keychain service. The app has no dependency on SayKuku, Qwen APIs, Sparkle, recording history, telemetry or upstream signing and release scripts.

## From dictation to live guidance

The compact panel remains independent of the active app. Voice and typing share a task. The first speech partial cancels pending work. The coordinator can navigate to a named app after stable partial speech. Model decisions use a current image, a bounded list of supported controls and the transcribed request. The [coordinator](../Sources/OpenSkydive/Session.swift) owns retries, review and cancellation. External sends are excluded.

[Run the app](mac.md) · [Interaction design](design.md) · [Tests and release gates](testing.md)
