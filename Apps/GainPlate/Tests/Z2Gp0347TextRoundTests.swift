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
            XCTAssertFalse(words(try text(key, "de")).contains("frei"), key)
            XCTAssertTrue(words(try text(key, "de")).contains("offen"), key)
        }
        for key in ["gp300.meals.room", "gp300.meals.logged", "gp321.mealShare", "gp321.capsule", "gp324.strip.left",
                    "gp331.open"] {
            XCTAssertFalse(words(try text(key, "en")).contains("left"), key)
        }
        for key in ["gp295.balance.deficit", "gp300.range.deficit"] {
            for lang in ["de", "en"] {
                let value = try text(key, lang).lowercased()
                XCTAssertFalse(value.contains("defizit") || value.contains("deficit") || value.contains("minus"), "\(key) \(lang)")
            }
        }
        XCTAssertFalse(words(try text("gp309.intro.text", "de")).contains("gewertet"))
        XCTAssertFalse(words(try text("gp309.intro.text", "en")).contains("rated"))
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
}
