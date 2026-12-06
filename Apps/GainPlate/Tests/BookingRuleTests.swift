import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// G-24 Buchungsregel: genau eine Buchung je Absicht (Doppeltipp, Wiederholung, spätes Ergebnis, Ersatzweg), und
/// Berichtigen und Löschen wirken überall (Tag, Woche, Export, Widget).
final class BookingRuleTests: XCTestCase {
    private var container: ModelContainer?

    // MARK: Genau einmal

    func testDoubleTapBooksOnce() {
        let guardian = BookingGuard()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let key = BookingGuard.tapKey(name: "Skyr", kcal: 150, protein: 17, date: now)
        XCTAssertTrue(guardian.claimTap(key, now: now))
        XCTAssertFalse(guardian.claimTap(key, now: now.addingTimeInterval(0.2)), "Doppeltipp")
        XCTAssertFalse(guardian.claimTap(key, now: now.addingTimeInterval(0.9)), "Doppeltipp")
        // Etwas anderes direkt danach ist eine eigene Buchung.
        let other = BookingGuard.tapKey(name: "Banane", kcal: 105, protein: 1, date: now)
        XCTAssertTrue(guardian.claimTap(other, now: now.addingTimeInterval(0.3)))
        // Dasselbe bewusst später noch einmal: erlaubt.
        XCTAssertTrue(guardian.claimTap(key, now: now.addingTimeInterval(5)))
        // Fingerabdruck: Großschreibung egal, Werte gerundet.
        XCTAssertEqual(key, BookingGuard.tapKey(name: "SKYR", kcal: 150.2, protein: 16.8, date: now))
    }

    /// Foto, „Erneut versuchen“, spätes Ergebnis und „Ohne Foto eintragen“ sind ein Entwurf: eine Buchung.
    func testOneDraftOneBooking() {
        let guardian = BookingGuard()
        var draft = ScanDraft()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        draft.analysisStarted(at: start)
        let key = draft.bookingKey
        draft.analysisStarted(at: start.addingTimeInterval(20))
        XCTAssertEqual(draft.bookingKey, key, "Wiederholung bleibt derselbe Entwurf")

        // Ergebnis bucht (auch bei Doppeltipp nur einmal).
        XCTAssertTrue(guardian.claimDraft(key))
        XCTAssertFalse(guardian.claimDraft(key))
        XCTAssertTrue(guardian.isBooked(key))

        // Ohne Ergebnis geschlossen: der Ersatzweg erbt den Schlüssel; wer zuerst bucht, gewinnt.
        var failed = ScanDraft()
        failed.analysisStarted(at: start)
        let failedKey = failed.bookingKey
        let rescue = failed.closedRescue()
        XCTAssertEqual(rescue?.key, failedKey)
        XCTAssertEqual(rescue?.date, start, "Ursprüngliche Essenszeit bleibt")
        XCTAssertTrue(guardian.claimDraft(failedKey), "Eintrag von Hand")
        XCTAssertFalse(guardian.claimDraft(failedKey), "spätes Foto-Ergebnis bucht kein zweites Mal")
        XCTAssertNotEqual(failed.bookingKey, failedKey, "Danach beginnt ein neuer Entwurf")
    }

    // MARK: Berichtigen wirkt überall

    @MainActor
    func testCorrectionsAndDeletionsReachDayWeekExportAndWidget() throws {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let context = made.mainContext
        let calendar = Calendar.current
        let now = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: Date())!
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: now)!
        let yesterday = calendar.date(byAdding: .day, value: -1, to: noon)!
        let lunch = Meal(date: noon, name: "Nudeln", kcal: 500, protein: 20, origin: .own)
        let snack = Meal(date: noon.addingTimeInterval(3_600), name: "Riegel", kcal: 200, protein: 10, origin: .own)
        let old = Meal(date: yesterday, name: "Suppe", kcal: 300, protein: 12, origin: .own)
        [lunch, snack, old].forEach { context.insert($0) }
        try context.save()

        func all() throws -> [Meal] { try context.fetch(FetchDescriptor<Meal>()) }
        func check(today kcal: Double, count: Int, names: [String], absent: [String], file: StaticString = #filePath, line: UInt = #line) throws {
            let meals = try all()
            XCTAssertEqual(meals.on(now).totals.kcal, kcal, "Tag", file: file, line: line)
            let week = GainWidgetDay.week(meals: meals, plan: nil, now: now)
            XCTAssertEqual(week.last?.kcal, kcal, "Woche (Widget)", file: file, line: line)
            XCTAssertEqual(week.dropLast().last?.kcal, 300, "Gestern unberührt", file: file, line: line)
            let widget = GainWidgetValues(todayMeals: meals.on(now), kcalTarget: 2500, proteinTarget: 120)
            XCTAssertEqual(widget.eaten, kcal, "Widget", file: file, line: line)
            let detailed = DiaryExport.make(meals: meals, weights: [])
            XCTAssertEqual(detailed.csv.split(separator: "\n").count, 1 + count, "Exportzeilen", file: file, line: line)
            for name in names { XCTAssertTrue(detailed.csv.contains(name), name, file: file, line: line) }
            for name in absent { XCTAssertFalse(detailed.csv.contains(name), name, file: file, line: line) }
            let daily = DiaryExport.daily(meals: meals, weights: [], calendar: calendar)
            XCTAssertTrue(daily.csv.contains(";\(Int(kcal));"), "Tagessumme im Export", file: file, line: line)
        }

        try check(today: 700, count: 3, names: ["Nudeln", "Riegel", "Suppe"], absent: [])

        // Berichtigen: Menge geändert, derselbe Eintrag bleibt.
        lunch.kcal = 650
        lunch.confirmed = true
        try context.save()
        try check(today: 850, count: 3, names: ["Nudeln"], absent: [])

        // Löschen.
        context.delete(snack)
        try context.save()
        try check(today: 650, count: 2, names: ["Nudeln", "Suppe"], absent: ["Riegel"])
    }
}
