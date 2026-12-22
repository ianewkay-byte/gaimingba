import Foundation

struct CharInfo: Codable {
    let c: String
    let p: String
    let s: Int
    let e: String
    let m: String
}

struct SurnameInfo: Codable {
    let c: String
    let p: String
    let t: Int
    let s: Int
}

struct NameSeed: Codable, Identifiable {
    let n: String
    let g: String
    let tags: [String]
    let m: String
    let i: Int

    var id: String { n }
}

struct DataPack: Codable {
    let styles: [String]
    let chars: [String: CharInfo]
    let surnames: [String: SurnameInfo]
    let names: [NameSeed]
    let common: [String]

    static let empty = DataPack(styles: [], chars: [:], surnames: [:], names: [], common: [])

    static let shared: DataPack = {
        guard let url = Bundle.main.url(forResource: "data", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let pack = try? JSONDecoder().decode(DataPack.self, from: data)
        else { return .empty }
        return pack
    }()

    var commonSet: Set<String> { Set(common) }
}

struct Profile: Codable, Equatable {
    var surname: String
    var gender: String
    var mode: String
    var date: Date
    var styles: [String]
    var banned: String
    var currentName: String
}

struct Pillar: Codable {
    let label: String
    let stem: String
    let branch: String
    let stemEl: String
    let branchEl: String
}

struct Bazi: Codable {
    let pillars: [Pillar]
    let counts: [String: Double]
    let pct: [String: Int]
    let total: Double
    let dayMaster: String
    let strong: Bool
    let needs: [String]
    let zodiac: String
    let zodiacEl: String
    let text: String
}

func han(_ value: String) -> String {
    String(value.filter { ch in
        ch.unicodeScalars.allSatisfy { $0.value >= 0x4E00 && $0.value <= 0x9FFF }
    })
}

func rounded1(_ value: Double) -> Double {
    (value * 10).rounded() / 10
}
