# OpenSkydive product requirements

**Proposal 0.2 · 15 December 2026 · macOS**

[Research and sources](skydive.md) · [Interaction design](design.md) · [Architecture](architecture.md) · [Acceptance tests](testing.md)

## Product promise

Ask for help in the Mac app you are using. See the relevant control, ask the assistant to act and change direction while it works. The document stays in view. A small control always tells you when the microphone is live and how to stop the task.

The [browser prototype](https://openskydive.run/) implements three fixed tasks with page-local data. SwiftUI studies show the native layout. The [Mac source preview](mac.md) implements a first pass through R1–R10. The requirements below remain release targets. Version 0.1 scopes capture to a front window, uses OpenRouter with local transcription, limits actions to supported controls, counts requests for checkpoints and hands drafts to the mail app for manual sending. The M1–M3 gates still require hardware and application testing.

## Who this serves

| Situation | Desired outcome | Success signal |
| --- | --- | --- |
| A presenter edits a chart during rehearsal | Find a command, apply it and correct the placement without starting over | Bars survive the correction. The first placement never overwrites the second. |
| Someone learns an unfamiliar settings panel | See where to click, then decide who clicks | Guidance leaves the setting untouched. The pointer is removable. |
| A photographer moves a call sheet from Notes to Mail | Dictate a brief, revise it privately and check the recipient | The draft contains only the requested details. Sending requires a fresh decision. |
| A keyboard user works without microphone permission | Type, redirect, take over and stop from the keyboard | Every scenario remains available with the microphone denied. |

## Native requirements

| ID | Priority | Observable behavior |
| --- | --- | --- |
| R1 · Open | P0 | Launch from Dock, menu bar or configurable ⌃Space. Detect input-source conflicts and offer an alternative. Restore the last valid top anchor on the active display. Keep the work app in focus until the user starts typing into the control. |
| R2 · Access | P0 | Explain the selected provider, visible display and duration. Request screen access for visual help, control access for actions, microphone only on demand. Revoking a required permission halts the affected operation. |
| R3 · Input | P0 | Connect voice explicitly. Show live state and allow text concurrently. ⌘D switches mode without losing the draft or task. Disconnecting voice stops audio immediately. Typed follow-ups remain possible. |
| R4 · Guide | P0 | Locate a visible control and anchor a pointer, outline or short note. A question alone cannot mutate the app. Clear by voice, typing or ×. Re-anchor or discard when the target moves. |
| R5 · Act | P0 | In supported apps, navigate, click, type and scroll one observed step at a time. Show the assistant pointer. Verify each result before the next action. Pause if a control, account or destination is ambiguous. |
| R6 · Steer | P0 | A stable partial instruction can begin safe navigation. New speech or text invalidates pending steps. Correct only the requested portion of observed work. Never authorize an external effect from partial speech. |
| R7 · Intervene | P0 | User activity in the target pauses automation. Require Resume and a fresh observation. Stop cancels the task without ending input. Double Esc within one second also stops outside a draft. Minimize suspends capture and action. Quit releases the session. |
| R8 · Review | P0 | Present recipient, subject, attachments and full body in the compose window. Keep draft and Send are separate. Never infer approval from inactivity, screen content, a model response or a prior draft. |
| R9 · Preferences | P1 | Offer preferred app instructions, keyboard focus behavior, drawing colors, memory reset and independent action pacing. Default to Balanced with Deliberate and Fast alternatives. A provider can expose model speed separately. |
| R10 · Usage | P1 | Show provider, included usage or price when known and whether idle listening is billed. Offer a configurable budget checkpoint. Pause before exceeding a cap, preserve the draft, require explicit continuation and never buy credits automatically. |

## Journey and scope

1. On first run, offer an offline sample. For a real task, choose the display and provider. Show what can leave the Mac and ask for only the permissions required for the next step.
2. Ask where to change chart type. Show a removable mark. On a follow-up, convert the series and begin repositioning the legend. If interrupted, observe the chart again before acting on the new placement.
3. When a user switches tasks, cancel the old plan. Preserve theme and input preference. In Mail, fill a draft only after resolving the recipient. Revisions invalidate all earlier decisions. Keep draft leaves the compose window open.
4. On Stop, remove transient marks and prevent future steps. Explain any effect already dispatched. If the result is uncertain, ask the user to inspect it. Never retry an uncertain send.
5. Quitting clears transient media, context and outstanding approvals. Persist only explicit preferences and separately stored credentials.

## Milestones and release gates

| Stage | Deliverables | Exit gate |
| --- | --- | --- |
| M0 · Design | Browser examples, bilingual light and dark SwiftUI studies, specification | Reproduce all [browser paths](testing.md) offline and inspect small and large screens |
| M1 · Mac proof | Adapt [SayKuku](saykuku.md), implement overlay, permissions, live observation, typed directions and guidance in a controlled app | R1, R2, R4 and keyboard R7 pass including screen changes and denied permissions |
| M2 · Private alpha | Streaming voice, one validated provider, interruptible edits, Appearance and Notes to Mail with a test mailbox | R1–R8 pass on a published OS, hardware, provider and app matrix. Verify no unintended sends. |
| M3 · Public candidate | Preferences, cost controls, second provider, keyboard and VoiceOver review | R9–R10, privacy checks and recovery tests pass. Publish known limitations and compatibility. |

Target macOS 14+ pending compatibility runs. Use system glass where available. The first supported set must identify exact app versions for editable charts, Settings, Notes and Mail. Do not claim support for an app solely because the fixture passes. Unattended background work, purchases, destructive actions, credential entry and arbitrary shell execution are outside this release.

## Measures and unresolved decisions

- In ten moderated runs per task, target at least nine unassisted completions and zero unintended external actions. Record whether people can distinguish listening, working and paused without a tooltip.
- Measure from the local input event to visible feedback and cancellation at the dispatch boundary. Target p95 under 100 ms for both over 100 runs on named hardware. Report time to first verified app change separately by network and provider.
- Require zero stale writes in forced interruption tests and zero persisted audio or frames in the client data directory. Collect only consented content-free test events.
- Before alpha, select the first slide editor and speech locales, establish which providers support streaming interruption, and test whether Mail exposes enough stable identity to verify a send. If verification is unavailable, stop at the draft and let the user send manually.
