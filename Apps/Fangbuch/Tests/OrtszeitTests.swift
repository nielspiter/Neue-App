import XCTest
import CoreLocation
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Uhrzeiten, Nacht, Beißzeit, Angeltage und Schonzeit rechnen immer in der Ortszeit des Gewässers, egal in welcher Zeitzone das iPhone
/// gerade steht (Designprüfung 28.12.2026, E1). Der Simulator selbst läuft in Weltzeit, also auch er in einer fremden.
@MainActor
final class OrtszeitTests: XCTestCase {
    private let tokyo = TimeZone(identifier: "Asia/Tokyo")!
    private let toronto = TimeZone(identifier: "America/Toronto")!

    private func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

    private func entry(_ species: FishSpecies, _ length: Double = 40, region: FishingRegion = .by, at iso: String) -> Catch {
        ManualEntryView.makeCatch(species: species, region: region, lengthCm: length, bait: .worm, rig: "", water: "", note: "", released: true,
                                  photo: nil, date: at(iso))
    }

    /// Bayern, Hamburg und Zürich, Sommer und Winter, das iPhone steht auf Tokio: Auf- und Untergang wie im Kalender am Ort, auf wenige
    /// Minuten genau. Dazu ein See in Kanada mit seiner eigenen Uhr.
    func testSunFollowsTheClockAtTheWater() throws {
        let places: [(name: String, latitude: Double, longitude: Double, region: FishingRegion, zone: String, times: [Int: (Double, Double)])] = [
            ("München", 48.14, 11.58, .by, "", [6: (5.22, 21.28), 12: (8.02, 16.37)]),
            ("Hamburg", 53.55, 9.99, .hh, "", [6: (4.83, 21.88), 12: (8.6, 16.03)]),
            ("Zürich", 47.37, 8.54, .ch, "", [6: (5.48, 21.43), 12: (8.17, 16.62)]),
            ("Toronto", 43.65, -79.38, .other, "America/Toronto", [6: (5.6, 21.05), 12: (7.8, 16.72)])
        ]
        for place in places {
            let clock = WaterTime.calendar(zoneID: place.zone, latitude: place.latitude, longitude: place.longitude, region: place.region, device: tokyo)
            for (month, expected) in place.times {
                let evening = try XCTUnwrap(clock.date(from: DateComponents(year: 2026, month: month, day: 21, hour: 23, minute: 30)))
                let point = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
                let sun = try XCTUnwrap(SunTimes.hours(on: evening, at: point, calendar: clock))
                XCTAssertEqual(sun.rise, expected.0, accuracy: 0.1, "\(place.name) \(month) Aufgang")
                XCTAssertEqual(sun.set, expected.1, accuracy: 0.1, "\(place.name) \(month) Untergang")
            }
        }
    }

    /// Ein Fang um 05:48 Uhr bleibt überall ein Fang um 05:48 Uhr, im Sommer wie im Winter.
    func testCatchKeepsItsLocalHour() {
        for (iso, hour) in [("2026-06-13T03:48:00Z", 5.8), ("2026-12-13T04:48:00Z", 5.8)] {
            let item = entry(.brown_trout, at: iso)
            XCTAssertEqual(item.clock.timeZone.identifier, "Europe/Berlin")
            XCTAssertEqual(DayLine.position(item.date, calendar: item.clock) * 24, hour, accuracy: 0.001)
            XCTAssertEqual(BiteLanes.lanes([item]).first?.hours.first ?? 0, hour, accuracy: 0.001)
            XCTAssertEqual(CatchInsights.hourCounts([item])[5], 1, iso)
        }
    }

    /// Der Ort des Fangs entscheidet vor der Region und die Region vor dem iPhone.
    func testPlaceBeforeRegionBeforeDevice() {
        XCTAssertEqual(WaterTime.zoneID(latitude: 43.65, longitude: -79.38, region: .by, there: toronto), "America/Toronto")
        XCTAssertEqual(WaterTime.zoneID(latitude: 47.37, longitude: 8.54, region: .by, there: tokyo), "", "am Zürichsee gilt nie die Uhr aus Tokio")
        XCTAssertEqual(WaterTime.zoneID(latitude: nil, longitude: nil, region: .by, there: tokyo), "")
        XCTAssertEqual(WaterTime.zoneID(latitude: nil, longitude: nil, region: .other, there: tokyo), "Asia/Tokyo")
        XCTAssertEqual(WaterTime.calendar(for: .at, device: tokyo).timeZone.identifier, "Europe/Berlin")
        XCTAssertEqual(WaterTime.calendar(for: .other, device: tokyo).timeZone, tokyo)
        XCTAssertEqual(WaterTime.calendar(zoneID: "", latitude: nil, longitude: nil, region: .by, device: tokyo).timeZone.identifier, "Europe/Berlin")
        XCTAssertEqual(WaterTime.calendar(zoneID: "Unsinn/Ort", latitude: nil, longitude: nil, region: .by, device: tokyo).timeZone.identifier,
                       "Europe/Berlin")
    }

    /// Schonzeit des Hechts in Bayern bis 30. April: 23:30 Uhr dort ist noch Schonzeit, 00:30 Uhr am 1. Mai nicht mehr. In Weltzeit wären
    /// beide der 30. April, in Tokio beide der 1. Mai.
    func testSeasonEndsAtLocalMidnight() {
        let last = at("2026-04-30T21:30:00Z"), first = at("2026-04-30T22:30:00Z")
        XCTAssertEqual(RuleCheck.evaluate(species: .pike, region: .by, date: last, length: .measured(70)).verdict, .closedSeason)
        XCTAssertNotEqual(RuleCheck.evaluate(species: .pike, region: .by, date: first, length: .measured(70)).verdict, .closedSeason)
        // Winterzeit: die Schonzeit beginnt am 15. Februar um Mitternacht, das ist 23 Uhr Weltzeit am 14.
        XCTAssertNotEqual(RuleCheck.evaluate(species: .pike, region: .by, date: at("2026-02-14T22:30:00Z"), length: .measured(70)).verdict, .closedSeason)
        XCTAssertEqual(RuleCheck.evaluate(species: .pike, region: .by, date: at("2026-02-14T23:30:00Z"), length: .measured(70)).verdict, .closedSeason)
        let text = VerdictText(outcome: RuleCheck.evaluate(species: .pike, region: .by, date: first, length: .measured(70)), species: .pike,
                               region: .by, length: .measured(70), date: first, now: last)
        XCTAssertEqual(text.under, T("verdict.day.none"), "gestern war dort ein anderer Tag")
    }

    /// Angeltage und Jahre zählen nach dem Kalender am Wasser.
    func testDaysAndYearsFollowTheWater() {
        let newYear = [entry(.pike, at: "2026-12-31T22:30:00Z"), entry(.pike, at: "2026-12-31T23:30:00Z")]
        XCTAssertEqual(CatchInsights.years(newYear), [2027, 2026])
        XCTAssertEqual(CatchInsights.fishingDays(newYear), 2)
        XCTAssertEqual(CatchInsights.today(newYear, now: at("2027-01-01T08:00:00Z")).count, 1)
    }

    /// Eine Kamera ohne Zeitzone zeigt die Uhr am Wasser; steht sie dabei, zählt sie und wird für Fänge außerhalb gemerkt.
    func testPhotoZone() throws {
        XCTAssertEqual(PhotoStamp.zone("+02:00")?.secondsFromGMT(), 7200)
        XCTAssertEqual(PhotoStamp.zone("-05:30")?.secondsFromGMT(), -19_800)
        for broken in [nil, "", "02:00", "+2", "+99:00", "+01:75"] { XCTAssertNil(PhotoStamp.zone(broken), broken ?? "nil") }
        let taken = PhotoStamp.date(original: "2026:07:01 05:48:00", offset: nil, now: at("2026-12-28T12:00:00Z"), timeZone: WaterTime.central.timeZone)
        XCTAssertEqual(taken, at("2026-07-01T03:48:00Z"))
        let place = PhotoStamp.Place(latitude: 43.65, longitude: -79.38)
        let stamp = PhotoStamp(date: at("2026-07-01T09:48:00Z"), place: place, zone: PhotoStamp.zone("-04:00"))
        let clock = WaterTime.calendar(stamp: stamp, date: at("2026-07-01T09:48:00Z"), region: .by)
        XCTAssertEqual(clock.component(.hour, from: at("2026-07-01T09:48:00Z")), 5)
        let item = entry(.pike, at: "2026-07-01T09:48:00Z")
        item.store(photoPlace: place, zone: stamp.zone)
        XCTAssertEqual(item.clock.component(.hour, from: item.date), 5)
    }

    /// Die Zeitzone eines Fangs übersteht Sicherung und Wiederherstellung; eine ältere Sicherung ohne sie bleibt lesbar.
    func testZoneSurvivesTheBackup() throws {
        let item = entry(.pike, at: "2026-07-01T09:48:00Z")
        item.store(place: CLLocationCoordinate2D(latitude: 43.65, longitude: -79.38), zone: toronto)
        XCTAssertEqual(item.zoneID, "America/Toronto")
        XCTAssertTrue(CatchBackup.table([item]).contains("05:48"), CatchBackup.table([item]))
        let data = try CatchBackup.encode(CatchBackup.make([item], profile: AnglerProfile(region: .by), clubRules: [:]))
        let target = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        _ = try CatchBackup.restore(CatchBackup.decode(data), into: target.mainContext)
        let read = try XCTUnwrap(target.mainContext.fetch(FetchDescriptor<Catch>()).first)
        XCTAssertEqual(read.zoneID, "America/Toronto")
        XCTAssertEqual(read.clock.component(.hour, from: read.date), 5)
    }
}
