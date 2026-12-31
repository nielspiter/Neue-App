import XCTest
import PhotoCore
@testable import Wegbuch

/// Fremder Kalender (z. B. Region Saudi-Arabien), doppeltes Speichern und begonnene Eingaben.
@MainActor
final class SicherheitTests: XCTestCase {
    private var islamic: Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = TimeZone.current
        return calendar
    }

    private var gregorian: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        return calendar
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        gregorian.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func testDatesStayGregorian() {
        let shown = day(2026, 12, 28).formatted(.dateTime.day().month(.twoDigits).year().weg(device: islamic))
        XCTAssertTrue(shown.contains("2026"), shown)
    }

    func testReportMonthsAreGregorian() {
        let calendar = TextLanguage.calendar(device: islamic)
        let back = ReportView.monthBack(1, from: day(2026, 3, 31), calendar: calendar)
        XCTAssertEqual(gregorian.component(.month, from: back), 2)
        let start = TripsView.startOfMonth(day(2026, 12, 28), calendar: calendar)
        XCTAssertEqual(gregorian.component(.day, from: start), 1)
        XCTAssertEqual(gregorian.component(.month, from: start), 12)
    }

    func testSameTripIsNotBookedTwice() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let suite = "wegbuch.double.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: directory)
        }
        let store = LogbookStore(bookName: "double", directory: directory, defaults: defaults)
        let start = day(2026, 12, 1).timeIntervalSince1970
        let trip = Trip(vehicleID: store.activeVehicleID, startTime: start, endTime: start + 600, from: "A", to: "B",
                        odoStart: 100, odoEnd: 120, purpose: .privat)
        XCTAssertTrue(store.add(trip))
        XCTAssertTrue(store.add(trip))
        XCTAssertEqual(store.trips.count, 1)
        XCTAssertEqual(store.chain.entries.count, 1)
    }

    func testChangedDraftIsNoticed() {
        let trip = Trip(vehicleID: "v1", startTime: 0, endTime: 600)
        let opened = TripEntry(trip: trip, start: trip.localStart, end: trip.localEnd, timeSet: true, reason: "")
        var typed = opened
        typed.trip.to = "Kunde"
        XCTAssertNotEqual(opened, typed)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
