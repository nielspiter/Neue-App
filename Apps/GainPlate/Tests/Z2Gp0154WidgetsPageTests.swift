import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0154 (D306, Inventar Nr. 102): Profil › Einstellungen › Widgets in Stufe 2 (Vorschau ohne Serie, „Wie hinzufügen?“).
/// Zugleich der Eintrag für D298 (Funktions-Gleichstand): Stufe-1-Weg bleibt, Stufe-2-Weg ist da. Er steht hier und nicht
/// in `Z2Gp0089FunctionParityTests`, damit parallele Pakete dieselbe Tabelle nicht gleichzeitig ändern.
@MainActor
final class Z2Gp0154WidgetsPageTests: XCTestCase {
    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0154-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: sourcesURL.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: Schalter (D237) und D298

    func testPageOnlyInStage2OfNewSurface() {
        let s1 = defaults(stage2: false)
        let s2 = defaults(stage2: true)
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: s1))
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: s2))
        XCTAssertFalse(Z2WidgetsPage.isOn(defaults: s1))
        XCTAssertTrue(Z2WidgetsPage.isOn(defaults: s2))
        // Alte Oberfläche: aus, auch mit Stufe 2.
        let old = defaults(stage2: true)
        old.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WidgetsPage.isOn(defaults: old))
    }

    /// D298: Der Weg Profil › Einstellungen › Widgets besteht in beiden Stufen; Stufe 2 zeigt die neue Seite.
    func testRouteStaysAndLeadsToWidgetsPage() throws {
        XCTAssertEqual(NewProfileRows.Row.settings.destination, .pages([.units, .widgets, .todayLayout]))
        let settings = try source("Views/AppDataScreen.swift")
        XCTAssertTrue(settings.contains("if Z2WidgetsPage.isOn()"))
        XCTAssertTrue(settings.contains("Section { WidgetShowcase() }"), "Stufe 1 bleibt die bisherige Seite")
        XCTAssertTrue(settings.contains("WidgetNumbersSection()"), "Schalter für Zahlen auf dem Sperrbildschirm bleibt")
        _ = Z2WidgetsPageView.self
    }

    // MARK: Inhalt

    func testPreviewListsExistingWidgetsWithoutStreak() {
        XCTAssertEqual(Z2WidgetsPage.Kind.allCases.map(\.rawValue), ["day", "photo", "quick"])
        for kind in Z2WidgetsPage.Kind.allCases {
            XCTAssertFalse(kind.rawValue.lowercased().contains("streak"))
            XCTAssertFalse(kind.rawValue.lowercased().contains("serie"))
            XCTAssertFalse(kind.symbol.isEmpty)
        }
        XCTAssertEqual(Z2WidgetsPage.stepKeys.count, 4)
    }

    func testNumbersOnlyWhereNumbersAreShown() {
        XCTAssertTrue(Z2WidgetsPage.showsNumbers(gate: .normal))
        XCTAssertFalse(Z2WidgetsPage.showsNumbers(gate: .protectionCase))
        XCTAssertFalse(Z2WidgetsPage.showsNumbers(gate: .fewNumbersOnly))
    }

    func testSampleSpanIsHonestRange() {
        let span = Z2WidgetsPage.remainingSpanTexts()
        XCTAssertNotEqual(span.low, span.high, "Beispielwerte mit Schätzung zeigen eine Spanne")
        XCTAssertTrue(Z2WidgetsPage.sample.hasEstimates)
    }

    func testAllKeysExistAndStayShort() throws {
        for key in Z2WidgetsPage.allKeys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        // Schritte kurz: höchstens 80 Zeichen je Schritt (in der geladenen Sprache).
        for key in Z2WidgetsPage.stepKeys {
            XCTAssertLessThanOrEqual(T(key).count, 80, key)
        }
        // DE und EN haben genau dieselben gp154-Schlüssel.
        let root = sourcesURL.deletingLastPathComponent().appendingPathComponent("Resources")
        func keys(_ lang: String) throws -> Set<String> {
            let text = try String(contentsOf: root.appendingPathComponent("\(lang).lproj/Localizable.strings"), encoding: .utf8)
            return Set(text.components(separatedBy: .newlines).compactMap { line -> String? in
                guard line.hasPrefix("\"gp154."), let end = line.dropFirst().firstIndex(of: "\"") else { return nil }
                return String(line[line.index(after: line.startIndex)..<end])
            })
        }
        let de = try keys("de")
        XCTAssertEqual(de, try keys("en"))
        XCTAssertTrue(Set(Z2WidgetsPage.allKeys).isSubset(of: de))
    }

    func testNoApproxPrefixAndNoBlanketPrivacySentence() {
        for key in Z2WidgetsPage.allKeys {
            XCTAssertFalse(T(key).lowercased().contains("ca."), "„ca.“ höchstens einmal je Bildschirm; hier gar nicht: \(key)")
        }
        let note = T("gp154.note").lowercased()
        XCTAssertFalse(note.contains("nur auf diesem iphone"))
        XCTAssertFalse(note.contains("nur in deiner sicherung"))
    }

    // MARK: Aussehen (nur SurfaceStyle, keine Bewegung, D276/D283/D237)

    func testViewUsesOnlyStyleValuesAndNoMotion() throws {
        let view = try source("Views/Z2WidgetsPageView.swift")
        let model = try source("Z2WidgetsPage.swift")
        XCTAssertTrue(view.contains(".surfaceCard()"))
        XCTAssertTrue(view.contains("style.spacing.m") && view.contains("style.primaryText.color"))
        for text in [view, model] {
            for forbidden in ["withAnimation", ".animation(", "Animation.", ".transition(", "stage2DefaultsKey", "surfaceStage2", ".system(size:"] {
                XCTAssertFalse(text.contains(forbidden), forbidden)
            }
        }
        XCTAssertTrue(model.contains("SurfaceStyle.isStage2(defaults: defaults)"))
        XCTAssertEqual(Z2Gp0106UniformityTests.findings(in: view, file: "Z2WidgetsPageView.swift"), [])
        XCTAssertEqual(Z2Gp0106UniformityTests.findings(in: model, file: "Z2WidgetsPage.swift"), [])
    }

    func testNoTappableAreasSmallerThan44() throws {
        // Die Seite hat keine eigenen Tippflächen (nur Text und Zeichnung); die Zeile in der Liste kommt aus dem Profil.
        let view = try source("Views/Z2WidgetsPageView.swift")
        XCTAssertFalse(view.contains("Button("))
        XCTAssertFalse(view.contains("onTapGesture"))
    }
}
