import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import GainPlate

/// GP-0371 (22.12.2026): Nachprüfung. Jeder Test prüft die Wirkung: der Eintrag landet am gewählten Tag, Ziel und Sollbereich
/// passen zusammen, der 1. des Monats fehlt nicht, und mit eingeschaltetem Testmodus ist keine Einreichung freigegeben.
@MainActor
final class Z2Gp0371NachpruefungTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private let calendar = Calendar.current

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func table(_ language: String) throws -> [String: String] {
        let found: [String: String] = try source("Resources/\(language).lproj/Localizable.strings").propertyListFromStringsFileFormat()
        XCTAssertFalse(found.isEmpty, language)
        return found
    }

    private func makeContext() throws -> ModelContext {
        let made = try ModelContainer(for: Schema(GainPlateStore.modelTypes),
                                      configurations: [ModelConfiguration("gp371-\(UUID().uuidString)", isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func analysis() -> MealAnalysis {
        MealAnalysis(isFood: true, mealName: "Teller", items: [], total: Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 15),
                     confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                     confidenceReason: "", mainUncertainty: "none", sizeAnchor: "", proteinConfidence: "medium",
                     amountVisible: true)
    }

    // MARK: P12 Eintrag am gewählten Tag

    func testMealLoggedForYesterdayLandsYesterdayAndTodayStaysUnchanged() throws {
        let context = try makeContext()
        let now = Date()
        let yesterday: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: now))
        context.insert(Meal(date: now, name: "Heute", kcal: 400, protein: 20))
        try context.save()

        let draft = Z2EntryDay.draft(day: yesterday, now: now)
        let meal = Meal(date: draft.date, name: "Nachgetragen", kcal: 600, protein: 30)
        let saved = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date, context: context, registerUndo: false)
        XCTAssertEqual(saved.count, 1)

        let all = try context.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(all.on(now).map(\.name), ["Heute"], "heute bleibt, wie es war")
        XCTAssertEqual(all.on(now).totals.kcal, 400, accuracy: 0.001)
        XCTAssertEqual(all.on(yesterday).map(\.name), ["Nachgetragen"])
    }

    func testEntryDayOnlyForPastDays() {
        let now = Date()
        XCTAssertNil(Z2EntryDay.target(chosen: nil, now: now))
        XCTAssertNil(Z2EntryDay.target(chosen: now, now: now), "heute braucht kein Ziel")
        XCTAssertNil(Z2EntryDay.target(chosen: now.addingTimeInterval(2 * 86_400), now: now), "künftige Tage werden geplant")
        let past = Z2EntryDay.target(chosen: now.addingTimeInterval(-3 * 86_400), now: now)
        XCTAssertNotNil(past)
        XCTAssertNil(Z2EntryDay.note(day: now, now: now))
        XCTAssertNotNil(Z2EntryDay.note(day: past, now: now), "das Blatt sagt, für welchen Tag")
        XCTAssertTrue(calendar.isDate(Z2EntryDay.draft(day: nil, now: now).day, inSameDayAs: now))
    }

    /// Kein Weg im Blatt „Eintragen“ bucht mehr stillschweigend für heute.
    func testNoEntryWayIgnoresTheChosenDay() throws {
        for path in ["Sources/Views/NewSearchSheet.swift", "Sources/Views/NewBarcodeFlowView.swift", "Sources/Views/NewEntrySheet.swift"] {
            let text = try source(path)
            XCTAssertFalse(text.contains("BookingDraft()"), path)
            XCTAssertFalse(text.contains("BookingDraft(slotID:"), path)
            XCTAssertTrue(text.contains("Z2EntryDay.draft(day: day"), path)
        }
        let rootView = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(rootView.contains("QuickAddView(start: quickAddStart, day: Z2EntryDay.target(chosen: entryDay))"))
        XCTAssertTrue(rootView.contains("aimPhoto(at: pendingMeals.target(for: pending.id))"))
    }

    func testPhotoForYesterdayKeepsItsDayAfterRestart() throws {
        let store = PendingStore(folder: FileManager.default.temporaryDirectory
            .appendingPathComponent("gp371-\(UUID().uuidString)", isDirectory: true))
        defer { store.removeAll() }
        let image: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        let jpeg: Data = try XCTUnwrap(image.jpegData(compressionQuality: 0.8))
        let day: Date = calendar.startOfDay(for: Date().addingTimeInterval(-86_400))
        let aimed = UUID(), plain = UUID()
        let target = PendingStore.Target(day: day, slotID: "lunch")
        XCTAssertTrue(store.save(id: aimed, started: Date(), output: analysis(), jpegs: [jpeg], target: target))
        XCTAssertTrue(store.save(id: plain, started: Date(), output: analysis(), jpegs: [jpeg]))
        let meals = PendingMeals(store: store)
        meals.restore()
        XCTAssertEqual(meals.target(for: aimed), target)
        XCTAssertNil(meals.target(for: plain), "ein anderes Foto wird nicht mit verschoben")
        meals.remove(aimed)
        XCTAssertNil(meals.target(for: aimed))
    }

    // MARK: P16 Ziel und Sollbereich passen zusammen

    func testStartTargetAlwaysInsideTheRange() throws {
        var checked = 0
        for goal in [Z2TargetRange.Goal.hold, .gain] {
            for sex in [GainPlan.Sex.male, .female] {
                for need in stride(from: 1_300.0, through: 3_600, by: 50) {
                    for factor in [1.2, 1.375, 1.55, 1.725] {
                        for wanted in [need, need + 150, need + 500] {
                            let kcal = Z2TargetRange.fittedStartTarget(wanted, goal: goal, maintenance: need, bmr: need / factor,
                                                                       sex: sex, protection: false, rangeOn: true)
                            let floor: Double = max((need / factor * KcalFloor.standard.factor / 10).rounded() * 10, LoseRules.absoluteFloor(sex))
                            let limits = ProgramRules.kcalRange
                            let clamped: Double = min(max((need / 10).rounded() * 10, limits.lowerBound), limits.upperBound)
                            let range = try XCTUnwrap(Z2TargetRange.range(goal: goal, needKcal: clamped, floorKcal: floor, protection: false))
                            XCTAssertGreaterThanOrEqual(kcal, range.low, "\(goal) \(need) \(factor)")
                            XCTAssertLessThanOrEqual(kcal, range.high, "\(goal) \(need) \(factor)")
                            XCTAssertGreaterThanOrEqual(kcal, floor, "die Untergrenze gilt weiter")
                            checked += 1
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(checked, 1_000)
    }

    // MARK: P14 Zahlen auf der Bezahlseite

    func testEstimateLimitsAreNamedForTrialAndSubscription() throws {
        for language in AppLanguage.supported {
            let format = try XCTUnwrap(try table(language)["pay5.b.estimates"], language)
            let text = String(format: format, PremiumGate.trialDailyCap, PremiumGate.dailyCap)
            XCTAssertTrue(text.contains("\(PremiumGate.trialDailyCap)"), text)
            XCTAssertTrue(text.contains("\(PremiumGate.dailyCap)"), text)
            XCTAssertFalse(text.contains("%"), text)
        }
        XCTAssertLessThan(PremiumGate.trialDailyCap, PremiumGate.dailyCap)
    }

    // MARK: P18 „Im Sollbereich“ statt „über dem Tagesziel“

    func testInsideTheRangeIsNotCalledOver() {
        let range = Z2TargetRange.Range(goal: .gain, need: 2_550, low: 2_700, high: 3_000, raisedByFloor: false)
        func shown(_ eaten: Double) -> Z2Intake.Values {
            Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: eaten, hasEstimates: false), range: range)
        }
        XCTAssertEqual(Z2Intake.plateLabelKey(shown(2_699)), "gp374.plate.toRange", "gezählt bis zum Anfang des Bereichs")
        XCTAssertEqual(shown(2_600).remaining, 100, accuracy: 0.001)
        // GP-0374: der ganze Bereich zählt, auch unter dem einzelnen Tagesziel.
        for eaten in [2_700.0, 2_840, 3_000] {
            let values = shown(eaten)
            XCTAssertTrue(values.isInRange, "\(eaten)")
            XCTAssertFalse(values.isOver, "\(eaten)")
            XCTAssertEqual(Z2Intake.plateLabelKey(values), "gp374.plate.eaten")
            XCTAssertEqual(Z2Intake.titleKeys(values).last, "gp300.range.inside")
        }
        let over = shown(3_001)
        XCTAssertTrue(over.isOver)
        XCTAssertEqual(over.over, 1, accuracy: 0.001, "gezählt ab dem Ende des Bereichs")
        XCTAssertEqual(Z2Intake.plateLabelKey(over), "gp371.plate.over")
        // Ohne Sollbereich bleibt alles beim Tagesziel.
        let plain = Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: 2_900, hasEstimates: false), range: nil)
        XCTAssertTrue(plain.isOver)
        XCTAssertEqual(Z2Intake.plateLabelKey(plain), "gp370.plate.over")
    }

    // MARK: D7 Kein fehlender Tag im Monat

    func testEveryDayOfEveryMonthHasItsOwnCell() throws {
        for zone in ["Europe/Berlin", "America/Los_Angeles", "Pacific/Auckland", "Asia/Kolkata"] {
            for firstWeekday in [1, 2] {
                var cal = Calendar(identifier: .gregorian)
                cal.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
                cal.firstWeekday = firstWeekday
                for month in 1...24 {
                    let first = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: month, day: 1)))
                    let count = try XCTUnwrap(cal.range(of: .day, in: .month, for: first)).count
                    let days: [Z2ProgressBoard.MonthDay] = try (0..<count).map { offset in
                        Z2ProgressBoard.MonthDay(date: try XCTUnwrap(cal.date(byAdding: .day, value: offset, to: first)),
                                                 eaten: nil, level: nil, position: nil)
                    }
                    let cells = Z2MonthCells.make(days: days, calendar: cal)
                    XCTAssertEqual(Set(cells.map(\.id)).count, cells.count, "doppelte Kennung: \(zone) Monat \(month)")
                    XCTAssertEqual(cells.compactMap(\.day), days, "alle Tage, der 1. zuerst: \(zone) Monat \(month)")
                    let leading = cells.prefix { $0.day == nil }.count
                    let weekday = cal.component(.weekday, from: first)
                    XCTAssertEqual((firstWeekday - 1 + leading) % 7 + 1, weekday, "der 1. steht unter seinem Wochentag")
                }
            }
        }
        XCTAssertTrue(Z2MonthCells.make(days: [], calendar: .current).isEmpty)
        var monday = Calendar(identifier: .gregorian)
        monday.locale = Locale(identifier: "de_DE")
        monday.firstWeekday = 2
        XCTAssertEqual(Z2MonthCells.weekdays(calendar: monday).count, 7)
        XCTAssertEqual(Z2MonthCells.weekdays(calendar: monday).first, monday.shortWeekdaySymbols[1])
    }

    func testMonthLegendIsOneShortLine() throws {
        for language in AppLanguage.supported {
            let texts = try table(language)
            // GP-0374: drei Einträge mit Zeichen, Anzahl und Wort statt einer Textzeile mit „−“ und „+“.
            let parts: [String] = try ["inside", "below", "over"].map { try XCTUnwrap(texts["gp374.level.\($0)"], "\(language) \($0)") }
            XCTAssertEqual(Set(parts).count, 3, language)
            for part in parts {
                XCTAssertTrue(part.contains("%d"), "Farbe allein reicht nicht: \(part)")
                XCTAssertLessThanOrEqual(part.count, 22, part)
            }
        }
    }

    // MARK: D8 Teller

    func testRingGapNeverSwallowsAPiece() {
        // GP-0374: die Fuge gehört zum Stück und wird bei schmalen Stücken schmaler.
        let square = CGRect(x: 0, y: 0, width: 256, height: 256)
        let inset: CGFloat = Z2PlateRing.inset(side: 256)
        XCTAssertGreaterThan(inset, 0)
        for length in [0.002, 0.01, 0.1, 0.3, 0.6] {
            let box = Z2PlatePiece(start: 0.2, end: 0.2 + length, inset: inset).path(in: square).boundingRect
            XCTAssertGreaterThan(max(box.width, box.height), 40, "\(length)")
        }
    }

    func testWholeWordsKeepTheTextAndTheSpaces() {
        let name = "Skyr mit Nüssen, Voll-Korn"
        let joined = Z2WholeWords.joined(name)
        XCTAssertEqual(joined.replacingOccurrences(of: Z2WholeWords.joiner, with: ""), name)
        XCTAssertFalse(joined.contains(Z2WholeWords.joiner + " "))
        XCTAssertTrue(joined.contains("s\(Z2WholeWords.joiner)s"), "keine Trennstelle in „Nüssen“")
    }

    // MARK: D9 Jede Mahlzeit einmal

    func testMealShownAboveIsLeftOutBelow() {
        let all = Z2MealsTab.entries(for: .all, recent: ["Haferflocken"], saved: [" haferflocken ", "Suppe"])
        XCTAssertEqual(all.map(\.id), [Z2MealsTab.key("Haferflocken"), Z2MealsTab.key("Suppe")])
        XCTAssertEqual(all.map(\.source), [.recent, .saved])
    }

    // MARK: D12 Ein Ziel-Eintrag

    func testProfileShowsOneGoalRow() {
        let merged = Z2ProfileTen.merged(Z2ProfileTen.frequentOrder)
        XCTAssertEqual(merged, [.nutritionGoals, .reminders, .units])
        XCTAssertEqual(Z2ProfileTen.merged([.goalWeight, .units]), [.goalWeight, .units], "allein bleibt das Zielgewicht erreichbar")
        XCTAssertEqual(Z2ProfileTen.unitsValue(mass: .kg, length: .cm), "kg, cm")
        XCTAssertEqual(Z2ProfileTen.unitsValue(mass: .lb, length: .inch), "lb, in")
    }

    // MARK: P2 Suche mit Treffer

    func testBasicFoodSearchFindsFoodWithNumbers() throws {
        for (word, language) in [("Banane", "de"), ("banana", "en")] {
            let hits = BasicFoods.search(word, language: language)
            XCTAssertFalse(hits.isEmpty, "\(language) \(word)")
        }
    }

    // MARK: P13 Kein Orange mehr

    func testAppAccentIsCobalt() throws {
        let color = try XCTUnwrap(UIColor(named: "AccentColor"))
        for (style, hex) in [(UIUserInterfaceStyle.light, 0x2447D6), (.dark, 0x8AA2FF)] {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: &a)
            XCTAssertEqual(Double(r), Double((hex >> 16) & 0xFF) / 255, accuracy: 0.01)
            XCTAssertEqual(Double(g), Double((hex >> 8) & 0xFF) / 255, accuracy: 0.01)
            XCTAssertEqual(Double(b), Double(hex & 0xFF) / 255, accuracy: 0.01)
        }
    }

    // MARK: P17 Erinnerungen

    func testBlockedRemindersShowTheHint() throws {
        let d = try XCTUnwrap(UserDefaults(suiteName: "gp371-blocked-\(UUID().uuidString)"))
        XCTAssertFalse(Z2StoreShots.remindersBlocked(defaults: d), "ab Werk nie vorgetäuscht")
        d.set(true, forKey: "shotRemindersBlocked")
        XCTAssertTrue(Z2StoreShots.remindersBlocked(defaults: d))
        XCTAssertTrue(Z2NotificationsOff.shows(anyReminderOn: true, authorized: false))
    }

    // MARK: P19 Sperre: keine Freigabe mit Testmodus

    /// Riegel: Steht in STORE.md „Einreichung freigegeben: ja“, muss der Testmodus aus sein, sonst ist die CI rot.
    func testNoReleaseWhileTestModeIsOn() throws {
        let store = try source("STORE.md")
        let approved = store.contains("\n- Einreichung freigegeben: ja")
        XCTAssertTrue(approved || store.contains("\n- Einreichung freigegeben: nein"), "Riegel-Zeile fehlt in STORE.md")
        XCTAssertFalse(approved && TestFeatures.inThisBuild,
                       "Einreichung freigegeben, aber der Testmodus ist noch an (Sources/TestFeatures.swift)")
        XCTAssertTrue(try source("tools/einreichung_pruefen.py").contains("Testmodus ist an"))
    }

    // MARK: P15 Datenschutzseite

    func testPrivacyPageNamesEverythingThatIsSent() throws {
        let page = try String(contentsOf: root.deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("docs/gainplate/privacy.html"), encoding: .utf8)
        for phrase in ["Speisekarte", "Link zu einem Rezept", "Tiefensensor", "auf dem Gerät selbst in Text", "Sprache der Suche",
                       "letzte Mahlzeit", "recipe link", "depth sensor", "on the device", "search language", "last meal"] {
            XCTAssertTrue(page.contains(phrase), phrase)
        }
    }

    // MARK: Texte

    func testNewTextsExistInEveryLanguage() throws {
        let german = try table("de").filter { $0.key.hasPrefix("gp371.") }
        XCTAssertGreaterThan(german.count, 10)
        for language in AppLanguage.supported {
            let texts = try table(language)
            for (key, value) in german {
                let own = texts[key] ?? ""
                XCTAssertFalse(own.isEmpty, "\(language) \(key)")
                XCTAssertEqual(own.filter { $0 == "%" }.count, value.filter { $0 == "%" }.count, "Platzhalter: \(language) \(key)")
            }
        }
    }

    func testPaywallTrialLinesFillTheirNumbers() throws {
        for language in AppLanguage.supported {
            let texts = try table(language)
            let charge = String(format: try XCTUnwrap(texts["gp371.pay.charge"]), 14, "5. Januar 2027")
            XCTAssertTrue(charge.contains("14") && charge.contains("5. Januar 2027"), charge)
            for key in ["gp371.pay.reminder", "gp371.pay.reminder.ask"] {
                XCTAssertTrue(String(format: try XCTUnwrap(texts[key]), 13).contains("13"), "\(language) \(key)")
            }
        }
        XCTAssertFalse(try source("Sources/Recipe.swift").contains("\"sparkles\""))
    }
}
