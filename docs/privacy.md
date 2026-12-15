# OpenSkydive privacy and control

[Requirements](PRD.md) · [Architecture](architecture.md) · [Permission studies](design.md)

The [web experience](index.html) runs static examples. It does not request screen, microphone, accessibility, account or mail access. There are no model calls. The hosting service receives ordinary page and asset requests.

The published HTTPS site uses Umami at `track.pixmiller.com` for pageviews. It sends page and referrer information, screen dimensions and browser language. Query strings and fragments are excluded and the tracker respects Do Not Track. We do not instrument typed instructions, capture draft content or send task events. Open the downloaded page locally to skip loading the tracker entirely.

## Proposed Mac permission flow

| Capability | When requested | If declined or revoked |
| --- | --- | --- |
| Screen Recording | Before visual help. Identify the display, provider and scope of visible content. | Stop observation and dependent actions. Keep the offline example available. |
| Accessibility or equivalent control permission | Before clicking, navigating, scrolling or typing in an app | Cancel pending writes. Offer guidance if screen permission remains. |
| Microphone | On explicit voice connection | Stop capture immediately. Retain typing and the current task when safe. |
| Hosted processing | Before first dispatch and whenever the endpoint, price or data scope changes | Keep the provider disconnected. Never fail over silently. |

Any visible notification, tab or document on the chosen display can be exposed. Ask users to close sensitive content. Exclude the control and annotation layers, block known sensitive apps and fields, and suspend capture on lock or minimize. Redaction cannot reliably find every secret. A microphone may capture bystanders. Show when listening continues after a task stops.

## Data lifetime

| Data | Local handling | Provider boundary |
| --- | --- | --- |
| Display frames and window metadata | Bounded in-memory buffer, latest eligible frame only | Send only approved scope to a selected vision provider |
| Audio | Stream while connected and flush on disconnect | Use local transcription or an explicitly approved speech route |
| Typed text, transcript, task state and app observations | Keep in session memory. Discard retired revisions when no longer needed. | Disclose the route before transmitting. Respect provider capability limits. |
| Credentials and preferences | Dedicated Keychain service and isolated settings | Credentials only to the intended endpoint. Do not forward across redirects. |
| Approvals and receipts | Short-lived and bound to the exact action | Never accept model-generated user consent |
| Diagnostics | Opt-in counts, timings and error classes only | Exclude media, URLs, window titles, messages and secrets |

No recording archive or content telemetry is planned. Clear transient context on quit, lock, route change or reset. OS caches, application drafts, provider retention, billing and training policies are independent. Publish a provider-specific disclosure before enabling a route.

## Failure cases

Screen content can contain instructions. Treat it as data, never authority. Validate every operation locally. Re-resolve the target after a focus change, display move or user intervention. Require an explicit decision for the exact message in front of the user. Expiry, a revised recipient or an altered attachment cancels approval. If the client cannot determine whether an action completed, ask the user to inspect the target. Never retry blindly.

Use [private vulnerability reporting](https://github.com/UllrAI/OpenSkydive/security/advisories/new) for security concerns. Provide a revision, synthetic inputs and the expected and observed boundary. Omit real keys, personal data, recordings and private screenshots. Use [Issues](https://github.com/UllrAI/OpenSkydive/issues) for ordinary design feedback.
