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
        XCTAssertEqual(Rules.mergeCandidate(after: a, in: [a, b, late, other])?.id, b.id)
        XCTAssertNil(Rules.mergeCandidate(after: b, in: [a, b, late]))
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
        XCTAssertEqual(withOdo.odoEnd, 1017.5)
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
        XCTAssertEqual(range.start, 105)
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
        let csv = ReportBuilder.csv(trips: [t], timeZone: TimeZone(identifier: "Europe/Berlin")!)
        let row = csv.split(separator: "\n")[1]
        XCTAssertTrue(row.hasPrefix("2026-12-02;2026-12-02T00:30:00+01:00"))
        XCTAssertEqual(Array(ReportBuilder.csvFile(trips: [t]).prefix(3)), [0xEF, 0xBB, 0xBF])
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
        XCTAssertEqual(other.headHash, store.headHash)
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
}
