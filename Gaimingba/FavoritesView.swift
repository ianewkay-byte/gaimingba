import SwiftUI
import Foundation

struct FavoritesView: View {
    @ObservedObject var store: FavoritesStore
    let onBack: () -> Void
    let onOpen: (Favorite) -> Void
    let onRemove: (Favorite) -> Void

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return f
    }()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                if store.items.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(store.items) { fav in
                            if let score = analyzeFavorite(fav) {
                                NameCard(
                                    score: score,
                                    rank: nil,
                                    saved: true,
                                    footnote: "收藏于 \(dateFormatter.string(from: fav.at))",
                                    onOpen: { onOpen(fav) },
                                    onSave: { onRemove(fav) }
                                )
                            }
                        }
                    }
                    .padding(.top, 12)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 46)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            RoundBackButton(action: onBack)
            VStack(alignment: .leading, spacing: 4) {
                Text("我的收藏")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text("留住心动的名字")
                    .font(.serif(20))
                    .foregroundColor(.ink)
            }
            Spacer(minLength: 8)
            Text("\(store.items.count)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.ink2)
                .frame(minWidth: 44, minHeight: 44)
                .background(Color.surface)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.line, lineWidth: 1))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 0) {
            Text("名")
                .font(.serif(42))
                .foregroundColor(Color(hex: "#FFF8EE"))
                .frame(width: 78, height: 78)
                .background(Color.seal)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .rotationEffect(.degrees(-4))
                .shadow(color: Color.seal.opacity(0.2), radius: 15, x: 0, y: 9)
                .padding(.top, 76)
                .padding(.bottom, 22)
            Text("还没有收藏的名字")
                .font(.serif(21))
                .foregroundColor(.ink)
            Text("在候选名卡片上点一下星标，喜欢的名字就会留在这里。")
                .font(.system(size: 13))
                .lineSpacing(5)
                .foregroundColor(.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .padding(.top, 9)
        }
        .frame(maxWidth: .infinity)
    }
}
