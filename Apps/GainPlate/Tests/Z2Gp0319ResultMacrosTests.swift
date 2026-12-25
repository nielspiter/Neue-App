import XCTest
@testable import GainPlate

/// GP-0319 (D27): Nährwerte im Foto-Ergebnis im Aufbau der neuen Oberfläche; Stufe-2-Prüfungen gelten für jedes
/// Stufe-2-Aussehen (Bisher, Tiefgrün, Hafer und Tanne).
final class Z2Gp0319ResultMacrosTests: XCTestCase {
    func testSpokenSentence() {
        let text = Z2ResultMacros.spoken(protein: 40, carbs: 80, fat: 20)
        XCTAssertTrue(text.hasPrefix(T("macro.protein")))
        XCTAssertTrue(text.contains(T("macro.carbs")))
        XCTAssertTrue(text.contains(T("macro.fat")))
    }

    func testResultUsesNewRowInStage2() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("Z2ResultMacros(protein: scaled.protein, carbs: scaled.carbs, fat: scaled.fat)"))
        XCTAssertFalse(source.contains("(SurfaceStyle.stage2)"), "Farben aus dem aktiven Aussehen, nicht fest Stufe 2")
    }

    func testStage2ChecksHoldForEveryLook() throws {
        for look in Z2Look.allCases {
            let suite = "gp319-\(UUID().uuidString)"
            let d = UserDefaults(suiteName: suite)!
            d.removePersistentDomain(forName: suite)
            d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
            d.set(look.rawValue, forKey: Z2Look.key)
            XCTAssertTrue(SurfaceStyle.isStage2(defaults: d), look.rawValue)
            XCTAssertNotEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage1, look.rawValue)
        }
        // Keine Stelle prüft Stufe 2 mehr über den Vergleich mit genau einem Aussehen.
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let sources = root.appendingPathComponent("Sources")
        let files = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil)?
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" && $0.lastPathComponent != "SurfaceStyle.swift" } ?? []
        for file in files {
            let text = try String(contentsOf: file, encoding: .utf8)
            XCTAssertFalse(text.contains("== SurfaceStyle.stage2") || text.contains(") == .stage2"), file.lastPathComponent)
        }
    }
}
