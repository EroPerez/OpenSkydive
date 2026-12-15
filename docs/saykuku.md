# Adapting SayKuku for OpenSkydive

[Mac design previews](design.md) · [Architecture](architecture.md) · [Product requirements](PRD.md)

The first native client will start from [UllrAI/SayKuku at 9abcf66](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab). This is a design baseline. The OpenSkydive repository currently contains an independent browser demo and a SwiftUI design renderer. It has no bundled SayKuku runtime.

## From dictation to reviewed actions

SayKuku’s [Quick Start and privacy screenshots](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab/marketing/assets/screenshots) show a sidebar, paired shortcut cards, practice field and grouped source controls. The [new studies](design.md) preserve those landmarks. Replace the bird mark and coral theme with the skydiver, blue selection, warm white surfaces and orange approval action.

| Gesture | SayKuku baseline | Proposed OpenSkydive behavior |
| --- | --- | --- |
| Fn | Dictate for insertion at the cursor | Dictate into the instruction field. Let the user edit the transcript. |
| Fn Fn | Ask, draft or rewrite through Voice Agent | Bind a selection and capture a change request. Require preview and approval. |
| Type | Practice dictation in a text field | Type a command in the panel or try the fixed sample on Home |
| Esc | Cancel active capture or work | Revoke the active request and any unconsumed approval, including during review |

Retain configurable alternatives for users who cannot use Fn. Resolve double taps without transmitting an intermediate dictation. Detect conflicts with an installed copy of SayKuku during setup and offer alternative shortcuts. Do not change the other app’s preferences.

## Implementation map

Paths are relative to [Sources/SayKuku](https://github.com/UllrAI/SayKuku/tree/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab/Sources/SayKuku). These are proposed changes to a future adaptation, not modifications to the upstream project.

| Upstream area | Keep | Change for the first release |
| --- | --- | --- |
| `UI/RootView.swift`, `UI/HomeView.swift`, `DesignSystem/` | Split view, adaptive cards, keycaps, focus handling and localization catalog | Home, Shortcuts and Models replace history-centric navigation. Settings stays at the bottom. A local example never needs permission. |
| `UI/FloatingOverlayController.swift`, `UI/OverlayPills.swift` | Anchor, display placement and listening indicator | Expand into review with route, full replacement, Stop and explicit Apply. Keep the panel out of target selection. |
| `Shortcuts/`, `Voice/AudioCapture.swift`, `SystemPermissions.swift` | Gesture parsing, audio lifecycle and permission guidance | Capture only after explicit input. Route audio to local transcription, prohibit recording history and test permission revocation mid-session. |
| `Voice/VoiceWorkflow.swift`, `AppState.swift` | Main-actor observable presentation and cancellation hooks | Introduce session and revision identity, a single-use approval and separate verified, blocked and uncertain outcomes. |
| `Voice/TextInteraction.swift`, `Voice/SensitiveApps.swift` | Target snapshot, protected-target rejection and unverified outcome distinction | Require conditional replacement. Disable pasteboard, global typing and any write fallback that cannot prove the target. |
| `Voice/ContextCollector.swift`, `Voice/AgentActionExecutor.swift` | Inspect the existing context boundary | Allow only selection and request content. Remove URL, search and Shortcut execution from the permitted response shape. |
| `Qwen/`, `UI/QwenSetupView.swift` | Provider setup and sample connectivity test patterns | Evaluate Qwen as a hosted candidate. Route only text to an explicitly chosen service. No preselected cloud or silent failover. |
| `Persistence/`, `Memory/`, `AppAnalytics.swift` | Preferences and secret-storage patterns | Isolate application storage. Exclude audio archives, shared memories, analytics and historical retries. |

## Port order and checks

1. Record the upstream revision and license when importing. Preserve applicable notices and identify modified files. Choose distinct app identifiers, Keychain services, data directories and update feeds for development and release. Do not ship SayKuku credentials, signing configuration, update endpoints or workflows.
2. Port the shell and local fixture first. Run two apps side by side and verify that onboarding does not discover, read, migrate or overwrite SayKuku data. Keep the practice path offline.
3. Route text through the [single-write contract](architecture.md). Extend the equivalents of upstream `PillLayoutTests`, `TextInteractionTests`, `TextWriteTraceTests` and `VoiceWorkflowTests` before enabling writes outside the fixture.
4. Add speech and provider adapters independently. Reuse the scenarios in `ShortcutGestureTests`, `FnKeyUsageTests`, `KeychainStoreTests` and `QwenRequestContractTests`. Use a test-only key store, fake audio and mock endpoints.
5. Run the [release gates](testing.md) locally. Test real permissions only in an isolated signed test app. Publish supported combinations and known limitations before inviting users.

The pinned [package manifest](https://github.com/UllrAI/SayKuku/blob/9abcf66f5d3c5f2d0d104e4b10005e9f384881ab/Package.swift) targets macOS 14 and Swift 6. Re-evaluate dependencies, including the updater, during import. The design renderer here only uses SwiftUI and AppKit.
