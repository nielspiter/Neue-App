import XCTest
@testable import Fangbuch

/// Eigene Tabellen nur für Tests, mit erfundener Verordnung und Beleg. Damit bleiben beide Wege geprüft, mit und ohne Beleg,
/// unabhängig davon, was die ausgelieferten Tabellen belegen (`LieferstandTests`).
enum ProvenTables {
    static let checked = "05.02.2026"
    private static let proof = RuleProof(checked: checked, place: "Testverordnung § 1")

    private static func table(_ region: FishingRegion, validFrom: String, rules: [FishSpecies: FishRule],
                              proven: [FishSpecies]) -> RegionTable {
        RegionTable(region: region, source: "Testverordnung \(region.rawValue)", sourceURL: URL(string: "https://example.org/")!,
                    version: "Testfassung", validFrom: validFrom, reviewBy: "31.12.2027", rules: rules,
                    proofs: Dictionary(uniqueKeysWithValues: proven.map { ($0, proof) }))
    }

    /// Teils belegt: Hasel, Flussbarsch und Aal sind mit Absicht ohne Beleg.
    static let bavaria = table(.by, validFrom: "01.06.2025", rules: [
        .pike: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 2), MonthDay(30, 4))]),
        .zander: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(15, 2), MonthDay(30, 4))]),
        .brown_trout: FishRule(minSizeCm: 26, seasons: [.range(MonthDay(1, 10), MonthDay(15, 3))]),
        .ide: FishRule(minSizeCm: 30, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
        .burbot: FishRule(minSizeCm: 40, seasons: []),
        .sturgeon: FishRule(minSizeCm: nil, seasons: [.allYear()]),
        .chub: .free,
        .catfish: .free,
        .dace: FishRule(minSizeCm: nil, seasons: [.range(MonthDay(1, 3), MonthDay(30, 4))]),
        .perch: .free,
        .eel: FishRule(minSizeCm: 50, seasons: [])
    ], proven: [.pike, .zander, .brown_trout, .ide, .burbot, .sturgeon, .chub, .catfish])

    static let northRhineWestphalia = table(.nw, validFrom: "03.07.2026", rules: [
        .zander: FishRule(minSizeCm: 40, seasons: [.range(MonthDay(1, 4), MonthDay(31, 5))])
    ], proven: [.zander])

    static let hesse = table(.he, validFrom: "29.04.2023", rules: [
        .pike: FishRule(minSizeCm: 50, seasons: [.range(MonthDay(1, 2), MonthDay(15, 4))], maxSizeCm: 90)
    ], proven: [.pike])

    static let all: [FishingRegion: RegionTable] = [.by: bavaria, .nw: northRhineWestphalia, .he: hesse]

    /// Die ausgelieferten Tabellen ohne ihre Belege.
    static var unproven: [FishingRegion: RegionTable] {
        var copies: [FishingRegion: RegionTable] = [:]
        for region in FishingRegion.allCases {
            guard let t = RulesTables.shipped(region) else { continue }
            copies[region] = RegionTable(region: region, source: t.source, sourceURL: t.sourceURL, version: t.version,
                                         validFrom: t.validFrom, reviewBy: t.reviewBy, scopeNote: t.scopeNote, rules: t.rules, proofs: [:])
        }
        return copies
    }
}

extension XCTestCase {
    /// Bis zum Ende dieses Tests gelten für Bayern, NRW und Hessen die eigenen, belegten Test-Tabellen.
    func useProvenTables() {
        RulesTables.testTables = ProvenTables.unproven.merging(ProvenTables.all) { _, own in own }
        addTeardownBlock { RulesTables.testTables = [:] }
    }

    /// Bis zum Ende dieses Tests gelten die ausgelieferten Werte ohne Beleg.
    func useUnprovenTables() {
        RulesTables.testTables = ProvenTables.unproven
        addTeardownBlock { RulesTables.testTables = [:] }
    }
}
