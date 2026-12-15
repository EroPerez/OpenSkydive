# Adapting SayKuku for OpenSkydive

[Mac design previews](design.md) · [Architecture](architecture.md) · [Product requirements](PRD.md)

The first native client will start from [UllrAI/SayKuku at 9abcf66](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab). This is a design baseline. The OpenSkydive repository currently contains an independent browser demo and a SwiftUI design renderer. It has no bundled SayKuku runtime.

## From dictation to live guidance

Keep the upstream panel placement, permission affordances and capture lifecycle. Use a floating control for sessions. Reserve the full settings window for configuration and recovery. The [control studies](design.md) cover listening, connected typing and disconnected typing.

| Gesture | Proposed behavior |
| --- | --- |
| ⌃Space | Show or minimize the session. Offer remapping during setup. |
| ⌘D | Switch voice and typing while preserving the current instruction |
| Movement in the work app | Pause action dispatch and return pointer control |
| Stop or double Esc | End the current job and revoke unused approvals |

Do not register the upstream Fn gestures by default. Detect shortcut conflicts without changing SayKuku preferences.

## Implementation map

Paths are relative to [Sources/SayKuku](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab/Sources/SayKuku). These are proposed changes to a future adaptation, not modifications to the upstream project.

| Upstream area | Keep | Change for the first release |
| --- | --- | --- |
| `UI/RootView.swift`, `UI/HomeView.swift`, `DesignSystem/` | Focus, localization, settings groups | Keep onboarding separate from active sessions. Provide an offline example. |
| `UI/FloatingOverlayController.swift`, `UI/OverlayPills.swift` | Display placement, input indicator | Top-center and corner anchors, compact and expanded control, separate non-activating annotation layer |
| `Shortcuts/`, `Voice/AudioCapture.swift`, `SystemPermissions.swift` | Gesture parsing, audio lifecycle, permission guidance | Independent grants for observation, interaction and microphone. Support typed requests with audio denied. |
| `Voice/VoiceWorkflow.swift`, `AppState.swift` | Observable presentation, cancellation hooks | Separate voice connection from task lifetime. Fence stale revisions and late provider events. |
| `Voice/TextInteraction.swift`, `Voice/SensitiveApps.swift` | Target snapshots, protected-field checks, uncertain outcomes | Validate window and control before each step. Avoid clipboard and blind paste fallbacks. |
| `Voice/ContextCollector.swift`, `Voice/AgentActionExecutor.swift` | Context and action boundaries | Add scoped display observations, checked app actions and independent review. Reject arbitrary URLs and shell commands. |
| `Qwen/`, `UI/QwenSetupView.swift` | Provider setup and connectivity checks | Negotiate audio, vision, streaming and cancellation capabilities with the selected adapter. Use synthetic test inputs. |
| `Persistence/`, `Memory/`, `AppAnalytics.swift` | Preferences and secret storage patterns | Isolate app storage. Exclude capture history, inherited memories and analytics. |

## Port order and checks

1. Record the upstream revision and license when importing. Preserve applicable notices and identify modified files. Choose distinct app identifiers, Keychain services, data directories and update feeds for development and release. Do not ship SayKuku credentials, signing configuration, update endpoints or workflows.
2. Port the shell and local fixture first. Run two apps side by side and verify that onboarding does not discover, read, migrate or overwrite SayKuku data. Keep the practice path offline.
3. Route observations and commands through the [session coordinator](architecture.md). Extend the equivalents of upstream `PillLayoutTests`, `TextInteractionTests`, `TextWriteTraceTests` and `VoiceWorkflowTests` before enabling writes outside the fixture.
4. Add speech and provider adapters independently. Reuse the scenarios in `ShortcutGestureTests`, `FnKeyUsageTests`, `KeychainStoreTests` and `QwenRequestContractTests`. Use a test-only key store, fake audio and mock endpoints.
5. Run the [release gates](testing.md) locally. Test real permissions only in an isolated signed test app. Publish supported combinations and known limitations before inviting users.

The pinned [package manifest](https://github.com/UllrAI/SayKuku/blob/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab/Package.swift) targets macOS 14 and Swift 6. Re-evaluate dependencies, including the updater, during import. The design renderer here only uses SwiftUI and AppKit.
