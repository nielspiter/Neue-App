import PhotoCore
import SwiftData
import XCTest
@testable import JagdKarte

/// „Sitz hier“, Sitzplan morgens/mittags/abends, Grenze aus KML und GPX, Revier für Mitjäger.
final class VorteileTests: XCTestCase {
    private let here = Coord(lat: 50.5, lon: 9.25)
    private let square = [Coord(lat: 50.49, lon: 9.24), Coord(lat: 50.49, lon: 9.26), Coord(lat: 50.51, lon: 9.26), Coord(lat: 50.51, lon: 9.24)]

    private func berlin() throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        return calendar
    }

    private func at(_ calendar: Calendar, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute)))
    }

    @MainActor
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Revier.self, Facility.self, Harvest.self, Sighting.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func defaults(_ name: String) throws -> UserDefaults {
        let result = try XCTUnwrap(UserDefaults(suiteName: name))
        result.removePersistentDomain(forName: name)
        return result
    }

    // MARK: Sitz hier

    @MainActor
    func testQuickSeat() throws {
        XCTAssertEqual(QuickSeat.name(existing: []), T("quick.name", 1))
        XCTAssertEqual(QuickSeat.name(existing: [T("quick.name", 1), "Eiche"]), T("quick.name", 2))
        let store = try container(), context = store.mainContext
        let free = try QuickSeat.add(name: " Sitz 1 ", winds: [.w], at: here, reviere: [], into: context)
        XCTAssertEqual(free.name, "Sitz 1")
        XCTAssertNil(free.revierID, "ohne Grenze")
        XCTAssertNil(free.sharedAt)
        XCTAssertEqual(WindFit.rate(wind: .w, good: free.goodWinds), .good)
        XCTAssertEqual(WindFit.rate(wind: .e, good: free.goodWinds), .bad)
        let revier = Revier(name: "A", boundary: square)
        context.insert(revier)
        let inside = try QuickSeat.add(name: "Sitz 2", winds: [.n], at: here, reviere: [revier], into: context)
        XCTAssertEqual(inside.revierID, revier.id)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Facility>()), 2)
    }

    // MARK: Sitzplan

    func testDayPartHours() throws {
        let calendar = try berlin()
        func hours(_ month: Int, _ day: Int) throws -> [Int] {
            let morning = try at(calendar, month, day, 9)
            return DayPlan.hours(on: morning, place: here, calendar: calendar).map { calendar.component(.hour, from: $0.date) }
        }
        XCTAssertEqual(try hours(12, 23), [8, 12, 16])
        XCTAssertEqual(try hours(6, 21), [5, 12, 21])
    }

    /// Für morgen: drei Urteile, jedes passend zum Wind seiner Stunde.
    func testDayPartVerdictsFollowHourlyWind() throws {
        let calendar = try berlin()
        let now = try at(calendar, 12, 22, 9, 30), start = try at(calendar, 12, 23, 0)
        let hourly = (0..<24).map { hour in
            WindStore.HourWind(date: start.addingTimeInterval(Double(hour) * 3600), direction: hour < 10 ? .w : hour < 14 ? .nw : .e, strength: 2)
        }
        let states = DayPlan.hours(on: start, place: here, calendar: calendar).map { DayPlan.state(at: $0.date, now: now, hourly: hourly, good: [.w]) }
        XCTAssertEqual(states, [.fit(.good), .fit(.borderline), .fit(.bad)])
        let eight = start.addingTimeInterval(8 * 3600)
        XCTAssertEqual(DayPlan.state(at: eight, now: now, hourly: [], good: [.w]), .unknown, "keine Vorhersage")
        XCTAssertEqual(DayPlan.state(at: eight, now: now, hourly: hourly, good: []), .unknown, "keine guten Winde")
        XCTAssertEqual(DayPlan.state(at: eight, now: eight.addingTimeInterval(3600), hourly: hourly, good: [.w]), .past)
        XCTAssertEqual(DayPlan.state(at: eight, now: eight.addingTimeInterval(1800), hourly: hourly, good: [.w]), .fit(.good), "laufende Stunde")
    }

    // MARK: Grenze aus Datei

    /// Dieselbe Grenze als KML (mit Namensraum-Kürzel, mehreren Flächen, CDATA) und als GPX.
    func testKMLAndGPXGiveTheSameBorder() throws {
        let ring = (square + square.prefix(1)).map { "\($0.lon),\($0.lat),0" }.joined(separator: " ")
        let small = "9.270,50.490,0 9.272,50.490,0 9.272,50.492,0 9.270,50.490,0"
        func polygon(_ points: String) -> String {
            "<kml:Polygon><kml:outerBoundaryIs><kml:LinearRing><kml:coordinates><![CDATA[\(points)]]></kml:coordinates></kml:LinearRing></kml:outerBoundaryIs></kml:Polygon>"
        }
        let kml = "<?xml version=\"1.0\"?><kml:kml xmlns:kml=\"http://www.opengis.net/kml/2.2\"><kml:Placemark><kml:name>A</kml:name>"
            + "<kml:MultiGeometry>\(polygon(small))\(polygon(ring))</kml:MultiGeometry></kml:Placemark></kml:kml>"
        let track = square.map { "<trkpt lat=\"\($0.lat)\" lon=\"\($0.lon)\"/>" }.joined()
        let gpx = "<?xml version=\"1.0\"?><gpx version=\"1.1\"><trk><name>A</name><trkseg>\(track)</trkseg></trk></gpx>"
        let areas = try BorderFile.read(Data(kml.utf8))
        XCTAssertEqual(areas.count, 2)
        let fromKML = try XCTUnwrap(areas.first), fromGPX = try XCTUnwrap(BorderFile.read(Data(gpx.utf8)).first)
        XCTAssertEqual(fromKML.points, fromGPX.points)
        XCTAssertEqual(fromKML.name, "A")
        XCTAssertEqual(Geo.hectares(fromKML.points), Geo.hectares(fromGPX.points), accuracy: 0.001)
    }

    // MARK: Mitjäger

    func testGuestProbeEndsAfterTomorrow() throws {
        let calendar = try berlin()
        let since = try at(calendar, 12, 22, 23)
        func locked(_ now: Date, access: Bool = false, shared: Date? = nil) -> Bool {
            GuestGate.locks(shared, hasAccess: access, now: now, calendar: calendar)
        }
        XCTAssertFalse(locked(since, shared: since))
        XCTAssertFalse(locked(try at(calendar, 12, 23, 23, 59), shared: since))
        XCTAssertTrue(locked(try at(calendar, 12, 24, 0), shared: since))
        XCTAssertFalse(locked(try at(calendar, 12, 30, 0), access: true, shared: since), "mit Abo")
        XCTAssertFalse(locked(try at(calendar, 12, 30, 0)), "eigene Sitze nie")
        // Ohne Urteil darf auch keine Zeile den fehlenden Wind verraten.
        XCTAssertNil(SeatText.mapLine(SeatOutlook(), good: [.n], wind: .e))
        XCTAssertNil(SeatText.mapNote(SeatOutlook(), good: [.n], wind: .e))
    }

    @MainActor
    func testShareToSecondDevice() throws {
        let revier = Revier(name: "Hirschberg", boundary: square)
        let seat = Facility(name: "Eiche", kind: .highSeat, at: here, goodWinds: [.w], revierID: revier.id)
        seat.note = "geheim"
        seat.lastCheck = Date()
        let elsewhere = Facility(name: "Zu Hause", kind: .highSeat, at: Coord(lat: 48, lon: 11))
        let text = try XCTUnwrap(RevierShare.json(revier, facilities: [seat, elsewhere]))
        XCTAssertFalse(text.contains("geheim"))
        XCTAssertFalse(text.contains("Zu Hause"))
        XCTAssertFalse(text.contains("harvests"))
        let data = Data(text.utf8)
        XCTAssertTrue(RevierShare.isShare(data))

        let store = try container(), context = store.mainContext, settings = try defaults("jk.share")
        defer { settings.removePersistentDomain(forName: "jk.share") }
        let first = Date(timeIntervalSince1970: 1_000_000)
        let report = try RevierShare.take(RevierShare.read(data), into: context, defaults: settings, now: first)
        XCTAssertEqual(report.added, 1)
        let got = try XCTUnwrap(context.fetch(FetchDescriptor<Facility>()).first)
        XCTAssertEqual(got.name, "Eiche")
        XCTAssertEqual(got.goodWinds, [.w])
        XCTAssertEqual(got.sharedAt, first)
        XCTAssertEqual(got.revierID, revier.id)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Revier>()).first?.boundary, square)

        // Noch einmal mit Änderung: auffrischen statt doppeln, die eigene Notiz bleibt, das Probieren beginnt nicht neu.
        got.note = "meins"
        seat.name = "Alte Eiche"
        let again = try XCTUnwrap(RevierShare.json(revier, facilities: [seat]))
        let second = try RevierShare.take(RevierShare.read(Data(again.utf8)), into: context, defaults: settings, now: first.addingTimeInterval(9 * 86_400))
        XCTAssertEqual(second.added, 0)
        XCTAssertEqual(second.updated, 1)
        XCTAssertEqual(got.name, "Alte Eiche")
        XCTAssertEqual(got.note, "meins")
        XCTAssertEqual(got.sharedAt, first)

        // Sicherung behält die Herkunft.
        let backup = Backup.json(reviere: try context.fetch(FetchDescriptor<Revier>()), facilities: [got], harvests: [], sightings: [])
        let other = try container()
        _ = try Backup.restore(Data(backup.utf8), into: other.mainContext, defaults: settings)
        XCTAssertNotNil(try other.mainContext.fetch(FetchDescriptor<Facility>()).first?.sharedAt)
        XCTAssertNotNil(try other.mainContext.fetch(FetchDescriptor<Revier>()).first?.sharedAt)
    }

    /// Eigenes bleibt unberührt, Fremdes und Kaputtes ändert nichts.
    @MainActor
    func testShareNeverTouchesOwnData() throws {
        let store = try container(), context = store.mainContext, settings = try defaults("jk.share.own")
        defer { settings.removePersistentDomain(forName: "jk.share.own") }
        let revier = Revier(name: "Meins", boundary: square)
        let seat = Facility(name: "Meiner", kind: .highSeat, at: here, goodWinds: [.n], revierID: revier.id)
        context.insert(revier)
        context.insert(seat)
        try context.save()
        let text = try XCTUnwrap(RevierShare.json(revier, facilities: [seat])).replacingOccurrences(of: "Meiner", with: "Fremd")
        let report = try RevierShare.take(RevierShare.read(Data(text.utf8)), into: context, defaults: settings)
        XCTAssertEqual(report.added + report.updated, 0)
        XCTAssertEqual(seat.name, "Meiner")
        XCTAssertNil(seat.sharedAt)
        XCTAssertNil(revier.sharedAt)

        func problem(_ string: String) -> RevierShare.Problem? {
            do { _ = try RevierShare.read(Data(string.utf8)); return nil } catch { return error as? RevierShare.Problem }
        }
        XCTAssertEqual(problem(""), .notAShare)
        XCTAssertEqual(problem(Backup.json(reviere: [revier], facilities: [seat], harvests: [], sightings: [])), .notAShare)
        XCTAssertEqual(problem(String(text.dropLast(20))), .notAShare)
        XCTAssertEqual(problem(text.replacingOccurrences(of: "\"version\":1", with: "\"version\":2")), .newer)
    }
}
