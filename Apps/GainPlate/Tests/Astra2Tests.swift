import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Gegenlesen Aufgaben-2 (2.12.2026): G-44 als Routen- und Schreibtest (ein Planungs-Editor, Rückweg je Einstieg,
/// Favorit öffnet nur die Portion), Foto-Ergebnis mit einer Hauptzahl und Beleg, „ca.“ nach Messlatte 38a, Rollen zur
/// Zielzeile, Restaurant mit festem Testdatum bis zum einen Eintrag und ausgeführtem Rückgängig, Wiegung außerhalb des
/// Prüfzeitraums mit Grund, Sicherung: Abbruch, falscher Schlüssel und kaputte Datei lassen den Bestand unverändert.
@MainActor
final class Astra2Tests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var suites: [String] = []
    private var folders: [URL] = []

    override func setUp() {
        super.setUp()
        MealUndo.shared.pending = nil
    }

    override func tearDown() {
        MealUndo.shared.pending = nil
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        folders.forEach { try? FileManager.default.removeItem(at: $0) }
        containers = []
        super.tearDown()
    }

    /// Gregorianisch in UTC: feste Testdaten unabhängig von der Zeitzone des Rechners.
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// Fester Tag: `day` im Dezember 2026 (5 = Samstag), Uhrzeit in UTC.
    private func dec(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        var parts = DateComponents()
        parts.year = 2026
        parts.month = day > 20 ? 11 : 12
        parts.day = day
        parts.hour = hour
        parts.minute = minute
        return cal.date(from: parts)!
    }

    private func context(_ name: String = UUID().uuidString) throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(name, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults() -> UserDefaults {
        let suite = "astra2-test-\(UUID().uuidString)"
        suites.append(suite)
        return UserDefaults(suiteName: suite)!
    }

    private func photos() -> ProgressPhotoFiles {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("astra2-photos-\(UUID().uuidString)")
        folders.append(url)
        return ProgressPhotoFiles(folder: url)
    }

    private var slots: [MealSlotDef] { MealSlots.standard }
    private var dinner: MealSlotDef { MealSlots.slot(id: "dinner", in: MealSlots.standard) ?? MealSlots.standard[0] }

    // MARK: G-44: ein Planungs-Editor für Tagebuch und Feste Mahlzeiten

    func testDiaryAndFixedMealsOpenTheSamePlanEditorRoute() throws {
        let ctx = try context()
        let monday: Date = dec(30, 10)
        let saturday: Date = dec(5, 0)
        let item: PlannedMeal = DiaryPlanning.makeItem(name: "Restaurant", values: nil, day: saturday, slot: dinner,
                                                       weekly: false, calendar: cal)
        ctx.insert(item)
        try ctx.save()
        let found: [PlanOccurrence] = DiaryPlanning.occurrences(on: saturday, items: [item], mealIDs: [], now: monday,
                                                                calendar: cal)
        let occurrence: PlanOccurrence = try XCTUnwrap(found.first)

        let fromDiary: PlanEditorRoute = .edit(from: .diary, occurrence: occurrence)
        let fromFixed: PlanEditorRoute = .edit(from: .fixedMeals, occurrence: occurrence)
        // Dieselbe kanonische Route `PL-PLAN`; Tag, Planposition und Vorkommen kommen unverändert an.
        XCTAssertEqual(PlanEditorRoute.screen, .planMeal)
        XCTAssertEqual(PlanEditorRoute.screen.rawValue, "PL-PLAN")
        XCTAssertEqual(fromDiary.target, fromFixed.target)
        XCTAssertNotEqual(fromDiary.entry, fromFixed.entry)
        XCTAssertEqual(fromDiary.existingID, item.id)
        XCTAssertEqual(fromDiary.occurrenceDay, cal.startOfDay(for: saturday))
        // Der Editor startet für beide Einstiege gleich: Samstag, Abend.
        let a = PlanEditorRoute.start(day: fromDiary.day, slotID: fromDiary.slotID, existing: item, slots: slots,
                                      now: monday, calendar: cal)
        let b = PlanEditorRoute.start(day: fromFixed.day, slotID: fromFixed.slotID, existing: item, slots: slots,
                                      now: monday, calendar: cal)
        XCTAssertEqual(a.day, b.day)
        XCTAssertEqual(a.slotID, b.slotID)
        XCTAssertEqual(a.day, cal.startOfDay(for: saturday))
        XCTAssertEqual(a.slotID, "dinner")

        // „+“ am Abend eines künftigen Tags: Tag und Platz kommen unverändert an.
        let plus: PlanEditorRoute = .new(from: .diary, day: saturday, slotID: "dinner")
        let started = PlanEditorRoute.start(day: plus.day, slotID: plus.slotID, existing: nil, slots: slots, now: monday,
                                            calendar: cal)
        XCTAssertEqual(started.day, cal.startOfDay(for: saturday))
        XCTAssertEqual(started.slotID, "dinner")
    }

    func testCancelWritesNothingAndSaveWritesExactlyOnce() throws {
        let ctx = try context()
        let saturday: Date = dec(5, 0)
        // Abbrechen: der Editor wurde geöffnet, aber nie gespeichert.
        let route: PlanEditorRoute = .new(from: .diary, day: saturday, slotID: "dinner")
        _ = PlanEditorRoute.start(day: route.day, slotID: route.slotID, existing: nil, slots: slots, now: dec(30, 10),
                                  calendar: cal)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 0, "Abbrechen schreibt nichts")

        // Ohne Namen und ohne Inhalt schreibt auch „Speichern“ nichts.
        var empty = PlanEditorWrite()
        XCTAssertNil(empty.save(existing: nil, name: "  ", values: nil, day: saturday, slot: dinner, weekly: false,
                                context: ctx, calendar: cal))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 0)

        // Speichern genau einmal: ein Doppeltipp legt nichts zweites an.
        var write = PlanEditorWrite()
        let first: PlannedMeal? = write.save(existing: nil, name: "Restaurant", values: nil, day: saturday, slot: dinner,
                                             weekly: false, context: ctx, calendar: cal)
        let second: PlannedMeal? = write.save(existing: nil, name: "Restaurant", values: nil, day: saturday,
                                              slot: dinner, weekly: false, context: ctx, calendar: cal)
        XCTAssertNotNil(first)
        XCTAssertNil(second)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
        XCTAssertEqual(first?.slotID, "dinner")
        XCTAssertTrue(cal.isDate(first?.date ?? .distantPast, inSameDayAs: saturday))

        // Ändern aus „Feste Mahlzeiten“: dieselbe Position, kein Duplikat.
        let item: PlannedMeal = try XCTUnwrap(first)
        var edit = PlanEditorWrite()
        let changed: PlannedMeal? = edit.save(existing: item, name: "Pizzeria", values: nil, day: saturday, slot: dinner,
                                              weekly: false, context: ctx, calendar: cal)
        XCTAssertEqual(changed?.id, item.id)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
        XCTAssertEqual(item.name, "Pizzeria")
    }

    func testReturnPathFollowsTheEntryPoint() {
        let saturdayEvening: Date = dec(5, 19, 30)
        let id = UUID()
        let diary: PlanEditorRoute = .new(from: .diary, day: dec(5, 0), slotID: "dinner")
        XCTAssertEqual(diary.returnPath(savedDay: saturdayEvening, savedSlotID: "dinner", itemID: id, calendar: cal),
                       .diary(day: cal.startOfDay(for: saturdayEvening), slotID: "dinner"))
        let fixed: PlanEditorRoute = .new(from: .fixedMeals, day: dec(5, 0), slotID: nil)
        XCTAssertEqual(fixed.returnPath(savedDay: saturdayEvening, savedSlotID: "dinner", itemID: id, calendar: cal),
                       .fixedMeals(itemID: id))
        let sheet: PlanEditorRoute = .new(from: .logSheet, day: dec(5, 0), slotID: "lunch")
        XCTAssertEqual(sheet.returnPath(savedDay: saturdayEvening, savedSlotID: "lunch", itemID: id, calendar: cal),
                       .logSheet)
        let settings: PlanEditorRoute = .new(from: .settings, day: dec(5, 0), slotID: nil)
        XCTAssertEqual(settings.returnPath(savedDay: saturdayEvening, savedSlotID: "lunch", itemID: id, calendar: cal),
                       .settings)
    }

    func testFavoriteOpensThePortionWithoutBooking() throws {
        let ctx = try context()
        let source = Meal(name: "Skyr mit Beeren", kcal: 220, protein: 24, origin: .own)
        let favorite = FavoriteMeal(from: source)
        ctx.insert(favorite)
        try ctx.save()
        let when: Date = dec(2, 15)
        let portion: PortionDraft = FavoriteTap.portion(for: favorite, date: when)
        XCTAssertEqual(portion.values.name, "Skyr mit Beeren")
        XCTAssertEqual(portion.values.kcal, 220, accuracy: 0.01)
        XCTAssertEqual(portion.date, when)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0, "Antippen bucht nichts")
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<FavoriteMeal>()), 1, "Pflege bleibt unter Plan")
    }

    func testMethodBarNamesEveryWayWithPurpose() {
        for tab in LogTab.allCases {
            XCTAssertFalse(tab.title.isEmpty)
            XCTAssertFalse(tab.purpose.isEmpty)
            XCTAssertFalse(tab.purpose.hasPrefix("astra2."), "Text fehlt für \(tab)")
        }
        XCTAssertNotEqual(LogTab.quick.symbol, "bolt.fill", "kein Blitz ohne Namen")
    }

    func testScreenshotLeftoversBelongToTheirScenes() {
        XCTAssertTrue(TaskLeftovers.keepsPlannedTomorrow(taskShot: "g-diary-saved"))
        XCTAssertFalse(TaskLeftovers.keepsPlannedTomorrow(taskShot: "d-eat"))
        XCTAssertFalse(TaskLeftovers.keepsPlannedTomorrow(taskShot: nil))
        XCTAssertTrue(TaskLeftovers.keepsRestaurantMeal(taskShot: "d-booked"))
        XCTAssertFalse(TaskLeftovers.keepsRestaurantMeal(taskShot: "d-undone"))
        let now: Date = dec(2, 12)
        let outside: Date = TaskDays.outsideWeighDay(now: now, calendar: cal)
        XCTAssertEqual(TaskDays.daysAgo(outside, now: now, calendar: cal), WeeklyCheck.window + 5)
        XCTAssertEqual(TaskDays.planDay(now: now, calendar: cal), cal.startOfDay(for: dec(3, 0)))
    }

    // MARK: Foto-Ergebnis: eine Hauptzahl, Annahme, Beleg

    func testMainLineRefersToTheChosenShare() {
        let half: String = ResultWording.mainLine(eaten: .half, portion: 1, kcal: 400)
        XCTAssertEqual(half, T("astra2.res.line", T("astra2.res.forHalf"), ApproxDisplay.kcalText(400)))
        XCTAssertTrue(half.hasPrefix(T("astra2.res.forHalf")))
        XCTAssertTrue(half.contains(T("gp2.ca")), half)
        XCTAssertEqual(ResultWording.prefix(eaten: .all, portion: 1), T("astra2.res.forAll"))
        XCTAssertTrue(ResultWording.prefix(eaten: .custom, portion: 1.5).contains(PortionScale.label(1.5)))
        // Anteil im Beleg widerspricht der Wahl nicht („Hälfte“, nicht „1 ×“).
        XCTAssertEqual(ResultWording.shareText(eaten: .half, portion: 1), T("astra2.res.share.half"))
        XCTAssertFalse(ResultWording.shareText(eaten: .half, portion: 1).contains("1 ×"))
    }

    func testUnknownNamesTheAssumptionInWords() {
        for question in [PlateQuestion.fat, .portion, .plate] {
            let text: String = ResultWording.assumption(for: question) ?? ""
            XCTAssertFalse(text.isEmpty)
            XCTAssertFalse(text.contains("kcal"), "Annahme in Worten, ohne Zuschlag: \(text)")
        }
        XCTAssertNil(ResultWording.assumption(for: .none))
    }

    func testNewTextsAvoidForbiddenWords() {
        let keys: [String] = ["astra2.res.forAll", "astra2.res.forHalf", "astra2.res.assume.fat",
                              "astra2.res.assume.portion", "astra2.res.assume.plate", "astra2.res.share.all",
                              "astra2.res.share.half", "astra2.res.receipt.value", "astra2.tab.ai.d",
                              "astra2.tab.quick.d", "astra2.amount.other.d", "astra2.plan.protected.ed",
                              "astra2.plan.protected.lowBMI", "gp2.origin.photo"]
        let forbidden: [String] = ["genau", "exakt", "präzise", "exact", "precise", "%", "zählt deine Kalorien",
                                   "bestätigt", "confirmed"]
        for key in keys {
            let text: String = T(key).lowercased()
            for word in forbidden {
                XCTAssertFalse(text.contains(word.lowercased()), "\(key): \(word)")
            }
        }
    }

    // MARK: Messlatte 38a: „ca.“ bleibt an Foto-Werten, auch nach der Buchung

    func testPhotoValuesKeepApproxAfterBookingShareAndGrams() throws {
        let ctx = try context()
        let item = MealItem(name: "Hähnchen", grams: 300, kcal: 600, protein: 60, carbs: 0, fat: 40)
        let photo = Meal(name: "Gegrillte Hähnchenschenkel", kcal: 400, protein: 35, confidence: "medium", items: [item],
                         origin: .photo, kcalLow: 300, kcalHigh: 500, proteinLow: 25, proteinHigh: 45)
        photo.servedShare = 0.5
        let booked: [Meal] = Booking.commit([photo], day: dec(2, 0), slotID: "lunch", date: dec(2, 12), context: ctx,
                                            slots: slots, defaults: defaults(), calendar: cal, registerUndo: false)
        let entry: Meal = try XCTUnwrap(booked.first)
        XCTAssertTrue(entry.isEstimate, "Fest ist die Buchung, nicht die Genauigkeit des Fotos")
        XCTAssertTrue(entry.kcalText.hasPrefix(T("gp2.ca")), entry.kcalText)
        XCTAssertEqual(entry.originText, T("gp2.origin.photo"))
        XCTAssertNotEqual(entry.originText, T("origin.confirmed"))
        XCTAssertTrue(ResultWording.receiptValue(kcal: entry.kcal).hasPrefix(T("gp2.ca")))
        // Anteil berichtigt: weiter „ca.“.
        ServedShare.apply(0.75, to: entry)
        XCTAssertTrue(entry.isEstimate)
        XCTAssertTrue(entry.kcalText.hasPrefix(T("gp2.ca")))
        // Gramm berichtigt (ohne Verknüpfung mit einem Listen-Eintrag): weiter „ca.“.
        entry.setAmount(grams: 200)
        XCTAssertTrue(entry.isEstimate)
        XCTAssertTrue(entry.kcalText.hasPrefix(T("gp2.ca")))
        // Erst eine selbst eingetippte Kalorienzahl steht ohne „ca.“.
        entry.kcal = 450
        entry.confirmed = true
        XCTAssertFalse(entry.isEstimate)
        XCTAssertFalse(entry.kcalText.hasPrefix(T("gp2.ca")))
        // Packung, Etikett, feste Liste und eigenes Gericht: ohne „ca.“.
        for origin in [Meal.Origin.package, .label, .list, .recipe, .own] {
            let fixed = Meal(name: "Fest", kcal: 300, protein: 10, origin: origin)
            XCTAssertFalse(fixed.isEstimate, "\(origin)")
            XCTAssertFalse(fixed.kcalText.hasPrefix(T("gp2.ca")), "\(origin)")
        }
    }

    // MARK: Rollen zur Zielzeile

    func testScrollRuleFindsTheBookedRowAndKeepsItAboveTheBar() {
        let a = Meal(date: dec(2, 8), name: "Frühstück", kcal: 400, protein: 20, origin: .own)
        let b = Meal(date: dec(2, 12), name: "Mittag", kcal: 600, protein: 30, origin: .own)
        let c = Meal(date: dec(2, 13), name: "Nachtisch", kcal: 200, protein: 5, origin: .own)
        XCTAssertNil(DiaryScrollRule.target(highlighted: [], dayMeals: [a, b, c]))
        XCTAssertEqual(DiaryScrollRule.target(highlighted: [c.id, b.id], dayMeals: [c, a, b])?.id, b.id)
        XCTAssertLessThan(DiaryScrollRule.anchorY, 0.5, "Zeile im oberen Teil, nie hinter der Leiste")
        XCTAssertGreaterThan(DiaryScrollRule.bottomMargin(undoBarShown: true), 0)
        XCTAssertEqual(DiaryScrollRule.bottomMargin(undoBarShown: false), 0)
        let d = Meal(date: dec(2, 14), name: "Riegel", kcal: 200, protein: 5, origin: .own)
        XCTAssertTrue(DiaryScrollRule.needsExpand(d, slotMeals: [a, b, c, d], visiblePerSlot: 3))
        XCTAssertFalse(DiaryScrollRule.needsExpand(a, slotMeals: [a, b, c, d], visiblePerSlot: 3))
    }

    // MARK: Schutz-Kopf unter Plan

    func testProtectedPlanHeadHasOneReasonWithoutGoalDirection() {
        for protection in [Protection.edCaution, .lowBMI, .both] {
            let reason: String = PlanProtectionText.reason(protection)
            XCTAssertFalse(reason.isEmpty)
            XCTAssertFalse(reason.contains(T("plan3.head.state.gain")), "kein „Zunehmen“ im Schutzfall")
            XCTAssertFalse(reason.contains("kg"))
        }
        XCTAssertEqual(PlanProtectionText.reason(.none), "")
    }

    // MARK: Restaurant mit festem Testdatum (Samstag, 5.12.2026)

    func testRestaurantFromPlanToOneBookedEntryAndExecutedUndo() throws {
        let ctx = try context()
        let store: UserDefaults = defaults()
        let monday: Date = dec(30, 10)
        let saturday: Date = dec(5, 0)
        let evening: Date = dec(5, 19, 30)
        let item: PlannedMeal = DiaryPlanning.makeItem(name: "Restaurant", values: nil, day: saturday, slot: dinner,
                                                       weekly: false, calendar: cal)
        ctx.insert(item)
        try ctx.save()
        XCTAssertEqual(item.state(on: saturday, mealIDs: [], now: monday, calendar: cal), .upcoming)
        XCTAssertEqual(item.state(on: saturday, mealIDs: [], now: evening, calendar: cal), .due, "am Samstag fällig")
        XCTAssertFalse(item.hasValues, "geplant ohne Werte, zählt nicht")

        // „Entfällt“ und „Rückgängig“ ausgeführt: Planzeile wieder offen, Verbrauch unverändert.
        let reopen: MealUndo.PlanReopen = DiaryPlanning.skip(item, day: saturday, context: ctx, calendar: cal)
        XCTAssertEqual(item.state(on: saturday, mealIDs: [], now: evening, calendar: cal), .skipped)
        MealUndo.shared.registerSkipped(item.name, reopen: reopen)
        MealUndo.shared.undo(in: ctx, defaults: store)
        XCTAssertNil(MealUndo.shared.pending)
        XCTAssertEqual(item.state(on: saturday, mealIDs: [], now: evening, calendar: cal), .due)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0, "Verbrauch unverändert")

        // „Gegessen eintragen“ bis zu genau einem Abendeintrag ohne offene Planzeile.
        let pizza = Meal(date: evening, name: "Pizza Margherita", kcal: 950, protein: 38, origin: .own)
        let booked: [Meal] = Booking.commit([pizza], day: saturday, slotID: "dinner", date: evening, planItemID: item.id,
                                            planDay: saturday, context: ctx, slots: slots, defaults: store, calendar: cal)
        let all: [Meal] = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.slotID, "dinner")
        let ids = Set(booked.map(\.id))
        XCTAssertEqual(item.state(on: saturday, mealIDs: ids, now: evening, calendar: cal), .done)
        XCTAssertTrue(DiaryPlanning.occurrences(on: saturday, items: [item], mealIDs: ids, now: evening, calendar: cal)
            .isEmpty, "keine offene Planzeile mehr")

        // „Rückgängig“ der Buchung ausgeführt: Eintrag weg, Planzeile wieder offen.
        MealUndo.shared.undo(in: ctx, defaults: store)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        XCTAssertEqual(item.state(on: saturday, mealIDs: [], now: evening, calendar: cal), .due)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
    }

    // MARK: Wiegung außerhalb des Prüfzeitraums

    func testWeighInOutsideThePeriodNamesDateReasonAndPeriod() {
        let checkDay: Date = dec(2, 12)
        let start: Date = cal.date(byAdding: .day, value: -7, to: checkDay)!
        let period: (start: Date, end: Date) = (start: start, end: checkDay)
        let outside: Date = cal.date(byAdding: .day, value: -12, to: checkDay)!
        let inside: Date = cal.date(byAdding: .day, value: -2, to: checkDay)!
        let rows: [WeighInBasis.Row] = WeighInBasis.rows(weights: [(outside, 67.1), (inside, 67.9)], basisSince: nil,
                                                         period: period, calendar: cal)
        XCTAssertEqual(rows.map(\.status), [.counted, .outsidePeriod])
        let row: WeighInBasis.Row = rows[1]
        XCTAssertEqual(row.date, outside, "identifizierbares Datum")
        let periodText: String = WeighInBasis.periodText(period)
        let reason: String = WeighInBasis.reasonText(row.status, periodText: periodText, nextCheck: nil)
        XCTAssertEqual(reason, T("prot4.basis.outside", periodText))
        XCTAssertTrue(reason.contains(periodText), "Grund nennt den Zeitraum")
        XCTAssertNotEqual(reason, T("prot4.basis.counted"))
        XCTAssertEqual(WeighInBasis.reasonText(.counted, periodText: periodText, nextCheck: nil), T("prot4.basis.counted"))
    }

    // MARK: Sicherung: Abbruch, falscher Schlüssel, kaputte Datei

    private func seedExisting(_ ctx: ModelContext) throws {
        ctx.insert(Meal(date: dec(1, 8), name: "Haferflocken", kcal: 500, protein: 20, origin: .own))
        ctx.insert(Meal(date: dec(1, 12), name: "Linsen-Curry", kcal: 700, protein: 30, origin: .own))
        ctx.insert(WeightEntry(date: dec(1, 7), kg: 66.4))
        try ctx.save()
    }

    private func snapshot(_ ctx: ModelContext) throws -> [String] {
        let meals: [String] = try ctx.fetch(FetchDescriptor<Meal>()).map(\.name).sorted()
        let weights: [String] = try ctx.fetch(FetchDescriptor<WeightEntry>()).map { String($0.kg) }.sorted()
        return meals + weights
    }

    func testRestoreCancelWrongKeyAndBrokenFileLeaveDataUnchanged() throws {
        // Eine echte Sicherung von einem anderen iPhone.
        let other = try context()
        other.insert(Meal(date: dec(1, 9), name: "Fremder Eintrag", kcal: 300, protein: 10, origin: .own))
        try other.save()
        let file: Data = try BackupArchive.make(context: other, password: "richtig-geheim", rounds: 1_000,
                                                photos: photos(), defaults: defaults())

        let ctx = try context()
        try seedExisting(ctx)
        let store: UserDefaults = defaults()
        store.set(true, forKey: "gain.fewNumbers")
        let before: [String] = try snapshot(ctx)

        // Abbruch nach der Vorschau: gelesen, aber nicht ersetzt.
        let preview: BackupPayload = try BackupArchive.read(file, password: "richtig-geheim")
        XCTAssertEqual(preview.meals.count, 1)
        XCTAssertEqual(try snapshot(ctx), before, "Abbruch ändert nichts")

        // Falscher Schlüssel.
        XCTAssertThrowsError(try BackupArchive.read(file, password: "falsch-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .wrongPassword)
        }
        XCTAssertEqual(try snapshot(ctx), before, "falscher Schlüssel ändert nichts")

        // Kaputte Datei: verändertes Byte und richtig verschlüsselter, aber unlesbarer Inhalt.
        var tampered = file
        tampered[tampered.count - 1] ^= 0xFF
        XCTAssertThrowsError(try BackupArchive.read(tampered, password: "richtig-geheim"))
        let garbage: Data = try BackupCrypto.seal(Data("{kaputt".utf8), password: "richtig-geheim", rounds: 1_000)
        XCTAssertThrowsError(try BackupArchive.read(garbage, password: "richtig-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .damaged)
        }
        XCTAssertThrowsError(try BackupArchive.read(file.prefix(40), password: "richtig-geheim"))
        XCTAssertEqual(try snapshot(ctx), before, "kaputte Datei ändert nichts")
        XCTAssertTrue(store.bool(forKey: "gain.fewNumbers"), "Einstellungen unverändert")
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 2)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<WeightEntry>()), 1)
    }
}
