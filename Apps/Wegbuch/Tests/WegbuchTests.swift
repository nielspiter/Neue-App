import XCTest
import PhotoCore
@testable import Wegbuch

/// Regeln des Fahrtenbuchs ohne KI (Freigabetest „Buch-Teil“, SOLL vom 4.12.: Kette, Frist, Lücken, Export).
final class WegbuchTests: XCTestCase {
    private let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 9) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    private func trip(_ start: Date, minutes: Double = 30, odo: (Double, Double)? = nil, purpose: Purpose? = nil,
                      to: String = "", vehicle: String = "v1") -> Trip {
        Trip(vehicleID: vehicle, startTime: start.timeIntervalSince1970, endTime: start.addingTimeInterval(minutes * 60).timeIntervalSince1970,
             from: "A", to: to, odoStart: odo?.0, odoEnd: odo?.1, purpose: purpose)
    }

    // MARK: Frist (A3)

    func testDeadlineIsSevenDaysAfterTrip() {
        let t = trip(date(2026, 12, 7))
        XCTAssertEqual(Rules.daysLeft(t, now: date(2026, 12, 7, 18), calendar: cal), 7)
        XCTAssertEqual(Rules.daysLeft(t, now: date(2026, 12, 12), calendar: cal), 2)
        XCTAssertEqual(Rules.daysLeft(t, now: date(2026, 12, 14), calendar: cal), 0)
        XCTAssertEqual(Rules.daysLeft(t, now: date(2026, 12, 15), calendar: cal), -1)
    }

    func testLateClassificationIsMarked() {
        var t = trip(date(2026, 12, 1), purpose: .business)
        t.classifiedTime = date(2026, 12, 5).timeIntervalSince1970
        XCTAssertFalse(Rules.classifiedLate(t, calendar: cal))
        t.classifiedTime = date(2026, 12, 9).timeIntervalSince1970
        XCTAssertTrue(Rules.classifiedLate(t, calendar: cal))
    }

    func testInboxSortsOldestFirstAndSkipsClassified() {
        let a = trip(date(2026, 12, 3))
        let b = trip(date(2026, 12, 1))
        let c = trip(date(2026, 12, 2), purpose: .privat)
        XCTAssertEqual(Rules.inbox([a, b, c]).map(\.id), [b.id, a.id])
    }

    // MARK: Pflichtangaben (A1, A2)

    func testBusinessNeedsReasonPartnerRouteAndOdometer() {
        var t = trip(date(2026, 12, 1), purpose: .business)
        t.from = ""
        XCTAssertEqual(Set(Rules.missing(t)), [.from, .to, .odoStart, .odoEnd, .reason, .partner])
        t.from = "Büro"; t.to = "Meier GmbH"; t.odoStart = 100; t.odoEnd = 123; t.reason = "Angebot"; t.partner = "Meier GmbH"
        XCTAssertTrue(Rules.missing(t).isEmpty)
    }

    func testPrivateNeedsOnlyOdometer() {
        var t = trip(date(2026, 12, 1), purpose: .privat)
        XCTAssertEqual(Set(Rules.missing(t)), [.odoStart, .odoEnd])
        t.odoStart = 10; t.odoEnd = 20
        XCTAssertTrue(Rules.missing(t).isEmpty)
        XCTAssertEqual(Rules.missing(trip(date(2026, 12, 1))), [.purpose])
    }

    // MARK: Lücken (A6)

    func testGapIsShownNotSmoothed() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .business)
        let b = trip(date(2026, 12, 2), odo: (152, 160), purpose: .privat)
        let c = trip(date(2026, 12, 3), odo: (160, 170), purpose: .privat)
        let gaps = Rules.gaps([c, a, b], vehicleID: "v1")
        XCTAssertEqual(gaps.count, 1)
        XCTAssertEqual(gaps[0].fromKm, 120)
        XCTAssertEqual(gaps[0].toKm, 152)
        XCTAssertEqual(gaps[0].afterTripID, a.id)
        XCTAssertTrue(Rules.gaps([a, b], vehicleID: "other").isEmpty)
    }

    func testOdometerReadingLowerThanKnownIsInconsistent() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .business)
        XCTAssertTrue(Rules.readingInconsistent(110, trips: [a], readings: [], vehicleID: "v1"))
        XCTAssertFalse(Rules.readingInconsistent(125, trips: [a], readings: [], vehicleID: "v1"))
        XCTAssertEqual(Rules.suggestedOdoStart(trips: [a], readings: [OdometerReading(vehicleID: "v1", time: 0, value: 130)], vehicleID: "v1"), 130)
    }

    // MARK: Vorschlag

    func testSuggestionPrefersPlaceThenHistoryThenWorkHours() {
        let places = [Place(name: "Meier GmbH", address: "Bielefeld", purpose: .business, partner: "Meier GmbH")]
        var hours = WorkHours()
        let monday = date(2026, 12, 7, 10)
        let t = trip(monday, to: "Meier GmbH")
        XCTAssertEqual(Rules.suggestion(for: t, history: [], places: places, workHours: hours, calendar: cal).partner, "Meier GmbH")
        var old = trip(date(2026, 12, 1), purpose: .commute, to: "Werk")
        old.reason = "x"
        let t2 = trip(date(2026, 12, 6, 20), to: "Werk")
        XCTAssertEqual(Rules.suggestion(for: t2, history: [old], places: [], workHours: hours, calendar: cal).purpose, .commute)
        XCTAssertEqual(Rules.suggestion(for: trip(monday), history: [], places: [], workHours: hours, calendar: cal).purpose, .business)
        hours.enabled = false
        XCTAssertEqual(Rules.suggestion(for: trip(monday), history: [], places: [], workHours: hours, calendar: cal).purpose, .privat)
    }

    // MARK: Summen und Gratis-Grenze

    func testTotalsIgnoreDeletedAndOpen() {
        var deleted = trip(date(2026, 12, 2), odo: (0, 50), purpose: .business)
        deleted.deleted = true
        let list = [trip(date(2026, 12, 1), odo: (0, 10), purpose: .business), trip(date(2026, 12, 3), odo: (10, 15), purpose: .privat),
                    trip(date(2026, 12, 4), odo: (15, 20)), deleted]
        let month = cal.dateInterval(of: .month, for: date(2026, 12, 1))!
        let totals = Rules.totals(list, in: month)
        XCTAssertEqual(totals[.business], 10)
        XCTAssertEqual(totals[.privat], 5)
        XCTAssertNil(totals[.commute])
        XCTAssertEqual(Rules.tripsAdded(list, inMonthOf: date(2026, 12, 20), calendar: cal), 3)
    }

    // MARK: Buch mit Kette (A4)

    @MainActor
    func testChangesAreCorrectionLinesAndChainStaysValid() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let store = LogbookStore(bookName: "test", directory: dir, defaults: defaults)
        let t = trip(date(2026, 12, 1), odo: (100, 120), vehicle: store.activeVehicleID)
        XCTAssertTrue(store.add(t, now: date(2026, 12, 1, 10)))
        XCTAssertEqual(store.openTrips.count, 1)
        XCTAssertTrue(store.classify(store.openTrips[0], as: .privat, now: date(2026, 12, 2)))
        XCTAssertEqual(store.openTrips.count, 0)
        XCTAssertEqual(store.trips.first?.purpose, .privat)
        XCTAssertEqual(store.chain.entries.count, 2)
        XCTAssertEqual(store.history(of: t.id).count, 1)
        XCTAssertNil(store.chainProblem)

        // Gespeicherte Datei von Hand verändern: die Kette muss beim nächsten Öffnen als gebrochen erkannt werden.
        let file = dir.appendingPathComponent("test.json")
        let raw = try Data(contentsOf: file)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: raw) as? [String: Any])
        var entries = try XCTUnwrap(json["entries"] as? [[String: Any]])
        let forged = try JSONEncoder().encode(BookItem.trip(trip(date(2026, 12, 1), odo: (100, 99), vehicle: "x")))
        entries[0]["payload"] = forged.base64EncodedString()
        json["entries"] = entries
        try JSONSerialization.data(withJSONObject: json).write(to: file)
        let reopened = LogbookStore(bookName: "test", directory: dir, defaults: defaults)
        XCTAssertNotNil(reopened.chainProblem)
    }

    @MainActor
    func testDeleteKeepsTripVisibleAsDeleted() {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "del", directory: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let t = trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat, vehicle: store.activeVehicleID)
        store.add(t)
        XCTAssertTrue(store.delete(store.trips[0], reason: "doppelt"))
        XCTAssertEqual(store.trips.count, 1)
        XCTAssertTrue(store.trips[0].deleted)
        XCTAssertEqual(store.chain.entries.last?.reason, "doppelt")
    }

    // MARK: Export (A5)

    func testCsvEscapesSeparators() {
        var t = trip(date(2026, 12, 1), odo: (100, 123.4), purpose: .business, to: "Meier; Co")
        t.reason = "Angebot \"A\""
        let csv = ReportBuilder.csv(trips: [t])
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].contains("\"Meier; Co\""))
        XCTAssertTrue(lines[1].contains("\"Angebot \"\"A\"\"\""))
        XCTAssertTrue(lines[1].contains(";business;"))
    }

    @MainActor
    func testPdfContainsData() {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "pdf", directory: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        store.add(trip(Date(), odo: (1, 20), purpose: .business, vehicle: store.activeVehicleID))
        let data = ReportBuilder.pdf(store: store, vehicle: store.activeVehicle!, period: ReportBuilder.month(containing: Date()))
        XCTAssertGreaterThan(data.count, 1000)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "%PDF")
    }

    // MARK: Texte

    func testNoForbiddenPromisesInTexts() {
        // Sperrpunkt X1: nie „anerkannt“, „GoBD-konform“, „zertifiziert“ versprechen.
        for lang in ["de", "en"] {
            guard let path = Bundle(for: Self.self).path(forResource: lang, ofType: "lproj")
                    ?? Bundle.main.path(forResource: lang, ofType: "lproj"),
                  let text = try? String(contentsOfFile: path + "/Localizable.strings", encoding: .utf8) else { continue }
            let lower = text.lowercased()
            for word in ["gobd-konform", "finanzamtsicher", "zertifiziert", "certified", "irs-approved"] {
                XCTAssertFalse(lower.contains(word), "\(lang): \(word)")
            }
        }
    }
}
