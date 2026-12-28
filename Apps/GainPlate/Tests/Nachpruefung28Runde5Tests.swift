import SwiftData
import SwiftUI
import XCTest
import PhotoCore
@testable import GainPlate

/// Nachprüfung vom 28.12.2026, Runde 5: N6, K17 und der Teil von K18, der ohne Bedienung prüfbar ist
/// (der Weg mit Tippern: `UITests/FotoZeitfrageUITests.swift`).
@MainActor
final class Nachpruefung28Runde5Tests: XCTestCase {
    private let languages: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let now = Date(timeIntervalSince1970: 1_798_700_000)
    private var container: ModelContainer?
    private var storedAnswer: String?

    override func setUp() async throws {
        storedAnswer = UserDefaults.standard.string(forKey: LoseHealthCheck.storageKey)
    }

    override func tearDown() async throws {
        set(storedAnswer)
        UserDefaults.standard.removeObject(forKey: "qaAsksWhen")
        container = nil
    }

    private func set(_ answer: String?) {
        if let answer {
            UserDefaults.standard.set(answer, forKey: LoseHealthCheck.storageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: LoseHealthCheck.storageKey)
        }
    }

    private func file(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: language, ofType: "lproj"), language)
        let bundle = try XCTUnwrap(Bundle(path: path), language)
        let value = bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) \(language)")
        return value
    }

    // MARK: N6 Gesundheits-Angabe immer erreichbar, wirkt sofort

    /// Fall aus dem Prüfbericht: Halten, 65 kg, das Gewicht steigt um 0,5 kg je Woche. Liest die gespeicherte Angabe selbst.
    private func weeklyCheck() throws -> WeeklyCheck {
        let answers = OnboardingAnswers(values: ["goal": "maintain", "sex": "female", "birthYear": "1992", "height": "168", "weight": "65",
                                                 "target": "65", "activity": "medium", "trainingDays": "3", "edHistory": "no"])
        let plan = GainPlan.make(from: answers, now: now, rangeSurplus: false)
        let weights: [(date: Date, kg: Double)] = [21, 14, 7, 0].map { (back: Int) -> (date: Date, kg: Double) in
            let day: Date = now.addingTimeInterval(TimeInterval(-back * 86_400))
            let kg: Double = 65.0 + 0.5 * Double(21 - back) / 7.0
            return (date: day, kg: kg)
        }
        let meals: [Date] = (0...21).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return try XCTUnwrap(WeeklyCheck.evaluate(plan: plan, weights: weights, mealDates: meals, anticipates: false, rangeOn: false,
                                                  now: now))
    }

    func testEveryAnswerCanBeChangedToEveryOtherAndWorksAtOnce() throws {
        for before in [nil, LoseHealthCheck.none, LoseHealthCheck.applies] {
            for after in [LoseHealthCheck.none, LoseHealthCheck.applies] {
                let name = "\(before ?? "nie geantwortet") → \(after)"
                set(before)
                XCTAssertEqual(try weeklyCheck().kind == .lower, before != LoseHealthCheck.applies, "vorher, \(name)")
                set(after)
                let check = try weeklyCheck()
                if after == LoseHealthCheck.applies {
                    XCTAssertNotEqual(check.kind, .lower, name)
                    XCTAssertTrue(check.heldForHealth, name)
                } else {
                    XCTAssertEqual(check.kind, .lower, name)
                    XCTAssertFalse(check.heldForHealth, name)
                }
            }
        }
    }

    /// Die Ansicht selbst: Bei keiner Antwort ist sie leer, und nur „trifft zu“ zeigt den langen Hinweis.
    func testNoteIsVisibleForEveryAnswer() {
        func height(_ answer: String?, inList: Bool) -> CGFloat {
            set(answer)
            return UIHostingController(rootView: HealthNote(inList: inList).environment(PlanStore())).sizeThatFits(in: CGSize(width: 340, height: 4000)).height
        }
        for inList in [false, true] {
            let open = height(nil, inList: inList)
            let none = height(LoseHealthCheck.none, inList: inList)
            let applies = height(LoseHealthCheck.applies, inList: inList)
            XCTAssertGreaterThanOrEqual(open, 44, "nie geantwortet: antippbare Zeile")
            XCTAssertGreaterThanOrEqual(none, 44, "nichts davon: antippbare Zeile")
            XCTAssertGreaterThan(applies, max(open, none), "trifft zu: ganzer Hinweis")
        }
        XCTAssertEqual(HealthNote.stateKey(""), "gp410.health.open")
        XCTAssertEqual(HealthNote.stateKey(LoseHealthCheck.none), "gp410.health.none")
    }

    func testNoPageHidesTheNoteBehindAnAnswer() throws {
        for page in ["PlanRevealView", "Z2GoalRangeView", "GoalViews", "GoalFineTuneView"] {
            let source = try file("Sources/Views/\(page).swift")
            XCTAssertTrue(source.contains("HealthNote("), page)
            XCTAssertFalse(source.contains("LoseHealthCheck.flagged()"), page)
        }
        // Offene Seiten rechnen den Abgleich nach einer Änderung neu: Sie beobachten die Angabe, statt sie nur einmal zu lesen.
        for (page, count) in [("ProgressAreas", 2), ("TodayView", 1), ("NewProgressView", 1)] {
            let source = try file("Sources/Views/\(page).swift")
            XCTAssertEqual(source.components(separatedBy: "healthFlag: healthAnswer == LoseHealthCheck.applies").count - 1, count, page)
            XCTAssertEqual(source.components(separatedBy: "@AppStorage(LoseHealthCheck.storageKey) private var healthAnswer").count - 1,
                           count, page)
        }
    }

    func testShortRowIsCalmInAllLanguages() throws {
        for language in languages {
            for key in ["gp410.health.row", "gp410.health.none", "gp410.health.open"] {
                let value = try text(key, language)
                XCTAssertFalse(value.isEmpty, key)
                XCTAssertFalse(value.contains("!"), "\(key) \(language)")
                XCTAssertLessThanOrEqual(value.count, 45, "\(key) \(language)")
            }
        }
    }

    // MARK: K17 Was bei Text und Link hinausgeht

    func testTextFooterNamesEverythingThatIsSent() throws {
        let only: [String: [String]] = ["de": ["geht nur", "nur die Adresse"], "en": ["only your", "Only the link"], "fr": ["seul ton", "seuls l’adresse"],
                                        "es": ["solo se envía"], "it": ["inviamo solo"], "pt": ["apenas", "só é enviado"],
                                        "nl": ["versturen we alleen"], "pl": ["wysyłamy tylko"]]
        let named: [String: [String]] = ["de": ["Sprache", "Region", "Geräte-Kennung"], "en": ["language", "region", "device ID"],
                                         "fr": ["langue", "région", "identifiant d’appareil"], "es": ["idioma", "región", "identificador"],
                                         "it": ["lingua", "regione", "identificativo"], "pt": ["idioma", "região", "identificador"],
                                         "nl": ["taal", "regio", "apparaat-ID"], "pl": ["język", "region", "identyfikator"]]
        for language in languages {
            for key in ["text.footer", "rlink.footer"] {
                let value = try text(key, language)
                for word in try XCTUnwrap(only[language]) { XCTAssertFalse(value.contains(word), "\(key) \(language) \(word)") }
                for word in try XCTUnwrap(named[language]) { XCTAssertTrue(value.contains(word), "\(key) \(language) \(word)") }
            }
        }
    }

    // MARK: K18 Frage nach der Essenszeit

    func testQuestionCanBeSwitchedOnForTheUITest() {
        let small = ImagePrep.placeholder(color: .gray, size: CGSize(width: 300, height: 400))
        UserDefaults.standard.set(true, forKey: "qaAsksWhen")
        XCTAssertFalse(LibraryPhoto.isAutomated)
        XCTAssertTrue(LibraryPhoto.asks([small]))
    }

    /// „Andere Zeit wählen“ → gestern: Der Eintrag steht am Vortag, nicht heute.
    func testChosenDayIsTheDayOfTheEntry() throws {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let context = made.mainContext
        let calendar = Calendar.current
        let noon = try XCTUnwrap(calendar.date(bySettingHour: 12, minute: 0, second: 0, of: now))
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: noon))
        let draft = Z2EntryDay.photoDraft(day: nil, slotID: nil, fromLibrary: true, captured: noon, now: noon, slots: MealSlots.standard)
        XCTAssertTrue(draft.asksWhen)
        XCTAssertTrue(draft.setDay(yesterday, now: noon, slots: MealSlots.standard))
        XCTAssertFalse(draft.asksWhen)
        Booking.commit([Meal(name: "Nudeln", kcal: 500, protein: 20, origin: .photo)], day: draft.day, slotID: draft.slotID, date: draft.date,
                       context: context, slots: MealSlots.standard, registerUndo: false)
        let all = try context.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(all.on(yesterday).count, 1)
        XCTAssertTrue(all.on(noon).isEmpty)
    }
}
