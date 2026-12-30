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

    // MARK: Geräte mit anderem Kalender

    private func islamic() throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.firstWeekday = 7
        return calendar
    }

    /// 17. Dezember 2026, 12 Uhr in Greenwich: überall derselbe Tag.
    private let noon = Date(timeIntervalSince1970: 1_797_508_800)

    func testCalendarIsGregorianAndKeepsDevice() throws {
        let device = try islamic(), own = LanguageChoice.calendar(device: device)
        XCTAssertEqual(own.identifier, .gregorian)
        XCTAssertEqual(own.timeZone, device.timeZone)
        XCTAssertEqual(own.firstWeekday, 7)
        let berlin = try self.berlin()
        XCTAssertEqual(LanguageChoice.calendar(device: berlin), berlin, "Wo der Kalender stimmt, ändert sich nichts")
    }

    func testDatesAreGregorianInEveryLanguage() throws {
        let device = try islamic()
        let style = Date.FormatStyle.dateTime.day().month(.wide).year()
        for (code, month) in [("de_SA", "Dezember"), ("en_SA", "December"), ("fr_SA", "décembre"), ("en_SA@calendar=islamic-umalqura", "December")] {
            let text = noon.text(style, locale: Locale(identifier: code), device: device)
            XCTAssertTrue(text.contains(month) && text.contains("17") && text.contains("2026"), text)
        }
    }

    func testHuntingYearIsGregorian() throws {
        for identifier in [Calendar.Identifier.islamicUmmAlQura, .buddhist, .japanese, .persian] {
            var device = Calendar(identifier: identifier)
            device.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
            let berlin = try self.berlin()
            XCTAssertEqual(HuntingYear.startYear(of: noon, calendar: device), 2026)
            XCTAssertEqual(HuntingYear.startYear(of: try at(berlin, 3, 31, 23, 59), calendar: device), 2025)
            XCTAssertEqual(HuntingYear.startYear(of: try at(berlin, 4, 1, 0), calendar: device), 2026)
            XCTAssertEqual(HuntingYear.range(startYear: 2026, calendar: device), HuntingYear.range(startYear: 2026, calendar: berlin))
            XCTAssertTrue(LogFilter(year: 2026).matches(date: noon, species: .reh, revierID: nil, calendar: device))
        }
    }

    /// Büchsenlicht und Mond hängen am Tag, nicht am Kalender des Geräts.
    func testLightIsTheSameInEveryCalendar() throws {
        let berlin = try self.berlin()
        var device = try islamic()
        device.timeZone = berlin.timeZone
        XCTAssertEqual(Astro.day(noon, lat: here.lat, lon: here.lon, calendar: device), Astro.day(noon, lat: here.lat, lon: here.lon, calendar: berlin))
    }

    func testEntryDatesInIslamicCalendar() throws {
        let range = entryDates(calendar: try islamic(), now: noon)
        XCTAssertEqual(range.upperBound, noon)
        XCTAssertTrue(range.contains(noon.addingTimeInterval(-40 * 365 * 86_400)))
    }

    func testFirstChargeIsGregorian() throws {
        let device = try islamic()
        let plan = PremiumPlan(id: "y", isYearly: true, price: "22,99 €", perMonth: nil, trialDays: 7, product: nil)
        let day = noon.addingTimeInterval(7 * 86_400).text(.dateTime.day().month(.wide), device: try berlin())
        XCTAssertTrue(day.contains("24"), day)
        XCTAssertTrue(plan.finePrint(today: noon, calendar: device).contains(day))
        XCTAssertEqual(plan.steps(.none, today: noon, calendar: device).last?.day, day)
        XCTAssertEqual(plan.line(.none, today: noon, calendar: device).last?.day.contains("24"), true)
    }

    // MARK: Kleinstes iPhone

    /// „Wind jetzt“ liegt nie auf der Quellenzeile, auch nicht bei Südwind und zwei Quellenzeilen.
    func testRoseWordsStayAboveCredits() {
        for wind in WindDir.allCases {
            let notes = [wind: "Wind jetzt"]
            for foot in [30, 48] as [CGFloat] {
                for sheet in stride(from: CGFloat(240), through: 380, by: 5) {
                    let isTight = SeatFrame.isTight(screen: 667, headBottom: 108, sheet: sheet, foot: foot, notes: notes, width: 375)
                    let frame = isTight ? SeatFrame(width: 375, rolling: 108, foot: foot, notes: notes)
                        : SeatFrame(width: 375, screen: 667, headBottom: 108, sheet: sheet, foot: foot, notes: notes)
                    let below = SeatFrame.outside(notes, above: false, ring: frame.ring, width: 375)
                    let above = SeatFrame.outside(notes, above: true, ring: frame.ring, width: 375)
                    let end = isTight ? frame.size.height - SeatFrame.overlap : 667 - sheet
                    XCTAssertLessThanOrEqual(frame.mid.y + frame.ring + below, end - foot + 0.01, "\(wind) \(sheet)")
                    XCTAssertGreaterThanOrEqual(frame.mid.y - frame.ring - above, 108 - 0.01, "\(wind) \(sheet)")
                }
            }
        }
    }

    func testRoseKeepsItsPlaceOnLargePhones() {
        let frame = SeatFrame(width: 393, screen: 852, headBottom: 147, sheet: 340, foot: 30)
        XCTAssertEqual(frame.ring, SeatFrame.maxRing)
        XCTAssertEqual(frame.mid.y, 147 + (852 - 340 - 147 - 30) / 2, accuracy: 0.01)
    }

    /// Die Fährte beginnt unter der Uhr; große iPhones behalten das Bild in voller Größe.
    func testWelcomeTrailStaysBelowClock() {
        for (height, top) in [(431, 20), (390, 20), (500, 50), (582, 59), (604, 62)] as [(CGFloat, CGFloat)] {
            let share = WelcomeScale.usual(height: height, top: top)
            XCTAssertGreaterThanOrEqual((WelcomeScale.middle(height / share) + 138 - WelcomeScale.trail) * share, top)
        }
        XCTAssertEqual(WelcomeScale.usual(height: 582, top: 59), 1)
        XCTAssertEqual(WelcomeScale.large(screen: 852), 1)
        XCTAssertLessThan(WelcomeScale.large(screen: 667) * WelcomeScale.largeHeight, 370)
    }
}
