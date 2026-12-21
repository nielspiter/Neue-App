import XCTest
import SwiftData
import CoreGraphics
import PhotoCore
@testable import JagdKarte

final class JagdKarteTests: XCTestCase {
    private var berlin: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        berlin.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    private func minutes(_ d: Date?) -> Int {
        guard let d else { return -1 }
        let c = berlin.dateComponents([.hour, .minute], from: d)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    // Frankfurt am Main, 14.12.2026: Aufgang etwa 8:17, Untergang etwa 16:23 (Tabellen des DWD/Timeanddate).
    func testSunFrankfurtDecember() {
        let day = Astro.day(date(2026, 12, 14), lat: 50.11, lon: 8.68, calendar: berlin)
        XCTAssertEqual(Double(minutes(day.sunrise)), Double(8 * 60 + 17), accuracy: 4)
        XCTAssertEqual(Double(minutes(day.sunset)), Double(16 * 60 + 23), accuracy: 4)
        // Bürgerliche Dämmerung endet gut eine halbe Stunde nach Sonnenuntergang.
        let dusk = minutes(day.civilDusk) - minutes(day.sunset)
        XCTAssertTrue((30...50).contains(dusk), "Dämmerung \(dusk) min")
        XCTAssertEqual(minutes(day.nightStarts) - minutes(day.sunset), 90)
    }

    // Sommer mit Sommerzeit: München, 21.6.2026, Aufgang etwa 5:13, Untergang etwa 21:16.
    func testSunMunichJune() {
        let day = Astro.day(date(2026, 6, 21), lat: 48.14, lon: 11.58, calendar: berlin)
        XCTAssertEqual(Double(minutes(day.sunrise)), Double(5 * 60 + 13), accuracy: 5)
        XCTAssertEqual(Double(minutes(day.sunset)), Double(21 * 60 + 16), accuracy: 5)
    }

    func testMoonPhase() {
        // Vollmond 24.12.2026 (etwa), Neumond 9.12.2026 (etwa).
        XCTAssertGreaterThan(Astro.moon(date(2026, 12, 24)).illumination, 0.9)
        XCTAssertLessThan(Astro.moon(date(2026, 12, 9)).illumination, 0.1)
    }

    func testWindFit() {
        XCTAssertEqual(WindFit.rate(wind: .sw, good: [.sw, .w]), .good)
        XCTAssertEqual(WindFit.rate(wind: .s, good: [.sw, .w]), .borderline)
        XCTAssertEqual(WindFit.rate(wind: .ne, good: [.sw, .w]), .bad)
        XCTAssertEqual(WindFit.rate(wind: nil, good: [.sw]), .unknown)
        XCTAssertEqual(WindFit.rate(wind: .n, good: []), .unknown)
        XCTAssertEqual(WindDir.n.steps(to: .nw), 1)
        XCTAssertEqual(WindDir.sw.scentDegrees, 45)
        XCTAssertEqual(WindDir.nearest(44), .ne)
        XCTAssertEqual(WindDir.nearest(350), .n)
        XCTAssertEqual(WindDir.decode(WindDir.encode([.w, .sw])), [.sw, .w])
    }

    func testHuntingYear() {
        XCTAssertEqual(HuntingYear.startYear(of: date(2026, 12, 14), calendar: berlin), 2026)
        XCTAssertEqual(HuntingYear.startYear(of: date(2027, 3, 31), calendar: berlin), 2026)
        XCTAssertEqual(HuntingYear.startYear(of: date(2027, 4, 1), calendar: berlin), 2027)
        XCTAssertEqual(HuntingYear.title(startYear: 2026), "2026/27")
        XCTAssertEqual(HuntingYear.title(startYear: 2099), "2099/00")
    }

    func testGeo() {
        // Quadrat von etwa 1 km × 1 km ≈ 100 ha.
        let lat = 50.0, dLat = 1000 / 111_320.0, dLon = 1000 / (111_320.0 * cos(lat * .pi / 180))
        let sq = [Coord(lat: lat, lon: 9), Coord(lat: lat + dLat, lon: 9), Coord(lat: lat + dLat, lon: 9 + dLon), Coord(lat: lat, lon: 9 + dLon)]
        XCTAssertEqual(Geo.hectares(sq), 100, accuracy: 2)
        XCTAssertTrue(Geo.contains(sq, Coord(lat: lat + dLat / 2, lon: 9 + dLon / 2)))
        XCTAssertFalse(Geo.contains(sq, Coord(lat: lat + 2 * dLat, lon: 9)))
        XCTAssertEqual(sq[0].distance(to: sq[1]), 1000, accuracy: 5)
    }

    func testTallyAndNames() {
        let lines = Tally.lines([(.reh, .male, .yearling), (.reh, .male, .yearling), (.fuchs, .unknown, .unknown), (.reh, .female, .adult)])
        XCTAssertEqual(lines.first?.species, .reh)
        XCTAssertEqual(lines.map(\.count).reduce(0, +), 4)
        XCTAssertEqual(lines.first { $0.sex == .male }?.count, 2)
        let csv = Tally.csv(title: "T", lines: lines)
        XCTAssertTrue(csv.hasSuffix(";;;4"))
        XCTAssertEqual(Tally.perFacility([nil, UUID(uuidString: "00000000-0000-0000-0000-000000000001"), UUID(uuidString: "00000000-0000-0000-0000-000000000001")]).values.first, 2)
        XCTAssertFalse(GameName.name(.reh, .male, .adult).isEmpty)
        XCTAssertNotEqual(GameName.name(.schwarzwild, .male, .adult), GameName.name(.schwarzwild, .female, .adult))
    }

    /// Sicherung schreiben und in ein leeres Lager einlesen; zweites Einlesen legt nichts doppelt an.
    @MainActor
    func testBackupRoundTrip() throws {
        let schema = Schema([Revier.self, Facility.self, Harvest.self, Sighting.self])
        // Behälter festhalten: nur `.mainContext` zu behalten gibt den Behälter frei und lässt den Test abstürzen.
        let srcContainer = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let src = srcContainer.mainContext
        let r = Revier(name: "Eichwald", boundary: [Coord(lat: 50, lon: 8), Coord(lat: 50.01, lon: 8), Coord(lat: 50.01, lon: 8.01)])
        let f = Facility(name: "Eichenkanzel", kind: .pulpit, at: Coord(lat: 50.005, lon: 8.005), goodWinds: [.w, .sw], revierID: r.id)
        f.lastCheck = date(2026, 5, 1, 9)
        f.note = "Leiter prüfen"
        let h = Harvest(species: .reh, sex: .male, age: .yearling, date: date(2026, 5, 3, 6), at: f.coord)
        h.weightKg = 14.5
        h.facilityID = f.id
        h.revierID = r.id
        h.wind = .sw
        h.hunt = .stalk
        h.note = "Notiz"
        let s = Sighting(species: .schwarzwild, count: 4, date: date(2026, 5, 4, 21), at: f.coord)
        s.facilityID = f.id
        s.revierID = r.id
        s.note = "Rotte"
        src.insert(r); src.insert(f); src.insert(h); src.insert(s)
        let json = Backup.json(reviere: [r], facilities: [f], harvests: [h], sightings: [s])

        let dstContainer = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let dst = dstContainer.mainContext
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: dst), 4)
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: dst), 0)
        let facility = try XCTUnwrap(dst.fetch(FetchDescriptor<Facility>()).first)
        XCTAssertEqual(facility.id, f.id)
        XCTAssertEqual(facility.goodWinds, [.sw, .w])
        XCTAssertEqual(facility.name, f.name)
        XCTAssertEqual(facility.kind, .pulpit)
        XCTAssertEqual(facility.coord, f.coord)
        XCTAssertEqual(facility.note, f.note)
        XCTAssertEqual(facility.revierID, r.id)
        XCTAssertEqual(facility.lastCheck, f.lastCheck)
        let ground = try XCTUnwrap(dst.fetch(FetchDescriptor<Revier>()).first)
        XCTAssertEqual(ground.id, r.id)
        XCTAssertEqual(ground.name, r.name)
        XCTAssertEqual(ground.boundary, r.boundary)
        let harvest = try XCTUnwrap(dst.fetch(FetchDescriptor<Harvest>()).first)
        XCTAssertEqual(harvest.weightKg, 14.5)
        XCTAssertEqual([harvest.speciesRaw, harvest.sexRaw, harvest.ageRaw, harvest.huntRaw, harvest.note], [h.speciesRaw, h.sexRaw, h.ageRaw, h.huntRaw, h.note])
        XCTAssertEqual(harvest.date, h.date)
        XCTAssertEqual(harvest.coord, h.coord)
        XCTAssertEqual(harvest.wind, .sw)
        XCTAssertEqual(harvest.facilityID, f.id)
        XCTAssertEqual(harvest.revierID, r.id)
        let sighting = try XCTUnwrap(dst.fetch(FetchDescriptor<Sighting>()).first)
        XCTAssertEqual(sighting.species, .schwarzwild)
        XCTAssertEqual(sighting.count, 4)
        XCTAssertEqual(sighting.date, s.date)
        XCTAssertEqual(sighting.coord, s.coord)
        XCTAssertEqual(sighting.note, s.note)
        XCTAssertEqual(sighting.facilityID, f.id)
        XCTAssertEqual(sighting.revierID, r.id)
        XCTAssertThrowsError(try Backup.restore(Data("kein json".utf8), into: dst))
        withExtendedLifetime((srcContainer, dstContainer)) {}
    }

    /// Beaufort-Umrechnung für die Wind-Vorhersage (Aufgabe 30).
    func testBeaufort() {
        XCTAssertEqual(WindStore.beaufort(0.1), 0)
        XCTAssertEqual(WindStore.beaufort(2.0), 2)
        XCTAssertEqual(WindStore.beaufort(5.0), 3)
        XCTAssertEqual(WindStore.beaufort(9.0), 5)
        XCTAssertEqual(WindStore.beaufort(30), 8)
    }

    /// Sicherung der ersten Fassung (ohne Kontrolle, Wind und Revier-Zuordnung) lädt weiter; das Revier ergibt sich aus der Stelle.
    @MainActor
    func testBackupVersion1StillLoads() throws {
        let old = """
        {"version":1,
         "reviere":[{"id":"00000000-0000-0000-0000-0000000000A1","name":"Alt","boundary":[{"lat":50,"lon":8},{"lat":50.02,"lon":8},{"lat":50.02,"lon":8.02},{"lat":50,"lon":8.02}]}],
         "facilities":[{"id":"00000000-0000-0000-0000-0000000000B1","name":"Kanzel","kind":"pulpit","lat":50.01,"lon":8.01,"goodWinds":"w","note":""}],
         "harvests":[{"species":"reh","sex":"male","age":"adult","date":"2026-05-03T04:00:00Z","lat":50.01,"lon":8.01,"hunt":"stand","note":""}],
         "sightings":[{"species":"fuchs","count":1,"date":"2026-05-04T04:00:00Z","lat":51,"lon":9,"note":""}]}
        """
        let schema = Schema([Revier.self, Facility.self, Harvest.self, Sighting.self])
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        XCTAssertEqual(try Backup.restore(Data(old.utf8), into: context), 4)
        XCTAssertNil(try context.fetch(FetchDescriptor<Facility>()).first?.lastCheck)
        let harvest = try XCTUnwrap(context.fetch(FetchDescriptor<Harvest>()).first)
        XCTAssertNil(harvest.wind)
        XCTAssertEqual(harvest.revierID, UUID(uuidString: "00000000-0000-0000-0000-0000000000A1"))
        XCTAssertNil(try context.fetch(FetchDescriptor<Sighting>()).first?.revierID)
        withExtendedLifetime(container) {}
    }

    // MARK: Wind (P1, P3, P4)

    /// Stellbare Uhr und Lager nur für einen Test.
    private final class Box: @unchecked Sendable {
        var now: Date
        var fail = false
        var calls = 0
        var hours: [WindHour] = []
        init(_ now: Date) { self.now = now }
    }

    private func freshDefaults() -> UserDefaults {
        let name = "jk.test.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return d
    }

    /// Heute um `hour` Uhr in der Zeitzone des Geräts, fester Tag.
    private func local(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))!
    }

    @MainActor
    func testHandWindEndsAtMidnight() {
        let box = Box(local(10, 16, 40)), defaults = freshDefaults()
        let store = WindStore(defaults: defaults, now: { box.now })
        store.set(direction: .sw)
        XCTAssertEqual(store.stamp, box.now)
        box.now = local(10, 23, 59)
        store.expire()
        XCTAssertEqual(store.direction, .sw)
        // App bleibt im Speicher, neuer Tag: kein Wind von gestern.
        box.now = local(11, 0, 1)
        store.expire()
        XCTAssertNil(store.direction)
        XCTAssertNil(store.stamp)
        // Auch nach Neustart mit gespeichertem Wert von gestern.
        box.now = local(12, 16)
        store.set(direction: .n)
        box.now = local(13, 7)
        XCTAssertNil(WindStore(defaults: defaults, now: { box.now }).direction)
        box.now = local(12, 17)
        store.set(direction: .n)
        XCTAssertEqual(WindStore(defaults: defaults, now: { box.now }).direction, .n)
    }

    @MainActor
    func testForecastRefreshAndExpiry() async {
        let box = Box(local(10, 12)), defaults = freshDefaults()
        defaults.set(true, forKey: WindStore.forecastKey)
        let store = WindStore(defaults: defaults, now: { box.now }, source: { _ in
            box.calls += 1
            if box.fail { throw URLError(.notConnectedToInternet) }
            return WindFetch(current: WindHour(date: box.now, degrees: 225, metersPerSecond: 4), hours: box.hours)
        })
        let spot = Coord(lat: 50.1234, lon: 9.1234)
        await store.refresh(at: spot)
        XCTAssertEqual(store.direction, .sw)
        XCTAssertEqual(store.strength, 3)
        XCTAssertTrue(store.fromForecast)
        // Vor 30 Minuten nicht neu, danach schon.
        box.now = local(10, 12, 20)
        await store.refresh(at: spot)
        XCTAssertEqual(box.calls, 1)
        box.now = local(10, 12, 31)
        await store.refresh(at: spot)
        XCTAssertEqual(box.calls, 2)
        XCTAssertEqual(store.stamp, box.now)
        // Kein Netz: gemeldet, Wert bleibt höchstens 3 Stunden, dann „unbekannt“.
        box.fail = true
        box.now = local(10, 14)
        await store.refresh(at: spot)
        XCTAssertTrue(store.failed)
        XCTAssertEqual(store.direction, .sw)
        box.now = local(10, 15, 40)
        await store.refresh(at: spot)
        XCTAssertNil(store.direction)
        XCTAssertEqual(store.stateText, T("wind.failed"))
        // Von Hand gesetzt bleibt stehen, auch wenn Apple Wetter wieder da ist.
        store.set(direction: .n)
        box.fail = false
        box.now = local(10, 16)
        await store.refresh(at: spot)
        XCTAssertFalse(store.failed)
        XCTAssertEqual(store.direction, .n)
        XCTAssertFalse(store.fromForecast)
    }

    /// Nur der gerundete Ort verlässt das iPhone; ein anderes Revier übernimmt den Wind nicht.
    @MainActor
    func testForecastPlace() async {
        let box = Box(local(10, 12)), defaults = freshDefaults()
        defaults.set(true, forKey: WindStore.forecastKey)
        final class Seen: @unchecked Sendable { var spots: [Coord] = [] }
        let seen = Seen()
        let store = WindStore(defaults: defaults, now: { box.now }, source: { spot in
            seen.spots.append(spot)
            if seen.spots.count > 1 { throw URLError(.timedOut) }
            return WindFetch(current: WindHour(date: box.now, degrees: 0, metersPerSecond: 1), hours: [])
        })
        await store.refresh(at: Coord(lat: 50.12345, lon: 9.98765))
        XCTAssertEqual(seen.spots.first?.lat ?? 0, 50.12, accuracy: 1e-9)
        XCTAssertEqual(seen.spots.first?.lon ?? 0, 9.99, accuracy: 1e-9)
        XCTAssertEqual(store.direction, .n)
        await store.refresh(at: Coord(lat: 48, lon: 11))
        XCTAssertEqual(seen.spots.count, 2)
        XCTAssertNil(store.direction)
    }

    @MainActor
    func testOtherDayNeverUsesTodaysWind() async {
        let box = Box(local(10, 12)), defaults = freshDefaults()
        let light = local(11, 17)
        let store = WindStore(defaults: defaults, now: { box.now }, source: { _ in
            WindFetch(current: WindHour(date: box.now, degrees: 270, metersPerSecond: 2), hours: box.hours)
        })
        store.set(direction: .sw)
        XCTAssertEqual(store.wind(on: local(10, 18), lightEnd: local(10, 17))?.direction, .sw)
        // Morgen, nur Handwert von heute: unbekannt, also keine grüne Bewertung.
        let tomorrow = store.wind(on: local(11, 12), lightEnd: light)
        XCTAssertNil(tomorrow)
        XCTAssertEqual(WindFit.rate(wind: tomorrow?.direction, good: [.sw]), .unknown)
        // Mit Vorhersage: der Stundenwert am Lichtende, nicht der von mittags.
        box.hours = [WindHour(date: local(11, 12), degrees: 0, metersPerSecond: 9), WindHour(date: local(11, 17), degrees: 90, metersPerSecond: 2)]
        defaults.set(true, forKey: WindStore.forecastKey)
        await store.refresh(at: Coord(lat: 50, lon: 9))
        XCTAssertEqual(store.wind(on: local(11, 12), lightEnd: light), DayWind(direction: .e, strength: 2, forecast: true))
        XCTAssertEqual(store.direction, .sw, "Handwert von heute bleibt")
        XCTAssertNil(store.wind(on: local(25, 12), lightEnd: local(25, 17)), "außerhalb der Vorhersage")
    }

    @MainActor
    func testSitPlanLastsThroughTheNight() {
        let box = Box(local(10, 18)), defaults = freshDefaults(), id = UUID()
        let plan = SitPlan(defaults: defaults, now: { box.now })
        plan.choose(id)
        box.now = local(11, 5)
        XCTAssertEqual(SitPlan(defaults: defaults, now: { box.now }).seatID, id)
        box.now = local(11, 11)
        plan.expire()
        XCTAssertNil(plan.seatID)
    }

    // MARK: Ort neuer Einträge (P2)

    func testEntryPlaceIsNeverInvented() {
        let ground = [Coord(lat: 50, lon: 9), Coord(lat: 50.02, lon: 9), Coord(lat: 50.02, lon: 9.03), Coord(lat: 50, lon: 9.03)]
        let inside = Coord(lat: 50.01, lon: 9.01), edge = Coord(lat: 49.998, lon: 9.01), home = Coord(lat: 50.2, lon: 9.4), middle = Coord(lat: 50.011, lon: 9.02)
        // Kein Standort, kein Revier, Karte zu weit weg: kein Ort, also Ortswahl.
        XCTAssertNil(EntryPlace.resolve(here: nil, mapCenter: nil, boundaries: []))
        XCTAssertNil(MapFocus.usable(center: middle, metersPerPoint: 2000))
        XCTAssertEqual(MapFocus.usable(center: middle, metersPerPoint: 8), middle)
        // Im Revier und knapp daneben zählt der Standort, zu Hause die Kartenmitte.
        XCTAssertEqual(EntryPlace.resolve(here: inside, mapCenter: middle, boundaries: [ground]), EntryPlace(coord: inside, source: .here))
        XCTAssertEqual(EntryPlace.resolve(here: edge, mapCenter: middle, boundaries: [ground])?.source, .here)
        XCTAssertEqual(EntryPlace.resolve(here: home, mapCenter: middle, boundaries: [ground]), EntryPlace(coord: middle, source: .mapCenter))
        XCTAssertNil(EntryPlace.resolve(here: home, mapCenter: nil, boundaries: [ground]))
        XCTAssertEqual(EntryPlace.resolve(here: home, mapCenter: nil, boundaries: [])?.coord, home)
        // Reihenfolge: gewählt vor gespeichert vor Sitz vor gedrückt.
        XCTAssertEqual(EntryPlace.resolve(picked: home, stored: inside, seat: middle, pressed: edge, here: nil, mapCenter: nil, boundaries: [])?.coord, home)
        XCTAssertEqual(EntryPlace.resolve(stored: inside, seat: middle, here: home, mapCenter: nil, boundaries: [])?.source, .stored)
        XCTAssertEqual(EntryPlace.resolve(seat: middle, pressed: edge, here: home, mapCenter: nil, boundaries: [])?.source, .seat)
        XCTAssertEqual(EntryPlace.resolve(pressed: edge, here: inside, mapCenter: nil, boundaries: [ground])?.coord, edge)
        XCTAssertEqual(Geo.distance(toBoundary: ground, edge), 222, accuracy: 3)
    }

    // MARK: Karte (D2, D3)

    func testScentFlagPointsWithTheWind() {
        let seat = Coord(lat: 50, lon: 9)
        let wedge = Geo.wedge(seat, bearing: WindDir.sw.scentDegrees, meters: 300)
        XCTAssertEqual(wedge.first, seat)
        // Wind aus Südwest: Alle Punkte liegen nordöstlich, 300 m weit, 40° breit.
        for p in wedge.dropFirst() {
            XCTAssertGreaterThan(p.lat, seat.lat)
            XCTAssertGreaterThan(p.lon, seat.lon)
            XCTAssertEqual(p.distance(to: seat), 300, accuracy: 3)
        }
        XCTAssertEqual(wedge[1].distance(to: wedge[wedge.count - 1]), 2 * 300 * sin(20 * .pi / 180), accuracy: 3)
        XCTAssertEqual(MapScreen.shortestTurn(from: 350, to: 10), 20, accuracy: 0.001)
        XCTAssertEqual(MapScreen.shortestTurn(from: 45, to: 315), -90, accuracy: 0.001)
    }

    func testMapNamesDoNotCoverAnything() {
        let a = MapLayout.Pin(id: UUID(), center: CGPoint(x: 100, y: 100), radius: 16, nameWidth: 90)
        let b = MapLayout.Pin(id: UUID(), center: CGPoint(x: 110, y: 140), radius: 16, nameWidth: 90)
        let c = MapLayout.Pin(id: UUID(), center: CGPoint(x: 105, y: 110), radius: 12, nameWidth: 40)
        // c läge unter a und erscheint erst beim Heranzoomen.
        let pins = MapLayout.visible([a, b, c])
        XCTAssertEqual(pins.map(\.id), [a.id, b.id])
        let border = [CGPoint(x: 0, y: 170), CGPoint(x: 300, y: 170), CGPoint(x: 300, y: 400), CGPoint(x: 0, y: 400)]
        let names = MapLayout.names(pins, borders: [border])
        XCTAssertEqual(names.count, 2)
        let rects = pins.compactMap { p in names[p.id].map { MapLayout.nameRect(p, $0) } }
        XCTAssertFalse(rects[0].intersects(rects[1]))
        for r in rects { XCTAssertFalse(MapLayout.crosses(border, r)) }
        // Eintrag am Sitz zählt am Sitz, zwei aufeinander sind ein Punkt.
        let dots = MapLayout.dots([CGPoint(x: 102, y: 100), CGPoint(x: 400, y: 400), CGPoint(x: 403, y: 400)], radius: 10, pins: pins)
        XCTAssertEqual(dots.onPin, [a.id: 1])
        XCTAssertEqual(dots.shown, [1: 2])
        // Gedrehte Karte: Osten liegt bei Blick nach Osten oben.
        let p = MapProjection(origin: Coord(lat: 50, lon: 9), metersPerPoint: 1, heading: 90).point(Coord(lat: 50, lon: 9.01))
        XCTAssertEqual(p.x, 0, accuracy: 0.01)
        XCTAssertLessThan(p.y, -700)
    }

    // MARK: Mond, Tageszeiten, Startseite

    /// Frankfurt, gegen PyEphem 4.2 (Horizont −0:34, Mondmitte) gerechnet: 14.12.2026 Aufgang 11:39, Untergang 21:41; 24.12. 16:38 und 9:11.
    func testMoonRiseAndSet() {
        let a = Astro.moonTimes(date(2026, 12, 14), lat: 50.11, lon: 8.68, calendar: berlin)
        XCTAssertEqual(Double(minutes(a.rise)), Double(11 * 60 + 39), accuracy: 3)
        XCTAssertEqual(Double(minutes(a.set)), Double(21 * 60 + 41), accuracy: 3)
        let b = Astro.moonTimes(date(2026, 12, 24), lat: 50.11, lon: 8.68, calendar: berlin)
        XCTAssertEqual(Double(minutes(b.rise)), Double(16 * 60 + 38), accuracy: 3)
        XCTAssertEqual(Double(minutes(b.set)), Double(9 * 60 + 11), accuracy: 3)
    }

    func testSightingsByTimeOfDay() {
        let counts = DayPart.counts([(date(2026, 11, 1, 7), 3), (date(2026, 11, 2, 17), 2), (date(2026, 11, 3, 21), 1), (date(2026, 11, 3, 2), 4)].map { (date: $0.0, count: $0.1) }, calendar: berlin)
        XCTAssertEqual(counts, [.morning: 3, .day: 0, .evening: 3, .night: 4])
    }

    /// Die Antwort „Wie jagst du?“ ändert die Startseite; die Frage nach dem Bundesland gibt es ohne Jagdzeiten nicht.
    func testOnboardingAnswersHaveAnEffect() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["welcome", "role"])
        XCTAssertEqual(PlanView.steps(role: "tenant").first?.key, "plan.s1")
        XCTAssertEqual(PlanView.steps(role: "guest").first?.key, "plan.s2")
        XCTAssertEqual(PlanView.steps(role: "new").first?.key, "plan.why")
        XCTAssertFalse(T("log.year.footer", "2026/27").isEmpty)
    }

    @MainActor
    func testSeatAdvice() {
        let f = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50, lon: 9), goodWinds: [.w, .nw])
        XCTAssertEqual(f.windAdvice(.w), T("seat.fits", WindDir.w.title))
        XCTAssertTrue(f.windAdvice(.sw).contains(WindDir.nw.title))
        XCTAssertNotEqual(f.windAdvice(.sw), f.windAdvice(nil))
        f.goodWinds = []
        XCTAssertEqual(f.windAdvice(.w), T("seat.noWinds"))
    }
}
