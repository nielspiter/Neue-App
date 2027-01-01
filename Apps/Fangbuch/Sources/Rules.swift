import Foundation

// MARK: - Regel-Tabellen (Schonzeit, Schonmaß) je Region
//
// Jeder Eintrag trägt, ob er am amtlichen Text belegt ist (`RegionTable.proofs`). Ohne Beleg gibt es nie Grün, kein
// Prüfdatum und keine Erinnerung, sondern einmal den Hinweis „noch nicht am amtlichen Text bestätigt“ mit Verweis dorthin.
// Stand 30.12.2026: Belegt sind Bayern, Nordrhein-Westfalen, Hessen und Niedersachsen, nicht Baden-Württemberg (amtlicher Text
// nicht erreichbar). Auszüge aus Suchtreffern sind kein Beleg.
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
    /// Der 29. Februar gehört zu einer Schonzeit, die am 28. Februar endet (gemeint ist „Ende Februar“).
    func contains(_ date: MonthDay) -> Bool {
        guard let from, let to else { return true }
        let day = date == MonthDay(29, 2) && to == MonthDay(28, 2) ? to : date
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
}

/// Beleg eines Eintrags: Wann Schonzeit und Schonmaß mit dem Wortlaut auf der amtlichen Seite verglichen wurden und wo es dort steht.
/// Verglichen heißt: der ganze amtliche Text lag vor. Auszüge aus Suchtreffern, Presse, Vereinsseiten, ältere Fassungen und
/// Gedächtnis sind kein Beleg.
struct RuleProof: Equatable {
    /// Tag des Vergleichs, z. B. "22.12.2026".
    let checked: String
    /// Fundstelle, z. B. "Anlage Nr. 2.13".
    let place: String
}

struct RegionTable {
    let region: FishingRegion
    /// Name der Verordnung, z. B. "AVBayFiG, Anlage".
    let source: String
    let sourceURL: URL
    /// Fassung laut Quelle, z. B. "gültig ab 01.06.2025".
    let version: String
    /// Erster Tag, für den diese Fassung gilt. Frühere Fänge werden nicht mit ihr beurteilt.
    let validFrom: String
    /// Ablaufdatum: bis dahin muss die Tabelle erneut mit der Quelle verglichen werden. Danach gilt sie als nicht geprüft.
    let reviewBy: String
    /// Wo die Tabelle nicht gilt (Schlüssel für `T`), steht immer sichtbar dabei: Bodensee, Küste.
    var scopeNote: String? = nil
    /// Nur ausdrücklich eingetragene Arten. Eine Art, die hier fehlt, gilt als nicht geprüft und bekommt nie Grün
    /// (falsche Freigabe ist der schlimmste Fehler); „ohne Schonbestimmung“ steht als `.free` in der Tabelle.
    let rules: [FishSpecies: FishRule]
    /// Am amtlichen Text belegte Einträge. Wer hier fehlt, ist unbelegt (Voreinstellung) und bekommt nie Grün.
    /// Vergleichsliste mit den noch offenen Zeilen: `Apps/Fangbuch/APP.md`, „Regel-Tabellen“.
    let proofs: [FishSpecies: RuleProof]

    /// „31.12.2027“ als Zeitpunkt (deutsche Zeit).
    static func date(_ text: String, endOfDay: Bool) -> Date? {
        let parts = text.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return WaterTime.central.date(from: DateComponents(year: parts[2], month: parts[1], day: parts[0],
                                                  hour: endOfDay ? 23 : 0, minute: endOfDay ? 59 : 0))
    }

    /// Ende des Ablauftags (deutsche Zeit).
    var reviewDeadline: Date? { Self.date(reviewBy, endOfDay: true) }

    func isCurrent(at now: Date) -> Bool {
        guard let reviewDeadline else { return false }
        return now <= reviewDeadline
    }

    /// Darf ein Fang von diesem Tag mit dieser Fassung beurteilt werden?
    func covers(_ date: Date) -> Bool {
        guard let start = Self.date(validFrom, endOfDay: false) else { return false }
        return date >= start && isCurrent(at: date)
    }

    func proof(for species: FishSpecies) -> RuleProof? { rules[species] == nil ? nil : proofs[species] }

    /// Nur das Kürzel der Verordnung („AVBayFiG“) für die eine Zeile der Fangkarte; der volle Name steht auf dem Blatt zur Regel.
    var shortSource: String {
        let first = String(source.prefix { $0 != "," && $0 != " " })
        return first == "Binnenfischereiordnung" ? "BiFischO" : first
    }

    /// Quelle und Stand der Belege in einer Zeile.
    var coverageText: String {
        hasProofs ? T("rules.coverage", source, version, provenCount, rules.count) : T("rules.table.unproven", source)
    }

    /// Ist überhaupt ein Eintrag belegt? Wenn nicht, sagt das ein Satz je Seite statt einer Marke an jeder Zeile.
    var hasProofs: Bool { provenCount > 0 }

    /// Zahl der belegten Einträge.
    var provenCount: Int { rules.keys.filter { proof(for: $0) != nil }.count }

    func rule(for species: FishSpecies) -> FishRule? {
        guard species != .other else { return nil }
        return rules[species]
    }
}

/// Gewässer, für die die Landestabelle nicht gilt, erkannt am eingetragenen Namen (reine Logik, getestet).
enum WaterScope {
    /// Hinweis (Schlüssel für `T`), wenn die Tabelle der Region an diesem Gewässer nichts sagt, sonst `nil`.
    static func exclusion(water: String, region: FishingRegion) -> String? {
        let name = water.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        func matches(_ words: [String]) -> Bool { words.contains { name.contains($0) } }
        switch region {
        case .bw, .by: return matches(lake) ? "scope.lake.here" : nil
        case .ni: return matches(coast) ? "scope.coast.here" : nil
        default: return nil
        }
    }

    private static let lake = ["bodensee", "obersee", "untersee", "uberlinger see", "ueberlinger see", "gnadensee", "lake constance",
                               "lac de constance", "costanza", "constanza", "constanca", "bodenmeer", "bodenskie"]
    private static let coast = ["nordsee", "wattenmeer", "jadebusen", "dollart", "kuste", "kueste", "deutsche bucht",
                                "außenweser", "aussenweser", "außenems", "aussenems", "außenelbe", "aussenelbe",
                                "north sea", "mer du nord", "mar del norte", "mare del nord", "mar do norte", "noordzee", "morze połnocne",
                                "morze polnocne"]
}

enum RulesTables {
    /// Tag, an dem die belegten Einträge mit dem amtlichen Text verglichen wurden.
    private static let compared = "30.12.2026"

    /// Belege eines Vergleichs: je Art die Fundstelle im amtlichen Text.
    private static func proofs(_ places: [FishSpecies: String]) -> [FishSpecies: RuleProof] {
        places.mapValues { RuleProof(checked: compared, place: $0) }
    }

    #if DEBUG
    /// Nur für Tests: eigene Tabellen mit Beleg, um den Weg zu Grün, Prüftag und Erinnerung zu prüfen. In der App immer leer.
    static var testTables: [FishingRegion: RegionTable] = [:]
    #endif

    /// Tabelle der Region; eine abgelaufene Tabelle gibt keine Auskunft mehr.
    static func table(for region: FishingRegion, now: Date = .now) -> RegionTable? {
        var table = shipped(region)
        #if DEBUG
        table = testTables[region] ?? table
        #endif
        guard let table, table.isCurrent(at: now) else { return nil }
        return table
    }

    /// Ausgelieferte Tabelle der Region.
    static func shipped(_ region: FishingRegion) -> RegionTable? {
        switch region {
        case .by: return bavaria
        case .nw: return northRhineWestphalia
        case .ni: return lowerSaxony
        case .bw: return badenWuerttemberg
        case .he: return hesse
        default: return nil
        }
    }

    // Fundstellen der Belege. Verglichen wurde mit: gesetze-bayern.de (Anlage, gilt ab 01.06.2025), recht.nrw.de (LFischVO,
    // Fassung 03.07.2026), rp-kassel.hessen.de (HFischV 14.04.2023) mit starweb.hessen.de GVBl. 2025 Nr. 110 (Änderung
    // 16.12.2025 betrifft nur §§ 18 und 34) und NI-VORIS (BiFischO §§ 2 bis 4). Baden-Württemberg: kein Beleg.

    private static let bavariaPlaces: [FishSpecies: String] = [
        .eel: "Anlage Nr. 2.30", .grayling: "Anlage Nr. 2.31", .brown_trout: "Anlage Nr. 2.32", .barbel: "Anlage Nr. 2.33",
        .minnow: "Anlage Nr. 2.34", .dace: "Anlage Nr. 2.35", .pike: "Anlage Nr. 2.36", .huchen: "Anlage Nr. 2.37",
        .carp: "Anlage Nr. 2.38", .bullhead: "Anlage Nr. 2.39", .nase: "Anlage Nr. 2.41", .ide: "Anlage Nr. 2.42",
        .rainbow_trout: "Anlage Nr. 2.43", .whitefish: "Anlage Nr. 2.44", .burbot: "Anlage Nr. 2.45", .asp: "Anlage Nr. 2.46",
        .tench: "Anlage Nr. 2.47", .lake_trout: "Anlage Nr. 2.48", .char: "Anlage Nr. 2.49", .zander: "Anlage Nr. 2.50",
        .salmon: "Anlage Nr. 2.3", .sea_trout: "Anlage Nr. 2.15", .sturgeon: "Anlage Nr. 2.4", .bitterling: "Anlage Nr. 2.6",
        .crucian_carp: "Anlage Nr. 2.13", .chub: "Anlage Nr. 2.51", .brook_trout: "Anlage Nr. 2.52", .bream: "Anlage Nr. 2.54",
        .perch: "Anlage Nr. 2.56", .prussian_carp: "Anlage Nr. 2.57", .gudgeon: "Anlage Nr. 2.58", .white_bream: "Anlage Nr. 2.59",
        .ruffe: "Anlage Nr. 2.60", .bleak: "Anlage Nr. 2.61", .roach: "Anlage Nr. 2.63", .rudd: "Anlage Nr. 2.64",
        .catfish: "Anlage Nr. 2.65", .vimba: "Anlage Nr. 2.66"
    ]

    private static let northRhineWestphaliaPlaces: [FishSpecies: String] = [
        .sturgeon: "§ 1", .bullhead: "§ 1", .burbot: "§ 1", .minnow: "§ 1",
        .bitterling: "§ 1", .salmon: "§ 1", .sea_trout: "§ 1", .brown_trout: "§§ 2, 3",
        .lake_trout: "§§ 2, 3", .char: "§§ 2, 3", .eel: "§§ 2, 3", .nase: "§§ 2, 3",
        .zander: "§§ 2, 3", .barbel: "§§ 2, 3", .pike: "§§ 2, 3", .grayling: "§§ 1a, 2, 3",
        .carp: "§ 3", .ide: "§ 3", .tench: "§ 3"
    ]

    private static let hessePlaces: [FishSpecies: String] = [
        .salmon: "§ 1", .sturgeon: "§ 1", .bitterling: "§ 1", .minnow: "§ 1",
        .crucian_carp: "§ 1", .bullhead: "§ 1", .burbot: "§ 1", .whitefish: "§ 1",
        .vimba: "§ 1", .eel: "§ 2", .grayling: "§ 2", .brown_trout: "§ 2",
        .sea_trout: "§ 2", .lake_trout: "§ 2", .barbel: "§ 2", .pike: "§ 2",
        .carp: "§ 2", .nase: "§ 2", .rudd: "§ 2", .tench: "§ 2",
        .zander: "§ 2"
    ]

    private static let lowerSaxonyPlaces: [FishSpecies: String] = [
        .salmon: "§ 2", .sea_trout: "§ 2", .nase: "§ 2", .asp: "§ 2",
        .sturgeon: "§ 2", .bullhead: "§ 2", .minnow: "§ 2", .bitterling: "§ 2",
        .pike: "§§ 3, 4", .zander: "§§ 3, 4", .brown_trout: "§§ 3, 4", .grayling: "§§ 3, 4",
        .eel: "§ 3", .rainbow_trout: "§ 3", .barbel: "§ 3", .burbot: "§ 3",
        .catfish: "§ 3"
    ]

    /// Bayern: AVBayFiG, Anlage (zu §§ 11, 14, 22, 27, 32), Text gilt ab 01.06.2025.
    /// Gebiete laut Anlage: D = Donau, E = Elbe, R = Rhein, W = Weser.
    static let bavaria = RegionTable(
        region: .by,
        source: "AVBayFiG, Anlage „Schonzeiten, Schonmaße“",
        sourceURL: URL(string: "https://www.gesetze-bayern.de/Content/Document/BayAVFiG-ANL_1")!,
        version: "gültig ab 01.06.2025",
        validFrom: "01.06.2025",
        reviewBy: "31.12.2027",
        scopeNote: "scope.lake",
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
        ],
        proofs: proofs(bavariaPlaces)
    )

    /// Baden-Württemberg: LFischVO § 1 (landesrecht-bw.de), gültig ab 04.02.2022.
    static let badenWuerttemberg = RegionTable(
        region: .bw,
        source: "LFischVO Baden-Württemberg § 1",
        sourceURL: URL(string: "https://www.landesrecht-bw.de/perma?j=FischV_BW_!_1")!,
        version: "gültig ab 04.02.2022",
        validFrom: "04.02.2022",
        reviewBy: "31.12.2027",
        scopeNote: "scope.lake",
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
        ],
        proofs: [:]
    )

    /// Hessen: HFischV §§ 1–2 (rv.hessenrecht.hessen.de), vom 14.04.2023, gültig ab 29.04.2023.
    /// Entnahmemaße sind Fenster (z. B. Hecht 50 bis 90 cm).
    static let hesse = RegionTable(
        region: .he,
        source: "HFischV Hessen §§ 1–2",
        sourceURL: URL(string: "https://www.rv.hessenrecht.hessen.de/perma?j=FischSchutzV_HE_!_2")!,
        version: "gültig ab 29.04.2023, geändert am 16.12.2025",
        validFrom: "29.04.2023",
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
        ],
        proofs: proofs(hessePlaces)
    )

    /// Niedersachsen: Binnenfischereiordnung §§ 2–4 (NI-VORIS), zuletzt geändert 22.12.2005.
    /// Lachs, Meerforelle, Nase, Rapfen, Stör: Fangverbot (§ 2 Abs. 1), Ausnahme nur in gemeldeten Besatzgewässern.
    static let lowerSaxony = RegionTable(
        region: .ni,
        source: "Binnenfischereiordnung Niedersachsen §§ 2–4",
        sourceURL: URL(string: "https://voris.wolterskluwer-online.de/browse/document/751daf31-eede-3fb0-a0fe-25e309897a50")!,
        version: "zuletzt geändert am 22.12.2005",
        validFrom: "22.12.2005",
        reviewBy: "31.12.2027",
        scopeNote: "scope.inland",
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
        ],
        proofs: proofs(lowerSaxonyPlaces)
    )

    /// Nordrhein-Westfalen: Landesfischereiverordnung (LFischVO) §§ 1 bis 3, gültig ab 03.07.2026.
    static let northRhineWestphalia = RegionTable(
        region: .nw,
        source: "LFischVO NRW §§ 1–3",
        sourceURL: URL(string: "https://recht.nrw.de/lrgv/rechtsverordnung/03072026-landesfischereiverordnung-lfischvo/")!,
        version: "gültig ab 03.07.2026",
        validFrom: "03.07.2026",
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
        ],
        proofs: proofs(northRhineWestphaliaPlaces)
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

    /// Geschätzte Spanne von bis; gemessen, unbekannt oder ohne echte Spanne `nil`.
    var span: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = self, low < high { return low...high }
        return nil
    }
}

enum Verdict: String, CaseIterable {
    case protected, closedSeason, undersized, oversized, borderline, measure, confirmSpecies, checkArea, notVerified, legal

    var title: String { T("verdict.\(rawValue)") }
    /// Was zu tun ist; nur wo die Tabelle allein keine Antwort hat, sonst leer.
    var detail: String {
        switch self {
        case .confirmSpecies: return T("verdict.confirmSpecies.d")
        case .checkArea: return T("verdict.checkArea.d")
        default: return ""
        }
    }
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
    /// Der verwendete Eintrag ist nicht am amtlichen Text belegt.
    var unproven = false
    /// Verwechslungsart aus der festen Liste, die an diesem Tag geschont ist: ein deutlicher Hinweis, kein Urteil.
    var mayBeClosed: FishSpecies? = nil
    /// Verwechslungsarten aus der festen Liste, deren Schonzeit an diesem Tag nur in bestimmten Gewässern läuft.
    var closedInArea: [FishSpecies] = []
    /// Die Art ist nur ein Vorschlag aus dem Foto. Dann gibt es weder Haken noch „Entnommen“ als Vorauswahl.
    var needsSpecies = false
}

enum RuleCheck {
    /// Schonzeiten gelten nach deutschem Kalendertag. Darum zählt die deutsche Zeit, auch wenn das iPhone gerade in einer anderen
    /// Zeitzone ist: Sonst bekäme ein Fang vom letzten Schontag im Urlaub plötzlich ein anderes Urteil.
    static let calendar: Calendar = WaterTime.central

    /// Einordnung mit eigener Vereins- oder Gewässerregel: Die strengere Einordnung zählt.
    static func evaluate(species: FishSpecies, region: FishingRegion, date: Date, length: LengthInfo,
                         water: String = "", club: ClubRule?, calendar: Calendar = RuleCheck.calendar) -> RuleOutcome {
        let primary = evaluate(species: species, region: region, date: date, length: length, water: water, calendar: calendar)
        return applying(club, to: primary, date: date, length: length, calendar: calendar)
    }

    static func applying(_ club: ClubRule?, to primary: RuleOutcome, date: Date, length: LengthInfo,
                         calendar: Calendar = RuleCheck.calendar) -> RuleOutcome {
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

    /// Einordnung einer Art an einem Tag in einer Region. Grün nur aus einem am amtlichen Text belegten Eintrag, der am Fangtag
    /// galt, und nie an einem Gewässer mit eigener Verordnung. Strenge Urteile bleiben auch ohne Beleg stehen, mit Hinweis.
    static func evaluate(species: FishSpecies, region: FishingRegion, date: Date, length: LengthInfo,
                         water: String = "", calendar: Calendar = RuleCheck.calendar) -> RuleOutcome {
        guard let table = RulesTables.table(for: region) else {
            return RuleOutcome(verdict: .notVerified, rule: nil, tableFound: false, areaNote: nil)
        }
        func noAnswer(_ note: String?) -> RuleOutcome {
            RuleOutcome(verdict: .notVerified, rule: nil, tableFound: true, areaNote: note)
        }
        if let excluded = WaterScope.exclusion(water: water, region: region) { return noAnswer(excluded) }
        guard let rule = table.rule(for: species) else { return noAnswer(nil) }
        guard table.covers(date) else { return noAnswer("rules.before") }
        var outcome = computed(rule, date: date, length: length, calendar: calendar)
        outcome.unproven = table.proof(for: species) == nil
        if species == .whitefish, region == .by || region == .bw, !outcome.verdict.suggestsRelease {
            return RuleOutcome(verdict: .checkArea, rule: rule, tableFound: true, areaNote: "scope.lake.whitefish", unproven: outcome.unproven)
        }
        if outcome.unproven, outcome.verdict == .legal || outcome.verdict == .measure {
            return RuleOutcome(verdict: .notVerified, rule: rule, tableFound: true, areaNote: outcome.areaNote, unproven: true)
        }
        return outcome
    }

    /// Was ein Tabelleneintrag rechnerisch ergibt, ohne Blick auf Beleg, Fassung und Gewässer. Nie direkt anzeigen.
    static func computed(_ rule: FishRule, date: Date, length: LengthInfo, calendar: Calendar = RuleCheck.calendar) -> RuleOutcome {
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
            // Geschätzt über dem Mindestmaß heißt nur "bitte messen": Dann entscheidet noch die Obergrenze, sonst bliebe ein deutlich
            // zu großer Fisch ohne den Hinweis "zurück".
            let checksUpper = verdict == .measure && rule.maxSizeCm != nil
            if verdict != .legal, !checksUpper {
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

    /// Art aus dem Foto: Solange der Nutzer sie nicht bestätigt hat ("confirmed"), gibt es nie eine Entwarnung, sondern "Art bestätigen"
    /// oder die strengere Einordnung, auch bei unbelegter Tabelle und wenn die Auswertung keine Verwechslungsart nennt.
    /// Nennt die Auswertung selbst eine Verwechslungsart (`alternatives`), gilt bis zur Bestätigung deren strengere Regel. Die feste Liste
    /// der App (`FishSpecies.lookalikes`) gibt dagegen nur den Hinweis, dass eine davon gerade geschont ist: Lachs und Meerforelle sind in
    /// mehreren Ländern das ganze Jahr geschont, sonst stünde über jeder Bachforelle „Ganzjährig geschont“, und das liest bald niemand mehr.
    static func evaluate(species: FishSpecies, confidence: String, alternatives: [FishSpecies], region: FishingRegion,
                         date: Date, length: LengthInfo, water: String = "", club: ClubRule? = nil,
                         calendar: Calendar = RuleCheck.calendar) -> RuleOutcome {
        let primary = evaluate(species: species, region: region, date: date, length: length, water: water, club: club,
                               calendar: calendar)
        guard confidence != "confirmed" || species == .other else { return primary }
        func judged(_ others: [FishSpecies]) -> [(species: FishSpecies, outcome: RuleOutcome)] {
            others.filter { $0 != species && $0 != .other }
                .map { ($0, evaluate(species: $0, region: region, date: date, length: length, water: water, calendar: calendar)) }
                .filter { $0.outcome.verdict.suggestsRelease && $0.outcome.verdict.strictness < primary.verdict.strictness }
        }
        let named = judged(alternatives)
        let closed = judged(species.lookalikes).filter { $0.outcome.verdict == .protected || $0.outcome.verdict == .closedSeason }
        let closedInArea = species.lookalikes.filter { other in
            !closed.contains { $0.species == other } && hasAreaSeason(other, region: region, date: date, water: water, calendar: calendar)
        }
        func hinted(_ base: RuleOutcome) -> RuleOutcome {
            var open = base
            open.needsSpecies = true
            open.mayBeClosed = closed.first { $0.species != base.lookalike }?.species
            open.closedInArea = closedInArea.filter { $0 != base.lookalike }
            return open
        }
        if let first = named.min(by: { $0.outcome.verdict.strictness < $1.outcome.verdict.strictness }) {
            return hinted(RuleOutcome(verdict: first.outcome.verdict, rule: first.outcome.rule, tableFound: first.outcome.tableFound,
                                      areaNote: first.outcome.areaNote, lookalike: first.species, unproven: first.outcome.unproven))
        }
        // Ein Verbot bleibt stehen. „Knapp“ und „Gewässer prüfen“ warten auf die Art, sobald eine geschonte infrage kommt und die Auswertung
        // sich nicht sicher war. Ohne Regel bleibt „nicht geprüft“, alles andere wartet immer auf die Art.
        let isOpen = primary.verdict == .legal || primary.verdict == .notVerified || primary.verdict == .measure
        let isDoubtful = confidence != "high" && !closed.isEmpty && !primary.verdict.suggestsRelease
        guard isDoubtful || (isOpen && (primary.rule != nil || primary.verdict == .legal)) else { return hinted(primary) }
        return hinted(RuleOutcome(verdict: .confirmSpecies, rule: primary.rule, tableFound: primary.tableFound, areaNote: primary.areaNote,
                                  unproven: primary.unproven))
    }

    /// Läuft an diesem Tag eine Schonzeit dieser Art, die nur in bestimmten Gewässern gilt?
    private static func hasAreaSeason(_ species: FishSpecies, region: FishingRegion, date: Date, water: String, calendar: Calendar) -> Bool {
        guard let table = RulesTables.table(for: region), table.covers(date), let rule = table.rule(for: species) else { return false }
        guard WaterScope.exclusion(water: water, region: region) == nil else { return false }
        let day = MonthDay(date: date, calendar: calendar)
        return rule.seasons.contains { $0.area != nil && $0.contains(day) }
    }

    /// Nächste Beginne und Enden von Schonzeiten für die Erinnerungen (ohne Gebiets-Sonderfälle). Nur belegte Einträge, und kein
    /// Termin nach dem Ablaufdatum der Tabelle: Ob die Regel dann noch gilt, wissen wir nicht.
    static func upcomingSeasonEvents(targets: [FishSpecies], region: FishingRegion, after now: Date,
                                     calendar: Calendar = RuleCheck.calendar) -> [(id: String, date: Date, species: FishSpecies, starts: Bool)] {
        guard let table = RulesTables.table(for: region, now: now), let deadline = table.reviewDeadline else { return [] }
        var events: [(id: String, date: Date, species: FishSpecies, starts: Bool)] = []
        for species in targets {
            guard let rule = table.rule(for: species), table.proof(for: species) != nil else { continue }
            for (index, season) in rule.seasons.enumerated() where season.area == nil && !season.isAllYear {
                if let from = season.from, let date = from.next(after: now, calendar: calendar), date <= deadline {
                    events.append(("season.\(species.rawValue).\(index).start", date, species, true))
                }
                if let to = season.to, let date = reopening(after: to, now: now, calendar: calendar), date <= deadline {
                    events.append(("season.\(species.rawValue).\(index).end", date, species, false))
                }
            }
        }
        return events.sorted { $0.date < $1.date }
    }

    /// Nächster Morgen nach dem letzten Schontag, um 8 Uhr. Auch der heutige, solange es noch nicht 8 Uhr ist: Sonst nähme ein Öffnen der
    /// App am frühen Morgen die Erinnerung für heute weg.
    private static func reopening(after last: MonthDay, now: Date, calendar: Calendar) -> Date? {
        // Schaltjahr: Eine Schonzeit bis Ende Februar endet erst am 1. März, dann liegen zwei Tage dazwischen.
        for back in [2, 1, 0] {
            guard let from = calendar.date(byAdding: .day, value: -back, to: now), let end = last.next(after: from, calendar: calendar),
                  var date = calendar.date(byAdding: .day, value: 1, to: end) else { continue }
            if MonthDay(date: date, calendar: calendar) == MonthDay(29, 2) {
                date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
            }
            if date > now { return date }
        }
        return nil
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
        return parts.joined(separator: ", ")
    }
}

enum ClubRules {
    static let storageKey = "fangbuch.clubRules"
    /// Unlesbar gewordene Regeln bleiben hier liegen, statt beim nächsten Sichern überschrieben zu werden.
    static let damagedKey = "fangbuch.clubRules.damaged"

    static func all(_ raw: String? = UserDefaults.standard.string(forKey: storageKey)) -> [String: ClubRule] {
        guard let raw, let data = raw.data(using: .utf8),
              let rules = try? JSONDecoder().decode([String: ClubRule].self, from: data) else { return [:] }
        return rules
    }

    static func rule(for species: FishSpecies) -> ClubRule? {
        all()[species.rawValue].flatMap { $0.isEmpty ? nil : $0 }
    }

    /// Steht etwas da, das sich nicht lesen lässt? (reine Logik, getestet)
    static func isDamaged(_ raw: String?) -> Bool {
        guard let raw, !raw.isEmpty else { return false }
        return (try? JSONDecoder().decode([String: ClubRule].self, from: Data(raw.utf8))) == nil
    }

    static func set(_ rule: ClubRule?, for species: FishSpecies) {
        let raw = UserDefaults.standard.string(forKey: storageKey)
        if isDamaged(raw) { UserDefaults.standard.set(raw, forKey: damagedKey) }
        var rules = all()
        rules[species.rawValue] = (rule?.isEmpty ?? true) ? nil : rule
        if let data = try? JSONEncoder().encode(rules), let raw = String(data: data, encoding: .utf8) {
            UserDefaults.standard.set(raw, forKey: storageKey)
        }
    }
}
