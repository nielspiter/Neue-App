import XCTest
import SwiftData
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
        f.lastCheck = date(2026, 4, 20)
        f.note = "Leiter neu"
        let h = Harvest(species: .reh, sex: .male, age: .yearling, date: date(2026, 5, 3, 6), at: f.coord)
        h.weightKg = 14.5
        h.wind = .sw
        h.revierID = r.id
        h.facilityID = f.id
        h.hunt = .stalk
        h.note = "Blattschuss"
        let s = Sighting(species: .schwarzwild, count: 4, date: date(2026, 5, 4, 21), at: f.coord)
        s.revierID = r.id
        s.facilityID = f.id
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
        XCTAssertEqual(try dst.fetch(FetchDescriptor<Harvest>()).first?.weightKg, 14.5)
        // Prüfung 22.12. (P7): alle Felder kommen zurück.
        XCTAssertEqual(facility.lastCheck, f.lastCheck)
        XCTAssertEqual(facility.note, "Leiter neu")
        XCTAssertEqual(facility.revierID, r.id)
        XCTAssertEqual(facility.kind, .pulpit)
        let harvest = try XCTUnwrap(dst.fetch(FetchDescriptor<Harvest>()).first)
        XCTAssertEqual(harvest.wind, .sw)
        XCTAssertEqual(harvest.revierID, r.id)
        XCTAssertEqual(harvest.facilityID, f.id)
        XCTAssertEqual(harvest.hunt, .stalk)
        XCTAssertEqual(harvest.note, "Blattschuss")
        XCTAssertEqual(harvest.sex, .male)
        XCTAssertEqual(harvest.age, .yearling)
        XCTAssertEqual(harvest.date, h.date)
        XCTAssertEqual(harvest.coord, h.coord)
        XCTAssertEqual(harvest.species, .reh)
        let sighting = try XCTUnwrap(dst.fetch(FetchDescriptor<Sighting>()).first)
        XCTAssertEqual(sighting.date, s.date)
        XCTAssertEqual(sighting.species, .schwarzwild)
        XCTAssertEqual(sighting.revierID, r.id)
        XCTAssertEqual(sighting.facilityID, f.id)
        XCTAssertEqual(sighting.count, 4)
        XCTAssertEqual(sighting.note, "Rotte")
        let revier = try XCTUnwrap(dst.fetch(FetchDescriptor<Revier>()).first)
        XCTAssertEqual(revier.boundary, r.boundary)
        XCTAssertEqual(Int(revier.created.timeIntervalSince1970), Int(r.created.timeIntervalSince1970))
        XCTAssertThrowsError(try Backup.restore(Data("kein json".utf8), into: dst))
        withExtendedLifetime((srcContainer, dstContainer)) {}
    }

    /// Eine Sicherung der Fassung 1 (ohne die neuen Felder) lädt weiter.
    @MainActor
    func testBackupVersion1StillLoads() throws {
        let schema = Schema([Revier.self, Facility.self, Harvest.self, Sighting.self])
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let old = """
        {"version":1,"reviere":[],"facilities":[{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","name":"Alt","kind":"highSeat","lat":50,"lon":8,"goodWinds":"w","note":""}],
         "harvests":[{"species":"reh","sex":"male","age":"adult","date":"2026-05-03T06:00:00Z","lat":50,"lon":8,"hunt":"stand","note":""}],
         "sightings":[{"species":"fuchs","count":1,"date":"2026-05-04T21:00:00Z","lat":50,"lon":8,"note":""}]}
        """
        XCTAssertEqual(try Backup.restore(Data(old.utf8), into: container.mainContext), 3)
        XCTAssertNil(try container.mainContext.fetch(FetchDescriptor<Facility>()).first?.lastCheck)
        withExtendedLifetime(container) {}
    }

    private func windDefaults() -> UserDefaults {
        let name = "jk.test.wind.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    /// Prüfung 22.12. (P1): Handwind von gestern gilt heute nicht mehr – auch wenn die App im Speicher blieb.
    @MainActor
    func testHandWindExpiresAtMidnight() {
        let d = windDefaults()
        let evening = date(2026, 12, 21, 18), morning = date(2026, 12, 22, 7)
        let w = WindStore(defaults: d, now: evening, calendar: berlin)
        w.set(direction: .sw, now: evening)
        XCTAssertEqual(WindStore(defaults: d, now: date(2026, 12, 21, 23), calendar: berlin).direction, .sw)
        XCTAssertNil(WindStore(defaults: d, now: morning, calendar: berlin).direction, "neuer Start am nächsten Tag")
        w.revalidate(now: morning)
        XCTAssertNil(w.direction, "App lag über Nacht im Speicher")
        XCTAssertNil(w.updatedAt)
    }

    /// Prüfung 22.12. (P1): Apple-Wind gilt 3 Stunden, danach „unbekannt“; nach 30 Minuten wird neu gefragt.
    @MainActor
    func testForecastWindExpires() {
        let d = windDefaults()
        d.set(true, forKey: WindStore.forecastKey)
        let t = date(2026, 12, 22, 14)
        let w = WindStore(defaults: d, now: t, calendar: berlin)
        XCTAssertTrue(w.needsRefresh(now: t))
        w.applyForecast(.w, strength: 4, at: t)
        XCTAssertFalse(w.needsRefresh(now: t.addingTimeInterval(10 * 60)))
        XCTAssertTrue(w.needsRefresh(now: t.addingTimeInterval(31 * 60)))
        w.revalidate(now: t.addingTimeInterval(2 * 3600))
        XCTAssertEqual(w.direction, .w)
        w.revalidate(now: t.addingTimeInterval(3 * 3600 + 60))
        XCTAssertNil(w.direction)
        // Von Hand gesetzt hat Vorrang: keine neue Anfrage.
        w.set(direction: .n, now: t)
        XCTAssertFalse(w.needsRefresh(now: t.addingTimeInterval(3600)))
    }

    /// Prüfung 22.12. (P4): an einem anderen Tag nie den heutigen Wind zeigen; mit Stundenwerten den passenden.
    @MainActor
    func testWindForOtherDay() {
        let d = windDefaults()
        let now = date(2026, 12, 22, 9)
        let w = WindStore(defaults: d, now: now, calendar: berlin)
        w.set(direction: .sw, now: now)
        let tomorrowDusk = date(2026, 12, 23, 16)
        XCTAssertEqual(w.wind(at: now, now: now)?.direction, .sw)
        XCTAssertNil(w.wind(at: tomorrowDusk, now: now), "ohne Vorhersage: unbekannt statt heutigem Handwert")
        w.setHourly([.init(date: date(2026, 12, 23, 15), direction: .e, strength: 2),
                     .init(date: tomorrowDusk, direction: .ne, strength: 3)])
        XCTAssertEqual(w.wind(at: tomorrowDusk, now: now)?.direction, .ne)
        XCTAssertNil(w.wind(at: date(2026, 12, 25, 16), now: now), "kein Stundenwert in der Nähe")
    }

    /// Prüfung 22.12. (P2): ohne Standort und ohne Revier gibt es keinen erfundenen Ort mehr.
    @MainActor
    func testNoInventedPlace() {
        let none = startCoord(nil, location: LocationProvider(), reviere: [])
        XCTAssertNil(none)
        let r = Revier(name: "Eichwald", boundary: [Coord(lat: 50, lon: 8), Coord(lat: 50.01, lon: 8), Coord(lat: 50.01, lon: 8.01)])
        XCTAssertEqual(startCoord(nil, location: LocationProvider(), reviere: [r]), r.center)
        let given = Coord(lat: 51, lon: 9)
        XCTAssertEqual(startCoord(given, location: LocationProvider(), reviere: [r]), given)
    }

    /// Designprüfung D2: die Geruchsfahne zeigt in die Richtung, in die die Witterung zieht, 40° breit.
    func testScentFlag() {
        let seat = Coord(lat: 50.5, lon: 9.24)
        let wedge = ScentFlag.polygon(from: seat, bearing: WindDir.sw.scentDegrees, inner: 0, outer: 450)
        XCTAssertEqual(wedge.last, seat)
        // Spitze des Keils in der Mitte des Bogens: Nordosten (Wind aus Südwest).
        let tip = wedge[4]
        XCTAssertGreaterThan(tip.lat, seat.lat)
        XCTAssertGreaterThan(tip.lon, seat.lon)
        XCTAssertEqual(seat.distance(to: tip), 450, accuracy: 5)
        XCTAssertEqual(seat.distance(to: wedge[0]), 450, accuracy: 5)
        let band = ScentFlag.polygon(from: seat, bearing: 0, inner: 270, outer: 360)
        XCTAssertEqual(band.count, 18)
        XCTAssertEqual(seat.distance(to: band.last!), 270, accuracy: 5)
    }

    /// Beaufort-Umrechnung für die Wind-Vorhersage (Aufgabe 30).
    func testBeaufort() {
        XCTAssertEqual(WindStore.beaufort(0.1), 0)
        XCTAssertEqual(WindStore.beaufort(2.0), 2)
        XCTAssertEqual(WindStore.beaufort(5.0), 3)
        XCTAssertEqual(WindStore.beaufort(9.0), 5)
        XCTAssertEqual(WindStore.beaufort(30), 8)
    }
}
