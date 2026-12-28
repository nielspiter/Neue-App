import XCTest
import PhotoCore
@testable import GainPlate

/// Nachprüfung 28.12.2026, N2: Ein Foto wird für den Zeitpunkt der Aufnahme eingetragen, nicht für den des Öffnens.
@MainActor
final class Nachpruefung28AufnahmezeitTests: XCTestCase {
    private let slots: [MealSlotDef] = MealSlots.standard

    private func calendar(_ zone: String = "Europe/Berlin") throws -> Calendar {
        var out = Calendar(identifier: .gregorian)
        out.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return out
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int, zone: String = "Europe/Berlin") throws -> Date {
        try XCTUnwrap(try calendar(zone).date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)))
    }

    private func source(_ name: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("Sources").appendingPathComponent(name), encoding: .utf8)
    }

    func testDinnerPhotoOpenedNextMorningStaysDinnerOfYesterday() throws {
        let cal = try calendar()
        let taken = try date(27, 19, 30), now = try date(28, 8, 0)
        let draft = Z2EntryDay.photoDraft(day: nil, slotID: nil, captured: taken, now: now, slots: slots, calendar: cal)
        XCTAssertEqual(draft.day, cal.startOfDay(for: taken))
        XCTAssertEqual(draft.slotID, MealSlots.slot(for: taken, in: slots, calendar: cal).id)
        XCTAssertNotEqual(draft.slotID, MealSlots.slot(for: now, in: slots, calendar: cal).id)
        XCTAssertEqual(draft.date, taken)
        XCTAssertTrue(draft.showsTime)
        // Änderbar: ein anderer Tag bleibt wählbar.
        XCTAssertTrue(draft.setDay(now, now: now, slots: slots, calendar: cal))
        XCTAssertEqual(draft.day, cal.startOfDay(for: now))
    }

    func testLunchPhotoOpenedInTheEveningStaysLunch() throws {
        let cal = try calendar()
        let taken = try date(28, 12, 30), now = try date(28, 18, 45)
        let draft = Z2EntryDay.photoDraft(day: nil, slotID: nil, captured: taken, now: now, slots: slots, calendar: cal)
        XCTAssertEqual(draft.slotID, MealSlots.slot(for: taken, in: slots, calendar: cal).id)
        XCTAssertEqual(draft.date, taken)
    }

    func testTenMinutesOverMidnightKeepTheOldDay() throws {
        let cal = try calendar()
        let taken = try date(27, 23, 55), now = try date(28, 0, 5)
        let draft = Z2EntryDay.photoDraft(day: nil, slotID: nil, captured: taken, now: now, slots: slots, calendar: cal)
        XCTAssertEqual(draft.day, cal.startOfDay(for: taken))
        XCTAssertEqual(draft.date, taken)
        XCTAssertNotNil(Z2EntryDay.photoNote(day: nil, slotID: nil, captured: taken, now: now, slots: slots, calendar: cal))
    }

    func testFreshPhotoWorksAsBefore() throws {
        let cal = try calendar()
        let now = try date(28, 12, 30)
        let fresh = now.addingTimeInterval(-20)
        XCTAssertNil(Z2EntryDay.photoNote(day: nil, slotID: nil, captured: fresh, now: now, slots: slots, calendar: cal))
        let direct = Z2EntryDay.photoDraft(day: nil, slotID: nil, captured: nil, now: now, slots: slots, calendar: cal)
        XCTAssertEqual(direct.date, now)
        XCTAssertFalse(direct.showsTime)
    }

    func testTravelKeepsTheClockOnTheWall() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let tokyo = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let taken = try date(27, 19, 30, zone: "Asia/Tokyo")
        XCTAssertEqual(WallClock.move(taken, from: "Asia/Tokyo", to: berlin), try date(27, 19, 30))
        XCTAssertEqual(WallClock.move(taken, from: "Asia/Tokyo", to: tokyo), taken)
        XCTAssertEqual(WallClock.move(taken, from: nil, to: berlin), taken, "alte Sicherung ohne Zone")
        XCTAssertEqual(WallClock.move(taken, from: "Unfug", to: berlin), taken)
        // Uhrzeit der Aufnahme liegt nach der Reise noch vor uns: nie in der Zukunft eintragen, Mahlzeit bleibt.
        let cal = try calendar()
        let now = try date(27, 14, 0)
        let draft = Z2EntryDay.photoDraft(day: nil, slotID: nil, captured: try date(27, 19, 30), now: now, slots: slots, calendar: cal)
        XCTAssertLessThanOrEqual(draft.date, now)
        XCTAssertEqual(draft.slotID, MealSlots.slot(forHour: 19, in: slots).id)
    }

    func testCaptureTimeAndZoneSurviveARestart() throws {
        let store = PendingStore(folder: FileManager.default.temporaryDirectory
            .appendingPathComponent("n28-\(UUID().uuidString)", isDirectory: true))
        defer { store.removeAll() }
        let image: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        let jpeg: Data = try XCTUnwrap(image.jpegData(compressionQuality: 0.8))
        let output = MealAnalysis(isFood: true, mealName: "Teller", items: [], total: Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 15),
                                  confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                                  confidenceReason: "", mainUncertainty: "none", sizeAnchor: "", proteinConfidence: "medium",
                                  amountVisible: true)
        let id = UUID(), old = UUID()
        let started = Date().addingTimeInterval(-3_600)
        XCTAssertTrue(store.save(id: id, started: started, output: output, jpegs: [jpeg], zone: "Asia/Tokyo"))
        XCTAssertTrue(store.save(id: old, started: started, output: output, jpegs: [jpeg]))
        let meals = PendingMeals(store: store)
        meals.restore()
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        XCTAssertEqual(meals.zones[id], "Asia/Tokyo")
        let moved: Date = try XCTUnwrap(meals.captured(id, zone: berlin))
        XCTAssertEqual(moved.timeIntervalSince(started), 8 * 3_600, accuracy: 3_601, "Uhrzeit an der Wand von Tokio")
        XCTAssertNotEqual(moved, started)
        XCTAssertEqual(try XCTUnwrap(meals.captured(old, zone: berlin)).timeIntervalSince(started), 0, accuracy: 0.001)
    }

    func testCardAndResultUseTheCaptureTime() throws {
        let root = try source("Views/RootView.swift")
        XCTAssertEqual(root.components(separatedBy: "PhotoTarget.captured = pendingMeals.captured(pending.id)").count - 1, 2)
        XCTAssertTrue(try source("Views/MealResultView.swift").contains("captured: PhotoTarget.captured)"))
        XCTAssertTrue(try source("Views/NewTodayView.swift").contains("captured: store.captured(pending.id)"))
        PhotoTarget.set(day: nil, slotID: nil, captured: .now)
        _ = PhotoTarget.take()
        XCTAssertNil(PhotoTarget.captured, "gilt nur einmal, nicht für das nächste Foto")
    }
}
