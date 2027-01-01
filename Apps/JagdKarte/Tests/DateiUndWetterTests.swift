import PhotoCore
import SwiftData
import XCTest
@testable import JagdKarte

/// 28.12.2026: Grenze aus einer Datei, Temperatur und Regen im Ansitz.
final class DateiUndWetterTests: XCTestCase {
    /// Rechteck von etwa 1000 m mal 2000 m bei 50,5° Nord: 200 ha.
    private let corners: [Coord] = {
        let lat = 1000 / 111_320.0, lon = 2000 / (111_320.0 * cos((50.5 + lat / 2) * .pi / 180))
        return [Coord(lat: 50.5, lon: 9.25), Coord(lat: 50.5, lon: 9.25 + lon), Coord(lat: 50.5 + lat, lon: 9.25 + lon), Coord(lat: 50.5 + lat, lon: 9.25)]
    }()

    private func list(_ points: [Coord]) -> String { points.map { "\($0.lon),\($0.lat),0" }.joined(separator: "\n  ") }

    private func kml(_ inside: String) -> Data {
        Data("""
        <?xml version="1.0" encoding="UTF-8"?>
        <kml xmlns="http://www.opengis.net/kml/2.2"><Document><name>Datei</name>\(inside)</Document></kml>
        """.utf8)
    }

    private func polygon(_ name: String, _ points: [Coord], hole: String = "") -> String {
        "<Placemark><name>\(name)</name><Polygon><outerBoundaryIs><LinearRing><coordinates>\(list(points + points.prefix(1)))</coordinates>"
            + "</LinearRing></outerBoundaryIs>\(hole)</Polygon></Placemark>"
    }

    private func gpx(_ inside: String) -> Data {
        Data("<?xml version=\"1.0\"?><gpx version=\"1.1\" xmlns=\"http://www.topografix.com/GPX/1/1\">\(inside)</gpx>".utf8)
    }

    private func track(_ points: [Coord]) -> String {
        points.map { "<trkpt lat=\"\($0.lat)\" lon=\"\($0.lon)\"><ele>300</ele></trkpt>" }.joined()
    }

    func testGrenzeAusKML() throws {
        let point = "<Placemark><name>Kanzel</name><Point><coordinates>9.26,50.505</coordinates></Point></Placemark>"
        let shapes = try BorderFile.read(kml(point + polygon("Hirschberg", corners)))
        XCTAssertEqual(shapes.count, 1)
        let shape = try XCTUnwrap(shapes.first)
        XCTAssertEqual(shape.name, "Hirschberg")
        XCTAssertEqual(shape.points, corners, "Schlusspunkt gehört nicht dazu, Länge und Breite nicht vertauscht")
        XCTAssertFalse(shape.hasHoles)
        XCTAssertEqual(Revier(name: shape.name, boundary: shape.points).hectares, 200, accuracy: 1)
    }

    /// Mehrere Flächen: die größte zuerst. Ein Loch wird gemeldet, nicht als Grenze genommen.
    func testMehrereFlaechenUndLoch() throws {
        let small = corners.map { Coord(lat: 50.5 + ($0.lat - 50.5) / 2, lon: 9.25 + ($0.lon - 9.25) / 2) }
        let hole = "<innerBoundaryIs><LinearRing><coordinates>\(list(small))</coordinates></LinearRing></innerBoundaryIs>"
        let shapes = try BorderFile.read(kml(polygon("Klein", small) + polygon("Groß", corners, hole: hole)))
        XCTAssertEqual(shapes.map(\.name), ["Groß", "Klein"])
        XCTAssertEqual(shapes.map(\.hasHoles), [true, false])
        XCTAssertEqual(shapes[0].points, corners)
    }

    /// Ein abgegangener Weg in zwei Stücken, mit Hunderten Punkten: dieselbe Fläche mit wenigen Punkten.
    func testGrenzeAusGPX() throws {
        let walk = corners.indices.flatMap { i -> [Coord] in
            let a = corners[i], b = corners[(i + 1) % corners.count]
            return (0..<300).map { Coord(lat: a.lat + (b.lat - a.lat) * Double($0) / 300, lon: a.lon + (b.lon - a.lon) * Double($0) / 300) }
        }
        let data = gpx("<wpt lat=\"50.5\" lon=\"9.25\"/><trk><name>Runde</name><trkseg>\(track(Array(walk.prefix(700))))</trkseg><trkseg>\(track(Array(walk.dropFirst(700))))</trkseg></trk>")
        let shape = try XCTUnwrap(BorderFile.read(data).first)
        XCTAssertEqual(shape.name, "Runde")
        XCTAssertLessThanOrEqual(shape.points.count, BorderFile.maxPoints)
        XCTAssertEqual(Geo.hectares(shape.points), 200, accuracy: 1)
    }

    func testKaputteDateienWerdenAbgelehnt() {
        func problem(_ data: Data) -> BorderFile.Problem? {
            do { _ = try BorderFile.read(data); return nil } catch { return error as? BorderFile.Problem }
        }
        let good = kml(polygon("A", corners))
        XCTAssertNil(problem(good))
        XCTAssertEqual(problem(Data()), .unreadable)
        XCTAssertEqual(problem(good.prefix(good.count - 40)), .unreadable, "abgeschnitten")
        XCTAssertEqual(problem(Data("PK\u{3}\u{4}kmz".utf8)), .unreadable)
        XCTAssertEqual(problem(Data("<html><Polygon/></html>".utf8)), .unreadable)
        XCTAssertEqual(problem(kml("<Placemark><LineString><coordinates>9.25,50.5 9.26,abc 9.27,50.6</coordinates></LineString></Placemark>")), .unreadable)
        XCTAssertEqual(problem(gpx("<trk><trkseg><trkpt lat=\"95\" lon=\"9\"/></trkseg></trk>")), .unreadable, "Breite über 90°")
        XCTAssertEqual(problem(gpx("<wpt lat=\"50.5\" lon=\"9.25\"/>")), .noBorder)
        XCTAssertEqual(problem(kml(polygon("Strich", Array(corners.prefix(2))))), .noBorder)
        XCTAssertEqual(problem(Data(count: BorderFile.maxBytes + 1)), .tooBig)
        for text in [BorderFile.Problem.unreadable, .noBorder, .tooBig].map(\.text) { XCTAssertFalse(text.hasPrefix("draw."), text) }
    }

    /// Eine Datei, die gar nicht erst aufgeht, heißt nicht „keine KML-Datei“; selbst abbrechen bleibt ohne Meldung.
    func testNichtGeoeffneteDateiWirdGemeldet() {
        let missing = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".kml")
        XCTAssertThrowsError(try BorderFile.load(missing)) { XCTAssertEqual($0 as? BorderFile.Problem, .unopened) }
        XCTAssertEqual(BorderFile.pickFailure(CocoaError(.fileReadNoPermission)), T("file.unopened"))
        XCTAssertNil(BorderFile.pickFailure(CocoaError(.userCancelled)))
    }

    /// Lesen allein ändert nichts. Erst das Übernehmen legt ein Revier an, und ein vorhandenes bleibt daneben, wie es war.
    @MainActor
    func testVorhandenesBleibt() throws {
        let container = try ModelContainer(for: Revier.self, Facility.self, Harvest.self, Sighting.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let old = Revier(name: "Alt", boundary: DemoData.boundary)
        context.insert(old)
        try context.save()
        let shape = try XCTUnwrap(BorderFile.read(kml(polygon("Neu", corners))).first)
        XCTAssertFalse(context.hasChanges)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Revier>()), 1)
        let new = Revier(name: shape.name, boundary: shape.points)
        context.insert(new)
        RevierAssign.apply(new, known: [old, new], facilities: [], harvests: [], sightings: [])
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Revier>()), 2)
        XCTAssertEqual(old.boundary, DemoData.boundary)
        XCTAssertEqual(new.boundary, corners)
    }

    // MARK: Temperatur und Regen

    @MainActor
    func testTemperaturUndRegenZurStunde() throws {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        func at(_ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
            try XCTUnwrap(berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)))
        }
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "jk.wetter"))
        defaults.removePersistentDomain(forName: "jk.wetter")
        defer { defaults.removePersistentDomain(forName: "jk.wetter") }
        // Etwas östlich der Grenze oben: Dort endete das Licht um 17:00:30, also genau auf der Kippe zur nächsten Stunde.
        let now = try at(22, 9, 41), place = Coord(lat: 50.5, lon: 10.5), start = try at(22, 0)
        let store = WindStore(defaults: defaults, now: now, calendar: berlin)
        let hours = (0..<48).map {
            WindStore.HourWind(date: start.addingTimeInterval(Double($0) * 3600), direction: .w, strength: 3, temperature: Double($0), rainChance: 0.4)
        }
        store.setHourly(hours, fetched: now)
        XCTAssertTrue(store.weather(on: now, now: now, place: place).isEmpty, "Apple Wetter ist aus")

        defaults.set(true, forKey: WindStore.forecastKey)
        let today = store.weather(on: now, now: now, place: place)
        // Bürgerliche Dämmerung bis 16:55 (nachgerechnet nach NOAA): 9, 12, 14 und 16 Uhr.
        XCTAssertEqual(today.map { berlin.component(.hour, from: $0.date) }, [9, 12, 14, 16])
        XCTAssertEqual(today.compactMap(\.temperature), [9, 12, 14, 16])
        XCTAssertTrue(SeatText.rain(today[0])?.contains("40") ?? false)
        let tomorrow = store.weather(on: try at(23, 12), now: now, place: place)
        XCTAssertTrue(!tomorrow.isEmpty && tomorrow.allSatisfy { berlin.isDate($0.date, inSameDayAs: hours[30].date) })

        // Handwind ändert daran nichts; ohne Ort, nach dem Licht oder mit alter Vorhersage steht nichts da.
        store.set(direction: .e, now: now)
        XCTAssertEqual(store.weather(on: now, now: now, place: place), today)
        XCTAssertTrue(store.weather(on: now, now: now, place: nil).isEmpty)
        let late = try at(22, 20)
        XCTAssertTrue(store.weather(on: late, now: late, place: place).isEmpty)
        store.setHourly(hours, fetched: now.addingTimeInterval(-13 * 3600))
        XCTAssertTrue(store.weather(on: now, now: now, place: place).isEmpty)
        store.setHourly(hours, fetched: now)
        store.forecastSwitchedOff()
        XCTAssertTrue(store.weather(on: now, now: now, place: place).isEmpty)
    }

    func testTemperaturText() {
        XCTAssertEqual(SeatText.temperature(6.4, locale: Locale(identifier: "de_DE")), "6°")
        XCTAssertEqual(SeatText.temperature(10, locale: Locale(identifier: "en_US")), "50°")
        XCTAssertEqual(SeatText.temperature(-20, locale: Locale(identifier: "en_US")), "-4°")
        XCTAssertEqual(SeatText.temperature(10, locale: Locale(identifier: "en_GB")), "10°")
        XCTAssertEqual(SeatText.temperature(-0.2, locale: Locale(identifier: "de_DE")), "0°")
        let snow = WindStore.HourWind(date: Date(), direction: .n, strength: 1, temperature: -2, rainChance: 0.7, isSnow: true)
        XCTAssertNotEqual(SeatText.rain(snow), SeatText.rain(WindStore.HourWind(date: Date(), direction: .n, strength: 1, temperature: 2, rainChance: 0.7)))
        XCTAssertNil(SeatText.rain(WindStore.HourWind(date: Date(), direction: .n, strength: 1)))
    }
}
