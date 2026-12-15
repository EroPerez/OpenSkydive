# OpenSkydive native architecture

[Product contract](PRD.md) · [SayKuku integration](saykuku.md) · [Privacy](privacy.md) · [Tests](testing.md)

**Proposed architecture.** Only the sample web interaction and static SwiftUI studies exist today. The diagrams below describe the planned macOS application. The model proposes replacement text. Only the local client can authorize and dispatch an edit.

## Component boundaries

```mermaid
flowchart TB
    User["Keyboard / push-to-talk"] --> UI["SwiftUI panel · AppKit overlay"]
    UI --> Session["Session coordinator"]
    Session --> Target["Editor adapter"]
    Target -->|snapshot| Session
    Session -->|request + selection| Router["Provider router"]
    Router --> Local["Local model"]
    Router -->|explicit consent| Hosted["Hosted model"]
    Local --> Check["Response validation"]
    Hosted --> Check
    Check -->|candidate| Session
    Session -->|preview| UI
    Session -->|approved edit| Gate["Single-use write gate"]
    Gate -->|conditional replace| Target
    Target -->|read-back| Session
    Stop["Stop / drift / lock"] --> Session
```

- **Panel** presents immutable state on the main actor. It may send user intents, never an arbitrary editor command.
- **Session coordinator** owns one live session and serializes transitions. Model and audio work run off the UI thread. After every suspension, compare the captured session, revision and expected phase before accepting a result.
- **Editor adapter** owns opaque application and document handles. Capture before panel focus. The app’s own panel is allowed to take focus. Any other target change revokes the session, including a round trip to another window.
- **Provider router** exposes a fixture, a local implementation and an explicitly selected hosted implementation. Transcription happens locally. Only bounded text goes to inference.
- **Write gate** consumes approval once. It cannot run a shell, follow a link, type globally or execute provider-supplied tool calls.

## In-memory data model

| Value | Fields and lifetime |
| --- | --- |
| Session | Random ID, monotonic revision, phase, immutable provider route, target snapshot and cancellation handles. Never restored after launch. |
| Target snapshot | Process instance, window, document and editable element identities, document version, selection generation, range with declared units and exact source bytes. Bound locally to the session. |
| Request | Session ID, revision, instruction, optional preceding instruction for a correction, selection and destination. Local IDs and editor handles stay off the wire. |
| Candidate | Validated replacement bytes bound to request and target. Immutable once presented. A new proposal gets a new revision. |
| Approval | One-use capability bound to session, revision, target, candidate and monotonic expiry. Created only by an explicit user action in Review. |
| Outcome | Verified with returned document version, blocked before effect, or unknown after dispatch. Store only a transient reason code after clearing content. |

Model input separates instruction from untrusted document content. For a correction, send only the previous instruction and the new instruction alongside the original selection. If another correction would require more context, ask for a complete instruction. Never append a transcript history.

```json
{
  "instruction": "Only the last two.",
  "previous_instruction": "Make this a checklist.",
  "selection": "Meet at Pier 7 at sunrise\nPack the light meter\nCharge both cameras"
}
```

The sole successful response shape is a closed object with one string field.

```json
{
  "replacement": "Meet at Pier 7 at sunrise\n☐ Pack the light meter\n☐ Charge both cameras"
}
```

Reject duplicate keys, additional fields, invalid encoding, empty or unchanged replacements, unsupported control characters and over-limit payloads. Apply the [byte limits](PRD.md) before allocating unbounded buffers. Preserve exact line endings and Unicode. Show directionality marks in review. A response cannot select a destination, grant consent or declare an operation successful.

## State machine

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Input: bind selection
    Input --> Proposing: submit final request
    Proposing --> Review: valid candidate
    Proposing --> Input: invalid output or timeout
    Proposing --> Input: correction
    Review --> Input: correction
    Review --> Checking: approve once
    Checking --> Blocked: target invalid or expired
    Checking --> Dispatched: consume approval
    Dispatched --> Verified: read-back matches
    Dispatched --> Blocked: adapter proves rejection
    Dispatched --> Unknown: no proof of outcome
    Input --> Blocked: stop or drift
    Proposing --> Blocked: stop or drift
    Review --> Blocked: stop or drift
    Checking --> Blocked: stop before dispatch
    Verified --> Idle
    Unknown --> Idle
    Blocked --> Idle
```

A failed bind stays idle with guidance. A new request supersedes pre-dispatch work. While a write is unresolved, refuse another session. After dispatch, a stop ends further user-directed work. Accept only an already available completion receipt or report **Unknown**. No automatic retry, compensating keystroke or target search.

## Correction and commit ordering

```mermaid
sequenceDiagram
    actor U as User
    participant C as Client
    participant M as Model
    participant E as Editor
    U->>C: Make this a checklist
    C->>E: Capture selection
    E-->>C: Snapshot at version 8
    C->>M: Request 1
    U->>C: Only the last two
    C->>C: Invalidate revision 1
    C->>M: Request 2
    M-->>C: Late result 1
    C->>C: Discard result 1
    M-->>C: Replacement 2
    C-->>U: Review replacement 2
    U->>C: Apply
    C->>E: Replace if still at snapshot 8
    alt Unchanged target
        E-->>C: Version 9 and verified contents
        C-->>U: Edit applied
    else Selection moved
        E-->>C: Rejected without writing
        C-->>U: Start again
    else Receipt lost
        C-->>U: Check the document
    end
```

Serialize Stop against the final dispatch decision. Do not suspend between consuming the valid approval and submitting the single conditional write. The editor must check identity, revision, selection generation, range and bytes **at mutation time**. A separate read followed by an unconditional write leaves a race. A generic accessibility snapshot alone cannot establish this guarantee. Use a controlled editor first. An adapter without this capability is preview-only or unsupported.

Compare the returned edit range and committed version with read-back. Changed surrounding text, mismatched normalization or a second revision before verification makes the result uncertain. Map editor range units at the adapter boundary and reject conversions that split a grapheme cluster.

## Proposed timing and recovery

Use a monotonic clock. Cap capture at 30 seconds, a provider attempt at 30 seconds and preview lifetime at 60 seconds. Allow at most 2 seconds for a receipt after dispatch. Expiry before dispatch invalidates approval. Later results are ignored. A timeout after dispatch is an unknown effect. Show a verification reminder on recovery without saving the document content. No persistent task queue or background resume.

The [browser demo](prototype.js) deliberately has no real target, timers, network, inference or concurrent callbacks. Its deterministic state transitions can illustrate review, correction and cancellation. They cannot establish native safety properties.
