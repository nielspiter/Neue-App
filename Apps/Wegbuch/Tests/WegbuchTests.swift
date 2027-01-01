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

    func testMissingAsSuggestedPurposeMarksOnlyTheGap() {
        // Einordnen: Häkchen je Pflichtangabe, gelb nur die Fehlstelle (hier der Partner).
        var t = trip(date(2026, 12, 1), odo: (48_134, 48_215), to: "Messe Augsburg")
        t.reason = "Messebesuch"
        XCTAssertEqual(Rules.missing(t, as: .business), [.partner])
        XCTAssertTrue(Rules.missing(t, as: .privat).isEmpty)
        XCTAssertNil(t.purpose)
        XCTAssertEqual(Rules.missing(t), [.purpose])
    }

    func testMissingAsPurposeNeedsOdometerForEveryPurpose() {
        let t = trip(date(2026, 12, 1), to: "Büro")
        XCTAssertEqual(Set(Rules.missing(t, as: .commute)), [.odoStart, .odoEnd])
        XCTAssertEqual(Set(Rules.missing(t, as: .business)), [.odoStart, .odoEnd, .reason, .partner])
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

    // MARK: „N vollständige bestätigen“

    func testConfirmableOnlyTakesTripsCompleteAfterSuggestion() {
        let hours = WorkHours()
        let places = [Place(name: "Meier GmbH", address: "Bielefeld", purpose: .business, partner: "Meier GmbH")]
        var earlier = trip(date(2026, 12, 1), odo: (900, 950), purpose: .business, to: "Werk")
        earlier.reason = "Montage"
        earlier.partner = "Werk AG"
        // Samstag: Vorschlag privat; mit Tachoständen vollständig, ohne unvollständig.
        let privateComplete = trip(date(2026, 12, 5, 12), odo: (1000, 1010))
        let privateNoOdo = trip(date(2026, 12, 5, 14))
        // Gespeicherter Ort gibt Zweck und Partner, aber keinen Anlass: bleibt im Eingang.
        let placeNoReason = trip(date(2026, 12, 7, 10), odo: (1010, 1030), to: "Meier GmbH")
        // Frühere Fahrt zum selben Ziel liefert Anlass und Partner: vollständig.
        let fromHistory = trip(date(2026, 12, 8, 10), odo: (1030, 1080), to: "Werk")
        let split = Rules.confirmable([privateComplete, privateNoOdo, placeNoReason, fromHistory],
                                      history: [earlier], places: places, workHours: hours, calendar: cal)
        XCTAssertEqual(split.ready.map(\.id), [privateComplete.id, fromHistory.id])
        XCTAssertEqual(split.incomplete.map(\.id), [privateNoOdo.id, placeNoReason.id])
        XCTAssertEqual(split.ready[0].purpose, .privat)
        XCTAssertEqual(split.ready[1].purpose, .business)
        XCTAssertEqual(split.ready[1].reason, "Montage")
        XCTAssertEqual(split.ready[1].partner, "Werk AG")
        XCTAssertTrue(split.ready.allSatisfy { Rules.missing($0).isEmpty })
        // Schon eingeordnete Fahrten zählen nicht mit.
        let done = trip(date(2026, 12, 5), odo: (1, 2), purpose: .privat)
        XCTAssertTrue(Rules.confirmable([done], history: [], places: [], workHours: hours, calendar: cal).ready.isEmpty)
    }

    @MainActor
    func testConfirmAllLeavesIncompleteTripsInInbox() {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "confirm", directory: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        var hours = WorkHours()
        hours.enabled = false
        store.saveWorkHours(hours)
        let complete = trip(date(2026, 12, 5, 12), odo: (100, 120), vehicle: store.activeVehicleID)
        let noOdo = trip(date(2026, 12, 5, 15), vehicle: store.activeVehicleID)
        store.add(complete, now: date(2026, 12, 5, 13))
        store.add(noOdo, now: date(2026, 12, 5, 16))
        XCTAssertEqual(store.confirmable.ready.count, 1)
        let result = store.confirmAll(now: date(2026, 12, 6))
        XCTAssertEqual(result.confirmed, 1)
        XCTAssertEqual(result.skipped, 1)
        XCTAssertEqual(store.openTrips.map(\.id), [noOdo.id])
        XCTAssertEqual(store.trips.first(where: { $0.id == complete.id })?.purpose, .privat)
        XCTAssertNil(store.chainProblem)
    }

    // MARK: Datensicherung

    @MainActor
    func testBackupHoldsWholeBookAndCountsNewTripsSince() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let store = LogbookStore(bookName: "backup", directory: dir, defaults: defaults)
        store.add(trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat, vehicle: store.activeVehicleID), now: date(2026, 12, 1, 10))
        XCTAssertNil(store.lastBackup)
        XCTAssertEqual(store.tripsAdded(since: nil), 1)

        let data = try XCTUnwrap(ReportBuilder.backup(store: store, now: date(2026, 12, 2)))
        let backup = try JSONDecoder().decode(BookBackup.self, from: data)
        XCTAssertEqual(backup.format, "kilovia-backup")
        XCTAssertEqual(backup.chain.entries.count, 1)
        XCTAssertNil(backup.chain.verify())
        XCTAssertEqual(backup.vehicles.map(\.id), store.vehicles.map(\.id))
        XCTAssertTrue(ReportBuilder.backupFileName(date(2026, 12, 2)).hasSuffix(".json"))

        store.markBackedUp(now: date(2026, 12, 2))
        XCTAssertEqual(store.tripsAdded(since: store.lastBackup), 0)
        let second = trip(date(2026, 12, 3), odo: (120, 130), vehicle: store.activeVehicleID)
        store.add(second, now: date(2026, 12, 3, 10))
        // Eine Korrektur ist keine neue Fahrt.
        store.classify(store.openTrips[0], as: .privat, now: date(2026, 12, 3, 11))
        XCTAssertEqual(store.tripsAdded(since: store.lastBackup), 1)
        let reopened = LogbookStore(bookName: "backup", directory: dir, defaults: defaults)
        XCTAssertEqual(reopened.lastBackup, date(2026, 12, 2))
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
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")
        let month = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let csv = ReportBuilder.csv(facts: ReportFacts([t], readings: [], vehicle: vehicle, in: month.interval), vehicle: vehicle,
                                    style: .style(for: "de"))
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].contains("\"Meier; Co\""))
        XCTAssertTrue(lines[1].contains("\"Angebot \"\"A\"\"\""))
        XCTAssertTrue(lines[1].contains(";" + T("purpose.business") + ";"))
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

    // MARK: Automatische Fahrterkennung (reine Regeln, ohne Standortdienst)

    private let t0: Double = 1_800_000_000

    /// Punkt `north` Meter nördlich eines festen Orts, `t` Sekunden nach dem Start.
    private func geo(_ t: Double, _ north: Double, speed: Double = -1, accuracy: Double = 10) -> GeoPoint {
        GeoPoint(latitude: 52.0 + north / 111_194.93, longitude: 8.5, time: t0 + t, accuracy: accuracy, speed: speed)
    }

    /// Alle Proben einspeisen; gibt die zuletzt beendete Fahrt zurück.
    private func run(_ detector: inout DriveDetector, _ samples: [DriveSample]) -> DetectedDrive? {
        var ended: DetectedDrive?
        for sample in samples {
            if let drive = detector.feed(sample) { ended = drive }
        }
        return ended
    }

    /// Fahrt mit 54 km/h: alle 10 s 150 m nach Norden, von `from` bis `to` Sekunden.
    private func driving(from: Double, to: Double, startNorth: Double = 0) -> [DriveSample] {
        stride(from: from, through: to, by: 10).map { t -> DriveSample in .location(geo(t, startNorth + (t - from) * 15, speed: 15)) }
    }

    /// Stillstand am Ort `north` mit Messrauschen von wenigen Metern.
    private func standing(from: Double, to: Double, at north: Double) -> [DriveSample] {
        stride(from: from, through: to, by: 10).map { t -> DriveSample in
            .location(geo(t, north + (Int(t) % 20 == 0 ? 4 : -3), speed: 0))
        }
    }

    func testDriveStartsOnlyInCarAboveFifteenKmh() {
        var d = DriveDetector()
        _ = d.feed(.motion(time: t0, automotive: false))
        _ = d.feed(.location(geo(0, 0, speed: 8)))
        XCTAssertFalse(d.isDriving, "nicht im Auto (z. B. Rad)")
        _ = d.feed(.motion(time: t0 + 5, automotive: true))
        _ = d.feed(.location(geo(10, 30, speed: 3)))
        XCTAssertFalse(d.isDriving, "11 km/h reichen nicht")
        _ = d.feed(.location(geo(20, 90, speed: 6)))
        XCTAssertTrue(d.isDriving, "22 km/h im Auto")
        XCTAssertEqual(d.current?.startTime, t0 + 10, "Start am letzten Punkt davor")
    }

    func testWithoutMotionSensorSpeedAloneStartsAndUnknownSpeedIsComputed() {
        var settings = DriveDetector.Settings()
        settings.motionAvailable = false
        var d = DriveDetector(settings: settings)
        _ = d.feed(.location(geo(0, 0)))
        XCTAssertFalse(d.isDriving)
        _ = d.feed(.location(geo(10, 100)))
        XCTAssertTrue(d.isDriving, "100 m in 10 s = 36 km/h aus zwei Punkten")
    }

    func testDriveEndsAfterThreeMinutesStandingAndSumsKilometres() {
        var d = DriveDetector()
        _ = d.feed(.motion(time: t0, automotive: true))
        let drive = run(&d, driving(from: 0, to: 200) + standing(from: 210, to: 370, at: 3000))
        XCTAssertNil(drive, "nach 170 s Stillstand läuft die Fahrt noch")
        XCTAssertTrue(d.isDriving)
        let ended = run(&d, standing(from: 380, to: 400, at: 3000))
        XCTAssertNotNil(ended)
        XCTAssertEqual(ended?.km ?? 0, 3.0, accuracy: 0.01, "Messrauschen im Stand zählt nicht")
        XCTAssertEqual(ended?.startTime, t0)
        XCTAssertEqual(ended?.endTime, t0 + 200, "Ende = letzter Punkt in Bewegung")
        XCTAssertFalse(d.isDriving)
    }

    func testInaccuratePointsAndJumpsAreIgnored() {
        var clean = DriveDetector()
        _ = clean.feed(.motion(time: t0, automotive: true))
        let a = run(&clean, driving(from: 0, to: 120) + standing(from: 130, to: 320, at: 1800))

        var noisy = DriveDetector()
        _ = noisy.feed(.motion(time: t0, automotive: true))
        var samples = driving(from: 0, to: 120)
        samples.insert(.location(geo(55, 9_000, speed: 15, accuracy: 200)), at: 6)   // ungenau
        samples.insert(.location(geo(65, 20_000, speed: 15, accuracy: 5)), at: 8)    // Sprung, 19 km in 5 s
        let b = run(&noisy, samples + standing(from: 130, to: 320, at: 1800))

        XCTAssertNotNil(a)
        XCTAssertEqual(a?.km ?? 0, 1.8, accuracy: 0.01)
        XCTAssertEqual(b?.km ?? -1, a?.km ?? 0, accuracy: 0.001)
    }

    func testLeavingTheCarEndsTheDrive() {
        var d = DriveDetector()
        _ = d.feed(.motion(time: t0, automotive: true))
        var samples = driving(from: 0, to: 100)
        samples.append(.motion(time: t0 + 100, automotive: false))
        // Danach 18 km/h ohne Auto (z. B. Rad): zählt nach drei Minuten Nachlauf nicht mehr als Fahrt.
        samples += stride(from: 110.0, through: 600, by: 10).map { t -> DriveSample in .location(geo(t, 1500 + (t - 100) * 5, speed: 5)) }
        let ended = run(&d, samples)
        XCTAssertNotNil(ended)
        XCTAssertLessThan(ended?.endTime ?? .infinity, t0 + 280)
        XCTAssertFalse(d.isDriving)
    }

    func testTimerEndsDriveWithoutNewPointsAndShortDrivesAreDropped() {
        var d = DriveDetector()
        _ = d.feed(.motion(time: t0, automotive: true))
        _ = run(&d, driving(from: 0, to: 60))
        XCTAssertNil(d.check(now: t0 + 60 + 179))
        XCTAssertTrue(d.isDriving)
        XCTAssertEqual(d.check(now: t0 + 60 + 180)?.km ?? 0, 0.9, accuracy: 0.01)

        var short = DriveDetector()
        _ = short.feed(.motion(time: t0, automotive: true))
        _ = run(&short, driving(from: 0, to: 20))
        XCTAssertNil(short.check(now: t0 + 400), "300 m sind keine Fahrt")
        XCTAssertFalse(short.isDriving)
    }

    func testDetectorStateSurvivesRestart() throws {
        var d = DriveDetector()
        _ = d.feed(.motion(time: t0, automotive: true))
        _ = run(&d, driving(from: 0, to: 50))
        let data = try JSONEncoder().encode(d)
        var restored = try JSONDecoder().decode(DriveDetector.self, from: data)
        XCTAssertEqual(restored, d)
        XCTAssertEqual(restored.check(now: t0 + 50 + 180)?.km ?? 0, 0.75, accuracy: 0.01)
    }

    func testDetectedDriveBecomesOpenAutomaticTripWithSuggestion() {
        let drive = DetectedDrive(start: geo(0, 0), end: geo(600, 12_345), meters: 12_345)
        let places = [Place(name: "Meier GmbH", address: "Industriestr. 5, Bielefeld", purpose: .business, partner: "Meier GmbH")]
        let match = AutoTripRules.matchPlace(address: "Industriestr. 5, 33602 Bielefeld", places: places)
        XCTAssertEqual(match?.name, "Meier GmbH")
        XCTAssertNil(AutoTripRules.matchPlace(address: "Hauptstr. 1, Herford", places: places))

        let t = AutoTripRules.trip(for: drive, vehicleID: "v1", from: "Hauptstr. 1, Herford", to: match?.name ?? "")
        XCTAssertEqual(t.origin, .automatic)
        XCTAssertTrue(t.isOpen)
        XCTAssertNil(t.odoStart)
        XCTAssertEqual(t.gpsKm, 12.3)
        XCTAssertEqual(t.distance, 12.3, accuracy: 0.0001)
        XCTAssertEqual(Rules.inbox([t]).map(\.id), [t.id])
        XCTAssertEqual(Rules.suggestion(for: t, history: [], places: places, workHours: WorkHours(enabled: false), calendar: cal).purpose, .business)
        XCTAssertEqual(AutoTripRules.coordinateText(geo(0, 0)), "52.0000, 8.5000")

        let existing = trip(Date(timeIntervalSince1970: t0 + 300), minutes: 30, vehicle: "v1")
        XCTAssertTrue(AutoTripRules.overlaps(drive, trips: [existing], vehicleID: "v1"))
        XCTAssertFalse(AutoTripRules.overlaps(drive, trips: [existing], vehicleID: "v2"))
        let later = trip(Date(timeIntervalSince1970: t0 + 700), vehicle: "v1")
        XCTAssertFalse(AutoTripRules.overlaps(drive, trips: [later], vehicleID: "v1"))
    }

    func testOdometerStillWinsOverLocationKilometres() {
        var t = trip(date(2026, 12, 1), odo: (100, 110))
        t.gpsKm = 12.3
        XCTAssertEqual(t.distance, 10)
    }

    // MARK: Texte

    func testNoForbiddenPromisesInTexts() {
        // Sperrpunkt X1: nie „anerkannt“, „GoBD-konform“, „zertifiziert“ versprechen.
        for lang in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            guard let path = Bundle(for: Self.self).path(forResource: lang, ofType: "lproj")
                    ?? Bundle.main.path(forResource: lang, ofType: "lproj"),
                  let text = try? String(contentsOfFile: path + "/Localizable.strings", encoding: .utf8) else { continue }
            let lower = text.lowercased()
            for word in ["gobd-konform", "finanzamtsicher", "finanzamtssicher", "zertifiziert", "certified", "irs-approved"] {
                XCTAssertFalse(lower.contains(word), "\(lang): \(word)")
            }
        }
    }

    // MARK: Rückfahrt und Aufteilen

    func testReturnTripSwapsRouteAndContinuesOdometer() {
        var t = trip(date(2026, 12, 7), minutes: 40, odo: (1000, 1042), purpose: .business, to: "Kunde")
        t.reason = "Termin"
        t.partner = "Firma X"
        let r = Rules.returnTrip(of: t, now: date(2026, 12, 7, 15))
        XCTAssertEqual(r.from, "Kunde")
        XCTAssertEqual(r.to, "A")
        XCTAssertEqual(r.purpose, .business)
        XCTAssertEqual(r.reason, "Termin")
        XCTAssertEqual(r.odoStart, 1042)
        XCTAssertEqual(r.odoEnd, 1084)
        XCTAssertEqual(r.endTime - r.startTime, 40 * 60, accuracy: 0.5)
        XCTAssertNotEqual(r.id, t.id)
        XCTAssertGreaterThanOrEqual(r.startTime, t.endTime)
    }

    func testSplitKeepsKilometresAndOpensSecondPart() {
        let t = trip(date(2026, 12, 7), minutes: 60, odo: (1000, 1060), purpose: .business, to: "Kunde")
        let mid = date(2026, 12, 7).addingTimeInterval(20 * 60)
        guard let parts = Rules.split(t, afterKm: 25, at: mid, stop: " Bäcker ") else { return XCTFail() }
        let (a, b) = parts
        XCTAssertEqual(a.id, t.id)
        XCTAssertEqual(a.odoEnd, 1025)
        XCTAssertEqual(b.odoStart, 1025)
        XCTAssertEqual(b.odoEnd, 1060)
        XCTAssertEqual(a.distance + b.distance, t.distance, accuracy: 0.001)
        XCTAssertEqual(a.to, "Bäcker")
        XCTAssertEqual(b.from, "Bäcker")
        XCTAssertEqual(a.purpose, .business)
        XCTAssertNil(b.purpose)
        XCTAssertTrue(b.isOpen)
        XCTAssertNotEqual(a.id, b.id)
    }

    func testSplitOutsideTripIsRejected() {
        let t = trip(date(2026, 12, 7), minutes: 60, odo: (1000, 1060))
        let mid = date(2026, 12, 7).addingTimeInterval(20 * 60)
        XCTAssertNil(Rules.split(t, afterKm: 0, at: mid, stop: "X"))
        XCTAssertNil(Rules.split(t, afterKm: 60, at: mid, stop: "X"))
        XCTAssertNil(Rules.split(t, afterKm: 10, at: date(2026, 12, 8), stop: "X"))
    }

    func testSplitWithoutOdometerUsesGpsKilometres() {
        var t = trip(date(2026, 12, 7), minutes: 60)
        t.gpsKm = 30
        guard let parts = Rules.split(t, afterKm: 12, at: date(2026, 12, 7).addingTimeInterval(600), stop: "X") else { return XCTFail() }
        let (a, b) = parts
        XCTAssertEqual(a.distance, 12, accuracy: 0.001)
        XCTAssertEqual(b.distance, 18, accuracy: 0.001)
    }

    // MARK: Rückgängig nach dem Einordnen und Mitteilung

    func testPendingSortsHideTripsAndExpireAfterFiveSeconds() {
        let a = trip(date(2026, 12, 1), odo: (1, 2))
        let b = trip(date(2026, 12, 2), odo: (2, 3))
        var sortedA = a
        sortedA.purpose = .privat
        var pending = PendingSorts()
        let start = date(2026, 12, 3)
        pending.stage([sortedA], now: start)
        XCTAssertEqual(pending.hiding([a, b]).map(\.id), [b.id])
        XCTAssertFalse(pending.isDue(now: start.addingTimeInterval(4.9)))
        XCTAssertTrue(pending.isDue(now: start.addingTimeInterval(PendingSorts.undoSeconds)))
        // Dieselbe Fahrt noch einmal (anders) eingeordnet: zählt einmal, die neue Einordnung gilt, die Frist beginnt neu.
        var businessA = a
        businessA.purpose = .business
        pending.stage([businessA], now: start.addingTimeInterval(3))
        XCTAssertEqual(pending.count, 1)
        XCTAssertEqual(pending.trips.first?.purpose, .business)
        XCTAssertFalse(pending.isDue(now: start.addingTimeInterval(7)))
        XCTAssertEqual(pending.undo(), 1)
        XCTAssertTrue(pending.isEmpty)
        XCTAssertEqual(pending.hiding([a, b]).count, 2)
        // Inzwischen anders eingeordnet: nichts mehr schreiben; sonst Einordnung auf den aktuellen Stand.
        XCTAssertNil(PendingSorts.committed(businessA, current: sortedA))
        var edited = a
        edited.note = "Tankstopp"
        XCTAssertEqual(PendingSorts.committed(businessA, current: edited)?.note, "Tankstopp")
        XCTAssertEqual(PendingSorts.committed(businessA, current: edited)?.purpose, .business)
    }

    @MainActor
    func testUndoLeavesBookUntouchedAndTripsOpen() {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "undo", directory: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let t = trip(date(2026, 12, 5, 12), odo: (100, 120), vehicle: store.activeVehicleID)
        store.add(t, now: date(2026, 12, 5, 13))
        store.stageClassify(store.openTrips[0], as: .business, now: date(2026, 12, 6))
        XCTAssertTrue(store.openTrips.isEmpty)
        XCTAssertEqual(store.pending.count, 1)
        XCTAssertEqual(store.chain.entries.count, 1)
        XCTAssertEqual(store.undoPending(), 1)
        XCTAssertEqual(store.openTrips.map(\.id), [t.id])
        XCTAssertEqual(store.chain.entries.count, 1)
        XCTAssertTrue(store.history(of: t.id).isEmpty)
        // Nach Rückgängig gibt es nichts mehr zu schreiben.
        XCTAssertEqual(store.commitPending(now: date(2026, 12, 6, 10)), 0)
        XCTAssertEqual(store.chain.entries.count, 1)
    }

    @MainActor
    func testCommitWritesOneClassifiedLineAndSkipsTripsSortedMeanwhile() {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "commit", directory: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        var hours = WorkHours()
        hours.enabled = false
        store.saveWorkHours(hours)
        let a = trip(date(2026, 12, 5, 12), odo: (100, 120), vehicle: store.activeVehicleID)
        let b = trip(date(2026, 12, 5, 15), odo: (120, 130), vehicle: store.activeVehicleID)
        store.add(a, now: date(2026, 12, 5, 13))
        store.add(b, now: date(2026, 12, 5, 16))
        let staged = store.stageConfirmAll(now: date(2026, 12, 6, 9))
        XCTAssertEqual(staged.staged, 2)
        XCTAssertTrue(store.openTrips.isEmpty)
        // In den 5 Sekunden über die Mitteilung als geschäftlich eingeordnet: diese Einordnung gilt.
        let current = store.trips.first { $0.id == a.id }!
        XCTAssertTrue(store.classify(current, as: .business, now: date(2026, 12, 6, 9)))
        XCTAssertEqual(store.commitPending(now: date(2026, 12, 6, 10)), 1)
        XCTAssertTrue(store.pending.isEmpty)
        XCTAssertEqual(store.chain.entries.count, 4)
        XCTAssertEqual(store.history(of: a.id).count, 1)
        XCTAssertEqual(store.history(of: b.id).count, 1)
        XCTAssertEqual(store.chain.entries.last?.reason, T("reason.classified"))
        XCTAssertEqual(store.trips.first { $0.id == a.id }?.purpose, .business)
        XCTAssertEqual(store.trips.first { $0.id == b.id }?.purpose, .privat)
        XCTAssertEqual(store.trips.first { $0.id == b.id }?.classifiedTime, date(2026, 12, 6, 9).timeIntervalSince1970)
        XCTAssertNil(store.chainProblem)
    }

    func testNotificationButtonsMapToPurpose() {
        XCTAssertEqual(TripNotice.purpose(forAction: TripNotice.actionBusiness), .business)
        XCTAssertEqual(TripNotice.purpose(forAction: TripNotice.actionPrivat), .privat)
        XCTAssertNil(TripNotice.purpose(forAction: "com.apple.UNNotificationDefaultActionIdentifier"))
        let id = UUID()
        XCTAssertEqual(TripNotice.tripID(from: [TripNotice.tripKey: id.uuidString]), id)
        XCTAssertNil(TripNotice.tripID(from: [:]))
    }

    // MARK: Anlass und Partner zum Antippen (Video-Lücke 3)

    func testReasonChipsPutRecentReasonsFirstWithoutDuplicates() {
        var a = trip(date(2026, 12, 1), purpose: .business); a.reason = "Kundentermin"
        var b = trip(date(2026, 12, 2), purpose: .business); b.reason = "Messe"
        var c = trip(date(2026, 12, 3), purpose: .privat); c.reason = "Einkauf"
        let chips = Rules.reasonChips(history: [a, b, c], localize: { $0 == "reason.preset.customer" ? "kundentermin" : $0 })
        XCTAssertEqual(Array(chips.prefix(2)), ["Messe", "Kundentermin"])
        XCTAssertFalse(chips.contains("Einkauf"))
        XCTAssertFalse(chips.contains("kundentermin"))
        XCTAssertLessThanOrEqual(chips.count, 6)
    }

    func testReasonChipsSkipCurrentReason() {
        var a = trip(date(2026, 12, 1), purpose: .business); a.reason = "Messe"
        let chips = Rules.reasonChips(history: [a], current: "messe", localize: { $0 })
        XCTAssertFalse(chips.contains("Messe"))
    }

    func testPartnerSuggestionsMatchTypedTextByFrequency() {
        var a = trip(date(2026, 12, 1), purpose: .business); a.partner = "Müller GmbH"
        var b = trip(date(2026, 12, 2), purpose: .business); b.partner = "Müller GmbH"
        var c = trip(date(2026, 12, 3), purpose: .business); c.partner = "Mülheim AG"
        var d = trip(date(2026, 12, 4), purpose: .business); d.partner = "Schmidt"
        let place = Place(name: "Lager", address: "", purpose: .business, partner: "Mühlenwerk")
        let found = Rules.partnerSuggestions(typed: "mü", history: [a, b, c, d], places: [place])
        XCTAssertEqual(found.first, "Müller GmbH")
        XCTAssertEqual(Set(found), ["Müller GmbH", "Mülheim AG", "Mühlenwerk"])
        XCTAssertTrue(Rules.partnerSuggestions(typed: "Schmidt", history: [d], places: []).isEmpty)
    }

    // MARK: Zusammenführen (Video-Lücke 5)

    func testMergeCandidateIsNextTripWithinThirtyMinutes() {
        let a = trip(date(2026, 12, 7, 9), minutes: 20, to: "Bäcker")
        let b = trip(date(2026, 12, 7, 9).addingTimeInterval(25 * 60), minutes: 30, to: "Kunde")
        let late = trip(date(2026, 12, 7, 12), minutes: 30)
        let other = trip(date(2026, 12, 7, 9).addingTimeInterval(22 * 60), minutes: 10, vehicle: "v2")
        XCTAssertEqual(Rules.mergeCandidate(after: a, in: [a, b, late, other], readings: [])?.id, b.id)
        XCTAssertNil(Rules.mergeCandidate(after: b, in: [a, b, late], readings: []))
    }

    func testShortStopSuggestsMerging() {
        let a = trip(date(2026, 12, 7, 9), minutes: 20, to: "Bäcker")
        var b = trip(date(2026, 12, 7, 9).addingTimeInterval(25 * 60), minutes: 30, to: "Kunde")
        b.from = "Bäcker"
        let found = Rules.stopSuggestion(open: [b], trips: [a, b], readings: [])
        XCTAssertEqual(found?.first.id, a.id)
        XCTAssertEqual(found?.second.id, b.id)
        var late = b
        late.startTime += 6 * 60
        late.endTime += 6 * 60
        XCTAssertNil(Rules.stopSuggestion(open: [late], trips: [a, late], readings: []), "Halt länger als 10 Minuten")
        var elsewhere = b
        elsewhere.from = "Post"
        XCTAssertNil(Rules.stopSuggestion(open: [elsewhere], trips: [a, elsewhere], readings: []))
    }

    func testAutoWarningNamesWhatIsWrong() {
        XCTAssertEqual(Rules.autoWarning(enabled: true, hasAccess: true, permission: .denied, lowPower: false), .denied)
        XCTAssertEqual(Rules.autoWarning(enabled: true, hasAccess: true, permission: .whenInUse, lowPower: false), .whileUsing)
        XCTAssertEqual(Rules.autoWarning(enabled: true, hasAccess: true, permission: .always, lowPower: true), .lowPower)
        XCTAssertNil(Rules.autoWarning(enabled: true, hasAccess: true, permission: .always, lowPower: false))
        XCTAssertNil(Rules.autoWarning(enabled: false, hasAccess: true, permission: .denied, lowPower: true))
        XCTAssertNil(Rules.autoWarning(enabled: true, hasAccess: false, permission: .denied, lowPower: true))
    }

    @MainActor func testTripListSaysTheKindInWords() {
        let open = trip(date(2026, 12, 7), to: "Kunde")
        XCTAssertTrue(TripsView.word(open, suggested: .business).hasPrefix(T("trips.kind.open")))
        let privat = trip(date(2026, 12, 7), odo: (1000, 1012), purpose: .privat, to: "See")
        XCTAssertTrue(TripsView.word(privat, suggested: .privat).contains(T("purpose.privat")))
    }

    func testMergeKeepsStartTakesEndAndJoinsOdometer() {
        var a = trip(date(2026, 12, 7, 9), minutes: 20, odo: (1000, 1012), purpose: .business, to: "Bäcker")
        a.reason = "Kundentermin"
        let b = trip(date(2026, 12, 7, 9).addingTimeInterval(25 * 60), minutes: 30, odo: (1012, 1030), to: "Kunde")
        let m = Rules.merge(a, with: b)
        XCTAssertEqual(m.id, a.id)
        XCTAssertEqual(m.to, "Kunde")
        XCTAssertEqual(m.endTime, b.endTime)
        XCTAssertEqual(m.distance, 30)
        XCTAssertEqual(m.purpose, .business)
        XCTAssertEqual(m.reason, "Kundentermin")
    }

    func testMergeAddsGpsKilometresWithoutOdometer() {
        var a = trip(date(2026, 12, 7, 9), minutes: 20); a.gpsKm = 4.5
        var b = trip(date(2026, 12, 7, 9).addingTimeInterval(21 * 60), minutes: 10); b.gpsKm = 2
        XCTAssertEqual(Rules.merge(a, with: b).distance, 6.5, accuracy: 0.001)
    }

    // MARK: Routen-km (Video-Lücke 4)

    func testRouteChoicesRoundSortAndLimit() {
        XCTAssertEqual(Rules.routeChoices([18.94, 17.46, 23.8, 17.5, 30, 0]), [17.5, 18.9, 23.8])
    }

    func testApplyingRouteFillsOdometerEndOrRouteKm() {
        let withOdo = Rules.applyingRoute(17.5, to: trip(date(2026, 12, 7), odo: (1000, 0)))
        XCTAssertEqual(withOdo.odoEnd, 1018, "Ein Tacho zeigt ganze Kilometer")
        XCTAssertEqual(withOdo.distance, 18)
        XCTAssertTrue(withOdo.endIsEstimated)
        XCTAssertNil(withOdo.routeKm)
        let without = Rules.applyingRoute(17.5, to: trip(date(2026, 12, 7)))
        XCTAssertEqual(without.routeKm, 17.5)
        XCTAssertEqual(without.distance, 17.5)
    }

    // MARK: Tacho-Abgleich aus GPS, Statuszeile Automatik

    func testOdoProposalFromPreviousTripAndGps() {
        let before = trip(date(2026, 12, 7, 8), odo: (84_500, 84_530), purpose: .business)
        var auto = trip(date(2026, 12, 7, 10))
        auto.origin = .automatic
        auto.gpsKm = 12.4
        let p = Rules.odoProposal(for: auto, trips: [before, auto], readings: [])
        XCTAssertEqual(p, OdoProposal(start: 84_530, end: 84_542, km: 12.4))
        auto.odoStart = 84_531
        XCTAssertEqual(Rules.odoProposal(for: auto, trips: [before, auto], readings: [])?.end, 84_543)
        auto.odoEnd = 84_544
        XCTAssertNil(Rules.odoProposal(for: auto, trips: [before, auto], readings: []))
    }

    func testOdoProposalNeedsKnownStartAndKm() {
        var t = trip(date(2026, 12, 7, 10))
        t.gpsKm = 5
        XCTAssertNil(Rules.odoProposal(for: t, trips: [t], readings: []))
        let later = OdometerReading(vehicleID: "v1", time: date(2026, 12, 8).timeIntervalSince1970, value: 90_000)
        XCTAssertNil(Rules.odoProposal(for: t, trips: [t], readings: [later]))
        let earlier = OdometerReading(vehicleID: "v1", time: date(2026, 12, 6).timeIntervalSince1970, value: 80_000)
        XCTAssertEqual(Rules.odoProposal(for: t, trips: [t], readings: [earlier, later])?.end, 80_005)
        t.gpsKm = nil
        XCTAssertNil(Rules.odoProposal(for: t, trips: [t], readings: [earlier]))
    }

    func testAutoLineStates() {
        var a = trip(date(2026, 12, 7, 8))
        a.origin = .automatic
        let manual = trip(date(2026, 12, 8, 8))
        XCTAssertEqual(Rules.autoLine(enabled: false, isOn: false, driving: false, trips: [a]), .off)
        XCTAssertEqual(Rules.autoLine(enabled: true, isOn: false, driving: false, trips: [a]), .blocked)
        XCTAssertEqual(Rules.autoLine(enabled: true, isOn: true, driving: true, trips: [a]), .driving)
        XCTAssertEqual(Rules.autoLine(enabled: true, isOn: true, driving: false, trips: [a, manual]), .on(last: a.endTime))
        XCTAssertEqual(Rules.autoLine(enabled: true, isOn: true, driving: false, trips: [manual]), .on(last: nil))
    }

    // MARK: Zuhause und Büro

    func testHomeWorkTripIsSuggestedAsCommute() {
        let places = Rules.setupPlaces(home: " Lindenweg 4, Graz ", work: "Hauptplatz 1, Graz", homeName: "Zuhause", workName: "Büro", existing: [])
        XCTAssertEqual(places.map(\.role), [.home, .work])
        XCTAssertEqual(places.first?.address, "Lindenweg 4, Graz")
        var t = trip(date(2026, 12, 7, 8), to: "Büro")
        t.from = "Zuhause"
        let hours = WorkHours()
        XCTAssertEqual(Rules.suggestion(for: t, history: [], places: places, workHours: hours).purpose, .commute)
        XCTAssertEqual(Rules.suggestionBasis(for: t, history: [], places: places, workHours: hours), .homeWork)
        t.from = "Hauptplatz 1, Graz"; t.to = "lindenweg 4, graz"
        XCTAssertTrue(Rules.isHomeWork(t, places: places))
        t.to = "Kunde"
        XCTAssertFalse(Rules.isHomeWork(t, places: places))
    }

    func testSetupPlacesSkipsEmptyAndUpdatesExisting() {
        let old = Place(name: "Daheim", address: "Alt 1", purpose: nil, role: .home)
        let result = Rules.setupPlaces(home: "Neu 2", work: "  ", homeName: "Zuhause", workName: "Büro", existing: [old])
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, old.id)
        XCTAssertEqual(result.first?.name, "Daheim")
        XCTAssertEqual(result.first?.address, "Neu 2")
    }

    // MARK: Tacho-Erinnerung Monatsende

    func testOdoReminderOnLastDayOfEachMonth() {
        let dates = Rules.odoReminderDates(now: date(2026, 12, 15), readings: [], count: 3, calendar: cal)
        XCTAssertEqual(dates.map { cal.component(.day, from: $0) }, [31, 31, 28])
        XCTAssertEqual(dates.map { cal.component(.month, from: $0) }, [12, 1, 2])
        XCTAssertEqual(cal.component(.hour, from: dates[0]), 23)
    }

    func testOdoReminderSkipsMonthWithRecentReading() {
        let read = OdometerReading(vehicleID: "v1", time: date(2026, 12, 29, 10).timeIntervalSince1970, value: 1000)
        let dates = Rules.odoReminderDates(now: date(2026, 12, 15), readings: [read], count: 2, calendar: cal)
        XCTAssertEqual(dates.map { cal.component(.month, from: $0) }, [1, 2])
    }

    // MARK: Berichts-Erinnerung

    func testReportReminderOnFirstWorkday() {
        // 1.1.2027 Freitag, 1.2.2027 Montag, 1.5.2027 Samstag → 3.5. Montag
        let dates = Rules.reportReminderDates(now: date(2026, 12, 15), count: 3, calendar: cal)
        XCTAssertEqual(dates.map { cal.component(.day, from: $0) }, [1, 1, 1])
        XCTAssertEqual(dates.map { cal.component(.month, from: $0) }, [1, 2, 3])
        XCTAssertEqual(cal.component(.hour, from: dates[0]), 9)
        let may = Rules.reportReminderDates(now: date(2027, 4, 10), count: 1, calendar: cal)
        XCTAssertEqual(may.map { cal.component(.day, from: $0) }, [3])
    }

    // MARK: Ziel als Ort merken

    func testPlaceDraftOnlyForUnknownDestination() {
        var t = trip(date(2026, 12, 7), purpose: .business, to: "Ringstr. 5, Linz")
        t.partner = "Huber KG"
        let draft = Rules.placeDraft(from: t, places: [])
        XCTAssertEqual(draft?.name, "Huber KG")
        XCTAssertEqual(draft?.address, "Ringstr. 5, Linz")
        XCTAssertEqual(draft?.purpose, .business)
        let saved = Place(name: "Huber", address: "ringstr. 5, linz", purpose: .business)
        XCTAssertNil(Rules.placeDraft(from: t, places: [saved]))
        XCTAssertNil(Rules.placeDraft(from: trip(date(2026, 12, 7)), places: []))
    }

    // MARK: Freier Berichtszeitraum

    func testCustomPeriodIncludesBothDaysInAnyOrder() {
        let p = ReportBuilder.custom(from: date(2026, 3, 31, 15), to: date(2026, 1, 1, 8), calendar: cal)
        XCTAssertEqual(p.interval.start, cal.startOfDay(for: date(2026, 1, 1)))
        XCTAssertTrue(p.interval.contains(date(2026, 3, 31, 22)))
        XCTAssertFalse(p.interval.contains(date(2026, 4, 1, 1)))
    }

    // MARK: Tacho-Foto (Zahl aus erkannten Zeilen wählen)

    func testOdoReadPrefersLongWholeNumberOverTripMeter() {
        let lines: [(String, Float)] = [("TRIP A 123.4 km", 0.95), ("ODO 48 215 km", 0.8), ("12:30", 0.99)]
        XCTAssertEqual(OdoRead.pick(lines, hint: nil), 48215)
    }

    func testOdoReadStripsSeparatorsAndDropsDecimals() {
        XCTAssertEqual(OdoRead.pick([("48.215", 0.9)], hint: nil), 48215)
        XCTAssertEqual(OdoRead.pick([("48\u{2009}215 km", 0.9)], hint: nil), 48215)
        XCTAssertEqual(OdoRead.pick([("1.234,5", 0.9)], hint: nil), 1234)
        XCTAssertEqual(OdoRead.pick([("048215", 0.9)], hint: nil), 48215)
    }

    func testOdoReadRejectsWrongLengthsAndNoise() {
        XCTAssertNil(OdoRead.pick([("12:30", 0.9), ("21,5 °C", 0.9), ("12345678", 0.9), ("D", 0.9)], hint: nil))
        XCTAssertNil(OdoRead.pick([], hint: 1000))
    }

    func testOdoReadPicksClosestNotBelowHint() {
        let lines: [(String, Float)] = [("47999", 1.0), ("48190", 0.95), ("48215", 0.6), ("49100", 0.9), ("123.4", 0.9)]
        XCTAssertEqual(OdoRead.pick(lines, hint: 48200), 48215)
    }

    func testOdoReadOutsideWindowFallsBackOrGivesUp() {
        // Nichts innerhalb +5.000 km: irgendeine Zahl darüber, sonst nichts (Tacho läuft nicht rückwärts).
        XCTAssertEqual(OdoRead.pick([("30000", 0.9), ("2500", 0.99)], hint: 10000), 30000)
        XCTAssertNil(OdoRead.pick([("30000", 0.9)], hint: 50000))
        // Ohne erwarteten Stand entscheidet bei gleicher Länge die Sicherheit.
        XCTAssertEqual(OdoRead.pick([("12345", 0.4), ("54321", 0.9)], hint: nil), 54321)
    }

    func testShortcutRouteStartsOrStopsOnlyWhenItMakesSense() {
        XCTAssertEqual(ShortcutRoute.route(for: .startTrip, isRunning: false), .record)
        XCTAssertEqual(ShortcutRoute.route(for: .startTrip, isRunning: true), .inbox)
        XCTAssertEqual(ShortcutRoute.route(for: .stopTrip, isRunning: true), .record)
        XCTAssertEqual(ShortcutRoute.route(for: .stopTrip, isRunning: false), .inbox)
        XCTAssertEqual(ShortcutRoute.route(for: .openInbox, isRunning: true), .inbox)
    }

    @MainActor
    func testShortcutRouterHandsOutRequestOnce() {
        let router = ShortcutRouter()
        router.request(.stopTrip)
        XCTAssertEqual(router.take(), .stopTrip)
        XCTAssertNil(router.take())
    }

    @MainActor
    func testDefaultVehicleNameFollowsLanguage() throws {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let stored = [Vehicle(name: "Mój samochód", plate: ""), Vehicle(name: "Firmenwagen", plate: "BI-X 1")]
        defaults.set(try JSONEncoder().encode(stored), forKey: "wb.vehicles")
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = LogbookStore(bookName: "lang", directory: dir, defaults: defaults)
        XCTAssertEqual(store.vehicles[0].name, T("vehicle.default"))
        XCTAssertEqual(store.vehicles[1].name, "Firmenwagen")
    }

    // MARK: Frist bis Mitternacht, Erinnerungen

    func testDeadlineLastsUntilEndOfSeventhDay() {
        var t = trip(date(2026, 12, 7, 8), purpose: .business)
        t.classifiedTime = date(2026, 12, 14, 23).timeIntervalSince1970
        XCTAssertFalse(Rules.classifiedLate(t, calendar: cal), "Der siebte Tag gehört ganz dazu.")
        t.classifiedTime = date(2026, 12, 15, 0).timeIntervalSince1970
        XCTAssertTrue(Rules.classifiedLate(t, calendar: cal))
    }

    func testReminderComesTwiceAndThenStops() {
        let t = trip(date(2026, 12, 7))
        XCTAssertEqual(Rules.reminderDate(of: t, now: date(2026, 12, 8), calendar: cal), date(2026, 12, 12, 9))
        XCTAssertEqual(Rules.reminderDate(of: t, now: date(2026, 12, 13), calendar: cal), date(2026, 12, 14, 9))
        XCTAssertNil(Rules.reminderDate(of: t, now: date(2026, 12, 14, 10), calendar: cal))
    }

    /// Beide Erinnerungen werden auf einmal geplant, auch wenn die App dazwischen nie geöffnet wird.
    func testBothRemindersArePlannedAtOnce() {
        let t = trip(date(2026, 12, 7))
        XCTAssertEqual(Rules.reminderDates(of: t, now: date(2026, 12, 8), calendar: cal), [date(2026, 12, 12, 9), date(2026, 12, 14, 9)])
        XCTAssertEqual(Rules.reminderDates(of: t, now: date(2026, 12, 13), calendar: cal), [date(2026, 12, 14, 9)])
        XCTAssertTrue(Rules.reminderDates(of: t, now: date(2026, 12, 14, 10), calendar: cal).isEmpty)
    }

    /// Ziel während der Kilometersuche geändert: Die Antwort zur alten Strecke zählt nicht mehr.
    func testRouteAnswerForOldDestinationIsDropped() {
        var t = trip(date(2026, 12, 7))
        t.from = "Büro"
        t.to = "Kunde A"
        XCTAssertTrue(RouteKm.stillAsked(from: "Büro", to: "Kunde A", for: t))
        t.to = "Kunde B"
        XCTAssertFalse(RouteKm.stillAsked(from: "Büro", to: "Kunde A", for: t))
    }

    func testReturnOfOlderTripFollowsDirectlyAndNeverInFuture() {
        let t = trip(date(2026, 12, 7), minutes: 40, odo: (1000, 1042), purpose: .business, to: "Kunde")
        let later = Rules.returnTrip(of: t, now: date(2026, 12, 10), calendar: cal)
        XCTAssertEqual(later.startTime, t.endTime)
        XCTAssertEqual(later.endTime, t.endTime + 40 * 60)
        let now = date(2026, 12, 7, 10)
        let soon = Rules.returnTrip(of: t, now: now, calendar: cal)
        XCTAssertLessThanOrEqual(soon.endTime, now.timeIntervalSince1970)
        XCTAssertGreaterThanOrEqual(soon.startTime, t.endTime)
    }

    func testMidnightTripBelongsToOneMonthOnly() {
        let t = trip(date(2027, 1, 1, 0), odo: (10, 20), purpose: .privat)
        let december = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let january = ReportBuilder.month(containing: date(2027, 1, 5), calendar: cal)
        XCTAssertTrue(ReportBuilder.trips([t], vehicleID: "v1", period: december).isEmpty)
        XCTAssertEqual(ReportBuilder.trips([t], vehicleID: "v1", period: january).count, 1)
        XCTAssertNil(Rules.totals([t], in: december.interval)[.privat])
    }

    // MARK: Tachostände

    func testOdoConflictAndBackwards() {
        let a = trip(date(2026, 12, 1), odo: (100, 150), purpose: .privat)
        let b = trip(date(2026, 12, 2), odo: (130, 160), purpose: .privat)
        let c = trip(date(2026, 12, 3), odo: (160, 170), purpose: .privat)
        XCTAssertEqual(Rules.odoConflicts([c, b, a], vehicleID: "v1"), [b.id])
        XCTAssertTrue(Rules.odometerBackwards(trip(date(2026, 12, 1), odo: (100, 99))))
        XCTAssertFalse(Rules.odometerBackwards(a))
    }

    func testOdoRangeUsesTripsAndReadings() {
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let a = trip(date(2026, 11, 20), odo: (80, 100), purpose: .privat)
        let b = trip(date(2026, 12, 2), odo: (105, 120), purpose: .privat)
        let end = OdometerReading(vehicleID: "v1", time: date(2026, 12, 31, 18).timeIntervalSince1970, value: 140)
        let range = Rules.odoRange([a, b], readings: [end], vehicleID: "v1", in: period.interval)
        XCTAssertEqual(range.start, 100, "Die Lücke von 100 bis 105 zählt im Dezember mit, also beginnt er bei 100")
        XCTAssertEqual(ReportFacts([a, b], readings: [end], vehicle: car, in: period.interval).sum.driven, 40)
        XCTAssertEqual(range.end, 140)
        XCTAssertNil(Rules.odoRange([], readings: [], vehicleID: "v1", in: period.interval).start)
    }

    func testCounterStopsAtOldestOpenTrip() {
        let done = trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat)
        let open1 = trip(date(2026, 12, 2), odo: (120, 130))
        let open2 = trip(date(2026, 12, 3), odo: (130, 145))
        XCTAssertEqual(Rules.sortedUpTo(open: [open2, open1], trips: [done, open1, open2], readings: [], vehicleID: "v1"), 120)
        XCTAssertEqual(Rules.sortedUpTo(open: [open2], trips: [done, open1, open2], readings: [], vehicleID: "v1"), 130)
        XCTAssertEqual(Rules.sortedUpTo(open: [], trips: [done, open1, open2], readings: [], vehicleID: "v1"), 145)
    }

    func testReadingIsCheckedAgainstBeforeAndAfter() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat)
        let b = trip(date(2026, 12, 10), odo: (200, 210), purpose: .privat)
        let time = date(2026, 12, 5).timeIntervalSince1970
        XCTAssertFalse(Rules.readingProblem(150, at: time, trips: [a, b], readings: [], vehicleID: "v1"))
        XCTAssertTrue(Rules.readingProblem(110, at: time, trips: [a, b], readings: [], vehicleID: "v1"))
        XCTAssertTrue(Rules.readingProblem(205, at: time, trips: [a, b], readings: [], vehicleID: "v1"))
    }

    func testDigitTextKeepsOnlyDigits() {
        XCTAssertEqual(OdoText.value("84.530 km"), 84_530)
        XCTAssertEqual(OdoText.clean("123456789"), "1234567")
        XCTAssertNil(OdoText.value(""))
        XCTAssertEqual(OdoText.text(84_530.4), "84530")
        XCTAssertEqual(OdoText.text(nil), "")
    }

    /// Sechs Felder beim Tippen (Platz für mehr als 100.000 km), danach genau so viele wie Ziffern.
    func testOdometerCells() {
        XCTAssertEqual(OdoText.cells(nil, typing: false).count, 6)
        XCTAssertEqual(OdoText.cells(84_530, typing: true).count, 6)
        let shown = OdoText.cells(84_530, typing: false)
        XCTAssertEqual(String(shown.compactMap { $0 }), "84530")
        XCTAssertEqual(shown.count, 5)
        XCTAssertEqual(OdoText.cells(1_234_567, typing: true).count, 7)
    }

    @MainActor
    func testWeekStripCountsOpenTripsPerDay() {
        let today = date(2026, 12, 19, 0)
        let open = [trip(date(2026, 12, 13)), trip(date(2026, 12, 19)), trip(date(2026, 12, 19, 12)), trip(date(2026, 12, 1))]
        let days = InboxView.weekDays(open, today: today, calendar: cal)
        XCTAssertEqual(days.map(\.count), [2, 0, 0, 0, 0, 0, 2])
    }

    // MARK: Orte aus Adressen

    func testPlaceNeedsSameHouseNumberAndCity() {
        let place = Place(name: "Kunde", address: "Hauptstr. 1, Bielefeld", purpose: .business)
        XCTAssertEqual(AutoTripRules.matchPlace(address: "Hauptstraße 1, 33602 Bielefeld", places: [place])?.name, "Kunde")
        XCTAssertNil(AutoTripRules.matchPlace(address: "Hauptstraße 12, 33602 Bielefeld", places: [place]))
        XCTAssertNil(AutoTripRules.matchPlace(address: "Hauptstraße 1, 32052 Herford", places: [place]))
    }

    // MARK: Änderungsprotokoll, Bericht, Tabelle

    @MainActor
    private func makeStore(_ name: String, defaults: UserDefaults? = nil) -> LogbookStore {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        return LogbookStore(bookName: name, directory: dir, defaults: defaults ?? UserDefaults(suiteName: UUID().uuidString)!)
    }

    @MainActor
    func testChangeLogShowsOldAndNewValue() throws {
        let store = makeStore("log")
        let t = trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat, vehicle: store.activeVehicleID)
        store.add(t, now: date(2026, 12, 1, 10))
        var next = try XCTUnwrap(store.trips.first)
        next.odoEnd = 123
        XCTAssertTrue(store.update(next, reason: "falsch abgelesen", now: date(2026, 12, 3)))
        let lines = store.changeLines(of: t.id)
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].changes, [FieldChange(titleKey: "field.odoEnd", old: "120", new: "123")])

        let vehicleID = store.activeVehicleID
        let december = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let rows = ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: vehicleID, period: december)
        XCTAssertEqual(rows.count, 1)
        XCTAssertTrue(rows[0][2].contains("120 → 123"))
        XCTAssertEqual(rows[0][3], "falsch abgelesen")
        let november = ReportBuilder.month(containing: date(2026, 11, 5), calendar: cal)
        XCTAssertTrue(ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: vehicleID,
                                               period: november).isEmpty)
    }

    @MainActor
    func testTripMovedToOtherMonthStaysInOldMonthsLog() throws {
        let store = makeStore("moved")
        store.add(trip(date(2026, 11, 30), odo: (1, 5), purpose: .privat, vehicle: store.activeVehicleID), now: date(2026, 11, 30, 12))
        var next = try XCTUnwrap(store.trips.first)
        next.startTime = date(2026, 12, 1).timeIntervalSince1970
        next.endTime = date(2026, 12, 1, 10).timeIntervalSince1970
        store.update(next, reason: "Datum", now: date(2026, 12, 2))
        let november = ReportBuilder.month(containing: date(2026, 11, 5), calendar: cal)
        XCTAssertEqual(ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: store.activeVehicleID,
                                                period: november).count, 1)
    }

    func testGapAcrossMonthsIsReportedInNewMonth() {
        let a = trip(date(2026, 11, 30), odo: (100, 120), purpose: .privat)
        let b = trip(date(2026, 12, 2), odo: (150, 160), purpose: .privat)
        let december = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let november = ReportBuilder.month(containing: date(2026, 11, 5), calendar: cal)
        XCTAssertEqual(ReportBuilder.gaps([a, b], vehicleID: "v1", period: december).map(\.km), [30])
        XCTAssertTrue(ReportBuilder.gaps([a, b], vehicleID: "v1", period: november).isEmpty)
    }

    func testCsvUsesLocalDayAndMarksEncoding() {
        // 0:30 Uhr in Berlin ist in Weltzeit noch der Vortag.
        let t = trip(date(2026, 12, 2, 0).addingTimeInterval(1800), odo: (1, 2), purpose: .privat)
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "")
        let december = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let facts = ReportFacts([t], readings: [], vehicle: vehicle, in: december.interval)
        let csv = ReportBuilder.csv(facts: facts, vehicle: vehicle, style: .style(for: "en"), timeZone: TimeZone(identifier: "Europe/Berlin")!)
        let row = csv.split(separator: "\n")[1]
        XCTAssertTrue(row.hasPrefix("2026-12-02,00:30,2026-12-02,01:00,Europe/Berlin,Kombi,"), String(row))
        XCTAssertEqual(Array(ReportBuilder.csvFile(facts: facts, vehicle: vehicle).prefix(3)), [0xEF, 0xBB, 0xBF])
    }

    // MARK: Sicherung einlesen, Löschen

    @MainActor
    func testBackupCanBeRestoredAndForgedOneIsRejected() throws {
        let store = makeStore("source")
        store.add(trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat, vehicle: store.activeVehicleID), now: date(2026, 12, 1, 10))
        let data = try XCTUnwrap(ReportBuilder.backup(store: store, now: date(2026, 12, 2)))
        let backup = try XCTUnwrap(ReportBuilder.readBackup(data))
        let other = makeStore("target")
        other.add(trip(date(2026, 12, 5), vehicle: other.activeVehicleID))
        XCTAssertTrue(other.restore(backup))
        XCTAssertEqual(other.trips.map(\.id), store.trips.map(\.id))
        XCTAssertEqual(Array(other.chain.entries.dropLast()), store.chain.entries, "Das eingelesene Buch steht Zeile für Zeile da")
        XCTAssertEqual(other.chain.entries.count, store.chain.entries.count + 1, "dazu genau eine Zeile über das Einlesen")
        XCTAssertNil(other.chainProblem)
        XCTAssertEqual(other.activeVehicleID, store.activeVehicleID)

        XCTAssertNil(ReportBuilder.readBackup(Data("{}".utf8)))
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        var chain = try XCTUnwrap(json["chain"] as? [String: Any])
        var entries = try XCTUnwrap(chain["entries"] as? [[String: Any]])
        entries[0]["payload"] = try JSONEncoder().encode(BookItem.trip(trip(date(2026, 12, 1), odo: (100, 900)))).base64EncodedString()
        chain["entries"] = entries
        json["chain"] = chain
        XCTAssertNil(ReportBuilder.readBackup(try JSONSerialization.data(withJSONObject: json)))
    }

    @MainActor
    func testDeleteAllLeavesNothingBehind() {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let store = makeStore("wipe", defaults: defaults)
        store.add(trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat, vehicle: store.activeVehicleID))
        store.savePlace(Place(name: "Kunde", address: "Bielefeld"))
        store.startRecording(odoStart: 2)
        defaults.set(true, forKey: "wb.swipeHintSeen")
        store.deleteAll()
        XCTAssertTrue(store.trips.isEmpty)
        XCTAssertTrue(store.places.isEmpty)
        XCTAssertNil(store.running)
        XCTAssertTrue(store.chain.entries.isEmpty)
        XCTAssertNil(defaults.object(forKey: "wb.swipeHintSeen"))
        XCTAssertEqual(store.vehicles.count, 1)
    }

    /// Ordner nicht beschreibbar (wie bei vollem Speicher): Weder Löschen noch Einlesen lässt etwas halb zurück.
    @MainActor
    func testFailedDeleteAndRestoreKeepTheBook() throws {
        let files = FileManager.default
        let folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let name = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer {
            try? files.setAttributes([.posixPermissions: 0o700], ofItemAtPath: folder.path)
            try? files.removeItem(at: folder)
            defaults.removePersistentDomain(forName: name)
        }
        let other = makeStore("backup")
        other.add(trip(date(2026, 12, 2), odo: (5, 9), purpose: .privat, vehicle: other.activeVehicleID))
        let data = try XCTUnwrap(ReportBuilder.backup(store: other, now: date(2026, 12, 3)))
        let backup = try XCTUnwrap(ReportBuilder.readBackup(data))

        let store = LogbookStore(bookName: "voll", directory: folder, defaults: defaults)
        store.add(trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat, vehicle: store.activeVehicleID))
        store.savePlace(Place(name: "Kunde", address: "Bielefeld"))
        let hash = store.headHash
        try files.setAttributes([.posixPermissions: 0o500], ofItemAtPath: folder.path)

        let before = store.errorCount
        XCTAssertFalse(store.restore(backup))
        XCTAssertEqual(store.lastError, T("error.save"))
        // Eine offene Seite zeigt den neuen Fehler, eine später geöffnete nicht; nach dem Schließen des Blatts ist er weg.
        XCTAssertEqual(store.error(since: before), T("error.save"))
        XCTAssertNil(store.error(since: store.errorCount))
        XCTAssertNil(store.error(since: nil))
        store.clearError()
        XCTAssertNil(store.error(since: before))
        XCTAssertEqual(store.headHash, hash)
        XCTAssertFalse(store.deleteAll())
        XCTAssertTrue(store.deleteFailed)
        XCTAssertEqual(store.trips.count, 1)
        XCTAssertEqual(store.places.count, 1)
        let again = LogbookStore(bookName: "voll", directory: folder, defaults: defaults)
        XCTAssertEqual(again.headHash, hash, "Auch die Datei ist noch die alte")

        try files.setAttributes([.posixPermissions: 0o700], ofItemAtPath: folder.path)
        XCTAssertTrue(store.deleteAll())
        XCTAssertFalse(store.deleteFailed)
        XCTAssertTrue(store.trips.isEmpty)
    }

    /// Unlesbar gewordene Fahrzeuge werden beiseitegelegt; „Alle Daten löschen“ nimmt sie mit.
    @MainActor
    func testDamagedSettingsAreSetAside() throws {
        let name = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let broken = Data("[{".utf8)
        defaults.set(broken, forKey: "wb.vehicles")
        let store = makeStore("damaged", defaults: defaults)
        XCTAssertEqual(store.vehicles.count, 1, "beginnt mit der Vorgabe")
        XCTAssertEqual(defaults.data(forKey: "wb.vehicles.damaged"), broken)
        XCTAssertTrue(store.deleteAll())
        XCTAssertNil(defaults.data(forKey: "wb.vehicles.damaged"))
    }

    @MainActor
    func testDeleteTripUsesStoredVersionNotTheDraft() {
        let store = makeStore("draft")
        store.add(trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat, vehicle: store.activeVehicleID))
        var draft = store.trips[0]
        draft.to = "nur getippt"
        XCTAssertTrue(store.delete(draft, reason: "weg"))
        XCTAssertEqual(store.trips[0].to, "")
        XCTAssertTrue(store.trips[0].deleted)
    }

    // MARK: Gratis-Grenze, Fahrzeuge, Aufzeichnung

    @MainActor
    func testFreeLimitCountsDayOfEntry() {
        let store = makeStore("limit")
        // Im Dezember nachgetragene Novemberfahrt zählt für Dezember.
        store.add(trip(date(2026, 11, 10), odo: (1, 2), purpose: .privat, vehicle: store.activeVehicleID), now: date(2026, 12, 2))
        XCTAssertEqual(store.tripsThisMonth(now: date(2026, 12, 20), calendar: cal), 1)
        XCTAssertEqual(store.tripsThisMonth(now: date(2026, 11, 20), calendar: cal), 0)
    }

    @MainActor
    func testVehicleWithTripsIsRetiredNotRemoved() {
        let store = makeStore("retire")
        let first = store.activeVehicleID
        store.add(trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat, vehicle: first))
        store.removeVehicle(first)
        XCTAssertEqual(store.usableVehicles.count, 1, "Das einzige Fahrzeug bleibt.")
        let second = Vehicle(name: "Zweitwagen", plate: "")
        store.saveVehicle(second)
        store.removeVehicle(first)
        XCTAssertEqual(store.vehicles.count, 2)
        XCTAssertEqual(store.drivingVehicleID, second.id)
        XCTAssertEqual(store.usableVehicles.map(\.id), [second.id])
        store.reviveVehicle(first)
        XCTAssertEqual(store.drivingVehicleID, first)
        store.removeVehicle(second.id)
        XCTAssertEqual(store.vehicles.map(\.id), [first], "Ohne Fahrten wird es ganz entfernt.")
    }

    @MainActor
    func testReadingCanBeCorrectedAndRemovedVisibly() throws {
        let store = makeStore("reading")
        let vehicle = store.activeVehicleID
        store.addReading(OdometerReading(vehicleID: vehicle, time: date(2026, 12, 1).timeIntervalSince1970, value: 999_999),
                         now: date(2026, 12, 1))
        var line = try XCTUnwrap(store.readingLines.first)
        var fixed = line.reading
        fixed.value = 100
        XCTAssertTrue(store.correctReading(line, to: fixed, reason: "vertippt", now: date(2026, 12, 2)))
        XCTAssertEqual(store.suggestedOdoStart(vehicleID: vehicle), 100)
        line = try XCTUnwrap(store.readingLines.first)
        fixed.deleted = true
        XCTAssertTrue(store.correctReading(line, to: fixed, reason: "doppelt", now: date(2026, 12, 3)))
        XCTAssertTrue(store.readings.isEmpty)
        XCTAssertNil(store.suggestedOdoStart(vehicleID: vehicle))
        XCTAssertEqual(store.chain.entries.count, 3)
        XCTAssertNil(store.chainProblem)
    }

    @MainActor
    func testIncompleteTripsStayVisibleUntilCompleted() throws {
        let store = makeStore("incomplete")
        store.add(trip(date(2026, 12, 1), odo: (1, 20), purpose: .business, to: "Kunde", vehicle: store.activeVehicleID))
        var t = try XCTUnwrap(store.incompleteTrips.first)
        t.reason = "Termin"
        t.partner = "Kunde GmbH"
        store.update(t, reason: "ergänzt")
        XCTAssertTrue(store.incompleteTrips.isEmpty)
    }

    @MainActor
    func testRecordingStartsAtLastDestinationAndEndsInInbox() throws {
        let store = makeStore("record")
        store.add(trip(date(2026, 12, 1), odo: (1, 20), purpose: .privat, to: "Werk", vehicle: store.activeVehicleID))
        store.startRecording(odoStart: 20, now: date(2026, 12, 2))
        XCTAssertEqual(store.running?.from, "Werk")
        XCTAssertTrue(store.stopRecording(odoEnd: 32, to: "Kunde", now: date(2026, 12, 2, 10)))
        XCTAssertNil(store.running)
        XCTAssertEqual(store.openTrips.first?.distance, 12)
        XCTAssertFalse(store.stopRecording(odoEnd: 40, to: "", now: date(2026, 12, 2, 11)))
    }

    // MARK: Texte mit Anzahl

    func testCountTextsUseSingular() {
        XCTAssertTrue(TN("trips.gaps", 1).contains("1"))
        XCTAssertNotEqual(TN("backup.inBook", 1), TN("backup.inBook", 2).replacingOccurrences(of: "2", with: "1"))
        let text = TN("change.later", 3, "29.11.")
        XCTAssertTrue(text.contains("3") && text.contains("29.11."))
    }

    // MARK: Bild der App (Kette, Band, Prüfliste, Bezahlseite)

    func testGapStandsBelowTheTripThatFollowsIt() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 2), odo: (120, 150))
        let c = trip(date(2026, 12, 3), odo: (163, 170), purpose: .privat)
        let gaps = Rules.gaps([a, b, c], vehicleID: "v1")
        XCTAssertEqual(gaps.count, 1)
        XCTAssertEqual(Rules.column([c, b, a], gaps: gaps), [.trip(c), .gap(gaps[0]), .trip(b), .trip(a)])
        XCTAssertEqual(Rules.road([c, b, a], vehicleID: "v1"), [.trip(a), .trip(b), .gap(gaps[0]), .trip(c)])
    }

    func testColumnKeepsDeletedTripsVisible() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        var b = trip(date(2026, 12, 2), odo: (120, 150), purpose: .privat)
        b.deleted = true
        XCTAssertEqual(Rules.column([b, a], gaps: []), [.trip(b), .trip(a)])
        XCTAssertEqual(Rules.road([b, a], vehicleID: "v1"), [.trip(a)])
    }

    func testBandFollowsDrivingOrderAndShortensLongGaps() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 2), odo: (1_000, 1_010))
        let gaps = Rules.gaps([a, b], vehicleID: "v1")
        XCTAssertEqual(Rules.band([b, a], gaps: gaps), [RoadPart(kind: .booked(.commute), km: 20), RoadPart(kind: .hole, km: 20), RoadPart(kind: .open, km: 10)])
        XCTAssertTrue(Rules.band([], gaps: []).isEmpty)
    }

    func testTaxCheckCountsWhatIsMissing() {
        let open = trip(date(2026, 12, 1), odo: (100, 120))
        let incomplete = trip(date(2026, 12, 2), odo: (125, 130), purpose: .business, to: "Kunde")
        var deleted = trip(date(2026, 12, 3))
        deleted.deleted = true
        let check = TaxCheck([open, incomplete, deleted], gaps: Rules.gaps([open, incomplete], vehicleID: "v1"))
        XCTAssertEqual(check.unsorted, 1)
        XCTAssertEqual(check.incomplete, 1)
        XCTAssertEqual(check.gaps, 1)
        XCTAssertEqual(check.count, 3)
        XCTAssertEqual([check.unsortedKm, check.incompleteKm, check.gapKm], [20, 5, 5])
        XCTAssertFalse(check.isEmpty)
        XCTAssertTrue(TaxCheck([trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat)], gaps: []).isEmpty)
    }

    func testInboxOnlyWarnsAboutGapsOfThisMonth() {
        let list = [trip(date(2026, 11, 10), odo: (100, 120)), trip(date(2026, 11, 12), odo: (130, 140)),
                    trip(date(2026, 12, 2), odo: (150, 160))]
        XCTAssertEqual(Rules.gaps(list, vehicleID: "v1").count, 2)
        let current = Rules.gaps(list, vehicleID: "v1", startingInMonthOf: date(2026, 12, 20), calendar: cal)
        XCTAssertEqual(current.map(\.toKm), [150])
    }

    @MainActor
    func testInboxSaysOneThingAtATime() throws {
        let store = makeStore("head")
        let id = store.activeVehicleID
        let now = date(2026, 12, 2, 12)
        XCTAssertEqual(InboxState(store: store, open: [], now: now).kind, .first)
        store.add(trip(date(2026, 12, 1), odo: (100, 120), vehicle: id))
        XCTAssertEqual(InboxState(store: store, open: store.openTrips, now: now).kind, .open)
        XCTAssertNotNil(InboxState(store: store, open: store.openTrips, now: now).line)
        var sorted = try XCTUnwrap(store.openTrips.first)
        sorted.purpose = .privat
        store.update(sorted, reason: "x")
        XCTAssertEqual(InboxState(store: store, open: store.openTrips, now: now).kind, .done)
        store.add(trip(date(2026, 12, 2), odo: (130, 140), purpose: .privat, vehicle: id))
        let gaps = InboxState(store: store, open: store.openTrips, now: now)
        XCTAssertEqual(gaps.kind, .gaps)
        XCTAssertEqual(gaps.gap?.km, 10)
        store.add(trip(date(2026, 12, 2, 11), odo: (140, 150), purpose: .business, to: "Kunde", vehicle: id))
        XCTAssertEqual(InboxState(store: store, open: store.openTrips, now: now).kind, .incomplete)
        store.startRecording(odoStart: 150, now: now)
        XCTAssertEqual(InboxState(store: store, open: store.openTrips, now: now).kind, .running)
    }

    /// Farbe erst, wenn keine Pflichtangabe mehr fehlt.
    func testIncompleteTripStaysYellow() {
        var business = trip(date(2026, 12, 1), odo: (100, 120), purpose: .business, to: "Kunde")
        XCTAssertEqual(RoadKind(business), .open)
        business.reason = "Termin"
        business.partner = "Kunde GmbH"
        XCTAssertEqual(RoadKind(business), .booked(.business))
        XCTAssertEqual(RoadKind(trip(date(2026, 12, 1), odo: (1, 2), purpose: .privat)), .booked(.privat))
        XCTAssertEqual(RoadKind(trip(date(2026, 12, 1), odo: (1, 2))), .open)
    }

    func testNeighboursOnTheRoad() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 2), odo: (130, 140), purpose: .privat)
        let first = Rules.roadAround(a, in: [b, a])
        XCTAssertNil(first.before)
        XCTAssertEqual(first.after, .hole)
        XCTAssertNil(first.beforeKm)
        XCTAssertEqual(first.afterKm, 10)
        let last = Rules.roadAround(b, in: [b, a])
        XCTAssertEqual(last.before, .hole)
        XCTAssertEqual(last.after, .ahead)
        let gap = Rules.roadAround(gapFrom: 120, to: 130, in: [b, a], vehicleID: "v1")
        XCTAssertEqual(gap.before, .booked(.commute))
        XCTAssertEqual(gap.after, .booked(.privat))
        // Nur abgelesen, noch keine Fahrt danach.
        let end = Rules.roadAround(gapFrom: 140, to: 155, in: [b, a], vehicleID: "v1")
        XCTAssertEqual(end.before, .booked(.privat))
        XCTAssertEqual(end.after, .ahead)
        XCTAssertEqual(end.beforeKm, 10)
        XCTAssertNil(end.afterKm)
    }

    func testGapHintNamesNeighboursAndTimeWindow() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute, to: "Zuhause")
        let b = trip(date(2026, 12, 3), odo: (130, 140))
        let hint = Rules.gapHint(from: 120, to: 130, trips: [b, a], vehicleID: "v1", activeID: "v1")
        XCTAssertEqual(hint, GapHint(vehicleID: "v1", start: "Zuhause", end: "A", after: a.end, before: b.start))
        let open = Rules.gapHint(from: 140, to: 150, trips: [b, a], vehicleID: "v1", activeID: "v1")
        XCTAssertEqual(open.after, b.end)
        XCTAssertNil(open.before)
    }

    /// Eine eingetragene Fahrt hat im Band sofort ihre Farbe, auch solange „Rückgängig“ noch möglich ist.
    @MainActor
    func testBookedTripKeepsItsColourWhileUndoIsPossible() {
        let store = makeStore("road")
        let id = store.activeVehicleID
        let a = trip(date(2026, 12, 1), odo: (100, 120), vehicle: id)
        let b = trip(date(2026, 12, 2), odo: (120, 130), vehicle: id)
        store.add(a, now: date(2026, 12, 2))
        store.add(b, now: date(2026, 12, 2, 12))
        XCTAssertEqual(Rules.roadAround(b, in: store.roadTrips).before, .open)
        store.stageClassify(a, as: .privat, now: date(2026, 12, 3))
        XCTAssertEqual(Rules.roadAround(b, in: store.roadTrips).before, .booked(.privat))
        XCTAssertEqual(Rules.roadAround(b, in: store.trips).before, .open, "Im Buch steht sie erst nach der Frist")
        store.undoPending()
        XCTAssertEqual(Rules.roadAround(b, in: store.roadTrips).before, .open)
        store.stageClassify(a, as: .privat, now: date(2026, 12, 3))
        store.commitPending(now: date(2026, 12, 3))
        XCTAssertEqual(Rules.roadAround(b, in: store.roadTrips).before, .booked(.privat))
    }

    func testTripBeforeStopsAtAGap() {
        let a = trip(date(2026, 12, 1), odo: (100, 120))
        let b = trip(date(2026, 12, 2), odo: (120, 130))
        let c = trip(date(2026, 12, 3), odo: (140, 150))
        XCTAssertNil(Rules.tripBefore(a, in: [c, b, a]))
        XCTAssertEqual(Rules.tripBefore(b, in: [c, b, a])?.id, a.id)
        XCTAssertNil(Rules.tripBefore(c, in: [c, b, a]), "Dazwischen fehlen Kilometer")
    }

    /// Kette der Kilometerstände: gemeinsamer Stand einmal, an einer Lücke beide.
    func testChainShowsEveryStandOnce() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 2), odo: (120, 150))
        let c = trip(date(2026, 12, 3), odo: (163, 170), purpose: .privat)
        let gaps = Rules.gaps([a, b, c], vehicleID: "v1")
        XCTAssertEqual(Rules.chain(Rules.column([c, b, a], gaps: gaps)),
                       [.stand(170), .step(.trip(c)), .stand(163), .step(.gap(gaps[0])), .stand(150), .step(.trip(b)),
                        .stand(120), .step(.trip(a)), .stand(100)])
        let unknown = trip(date(2026, 12, 4))
        XCTAssertEqual(Rules.chain([.trip(unknown), .trip(a)]),
                       [.stand(nil), .step(.trip(unknown)), .stand(120), .step(.trip(a)), .stand(100)])
        let clash = trip(date(2026, 12, 2), odo: (118, 130))
        XCTAssertEqual(Rules.chain([.trip(clash), .trip(a)]),
                       [.stand(130), .step(.trip(clash)), .stand(118), .stand(120), .step(.trip(a)), .stand(100)])
        XCTAssertTrue(Rules.chain([]).isEmpty)
    }

    /// „Fahrten“ nach Tagen: Datum einmal, Summe ohne Lücke und ohne Gelöschtes; die Kette selbst bleibt unverändert.
    func testDayHeadsStandAtTheMarkBeforeEachDay() {
        let a = trip(date(2026, 12, 1), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 2), odo: (120, 150))
        let c = trip(date(2026, 12, 2, 15), odo: (163, 170), purpose: .privat)
        var gone = trip(date(2026, 12, 2, 18), odo: (170, 180), purpose: .privat)
        let gaps = Rules.gaps([a, b, c], vehicleID: "v1")
        let heads = Rules.dayHeads(Rules.chain(Rules.column([c, b, a], gaps: gaps)), calendar: cal)
        XCTAssertEqual(heads, [0: DayHead(date: c.start, km: 37, count: 2), 6: DayHead(date: a.start, km: 20, count: 1)])
        gone.deleted = true
        let deleted = Rules.dayHeads(Rules.chain([.trip(gone), .trip(c)]), calendar: cal)
        XCTAssertEqual(deleted.values.first?.km, 7)
        XCTAssertEqual(deleted.values.first?.count, 1)
        XCTAssertEqual(deleted.count, 1)
        XCTAssertTrue(Rules.dayHeads([]).isEmpty)
    }

    func testLatestStandKnowsItsDate() {
        let a = trip(date(2026, 12, 1), odo: (100, 120))
        let read = OdometerReading(vehicleID: "v1", time: date(2026, 12, 5).timeIntervalSince1970, value: 120)
        XCTAssertNil(Rules.latestStand(trips: [], readings: [], vehicleID: "v1"))
        XCTAssertEqual(Rules.latestStand(trips: [a], readings: [], vehicleID: "v1")?.time, a.endTime)
        XCTAssertEqual(Rules.latestStand(trips: [a], readings: [read], vehicleID: "v1")?.time, read.time)
        XCTAssertEqual(Rules.latestStand(trips: [a], readings: [read], vehicleID: "v1")?.value, 120)
    }

    /// In Feldern steht der Stand so wie überall sonst, beim Tippen ohne Punkt.
    func testStandInFieldsIsGroupedWhenNotTyping() {
        XCTAssertEqual(OdoText.shown(84_333, grouped: true), 84_333.0.odo)
        XCTAssertEqual(OdoText.shown(84_333, grouped: false), "84333")
        XCTAssertEqual(OdoText.shown(nil, grouped: true), "")
        XCTAssertEqual(OdoText.value(OdoText.shown(84_333, grouped: true)), 84_333)
    }

    func testReportRowsAreWeeksThenMonths() {
        let a = trip(date(2026, 12, 3), odo: (100, 120), purpose: .commute)
        let b = trip(date(2026, 12, 8), odo: (120, 130), purpose: .privat)
        let c = trip(date(2026, 12, 9), odo: (135, 145), purpose: .commute)
        let list = [c, b, a]
        let gaps = Rules.gaps(list, vehicleID: "v1")
        let month = ReportBuilder.month(containing: date(2026, 12, 20), calendar: cal).interval
        let weeks = Rules.roadRows(list, gaps: gaps, in: month, calendar: cal)
        XCTAssertEqual(weeks.map(\.km), [20, 25])
        XCTAssertEqual(weeks.first?.first, month.start, "Die erste Woche beginnt nicht vor dem Monat")
        XCTAssertEqual(weeks.last?.parts.map(\.kind), [.booked(.privat), .hole, .booked(.commute)])
        let year = ReportBuilder.year(containing: date(2026, 12, 20), calendar: cal).interval
        let months = Rules.roadRows(list, gaps: gaps, in: year, calendar: cal)
        XCTAssertEqual(months.count, 1)
        XCTAssertEqual(months.first?.isMonth, true)
        XCTAssertEqual(months.first?.parts, [RoadPart(kind: .booked(.commute), km: 30), RoadPart(kind: .booked(.privat), km: 10),
                                             RoadPart(kind: .hole, km: 5)])
    }

    func testReportOffersMonthsSinceFirstEntry() {
        let now = date(2026, 12, 20)
        XCTAssertEqual(ReportChoice.months(since: nil, now: now, calendar: cal), [0])
        XCTAssertEqual(ReportChoice.months(since: date(2026, 12, 3), now: now, calendar: cal), [0])
        XCTAssertEqual(ReportChoice.months(since: date(2026, 11, 30), now: now, calendar: cal), [1, 0])
        XCTAssertEqual(ReportChoice.months(since: date(2025, 1, 1), now: now, calendar: cal), [2, 1, 0])
    }

    func testDueLineNamesOnlyTripsOfTheNextDeadline() throws {
        let open = [trip(date(2026, 12, 16)), trip(date(2026, 12, 16, 14)), trip(date(2026, 12, 18))]
        XCTAssertEqual(Rules.nextDue(open).count, 2)
        let line = try XCTUnwrap(DueText.line(open, now: date(2026, 12, 17)))
        XCTAssertTrue(line.contains("2") && line.contains("16"), line)
        XCTAssertNil(DueText.line([], now: date(2026, 12, 17)))
    }

    func testEarlierTripIsTheLatestToTheSamePlace() {
        let old = trip(date(2026, 11, 1), purpose: .business, to: "Kunde")
        let recent = trip(date(2026, 12, 3), purpose: .business, to: "kunde ")
        let open = trip(date(2026, 12, 9), to: "Kunde")
        XCTAssertEqual(Rules.earlierTrip(for: open, history: [open, recent, old])?.id, recent.id)
        XCTAssertNil(Rules.earlierTrip(for: trip(date(2026, 12, 9)), history: [old]))
    }

    @MainActor
    func testRoadPiecesStayReadable() {
        // Alle Stücke sind gleich breit; nur die Höhe zeigt die Kilometer.
        XCTAssertEqual(RoadStrip.blockHeight(km: 26, in: 104), 104, accuracy: 0.01)
        XCTAssertEqual(RoadStrip.blockHeight(km: 13, in: 104), 52, accuracy: 0.01)
        XCTAssertEqual(RoadStrip.blockHeight(km: 1_000, in: 104), 104)
        XCTAssertLessThan(RoadStrip.blockHeight(km: 7, in: 104), RoadStrip.blockHeight(km: 24, in: 104))
        XCTAssertGreaterThanOrEqual(RoadStrip.blockHeight(km: 0.5, in: 60), 36)
        let unknown = RoadStrip.blockHeight(km: nil, in: 104)
        XCTAssertGreaterThan(unknown, RoadStrip.lowest(in: 104))
        XCTAssertLessThan(unknown, 104)
    }

    /// Die Stücke in „Fahrten“ stehen im selben Verhältnis wie ihre Kilometer.
    @MainActor
    func testTripPiecesAreToScale() {
        let usual = TripsView.scale(longest: 24)
        XCTAssertEqual(usual, 3.2)
        let six = TripsView.height(km: 6, scale: usual)
        XCTAssertEqual(TripsView.height(km: 12, scale: usual), six * 2, accuracy: 0.01)
        XCTAssertEqual(TripsView.height(km: 24, scale: usual), six * 4, accuracy: 0.01)
        // Eine lange Fahrt macht den Maßstab kleiner, das Verhältnis bleibt.
        let long = TripsView.scale(longest: 80)
        XCTAssertEqual(TripsView.height(km: 80, scale: long), 96, accuracy: 0.01)
        XCTAssertEqual(TripsView.height(km: 40, scale: long), 48, accuracy: 0.01)
        // Grenzen: sehr kurz und sehr lang.
        XCTAssertEqual(TripsView.height(km: 0.5, scale: usual), 10)
        XCTAssertEqual(TripsView.height(km: 900, scale: TripsView.scale(longest: 900)), 96)
        XCTAssertGreaterThan(TripsView.height(km: 13, scale: TripsView.scale(longest: 900)), 10)
        XCTAssertEqual(TripsView.scale(longest: 0), 3.2)
    }

    /// Monatsbild: gleich lange Reihen, nichts geht verloren, geteilte Fahrten sind markiert.
    func testWallIsClosedAndKeepsEveryKilometre() {
        let parts = [RoadPart(kind: .booked(.commute), km: 10), RoadPart(kind: .booked(.business), km: 20),
                     RoadPart(kind: .booked(.privat), km: 10)]
        let wall = Rules.wall(parts, rows: 2)
        XCTAssertEqual(wall, [[WallPiece(kind: .booked(.commute), km: 10), WallPiece(kind: .booked(.business), km: 10, goesOn: true)],
                              [WallPiece(kind: .booked(.business), km: 10, continued: true), WallPiece(kind: .booked(.privat), km: 10)]])
        let uneven = (1...13).map { RoadPart(kind: .booked(.commute), km: Double($0) + 0.3) }
        let rows = Rules.wall(uneven, rows: 4)
        let total: Double = uneven.reduce(0) { $0 + $1.km }
        XCTAssertEqual(rows.count, 4)
        for row in rows { XCTAssertEqual(row.reduce(0) { $0 + $1.km }, total / 4, accuracy: 0.1) }
        XCTAssertEqual(Rules.wall(parts, rows: 1).first?.count, 3)
        XCTAssertTrue(Rules.wall([], rows: 3).isEmpty)
    }

    func testBookMonthIsTheLastOneWithTrips() throws {
        let november = trip(date(2026, 11, 28), odo: (100, 120), purpose: .privat)
        let december = trip(date(2026, 12, 2), odo: (120, 150), purpose: .commute)
        let now = date(2026, 12, 20)
        let full = try XCTUnwrap(Rules.bookMonth([december, november], vehicleID: "v1", now: now, calendar: cal))
        XCTAssertEqual([full.km, Double(full.back)], [30, 0])
        XCTAssertTrue(full.isSeamless)
        // Im neuen Monat noch nicht gefahren: der abgeschlossene bleibt stehen.
        let past = try XCTUnwrap(Rules.bookMonth([november], vehicleID: "v1", now: now, calendar: cal))
        XCTAssertEqual([past.km, Double(past.back)], [20, 1])
        // Lücke oder offene Fahrt: nicht lückenlos.
        let later = trip(date(2026, 12, 5), odo: (160, 170), purpose: .privat)
        XCTAssertEqual(Rules.bookMonth([later, december], vehicleID: "v1", now: now, calendar: cal)?.isSeamless, false)
        let open = trip(date(2026, 12, 5), odo: (150, 170))
        XCTAssertEqual(Rules.bookMonth([open, december], vehicleID: "v1", now: now, calendar: cal)?.isSeamless, false)
        XCTAssertNil(Rules.bookMonth([], vehicleID: "v1", now: now, calendar: cal))
    }

    /// „Alle … eintragen“ schreibt, was zu sehen ist: Eine selbst gewählte Fahrtart geht vor dem Vorschlag.
    @MainActor
    func testConfirmAllKeepsChosenPurpose() throws {
        let store = makeStore("chosen")
        let id = store.activeVehicleID
        let a = trip(date(2026, 12, 1), odo: (100, 120), vehicle: id)
        let b = trip(date(2026, 12, 2), odo: (120, 130), vehicle: id)
        store.add(a, now: date(2026, 12, 2))
        store.add(b, now: date(2026, 12, 2, 12))
        let now = date(2026, 12, 3)
        XCTAssertEqual(store.stageConfirmAll(chosen: [a.id: .privat, b.id: .commute], now: now).staged, 2)
        store.commitPending(now: now)
        XCTAssertEqual(store.trips.first { $0.id == a.id }?.purpose, .privat)
        XCTAssertEqual(store.trips.first { $0.id == b.id }?.purpose, .commute)
    }

    @MainActor
    func testDeadlineStandsOutOnlyWhenItIsNear() {
        let store = makeStore("pressing")
        store.add(trip(date(2026, 12, 1), odo: (100, 120), vehicle: store.activeVehicleID), now: date(2026, 12, 1, 12))
        XCTAssertFalse(InboxState(store: store, open: store.openTrips, now: date(2026, 12, 2)).isPressing)
        XCTAssertTrue(InboxState(store: store, open: store.openTrips, now: date(2026, 12, 7)).isPressing)
    }

    #if DEBUG
    /// Die Beispieldaten der Bildschirmfotos ergeben überall dieselben Summen.
    @MainActor
    func testDemoDataAddsUp() {
        let trips = DemoData.trips(vehicleID: "v1", complete: false)
        let gaps = Rules.gaps(trips, vehicleID: "v1")
        let sum = RoadSum(trips, gaps: gaps)
        XCTAssertEqual(trips.count, 12)
        XCTAssertEqual(sum.booked, [.business: 90, .commute: 39, .privat: 12])
        XCTAssertEqual([sum.inBook, sum.open, sum.missing, sum.driven], [141, 61, 13, 215])
        let full = DemoData.trips(vehicleID: "v1", complete: true)
        XCTAssertTrue(Rules.gaps(full, vehicleID: "v1").isEmpty)
        XCTAssertEqual(RoadSum(full, gaps: []).inBook, 215)
    }
    #endif

    func testFinePrintNamesPriceAndChargeDay() {
        let trial = PlusPlan.finePrint(priceLine: "44,99", trialDays: 7, now: date(2026, 12, 20), calendar: cal)
        XCTAssertTrue(trial.contains("44,99") && trial.contains("27"), trial)
        XCTAssertFalse(PlusPlan.finePrint(priceLine: "5,99", trialDays: 0).contains("24"))
    }

    func testSetupChoiceBecomesWorkHours() {
        XCTAssertEqual(AppRecipe.workHours("office"), WorkHours())
        XCTAssertFalse(AppRecipe.workHours("none").enabled)
        XCTAssertTrue(AppRecipe.workHours("long").weekdays.contains(7))
    }

    // MARK: Nachprüfung 27.12.2026, M1 bis M4: Keine gefahrene Strecke geht still verloren

    /// Erkennung, wie die App sie einstellt.
    private func patient(motion: Bool = true) -> DriveDetector {
        var settings = DriveDetector.Settings()
        settings.motionAvailable = motion
        settings.waitInCar = DriveDetector.waitInCar
        return DriveDetector(settings: settings)
    }

    /// Alle Fahrten, die beim Einspeisen zu Ende gingen.
    private func ends(_ detector: inout DriveDetector, _ samples: [DriveSample]) -> [DetectedDrive] {
        samples.compactMap { detector.feed($0) }
    }

    /// Fahrt mit Tempo `speed`, alle 10 Sekunden ein Punkt.
    private func ride(from start: Double, to end: Double, north: Double, speed: Double) -> [DriveSample] {
        stride(from: start, through: end, by: 10).map { t in
            .location(geo(t, north + (t - start) * speed, speed: speed))
        }
    }

    func testTunnelOfFourMinutesKeepsOneTripAndAllKilometres() throws {
        // 100 km/h: 15 Minuten, 4 Minuten ohne Empfang, 21 Minuten.
        let v = 100 / 3.6
        for motion in [true, false] {
            var d = patient(motion: motion)
            var ended = motion ? ends(&d, [.motion(time: t0, automotive: true)]) : []
            ended += ends(&d, ride(from: 0, to: 900, north: 0, speed: v))
            // Der Zeitgeber der App prüft auch im Tunnel.
            for t in stride(from: 920.0, through: 1130, by: 20) { XCTAssertNil(d.check(now: t0 + t)) }
            ended += ends(&d, ride(from: 1140, to: 2400, north: 1140 * v, speed: v))
            XCTAssertTrue(ended.isEmpty, "Tunnel teilt die Fahrt nicht")
            let drive = try XCTUnwrap(d.finish())
            XCTAssertEqual(drive.km, 2400 * v / 1000, accuracy: 0.2)
            XCTAssertEqual(try XCTUnwrap(drive.bridgedMeters) / 1000, 240 * v / 1000, accuracy: 0.1)
            let saved = AutoTripRules.trip(for: drive, vehicleID: "v1", from: "A", to: "B")
            XCTAssertEqual(try XCTUnwrap(saved.bridgedKm), 6.7, accuracy: 0.1, "ohne Empfang bleibt vermerkt")
        }
    }

    func testShortTunnelStaysOneTrip() throws {
        let v = 100 / 3.6
        var d = patient()
        var ended = ends(&d, [.motion(time: t0, automotive: true)])
        ended += ends(&d, ride(from: 0, to: 600, north: 0, speed: v))
        ended += ends(&d, ride(from: 720, to: 1200, north: 720 * v, speed: v))
        XCTAssertTrue(ended.isEmpty)
        XCTAssertEqual(try XCTUnwrap(d.finish()).km, 1200 * v / 1000, accuracy: 0.1)
    }

    func testTrafficJamDoesNotSplitWhileInCar() throws {
        var d = patient()
        var ended = ends(&d, [.motion(time: t0, automotive: true)])
        ended += ends(&d, driving(from: 0, to: 600, startNorth: 0))
        ended += ends(&d, standing(from: 610, to: 850, at: 9000))
        ended += ends(&d, driving(from: 860, to: 1460, startNorth: 9000))
        XCTAssertTrue(ended.isEmpty, "Vier Minuten Stau teilen die Fahrt nicht")
        XCTAssertEqual(try XCTUnwrap(d.finish()).km, 18, accuracy: 0.2)
    }

    func testFuelStopWithGettingOutGivesTwoTripsAndLosesNothing() throws {
        var d = patient()
        var ended = ends(&d, [.motion(time: t0, automotive: true)])
        ended += ends(&d, driving(from: 0, to: 600, startNorth: 0))
        ended += ends(&d, [.motion(time: t0 + 620, automotive: false)])
        ended += ends(&d, standing(from: 630, to: 900, at: 9000))
        ended += ends(&d, [.motion(time: t0 + 905, automotive: true)])
        ended += ends(&d, driving(from: 910, to: 1510, startNorth: 9000))
        XCTAssertEqual(ended.count, 1)
        let second = try XCTUnwrap(d.finish())
        XCTAssertEqual(ended[0].km + second.km, 18, accuracy: 0.3)
        XCTAssertNil(second.unseenMeters, "Es ging dort weiter, wo die erste Fahrt endete")
    }

    func testVeryLongSilenceIsSuggestedNotInvented() throws {
        let v = 100 / 3.6
        var d = patient()
        var ended = ends(&d, [.motion(time: t0, automotive: true)])
        ended += ends(&d, ride(from: 0, to: 600, north: 0, speed: v))
        ended += ends(&d, ride(from: 1800, to: 2400, north: 1800 * v, speed: v))
        XCTAssertEqual(ended.count, 1, "Nach 15 Minuten ohne Punkt ist die Fahrt zu Ende")
        let second = try XCTUnwrap(d.finish())
        XCTAssertEqual(second.km, 600 * v / 1000, accuracy: 0.2, "Die Lücke zählt nicht mit")
        let saved = AutoTripRules.trip(for: second, vehicleID: "v1", from: "A", to: "B")
        XCTAssertEqual(try XCTUnwrap(saved.unseenKm), 1200 * v / 1000, accuracy: 0.2, "aber sie wird genannt")
    }

    func testAppEndInTunnelKeepsTheTrip() throws {
        let v = 100 / 3.6
        var d = patient()
        _ = run(&d, [.motion(time: t0, automotive: true)])
        _ = run(&d, ride(from: 0, to: 600, north: 0, speed: v))
        var again = try JSONDecoder().decode(DriveDetector.self, from: JSONEncoder().encode(d))
        XCTAssertTrue(ends(&again, ride(from: 840, to: 1200, north: 840 * v, speed: v)).isEmpty)
        XCTAssertEqual(try XCTUnwrap(again.finish()).km, 1200 * v / 1000, accuracy: 0.2)
    }

    @MainActor
    func testDetectedTripsStayDuringForgottenRecording() throws {
        let store = makeStore("forgotten")
        store.startRecording(odoStart: 100, now: date(2026, 12, 1, 9))
        func drive(_ from: Date, km: Double) -> DetectedDrive {
            let t = from.timeIntervalSince1970 - t0
            return DetectedDrive(start: geo(t, 0, speed: 15), end: geo(t + 1200, km * 1000, speed: 15), meters: km * 1000)
        }
        let first = drive(date(2026, 12, 1, 10), km: 12)
        let second = drive(date(2026, 12, 2, 8), km: 20)
        for item in [first, second] {
            guard case .added = store.addDetected(item, from: "A", to: "B", now: date(2026, 12, 2, 9)) else { return XCTFail() }
        }
        XCTAssertEqual(store.openTrips.compactMap(\.gpsKm).sorted(), [12, 20])
        // Nach einem Absturz noch einmal gemeldet: kein Doppel, auch nicht nach dem Löschen.
        XCTAssertEqual(store.addDetected(first, from: "A", to: "B"), .known)
        store.delete(store.openTrips[0], reason: "doppelt")
        XCTAssertEqual(store.addDetected(first, from: "A", to: "B"), .known)
        store.cancelRecording()
        XCTAssertEqual(store.trips.count, 2)
    }

    @MainActor
    func testDetectedTripOverlappingARecordedOneIsMarked() throws {
        let store = makeStore("overlap")
        let id = store.activeVehicleID
        store.add(trip(date(2026, 12, 1, 9), minutes: 60, odo: (100, 170), purpose: .business, vehicle: id))
        let t = date(2026, 12, 1, 9).timeIntervalSince1970 - t0
        let drive = DetectedDrive(start: geo(t + 60, 0, speed: 15), end: geo(t + 3000, 20_000, speed: 15), meters: 20_000)
        guard case .added(let added) = store.addDetected(drive, from: "A", to: "B") else { return XCTFail() }
        XCTAssertEqual(Rules.overlapping(store.trips, vehicleID: id).count, 2)
        XCTAssertTrue(Rules.overlapping(store.trips, vehicleID: id).contains(added.id))
        let recorded = try XCTUnwrap(store.trips.first { $0.id != added.id })
        let found = try XCTUnwrap(Rules.kmDeviation(recorded, trips: store.trips))
        XCTAssertEqual([found.odo, found.measured], [70, 20])
        // Direkt aneinander ist keine Überschneidung.
        let a = trip(date(2026, 12, 3, 9), minutes: 20)
        let b = trip(date(2026, 12, 3, 9).addingTimeInterval(1200), minutes: 20)
        XCTAssertTrue(Rules.overlapping([a, b], vehicleID: "v1").isEmpty)
    }

    @MainActor
    func testStartReadingCanBeCorrectedWhenEnding() throws {
        let store = makeStore("start")
        let id = store.activeVehicleID
        store.add(trip(date(2026, 12, 1), odo: (80, 100), purpose: .privat, vehicle: id))
        store.startRecording(odoStart: 100, now: date(2026, 12, 2))
        XCTAssertTrue(store.stopRecording(odoStart: 150, odoEnd: 170, to: "Kunde", now: date(2026, 12, 2, 10)))
        XCTAssertEqual(store.openTrips.first?.distance, 20)
        XCTAssertEqual(Rules.gaps(store.trips, readings: store.readings, vehicleID: id).map(\.km), [50])
    }

    func testOdometerFarFromMeasuredDistanceIsNoticed() {
        var t = trip(date(2026, 12, 1), odo: (100, 170))
        t.gpsKm = 20
        XCTAssertNotNil(Rules.kmDeviation(t))
        t.odoStart = 150
        XCTAssertNil(Rules.kmDeviation(t))
        t.gpsKm = 17
        XCTAssertNil(Rules.kmDeviation(t), "3 km Unterschied sind üblich")
    }

    @MainActor
    func testLosingAccessWhileDrivingKeepsTheDistance() throws {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        var d = patient()
        _ = run(&d, [.motion(time: t0, automotive: true)])
        _ = run(&d, ride(from: 0, to: 1000, north: 0, speed: 20))
        defaults.set(true, forKey: "wb.auto.on")
        defaults.set(true, forKey: "wb.auto.access")
        defaults.set(try JSONEncoder().encode(d), forKey: "wb.auto.detector")
        // Ohne Standort-Erlaubnis (Testgerät): Die Erkennung hört sofort auf.
        let tracker = AutoTracker(store: makeStore("lost", defaults: defaults), defaults: defaults)
        XCTAssertFalse(tracker.isOn)
        let data = try XCTUnwrap(defaults.data(forKey: "wb.auto.unsaved"))
        let waiting = try JSONDecoder().decode([DetectedDrive].self, from: data)
        XCTAssertEqual(waiting.map { $0.km.rounded() }, [20])
        XCTAssertNil(defaults.data(forKey: "wb.auto.detector"))
    }

    // MARK: M5 bis M7: Bericht

    /// Beispiel der Nachprüfung: abgelesen 1.000 und 1.200, gefahren 1.050 bis 1.080.
    private var edge: (trip: Trip, readings: [OdometerReading]) {
        (trip(date(2026, 12, 10), odo: (1050, 1080), purpose: .privat),
         [OdometerReading(vehicleID: "v1", time: date(2026, 12, 1).timeIntervalSince1970, value: 1000),
          OdometerReading(vehicleID: "v1", time: date(2026, 12, 31).timeIntervalSince1970, value: 1200)])
    }

    func testReadingsOpenGapsAtBothEnds() throws {
        let (t, readings) = edge
        let gaps = Rules.gaps([t], readings: readings, vehicleID: "v1")
        XCTAssertEqual(gaps.map(\.km), [50, 120])
        XCTAssertEqual(gaps.map(\.beforeTripID), [t.id, nil])
        XCTAssertEqual(Rules.road([t], readings: readings, vehicleID: "v1"), [.gap(gaps[0]), .trip(t), .gap(gaps[1])])
        XCTAssertEqual(Rules.column([t], gaps: gaps), [.gap(gaps[1]), .trip(t), .gap(gaps[0])])
        let month = try XCTUnwrap(Rules.bookMonth([t], readings: readings, vehicleID: "v1", now: date(2026, 12, 31, 12), calendar: cal))
        XCTAssertFalse(month.isSeamless)
        XCTAssertEqual(month.parts.filter { $0.kind == .hole }.count, 2)
        let hint = Rules.gapHint(from: 1080, to: 1200, trips: [t], readings: readings, vehicleID: "v1", activeID: "v1")
        XCTAssertEqual(hint.after, t.end)
        XCTAssertEqual(hint.before, date(2026, 12, 31))
        // Ein Stand mitten in der Fahrt ist keine Lücke, zwei Stände nacheinander sind zwei.
        let inside = OdometerReading(vehicleID: "v1", time: t.startTime + 60, value: 1060)
        let between = OdometerReading(vehicleID: "v1", time: date(2026, 12, 20).timeIntervalSince1970, value: 1100)
        XCTAssertEqual(Rules.gaps([t], readings: readings + [inside, between], vehicleID: "v1").map(\.km), [50, 20, 100])
    }

    func testReportFactsAddUpToTheOdometer() {
        let (t, readings) = edge
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let facts = ReportFacts([t], readings: readings, vehicle: vehicle, in: period.interval)
        XCTAssertEqual([facts.sum.inBook, facts.sum.missing, facts.sum.driven], [30, 170, 200])
        XCTAssertEqual(facts.check.gaps, 2)
        let range = Rules.odoRange([t], readings: readings, vehicleID: "v1", in: period.interval)
        XCTAssertEqual((range.end ?? 0) - (range.start ?? 0), facts.sum.driven)
        let head = ReportBuilder.summary(facts, vehicle: vehicle, period: period, range: range)
        XCTAssertTrue(head.contains { $0.0 == T("report.missingKm") && $0.1 == 170.0.km + " km (2)" })
    }

    func testAppAndPdfNameTheSameKilometres() {
        // Vollständig 30 km, ohne Partner 20 km.
        var a = trip(date(2026, 12, 1), odo: (100, 130), purpose: .business, to: "Kunde")
        a.reason = "Termin"
        a.partner = "Firma"
        let b = trip(date(2026, 12, 2), odo: (130, 150), purpose: .business, to: "Kunde")
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "")
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let facts = ReportFacts([a, b], readings: [], vehicle: vehicle, in: period.interval)
        XCTAssertEqual(facts.sum, RoadSum([a, b], gaps: []))
        let head = ReportBuilder.summary(facts, vehicle: vehicle, period: period, range: (100, 150))
        func value(_ key: String) -> String? { head.first { $0.0 == T(key) }?.1 }
        XCTAssertEqual(value("purpose.business"), 30.0.km + " km")
        XCTAssertEqual(value("report.incomplete"), 20.0.km + " km (1)")
        XCTAssertEqual(value("report.drivenAll"), 50.0.km + " km")
        XCTAssertTrue(value("report.vehicle")?.contains(T("report.plate.missing")) ?? false)
        XCTAssertTrue(facts.check.plateMissing)
    }

    func testContradictingReadingsAreAPointOnTheList() throws {
        let a = trip(date(2026, 12, 1), odo: (100, 150), purpose: .privat)
        let b = trip(date(2026, 12, 2), odo: (130, 160), purpose: .privat)
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let facts = ReportFacts([a, b], readings: [], vehicle: vehicle, in: period.interval)
        XCTAssertEqual([facts.check.conflicts, facts.check.count], [1, 1])
        XCTAssertFalse(facts.check.isEmpty)
        XCTAssertEqual(Rules.bookMonth([a, b], vehicleID: "v1", now: date(2026, 12, 20), calendar: cal)?.isSeamless, false)
        // Ein abgelesener Stand unter dem Ende der Fahrt davor.
        let low = OdometerReading(vehicleID: "v1", time: date(2026, 12, 3).timeIntervalSince1970, value: 120)
        let read = ReportFacts([a], readings: [low], vehicle: vehicle, in: period.interval)
        XCTAssertEqual(read.check.conflicts, 1)
        XCTAssertEqual(read.readingConflicts, [low])
    }

    func testGermanTableOpensRightInExcel() {
        var a = trip(date(2026, 12, 1), minutes: 30, odo: (100, 120), purpose: .business, to: "Kunde")
        a.classifiedTime = date(2026, 12, 20).timeIntervalSince1970
        var b = trip(date(2026, 12, 2), minutes: 30, purpose: .privat)
        b.gpsKm = 23.4
        let c = trip(date(2026, 12, 3), odo: (160, 170), purpose: .commute)
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let facts = ReportFacts([a, b, c], readings: [], vehicle: vehicle, in: period.interval)
        let zone = TimeZone(identifier: "Europe/Berlin")!
        let german = ReportBuilder.csv(facts: facts, vehicle: vehicle, style: .style(for: "de"), timeZone: zone).components(separatedBy: "\n")
        XCTAssertEqual(german.count, 5, "Kopf, drei Fahrten, eine Lücke")
        XCTAssertTrue(german[0].hasPrefix(T("report.col.date") + ";" + T("field.start") + ";"))
        XCTAssertTrue(german[1].hasPrefix("01.12.2026;09:00;01.12.2026;09:30;Europe/Berlin;Kombi · BI-X 1;"), german[1])
        XCTAssertTrue(german[1].contains(";20,0;" + T("purpose.business") + ";") && german[1].contains(T("report.late")))
        XCTAssertTrue(german[2].contains(";23,4;") && !german[2].contains("23.4"))
        XCTAssertTrue(german[3].contains(";120;160;16,6;" + T("csv.gap") + ";"), "40 km, davon 23,4 in der Fahrt ohne Tachostand: " + german[3])
        let columns = Set(german.map { $0.components(separatedBy: ";").count })
        XCTAssertEqual(columns, [ReportBuilder.tableColumns.count])
        let english = ReportBuilder.csv(facts: facts, vehicle: vehicle, style: .style(for: "en"), timeZone: zone)
        XCTAssertTrue(english.contains(",23.4,") && english.contains("2026-12-01,09:00"))
        XCTAssertEqual(["fr", "es", "it", "pt", "nl", "pl"].map { ReportBuilder.TableStyle.style(for: $0).date },
                       ["dd/MM/yyyy", "dd/MM/yyyy", "dd/MM/yyyy", "dd/MM/yyyy", "dd-MM-yyyy", "dd.MM.yyyy"])
    }

    // MARK: M8 bis M10: Zusammenführen, Fahrzeugdaten, Sicherung

    func testMergeAddsRouteKilometres() {
        var a = trip(date(2026, 12, 7, 9), minutes: 20); a.routeKm = 20
        var b = trip(date(2026, 12, 7, 9).addingTimeInterval(21 * 60), minutes: 10); b.routeKm = 15
        XCTAssertEqual(Rules.merge(a, with: b).distance, 35)
        var c = trip(date(2026, 12, 7, 9).addingTimeInterval(21 * 60), minutes: 10); c.gpsKm = 15.4
        let withOdo = Rules.merge(trip(date(2026, 12, 7, 9), minutes: 20, odo: (100, 120)), with: c)
        XCTAssertEqual(withOdo.odoEnd, 135)
        XCTAssertTrue(withOdo.endIsEstimated)
    }

    @MainActor
    func testPrivateNeverBecomesBusinessByMerging() {
        let store = makeStore("merge")
        let id = store.activeVehicleID
        let business = trip(date(2026, 12, 7, 9), minutes: 20, odo: (100, 120), purpose: .business, to: "Kunde", vehicle: id)
        let privat = trip(date(2026, 12, 7, 9).addingTimeInterval(25 * 60), minutes: 20, odo: (120, 137), purpose: .privat, vehicle: id)
        store.add(business)
        store.add(privat)
        XCTAssertNil(Rules.mergeCandidate(after: business, in: [business, privat], readings: []))
        XCTAssertFalse(store.merge(business, with: privat))
        XCTAssertEqual(store.trips.filter { !$0.deleted }.count, 2)
        // Lücke zwischen beiden: nicht glätten.
        let later = trip(date(2026, 12, 7, 9).addingTimeInterval(25 * 60), minutes: 20, odo: (133, 150), purpose: .business, vehicle: id)
        XCTAssertNil(Rules.mergeCandidate(after: business, in: [business, later], readings: []))
        XCTAssertFalse(Rules.canMerge(business, with: later, readings: []))
    }

    func testMergeKeepsBothReasonsAndPartners() {
        var a = trip(date(2026, 12, 7, 9), minutes: 20, purpose: .business, to: "X"); a.reason = "Termin"; a.partner = "Firma X"
        var b = trip(date(2026, 12, 7, 9).addingTimeInterval(1260), minutes: 20, purpose: .business, to: "Y"); b.reason = "termin"; b.partner = "Firma Y"
        let m = Rules.merge(a, with: b)
        XCTAssertEqual(m.reason, "Termin")
        XCTAssertEqual(m.partner, "Firma X, Firma Y")
    }

    @MainActor
    func testPlateChangeStandsInTheLog() throws {
        let store = makeStore("plate")
        var vehicle = try XCTUnwrap(store.activeVehicle)
        vehicle.name = "Kombi"
        vehicle.plate = "BI-X 1"
        store.saveVehicle(vehicle, now: date(2026, 12, 1))
        XCTAssertTrue(store.chain.entries.isEmpty, "Vor dem ersten Eintrag gibt es nichts zu berichtigen")
        store.add(trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat, vehicle: vehicle.id), now: date(2026, 12, 1, 12))
        vehicle.plate = "BI-Y 2"
        XCTAssertTrue(store.saveVehicle(vehicle, now: date(2026, 12, 5)))
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        func rows() -> [[String]] {
            ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: vehicle.id, period: period)
        }
        XCTAssertEqual(rows().count, 1)
        XCTAssertTrue(rows()[0][2].contains("BI-X 1 → BI-Y 2"), rows()[0][2])
        XCTAssertEqual(rows()[0][3], T("reason.vehicle"))
        // Unverändert gesichert: keine Zeile. Stilllegen und wieder nutzen: je eine.
        store.saveVehicle(vehicle)
        store.saveVehicle(Vehicle(id: "v2", name: "Zweiter", plate: "BI-Z 3"))
        store.removeVehicle(vehicle.id)
        store.reviveVehicle(vehicle.id)
        XCTAssertEqual(rows().count, 3)
        XCTAssertNil(store.chainProblem)
        XCTAssertEqual(store.trips.count, 1)
    }

    @MainActor
    func testRestoringABackupLeavesATrace() throws {
        let store = makeStore("trace")
        let id = store.activeVehicleID
        store.add(trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat, vehicle: id), now: date(2026, 12, 1, 12))
        let data = try XCTUnwrap(ReportBuilder.backup(store: store, now: date(2026, 12, 2)))
        let backup = try XCTUnwrap(ReportBuilder.readBackup(data))
        store.delete(store.trips[0], reason: "falsch", now: date(2026, 12, 3))
        let oldHash = store.headHash
        store.startRecording(odoStart: 120, now: date(2026, 12, 4))
        XCTAssertFalse(store.restore(backup), "Erst die laufende Fahrt beenden")
        XCTAssertEqual(store.lastError, T("backup.restore.running"))
        XCTAssertNotNil(store.running)
        XCTAssertEqual(store.headHash, oldHash)
        store.cancelRecording()
        XCTAssertTrue(store.restore(backup, now: date(2026, 12, 4)))
        let event = try XCTUnwrap(store.chain.entries.last.flatMap { ChangeLog.item($0)?.event })
        XCTAssertEqual(event, BookEvent(backupTime: date(2026, 12, 2).timeIntervalSince1970, replacedEntries: 2, replacedHash: oldHash))
        // Betrifft das ganze Buch: steht in jedem Bericht.
        for day in [date(2026, 11, 5), date(2026, 12, 5)] {
            let rows = ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: id,
                                                period: ReportBuilder.month(containing: day, calendar: cal))
            XCTAssertEqual(rows.count, 1)
            XCTAssertTrue(rows[0][2].contains(String(oldHash.prefix(12))))
        }
        XCTAssertEqual(store.restoredCount, 1)
        XCTAssertNil(store.chainProblem)
    }

    // MARK: M11 und K1 bis K8

    func testRulesNameSourceAndCountry() {
        XCTAssertTrue(T("rules.report", RuleSource.checked).contains("2026"))
        XCTAssertTrue(RuleSource.sources.contains { $0.contains("R 8.1") } && RuleSource.sources.contains { $0.contains("BMF") })
        XCTAssertNotEqual(T("rules.other"), "rules.other")
    }

    func testTripOverMidnightShowsEndDate() {
        var t = trip(date(2026, 12, 31, 23).addingTimeInterval(1800), minutes: 50, odo: (2000, 2050), purpose: .privat)
        t.timeZone = "Europe/Berlin"
        let text = ReportBuilder.timeText(t)
        XCTAssertTrue(text.contains(t.localStart.dayYear) && text.contains(t.localEnd.dayYear), text)
        let short = trip(date(2026, 12, 7, 12), minutes: 10)
        XCTAssertEqual(ReportBuilder.timeText(short).components(separatedBy: short.localStart.dayYear).count, 2)
    }

    func testNewYearsEveTripCountsWithItsEndReading() {
        let before = trip(date(2026, 12, 30), odo: (1990, 2000), purpose: .privat)
        let eve = trip(date(2026, 12, 31, 23).addingTimeInterval(1800), minutes: 50, odo: (2000, 2050), purpose: .privat)
        let december = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal).interval
        let january = ReportBuilder.month(containing: date(2027, 1, 5), calendar: cal).interval
        let range = Rules.odoRange([before, eve], readings: [], vehicleID: "v1", in: december)
        XCTAssertEqual([range.start, range.end], [1990, 2050])
        XCTAssertEqual(Rules.odoRange([before, eve], readings: [], vehicleID: "v1", in: january).start, 2050)
    }

    @MainActor
    func testTripKeepsItsTimeZone() throws {
        let store = makeStore("zone")
        store.add(trip(date(2026, 12, 1), vehicle: store.activeVehicleID))
        XCTAssertEqual(store.trips.first?.timeZone, TimeZone.current.identifier)

        // In Berlin um 0:30 Uhr gefahren, angesehen in New York (dort noch der 30. November).
        var t = trip(date(2026, 12, 1, 0).addingTimeInterval(1800), minutes: 20, odo: (1, 9), purpose: .privat)
        t.timeZone = "Europe/Berlin"
        let newYork = TimeZone(identifier: "America/New_York")!
        var there = Calendar(identifier: .gregorian)
        there.timeZone = newYork
        let shown = there.dateComponents([.year, .month, .day, .hour, .minute], from: t.localStart(in: newYork))
        XCTAssertEqual([shown.month, shown.day, shown.hour, shown.minute], [12, 1, 0, 30])
        XCTAssertEqual(t.localStart(in: TimeZone(identifier: "Europe/Berlin")!), t.start)
        let vehicle = Vehicle(id: "v1", name: "Kombi", plate: "X")
        let all = DateInterval(start: date(2026, 11, 1), end: date(2027, 1, 1))
        let csv = ReportBuilder.csv(facts: ReportFacts([t], readings: [], vehicle: vehicle, in: all), vehicle: vehicle,
                                    style: .style(for: "de"), timeZone: newYork)
        XCTAssertTrue(csv.contains("01.12.2026;00:30;01.12.2026;00:50;Europe/Berlin;"), csv)
    }

    func testSplitRoundsAndMarksTheMiddleReading() throws {
        var t = trip(date(2026, 12, 7), minutes: 60, odo: (1000, 1060), purpose: .business, to: "Kunde")
        t.gpsKm = 60
        let parts = try XCTUnwrap(Rules.split(t, afterKm: 24.6, at: date(2026, 12, 7).addingTimeInterval(1200), stop: "Halt"))
        XCTAssertEqual(parts.0.odoEnd, 1025)
        XCTAssertTrue(parts.0.endIsEstimated && parts.1.startIsEstimated)
        XCTAssertFalse(parts.0.startIsEstimated || parts.1.endIsEstimated, "Abgelesene Stände bleiben abgelesen")
        XCTAssertEqual((parts.0.gpsKm ?? 0) + (parts.1.gpsKm ?? 0), 60, accuracy: 0.001)
        XCTAssertNil(Rules.kmDeviation(parts.0))
        var read = parts.0
        read.odoEnd = 1026
        XCTAssertFalse(read.hasEstimatedOdo, "Nachträglich abgelesen: kein Vermerk mehr")
        // Wieder zusammen: dieselbe Fahrt.
        let whole = Rules.merge(parts.0, with: parts.1)
        XCTAssertEqual([whole.odoStart, whole.odoEnd], [1000, 1060])
        XCTAssertEqual(whole.gpsKm ?? 0, 60, accuracy: 0.001)
    }

    /// Aufteilen berichtigt eine Fahrt, die schon im Buch steht: Es bleibt auch über der Gratis-Grenze möglich.
    @MainActor
    func testSplittingWorksBeyondTheFreeLimit() throws {
        let store = makeStore("limit")
        let now = date(2026, 12, 20)
        for day in 1...Rules.freeTripsPerMonth {
            store.add(trip(date(2026, 12, day), minutes: 60, odo: (Double(day) * 100, Double(day) * 100 + 60), purpose: .privat,
                           vehicle: store.activeVehicleID), now: now)
        }
        XCTAssertEqual(store.tripsThisMonth(now: now, calendar: cal), Rules.freeTripsPerMonth)
        let first = try XCTUnwrap(store.trips.first)
        XCTAssertTrue(store.split(first, afterKm: 20, at: first.start.addingTimeInterval(600), stop: "Halt", now: now))
        XCTAssertEqual(store.trips.count, Rules.freeTripsPerMonth + 1)
    }

    func testChangingTheVehicleProposesItsOwnReading() {
        let known = [trip(date(2026, 12, 1), odo: (100, 120), purpose: .privat),
                     trip(date(2026, 12, 1), odo: (5000, 5050), purpose: .privat, vehicle: "v2")]
        var t = trip(date(2026, 12, 2), odo: (120, 140), vehicle: "v2")
        XCTAssertEqual(Rules.movedVehicle(t, from: "v1", trips: known, readings: []).odoStart, 5050)
        t.odoStart = 123
        XCTAssertEqual(Rules.movedVehicle(t, from: "v1", trips: known, readings: []).odoStart, 123, "Selbst eingetippt bleibt")
    }

    func testCoordinatesAreNoDestination() {
        let point = AutoTripRules.coordinateText(GeoPoint(latitude: 52.03, longitude: 8.53, time: 0, accuracy: 5))
        XCTAssertTrue(Rules.isCoordinates(point))
        for text in ["Herforder Str. 3, Bielefeld", "12, 14", "", "Kunde"] { XCTAssertFalse(Rules.isCoordinates(text), text) }
        var t = trip(date(2026, 12, 1), odo: (1, 2), purpose: .business, to: point)
        t.reason = "Termin"
        t.partner = "Firma"
        XCTAssertEqual(Rules.missing(t), [.to])
    }

    // MARK: Ältere Bücher bleiben lesbar

    /// Ein Buch und ein Zwischenstand von vor dieser Fassung: ohne die neuen Felder, Prüfsummen unverändert gültig.
    @MainActor
    func testOldBookAndDetectorStateStayReadable() throws {
        let oldTrip = """
        {"trip":{"_0":{"id":"6F9619FF-8B86-4D01-B42D-00CF4FC964FF","vehicleID":"v1","startTime":1796112000,"endTime":1796113800,
        "from":"A","to":"B","odoStart":100,"odoEnd":117.5,"purpose":"privat","reason":"","partner":"","detour":"","note":"",
        "origin":"manual","classifiedTime":1796113900,"deleted":false}}}
        """
        let oldReading = #"{"odometer":{"_0":{"vehicleID":"v1","time":1796000000,"value":100}}}"#
        var chain = SealedChain()
        _ = try chain.append(Data(oldReading.utf8), at: date(2026, 11, 30))
        _ = try chain.append(Data(oldTrip.utf8), at: date(2026, 12, 1))
        let backup = BookBackup(created: date(2026, 12, 2).timeIntervalSince1970, appVersion: "1.0",
                                vehicles: [Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")], places: [], workHours: WorkHours(), chain: chain)
        let read = try XCTUnwrap(ReportBuilder.readBackup(JSONEncoder().encode(backup)))
        let store = makeStore("old")
        XCTAssertTrue(store.restore(read))
        let t = try XCTUnwrap(store.trips.first)
        XCTAssertEqual([t.odoStart, t.odoEnd], [100, 117.5], "Alte Stände werden nicht nachträglich verändert")
        XCTAssertNil(t.timeZone)
        XCTAssertFalse(t.hasEstimatedOdo)
        XCTAssertEqual(t.localStart, t.start)
        XCTAssertEqual(store.readings.map(\.value), [100])
        XCTAssertNil(store.chainProblem)
        XCTAssertEqual(Array(store.chain.entries.prefix(2)), chain.entries)

        // Laufende Fahrt und wartende Fahrten im alten Zustand.
        let point = #"{"latitude":52,"longitude":8,"time":1800000000,"accuracy":5,"speed":15}"#
        let drive = "{\"start\":\(point),\"end\":\(point),\"meters\":4000}"
        let state = """
        {"settings":{"startSpeed":4.2,"movingSpeed":1.7,"stopAfter":180,"maxAccuracy":65,"maxSpeed":69,"minMeters":500,"motionAvailable":true},
        "automotive":true,"current":\(drive),"lastMoving":\(point),"movingMeters":4000}
        """
        var old = try JSONDecoder().decode(DriveDetector.self, from: Data(state.utf8))
        XCTAssertTrue(old.isDriving)
        XCTAssertEqual(old.finish()?.km, 4)
        XCTAssertEqual(try JSONDecoder().decode([DetectedDrive].self, from: Data("[\(drive)]".utf8)).count, 1)
    }

    // MARK: Nachprüfung 28.12.2026, N1: Jeder gefahrene Kilometer zählt genau einmal

    private let car = Vehicle(id: "v1", name: "Kombi", plate: "BI-X 1")

    /// Erkannte Fahrt ohne Tachostände.
    private func detected(_ start: Date, km: Double, minutes: Double = 30, purpose: Purpose? = nil) -> Trip {
        var t = trip(start, minutes: minutes, purpose: purpose)
        t.origin = .automatic
        t.gpsKm = km
        return t
    }

    private func reading(_ value: Double, _ at: Date, vehicle: String = "v1") -> OdometerReading {
        OdometerReading(vehicleID: vehicle, time: at.timeIntervalSince1970, value: value)
    }

    private func facts(_ trips: [Trip], _ readings: [OdometerReading] = [], from: Date, to: Date) -> ReportFacts {
        ReportFacts(trips, readings: readings, vehicle: car, in: DateInterval(start: from, end: to))
    }

    /// Summe der Kilometerspalte in der Tabelle.
    private func columnSum(_ facts: ReportFacts) -> Double {
        let index = ReportBuilder.tableColumns.firstIndex(of: "report.col.km")!
        let rows = ReportBuilder.csv(facts: facts, vehicle: car, style: .style(for: "de")).components(separatedBy: "\n").dropFirst()
        return rows.reduce(0) { $0 + (Double($1.components(separatedBy: ";")[index].replacingOccurrences(of: ",", with: ".")) ?? 0) }
    }

    func testTripsWithoutStandsAreNotCountedTwice() {
        let open = detected(date(2026, 12, 5), km: 12)
        let privat = detected(date(2026, 12, 6), km: 20, purpose: .privat)
        // Abgelesen 1.000 und 1.032, dazwischen zwei erkannte Fahrten.
        let read = facts([open, privat], [reading(1000, date(2026, 12, 1)), reading(1032, date(2026, 12, 31))],
                         from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(read.sum.driven, 32, accuracy: 0.001)
        XCTAssertTrue(read.gaps.isEmpty && read.differences.isEmpty)
        XCTAssertEqual(columnSum(read), 32, accuracy: 0.001)
        // Ohne Ablesen: Fahrt 1.000 bis 1.020, dieselben zwei, Fahrt 1.052 bis 1.060.
        let a = trip(date(2026, 12, 4), odo: (1000, 1020), purpose: .privat)
        let b = trip(date(2026, 12, 7), odo: (1052, 1060), purpose: .privat)
        let driven = facts([a, open, privat, b], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(driven.sum.driven, 60, accuracy: 0.001)
        XCTAssertEqual(columnSum(driven), 60, accuracy: 0.001)
        XCTAssertEqual(driven.check.gaps, 0)
    }

    func testRealGapKeepsWhatIsLeftAndNamesTheTrips() throws {
        let t = detected(date(2026, 12, 5), km: 12)
        let result = facts([t], [reading(1000, date(2026, 12, 1)), reading(1050, date(2026, 12, 31))],
                           from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        let gap = try XCTUnwrap(result.gaps.first)
        XCTAssertEqual([gap.km, gap.inTrips, gap.total], [38, 12, 50])
        XCTAssertEqual(gap.tripIDs, [t.id])
        XCTAssertEqual([result.sum.missing, result.check.gapKm, result.sum.driven], [38, 38, 50])
        XCTAssertEqual(columnSum(result), 50, accuracy: 0.001)
        XCTAssertTrue(ReportBuilder.csv(facts: result, vehicle: car, style: .style(for: "de")).contains(T("gap.partly", 50.0.kmShort, 12.0.kmShort)))
        XCTAssertEqual(Rules.bookMonth([t], readings: [reading(1000, date(2026, 12, 1)), reading(1050, date(2026, 12, 31))], vehicleID: "v1",
                                       now: date(2026, 12, 31, 12), calendar: cal)?.parts.map(\.km).reduce(0, +) ?? 0, 20, accuracy: 0.001,
                       "Bild: 12 km Fahrt und die auf zwei Drittel gekürzte Lücke")
        // Vorschau beim Eintragen des Stands: dieselbe Zahl.
        let preview = Rules.gap(before: reading(1050, date(2026, 12, 31)), trips: [t], readings: [reading(1000, date(2026, 12, 1))])
        XCTAssertEqual(preview?.km, 38)
    }

    func testMoreKilometresThanTheOdometerIsAPointToCheck() throws {
        let t = detected(date(2026, 12, 5), km: 40, purpose: .privat)
        let result = facts([t], [reading(1000, date(2026, 12, 1)), reading(1030, date(2026, 12, 31))],
                           from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        let span = try XCTUnwrap(result.differences.first)
        XCTAssertTrue(span.isDeviation && result.gaps.isEmpty)
        XCTAssertEqual([span.difference, result.sum.difference, result.sum.driven], [-10, -10, 30])
        XCTAssertEqual(result.trips.map(\.distance), [40], "Die Fahrt selbst bleibt, wie sie ist")
        XCTAssertEqual(result.check.deviations, 1)
        XCTAssertEqual(columnSum(result), 30, accuracy: 0.001)
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        XCTAssertTrue(ReportBuilder.summary(result, vehicle: car, period: period, range: (1000, 1030)).contains { $0.0 == T("report.difference") })
        // Kein Platz dazwischen: gleicher Stand, trotzdem 40 km gemessen.
        let none = facts([t], [reading(1000, date(2026, 12, 1)), reading(1000, date(2026, 12, 31))],
                         from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual([none.sum.driven, Double(none.check.deviations)], [0, 1])
        // Kleine Messunterschiede sind kein Punkt, aber in der Summe enthalten.
        let small = facts([t], [reading(1000, date(2026, 12, 1)), reading(1039.5, date(2026, 12, 31))],
                          from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(small.check.deviations + small.check.gaps, 0)
        XCTAssertEqual(small.sum.driven, 39.5, accuracy: 0.001)
    }

    func testDetectedDuringARecordedTripCountsOnce() {
        let recorded = trip(date(2026, 12, 5), minutes: 120, odo: (100, 170), purpose: .business)
        let inside = detected(date(2026, 12, 5).addingTimeInterval(600), km: 20)
        let result = facts([recorded, inside], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(result.sum.driven, 70, accuracy: 0.001)
        XCTAssertEqual(result.check.overlaps, 2)
        XCTAssertEqual(columnSum(result), 70, accuracy: 0.001)
    }

    /// Lücke am Anfang (k1), Fahrten ohne Stand über die Monats- und die Jahresgrenze.
    func testPeriodsShareTheKilometresWithoutLosingAny() {
        let november = trip(date(2026, 11, 28), odo: (980, 1000), purpose: .privat)
        let first = trip(date(2026, 12, 3), odo: (1050, 1080), purpose: .privat)
        let december = DateInterval(start: date(2026, 12, 1, 0), end: date(2027, 1, 1, 0))
        let lead = Rules.odoRange([november, first], readings: [], vehicleID: "v1", in: december)
        XCTAssertEqual([lead.start, lead.end], [1000, 1080])
        XCTAssertEqual(ReportFacts([november, first], readings: [], vehicle: car, in: december).sum.driven, 80)

        // Abgelesen 1.080 am 3.12., erkannte Fahrten am 30.12. und 2.1., abgelesen 1.120 am 5.1.
        let old = detected(date(2026, 12, 30), km: 12, purpose: .privat)
        let new = detected(date(2027, 1, 2), km: 20, purpose: .privat)
        let all = [november, first, old, new]
        let last = [reading(1120, date(2027, 1, 5))]
        let year2026 = facts(all, last, from: date(2026, 1, 1, 0), to: date(2027, 1, 1, 0))
        let year2027 = facts(all, last, from: date(2027, 1, 1, 0), to: date(2028, 1, 1, 0))
        XCTAssertEqual([year2026.sum.driven, year2026.looseKm], [112, 12])
        XCTAssertEqual([year2027.sum.driven, year2027.earlierKm, year2027.sum.missing], [28, 12, 8])
        XCTAssertEqual(year2026.sum.driven + year2027.sum.driven, 1120 - 980, accuracy: 0.001)
    }

    func testOtherVehicleDoesNotFillTheGap() {
        var other = detected(date(2026, 12, 5), km: 12)
        let stands = [reading(1000, date(2026, 12, 1)), reading(1012, date(2026, 12, 31)), reading(50, date(2026, 12, 1), vehicle: "v2"),
                      reading(62, date(2026, 12, 31), vehicle: "v2")]
        XCTAssertTrue(Rules.gaps([other], readings: stands, vehicleID: "v1").isEmpty)
        XCTAssertEqual(Rules.gaps([other], readings: stands, vehicleID: "v2").map(\.km), [12])
        other.vehicleID = "v2"
        XCTAssertEqual(Rules.gaps([other], readings: stands, vehicleID: "v1").map(\.km), [12])
        XCTAssertTrue(Rules.gaps([other], readings: stands, vehicleID: "v2").isEmpty)
    }

    /// Zufällige Bücher: Alles zusammen ist immer der letzte minus der erste Stand, in jedem Monat und in der Tabelle.
    func testRandomBooksAlwaysAddUpToTheOdometer() {
        var seed: UInt64 = 20_261_228
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        let from = date(2026, 11, 1, 0), to = date(2027, 2, 1, 0)
        for book in 0..<200 {
            var odo: Double = Double(1000 + random(5000))
            let first: Double = odo
            var clock = date(2026, 11, 1, 6)
            var trips: [Trip] = []
            var readings: [OdometerReading] = [reading(odo, clock)]
            while clock < date(2027, 1, 28) {
                clock = clock.addingTimeInterval(Double(1 + random(60)) * 3600)
                let km = Double(1 + random(80))
                let purpose: Purpose? = [nil, .business, .privat, .commute][random(4)]
                switch random(6) {
                case 0, 1:
                    trips.append(trip(clock, minutes: 40, odo: (odo, odo + km), purpose: purpose))
                    odo += km
                case 2, 3:
                    // Laut Standort bis zu 3 km daneben.
                    trips.append(detected(clock, km: max(0.1, ((km + Double(random(61) - 30) / 10) * 10).rounded() / 10), minutes: 40, purpose: purpose))
                    odo += km
                case 4:
                    odo += km
                default:
                    var part = detected(clock, km: km, minutes: 40, purpose: purpose)
                    if random(2) == 0 { part.odoStart = odo } else { part.odoEnd = odo + km }
                    trips.append(part)
                    odo += km
                }
                clock = clock.addingTimeInterval(3600)
                if random(4) == 0 { readings.append(reading(odo, clock)) }
            }
            readings.append(reading(odo, clock.addingTimeInterval(60)))
            let whole = facts(trips.reversed(), readings, from: from, to: to)
            XCTAssertEqual(whole.sum.driven, odo - first, accuracy: 0.001, "Buch \(book)")
            XCTAssertEqual(columnSum(whole), odo - first, accuracy: 0.01, "Tabelle \(book)")
            XCTAssertEqual([whole.looseKm, whole.earlierKm], [0, 0])
            var months: Double = 0
            for day in [date(2026, 11, 5), date(2026, 12, 5), date(2027, 1, 5)] {
                let month = ReportBuilder.month(containing: day, calendar: cal).interval
                let part = ReportFacts(trips, readings: readings, vehicle: car, in: month)
                let range = Rules.odoRange(trips, readings: readings, vehicleID: "v1", in: month)
                XCTAssertEqual(part.sum.driven, (range.end ?? 0) - (range.start ?? 0) - part.earlierKm + part.looseKm, accuracy: 0.001,
                               "Buch \(book), Monat ab \(month.start)")
                months += part.sum.driven
            }
            XCTAssertEqual(months, odo - first, accuracy: 0.001, "Monate von Buch \(book)")
        }
    }

    // MARK: k2 bis k5

    func testMergeKeepsTheHintAboutMissingRoad() {
        let a = detected(date(2026, 12, 7), km: 16, minutes: 20)
        var b = detected(date(2026, 12, 7).addingTimeInterval(2400), km: 16, minutes: 20)
        b.unseenKm = 33
        let whole = Rules.merge(a, with: b)
        XCTAssertEqual([whole.distance, whole.skippedKm ?? 0], [32, 33])
        XCTAssertNil(whole.unseenKm)
        let result = facts([whole], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertTrue(ReportBuilder.remarks(whole, facts: result).contains(T("trip.skipped", 33.0.kmShort)))
    }

    @MainActor
    func testConfirmingACalculatedStandIsLoggedAndCarriedOver() throws {
        let store = makeStore("confirm")
        let id = store.activeVehicleID
        var a = trip(date(2026, 12, 1), odo: (1000, 1018), purpose: .privat, vehicle: id)
        a.markEstimated(1018)
        store.add(a, now: date(2026, 12, 1, 12))
        store.add(trip(date(2026, 12, 2), odo: (1018, 1030), purpose: .privat, vehicle: id), now: date(2026, 12, 2, 12))
        XCTAssertEqual(store.trips.map(\.hasEstimatedOdo), [true, true], "Die nächste Fahrt beginnt mit demselben gerechneten Stand")
        XCTAssertFalse(store.confirmStand(1030, vehicleID: id), "Dieser Stand ist abgelesen")
        XCTAssertTrue(store.confirmStand(1018, vehicleID: id, now: date(2026, 12, 3)))
        XCTAssertFalse(store.trips.contains(where: \.hasEstimatedOdo))
        XCTAssertEqual(store.trips.compactMap(\.odoEnd).sorted(), [1018, 1030])
        let rows = ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: id,
                                            period: ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal))
        XCTAssertEqual(rows.count, 2)
        XCTAssertTrue(rows[0][2].contains(T("odo.calculated", 1018.0.kmShort) + " → " + 1018.0.kmShort), rows[0][2])
        XCTAssertEqual(rows.map { $0[3] }, [T("reason.stand"), T("reason.stand")])
        XCTAssertNil(store.chainProblem)
        // Danach eine Angabe ändern bringt den Vermerk nicht zurück.
        var b = try XCTUnwrap(store.trips.first { $0.odoStart == 1018 })
        b.note = "x"
        store.update(b, reason: "Notiz")
        XCTAssertFalse(store.trips.contains(where: \.hasEstimatedOdo))
    }

    func testCalculatedStandIsNamedInTheHead() {
        var a = trip(date(2026, 12, 1), odo: (1000, 1018), purpose: .privat)
        a.markEstimated(1018)
        let result = facts([a], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        let head = ReportBuilder.summary(result, vehicle: car, period: ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal),
                                         range: (1000, 1018))
        XCTAssertTrue(head.contains { $0.0 == T("report.odoLast") && $0.1 == T("odo.calculated", 1018.0.odo + " km") })
        XCTAssertTrue(head.contains { $0.0 == T("report.odoFirst") && $0.1 == 1000.0.odo + " km" })
    }

    func testDeviationIsOnTheList() {
        var t = trip(date(2026, 12, 1), odo: (100, 170), purpose: .privat)
        t.gpsKm = 20
        let result = facts([t], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual([result.check.deviations, result.check.count], [1, 1])
        XCTAssertFalse(result.check.isEmpty)
    }

    func testWrongSensorReportAtHighSpeedLosesNothing() throws {
        let v = 100 / 3.6
        var d = patient()
        var ended = ends(&d, [.motion(time: t0, automotive: true)])
        ended += ends(&d, ride(from: 0, to: 600, north: 0, speed: v))
        ended += ends(&d, [.motion(time: t0 + 605, automotive: false)])
        ended += ends(&d, ride(from: 610, to: 990, north: 610 * v, speed: v))
        ended += ends(&d, [.motion(time: t0 + 995, automotive: true)])
        ended += ends(&d, ride(from: 1000, to: 1600, north: 1000 * v, speed: v))
        XCTAssertTrue(ended.isEmpty)
        XCTAssertEqual(try XCTUnwrap(d.finish()).km, 1600 * v / 1000, accuracy: 0.2)
    }

    // MARK: N2, k6 bis k9

    /// Abgelesen 1.000 am 1.12., zehn erkannte Fahrten zu je 20 km, abgelesen 1.230 am 31.12.: Lücke 30 km, und so bleibt es.
    func testAddingStandsStartsWithTheOldestTripAndKeepsTheGap() throws {
        let readings = [reading(1000, date(2026, 12, 1)), reading(1230, date(2026, 12, 31))]
        // Im Buch steht die neueste Fahrt vorn.
        var trips: [Trip] = (2...11).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }.reversed()
        for step in 0..<10 {
            let gap = try XCTUnwrap(Rules.gaps(trips, readings: readings, vehicleID: "v1").first { !$0.tripIDs.isEmpty })
            XCTAssertEqual(gap.km, 30, "Schritt \(step)")
            let next = try XCTUnwrap(Rules.nextToComplete(gap, trips: trips))
            XCTAssertEqual(next.start, date(2026, 12, 2 + step))
            let proposal = try XCTUnwrap(Rules.odoProposal(for: next, trips: trips, readings: readings))
            let from = Double(1000 + step * 20)
            XCTAssertEqual([proposal.start, proposal.end], [from, from + 20])
            let taken = Rules.taking(proposal, for: next)
            XCTAssertEqual(Rules.calculatedStands(of: taken, readings: readings, trips: trips), step == 0 ? [from + 20] : [from, from + 20],
                           "1.000 ist abgelesen, alles andere gerechnet")
            trips = trips.map { $0.id == taken.id ? taken : $0 }
            let result = facts(trips, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
            XCTAssertEqual([result.sum.missing, result.sum.difference, result.sum.driven], [30, 0, 230])
        }
        // Erst jetzt gibt es etwas nachzutragen, und nur die 30 km.
        let gap = try XCTUnwrap(Rules.gaps(trips, readings: readings, vehicleID: "v1").first)
        XCTAssertNil(Rules.nextToComplete(gap, trips: trips))
        XCTAssertEqual([gap.fromKm, gap.toKm], [1200, 1230])
    }

    /// Wer eine spätere Fahrt zuerst öffnet, bekommt die Kilometer davor mitgerechnet; auch der Beginn ist dann gerechnet.
    func testStandBeforeATripCountsTheTripsWithoutStands() throws {
        let readings = [reading(1000, date(2026, 12, 1)), reading(1230, date(2026, 12, 31))]
        let trips: [Trip] = (2...11).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }
        let proposal = try XCTUnwrap(Rules.odoProposal(for: trips[9], trips: trips, readings: readings))
        XCTAssertEqual(proposal, OdoProposal(start: 1180, end: 1200, km: 20, startIsCalculated: true))
        let taken = Rules.taking(proposal, for: trips[9])
        XCTAssertTrue(taken.startIsEstimated && taken.endIsEstimated)
        let result = facts(Array(trips.dropLast()) + [taken], readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual([result.sum.missing, result.sum.difference, result.sum.driven], [30, 0, 230])
        // Ein selbst eingetippter Beginn bleibt ohne Vermerk.
        var typed = trips[9]
        typed.odoStart = 1185
        let own = Rules.taking(try XCTUnwrap(Rules.odoProposal(for: typed, trips: trips, readings: readings)), for: typed)
        XCTAssertEqual([own.odoStart, own.odoEnd], [1185, 1205])
        XCTAssertFalse(own.startIsEstimated)
    }

    @MainActor
    func testRecordingStartsAfterTheTripsWithoutStands() throws {
        let store = makeStore("start-stand")
        let id = store.activeVehicleID
        store.addReading(reading(1000, date(2026, 12, 1), vehicle: id))
        XCTAssertEqual(store.startStand(vehicleID: id, now: date(2026, 12, 2)), 1000)
        store.startRecording(odoStart: 1000, now: date(2026, 12, 2))
        XCTAssertEqual(store.running?.startIsEstimated, false)
        store.cancelRecording()
        var auto = detected(date(2026, 12, 3), km: 20)
        auto.vehicleID = id
        store.add(auto)
        XCTAssertEqual(store.startStand(vehicleID: id, now: date(2026, 12, 4)), 1020)
        store.startRecording(odoStart: 1020, now: date(2026, 12, 4))
        XCTAssertEqual(store.running?.startIsEstimated, true)
        store.cancelRecording()
        store.startRecording(odoStart: 1024, now: date(2026, 12, 4))
        XCTAssertEqual(store.running?.startIsEstimated, false, "Abgelesen und berichtigt")
    }

    /// Eine Fahrt ganz ohne Kilometer liegt auch in der Lücke: erst sie ergänzen, nicht dieselbe Fahrt noch einmal eintragen.
    func testTripWithoutKilometresIsCompletedNotEnteredTwice() throws {
        let t = trip(date(2026, 12, 5), purpose: .privat)
        let readings = [reading(1000, date(2026, 12, 1)), reading(1030, date(2026, 12, 31))]
        let gap = try XCTUnwrap(Rules.gaps([t], readings: readings, vehicleID: "v1").first)
        XCTAssertEqual(gap.km, 30)
        XCTAssertEqual(Rules.nextToComplete(gap, trips: [t])?.id, t.id)
        XCTAssertEqual(ReportBuilder.gapText(gap), T("gap.partly", 30.0.kmShort, 0.0.kmShort))
    }

    /// Zufällige Bücher: Alle Vorschläge übernehmen, der Reihe nach oder durcheinander. Summe und Lücke bleiben, nichts zählt doppelt.
    func testRandomBooksStayRightWhileStandsAreAdded() throws {
        var seed: UInt64 = 28_122_026
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        let from = date(2026, 12, 1, 0), to = date(2027, 2, 1, 0)
        var steps = 0
        for book in 0..<120 {
            let mixed: Bool = book % 3 == 2
            var odo: Double = Double(1000 + random(5000))
            let first: Double = odo
            var exact: Double = odo
            var clock = date(2026, 12, 1, 6)
            var trips: [Trip] = []
            var readings: [OdometerReading] = [reading(odo, clock)]
            for _ in 0..<(8 + random(25)) {
                clock = clock.addingTimeInterval(Double(2 + random(20)) * 3600)
                let km: Double = Double(2 + random(600)) / 10
                switch random(8) {
                case 0:
                    // Mit abgelesenen Ständen.
                    trips.append(trip(clock, minutes: 40, odo: (odo, (exact + km).rounded(.down)), purpose: .privat))
                case 1:
                    break // vergessen
                default:
                    trips.append(detected(clock, km: km, minutes: 40, purpose: random(3) == 0 ? nil : .privat))
                }
                exact += km
                odo = exact.rounded(.down)
                clock = clock.addingTimeInterval(3600)
                if random(6) == 0 { readings.append(reading(odo, clock)) }
            }
            readings.append(reading(odo, clock.addingTimeInterval(60)))
            let total: Double = odo - first
            func missing(_ list: [Trip]) -> Double {
                Rules.spans(list, readings: readings, vehicleID: "v1").filter { !$0.isDoubled }.reduce(0) { $0 + $1.gap.km }
            }
            let before: Double = missing(trips)
            while true {
                let open: [Trip] = trips.filter { $0.odoEnd == nil }
                guard !open.isEmpty else { break }
                let gap = Rules.gaps(trips, readings: readings, vehicleID: "v1").first { !$0.tripIDs.isEmpty }
                let next: Trip = mixed ? open[random(open.count)] : gap.flatMap { Rules.nextToComplete($0, trips: trips) } ?? open[0]
                guard let proposal = Rules.odoProposal(for: next, trips: trips, readings: readings) else {
                    XCTFail("Buch \(book): kein Vorschlag für \(next.start)")
                    break
                }
                let taken = Rules.inheritingEstimate(Rules.taking(proposal, for: next), trips: trips, readings: readings)
                let known = Set(readings.map(\.value) + trips.filter { !$0.hasEstimatedOdo }.flatMap { [$0.odoStart, $0.odoEnd].compactMap { $0 } })
                for stand in [taken.odoStart, taken.odoEnd].compactMap({ $0 }) where !known.contains(stand) {
                    XCTAssertTrue(taken.odoEstimates?.contains(stand) ?? false, "Buch \(book): \(stand) ist nicht abgelesen")
                }
                trips = trips.map { $0.id == taken.id ? taken : $0 }
                steps += 1
                let result = facts(trips.reversed(), readings, from: from, to: to)
                XCTAssertEqual(result.sum.driven, total, accuracy: 0.001, "Buch \(book), Schritt \(steps)")
                XCTAssertEqual(columnSum(result), total, accuracy: 0.01)
                XCTAssertEqual(result.differences.filter { $0.isDoubled || $0.isDeviation }.count, 0, "Buch \(book), Schritt \(steps)")
                XCTAssertTrue(result.conflicts.isEmpty && result.readingConflicts.isEmpty, "Buch \(book), Schritt \(steps)")
            }
            XCTAssertEqual(missing(trips), before, accuracy: Double(readings.count + trips.count) * 0.5 + 1, "Buch \(book)")
            // Danach die echten Lücken nachtragen: Es bleibt bei derselben Summe.
            for gap in Rules.gaps(trips, readings: readings, vehicleID: "v1") {
                XCTAssertTrue(gap.tripIDs.isEmpty)
                let start = Date(timeIntervalSince1970: gap.fromTime)
                trips.append(Rules.closingGap(trip(start, minutes: 1, odo: (gap.fromKm, gap.toKm), purpose: .privat), trips: trips,
                                              readings: readings))
            }
            let full = facts(trips, readings, from: from, to: to)
            XCTAssertEqual(full.sum.driven, total, accuracy: 0.001)
            XCTAssertTrue(full.gaps.isEmpty)
        }
        XCTAssertGreaterThan(steps, 1000)
    }

    /// Zwanzig Fahrten zu 20,4 km: Das Runden auf ganze Kilometer summiert sich nicht.
    func testRoundingDoesNotAddUp() throws {
        let readings = [reading(1000, date(2026, 12, 1)), reading(1450, date(2026, 12, 31))]
        var trips: [Trip] = (2...21).map { detected(date(2026, 12, $0), km: 20.4, purpose: .privat) }
        for index in trips.indices {
            trips[index] = Rules.taking(try XCTUnwrap(Rules.odoProposal(for: trips[index], trips: trips, readings: readings)), for: trips[index])
        }
        XCTAssertEqual(trips.last?.odoEnd, 1408)
        XCTAssertEqual(Rules.gaps(trips, readings: readings, vehicleID: "v1").map(\.km), [42])
    }

    /// k6: Fahrten in einer anderen Zeitzone als das iPhone (Berlin, New York, Indien, Auckland). Kopf und Summe passen in jedem Monat.
    func testHeadAndSumUseTheSameClock() throws {
        let here = Calendar.current
        let turn = try XCTUnwrap(here.date(from: DateComponents(year: 2027, month: 1, day: 1)))
        let december = try XCTUnwrap(here.dateInterval(of: .month, for: turn.addingTimeInterval(-86_400)))
        let january = try XCTUnwrap(here.dateInterval(of: .month, for: turn))
        func check(_ trips: [Trip], _ readings: [OdometerReading], _ note: String) {
            var sum: Double = 0
            for month in [december, january] {
                let part = ReportFacts(trips, readings: readings, vehicle: car, in: month)
                let range = Rules.odoRange(trips, readings: readings, vehicleID: "v1", in: month)
                XCTAssertEqual(part.sum.driven, (range.end ?? 0) - (range.start ?? 0) - part.earlierKm + part.looseKm, accuracy: 0.001, note)
                sum += part.sum.driven
            }
            XCTAssertEqual(sum, (readings.last?.value ?? 0) - (readings.first?.value ?? 0), accuracy: 0.001, note)
        }
        var seed: UInt64 = 6
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        for name in ["Europe/Berlin", "America/New_York", "Asia/Kolkata", "Pacific/Auckland"] {
            // Fahrt am 1.1. um 0:30 Uhr dort; gleich danach und kurz davor abgelesen.
            let zone = try XCTUnwrap(TimeZone(identifier: name))
            let shift = Double(here.timeZone.secondsFromGMT(for: turn) - zone.secondsFromGMT(for: turn))
            var night = trip(turn.addingTimeInterval(shift + 1800), minutes: 20, odo: (1010, 1040), purpose: .privat)
            night.timeZone = name
            var eve = trip(turn.addingTimeInterval(shift - 7200), minutes: 20, odo: (1000, 1010), purpose: .privat)
            eve.timeZone = name
            let stands = [reading(1000, eve.start.addingTimeInterval(-60)), reading(1010, night.start.addingTimeInterval(-60)),
                          reading(1045, night.end.addingTimeInterval(60))]
            check([night, eve], stands, name)
            XCTAssertEqual(Rules.odoRange([night, eve], readings: stands, vehicleID: "v1", in: december).end, 1010, name)
            XCTAssertEqual(Rules.odoRange([night, eve], readings: stands, vehicleID: "v1", in: january).start, 1010, name)

            for book in 0..<60 {
                var clock = turn.addingTimeInterval(-3 * 86_400)
                var odo: Double = 5000
                var trips: [Trip] = []
                var readings = [reading(odo, clock)]
                while clock < turn.addingTimeInterval(3 * 86_400) {
                    clock = clock.addingTimeInterval(Double(10 + random(300)) * 60)
                    let km = Double(1 + random(60))
                    if random(4) > 0 {
                        var t = random(2) == 0 ? trip(clock, minutes: 30, odo: (odo, odo + km), purpose: .privat)
                            : detected(clock, km: km, minutes: 30, purpose: .privat)
                        t.timeZone = name
                        trips.append(t)
                    }
                    odo += km
                    clock = clock.addingTimeInterval(2400)
                    if random(3) == 0 { readings.append(reading(odo, clock)) }
                }
                readings.append(reading(odo, clock.addingTimeInterval(60)))
                check(trips, readings, name + " \(book)")
            }
        }
    }

    /// k7: gerechnet 1.018, abgelesen 1.018. Der Vermerk fällt weg, im Buch und im Bericht.
    @MainActor
    func testReadingTheCalculatedStandRemovesTheNote() throws {
        let store = makeStore("read-calculated")
        let id = store.activeVehicleID
        var a = trip(date(2026, 12, 1), odo: (1000, 1018), purpose: .privat, vehicle: id)
        a.markEstimated(1018)
        store.add(a, now: date(2026, 12, 1, 12))
        XCTAssertEqual(Rules.calculatedStands(of: a, readings: store.readings, trips: store.trips), [1018])
        store.addReading(reading(1018, date(2026, 12, 2), vehicle: id), now: date(2026, 12, 2))
        XCTAssertEqual(Rules.calculatedStands(of: a, readings: store.readings, trips: store.trips), [])
        let vehicle = try XCTUnwrap(store.activeVehicle)
        let period = ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal)
        let result = ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval)
        XCTAssertTrue(result.estimated.isEmpty)
        XCTAssertFalse(ReportBuilder.remarks(a, facts: result).contains(T("trip.estimated")))
        // Die nächste Fahrt beginnt mit dem abgelesenen Stand.
        store.add(trip(date(2026, 12, 3), odo: (1018, 1030), purpose: .privat, vehicle: id), now: date(2026, 12, 3, 12))
        XCTAssertEqual(store.trips.first { $0.odoStart == 1018 }?.startIsEstimated, false)
        // Der Stand eines anderen Fahrzeugs oder ein gelöschter ändert nichts.
        var gone = reading(1018, date(2026, 12, 2), vehicle: id)
        gone.deleted = true
        XCTAssertEqual(Rules.calculatedStands(of: a, readings: [gone, reading(1018, date(2026, 12, 2), vehicle: "v2")], trips: [a]), [1018])
    }

    /// k8: Zwischen zwei erkannten Fahrten wurde abgelesen. Zusammengeführt entstünde eine Lücke.
    @MainActor
    func testNoMergeAcrossAReading() {
        let store = makeStore("merge-reading")
        let id = store.activeVehicleID
        var a = detected(date(2026, 12, 7), km: 30, minutes: 20, purpose: .privat)
        var b = detected(date(2026, 12, 7).addingTimeInterval(2400), km: 30, minutes: 20, purpose: .privat)
        a.vehicleID = id
        b.vehicleID = id
        store.add(a)
        store.add(b)
        XCTAssertEqual(Rules.mergeCandidate(after: a, in: store.trips, readings: store.readings)?.id, b.id)
        store.addReading(reading(1030, a.end.addingTimeInterval(300), vehicle: id))
        XCTAssertNil(Rules.mergeCandidate(after: a, in: store.trips, readings: store.readings))
        XCTAssertFalse(store.merge(a, with: b))
        XCTAssertEqual(store.trips.filter { !$0.deleted }.count, 2)
    }

    /// k8: Ein gerechneter Endstand liegt knapp über dem später abgelesenen. Der abgelesene gilt.
    func testReadingBeatsACalculatedStandSlightlyAbove() {
        var a = trip(date(2026, 12, 5), odo: (1000, 1020), purpose: .privat)
        a.markEstimated(1020)
        let stands = [reading(1000, date(2026, 12, 1)), reading(1019, date(2026, 12, 6))]
        let december = DateInterval(start: date(2026, 12, 1, 0), end: date(2027, 1, 1, 0))
        let result = ReportFacts([a], readings: stands, vehicle: car, in: december)
        XCTAssertEqual([result.sum.driven, result.sum.difference, Double(result.check.count)], [19, -1, 0])
        XCTAssertEqual(columnSum(result), 19, accuracy: 0.001)
        XCTAssertEqual(Rules.odoRange([a], readings: stands, vehicleID: "v1", in: december).end, 1019)
        let next = trip(date(2026, 12, 8))
        XCTAssertEqual(Rules.startStand(for: next, trips: [a], readings: stands), KnownStand(value: 1019, isCalculated: false))
        // Beim Zusammenführen geht der gerechnete Stand nicht über den nächsten bekannten hinaus.
        let b = detected(date(2026, 12, 5).addingTimeInterval(3600), km: 15.4, minutes: 10)
        XCTAssertEqual(Rules.merge(a, with: b, limit: 1034).odoEnd, 1034)
    }

    func testKilometresWithoutStandsAreNamedRight() {
        let early = detected(date(2026, 12, 2), km: 12, purpose: .privat)
        let result = facts([early], [reading(1000, date(2026, 12, 5))], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(result.looseKm, 12)
        let head = ReportBuilder.summary(result, vehicle: car, period: ReportBuilder.month(containing: date(2026, 12, 5), calendar: cal),
                                         range: (1000, 1000))
        XCTAssertTrue(head.contains { $0.0 == T("report.looseKm") })
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words = ["de": "davor", "en": "before", "fr": "avant", "es": "antes", "it": "prima", "pt": "antes", "nl": "ervoor", "pl": "przed"]
            let path = Bundle.main.path(forResource: language, ofType: "lproj")
            let text: String? = path.flatMap { Bundle(path: $0) }?.localizedString(forKey: "report.looseKm", value: nil, table: nil)
            XCTAssertTrue(text?.contains(words[language] ?? "?") ?? false, language)
        }
    }

    // MARK: N3, k10 bis k12

    /// Übernimmt alle Vorschläge, älteste Fahrt zuerst.
    private func completed(_ trips: [Trip], _ readings: [OdometerReading], vehicle: String = "v1") -> [Trip] {
        var list = trips
        for trip in trips.sorted(by: { $0.startTime < $1.startTime }) where trip.vehicleID == vehicle && trip.odoEnd == nil {
            guard let index = list.firstIndex(where: { $0.id == trip.id }),
                  let proposal = Rules.odoProposal(for: trip, trips: list, readings: readings) else { continue }
            list[index] = Rules.inheritingEstimate(Rules.taking(proposal, for: trip), trips: list, readings: readings)
        }
        return list
    }

    /// N3: 30 Fahrten zu 20 km. Tacho 611: kein Loch, Unterschied +11. Tacho 640: 40 km fehlen. Vor und nach dem Ergänzen gleich.
    func testMeasuringErrorOfTheChainIsNoGap() {
        let trips: [Trip] = (1...30).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }
        for (total, missing, difference) in [(611.0, 0.0, 11.0), (640, 40, 0), (590, 0, -10)] {
            let readings = [reading(1000, date(2026, 12, 1, 1)), reading(1000 + total, date(2026, 12, 31))]
            for list in [trips, completed(trips, readings)] {
                let result = facts(list, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
                XCTAssertEqual([result.sum.missing, result.sum.difference, result.sum.driven], [missing, difference, total])
                XCTAssertEqual(columnSum(result), total, accuracy: 0.001)
                XCTAssertEqual(result.check.count - result.check.incomplete, missing > 0 ? 1 : 0, "\(total)")
            }
        }
    }

    /// Wird erst ergänzt und danach abgelesen, gilt dieselbe Toleranz, auch wenn der Tacho weniger zeigt.
    func testReadingAfterTheChainWithinTheMeasuringError() {
        let start = [reading(1000, date(2026, 12, 1, 1))]
        let trips = completed((1...30).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }, start)
        XCTAssertEqual(trips.last?.odoEnd, 1600)
        for total in [590.0, 611] {
            let time = date(2026, 12, 31)
            XCTAssertFalse(Rules.readingProblem(1000 + total, at: time.timeIntervalSince1970, trips: trips, readings: start, vehicleID: "v1"))
            var readings = start + [reading(1000 + total, time)]
            // Im Januar geht es vom abgelesenen Stand weiter.
            var list = trips + (2...20).map { detected(date(2027, 1, $0), km: 20, purpose: .privat) }
            list = completed(list, readings)
            XCTAssertEqual(list[30].odoStart, 1000 + total)
            readings.append(reading(1000 + total + 385, date(2027, 1, 31)))
            let result = facts(list, readings, from: date(2026, 12, 1, 0), to: date(2027, 2, 1, 0))
            XCTAssertEqual(result.sum.driven, total + 385)
            XCTAssertEqual(columnSum(result), total + 385, accuracy: 0.001)
            XCTAssertEqual(result.check.count, 0)
        }
        // Weit darunter bleibt ein Widerspruch.
        XCTAssertTrue(Rules.readingProblem(1500, at: date(2026, 12, 31).timeIntervalSince1970, trips: trips, readings: start, vehicleID: "v1"))
        XCTAssertEqual(Rules.readingConflicts(trips, readings: start + [reading(1500, date(2026, 12, 31))], vehicleID: "v1").count, 1)
    }

    /// Jahresbücher: täglich gefahren, monatlich abgelesen, der Standort misst 0,5 bis 2 Prozent daneben, dazwischen fehlen Fahrten.
    /// Gezählt werden falsche Lücken und verdeckte echte, vor dem Ergänzen, danach und wenn jeden Monat ergänzt und dann abgelesen wird.
    func testYearBooksShowEveryRealGapAndNoOther() {
        var seed: UInt64 = 31
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        var wrong = 0, hidden = 0, real = 0, points = 0
        for book in 0..<12 {
            // Zu wenig gemessen, zu viel, am Rand der 2 Prozent und wechselnd.
            func error() -> Double {
                let size: Double = Double(50 + random(151)) / 10_000
                switch book % 4 {
                case 0: return -size
                case 1: return size
                default: return random(2) == 0 ? size : -size
                }
            }
            var exact: Double = 10_000
            var trips: [Trip] = []
            var monthly: [Trip] = []
            var readings = [reading(10_000, date(2026, 1, 1, 1))]
            var lost: [Int: Double] = [:]
            for month in 1...12 {
                var driven: Double = 0
                let gone: Int = random(3) == 0 ? 1 + random(27) : 0
                for day in 1...28 {
                    let km: Double = Double(100 + random(500)) / 10
                    exact += km
                    driven += km
                    if day == gone {
                        // Vergessen: deutlich mehr, als der Messfehler des Monats verdecken oder vortäuschen kann.
                        let trip: Double = 60 + Double(random(80))
                        exact += trip - km
                        lost[month] = trip
                        continue
                    }
                    let t = detected(date(2026, month, day), km: book % 4 == 2 ? km * 0.98 : (km * (1 + error()) * 10).rounded() / 10, minutes: 40, purpose: .privat)
                    trips.append(t)
                    monthly.append(t)
                }
                monthly = completed(monthly, readings)
                readings.append(reading(exact.rounded(.down), date(2026, month, 28, 20)))
            }
            real += lost.count
            for (name, list) in [("vorher", trips), ("nachher", completed(trips, readings)), ("monatlich", monthly)] {
                let year = facts(list.reversed(), readings, from: date(2026, 1, 1, 0), to: date(2027, 1, 1, 0))
                XCTAssertEqual(year.sum.driven, exact.rounded(.down) - 10_000, accuracy: 0.001, "\(book) \(name)")
                XCTAssertEqual(columnSum(year), exact.rounded(.down) - 10_000, accuracy: book % 4 == 2 ? 5 : 0.05)
                for month in 1...12 {
                    let gaps = Rules.gaps(list, readings: readings, vehicleID: "v1").filter {
                        cal.component(.month, from: Date(timeIntervalSince1970: $0.toTime)) == month
                    }
                    if lost[month] != nil {
                        if gaps.isEmpty { hidden += 1 }
                        wrong += max(0, gaps.count - 1)
                    } else {
                        wrong += gaps.count
                    }
                }
                points += year.check.count - year.check.gaps - year.check.incomplete
            }
        }
        XCTAssertGreaterThan(real, 20)
        XCTAssertEqual(wrong, 0, "falsche Lücken")
        XCTAssertEqual(hidden, 0, "verdeckte echte Lücken")
        XCTAssertEqual(points, 0, "falsche Punkte in der Prüfliste")
    }

    /// Der abgelesene Stand gleicht zufällig dem gerechneten vor der letzten Fahrt: Der bleibt gerechnet, es entsteht kein Widerspruch.
    func testReadingThatHappensToEqualAnEarlierCalculatedStand() {
        var trips: [Trip] = (1...29).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }
        trips += [detected(date(2026, 12, 29, 12), km: 10, purpose: .privat), detected(date(2026, 12, 30), km: 10, purpose: .privat)]
        trips = completed(trips, [reading(1000, date(2026, 12, 1, 1))])
        XCTAssertEqual([trips[29].odoEnd, trips[30].odoStart, trips[30].odoEnd], [1590, 1590, 1600])
        let readings = [reading(1000, date(2026, 12, 1, 1)), reading(1590, date(2026, 12, 31))]
        XCTAssertEqual(Rules.calculatedStands(of: trips[29], readings: readings, trips: trips), [1580, 1590])
        let result = facts(trips, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual([result.sum.missing, result.sum.difference, result.sum.driven], [0, -10, 590])
        XCTAssertEqual(result.check.count - result.check.incomplete, 0)
    }

    /// Eine Lücke mitten in der Kette wird geschlossen: Der übrige Messfehler wird dadurch nicht zur Lücke.
    func testClosingAGapInTheChainKeepsTheRestSmall() throws {
        let readings = [reading(1000, date(2026, 12, 1, 1)), reading(1611, date(2026, 12, 31))]
        var trips = completed((1...30).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }, readings)
        trips[14].deleted = true
        let gap = try XCTUnwrap(Rules.gaps(trips, readings: readings, vehicleID: "v1").first)
        XCTAssertEqual(Rules.gaps(trips, readings: readings, vehicleID: "v1").count, 1)
        XCTAssertEqual(gap.km, 20)
        trips.append(Rules.closingGap(trip(date(2026, 12, 15), odo: (gap.fromKm, gap.toKm), purpose: .privat), trips: trips, readings: readings))
        let result = facts(trips, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual([result.sum.missing, result.sum.difference, result.sum.driven], [0, 11, 611])
    }

    /// k10: Umbuchen in ein Fahrzeug mit ergänzten Fahrten und Löschen. Gerechnete Stände rücken nach, abgelesene bleiben.
    @MainActor
    func testMovingAndDeletingRecalculatesOnlyCalculatedStands() throws {
        let store = makeStore("move")
        let one = store.activeVehicleID
        let two = Vehicle(name: "Zwei", plate: "BI-ZW 2")
        store.saveVehicle(two)
        store.addReading(reading(1000, date(2026, 12, 1), vehicle: one))
        store.addReading(reading(1100, date(2026, 12, 20), vehicle: one))
        store.addReading(reading(85_000, date(2026, 12, 1), vehicle: two.id))
        store.addReading(reading(85_100, date(2026, 12, 20), vehicle: two.id))
        for (id, days) in [(one, [2, 4, 6]), (two.id, [3, 5])] {
            for day in days {
                var t = detected(date(2026, 12, day), km: 20, purpose: .privat)
                t.vehicleID = id
                store.add(t)
                let saved = try XCTUnwrap(store.trips.first { $0.id == t.id })
                let proposal = try XCTUnwrap(Rules.odoProposal(for: saved, trips: store.trips, readings: store.readings))
                XCTAssertTrue(store.update(Rules.taking(proposal, for: saved), reason: "Stände"))
            }
        }
        // Eine Fahrt mit abgelesenen Ständen danach darf sich nie ändern.
        let own = trip(date(2026, 12, 18), odo: (85_070, 85_090), purpose: .privat, vehicle: two.id)
        store.add(own)
        func stands(_ id: String) -> [[Double]] {
            store.trips.filter { !$0.deleted && $0.vehicleID == id }.sorted { $0.startTime < $1.startTime }.map { [$0.odoStart ?? 0, $0.odoEnd ?? 0] }
        }
        func gapKm(_ id: String) -> Double { Rules.gaps(store.trips, readings: store.readings, vehicleID: id).reduce(0) { $0 + $1.km } }
        func clean(_ id: String) -> Bool {
            !Rules.spans(store.trips, readings: store.readings, vehicleID: id).contains { $0.isDoubled || $0.isDeviation }
        }
        XCTAssertEqual([gapKm(one), gapKm(two.id)], [40, 40])

        // (a) Die Fahrt vom 4.12. gehört ins andere Fahrzeug.
        func move(_ day: Int) throws {
            var draft = try XCTUnwrap(store.trips.first { $0.start == date(2026, 12, day) && $0.vehicleID == one })
            draft.vehicleID = two.id
            draft = Rules.movedVehicle(draft, from: one, trips: store.trips, readings: store.readings)
            XCTAssertTrue(store.update(draft, reason: "anderes Auto"))
        }
        try move(4)
        XCTAssertEqual(stands(one), [[1000, 1020], [1020, 1040]])
        XCTAssertEqual(stands(two.id), [[85_000, 85_020], [85_020, 85_040], [85_040, 85_060], [85_070, 85_090]])
        XCTAssertEqual([gapKm(one), gapKm(two.id)], [60, 20])
        XCTAssertTrue(clean(one) && clean(two.id))

        // (b) Im alten Fahrzeug eine frühere Fahrt löschen, dann die nächste umbuchen.
        let first = try XCTUnwrap(store.trips.first { $0.start == date(2026, 12, 2) })
        XCTAssertTrue(store.delete(first, reason: "doppelt"))
        try move(6)
        XCTAssertTrue(stands(one).isEmpty)
        XCTAssertEqual(gapKm(one), 100)
        XCTAssertEqual(stands(two.id).last, [85_070, 85_090], "abgelesen bleibt")
        XCTAssertFalse(stands(two.id).flatMap { $0 }.contains { $0 > 0 && $0 < 85_000 })
        XCTAssertEqual(store.readings.map(\.value).sorted(), [1000, 1100, 85_000, 85_100])
        XCTAssertNil(store.chainProblem)
        XCTAssertTrue(store.chain.entries.contains { $0.reason == T("reason.recalculated") })
    }

    /// k10 (b) allein: Der Beginn passt nach dem Löschen nicht mehr zum Buch des alten Fahrzeugs.
    func testCalculatedStandsNeverMoveToAnotherVehicle() {
        var t = trip(date(2026, 12, 6), odo: (1020, 1040), purpose: .privat, vehicle: "v2")
        t.gpsKm = 20
        t.markEstimated(1020)
        t.markEstimated(1040)
        let readings = [reading(1000, date(2026, 12, 1)), reading(86_000, date(2026, 12, 1), vehicle: "v2")]
        let moved = Rules.movedVehicle(t, from: "v1", trips: [], readings: readings)
        XCTAssertEqual([moved.odoStart, moved.odoEnd], [86_000, 86_020])
        // Kennt das neue Fahrzeug keinen Stand, bleiben die Stände offen und die Kilometer erhalten.
        t.gpsKm = nil
        let unknown = Rules.movedVehicle(t, from: "v1", trips: [], readings: [readings[0]])
        XCTAssertNil(unknown.odoStart ?? unknown.odoEnd)
        XCTAssertEqual(unknown.distance, 20)
    }

    /// k11: 0,9 km am Tag, jeden Tag abgelesen. Kein Tag fällt auf, das Jahr schon.
    func testSmallDifferencesOfAYearAreAPoint() {
        var trips: [Trip] = []
        var odo: Double = 1000
        var readings = [reading(odo, date(2026, 1, 1, 1))]
        for month in 1...12 {
            for day in 1...28 {
                trips.append(detected(date(2026, month, day), km: 20, purpose: .privat))
                odo += 20.9
                readings.append(reading(odo, date(2026, month, day, 20)))
            }
        }
        let year = facts(trips, readings, from: date(2026, 1, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(year.check.gaps, 0)
        XCTAssertEqual(year.check.driftKm, 336 * 0.9, accuracy: 0.001)
        XCTAssertEqual(year.check.count - year.check.incomplete, 1)
        let day = facts(trips, readings, from: date(2026, 3, 3, 0), to: date(2026, 3, 4, 0))
        XCTAssertEqual(day.check.count - day.check.incomplete, 0)
    }

    /// k12: gemessen 100 km, Tacho lässt 90 zu. Der Unterschied bleibt nach dem Übernehmen sichtbar.
    func testCutProposalStaysVisible() throws {
        let readings = [reading(1000, date(2026, 12, 1)), reading(1090, date(2026, 12, 31))]
        let t = detected(date(2026, 12, 5), km: 100, purpose: .privat)
        let interval = (from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(facts([t], readings, from: interval.from, to: interval.to).check.deviations, 1)
        let taken = Rules.taking(try XCTUnwrap(Rules.odoProposal(for: t, trips: [t], readings: readings)), for: t)
        XCTAssertEqual([taken.odoStart, taken.odoEnd, taken.cutEnd], [1000, 1090, 1090])
        XCTAssertEqual(Rules.kmDeviation(taken)?.measured, 100)
        let result = facts([taken], readings, from: interval.from, to: interval.to)
        XCTAssertEqual([result.check.deviations, result.check.count], [1, 1])
        XCTAssertEqual(result.sum.driven, 90)
        let note = T("trip.deviation.km", 100.0.kmShort, 90.0.kmShort)
        XCTAssertTrue(ReportBuilder.remarks(taken, facts: result).contains { $0.contains(note) })
        XCTAssertTrue(ReportBuilder.csv(facts: result, vehicle: car, style: .style(for: "de")).contains(note))
        // Alte Bücher ohne das Feld bleiben lesbar.
        let old = try JSONDecoder().decode(Trip.self, from: JSONEncoder().encode(t))
        XCTAssertNil(old.cutEnd)
        // Wer den Endstand selbst einträgt, für den gilt wieder die übliche Schwelle.
        var typed = taken
        typed.odoEnd = 1085
        XCTAssertNil(Rules.kmDeviation(typed))
        // Nach dem Bestätigen am Tacho bleibt der Unterschied sichtbar und der Stand gilt als abgelesen.
        var confirmed = taken
        confirmed.clearEstimate(1090)
        XCTAssertNotNil(Rules.kmDeviation(confirmed))
        XCTAssertFalse(confirmed.endIsCutEstimate)
    }

    // MARK: N4, k13 bis k15

    /// N4: „lückenlos“ und „Keine Angaben offen“ nur, wenn die Kilometer zum Tacho passen. 30 mal 33 km, Tacho 1.010 und 990.
    func testSeamlessNeedsMatchingOdometer() {
        let december = (from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        let bare: [Trip] = (1...30).map { detected(date(2026, 12, $0), km: 33, purpose: .privat) }
        for (total, shown) in [(1010.0, [20.0]), (990, []), (975, [-15])] {
            let readings = [reading(1000, date(2026, 12, 1, 1)), reading(1000 + total, date(2026, 12, 31))]
            // Mit Pflichtangaben, damit nur der Unterschied den Ausschlag gibt.
            let trips: [Trip] = completed(bare, readings).map { var t = $0; t.from = "A"; t.to = "B"; return t }
            let month = Rules.bookMonth(trips, readings: readings, vehicleID: "v1", now: date(2026, 12, 31, 20), calendar: cal)
            XCTAssertEqual(month?.differenceKm, shown, "\(total)")
            XCTAssertEqual(month?.isSeamless, shown.isEmpty, "\(total)")
            let result = facts(trips, readings, from: december.from, to: december.to)
            XCTAssertTrue(result.check.isEmpty, "\(total): der Unterschied zählt nicht als Aufgabe")
            XCTAssertEqual(result.differenceKm, shown)
            XCTAssertEqual(result.isComplete, shown.isEmpty)
        }
        XCTAssertEqual(ReportBuilder.differenceValue([20]), T("report.km", "+20").keptTogether)
    }

    /// N4: Alle 6 Tage abgelesen, je 5 km fehlen: auch dann nicht lückenlos. Heben sich Unterschiede auf, stehen beide da.
    func testSeamlessLooksAtEveryDifference() {
        func month(_ rest: [Double]) -> BookMonth? {
            var odo: Double = 1000
            var readings = [reading(odo, date(2026, 12, 1, 1))]
            var trips: [Trip] = []
            for (index, extra) in rest.enumerated() {
                for day in 1...5 { trips.append(detected(date(2026, 12, index * 5 + day), km: 50, purpose: .privat)) }
                odo += 250 + extra
                readings.append(reading(odo, date(2026, 12, index * 5 + 5, 20)))
            }
            trips = completed(trips, readings).map { var t = $0; t.from = "A"; t.to = "B"; return t }
            return Rules.bookMonth(trips, readings: readings, vehicleID: "v1", now: date(2026, 12, 31, 20), calendar: cal)
        }
        XCTAssertEqual(month([5, 5, 5, 5, 5])?.differenceKm, [25])
        XCTAssertEqual(month([5, 5, 5, 5, 5])?.isSeamless, false)
        XCTAssertEqual(month([5, -5])?.differenceKm, [5, -5])
        XCTAssertEqual(month([5, -5])?.isSeamless, false)
        XCTAssertEqual(month([0.4, -0.4])?.differenceKm, [])
        XCTAssertEqual(month([0, 0])?.isSeamless, true)
    }

    /// N4: Auch die Überschrift im Eingang sagt „Alles im Buch“ nur, wenn der Tacho dazu passt.
    @MainActor
    func testInboxHeadNamesTheDifference() throws {
        for (total, key) in [(122.0, "inbox.head.sorted"), (120, "inbox.head.done")] {
            let store = makeStore("head\(Int(total))")
            givePlate(store)
            store.addReading(reading(1000, date(2026, 12, 1), vehicle: store.activeVehicleID))
            var t = detected(date(2026, 12, 5), km: 120, purpose: .privat)
            t.vehicleID = store.activeVehicleID
            t.from = "A"
            t.to = "B"
            store.add(Rules.taking(try XCTUnwrap(Rules.odoProposal(for: t, trips: [], readings: store.readings)), for: t))
            store.addReading(reading(1000 + total, date(2026, 12, 6), vehicle: store.activeVehicleID))
            XCTAssertEqual(InboxState(store: store, open: [], now: date(2026, 12, 7)).title, T(key))
        }
    }

    /// k13: Ein mit „am Tacho nachgesehen“ bestätigter Beginn rückt nicht nach, wenn davor eine Fahrt dazukommt.
    @MainActor
    func testConfirmedStandNeverMoves() throws {
        for confirms in [true, false] {
            let store = makeStore("confirmed\(confirms)")
            let one = store.activeVehicleID
            let two = Vehicle(name: "Zwei", plate: "BI-ZW 2")
            store.saveVehicle(two)
            store.addReading(reading(1000, date(2026, 12, 1), vehicle: two.id))
            store.addReading(reading(500, date(2026, 12, 1), vehicle: one))
            func addTaken(_ day: Int, _ km: Double, _ vehicle: String) throws -> Trip {
                var t = detected(date(2026, 12, day), km: km, purpose: .privat)
                t.vehicleID = vehicle
                store.add(t)
                let next = Rules.taking(try XCTUnwrap(Rules.odoProposal(for: t, trips: store.trips, readings: store.readings)), for: t)
                XCTAssertTrue(store.update(Rules.inheritingEstimate(next, trips: store.trips, readings: store.readings), reason: "Stände"))
                return try XCTUnwrap(store.trips.first { $0.id == t.id })
            }
            let a = try addTaken(2, 20, two.id)
            let b = try addTaken(6, 30, two.id)
            XCTAssertEqual([a.odoEnd, b.odoStart, b.odoEnd], [1020, 1020, 1050])
            var x = try addTaken(4, 12, one)
            if confirms { XCTAssertTrue(store.confirmStand(1020, vehicleID: two.id)) }
            x.vehicleID = two.id
            x = Rules.movedVehicle(x, from: one, trips: store.trips, readings: store.readings)
            XCTAssertTrue(store.update(x, reason: "anderes Auto"))
            let after = try XCTUnwrap(store.trips.first { $0.id == b.id })
            XCTAssertEqual([after.odoStart, after.odoEnd], confirms ? [1020, 1050] : [1032, 1062])
            XCTAssertEqual(after.startIsEstimated, !confirms)
            // Kilometer gehen nicht verloren, und was nicht passt, bleibt sichtbar.
            XCTAssertEqual(store.trips.first { $0.id == x.id }?.distance, 12)
            let spans = Rules.spans(store.trips, readings: store.readings, vehicleID: two.id)
            XCTAssertEqual(Rules.visibleDifference(spans), confirms ? [-12] : [])
        }
    }

    /// k14: Die Liste hinter der Zeile enthält jeden Unterschied, ihre Summe ist die der Zeile.
    func testListOfDifferencesAddsUpToTheLine() {
        var trips: [Trip] = []
        var odo: Double = 1000
        var readings = [reading(odo, date(2026, 12, 1, 1))]
        for day in 1...28 {
            trips.append(detected(date(2026, 12, day), km: 20, purpose: .privat))
            odo += 20.9
            readings.append(reading(odo, date(2026, 12, day, 20)))
        }
        let result = facts(trips, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(result.check.driftKm, 25.2, accuracy: 0.001)
        XCTAssertEqual(result.differences.count, 28)
        XCTAssertEqual(result.differences.reduce(0) { $0 + $1.difference }, result.check.driftKm, accuracy: 0.001)
        XCTAssertEqual(result.differenceKm.first ?? 0, result.check.driftKm, accuracy: 0.001)
    }

    /// k15: Misst der Standort 2,5 oder 3 Prozent zu wenig, bleibt es eine Lücke, der Text nennt den möglichen Messfehler.
    func testGapsJustAboveTheLimitAreWordedCarefully() throws {
        for (share, careful) in [(0.025, true), (0.03, true), (0.06, false)] {
            let readings = [reading(1000, date(2026, 12, 1, 1)), reading(3000, date(2026, 12, 31))]
            let bare: [Trip] = (1...30).map { detected(date(2026, 12, $0), km: 2000 * (1 - share) / 30, purpose: .privat) }
            for trips in [bare, completed(bare, readings)] {
                let gaps = Rules.gaps(trips, readings: readings, vehicleID: "v1")
                XCTAssertEqual(gaps.count, 1, "\(share)")
                let gap = try XCTUnwrap(gaps.first)
                XCTAssertEqual(gap.mayBeMeasuring, careful, "\(share)")
                XCTAssertEqual(ReportBuilder.gapText(gap).contains(T("gap.maybe")), careful)
            }
        }
        // Eine ganz ohne Messung fehlende Fahrt ist nie ein Messfehler.
        let plain = [trip(date(2026, 12, 2), odo: (1000, 1020), purpose: .privat), trip(date(2026, 12, 3), odo: (1022, 1040), purpose: .privat)]
        XCTAssertEqual(Rules.gaps(plain, vehicleID: "v1").map(\.mayBeMeasuring), [false])
    }

    /// Älterer Rest: Widersprechen sich Stände, sagt der Bericht, dass die Summe abweichen kann.
    func testContradictingStandsAreAPoint() {
        let start = [reading(1000, date(2026, 12, 1, 1))]
        let trips = completed((1...30).map { detected(date(2026, 12, $0), km: 20, purpose: .privat) }, start)
        // Der Standort misst gut 3 Prozent zu viel: Der Tacho steht unter dem gerechneten Stand.
        let result = facts(trips, start + [reading(1580, date(2026, 12, 31))], from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertNotEqual(result.sum.driven, 580)
        XCTAssertGreaterThan(result.check.conflicts, 0)
        XCTAssertFalse(result.isComplete)
    }

    // MARK: N5 und k16: jeder Zustand des Eingangs und sein Satz

    /// Erkannte Fahrten zu 33 km, alle Stände übernommen: 1. bis 10. November, 1. bis 10. Dezember. Abgelesen am 1. und 29. November und
    /// am 5. Dezember; `november` und `december` sind die Kilometer, die der Tacho dort mehr zeigt. `read`: auch am 11. Dezember.
    @MainActor
    private func inboxStore(_ name: String, november: Double, december: Double, read: Bool, drivesInDecember: Bool = true) throws -> LogbookStore {
        let store = makeStore(name)
        givePlate(store)
        let id = store.activeVehicleID
        var odo: Double = 1000
        func readNow(_ time: Date) { store.addReading(reading(odo, time, vehicle: id), now: time) }
        func drive(_ month: Int, _ days: ClosedRange<Int>) throws {
            for day in days {
                var t = detected(date(2026, month, day), km: 33, purpose: .privat)
                t.vehicleID = id
                t.from = "A"
                t.to = "B"
                let proposal = try XCTUnwrap(Rules.odoProposal(for: t, trips: store.trips, readings: store.readings))
                store.add(Rules.inheritingEstimate(Rules.taking(proposal, for: t), trips: store.trips, readings: store.readings), now: t.end)
                odo += 33
            }
        }
        readNow(date(2026, 11, 1, 1))
        try drive(11, 1...10)
        odo += november
        if drivesInDecember || read { readNow(date(2026, 11, 29)) }
        guard drivesInDecember else { return store }
        try drive(12, 1...5)
        odo += december
        readNow(date(2026, 12, 5, 20))
        try drive(12, 6...10)
        if read { readNow(date(2026, 12, 11, 20)) }
        return store
    }

    private struct Sentence {
        var read: Bool
        var november: Double
        var december: Double
        var title: String
        var lines: [String] = []
        /// Unterschied unter dem Monatsbild.
        var below: [Double] = []
        var seamless = false
    }

    /// Alle Zustände: abgelesen oder nicht, Unterschied oder Lücke im vorigen und in diesem Monat, mit und ohne offene Fahrt.
    @MainActor
    func testEveryStateOfTheInboxHasItsSentence() throws {
        let now = date(2026, 12, 20)
        let done = T("inbox.head.done"), sorted = T("inbox.head.sorted"), unread = T("inbox.unread")
        let november: String = date(2026, 11, 1).monthTitle
        let differs: String = november + ": " + T("report.difference") + " " + ReportBuilder.differenceValue([5])
        let lacks: String = november + ": " + T("gap.missing", 40.0.kmShort)
        let hole: String = T("gap.title", 40.0.kmShort), between: String = T("inbox.head.gaps")
        let table: [Sentence] = [
            // Abgelesen
            Sentence(read: true, november: 0, december: 0, title: done, seamless: true),
            Sentence(read: true, november: 0, december: 3, title: sorted, below: [3]),
            Sentence(read: true, november: 5, december: 0, title: sorted, lines: [differs], seamless: true),
            Sentence(read: true, november: 5, december: 3, title: sorted, lines: [differs], below: [3]),
            Sentence(read: true, november: 40, december: 0, title: sorted, lines: [lacks], seamless: true),
            Sentence(read: true, november: 40, december: 3, title: sorted, lines: [lacks], below: [3]),
            // Seit der letzten Fahrt nicht abgelesen
            Sentence(read: false, november: 0, december: 0, title: sorted, lines: [unread]),
            Sentence(read: false, november: 0, december: 3, title: sorted, lines: [unread], below: [3]),
            Sentence(read: false, november: 5, december: 0, title: sorted, lines: [differs, unread]),
            Sentence(read: false, november: 5, december: 3, title: sorted, lines: [differs, unread], below: [3]),
            Sentence(read: false, november: 40, december: 0, title: sorted, lines: [lacks, unread]),
            Sentence(read: false, november: 40, december: 3, title: sorted, lines: [lacks, unread], below: [3]),
            // Eine Lücke in diesem Monat geht vor: Sie hat einen eigenen Knopf.
            Sentence(read: true, november: 0, december: 40, title: hole, lines: [between]),
            Sentence(read: true, november: 5, december: 40, title: hole, lines: [between]),
            Sentence(read: true, november: 40, december: 40, title: hole, lines: [between]),
            Sentence(read: false, november: 0, december: 40, title: hole, lines: [between]),
            Sentence(read: false, november: 5, december: 40, title: hole, lines: [between]),
            Sentence(read: false, november: 40, december: 40, title: hole, lines: [between])
        ]
        for (index, row) in table.enumerated() {
            let name = "Zeile \(index + 1)"
            let store = try inboxStore("state\(index)", november: row.november, december: row.december, read: row.read)
            let state = InboxState(store: store, open: store.openTrips, now: now)
            XCTAssertEqual(state.title, row.title, name)
            XCTAssertEqual(state.line, row.lines.isEmpty ? nil : row.lines.joined(separator: "\n"), name)
            XCTAssertEqual(state.needsReading, row.lines.contains(unread), name)
            let month = try XCTUnwrap(Rules.bookMonth(store.trips, readings: store.readings, vehicleID: store.activeVehicleID, now: now))
            XCTAssertEqual(month.isSeamless, row.seamless, name)
            XCTAssertEqual(month.differenceKm, row.below, name)
            // Mit einer offenen Fahrt zählt nur sie: kein Satz über das ganze Buch.
            var open = detected(date(2026, 12, 19), km: 10)
            open.vehicleID = store.activeVehicleID
            store.add(open)
            let waiting = InboxState(store: store, open: store.openTrips, now: now)
            XCTAssertEqual(waiting.kind, .open, name)
            XCTAssertEqual(waiting.title, TN("inbox.head.open", 1), name)
            XCTAssertFalse(waiting.needsReading, name)
        }
    }

    /// Ohne Kennzeichen ist die Prüfliste nicht leer, also heißt es auch nicht „Alles im Buch“.
    @MainActor
    private func givePlate(_ store: LogbookStore) {
        guard var vehicle = store.activeVehicle else { return XCTFail("kein Fahrzeug") }
        vehicle.plate = "BI-X 1"
        XCTAssertTrue(store.saveVehicle(vehicle))
    }

    // MARK: Eingang und Prüfliste sagen dasselbe

    /// Prüflisten aller Monate und Jahre mit Fahrten oder Ständen: genau die Zeiträume, die der Bericht anbietet.
    @MainActor
    private func checkLists(_ store: LogbookStore) -> [(period: ReportBuilder.Period, facts: ReportFacts)] {
        guard let vehicle = store.activeVehicle else { return [] }
        let dates: [Date] = store.trips.map(\.start) + store.readings.map { Date(timeIntervalSince1970: $0.time) }
        var result: [String: (period: ReportBuilder.Period, facts: ReportFacts)] = [:]
        for day in dates {
            for period in [ReportBuilder.month(containing: day), ReportBuilder.year(containing: day)] where result[period.title] == nil {
                result[period.title] = (period, ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval,
                                                            checks: store.checks))
            }
        }
        return Array(result.values)
    }

    /// N6: eine Fahrt vergessen, die nächste erkannt, ihr Ende abgelesen. Eingang und Monat nennen es und führen zur Fahrt.
    @MainActor
    func testDeviatingTripKeepsTheBookFromBeingWhole() throws {
        for (missing, isDeviating) in [(40.0, true), (8, true), (0, false)] {
            let store = makeStore("n6\(Int(missing))")
            givePlate(store)
            let id = store.activeVehicleID, now = date(2026, 12, 20)
            store.addReading(reading(1000, date(2026, 12, 1), vehicle: id), now: now)
            var t = detected(date(2026, 12, 5), km: 12, purpose: .privat)
            t.vehicleID = id
            t.from = "A"
            t.to = "B"
            t.odoStart = 1000
            t.odoEnd = 1012 + missing
            XCTAssertTrue(store.add(t, now: now))
            let state = InboxState(store: store, open: [], now: now)
            XCTAssertEqual(state.title, T(isDeviating ? "inbox.head.sorted" : "inbox.head.done"), "\(missing)")
            XCTAssertEqual(state.line, isDeviating ? TN("report.needs.deviations", 1) : nil)
            XCTAssertEqual(state.deviating?.id, isDeviating ? t.id : nil)
            XCTAssertEqual(state.isSeamless, !isDeviating)
            XCTAssertEqual(state.month?.isSeamless, !isDeviating)
            for (_, facts) in checkLists(store) { XCTAssertEqual(facts.check.count, isDeviating ? 1 : 0) }

            // Auch im nächsten Monat bleibt es stehen, bis es geklärt ist.
            let later = date(2027, 1, 20)
            var other = trip(date(2027, 1, 10), odo: (1012 + missing, 1032 + missing), purpose: .privat, vehicle: id)
            other.from = "A"
            other.to = "B"
            XCTAssertTrue(store.add(other, now: later))
            let next = InboxState(store: store, open: [], now: later)
            XCTAssertEqual([next.month?.back ?? -1, Int(next.month?.km ?? 0)], [0, 20], "Der Januar steht im Bild")
            XCTAssertEqual(next.title, T(isDeviating ? "inbox.head.sorted" : "inbox.head.done"), "\(missing)")
            XCTAssertEqual(next.isSeamless, !isDeviating)
        }
    }

    /// Eine Fahrt mit gemessenen `km`, vor der `missing` Kilometer vergessen wurden; Beginn und Ende abgelesen.
    @MainActor
    private func forgetful(_ name: String, km: Double, missing: Double) throws -> LogbookStore {
        let store = makeStore(name)
        givePlate(store)
        store.addReading(reading(1000, date(2026, 12, 1), vehicle: store.activeVehicleID), now: date(2026, 12, 1))
        var t = detected(date(2026, 12, 5), km: km, purpose: .privat)
        t.vehicleID = store.activeVehicleID
        t.from = "A"
        t.to = "B"
        t.odoStart = 1000
        t.odoEnd = 1000 + km + missing
        XCTAssertTrue(store.add(t, now: date(2026, 12, 5, 20)))
        return store
    }

    /// k20: „Tacho stimmt, Messung war ungenau“ schließt den Punkt ab, beide Zahlen bleiben, jede Änderung hebt die Angabe auf.
    @MainActor
    func testRightOdometerCanBeStated() throws {
        let now = date(2026, 12, 20)
        func state(_ store: LogbookStore) -> InboxState { InboxState(store: store, open: [], now: now) }
        let done = TN("inbox.head.checked", 1), sorted = T("inbox.head.sorted")
        let store = try forgetful("k20", km: 14, missing: 8)
        let id = try XCTUnwrap(store.trips.first).id
        let before = try XCTUnwrap(store.trips.first)
        XCTAssertEqual(state(store).title, sorted)
        XCTAssertTrue(store.confirmMeasure(id, now: now))
        XCTAssertFalse(store.confirmMeasure(id, now: now), "gilt schon")
        XCTAssertEqual([state(store).title, state(store).line], [done, nil])
        XCTAssertFalse(state(store).isSeamless)
        XCTAssertEqual(state(store).month?.isSeamless, false)
        XCTAssertEqual(state(store).checkedTripsText, ReportBuilder.checkedTripsText(1, [8]))
        XCTAssertFalse(state(store).hasDifferences, "Auf der Seite der Unterschiede stünde nichts")
        var plain = try XCTUnwrap(store.trips.first)
        plain.measureCheck = nil
        XCTAssertEqual(plain, before, "Es wird nichts umgerechnet")

        // Bericht, PDF-Kopf, Tabelle und Protokoll nennen beide Zahlen und das Datum, in Monat und Jahr.
        let km = T("trip.deviation.km", 14.0.kmShort, 22.0.kmShort)
        let note = T("trip.checked", now.dayYear)
        let vehicle = try XCTUnwrap(store.activeVehicle)
        for (period, facts) in checkLists(store) {
            XCTAssertTrue(facts.check.isEmpty)
            XCTAssertEqual(facts.sum.driven, 22, accuracy: 0.001)
            let remark = ReportBuilder.remarks(try XCTUnwrap(facts.trips.first), facts: facts).joined()
            let csv: String = ReportBuilder.csv(facts: facts, vehicle: vehicle)
            for text in [km, note] { XCTAssertTrue(remark.contains(text) && csv.contains(text), text) }
            let head = ReportBuilder.summary(facts, vehicle: vehicle, period: period, range: (1000, 1022))
            XCTAssertEqual(head.first { $0.0 == T("trip.checked.part") }?.1, ReportBuilder.checkedTripsText(1, [8]))
        }
        XCTAssertTrue(ChangeLog.text(try XCTUnwrap(store.changeLines(of: id).last).changes).contains(km))

        // Rückgängig, danach wieder.
        XCTAssertTrue(store.withdrawMeasure(id, now: now))
        XCTAssertEqual(state(store).title, sorted)
        XCTAssertEqual(store.changeLines(of: id).last?.entry.reason, T("reason.check.undone"))
        XCTAssertTrue(store.confirmMeasure(id, now: now))
        XCTAssertEqual(state(store).title, done)

        // Sicherung mit und ohne Angabe.
        let data = try XCTUnwrap(ReportBuilder.backup(store: store, now: now))
        let other = makeStore("k20load")
        XCTAssertTrue(other.restore(try XCTUnwrap(ReportBuilder.readBackup(data)), now: now))
        XCTAssertEqual(state(other).title, done)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(before), as: UTF8.self).contains("measureCheck"))

        // Jede Änderung an der Fahrt hebt sie auf, auch eine an Zweck oder Notiz.
        let changes: [(String, (inout Trip) -> Void)] = [
            ("Ziel", { $0.to = "C" }), ("Notiz", { $0.note = "x" }), ("Zweck", { $0.purpose = .commute }),
            ("Ende", { $0.odoEnd = 1023 }), ("Messung", { $0.gpsKm = 13 }), ("Zeit", { $0.endTime += 60 })
        ]
        for (index, change) in changes.enumerated() {
            let copy = try forgetful("k20change\(index)", km: 14, missing: 8)
            let tripID = try XCTUnwrap(copy.trips.first).id
            XCTAssertTrue(copy.confirmMeasure(tripID, now: now))
            var next = try XCTUnwrap(copy.trips.first)
            change.1(&next)
            XCTAssertTrue(copy.update(next, reason: "geändert", now: now))
            XCTAssertNil(copy.trips.first?.measureCheck, change.0)
            XCTAssertEqual([state(copy).title, state(copy).line], [sorted, TN("report.needs.deviations", 1)], change.0)
            XCTAssertTrue(ChangeLog.text(try XCTUnwrap(copy.changeLines(of: tripID).last).changes).contains(T("difference.state.open")), change.0)
            // Auch am Speicher vorbei gilt eine fremde Bestätigung nicht.
            next.measureCheck = try XCTUnwrap(store.trips.first?.measureCheck)
            XCTAssertNil(Rules.measureCheckTime(next, measured: 14), change.0)
        }
        // Ohne deutliche Abweichung gibt es nichts zu bestätigen.
        let fine = try forgetful("k20fine", km: 14, missing: 2)
        XCTAssertFalse(fine.confirmMeasure(try XCTUnwrap(fine.trips.first).id, now: now))
    }

    /// k21: 4 km vor einer Fahrt von 12 km, 12 km vor einer von 80 km: nicht mehr „lückenlos“, und die Prüfliste nennt es.
    @MainActor
    func testShortForgottenTripIsNoticed() throws {
        let now = date(2026, 12, 20)
        for (km, missing, isPoint) in [(12.0, 4.0, true), (80, 12, true), (80, 4, true), (12, 3, false), (80, 2, false)] {
            let store = try forgetful("k21\(Int(km))\(Int(missing))", km: km, missing: missing)
            let state = InboxState(store: store, open: [], now: now)
            let name = "\(missing) vor \(km)"
            XCTAssertEqual(state.title, T(isPoint ? "inbox.head.sorted" : "inbox.head.done"), name)
            XCTAssertEqual(state.isSeamless, !isPoint, name)
            for (_, facts) in checkLists(store) { XCTAssertEqual(facts.check.count, isPoint ? 1 : 0, name) }
        }
    }

    /// k21: Ist der Beginn nur gerechnet, steckt in der Fahrt der Messfehler aller Fahrten seit dem Ablesen. Er ist kein Prüfpunkt,
    /// „lückenlos“ heißt es trotzdem nicht, und die Tabelle nennt beide Zahlen.
    func testMeasuringErrorBeforeAReadEndIsNoPoint() throws {
        var trips: [Trip] = []
        for day in 2...6 {
            var t = trip(date(2026, 12, day), odo: (1000 + Double(day - 2) * 30, 1030 + Double(day - 2) * 30), purpose: .privat, vehicle: car.id)
            t.from = "A"
            t.to = "B"
            t.gpsKm = 30
            t.odoEstimates = [1000, 1030, 1060, 1090, 1120, 1150].filter { $0 == t.odoStart || $0 == t.odoEnd }
            trips.append(t)
        }
        // Am Ende der fünften Fahrt abgelesen: 4 km mehr, bei 150 km seit dem Ablesen gewöhnlich.
        trips[4].odoEnd = 1154
        trips[4].odoEstimates = [1120]
        let readings = [reading(1000, date(2026, 12, 1))]
        let doubt = try XCTUnwrap(Rules.kmDoubts(trips, readings: readings, vehicleID: car.id).first)
        XCTAssertFalse(doubt.isPoint)
        let month = try XCTUnwrap(Rules.bookMonth(trips, readings: readings, vehicleID: car.id, now: date(2026, 12, 20), calendar: cal))
        XCTAssertTrue(month.isSettled)
        XCTAssertFalse(month.isSeamless)
        let result = facts(trips, readings, from: date(2026, 12, 1, 0), to: date(2027, 1, 1, 0))
        XCTAssertEqual(result.check.deviations, 0)
        XCTAssertEqual(ReportBuilder.remarks(trips[4], facts: result), [T("trip.deviation.km", 30.0.kmShort, 34.0.kmShort), T("trip.estimated")])
        // Wurde kurz davor abgelesen, erklärt der Messfehler es nicht mehr.
        let later = readings + [reading(1120, date(2026, 12, 6, 1))]
        XCTAssertEqual(Rules.kmDoubts(trips, readings: later, vehicleID: car.id).map(\.isPoint), [true])
    }

    /// Fund 40: alte gegen neue Meldegrenze mit Zufallswerten, auch extremen. Keine Stelle ist milder.
    func testNewTripLimitIsNeverMilder() {
        func old(_ trip: Trip) -> Bool {
            guard let a = trip.odoStart, let b = trip.odoEnd, b >= a, let km = trip.gpsKm ?? trip.routeKm, km > 0 else { return false }
            return abs(b - a - km) > (trip.endIsCut ? Rules.tolerance(km) : max(5, km * 0.2))
        }
        var seed: UInt64 = 20_261_229
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        var both = 0, stricter = 0
        for _ in 0..<20_000 {
            let km: Double = [0, 0.1, 1, 5, 25, 100, 1_000, 50_000][random(8)] * Double(1 + random(20)) / 10
            let more: Double = [0, 1, 3, 5, km * 0.03, km * 0.2, km, 10_000][random(8)] * [1, 1.001, 0.999, -1, -1.001, -0.5][random(6)]
            var t = trip(date(2026, 12, 2), odo: (1000, 1000 + max(-5, km + more)), purpose: .privat, vehicle: car.id)
            if random(5) == 0 { t.routeKm = km } else { t.gpsKm = km }
            if random(5) == 0 { t.cutEnd = t.odoEnd }
            if random(3) == 0 { t.odoEstimates = [1000] }
            var past = trip(date(2026, 12, 1), odo: (0, 1000), purpose: .privat, vehicle: car.id)
            past.odoEstimates = [0, 1000]
            let new: Bool = Rules.kmDeviation(t, trips: [past, t]) != nil
            XCTAssertTrue(new || !old(t), "milder: gemessen \(km), Unterschied \(more)")
            both += new && old(t) ? 1 : 0
            stricter += new && !old(t) ? 1 : 0
            // Strenger nur, wo der Tacho mehr zeigt als eine Messung.
            if new && !old(t) { XCTAssertTrue(more > 3 && t.gpsKm != nil) }
        }
        XCTAssertGreaterThan(both, 1000)
        XCTAssertGreaterThan(stricter, 100)
    }

    /// k21, Zufallsbücher: Gewöhnliche Messungenauigkeit meldet nicht ständig, vergessene 4 km gehen nicht als „lückenlos“ durch.
    /// Der Standort misst 0 bis 3 Prozent zu wenig, schwankt um 1 Prozent und verliert am Anfang bis 300 m; der Tacho zeigt ganze Kilometer.
    func testUsualMeasuringErrorsDoNotNag() {
        var seed: UInt64 = 20_261_230
        func random() -> Double {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double((seed >> 33) % 1_000_000) / 1_000_000
        }
        /// Jede wievielte Fahrt am Ende abgelesen wird; die anderen bekommen gerechnete Stände.
        for every in [1, 5, 10] {
            var drives = 0, points = 0, notes = 0, oldPoints = 0, forgotten = 0, silent = 0, silentBefore = 0
            for book in 0..<60 {
                let short: Double = 1 - Double(book % 4) / 100
                var real: Double = 1000 + random()
                var stand: Double = real.rounded(.down)
                var trips: [Trip] = []
                var isEstimated = false
                var missed = Set<UUID>()
                let readings = [reading(stand, date(2026, 1, 1, 1))]
                for index in 0..<100 {
                    let misses: Bool = book >= 30 && random() < 0.1
                    if misses { real += 4 }
                    let km: Double = 3 + random() * random() * 120
                    real += km
                    let start: Date = date(2026, 1, 2, 8).addingTimeInterval(Double(index) * 86_400)
                    var t = detected(start, km: (max(0.1, (km - random() * 0.3) * (short + (random() - 0.5) * 0.02)) * 10).rounded() / 10, minutes: 100, purpose: .privat)
                    t.vehicleID = car.id
                    t.odoStart = stand
                    if isEstimated { t.markEstimated(stand) }
                    isEstimated = (index + 1) % every != 0
                    stand = isEstimated ? (stand + (t.gpsKm ?? 0)).rounded() : max(stand, real.rounded(.down))
                    t.odoEnd = stand
                    if isEstimated { t.markEstimated(stand) }
                    if misses && !isEstimated { missed.insert(t.id) }
                    trips.append(t)
                }
                let doubts = Rules.kmDoubts(trips, readings: readings, vehicleID: car.id)
                let known = Set(doubts.map(\.trip.id))
                func wasPoint(_ t: Trip) -> Bool { abs(t.distance - (t.gpsKm ?? 0)) > max(5, (t.gpsKm ?? 0) * 0.2) }
                if book < 30 {
                    drives += trips.count
                    points += doubts.filter(\.isPoint).count
                    notes += doubts.filter { !$0.isPoint }.count
                    oldPoints += trips.filter(wasPoint).count
                } else {
                    forgotten += missed.count
                    silent += missed.subtracting(known).count
                    silentBefore += trips.filter { missed.contains($0.id) && !wasPoint($0) }.count
                }
            }
            print("Zufallsfahrten, jede \(every). abgelesen: \(drives) Fahrten, Punkte \(points) (alt \(oldPoints)), Vermerke \(notes); "
                + "vergessene 4 km \(forgotten), davon still \(silent) (alt \(silentBefore))")
            // Die alte Schwelle meldet bei gerechneten Ständen selbst schon; gemessen wird, was dazukommt.
            XCTAssertLessThan(Double(points - oldPoints), Double(drives) * 0.01, "jede \(every).")
            XCTAssertLessThan(Double(silent), Double(forgotten) * 0.35, "jede \(every).")
        }
    }

    /// k22: Der beruhigende Satz steht nur, wenn er für jede Lücke stimmt.
    func testReassuringSentenceNeedsEveryGap() {
        func gap(_ km: Double, _ maybe: Bool) -> OdometerGap {
            OdometerGap(afterTripID: nil, beforeTripID: nil, fromKm: 0, toKm: km, fromTime: 0, toTime: 1, mayBeMeasuring: maybe)
        }
        XCTAssertFalse(TaxCheck([], gaps: [gap(40, false), gap(10, true)]).allGapsMayBeMeasuring)
        XCTAssertTrue(TaxCheck([], gaps: [gap(9, true), gap(10, true)]).allGapsMayBeMeasuring)
        XCTAssertFalse(TaxCheck([], gaps: []).allGapsMayBeMeasuring)
    }

    /// Fehlt nur das Kennzeichen, nennt der Eingang genau das.
    @MainActor
    func testMissingPlateIsNamed() throws {
        let store = try inboxStore("plate", november: 0, december: 0, read: true)
        var vehicle = try XCTUnwrap(store.activeVehicle)
        vehicle.plate = " "
        store.saveVehicle(vehicle)
        let state = InboxState(store: store, open: [], now: date(2026, 12, 20))
        XCTAssertEqual([state.title, state.line], [T("inbox.head.sorted"), T("report.needs.plate")])
        XCTAssertTrue(state.plateMissing)
    }

    /// N7: 330 km gemessen. Wo die App selbst einen Messfehler für möglich hält, gibt es einen Weg ohne neue Fahrt.
    @MainActor
    func testDoubtfulGapCanBeCheckedAndIsNotCalledMissing() throws {
        let now = date(2026, 12, 20)
        for (more, isDoubt, isChecked) in [(8.0, false, true), (10, true, true), (15, false, false)] {
            let store = makeStore("n7\(Int(more))")
            givePlate(store)
            let id = store.activeVehicleID
            store.addReading(reading(1000, date(2026, 12, 1), vehicle: id), now: now)
            for day in 2...11 {
                var t = detected(date(2026, 12, day), km: 33, purpose: .privat)
                t.vehicleID = id
                t.from = "A"
                t.to = "B"
                let proposal = try XCTUnwrap(Rules.odoProposal(for: t, trips: store.trips, readings: store.readings))
                store.add(Rules.inheritingEstimate(Rules.taking(proposal, for: t), trips: store.trips, readings: store.readings), now: now)
            }
            store.addReading(reading(1330 + more, date(2026, 12, 12), vehicle: id), now: now)
            let before = InboxState(store: store, open: [], now: now)
            XCTAssertNotEqual(before.title, T("inbox.head.done"), "\(more)")
            XCTAssertEqual(before.title == T("gap.maybe.title", 10.0.kmShort), isDoubt, "\(more)")
            XCTAssertEqual(before.title == T("gap.title", 15.0.kmShort), more == 15, "\(more)")
            if isDoubt {
                // Im Januar wird der Dezember mit denselben vorsichtigen Worten genannt, und der Weg dorthin steht mit da.
                let probe = Rules.bookState(store.trips + [trip(date(2027, 1, 5), odo: (1340, 1360), purpose: .privat, vehicle: id)],
                                            readings: store.readings, vehicleID: id, now: date(2027, 1, 6))
                XCTAssertEqual(probe.other?.isDoubt, true)
                XCTAssertTrue(probe.hasDifferences)
            }
            let trips = store.trips
            let sum: Double? = checkLists(store).first?.facts.sum.driven
            let span = Rules.spans(store.trips, readings: store.readings, vehicleID: id).first { $0.section?.isCheckable ?? false && abs($0.gap.km) > 1 }
            XCTAssertEqual(span != nil, isChecked, "\(more)")
            guard let span else { continue }
            XCTAssertTrue(store.confirmDifference(span, vehicleID: id, now: now))
            let after = InboxState(store: store, open: [], now: now)
            XCTAssertEqual(after.title, TN("inbox.head.checked", 1), "\(more)")
            XCTAssertEqual(after.checkedText, ReportBuilder.checkedText(1, [more]))
            XCTAssertEqual(store.trips, trips)
            for (_, facts) in checkLists(store) {
                XCTAssertTrue(facts.check.isEmpty, "\(more)")
                XCTAssertEqual(facts.gaps, [])
                XCTAssertEqual(facts.checkedKm, [more])
                XCTAssertEqual(facts.sum.driven, sum ?? 0, accuracy: 0.001)
                XCTAssertEqual(facts.sum.difference, more, accuracy: 0.001)
            }
            // Zurückgenommen ist alles wie vorher.
            let checked = try XCTUnwrap(Rules.spans(store.trips, readings: store.readings, vehicleID: id, checks: store.checks).first { $0.checkedTime != nil })
            XCTAssertTrue(store.withdrawCheck(checked, vehicleID: id, now: now))
            XCTAssertEqual(InboxState(store: store, open: [], now: now).title, before.title)
        }
    }

    /// k19: Bestätigte Abweichungen werden zusammengezählt. 360-mal 2 km bleiben ein Prüfpunkt, zwölfmal 10 km nicht.
    @MainActor
    func testManyCheckedDifferencesAreAddedUp() throws {
        for (count, days, km, more, isDrift) in [(60, 1, 33.0, 2.0, true), (360, 1, 33, 2, true), (12, 30, 1000, 10, false)] {
            var odo: Double = 1000
            let first = date(2026, 1, 1, 1)
            func day(_ offset: Int, _ hour: Int) -> Date { cal.date(byAdding: DateComponents(day: offset, hour: hour - 1), to: first) ?? first }
            var readings = [reading(odo, first)]
            var trips: [Trip] = []
            for index in 0..<count {
                var t = detected(day(index * days, 9), km: km, minutes: 600, purpose: .privat)
                t.from = "A"
                t.to = "B"
                trips.append(t)
                odo += km + more
                readings.append(reading(odo, day(index * days, 22)))
            }
            trips = completed(trips, readings).map { var t = $0; t.from = "A"; t.to = "B"; return t }
            let open = Rules.spans(trips, readings: readings, vehicleID: car.id)
            let checks: [DifferenceCheck] = open.compactMap { Rules.check($0, trips: trips, readings: readings, vehicleID: car.id, now: day(364, 9)) }
            XCTAssertEqual(checks.count, count)
            var vehicle = car
            vehicle.plate = "BI-X 1"
            let year = ReportBuilder.year(containing: day(5, 9), calendar: cal)
            let facts = ReportFacts(trips, readings: readings, vehicle: vehicle, in: year.interval, checks: checks)
            let total = Double(count) * more
            XCTAssertEqual(facts.checked, count)
            XCTAssertEqual(facts.checkedKm.reduce(0, +), total, accuracy: 0.001)
            XCTAssertEqual(facts.check.driftKm, isDrift ? total : 0, accuracy: 0.001)
            let state = Rules.bookState(trips, readings: readings, vehicleID: car.id, now: day(364, 9), calendar: cal, checks: checks)
            XCTAssertEqual(state.isWhole, !isDrift)
            XCTAssertEqual(state.drift?.isYear, isDrift ? true : nil)
            // Summe in PDF-Kopf und Tabelle, ohne die Kilometerspalte zu verändern.
            let text = try XCTUnwrap(ReportBuilder.checkedText(count, [total]))
            let head = ReportBuilder.summary(facts, vehicle: vehicle, period: year, range: (1000, odo))
            XCTAssertEqual(head.first { $0.0 == T("difference.checked.part") }?.1, text)
            XCTAssertEqual(head.contains { $0.0 == T("report.needs.drift") }, isDrift)
            let csv: String = ReportBuilder.csv(facts: facts, vehicle: vehicle, style: .style(for: "de"))
            XCTAssertTrue(csv.contains(text))
            XCTAssertEqual(csv.contains(T("report.needs.drift")), isDrift)
            XCTAssertEqual(columnSum(facts), facts.sum.driven, accuracy: 0.11 * Double(count))
        }
    }

    /// Zufällige Bücher: „Alles im Buch“ nur, wenn die Prüfliste in jedem Monat und jedem Jahr leer ist, und mit ihr PDF und Tabelle.
    @MainActor
    func testWholeBookMeansEveryCheckListIsEmpty() throws {
        // Große Läufe nur von Hand: WEG_BOOKS="100-140".
        let wanted: [Int] = (ProcessInfo.processInfo.environment["WEG_BOOKS"] ?? "0-2").split(separator: "-").compactMap { Int($0) }
        let books = (wanted.first ?? 0)...(wanted.last ?? 2)
        var whole = 0, checked = 0, deviating = 0, drifting = 0, doubtful = 0, stated = 0, wholeStated = 0
        for book in books {
            var random = UInt64(book) &* 0x9E37_79B9_7F4A_7C15 &+ 1
            func next(_ limit: Int) -> Int {
                random ^= random << 13
                random ^= random >> 7
                random ^= random << 17
                return Int(random % UInt64(limit))
            }
            let store = makeStore("random\(book)")
            if book % 10 != 9 { givePlate(store) }
            let id = store.activeVehicleID
            let start = date(2026, 11, 20, 1)
            var odo: Double = 1000, now = start
            store.addReading(reading(odo, start, vehicle: id), now: start)
            /// So viel misst der Standort zu wenig.
            let short: Double = 1 - Double(next(4)) / 100
            /// Manche lesen fast täglich ab und bestätigen alles.
            let isCareful: Bool = book % 3 == 0
            /// Kurze Wege, bei denen täglich 1 km unter den Tisch fällt: einzeln eine Messabweichung, zusammen zu viel.
            let isLeaky: Bool = book % 6 == 0
            for step in 0..<45 {
                now = start.addingTimeInterval(Double(step + 1) * 86_400)
                switch next(isCareful ? 14 : 20) {
                case 0: odo += Double(1 + next(isCareful ? 3 : 45))
                case 1 where !isCareful:
                    if let t = store.trips.filter({ !$0.deleted }).last { store.delete(t, reason: "doppelt", now: now) }
                case 2 where !isCareful:
                    store.addReading(reading(odo - 30, now, vehicle: id), now: now)
                case 3 where !isCareful:
                    if var t = store.trips.filter({ !$0.deleted }).last {
                        t.gpsKm = (t.gpsKm ?? 0) + 7
                        store.update(t, reason: "Messung", now: now)
                    }
                default:
                    let km = Double(10 + next(isLeaky ? 10 : 90))
                    if isLeaky { odo += 1 }
                    let origin: Double = store.suggestedOdoStart(vehicleID: id) ?? odo
                    odo += km
                    var t = detected(now.addingTimeInterval(-7200), km: (km * short * 10).rounded() / 10, minutes: 60, purpose: .privat)
                    t.vehicleID = id
                    t.from = "A"
                    t.to = "B"
                    if next(5) == 0 {
                        // Beginn übernommen, Ende abgelesen: Eine vergessene Fahrt steckt jetzt in dieser.
                        t.odoStart = min(origin.rounded(), odo)
                        t.odoEnd = odo
                    } else if let proposal = Rules.odoProposal(for: t, trips: store.trips, readings: store.readings) {
                        t = Rules.inheritingEstimate(Rules.taking(proposal, for: t), trips: store.trips, readings: store.readings)
                    }
                    store.add(t, now: now)
                }
                if isCareful || next(3) == 0 { store.addReading(reading(odo, now, vehicle: id), now: now) }
                for doubt in Rules.kmDoubts(store.trips, readings: store.readings, vehicleID: id) where doubt.isOpen && book % 2 == 1 && step % 3 == 0 {
                    XCTAssertTrue(store.confirmMeasure(doubt.trip.id, now: now))
                    stated += 1
                }
                for span in Rules.spans(store.trips, readings: store.readings, vehicleID: id, checks: store.checks)
                    where (span.section?.isCheckable ?? false) && span.checkedTime == nil && (isCareful || next(2) == 0) {
                    store.confirmDifference(span, vehicleID: id, now: now)
                }
                let state = InboxState(store: store, open: store.openTrips, now: now)
                let isWhole: Bool = state.title == T("inbox.head.done") || state.title == TN("inbox.head.checked", state.checked)
                guard isWhole || state.isSeamless || step % 9 == 0 else { continue }
                let lists = checkLists(store)
                deviating += lists.contains { !$0.facts.deviations.isEmpty } ? 1 : 0
                drifting += lists.contains { $0.facts.check.driftKm != 0 && $0.facts.checked > 0 } ? 1 : 0
                doubtful += Rules.gaps(store.trips, readings: store.readings, vehicleID: id).contains(where: \.mayBeMeasuring) ? 1 : 0
                guard isWhole || state.isSeamless else { continue }
                whole += isWhole ? 1 : 0
                checked += store.checks.isEmpty ? 0 : 1
                wholeStated += lists.contains { !$0.facts.checkedTrips.isEmpty } ? 1 : 0
                for (period, facts) in lists where isWhole {
                    let name = "Buch \(book), Schritt \(step), \(period.title)"
                    XCTAssertTrue(facts.check.isEmpty, name)
                    XCTAssertEqual(facts.differenceKm, [], name)
                    let csv: String = ReportBuilder.csv(facts: facts, vehicle: store.activeVehicle ?? car)
                    let head: String = ReportBuilder.summary(facts, vehicle: store.activeVehicle ?? car, period: period, range: (nil, nil)).map { $0.0 }.joined()
                    for key in ["csv.gap.remark", "trip.conflict", "trip.overlap", "trip.deviation", "report.needs.drift"] {
                        // Eine bestätigte Fahrt nennt die Tabelle weiter, mit Datum.
                        if key == "trip.deviation" && !facts.checkedTrips.isEmpty { continue }
                        XCTAssertFalse(csv.contains(T(key)), name + key)
                        XCTAssertFalse(head.contains(T(key)), name + key)
                    }
                }
                // „lückenlos“ steht nur unter dem gezeigten Monat, aber nie neben einer beanstandeten Fahrt oder Bestätigung.
                if state.isSeamless {
                    XCTAssertTrue(store.checks.isEmpty && lists.allSatisfy { $0.facts.check.deviations == 0 && $0.facts.checkedTrips.isEmpty }, "Buch \(book), Schritt \(step)")
                }
            }
        }
        // Sonst prüfte der Test nichts.
        XCTAssertGreaterThan(whole, books.count)
        XCTAssertGreaterThan(checked, 0)
        XCTAssertGreaterThan(deviating, 0)
        XCTAssertGreaterThan(drifting, 0)
        print("Zufallsbücher: ganz \(whole), mit Bestätigung \(checked), abweichende Fahrt \(deviating), Summe \(drifting), Zweifel \(doubtful), "
            + "Tacho stimmt \(stated), damit ganz \(wholeStated)")
    }

    // MARK: Messabweichung geprüft

    /// Abschnitte mit einem Unterschied, wie auf der Seite „Unterschiede zum Tacho“.
    @MainActor
    private func open(_ store: LogbookStore) -> [StandSpan] {
        Rules.spans(store.trips, readings: store.readings, vehicleID: store.activeVehicleID, checks: store.checks)
            .filter { abs($0.difference) >= 0.05 && $0.checkedTime == nil }
    }

    /// Zustandstabelle, zweiter Teil: dieselben Bücher, nachdem alles bestätigt ist, was sich bestätigen lässt.
    @MainActor
    func testEveryStateOfTheInboxAfterChecking() throws {
        let now = date(2026, 12, 20)
        let done = T("inbox.head.done"), sorted = T("inbox.head.sorted"), unread = T("inbox.unread")
        let lacks: String = date(2026, 11, 1).monthTitle + ": " + T("gap.missing", 40.0.kmShort)
        func checked(_ count: Int) -> String { TN("inbox.head.checked", count) }
        let table: [(read: Bool, november: Double, december: Double, checks: Int, title: String, lines: [String], seamless: Bool)] = [
            (true, 0, 0, 0, done, [], true),
            (true, 0, 3, 1, checked(1), [], false),
            (true, 5, 0, 1, checked(1), [], false),
            (true, 5, 3, 2, checked(2), [], false),
            (true, 40, 0, 0, sorted, [lacks], true),
            (true, 40, 3, 1, sorted, [lacks], false),
            (false, 0, 3, 1, sorted, [unread], false),
            (false, 5, 0, 1, sorted, [unread], false),
            (false, 5, 3, 2, sorted, [unread], false),
            (false, 40, 3, 1, sorted, [lacks, unread], false)
        ]
        for (index, row) in table.enumerated() {
            let name = "Zeile \(index + 1)"
            let store = try inboxStore("checked\(index)", november: row.november, december: row.december, read: row.read)
            let before = store.trips
            var count = 0
            while let span = open(store).first(where: { $0.section?.isCheckable ?? false }), count < 9 {
                XCTAssertTrue(store.confirmDifference(span, vehicleID: store.activeVehicleID, now: now), name)
                count += 1
            }
            XCTAssertEqual(count, row.checks, name)
            let state = InboxState(store: store, open: [], now: now)
            XCTAssertEqual(state.title, row.title, name)
            XCTAssertEqual(state.line, row.lines.isEmpty ? nil : row.lines.joined(separator: "\n"), name)
            XCTAssertEqual(state.isSeamless, row.seamless, name)
            if row.december > 0 { XCTAssertEqual(state.month?.isSeamless, false, name) }
            XCTAssertEqual(state.month?.differenceKm, [], name)
            XCTAssertEqual(state.hasDifferences, row.checks > 0, name)
            XCTAssertEqual(store.trips, before, name + ": Es wird nichts umgerechnet")
        }
    }

    /// Nur kleine Unterschiede: bis zur Lücke, höchstens 10 km, und nur zwischen abgelesenen Ständen.
    func testOnlySmallDifferencesCanBeChecked() throws {
        func offered(_ trips: [Trip], _ readings: [OdometerReading]) -> [Bool] {
            Rules.spans(trips, readings: readings, vehicleID: car.id).filter { $0.isGap || abs($0.difference) > 0.001 }.map { span in
                let isOffered: Bool = Rules.check(span, trips: trips, readings: readings, vehicleID: car.id, now: date(2026, 12, 20)) != nil
                XCTAssertEqual(isOffered, span.section?.isCheckable, "Regel und Knopf")
                return isOffered
            }
        }
        /// `km` gemessen ohne Tachostand, der Tacho zeigt `more` mehr.
        func book(_ km: Double, _ more: Double) -> [Bool] {
            var drive = detected(date(2026, 12, 2), km: km, minutes: 120, purpose: .privat)
            drive.vehicleID = car.id
            return offered([drive], [reading(1000, date(2026, 12, 1)), reading(1000 + km + more, date(2026, 12, 3))])
        }
        XCTAssertEqual(book(100, 2), [true])
        XCTAssertEqual(book(100, -2), [true])
        XCTAssertEqual(book(100, 3), [true], "1 km und 2 Prozent des Tachos")
        XCTAssertEqual(book(100, 8), [false], "Lücke: Fahrt nachtragen oder Stand berichtigen")
        XCTAssertEqual(book(330, 10), [true], "Lücke, die auch ein Messfehler sein kann")
        XCTAssertEqual(book(330, -10), [true], "ebenso, wenn der Tacho weniger zeigt")
        XCTAssertEqual(book(330, 15), [false])
        XCTAssertEqual(book(10, 5), [false])
        XCTAssertEqual(book(900, 9.9), [true])
        XCTAssertEqual(book(900, 11), [false], "Mehr als 10 km nie, auch wenn es noch keine Lücke ist")
        // Im selben Abschnitt fehlen 40 km: erst die Lücke klären, dann den Rest von 2 km bestätigen.
        var first = trip(date(2026, 12, 2), minutes: 90, odo: (1000, 1100), purpose: .privat, vehicle: car.id)
        first.odoEstimates = [1100]
        var second = trip(date(2026, 12, 3), minutes: 90, odo: (1140, 1240), purpose: .privat, vehicle: car.id)
        second.odoEstimates = [1140, 1240]
        let start = reading(1000, date(2026, 12, 1)), end = reading(1242, date(2026, 12, 4))
        XCTAssertEqual(offered([first, second], [start, end]), [false, false])

        // Ohne eine Fahrt dazwischen ist jeder Kilometer eine Lücke.
        XCTAssertFalse(offered([], [reading(1000, date(2026, 12, 1)), reading(1005, date(2026, 12, 3))]).contains(true))
    }

    /// Bestätigen, zurücknehmen, und was eine Änderung im Abschnitt auslöst. Alles steht im Buch.
    @MainActor
    func testCheckFallsAwayWhenTheSectionChanges() throws {
        let now = date(2026, 12, 20)
        func fresh(_ name: String) throws -> LogbookStore {
            let store = try inboxStore(name, november: 5, december: 3, read: true)
            for span in open(store) { XCTAssertTrue(store.confirmDifference(span, vehicleID: store.activeVehicleID, now: now)) }
            XCTAssertEqual(store.checks.count, 2)
            return store
        }
        func reasons(_ store: LogbookStore) -> [String] { store.chain.entries.compactMap(\.reason) }

        // Rückgängig: eine Korrekturzeile, die andere Bestätigung bleibt; danach geht es noch einmal.
        let undone = try fresh("undo")
        let id = undone.activeVehicleID
        let span = try XCTUnwrap(Rules.spans(undone.trips, readings: undone.readings, vehicleID: id, checks: undone.checks).last { $0.checkedTime != nil })
        XCTAssertFalse(undone.confirmDifference(span, vehicleID: id, now: now), "schon bestätigt")
        XCTAssertTrue(undone.withdrawCheck(span, vehicleID: id, now: now))
        XCTAssertEqual(undone.checks.count, 1)
        XCTAssertEqual(reasons(undone).last, T("reason.check.undone"))
        XCTAssertFalse(undone.withdrawCheck(span, vehicleID: id, now: now))
        XCTAssertEqual(InboxState(store: undone, open: [], now: now).title, T("inbox.head.sorted"))
        XCTAssertTrue(undone.confirmDifference(try XCTUnwrap(open(undone).first), vehicleID: id, now: now))
        XCTAssertEqual(InboxState(store: undone, open: [], now: now).title, TN("inbox.head.checked", 2))
        XCTAssertNil(undone.chainProblem)

        // Zweck oder Ziel ändern nichts an den Kilometern.
        let same = try fresh("same")
        var renamed = try XCTUnwrap(same.trips.min { $0.startTime < $1.startTime })
        renamed.purpose = .commute
        renamed.to = "C"
        XCTAssertTrue(same.update(renamed, reason: "Ziel", now: now))
        XCTAssertEqual(same.checks.count, 2)

        // Eine Fahrt im November ändern, löschen, nachtragen oder den Stand berichtigen: nur dieser Abschnitt ist betroffen.
        let changes: [(String, (LogbookStore) throws -> Void)] = [
            ("gemessen", { store in
                var t = try XCTUnwrap(store.trips.min { $0.startTime < $1.startTime })
                t.gpsKm = (t.gpsKm ?? 33) + 1
                XCTAssertTrue(store.update(t, reason: "Messung", now: now))
            }),
            ("Zeit", { store in
                var t = try XCTUnwrap(store.trips.min { $0.startTime < $1.startTime })
                t.endTime += 60
                XCTAssertTrue(store.update(t, reason: "Zeit", now: now))
            }),
            ("gelöscht", { store in
                let t = try XCTUnwrap(store.trips.min { $0.startTime < $1.startTime })
                store.delete(t, reason: "doppelt", now: now)
            }),
            ("nachgetragen", { store in
                var t = self.detected(self.date(2026, 11, 20), km: 2, purpose: .privat)
                t.vehicleID = store.activeVehicleID
                XCTAssertTrue(store.add(t, now: now))
            }),
            ("Stand", { store in
                let line = try XCTUnwrap(store.readingLines.first { $0.reading.time == self.date(2026, 11, 29).timeIntervalSince1970 })
                var next = line.reading
                next.value -= 1
                XCTAssertTrue(store.correctReading(line, to: next, reason: "vertippt", now: now))
            }),
            ("abgelesen", { store in
                XCTAssertTrue(store.addReading(self.reading(1165, self.date(2026, 11, 5, 23), vehicle: store.activeVehicleID), now: now))
            })
        ]
        for (index, change) in changes.enumerated() {
            let store = try fresh("change\(index)")
            try change.1(store)
            XCTAssertFalse(store.checks.contains { $0.toTime <= date(2026, 11, 30).timeIntervalSince1970 }, change.0)
            XCTAssertEqual(reasons(store).filter { $0 == T("reason.check.lapsed") }.count, 2 - store.checks.count, change.0)
            XCTAssertNotEqual(InboxState(store: store, open: [], now: now).title, TN("inbox.head.checked", 2), change.0)
            XCTAssertNil(store.chainProblem, change.0)
        }
    }

    /// Bericht: Der Unterschied bleibt mit dem Datum der Bestätigung stehen, Summen und Stände bleiben gleich. Ein abgeschlossener
    /// Monat bekommt nur Zeilen im Änderungsprotokoll.
    @MainActor
    func testCheckIsNamedInReportAndLogOfAClosedMonth() throws {
        let store = try inboxStore("report", november: 5, december: 0, read: true)
        let id = store.activeVehicleID
        let vehicle = try XCTUnwrap(store.activeVehicle)
        let period = ReportBuilder.month(containing: date(2026, 11, 15))
        func facts() -> ReportFacts {
            ReportFacts(store.trips, readings: store.readings, vehicle: vehicle, in: period.interval, checks: store.checks)
        }
        func log(_ day: Date) -> [[String]] {
            ReportBuilder.changeRows(chain: store.chain, vehicles: store.vehicles, vehicleID: id,
                                     period: ReportBuilder.month(containing: day), trips: store.trips)
        }
        let before = facts(), entries = store.chain.entries, oldLog = log(date(2026, 11, 15))
        XCTAssertFalse(before.isComplete)
        let now = date(2026, 12, 20)
        XCTAssertTrue(store.confirmDifference(try XCTUnwrap(open(store).first), vehicleID: id, now: now))
        let after = facts()
        XCTAssertEqual(after.differences.map(\.difference), before.differences.map(\.difference))
        XCTAssertEqual(after.sum.difference, before.sum.difference, accuracy: 0.001)
        XCTAssertEqual(after.differenceKm, [])
        XCTAssertEqual(after.checked, 1)
        XCTAssertEqual(Array(store.chain.entries.dropLast()), entries, "Alles Frühere bleibt Zeile für Zeile stehen")

        let note: String = T("difference.checked", now.dayYear)
        let span = try XCTUnwrap(after.differences.first { $0.checkedTime != nil })
        XCTAssertTrue(ReportBuilder.differenceNote(span).hasSuffix(note))
        let csv: String = ReportBuilder.csv(facts: after, vehicle: vehicle)
        XCTAssertTrue(csv.contains(note))

        let added = log(date(2026, 11, 15))
        XCTAssertEqual(Array(added.dropLast()), oldLog)
        let row = try XCTUnwrap(added.last)
        XCTAssertTrue(row[0].hasPrefix(now.dayYear), "Zeitpunkt der Bestätigung")
        XCTAssertTrue(row[2].contains(ReportBuilder.differenceValue([5])))
        XCTAssertEqual(log(date(2026, 12, 15)).count, 0, "steht im Monat des Abschnitts")
        XCTAssertTrue(store.withdrawCheck(span, vehicleID: id, now: now))
        XCTAssertEqual(log(date(2026, 11, 15)).count, oldLog.count + 2)
        XCTAssertEqual(log(date(2026, 11, 15)).last?.last, T("reason.check.undone"))
    }

    /// Sicherung mit und ohne Bestätigung; ein Buch ohne sie liest sich wie bisher.
    @MainActor
    func testBackupWithAndWithoutChecks() throws {
        let now = date(2026, 12, 20)
        for isChecked in [false, true] {
            let store = try inboxStore("save\(isChecked)", november: 5, december: 0, read: true)
            if isChecked { XCTAssertTrue(store.confirmDifference(try XCTUnwrap(open(store).first), vehicleID: store.activeVehicleID, now: now)) }
            let data = try XCTUnwrap(ReportBuilder.backup(store: store, now: now))
            let payloads: [String] = store.chain.entries.map { String(decoding: $0.payload, as: UTF8.self) }
            XCTAssertEqual(payloads.contains { $0.hasPrefix("{\"check\"") }, isChecked)
            let other = makeStore("load\(isChecked)")
            XCTAssertTrue(other.restore(try XCTUnwrap(ReportBuilder.readBackup(data)), now: now))
            XCTAssertEqual(other.trips, store.trips)
            XCTAssertEqual(other.checks, store.checks)
            XCTAssertEqual(other.checks.count, isChecked ? 1 : 0)
            XCTAssertEqual(InboxState(store: other, open: [], now: now).title, isChecked ? TN("inbox.head.checked", 1) : T("inbox.head.sorted"))
            // Auch die nächste Eintragung lässt sie gelten.
            XCTAssertTrue(other.addReading(reading(1665, date(2026, 12, 19), vehicle: other.activeVehicleID), now: now))
            XCTAssertEqual(other.checks.count, isChecked ? 1 : 0)
        }
    }

    /// Im neuen Monat noch nicht gefahren: Der vorige steht im Bild, mit denselben Regeln.
    @MainActor
    func testInboxBeforeTheFirstTripOfTheMonth() throws {
        let now = date(2026, 12, 20)
        let november: String = date(2026, 11, 1).monthTitle
        let table: [(read: Bool, more: Double, title: String, line: String?, below: [Double])] = [
            (true, 0, "inbox.head.done", nil, []),
            (true, 5, "inbox.head.sorted", nil, [5]),
            (true, 40, "inbox.head.sorted", november + ": " + T("gap.missing", 40.0.kmShort), []),
            (false, 0, "inbox.head.sorted", T("inbox.unread"), [])
        ]
        for (index, row) in table.enumerated() {
            let store = try inboxStore("past\(index)", november: row.more, december: 0, read: row.read, drivesInDecember: false)
            let state = InboxState(store: store, open: [], now: now)
            XCTAssertEqual([state.title, state.line], [T(row.title), row.line], "\(index)")
            let month = try XCTUnwrap(Rules.bookMonth(store.trips, readings: store.readings, vehicleID: store.activeVehicleID, now: now))
            XCTAssertEqual(month.differenceKm, row.below)
            XCTAssertEqual(month.isSeamless, index == 0)
        }
    }

    /// Die übrigen Zustände: leer, unterwegs, Angaben fehlen, Stände widersprechen sich, Fahrten überschneiden sich.
    @MainActor
    func testInboxNamesOtherProblems() throws {
        let now = date(2026, 12, 20)
        let empty = makeStore("stateEmpty")
        XCTAssertEqual(InboxState(store: empty, open: [], now: now).title, T("inbox.head.first"))
        empty.addReading(reading(1000, date(2026, 12, 1), vehicle: empty.activeVehicleID))
        XCTAssertEqual(InboxState(store: empty, open: [], now: now).line, T("inbox.first.text", 1000.0.odo))

        let driving = try inboxStore("stateDriving", november: 0, december: 0, read: true)
        driving.startRecording(odoStart: 1660, now: now)
        XCTAssertEqual(InboxState(store: driving, open: [], now: now).kind, .running)

        let missing = try inboxStore("stateMissing", november: 0, december: 0, read: true)
        var bare = detected(date(2026, 12, 15), km: 10, purpose: .privat)
        bare.vehicleID = missing.activeVehicleID
        missing.add(bare)
        XCTAssertEqual(InboxState(store: missing, open: [], now: now).title, TN("inbox.incomplete.title", 1))

        // Vertippt: 100 km weniger als vorher abgelesen, in diesem oder im vorigen Monat.
        for (value, time) in [(1560.0, date(2026, 12, 12)), (1230, date(2026, 11, 12))] {
            let typo = try inboxStore("stateTypo\(Int(value))", november: 0, december: 0, read: true)
            typo.addReading(reading(value, time, vehicle: typo.activeVehicleID))
            let wrong = InboxState(store: typo, open: [], now: now)
            XCTAssertEqual([wrong.title, wrong.line], [T("inbox.head.sorted"), TN("report.needs.conflicts", 1)])
        }

        // Zwei Fahrten zur selben Zeit mit eigenen, abgelesenen Ständen.
        let twice = makeStore("stateTwice")
        givePlate(twice)
        for (index, odo) in [(1000.0, 1020.0), (1020, 1040)].enumerated() {
            twice.add(trip(date(2026, 12, 2).addingTimeInterval(Double(index) * 300), odo: odo, purpose: .privat, vehicle: twice.activeVehicleID))
        }
        let both = InboxState(store: twice, open: [], now: now)
        XCTAssertEqual([both.title, both.line], [T("inbox.head.sorted"), TN("report.needs.overlaps", 2)])
    }

    /// N5: 28 Fahrten mit übernommenen Vorschlägen, eine mit 40 km fehlt. Erst der abgelesene Stand entscheidet.
    func testSeamlessNeedsAReadingAfterTheLastTrip() {
        let start = [reading(1000, date(2026, 11, 1, 1))]
        let trips: [Trip] = completed((1...28).map { detected(date(2026, 11, $0), km: 33, purpose: .privat) }, start)
            .map { var t = $0; t.from = "A"; t.to = "B"; return t }
        func month(_ more: [OdometerReading], _ list: [Trip]? = nil) -> BookMonth? {
            Rules.bookMonth(list ?? trips, readings: start + more, vehicleID: "v1", now: date(2026, 11, 30), calendar: cal)
        }
        XCTAssertEqual(month([])?.isSeamless, false)
        // Zuletzt am 10. abgelesen reicht nicht, danach passend schon, mit fehlender Fahrt nicht.
        XCTAssertEqual(month([reading(1330, date(2026, 11, 10, 20))])?.isSeamless, false)
        XCTAssertEqual(month([reading(1924, date(2026, 11, 29))])?.isSeamless, true)
        XCTAssertEqual(month([reading(1964, date(2026, 11, 29))])?.isSeamless, false)
        // Auch ein selbst abgelesener Endstand zählt.
        var typed = trips
        typed[27].clearEstimate(1924)
        XCTAssertEqual(month([], typed)?.isSeamless, true)
    }

    /// k16: Der Unterschied eines früheren Monats bleibt stehen, bis er geklärt ist.
    @MainActor
    func testOlderDifferenceStaysUntilItIsSettled() throws {
        let store = try inboxStore("stateOlder", november: 5, december: 0, read: true)
        let id = store.activeVehicleID
        func book(_ now: Date) -> BookState { Rules.bookState(store.trips, readings: store.readings, vehicleID: id, now: now) }
        XCTAssertEqual(book(date(2026, 12, 20)).other?.differenceKm, [5])
        XCTAssertEqual(book(date(2027, 2, 20)).other?.differenceKm, [5])
        // Die vergessene Fahrt nachgetragen: geklärt.
        store.add(Rules.closingGap(trip(date(2026, 11, 20), odo: (1330, 1335), purpose: .privat, vehicle: id), trips: store.trips,
                                   readings: store.readings))
        XCTAssertNil(book(date(2026, 12, 20)).other)
        XCTAssertTrue(book(date(2026, 12, 20)).isWhole)
    }

    /// Gleiche Zeit, gleicher Tachostand: Die Reihenfolge hängt nicht davon ab, wie die Fahrten hereinkommen
    /// (Rückgängig, Sicherung).
    func testTripsWithSameTimeAndStandKeepAFixedOrder() {
        var first = trip(date(2026, 11, 2), odo: (100, 110), purpose: .privat)
        first.id = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        var second = first
        second.id = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
        XCTAssertTrue(Trip.inOrder(first, second))
        XCTAssertFalse(Trip.inOrder(second, first))
        XCTAssertFalse(Trip.inOrder(first, first))
        for list in [[first, second], [second, first]] {
            XCTAssertEqual(list.sorted(by: Trip.inOrder).map(\.id), [first.id, second.id])
            XCTAssertEqual(list.sorted(by: Trip.endsInOrder).map(\.id), [first.id, second.id])
        }
        XCTAssertEqual(Rules.spans([first, second], vehicleID: "v1"), Rules.spans([second, first], vehicleID: "v1"))
        XCTAssertEqual(Rules.gaps([first, second], vehicleID: "v1"), Rules.gaps([second, first], vehicleID: "v1"))
    }
}
