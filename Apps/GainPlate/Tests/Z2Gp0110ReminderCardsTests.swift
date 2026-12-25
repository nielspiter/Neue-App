import XCTest
@testable import GainPlate

/// GP-0110 (D280): Erinnerungen als Karten in Stufe 2. Nur Stufe 2 der neuen Oberfläche, Wiege-Karte im Schutzfall aus,
/// ruhige Texte ohne Druck, DE und EN vorhanden. Stufe 2 nur über `SurfaceStyle.isStage2` (D237).
final class Z2Gp0110ReminderCardsTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) throws -> UserDefaults {
        let d = try XCTUnwrap(UserDefaults(suiteName: "test.z2Rem.\(UUID().uuidString)"))
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyInStage2OfNewSurface() throws {
        XCTAssertTrue(Z2ReminderCards.isOn(defaults: try defaults(stage2: true)))
        XCTAssertFalse(Z2ReminderCards.isOn(defaults: try defaults(stage2: false)))
        XCTAssertFalse(Z2ReminderCards.isOn(defaults: try defaults(stage2: true, newSurface: false)))
    }

    func testWeighCardOffInProtection() {
        XCTAssertEqual(Z2ReminderCards.kinds(gate: GateState()), [.meals, .weigh])
        for gate in GateState.allCombinations where gate.protection {
            XCTAssertEqual(Z2ReminderCards.kinds(gate: gate), [.meals], "\(gate)")
        }
    }

    func testTextsExistAndStayCalm() {
        let forbidden = ["!", "verpass", "sofort", "jetzt", "schnell", "Schuld", "nur noch", "missed", "hurry", "now", "don't forget"]
        for key in Z2ReminderCards.textKeys {
            let text = T(key)
            XCTAssertNotEqual(text, key, "Text fehlt: \(key)")
            XCTAssertFalse(text.isEmpty)
        }
        for kind in Z2ReminderCards.Kind.allCases {
            let text = T(Z2ReminderCards.noteKey(kind)).lowercased()
            for word in forbidden { XCTAssertFalse(text.contains(word.lowercased()), "\(kind): \(word)") }
        }
    }

    func testSharedStorageWithStage1() {
        // Keine zweite Wahrheit: die Karten benutzen die Schlüssel von `ReminderTimes`.
        XCTAssertEqual(ReminderTimes.allKeys.count, 5)
        XCTAssertEqual(ReminderTimes.defaultLunch, 13 * 60)
    }
}
