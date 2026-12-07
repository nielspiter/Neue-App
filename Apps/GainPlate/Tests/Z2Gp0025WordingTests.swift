import XCTest
@testable import GainPlate

/// GP-0025 (D200): Stufe-2-Wortwahl (Tätigkeitswörter, „Merken/Gemerkt“) als reine Zuordnung und in den Übersetzungen.
final class Z2Gp0025WordingTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testStage1KeysUnchanged() {
        for base in Stage2Wording.switched {
            XCTAssertEqual(Stage2Wording.key(base, on: false), base)
            XCTAssertEqual(Stage2Wording.key(base, on: true), "s2." + base)
        }
        XCTAssertEqual(Stage2Wording.key("nt3.goal", on: true), "nt3.goal")
        for choice in NewEntryChoice.allCases {
            XCTAssertEqual(Stage2Wording.key(choice.titleKey, on: true), "s2." + choice.titleKey)
            XCTAssertEqual(Stage2Wording.key(choice.detailKey, on: true), "s2." + choice.detailKey)
        }
    }

    func testStage2KeysExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for base in Stage2Wording.switched {
                XCTAssertFalse((t["s2." + base] ?? "").isEmpty, "\(language): s2.\(base)")
                XCTAssertFalse((t[base] ?? "").isEmpty, "\(language): \(base)")
            }
        }
    }

    func testEntryTilesUseVerbsAndKeepOrder() throws {
        // Reihenfolge fest (D115): nichts „zuletzt benutzt“ nach oben.
        XCTAssertEqual(NewEntryChoice.allCases.map(\.rawValue), ["photo", "barcode", "search", "saved", "training", "weight"])
        let de = try table("de")
        XCTAssertEqual(NewEntryChoice.allCases.map { de[Stage2Wording.key($0.titleKey, on: true)] ?? "" },
                       ["Foto machen", "Strichcode scannen", "Suchen", "Gemerkte wählen", "Training eintragen", "Gewicht eintragen"])
        // Stufe 1 unverändert.
        XCTAssertEqual(NewEntryChoice.allCases.map { de[Stage2Wording.key($0.titleKey, on: false)] ?? "" },
                       ["Foto", "Strichcode", "Suchen", "Gespeichert", "Training", "Gewicht"])
    }

    func testStage2UsesMerkenNotSpeichern() throws {
        let de = try table("de")
        let en = try table("en")
        for base in Stage2Wording.switched {
            let d = (de["s2." + base] ?? "").lowercased()
            XCTAssertFalse(d.contains("gespeicher"), "de s2.\(base): \(d)")
            XCTAssertFalse(d.contains("speichern"), "de s2.\(base): \(d)")
            let e = (en["s2." + base] ?? "").lowercased()
            XCTAssertFalse(e.contains("saved"), "en s2.\(base): \(e)")
            XCTAssertFalse(e.range(of: "\\bsave\\b", options: .regularExpression) != nil, "en s2.\(base): \(e)")
        }
        XCTAssertEqual(de["s2.ns.search.tab.saved"], "Gemerkt")
        XCTAssertEqual(de["s2.ns.detail.save"], "Merken")
    }

    func testHelpTextsHaveAtMostFourSentences() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for base in Stage2Wording.switched where base.hasPrefix("ns.help3.") {
                let n = Z2CoverageHelpLengthTests.sentenceCount(t["s2." + base] ?? "")
                XCTAssertLessThanOrEqual(n, 4, "\(language) s2.\(base): \(n) Sätze")
            }
        }
    }

    /// Suche in der Hilfe: „gemerkt“ findet in Stufe 2 den Artikel zum Eintragen und die Karte.
    func testHelpSearchFindsKeptInStage2() {
        let key = NewSurface.defaultsKey
        let oldNew = UserDefaults.standard.object(forKey: key)
        let oldS2 = UserDefaults.standard.object(forKey: SurfaceStyle.stage2DefaultsKey)
        defer {
            if let oldNew { UserDefaults.standard.set(oldNew, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
            if let oldS2 { UserDefaults.standard.set(oldS2, forKey: SurfaceStyle.stage2DefaultsKey) }
            else { UserDefaults.standard.removeObject(forKey: SurfaceStyle.stage2DefaultsKey) }
        }
        UserDefaults.standard.set(true, forKey: key)
        UserDefaults.standard.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        let word: String = T("s2.ns.search.tab.saved")   // „Gemerkt“ / „Kept“
        let hits = HelpCenter.search(word)
        XCTAssertTrue(hits.contains(.logging) && hits.contains(.map), "\(word): \(hits)")
        XCTAssertTrue(HelpCenter.Article.logging.body.contains("Gemerkte") || HelpCenter.Article.logging.body.contains("kept"))
    }
}
