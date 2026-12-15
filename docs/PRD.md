# OpenSkydive product requirements

**Proposal 0.1 · 15 December 2026 · macOS**

[Documentation](README.md) · [Interaction design](design.md) · [Verification plan](testing.md)

The only working deliverable today is the [scripted browser prototype](https://ullrai.github.io/OpenSkydive/). This document specifies the proposed native product. All rollout gates and performance numbers below are targets.

## Product decision

Build an open-source computer-use assistant that lets someone direct a Mac by speaking or typing and intervene before an action takes effect. Start with one operation that is easy to observe and costly to get subtly wrong — replacing a selection in another app.

[OpenAI Skydive](https://openai.com/index/meet-skydive/) demonstrates the broader interaction across Mac apps, including mid-task direction changes. OpenSkydive’s design gives the user a choice of inference provider and makes the exact context and write boundary visible. No feature or speed parity is assumed.

### Who needs this?

| Person and situation | What gets in the way | Outcome to validate |
| --- | --- | --- |
| A photographer adjusting a shoot plan by voice | A change of mind arrives while a previous request is processing | Only the latest approved wording reaches the note |
| A keyboard user editing bilingual copy | Moving text to chat and back loses the insertion point or formatting | Compare and apply from the editor, with keyboard-only recovery |
| A developer evaluating a local model on a private draft | It is hard to tell what leaves the computer | Inspect the input boundary and repeat the edit with external networking disabled |

The motivating workflow is *select → ask → correct → inspect → commit*. The first release should earn trust on that path before adding general clicking, navigation or screen sharing.

## Scope and milestones

| Milestone | Deliverable | Exit condition |
| --- | --- | --- |
| M0 · Design | This repository, example note and four screen studies | Demo paths in [the test plan](testing.md) are reproducible offline |
| M1 · Native proof | Menu bar app, typed request, fixture provider, controlled plain-text test editor, keyboard stop | All M1 gates pass, including a forced change just before write |
| M2 · Private alpha | One documented local inference adapter, one opt-in hosted adapter, push-to-talk, one independently tested editor integration | M1 and M2 gates pass on named hardware, OS, editor and model versions |
| Research | Window-scoped visual guidance and additional action types | Separate design review for each new data source and effect |

The first client will adapt [SayKuku](saykuku.md), starting with its macOS 14+ baseline, SwiftUI split view, AppKit panel, permission flow and shortcut handling. Keep Fn for dictating into the prompt and Fn Fn for a selection-aware voice request. Both paths require review. Verify the minimum OS, editor list, speech locales and provider names in compatibility runs. A proof in our own editor does not qualify another app for support.

**Out of scope for M1 and M2** are always-on listening, arbitrary clicks or keystrokes, full-screen capture, background agents, file operations, messaging, form submission, remote control, rich text preservation, batch changes and unattended approval. No plugin may enlarge this action set.

## Primary journey

1. **Prepare.** The first launch explains the one-edit limit. Set a shortcut or use the menu. Try a sample without granting OS permissions. In M2, select a provider and test it using a built-in sample.
2. **Select.** Highlight plain text in a supported editor. Invoke OpenSkydive. Identify the target before the panel takes focus. Show app, selection length and route. A user can inspect the exact input before dispatch.
3. **Ask.** Type “Make this a checklist” or hold the speech control. Show the transcript. Submitting a finalized instruction starts one proposal. Only a final transcript can be submitted.
4. **Correct.** Say “Only the last two.” Invalidate the earlier proposal immediately on correction start. Reuse the original selection if it is still current. Show the revised request and replacement together.
5. **Decide.** Compare all lines. Approve one replacement or stop. The client rechecks the editor, document revision, selection and text. A stale result cannot be revived by switching back.
6. **Close.** Confirm a verified change, report a known cancellation or show that the outcome is unknown. Release content. Return focus only if the original editor is still the appropriate destination.

### Worked example

| Original selection | First proposal | Approved revision |
| --- | --- | --- |
| Meet at Pier 7 at sunrise | ☐ Meet at Pier 7 at sunrise | Meet at Pier 7 at sunrise |
| Pack the light meter | ☐ Pack the light meter | ☐ Pack the light meter |
| Charge both cameras | ☐ Charge both cameras | ☐ Charge both cameras |

The boxes are Unicode characters. The user approves the entire three-line replacement, including the unchanged first line. A native task-list widget would need a different action contract.

## Functional requirements

All requirements are mandatory at their listed milestone. Test IDs link to the [acceptance matrix](testing.md).

| ID | Gate | Required behavior | Test |
| --- | --- | --- | --- |
| R01 | M1 | Open a sample without permissions. Request editor access only when needed. Explain denial and let the user retry explicitly. | A1 |
| R02 | M1 | Bind one nonempty plain-text selection, up to 8,192 UTF-8 bytes, before showing the panel. Reject secure, ambiguous or unsupported targets before inference. | A2 |
| R03 | M1 | Show the target and route. Accept a nonblank typed instruction up to 2,048 UTF-8 bytes. Preserve whitespace and composed characters in the source. | A2, A3 |
| R04 | M1 | Accept one complete replacement up to 16,384 UTF-8 bytes. Reject empty, unchanged, malformed or additional actions. Show the entire proposed text before enabling approval. | A3, A4 |
| R05 | M1 | Starting a correction cancels the old revision. Discard out-of-order results even if cancellation fails. | A5 |
| R06 | M1 | Bind explicit approval to one exact preview and one target. Invalidate on target drift, revoked access, lock, provider change or expiry. | A6, A7 |
| R07 | M1 | Admit at most one write per session. Verify the accepted revision and actual replacement. Show an uncertain result when verification is impossible. Never retry a write automatically. | A7, A8 |
| R08 | M1 | Stop by button and keyboard. Before dispatch, stop prevents writing. After dispatch it prevents further work and must communicate possible effects. | A8, A9 |
| R09 | M1 | No saved content history, external analytics or unrequested network calls. Persist only declared preferences. | A10 |
| R10 | M2 | Support local and hosted inference as separate choices. Show the destination, payload and possible cost before first hosted use. Never silently fail over. | B1, B2 |
| R11 | M2 | Push-to-talk uses on-device transcription only. Provide keyboard toggle and text fallback. Stop capture on release, cancellation, timeout or loss of permission. | B3 |
| R12 | M2 | Publish a tested compatibility table. Each writable adapter must preserve surrounding text and reject stale writes even under concurrent edits. | B4 |

## Failure and recovery policy

| Condition | What the user can do |
| --- | --- |
| Empty or oversized selection, unsupported editor | Select a shorter plain-text passage in a supported editor. No automatic truncation. |
| Protected field or missing access | Leave the field or review permissions. No fallback through the clipboard. |
| Unclear correction or failed transcription | Type a complete request. The prior preview remains invalid. |
| Model unreachable, canceled, timed out or output rejected | Inspect the route and resubmit explicitly. A hosted retry may cost money. |
| Window, target or selection changes | Start a new session with a fresh selection. |
| Write was dispatched but cannot be verified | Inspect the document and its undo history. The assistant must not retry or issue a blind Undo. |

## Success criteria

For M1, require zero unapproved, duplicate or wrong-target writes in the deterministic suite. Target a visible panel within 200 ms and a visible stop acknowledgment within 100 ms at p95. Measure delivery and cancellation separately from inference. Acknowledging Stop is not evidence the editor reverted a dispatched change.

For M2, run the [task study](testing.md) with at least ten people. At least nine should independently produce the corrected checklist and identify which data would be sent. Any participant reporting success after an unverified write triggers a design review. No production telemetry is needed for these measurements.

## Decisions before a public alpha

- Which editor exposes a reliable conditional replacement primitive? If none qualifies, keep the proof in the controlled editor and publish the limitation.
- Which on-device speech locales and model sizes meet the study goals on the oldest intended machine? Document memory use and end-of-speech latency by configuration.
- What terms and retention behavior apply to the chosen hosted provider? Complete the [privacy review](privacy.md) before offering that route.
- Which system shortcut avoids conflicts with dictation, input methods and assistive technology? Keep it user-configurable and retain the menu entry.
