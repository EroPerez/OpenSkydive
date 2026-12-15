import Charts
import SwiftUI

struct Practice: View {
    @Bindable var session: Session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var legend: some View {
        Label(t("Sales ($k)", "销售额（千美元）"), systemImage: "circle.fill")
            .foregroundStyle(.blue).fixedSize().padding(4)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(t("Quarterly sales", "季度销售额")).font(.title.bold())
                    Text(t("Offline practice · Sample data", "离线练习 · 示例数据")).foregroundStyle(.secondary)
                }
                Spacer()
                Picker(t("Chart Type", "图表类型"), selection: $session.bars) {
                    Text(t("Line", "折线图")).tag(false)
                    Text(t("Bar", "柱形图")).tag(true)
                }.frame(width: 176)
                    .padding(7)
                    .overlay {
                        if session.highlighting { RoundedRectangle(cornerRadius: 10).stroke(.orange, lineWidth: 3) }
                    }
            }
            let layout = session.legend == .right ? AnyLayout(HStackLayout()) : AnyLayout(VStackLayout())
            layout {
                if session.legend == .top { legend }
                Chart {
                    ForEach(0..<4, id: \.self) { index in
                        let value = [24, 41, 32, 56][index]
                        if session.bars {
                            BarMark(x: .value("Quarter", "Q\(index + 1)"), y: .value("Sales", value))
                                .cornerRadius(6)
                        } else {
                            LineMark(x: .value("Quarter", "Q\(index + 1)"), y: .value("Sales", value))
                                .symbol(.circle).lineStyle(.init(lineWidth: 3))
                        }
                    }
                }
                if session.legend != .top { legend }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: session.legend)
            .onHover { inside in if inside { session.pause() } }
            Divider()
            Text(
                t(
                    "Choose a step or type above. Change the legend before the second step finishes.",
                    "点击下方指令或在悬浮窗中输入。试试在第二步完成前改口。")
            ).foregroundStyle(.secondary)
            HStack {
                Button(t("Where is Chart Type?", "图表类型在哪？")) { session.submit("where") }
                Button(t("Bars, legend below", "改柱形图，图例放下方")) { session.submit("bars below") }.buttonStyle(
                    .borderedProminent)
                Button(t("Put it on the right", "改到右侧")) { session.submit("right") }
                Spacer()
                Button(t("Settings", "设置"), action: session.showSettings)
            }
        }
        .padding(28).frame(width: 640, height: 440)
    }
}
