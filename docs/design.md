# OpenSkydive interaction and visual design

[Requirements](PRD.md) · [Interactive study](https://ullrai.github.io/OpenSkydive/) · [State and data model](architecture.md)

## Native Mac design previews

These are 2× renders of the [editable SwiftUI studies](screens/Render.swift). They show the planned [SayKuku adaptation](saykuku.md). They do not require or demonstrate a working model, system permissions or a running desktop agent.

### Quick Start

![OpenSkydive Quick Start with a skydiver, two gesture cards and an editable practice area](assets/home.png)

Keep SayKuku’s sidebar, two shortcut cards and safe practice area. Hold **Fn** to dictate into the instruction field. **Fn Fn** starts a voice request bound to the current selection. Both routes end in review. Keyboard users can type the same instruction directly. The dashboard sample always runs against fictional text.

### Privacy

![OpenSkydive Privacy showing the allowed fields and the selected model route](assets/privacy.png)

Show exactly which fields reach the model. Keep the route visible separately. An excluded source has no switch that could accidentally enable it. The header and rows here represent the proposed local configuration. A hosted configuration must name the provider before sending.

[中文首页](assets/home-zh.png) · [中文隐私设置](assets/privacy-zh.png) · [Render instructions](assets/README.md)

## Browser prototype screenshots

The following frames come from the [interactive prototype](https://ullrai.github.io/OpenSkydive/). Notebook is a fictional editor. Its window, selection and controls are part of the example.

### 1. Compare the proposal

![A selected note next to a panel proposing three checkbox lines](assets/review.webp)

The original stays visible. The panel names the source and shows the user’s request above the exact replacement. The orange action changes the note. The secondary action revises the proposal. Stop remains in the upper right.

### 2. Correct the request

![The updated preview leaves the meeting time untouched and checks only the equipment lines](assets/revision.webp)

Choose **Only the last two**. Nothing in the original changes. The example offers **All three lines** to reverse the correction. The native design uses an editable prompt and push-to-talk in the same location. Starting either must disable the old approval immediately.

### 3. Apply once

![The sample note now has two checkbox characters and the panel reports a completed edit](assets/applied.webp)

The editor is the primary evidence. In a native integration the panel can say **Edit applied** only after read-back. The demo’s **Try again** resets a fictional document. Native sessions must never reset user documents.

### 4. Switch windows before applying

![Window changed alert with no remaining Apply button](assets/blocked.webp)

**Simulate window switch** invalidates the preview. Switching back must not re-enable it. The simulator’s bottom strip is a test control and has no equivalent in the Mac panel.

## Proposed Mac surfaces

| Surface | Content and interaction |
| --- | --- |
| Menu bar | Open, Stop current task, Settings and Quit. Show a text equivalent of idle, listening and working states to assistive technology. |
| Setup | Try a sample first. Configure a shortcut, then choose local or hosted inference. Show required access when the user reaches that feature. |
| Request panel | Target name, selection count, active provider and input preview above the prompt. A hold control and a toggle share the same capture state. |
| Review | Full proposed output with line breaks preserved, show original on demand, revise, stop and explicit Apply. Long text scrolls independently above a fixed action row. |
| Settings | Shortcut, speech language, model route, test with sample, forget key and a permission checklist. Changing route ends the active session. |
| Result | Short factual status with next step. No retained transcript in the menu or notification center. |

### Panel construction

```text
┌─────────────────────────────────────────────────┐
│ OpenSkydive                            Stop    Esc │
│ Editor · 3 lines · Local              See input │
│                                                 │
│ Make this a checklist.                   Speak  │
│ ─────────────────────────────────────────────── │
│ Proposed replacement              Show original │
│ Meet at Pier 7 at sunrise                       │
│ ☐ Pack the light meter                          │
│ ☐ Charge both cameras                           │
│                                                 │
│          Revise                     Apply edit  │
└─────────────────────────────────────────────────┘
```

Prefer the side of the selection with more free space on the active display. Keep a 16 pt inset from the usable screen edges and avoid covering the insertion point. Start at 420 pt wide, constrain to 340–560 pt when space permits, and wrap labels before reducing text size. If neither side fits, let the user move the panel and expose the source in a comparison view. Never change the bound editor when dragging the panel across displays.

### State-specific copy

| State | Main message | Action and focus |
| --- | --- | --- |
| No target | “Select some text in a supported editor.” | Show supported editors, then close |
| Permission denied | “OpenSkydive needs editor access to read your selection.” | Review access or cancel |
| Hosted disclosure | “Send this selection and instruction to {provider}?” | Show payload and destination, then Send or cancel |
| Listening | “Listening on this Mac” plus live transcript | Stop recording, visible timer, switch to typing |
| Proposing | “Preparing an edit…” | Stop or correct. No Apply. |
| Reviewing | Latest instruction above replacement | Focus summary, then Revise and Apply |
| Stale | “The selection changed. Start again.” | Clear proposal and return to the editor if appropriate |
| Canceled before dispatch | “Stopped. No changes made.” | Dismiss |
| Unverified after dispatch | “The edit may have happened. Check the document.” | Dismiss. No retry action. |

## Visual language

Use the [skydiver artwork](assets/README.md) for identification. The editor stays warm and quiet. The dark panel separates the proposed output from the source. Reserve the bright orange fill for the primary action. Pair every state color with a word or shape.

| Token | Value | Use |
| --- | --- | --- |
| Ink | `#0A1536` | Panel surface |
| Paper | `#FFFDF6` | Example document |
| Selection | `#D1E1FF` | Original text highlight |
| Context | `#B7CBFF` | Scope on ink |
| Action | `#FF7046` with `#130E15` | Apply or restart the simulation |
| Focus | `#FFBE73` | Visible keyboard outline on dark surfaces |

Use system type for controls, 14–17 pt body copy, a 22–24 pt request heading and 44 pt primary hit targets. The sample document uses a serif headline. Keep the 8 pt spacing rhythm, 16–24 pt container insets and rounded 12 pt control corners. Fall back to opaque surfaces under reduced transparency.

## Keyboard, speech and accessibility

- Tab order follows the panel. Announce scope, state and new result once, without reading each partial transcript. Provide a way to review the entire text with VoiceOver.
- A single Esc inside the panel stops the session. Support a configurable global stop control while active. During input method composition, leave text-editing keys to the input method and keep Stop reachable.
- Return in the prompt submits the instruction. Return must never accept a newly arrived preview. Approval requires deliberate activation of the focused Apply control.
- A push-to-talk release ends recording. Provide a start/stop toggle for anyone who cannot hold a key. Recording always has a visible indicator and a hard time limit.
- Support increased contrast, larger text, reduced motion and keyboard-only use. Use symbols plus speech labels for checkbox characters. Show invisible directional controls explicitly in review.
- Test long translations, right-to-left text, mixed scripts, emoji sequences, multiple displays and editor focus changes. The four README translations do not imply shipped UI or speech locale support.
