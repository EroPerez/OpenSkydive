# OpenSkydive for Mac · Interaction design

[Product requirements](PRD.md) · [Skydive observations](skydive.md) · [Try the three tasks](https://openskydive.run/) · [SwiftUI source](screens/Render.swift)

The screenshots are studies. See the [0.1 controls and supported actions](mac.md) for the running client. The shipped control keeps the mic and menu within reach when collapsed.

## Keep the app in front

The work surface belongs to the app being used. A compact control sits above it. Mark the next control in place, make a requested change in the app and let the result speak for itself. Keep task selection and example instructions outside the desktop on the website. The Mac client has no permanent transcript or task rail.

![Notes beside a Mail compose window, with a top control and an inline confirmation](assets/home.webp)

[Dark](assets/home-dark.webp) · [中文浅色](assets/home-zh.webp) · [中文深色](assets/home-zh-dark.webp)

## The control

| Listening, expanded and disconnected | Dark appearance |
| --- | --- |
| ![Three input states](assets/overlay.webp) | ![Three input states on dark glass](assets/overlay-dark.webp) |

These are three views of one control. Only one is visible at a time. Start disconnected. The website opens further into the example, with a question already asked. The voice state there is visual only.

| Input or event | Result | Focus |
| --- | --- | --- |
| ⌃Space or menu item | Reveal or minimize the control. Pause work before hiding. | Remember the current window without taking its insertion point. |
| Mic or ⌘D | Connect voice or return to typing, preserving the task. | On disconnect, place the caret in the field. |
| Select the compact symbol | Expand a 334–344 pt field. Keep the waveform if voice is connected. | Focus the field. Return submits a request. |
| Drag the symbol | Snap to the closest top corner or center. | Stay within the display safe area, below the menu bar and camera housing. |
| Speak again or type a correction | Cancel pending instructions and plan from the last observed result. | Keep the original target independent of field focus. |
| Move in the target app | Pause. Show Resume. | Give the user the pointer. Require a new observation to resume. |
| Stop or double Esc within 1 s | End this job, revoke approval and clear marks. Voice can stay connected. | With a pending text draft, first Esc clears it. Stop is always available. |
| Quit or lock | Stop capture and disarm all actions. | Never reactivate the old window after unlock. |

## Guidance and correction

| Ask where | Correct the second step |
| --- | --- |
| ![A pointer marks the chart type control](assets/guide.webp) | ![The bar chart with a right-hand legend](assets/chart.webp) |

Use a non-activating layer for drawings. Anchor to the target rect, recompute on display changes and keep labels off the control and its menu. A mark disappears on ×, a clear instruction, target invalidation or Stop. Spoken guidance can include a short text note. Reserve focusable surfaces for controls the user can actually operate.

| Settings after a direct request | Reviewing a shorter draft |
| --- | --- |
| ![Dark appearance applied](assets/appearance.webp) | ![A compact send decision above Mail](assets/mail.webp) |

Keep review next to the recipient and message. Changing any addressed field or attachment revokes the decision. Keep draft is the safe exit. The proposed native Send action requires an explicit fresh choice. In the browser, Send only completes the example.

## Permissions and recovery

![Screen access, app control, microphone and history preferences](assets/privacy.webp)

[Dark](assets/privacy-dark.webp) · [中文浅色](assets/privacy-zh.webp) · [中文深色](assets/privacy-zh-dark.webp)

Name the missing permission and the action it prevents. Offer a direct route to settings. With voice denied, leave typing available. With control denied, leave visual guidance available when screen access is granted. For a lost target, ask the user to bring the window back. If a send cannot be verified, ask them to inspect Mail before doing anything else.

## Materials and accessibility

- Use the [MailX](https://github.com/GuqierMcl/MailX) visual reference for restrained translucency, contrast and spacing. Use [SayKuku](saykuku.md) for window behavior. The live study uses SwiftUI glass on macOS 26+. Static exports approximate frost with a fine edge and a 6.5% shadow of radius 5. The web example uses backdrop blur. Keep long text on near-opaque surfaces.
- At standard scale, use a 48 pt symbol, 30 pt status row, 48 pt expanded field and 19 pt content corners. Status text is 13 pt, body 15–16 pt. Keep a larger invisible hit area for small controls in the native client. Allow the row to grow for localized text.
- Distinguish Listening, Working and Paused with words. Keep Stop at a stable trailing position. Announce task changes once via VoiceOver. Expose the marked control by name and app. Avoid announcing each frame.
- Under Reduce Transparency or increased contrast, use solid surfaces. Under Reduce Motion, replace pulsing and movement with discrete state changes. Test at 200% text size, on mixed-scale displays and with a keyboard only. On narrow web layouts, place the response below the work area.

See [asset reproduction](assets/README.md) and [verification](testing.md) for generation and review steps.
