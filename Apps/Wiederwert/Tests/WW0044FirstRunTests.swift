import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0044: Hinweise für den ersten Durchlauf (neue Oberfläche). Die neuen Texte gibt es, sie bleiben ruhig und ehrlich,
/// und mit ausgeschaltetem Schalter (Tests laufen so) bleibt alles wie bisher.
final class WW0044FirstRunTests: XCTestCase {
    private let newKeys = ["q.goal.sub.new", "scan.tip.more", "stack.empty.body.new"]

    func testNewTextsExist() {
        for key in newKeys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        XCTAssertNotEqual(T("afterShare.body", "Vinted"), "afterShare.body")
        XCTAssertTrue(T("afterShare.body", "Vinted").contains("Vinted"))
    }

    /// Kein „fertiges Inserat“, kein Druck, keine Zahl, kein Ausrufezeichen.
    func testNewTextsStayCalmAndHonest() {
        for key in newKeys + ["afterShare.body"] {
            let text = T(key, "Vinted").lowercased()
            for word in ["fertig", "ready", "sofort", "garant", "!"] {
                XCTAssertFalse(text.contains(word), "\(key): \(word)")
            }
            XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), key)
        }
        // Online setzt weiter nur der Nutzer: der Satz dazu bleibt.
        XCTAssertTrue(T("afterShare.body", "Vinted").contains(T("online.yes")))
    }

    /// Der neue Untertitel ergänzt nur den Satz zum nächsten Schritt; die bisherige Aussage bleibt wörtlich.
    func testGoalSubtitleKeepsOldWording() {
        XCTAssertTrue(T("q.goal.sub.new").hasPrefix(T("q.goal.sub")))
        XCTAssertGreaterThan(T("q.goal.sub.new").count, T("q.goal.sub").count)
    }

    /// Schalter aus: Fragebogen, Kamera-Hinweise und leerer Stapel wie bisher.
    func testSwitchOffKeepsOldTexts() throws {
        try XCTSkipIf(NewSurface.isOn, "Schalter an")
        let goal = try XCTUnwrap(AppRecipe.questions.first { $0.id == "goal" })
        XCTAssertEqual(goal.subtitle, T("q.goal.sub"))
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers()).tips,
                       [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")])
        XCTAssertEqual(QuietNotice.firstStart().body, T("stack.empty.body"))
    }

    /// Die Angebots-Prüfung bekommt den Hinweis nie (sie ist nicht Teil des ersten Durchlaufs).
    func testOfferCheckTipsUnchanged() {
        XCTAssertFalse(AppRecipe.scanConfig(answers: OnboardingAnswers(), checkingOffer: true).tips.contains(T("scan.tip.more")))
    }
}
