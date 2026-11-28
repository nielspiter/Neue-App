import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/fishing.ts)

struct CatchAnalysis: Codable, Equatable {
    var isFish: Bool
    var species: SpeciesInfo
    var features: [String]
    var lengthCm: Double
    var lengthLowCm: Double
    var lengthHighCm: Double
    var weightG: Double
    var sizeBasis: String
    var rules: CatchRules
    var handling: String
    var funFact: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isFish = "is_fish", species, features
        case lengthCm = "length_cm", lengthLowCm = "length_low_cm", lengthHighCm = "length_high_cm"
        case weightG = "weight_g", sizeBasis = "size_basis", rules, handling, funFact = "fun_fact", tip
    }

    /// Brauchbar = ein Fisch mit erkannter Art. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isFish && !species.commonName.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Aufgeräumt: Längen in sinnvoller Reihenfolge und Grenzen, Listen gekürzt.
    var cleaned: CatchAnalysis {
        var copy = self
        let mid = min(max(lengthCm, 0), 300)
        var low = min(max(lengthLowCm, 0), 300)
        var high = min(max(lengthHighCm, 0), 300)
        if low == 0 || low > mid { low = mid }
        if high == 0 || high < mid { high = mid }
        copy.lengthCm = mid
        copy.lengthLowCm = low
        copy.lengthHighCm = high
        copy.weightG = max(weightG, 0)
        copy.features = Array(features.filter { !$0.isEmpty }.prefix(4))
        copy.species.alternatives = Array(species.alternatives.filter { !$0.isEmpty }.prefix(2))
        copy.rules.minSizeCm = min(max(rules.minSizeCm, 0), 200)
        return copy
    }
}

struct SpeciesInfo: Codable, Equatable {
    var commonName: String
    var latinName: String
    var family: String
    var confidence: String
    var alternatives: [String]

    enum CodingKeys: String, CodingKey {
        case commonName = "common_name", latinName = "latin_name", family, confidence, alternatives
    }
}

struct CatchRules: Codable, Equatable {
    var region: String
    var minSizeCm: Double
    var closedSeason: String
    var closedNow: String
    var protected: Bool
    var note: String

    enum CodingKeys: String, CodingKey {
        case region, minSizeCm = "min_size_cm", closedSeason = "closed_season", closedNow = "closed_now", protected, note
    }
}

extension CatchRules {
    /// Regeln unbekannt (z. B. nachdem die Art von Hand berichtigt wurde).
    static func unknown(region: String) -> CatchRules {
        CatchRules(region: region, minSizeCm: 0, closedSeason: "", closedNow: "unknown", protected: false,
                   note: T("result.species.changed"))
    }
}

// MARK: - Einordnung gegen Schonmaß und Schonzeit (reine Rechenlogik, getestet)

enum Verdict: String, CaseIterable {
    case protected, closedSeason, undersized, borderline, legal, noRule

    var title: String { T("verdict.\(rawValue)") }
    var detail: String { T("verdict.\(rawValue).d") }
    var symbol: String {
        switch self {
        case .protected: return "nosign"
        case .closedSeason: return "calendar.badge.exclamationmark"
        case .undersized: return "arrow.uturn.backward.circle.fill"
        case .borderline: return "ruler"
        case .legal: return "checkmark.seal.fill"
        case .noRule: return "questionmark.circle"
        }
    }
    /// Sollte der Fisch zurückgesetzt werden?
    var suggestsRelease: Bool { self == .protected || self == .closedSeason || self == .undersized }

    /// - Parameters:
    ///   - length: Länge in cm (gemessen oder geschätzt).
    ///   - range: Schätzspanne, nur wenn nicht selbst gemessen.
    static func evaluate(length: Double, range: ClosedRange<Double>? = nil, rules: CatchRules) -> Verdict {
        if rules.protected { return .protected }
        if rules.closedNow == "yes" { return .closedSeason }
        guard rules.minSizeCm > 0 else { return .noRule }
        let min = rules.minSizeCm
        if let range, range.lowerBound < min, range.upperBound >= min { return .borderline }
        if length < min { return .undersized }
        // Gemessen, aber sehr knapp darüber: lieber genau nachmessen.
        if range == nil, length - min < 1 { return .borderline }
        return .legal
    }
}

// MARK: - Profil aus dem Fragebogen

enum FishingRegion: String, CaseIterable, Identifiable {
    case bw, by, be, bb, hb, hh, he, mv, ni, nw, rp, sl, sn, st, sh, th, at, ch, other
    var id: String { rawValue }
    var title: String { T("region.\(rawValue)") }
    var symbol: String {
        switch self {
        case .at, .ch: return "flag.fill"
        case .other: return "globe.europe.africa.fill"
        default: return "mappin.circle.fill"
        }
    }
    /// Name für die KI (eindeutig, mit Land).
    var promptValue: String {
        switch self {
        case .bw: return "Baden-Württemberg, Germany"
        case .by: return "Bayern (Bavaria), Germany"
        case .be: return "Berlin, Germany"
        case .bb: return "Brandenburg, Germany"
        case .hb: return "Bremen, Germany"
        case .hh: return "Hamburg, Germany"
        case .he: return "Hessen, Germany"
        case .mv: return "Mecklenburg-Vorpommern, Germany"
        case .ni: return "Niedersachsen, Germany"
        case .nw: return "Nordrhein-Westfalen, Germany"
        case .rp: return "Rheinland-Pfalz, Germany"
        case .sl: return "Saarland, Germany"
        case .sn: return "Sachsen, Germany"
        case .st: return "Sachsen-Anhalt, Germany"
        case .sh: return "Schleswig-Holstein, Germany"
        case .th: return "Thüringen, Germany"
        case .at: return "Austria (use the general rules, mention that each federal state differs)"
        case .ch: return "Switzerland (federal minimum rules, cantons differ)"
        case .other: return "unknown, use the country"
        }
    }
}

enum WaterType: String, CaseIterable, Identifiable {
    case river, lake, pond, sea
    var id: String { rawValue }
    var title: String { T("water.\(rawValue)") }
    var symbol: String {
        switch self {
        case .river: return "water.waves"
        case .lake: return "drop.fill"
        case .pond: return "leaf.fill"
        case .sea: return "sailboat.fill"
        }
    }
    var promptValue: String {
        switch self {
        case .river: return "river"
        case .lake: return "lake"
        case .pond: return "pond / club water"
        case .sea: return "sea / coast"
        }
    }
}

enum FishingMethod: String, CaseIterable, Identifiable {
    case coarse, predator, fly, trout, sea
    var id: String { rawValue }
    var title: String { T("method.\(rawValue)") }
    var subtitle: String { T("method.\(rawValue).sub") }
    var symbol: String {
        switch self {
        case .coarse: return "circle.dotted"
        case .predator: return "bolt.fill"
        case .fly: return "wind"
        case .trout: return "drop.triangle.fill"
        case .sea: return "ferry.fill"
        }
    }
    var promptValue: String {
        switch self {
        case .coarse: return "coarse fishing"
        case .predator: return "predator fishing"
        case .fly: return "fly fishing"
        case .trout: return "trout fishing"
        case .sea: return "sea fishing"
        }
    }
}

enum Bait: String, CaseIterable, Identifiable {
    case worm, maggot, corn, boilie, dough, deadbait, softbait, wobbler, spinner, spoon, fly, other
    var id: String { rawValue }
    var title: String { T("bait.\(rawValue)") }
    var symbol: String {
        switch self {
        case .worm: return "scribble"
        case .maggot: return "ellipsis"
        case .corn: return "circle.grid.2x2.fill"
        case .boilie: return "circle.fill"
        case .dough: return "seal.fill"
        case .deadbait: return "fish"
        case .softbait: return "tropicalfish.fill"
        case .wobbler: return "capsule.fill"
        case .spinner: return "fanblades.fill"
        case .spoon: return "leaf.fill"
        case .fly: return "ant.fill"
        case .other: return "ellipsis.circle"
        }
    }
    static let storageKey = "fangbuch.bait"
}

enum AnglerLevel: String, CaseIterable, Identifiable {
    case beginner, regular, expert
    var id: String { rawValue }
    var title: String { T("level.\(rawValue)") }
    var subtitle: String { T("level.\(rawValue).sub") }
    var symbol: String {
        switch self {
        case .beginner: return "leaf"
        case .regular: return "figure.fishing"
        case .expert: return "star.fill"
        }
    }
}

struct AnglerProfile: Equatable {
    var region: FishingRegion
    var waters: [WaterType]
    var methods: [FishingMethod]
    var baits: [Bait]
    var level: AnglerLevel

    init(region: FishingRegion, waters: [WaterType] = [], methods: [FishingMethod] = [], baits: [Bait] = [], level: AnglerLevel = .regular) {
        self.region = region
        self.waters = waters
        self.methods = methods
        self.baits = baits
        self.level = level
    }

    init(answers: OnboardingAnswers) {
        region = FishingRegion(rawValue: answers["state"] ?? "") ?? .other
        waters = answers.list("water").compactMap(WaterType.init(rawValue:))
        methods = answers.list("method").compactMap(FishingMethod.init(rawValue:))
        baits = answers.list("baits").compactMap(Bait.init(rawValue:))
        level = AnglerLevel(rawValue: answers["level"] ?? "") ?? .regular
    }

    /// Köder in sinnvoller Reihenfolge: Lieblingsköder zuerst, dann alle anderen.
    var orderedBaits: [Bait] {
        baits + Bait.allCases.filter { !baits.contains($0) }
    }

    /// Angaben für die KI. Das Datum braucht die KI für die Schonzeit.
    func context(now: Date = .now) -> [String: String] {
        var context: [String: String] = ["state": region.promptValue]
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        context["date"] = formatter.string(from: now)
        if !waters.isEmpty { context["water"] = waters.map(\.promptValue).joined(separator: ", ") }
        if !methods.isEmpty { context["method"] = methods.map(\.promptValue).joined(separator: ", ") }
        context["level"] = level.rawValue
        return context
    }

    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["state"] = region.rawValue
        answers["water"] = waters.map(\.rawValue).joined(separator: ",")
        answers["method"] = methods.map(\.rawValue).joined(separator: ",")
        answers["baits"] = baits.map(\.rawValue).joined(separator: ",")
        answers["level"] = level.rawValue
    }
}

// MARK: - Gespeicherter Fang (nur auf dem iPhone)

@Model
final class Catch {
    var date: Date = Date()
    var species: String = ""
    var latinName: String = ""
    /// Länge in cm: selbst gemessen oder geschätzt.
    var lengthCm: Double = 0
    var measured: Bool = false
    var weightG: Double = 0
    var baitRaw: String = Bait.other.rawValue
    /// Name des Gewässers (frei eingegeben), z. B. "Ammersee".
    var water: String = ""
    var released: Bool = false
    var note: String = ""
    var minSizeCm: Double = 0
    var verdictRaw: String = Verdict.noRule.rawValue
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: CatchAnalysis, lengthCm: Double, measured: Bool, bait: Bait, water: String, released: Bool, photo: Data?, date: Date = .now) {
        self.date = date
        self.species = analysis.species.commonName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.latinName = analysis.species.latinName
        self.lengthCm = lengthCm
        self.measured = measured
        self.weightG = analysis.weightG
        self.baitRaw = bait.rawValue
        self.water = water.trimmingCharacters(in: .whitespacesAndNewlines)
        self.released = released
        self.minSizeCm = analysis.rules.minSizeCm
        self.verdictRaw = Verdict.evaluate(
            length: lengthCm,
            range: measured ? nil : analysis.lengthLowCm...analysis.lengthHighCm,
            rules: analysis.rules
        ).rawValue
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: CatchAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CatchAnalysis.self, from: $0) }
    }

    var bait: Bait {
        get { Bait(rawValue: baitRaw) ?? .other }
        set { baitRaw = newValue.rawValue }
    }

    var verdict: Verdict { Verdict(rawValue: verdictRaw) ?? .noRule }

    /// Nach einer Änderung der Länge die Einordnung neu berechnen.
    func refreshVerdict() {
        guard let analysis else { return }
        if CatchInsights.speciesKey(species) != CatchInsights.speciesKey(analysis.species.commonName) {
            verdictRaw = Verdict.noRule.rawValue
            return
        }
        verdictRaw = Verdict.evaluate(
            length: lengthCm,
            range: measured ? nil : analysis.lengthLowCm...analysis.lengthHighCm,
            rules: analysis.rules
        ).rawValue
    }

    var displayWater: String { water.isEmpty ? T("water.unknown") : water }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

struct SpeciesRecord: Identifiable, Equatable {
    var id: String { key }
    let key: String
    let name: String
    let count: Int
    let longestCm: Double
    let longestDate: Date
    let longestMeasured: Bool
    let averageCm: Double
}

struct BaitStat: Identifiable, Equatable {
    var id: String { bait.rawValue }
    let bait: Bait
    let count: Int
    /// Art, die mit diesem Köder am häufigsten gefangen wurde.
    let topSpecies: String?
    let averageCm: Double
}

enum CatchInsights {
    static func speciesKey(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Persönliche Rekorde je Art, häufigste Art zuerst.
    static func records(_ catches: [Catch]) -> [SpeciesRecord] {
        let named = catches.filter { !speciesKey($0.species).isEmpty }
        let groups = Dictionary(grouping: named) { speciesKey($0.species) }
        return groups.map { key, group in
            let best = group.max { $0.lengthCm == $1.lengthCm ? $0.date > $1.date : $0.lengthCm < $1.lengthCm }!
            let average = group.map(\.lengthCm).reduce(0, +) / Double(group.count)
            return SpeciesRecord(key: key, name: best.species, count: group.count, longestCm: best.lengthCm,
                                 longestDate: best.date, longestMeasured: best.measured, averageCm: average)
        }
        .sorted { $0.count == $1.count ? $0.longestCm > $1.longestCm : $0.count > $1.count }
    }

    /// Ist diese Länge ein neuer persönlicher Rekord für die Art? (Erster Fang einer Art zählt nicht als Rekord.)
    static func isNewRecord(species: String, lengthCm: Double, among catches: [Catch]) -> Bool {
        let key = speciesKey(species)
        let previous = catches.filter { speciesKey($0.species) == key }.map(\.lengthCm)
        guard let best = previous.max() else { return false }
        return lengthCm > best
    }

    /// Köder-Statistik: Fänge je Köder, erfolgreichster zuerst.
    static func baitStats(_ catches: [Catch]) -> [BaitStat] {
        Dictionary(grouping: catches, by: \.bait).map { bait, group in
            let counts = Dictionary(group.map { ($0.species, 1) }, uniquingKeysWith: +)
            let top = counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
            let average = group.map(\.lengthCm).reduce(0, +) / Double(group.count)
            return BaitStat(bait: bait, count: group.count, topSpecies: top, averageCm: average)
        }
        .sorted { $0.count == $1.count ? $0.bait.rawValue < $1.bait.rawValue : $0.count > $1.count }
    }

    /// Bester Köder für eine Art (für Tipps), `nil` bei weniger als zwei Fängen.
    static func bestBait(for species: String, in catches: [Catch]) -> Bait? {
        let key = speciesKey(species)
        let group = catches.filter { speciesKey($0.species) == key }
        guard group.count >= 2 else { return nil }
        let counts = Dictionary(group.map { ($0.bait, 1) }, uniquingKeysWith: +)
        return counts.max { $0.value == $1.value ? $0.key.rawValue > $1.key.rawValue : $0.value < $1.value }?.key
    }

    static func fishingDays(_ catches: [Catch], calendar: Calendar = .current) -> Int {
        Set(catches.map { calendar.startOfDay(for: $0.date) }).count
    }

    static func waters(_ catches: [Catch]) -> [String] {
        let names = catches.map { $0.water.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        var seen = Set<String>()
        return names.filter { seen.insert(speciesKey($0)).inserted }
    }

    static func releaseShare(_ catches: [Catch]) -> Double {
        guard !catches.isEmpty else { return 0 }
        return Double(catches.filter(\.released).count) / Double(catches.count)
    }

    static func thisYear(_ catches: [Catch], now: Date = .now, calendar: Calendar = .current) -> [Catch] {
        let year = calendar.component(.year, from: now)
        return catches.filter { calendar.component(.year, from: $0.date) == year }
    }

    static func today(_ catches: [Catch], now: Date = .now, calendar: Calendar = .current) -> [Catch] {
        catches.filter { calendar.isDate($0.date, inSameDayAs: now) }
    }

    /// Fangliste eines Jahres als Text zum Teilen, z. B. für die Fangmeldung beim Verein.
    /// Je Gewässer und Art: Anzahl, davon entnommen, Längen.
    static func seasonList(_ catches: [Catch], year: Int, calendar: Calendar = .current) -> String {
        let inYear = catches.filter { calendar.component(.year, from: $0.date) == year }
        var lines = [T("export.title", String(year))]
        guard !inYear.isEmpty else {
            lines.append(T("export.empty"))
            return lines.joined(separator: "\n")
        }
        let byWater = Dictionary(grouping: inYear) { $0.water.isEmpty ? T("water.unknown") : $0.water }
        for water in byWater.keys.sorted() {
            lines.append("")
            lines.append(water)
            let bySpecies = Dictionary(grouping: byWater[water] ?? []) { $0.species }
            for species in bySpecies.keys.sorted() {
                let group = (bySpecies[species] ?? []).sorted { $0.date < $1.date }
                let kept = group.filter { !$0.released }.count
                let lengths = group.map { cm($0.lengthCm) }.joined(separator: ", ")
                lines.append(T("export.line", species, group.count, kept, lengths))
            }
        }
        lines.append("")
        lines.append(T("export.footer"))
        return lines.joined(separator: "\n")
    }

    /// Länge als Text, z. B. "64 cm" oder "31,5 cm".
    static func cm(_ value: Double) -> String {
        let rounded = (value * 2).rounded() / 2
        let text = rounded.truncatingRemainder(dividingBy: 1) == 0 ? rounded.whole : rounded.oneDecimal
        return T("unit.cm", text)
    }

    /// Gewicht als Text, z. B. "1,8 kg" oder "350 g".
    static func weight(_ grams: Double) -> String? {
        guard grams > 0 else { return nil }
        if grams >= 1000 { return T("unit.kg", (grams / 1000).oneDecimal) }
        return T("unit.g", grams.whole)
    }
}
