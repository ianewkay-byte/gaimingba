import SwiftUI
import Foundation

struct DetailView: View {
    let detail: DetailState
    @ObservedObject var store: FavoritesStore
    let onBack: () -> Void
    let onSave: () -> Void

    private var score: NameScore { detail.score }
    private var saved: Bool { store.isSaved(score.n, profile: detail.profile) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                hero
                sectionCard(no: "01", title: "名字寓意") {
                    Text(score.m)
                        .font(.system(size: 15))
                        .lineSpacing(6)
                        .foregroundColor(.ink2)
                }
                sectionCard(no: "02", title: "命理参考") {
                    baziBlock
                }
                sectionCard(no: "03", title: "五格配置", trailing: String(format: "三才 %.1f/5", score.grid.sanCai)) {
                    gridBlock
                }
                sectionCard(no: "04", title: "用字解析") {
                    charsBlock
                }
                sectionCard(no: "05", title: "音律与生肖") {
                    VStack(spacing: 0) {
                        infoLine("声调", score.tune.lines)
                        Divider().background(Color.line)
                        infoLine("音律评价", score.tune.distinct >= 2 ? "起伏自然，朗朗上口" : "声调平稳，温和舒缓")
                        Divider().background(Color.line)
                        infoLine("生肖参考", "属\(score.zodiac) · 喜\(score.zodiacEl)", divider: false)
                    }
                }
                sectionCard(no: "06", title: "评分构成", trailing: "综合 \(score.total) 分") {
                    breakdownBlock
                }
                Text("命理与五格依据传统姓名文化规则推算，仅供起名参考。名字最终还要结合家庭意愿、方言读音与日常使用感受来决定。")
                    .font(.system(size: 11))
                    .lineSpacing(5)
                    .foregroundColor(.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                    .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 54)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            RoundBackButton(action: onBack)
            VStack(alignment: .leading, spacing: 4) {
                Text("名字详解")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text(detail.profile.mode == "baby" ? "新生儿起名" : "成人改名")
                    .font(.serif(20))
                    .foregroundColor(.ink)
            }
            Spacer(minLength: 8)
            Button(action: onSave) {
                Text(saved ? "★" : "☆")
                    .font(.system(size: 22))
                    .foregroundColor(saved ? Color.gold : Color.muted)
                    .frame(width: 44, height: 44)
                    .background(saved ? Color.gold.opacity(0.13) : Color.surface)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(saved ? Color.gold.opacity(0.35) : Color.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var hero: some View {
        VStack(spacing: 0) {
            Text("\(genderLabel(detail.profile.gender)) · 综合 \(score.grade)")
                .font(.system(size: 10, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(.gold)
            Text(score.full)
                .font(.serif(54))
                .tracking(4)
                .foregroundColor(.ink)
                .padding(.top, 10)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(score.pinyin)
                .font(.system(size: 13))
                .tracking(1.2)
                .foregroundColor(.muted)
                .padding(.top, 4)
            HStack(spacing: 6) {
                ForEach(score.tags, id: \.self) { tag in
                    TagChip(text: tag)
                }
            }
            .padding(.top, 14)
            Text(score.reason)
                .font(.system(size: 13))
                .lineSpacing(5)
                .foregroundColor(.ink2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
        .padding(.bottom, 26)
    }

    private func sectionCard<Content: View>(
        no: String,
        title: String,
        trailing: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            SectionTitle(no: no, title: title, trailing: trailing)
            content()
        }
        .cardStyle(radius: 22, padding: 16)
        .padding(.bottom, 12)
    }

    private var baziBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                HStack(spacing: 6) {
                    ForEach(detail.bazi.pillars, id: \.label) { p in
                        LightPillar(pillar: p)
                    }
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 4) {
                    Text("喜用")
                        .font(.system(size: 10))
                        .foregroundColor(.muted)
                    HStack(spacing: 5) {
                        ForEach(detail.bazi.needs, id: \.self) { el in
                            Text(el)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Color.element(el))
                                .clipShape(Circle())
                        }
                    }
                    Text("日主\(detail.bazi.dayMaster) · \(detail.bazi.strong ? "偏强" : "偏弱") · 属\(detail.bazi.zodiac)")
                        .font(.system(size: 9))
                        .foregroundColor(.muted)
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding(12)
            .background(Color.surface2)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.line, lineWidth: 1))
            ElementBars(pct: detail.bazi.pct, large: true)
                .padding(.top, 14)
        }
    }

    private var gridBlock: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(score.grid.items) { item in
                    GridCell(item: item)
                }
            }
            Text("三才：\(score.grid.items[0].el) · \(score.grid.items[1].el) · \(score.grid.items[2].el)")
                .font(.system(size: 11))
                .foregroundColor(.muted)
        }
    }

    private var charsBlock: some View {
        HStack(alignment: .top, spacing: 10) {
            ForEach(score.chars, id: \.c) { c in
                VStack(spacing: 0) {
                    Text(c.c)
                        .font(.serif(36))
                        .foregroundColor(.seal)
                    Text("\(c.p) · \(c.e) · \(c.s)画")
                        .font(.system(size: 11))
                        .foregroundColor(.muted)
                        .padding(.top, 3)
                    Text(c.m)
                        .font(.system(size: 12))
                        .lineSpacing(4)
                        .foregroundColor(.ink2)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 8)
                .padding(.vertical, 14)
                .background(Color.surface2)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.line, lineWidth: 1))
            }
        }
    }

    private var breakdownBlock: some View {
        VStack(spacing: 10) {
            ForEach(score.breakdown) { b in
                HStack(spacing: 10) {
                    Text(b.k)
                        .font(.system(size: 12))
                        .foregroundColor(.muted)
                        .frame(width: 34, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.line.opacity(0.75))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.gold, Color.seal],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(4, geo.size.width * CGFloat(min(1, b.v / b.max))))
                        }
                    }
                    .frame(height: 5)
                    Text("\(numberText(b.v))/\(numberText(b.max))")
                        .font(.system(size: 12))
                        .foregroundColor(.ink)
                        .monospacedDigit()
                        .frame(width: 68, alignment: .trailing)
                }
                .frame(height: 18)
            }
        }
    }

    private func infoLine(_ label: String, _ value: String, divider: Bool = true) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(.muted)
                Spacer(minLength: 8)
                Text(value)
                    .font(.system(size: 13))
                    .foregroundColor(.ink)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 10)
            if divider {
                Divider().background(Color.line)
            }
        }
    }

    private func numberText(_ value: Double) -> String {
        if value == value.rounded() {
            return String(Int(value))
        }
        return String(format: "%.1f", value)
    }
}

struct LightPillar: View {
    let pillar: Pillar

    var body: some View {
        VStack(spacing: 0) {
            Text(pillar.label)
                .font(.system(size: 9))
                .foregroundColor(.muted)
                .padding(.bottom, 2)
            Text(pillar.stem)
                .font(.serif(18, weight: .semibold))
                .foregroundColor(.ink)
            Text(pillar.branch)
                .font(.serif(18, weight: .semibold))
                .foregroundColor(.ink)
        }
        .frame(width: 42, height: 66)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.line, lineWidth: 1))
    }
}

struct GridCell: View {
    let item: WuGeItem

    private var luckColor: Color {
        if item.luck == "吉" { return Color(hex: "#2F7D57") }
        if item.luck == "半吉" { return Color(hex: "#9A7536") }
        return Color(hex: "#A64A3A")
    }

    private var luckBG: Color { luckColor.opacity(0.13) }

    var body: some View {
        VStack(spacing: 2) {
            Text(item.name)
                .font(.system(size: 10))
                .foregroundColor(.muted)
            Text("\(item.num)")
                .font(.serif(19))
                .foregroundColor(.ink)
            Text(item.el)
                .font(.system(size: 9))
                .foregroundColor(.muted)
            Text(item.luck)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(luckColor)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .background(luckBG)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.surface2)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
    }
}
