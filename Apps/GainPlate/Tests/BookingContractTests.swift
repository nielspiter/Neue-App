import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Navigationskarte 4.1, F6 (Buchungsvertrag V1) und F7 (Tag und Planung V2): Plätze, Entwurf ohne künftigen Tag,
/// „Auswählen“ bucht nie, Teller als eine Buchung mit einem „Rückgängig“, Erfassungsstand, Konfliktfälle,
/// Planpositionen einmal und wöchentlich, Tagessumme ersetzt statt addiert.
@MainActor
final class BookingContractTests: XCTestCase {
    private var calendar: Calendar { Calendar.current }
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "BookingContractTests")
        defaults.removePersistentDomain(forName: "BookingContractTests")
        MealUndo.shared.pending = nil
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "BookingContractTests")
        MealUndo.shared.pending = nil
        super.tearDown()
    }

    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, PlannedMeal.self, ReplacedMeal.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(made)
    }

    private func at(_ dayOffset: Int, _ hour: Int, _ minute: Int = 0, from now: Date = .now) -> Date {
        let day = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: now)) ?? now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    private func meal(_ name: String, at date: Date, kcal: Double = 300) -> Meal {
        Meal(date: date, name: name, kcal: kcal, protein: 10, origin: .own)
    }

    private var slots: [MealSlotDef] { MealSlots.standard }

    // MARK: Mahlzeitenplätze (E-38)

    func testSlotsFollowTheHourAndCanBeRenamedAndAdded() {
        XCTAssertEqual(MealSlots.slot(forHour: 8, in: slots).id, "breakfast")
        XCTAssertEqual(MealSlots.slot(forHour: 12, in: slots).id, "lunch")
        XCTAssertEqual(MealSlots.slot(forHour: 19, in: slots).id, "dinner")
        // Vor dem ersten Platz: der letzte (späte Mahlzeit der Nacht).
        XCTAssertEqual(MealSlots.slot(forHour: 2, in: slots).id, "late")
        let renamed = MealSlots.renaming("lunch", to: "Mittagspause", in: slots)
        XCTAssertEqual(MealSlots.title(forID: "lunch", in: renamed), "Mittagspause")
        let added = MealSlots.adding(name: "Nach dem Training", startHour: 20, to: renamed)
        XCTAssertEqual(added.count, slots.count + 1)
        let own = added.first { !MealSlots.isBuiltIn($0.id) }
        XCTAssertNotNil(own)
        // Eingebaute Plätze lassen sich nicht löschen, eigene schon.
        XCTAssertEqual(MealSlots.removing("lunch", in: added).count, added.count)
        XCTAssertEqual(MealSlots.removing(own?.id ?? "", in: added).count, slots.count)
        // Gespeichert und wieder gelesen.
        XCTAssertEqual(MealSlots.decode(MealSlots.encode(added)), MealSlots.sorted(added))
        // Ein Eintrag ohne Platz bekommt ihn aus der Uhrzeit.
        XCTAssertEqual(MealSlots.resolvedID(slotID: "", date: at(0, 13), in: slots), "lunch")
        XCTAssertEqual(MealSlots.resolvedID(slotID: "gone", date: at(0, 8), in: slots), "breakfast")
    }

    // MARK: Entwurf „Für: Tag · Platz“ (V1)

    func testDraftNeverBooksIntoTheFutureAndKeepsTimeAtOrBeforeNow() {
        let now = at(0, 12, 30)
        let draft = BookingDraft(day: at(2, 0, from: now), mode: .log, now: now, slots: slots)
        XCTAssertTrue(calendar.isDate(draft.day, inSameDayAs: now), "Im Modus eintragen nie ein künftiger Tag")
        XCTAssertFalse(draft.setDay(at(1, 0, from: now), now: now, slots: slots))
        XCTAssertTrue(draft.setDay(at(-1, 0, from: now), now: now, slots: slots))
        draft.setSlot("dinner", now: now, slots: slots)
        XCTAssertEqual(draft.slotID, "dinner")
        XCTAssertTrue(calendar.isDate(draft.date, inSameDayAs: at(-1, 0, from: now)))
        // Heute, späterer Platz: Uhrzeit nie nach jetzt.
        let today = BookingDraft(day: now, slotID: "dinner", now: now, slots: slots)
        XCTAssertLessThanOrEqual(today.date, now)
        XCTAssertEqual(BookingDraft.combine(day: at(-3, 0), timeOf: at(0, 9, 15)), at(-3, 9, 15))
    }

    func testPickModeAndPlanItemFixTheHeader() {
        let now = at(0, 9)
        let pick = BookingDraft(day: at(3, 0, from: now), slotID: "dinner", mode: .pick, now: now, slots: slots)
        XCTAssertTrue(pick.isFixed)
        XCTAssertTrue(calendar.isDate(pick.day, inSameDayAs: at(3, 0, from: now)), "Planen darf in die Zukunft")
        XCTAssertFalse(pick.setDay(at(1, 0, from: now), now: now, slots: slots))
        XCTAssertEqual(BookingLabel.confirm(pick, fallback: "x"), T("book4.pick"))
        let log = BookingDraft(now: now, slots: slots)
        XCTAssertEqual(BookingLabel.confirm(log, fallback: "x"), T("book4.log"))
        XCTAssertEqual(BookingLabel.confirm(nil, fallback: "x"), "x")
        let fromPlan = BookingDraft(day: now, slotID: "lunch", planItemID: UUID(), planDay: now, now: now, slots: slots)
        XCTAssertTrue(fromPlan.isFixed)
    }

    func testCaptureDayIsOnlyOffered() {
        let now = at(0, 12)
        XCTAssertNil(CaptureDayOffer.offer(captureDate: nil, bookingDay: now, now: now))
        XCTAssertNil(CaptureDayOffer.offer(captureDate: at(0, 8, from: now), bookingDay: now, now: now))
        XCTAssertEqual(CaptureDayOffer.offer(captureDate: at(-2, 19, from: now), bookingDay: now, now: now),
                       calendar.startOfDay(for: at(-2, 0, from: now)))
    }

    // MARK: Buchen (V1)

    func testPlateIsOneBookingAndOneUndoRemovesAllParts() throws {
        let ctx = try context()
        let parts = [meal("Reis", at: .now), meal("Hähnchen", at: .now), meal("Soße", at: .now, kcal: 80)]
        let booked = Booking.commit(parts, day: .now, slotID: "lunch", date: .now, asPlate: true, context: ctx,
                                    slots: slots, defaults: defaults)
        XCTAssertEqual(booked.count, 3)
        XCTAssertEqual(Set(booked.map(\.plateID)).count, 1)
        XCTAssertFalse(booked[0].plateID.isEmpty)
        XCTAssertTrue(booked.allSatisfy { $0.slotID == "lunch" && $0.servedShare == 1 && $0.amount > 0 })
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 3)
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0, "Rückgängig nimmt den ganzen Teller zurück")
    }

    func testBookingAPlanItemMarksOnlyThatOccurrenceAndUndoReopensIt() throws {
        let ctx = try context()
        let dinner = MealSlots.slot(id: "dinner", in: slots) ?? slots[0]
        let item = DiaryPlanning.makeItem(name: "Restaurant", values: nil, day: at(-7, 0), slot: dinner, weekly: true)
        ctx.insert(item)
        try ctx.save()
        let day = at(0, 0)
        XCTAssertTrue(item.occurs(on: day))
        XCTAssertEqual(DiaryPlanning.occurrences(on: day, items: [item], mealIDs: []).count, 1)
        let booked = Booking.commit([meal("Pizza", at: .now, kcal: 900)], day: day, slotID: "dinner", date: .now,
                                    planItemID: item.id, planDay: day, context: ctx, slots: slots, defaults: defaults)
        let ids = Set(booked.map(\.id))
        XCTAssertEqual(item.state(on: day, mealIDs: ids), .done)
        XCTAssertTrue(DiaryPlanning.occurrences(on: day, items: [item], mealIDs: ids).isEmpty, "Eintrag ersetzt die Planzeile")
        // Nächste Woche ist wieder offen; die Reihe läuft weiter.
        XCTAssertEqual(item.state(on: at(7, 0), mealIDs: ids), .upcoming)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        XCTAssertEqual(item.state(on: day, mealIDs: []), .due)
        // Gelöschter Eintrag (ohne Rückgängig): das Vorkommen ist wieder offen.
        let again = Booking.commit([meal("Pizza", at: .now)], day: day, slotID: "dinner", date: .now,
                                   planItemID: item.id, planDay: day, context: ctx, slots: slots, defaults: defaults)
        ctx.delete(again[0])
        try ctx.save()
        XCTAssertNotEqual(item.state(on: day, mealIDs: []), .done)
    }

    func testPlannedNeverCountsAsEaten() throws {
        let ctx = try context()
        let lunch = MealSlots.slot(id: "lunch", in: slots) ?? slots[0]
        let values = MealValues(meal("Pasta", at: .now, kcal: 800))
        ctx.insert(DiaryPlanning.makeItem(name: "Pasta", values: values, day: at(0, 0), slot: lunch, weekly: false))
        ctx.insert(DiaryPlanning.makeItem(name: "Restaurant", values: nil, day: at(1, 0), slot: lunch, weekly: false))
        try ctx.save()
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        let items = try ctx.fetch(FetchDescriptor<PlannedMeal>())
        let restaurant = items.first { $0.name == "Restaurant" }
        XCTAssertEqual(restaurant?.hasValues, false)
        XCTAssertEqual(restaurant?.kcal, 0)
    }

    // MARK: Erfassungsstand und Konflikte (V2)

    func testDayStatusInWordsAndNothingEatenOnlyRetrospective() throws {
        let ctx = try context()
        let now = at(0, 12)
        XCTAssertEqual(DayStatusRules.status(dayMeals: [], mark: nil), .notRecorded)
        XCTAssertEqual(DayStatusRules.status(dayMeals: [meal("Brot", at: at(-1, 8))], mark: nil), .partial)
        XCTAssertEqual(DayStatusRules.status(dayMeals: [meal("Brot", at: at(-1, 8))], mark: true), .complete)
        XCTAssertEqual(DayStatusRules.status(dayMeals: [meal("Brot", at: at(-1, 8))], mark: false), .incomplete)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: now, dayMeals: [], protected: false, now: now), .notPast)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: at(-1, 0, from: now), dayMeals: [meal("Brot", at: at(-1, 8, from: now))],
                                                   protected: false, now: now), .hasEntries)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: at(-1, 0, from: now), dayMeals: [], protected: true, now: now), .protected)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: at(-1, 0, from: now), dayMeals: [], protected: false, now: now), .allowed)
        // Setzen: „Nichts gegessen“ ist eine 0-kcal-Markierung, sichtbar nur als Stand.
        let yesterday = at(-1, 0)
        DayStatusRules.apply(.nothingEaten, day: yesterday, dayMeals: [], context: ctx, defaults: defaults)
        let stored = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertTrue(DayStatusRules.isNothingMarker(stored[0]))
        XCTAssertTrue(DayStatusRules.visible(stored).isEmpty)
        XCTAssertEqual(DayStatusRules.status(dayMeals: stored, mark: DayCompleteness.mark(for: yesterday, defaults: defaults)), .nothingEaten)
        XCTAssertTrue(DayStatus.nothingEaten.isKnown)
        XCTAssertFalse(DayStatusRules.hasGap(status: .nothingEaten, day: yesterday))
        XCTAssertTrue(DayStatusRules.hasGap(status: .partial, day: yesterday))
        XCTAssertFalse(DayStatusRules.hasGap(status: .partial, day: .now), "Heute ist keine Lücke")
        // Jeder Stand hat ein eigenes Zeichen (nicht nur Farbe).
        XCTAssertEqual(Set(DayStatus.allCases.map(\.symbol)).count, DayStatus.allCases.count)
    }

    func testBookingOnNothingEatenDayRemovesMarkerWithUndo() throws {
        let ctx = try context()
        let yesterday = at(-1, 0)
        DayStatusRules.apply(.nothingEaten, day: yesterday, dayMeals: [], context: ctx, defaults: defaults)
        let before = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(DayConflict.check(dayMeals: before), .nothingEaten)
        Booking.commit([meal("Apfel", at: at(-1, 15), kcal: 80)], day: yesterday, slotID: "afternoon", date: at(-1, 15),
                       context: ctx, slots: slots, defaults: defaults)
        let after = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(after.count, 1)
        XCTAssertFalse(after.contains(where: DayStatusRules.isNothingMarker))
        XCTAssertEqual(DayStatusRules.status(dayMeals: after, mark: DayCompleteness.mark(for: yesterday, defaults: defaults)), .partial)
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        let restored = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(restored.count, 1)
        XCTAssertTrue(DayStatusRules.isNothingMarker(restored[0]))
        XCTAssertEqual(DayCompleteness.mark(for: yesterday, defaults: defaults), true)
    }

    func testDaySummaryReplacesNeverAddsAndCanBeUndone() throws {
        let ctx = try context()
        let day = at(-2, 0)
        ctx.insert(meal("Brot", at: at(-2, 8)))
        ctx.insert(meal("Nudeln", at: at(-2, 13), kcal: 700))
        try ctx.save()
        let dayMeals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(DaySummaryRules.replaceable(dayMeals).count, 2)
        let outcome = DaySummaryRules.save(DaySummaryEntry(day: day, kcal: 2400), dayMeals: dayMeals, context: ctx, defaults: defaults)
        let after = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(after.count, 1)
        XCTAssertEqual(after.first?.kcal, 2400, "Nie addiert")
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<ReplacedMeal>()), 2)
        XCTAssertEqual(DayCompleteness.mark(for: day, defaults: defaults), true)
        XCTAssertEqual(DayConflict.check(dayMeals: after), .daySummary)
        // Rückgängig: Einträge zurück, Ablage leer, Stand wie vorher.
        var marks: [String: Bool?] = [:]
        marks.updateValue(outcome.previousMark, forKey: DayCompleteness.dayKey(day))
        MealUndo.shared.registerBooking([outcome.summary], slotName: "", removed: outcome.removed, marks: marks,
                                        replacedIDs: outcome.replacedIDs)
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        XCTAssertEqual(Set(try ctx.fetch(FetchDescriptor<Meal>()).map(\.name)), ["Brot", "Nudeln"])
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<ReplacedMeal>()), 0)
        XCTAssertNil(DayCompleteness.mark(for: day, defaults: defaults))
    }

    func testRestoreEntriesBringsBackReplacedMeals() throws {
        let ctx = try context()
        let day = at(-3, 0)
        ctx.insert(meal("Müsli", at: at(-3, 8)))
        try ctx.save()
        DaySummaryRules.save(DaySummaryEntry(day: day, kcal: 2000), dayMeals: try ctx.fetch(FetchDescriptor<Meal>()),
                             context: ctx, defaults: defaults)
        let stored = try ctx.fetch(FetchDescriptor<ReplacedMeal>())
        DaySummaryRules.restoreEntries(on: day, dayMeals: try ctx.fetch(FetchDescriptor<Meal>()), stored: stored,
                                       context: ctx, defaults: defaults)
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.map(\.name), ["Müsli"])
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<ReplacedMeal>()), 0)
    }

    func testReplacingASummaryByBookingKeepsUndo() throws {
        let ctx = try context()
        let day = at(-1, 0)
        ctx.insert(DaySummaryEntry(day: day, kcal: 2200).makeMeal())
        try ctx.save()
        Booking.commit([meal("Toast", at: at(-1, 9))], day: day, slotID: "breakfast", date: at(-1, 9),
                       resolution: .replaceSummary, context: ctx, slots: slots, defaults: defaults)
        let after = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(after.map(\.name), ["Toast"])
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        let restored = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(restored.count, 1)
        XCTAssertTrue(restored[0].isDaySummary)
    }

    // MARK: Planpositionen (V2, PL-PLAN)

    func testWeeklyOnlyThisTimeAndEndSeries() throws {
        let ctx = try context()
        let dinner = MealSlots.slot(id: "dinner", in: slots) ?? slots[0]
        let start = at(1, 0)
        let item = DiaryPlanning.makeItem(name: "Restaurant", values: nil, day: start, slot: dinner, weekly: true)
        ctx.insert(item)
        try ctx.save()
        XCTAssertTrue(item.occurs(on: at(8, 0)))
        XCTAssertFalse(item.occurs(on: at(9, 0)))
        XCTAssertFalse(item.occurs(on: at(-6, 0)), "Nicht vor dem ersten Tag")
        DiaryPlanning.cancel(item, day: at(8, 0), wholeSeries: false, context: ctx)
        XCTAssertFalse(item.occurs(on: at(8, 0)), "Nur dieses Mal")
        XCTAssertTrue(item.occurs(on: at(15, 0)))
        DiaryPlanning.cancel(item, day: at(15, 0), wholeSeries: true, context: ctx)
        XCTAssertFalse(item.occurs(on: at(22, 0)), "Ganze Reihe beendet")
        XCTAssertTrue(item.occurs(on: start), "Frühere Vorkommen bleiben")
        XCTAssertEqual(DiaryPlanning.upcoming(items: [item], mealIDs: []).count, 1)
        // Einmalige Position: Löschen entfernt sie.
        let once = DiaryPlanning.makeItem(name: "Kuchen", values: nil, day: at(2, 0), slot: dinner, weekly: false)
        ctx.insert(once)
        try ctx.save()
        DiaryPlanning.cancel(once, day: at(2, 0), wholeSeries: false, context: ctx)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
    }

    func testSkipWithUndoAndMissedState() throws {
        let ctx = try context()
        let lunch = MealSlots.slot(id: "lunch", in: slots) ?? slots[0]
        let item = DiaryPlanning.makeItem(name: "Kantine", values: nil, day: at(-1, 0), slot: lunch, weekly: false)
        ctx.insert(item)
        try ctx.save()
        XCTAssertEqual(item.state(on: at(-1, 0), mealIDs: []), .missed, "Grau: geplant, nicht eingetragen")
        let reopen = DiaryPlanning.skip(item, day: at(-1, 0), context: ctx)
        XCTAssertEqual(item.state(on: at(-1, 0), mealIDs: []), .skipped)
        MealUndo.shared.registerSkipped(item.name, reopen: reopen)
        MealUndo.shared.undo(in: ctx, defaults: defaults)
        XCTAssertEqual(item.state(on: at(-1, 0), mealIDs: []), .missed)
    }

    func testPlanPreviewNeverCompensatesAndRespectsProtection() {
        XCTAssertEqual(PlanPreview.text(hasValues: false, planned: (0, 0), target: 2800, counted: 0, otherPlanned: 0, showsNumbers: true),
                       T("book4.preview.noValues"))
        XCTAssertEqual(PlanPreview.text(hasValues: true, planned: (700, 900), target: 2800, counted: 0, otherPlanned: 0, showsNumbers: false),
                       T("book4.preview.calm"))
        XCTAssertEqual(PlanPreview.text(hasValues: true, planned: (800, 800), target: 2800, counted: 1000, otherPlanned: 0, showsNumbers: true),
                       T("book4.preview.restOne", 1000.0.whole))
        XCTAssertEqual(PlanPreview.text(hasValues: true, planned: (700, 900), target: 2800, counted: 1000, otherPlanned: 0, showsNumbers: true),
                       T("one.preview.rest", 1000.0.whole), "eine Zahl mit „ca.“ statt einer Spanne")
        XCTAssertEqual(PlanPreview.text(hasValues: true, planned: (2000, 2500), target: 2800, counted: 1000, otherPlanned: 0, showsNumbers: true),
                       T("book4.preview.full"))
    }

    // MARK: Menge und Anteil (G-25)

    func testServedShareScalesRelativeToServed() {
        let entry = meal("Pasta", at: .now, kcal: 800)
        entry.servedShare = 1
        ServedShare.apply(0.5, to: entry)
        XCTAssertEqual(entry.kcal, 400, accuracy: 0.01)
        XCTAssertEqual(entry.servedShare, 0.5)
        ServedShare.apply(1, to: entry)
        XCTAssertEqual(entry.kcal, 800, accuracy: 0.01, "Zurück auf „Alles“ bezogen auf serviert")
        XCTAssertEqual(ServedShare.nearest(0), 1)
        XCTAssertEqual(ServedShare.nearest(0.7), 0.75)
        let filled = meal("Riegel", at: .now)
        BookingAmount.fill(filled)
        XCTAssertEqual(filled.servedShare, 1)
        XCTAssertGreaterThan(filled.amount, 0)
        XCTAssertFalse(filled.unit.isEmpty)
    }

    // MARK: Sonderzustände (V1)

    func testCameraAndLimitStatesAreSeparateAndNeutral() {
        XCTAssertEqual(CameraGate.photoStart(access: .allowed, canEstimate: true), .open)
        XCTAssertEqual(CameraGate.photoStart(access: .notDetermined, canEstimate: true), .open)
        XCTAssertEqual(CameraGate.photoStart(access: .denied, canEstimate: true), .cameraOff)
        XCTAssertEqual(CameraGate.photoStart(access: .allowed, canEstimate: false), .limitReached)
        XCTAssertTrue(CameraGate.showsPurchaseHint(plan: nil))
    }

    func testDishFromDayLeavesEstimatesOut() {
        let fixed = meal("Brot", at: at(0, 8))
        let estimate = Meal(date: at(0, 13), name: "Foto", kcal: 700, protein: 40, confidence: "medium", origin: .photo,
                            kcalLow: 500, kcalHigh: 900)
        let items = DishFromMeals.items([estimate, fixed])
        XCTAssertEqual(items.map(\.name), ["Brot"])
    }
}
