// Editable Mac studies. Use --preview for the live material or pass a directory for PNG exports.
import AppKit
import SwiftUI

private enum Screen: String, CaseIterable {
    case home, privacy, overlay
}

private struct Study: View {
    let screen: Screen
    let chinese: Bool
    let wallpaper: NSImage
    let harbor: NSImage
    let icon: NSImage
    let darkIcon: NSImage
    let live: Bool
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var opaque

    private var dark: Bool { scheme == .dark }
    private var paper: Color { dark ? Color(white: 0.095) : .white }
    private var ink: Color { dark ? Color(white: 0.96) : Color(white: 0.10) }
    private var accent: Color { dark ? Color(red: 0.4, green: 0.68, blue: 1) : Color(red: 0, green: 0.38, blue: 0.92) }
    private func t(_ english: String, _ zh: String) -> String { chinese ? zh : english }

    // The backdrop is part of the study, so exports don't need screen access.
    var desktop: some View {
        Image(nsImage: wallpaper).resizable().scaledToFill()
            .frame(width: 1120, height: 692).clipped()
            .overlay(.black.opacity(dark ? 0.38 : 0))
    }

    // ImageRenderer omits live glass. Keep the same content and approximate the frost for export.
    @ViewBuilder func glass(radius: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        if opaque {
            content().background(paper, in: shape)
        } else if #available(macOS 26, *), live {
            content().glassEffect(.regular, in: shape)
        } else {
            content()
                .background {
                    shape.fill(paper.opacity(dark ? 0.64 : 0.57))
                        .shadow(color: .black.opacity(0.065), radius: 5, y: 2)
                }
                .overlay(shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.8), .white.opacity(0.12), .white.opacity(0.45)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
        }
    }

    var lights: some View {
        HStack(spacing: 8) {
            ForEach([Color.red, .yellow, .green], id: \.self) { color in
                Circle().fill(color.gradient).frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.black.opacity(0.1), lineWidth: 0.6))
            }
        }
    }

    var orb: some View {
        ZStack {
            Image(nsImage: dark ? darkIcon : icon).resizable().interpolation(.high).clipShape(Circle())
            Circle().fill(
                RadialGradient(colors: [.clear, .white.opacity(0.32)], center: .center, startRadius: 18, endRadius: 26))
            Circle().strokeBorder(.white.opacity(0.65), lineWidth: 1)
        }.frame(width: 48, height: 48)
    }

    var session: some View {
        VStack(spacing: 4) {
            orb
            glass(radius: 18) {
                HStack(spacing: 7) {
                    Text(t("Listening", "聆听中")).font(.system(size: 13, weight: .medium))
                    Image(systemName: "stop.circle.fill").font(.system(size: 18))
                }.padding(.leading, 11).padding(.trailing, 6).frame(height: 30)
            }
        }
    }

    var controls: some View {
        VStack(spacing: 52) {
            session
            glass(radius: 25) {
                HStack {
                    Text(t("Talk or type", "说话或输入")).opacity(0.74)
                    Spacer()
                    Image(systemName: "waveform").foregroundStyle(accent)
                    Image(systemName: "stop.circle.fill").font(.system(size: 23))
                }.padding(.horizontal, 16).frame(width: 334, height: 48)
            }
            glass(radius: 24) {
                HStack {
                    Text(t("Control computer", "操作你的 Mac")).opacity(0.74)
                    Spacer()
                    Image(systemName: "mic")
                }.padding(.horizontal, 18).frame(width: 334, height: 48)
            }
        }.font(.system(size: 16, weight: .medium))
    }

    var lines: [String] {
        [t("Meet at Pier 7 at sunrise", "日出时在 7 号码头集合"),
         t("Pack the light meter", "带上测光表"),
         t("Charge both cameras", "给两台相机充电")]
    }

    var note: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                lights
                Image(systemName: "sidebar.left")
                Text(t("Notes", "备忘录")).fontWeight(.semibold)
                Spacer()
                Image(systemName: "arrow.counterclockwise")
                Image(systemName: "ellipsis.circle")
            }.padding(.horizontal, 18).frame(height: 50)
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Harbor shoot", "码头日出拍摄")).font(.system(size: 27, weight: .bold))
                Image(nsImage: harbor).resizable().scaledToFill()
                    .frame(height: 150).clipShape(RoundedRectangle(cornerRadius: 11))
                Text(t("Shot list", "拍摄计划")).font(.system(size: 17, weight: .semibold))
                Text(t("Start with a wide shot of the pier. Move closer for the reflections when the sun clears the ridge.",
                       "先拍一张码头全景。等太阳升过山脊，走近一点，拍水面上的倒影。"))
                    .lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                Text(t("Before we leave", "出发前")).font(.system(size: 17, weight: .semibold)).padding(.top, 4)
                VStack(alignment: .leading, spacing: 1) {
                    ForEach(lines, id: \.self) { line in
                        Text(line).padding(.horizontal, 3).frame(height: 23)
                            .background(accent.opacity(dark ? 0.42 : 0.18))
                    }
                }
            }.font(.system(size: 15)).padding(.horizontal, 26).padding(.top, 12)
            Spacer()
            Label(t("3 lines selected", "已选中 3 行"), systemImage: "selection.pin.in.out")
                .font(.system(size: 12)).opacity(0.68).padding(20)
        }
    }

    var mail: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 20) {
                lights
                Spacer()
                Image(systemName: "paperplane.fill").foregroundStyle(accent)
                Image(systemName: "paperclip")
                Text("Aa").font(.system(size: 15, weight: .medium))
                Image(systemName: "ellipsis.circle")
            }
            .overlay(Text(t("New Message", "新邮件")).fontWeight(.semibold))
            .padding(.bottom, 10)
            HStack {
                Text(t("To", "收件人")).opacity(0.65)
                Text(t("Maya Chen", "小夏")).padding(.vertical, 3).padding(.horizontal, 9)
                    .background(accent.opacity(0.16), in: Capsule())
            }
            Divider()
            HStack {
                Text(t("Subject", "主题")).opacity(0.65)
                Text(t("Harbor shoot", "码头日出拍摄"))
            }
            Divider()
            Text(t("Hi Maya,\n\nSee you at Pier 7 at sunrise. Please bring the light meter and both cameras, fully charged.\n\nThanks,\nAlex",
                   "小夏，早！\n\n日出时在 7 号码头见。请带上测光表，记得把两台相机都充好电。\n\n明早见！\n阿哲"))
                .font(.system(size: 16)).lineSpacing(5).fixedSize(horizontal: false, vertical: true)
            Spacer()
        }.padding(22)
    }

    var review: some View {
        glass(radius: 23) {
            HStack(spacing: 14) {
                Text(t("Send to Maya?", "发送给小夏？")).fontWeight(.medium)
                Text(t("Keep draft", "保留草稿"))
                Text(t("Send", "发送")).foregroundStyle(.white)
                    .padding(.horizontal, 15).frame(height: 30).background(Color.blue.gradient, in: Capsule())
            }.padding(.leading, 18).padding(.trailing, 8).frame(height: 46)
        }
    }

    var handoff: some View {
        ZStack(alignment: .top) {
            desktop
            glass(radius: 19) {
                note.frame(width: 486, height: 548)
                    .background(paper.opacity(0.88), in: RoundedRectangle(cornerRadius: 19))
            }.offset(x: -254, y: 111)
            glass(radius: 19) {
                mail.frame(width: 510, height: 392)
                    .background(paper.opacity(0.93), in: RoundedRectangle(cornerRadius: 19))
            }.offset(x: 220, y: 188)
            review.offset(x: 308, y: 120)
            Image(systemName: "cursorarrow").font(.system(size: 23, weight: .bold))
                .foregroundStyle(.blue).offset(x: 336, y: 230)
            session.padding(.top, 16)
        }
    }

    func row(_ symbol: String, _ title: String, _ detail: String, _ status: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).font(.system(size: 17)).frame(width: 24).foregroundStyle(accent)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).fontWeight(.medium)
                Text(detail).font(.system(size: 13)).opacity(0.7)
            }
            Spacer()
            Text(status).opacity(0.75)
        }.padding(.horizontal, 16).frame(height: 72)
    }

    var settings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "hand.raised.fill").font(.system(size: 34)).foregroundStyle(accent)
            Text(t("Privacy", "隐私")).font(.system(size: 26, weight: .bold))
            Text(t("Session permissions", "会话权限")).fontWeight(.semibold).padding(.top, 14)
            VStack(spacing: 0) {
                row("rectangle.on.rectangle", t("Screen recording", "屏幕录制"), t("See what’s visible while a session is active.", "仅在会话期间查看屏幕上的可见内容。"), t("Allowed", "已允许"))
                Divider()
                row("cursorarrow", t("Accessibility", "辅助功能"), t("Click, type and navigate between apps.", "点击、键入和切换应用。"), t("Allowed", "已允许"))
                Divider()
                row("mic", t("Microphone", "麦克风"), t("Listen in Voice mode. Mute to stop audio.", "在语音模式下聆听，静音后停止采集。"), t("Muted", "已静音"))
            }.background(ink.opacity(0.04), in: RoundedRectangle(cornerRadius: 13))
            Text(t("Session data", "会话数据")).fontWeight(.semibold).padding(.top, 12)
            row("lock", t("Audio and screen history", "音频与屏幕历史"), t("OpenSkydive does not archive recordings.", "OpenSkydive 不保存录音或录屏。"), t("Off", "关闭"))
                .background(ink.opacity(0.04), in: RoundedRectangle(cornerRadius: 13))
        }.frame(width: 634).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var body: some View {
        Group {
            switch screen {
            case .home:
                handoff
            case .privacy:
                ZStack {
                    desktop
                    glass(radius: 22) {
                        settings.frame(width: 740, height: 576)
                            .background(paper.opacity(0.86), in: RoundedRectangle(cornerRadius: 22))
                            .overlay(alignment: .topLeading) { lights.padding(18) }
                    }
                }
            case .overlay:
                ZStack {
                    desktop
                    controls
                }.frame(width: 500, height: 410).clipped()
            }
        }
        .font(.system(size: 14)).foregroundStyle(ink)
    }
}

@main
final class Render: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    @MainActor static func main() throws {
        let directory = URL(fileURLWithPath: "docs/assets", isDirectory: true)
        let wallpaper = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("ridge.webp")))!
        let harbor = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("harbor.webp")))!
        let icon = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("icon.webp")))!
        let darkIcon = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("icon-dark.webp")))!
        let options = CommandLine.arguments
        let live = options.contains("--preview")

        func study(_ screen: Screen, chinese: Bool) -> some View {
            Study(screen: screen, chinese: chinese, wallpaper: wallpaper, harbor: harbor, icon: icon, darkIcon: darkIcon, live: live)
        }

        if live {
            let app = NSApplication.shared
            let screen = Screen.allCases.first { options.contains("--" + $0.rawValue) } ?? .home
            let view = study(screen, chinese: options.contains("--zh"))
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            if options.contains("--dark") { window.appearance = NSAppearance(named: .darkAqua) }
            if options.contains("--light") { window.appearance = NSAppearance(named: .aqua) }
            let delegate = Render()
            app.delegate = delegate
            window.title = "OpenSkydive · Design preview"
            window.center()
            window.makeKeyAndOrderFront(nil)
            withExtendedLifetime(delegate) { app.run() }
            return
        }

        guard options.count == 2 else {
            print("Usage: render <output-directory> or render --preview [--privacy|--overlay] [--zh] [--light|--dark]")
            return
        }
        for chinese in [false, true] {
            for screen in Screen.allCases {
                for dark in [false, true] {
                    let view = study(screen, chinese: chinese)
                        .environment(\.colorScheme, dark ? .dark : .light)
                    let renderer = ImageRenderer(content: view)
                    renderer.scale = 2
                    let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
                    let name = screen.rawValue + (chinese ? "-zh" : "") + (dark ? "-dark" : "") + ".png"
                    try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: options[1], isDirectory: true).appendingPathComponent(name))
                }
            }
        }
    }
}
