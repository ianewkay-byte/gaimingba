import Foundation
import SwiftUI

struct Favorite: Codable, Identifiable {
    let n: String
    let at: Date
    let profile: Profile
    let bazi: Bazi

    var id: String { "\(profile.surname)-\(n)" }
}

final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()
    private let key = "gaimingba.favorites.v1"
    @Published var items: [Favorite] = []

    private init() {
        load()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Favorite].self, from: data)
        else { return }
        items = decoded
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func isSaved(_ name: String, profile: Profile) -> Bool {
        items.contains { $0.n == name && $0.profile.surname == profile.surname }
    }

    @discardableResult
    func toggle(_ name: String, profile: Profile, bazi: Bazi) -> Bool {
        if let idx = items.firstIndex(where: { $0.n == name && $0.profile.surname == profile.surname }) {
            items.remove(at: idx)
            persist()
            return false
        }
        items.insert(Favorite(n: name, at: Date(), profile: profile, bazi: bazi), at: 0)
        persist()
        return true
    }

    func remove(_ fav: Favorite) {
        items.removeAll { $0.id == fav.id }
        persist()
    }
}
