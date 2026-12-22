import SwiftUI
import Foundation

private let freeLimit = 10

struct ResultState {
    let profile: Profile
    let bazi: Bazi
    let list: [NameScore]
    let total: Int
    let batch: Int
}

struct DetailState {
    let score: NameScore
    let profile: Profile
    let bazi: Bazi
    let fromFavorites: Bool
}

struct ContentView: View {
    @StateObject private var store = FavoritesStore.shared
    @StateObject private var purchases = PurchaseManager()

    @AppStorage("gaimingba.freeUses") private var freeUses = 0

    @State private var mode = "baby"
    @State private var surname = ""
    @State private var gender = "m"
    @State private var birthDate = Date()
    @State private var currentName = ""
    @State private var styles: Set<String> = ["清雅"]
    @State private var banned = ""

    @State private var result: ResultState?
    @State private var detail: DetailState?
    @State private var showFavorites = false
    @State private var showAbout = false
    @State private var showPaywall = false
    @State private var toast: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            BackgroundView()

            Group {
                if showAbout {
                    AboutView(onBack: {
                        withAnimation(.easeInOut(duration: 0.2)) { showAbout = false }
                    })
                } else if let detail = detail {
                    DetailView(
                        detail: detail,
                        store: store,
                        onBack: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                self.detail = nil
                                if detail.fromFavorites { self.showFavorites = true }
                            }
                        },
                        onSave: {
                            let saved = store.toggle(detail.score.n, profile: detail.profile, bazi: detail.bazi)
                            showToast(saved ? "已收藏「\(detail.score.full)」" : "已取消收藏「\(detail.score.full)」")
                        }
                    )
                } else if showFavorites {
                    FavoritesView(
                        store: store,
                        onBack: {
                            withAnimation(.easeInOut(duration: 0.2)) { showFavorites = false }
                        },
                        onOpen: { fav in
                            guard let score = analyzeFavorite(fav) else { return }
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showFavorites = false
                                detail = DetailState(score: score, profile: fav.profile, bazi: fav.bazi, fromFavorites: true)
                            }
                        },
                        onRemove: { fav in
                            let full = fav.profile.surname + fav.n
                            store.remove(fav)
                            showToast("已取消收藏「\(full)」")
                        }
                    )
                } else if let result = result {
                    ResultsView(
                        result: result,
                        store: store,
                        onBack: {
                            withAnimation(.easeInOut(duration: 0.2)) { self.result = nil }
                        },
                        onHome: {
                            withAnimation(.easeInOut(duration: 0.2)) { self.result = nil }
                        },
                        onNext: nextBatch,
                        onFavorites: { showFavorites = true },
                        onOpen: { item in
                            detail = DetailState(score: item, profile: result.profile, bazi: result.bazi, fromFavorites: false)
                        },
                        onSave: { item in
                            let saved = store.toggle(item.n, profile: result.profile, bazi: result.bazi)
                            showToast(saved ? "已收藏「\(item.full)」" : "已取消收藏「\(item.full)」")
                        }
                    )
                } else {
                    HomeView(
                        mode: $mode,
                        surname: $surname,
                        gender: $gender,
                        birthDate: $birthDate,
                        currentName: $currentName,
                        styles: $styles,
                        banned: $banned,
                        favoriteCount: store.items.count,
                        onSubmit: submit,
                        onFavorites: { showFavorites = true },
                        onAbout: { showAbout = true },
                        remainingUses: remainingUses,
                        isUnlocked: purchases.isPurchased,
                        unlockPrice: purchases.displayPrice,
                        onUnlock: { showPaywall = true }
                    )
                }
            }

            if let toast = toast {
                Text(toast)
                    .font(.system(size: 13))
                    .foregroundColor(.paper)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.ink)
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.18), radius: 12, x: 0, y: 6)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 26)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(purchases: purchases, onClose: {
                showPaywall = false
            })
        }
    }

    private var remainingUses: Int {
        max(0, freeLimit - freeUses)
    }

    private func consumeGeneration() -> Bool {
        if purchases.isPurchased { return true }
        if freeUses >= freeLimit {
            showPaywall = true
            return false
        }
        freeUses += 1
        return true
    }

    private func showToast(_ text: String) {
        withAnimation(.easeInOut(duration: 0.2)) { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
            if toast == text {
                withAnimation(.easeInOut(duration: 0.2)) { toast = nil }
            }
        }
    }

    private func submit() {
        let s = String(han(surname).prefix(2))
        guard !s.isEmpty else {
            showToast("先填写姓氏")
            return
        }

        var cur = mode == "adult" ? String(han(currentName).prefix(2)) : ""
        if cur.hasPrefix(s) {
            cur = String(cur.dropFirst(s.count).prefix(2))
        }

        let profile = Profile(
            surname: s,
            gender: gender,
            mode: mode,
            date: birthDate,
            styles: DataPack.shared.styles.filter { styles.contains($0) },
            banned: String(han(banned).prefix(4)),
            currentName: cur
        )
        let bazi = computeBazi(birthDate)
        let generated = generateNames(profile: profile, bazi: bazi, batch: 0)
        guard !generated.list.isEmpty else {
            showToast("没有合适候选，试试减少避讳字")
            return
        }
        guard consumeGeneration() else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            result = ResultState(profile: profile, bazi: bazi, list: generated.list, total: generated.total, batch: 0)
            detail = nil
            showFavorites = false
        }
    }

    private func nextBatch() {
        guard let current = result else { return }
        guard consumeGeneration() else { return }
        let generated = generateNames(profile: current.profile, bazi: current.bazi, batch: current.batch + 1)
        withAnimation(.easeInOut(duration: 0.2)) {
            result = ResultState(
                profile: current.profile,
                bazi: current.bazi,
                list: generated.list,
                total: generated.total,
                batch: current.batch + 1
            )
        }
    }
}
