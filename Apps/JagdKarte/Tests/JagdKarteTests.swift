import XCTest
import SwiftData
import SwiftUI
import UIKit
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
        // Der Name des Reviers ist eigener Text.
        XCTAssertTrue(Tally.csv(title: "Wald; \"Nord\", 2026/27", lines: lines).hasPrefix("\"Wald; \"\"Nord\"\", 2026/27\"\n"))
        XCTAssertTrue(Tally.csv(title: "=1+1", lines: lines).hasPrefix("'=1+1\n"))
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
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: dst).added, 4)
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: dst).added, 0)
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
        XCTAssertEqual(try Backup.restore(Data(old.utf8), into: container.mainContext).added, 3)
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

    /// Je stärker der Wind, desto länger die Fahne; ohne Stärke der mittlere Wert.
    func testScentFlag() {
        XCTAssertEqual(ScentFlag.halfAngle, 20)
        XCTAssertLessThan(ScentFlag.length(2), ScentFlag.length(3))
        XCTAssertLessThan(ScentFlag.length(3), ScentFlag.length(4))
        XCTAssertEqual(ScentFlag.length(0), ScentFlag.length(2))
        XCTAssertEqual(ScentFlag.length(8), ScentFlag.length(4))
        XCTAssertEqual(ScentFlag.length(nil), ScentFlag.length(3))
    }

    /// Beaufort-Umrechnung für die Wind-Vorhersage (Aufgabe 30).
    func testBeaufort() {
        XCTAssertEqual(WindStore.beaufort(0.1), 0)
        XCTAssertEqual(WindStore.beaufort(2.0), 2)
        XCTAssertEqual(WindStore.beaufort(5.0), 3)
        XCTAssertEqual(WindStore.beaufort(9.0), 5)
        XCTAssertEqual(WindStore.beaufort(30), 8)
    }

    // MARK: Runde 24.12.: Mond, Licht, Wind

    private func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        berlin.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    private func utc(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        return c.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    /// Referenz: PyEphem für Frankfurt (50,11° N, 8,68° O).
    func testMoonRiseAndSetFrankfurt() {
        let expected: [(Date, Int, Int)] = [
            (date(2026, 12, 24), 16 * 60 + 38, 9 * 60 + 11),
            (date(2026, 12, 14), 11 * 60 + 40, 21 * 60 + 41),
            (date(2026, 6, 21), 13 * 60 + 3, 58)
        ]
        for (day, rise, set) in expected {
            let times = Astro.moonTimes(day, lat: 50.11, lon: 8.68, calendar: berlin)
            XCTAssertEqual(Double(minutes(times.rise)), Double(rise), accuracy: 3)
            XCTAssertEqual(Double(minutes(times.set)), Double(set), accuracy: 3)
        }
    }

    /// Mondphasen 12/2026: Neumond 9.12. 0:52, erstes Viertel 17.12. 5:43, Vollmond 24.12. 1:28 (UTC).
    func testMoonPhaseMoments() {
        let full = Astro.moon(utc(2026, 12, 24, 1, 28))
        XCTAssertEqual(full.phase, 0.5, accuracy: 0.003)
        XCTAssertEqual(full.phaseKey, "moon.full")
        XCTAssertGreaterThan(full.illumination, 0.99)
        let new = Astro.moon(utc(2026, 12, 9, 0, 52)).phase
        XCTAssertLessThan(min(new, 1 - new), 0.003)
        let quarter = Astro.moon(utc(2026, 12, 17, 5, 43))
        XCTAssertEqual(quarter.phase, 0.25, accuracy: 0.003)
        XCTAssertTrue(quarter.waxing)
        XCTAssertFalse(Astro.moon(utc(2026, 12, 28, 12, 0)).waxing)
    }

    /// Vor Tagesanbruch „ab“, tagsüber „bis“, abends der nächste Morgen – nie eine Uhrzeit, die schon vorbei ist.
    func testLightStatusOverTheDay() {
        let lat = 50.11, lon = 8.68
        let today = Astro.day(date(2026, 12, 14), lat: lat, lon: lon, calendar: berlin)
        XCTAssertEqual(Astro.light(at(2026, 12, 14, 5, 0), lat: lat, lon: lon, calendar: berlin), .before(today.civilDawn!))
        XCTAssertEqual(Astro.light(at(2026, 12, 14, 12, 0), lat: lat, lon: lon, calendar: berlin), .until(today.civilDusk!))
        let evening = at(2026, 12, 14, 20, 0)
        guard case .some(.over(let following)) = Astro.light(evening, lat: lat, lon: lon, calendar: berlin), let next = following else {
            return XCTFail("abends muss der nächste Morgen stehen")
        }
        XCTAssertGreaterThan(next, evening)
        XCTAssertTrue(berlin.isDate(next, inSameDayAs: date(2026, 12, 15)))
        // Polarnacht/Mitternachtssonne: lieber nichts als eine erfundene Zeit.
        XCTAssertNil(Astro.light(date(2026, 6, 21), lat: 70, lon: 20, calendar: berlin))
    }

    /// Umstellung auf Sommerzeit: Aufgang springt nach der Uhr um gut eine Stunde nach hinten.
    func testSunAcrossDaylightSaving() {
        let before = minutes(Astro.day(date(2026, 3, 28), lat: 50.11, lon: 8.68, calendar: berlin).sunrise)
        let after = minutes(Astro.day(date(2026, 3, 29), lat: 50.11, lon: 8.68, calendar: berlin).sunrise)
        XCTAssertTrue((55...60).contains(after - before), "\(after - before)")
    }

    /// Die Stärke von gestern gilt heute nicht, und ohne Wahl steht keine erfundene Zahl da.
    @MainActor
    func testWindStrengthNeverInvented() {
        let d = windDefaults()
        let evening = date(2026, 12, 21, 18), morning = date(2026, 12, 22, 7)
        let w = WindStore(defaults: d, now: evening, calendar: berlin)
        XCTAssertNil(w.strength)
        w.set(strength: 6, now: evening)
        w.set(direction: .sw, now: evening)
        XCTAssertEqual(w.strength, 6)
        w.set(direction: .n, now: morning)
        XCTAssertNil(w.strength, "Stärke vom Vortag")
        XCTAssertNil(WindStore(defaults: d, now: morning, calendar: berlin).strength)
        w.set(strength: 12, now: morning)
        XCTAssertEqual(w.strength, 8)
    }

    @MainActor
    func testWindResetForgetsEverything() {
        let d = windDefaults()
        let now = date(2026, 12, 22, 9)
        d.set(true, forKey: WindStore.forecastKey)
        let w = WindStore(defaults: d, now: now, calendar: berlin)
        w.applyForecast(.w, strength: 4, at: now)
        w.setHourly([.init(date: now, direction: .e, strength: 2)])
        w.reset()
        XCTAssertNil(w.direction)
        XCTAssertNil(w.strength)
        XCTAssertTrue(w.hourly.isEmpty)
        XCTAssertFalse(w.forecastEnabled)
        XCTAssertNil(WindStore(defaults: d, now: now, calendar: berlin).direction)
    }

    /// Apple Wetter aus oder Revier gelöscht: kein Apple-Wind bleibt stehen, ein Handwert schon.
    @MainActor
    func testForecastRemovedWhenOffOrPlaceGone() {
        let now = date(2026, 12, 22, 9)
        let w = WindStore(defaults: windDefaults(), now: now, calendar: berlin)
        w.applyForecast(.w, strength: 4, at: now)
        w.forecastSwitchedOff()
        XCTAssertNil(w.direction)
        w.applyForecast(.w, strength: 4, at: now)
        w.forgetPlace()
        XCTAssertNil(w.direction)
        w.set(direction: .s, now: now)
        w.forecastSwitchedOff()
        w.forgetPlace()
        XCTAssertEqual(w.direction, .s)
    }

    @MainActor
    func testForecastAtPicksNearestHour() {
        let now = date(2026, 12, 22, 9)
        let w = WindStore(defaults: windDefaults(), now: now, calendar: berlin)
        w.setHourly([.init(date: date(2026, 12, 22, 15), direction: .e, strength: 2), .init(date: date(2026, 12, 22, 16), direction: .n, strength: 3)])
        XCTAssertEqual(w.forecast(at: at(2026, 12, 22, 16, 20))?.direction, .n)
        XCTAssertNil(w.forecast(at: date(2026, 12, 22, 19)))
    }

    // MARK: Sitze und Reviere

    // MARK: Beste Wahl

    private func hours(_ day: Date, from: Int, _ winds: [(WindDir, Int?)]) -> [WindStore.HourWind] {
        let start = berlin.startOfDay(for: day)
        return winds.enumerated().map { item in
            WindStore.HourWind(date: start.addingTimeInterval(Double(from + item.offset) * 3600), direction: item.element.0, strength: item.element.1)
        }
    }

    /// 9:41, Lichtende 16:59: Südwest bis 15 Uhr, um 16 Uhr West.
    private func turningDay(_ current: WindDir = .sw) -> WindTimeline {
        let now = at(2026, 12, 20, 9, 41), dusk = at(2026, 12, 20, 16, 59)
        let list = hours(now, from: 9, [(.sw, 3), (.sw, 3), (.sw, 3), (.sw, 3), (.sw, 3), (.sw, 3), (.sw, 4), (.w, 4)])
        return WindTimeline.make(now: now, current: WindStore.HourWind(date: now, direction: current, strength: 3), isForecast: true, hourly: list,
                                 dusk: dusk, calendar: berlin)
    }

    func testTimelineRunsToTheEndOfLight() {
        let day = turningDay()
        XCTAssertTrue(day.hasForecast)
        XCTAssertEqual(day.lightEnd, at(2026, 12, 20, 16, 59))
        XCTAssertEqual(day.slots.count, 8)
        XCTAssertEqual(day.now?.isNow, true)
        XCTAssertEqual(day.slots.last?.date, at(2026, 12, 20, 16, 0))
        XCTAssertEqual(day.turn?.date, at(2026, 12, 20, 16, 0))
        // Stundenleiste: jetzt, dann in gleichem Abstand 12, 14 und 16 Uhr.
        XCTAssertEqual(day.picks.map(\.date), [at(2026, 12, 20, 9, 41), at(2026, 12, 20, 12, 0), at(2026, 12, 20, 14, 0), at(2026, 12, 20, 16, 0)])
        let later = day.starting(at: at(2026, 12, 20, 16, 0))
        XCTAssertEqual(later.now?.direction, .w)
        XCTAssertEqual(later.slots.count, 1)
        XCTAssertEqual(day.starting(at: at(2026, 12, 20, 22, 0)), day, "unbekannte Stunde ändert nichts")
    }

    /// Ohne lückenlose Vorhersage, bei Handwind und nach dem Büchsenlicht sagt die App nichts über später.
    func testTimelineStaysHonest() {
        let now = at(2026, 12, 20, 9, 41), dusk = at(2026, 12, 20, 16, 59)
        let current = WindStore.HourWind(date: now, direction: .sw, strength: nil)
        let full = hours(now, from: 9, Array(repeating: (WindDir.sw, 3), count: 8))
        var gap = full
        gap.remove(at: 4)
        let cases: [WindTimeline] = [
            WindTimeline.make(now: now, current: current, isForecast: false, hourly: full, dusk: dusk, calendar: berlin),
            WindTimeline.make(now: now, current: current, isForecast: true, hourly: gap, dusk: dusk, calendar: berlin),
            WindTimeline.make(now: now, current: current, isForecast: true, hourly: [], dusk: dusk, calendar: berlin),
            WindTimeline.make(now: now, current: current, isForecast: true, hourly: full, dusk: nil, calendar: berlin),
            WindTimeline.make(now: at(2026, 12, 20, 17, 30), current: current, isForecast: true, hourly: full, dusk: dusk, calendar: berlin)
        ]
        for day in cases {
            XCTAssertEqual(day.slots.count, 1)
            XCTAssertFalse(day.hasForecast)
            XCTAssertTrue(day.picks.isEmpty)
            let outlook = day.outlook(good: [.sw])
            XCTAssertEqual(outlook.fit, .good)
            XCTAssertNil(outlook.goodUntil)
            XCTAssertEqual(SeatText.state(outlook), WindFit.good.title)
        }
        XCTAssertTrue(WindTimeline.make(now: now, current: nil, isForecast: true, hourly: full, dusk: dusk, calendar: berlin).slots.isEmpty)
    }

    func testSeatOutlook() {
        let day = turningDay()
        let whole = day.outlook(good: [.sw, .w])
        XCTAssertTrue(whole.fitsToTheEnd)
        XCTAssertEqual(whole.goodUntil, day.lightEnd)
        let turning = day.outlook(good: [.sw, .s])
        XCTAssertFalse(turning.fitsToTheEnd)
        XCTAssertEqual(turning.goodUntil, at(2026, 12, 20, 16, 0))
        XCTAssertEqual(turning.change?.fit, .borderline)
        let later = day.outlook(good: [.w, .nw])
        XCTAssertEqual(later.fit, .borderline)
        XCTAssertNil(later.goodUntil)
        XCTAssertEqual(later.nextGood?.date, at(2026, 12, 20, 16, 0))
        XCTAssertEqual(day.outlook(good: []).fit, .unknown)
    }

    /// „Knapp“ und „passt nicht“ sagen zuerst, welcher Wind hier gut wäre, dann ab wann es heute passt.
    func testAdviceGivesTheReason() {
        let day = turningDay()
        let good: [WindDir] = [.w, .nw]
        let tight = SeatText.advice(day.outlook(good: good), good: good, wind: .sw)
        let winds = orList(good.map(\.title))
        XCTAssertTrue(tight.hasPrefix(T("seat.nearMiss", winds) + "."), tight)
        XCTAssertTrue(tight.hasSuffix(T("seat.fitsFrom", SeatText.hour(at(2026, 12, 20, 16, 0))) + "."), tight)
        let north: [WindDir] = [.n, .ne]
        XCTAssertEqual(SeatText.advice(day.outlook(good: north), good: north, wind: .sw), T("seat.better", orList(north.map(\.title))) + ".")
    }

    /// Die Linie über dem festen Fuß erscheint nur, solange Inhalt darunterliegt.
    func testFooterLineOnlyOverContent() {
        let edge = FooterEdge()
        XCTAssertFalse(edge.isCovering)
        edge.footTop = 700
        edge.contentEnd = 690
        XCTAssertFalse(edge.isCovering)
        edge.contentEnd = 760
        XCTAssertTrue(edge.isCovering)
    }

    /// Passt länger vor passt kürzer, dann der nähere Sitz, dann der Name. „Knapp“ ist nie die beste Wahl.
    func testBestChoice() {
        let day = turningDay()
        let near = Coord(lat: 50.0, lon: 9.0), far = Coord(lat: 50.01, lon: 9.0)
        let short = Facility(name: "A kurz", kind: .highSeat, at: near, goodWinds: [.sw, .s])
        let long = Facility(name: "Z lang", kind: .pulpit, at: far, goodWinds: [.sw, .w])
        let twin = Facility(name: "B lang", kind: .pulpit, at: near, goodWinds: [.sw, .w])
        let tight = Facility(name: "C knapp", kind: .highSeat, at: near, goodWinds: [.w])
        let open = Facility(name: "D offen", kind: .highSeat, at: near)
        XCTAssertEqual(SeatRanking.best([short, long, tight, open], timeline: day)?.name, "Z lang")
        XCTAssertEqual(SeatRanking.best([long, twin], timeline: day)?.name, "B lang", "gleich lang: nach Name")
        XCTAssertEqual(SeatRanking.best([long, twin], timeline: day, near: far)?.name, "Z lang", "gleich lang: der nähere")
        XCTAssertEqual(SeatRanking.best([long, twin], timeline: day, near: Coord(lat: 52, lon: 9))?.name, "B lang", "zu weit weg: Entfernung zählt nicht")
        XCTAssertNil(SeatRanking.best([tight, open], timeline: day))
        XCTAssertNil(SeatRanking.best([long], timeline: WindTimeline()))
        let next = SeatRanking.next([open, tight, long], timeline: turningDay(.nw))
        XCTAssertEqual(next?.seat.name, "Z lang")
        XCTAssertEqual(next?.slot.date, at(2026, 12, 20, 10, 0))
        XCTAssertNil(SeatRanking.next([open], timeline: day))
        XCTAssertEqual(SeatRanking.sorted([open, tight, long], wind: .sw).map(\.name), ["Z lang", "C knapp", "D offen"])
    }

    func testHourText() {
        let full = at(2026, 12, 20, 16, 0)
        XCTAssertEqual(SeatText.hour(full, language: "de", calendar: berlin), "16\u{00A0}Uhr")
        XCTAssertEqual(SeatText.hour(full, language: "fr", calendar: berlin), "16\u{00A0}h")
        XCTAssertEqual(SeatText.hour(full, language: "nl", calendar: berlin), "16\u{00A0}uur")
        XCTAssertEqual(SeatText.hour(at(2026, 12, 20, 16, 59), language: "de", calendar: berlin), at(2026, 12, 20, 16, 59).clock)
    }

    @MainActor
    func testStoreTimelineAndAge() {
        let now = at(2026, 12, 20, 9, 41), dusk = at(2026, 12, 20, 16, 59)
        let store = WindStore(defaults: windDefaults(), now: now, calendar: berlin)
        XCTAssertTrue(store.timeline(now: now, dusk: dusk).slots.isEmpty)
        store.setHourly(hours(now, from: 9, Array(repeating: (WindDir.sw, 3), count: 8)))
        store.set(direction: .sw, now: now)
        XCTAssertFalse(store.timeline(now: now, dusk: dusk).hasForecast, "Handwind gilt nur für jetzt")
        store.applyForecast(.sw, strength: 3, at: now)
        XCTAssertTrue(store.timeline(now: now, dusk: dusk).hasForecast)
        XCTAssertFalse(store.isOld(now: now))
        XCTAssertTrue(store.isOld(now: now.addingTimeInterval(3700)))
    }

    /// Beispielwind der Fotos: Südwest bis zur vorletzten Stunde, dann West.
    func testDemoHours() {
        let list = DemoData.hours(after: at(2026, 12, 20, 9, 41), calendar: berlin)
        XCTAssertEqual(list.first?.date, at(2026, 12, 20, 9, 0))
        XCTAssertEqual(list.last?.date, at(2026, 12, 20, 16, 0))
        XCTAssertEqual(list.last?.direction, .w)
        XCTAssertTrue(list.dropLast().allSatisfy { $0.direction == .sw })
    }

    func testQuickSpecies() {
        XCTAssertEqual(Species.quick(recent: []), [.reh, .schwarzwild, .fuchs])
        XCTAssertEqual(Species.quick(recent: [.fasan, .fasan, .reh]), [.fasan, .reh, .schwarzwild])
        XCTAssertEqual(Species.quick(recent: [.dachs, .iltis, .fuchs, .reh]), [.dachs, .iltis, .fuchs])
    }

    private func square(_ lat: Double, _ lon: Double) -> [Coord] {
        [Coord(lat: lat, lon: lon), Coord(lat: lat + 0.01, lon: lon), Coord(lat: lat + 0.01, lon: lon + 0.01), Coord(lat: lat, lon: lon + 0.01)]
    }

    func testFacilityBelongsToRevier() {
        let one = Revier(name: "Eins", boundary: square(50, 9)), two = Revier(name: "Zwei", boundary: square(51, 9))
        let f = Facility(name: "Sitz", kind: .highSeat, at: Coord(lat: 50.005, lon: 9.005), revierID: one.id)
        XCTAssertTrue(f.belongs(to: one, known: [one, two]))
        XCTAssertFalse(f.belongs(to: two, known: [one, two]))
        // Revier gelöscht oder nie zugeordnet: der Sitz verschwindet nicht.
        XCTAssertTrue(f.belongs(to: two, known: [two]))
        f.revierID = nil
        XCTAssertTrue(f.belongs(to: two, known: [one, two]))
    }

    /// Erst Sitze setzen, dann die Grenze zeichnen: alles darin gehört danach dazu, Fremdes bleibt unberührt.
    func testRevierAssignAfterDrawing() {
        let other = Revier(name: "Nachbar", boundary: square(50, 9)), new = Revier(name: "Neu", boundary: square(50, 9))
        let inside = Coord(lat: 50.005, lon: 9.005)
        let free = Facility(name: "Frei", kind: .highSeat, at: inside)
        let taken = Facility(name: "Nachbarsitz", kind: .highSeat, at: inside, revierID: other.id)
        let outside = Facility(name: "Weg", kind: .highSeat, at: Coord(lat: 52, lon: 9))
        let h = Harvest(species: .reh, sex: .male, age: .adult, date: date(2026, 5, 3), at: inside)
        let s = Sighting(species: .reh, count: 1, date: date(2026, 5, 3), at: inside)
        RevierAssign.apply(new, known: [other, new], facilities: [free, taken, outside], harvests: [h], sightings: [s])
        XCTAssertEqual(free.revierID, new.id)
        XCTAssertEqual(taken.revierID, other.id)
        XCTAssertNil(outside.revierID)
        XCTAssertEqual(h.revierID, new.id)
        XCTAssertEqual(s.revierID, new.id)
    }

    func testCoordValidity() {
        XCTAssertTrue(Coord(lat: 50, lon: 9).isValid)
        XCTAssertFalse(Coord(lat: 95, lon: 9).isValid)
        XCTAssertFalse(Coord(lat: 50, lon: 200).isValid)
        XCTAssertFalse(Coord(lat: .nan, lon: 9).isValid)
        XCTAssertTrue(Coord(lat: 50.5, lon: 9.25).text.contains("°"))
    }

    func testLocationAccuracy() {
        XCTAssertTrue(LocationProvider.isUsable(accuracy: 12))
        XCTAssertFalse(LocationProvider.isUsable(accuracy: 3000), "ungefährer Standort")
        XCTAssertFalse(LocationProvider.isUsable(accuracy: -1))
    }

    // MARK: Formulare und Strecke

    func testWeightInput() {
        XCTAssertEqual(WeightInput.parse("14,5"), 14.5)
        XCTAssertEqual(WeightInput.parse(" 14.54 "), 14.5)
        for bad in ["", "abc", "0", "-3", "401", "1,2,3"] { XCTAssertNil(WeightInput.parse(bad), bad) }
        XCTAssertEqual(WeightInput.text(nil), "")
        XCTAssertEqual(WeightInput.parse(WeightInput.text(14.5)), 14.5)
        XCTAssertEqual(WeightInput.text(17), "17")
    }

    func testEntryDatesEndToday() {
        let now = date(2026, 12, 22, 9)
        let range = entryDates(calendar: berlin, now: now)
        XCTAssertTrue(range.contains(now))
        // Nachprüfung 27.12.: auch nicht später am selben Tag.
        XCTAssertFalse(range.contains(at(2026, 12, 22, 9, 1)))
        XCTAssertFalse(range.contains(at(2026, 12, 23, 0, 0)))
        XCTAssertTrue(range.contains(date(1980, 1, 1)))
    }

    /// Alter und Geschlecht werden getrennt gewählt. Jede Kombination eines Schalenwilds ist eindeutig beschriftet und nennt das Geschlecht,
    /// auch bei Frischling, Überläufer und Kitz, deren Name es verschweigt.
    func testEveryHoofedChoiceSaysItsSex() {
        for s in Species.allCases {
            guard s.isHoofed else {
                XCTAssertTrue(GameName.ages(for: s).isEmpty, s.rawValue)
                continue
            }
            let ages = GameName.ages(for: s)
            XCTAssertEqual(ages, [.young, .yearling, .adult], s.rawValue)
            XCTAssertEqual(Set(ages.map { GameName.ageTitle(s, $0) }).count, 3, s.rawValue)
            let labels = ages.flatMap { a in [Sex.male, .female].map { GameName.label(s, $0, a) } }
            XCTAssertEqual(Set(labels).count, 6, "\(s.rawValue): \(labels)")
        }
        for (species, age) in [(Species.schwarzwild, AgeClass.young), (.schwarzwild, .yearling), (.reh, .young)] {
            XCTAssertTrue(GameName.hidesSex(species, age))
            for sex in [Sex.male, .female] { XCTAssertTrue(GameName.label(species, sex, age).hasSuffix(sex.title)) }
            XCTAssertFalse(GameName.label(species, .unknown, age).contains(Sex.unknown.title), "ohne Angabe steht nur der Name")
        }
        XCTAssertFalse(GameName.hidesSex(.schwarzwild, .adult), "Keiler und Bache sagen es selbst")
        XCTAssertFalse(GameName.label(.schwarzwild, .male, .adult).contains(Sex.male.title))
        XCTAssertEqual(GameName.label(.fuchs, .female, .unknown), Sex.female.title)
    }

    func testLogFilter() {
        let revier = UUID()
        let all = LogFilter(year: 2026)
        XCTAssertTrue(all.matches(date: date(2026, 4, 1, 0), species: .reh, revierID: nil, calendar: berlin))
        XCTAssertTrue(all.matches(date: at(2027, 3, 31, 23, 59), species: .reh, revierID: nil, calendar: berlin))
        XCTAssertFalse(all.matches(date: date(2027, 4, 1, 0), species: .reh, revierID: nil, calendar: berlin))
        let narrow = LogFilter(year: 2026, species: .fuchs, revierID: revier)
        XCTAssertTrue(narrow.matches(date: date(2026, 5, 1), species: .fuchs, revierID: revier, calendar: berlin))
        XCTAssertFalse(narrow.matches(date: date(2026, 5, 1), species: .reh, revierID: revier, calendar: berlin))
        XCTAssertFalse(narrow.matches(date: date(2026, 5, 1), species: .fuchs, revierID: nil, calendar: berlin))
    }

    /// Häufigste Wildart zuerst, bei Gleichstand immer dieselbe Reihenfolge.
    func testSpeciesRanking() {
        let ranked = SpeciesCount.ranked([(.fuchs, 1), (.reh, 1), (.schwarzwild, 2), (.reh, 1), (.dachs, 1)])
        XCTAssertEqual(ranked.map(\.species), [.reh, .schwarzwild, .fuchs, .dachs])
        XCTAssertEqual(ranked.map(\.count), [2, 2, 1, 1])
    }

    func testCSVFileStartsWithMarkForExcel() {
        let data = CSVFile.data("Wildart;Stück")
        XCTAssertEqual([UInt8](data.prefix(3)), [0xEF, 0xBB, 0xBF])
        XCTAssertEqual(String(decoding: data.dropFirst(3), as: UTF8.self), "Wildart;Stück")
    }

    // MARK: Sicherung und Löschen

    @MainActor
    private func memoryContainer() throws -> ModelContainer {
        try ModelContainer(for: Schema([Revier.self, Facility.self, Harvest.self, Sighting.self]), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Zwei gleiche Stücke in derselben Minute am selben Sitz sind zwei Stücke, auch nach dem Einlesen.
    @MainActor
    func testBackupKeepsTwins() throws {
        let when = date(2026, 11, 28, 17), here = Coord(lat: 50, lon: 9)
        let twins = [1, 2].map { _ in Harvest(species: .schwarzwild, sex: .unknown, age: .young, date: when, at: here) }
        let json = Backup.json(reviere: [], facilities: [], harvests: twins, sightings: [])
        let box = try memoryContainer()
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext).added, 2)
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext).added, 0)
        XCTAssertEqual(try box.mainContext.fetchCount(FetchDescriptor<Harvest>()), 2)
        withExtendedLifetime(box) {}
    }

    /// Ältere Sicherung ohne Kennungen: nichts doppelt, nichts verloren.
    func testBackupNewItemsWithoutIDs() {
        struct Item: Equatable { var id: UUID?; var key: String }
        let known = UUID()
        let items = [Item(id: nil, key: "a"), Item(id: nil, key: "a"), Item(id: nil, key: "b")]
        let new = Backup.newItems(items, id: { $0.id }, key: { $0.key }, existing: [(id: known, key: "a")])
        XCTAssertEqual(new, [items[1], items[2]])
        XCTAssertTrue(Backup.newItems([Item(id: known, key: "geändert")], id: { $0.id }, key: { $0.key }, existing: [(id: known, key: "a")]).isEmpty)
    }

    @MainActor
    func testBackupRejectsBrokenPlacesAndCounts() throws {
        let raw = """
        {"version":3,"reviere":[],"facilities":[{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","name":"X","kind":"highSeat","lat":500,"lon":8,"goodWinds":"","note":""}],
         "harvests":[],
         "sightings":[{"species":"fuchs","count":-5,"date":"2026-05-04T21:00:00Z","lat":50,"lon":8,"note":""}]}
        """
        let box = try memoryContainer()
        XCTAssertEqual(try Backup.restore(Data(raw.utf8), into: box.mainContext).added, 1)
        XCTAssertEqual(try box.mainContext.fetch(FetchDescriptor<Sighting>()).first?.count, 1)
        withExtendedLifetime(box) {}
    }

    @MainActor
    func testWipeRemovesEntriesAndSettings() throws {
        let box = try memoryContainer()
        let context = box.mainContext, here = Coord(lat: 50, lon: 9)
        let h = Harvest(species: .reh, sex: .male, age: .adult, date: date(2026, 5, 3), at: here)
        h.photo = Data([1, 2, 3])
        context.insert(h)
        context.insert(Sighting(species: .reh, count: 1, date: date(2026, 5, 3), at: here))
        context.insert(Facility(name: "Sitz", kind: .highSeat, at: here))
        context.insert(Revier(name: "Revier", boundary: square(50, 9)))
        try context.save()
        try Wipe.entries(in: context)
        let left = try context.fetchCount(FetchDescriptor<Harvest>()) + context.fetchCount(FetchDescriptor<Sighting>())
            + context.fetchCount(FetchDescriptor<Facility>()) + context.fetchCount(FetchDescriptor<Revier>())
        XCTAssertEqual(left, 0)
        let d = windDefaults()
        Wipe.settingKeys.forEach { d.set("x", forKey: $0) }
        Wipe.settings(d)
        XCTAssertTrue(Wipe.settingKeys.allSatisfy { d.object(forKey: $0) == nil })
        withExtendedLifetime(box) {}
    }

    // MARK: Texte, Farben, Schrift

    private func strings(_ code: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code), code)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], code)
    }

    /// Alle acht Sprachen haben dieselben Texte; keiner ist leer.
    func testAllLanguagesComplete() throws {
        let german = Set(try strings("de").keys)
        XCTAssertGreaterThan(german.count, 300)
        for code in LanguageChoice.codes {
            let table = try strings(code)
            XCTAssertEqual(Set(table.keys), german, code)
            XCTAssertTrue(table.values.allSatisfy { !$0.isEmpty }, code)
        }
    }

    /// Texte mit zusammengesetzten Schlüsseln sind da.
    func testDynamicKeysHaveTexts() throws {
        let table = try strings("de")
        var keys: [String] = []
        for d in WindDir.allCases { keys += ["wind.\(d.rawValue)", "windlong.\(d.rawValue)"] }
        for s in Species.allCases { keys.append("species.\(s.rawValue)") }
        for f in FacilityKind.allCases { keys.append("facility.\(f.rawValue)") }
        for e in EntryKind.allCases { keys += ["entry.\(e.rawValue)", "entry.\(e.rawValue).d"] }
        for topic in AboutView.topics { keys += [topic, topic + ".t"] }
        keys += ["plan.title", "plan.hint", "plan.fit", "plan.next", "log.first.harvest", "log.first.sighting"]
        for key in keys { XCTAssertNotNil(table[key], key) }
    }

    /// Jagdzeiten sind nicht amtlich geprüft: die App muss sagen, dass sie keine zeigt.
    func testSeasonsAreNotClaimed() throws {
        XCTAssertTrue(try XCTUnwrap(strings("de")["about.seasons"]).contains("zeigt die App nicht"))
        XCTAssertTrue(try XCTUnwrap(strings("en")["about.seasons"]).contains("does not show"))
    }

    /// Ohne KI darf der Kern weder „Auswertungen“ noch eine KI-Zustimmung ansprechen.
    @MainActor
    func testConfigWithoutAI() {
        let config = AppRecipe.config
        XCTAssertFalse(config.usesAI)
        XCTAssertNil(config.subscriptions.weeklyID)
        XCTAssertEqual(AppRecipe.coreTexts.count, 3)
        for text in AppRecipe.coreTexts.values {
            XCTAssertFalse(text.localizedCaseInsensitiveContains("auswertung"))
            XCTAssertFalse(text.hasPrefix("core."))
        }
    }

    func testWindText() {
        XCTAssertEqual(WindText.short(.n, nil), WindDir.n.title)
        XCTAssertEqual(WindText.short(.n, 3), "\(WindDir.n.title)\u{00A0}3")
    }

    /// Jede Windangabe sagt, dass sie die Herkunft meint.
    func testWindIsAlwaysNamedByOrigin() {
        XCTAssertTrue(WindText.from(.sw, 3).hasSuffix(WindText.short(.sw, 3)))
        XCTAssertGreaterThan(WindText.from(.sw).count, WindDir.sw.title.count + 1)
        XCTAssertFalse(WindText.from(.sw).contains("wind."))
        XCTAssertTrue(WindText.from(.w, language: "fr").hasPrefix("d’"))
        XCTAssertFalse(WindText.from(.sw, language: "fr").hasPrefix("d’"))
        XCTAssertEqual(SeatText.wind(.sw, 3), WindText.short(.sw, 3) + "\u{00A0}Bft")
        XCTAssertEqual(SeatText.wind(.sw, nil), WindDir.sw.title)
    }

    /// Trittsiegel nur für Arten mit bestätigter Form, keines doppelt vergeben, alle im Raster und zweiseitig gezeichnet.
    func testTracks() {
        let tracks = Species.allCases.compactMap(\.track)
        XCTAssertEqual(Set(tracks).count, tracks.count)
        XCTAssertEqual(Set(tracks), Set(TrackGlyph.allCases))
        XCTAssertNil(Species.rotwild.track, "Rotwild trägt nicht das Siegel des Rehs")
        XCTAssertNil(Species.sonstige.track)
        for track in TrackGlyph.allCases {
            let box = track.path.boundingRect
            XCTAssertFalse(track.path.isEmpty, track.rawValue)
            XCTAssertTrue(CGRect(x: 0, y: 0, width: TrackGlyph.grid, height: TrackGlyph.grid).contains(box), "\(track.rawValue): \(box)")
            XCTAssertGreaterThan(box.height, 30, track.rawValue)
            XCTAssertEqual(box.midX, TrackGlyph.grid / 2, accuracy: 0.6, track.rawValue)
        }
        // Rotwild trägt ein Geweih: ein eigenes Zeichen, aber kein behaupteter Tritt.
        XCTAssertNotNil(Species.rotwild.sign)
        XCTAssertNil(Species.damwild.sign)
        XCTAssertEqual(Species.reh.sign, TrackGlyph.roe.path)
        let antlers = TrackGlyph.antlers.boundingRect
        XCTAssertTrue(CGRect(x: 0, y: 0, width: TrackGlyph.grid, height: TrackGlyph.grid).contains(antlers), "\(antlers)")
        XCTAssertEqual(antlers.midX, TrackGlyph.grid / 2, accuracy: 0.6)
        let square = TrackGlyph.read("M2 3L10 3L10 9Z")
        XCTAssertEqual(square.boundingRect, CGRect(x: 2, y: 3, width: 8, height: 6))
        XCTAssertTrue(TrackGlyph.read("").isEmpty)
    }

    func testSpeciesTiles() {
        let quick: [Species] = [.reh, .schwarzwild, .fuchs]
        XCTAssertEqual(Species.tiles(quick: quick, picked: nil), quick)
        XCTAssertEqual(Species.tiles(quick: quick, picked: .reh), quick)
        XCTAssertEqual(Species.tiles(quick: quick, picked: .dachs), [.reh, .schwarzwild, .dachs])
    }

    func testWeightSteps() {
        XCTAssertEqual(WeightInput.step("16", by: 1), "17")
        XCTAssertEqual(WeightInput.step("16", by: -1), "15")
        XCTAssertEqual(WeightInput.parse(WeightInput.step("14,5", by: 1)), 15.5)
        XCTAssertEqual(WeightInput.step("", by: 1), "1")
        XCTAssertEqual(WeightInput.step("", by: -1), "")
        XCTAssertEqual(WeightInput.step("1", by: -1), "1")
        XCTAssertEqual(WeightInput.step("400", by: 1), "400")
        XCTAssertEqual(WeightInput.step("abc", by: 1), "abc")
    }

    /// Jede Schriftgröße wächst, aber nur bis zu ihrer Obergrenze.
    func testTypeCaps() {
        for size in [11, 13, 15, 16, 17, 20, 22, 26, 30, 34, 40, 52, 76, 92] as [CGFloat] {
            XCTAssertGreaterThan(JKType.cap(size), size)
            XCTAssertLessThanOrEqual(JKType.cap(size), size * 2.1)
        }
        XCTAssertEqual(JKType.style(16), .body)
        XCTAssertEqual(JKType.style(52), .largeTitle)
    }

    /// Gesperrte Knöpfe bleiben lesbar (mindestens 4,5:1), hell und dunkel.
    func testDisabledButtonContrast() {
        func luminance(_ color: UIColor) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            func linear(_ c: CGFloat) -> Double { c <= 0.03928 ? Double(c) / 12.92 : pow((Double(c) + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let text = luminance(UIColor(AppRecipe.disabledText).resolvedColor(with: traits))
            let fill = luminance(UIColor(AppRecipe.disabledFill).resolvedColor(with: traits))
            XCTAssertGreaterThan((max(text, fill) + 0.05) / (min(text, fill) + 0.05), 4.5)
        }
    }

    // MARK: Zeichnungen und Aussehen

    /// Die Fahne läuft vom Sitz bis zur Spitze bei 1, bleibt im Winkel von 20° und liegt symmetrisch zur Zugrichtung.
    func testScentPlumeShape() {
        XCTAssertEqual(ScentPlume.outline.map { Double($0.x) }.max() ?? 0, 1, accuracy: 0.001)
        for p in ScentPlume.outline + ScentPlume.threads.flatMap({ $0 }) {
            XCTAssertLessThanOrEqual(abs(atan2(Double(p.y), Double(p.x))) * 180 / .pi, ScentFlag.halfAngle + 0.01)
        }
        let sum = ScentPlume.outline.reduce(0) { $0 + Double($1.y) }
        XCTAssertEqual(sum, 0, accuracy: 0.001)
    }

    /// Auf der Karte zeigt die Spitze in die Richtung, in die der Geruch zieht: Südwestwind → Nordosten.
    func testScentPlumeOnMap() {
        let seat = Coord(lat: 50.5, lon: 9.24)
        let tip = seat.offset(meters: 300, bearing: WindDir.sw.scentDegrees)
        XCTAssertEqual(seat.distance(to: tip), 300, accuracy: 6)
        XCTAssertGreaterThan(tip.lat, seat.lat)
        XCTAssertGreaterThan(tip.lon, seat.lon)
    }

    func testRevierFitKeepsNorthUpAndInside() throws {
        let size = CGSize(width: 300, height: 200)
        let fit = try XCTUnwrap(RevierFit(DemoData.boundary, size: size, padding: 20))
        for c in DemoData.boundary {
            XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: 19.9, dy: 19.9).contains(fit.point(c)))
        }
        let south = fit.point(DemoData.center), north = fit.point(Coord(lat: DemoData.center.lat + 0.002, lon: DemoData.center.lon))
        XCTAssertLessThan(north.y, south.y)
        XCTAssertNil(RevierFit([DemoData.center], size: size, padding: 20))
    }

    func testDaylightScaleOrder() throws {
        let day = Astro.day(date(2026, 12, 14), lat: 50.11, lon: 8.68, calendar: berlin)
        let scale = try XCTUnwrap(DaylightScale(day))
        XCTAssertGreaterThan(scale.dawn, 0)
        XCTAssertLessThan(scale.dawn, scale.sunrise)
        XCTAssertLessThan(scale.sunrise, scale.sunset)
        XCTAssertLessThan(scale.sunset, scale.dusk)
        XCTAssertLessThan(scale.dusk, 1)
        XCTAssertEqual(scale.position(date(2026, 12, 13)), 0)
        XCTAssertEqual(scale.position(date(2026, 12, 15)), 1)
        XCTAssertNil(DaylightScale(Astro.Day()))
    }

    func testDuskMode() {
        let place = Coord(lat: 50.11, lon: 8.68)
        let noon = date(2026, 12, 14), night = date(2026, 12, 14, 21)
        XCTAssertNil(DuskMode.auto.scheme(at: noon, place: place, calendar: berlin))
        XCTAssertEqual(DuskMode.auto.scheme(at: night, place: place, calendar: berlin), .dark)
        XCTAssertNil(DuskMode.auto.scheme(at: night, place: nil, calendar: berlin))
        XCTAssertNil(DuskMode.system.scheme(at: night, place: place, calendar: berlin))
        XCTAssertEqual(DuskMode.dark.scheme(at: noon, place: nil, calendar: berlin), .dark)
        for mode in DuskMode.allCases { XCTAssertFalse(mode.title.hasPrefix("look.")) }
    }

    /// Unter dem Kaufknopf stehen Betrag und, mit Gratis-Test, der Tag der ersten Abbuchung.
    func testPremiumFinePrint() {
        let yearly = PremiumPlan(id: "y", isYearly: true, price: "22,99 €", perMonth: nil, trialDays: 7, product: nil)
        let text = yearly.finePrint(today: date(2026, 12, 25), calendar: berlin)
        XCTAssertTrue(text.contains("22,99 €"))
        XCTAssertFalse(text.contains("2027"), "Tag und Monat genügen, das Jahr macht die Zeile nur länger")
        XCTAssertTrue(text.contains("1"))
        XCTAssertFalse(text.contains("25"), "abgebucht wird sieben Tage später")
        XCTAssertFalse(text.contains("%"))
        let monthly = PremiumPlan(id: "m", isYearly: false, price: "2,99 €", perMonth: nil, trialDays: 0, product: nil)
        XCTAssertTrue(monthly.finePrint(today: date(2026, 12, 25), calendar: berlin).contains("2,99 €"))
    }

    /// Ohne Gratis-Test steht der Betrag auf dem Knopf; über dem Knopf und auf der Einstiegsseite immer der Preis von Apple.
    func testPremiumWords() {
        let trial = PremiumPlan(id: "y", isYearly: true, price: "22,99 €", perMonth: "1,92 €", trialDays: 7, product: nil)
        let plain = PremiumPlan(id: "m", isYearly: false, price: "2,99 €", perMonth: nil, trialDays: 0, product: nil)
        XCTAssertFalse(trial.button().contains("%"))
        XCTAssertFalse(trial.button(short: true).contains("22,99"))
        XCTAssertTrue(plain.button().contains("2,99 €"))
        XCTAssertTrue(trial.foot.contains("22,99 €"))
        XCTAssertTrue(trial.foot.contains("7"))
        XCTAssertTrue(plain.foot.contains("2,99 €"))
        for plan in [trial, plain] { XCTAssertTrue(plan.foot.hasSuffix(T("paywall.renewsLine", "")), plan.foot) }
        XCTAssertTrue(PremiumPlan.intro(trial).contains("22,99 €"))
        XCTAssertFalse(PremiumPlan.intro(nil).contains("€"))
    }

    /// Die eigene Begrüßung hängt am Schlüssel des Kerns: „Alle Daten löschen“ muss sie zurückbringen.
    @MainActor
    func testResetShowsWelcomeAgain() {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        let before = UserDefaults.standard.object(forKey: StartView.stageKey)
        defer { UserDefaults.standard.set(before, forKey: StartView.stageKey) }
        UserDefaults.standard.set(2, forKey: StartView.stageKey)
        core.resetOnboarding()
        XCTAssertEqual(UserDefaults.standard.integer(forKey: StartView.stageKey), 0)
    }

    // MARK: Karte

    /// Namen überdecken weder Zeichen noch einander; ohne Platz fehlt der Name, das Zeichen bleibt antippbar.
    func testNameLayout() {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        func item(_ x: CGFloat, _ y: CGFloat, isSeat: Bool = true) -> NameLayout.Item {
            NameLayout.Item(id: UUID(), isSeat: isSeat, point: CGPoint(x: x, y: y), radius: 16, size: CGSize(width: 90, height: 18))
        }
        let items = [item(100, 200), item(130, 230), item(380, 400), item(250, 600, isSeat: false)]
        let spots = NameLayout.place(items, in: bounds)
        XCTAssertGreaterThanOrEqual(spots.count, 3)
        let boxes = items.compactMap { i in
            spots[i.id].map { CGRect(x: i.point.x + $0.x - 45, y: i.point.y + $0.y - 9, width: 90, height: 18) }
        }
        for (n, box) in boxes.enumerated() {
            XCTAssertLessThanOrEqual(box.maxX, bounds.maxX + 0.01)
            for other in boxes.dropFirst(n + 1) { XCTAssertFalse(box.intersects(other)) }
        }
        let crowd = (0..<6).map { _ in item(200, 200) }
        XCTAssertLessThan(NameLayout.place(crowd, in: bounds).count, 6)
    }

    /// Läuft die Grenze unter dem Zeichen durch, rückt der Name zur Seite; ein Linienzug außerhalb stört nicht.
    func testNamesStayOffTheBorder() throws {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        let border = [CGPoint(x: 170, y: 100), CGPoint(x: 170, y: 700), CGPoint(x: 380, y: 700), CGPoint(x: 380, y: 100)]
        let item = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 200, y: 400), radius: 16, size: CGSize(width: 90, height: 18))
        func box(_ o: CGPoint) -> CGRect { CGRect(x: 200 + o.x - 45, y: 400 + o.y - 9, width: 90, height: 18) }
        let plain = try XCTUnwrap(NameLayout.place([item], in: bounds)[item.id])
        XCTAssertTrue(NameLayout.crosses(border, box(plain)))
        let moved = try XCTUnwrap(NameLayout.place([item], in: bounds, avoiding: [border])[item.id])
        XCTAssertFalse(NameLayout.crosses(border, box(moved)))
        XCTAssertFalse(NameLayout.crosses(border, CGRect(x: 200, y: 200, width: 50, height: 50)), "ganz innerhalb")
        XCTAssertFalse(NameLayout.crosses(border, CGRect(x: 0, y: 200, width: 50, height: 50)), "ganz außerhalb")
        XCTAssertFalse(NameLayout.crosses([], CGRect(x: 0, y: 0, width: 50, height: 50)))
    }

    /// Bei sehr großer Schrift fehlt ein Name lieber, als auf der Grenze zu stehen; Fahnen bleiben frei, solange es einen anderen Platz gibt.
    @MainActor
    func testNamesAvoidPlumesAndStrictBorders() throws {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        let item = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 200, y: 400), radius: 16, size: CGSize(width: 90, height: 18))
        func box(_ o: CGPoint) -> CGRect { CGRect(x: 200 + o.x - 45, y: 400 + o.y - 9, width: 90, height: 18) }
        // Wind aus Norden: Die Fahne zieht nach unten, genau dorthin, wo der Name sonst steht.
        let plume = ScentPlumeView.outline(at: item.point, reach: CGVector(dx: 0, dy: 120))
        let plain = try XCTUnwrap(NameLayout.place([item], in: bounds)[item.id])
        XCTAssertTrue(NameLayout.covers(plume, box(plain)))
        let moved = try XCTUnwrap(NameLayout.place([item], in: bounds, plumes: [plume])[item.id])
        XCTAssertFalse(NameLayout.covers(plume, box(moved)))
        // Ein so schmales Revier, dass jeder Platz die Grenze berührt.
        let slim = [CGPoint(x: 180, y: 0), CGPoint(x: 220, y: 0), CGPoint(x: 220, y: 800), CGPoint(x: 180, y: 800)]
        XCTAssertNotNil(NameLayout.place([item], in: bounds, avoiding: [slim])[item.id])
        let tight = NameLayout.Item(id: UUID(), isSeat: true, point: item.point, radius: 16, size: CGSize(width: 200, height: 18))
        XCTAssertNil(NameLayout.place([tight], in: bounds, avoiding: [slim], strict: true)[tight.id])
    }

    func testSpotsSpreadApart() {
        let same = CGPoint(x: 50, y: 50)
        let result = SpotLayout.spread([same, same, CGPoint(x: 52, y: 50), CGPoint(x: 150, y: 90)])
        XCTAssertEqual(result.count, 4)
        XCTAssertEqual(result[3], CGPoint(x: 150, y: 90))
        for i in 0..<3 {
            for j in (i + 1)..<3 { XCTAssertGreaterThan(hypot(result[i].x - result[j].x, result[i].y - result[j].y), 10) }
        }
        XCTAssertEqual(SpotLayout.spread([same]), [same])
        // Mit Größen: Die jüngste Marke bleibt stehen, dazwischen ist Luft.
        let radii: [CGFloat] = [15, 11, 11], marks = SpotLayout.spread([same, same, CGPoint(x: 60, y: 50)], radii: radii, fixed: 0)
        XCTAssertEqual(marks[0], same)
        for i in 0..<3 {
            for j in (i + 1)..<3 {
                XCTAssertGreaterThan(hypot(marks[i].x - marks[j].x, marks[i].y - marks[j].y), radii[i] + radii[j] + 3)
            }
        }
    }

    /// Der Sitz steht auf jedem iPhone genau in der Mitte von Rose und Kreisen, im selben Maßstab, und die Rose passt zwischen Kopf und Blatt.
    func testSeatStandsInTheMiddleOfItsRose() {
        for (width, screen, top) in [(375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (440, 956, 62)] as [(CGFloat, CGFloat, CGFloat)] {
            for sheet in [250, 340] as [CGFloat] {
                let frame = SeatFrame(width: width, screen: screen, headBottom: top + 88, sheet: sheet)
                for seat in DemoData.seats.map(\.coord) {
                    let map = frame.map(around: seat)
                    XCTAssertEqual(map.point(seat).x, frame.mid.x, accuracy: 0.001)
                    XCTAssertEqual(map.point(seat).y, frame.mid.y, accuracy: 0.001)
                    for bearing in [0.0, 90, 180, 270] {
                        let p = map.point(seat.offset(meters: 300, bearing: bearing))
                        XCTAssertEqual(hypot(p.x - frame.mid.x, p.y - frame.mid.y), map.length(meters: 300), accuracy: 0.1)
                    }
                    XCTAssertLessThan(map.length(meters: 300), frame.ring - 8)
                }
                XCTAssertGreaterThanOrEqual(frame.mid.y - frame.ring, top + 88)
                XCTAssertLessThanOrEqual(frame.mid.y + frame.ring, screen - sheet)
            }
        }
    }

    /// Weicht Apples Bild vom bestellten Ausschnitt ab, wird es so gezeichnet, dass seine Ecken wieder stimmen.
    @MainActor
    func testMapImageIsAlignedToItsCorners() throws {
        let size = CGSize(width: 200, height: 100)
        let exact = try XCTUnwrap(MapImages.placement(first: .zero, last: CGPoint(x: 200, y: 100), image: CGSize(width: 200, height: 140), in: size))
        XCTAssertEqual(exact, CGRect(x: 0, y: 0, width: 200, height: 140))
        let first = CGPoint(x: 10, y: 20), last = CGPoint(x: 110, y: 70)
        let target = try XCTUnwrap(MapImages.placement(first: first, last: last, image: CGSize(width: 120, height: 90), in: size))
        XCTAssertEqual(target.minX + first.x * target.width / 120, 0, accuracy: 0.001)
        XCTAssertEqual(target.minY + first.y * target.height / 90, 0, accuracy: 0.001)
        XCTAssertEqual(target.minX + last.x * target.width / 120, 200, accuracy: 0.001)
        XCTAssertEqual(target.minY + last.y * target.height / 90, 100, accuracy: 0.001)
        XCTAssertNil(MapImages.placement(first: last, last: first, image: size, in: size))
    }

    /// Ein gleichmäßiger Versatz in der Umrechnung der Karte darf keinen Grenzpunkt verschieben.
    @MainActor
    func testTapIsMeasuredFromTheCrosshair() {
        let center = Coord(lat: 50.505, lon: 9.24), finger = Coord(lat: 50.507, lon: 9.243)
        let shift = 0.0009
        let result = Crosshair.corrected(Coord(lat: finger.lat + shift, lon: finger.lon - shift), middle: Coord(lat: center.lat + shift, lon: center.lon - shift), center: center)
        XCTAssertEqual(result.lat, finger.lat, accuracy: 0.0000001)
        XCTAssertEqual(result.lon, finger.lon, accuracy: 0.0000001)
    }

    /// Die Fahne auf der laufenden Karte: sehr klein entfällt sie, sehr nah wird sie gekürzt und zeigt weiter in dieselbe Richtung.
    @MainActor
    func testPlumeOnTheLiveMapStaysReasonable() throws {
        XCTAssertNil(ScentPlumeView.capped(CGVector(dx: 2, dy: 2)))
        XCTAssertNil(ScentPlumeView.capped(CGVector(dx: CGFloat.nan, dy: 2)))
        XCTAssertEqual(ScentPlumeView.capped(CGVector(dx: 30, dy: -40)), CGVector(dx: 30, dy: -40))
        let long = try XCTUnwrap(ScentPlumeView.capped(CGVector(dx: 3000, dy: -4000)))
        XCTAssertEqual(hypot(long.dx, long.dy), ScentPlumeView.longest, accuracy: 0.01)
        XCTAssertEqual(long.dx / long.dy, -0.75, accuracy: 0.0001)
    }

    /// Das Lichtband ist maßstäblich: gleich viele Minuten sind gleich lang, und jede Beschriftung steht unter ihrer Stelle.
    func testLightScaleIsProportional() {
        let start = at(2026, 12, 20, 14, 5), end = at(2026, 12, 20, 16, 59)
        let scale = LightScale(start: start, end: end, width: 353)
        XCTAssertEqual(scale.x(start), LightScale.knob)
        XCTAssertEqual(scale.x(end), scale.dusk)
        let hours = [15, 16].map { scale.x(at(2026, 12, 20, $0, 0)) }
        let perMinute = (scale.dusk - LightScale.knob) / 174
        XCTAssertEqual(hours[0] - scale.x(start), 55 * perMinute, accuracy: 0.01)
        XCTAssertEqual(hours[1] - hours[0], 60 * perMinute, accuracy: 0.01)
        XCTAssertEqual(scale.dusk - hours[1], 59 * perMinute, accuracy: 0.01)
        XCTAssertEqual(scale.x(end.addingTimeInterval(9999)), scale.dusk)
        let slots = [WindSlot(date: start, isNow: true, direction: .sw, strength: 3), WindSlot(date: at(2026, 12, 20, 15, 0), isNow: false, direction: .sw, strength: 4)]
        XCTAssertEqual(scale.nearest(hours[0] + 20, in: slots), slots[1])
        XCTAssertEqual(scale.nearest(-50, in: slots), slots[0])
    }

    /// Beschriftungen überdecken sich nie, bleiben im Bild und die erste gewinnt.
    func testLightLabelsHaveRoom() {
        let dates = (0..<4).map { at(2026, 12, 20, 12 + $0, 0) }
        let places = LightScale.labels([(id: dates[0], x: 100, width: 60), (id: dates[1], x: 130, width: 60), (id: dates[2], x: 4, width: 50),
                                        (id: dates[3], x: 340, width: 60)], in: 353)
        XCTAssertEqual(places[dates[0]], 100)
        XCTAssertNil(places[dates[1]], "kein Platz neben der wichtigeren")
        XCTAssertEqual(places[dates[2]], 25)
        XCTAssertEqual(places[dates[3]], 323)
    }

    /// Bei „knapp“ und „passt nicht“ steht der Grund dabei, sonst nichts.
    func testNeedsNamesTheReason() throws {
        XCTAssertNil(SeatText.needs(good: [.sw], wind: .sw))
        XCTAssertNil(SeatText.needs(good: [], wind: .sw))
        XCTAssertNil(SeatText.needs(good: [.n], wind: nil))
        let bad = try XCTUnwrap(SeatText.needs(good: [.n, .ne], wind: .sw))
        XCTAssertTrue(bad.contains(WindDir.n.title + "/" + WindDir.ne.title), bad)
        let tight = try XCTUnwrap(SeatText.needs(good: [.w, .nw], wind: .sw))
        XCTAssertTrue(tight.contains(WindDir.w.title + "/" + WindDir.nw.title), tight)
        let many = try XCTUnwrap(SeatText.needs(good: [.n, .ne, .e, .nw], wind: .s))
        XCTAssertTrue(many.hasSuffix("…"))
        XCTAssertEqual(many.filter { $0 == "/" }.count, 1, "höchstens zwei Winde")
    }

    /// Zweite Zeile auf der Karte: erst was sich heute ändert, sonst was fehlt; passt es bis zuletzt, nichts.
    func testMapNote() throws {
        let four = at(2026, 12, 20, 16, 0)
        let timeline = WindTimeline(slots: [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3),
                                            WindSlot(date: four, isNow: false, direction: .w, strength: 4)], lightEnd: at(2026, 12, 20, 16, 59))
        func note(_ good: [WindDir]) -> String? { SeatText.mapNote(timeline.outlook(good: good), good: good, wind: .sw) }
        XCTAssertNil(note([.sw, .w]))
        XCTAssertEqual(note([.nw, .w]), T("seat.fitsFrom", SeatText.hour(four)))
        XCTAssertEqual(note([.s, .sw]), T("seat.tightFrom", SeatText.hour(four)))
        let missing = try XCTUnwrap(note([.n, .ne]))
        XCTAssertTrue(missing.contains(WindDir.n.title + "/" + WindDir.ne.title), missing)
        XCTAssertTrue(missing.first?.isUppercase == true)
        XCTAssertNil(note([]))
    }

    /// Der Satz zu jetzt (Plan, Vorlesen) sagt dasselbe wie das Zeichen: nie „knapp“ neben dem Haken.
    func testOneStatementPerSeat() {
        let four = at(2026, 12, 20, 16, 0), dusk = at(2026, 12, 20, 16, 59)
        let slots = [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3), WindSlot(date: four, isNow: false, direction: .w, strength: 4)]
        let timeline = WindTimeline(slots: slots, lightEnd: dusk)
        func now(_ good: [WindDir]) -> String? { SeatText.now(timeline.outlook(good: good)) }
        XCTAssertEqual(now([.sw, .w]), SeatText.capital(T("fit.goodUntil", dusk.clock)))
        XCTAssertEqual(now([.s, .sw]), SeatText.capital(T("fit.goodUntil", SeatText.hour(four))))
        XCTAssertEqual(now([.nw, .w]), SeatText.capital(T("fit.borderline")))
        XCTAssertEqual(now([.n, .ne]), SeatText.capital(T("fit.bad")))
        XCTAssertNil(now([]))
        let onlyNow = WindTimeline(slots: [slots[0]], lightEnd: nil)
        XCTAssertEqual(SeatText.now(onlyNow.outlook(good: [.sw])), SeatText.capital(T("fit.good")), "ohne Vorhersage kein „bis“")
    }

    /// Wird ein Sitz später passend, steht das als Antwort oben und danach nicht noch einmal im Satz.
    func testLaterComesFirst() throws {
        let four = at(2026, 12, 20, 16, 0)
        let slots = [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3), WindSlot(date: four, isNow: false, direction: .w, strength: 4)]
        let timeline = WindTimeline(slots: slots, lightEnd: at(2026, 12, 20, 16, 59))
        let good: [WindDir] = [.w, .nw], outlook = timeline.outlook(good: good)
        let later = try XCTUnwrap(SeatText.later(outlook))
        XCTAssertEqual(later, T("seat.fitsFrom", SeatText.hour(four)))
        XCTAssertFalse(SeatText.advice(outlook, good: good, wind: .sw, tellsWhen: false).contains(later))
        XCTAssertTrue(SeatText.advice(outlook, good: good, wind: .sw).contains(later))
        XCTAssertNil(SeatText.later(timeline.outlook(good: [.sw])), "passt schon jetzt")
        XCTAssertNil(SeatText.later(timeline.outlook(good: [.n, .ne])), "passt heute nicht mehr")
        XCTAssertNil(SeatText.later(timeline.outlook(good: [])))
        XCTAssertEqual(SeatText.atPresent(.borderline, slot: slots[0]), T("seat.now.tight"))
        XCTAssertEqual(SeatText.atPresent(.bad, slot: slots[0]), T("seat.now.bad"))
        XCTAssertTrue(SeatText.atPresent(.borderline, slot: slots[1]).hasPrefix(SeatText.hour(four)))
    }

    /// Jeder Sitz trägt Namen und Zeile, Kirrung und Suhle nah herangezoomt ihren Namen; beim gewählten Sitz steht der Rest im Blatt.
    @MainActor
    func testEveryPlaceIsNamed() {
        let place = Coord(lat: 50.5, lon: 9.2)
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: place, goodWinds: [.w], revierID: nil)
        let bait = Facility(name: "Kirrung", kind: .bait, at: place, goodWinds: [], revierID: nil)
        let outlook = SeatOutlook(fit: .borderline)
        func lines(_ f: Facility, chosen: Bool = false, large: Bool = false) -> [String] {
            FacilityPin.lines(f, outlook: outlook, wind: .sw, isChosen: chosen, large: large).map(\.text)
        }
        XCTAssertEqual(lines(seat), ["Bachsitz", SeatText.mapLine(outlook, good: [.w], wind: .sw) ?? ""])
        XCTAssertEqual(lines(seat, chosen: true), ["Bachsitz"])
        XCTAssertEqual(lines(seat, large: true), ["Bachsitz"])
        XCTAssertEqual(lines(bait), ["Kirrung"])
        let brief = FacilityPin.lines(seat, outlook: outlook, wind: .sw, isChosen: false, isBrief: true, large: false)
        XCTAssertEqual(brief.count, 2, "auch zwischen vielen Zeichen steht der Grund, wenn der Wind nicht ganz passt")
        let fitting = FacilityPin.lines(seat, outlook: SeatOutlook(fit: .good), wind: .w, isChosen: false, isBrief: true, large: false)
        XCTAssertEqual(fitting.map(\.text), ["Bachsitz"], "passt er, reicht zwischen vielen Zeichen der Name")
        XCTAssertFalse(MapScreen.isCrowded(extras: 4, near: false))
        XCTAssertTrue(MapScreen.isCrowded(extras: 5, near: false))
        XCTAssertFalse(MapScreen.isCrowded(extras: 50, near: true), "nah herangezoomt steht alles da")
        let bare = NameLayout.Item(id: UUID(), isSeat: false, point: CGPoint(x: 100, y: 100), radius: 6, size: FacilityPin.size([]))
        XCTAssertTrue(NameLayout.spots([bare], short: [bare.id: .zero], in: CGRect(x: 0, y: 0, width: 390, height: 800)).isEmpty)
    }

    /// Sitze sind immer beschriftet, Kirrung, Suhle und Co. erst nah herangezoomt.
    @MainActor
    func testSeatsAreAlwaysNamedOthersOnlyNear() {
        XCTAssertTrue(FacilityPin.isNamed(isSeat: true, near: false))
        XCTAssertTrue(FacilityPin.isNamed(isSeat: true, near: true))
        XCTAssertFalse(FacilityPin.isNamed(isSeat: false, near: false))
        XCTAssertTrue(FacilityPin.isNamed(isSeat: false, near: true))
        // Eine Kirrung ohne Beschriftung kürzt die des Sitzes nicht, ihr Zeichen bleibt aber frei.
        let chosen = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 200, y: 300), radius: 28, size: CGSize(width: 110, height: 23))
        let other = NameLayout.Item(id: UUID(), isSeat: false, point: CGPoint(x: 200, y: 345), radius: 11, size: .zero)
        let short = [chosen.id: CGSize(width: 60, height: 23), other.id: CGSize.zero]
        let spots = NameLayout.spots([chosen, other], short: short, in: CGRect(x: 0, y: 0, width: 390, height: 800))
        XCTAssertEqual(spots.count, 1)
        XCTAssertEqual(spots[chosen.id]?.isShort, false)
        XCTAssertLessThan(spots[chosen.id]?.offset.y ?? 0, 0, "weicht dem Zeichen nach oben aus")
    }

    /// In der Übersicht heißen Kirrung und Suhle nur dort beim Namen, wo nichts überlappt.
    func testExtraNamesOnlyWhereFree() {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        let bait = NameLayout.Item(id: UUID(), isSeat: false, point: CGPoint(x: 200, y: 300), radius: 11, size: CGSize(width: 80, height: 15))
        let sign = CGRect(x: 189, y: 289, width: 22, height: 22)
        func spot(_ boxes: [CGRect] = [], borders: [[CGPoint]] = [], plumes: [[CGPoint]] = []) -> CGPoint? {
            NameLayout.extras([bait], around: [sign] + boxes, in: bounds, avoiding: borders, plumes: plumes)[bait.id]?.offset
        }
        XCTAssertEqual(spot()?.y ?? 0, 23.5, accuracy: 0.001, "frei: unter dem Zeichen")
        let below = CGRect(x: 150, y: 315, width: 100, height: 20)
        XCTAssertEqual(spot([below])?.y ?? 0, -23.5, accuracy: 0.001, "unten besetzt: darüber")
        XCTAssertNil(spot([CGRect(x: 0, y: 312, width: 390, height: 40), CGRect(x: 0, y: 240, width: 390, height: 48), CGRect(x: 214, y: 280, width: 60, height: 40),
                           CGRect(x: 120, y: 280, width: 60, height: 40)]), "ringsum besetzt")
        let ground = [CGPoint(x: 0, y: 324), CGPoint(x: 390, y: 324), CGPoint(x: 390, y: 700), CGPoint(x: 0, y: 700)]
        XCTAssertEqual(spot(borders: [ground])?.y ?? 0, -23.5, accuracy: 0.001, "nie auf der Grenze")
        XCTAssertEqual(spot(plumes: [ground])?.y ?? 0, -23.5, accuracy: 0.001, "nie auf einer Fahne")
    }

    /// „SW“ steht frei vor dem Windzeiger; ohne Zeiger bleibt jeder Buchstabe an seinem Platz.
    func testWindPointerClearsTheLetter() {
        let box = CGSize(width: 24, height: 18), pointer: CGFloat = 30
        func far(_ pointer: CGFloat?, _ bearing: Double) -> CGFloat {
            WindRing.letterDistance(radius: 112, width: 8, labelSize: 15, pointer: pointer, box: box, bearing: bearing)
        }
        XCTAssertEqual(far(nil, 225), 132.25, accuracy: 0.001)
        XCTAssertEqual(far(pointer, 0), 132.25, accuracy: 0.5, "oben ist schon Platz")
        XCTAssertGreaterThan(far(pointer, 225) - 12 * 0.707 - 112 - WindRing.overhang(pointer), 4)
        XCTAssertLessThan(far(pointer, 225), 145)
    }

    /// Kleine Kartenbilder und solche mit feinen Namen werden größer geholt.
    @MainActor
    func testMapImageDetail() {
        XCTAssertEqual(MapImages.detail(.standard, width: 96, hasFineNames: false), 3)
        XCTAssertEqual(MapImages.detail(.imagery, width: 96, hasFineNames: false), 2)
        XCTAssertEqual(MapImages.detail(.standard, width: 390, hasFineNames: false), 1)
        XCTAssertEqual(MapImages.detail(.standard, width: 390, hasFineNames: true), 3)
        let a = DemoData.boundary[0], b = DemoData.boundary[8], size = CGSize(width: 390, height: 400)
        XCTAssertNotEqual(MapImages.key(a, b, size, dark: false), MapImages.key(a, b, size, dark: false, hasFineNames: true))
    }

    /// Eine Fahne endet vor dem nächsten Zeichen, behält ihre Richtung und verschwindet nie ganz.
    func testPlumeStopsBeforeTheNextSeat() {
        let seat = CGPoint(x: 100, y: 100), east = CGVector(dx: 80, dy: 0)
        func length(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
            PlumeRoom.trimmed(east, from: seat, start: 14, others: [(point: CGPoint(x: x, y: y), radius: 14)]).dx
        }
        XCTAssertEqual(length(170, 100), 52, accuracy: 0.001)
        XCTAssertEqual(length(30, 100), 80, accuracy: 0.001, "liegt hinter dem Sitz")
        XCTAssertEqual(length(150, 200), 80, accuracy: 0.001, "liegt daneben")
        XCTAssertEqual(length(130, 100), 30, accuracy: 0.001, "dicht daran bleibt ein Rest")
        XCTAssertEqual(PlumeRoom.trimmed(east, from: seat, start: 14, others: []).dx, 80, accuracy: 0.001)
    }

    /// Neben dem empfohlenen Sitz ist eine Fahne kürzer, zeigt in dieselbe Richtung und schaut immer noch unter dem Zeichen hervor.
    func testQuietPlumeIsShorter() {
        let quiet = PlumeRoom.quiet(CGVector(dx: 60, dy: -80), start: 14)
        XCTAssertEqual(quiet.dx, 30, accuracy: 0.001)
        XCTAssertEqual(quiet.dy, -40, accuracy: 0.001)
        XCTAssertEqual(PlumeRoom.quiet(CGVector(dx: 40, dy: 0), start: 14).dx, 30, accuracy: 0.001)
        XCTAssertEqual(PlumeRoom.quiet(CGVector(dx: 20, dy: 0), start: 14).dx, 20, accuracy: 0.001, "nie länger als die volle")
    }

    /// Die Fahne der Empfehlung ist in der Übersicht deutlich größer, endet vor fremden Zeichen und ist nah herangezoomt so lang wie in Wirklichkeit.
    func testLeadingPlumeIsLarger() {
        let seat = CGPoint(x: 100, y: 100)
        func length(_ whole: CGFloat, _ others: [(point: CGPoint, radius: CGFloat)] = []) -> CGFloat {
            PlumeRoom.leading(CGVector(dx: whole, dy: 0), from: seat, start: 28, others: others).dx
        }
        XCTAssertEqual(length(80), 136, accuracy: 0.001)
        XCTAssertEqual(length(120), PlumeRoom.leadLongest, accuracy: 0.001)
        XCTAssertEqual(length(400), 400, accuracy: 0.001)
        XCTAssertEqual(length(80, [(point: CGPoint(x: 220, y: 100), radius: 11)]), 105, accuracy: 0.001)
        XCTAssertEqual(length(80, [(point: CGPoint(x: 170, y: 100), radius: 11)]), 80, accuracy: 0.001, "nie kürzer als die echte")
        XCTAssertGreaterThan(length(80), 3 * PlumeRoom.quiet(CGVector(dx: 80, dy: 0), start: 14).dx)
    }

    /// Unpassende Sitze treten nur neben einer Empfehlung zurück, in Zeichen und Schrift; sie behalten Namen und Grund.
    @MainActor
    func testUnfitSeatsStepBack() {
        XCTAssertTrue(FacilityPin.isQuiet(.bad, isChosen: false, hasChoice: true))
        XCTAssertTrue(FacilityPin.isQuiet(.borderline, isChosen: false, hasChoice: true))
        XCTAssertFalse(FacilityPin.isQuiet(.good, isChosen: false, hasChoice: true))
        XCTAssertFalse(FacilityPin.isQuiet(.bad, isChosen: false, hasChoice: false))
        XCTAssertFalse(FacilityPin.isQuiet(.unknown, isChosen: false, hasChoice: true))
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50.5, lon: 9.2), goodWinds: [.w], revierID: nil)
        let outlook = SeatOutlook(fit: .borderline)
        let loud = FacilityPin.lines(seat, outlook: outlook, wind: .sw, isChosen: false, large: false)
        let quiet = FacilityPin.lines(seat, outlook: outlook, wind: .sw, isChosen: false, isQuiet: true, large: false)
        XCTAssertEqual(quiet.map(\.text), loud.map(\.text))
        XCTAssertTrue(zip(quiet, loud).allSatisfy { $0.size < $1.size })
        XCTAssertLessThan(FacilityPin.disc(isChosen: false, isQuiet: true, hasFit: true, large: false), FacilityPin.disc(isChosen: false, isQuiet: false, hasFit: true, large: false))
    }

    /// „Dein Geruch“ steht neben der Fahne und nie auf der Seite von „guter Wind“.
    func testScentLabelStaysClear() {
        XCTAssertEqual(SeatFrame.scentLabel(45, beside: nil), 105, accuracy: 0.001)
        XCTAssertEqual(SeatFrame.scentLabel(45, beside: 100), 345, accuracy: 0.001)
        XCTAssertEqual(SeatFrame.scentLabel(45, beside: 345), 105, accuracy: 0.001)
    }

    /// Strecke: Marken weichen einander aus, ohne über die Reviergrenze zu ragen.
    @MainActor
    func testMarksStayInsideTheBorder() throws {
        let fit = try XCTUnwrap(RevierFit(DemoData.boundary, size: CGSize(width: 196, height: 204), padding: 1.5))
        let border = DemoData.boundary.map { fit.point($0) }, lat = DemoData.center.lat, lon = DemoData.center.lon
        let places = [Coord(lat: lat + 0.0050, lon: lon - 0.0085), Coord(lat: lat + 0.0072, lon: lon + 0.0088), Coord(lat: lat + 0.0078, lon: lon + 0.0058),
                      Coord(lat: lat + 0.0057, lon: lon - 0.0085)]
        let radii: [CGFloat] = [15, 11, 11, 11]
        let marks = SpotLayout.kept(places.map { fit.point($0) }, radii: radii, fixed: 0, inside: border)
        for (p, r) in zip(marks, radii) {
            XCTAssertTrue(Geo.contains(DemoData.boundary, fit.coord(at: p)))
            XCTAssertFalse(NameLayout.crosses(border, CGRect(x: p.x - r * 0.7, y: p.y - r * 0.7, width: r * 1.4, height: r * 1.4)))
        }
        XCTAssertEqual(marks[0], fit.point(places[0]), "das jüngste Stück bleibt an seinem Ort")
    }

    /// Zeichen, die sich verdecken, rücken auseinander, aber nie weit; der gewählte Sitz bleibt an seinem Ort.
    func testCrowdedPinsStepAsideALittle() {
        let points = [CGPoint(x: 100, y: 100), CGPoint(x: 135, y: 100), CGPoint(x: 300, y: 300)]
        let moved = SpotLayout.nudged(points, radii: [28, 14, 14], fixed: 0)
        XCTAssertEqual(moved[0], points[0])
        XCTAssertEqual(moved[2], points[2])
        XCTAssertGreaterThanOrEqual(moved[1].x - moved[0].x, 42)
        let pile = SpotLayout.nudged([CGPoint(x: 50, y: 50), CGPoint(x: 51, y: 50)], radii: [28, 28], fixed: 0)
        XCTAssertLessThanOrEqual(hypot(pile[1].x - 51, pile[1].y - 50), 16.001)
    }

    /// Erfolg nach Wind: Tage statt Stück, nur dieser Sitz, nur Einträge mit Wind; ohne Einträge leer.
    @MainActor
    func testWinsCountDaysPerWind() {
        let oak = UUID(), other = UUID()
        let entries: [(seat: UUID?, wind: WindDir?, date: Date)] = [
            (seat: oak, wind: .w, date: at(2026, 12, 19, 16, 34)), (seat: oak, wind: .w, date: at(2026, 12, 2, 16, 31)),
            (seat: oak, wind: .s, date: at(2026, 5, 12, 5, 50)), (seat: oak, wind: .s, date: at(2026, 5, 12, 6, 10)),
            (seat: oak, wind: nil, date: at(2026, 6, 1, 6, 0)), (seat: other, wind: .n, date: at(2026, 11, 9, 16, 50)),
            (seat: nil, wind: .e, date: at(2026, 11, 10, 16, 50))
        ]
        XCTAssertEqual(Tally.wins(entries, at: oak), [WindWin(wind: .w, days: 2), WindWin(wind: .s, days: 1)])
        XCTAssertEqual(Tally.wins(entries, at: other), [WindWin(wind: .n, days: 1)])
        XCTAssertTrue(Tally.wins([], at: oak).isEmpty)
        // Die Zahl in der Kranzmitte: Tage, auch wenn an einem Tag zwei Winde standen; ohne Windangabe zählt nicht.
        XCTAssertEqual(Tally.winDays(entries, at: oak), 3)
        XCTAssertEqual(Tally.winDays(entries + [(seat: oak, wind: .n, date: at(2026, 5, 12, 20, 0))], at: oak), 3)
        XCTAssertEqual(Tally.winDays([], at: oak), 0)
    }

    /// Ein Satz je Sitz: „am häufigsten“ nur, wenn ein Wind vorn liegt. Der Kranz beginnt beim erfolgreichsten Sitz und blättert im Kreis.
    @MainActor
    func testWinSentence() {
        let west = WindWin(wind: .w, days: 2), south = WindWin(wind: .s, days: 1), north = WindWin(wind: .nw, days: 1)
        XCTAssertEqual(SeatWins.sentence([west, south]), T("me.wins.most", WindDir.w.longTitle))
        XCTAssertEqual(SeatWins.sentence([west]), T("me.wins.at", WindDir.w.longTitle))
        XCTAssertEqual(SeatWins.sentence([south, north]), T("me.wins.at", andList([WindDir.s.longTitle, WindDir.nw.longTitle])))
        XCTAssertEqual(SeatWins.sentence([]), SeatText.capital(T("me.wins.none")))
        XCTAssertEqual(SeatWins.first([[south], [west, south], [north]]), 1)
        XCTAssertEqual(SeatWins.first([[], []]), 0)
        XCTAssertEqual(SeatWins.first([]), 0)
        XCTAssertEqual((0..<4).map { SeatWins.next($0, by: 1, of: 4) }, [1, 2, 3, 0], "alle vier Sitze sind erreichbar")
        XCTAssertEqual(SeatWins.next(0, by: -1, of: 4), 3)
    }

    /// Sichtungen stehen neben Namen und Zeichen, rücken höchstens ein Stück und liegen in der Übersicht nicht übereinander.
    func testTracesStayBesideTheNames() throws {
        let ids = (0..<4).map { _ in UUID() }, name = CGRect(x: 60, y: 92, width: 80, height: 16)
        let places = [(id: ids[0], point: CGPoint(x: 100, y: 105)), (id: ids[1], point: CGPoint(x: 250, y: 100)),
                      (id: ids[2], point: CGPoint(x: 255, y: 100)), (id: ids[3], point: CGPoint(x: 400, y: 400))]
        let block = CGRect(x: 350, y: 350, width: 100, height: 100)
        let spots = TraceLayout.offsets(places, around: [name, block])
        let aside = try XCTUnwrap(spots[ids[0]])
        XCTAssertEqual(aside, CGPoint(x: 0, y: TraceLayout.step))
        XCTAssertEqual(spots[ids[1]], .zero)
        XCTAssertNil(spots[ids[2]], "die ältere erscheint beim Hineinzoomen")
        XCTAssertNil(spots[ids[3]], "kein Platz")
        XCTAssertEqual(TraceLayout.offsets(places, around: [], gap: 0).count, 4)
        // Ein Name knapp darüber: Ohne Luft bliebe das Zeichen stehen, mit Luft rückt es ab.
        let above = CGRect(x: 210, y: 70, width: 80, height: 16)
        XCTAssertEqual(TraceLayout.offsets([places[1]], around: [above])[ids[1]], .zero)
        XCTAssertEqual(TraceLayout.offsets([places[1]], around: [above], air: TraceLayout.air)[ids[1]], CGPoint(x: 0, y: TraceLayout.step))
    }

    /// „Rückgängig“ bringt denselben Eintrag zurück, mit Kennung, Foto und allem Übrigen.
    @MainActor
    func testUndoCopiesKeepEverything() {
        let place = Coord(lat: 50.5, lon: 9.2), day = Date(timeIntervalSince1970: 1_790_000_000)
        let h = Harvest(species: .schwarzwild, sex: .female, age: .yearling, date: day, at: place)
        h.weightKg = 42
        h.facilityID = UUID()
        h.revierID = UUID()
        h.hunt = .other
        h.wind = .w
        h.note = "Wiese"
        h.photo = Data([1, 2, 3])
        let back = h.copy()
        XCTAssertFalse(back === h)
        XCTAssertEqual(back.id, h.id)
        XCTAssertEqual([back.speciesRaw, back.sexRaw, back.ageRaw, back.huntRaw, back.note], [h.speciesRaw, h.sexRaw, h.ageRaw, h.huntRaw, h.note])
        XCTAssertEqual(back.weightKg, 42)
        XCTAssertEqual(back.date, day)
        XCTAssertEqual(back.coord, place)
        XCTAssertEqual(back.facilityID, h.facilityID)
        XCTAssertEqual(back.revierID, h.revierID)
        XCTAssertEqual(back.windRaw, h.windRaw)
        XCTAssertEqual(back.photo, h.photo)
        let s = Sighting(species: .reh, count: 3, date: day, at: place)
        s.facilityID = UUID()
        s.revierID = UUID()
        s.note = "Kitz dabei"
        let seen = s.copy()
        XCTAssertEqual(seen.id, s.id)
        XCTAssertEqual([seen.speciesRaw, seen.note], [s.speciesRaw, s.note])
        XCTAssertEqual(seen.count, 3)
        XCTAssertEqual(seen.date, day)
        XCTAssertEqual(seen.coord, place)
        XCTAssertEqual(seen.facilityID, s.facilityID)
        XCTAssertEqual(seen.revierID, s.revierID)
    }

    /// Die spätere Uhrzeit steht im Umriss, wenn sie hineinpasst; sonst frei daneben, von der jetzigen Fahne weg.
    func testLaterTimeIsClearOfTheDots() {
        let small = CGSize(width: 50, height: 20), large = CGSize(width: 64, height: 24)
        let inside = SeatFrame.laterLabel(length: 160, box: small, bearing: 90, away: 45)
        XCTAssertEqual(inside.x, 105.6, accuracy: 0.01)
        XCTAssertEqual(inside.y, 0, accuracy: 0.01)
        let below = SeatFrame.laterLabel(length: 100, box: large, bearing: 90, away: 45)
        XCTAssertEqual(below.x, 70, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(below.y - large.height / 2, 100 * 0.26, "unter dem Umriss")
        XCTAssertLessThan(SeatFrame.laterLabel(length: 100, box: large, bearing: 90, away: 135).y, 0, "zieht die Fahne unten, steht sie oben")
    }

    /// Die Zeile auf der Karte: beim Haken bis wann, sonst ab wann oder welcher Wind fehlt. Nie „knapp“ unter dem Haken.
    func testMapLineMatchesTheMark() throws {
        let four = at(2026, 12, 20, 16, 0), dusk = at(2026, 12, 20, 16, 59)
        let slots = [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3), WindSlot(date: four, isNow: false, direction: .w, strength: 4)]
        let timeline = WindTimeline(slots: slots, lightEnd: dusk)
        func line(_ good: [WindDir]) -> String? { SeatText.mapLine(timeline.outlook(good: good), good: good, wind: .sw) }
        XCTAssertEqual(line([.sw, .w]), SeatText.capital(T("fit.goodUntil", dusk.clock)))
        XCTAssertEqual(line([.s, .sw]), SeatText.capital(T("fit.goodUntil", SeatText.hour(four))))
        XCTAssertEqual(line([.nw, .w]), T("seat.fitsFrom", SeatText.hour(four)))
        let missing = try XCTUnwrap(line([.n, .ne]))
        XCTAssertTrue(missing.contains(WindDir.n.title + "/" + WindDir.ne.title), missing)
        XCTAssertNil(line([]))
    }

    /// Unter dem Lichtband steht der Wind nur dort, wo er dreht; eine andere Stärke allein zählt nicht.
    func testWindIsNamedOnlyWhereItTurns() {
        let times = [9, 12, 14, 16].map { at(2026, 12, 20, $0, 0) }
        let slots = [WindSlot(date: times[0], isNow: true, direction: .sw, strength: 3), WindSlot(date: times[1], isNow: false, direction: .sw, strength: 4),
                     WindSlot(date: times[2], isNow: false, direction: .w, strength: 4), WindSlot(date: times[3], isNow: false, direction: .w, strength: 3)]
        XCTAssertEqual(SeatText.windChanges(slots.reversed()), [times[2]])
        XCTAssertTrue(SeatText.windChanges(Array(slots.prefix(2))).isEmpty)
        XCTAssertTrue(SeatText.windChanges([]).isEmpty)
    }

    /// Neben dem breiten „Maintenant“ rückt „12 h“ ein Stück zur Seite, statt zu fehlen; weiter als erlaubt nie.
    func testLabelsStepAside() throws {
        let dates = [at(2026, 12, 20, 9, 41), at(2026, 12, 20, 12, 0)]
        let wanted = [(id: dates[0], x: CGFloat(13), width: CGFloat(95)), (id: dates[1], x: CGFloat(114), width: CGFloat(32))]
        XCTAssertNil(LightScale.labels(wanted, in: 353)[dates[1]])
        let moved = try XCTUnwrap(LightScale.labels(wanted, in: 353, slack: 14)[dates[1]])
        XCTAssertEqual(moved, 119, accuracy: 0.01)
        XCTAssertNil(LightScale.labels(wanted, in: 353, slack: 4)[dates[1]])
    }

    /// Läge die ganze Beschriftung auf einer Fahne, steht nur der Name da, wenn er daneben Platz hat.
    func testCaptionLeavesThePlume() throws {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        let item = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 200, y: 400), radius: 14, size: CGSize(width: 380, height: 34))
        let plume = [CGPoint(x: 20, y: 300), CGPoint(x: 60, y: 300), CGPoint(x: 60, y: 500), CGPoint(x: 20, y: 500)]
        let spots = NameLayout.spots([item], short: [item.id: CGSize(width: 90, height: 17)], in: bounds, plumes: [plume])
        XCTAssertTrue(try XCTUnwrap(spots[item.id]).isShort)
        XCTAssertFalse(try XCTUnwrap(NameLayout.spots([item], short: [:], in: bounds)[item.id]).isShort)
    }

    /// Streifen des laufenden Ansitzes: Anteil bis jetzt, morgens die Dämmerung, nach dem letzten Licht nichts.
    func testSittingBar() throws {
        let start = at(2026, 12, 20, 14, 0), dusk = at(2026, 12, 20, 17, 0)
        let bar = try XCTUnwrap(SittingBar(start: start, now: at(2026, 12, 20, 15, 30), dawn: at(2026, 12, 20, 7, 40), dusk: dusk))
        XCTAssertEqual(bar.done, 0.5, accuracy: 0.001)
        XCTAssertNil(bar.dawn)
        let early = try XCTUnwrap(SittingBar(start: at(2026, 12, 20, 7, 0), now: at(2026, 12, 20, 7, 0), dawn: at(2026, 12, 20, 8, 0), dusk: dusk))
        XCTAssertEqual(early.done, 0)
        XCTAssertEqual(try XCTUnwrap(early.dawn), 0.1, accuracy: 0.001)
        XCTAssertNil(SittingBar(start: start, now: dusk, dawn: nil, dusk: dusk))
        XCTAssertNil(SittingBar(start: start, now: start, dawn: nil, dusk: nil))
    }

    /// Ein Ort im Revier heißt wie das Revier; nur draußen stehen Koordinaten.
    @MainActor
    func testPlaceIsNamedAfterTheGround() {
        let ground = Revier(name: "Hirschberg", boundary: DemoData.boundary)
        let away = Coord(lat: 48, lon: 11)
        XCTAssertEqual(placeName(DemoData.center, reviere: [ground]), "Hirschberg")
        XCTAssertEqual(placeName(away, reviere: [ground]), away.text)
        XCTAssertNil(placeName(nil, reviere: [ground]))
    }

    /// Der Plan deckt den Tag lückenlos ab und wechselt genau dort, wo sich das Urteil ändert.
    func testPlanSpans() {
        let start = at(2026, 12, 20, 14, 5), three = at(2026, 12, 20, 15, 0), four = at(2026, 12, 20, 16, 0), dusk = at(2026, 12, 20, 16, 59)
        let slots = [WindSlot(date: start, isNow: true, direction: .sw, strength: 3), WindSlot(date: three, isNow: false, direction: .sw, strength: 4),
                     WindSlot(date: four, isNow: false, direction: .w, strength: 4)]
        let timeline = WindTimeline(slots: slots, lightEnd: dusk)
        XCTAssertEqual(timeline.spans(good: [.sw, .w]), [FitSpan(from: start, to: dusk, fit: .good)])
        XCTAssertEqual(timeline.spans(good: [.s, .sw]), [FitSpan(from: start, to: four, fit: .good), FitSpan(from: four, to: dusk, fit: .borderline)])
        XCTAssertTrue(timeline.spans(good: []).isEmpty)
        XCTAssertTrue(WindTimeline(slots: slots, lightEnd: nil).spans(good: [.sw]).isEmpty, "ohne Vorhersage kein Plan")
        let scale = PlanScale(start: start, end: dusk, width: 348)
        XCTAssertEqual(scale.x(start), 0)
        XCTAssertEqual(scale.x(dusk), 348)
        XCTAssertEqual(scale.x(three), 110, accuracy: 0.01)
    }

    /// Leere Strecke: Die Plätze liegen im Revier und berühren sich nicht.
    @MainActor
    func testEmptyPlacesLieInside() throws {
        let size = CGSize(width: 250, height: 256)
        let fit = try XCTUnwrap(RevierFit(DemoData.boundary, size: size, padding: 2))
        let spots = GroundOutline.spots(DemoData.boundary, fit, in: size)
        XCTAssertEqual(spots.count, 4)
        for p in spots { XCTAssertTrue(Geo.contains(DemoData.boundary, fit.coord(at: p))) }
    }

    /// „Am längsten“ steht nur da, wenn es wirklich nur einen solchen Sitz gibt.
    @MainActor
    func testLeadIsHonest() {
        let four = at(2026, 12, 20, 16, 0), dusk = at(2026, 12, 20, 16, 59)
        let timeline = WindTimeline(slots: [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3),
                                            WindSlot(date: four, isNow: false, direction: .w, strength: 4)], lightEnd: dusk)
        func seat(_ name: String, _ winds: [WindDir]) -> Facility { Facility(name: name, kind: .pulpit, at: DemoData.center, goodWinds: winds) }
        let long = seat("A", [.sw, .w]), same = seat("B", [.w, .sw]), short = seat("C", [.s, .sw]), never = seat("D", [.ne])
        let first = SeatText.lead([long, short, never], timeline: timeline, best: long)
        XCTAssertEqual(first.title, T("sit.best.today"))
        XCTAssertEqual(first.state, T("fit.longest", dusk.clock))
        let equal = SeatText.lead([long, same], timeline: timeline, best: long)
        XCTAssertEqual(equal.title, T("sit.fits.today"))
        XCTAssertEqual(equal.state, T("fit.toLastLight"))
        XCTAssertEqual(SeatText.lead([long, never], timeline: timeline, best: long).state, T("fit.toLastLight"), "der einzige passende")
        XCTAssertEqual(SeatText.lead([long], timeline: timeline.starting(at: four), best: long).title, T("sit.best.at", SeatText.hour(four)))
        let byHand = WindTimeline(slots: [timeline.slots[0]], lightEnd: nil)
        XCTAssertEqual(SeatText.lead([long], timeline: byHand, best: long).title, T("sit.best.now"))
    }

    /// „guter Wind“ steht am grünen Bogen, nie auf einem Zeiger oder auf der Fahne.
    func testLabelInArc() throws {
        XCTAssertEqual(try XCTUnwrap(SeatFrame.labelInArc(good: [.s, .sw, .w], wind: .sw, later: .w)), 240, accuracy: 0.01)
        XCTAssertNil(SeatFrame.labelInArc(good: [.sw], wind: .sw, later: nil), "eine Richtung ist zu schmal")
        XCTAssertNil(SeatFrame.labelInArc(good: [], wind: .sw, later: nil))
        // Die Fahne weht bei Südwestwind nach Nordosten, genau durch den grünen Bogen.
        for wind in WindDir.allCases {
            guard let bearing = SeatFrame.labelInArc(good: [.n, .ne, .e], wind: wind, later: nil) else { continue }
            func distance(_ a: Double, _ b: Double) -> Double { abs((a - b + 540).truncatingRemainder(dividingBy: 360) - 180) }
            XCTAssertGreaterThanOrEqual(distance(bearing, wind.scentDegrees), 50)
            XCTAssertGreaterThanOrEqual(distance(bearing, wind.degrees), 15)
            XCTAssertLessThanOrEqual(distance(bearing, 45), 67.5)
        }
        // Über Norden hinweg zählt der Bogen als einer.
        XCTAssertEqual(try XCTUnwrap(SeatFrame.labelInArc(good: [.nw, .n, .ne], wind: nil, later: nil)), 0, accuracy: 0.01)
    }

    /// Auf kleinen iPhones rollt die Sitzseite, statt die Rose zu verdecken.
    func testTightSeatPageScrolls() {
        XCTAssertFalse(SeatFrame.isTight(screen: 852, headBottom: 147, sheet: 356))
        XCTAssertTrue(SeatFrame.isTight(screen: 667, headBottom: 108, sheet: 356))
        let frame = SeatFrame(width: 375, rolling: 108)
        XCTAssertGreaterThanOrEqual(frame.mid.y - frame.ring, 108)
        XCTAssertLessThanOrEqual(frame.mid.y + frame.ring, frame.size.height - SeatFrame.overlap)
    }

    /// Sitz und Stück bleiben beide im sichtbaren Teil des Kartenstücks.
    func testPlaceSpotKeepsBothInView() {
        for bearing in stride(from: 0.0, to: 360, by: 45) {
            let r = CGFloat(PlaceSpot.reach) * PlaceSpot.perMeter, a = bearing * .pi / 180
            let piece = CGVector(dx: r * CGFloat(sin(a)), dy: -r * CGFloat(cos(a)))
            for toWest in [true, false] {
                let mid = PlaceSpot.mid(width: 375, piece: piece, toWest: toWest)
                for x in [mid.x, mid.x + piece.dx] { XCTAssertTrue((43...332).contains(x), "\(bearing)") }
                for y in [mid.y, mid.y + piece.dy] { XCTAssertTrue((90...182).contains(y), "\(bearing)") }
            }
        }
        let alone = PlaceSpot.mid(width: 375, piece: .zero, toWest: false)
        XCTAssertLessThan(alone.x, 375 / 2)
    }

    /// Dreht der Wind und der Sitz passt trotzdem, sagt das Blatt beides; das Urteil heißt „bis zum letzten Licht“.
    func testTurnThatStillFits() throws {
        let dusk = at(2026, 12, 20, 16, 59)
        let timeline = WindTimeline(slots: [WindSlot(date: at(2026, 12, 20, 14, 5), isNow: true, direction: .sw, strength: 3),
                                            WindSlot(date: at(2026, 12, 20, 15, 0), isNow: false, direction: .sw, strength: 4),
                                            WindSlot(date: at(2026, 12, 20, 16, 0), isNow: false, direction: .w, strength: 4)], lightEnd: dusk)
        let good: [WindDir] = [.sw, .w, .s]
        let outlook = timeline.outlook(good: good), turn = try XCTUnwrap(timeline.turn)
        XCTAssertTrue(outlook.fitsToTheEnd)
        XCTAssertEqual(SeatText.state(outlook), T("fit.toLastLight"))
        XCTAssertTrue(SeatText.headline(outlook).first?.isUppercase == true)
        XCTAssertTrue(SeatText.advice(outlook, good: good, wind: .sw, turn: turn).contains(WindDir.w.longTitle))
    }

    /// Ohne Netz sagt die Karte, von wann der Wind ist; mit Netz nichts.
    func testOfflineLine() throws {
        let time = at(2026, 12, 20, 9, 41)
        XCTAssertNil(NetText.line(isOnline: true, fromForecast: true, updatedAt: time))
        XCTAssertTrue(try XCTUnwrap(NetText.line(isOnline: false, fromForecast: true, updatedAt: time)).contains(time.clock))
        XCTAssertEqual(NetText.line(isOnline: false, fromForecast: false, updatedAt: time), T("net.off"))
    }

    /// Die kleine Tabelle der Bezahlseite: heute, Erinnerung, erste Abbuchung mit dem vollen Betrag. Nichts wird zugesagt, was nicht kommen kann.
    func testPremiumSteps() {
        let yearly = PremiumPlan(id: "y", isYearly: true, price: "22,99 €", perMonth: nil, trialDays: 7, product: nil)
        let steps = yearly.steps(.sure, today: date(2026, 12, 20), calendar: berlin)
        XCTAssertEqual(steps.count, 3)
        XCTAssertTrue(steps[0].text.contains("7"))
        XCTAssertTrue(steps[2].day.contains("27"))
        XCTAssertTrue(steps[2].text.contains("22,99 €"))
        XCTAssertEqual(yearly.steps(.none, today: date(2026, 12, 20), calendar: berlin).count, 2)
        let monthly = PremiumPlan(id: "m", isYearly: false, price: "2,99 €", perMonth: nil, trialDays: 0, product: nil)
        XCTAssertTrue(monthly.steps(.sure).isEmpty)
    }

    /// Der Strich nennt dieselben Tage; die Erinnerung steht maßstäblich und nur, wenn sie kommen kann.
    func testPremiumLine() {
        let yearly = PremiumPlan(id: "y", isYearly: true, price: "22,99 €", perMonth: nil, trialDays: 7, product: nil)
        let today = date(2026, 12, 20), line = yearly.line(.ifAllowed, today: today, calendar: berlin)
        XCTAssertEqual(line.map(\.share), [0, Double(Reminders.trialReminderDay(trialDays: 7)) / 7, 1])
        XCTAssertEqual(line[1].text, T("pay.line.remind.ask"))
        XCTAssertEqual(yearly.line(.sure, today: today, calendar: berlin)[1].text, T("pay.line.remind"))
        XCTAssertTrue(line[2].day.contains("27"))
        XCTAssertEqual(line[2].text, "22,99 €")
        XCTAssertEqual(yearly.line(.none, today: today, calendar: berlin).count, 2)
        let monthly = PremiumPlan(id: "m", isYearly: false, price: "2,99 €", perMonth: nil, trialDays: 0, product: nil)
        XCTAssertTrue(monthly.line(.sure).isEmpty)
    }

    // MARK: Ansitz

    /// Eigener Speicher je Test, damit nichts vom Gerät hineinspielt.
    @MainActor
    private func emptyLog(_ name: String = #function) throws -> (SittingLog, UserDefaults) {
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        store.removePersistentDomain(forName: name)
        addTeardownBlock { UserDefaults(suiteName: name)?.removePersistentDomain(forName: name) }
        return (SittingLog(defaults: store, keeps: true), store)
    }

    @MainActor
    func testSittingBeginsAndEnds() throws {
        let (log, store) = try emptyLog()
        let seat = UUID(), start = at(2026, 12, 20, 15, 40), end = at(2026, 12, 20, 17, 10)
        log.begin(seatID: seat, name: "Eichenkanzel", revierID: nil, at: start)
        log.begin(seatID: seat, name: "Eichenkanzel", revierID: nil, at: end)
        XCTAssertEqual(log.running?.start, start, "zweites Tippen ändert den Beginn nicht")
        XCTAssertEqual(SittingLog(defaults: store, keeps: true).running, log.running, "überlebt einen Neustart")
        log.finish(at: end)
        XCTAssertNil(log.running)
        XCTAssertEqual(log.finished.count, 1)
        XCTAssertEqual(log.finished[0].seatID, seat)
        XCTAssertEqual(log.finished[0].duration(now: end), 90 * 60)
        XCTAssertEqual(SittingLog(defaults: store, keeps: true).finished, log.finished)
        log.finish(at: end)
        XCTAssertEqual(log.finished.count, 1, "ohne laufenden Ansitz kein Eintrag")
        log.reset()
        XCTAssertTrue(SittingLog(defaults: store, keeps: true).finished.isEmpty)
    }

    /// Unlesbar gewordene Ansitze werden beiseitegelegt, nicht vom nächsten Ansitz überschrieben. „Alle Daten löschen“ nimmt sie mit.
    @MainActor
    func testDamagedSittingsAreSetAside() throws {
        let (_, store) = try emptyLog()
        let broken = Data("[{\"id\"".utf8)
        store.set(broken, forKey: "sitting.finished")
        let log = SittingLog(defaults: store, keeps: true)
        XCTAssertTrue(log.finished.isEmpty)
        let start = at(2026, 12, 20, 15, 0)
        log.begin(seatID: UUID(), name: "Eichenkanzel", revierID: nil, at: start)
        log.finish(at: start.addingTimeInterval(3600))
        XCTAssertEqual(SittingLog(defaults: store, keeps: true).finished.count, 1)
        XCTAssertEqual(store.data(forKey: "sitting.finished.damaged"), broken)
        log.reset()
        XCTAssertNil(store.data(forKey: "sitting.finished.damaged"))
    }

    /// Wechsel trägt den ersten Ansitz ein, Verwerfen nichts.
    @MainActor
    func testSittingSwitchAndDiscard() throws {
        let (log, _) = try emptyLog()
        let a = UUID(), b = UUID(), start = at(2026, 12, 20, 15, 0)
        log.begin(seatID: a, name: "A", revierID: nil, at: start)
        log.begin(seatID: b, name: "B", revierID: nil, at: start.addingTimeInterval(1800))
        XCTAssertEqual(log.finished.map(\.seatID), [a])
        XCTAssertEqual(log.running?.seatID, b)
        log.discard()
        XCTAssertNil(log.running)
        XCTAssertEqual(log.finished.count, 1)
    }

    /// Nach mehr als 16 Stunden wird kein Ende erfunden; man trägt es von Hand ein.
    @MainActor
    func testForgottenSitting() throws {
        let (log, _) = try emptyLog()
        let start = at(2026, 12, 20, 15, 40)
        XCTAssertFalse(log.isForgotten(now: start))
        log.begin(seatID: UUID(), name: "A", revierID: nil, at: start)
        XCTAssertFalse(log.isForgotten(now: start.addingTimeInterval(5 * 3600)))
        XCTAssertTrue(log.isForgotten(now: start.addingTimeInterval(17 * 3600)))
        let id = try XCTUnwrap(log.running?.id)
        log.correct(id, start: start, end: start.addingTimeInterval(7200))
        XCTAssertNil(log.running)
        XCTAssertEqual(log.finished.first?.duration(now: .distantFuture), 7200)
        log.remove(id)
        XCTAssertTrue(log.finished.isEmpty)
    }

    /// Beendete Ansitze stehen in der Sicherung und kommen genau einmal zurück.
    @MainActor
    func testBackupKeepsSittings() throws {
        let (log, _) = try emptyLog()
        let start = at(2026, 12, 20, 15, 40)
        log.begin(seatID: UUID(), name: "Eichenkanzel", revierID: UUID(), at: start)
        log.finish(at: start.addingTimeInterval(5400))
        let json = Backup.json(reviere: [], facilities: [], harvests: [], sightings: [], sittings: log.finished)
        let (other, _) = try emptyLog(#function + ".2")
        let schema = Schema([Revier.self, Facility.self, Harvest.self, Sighting.self])
        let box = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext, log: other).added, 1)
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext, log: other).added, 0)
        XCTAssertEqual(other.finished, log.finished)
    }

    /// In der Liste steht das Geschlecht nur dabei, wenn der Name es verschweigt.
    func testEntryTitleNamesTheSex() {
        let here = DemoData.center, day = date(2026, 12, 20)
        XCTAssertEqual(Harvest(species: .schwarzwild, sex: .female, age: .yearling, date: day, at: here).entryTitle,
                       T("name.ueberlaeufer") + ", " + Sex.female.title)
        XCTAssertEqual(Harvest(species: .reh, sex: .male, age: .adult, date: day, at: here).entryTitle, T("name.rehbock"))
        XCTAssertEqual(Harvest(species: .schwarzwild, sex: .unknown, age: .yearling, date: day, at: here).entryTitle, T("name.ueberlaeufer"))
    }

    /// Wo Urteil und Grund keinen Platz haben, bleibt der Name.
    func testCaptionShrinksToTheName() {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 800)
        let items = [(100, 200), (150, 245), (100, 290)].map { p in
            NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: CGFloat(p.0), y: CGFloat(p.1)), radius: 17, size: CGSize(width: 150, height: 90))
        }
        let short = Dictionary(uniqueKeysWithValues: items.map { ($0.id, CGSize(width: 60, height: 17)) })
        let full = NameLayout.place(items, in: bounds), spots = NameLayout.spots(items, short: short, in: bounds)
        XCTAssertGreaterThanOrEqual(spots.count, full.count)
        for (id, spot) in spots { XCTAssertEqual(spot.isShort, full[id] == nil) }
    }

    func testRevierFitRoundTrip() throws {
        let fit = try XCTUnwrap(RevierFit(DemoData.boundary, size: CGSize(width: 226, height: 232), padding: 2))
        let back = fit.coord(at: fit.point(DemoData.center))
        XCTAssertEqual(back.lat, DemoData.center.lat, accuracy: 0.000001)
        XCTAssertEqual(back.lon, DemoData.center.lon, accuracy: 0.000001)
    }

    /// Die Abstimmung vergrößert den Abstand von Wald und Feld, lässt Weiß weiß und hebt sich für Zeichen in der Karte genau auf.
    func testMapLookSeparatesAndUndoes() {
        for look in [MapTone.day, MapTone.night] {
            for value in stride(from: 0.0, through: 1, by: 0.1) {
                let inner = look.undone(value)
                XCTAssertTrue((-0.01...1.01).contains(inner), "\(value) würde abgeschnitten")
                XCTAssertEqual(look.shown(inner), value, accuracy: 0.0001)
            }
        }
        XCTAssertGreaterThan(MapTone.day.shown(1), 0.98)
        XCTAssertGreaterThan(MapTone.day.shown(0.93) - MapTone.day.shown(0.80), 0.16)
        XCTAssertLessThan(MapTone.day.saturation, 1, "auf Übersichten keine grelle Karte")
        XCTAssertGreaterThan(MapTone.day.saturation * MapTone.day.contrast, 1, "sonst lassen sich die Farben der Sitze nicht zurückrechnen")
        XCTAssertLessThan(MapTone.day.contrast, 1.4, "sonst stehen harte Stufen um Apples Kartennamen")
        XCTAssertLessThan(MapTone.night.hue, 0, "Wasser blau statt violett")
        XCTAssertGreaterThan(MapTone.night.shown(0.35) - MapTone.night.shown(0.2), 0.2)
        XCTAssertEqual(MapTone.look(.standard, dark: false, isCalm: true), MapTone.Look(), "hinter Wind und Geruch bleibt die Karte blass")
        XCTAssertEqual(MapTone.look(.imagery, dark: true), MapTone.Look())
        XCTAssertEqual(MapTone.look(.hybrid, dark: false), MapTone.Look())
    }

    /// Die Zustandsmarke weicht der Fahne aus.
    @MainActor
    func testMarkAvoidsPlume() {
        XCTAssertTrue(SeatPin.markLeads(.sw))
        XCTAssertFalse(SeatPin.markLeads(.se))
        XCTAssertTrue(SeatPin.markLeads(nil))
    }

    // MARK: Nachprüfung 27.12. (N1 bis N12)

    /// N1: Vor dem Löschen schließt das Sitzblatt darunter, sonst liest es einen gelöschten Eintrag.
    @MainActor
    func testDeletingFacilityClosesItsSeatFirst() async throws {
        let box = try memoryContainer()
        let context = box.mainContext, focus = MapFocus()
        let gone = Facility(name: "Alt", kind: .highSeat, at: Coord(lat: 50, lon: 9)), stays = Facility(name: "Neu", kind: .highSeat, at: Coord(lat: 50, lon: 9))
        context.insert(gone); context.insert(stays)
        try context.save()
        let id = gone.id
        focus.seatID = id
        var openAtDismiss: UUID? = id
        FacilityForm.delete(gone, focus: focus, context: context) { openAtDismiss = focus.seatID }
        XCTAssertNil(openAtDismiss, "Sitzblatt ist zu, bevor das Formular schließt")
        XCTAssertNil(focus.seatID)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Facility>()), 2, "gelöscht wird erst nach dem Ausblenden")
        var tries = 0
        while try context.fetchCount(FetchDescriptor<Facility>()) == 2, tries < 50 {
            tries += 1
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTAssertEqual(try context.fetch(FetchDescriptor<Facility>()).map(\.name), ["Neu"])
        // Ein anderes offenes Sitzblatt bleibt.
        focus.seatID = stays.id
        focus.closeSeat(id)
        XCTAssertEqual(focus.seatID, stays.id)
        withExtendedLifetime(box) {}
    }

    /// N2: Größe und Zahl der Einrichtungen stehen unter „Ich“; nach dem Neuzeichnen gilt die neue Größe.
    func testGroundNamesItsSize() throws {
        let r = Revier(name: "Eichwald", boundary: square(50, 9)), other = Revier(name: "Nachbar", boundary: square(51, 9))
        let mine = Facility(name: "Sitz", kind: .highSeat, at: Coord(lat: 50.005, lon: 9.005), revierID: r.id)
        let bait = Facility(name: "Kirrung", kind: .bait, at: Coord(lat: 50.005, lon: 9.005), revierID: r.id)
        let foreign = Facility(name: "Fremd", kind: .highSeat, at: Coord(lat: 51.005, lon: 9.005), revierID: other.id)
        let before = Geo.hectares(square(50, 9)).whole
        XCTAssertEqual(r.summary([mine, bait, foreign], known: [r, other]), T("draw.name.message", before) + ", " + T("me.facilities", 2))
        let half = [Coord(lat: 50, lon: 9), Coord(lat: 50.005, lon: 9), Coord(lat: 50.005, lon: 9.01), Coord(lat: 50, lon: 9.01)]
        let size = try XCTUnwrap(RevierAssign.redraw(r, to: half, known: [r, other], facilities: [mine, bait, foreign], harvests: [], sightings: []))
        XCTAssertEqual(r.boundary, half)
        XCTAssertTrue(size.contains(Geo.hectares(half).whole))
        XCTAssertNotEqual(before, Geo.hectares(half).whole)
        XCTAssertTrue(r.summary([], known: [r]).hasPrefix(size))
        XCTAssertEqual(Revier(name: "Ohne Grenze").summary([], known: []), T("me.facilities", 0))
    }

    /// N3: Der Kern liest Änderungszeiten seiner Dateien; die Datenschutz-Datei nennt beide Gründe.
    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let list = try XCTUnwrap(NSDictionary(contentsOf: url)?["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: list.map { ($0["NSPrivacyAccessedAPIType"] as? String ?? "", $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []) })
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
    }

    /// N4: „So rechnet die App“ sagt in jeder Sprache, dass die Länge der Fahne keine Messung ist und was „knapp“ heißt.
    @MainActor
    func testScentLengthIsExplained() throws {
        XCTAssertTrue(AboutView.topics.contains("about.scent"))
        let words = ["de": "keine Messung", "en": "not a measurement", "fr": "pas une mesure", "es": "no una medición", "it": "non una misura",
                     "pt": "não uma medição", "nl": "geen meting", "pl": "nie pomiar"]
        for code in LanguageChoice.codes {
            let table = try strings(code), text = try XCTUnwrap(table["about.scent"], code)
            let denial = try XCTUnwrap(words[code], code), tight = try XCTUnwrap(table["fit.borderline"], code)
            XCTAssertTrue(text.contains(denial), code)
            XCTAssertTrue(text.localizedCaseInsensitiveContains(tight), code)
        }
    }

    /// N8: Kirrung und Co. sind nach dem Umwandeln und dem Einlesen zu sehen, aus der Nähe auch bei ausgeschalteten Sitzen.
    @MainActor
    func testOtherFacilitiesBecomeVisible() throws {
        let d = windDefaults(), here = Coord(lat: 50, lon: 9)
        OthersLayer.reveal(.highSeat, defaults: d)
        OthersLayer.reveal(.camera, was: .bait, defaults: d)
        XCTAssertNil(d.object(forKey: OthersLayer.key), "ein bewusst ausgeschalteter Schalter bleibt aus")
        OthersLayer.reveal(.bait, was: .highSeat, defaults: d)
        XCTAssertTrue(d.bool(forKey: OthersLayer.key))

        let seat = Facility(name: "Sitz", kind: .highSeat, at: here), bait = Facility(name: "Kirrung", kind: .bait, at: here)
        let box = try memoryContainer(), fresh = windDefaults()
        let seatOnly = Backup.json(reviere: [], facilities: [seat], harvests: [], sightings: [])
        XCTAssertEqual(try Backup.restore(Data(seatOnly.utf8), into: box.mainContext, defaults: fresh).added, 1)
        XCTAssertFalse(fresh.bool(forKey: OthersLayer.key))
        let both = Backup.json(reviere: [], facilities: [seat, bait], harvests: [], sightings: [])
        XCTAssertEqual(try Backup.restore(Data(both.utf8), into: box.mainContext, defaults: fresh).added, 1)
        XCTAssertTrue(fresh.bool(forKey: OthersLayer.key))

        XCTAssertEqual(MapScreen.shown([seat, bait], seats: false, others: false, near: true).map(\.name), ["Kirrung"])
        XCTAssertTrue(MapScreen.shown([seat, bait], seats: false, others: false, near: false).isEmpty)
        XCTAssertEqual(MapScreen.shown([seat, bait], seats: true, others: false, near: false).map(\.name), ["Sitz"])
        withExtendedLifetime(box) {}
    }

    /// N9: Für morgen gewählt, zeigt der Sitz den Wind von morgen und nennt den Tag. Danach gilt wieder heute.
    @MainActor
    func testSeatShowsTheChosenDay() {
        let now = date(2026, 12, 22, 9), tomorrow = date(2026, 12, 23, 9), place = Coord(lat: 50.5, lon: 9.25)
        let w = WindStore(defaults: windDefaults(), now: now, calendar: berlin)
        w.set(direction: .sw, now: now)
        XCTAssertNil(w.timeline(on: tomorrow, now: now, place: place).now, "nie der heutige Handwert")
        w.setHourly([.init(date: date(2026, 12, 23, 17), direction: .ne, strength: 2)])
        let slot = w.timeline(on: tomorrow, now: now, place: place).now
        XCTAssertEqual(slot?.direction, .ne)
        XCTAssertEqual(slot?.isNow, false)
        XCTAssertEqual(w.timeline(on: now, now: now, place: place).now?.direction, .sw)
        XCTAssertTrue(SeatText.windLine(slot, day: tomorrow).hasPrefix(tomorrow.shortDay))
        XCTAssertTrue(SeatText.windLine(slot, day: tomorrow).contains(WindDir.ne.title))
        XCTAssertEqual(SeatText.windLine(nil, day: tomorrow), tomorrow.shortDay + ": " + T("sit.wind.unknownDay"))
        XCTAssertEqual(SeatText.windLine(nil, day: nil), T("sit.reason.noWind"))

        let focus = MapFocus(), one = UUID(), two = UUID()
        focus.tab = "sit"
        focus.open(one, on: tomorrow)
        XCTAssertEqual(focus.tab, "map")
        XCTAssertEqual(focus.seatDay, tomorrow)
        focus.seatID = two
        XCTAssertNil(focus.seatDay, "ein anderer Sitz auf der Karte gilt für heute")
        focus.open(two, on: tomorrow)
        focus.open(two)
        XCTAssertNil(focus.seatDay, "„Heute zeigen“")
        focus.open(two, on: tomorrow)
        focus.seatID = nil
        XCTAssertNil(focus.seatDay)
    }

    /// N10: Die Zeile der Strecke nennt die Jagdart, wenn es kein Ansitz war.
    @MainActor
    func testLogRowNamesTheHunt() {
        let when = date(2026, 11, 28, 11)
        XCTAssertEqual(LogView.detail(seat: nil, hunt: .drive, date: when), HuntType.drive.title + ", " + when.clock)
        XCTAssertEqual(LogView.detail(seat: "Eiche", hunt: .stalk, date: when), "Eiche, " + HuntType.stalk.title + ", " + when.clock)
        XCTAssertEqual(LogView.detail(seat: "Eiche", hunt: .stand, date: when), "Eiche, " + when.clock)
    }

    /// N11: Auch der laufende Ansitz steht in der Sicherung und läuft nach dem Einlesen weiter.
    @MainActor
    func testBackupKeepsTheRunningSitting() throws {
        let (log, _) = try emptyLog()
        let start = at(2026, 12, 20, 15, 40), later = start.addingTimeInterval(3600)
        log.begin(seatID: UUID(), name: "Alt", revierID: nil, at: start.addingTimeInterval(-86_400))
        log.begin(seatID: UUID(), name: "Eichenkanzel", revierID: nil, at: start)
        XCTAssertEqual(log.all.map(\.seatName), ["Eichenkanzel", "Alt"])
        let json = Backup.json(reviere: [], facilities: [], harvests: [], sightings: [], sittings: log.all)
        let (other, store) = try emptyLog(#function + ".2")
        let box = try memoryContainer()
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext, log: other).added, 2)
        XCTAssertEqual(try Backup.restore(Data(json.utf8), into: box.mainContext, log: other).added, 0)
        XCTAssertEqual(other.running, log.running)
        XCTAssertEqual(SittingLog(defaults: store, keeps: true).running, log.running)
        // Inzwischen auf dem alten iPhone beendet: Die neuere Sicherung beendet ihn auch hier, statt ihn doppelt zu führen.
        log.finish(at: later)
        XCTAssertEqual(other.merge(log.all, now: later).added, 1)
        XCTAssertNil(other.running)
        XCTAssertEqual(other.finished, log.finished)
        // Läuft hier schon ein anderer, bleibt er.
        other.begin(seatID: UUID(), name: "Hier", revierID: nil, at: later)
        XCTAssertEqual(other.merge([Sitting(seatID: UUID(), seatName: "Fremd", start: start)], now: later).added, 0)
        XCTAssertEqual(other.running?.seatName, "Hier")
        withExtendedLifetime(box) {}
    }

    /// N12: Ein Sitz außerhalb der Grenze fehlt unter „Ich“ nicht mehr, ein Sitz des Nachbarreviers steht nicht dabei.
    @MainActor
    func testSeatOutsideTheBoundaryCounts() {
        let one = Revier(name: "Eins", boundary: square(50, 9)), two = Revier(name: "Zwei", boundary: square(51, 9))
        let outside = Facility(name: "Draußen", kind: .highSeat, at: Coord(lat: 50.02, lon: 9)), bait = Facility(name: "Kirrung", kind: .bait, at: Coord(lat: 50.02, lon: 9))
        let foreign = Facility(name: "Fremd", kind: .highSeat, at: Coord(lat: 51.005, lon: 9.005), revierID: two.id)
        XCTAssertEqual(ProfileScreen.seats(of: one, in: [outside, bait, foreign], known: [one, two]).map(\.name), ["Draußen"])
    }

    // MARK: Nachprüfung 27.12., zweiter Teil (M1 bis M3)

    /// M1, Ablauf A: um 14:05 geladen (Südwest, ab 16 Uhr Nordost), um 16:50 ohne Netz. Es gilt die Vorhersage dieser Stunde, überall und beschriftet.
    @MainActor
    func testOldWindGivesWayToTheForecast() throws {
        let loaded = at(2026, 12, 20, 14, 5), now = at(2026, 12, 20, 16, 50), dusk = at(2026, 12, 20, 17, 30)
        let w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: loaded)
        w.setHourly(hours(now, from: 14, [(.sw, 3), (.sw, 3), (.ne, 2), (.ne, 2)]), fetched: loaded)

        // Kurz nach dem Laden gilt der Messwert, ohne Zusatz.
        let early = try XCTUnwrap(w.timeline(now: at(2026, 12, 20, 14, 30), dusk: dusk).now)
        XCTAssertEqual(early.direction, .sw)
        XCTAssertNil(SeatText.source(early, now: now))
        XCTAssertEqual(SeatText.pointer(early), T("seat.wind.now"))

        let day = w.timeline(now: now, dusk: dusk), slot = try XCTUnwrap(day.now)
        XCTAssertEqual(slot.direction, .ne)
        XCTAssertEqual(slot.strength, 2)
        XCTAssertTrue(slot.isApple, "Apples Hinweis bleibt Pflicht")
        XCTAssertEqual(day.slots.map(\.direction), [.ne, .ne])
        XCTAssertEqual(day.outlook(good: [.sw]).fit, .bad, "ein Sitz für Südwest passt nicht mehr")
        XCTAssertNil(SeatRanking.best([Facility(name: "Südwest", kind: .pulpit, at: DemoData.center, goodWinds: [.sw])], timeline: day))
        XCTAssertEqual(SeatText.pointer(slot), T("seat.wind.forecast"))
        XCTAssertEqual(SeatText.tip(slot), T("seat.wind.forecast"))
        XCTAssertEqual(SeatText.source(slot, now: now), T("wind.forecast.asOf", loaded.clock))
        XCTAssertEqual(SeatText.origin(slot, measured: loaded, now: now), T("wind.forecastHour", at(2026, 12, 20, 16, 0).clock) + ", " + T("wind.asOf", loaded.clock))
        XCTAssertTrue(try XCTUnwrap(NetText.line(isOnline: false, fromForecast: false, updatedAt: loaded, forecastLoaded: slot.loaded)).contains(loaded.clock))
        // Reiter „Ansitz“ und Karte rechnen gleich.
        XCTAssertEqual(w.timeline(on: now, now: now, place: nil).now, slot)
        // Auch nach drei Stunden bleibt die Vorhersage, und „unbekannt“ erst, wenn keine da ist.
        w.revalidate(now: at(2026, 12, 20, 17, 10))
        XCTAssertNil(w.direction)
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 17, 10))?.direction, .ne)
        XCTAssertNil(w.current(at: at(2026, 12, 20, 18, 10)))
    }

    /// M1: Schon kurz nach der vollen Stunde widerspricht „jetzt“ der eigenen Vorhersage nicht; ein eben geladener Wert gilt weiter.
    @MainActor
    func testForecastTakesOverAtTheFullHour() {
        let loaded = at(2026, 12, 20, 14, 5)
        let w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: loaded)
        w.setHourly(hours(loaded, from: 14, [(.sw, 3), (.ne, 2)]), fetched: loaded)
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 14, 59))?.direction, .sw)
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 15, 1))?.direction, .ne)
        w.applyForecast(.s, strength: 3, at: at(2026, 12, 20, 14, 55))
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 15, 5))?.direction, .s)
    }

    /// M1, Ablauf B: Handwind von 6 Uhr hat um 18 Uhr noch Vorrang, heißt aber nirgends „jetzt“ und nennt seine Uhrzeit.
    @MainActor
    func testOldHandWindNamesItsTime() throws {
        let six = at(2026, 12, 20, 6, 0), now = at(2026, 12, 20, 18, 0)
        let w = WindStore(defaults: windDefaults(), now: six, calendar: berlin)
        w.set(direction: .sw, now: six)
        w.setHourly(hours(now, from: 18, [(.ne, 2)]), fetched: six)
        XCTAssertNil(w.current(at: six.addingTimeInterval(1800))?.old)
        let day = w.timeline(now: now, dusk: nil), slot = try XCTUnwrap(day.now)
        XCTAssertEqual(slot.direction, .sw)
        XCTAssertFalse(slot.isApple)
        XCTAssertEqual(slot.old, six)
        let seat = Facility(name: "A", kind: .pulpit, at: DemoData.center, goodWinds: [.sw]), wrong = Facility(name: "B", kind: .pulpit, at: DemoData.center, goodWinds: [.ne])
        // Uhrzeit mit Tag davor, wenn der Test an einem anderen Tag läuft; die Uhrzeit selbst steht immer da.
        let texts = [SeatText.pointer(slot), SeatText.tip(slot), SeatText.windLine(slot, day: nil), LightBand.title(slot), SeatText.origin(slot, measured: six),
                     SeatText.atPresent(.borderline, slot: slot), SeatText.lead([seat], timeline: day, best: seat).title, NoSeat(seats: [wrong], timeline: day).title]
        for text in texts {
            XCTAssertTrue(text.contains(six.clock), text)
            XCTAssertFalse(text.localizedCaseInsensitiveContains(T("sit.now")), text)
        }
        // Wer nur die Stärke ändert, bestätigt die Richtung: Dann ist der Wert wieder von jetzt.
        w.set(strength: 4, now: now)
        XCTAssertEqual(w.current(at: now)?.direction, .sw)
        XCTAssertNil(w.current(at: now)?.old)
    }

    /// M1: Stärke von Hand auf eine Vorhersage: Übernommen wird die angezeigte Richtung, nicht die vom letzten Laden.
    @MainActor
    func testStrengthKeepsTheShownDirection() {
        let loaded = at(2026, 12, 20, 14, 5), now = at(2026, 12, 20, 16, 50)
        let w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: loaded)
        w.setHourly(hours(now, from: 16, [(.ne, 2)]), fetched: loaded)
        w.set(strength: 4, now: now)
        XCTAssertEqual(w.current(at: now)?.direction, .ne)
        XCTAssertEqual(w.current(at: now)?.strength, 4)
        XCTAssertFalse(w.fromForecast)
    }

    /// M1: Ein neuer Abschuss trägt den Wind seiner Uhrzeit, auch in der Sicherung, nie einen viele Stunden alten.
    @MainActor
    func testHarvestTakesTheWindOfItsHour() throws {
        let loaded = at(2026, 12, 20, 14, 5), now = at(2026, 12, 20, 16, 50)
        let w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: loaded)
        w.setHourly(hours(now, from: 14, [(.sw, 3), (.sw, 3), (.ne, 2)]), fetched: loaded)
        XCTAssertEqual(w.entryWind(at: now, now: now)?.direction, .ne)
        XCTAssertEqual(w.entryWind(at: at(2026, 12, 20, 14, 20), now: now)?.direction, .sw)
        XCTAssertNil(w.entryWind(at: at(2026, 12, 20, 9, 0), now: now), "nachgetragen")
        let h = Harvest(species: .reh, sex: .unknown, age: .unknown, date: now, at: DemoData.center)
        h.wind = w.entryWind(at: now, now: now)?.direction
        let saved = try JSONSerialization.jsonObject(with: Data(Backup.json(reviere: [], facilities: [], harvests: [h], sightings: []).utf8)) as? [String: Any]
        XCTAssertEqual((saved?["harvests"] as? [[String: Any]])?.first?["wind"] as? String, WindDir.ne.rawValue)

        let hand = WindStore(defaults: windDefaults(), now: at(2026, 12, 20, 6, 0), calendar: berlin)
        hand.set(direction: .sw, now: at(2026, 12, 20, 6, 0))
        XCTAssertEqual(hand.entryWind(at: at(2026, 12, 20, 8, 30), now: at(2026, 12, 20, 8, 30))?.direction, .sw)
        XCTAssertNil(hand.entryWind(at: now, now: now), "Wind von 6 Uhr verfälscht sonst „Wind bei deinen Erfolgen“")
    }

    /// M1: In beiden Nächten der Zeitumstellung gehört zu jeder Uhrzeit genau ihre Stunde.
    @MainActor
    func testCurrentWindAcrossDaylightSaving() {
        let winds: [WindDir] = [.n, .ne, .e, .se, .s, .sw, .w]
        // 25.10.2026: 2 Uhr kommt zweimal. 28.03.2027: 2 Uhr fehlt.
        for midnight in [at(2026, 10, 25, 0, 0), at(2027, 3, 28, 0, 0)] {
            let w = WindStore(defaults: windDefaults(), now: midnight, calendar: berlin)
            w.setHourly(winds.enumerated().map { .init(date: midnight.addingTimeInterval(Double($0.offset) * 3600), direction: $0.element, strength: 2) }, fetched: midnight)
            for (i, wind) in winds.enumerated() {
                let now = midnight.addingTimeInterval(Double(i) * 3600 + 1800), end = midnight.addingTimeInterval(7 * 3600)
                XCTAssertEqual(w.current(at: now)?.direction, wind, "\(i)")
                let day = w.timeline(now: now, dusk: end)
                XCTAssertEqual(day.slots.count, 7 - i, "\(i)")
                XCTAssertEqual(day.slots.map(\.direction), Array(winds[i...]), "\(i)")
                XCTAssertTrue(zip(day.slots, day.slots.dropFirst()).allSatisfy { $0.date < $1.date }, "\(i)")
            }
        }
    }

    /// M2: Drei Tage ohne Netz im Speicher: Der Wind für einen anderen Tag nennt, von wann die Vorhersage ist. Frisch geladen steht nichts dabei.
    @MainActor
    func testForecastForOtherDaysNamesItsAge() throws {
        let loaded = at(2026, 12, 20, 9, 0), now = at(2026, 12, 23, 9, 0), day = at(2026, 12, 24, 9, 0), place = Coord(lat: 50.5, lon: 9.25)
        let w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        let list = (0..<9 * 24).map { WindStore.HourWind(date: loaded.addingTimeInterval(Double($0) * 3600), direction: .e, strength: 2) }
        w.setHourly(list, fetched: loaded)
        XCTAssertNil(SeatText.source(try XCTUnwrap(w.timeline(on: day, now: at(2026, 12, 20, 18, 0), place: place).now), now: loaded))
        w.revalidate(now: now)
        let slot = try XCTUnwrap(w.timeline(on: day, now: now, place: place).now)
        let stand = T("wind.asOf", loaded.shortDay + ", " + loaded.clock)
        XCTAssertEqual(slot.loaded, loaded)
        XCTAssertEqual(SeatText.source(slot, now: now), stand)
        XCTAssertTrue(SeatText.windLine(slot, day: day).contains(loaded.clock))
        XCTAssertTrue(SeatText.origin(slot, measured: nil, now: now).hasSuffix(stand))
        // Auch die späteren Stunden von heute.
        let today = w.timeline(now: now, dusk: at(2026, 12, 23, 16, 50))
        XCTAssertTrue(today.hasForecast)
        XCTAssertTrue(today.slots.allSatisfy { $0.loaded == loaded })
        w.setHourly(list, fetched: now)
        XCTAssertNil(w.timeline(on: day, now: now, place: place).now?.loaded, "neu geladen")
    }

    /// M3: Läuft hier schon ein Ansitz, sagt die Meldung, dass der aus der Sicherung fehlt, und wie man ihn noch bekommt.
    @MainActor
    func testRunningSittingIsNeverDroppedSilently() throws {
        let (log, _) = try emptyLog(), (here, _) = try emptyLog(#function + ".2"), box = try memoryContainer()
        let start = at(2026, 12, 20, 15, 40)
        log.begin(seatID: UUID(), name: "Eichenkanzel", revierID: nil, at: start)
        here.begin(seatID: UUID(), name: "Hier", revierID: nil, at: start)
        let json = Data(Backup.json(reviere: [], facilities: [], harvests: [], sightings: [], sittings: log.all).utf8)

        let left = try Backup.restore(json, into: box.mainContext, log: here)
        XCTAssertEqual(left.added, 0)
        XCTAssertEqual(left.left.map(\.seatName), ["Eichenkanzel"])
        XCTAssertTrue(left.text.contains("Eichenkanzel"), left.text)
        XCTAssertFalse(left.text.contains(T("me.import.nothing")), "„Alles schon da“ stimmt dann nicht")
        XCTAssertEqual(here.running?.seatName, "Hier")

        here.finish(at: start.addingTimeInterval(600))
        let taken = try Backup.restore(json, into: box.mainContext, log: here)
        XCTAssertEqual(taken.added, 1)
        XCTAssertEqual(taken.resumed?.seatName, "Eichenkanzel")
        XCTAssertTrue(taken.left.isEmpty)
        XCTAssertTrue(taken.text.contains("Eichenkanzel"))
        XCTAssertEqual(here.running, log.running)

        let again = try Backup.restore(json, into: box.mainContext, log: here)
        XCTAssertEqual(again, Backup.Report())
        XCTAssertEqual(again.text, T("me.import.nothing"))
        withExtendedLifetime(box) {}
    }

    /// M3: Endet der hiesige Ansitz durch dieselbe Sicherung, läuft der andere daraus weiter; Unlesbares wird gezählt.
    @MainActor
    func testMergeCountsEverything() throws {
        let (here, _) = try emptyLog()
        let start = at(2026, 12, 20, 15, 40), now = start.addingTimeInterval(7200)
        here.begin(seatID: UUID(), name: "Hier", revierID: nil, at: start)
        var ended = try XCTUnwrap(here.running)
        ended.end = start.addingTimeInterval(3600)
        let next = Sitting(seatID: UUID(), seatName: "Danach", start: start.addingTimeInterval(3700))
        let broken = Sitting(seatID: UUID(), seatName: "Kaputt", start: start, end: start.addingTimeInterval(-60))
        let future = Sitting(seatID: UUID(), seatName: "Zukunft", start: now.addingTimeInterval(3600))
        let result = here.merge([next, ended, broken, future], now: now)
        XCTAssertEqual(result, SittingLog.Merge(added: 2, resumed: next, left: [], unreadable: 2))
        XCTAssertEqual(here.running, next)
        XCTAssertEqual(here.finished, [ended])
        XCTAssertTrue(Backup.Report(added: 0, unreadable: 2).text.contains(T("me.import.bad", 2)))
    }

    // MARK: Nachprüfung 27.12., dritter Teil (O1 bis O5)

    /// O1: Karte um 14:50 zuletzt offen, dann „Ansitz“. Um 16:40 zeigt der geöffnete Sitz sofort denselben Wind wie die Liste, nicht den von 14:50.
    @MainActor
    func testSeatAndListShareOneClock() {
        var time = at(2026, 12, 20, 14, 50)
        let clock = AppClock(source: { time }), focus = MapFocus(clock: clock)
        focus.tab = "map"
        let loaded = at(2026, 12, 20, 14, 5), w = WindStore(defaults: windDefaults(), now: loaded, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: loaded)
        w.setHourly(hours(loaded, from: 14, [(.sw, 3), (.sw, 3), (.ne, 2), (.ne, 2)]), fetched: loaded)
        XCTAssertEqual(w.current(at: clock.now)?.direction, .sw)
        focus.tab = "sit"
        time = at(2026, 12, 20, 16, 40)
        focus.open(UUID())
        XCTAssertEqual(clock.now, time, "gestellt, bevor die Karte zeichnet")
        XCTAssertEqual(w.current(at: clock.now)?.direction, .ne)

        // Nur der Reiter, nur der Sitz, nur das Zurückkehren in die App.
        time = at(2026, 12, 20, 16, 45)
        focus.tab = "map"
        XCTAssertEqual(clock.now, time)
        time = at(2026, 12, 20, 16, 50)
        focus.seatID = UUID()
        XCTAssertEqual(clock.now, time)
        time = at(2026, 12, 20, 16, 55)
        clock.tick()
        XCTAssertEqual(clock.now, time)
    }

    /// O1: Handwind von 6 Uhr heißt nach dem Reiterwechsel sofort nicht mehr „jetzt“; eine vergangene gewählte Stunde gilt nicht weiter.
    @MainActor
    func testClockAgesHandWindAndChosenHour() throws {
        var time = at(2026, 12, 20, 6, 0)
        let clock = AppClock(source: { time }), focus = MapFocus(clock: clock)
        let w = WindStore(defaults: windDefaults(), now: time, calendar: berlin)
        w.set(direction: .sw, now: time)
        XCTAssertNil(w.current(at: clock.now)?.old)
        let four = at(2026, 12, 20, 16, 0)
        XCTAssertEqual(clock.upcoming(four), four)
        focus.tab = "log"
        time = at(2026, 12, 20, 16, 40)
        focus.tab = "map"
        XCTAssertEqual(try XCTUnwrap(w.current(at: clock.now)).old, at(2026, 12, 20, 6, 0))
        XCTAssertNil(clock.upcoming(four), "16 Uhr ist vorbei: wieder jetzt")
        XCTAssertNil(clock.upcoming(nil))
    }

    /// O2: Handwind von 18 Uhr, Abschuss um 21:05: Das Formular bietet ihn mit Uhrzeit an; erst nach der Wahl steht er im Eintrag und in der Sicherung.
    @MainActor
    func testOldHandWindIsOffered() throws {
        let six = at(2026, 12, 20, 18, 0), shot = at(2026, 12, 20, 21, 5)
        let w = WindStore(defaults: windDefaults(), now: six, calendar: berlin)
        w.set(direction: .sw, now: six)
        w.set(strength: 3, now: six)
        var entry = EntryWind()
        XCTAssertNil(entry.direction(w.entryWind(at: shot, now: shot)), "nie still übernommen")
        let offer = try XCTUnwrap(w.offer(at: shot, now: shot), "nie still weggelassen")
        XCTAssertEqual(offer, WindOffer(direction: .sw, strength: 3, time: six))
        XCTAssertTrue(offer.text(for: shot, calendar: berlin).contains(six.clock))
        XCTAssertTrue(offer.text(for: shot, calendar: berlin).contains(WindDir.sw.title))
        entry.take(offer)
        XCTAssertEqual(entry.direction(nil), .sw)
        XCTAssertEqual(entry.strength, 3)
        XCTAssertEqual(entry.time, six)

        let h = Harvest(species: .reh, sex: .unknown, age: .unknown, date: shot, at: DemoData.center)
        h.wind = entry.direction(nil)
        let saved = try JSONSerialization.jsonObject(with: Data(Backup.json(reviere: [], facilities: [], harvests: [h], sightings: []).utf8)) as? [String: Any]
        XCTAssertEqual((saved?["harvests"] as? [[String: Any]])?.first?["wind"] as? String, WindDir.sw.rawValue)

        // Bis 3 Stunden steht er gleich da, dann braucht es kein Angebot.
        let early = at(2026, 12, 20, 20, 30)
        XCTAssertEqual(EntryWind().direction(w.entryWind(at: early, now: early)), .sw)
        XCTAssertNil(w.offer(at: early, now: early))
        XCTAssertNil(w.offer(at: at(2026, 12, 21, 6, 0), now: at(2026, 12, 21, 6, 0)), "der Wind von gestern ist kein Angebot")
    }

    /// Wind um `time`, als Apple-Wert oder von Hand.
    @MainActor
    private func store(apple: Bool, _ wind: WindDir, at time: Date, defaults: UserDefaults? = nil) -> WindStore {
        let w = WindStore(defaults: defaults ?? windDefaults(), now: time, calendar: berlin)
        if apple { w.applyForecast(wind, strength: 3, at: time) } else { w.set(direction: wind, now: time); w.set(strength: 3, now: time) }
        return w
    }

    /// P1: Zu einem Abschuss von einem früheren Tag gibt es weder von selbst noch als Angebot den Wind von heute, neu wie beim Bearbeiten.
    @MainActor
    func testWindOfTodayIsNotOfferedForEarlierDays() {
        let now = at(2026, 12, 20, 16, 40)
        for apple in [true, false] {
            let w = store(apple: apple, .sw, at: now)
            for hourly in [[], hours(now, from: 16, [(.sw, 3), (.sw, 3)])] {
                w.setHourly(hourly, fetched: now)
                for shot in [at(2026, 12, 19, 7, 0), at(2026, 12, 19, 16, 40), at(2026, 10, 3, 18, 0)] {
                    XCTAssertNil(w.offer(at: shot, now: now), "Apple \(apple), \(shot)")
                    for var entry in [EntryWind(), EntryWind(saved: nil)] {
                        XCTAssertNil(entry.direction(w.entryWind(at: shot, now: now)), "ohne Windangabe")
                        XCTAssertNil(entry.source(w.entryWind(at: shot, now: now), at: shot, calendar: berlin))
                        entry.pick(.e)
                        XCTAssertEqual(entry.direction(nil), .e, "von Hand wählbar")
                    }
                }
            }
        }
    }

    /// P1: Die Grenze gilt in beide Richtungen und für beide Quellen gleich: 6 Stunden ja, eine Minute mehr nein.
    @MainActor
    func testOfferLimitIsTheSameBothWays() {
        let time = at(2026, 12, 20, 12, 0), now = at(2026, 12, 20, 21, 0)
        for apple in [true, false] {
            let w = store(apple: apple, .sw, at: time)
            for shot in [at(2026, 12, 20, 6, 0), at(2026, 12, 20, 18, 0)] {
                XCTAssertEqual(w.offer(at: shot, now: now), WindOffer(direction: .sw, strength: 3, time: time), "Apple \(apple), \(shot)")
            }
            for shot in [at(2026, 12, 20, 5, 59), at(2026, 12, 20, 18, 1)] { XCTAssertNil(w.offer(at: shot, now: now), "Apple \(apple), \(shot)") }
        }
        // Passt der Handwind nicht mehr, wird die Vorhersage der Stunde angeboten, nicht still eingetragen: Die Karte zeigt noch den Handwind.
        let hand = store(apple: false, .sw, at: at(2026, 12, 20, 6, 0))
        hand.setHourly(hours(now, from: 21, [(.ne, 2)]), fetched: now)
        XCTAssertNil(hand.entryWind(at: now, now: now))
        XCTAssertEqual(hand.offer(at: now, now: now), WindOffer(direction: .ne, strength: 2, time: now))
    }

    /// P2: Wind um 22:00, Abschuss um 0:20: Er steht mit seinem Tag da, auch nach dem Aufräumen um Mitternacht und einem Neustart. Als „jetzt“ zählt er nicht.
    @MainActor
    func testNightWindSurvivesMidnightForTheEntry() throws {
        let ten = at(2026, 12, 20, 22, 0), shot = at(2026, 12, 21, 0, 20)
        for apple in [true, false] {
            let d = windDefaults()
            let w = store(apple: apple, .sw, at: ten, defaults: d)
            for step in 0...2 {
                if step == 1 { w.revalidate(now: shot) }
                let s = step == 2 ? WindStore(defaults: d, now: shot, calendar: berlin) : w
                let slot = try XCTUnwrap(s.entryWind(at: shot, now: shot), "Apple \(apple), Schritt \(step)")
                XCTAssertEqual(slot.direction, .sw)
                XCTAssertEqual(slot.strength, 3)
                XCTAssertEqual(slot.old, ten)
                let source = try XCTUnwrap(EntryWind().source(slot, at: shot, calendar: berlin))
                XCTAssertTrue(source.contains(ten.shortDay) && source.contains(ten.clock), source)
                if !apple { XCTAssertNil(s.current(at: shot), "Handwind gilt nur bis Mitternacht") }
                // Um 23:50 geschossen, erst um 0:20 eingetragen: derselbe Tag, also nur die Uhrzeit.
                let late = at(2026, 12, 20, 23, 50)
                let before = try XCTUnwrap(s.entryWind(at: late, now: shot), "Apple \(apple), Schritt \(step)")
                XCTAssertEqual(EntryWind().source(before, at: late, calendar: berlin), T("wind.asOf", ten.clock))
                // Um 2:00 nur noch als Angebot, mit Tag; um 4:30 nicht mehr.
                let two = at(2026, 12, 21, 2, 0), offer = try XCTUnwrap(s.offer(at: two, now: two))
                XCTAssertEqual(offer.time, ten)
                XCTAssertTrue(offer.text(for: two, calendar: berlin).contains(ten.shortDay), offer.text(for: two, calendar: berlin))
                XCTAssertFalse(offer.text(for: late, calendar: berlin).contains(ten.shortDay))
                XCTAssertNil(s.offer(at: at(2026, 12, 21, 4, 30), now: at(2026, 12, 21, 4, 30)))
            }
        }
        // Auch zwanzig Minuten über Mitternacht steht der Tag dabei.
        let short = store(apple: false, .sw, at: at(2026, 12, 20, 23, 55))
        XCTAssertEqual(short.entryWind(at: shot, now: shot)?.old, at(2026, 12, 20, 23, 55))
    }

    /// P1: Es zählen echte Stunden, auch in den Nächten der Zeitumstellung (25.10.2026 eine mehr, 28.03.2027 eine weniger).
    @MainActor
    func testEntryWindAcrossDaylightSaving() {
        for apple in [true, false] {
            // 0:30 bis 3:00 sind im Oktober dreieinhalb Stunden: nur ein Angebot. 5:30 liegt genau 6 Stunden entfernt.
            let autumn = store(apple: apple, .sw, at: at(2026, 10, 25, 0, 30))
            XCTAssertNil(autumn.entryWind(at: at(2026, 10, 25, 3, 0), now: at(2026, 10, 25, 3, 0)))
            XCTAssertNotNil(autumn.offer(at: at(2026, 10, 25, 5, 30), now: at(2026, 10, 25, 5, 30)))
            XCTAssertNil(autumn.offer(at: at(2026, 10, 25, 5, 31), now: at(2026, 10, 25, 5, 31)))
            // 0:30 bis 4:30 sind im März drei Stunden: Er steht gleich da. 7:30 liegt genau 6 Stunden entfernt.
            let spring = store(apple: apple, .sw, at: at(2027, 3, 28, 0, 30))
            XCTAssertEqual(spring.entryWind(at: at(2027, 3, 28, 4, 30), now: at(2027, 3, 28, 4, 30))?.direction, .sw)
            XCTAssertNotNil(spring.offer(at: at(2027, 3, 28, 7, 30), now: at(2027, 3, 28, 7, 30)))
            XCTAssertNil(spring.offer(at: at(2027, 3, 28, 7, 31), now: at(2027, 3, 28, 7, 31)))
        }
    }

    /// P1: Ein übernommenes Angebot fällt weg, wenn der Abschuss danach auf einen anderen Tag gelegt wird; ein selbst gewählter Wind bleibt.
    @MainActor
    func testTakenOfferLeavesWithTheDate() {
        let six = at(2026, 12, 20, 18, 0)
        var entry = EntryWind()
        entry.take(WindOffer(direction: .sw, strength: 3, time: six))
        entry.moved(to: at(2026, 12, 20, 22, 0))
        XCTAssertEqual(entry.direction(nil), .sw)
        entry.moved(to: at(2026, 12, 19, 18, 0))
        XCTAssertNil(entry.direction(nil))
        XCTAssertNil(entry.strength)
        XCTAssertFalse(entry.isWithout, "ein neues Angebot bleibt möglich")
        entry.pick(.n)
        entry.moved(to: at(2026, 10, 3, 18, 0))
        XCTAssertEqual(entry.direction(nil), .n)
    }

    /// Der gemerkte letzte Wind verschwindet mit seinem Grund: Apple aus, Revier weg, alles gelöscht, „keine Richtung“, nach einem Tag.
    @MainActor
    func testLatestWindIsForgotten() {
        let ten = at(2026, 12, 20, 22, 0), shot = at(2026, 12, 21, 0, 20)
        let steps: [(Bool, (WindStore) -> Void)] = [(true, { $0.forecastSwitchedOff() }), (true, { $0.forgetPlace() }), (false, { $0.reset() }),
                                                    (false, { $0.set(direction: nil, now: shot) }), (true, { $0.revalidate(now: ten.addingTimeInterval(86_401)) })]
        for (i, step) in steps.enumerated() {
            let d = windDefaults()
            let w = store(apple: step.0, .sw, at: ten, defaults: d)
            w.revalidate(now: shot)
            XCTAssertNotNil(w.entryWind(at: shot, now: shot), "\(i)")
            step.1(w)
            XCTAssertNil(w.entryWind(at: shot, now: shot), "\(i)")
            XCTAssertNil(WindStore(defaults: d, now: shot, calendar: berlin).entryWind(at: shot, now: shot), "\(i)")
        }
    }

    /// O2: Von Hand gewählt, weggelassen und beim späteren Bearbeiten nachgetragen; der Wind von jetzt kommt nie von selbst in einen alten Eintrag.
    @MainActor
    func testEntryWindCanBeChosen() {
        let now = WindSlot(date: at(2026, 12, 20, 9, 0), isNow: true, direction: .w, strength: 4)
        var fresh = EntryWind()
        XCTAssertEqual(fresh.direction(now), .w)
        XCTAssertEqual(fresh.automatic(now), now)
        fresh.pick(.n)
        XCTAssertEqual(fresh.direction(now), .n)
        XCTAssertNil(fresh.automatic(now), "Stärke und Stand gehören nicht zum gewählten Wind")
        fresh.pick(nil)
        XCTAssertNil(fresh.direction(now))
        XCTAssertTrue(fresh.isWithout)

        var old = EntryWind(saved: nil)
        XCTAssertNil(old.direction(now))
        old.pick(.se)
        XCTAssertEqual(old.direction(now), .se)
        XCTAssertEqual(EntryWind(saved: .s).direction(now), .s)
    }

    /// O3: Mit Netz wird erst nach 30 Minuten und dann nur alle 10 neu gefragt; bis dahin springt der Wind nicht zur Vorhersage.
    @MainActor
    func testMeasuredWindDoesNotFlicker() {
        let time = at(2026, 12, 20, 14, 55)
        let w = WindStore(defaults: windDefaults(), now: time, calendar: berlin)
        w.applyForecast(.sw, strength: 3, at: time)
        w.setHourly(hours(time, from: 14, [(.sw, 3), (.w, 3)]), fetched: time)
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 15, 32))?.direction, .sw)
        XCTAssertEqual(w.current(at: at(2026, 12, 20, 15, 41))?.direction, .w)
    }

    /// O4: Der Handwind von gestern ist in der Windwahl nicht mehr gewählt, auch bevor er weggeräumt ist.
    @MainActor
    func testPickerForgetsYesterday() {
        let evening = at(2026, 12, 20, 22, 0), after = at(2026, 12, 21, 0, 5)
        let w = WindStore(defaults: windDefaults(), now: evening, calendar: berlin)
        w.set(strength: 5, now: evening)
        XCTAssertEqual(w.choice(at: evening).strength, 5, "Stärke vor der Richtung gewählt")
        w.set(direction: .sw, now: evening)
        XCTAssertEqual(w.choice(at: evening).direction, .sw)
        XCTAssertNil(w.choice(at: after).direction)
        XCTAssertNil(w.choice(at: after).strength)
    }

    /// O5: Liegt der Abruf an einem anderen Tag, nimmt jeder Satz seinen eigenen Text für Tag und Uhrzeit.
    func testStampWithDayHasItsOwnText() {
        let loaded = at(2026, 12, 20, 14, 5), same = at(2026, 12, 20, 20, 0), later = at(2026, 12, 23, 20, 0)
        for key in ["wind.asOf", "wind.forecast.asOf", "net.off.forecast"] {
            XCTAssertNotEqual(T(key + ".day"), key + ".day")
            XCTAssertEqual(SeatText.loaded(key, loaded, now: same, calendar: berlin), T(key, loaded.clock))
            XCTAssertEqual(SeatText.loaded(key, loaded, now: later, calendar: berlin), T(key + ".day", loaded.shortDay + ", " + loaded.clock))
        }
    }

    func testDemoNamesAreTranslated() {
        XCTAssertTrue(DemoData.seats.contains { $0.name == DemoData.photoSeat })
        for seat in DemoData.seats { XCTAssertFalse(seat.name.hasPrefix("demo.")) }
    }
}
