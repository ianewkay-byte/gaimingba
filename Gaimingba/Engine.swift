import Foundation

private let STEMS = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
private let BRANCHES = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
private let STEM_EL = ["木", "木", "火", "火", "土", "土", "金", "金", "水", "水"]
private let BRANCH_EL = ["水", "土", "木", "木", "土", "火", "火", "土", "金", "金", "土", "水"]
private let ZODIAC = ["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"]
private let HIDDEN: [[Int]] = [
    [9], [5, 9, 7], [0, 2, 4], [1], [4, 1, 9], [2, 4, 6],
    [3, 5], [5, 3, 1], [6, 8, 4], [7], [4, 7, 3], [8, 0],
]
private let GEN = ["木": "火", "火": "土", "土": "金", "金": "水", "水": "木"]
private let CTRL = ["木": "土", "火": "金", "土": "水", "金": "木", "水": "火"]
let ELS = ["木", "火", "土", "金", "水"]

private let TONE_1 = "āēīōūǖĀĒĪŌŪǕ"
private let TONE_2 = "áéíóúǘÁÉÍÓÚǗ"
private let TONE_3 = "ǎěǐǒǔǚǍĚǏǑǓǙ"
private let TONE_4 = "àèìòùǜÀÈÌÒÙǛ"
private let TONE_NAMES = ["轻声", "阴平", "阳平", "上声", "去声"]

private let NUM_GOOD: Set<Int> = [1, 3, 5, 6, 7, 8, 11, 13, 15, 16, 17, 18, 21, 23, 24, 25, 29, 31, 32, 33, 35, 37, 39, 41, 45, 47, 48, 52, 57, 61, 63, 65, 67, 68, 81]
private let NUM_HALF: Set<Int> = [2, 4, 9, 10, 12, 14, 19, 20, 22, 26, 27, 28, 30, 34, 36, 38, 40, 42, 43, 44, 46, 49, 50, 51, 53, 54, 55, 56, 58, 59, 60, 62, 64, 66, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80]

func toneOf(_ pinyin: String) -> Int {
    for ch in pinyin {
        if TONE_1.contains(ch) { return 1 }
        if TONE_2.contains(ch) { return 2 }
        if TONE_3.contains(ch) { return 3 }
        if TONE_4.contains(ch) { return 4 }
    }
    return 0
}

private func plainPinyin(_ pinyin: String) -> String {
    pinyin.folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
        .replacingOccurrences(of: "ü", with: "v")
}

private func initialOf(_ pinyin: String) -> String {
    let plain = plainPinyin(pinyin)
    if plain.hasPrefix("zh") || plain.hasPrefix("ch") || plain.hasPrefix("sh") {
        return String(plain.prefix(2))
    }
    return String(plain.prefix(1))
}

func elementOfNumber(_ n: Int) -> String {
    switch n % 10 {
    case 1, 2: return "木"
    case 3, 4: return "火"
    case 5, 6: return "土"
    case 7, 8: return "金"
    default: return "水"
    }
}

func luckOfNumber(_ n: Int) -> String {
    let k = ((n - 1) % 81 + 81) % 81 + 1
    if NUM_GOOD.contains(k) { return "吉" }
    if NUM_HALF.contains(k) { return "半吉" }
    return "凶"
}

func computeBazi(_ date: Date) -> Bazi {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = .current
    let comp = cal.dateComponents([.year, .month, .day, .hour], from: date)
    let y = comp.year ?? 2000
    let m = comp.month ?? 1
    let d = comp.day ?? 1
    let hour = comp.hour ?? 12

    let beforeLiChun = m < 2 || (m == 2 && d < 4)
    let cycleYear = beforeLiChun ? y - 1 : y
    let yStem = ((cycleYear - 4) % 10 + 10) % 10
    let yBranch = ((cycleYear - 4) % 12 + 12) % 12

    let monthNo: Int
    if m == 1 { monthNo = d >= 6 ? 11 : 10 }
    else if m == 2 { monthNo = d >= 4 ? 0 : 11 }
    else if m == 3 { monthNo = d >= 6 ? 1 : 0 }
    else if m == 4 { monthNo = d >= 5 ? 2 : 1 }
    else if m == 5 { monthNo = d >= 6 ? 3 : 2 }
    else if m == 6 { monthNo = d >= 6 ? 4 : 3 }
    else if m == 7 { monthNo = d >= 7 ? 5 : 4 }
    else if m == 8 { monthNo = d >= 8 ? 6 : 5 }
    else if m == 9 { monthNo = d >= 8 ? 7 : 6 }
    else if m == 10 { monthNo = d >= 8 ? 8 : 7 }
    else if m == 11 { monthNo = d >= 7 ? 9 : 8 }
    else { monthNo = d >= 7 ? 10 : 9 }

    let mBranch = (2 + monthNo) % 12
    let mStem = (yStem * 2 + monthNo + 2) % 10

    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    let dt = utc.date(from: DateComponents(year: y, month: m, day: d)) ?? Date()
    let base = utc.date(from: DateComponents(year: 2000, month: 1, day: 7)) ?? Date()
    let diff = Int((dt.timeIntervalSince(base) / 86400).rounded())
    let dIdx = ((diff % 60) + 60) % 60
    let dStem = dIdx % 10
    let dBranch = dIdx % 12

    let hBranch = ((hour + 1) % 24) / 2
    let hStem = (dStem * 2 + hBranch) % 10

    let pillars = [
        Pillar(label: "年", stem: STEMS[yStem], branch: BRANCHES[yBranch], stemEl: STEM_EL[yStem], branchEl: BRANCH_EL[yBranch]),
        Pillar(label: "月", stem: STEMS[mStem], branch: BRANCHES[mBranch], stemEl: STEM_EL[mStem], branchEl: BRANCH_EL[mBranch]),
        Pillar(label: "日", stem: STEMS[dStem], branch: BRANCHES[dBranch], stemEl: STEM_EL[dStem], branchEl: BRANCH_EL[dBranch]),
        Pillar(label: "时", stem: STEMS[hStem], branch: BRANCHES[hBranch], stemEl: STEM_EL[hStem], branchEl: BRANCH_EL[hBranch]),
    ]

    var counts: [String: Double] = ["木": 0, "火": 0, "土": 0, "金": 0, "水": 0]
    func addStem(_ idx: Int, _ weight: Double) {
        counts[STEM_EL[idx], default: 0] += weight
    }
    func addBranch(_ idx: Int, _ weight: Double) {
        counts[BRANCH_EL[idx], default: 0] += weight
        for h in HIDDEN[idx] { addStem(h, 0.35) }
    }
    addStem(yStem, 1); addBranch(yBranch, 1)
    addStem(mStem, 1); addBranch(mBranch, 1)
    addStem(dStem, 1); addBranch(dBranch, 1)
    addStem(hStem, 1); addBranch(hBranch, 1)

    let total = ELS.reduce(0) { $0 + (counts[$1] ?? 0) }
    let dayEl = STEM_EL[dStem]
    let resource = ELS.first { GEN[$0] == dayEl } ?? "水"
    let support = (counts[dayEl] ?? 0) + (counts[resource] ?? 0)
    let strong = support >= total * 0.46

    var needs: [String]
    if strong {
        needs = [GEN[dayEl] ?? "火", CTRL[dayEl] ?? "金"]
        if let controlled = ELS.first(where: { CTRL[$0] == dayEl }) { needs.append(controlled) }
    } else {
        needs = [dayEl, resource]
    }
    var seen = Set<String>()
    needs = needs.filter { seen.insert($0).inserted }
    needs.sort { (counts[$0] ?? 0) < (counts[$1] ?? 0) }

    var pct: [String: Int] = [:]
    for el in ELS {
        pct[el] = total > 0 ? Int((((counts[el] ?? 0) / total) * 100).rounded()) : 0
    }
    var roundedCounts: [String: Double] = [:]
    for el in ELS { roundedCounts[el] = rounded1(counts[el] ?? 0) }

    return Bazi(
        pillars: pillars,
        counts: roundedCounts,
        pct: pct,
        total: rounded1(total),
        dayMaster: dayEl,
        strong: strong,
        needs: Array(needs.prefix(2)),
        zodiac: ZODIAC[yBranch],
        zodiacEl: BRANCH_EL[yBranch],
        text: pillars.map { "\($0.stem)\($0.branch)" }.joined(separator: " ")
    )
}

private func relation(_ a: String, _ b: String) -> String {
    if a == b { return "同" }
    if GEN[a] == b || GEN[b] == a { return "生" }
    if CTRL[a] == b || CTRL[b] == a { return "克" }
    return "平"
}

struct WuGeItem: Identifiable {
    let key: String
    let name: String
    let num: Int
    let el: String
    let luck: String
    var id: String { key }
}

struct GridResult {
    let items: [WuGeItem]
    let relations: [String]
    let sanCai: Double
    let score: Double
    let goodCount: Int
}

func fiveGrid(surname: String, given: String) -> GridResult {
    let pack = DataPack.shared
    let s = surname.map { ch -> Int in
        let key = String(ch)
        return pack.surnames[key]?.s ?? pack.chars[key]?.s ?? 10
    }
    let g = given.map { ch -> Int in
        let key = String(ch)
        return pack.chars[key]?.s ?? 10
    }
    func sum(_ a: [Int]) -> Int { a.reduce(0, +) }
    let tian = (s.first ?? 0) + (s.count > 1 ? s[1] : 1)
    let ren = (s.last ?? 0) + (g.first ?? 0)
    let di = g.count > 1 ? sum(g) : (g.first ?? 0) + 1
    let wai = (s.count > 1 ? (s.first ?? 0) : 1) + (g.count > 1 ? (g.last ?? 0) : 1)
    let zong = sum(s) + sum(g)

    func item(_ key: String, _ name: String, _ num: Int) -> WuGeItem {
        WuGeItem(key: key, name: name, num: num, el: elementOfNumber(num), luck: luckOfNumber(num))
    }
    let items = [
        item("tian", "天格", tian),
        item("ren", "人格", ren),
        item("di", "地格", di),
        item("wai", "外格", wai),
        item("zong", "总格", zong),
    ]
    let rel1 = relation(items[0].el, items[1].el)
    let rel2 = relation(items[1].el, items[2].el)
    var sanCai = 5.0
    if rel1 == "克" { sanCai -= 2.2 }
    if rel2 == "克" { sanCai -= 2.2 }
    if rel1 == "同" && rel2 == "同" { sanCai -= 0.6 }
    sanCai = max(0, rounded1(sanCai))

    var luckScore = 0.0
    for item in items {
        if item.luck == "吉" { luckScore += 4 }
        else if item.luck == "半吉" { luckScore += 2 }
    }
    let score = rounded1(min(25, luckScore + sanCai))
    return GridResult(items: items, relations: [rel1, rel2], sanCai: sanCai, score: score, goodCount: items.filter { $0.luck == "吉" }.count)
}

struct Breakdown: Identifiable {
    let k: String
    let v: Double
    let max: Double
    var id: String { k }
}

struct TuneInfo {
    let tones: [String]
    let distinct: Int
    let sameInitial: Int
    let lines: String
}

struct NameScore: Identifiable {
    let seed: NameSeed
    let n: String
    let full: String
    let surname: String
    let pinyin: String
    let pinyinGiven: String
    let chars: [CharInfo]
    let tags: [String]
    let m: String
    let g: String
    let total: Int
    let grade: String
    let reason: String
    let hitEls: [String]
    let breakdown: [Breakdown]
    let tune: TuneInfo
    let grid: GridResult
    let zodiac: String
    let zodiacEl: String
    let raw: Double
    var id: String { full }
}

func scoreName(seed: NameSeed, profile: Profile, bazi: Bazi) -> NameScore {
    let pack = DataPack.shared
    let given = seed.n
    let chars = given.compactMap { pack.chars[String($0)] }
    let surnameChars = profile.surname.map { ch -> SurnameInfo in
        let key = String(ch)
        return pack.surnames[key] ?? SurnameInfo(c: key, p: "", t: 2, s: pack.chars[key]?.s ?? 10)
    }

    let hitEls = bazi.needs.filter { el in chars.contains { $0.e == el } }
    let hitCount = chars.filter { bazi.needs.contains($0.e) }.count
    let fiveScore = min(30, 4 + Double(hitCount) * 12 + (hitCount > 0 ? 2 : 0))

    let styleMatch = seed.tags.contains { profile.styles.contains($0) }
    let meaningScore = styleMatch ? 20.0 : 16.0

    let surnameTones = surnameChars.map { $0.t > 0 ? $0.t : toneOf($0.p) }
    let charTones = chars.map { toneOf($0.p) }
    let tones = surnameTones + charTones
    let distinct = Set(tones).count
    let initials = surnameChars.map { $0.p }.filter { !$0.isEmpty }.map(initialOf) + chars.map { initialOf($0.p) }
    var sameInitial = 0
    if initials.count > 1 {
        for i in 1..<initials.count {
            if !initials[i].isEmpty && initials[i] == initials[i - 1] { sameInitial += 1 }
        }
    }
    let toneScore = max(0, min(15, 9 + (distinct >= 3 ? 6 : distinct == 2 ? 4 : 1) - sameInitial * 2))

    let grid = fiveGrid(surname: profile.surname, given: given)
    let zodiacScore = min(5, Double(chars.filter { $0.e == bazi.zodiacEl }.count) * 2.5)

    let commonSet = pack.commonSet
    let commonCount = chars.filter { commonSet.contains($0.c) }.count
    let uniqueScore = commonCount == 0 ? 5.0 : commonCount == 1 ? 3.0 : 1.0

    let currentHits = chars.filter { profile.currentName.contains($0.c) }
    let currentBonus = currentHits.isEmpty ? 0.0 : min(15, Double(currentHits.count) * 15)

    let raw = fiveScore + meaningScore + Double(toneScore) + grid.score + zodiacScore + uniqueScore + currentBonus
    let total = min(100, Int(raw.rounded()))

    var tags: [String] = []
    if !hitEls.isEmpty { tags.append("补\(hitEls.joined())") }
    if !currentHits.isEmpty { tags.append("承旧名") }
    if let matched = profile.styles.first(where: { seed.tags.contains($0) }) {
        tags.append(matched)
    } else if let firstTag = seed.tags.first {
        tags.append(firstTag)
    }
    if toneScore >= 13 { tags.append("音律清朗") }
    else if commonCount == 0 { tags.append("少见") }
    var seenTag = Set<String>()
    tags = Array(tags.filter { seenTag.insert($0).inserted }.prefix(3))

    var reasons: [String] = []
    if !hitEls.isEmpty { reasons.append("补益\(hitEls.joined(separator: "、"))") }
    if grid.goodCount >= 4 { reasons.append("五格多吉") }
    if toneScore >= 13 { reasons.append("音律有起伏") }
    if !currentHits.isEmpty { reasons.append("承旧名一字") }
    if reasons.isEmpty { reasons.append("五行平和，字义温润") }

    let grade = total >= 93 ? "上佳" : total >= 88 ? "佳选" : total >= 82 ? "优选" : "可参考"

    let surnamePinyin = surnameChars.map { $0.p }.filter { !$0.isEmpty }
    let pinyin = (surnamePinyin + chars.map { $0.p }).joined(separator: " ")
    let pinyinGiven = chars.map { $0.p }.joined(separator: " ")

    var breakdown: [Breakdown] = [
        Breakdown(k: "五行", v: rounded1(fiveScore), max: 30),
        Breakdown(k: "字义", v: rounded1(meaningScore), max: 20),
        Breakdown(k: "音律", v: Double(toneScore), max: 15),
        Breakdown(k: "五格", v: grid.score, max: 25),
        Breakdown(k: "生肖", v: rounded1(zodiacScore), max: 5),
        Breakdown(k: "独特", v: uniqueScore, max: 5),
    ]
    if currentBonus > 0 { breakdown.append(Breakdown(k: "承旧", v: currentBonus, max: 15)) }

    let tune = TuneInfo(
        tones: tones,
        distinct: distinct,
        sameInitial: sameInitial,
        lines: tones.map { TONE_NAMES[min(max($0, 0), 4)] }.joined(separator: " · ")
    )

    return NameScore(
        seed: seed,
        n: given,
        full: profile.surname + given,
        surname: profile.surname,
        pinyin: pinyin,
        pinyinGiven: pinyinGiven,
        chars: chars,
        tags: tags,
        m: seed.m,
        g: seed.g,
        total: total,
        grade: grade,
        reason: reasons.joined(separator: "，") + "。",
        hitEls: hitEls,
        breakdown: breakdown,
        tune: tune,
        grid: grid,
        zodiac: bazi.zodiac,
        zodiacEl: bazi.zodiacEl,
        raw: raw
    )
}

func generateNames(profile: Profile, bazi: Bazi, batch: Int = 0) -> (list: [NameScore], total: Int) {
    let pack = DataPack.shared
    let banned = Set(profile.banned)
    let current = Set(profile.currentName)

    let pool = pack.names.filter { seed in
        if profile.gender == "m" && seed.g == "f" { return false }
        if profile.gender == "f" && seed.g == "m" { return false }
        if seed.n.contains(where: { banned.contains($0) }) { return false }
        if profile.mode == "adult" && !current.isEmpty && seed.n == profile.currentName { return false }
        return seed.n.allSatisfy { pack.chars[String($0)] != nil }
    }

    var scored = pool.map { scoreName(seed: $0, profile: profile, bazi: bazi) }
    scored.sort { a, b in
        if a.total != b.total { return a.total > b.total }
        return a.full < b.full
    }

    var unique: [NameScore] = []
    var seen = Set<String>()
    for item in scored where !seen.contains(item.n) {
        unique.append(item)
        seen.insert(item.n)
    }

    let size = min(12, unique.count)
    let offset = unique.isEmpty ? 0 : (batch * 10) % unique.count
    var list: [NameScore] = []
    if size > 0 {
        for i in 0..<size {
            list.append(unique[(offset + i) % unique.count])
        }
    }
    return (list, unique.count)
}

func analyzeFavorite(_ fav: Favorite) -> NameScore? {
    let pack = DataPack.shared
    guard let seed = pack.names.first(where: { $0.n == fav.n }) else { return nil }
    return scoreName(seed: seed, profile: fav.profile, bazi: fav.bazi)
}

func genderLabel(_ g: String) -> String {
    g == "m" ? "男" : g == "f" ? "女" : "中性"
}
