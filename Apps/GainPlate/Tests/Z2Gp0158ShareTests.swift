import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0158 (D310): Eintrag teilen im Eintrag-Detail, nur Stufe 2. Dazu der D298-Eintrag (Funktions-Gleichstand) in eigener
/// Datei, damit die Tabelle in `Z2Gp0089FunctionParityTests` unberührt bleibt. Stufe 2 nur über `SurfaceStyle.isStage2`.
@MainActor
final class Z2Gp0158ShareTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0158-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func estimateMeal() -> Meal {
        Meal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "Reis mit Hähnchen", kcal: 612, protein: 41, carbs: 70.4, fat: 19.6,
             confidence: "medium", origin: .photo)
    }

    private func manualMeal() -> Meal {
        Meal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "Haferflocken", kcal: 372, protein: 13.4, carbs: 58.7, fat: 7.0)
    }

    // MARK: Schalter

    func testOfferedOnlyInStage2OnNewSurface() {
        let meal = manualMeal()
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults(stage2: true)))
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: defaults(stage2: false)))
        XCTAssertTrue(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: false)), "Stufe 1: kein Teilen-Knopf")
        XCTAssertFalse(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: true, newSurface: false)), "alte Oberfläche bleibt")
    }

    func testNotOfferedWithoutName() {
        let meal = Meal(name: "  ", kcal: 100, protein: 1)
        XCTAssertFalse(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: true)))
    }

    // MARK: Text

    func testNormalTextHasNameKcalAndMacros() {
        let text = Z2EntryShare.text(for: manualMeal(), gate: GateState.normal)
        XCTAssertTrue(text.hasPrefix("Haferflocken\n"))
        XCTAssertTrue(text.contains("372"), text)
        XCTAssertTrue(text.contains("13 g"), text)
        XCTAssertTrue(text.contains("59 g"), text)
        XCTAssertTrue(text.contains("7 g"), text)
    }

    func testEstimateHasApproxExactlyOnce() {
        let text = Z2EntryShare.text(for: estimateMeal(), gate: GateState.normal)
        let words = text.lowercased().components(separatedBy: CharacterSet.letters.inverted)
        let hits = words.filter { $0 == "ca" || $0 == "approx" }.count
        XCTAssertEqual(hits, 1, text)
        XCTAssertTrue(text.contains("kcal"), text)
    }

    func testFixedValuesHaveNoApprox() {
        let text = Z2EntryShare.text(for: manualMeal(), gate: GateState.normal).lowercased()
        XCTAssertFalse(text.contains("ca."), text)
        XCTAssertFalse(text.contains("approx"), text)
    }

    func testProtectionCaseSharesNameOnly() {
        let text = Z2EntryShare.text(for: estimateMeal(), gate: GateState.protectionCase)
        XCTAssertEqual(text, "Reis mit Hähnchen")
    }

    func testFewNumbersSharesNameOnly() {
        let text = Z2EntryShare.text(for: manualMeal(), gate: GateState.fewNumbersOnly)
        XCTAssertEqual(text, "Haferflocken")
        XCTAssertFalse(text.contains("kcal"))
        XCTAssertFalse(text.contains("372"))
    }

    func testLittleAppetiteStillShowsNumbers() {
        XCTAssertTrue(Z2EntryShare.includesNumbers(GateState.littleAppetiteOnly))
    }

    // MARK: Texte DE + EN

    func testStringsExist() {
        for key in ["z2.share.action", "z2.share.hint"] {
            XCTAssertNotEqual(T(key), key, key)
        }
        XCTAssertNotEqual(T("z2.share.line", "a", "b", "c", "d"), "z2.share.line")
    }

    // MARK: D298 – Funktions-Gleichstand (eigener Eintrag)

    /// Neuer Weg in Stufe 2: Eintrag-Detail → „Eintrag teilen“ (Z2EntryShareSection). In Stufe 1 gibt es ihn nicht.
    func testD298FunctionParityEntryShare() {
        let screen: any View.Type = Z2EntryShareSection.self
        XCTAssertFalse(String(describing: screen).isEmpty)
        let meal = manualMeal()
        XCTAssertFalse(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: false)))
        XCTAssertTrue(Z2EntryShare.isOffered(for: meal, defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2EntryShare.text(for: meal, gate: GateState.normal).isEmpty)
    }
}
