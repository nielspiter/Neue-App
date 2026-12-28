import XCTest
import PhotoCore
@testable import GainPlate

/// Nachprüfung vom 28.12.2026, Runde 4: N5 und K12 bis K16.
@MainActor
final class Nachpruefung28Runde4Tests: XCTestCase {
    private let languages: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let now = Date(timeIntervalSince1970: 1_798_700_000)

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

    // MARK: N5 Wochen-Abgleich bei „trifft zu“

    private func plan(goal: String, sex: String, weight: String, height: String) -> GainPlan {
        let answers = OnboardingAnswers(values: ["goal": goal, "sex": sex, "birthYear": "1992", "height": height, "weight": weight,
                                                 "target": weight, "activity": "medium", "trainingDays": "3", "edHistory": "no"])
        return GainPlan.make(from: answers, now: now, rangeSurplus: false)
    }

    private func check(_ plan: GainPlan, start: Double, perWeek: Double, rangeOn: Bool, health: Bool) -> WeeklyCheck? {
        let weights: [(date: Date, kg: Double)] = stride(from: 21, through: 0, by: -7).map { back in
            (date: now.addingTimeInterval(Double(-back) * 86_400), kg: start + perWeek * Double(21 - back) / 7)
        }
        let meals: [Date] = (0...21).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: weights, mealDates: meals, anticipates: false, rangeOn: rangeOn,
                                    healthFlag: health, now: now)
    }

    func testHealthAnswerNeverLowersTheTargetForAnyGoalOrCourse() throws {
        var lowered = 0
        var held = 0
        let people: [(sex: String, kg: String, cm: String)] = [("female", "65", "168"), ("male", "80", "180"), ("other", "58", "165")]
        for goal in ["muscle", "gain", "both", "maintain", RecompGoal.raw] {
            for person in people {
                let base = plan(goal: goal, sex: person.sex, weight: person.kg, height: person.cm)
                let kg: Double = try XCTUnwrap(Double(person.kg))
                for surplus in [0.0, 400.0] {
                    var plan = base
                    // Auch ein von Hand höher gesetztes Ziel wird nicht gesenkt.
                    plan.kcalTarget += surplus
                    for perWeek in stride(from: -0.6, through: 1.0, by: 0.1) {
                        for rangeOn in [true, false] {
                            let name = "\(goal) \(person.sex) \(perWeek) \(rangeOn) \(surplus)"
                            let safe = try XCTUnwrap(check(plan, start: kg, perWeek: perWeek, rangeOn: rangeOn, health: true), name)
                            XCTAssertNotEqual(safe.kind, .lower, name)
                            XCTAssertGreaterThanOrEqual(safe.newTarget, plan.kcalTarget, name)
                            XCTAssertGreaterThanOrEqual(safe.applied(to: plan).kcalTarget, plan.kcalTarget, name)
                            if safe.heldForHealth {
                                held += 1
                                XCTAssertEqual(safe.kind, .keep, name)
                                XCTAssertEqual(safe.keepKey(goal: .hold), "gp409.weekly.healthHeld", name)
                            }
                            let usual = try XCTUnwrap(check(plan, start: kg, perWeek: perWeek, rangeOn: rangeOn, health: false), name)
                            XCTAssertFalse(usual.heldForHealth, name)
                            if usual.kind == .lower { lowered += 1 }
                            // Steigern und Schutzbremse bleiben, wie sie sind.
                            if usual.kind == .raise { XCTAssertEqual(safe, usual, name) }
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(lowered, 0, "ohne die Angabe wird gesenkt, sonst prüft der Test nichts")
        XCTAssertGreaterThan(held, 0)
    }

    func testHealthNoteStaysOnTheGoalPagesAndNamesInsulin() throws {
        for page in ["PlanRevealView", "Z2GoalRangeView", "GoalViews", "GoalFineTuneView"] {
            XCTAssertTrue(try file("Sources/Views/\(page).swift").contains("HealthNote("), page)
        }
        let note = try file("Sources/Views/HealthNote.swift")
        for key in ["gp408.plan.health", "gp409.health.check", "gp409.health.diabetes", "gp409.health.change"] {
            XCTAssertTrue(note.contains("\"\(key)\""), key)
        }
        for language in languages {
            XCTAssertTrue(try text("gp409.health.diabetes", language).lowercased().contains("insul"), language)
            XCTAssertTrue(try text("gp409.weekly.healthHeld", language).contains("%1$@"), language)
        }
    }

    // MARK: K12 Summen mit fehlenden Werten

    func testDayNoteCountsEntriesWithoutAValue() {
        XCTAssertNil(MissingMacros.dayNote([]))
        XCTAssertNil(MissingMacros.dayNote([[], []]))
        let protein = MissingMacros.name(.protein), fat = MissingMacros.name(.fat)
        XCTAssertEqual(MissingMacros.dayNote([[.protein], []]), T("gp409.day.missing.one", protein))
        let both = MissingMacros.dayNote([[.protein], [.protein, .fat]]) ?? ""
        XCTAssertTrue(both.contains(T("gp409.day.missing.many", protein, 2)))
        XCTAssertTrue(both.contains(T("gp409.day.missing.one", fat)))
    }

    func testTodaySummaryCarriesTheNote() {
        var item = MealItem(name: "Riegel", grams: 50, kcal: 200, protein: 0, carbs: 20, fat: 8)
        item.missing = [SurfaceMacro.protein.rawValue]
        let gap = Meal(date: now, name: "Riegel", kcal: 200, protein: 0, carbs: 20, fat: 8, items: [item])
        let full = Meal(date: now, name: "Skyr", kcal: 120, protein: 20, carbs: 8, fat: 1)
        XCTAssertEqual(NewTodaySummary.make(plan: nil, meals: [gap, full], day: now).missingNote,
                       T("gp409.day.missing.one", MissingMacros.name(.protein)))
        XCTAssertNil(NewTodaySummary.make(plan: nil, meals: [full], day: now).missingNote)
        XCTAssertNil(NewTodaySummary.make(plan: nil, meals: [gap], day: now, countsMissing: false).missingNote, "Wochenleiste")
    }

    func testEveryDaySumShowsTheNote() throws {
        XCTAssertTrue(try file("Sources/Views/Z2RangeViews.swift").contains("summary.missingNote"))
        XCTAssertTrue(try file("Sources/Views/DiaryParts.swift").contains("eaten.missingNote"))
        XCTAssertTrue(try file("Sources/Views/DiaryView.swift").contains("meals.missingNote"))
    }

    // MARK: K13 Foto aus der Mediathek

    func testLibraryPhotoIsRecognisedBySize() {
        XCTAssertTrue(LibraryPhoto.isFromLibrary(sides: [2048]))
        XCTAssertTrue(LibraryPhoto.isFromLibrary(sides: [1170, 2048]))
        XCTAssertFalse(LibraryPhoto.isFromLibrary(sides: [4032]))
        XCTAssertFalse(LibraryPhoto.isFromLibrary(sides: [2048, 4032]), "eines ist eben aufgenommen")
        XCTAssertFalse(LibraryPhoto.isFromLibrary(sides: []))
        XCTAssertEqual(LibraryPhoto.pixels(ImagePrep.placeholder(color: .gray, size: CGSize(width: 300, height: 400))), 400)
    }

    func testCoreStillShrinksLibraryPhotosToThatSize() throws {
        let core = "../../Packages/PhotoCore/Sources/PhotoCore/"
        XCTAssertTrue(try file(core + "AI/ImagePrep.swift").contains("downsampled(data: Data, maxSide: CGFloat = 2048)"))
        XCTAssertTrue(try file(core + "Capture/CaptureView.swift").contains("ImagePrep.downsampled(data: data)"))
    }

    func testLibraryPhotoAsksUntilTheTimeIsChosen() {
        let slots = MealSlots.standard
        func draft(day: Date? = nil, captured: Date? = nil, library: Bool = true) -> BookingDraft {
            Z2EntryDay.photoDraft(day: day, slotID: nil, fromLibrary: library, captured: captured, now: now, slots: slots)
        }
        XCTAssertTrue(draft().asksWhen)
        XCTAssertTrue(draft(captured: now.addingTimeInterval(-60)).asksWhen)
        XCTAssertFalse(draft(library: false).asksWhen, "Kamerafoto: jetzt")
        let yesterday = now.addingTimeInterval(-86_400)
        XCTAssertFalse(draft(day: yesterday).asksWhen, "Tag schon gewählt")
        let byDay = draft()
        XCTAssertTrue(byDay.setDay(yesterday, now: now, slots: slots))
        XCTAssertFalse(byDay.asksWhen)
        let byTime = draft()
        byTime.setTime(now.addingTimeInterval(-3_600), now: now)
        XCTAssertFalse(byTime.asksWhen)
        let bySlot = draft()
        bySlot.setSlot(slots[0].id, now: now, slots: slots)
        XCTAssertFalse(bySlot.asksWhen)
    }

    func testBookingAndPlateBothAskFirst() throws {
        let page = try file("Sources/Views/MealResultView.swift")
        XCTAssertTrue(page.contains("askWhen = .book") && page.contains("askWhen = .plate"))
        XCTAssertTrue(page.contains("fromLibrary: LibraryPhoto.asks(scan.images)"))
        for language in languages { XCTAssertFalse(try text("gp409.photo.when.d", language).isEmpty) }
    }

    // MARK: K14 Kochschritte ohne feste Wassermenge

    func testStepsOfPlanDishesNameNoFixedAmount() throws {
        let amount = try NSRegularExpression(pattern: "[0-9]+ ?(ml|g|l)\\b")
        for language in languages {
            for dish in PlanDish.all where !dish.lean {
                for key in dish.stepKeys {
                    let step = try text(key, language)
                    let range = NSRange(step.startIndex..., in: step)
                    XCTAssertNil(amount.firstMatch(in: step, range: range), "\(language) \(key): \(step)")
                }
            }
        }
    }

    // MARK: K15 Eiweiß im Wochenplan

    func testProteinGapIsTold() throws {
        // Beispiel der Prüfung: 1.740 kcal, 60 kg × 1,8 g = 108 g Eiweiß.
        let week = WeekPlan.make(kcalTarget: 1_740, appetite: nil, start: now, excluding: [.meat, .fish])
        XCTAssertFalse(week.days.filter { $0.proteinGap(target: 108) != nil }.isEmpty)
        for day in week.days {
            if let gap = day.proteinGap(target: 108) {
                XCTAssertEqual(gap, 108 - day.protein, accuracy: 0.001)
                XCTAssertGreaterThan(gap, 10)
            } else {
                XCTAssertGreaterThanOrEqual(day.protein, 97.2 - 0.001)
            }
            XCTAssertNil(day.proteinGap(target: day.protein))
            XCTAssertNil(day.proteinGap(target: 0))
        }
        XCTAssertTrue(try file("Sources/Views/WeekPlanView.swift").contains("gp409.week.protein"))
        for language in languages {
            let line = try text("gp409.week.protein", language)
            for part in ["%1$@", "%2$@", "%3$@"] { XCTAssertTrue(line.contains(part), "\(language) \(part)") }
        }
    }

    // MARK: K16 Datenschutz: überall dieselben vier Arten

    func testAllPrivacyPapersNameTheSameData() throws {
        let plist = try XCTUnwrap(NSDictionary(contentsOf: appRoot.appendingPathComponent("Resources/PrivacyInfo.xcprivacy")) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let names: [String] = types.compactMap { $0["NSPrivacyCollectedDataType"] as? String }.sorted()
        let wanted: [String] = ["DeviceID", "OtherUserContent", "PhotosorVideos", "SearchHistory"]
        XCTAssertEqual(names, wanted.map { "NSPrivacyCollectedDataType" + $0 })
        for type in types {
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        }

        let store = try file("STORE.md").components(separatedBy: "\n").filter { $0.hasPrefix("| ") && $0.contains("| ja (") }
        XCTAssertEqual(store.count, 4)
        for name in ["Fotos oder Videos", "Andere Benutzerinhalte", "Suchverlauf", "Geräte-ID"] {
            XCTAssertEqual(store.filter { $0.contains(name) }.count, 1, name)
        }
        let block = try file("../../docs/gainplate/store-vorbereitung-block-2.md")
        XCTAssertTrue(block.contains("= Fotos oder Videos, Andere Nutzerinhalte, Suchverlauf, Geräte-ID.**"))
        XCTAssertEqual(block.components(separatedBy: "\n").filter { $0.hasPrefix("| ") && $0.contains("| **angeben**") }.count, 4)
        let page = try file("../../docs/gainplate/privacy.html")
        for part in ["Suchbegriff", "search term", "zufällig erzeugte Kennung", "randomly generated device identifier"] {
            XCTAssertTrue(page.contains(part), part)
        }
    }

    func testRemainingNeedIsNeitherSentNorDeclared() throws {
        XCTAssertEqual(Recipe.analysisContext(), [:])
        XCTAssertEqual(Recipe.analysisContext(isText: true), ["input": "text"])
        for path in ["APP.md", "SOLL.md", "STORE.md", "../../docs/gainplate/store-vorbereitung-block-2.md", "../../docs/gainplate/privacy.html"] {
            let paper = try file(path)
            for old in ["remaining_kcal", "remaining_protein", "noch offene kcal", "noch offenen Kalorien", "remaining calories"] {
                XCTAssertFalse(paper.contains(old), "\(path): \(old)")
            }
        }
        let folder = appRoot.appendingPathComponent("Sources")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil))
        for case let url as URL in files where url.pathExtension == "swift" {
            XCTAssertFalse(try String(contentsOf: url, encoding: .utf8).contains("remaining_"), url.lastPathComponent)
        }
    }
}
