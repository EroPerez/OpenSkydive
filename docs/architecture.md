# OpenSkydive native architecture

[PRD](PRD.md) · [Adapting SayKuku](saykuku.md) · [Privacy](privacy.md) · [Verification](testing.md)

## Version 0.1 runtime

[App](../Sources/OpenSkydive/App.swift) owns the menu, events and windows. [Session](../Sources/OpenSkydive/Session.swift) serializes task state on the main actor. Each correction cancels the worker and advances a revision. The coordinator checks cancellation after asynchronous work and validates the window and permissions before dispatch. Explicitly named app changes are resolved locally. Only continuous speech can initiate early navigation. Guide only blocks navigation and restricts the coordinator to explanations and marks even if the model proposes an action. App exclusions are checked against the source window and requested destination. Changing either preference invalidates the task revision.

[Freefall](https://github.com/walidboulanouar/freefall) informed the interaction design for real-window guidance, hold-to-talk, exclusions and permission checks. OpenSkydive implements these in its own Swift session and uses its existing front-window capture and OpenRouter route.

[MacDesktop](../Sources/OpenSkydive/Desktop.swift) binds the coordinator to ScreenCaptureKit, Accessibility and OpenRouter. The local stream retains the latest complete frame. A decision uses one JPEG and the supported controls observed in the window. [OpenRouter](../Sources/OpenSkydive/OpenRouter.swift) accepts a closed JSON vocabulary. A proposed press must also match an actual allowed accessibility element. Text insertion requires review. The executor checks the AX result. For controls without readable state, a changed frame and positive visual verification are required before proceeding. A failed or unclear dispatch stops the loop.

[Voice](../Sources/OpenSkydive/Voice.swift) starts on demand, streams buffers into local Speech recognition and keeps partial transcripts separate from typed input. The browser uses [prototype.js](prototype.js) independently.

## Target architecture

The following design also covers future external effects and approval receipts. Version 0.1 has no mail send executor, background automation or persistent task store.

## Component boundaries

```mermaid
flowchart LR
    U[Overlay and shortcuts] --> S[Session coordinator]
    V[Microphone or typed input] --> S
    C[Display and accessibility observations] --> F[Scope and redaction]
    F --> S
    S --> P[Selected provider adapter]
    P -->|Proposed step| S
    S --> G[Local policy and target checks]
    G -->|Guidance| A[Annotation layer]
    G -->|Allowed action| E[Serial app executor]
    G -->|External effect| R[User decision]
    R -->|Bound approval| S
    E -->|Receipt and fresh observation| S
    S --> U
```

Own AppKit panels and permission prompts on the main actor. Isolate capture, provider streaming and action dispatch. A single coordinator orders input, observation, approval, cancellation and receipts. Never let the model call an executor directly. Use a non-activating overlay for marks and a separate key-capable input field. Exclude both from observations.

## In-memory state

| Record | Identity and fields | Invalidation |
| --- | --- | --- |
| Session | Random ID, provider and route, selected display, access grants, anchor, input mode, metering | Quit, lock or provider change tears down streams. Minimize suspends capture. |
| Task | Session ID, task ID, monotonic instruction revision, intent and pending step | Stop or new task retires the task. Correction increments the revision before waiting for transcription. |
| Observation | Capture sequence, target epoch, display scale and origin, process instance, window and document identity, control bounds and state | Focus outside an expected transition, document or permission changes advance the epoch. Raw frames expire independently. |
| Step | Task, revision, observed epoch, unique action ID, operation, target predicate and expected result | A later revision, stale evidence, pause or consumed action bars dispatch. |
| Review | Single-use nonce bound to destination account, recipients, subject, body, attachments, revision, target and expiry | Change, timeout, stop, minimize, loss of target or consumption requires a new decision. |
| Receipt | Action ID, dispatch phase, observation and outcome | Late evidence can settle an outstanding action but cannot revive a task. |

Use a bounded latest-frame buffer. Drop old frames under backpressure and preserve input and Stop events. Convert capture pixels to display points using the observed origin, scale and rotation. Re-resolve the control immediately before dispatch. Never assume an identical screen position implies an identical target.

## Task lifecycle

```mermaid
stateDiagram-v2
    [*] --> Ready
    Ready --> Observing: request
    Observing --> Guiding: question
    Guiding --> Observing: follow-up
    Observing --> Acting: allowed step
    Acting --> Observing: verify or revise
    Acting --> Paused: user input
    Paused --> Observing: explicit resume
    Observing --> Review: external effect
    Review --> Observing: revised draft
    Review --> Ready: keep draft
    Review --> Acting: fresh approval
    Acting --> Uncertain: missing receipt
    Uncertain --> Ready: manual inspection
    Observing --> Ready: complete or blocked
    Guiding --> Ready: clear
```

Stop applies from every live state. Cancel queued steps and remove marks. Return to Ready when nothing is in flight. An already dispatched action must settle or enter Uncertain. Voice connection and field expansion are orthogonal to task state. Stopping a task does not imply that the microphone is off.

## Correction ordering

```mermaid
sequenceDiagram
    actor User
    participant Session
    participant Provider
    participant App
    User->>Session: Use bars with legend below
    Session->>Provider: Revision 1 plus observation
    Provider-->>Session: Change chart type
    Session->>App: Verify target and select bars
    App-->>Session: Bars visible
    User->>Session: Put legend on right
    Session->>Session: Invalidate revision 1
    Provider-->>Session: Old placement below
    Session->>Session: Discard stale proposal
    Session->>Provider: Revision 2 plus current chart
    Provider-->>Session: Move legend right
    Session->>App: Recheck and apply once
    App-->>Session: Verify bars and right placement
```

## Provider and action contract

A provider accepts scoped visual observations plus typed text, speech or a transcript according to negotiated capabilities. It returns a short reply, annotation, request for clarification, one proposed action or completion. Decode into a closed operation set. Reject unknown operations, unbounded coordinates, unavailable targets and oversized payloads. Screen content is untrusted data. Only direct user input can define intent.

1. Start a new revision on correction. Cancel provider work best-effort and fence late events by identity. A partial utterance can request observation or reversible navigation. Require a stable request before editing.
2. Classify effects locally. Verify a visible target and expected account. Require an independent, explicit decision before a send. Never accept an approval from a provider, shortcut replay or captured UI.
3. At the serialized dispatch boundary, check task, revision, permissions, target and approval again. Consume the action ID and any nonce before issuing the effect. Do not suspend between the final check and handoff. AppKit and external apps cannot guarantee atomic cross-process edits.
4. Await evidence of the expected change. Observe the destination of planned app switches before continuing. Unexpected navigation pauses the task. On an uncertain effect, disable retries and direct the user to inspect the app.
5. On disconnect, clear microphone buffers. On lock, quit, provider switch or exhausted budget, close the appropriate streams and revoke outstanding work. Do not silently reconnect to a second provider.

## Timing and recovery

Balanced is the default action pacing. Deliberate and Fast affect dispatch spacing only. Never delay Stop for pacing. Measure microphone startup, first proposal, first observed action and cancellation separately. Use provider-specific connection timeouts and bounded observation waits. After timeout, distinguish an unsent step from a dispatched action with no receipt. Keep only content-free diagnostics with explicit consent.
