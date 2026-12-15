# OpenSkydive privacy and safety design

[Architecture](architecture.md) · [Acceptance matrix](testing.md) · [Mac settings preview](assets/privacy.png)

**Current prototype.** The demo loads static assets and changes a hard-coded note in page memory. It has no analytics script, model calls, account, microphone, screen capture or local content store. Visiting the hosted page involves ordinary requests to GitHub Pages. Opening the cloned HTML locally also works. Outbound documentation links open external sites.

**Native proposal.** A user approving a model request and a user approving a write are two separate decisions. Stopping a session cannot recall text already sent to a provider or undo a write already received by an editor.

## Data inventory

| Data | Local handling | May reach an external provider? |
| --- | --- | --- |
| Microphone audio | Explicit capture only. Transcribe on device. Release buffers after finalization, error or Stop. | No |
| Instruction, correction and selected text | Show exact content before sending. In-memory only for an active session. | Only with an explicit hosted route and consent for this request |
| App, window, element, range and version | Local target validation only. Never include in prompts or diagnostics. | No |
| Model output | Validate, display, then discard on completion or invalidation. The editor owns accepted changes. | A hosted provider necessarily generates its response |
| API key | Separate OpenSkydive Keychain item per route and environment. Allow removal. | Authentication only to the chosen provider |
| Shortcut, locale and route choice | App-specific preferences. No document identifiers. | No |
| Screenshots, clipboard, browser URL, full document and audio history | Excluded from the proposed input set | No |

Clear session references on lock, cancellation, expiration, route change and quit. Avoid serializing prompt contents through view restoration, diagnostics or crash attachments. Memory cleanup cannot guarantee erasure of system-managed copies. A provider’s retention, billing and logging terms are independent of the client.

## Permission journey

1. Launch the fixture with no privileged access. Never read SayKuku preferences, recordings, memory or keys.
2. Ask for editor access only when an integration needs it. Explain what the system permission allows and the narrower selection boundary enforced by the client. Disable unsupported targets.
3. Ask for microphone access when the user chooses speech. If permission or local transcription is unavailable, keep typed requests and leave the microphone off.
4. Keep screen capture out of the first release. Any later guidance mode must specify an individual window, a visible capture indicator, preview, redaction and revocation tests before implementation.
5. Local inference must work with external networking disabled once the model is available. Never silently download a model, switch to cloud processing or follow redirects with credentials. For hosted use, show endpoint, content, possible charges and data terms before each dispatch.

## Abuse and failure cases

| Concern | Design response | Residual limitation |
| --- | --- | --- |
| Selected text contains instructions | Treat selection as data, validate a closed response and show exact output | A model can still produce misleading prose. The user must review it. |
| Wrong field, reused window ID or selection drift | Bind process instance, document and selection generations. Require conditional replacement. | Some editors can only support preview. |
| Secret in an ordinary document | Reject protected fields and known sensitive targets. Show payload before hosted use. | No detector can identify every secret in ordinary prose. |
| Late response, repeated click or expired approval | Serialize transitions, discard stale revisions and consume approval once | A sent request may still incur a provider charge. |
| Lost write receipt | Show an uncertain outcome and prohibit automatic retries | The user must inspect the document. |
| Accidental retention through upstream features | Exclude recording archives, content history, analytics and shared state. Test with unique sample markers. | Editor autosave and provider retention are outside the client. |

## Reporting a problem

Use [GitHub private vulnerability reporting](https://github.com/UllrAI/OpenSkydive/security/advisories/new) for security-sensitive reports. Include the revision, reproduction using **synthetic** text, observed outcome and expected boundary. Omit live keys, personal data, recordings and private screenshots. For ordinary design issues use [Issues](https://github.com/UllrAI/OpenSkydive/issues).
