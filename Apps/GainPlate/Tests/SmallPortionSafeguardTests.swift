import XCTest
import PhotoCore
@testable import GainPlate

/// Absicherung K (Prüfer 2.12.2026): Bei kleinen Portionen schätzt das Foto oft zu hoch (G-15, Lauf mit Rezept 8).
/// a) Der Hinweis am Ergebnis nennt das immer. b) Unter 300 angezeigten kcal steht „Sehr grobe Schätzung“ an der Zahl
/// und ein Tipp „Menge selbst eingeben“, keine Pflichtfrage. c) Dort fehlt die Aussage „ein Viertel bis ein Drittel“.
final class SmallPortionSafeguardTests: XCTestCase {
    private static func table(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                        subdirectory: nil, localization: language),
              let dict = NSDictionary(contentsOf: url) as? [String: String] else { return [:] }
        return dict
    }

    func testEveryHintNamesSmallPortionsTooHigh() {
        let de: [String: String] = Self.table("de")
        let en: [String: String] = Self.table("en")
        for key in ["one.hint", "one.hint.small"] {
            XCTAssertTrue((de[key] ?? "").contains("Bei kleinen Portionen schätzt das Foto oft zu hoch."), key)
            XCTAssertTrue((en[key] ?? "").contains("For small portions the photo often estimates too high."), key)
        }
        for key in ["one.text.hint", "one.text.hint.small"] {
            XCTAssertTrue((de[key] ?? "").contains("Bei kleinen Portionen"), key)
            XCTAssertTrue((en[key] ?? "").contains("For small portions"), key)
        }
    }

    func testSmallHintsMakeNoQuarterToThirdClaim() {
        let de: [String: String] = Self.table("de")
        let en: [String: String] = Self.table("en")
        for key in ["one.hint.small", "one.text.hint.small"] {
            let textDE: String = de[key] ?? ""
            let textEN: String = en[key] ?? ""
            XCTAssertFalse(textDE.isEmpty || textEN.isEmpty, key)
            XCTAssertFalse(textDE.contains("Viertel") || textDE.contains("Drittel"), textDE)
            XCTAssertFalse(textEN.contains("quarter") || textEN.contains("third"), textEN)
            XCTAssertTrue(textDE.contains("Circa") && textDE.contains("nicht gewogen"), textDE)
            XCTAssertTrue(textEN.contains("Approximate") && textEN.contains("not weighed"), textEN)
        }
        XCTAssertEqual(de["one.rough.amount"], "Menge selbst eingeben")
        XCTAssertEqual(en["one.rough.amount"], "Enter amount yourself")
    }

    func testSmallMeansUnder300ShownKcal() {
        XCTAssertTrue(ApproxDisplay.isSmallShown(120))
        XCTAssertTrue(ApproxDisplay.isSmallShown(280))
        // 290 wird als „ca. 300“ gezeigt: dann gilt die Zahl nicht mehr als klein.
        XCTAssertFalse(ApproxDisplay.isSmallShown(299))
        XCTAssertFalse(ApproxDisplay.isSmallShown(300))
        XCTAssertFalse(ApproxDisplay.isSmallShown(650))
        XCTAssertFalse(ApproxDisplay.isSmallShown(0))
        XCTAssertFalse(ApproxDisplay.isSmallShown(.nan))
    }

    func testVeryRoughAlwaysUnder300EvenWithOpenQuestionOrHighLevel() {
        XCTAssertTrue(ApproxDisplay.showsVeryRough(shown: .high, kcal: 200))
        XCTAssertTrue(ApproxDisplay.showsVeryRough(shown: .medium, kcal: 200, questionOpen: true))
        XCTAssertTrue(ApproxDisplay.showsVeryRough(shown: .low, kcal: 200, questionOpen: true))
        // Ab 300 wie bisher: nur bei „niedrig“ und ohne offene Frage.
        XCTAssertFalse(ApproxDisplay.showsVeryRough(shown: .high, kcal: 650))
        XCTAssertFalse(ApproxDisplay.showsVeryRough(shown: .low, kcal: 650, questionOpen: true))
        XCTAssertTrue(ApproxDisplay.showsVeryRough(shown: .low, kcal: 650))
    }

    func testHintChoiceFollowsShownNumber() {
        XCTAssertEqual(ApproxDisplay.photoHint(kcal: 200), T("one.hint.small"))
        XCTAssertEqual(ApproxDisplay.photoHint(kcal: 650), T("one.hint"))
        XCTAssertEqual(ApproxDisplay.textHint(kcal: 200), T("one.text.hint.small"))
        XCTAssertEqual(ApproxDisplay.textHint(kcal: 650), T("one.text.hint"))
    }
}
