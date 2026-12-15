// Static SwiftUI studies for the SayKuku-based Mac client. Run from the repository root.
import AppKit
import SwiftUI

private let ink = Color(red: 0.04, green: 0.08, blue: 0.21)
private let blue = Color(red: 0.04, green: 0.18, blue: 0.70)
private let orange = Color(red: 1, green: 0.44, blue: 0.27)
private let canvas = Color(red: 0.96, green: 0.97, blue: 0.99)

private extension View {
    func card() -> some View {
        padding(20)
            .background(.white, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(ink.opacity(0.09)))
    }
}

private struct Study: View {
    let chinese: Bool
    let privacy: Bool
    let icon: NSImage
    let sky: NSImage

    func copy(_ en: String, _ zh: String) -> String { chinese ? zh : en }

    var sidebar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                ForEach([Color.red, .yellow, .green], id: \.self) { color in
                    Circle().fill(color).frame(width: 12, height: 12)
                }
            }.padding(.leading, 10)
            HStack(spacing: 10) {
                Image(nsImage: icon).resizable().frame(width: 38, height: 38)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Text("OpenSkydive").font(.system(size: 18, weight: .bold))
            }.padding(.vertical, 26).padding(.leading, 6)
            item("house.fill", copy("Home", "首页"), selected: !privacy)
            item("command", copy("Shortcuts", "快捷键"))
            item("cpu", copy("Models", "模型"))
            Spacer()
            Divider()
            item("gearshape", copy("Settings", "设置"), selected: privacy)
        }
        .padding(.horizontal, 14).padding(.vertical, 20)
        .frame(width: 210)
        .background(blue.opacity(0.045))
    }

    func item(_ symbol: String, _ name: String, selected: Bool = false) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).frame(width: 20)
            Text(name).fontWeight(.medium)
            Spacer()
        }
        .foregroundStyle(selected ? blue : ink.opacity(0.8))
        .padding(12)
        .background(blue.opacity(selected ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 11))
    }

    var hero: some View {
        ZStack(alignment: .leading) {
            blue
            Image(nsImage: sky).resizable().scaledToFill().frame(width: 780, height: 152)
                .frame(width: 338, height: 152, alignment: .trailing).clipped()
                .mask(LinearGradient(colors: [.clear, .black, .black, .black, .black], startPoint: .leading, endPoint: .trailing))
                .frame(maxWidth: .infinity, alignment: .trailing)
            VStack(alignment: .leading, spacing: 9) {
                Text(copy("Quick Start", "快速开始")).font(.system(size: 32, weight: .bold))
                Text(copy("Select text. Ask for an edit. Review it here.", "选中文字，说出要求，确认后再修改。"))
            }.padding(26).foregroundStyle(.white)
        }.frame(height: 152).clipShape(RoundedRectangle(cornerRadius: 20))
    }

    func gesture(_ key: String, _ symbol: String, _ name: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Image(systemName: symbol).font(.title2).foregroundStyle(blue)
                    .frame(width: 38, height: 38).background(blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
                Spacer()
                Text(key).font(.system(size: 13, weight: .semibold)).padding(.horizontal, 10).padding(.vertical, 5)
                    .background(canvas, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(ink.opacity(0.15)))
            }
            Text(name).font(.system(size: 18, weight: .semibold))
            Text(detail).foregroundStyle(ink.opacity(0.7)).font(.system(size: 14))
        }.frame(maxWidth: .infinity, alignment: .leading).card()
    }

    var home: some View {
        VStack(spacing: 18) {
            hero
            HStack(spacing: 16) {
                gesture("Fn", "mic.fill", copy("Voice Input", "语音输入"),
                        copy("Hold to dictate an instruction.", "按住说话，松开后核对指令。"))
                gesture("Fn Fn", "waveform", copy("Voice Agent", "语音助手"),
                        copy("Ask for changes to your selection.", "连按两次，说出要怎么改。"))
            }
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(copy("Try it here", "试写区")).font(.system(size: 18, weight: .semibold))
                    Spacer()
                    Label(copy("Sample note", "示例笔记"), systemImage: "doc.plaintext").foregroundStyle(blue)
                }
                Text(copy("Meet at Pier 7 at sunrise\nPack the light meter\nCharge both cameras",
                          "日出时在 7 号码头集合\n带上测光表\n给两台相机充电"))
                    .lineSpacing(5).padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(canvas, in: RoundedRectangle(cornerRadius: 10))
                HStack {
                    Text(copy("Make the last two lines a checklist.", "把最后两行改成待办清单。"))
                    Spacer()
                    Text(copy("Preview edit", "预览修改")).fontWeight(.semibold)
                        .padding(.horizontal, 20).frame(height: 44).background(orange, in: Capsule())
                }
            }.card()
            Label(copy("Practice uses sample data on this Mac.", "练习仅使用本机示例数据。"), systemImage: "lock.fill")
                .foregroundStyle(ink.opacity(0.7)).font(.system(size: 13))
        }
    }

    func row(_ symbol: String, _ title: String, _ detail: String, _ status: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol).font(.title2).frame(width: 28).foregroundStyle(blue)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).fontWeight(.semibold)
                Text(detail).font(.system(size: 14)).foregroundStyle(ink.opacity(0.7))
            }
            Spacer()
            Text(status).foregroundStyle(blue).fontWeight(.medium)
        }.padding(.vertical, 12)
    }

    var settings: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text(copy("Settings", "设置")).font(.system(size: 28, weight: .bold))
            HStack {
                ForEach([copy("General", "通用"), copy("Voice", "语音"), copy("Models", "模型"), copy("Privacy", "隐私")], id: \.self) { label in
                    Text(label).frame(maxWidth: .infinity).padding(8)
                        .background(label == copy("Privacy", "隐私") ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 8))
                }
            }.padding(4).background(ink.opacity(0.07), in: RoundedRectangle(cornerRadius: 11))
            Text(copy("What the model receives", "模型可以看到什么")).font(.system(size: 19, weight: .semibold))
            VStack(spacing: 0) {
                row("text.cursor", copy("Selected text", "选中文字"), copy("Only the passage you highlight.", "仅限你在编辑器中选中的段落。"), copy("Included", "包含"))
                Divider()
                row("mic", copy("Instruction", "操作指令"), copy("Typed text or a transcript. Audio stays on this Mac.", "键入的文字或语音转写结果，音频保留在本机。"), copy("Included", "包含"))
                Divider()
                row("macwindow", copy("Screen and clipboard", "屏幕和剪贴板"), copy("Window titles and URLs are also excluded.", "窗口标题和网址也不会发送给模型。"), copy("Excluded", "排除"))
            }.card()
            Text(copy("Where it goes", "处理位置")).font(.system(size: 19, weight: .semibold))
            row("desktopcomputer", copy("Local model", "本地模型"), copy("Hosted processing requires separate consent.", "切换到云端处理前需单独确认。"), copy("On this Mac", "本机处理")).card()
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            Group { if privacy { settings } else { home } }
                .padding(32).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .font(.system(size: 15)).foregroundStyle(ink)
        .frame(width: 1000, height: 680)
        .background(canvas).clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

@main
struct Render {
    @MainActor static func main() throws {
        let directory = URL(fileURLWithPath: "docs/assets", isDirectory: true)
        let icon = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("icon.webp")))!
        let sky = try NSImage(data: Data(contentsOf: directory.appendingPathComponent("openskydive.webp")))!
        for chinese in [false, true] {
            for privacy in [false, true] {
                let view = Study(chinese: chinese, privacy: privacy, icon: icon, sky: sky)
                let renderer = ImageRenderer(content: view.environment(\.colorScheme, .light))
                renderer.scale = 2
                let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
                let name = (privacy ? "privacy" : "home") + (chinese ? "-zh" : "") + ".png"
                try bitmap.representation(using: .png, properties: [:])!.write(to: directory.appendingPathComponent(name))
            }
        }
    }
}
