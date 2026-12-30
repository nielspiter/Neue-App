import SwiftData
import PhotoCore
import XCTest
@testable import Hausrunde

/// 30.12.2026: Rückgängig statt Nachfrage, Speichern scheitert nicht mehr still, doppelt aufgenommene Läufe, Tage immer gregorianisch.
@MainActor
final class Runde16Tests: XCTestCase {
    private struct Voll: Error {}
    private let day = Date(timeIntervalSince1970: 1_800_000_000)
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func track(_ meters: Double = 5000, secPerKm: Double = 300) -> [GeoPoint] {
        stride(from: 0.0, through: meters, by: 10).map { GeoPoint(lat: 47.99 + $0 / 111_195, lon: 7.85, time: $0 / 1000 * secPerKm) }
    }

    @discardableResult
    private func save(_ number: Int, secPerKm: Double = 300) throws -> Activity {
        let points = track(secPerKm: secPerKm)
        return try Library.save(Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: 5 * secPerKm, distance: 5000, target: nil), context: context)
    }

    private func activities() throws -> [Activity] { try context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start)])) }
    private func routes() throws -> [HomeRoute] { try context.fetch(FetchDescriptor<HomeRoute>()) }

    // MARK: Rückgängig

    func testGeloeschteEinheitKommtAnIhrenPlatzZurueck() throws {
        try save(1)
        let two = try save(2, secPerKm: 290), id = two.id, route = try XCTUnwrap(two.routeID), points = two.points
        try save(3)
        let workout = UUID()
        two.healthID = workout
        two.ownWhole = true
        two.ended = two.start + 1500
        try context.save()
        let before = HealthLink.ignored
        defer { UserDefaults.standard.set(before.map(\.uuidString), forKey: HealthLink.ignoredKey) }

        let undo = UndoCenter(), copy = ActivityBackup(two), store = container.mainContext
        XCTAssertTrue(Library.delete(two, context: store))
        undo.propose("weg") { try copy.restore(in: store) }
        XCTAssertEqual(try activities().count, 2)
        XCTAssertTrue(HealthLink.ignored.contains(workout))

        undo.undo()
        XCTAssertNil(undo.offer)
        let all = try activities()
        XCTAssertEqual(all.count, 3)
        let back = all[1]
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.routeID, route)
        XCTAssertEqual(back.points, points)
        XCTAssertEqual(back.ownWhole, true)
        XCTAssertEqual(back.healthID, workout)
        XCTAssertEqual(back.ended, back.start + 1500)
        XCTAssertFalse(HealthLink.ignored.contains(workout), "gilt wieder als übernommen")
        try copy.restore(in: context)
        XCTAssertEqual(try activities().count, 3, "zweimal getippt, trotzdem nur einmal da")
    }

    func testAufgeloesteRundeKommtMitNamenUndLaeufenZurueck() throws {
        try save(1)
        try save(2)
        let route = try XCTUnwrap(try routes().first), id = route.id
        route.name = "Seerunde"
        try context.save()
        let copy = RouteBackup(route, activities: try activities())
        XCTAssertTrue(Library.remove(route, context: context))
        XCTAssertTrue(try activities().allSatisfy { $0.routeID == nil })
        try copy.restore(in: context)
        let back = try XCTUnwrap(try routes().first)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.name, "Seerunde")
        XCTAssertEqual(back.shape.count, RouteBook.shape(of: track()).count)
        XCTAssertEqual(Library.runs(of: back, in: try activities()).count, 2)
        XCTAssertNotNil(Library.best(of: back, in: try activities()))
        try copy.restore(in: context)
        XCTAssertEqual(try routes().count, 1)
    }

    func testAngebotBleibtWennDasZurueckholenScheitert() {
        let undo = UndoCenter()
        undo.propose("weg") { throw Voll() }
        undo.undo()
        XCTAssertNotNil(undo.offer)
        XCTAssertTrue(undo.hasFailed)
        undo.clear()
        XCTAssertNil(undo.offer)
        XCTAssertFalse(undo.hasFailed)
    }

    // MARK: Speichern scheitert

    func testNichtGesichertBleibtAllesWieVorher() throws {
        try save(1)
        let two = try save(2)
        defer { SaveNotice.shared.isShown = false }
        XCTAssertFalse(Library.delete(two, context: context) { _ in throw Voll() })
        XCTAssertEqual(try activities().count, 2)
        let route = try XCTUnwrap(try routes().first)
        SaveNotice.shared.isShown = false
        XCTAssertFalse(Library.remove(route, context: context) { _ in throw Voll() })
        XCTAssertTrue(SaveNotice.shared.isShown, "Lapio sagt es")
        XCTAssertEqual(try routes().count, 1)
        XCTAssertFalse(Library.deleteAll(context: context, keepsDraft: true) { _ in throw Voll() })
        XCTAssertEqual(try activities().count, 2)
    }

    // MARK: Doppelt aufgenommen

    func testUhrUndIPhoneZaehlenNurEinmal() {
        let own = Activity(start: day, sport: .run, distance: 5000, moving: 1500)
        own.ended = day + 1700
        let taken = HealthLink.taken([own], since: day - 86_400)
        func isTwin(_ from: TimeInterval, _ to: TimeInterval) -> Bool {
            taken.contains { HealthLink.isTwin($0, DateInterval(start: day + from, end: day + to)) }
        }
        XCTAssertTrue(isTwin(-20, 1680), "Uhr 20 s früher gestartet")
        XCTAssertTrue(isTwin(300, 1700), "Uhr erst später gestartet")
        XCTAssertFalse(isTwin(1700, 3400), "gleich danach zurückgelaufen")
        XCTAssertFalse(isTwin(-7200, 3600), "kurzes Stück während einer langen Wanderung")
        // Übernommen ohne Strecke: verdrängt die Aufnahme mit Strecke nicht.
        let bare = Activity(start: day, sport: .run, distance: 5000, moving: 1500, source: .health)
        XCTAssertTrue(HealthLink.taken([bare], since: day).isEmpty)
        let full = Activity(start: day, sport: .run, distance: 5000, moving: 1500, source: .health, points: track())
        XCTAssertEqual(HealthLink.taken([full], since: day).count, 1)
        XCTAssertTrue(HealthLink.taken([own], since: day + 3 * 86_400).isEmpty)
    }

    // MARK: Bestleistungen

    func testBestleistungenBleibenRichtig() async throws {
        let slow = try save(1, secPerKm: 320), fast = try save(2, secPerKm: 290)
        await Library.prepareBests([slow, fast])
        let bests = Library.personalBests([slow, fast], sport: .run)
        XCTAssertEqual(bests.map(\.meters), [1000, 5000])
        XCTAssertEqual(bests[1].time, 1450, accuracy: 3)
        XCTAssertEqual(Library.personalBests([slow], sport: .run)[1].time, 1600, accuracy: 3)
        XCTAssertTrue(Library.personalBests([slow, fast], sport: .ride).isEmpty)
    }

    // MARK: Tage und Kaufhinweise

    func testTageZaehlenGregorianisch() {
        XCTAssertEqual(Date.FormatStyle.appDate.calendar.identifier, .gregorian)
        let device = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(TextLanguage.calendar(device: device).identifier, .gregorian)
        XCTAssertTrue(day.formatted(.appDate.year()).contains("2027"))
    }

    func testOhneVerbindungHeisstEsNichtKeinKauf() {
        XCTAssertEqual(Purchases.RestoreOutcome.unreachable.note, T("me.restore.offline"))
        XCTAssertEqual(Purchases.RestoreOutcome.notFound.note, T("me.restore.none"))
        XCTAssertNil(Purchases.RestoreOutcome.cancelled.note)
    }
}
