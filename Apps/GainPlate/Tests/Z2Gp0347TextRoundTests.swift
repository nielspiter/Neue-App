import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0347: Text-Runde vom 10.12.2026 (`docs/papiere-2026-12-10/text-runde.md`, Bündel A bis C).
final class Z2Gp0347TextRoundTests: XCTestCase {
    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
        return value
    }

    /// Einzelne Wörter in Kleinbuchstaben (Satzzeichen und Leerzeichen trennen).
    private func words(_ value: String) -> Set<String> {
        Set(value.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty })
    }

    /// Alle Texte einer Sprache.
    private func table(_ lang: String) throws -> [String: String] {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let file = try XCTUnwrap(Bundle(path: path)?.path(forResource: "Localizable", ofType: "strings"), lang)
        return try XCTUnwrap(NSDictionary(contentsOfFile: file) as? [String: String], lang)
    }

    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: Bündel A: Schutzfall- und Budget-Sprache

    /// Die Legende „Kalorien im Monat“ wertet nicht: kein Rot, kein „weit davon weg“.
    func testProgressLegendHasNoJudgingColourWords() throws {
        for lang in ["de", "en"] {
            let legend = try text("gp300.progress.legend", lang)
            let found = words(legend)
            for word in ["rot", "red", "orange", "gelb", "yellow"] {
                XCTAssertFalse(found.contains(word), "\(lang): \(word)")
            }
            for phrase in ["weit davon weg", "far away"] {
                XCTAssertFalse(legend.lowercased().contains(phrase), "\(lang): \(phrase)")
            }
        }
    }

    /// Ab der vierten Stufe (mehr als 100 kcal außerhalb) sind die Flächen grau, in jedem Aussehen, hell und dunkel.
    func testFarLevelsAreNeutralGrey() {
        let styles: [(String, SurfaceStyle)] = [("stage1", SurfaceStyle.stage1), ("stage2", SurfaceStyle.stage2),
                                                ("deep", SurfaceStyle.stage2Deep), ("oat", SurfaceStyle.stage2Oat)]
        for (name, style) in styles {
            XCTAssertEqual(style.levelColors.count, Z2TargetRange.Level.allCases.count, name)
            for (index, color) in style.levelColors.enumerated() where index >= Z2TargetRange.Level.neutral.rawValue {
                for hex in [color.light, color.dark] {
                    let r = Int((hex >> 16) & 0xFF), g = Int((hex >> 8) & 0xFF), b = Int(hex & 0xFF)
                    XCTAssertLessThanOrEqual(max(r, g, b) - min(r, g, b), 12, "\(name) Stufe \(index + 1)")
                }
            }
        }
    }

    /// „Nicht näher als in der Woche davor“ entfällt (Rückschritt-Meldung); nur „näher“ bleibt.
    func testNoStepBackSentence() throws {
        let card = try source("Sources/Views/Z2ProgressRangeCards.swift")
        XCTAssertFalse(card.contains("notCloser"))
        XCTAssertTrue(card.contains("T(\"gp300.progress.closer\")"))
    }

    /// Kein Diät-Budget: „frei“/„left“ werden „offen“/„to go“, kein „Defizit“.
    func testNoBudgetWords() throws {
        for key in ["gp300.meals.room", "gp300.meals.logged", "gp321.mealShare"] {
            let value = try words(text(key, "de"))
            XCTAssertFalse(value.contains("frei"), key)
            XCTAssertTrue(value.contains("offen"), key)
        }
        for key in ["gp300.meals.room", "gp300.meals.logged", "gp321.mealShare", "gp321.capsule", "gp324.strip.left",
                    "gp331.open"] {
            let value = try words(text(key, "en"))
            XCTAssertFalse(value.contains("left"), key)
        }
        for key in ["gp295.balance.deficit", "gp300.range.deficit"] {
            for lang in ["de", "en"] {
                let value = try text(key, lang).lowercased()
                XCTAssertFalse(value.contains("defizit") || value.contains("deficit") || value.contains("minus"), "\(key) \(lang)")
            }
        }
        let introDE = try words(text("gp309.intro.text", "de"))
        let introEN = try words(text("gp309.intro.text", "en"))
        XCTAssertFalse(introDE.contains("gewertet"))
        XCTAssertFalse(introEN.contains("rated"))
    }

    /// Gewichtsgrenzen in der gewählten Einheit statt fest „35 und 180 kg“.
    func testWeightRangeUsesUnits() throws {
        for lang in ["de", "en"] {
            let value = try text("gp302.weightRange", lang)
            XCTAssertTrue(value.contains("%1$@") && value.contains("%2$@"), lang)
            XCTAssertFalse(value.contains("kg") || value.contains("35") || value.contains("180"), lang)
        }
        let view = try source("Sources/Views/Z2RecalculateView.swift")
        XCTAssertTrue(view.contains("Units.massText(Z2Recalculate.weightRange.lowerBound)"))
        XCTAssertTrue(view.contains("Units.massText(Z2Recalculate.weightRange.upperBound)"))
    }

    // MARK: Bündel B: gleiche Sache, gleicher Name

    /// Feste Formel: „Nur zur Orientierung“ / „For guidance only“, überall gleich geschrieben.
    func testGuidanceFormulaIsIdenticalEverywhere() throws {
        XCTAssertEqual(try text("gp300.macros.note", "de"), "Nur zur Orientierung")
        XCTAssertEqual(try text("gp300.macros.note", "en"), "For guidance only")
        XCTAssertTrue(try text("z2.mealscore.ex.note", "de").hasPrefix("Nur zur Orientierung"))
        XCTAssertTrue(try text("z2.mealscore.ex.note", "en").hasPrefix("For guidance only"))
        for (key, value) in try table("de") where value.lowercased().contains("zur orientierung") {
            XCTAssertTrue(value.contains("Nur zur Orientierung"), key)
        }
        for (key, value) in try table("en") {
            XCTAssertFalse(value.lowercased().contains("orientation only"), key)
            if value.lowercased().contains("for guidance only") { XCTAssertTrue(value.contains("For guidance only"), key) }
        }
        XCTAssertTrue(try text("gp300.macros.value", "de").contains("Richtwert"))
        XCTAssertTrue(try text("gp300.macros.value", "en").contains("guide value"))
    }

    /// Tagesziel statt „Soll“/„Ziel“ für die Kalorien-Zahl, „Gegessen“ statt „Zugeführt“, Tagesbedarf statt „Bedarf“.
    func testUnifiedTerms() throws {
        let de = try table("de")
        let en = try table("en")
        for key in ["gp291.goal", "gp291.delta.under", "gp291.delta.over", "gp291.ax.goal", "gp328.goal", "gp328.over"] {
            let value = de[key] ?? ""
            XCTAssertTrue(value.contains("Tagesziel"), key)
            XCTAssertFalse(words(value).contains("soll"), key)
            if key != "gp291.delta.under" { XCTAssertTrue((en[key] ?? "").lowercased().contains("target"), key) }
        }
        for key in ["gp291.eaten", "gp291.page.intake", "gp291.ax.eaten", "gp295.balance.intake"] {
            XCTAssertNotNil(de[key], key)
            XCTAssertFalse((de[key] ?? "").lowercased().contains("zugeführt"), key)
            XCTAssertTrue((en[key] ?? "").lowercased().contains("eaten"), key)
        }
        for key in ["gp300.range.need", "gp300.goal.offsets"] {
            XCTAssertTrue((de[key] ?? "").contains("Tagesbedarf"), key)
            XCTAssertTrue((en[key] ?? "").lowercased().contains("daily need"), key)
        }
        for key in ["gp302.before", "gp302.saved"] {
            XCTAssertTrue((de[key] ?? "").contains("Sollbereich"), key)
            XCTAssertTrue((en[key] ?? "").contains("target range"), key)
        }
        for (key, value) in en where key.hasPrefix("z2.mealscore.") {
            XCTAssertFalse(words(value).contains("fiber"), key)
        }
    }

    // MARK: Bündel C: Englisch-Feinschliff, Platzhalter

    /// Mehrere Platzhalter immer mit Nummer, damit eine andere Satzstellung nicht die Zahlen vertauscht.
    func testReportInRangeUsesPositionalSpecifiers() throws {
        for lang in ["de", "en"] {
            let value = try text("gp309.report.inRange", lang)
            XCTAssertTrue(value.contains("%1$d") && value.contains("%2$d"), lang)
            let filled = String(format: value, 3, 5)
            XCTAssertTrue(filled.contains("3") && filled.contains("5"), lang)
            XCTAssertLessThan(try XCTUnwrap(filled.range(of: "3")).lowerBound, try XCTUnwrap(filled.range(of: "5")).lowerBound,
                              lang)
        }
    }

    /// Englisch ohne Leerzeichen vor dem Prozentzeichen, Deutsch mit; kein „Avg“ und kein „Since the start“ mehr.
    func testEnglishPolish() throws {
        XCTAssertEqual(String(format: try text("gp295.journey.percent", "en"), 40), "40%")
        XCTAssertEqual(String(format: try text("gp295.journey.percent", "de"), 40), "40 %")
        let en = try table("en")
        for key in ["gp295.kcal.average", "gp295.balance.intake", "gp300.progress.below", "gp300.progress.inside",
                    "gp300.progress.above", "gp295.journey.change", "gp300.numbers.change", "gp324.strip.change",
                    "gp302.loseBlocked", "gp295.balance.note"] {
            let value = en[key] ?? ""
            XCTAssertFalse(value.isEmpty, key)
            XCTAssertFalse(words(value).contains("avg"), key)
            XCTAssertFalse(value.contains("since the start") || value.contains("Since the start"), key)
            XCTAssertFalse(value.contains("calculates with"), key)
        }
        XCTAssertEqual(en["gp331.title"], en["gp291.scale.title"], "„Bilanz heute“ einheitlich")
    }
}
