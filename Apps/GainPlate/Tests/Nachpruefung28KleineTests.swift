import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Nachprüfung vom 28.12.2026, kleine Punkte K1 bis K4 und K6 bis K11.
final class Nachpruefung28KleineTests: XCTestCase {
    private let languages: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private var appRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func file(_ path: String) throws -> String {
        try String(contentsOf: appRoot.appendingPathComponent(path), encoding: .utf8)
    }

    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: language, ofType: "lproj"), language)
        let bundle = try XCTUnwrap(Bundle(path: path), language)
        let value = bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) \(language)")
        return value
    }

    private func answers(goal: String, sex: String = "male", born: String = "1990", height: String = "180",
                         weight: String = "70", activity: String = "medium") -> OnboardingAnswers {
        OnboardingAnswers(values: ["goal": goal, "sex": sex, "birthYear": born, "height": height, "weight": weight,
                                   "target": weight, "activity": activity, "trainingDays": "3", "edHistory": "no"])
    }

    // MARK: K1 Geräte-Kennung

    func testDeviceIDIsDeclaredEverywhere() throws {
        let url = appRoot.appendingPathComponent("Resources/PrivacyInfo.xcprivacy")
        let plist = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(types.first {
            $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID"
        })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypePurposes"] as? [String],
                       ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        let page = try file("../../docs/gainplate/privacy.html")
        XCTAssertTrue(page.contains("zufällig erzeugte Kennung"))
        XCTAssertTrue(page.contains("randomly generated device identifier"))
        XCTAssertTrue(try file("STORE.md").contains("| Kennungen → Geräte-ID | ja"))
    }

    // MARK: K2 Löschen

    func testDeletingSaysWhatStays() throws {
        let page = try file("../../docs/gainplate/privacy.html")
        XCTAssertFalse(page.contains("entfernst du alle Daten vom Gerät"))
        for part in ["Nicht gelöscht werden dabei", "Schlüsselbund", "in der Health-App", "Sicherungsdateien",
                     "even after you delete the app", "delete them in the Health app"] {
            XCTAssertTrue(page.contains(part), part)
        }
        let health: [String: String] = ["de": "Apple Health", "en": "Apple Health", "fr": "Apple Santé", "es": "Apple Salud",
                                        "it": "Apple Salute", "pt": "Apple Saúde", "nl": "Apple Gezondheid", "pl": "Apple Zdrowie"]
        for language in languages {
            let message = try text("np13.delete.message", language)
            XCTAssertTrue(message.contains(try XCTUnwrap(health[language])), language)
        }
        XCTAssertFalse(try text("np13.row.deleteAll.d", "de").contains("alles"))
        XCTAssertFalse(try text("np13.row.deleteAll.d", "en").lowercased().contains("everything"))
    }

    // MARK: K3 Gesundheitsfrage bei jedem Ziel

    func testHealthQuestionIsAskedForEveryGoal() throws {
        for list in [Recipe.questions, Recipe.questionsNewSurface] {
            let question = try XCTUnwrap(list.first { $0.id == "loseHealth" })
            for goal in ["muscle", "gain", "both", "maintain", RecompGoal.raw] {
                XCTAssertTrue(question.isVisible(OnboardingAnswers(values: ["goal": goal])), goal)
            }
        }
        for language in languages {
            XCTAssertTrue(try text("gp408.plan.health", language).contains("Kalorama"), language)
        }
        let page = try file("Sources/Views/PlanRevealView.swift")
        // N6: Die Angabe steht bei jeder Antwort auf dem Plan, nicht nur bei „trifft zu“; der Hinweis kommt aus `HealthNote`.
        XCTAssertTrue(page.contains("                HealthNote().id(\"health\")"))
        XCTAssertFalse(page.contains("LoseHealthCheck.flagged()"))
        XCTAssertTrue(try file("Sources/Views/HealthNote.swift").contains("gp408.plan.health"))
    }

    // MARK: K4 fehlender Nährwert

    private func product(_ nutriments: [String: Any]) throws -> FoodProduct {
        try XCTUnwrap(OpenFoodFacts.product(from: ["product_name": "Riegel", "nutriments": nutriments],
                                            code: "4006381333931", language: "de"))
    }

    func testMissingProteinIsNotZero() throws {
        let bar = try product(["energy-kcal_100g": 400, "carbohydrates_100g": 60, "fat_100g": 12])
        XCTAssertEqual(bar.missing, [.protein])
        XCTAssertFalse(bar.per100Text.contains("0 g\n"))
        XCTAssertTrue(bar.per100Text.contains(T("gp408.na.short")))
        XCTAssertEqual(MissingMacros.text(.protein, in: bar.missing, else: "0 g"), T("gp408.na.long"))
        XCTAssertEqual(MissingMacros.text(.fat, in: bar.missing, else: "12 g"), "12 g")
        XCTAssertTrue(try XCTUnwrap(MissingMacros.note(bar.missing)).contains(T("macro.protein")))

        let meal = bar.diaryMeal(amount: 50)
        XCTAssertEqual(meal.missingMacros, [.protein])
        XCTAssertEqual(meal.proteinText, T("gp408.na.short"))
        // Halbe Menge: weiter ohne Angabe. Selbst nachgetragen: der eigene Wert gilt.
        XCTAssertEqual(meal.items.first?.scaled(by: 0.5).missing, ["protein"])
        meal.protein = 9
        XCTAssertTrue(meal.missingMacros.isEmpty)
    }

    func testRealZeroStaysZero() throws {
        let oil = try product(["energy-kcal_100g": 884, "proteins_100g": 0, "carbohydrates_100g": 0, "fat_100g": 100])
        XCTAssertTrue(oil.missing.isEmpty)
        XCTAssertNil(MissingMacros.note(oil.missing))
        XCTAssertEqual(oil.diaryMeal(amount: 10).proteinText, "0 g")
        XCTAssertNil(oil.item(amount: 10).missing)
        // Unmögliche Zahl in der Datenbank ist auch keine Angabe.
        XCTAssertEqual(try product(["energy-kcal_100g": 100, "proteins_100g": 300, "carbohydrates_100g": 1, "fat_100g": 1]).missing,
                       [.protein])
    }

    func testLabelAndOwnCorrectionKeepMissing() throws {
        let bar = try product(["energy-kcal_100g": 400, "fat_100g": 12])
        XCTAssertEqual(bar.missing, [.protein, .carbs])
        let own = ProductCorrections.apply(Nutrients(kcal: 410, protein: 8, carbs: 0, fat: 12), to: bar)
        XCTAssertEqual(own.missing, [.carbs], "nur der eingetragene Wert ist bekannt")
        XCTAssertEqual(ProductCorrections.restored(own).missing, [.protein, .carbs])
    }

    func testMissingSurvivesStorageAndOldEntriesStillLoad() throws {
        let item = MealItem(name: "Riegel", grams: 50, kcal: 200, protein: 0, carbs: 30, fat: 6, missing: ["protein"])
        XCTAssertEqual(try JSONDecoder().decode(MealItem.self, from: JSONEncoder().encode(item)).missing, ["protein"])
        let old = Data(#"{"name":"Reis","grams":100,"kcal":130,"protein_g":3,"carbs_g":28,"fat_g":0}"#.utf8)
        XCTAssertNil(try JSONDecoder().decode(MealItem.self, from: old).missing)
    }

    func testMissingTextsExist() throws {
        for language in languages {
            XCTAssertNil(try text("gp408.na.short", language).rangeOfCharacter(from: .decimalDigits), language)
            XCTAssertFalse(try text("gp408.na.long", language).isEmpty, language)
            XCTAssertTrue(try text("gp408.na.note", language).contains("%@"), language)
        }
    }

    // MARK: K6 Untergrenze, K7 Eiweiß

    func testPlanSaysWhyTheTargetIsRaised() throws {
        // Fall des Prüfers: Frau, 155 cm, 50 kg, 68 Jahre, wenig Bewegung.
        let small = GainPlan.make(from: answers(goal: "muscle", sex: "female", born: "1958", height: "155", weight: "50",
                                                activity: "low"), rangeSurplus: true)
        let need = try XCTUnwrap(small.needBelowLowestTarget())
        XCTAssertLessThan(need, 1_500)
        XCTAssertGreaterThan(small.kcalTarget, need * 1.15)
        // Üblicher Fall: kein Hinweis.
        XCTAssertNil(GainPlan.make(from: answers(goal: "muscle"), rangeSurplus: true).needBelowLowestTarget())
        XCTAssertNil(GainPlan.make(from: answers(goal: "maintain"), rangeSurplus: true).needBelowLowestTarget())
        for language in languages {
            let sentence = try text("gp408.plan.floor", language)
            XCTAssertTrue(sentence.contains("%1$@") && sentence.contains("%2$@"), language)
        }
        XCTAssertTrue(try file("Sources/Views/PlanRevealView.swift").contains("needBelowLowestTarget()"))
    }

    func testProteinHasAnUpperReferenceWeight() {
        let heavy = GainPlan.make(from: answers(goal: "maintain", weight: "142"))
        // BMI 30 bei 180 cm = 97,2 kg. Vorher 142 kg mal 1,8 = 256 g.
        XCTAssertEqual(heavy.proteinTarget, (97.2 * 1.8).rounded(), accuracy: 1)
        XCTAssertEqual(GainPlan.make(from: answers(goal: "maintain", weight: "80")).proteinTarget, 144, accuracy: 1)
        XCTAssertEqual(P8Questionnaire.proteinReferenceKg(heavy), 97.2, accuracy: 0.01)
        XCTAssertEqual(GainPlan.proteinReferenceKg(weight: 142, heightCm: 180, losing: true), 81, accuracy: 0.01)
    }

    // MARK: K8 Lizenz

    func testPackageSourceNamesTheLicence() throws {
        for language in languages {
            let source = try text("np11.source.package", language)
            XCTAssertTrue(source.contains("Open Food Facts (ODbL)"), language)
        }
    }

    // MARK: K9 Kalendertag nach einer Reise

    private func day(_ date: Date, _ zone: TimeZone) -> [Int?] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return [parts.year, parts.month, parts.day, parts.hour, parts.minute]
    }

    func testBreakfastInTokyoStaysOnItsDayInBerlin() throws {
        let tokyo = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = tokyo
        let breakfast = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 7, minute: 30)))
        let meal = Meal(date: breakfast, name: "Frühstück", kcal: 500, protein: 20)
        XCTAssertEqual(meal.zoneID, TimeZone.current.identifier)
        meal.zoneID = tokyo.identifier
        XCTAssertEqual(day(meal.date, berlin)[2], 19, "ohne Umsetzen stünde es am Vortag")

        XCTAssertTrue(MealZones.adopt(meal, zone: berlin))
        XCTAssertEqual(day(meal.date, berlin), [2026, 12, 20, 7, 30])
        XCTAssertFalse(MealZones.adopt(meal, zone: berlin), "nur einmal")
        XCTAssertTrue(MealZones.adopt(meal, zone: tokyo))
        XCTAssertEqual(meal.date, breakfast, "zurück in Tokio wieder derselbe Zeitpunkt")

        // Älterer Eintrag ohne Zone: nur stempeln.
        meal.zoneID = ""
        XCTAssertTrue(MealZones.adopt(meal, zone: berlin))
        XCTAssertEqual(meal.date, breakfast)
        XCTAssertEqual(meal.zoneID, berlin.identifier)
    }

    @MainActor
    func testAllEntriesAreMovedInTheStoreAndBackupKeepsTheZone() throws {
        let container = try ModelContainer(for: Schema(GainPlateStore.modelTypes),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let date = Date(timeIntervalSince1970: 1_797_719_400)
        for zone in ["Asia/Tokyo", "Europe/Berlin", ""] {
            let meal = Meal(date: date, name: "Zone " + zone, kcal: 100, protein: 5)
            meal.zoneID = zone
            context.insert(meal)
        }
        MealZones.adoptAll(context: context, zone: berlin)
        let meals = try context.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.count, 3)
        XCTAssertTrue(meals.allSatisfy { $0.zoneID == "Europe/Berlin" })
        XCTAssertEqual(meals.filter { $0.date == date }.count, 2)
        let first = try XCTUnwrap(meals.first)
        XCTAssertEqual(MealRecord(first).model().zoneID, "Europe/Berlin")
        var older = MealRecord(first)
        older.zoneID = nil
        XCTAssertEqual(older.model().zoneID, "", "alte Sicherung: nur stempeln, nicht verschieben")
    }

    // MARK: K10 Store-Text

    func testStoreTextMatchesTheApp() throws {
        let store = try file("STORE.md")
        for old in ["{APPNAME}", "30,99", "5,99 €", "ist in der App wählbar", "App als Ziel wählbar"] {
            XCTAssertFalse(store.contains(old), old)
        }
        let shop = try file("Config/Store.storekit")
        XCTAssertTrue(shop.contains("\"29.99\"") && store.contains("29,99 €"))
        XCTAssertTrue(shop.contains("\"8.99\"") && store.contains("8,99 €"))
        XCTAssertFalse(LoseRules.released)
    }

    // MARK: K11 Pause

    func testPauseTextDoesNotAskToOpenTheApp() throws {
        let forbidden: [String: String] = ["de": "App", "en": "app", "fr": "app", "es": "app", "it": "app", "pt": "app",
                                           "nl": " app", "pl": "aplikacj"]
        for language in languages {
            let words = try text("rem6.pause.footer", language).lowercased()
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
            let word = try XCTUnwrap(forbidden[language]).lowercased().trimmingCharacters(in: .whitespaces)
            XCTAssertFalse(words.contains { language == "pl" ? $0.hasPrefix(word) : $0 == word }, language)
        }
    }
}
