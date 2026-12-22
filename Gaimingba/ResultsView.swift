import SwiftUI
import Foundation

struct ResultsView: View {
    let result: ResultState
    @ObservedObject var store: FavoritesStore
    let onBack: () -> Void
    let onHome: () -> Void
    let onNext: () -> Void
    let onFavorites: () -> Void
    let onOpen: (NameScore) -> Void
    let onSave: (NameScore) -> Void

    private var honorific: String {
        if result.profile.mode == "baby" {
            return result.profile.gender == "m" ? "男宝宝" : result.profile.gender == "f" ? "女宝宝" : "宝宝"
        }
        return result.profile.gender == "m" ? "先生" : result.profile.gender == "f" ? "女士" : "朋友"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                FortuneCard(bazi: result.bazi)
                    .padding(.top, 18)
                listHead
                    .padding(.top, 4)
                LazyVStack(spacing: 12) {
                    ForEach(result.list.indices, id: \.self) { idx in
                        let item = result.list[idx]
                        NameCard(
                            score: item,
                            rank: idx + 1,
                            saved: store.isSaved(item.n, profile: result.profile),
                            footnote: nil,
                            onOpen: { onOpen(item) },
                            onSave: { onSave(item) }
                        )
                    }
                }
                .padding(.top, 12)
                actions
                    .padding(.top, 22)
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 44)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            RoundBackButton(action: onBack)
            VStack(alignment: .leading, spacing: 4) {
                Text(result.profile.mode == "adult" ? "改名结果" : "起名结果")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text("为 \(result.profile.surname) \(honorific) 推荐")
                    .font(.serif(20))
                    .foregroundColor(.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 8)
            Button(action: onFavorites) {
                Text("收藏 \(store.items.count)")
                    .font(.system(size: 12))
                    .foregroundColor(.ink2)
                    .padding(.horizontal, 13)
                    .frame(height: 44)
                    .background(Color.surface)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var listHead: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 3) {
                Text("候选名字")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text(result.batch == 0 ? "综合优选" : "第 \(result.batch + 1) 批")
                    .font(.serif(22))
                    .foregroundColor(.ink)
            }
            Spacer()
            Text("共 \(result.total) 个")
                .font(.system(size: 11))
                .foregroundColor(.muted)
        }
        .padding(.horizontal, 4)
    }

    private var actions: some View {
        VStack(spacing: 8) {
            Button(action: onNext) {
                Text("换一批 →")
                    .font(.system(size: 15, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(.paper)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 6)
            }
            .buttonStyle(PressableButtonStyle())

            Button(action: onHome) {
                Text("修改信息，重新起名")
                    .font(.system(size: 12))
                    .foregroundColor(.muted)
                    .underline()
                    .frame(height: 44)
            }
            .buttonStyle(.plain)
        }
    }
}

struct FortuneCard: View {
    let bazi: Bazi

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("八字排盘")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(Color(hex: "#D6AE6A"))
                    HStack(spacing: 7) {
                        ForEach(bazi.pillars, id: \.label) { p in
                            DarkPillar(pillar: p)
                        }
                    }
                }
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 4) {
                    Text("喜用")
                        .font(.system(size: 10))
                        .tracking(1)
                        .foregroundColor(Color.white.opacity(0.55))
                    HStack(spacing: 5) {
                        ForEach(bazi.needs, id: \.self) { el in
                            Text(el)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Color.element(el))
                                .clipShape(Circle())
                        }
                    }
                    Text("日主\(bazi.dayMaster) · \(bazi.strong ? "偏强" : "偏弱") · 属\(bazi.zodiac)")
                        .font(.system(size: 9))
                        .foregroundColor(Color.white.opacity(0.55))
                        .multilineTextAlignment(.trailing)
                }
            }
            ElementBars(pct: bazi.pct, onDark: true)
                .padding(.top, 13)
            Text("按公历生辰与节气近似排盘，作为起名参考。")
                .font(.system(size: 9))
                .foregroundColor(Color.white.opacity(0.38))
                .padding(.top, 12)
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 14)
        .background(
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#2A352D"), Color(hex: "#17201B")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(hex: "#D6AE6A").opacity(0.20), Color.clear],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: 240
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.white.opacity(0.06), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.2), radius: 18, x: 0, y: 10)
    }
}

struct DarkPillar: View {
    let pillar: Pillar

    var body: some View {
        VStack(spacing: 0) {
            Text(pillar.label)
                .font(.system(size: 9))
                .foregroundColor(Color.white.opacity(0.45))
                .padding(.bottom, 2)
            Text(pillar.stem)
                .font(.serif(18, weight: .semibold))
                .foregroundColor(Color(hex: "#F8F2E6"))
            Text(pillar.branch)
                .font(.serif(18, weight: .semibold))
                .foregroundColor(Color(hex: "#F8F2E6"))
        }
        .frame(width: 42, height: 66)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }
}

struct NameCard: View {
    let score: NameScore
    let rank: Int?
    let saved: Bool
    let footnote: String?
    let onOpen: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    if let rank = rank {
                        Text(String(format: "%02d", rank))
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(0.6)
                            .foregroundColor(.gold)
                    }
                    Text(score.full)
                        .font(.serif(28))
                        .foregroundColor(.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(score.grade)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.seal)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.seal.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                Text(score.pinyin)
                    .font(.system(size: 12))
                    .tracking(0.3)
                    .foregroundColor(.muted)
                    .padding(.top, 3)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                HStack(spacing: 6) {
                    ForEach(score.tags, id: \.self) { tag in
                        TagChip(text: tag)
                    }
                }
                .padding(.top, 9)
                Text(score.m)
                    .font(.system(size: 13))
                    .lineSpacing(4)
                    .foregroundColor(.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 9)
                Text(footnote ?? score.reason)
                    .font(.system(size: 11))
                    .foregroundColor(.muted)
                    .padding(.top, 5)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 10) {
                Button(action: onSave) {
                    Text(saved ? "★" : "☆")
                        .font(.system(size: 20))
                        .foregroundColor(saved ? Color.gold : Color.muted)
                        .frame(width: 44, height: 44)
                        .background(saved ? Color.gold.opacity(0.13) : Color.surface2)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(saved ? Color.gold.opacity(0.35) : Color.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                ScoreRing(value: score.total)
            }
        }
        .cardStyle(radius: 22, padding: 15)
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
    }
}

struct RoundBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.left")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.ink)
                .frame(width: 44, height: 44)
                .background(Color.surface)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.line, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}
