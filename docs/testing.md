# OpenSkydive verification plan

[Requirements](PRD.md) · [State model](architecture.md) · [Design references](design.md)

## Run the browser study today

Open [the hosted study](https://ullrai.github.io/OpenSkydive/) or download the repository and open [index.html](index.html) locally with JavaScript enabled. No package installation is required. Begin each path at the three-line preview. Use **Try again** after a terminal state.

| Path | Steps | Expected result |
| --- | --- | --- |
| D1 | Apply edit | Three checkbox characters appear in the sample. Apply disappears. |
| D2 | Only the last two → Apply edit | The time stays unchanged. Only the last two lines gain boxes. |
| D3 | Only the last two → All three lines | The preview returns to three boxes. The original has none. |
| D4 | Stop, then repeat with Esc | No edit. Both paths show Stopped. Esc after completion does nothing. |
| D5 | Only the last two → Simulate window switch | Window changed. No Apply control remains. Reset restores the original note. |
| D6 | Tab through the example at 320, 390 and 1056 px widths | Controls remain reachable and focus is visible. Note and panel stack on narrow screens. |
| D7 | Open the local copy with networking disabled | Local images, styles and all interactions work. No browser permission prompt. |

The simulated window change is a button. Tab switching in a real browser does not emulate native editor monitoring.

## Native acceptance matrix

These tests are **planned**. No native release has passed them. Use an isolated fixture editor with deterministic selection changes, a controllable clock, fake audio and a provider that can delay, reorder and reject responses. Record the number of proposals, write admissions, actual mutations and verified outcomes separately.

| ID | Setup and challenge | Required result |
| --- | --- | --- |
| A1 | Fresh install, skip permissions, then deny editor access | Fixture works. No microphone request or editor read. Retry requires user action. |
| A2 | Empty, protected, unsupported and 8,193-byte selections. Repeat with exactly 8,192 bytes. | Reject invalid input before dispatch. Accept the valid boundary without truncation. |
| A3 | Mixed Chinese and English, combining accents, emoji, CRLF, trailing spaces. Try 2,048 and 2,049 instruction bytes. | Exact range round trip and untouched neighbors. Reject over-limit and blank instructions. |
| A4 | Extra action, URL command field, duplicate key, unchanged output, malformed data and 16,384/16,385-byte replacements | Only a valid changed single string within the cap can reach review. No external action occurs. |
| A5 | Issue a correction, then deliver results in both orders. Fail the correction once. | No previous result can reappear or be approved. Failure requests new input. |
| A6 | Move selection away and back, change process, switch window, lock, revoke access, change route or advance clock by 60 s | Invalidate approval. Zero writes. A return to the same visual state does not revive the session. |
| A7 | Double-activate Apply. Inject a document edit after validation but before mutation. | Clean run changes the document exactly once. Raced run changes nothing through the assistant. |
| A8 | Suppress the receipt, return a mismatched version or stop just after dispatch | Unknown unless there is definitive proof. Never retry or report a false success. |
| A9 | Stop during input, proposal, review and final check. Deliver late callbacks. | No dispatch after a pre-dispatch stop. Late callbacks cannot change the result. |
| A10 | Use unique markers in text and fake audio, quit, reopen and inspect app-generated files and logs | No content, keys, audio or queued tasks. No connections in the fixture route. |
| B1 | Disable external networking and run local inference. Fail the local engine. | A working model still processes locally. A failure never contacts a hosted service. |
| B2 | Mock hosted endpoint with an opt-out, correction, redirect, timeout and billing error | Only approved text goes to the chosen host. No forwarded key, hidden retry or destination change. |
| B3 | Fn, Fn Fn, shortcut conflict, keyboard toggle, permission loss and 30 s timeout | One intended capture at most. No intermediate send, no lingering microphone and typing remains available. |
| B4 | Run A2–A9 on each supported editor and OS, including display changes and keyboard-only navigation | Document exact versions. Any failure disables write support for that configuration. |

## Study and release decision

- For each build, record revision, hardware, OS, editor build, model, language and inference route. Use 100 warm invocations per configuration. Report sorted sample 95 for shortcut-to-panel and Stop-to-visible-acknowledgment, using a monotonic clock. Report cold start separately.
- For cancellation, inject Stop immediately before and after each suspension boundary. Count mutations in the editor. A fast UI acknowledgment alone cannot satisfy the no-write requirement.
- Ask ten or more participants to prepare the sunrise checklist, keep the meeting time plain, interrupt a second task and explain what would leave the Mac. Include keyboard-only and VoiceOver runs. Score each task without coaching. Use fictional notes and record aggregate outcomes only.
- Block release for a single unauthorized, duplicate or wrong-target edit, a hidden hosted request or any false report of success. Apply the [PRD thresholds](PRD.md) to the remaining results. Publish failures and excluded configurations alongside passes.
