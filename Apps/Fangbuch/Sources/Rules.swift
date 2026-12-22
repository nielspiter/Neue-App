import Foundation

// MARK: - Geprüfte Regel-Tabellen (Schonzeit, Schonmaß) je Region
//
// Nur Werte, die aus der amtlichen Verordnung abgeschrieben und mit Quelle und Prüfdatum versehen sind.
// Regionen ohne Tabelle zeigen "nicht geprüft" statt einer Zahl. Die KI liefert keine Regeln.

/// Eine Schonzeit. `from`/`to` = nil heißt ganzjährig geschont.
struct SeasonRule: Equatable {
    let from: MonthDay?
    let to: MonthDay?
    /// Gilt nur in bestimmten Gewässern (Schlüssel für `T`), sonst `nil`.
    let area: String?

    static func allYear(area: String? = nil) -> SeasonRule { SeasonRule(from: nil, to: nil, area: area) }
    static func range(_ from: MonthDay, _ to: MonthDay, area: String? = nil) -> SeasonRule { SeasonRule(from: from, to: to, area: area) }

    var isAllYear: Bool { from == nil || to == nil }

    /// Liegt der Tag in der Schonzeit? Schonzeiten über den Jahreswechsel (z. B. 1. Oktober bis 15. März) werden erkannt.
    func contains(_ day: MonthDay) -> Bool {
        guard let from, let to else { return true }
        if from <= to { return day >= from && day <= to }
        return day >= from || day <= to
    }

    var text: String {
        guard let from, let to else { return T("rules.allYear") }
        return T("rules.range", from.text, to.text)
    }
}

struct FishRule: Equatable {
    var minSizeCm: Double?
    var minSizeArea: String?
    var seasons: [SeasonRule]
    /// Obergrenze eines Entnahmefensters (z. B. Hessen: Hecht 50 bis 90 cm), sonst `nil`.
    var maxSizeCm: Double? = nil
    /// Kleinstes Schonmaß, das in irgendeinem Gewässer der Region gilt (bei Maßen „je nach Gewässer“). Darunter ist der Fisch
    /// überall untermaßig, dann heißt es „zurück“ und nicht nur „Gewässer prüfen“.
    var floorCm: Double? = nil

    static let free = FishRule(minSizeCm: nil, minSizeArea: nil, seasons: [])

    var isProtected: Bool { seasons.contains { $0.isAllYear && $0.area == nil } }
}

struct RegionTable {
    let region: FishingRegion
    /// Name der Verordnung, z. B. "AVBayFiG, Anlage".
    let source: String
    let sourceURL: URL
    /// Fassung laut Quelle, z. B. "gültig ab 01.06.2025".
    let version: String
    /// Wann wir die Tabelle mit der Quelle verglichen haben.
    let checked: String
    /// Ablaufdatum: bis dahin muss die Tabelle erneut mit der Quelle verglichen werden. Danach gilt sie als nicht geprüft.
    let reviewBy: String
    /// Nur ausdrücklich eingetragene Arten. Eine Art, die hier fehlt, gilt als nicht geprüft und bekommt nie Grün
    /// (falsche Freigabe ist der schlimmste Fehler); „ohne Schonbestimmung“ steht als `.free` in der Tabelle.
    let rules: [FishSpecies: FishRule]

    /// Ende des Ablauftags (deutsche Zeit).
    var reviewDeadline: Date? {
        let parts = reviewBy.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar.date(from: DateComponents(year: parts[2], month: parts[1], day: parts[0], hour: 23, minute: 59))
    }

    func isCurrent(at now: Date) -> Bool {
        guard let reviewDeadline else { return false }
        return now <= reviewDeadline
    }

    func rule(for species: FishSpecies) -> FishRule? {
        guard species != .other else { return nil }
        return rules[species]
    }
}

enum RulesTables {
    /// Geprüfte Tabelle der Region; eine abgelaufene Tabelle gibt keine Auskunft mehr.
    static func table(for region: FishingRegion, now: Date = .now) -> RegionTable? {
        let table: RegionTable?
        switch region {
        case .by: table = bavaria
        case .nw: table = northRhineWestphalia
        case .ni: table = lowerSaxony
        case .bw: table = badenWuerttemberg
        case .he: table = hesse
        default: table = nil
        }
        guard let table, table.isCurrent(at: now) else { return nil }
        return table
    }

    /// Bayern: AVBayFiG, Anlage (zu §§ 11, 14, 22, 27, 32), Text gilt ab 01.06.2025, verglichen am 28.11.2026.
    /// Gebiete laut Anlage: D = Donau, E = Elbe, R = Rhein, W = Weser.
    static let bavaria = RegionTable(
        region: .by,
        source: "AVBayFiG, Anlage „Schonzeiten, Schonmaße“",
        sourceURL: URL(string: "https://www.gesetze-bayern.de/Content/Document/BayAVFiG-ANL_1")!,
        version: "gültig ab 01.06.2025",
        checked: "28.11.2026",
        reviewBy: "31.12.2027",
        rules: [
            .eel: FishRule(minSizeCm: 50, minSizeArea: "area.by.erw", seasons: [.range(MonthDay(1, 10), MonthDay(31, 12), area: "area.by.erw")]),
            .grayling: FishRule(minSizeCm: 35, seasons: [.range(MonthDay(1, 1), MonthDay(30, 4))]),
            .brown_trout: FishRule(minSizeCm: 26, seasons: [.range(MonthDay(1, 10), MonthDay(15, 3))]),
            .barbel: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 5), MonthDay(30, 6))]),
            .minnow: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 5), MonthDay(30, 6))]),
            .dace: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
            .pike: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 2), MonthDay(30, 4))]),
            .huchen: FishRule(minSizeCm: 90, minSizeArea: "area.by.d", seasons: [.range(MonthDay(15, 2), MonthDay(30, 6), area: "area.by.d")]),
            .carp: FishRule(minSizeCm: 35, seasons: []),
            .bullhead: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 2), MonthDay(30, 4))]),
            .nase: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
            .ide: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
            .rainbow_trout: FishRule(minSizeCm: 26, seasons: [.range(MonthDay(15, 12), MonthDay(15, 3))]),
            .whitefish: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(15, 10), MonthDay(31, 12))]),
            .burbot: FishRule(minSizeCm: 40, seasons: []),
            .asp: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
            .tench: FishRule(minSizeCm: 26, seasons: [.range(MonthDay(1, 5), MonthDay(30, 6))]),
            .lake_trout: FishRule(minSizeCm: 60, minSizeArea: "area.by.dr", seasons: [.range(MonthDay(1, 10), MonthDay(15, 3), area: "area.by.dr")]),
            .char: FishRule(minSizeCm: 30, minSizeArea: "area.by.d", seasons: [.range(MonthDay(1, 10), MonthDay(31, 12), area: "area.by.d")]),
            .zander: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 2), MonthDay(30, 4))]),
            // Ganzjährig geschont (Auswahl der Arten in unserer Liste)
            .salmon: FishRule(minSizeCm: nil, seasons: [.allYear(area: "area.by.erw")]),
            .sea_trout: FishRule(minSizeCm: nil, seasons: [.allYear(area: "area.by.erw")]),
            .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bitterling: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .crucian_carp: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            // Ohne Schonbestimmungen laut Anlage
            .chub: .free, .brook_trout: .free, .bream: .free, .perch: .free, .prussian_carp: .free, .gudgeon: .free,
            .white_bream: .free, .ruffe: .free, .bleak: .free, .roach: .free, .rudd: .free, .catfish: .free, .vimba: .free
        ]
    )

    /// Nordrhein-Westfalen: Landesfischereiverordnung (LFischVO) §§ 1 bis 3, gültig ab 03.07.2026, verglichen am 28.11.2026.
    /// Baden-Württemberg: LFischVO § 1 (landesrecht-bw.de), gültig ab 04.02.2022, verglichen am 28.11.2026.
    static let badenWuerttemberg = RegionTable(
        region: .bw,
        source: "LFischVO Baden-Württemberg § 1",
        sourceURL: URL(string: "https://www.landesrecht-bw.de/perma?j=FischV_BW_!_1")!,
        version: "gültig ab 04.02.2022",
        checked: "28.11.2026",
        reviewBy: "31.12.2027",
        rules: [
            .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .salmon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .sea_trout: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .vimba: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bitterling: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bullhead: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .lake_trout: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(1, 10), MonthDay(28, 2))]),
            // Hochrhein 35 cm, Fließgewässer über 800 m 20 cm, sonst 25 cm: unter 35 cm heißt es "Gewässer prüfen".
            .brown_trout: FishRule(minSizeCm: 35, minSizeArea: "area.bw.trout", seasons: [.range(MonthDay(1, 10), MonthDay(28, 2))], floorCm: 20),
            .rainbow_trout: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 10), MonthDay(28, 2))]),
            .huchen: FishRule(minSizeCm: 70, minSizeArea: "area.bw.danube", seasons: [.range(MonthDay(1, 2), MonthDay(31, 5), area: "area.bw.danube")]),
            .char: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 10), MonthDay(28, 2))]),
            .brook_trout: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 10), MonthDay(28, 2))]),
            .grayling: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 2), MonthDay(30, 4))]),
            .whitefish: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(15, 10), MonthDay(10, 1))]),
            .pike: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 2), MonthDay(15, 5)), .range(MonthDay(1, 2), MonthDay(30, 4), area: "area.bw.main")]),
            .zander: FishRule(minSizeCm: 50, minSizeArea: "area.bw.zander", seasons: [.range(MonthDay(1, 4), MonthDay(15, 5)), .range(MonthDay(1, 2), MonthDay(30, 4), area: "area.bw.main")], floorCm: 45),
            .eel: FishRule(minSizeCm: 50, minSizeArea: "area.bw.rhine", seasons: [.range(MonthDay(15, 9), MonthDay(1, 3), area: "area.bw.rhine")]),
            .burbot: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 11), MonthDay(28, 2))]),
            .carp: FishRule(minSizeCm: 35, seasons: []),
            .tench: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(15, 5), MonthDay(30, 6))]),
            .barbel: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 5), MonthDay(15, 6))]),
            .asp: FishRule(minSizeCm: 40, minSizeArea: "area.bw.danube", seasons: [.range(MonthDay(1, 3), MonthDay(31, 5), area: "area.bw.danube")]),
            .nase: FishRule(minSizeCm: 35, seasons: [.range(MonthDay(15, 3), MonthDay(31, 5))]),
            .ide: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 4), MonthDay(31, 5))])
        ]
    )

    /// Hessen: HFischV §§ 1–2 (rv.hessenrecht.hessen.de), vom 14.04.2023, gültig ab 29.04.2023, verglichen am 28.11.2026.
    /// Entnahmemaße sind Fenster (z. B. Hecht 50 bis 90 cm).
    static let hesse = RegionTable(
        region: .he,
        source: "HFischV Hessen §§ 1–2",
        sourceURL: URL(string: "https://www.rv.hessenrecht.hessen.de/perma?j=FischSchutzV_HE_!_2")!,
        version: "gültig ab 29.04.2023",
        checked: "28.11.2026",
        reviewBy: "31.12.2027",
        rules: [
            .salmon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bitterling: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .minnow: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .crucian_carp: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bullhead: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .burbot: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .whitefish: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .vimba: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .eel: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 9), MonthDay(1, 3))], maxSizeCm: 70),
            .grayling: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(15, 5))], maxSizeCm: 45),
            .brown_trout: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 10), MonthDay(31, 3))], maxSizeCm: 60),
            .sea_trout: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 10), MonthDay(31, 3))], maxSizeCm: 60),
            .lake_trout: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 10), MonthDay(31, 3))], maxSizeCm: 60),
            .barbel: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 5), MonthDay(30, 6))], maxSizeCm: 60),
            .pike: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(1, 2), MonthDay(15, 4))], maxSizeCm: 90),
            // Die Verordnung nennt den Karpfen nur als Wildform; für Zuchtformen gilt die Zeile nicht.
            .carp: FishRule(minSizeCm: 45, minSizeArea: "area.he.carp",
                            seasons: [.range(MonthDay(15, 3), MonthDay(31, 5), area: "area.he.carp")], maxSizeCm: 60),
            .nase: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(15, 3), MonthDay(30, 4))], maxSizeCm: 40),
            .rudd: FishRule(minSizeCm: 20, seasons: [.range(MonthDay(15, 3), MonthDay(31, 5))], maxSizeCm: 30),
            .tench: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(1, 5), MonthDay(30, 6))], maxSizeCm: 45),
            .zander: FishRule(minSizeCm: 50, seasons: [])
        ]
    )

    /// Niedersachsen: Binnenfischereiordnung §§ 2–4 (NI-VORIS), zuletzt geändert 22.12.2005, verglichen am 28.11.2026.
    /// Lachs, Meerforelle, Nase, Rapfen, Stör: Fangverbot (§ 2 Abs. 1), Ausnahme nur in gemeldeten Besatzgewässern.
    static let lowerSaxony = RegionTable(
        region: .ni,
        source: "Binnenfischereiordnung Niedersachsen §§ 2–4",
        sourceURL: URL(string: "https://voris.wolterskluwer-online.de/browse/document/751daf31-eede-3fb0-a0fe-25e309897a50")!,
        version: "zuletzt geändert am 22.12.2005",
        checked: "28.11.2026",
        reviewBy: "31.12.2027",
        rules: [
            .salmon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .sea_trout: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .nase: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .asp: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bullhead: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .minnow: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bitterling: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .pike: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 2), MonthDay(15, 4))]),
            .zander: FishRule(minSizeCm: 35, seasons: [.range(MonthDay(15, 3), MonthDay(30, 4))]),
            .eel: FishRule(minSizeCm: 35, minSizeArea: "area.ni.eel", seasons: [], floorCm: 28),
            .brown_trout: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(15, 10), MonthDay(15, 2))]),
            .rainbow_trout: FishRule(minSizeCm: 25, seasons: []),
            .grayling: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(15, 5))]),
            .barbel: FishRule(minSizeCm: 35, seasons: []),
            .burbot: FishRule(minSizeCm: 35, seasons: []),
            .catfish: FishRule(minSizeCm: 50, seasons: [])
        ]
    )

    static let northRhineWestphalia = RegionTable(
        region: .nw,
        source: "LFischVO NRW §§ 1–3",
        sourceURL: URL(string: "https://recht.nrw.de/lrgv/rechtsverordnung/03072026-landesfischereiverordnung-lfischvo/")!,
        version: "gültig ab 03.07.2026",
        checked: "28.11.2026",
        reviewBy: "31.12.2027",
        rules: [
            .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bullhead: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .burbot: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .minnow: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .bitterling: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .salmon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .sea_trout: FishRule(minSizeCm: nil, seasons: [.allYear()]),
            .brown_trout: FishRule(minSizeCm: 25, seasons: [.range(MonthDay(20, 10), MonthDay(15, 3))]),
            .lake_trout: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(20, 10), MonthDay(15, 3))]),
            .char: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(20, 10), MonthDay(15, 3))]),
            .eel: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(1, 10), MonthDay(1, 3), area: "area.nw.rhine")]),
            .grayling: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4)), .allYear(area: "area.nw.grayling")]),
            .nase: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
            .zander: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 4), MonthDay(31, 5))]),
            .barbel: FishRule(minSizeCm: 35, seasons: [.range(MonthDay(15, 5), MonthDay(15, 6))]),
            .pike: FishRule(minSizeCm: 45, seasons: [.range(MonthDay(15, 2), MonthDay(30, 4))]),
            .carp: FishRule(minSizeCm: 35, seasons: []),
            .ide: FishRule(minSizeCm: 25, seasons: []),
            .tench: FishRule(minSizeCm: 25, seasons: [])
        ]
    )
}

// MARK: - Einordnung (rechnet das Gerät, nie die KI)

/// Was über die Länge bekannt ist.
enum LengthInfo: Equatable {
    case measured(Double)
    case estimated(low: Double, mid: Double, high: Double)
    case unknown

    var best: Double? {
        switch self {
        case .measured(let value): return value
        case .estimated(_, let mid, _): return mid
        case .unknown: return nil
        }
    }
}

enum Verdict: String, CaseIterable {
    case protected, closedSeason, undersized, oversized, borderline, measure, confirmSpecies, checkArea, notVerified, legal

    var title: String { T("verdict.\(rawValue)") }
    var detail: String { T("verdict.\(rawValue).d") }
    var symbol: String {
        switch self {
        case .protected: return "nosign"
        case .closedSeason: return "calendar.badge.exclamationmark"
        case .undersized, .oversized: return "arrow.uturn.backward.circle.fill"
        case .borderline, .measure: return "ruler"
        case .confirmSpecies: return "questionmark.circle.fill"
        case .checkArea: return "map"
        case .notVerified: return "doc.text.magnifyingglass"
        case .legal: return "checkmark.seal.fill"
        }
    }
    /// Sollte der Fisch zurückgesetzt werden?
    var suggestsRelease: Bool { self == .protected || self == .closedSeason || self == .undersized || self == .oversized }
    /// Grün nur, wenn wirklich alles laut Tabelle passt.
    var isGreen: Bool { self == .legal }
    /// Ampel in einem Wort: „Laut Tabelle maßig“ (nie eine Erlaubnis), „Zurücksetzen“ oder „Noch offen“.
    var decision: String {
        if isGreen { return T("decision.keep") }
        if suggestsRelease { return T("decision.release") }
        return T("decision.open")
    }
    /// Je kleiner, desto strenger.
    var strictness: Int { Verdict.allCases.firstIndex(of: self) ?? 0 }
}

struct RuleOutcome: Equatable {
    let verdict: Verdict
    let rule: FishRule?
    let tableFound: Bool
    /// Hinweis auf ein Gebiet, für das eine strengere Regel gilt (Schlüssel für `T`).
    let areaNote: String?
    /// Verwechslungsart, deren strengere Regel gilt, solange die Art nicht bestätigt ist.
    var lookalike: FishSpecies? = nil
}

enum RuleCheck {
    /// Einordnung mit eigener Vereins- oder Gewässerregel: Die strengere Einordnung zählt.
    static func evaluate(species: FishSpecies, region: FishingRegion, date: Date, length: LengthInfo,
                         club: ClubRule?, calendar: Calendar = .current) -> RuleOutcome {
        let primary = evaluate(species: species, region: region, date: date, length: length, calendar: calendar)
        return applying(club, to: primary, date: date, length: length, calendar: calendar)
    }

    static func applying(_ club: ClubRule?, to primary: RuleOutcome, date: Date, length: LengthInfo,
                         calendar: Calendar = .current) -> RuleOutcome {
        guard let club, !club.isEmpty else { return primary }
        var verdict = Verdict.legal
        if let season = club.season, season.contains(MonthDay(date: date, calendar: calendar)) {
            verdict = .closedSeason
        } else if let min = club.minSize {
            verdict = sizeVerdict(min: min, length: length)
        }
        guard verdict.strictness < primary.verdict.strictness else { return primary }
        return RuleOutcome(verdict: verdict, rule: primary.rule, tableFound: primary.tableFound, areaNote: "club.applied")
    }

    /// Einordnung einer Art an einem Tag in einer Region.
    static func evaluate(species: FishSpecies, region: FishingRegion, date: Date, length: LengthInfo,
                         calendar: Calendar = .current) -> RuleOutcome {
        guard let table = RulesTables.table(for: region) else {
            return RuleOutcome(verdict: .notVerified, rule: nil, tableFound: false, areaNote: nil)
        }
        guard let rule = table.rule(for: species) else {
            return RuleOutcome(verdict: .notVerified, rule: nil, tableFound: true, areaNote: nil)
        }
        let day = MonthDay(date: date, calendar: calendar)
        var areaNote: String?
        for season in rule.seasons where season.contains(day) {
            if let area = season.area {
                areaNote = area
            } else {
                return RuleOutcome(verdict: season.isAllYear ? .protected : .closedSeason, rule: rule, tableFound: true, areaNote: nil)
            }
        }
        if let min = rule.minSizeCm {
            if let floor = rule.floorCm, sizeVerdict(min: floor, length: length) == .undersized {
                return RuleOutcome(verdict: .undersized, rule: rule, tableFound: true, areaNote: rule.minSizeArea)
            }
            let verdict = sizeVerdict(min: min, length: length)
            if verdict != .legal {
                if let area = rule.minSizeArea, verdict == .undersized {
                    return RuleOutcome(verdict: .checkArea, rule: rule, tableFound: true, areaNote: area)
                }
                return RuleOutcome(verdict: verdict, rule: rule, tableFound: true, areaNote: areaNote ?? rule.minSizeArea)
            }
        }
        if let max = rule.maxSizeCm {
            let verdict = maxSizeVerdict(max: max, length: length)
            if verdict != .legal {
                if let area = rule.minSizeArea, verdict == .oversized {
                    return RuleOutcome(verdict: .checkArea, rule: rule, tableFound: true, areaNote: area)
                }
                return RuleOutcome(verdict: verdict, rule: rule, tableFound: true, areaNote: areaNote ?? rule.minSizeArea)
            }
        }
        if let areaNote {
            return RuleOutcome(verdict: .checkArea, rule: rule, tableFound: true, areaNote: areaNote)
        }
        return RuleOutcome(verdict: .legal, rule: rule, tableFound: true, areaNote: rule.minSizeArea)
    }

    /// Obergrenze eines Entnahmefensters: größere Fische zurücksetzen, knapp darunter nachmessen.
    static func maxSizeVerdict(max: Double, length: LengthInfo) -> Verdict {
        switch length {
        case .unknown:
            return .measure
        case .estimated(let low, _, let high):
            if low > max { return .oversized }
            return high > max ? .borderline : .measure
        case .measured(let value):
            if value > max { return .oversized }
            return max - value < 1 ? .borderline : .legal
        }
    }

    static func sizeVerdict(min: Double, length: LengthInfo) -> Verdict {
        switch length {
        case .unknown:
            return .measure
        case .estimated(let low, let mid, let high):
            // Geschätzte Längen geben nie Grün (Freigabetest, Sperrfehler 2): darüber heißt es "bitte messen".
            if low < min && high >= min { return .borderline }
            return mid < min ? .undersized : .measure
        case .measured(let value):
            if value < min { return .undersized }
            return value - min < 1 ? .borderline : .legal
        }
    }

    /// Art aus dem Foto: Solange der Nutzer sie nicht bestätigt hat ("confirmed"), gibt es kein Grün,
    /// sondern "Art bestätigen" (oder die strengere Einordnung). `alternatives` bleibt für die Anzeige.
    static func evaluate(species: FishSpecies, confidence: String, alternatives: [FishSpecies], region: FishingRegion,
                         date: Date, length: LengthInfo, club: ClubRule? = nil, calendar: Calendar = .current) -> RuleOutcome {
        let primary = evaluate(species: species, region: region, date: date, length: length, club: club, calendar: calendar)
        // Unbestätigte Art: Hat eine Verwechslungsart eine strengere Regel (zurücksetzen), gilt bis zur Bestätigung diese.
        if confidence != "confirmed" {
            let stricter = alternatives
                .filter { $0 != species && $0 != .other }
                .map { ($0, evaluate(species: $0, region: region, date: date, length: length, calendar: calendar)) }
                .filter { $0.1.verdict.suggestsRelease && $0.1.verdict.strictness < primary.verdict.strictness }
                .min { $0.1.verdict.strictness < $1.1.verdict.strictness }
            if let (alternative, outcome) = stricter {
                return RuleOutcome(verdict: outcome.verdict, rule: outcome.rule, tableFound: outcome.tableFound,
                                   areaNote: outcome.areaNote, lookalike: alternative)
            }
        }
        guard primary.verdict.isGreen else { return primary }
        // Grün nur für eine vom Nutzer bestätigte Art (Freigabetest, Sperrfehler 3).
        if confidence != "confirmed" || species == .other {
            return RuleOutcome(verdict: .confirmSpecies, rule: primary.rule, tableFound: primary.tableFound, areaNote: primary.areaNote)
        }
        return primary
    }

    /// Nächste Beginne und Enden von Schonzeiten für die Erinnerungen (ohne Gebiets-Sonderfälle).
    static func upcomingSeasonEvents(targets: [FishSpecies], region: FishingRegion, after now: Date,
                                     calendar: Calendar = .current) -> [(id: String, date: Date, species: FishSpecies, starts: Bool)] {
        guard let table = RulesTables.table(for: region) else { return [] }
        var events: [(id: String, date: Date, species: FishSpecies, starts: Bool)] = []
        for species in targets {
            guard let rule = table.rule(for: species) else { continue }
            for (index, season) in rule.seasons.enumerated() where season.area == nil && !season.isAllYear {
                if let from = season.from, let date = from.next(after: now, calendar: calendar) {
                    events.append(("season.\(species.rawValue).\(index).start", date, species, true))
                }
                if let to = season.to, let end = to.next(after: now, calendar: calendar),
                   let date = calendar.date(byAdding: .day, value: 1, to: end) {
                    events.append(("season.\(species.rawValue).\(index).end", date, species, false))
                }
            }
        }
        return events.sorted { $0.date < $1.date }
    }
}

// MARK: - Eigene Vereins- oder Gewässerregel (nur auf dem iPhone)

struct ClubRule: Codable, Equatable {
    /// Schonmaß in cm, 0 = keins.
    var minSizeCm: Double = 0
    /// Schonzeit als Tag/Monat, 0 = keine.
    var fromDay = 0, fromMonth = 0, toDay = 0, toMonth = 0

    var minSize: Double? { minSizeCm > 0 ? minSizeCm : nil }
    var season: SeasonRule? {
        guard (1...12).contains(fromMonth), (1...12).contains(toMonth), fromDay > 0, toDay > 0 else { return nil }
        return .range(MonthDay(fromDay, fromMonth), MonthDay(toDay, toMonth))
    }
    var isEmpty: Bool { minSize == nil && season == nil }

    var summary: String {
        var parts: [String] = []
        if let min = minSize { parts.append(CatchInsights.cm(min)) }
        if let season { parts.append(season.text) }
        return parts.joined(separator: " · ")
    }
}

enum ClubRules {
    static let storageKey = "fangbuch.clubRules"

    static func all(_ raw: String? = UserDefaults.standard.string(forKey: storageKey)) -> [String: ClubRule] {
        guard let raw, let data = raw.data(using: .utf8),
              let rules = try? JSONDecoder().decode([String: ClubRule].self, from: data) else { return [:] }
        return rules
    }

    static func rule(for species: FishSpecies) -> ClubRule? {
        all()[species.rawValue].flatMap { $0.isEmpty ? nil : $0 }
    }

    static func set(_ rule: ClubRule?, for species: FishSpecies) {
        var rules = all()
        rules[species.rawValue] = (rule?.isEmpty ?? true) ? nil : rule
        if let data = try? JSONEncoder().encode(rules), let raw = String(data: data, encoding: .utf8) {
            UserDefaults.standard.set(raw, forKey: storageKey)
        }
    }
}
