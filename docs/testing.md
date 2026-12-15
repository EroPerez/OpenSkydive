# OpenSkydive verification plan

[PRD](PRD.md) · [Architecture](architecture.md) · [Preview sources](assets/README.md)

## Browser checks

Open [index.html](index.html) locally with networking disabled. Reload between independent cases. Use the suggestions below the desktop or expand the icon and enter the quoted English commands. No browser permission or sign-in is required.

| Case | Steps | Expected |
| --- | --- | --- |
| Guidance | Open Edit a chart. Clear with ×, show again, type “clear”. | Only the annotation disappears. The line chart stays intact. |
| Revision | Set Deliberate. Request bars with legend below, then type “right” before the wait ends. Wait six seconds. | Bars remain and the legend stays right. No late move below. |
| Completion | Repeat with Fast and wait two seconds. | Legend settles below. Try moving it right and back. |
| Takeover | During a change move into the app or choose Take over. Wait, then Resume. | Paused work stays still until resumed. Stop while paused also cancels the pending step. |
| Input | Drag the icon to a corner. Expand, disconnect with the waveform and reconnect with the mic. Try ⌘D and ⌃Space if the OS allows. | The anchor and task survive mode changes. Minimize pauses active work. |
| Stop | During a change press Stop or Esc twice in a second outside the text draft. | No pending action runs. Listening stays available. An unsent input draft consumes the first Esc. |
| Appearance | From light appearance choose Find dark mode, then Turn on dark mode. Switch back. | Guidance alone leaves appearance intact. Only the page scene changes. |
| Mail | Draft in Mail, choose Just the time and gear. Wait six seconds. Try Keep draft. Repeat with Send. | Shot list stays removed. The two choices end review without a network request. |
| Isolation | Switch tasks before a timer fires or minimize during review. | No stale action or send choice leaks across tasks. |
| Layout | Check 320, 390, 768 and 1120 px, light and dark, keyboard, reduced motion and high contrast. | No horizontal scrolling. Labels and choices remain readable and focus is visible. |

## Theme and pageviews

Start once with a light system preference and once with dark. Check the header, status icon, input and work window. While the chart changes, switch system appearance. The pending step should still complete. An explicit Light or Dark choice overrides system changes inside the desktop until System is selected again.

On the hosted page, allow analytics and verify one pageview for the OpenSkydive site. Check that a query string and hash are omitted. Typing, changing tasks and reviewing the draft should add no content events. Only HTTPS pages on `openskydive.run` and `www.openskydive.run` may load the tracker. Verify that local files, localhost and preview hosts skip it.

## Native checks available now

Run `swift test` and [package the Mac app](mac.md). Tests use a synthetic desktop, delayed model replies, simulated partial speech and an isolated random Keychain service. They cover request framing, bounds, action restrictions, correction and takeover, access revocation, failed receipts, checkpoint resume, text review, draft revision and offline chart timing.

1. In a new build, use offline practice without granting permissions. Check the highlighted picker. Request bars and immediately redirect the legend to the right. Wait six seconds. Repeat and move into the plot to pause. Resume or stop with double Esc.
2. Verify that the wing focuses a text field and Return submits. Try a shortcut conflict, custom model ID, unavailable screen access and denied voice. Confirm the text field remains usable.
3. With an authorized key, test the app icon first. In a clean account grant screen access and check that a question points without changing state. Grant Accessibility for a follow-up. Move the window before dispatch. Try a real scroll, an insertion in an empty test document and an email preview using example.com. Do not send.
4. Set a one-request checkpoint and start a multi-step action. Check that the next observation waits for Resume. Interrupt with text and speech separately. Lock, hide and quit while the assistant is working and check macOS capture indicators.

5. Enable Guide only. Try an explicit app switch, a press and a draft. Verify that no app opens and no approval appears. Turn it off while waiting for a response. Verify that the old request cannot act. Exclude a test app, restart and check that a request in that app does not increment the request count.
6. Return from System Settings and check the permission indicators. Enable hold-to-talk. Tap once, then hold through a two-second speech pause. Check for exactly one submission after release. Repeat with Stop, a target switch, release during permission setup and a sleep event. Verify that none of these submit and that microphone capture stops.

## Native release gates

These tests are planned for the Mac runtime. A rendered study does not pass a runtime gate.

- **M1** — Use an isolated test app. Verify onboarding, configurable shortcuts, manual permission denial and revocation, screen capture exclusion, click-through marks, mixed display scales, keyboard navigation and VoiceOver. Move or replace a target between observation and dispatch. Assert no stale action. Check alongside SayKuku using separate test stores.
- **M2** — Inject out-of-order transcripts, duplicate callbacks, stopped streams, focus changes and a slow provider. Correct a chart mid-step. Verify that voice disconnect stops audio while task Stop alone preserves connection. Test planned and unplanned app switches. Change recipient, account, body and attachments during review. Race two approvals and lose a receipt. Assert at most one send in an isolated mailbox, no automatic retry and no real addresses.
- **M3** — Test slow and fast pacing, route changes, budget pause, offline behavior, lock, quit, memory reset and denied credentials. Inspect files, diagnostics and requests with unique synthetic markers. Confirm no archived media or silent provider changes. Report latency and completion results against [PRD targets](PRD.md).

Record commit, OS, hardware, display scale, app version, language, provider, input mode and reproducible steps. Redact content. Block release for stale effects, unintended disclosure, silent capture, duplicate sends or an inaccessible stop control.
