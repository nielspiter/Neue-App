import Foundation
import PhotoCore
import UserNotifications
import XCTest
@testable import Restlos

/// Fehlersuche: Wiederherstellen, Fragebogen, Tabelle, Erinnerungen bei offener App, von Hand ergänzte Zutaten.
@MainActor
final class FehlersucheTests: XCTestCase {
    /// Ohne Netz ist offen, ob es ein Abo gibt: Dann steht nie „kein Abo“ da, und nach „Abbrechen“ gar nichts.
    func testRestoreOfflineClaimsNothing() {
        let open = RestoreNote.failed(.unreachable)
        XCTAssertNotNil(open)
        XCTAssertNotEqual(open?.title, CoreText.current("paywall.restore.none.title"))
        XCTAssertNotEqual(open?.text, CoreText.current("paywall.restore.none.message"))
        XCTAssertNotEqual(open?.text, "paywall.restore.unreachable", "Text fehlt")
        XCTAssertEqual(RestoreNote.failed(.notFound)?.text, CoreText.current("paywall.restore.none.message"))
        XCTAssertNil(RestoreNote.failed(.cancelled))
        XCTAssertNil(RestoreNote.failed(.restored))
    }

    /// „Angaben ändern“ führt zum Fragebogen, ohne die gespeicherten Allergien zu löschen.
    func testChangingAnswersKeepsThem() {
        let before: OnboardingAnswers = OnboardingStore.load()
        let stage: Any? = UserDefaults.standard.object(forKey: "core.stage")
        defer {
            OnboardingStore.save(before)
            UserDefaults.standard.set(stage, forKey: "core.stage")
        }
        var answers = OnboardingAnswers()
        answers["allergies"] = "nuts,milk"
        OnboardingStore.save(answers)
        UserDefaults.standard.set(2, forKey: "core.stage")
        ProfileRedo.start()
        XCTAssertEqual(OnboardingStore.load()["allergies"], "nuts,milk")
        XCTAssertEqual(UserDefaults.standard.integer(forKey: "core.stage"), 0)
    }

    /// Umlaute und Beträge kommen in Excel richtig an: UTF-8-Kennung am Anfang, Komma in deutschen Beträgen.
    func testTableOpensInExcel() {
        let item = PantryItem(name: "Möhren", amount: "", category: "produce", useBy: .now, estValue: 1.5)
        let german = KitchenExport.make(pantry: [item], recipes: [], numbers: Locale(identifier: "de_DE"))
        XCTAssertEqual(Array(german.fileData.prefix(3)), [0xEF, 0xBB, 0xBF])
        XCTAssertTrue(german.csv.contains("\"1,50\""), german.csv)
        let english = KitchenExport.make(pantry: [item], recipes: [], numbers: Locale(identifier: "en_GB"))
        XCTAssertTrue(english.csv.contains("\"1.50\""), english.csv)
    }

    /// Haltbarkeits- und Testende-Erinnerung erscheinen auch bei offener App.
    func testOwnRemindersShowWhileAppIsOpen() {
        XCTAssertTrue(CookingTimer.presentation(for: UseByPlan.group + ".due.1").contains(.banner))
        XCTAssertTrue(CookingTimer.presentation(for: "core.trial").contains(.banner))
        XCTAssertTrue(CookingTimer.presentation(for: "fremd").isEmpty)
    }

    /// Von Hand ergänztes Fleisch gilt als Fleisch, damit der Hinweis zum Verbrauchsdatum kommt.
    func testAddedMeatKeepsItsWarning() {
        XCTAssertEqual(FridgeResultView.added("Hähnchen", language: "de").category, "meat_fish")
        XCTAssertEqual(FridgeResultView.added("Apfel", language: "de").category, "other")
    }
}
