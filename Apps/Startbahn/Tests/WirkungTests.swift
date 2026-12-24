import XCTest
import SwiftData
import PhotoCore
@testable import Startbahn

/// Merkt sich, dass eine Seite neu zeichnen würde.
private final class Merker: @unchecked Sendable { var an = false }

/// Mitteilungen im Test: merkt sich, ob gefragt und was geplant wurde.
private actor FakeCenter: ReminderCenter {
    private(set) var state: Reminders.Promise
    private let answer: Bool
    private(set) var asked = 0
    private(set) var planned: [String] = []

    init(_ state: Reminders.Promise, answer: Bool = true) {
        self.state = state
        self.answer = answer
    }

    func promise() async -> Reminders.Promise { state }
    func ask() async -> Bool {
        asked += 1
        state = answer ? .sure : Reminders.Promise.none
        return answer
    }
    func schedule(id: String, at date: Date, title: String, body: String) async { planned.append(id) }
    func removePending(prefix: String) async { planned.removeAll { $0.hasPrefix(prefix) } }
}

@MainActor
final class WirkungTests: XCTestCase {
    private func own(_ i: Int) -> Flight {
        let dep = Date().addingTimeInterval(TimeInterval((i + 2) * 86_400))
        return Flight(number: "OS\(100 + i)", origin: "VIE", destination: "FRA", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(5100))
    }

    // P1: Beispiele zählen nirgends mit.
    func testThreeOwnFlightsFitNextToSamples() {
        var all = DemoData.flights()
        XCTAssertEqual(Plan.used(all), 0)
        for i in 0..<3 {
            let f = own(i)
            XCTAssertTrue(Plan.canSave(f, among: all, hasAccess: false), "eigener Flug \(i + 1) muss gratis gehen")
            all.append(f)
        }
        XCTAssertFalse(Plan.canSave(own(3), among: all, hasAccess: false))
        XCTAssertTrue(Plan.canSave(own(3), among: all, hasAccess: true))
        // Vergangene Flüge fürs Logbuch bleiben immer frei.
        let past = Flight(number: "OS1", origin: "VIE", destination: "FRA", scheduledDeparture: .now.addingTimeInterval(-90_000),
                          scheduledArrival: .now.addingTimeInterval(-85_000))
        XCTAssertTrue(Plan.canSave(past, among: all, hasAccess: false))
    }

    func testSamplesNeverReachLogbookExportOrReminders() {
        let samples = DemoData.flights()
        XCTAssertEqual(LogbookStats.make(samples), LogbookStats())
        XCTAssertEqual(LogbookStats.csv(samples).split(separator: "\n").count, 1)
        XCTAssertTrue(ReminderPlanner.plans(flights: samples).isEmpty)
    }

    func testSamplesOnlyOnRequestAndRemovable() throws {
        let container = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Flight>()), 0)
        context.insert(own(0))
        DemoData.seed(into: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Flight>()), 7)
        DemoData.removeSamples(from: context)
        let left = try context.fetch(FetchDescriptor<Flight>())
        XCTAssertEqual(left.map(\.number), ["OS100"])
        XCTAssertEqual(left.first?.source, .user)
    }

    // P2: keine erfundene Strecke, keine erfundene Zeit.
    func testUnknownNumberStaysEmptyUntilUserEntersEverything() {
        var d = FlightDraft(number: "AB1234", day: .now)
        XCTAssertEqual([d.from, d.to, d.depText, d.arrText], ["", "", "", ""])
        XCTAssertNil(d.flight())
        d.from = "VIE"; d.to = "FRA"
        XCTAssertFalse(d.isValid)
        d.depText = "0650"; d.arrText = "08:15"
        let f = d.flight()
        XCTAssertEqual(f?.source, .user)
        XCTAssertEqual(f?.durationMinutes, 85)
        XCTAssertEqual(f?.gate, "")
    }

    // P5: VIE–FRA–JFK auf einer Bordkarte ergibt zwei Flüge, Zeiten in Ortszeit.
    func testTwoLegPassGivesTwoFlights() throws {
        let raw = "M2DESMARAIS/LUC       EXYZ987 VIEFRAOS 0121 349Y023C0042 105>5180XYZ987 FRAJFKLH 0400 349Y041K0107 100"
        var drafts = FlightDraft.queue(from: try BoardingPass.parse(raw))
        XCTAssertEqual(drafts.map(\.from), ["VIE", "FRA"])
        XCTAssertTrue(drafts.allSatisfy { $0.depText.isEmpty && $0.arrText.isEmpty && !$0.isValid })
        drafts[0].depText = "0650"; drafts[0].arrText = "0815"
        drafts[1].depText = "1005"; drafts[1].arrText = "1255"
        let flights = drafts.compactMap { $0.flight() }
        XCTAssertEqual(flights.map(\.number), ["OS121", "LH400"])
        XCTAssertEqual(flights.map(\.seat), ["23C", "41K"])
        XCTAssertEqual(flights[1].scheduledDeparture.clock(in: TimeZone(identifier: "Europe/Berlin")), "10:05")
        XCTAssertEqual(flights[1].scheduledArrival.clock(in: TimeZone(identifier: "America/New_York")), "12:55")
        XCTAssertEqual(flights[1].durationMinutes, 530)
        XCTAssertEqual(Plan.connection(from: flights[0], to: flights[1])?.airport, "FRA")
    }

    func testOvernightArrivalAndRoundTripEdit() {
        var d = FlightDraft(number: "OS88", day: .now)
        d.from = "JFK"; d.to = "VIE"; d.depText = "1840"; d.arrText = "0925"
        let f = d.flight()
        XCTAssertEqual(f?.durationMinutes, 525)
        guard let f else { return XCTFail("kein Flug") }
        var again = FlightDraft(flight: f)
        XCTAssertEqual([again.depText, again.arrText], ["18:40", "09:25"])
        XCTAssertEqual(again.times()?.departure, f.scheduledDeparture)
        again.depText = "1900"
        again.apply(to: f)
        XCTAssertEqual(f.scheduledDeparture.clock(in: TimeZone(identifier: "America/New_York")), "19:00")
    }

    func testClockInput() {
        XCTAssertEqual(ClockTime.pretty("0650"), "06:50")
        XCTAssertEqual(ClockTime("650")?.hour, 6)
        XCTAssertNil(ClockTime("2561"))
        XCTAssertNil(ClockTime("9"))
        XCTAssertNil(ClockTime("0790"))
    }

    // P4: erster eigener Flug mit Plus → Frage, danach zwei geplante Mitteilungen.
    func testFirstFlightAsksAndPlansTwoReminders() async {
        UserDefaults.standard.removeObject(forKey: Prefs.remindersKey)
        let center = FakeCenter(.ifAllowed)
        let out = await ReminderPlanner.refresh(flights: [own(0)], hasAccess: true, center: center)
        XCTAssertEqual(out, .planned(2))
        let asked = await center.asked, planned = await center.planned
        XCTAssertEqual(asked, 1)
        XCTAssertEqual(planned.count, 2)
        // Zweiter Lauf fragt nicht noch einmal und verdoppelt nichts.
        await ReminderPlanner.refresh(flights: [own(0)], hasAccess: true, center: center)
        let askedAgain = await center.asked, plannedAgain = await center.planned
        XCTAssertEqual(askedAgain, 1)
        XCTAssertEqual(plannedAgain.count, 2)
    }

    func testDeniedIsReportedAndFreeUsersAreNotAsked() async {
        UserDefaults.standard.removeObject(forKey: Prefs.remindersKey)
        let denied = await ReminderPlanner.refresh(flights: [own(0)], hasAccess: true, center: FakeCenter(.ifAllowed, answer: false))
        XCTAssertEqual(denied, .denied)
        let free = FakeCenter(.ifAllowed)
        let out = await ReminderPlanner.refresh(flights: [own(0)], hasAccess: false, center: free)
        XCTAssertEqual(out, .off)
        let asked = await free.asked
        XCTAssertEqual(asked, 0)
    }

    // P6: große Tabelle, unbekannte Airline fragt nach.
    func testAirportTableAndSearch() {
        XCTAssertGreaterThan(Airports.all.count, 7000)
        XCTAssertEqual(Airports.find("NRT")?.country, "JP")
        XCTAssertEqual(Airports.find("FNC")?.inEU261Area, true)
        XCTAssertEqual(Airports.find("RUN")?.inEU261Area, true)
        XCTAssertEqual(Airports.find("VIE")?.cityName(in: "de"), "Wien")
        XCTAssertEqual(Airports.find("VIE")?.cityName(in: "pl"), "Wiedeń")
        XCTAssertEqual(Airports.find("LHR")?.cityName(in: "fr"), "Londres Heathrow")
        XCTAssertEqual(Airports.search("vie").first?.iata, "VIE")
        XCTAssertTrue(Airports.search("Málaga").contains { $0.iata == "AGP" })
        XCTAssertTrue(Airports.search("Malaga").contains { $0.iata == "AGP" })
        XCTAssertEqual(Set(Airports.all.map(\.iata)).count, Airports.all.count)
    }

    func testUnknownAirlineAsksForItsSeat() {
        var input = Eu261.Input(from: "JFK", to: "FRA", airlineCode: "Q9", disruption: .delay, arrivalDelayMinutes: 300,
                                cancellationNoticeDays: nil, cause: .airline, flightDate: .now)
        XCTAssertEqual(Eu261.evaluate(input).verdict, .needsAirline)
        input.airlineInEU = true
        XCTAssertEqual(Eu261.evaluate(input).verdict, .likely(amount: 600))
        input.airlineInEU = false
        XCTAssertEqual(Eu261.evaluate(input).verdict, .none)
        // Wo die Antwort nichts ändert, wird nicht gefragt.
        input.airlineInEU = nil
        input.arrivalDelayMinutes = 20
        XCTAssertEqual(Eu261.evaluate(input).verdict, .none)
        input.from = "VIE"
        input.arrivalDelayMinutes = 300
        XCTAssertEqual(Eu261.evaluate(input).verdict, .likely(amount: 250))
    }

    // D1: Restzeit in Stunden und Minuten, über einen Tag in Tagen am Abflugort.
    func testCountdown() {
        let wien = TimeZone(identifier: "Europe/Vienna")!
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = wien
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 9, minute: 41))!
        XCTAssertEqual(now.addingTimeInterval(21 * 3600 + 9 * 60).span(from: now, in: wien), "21 h")
        XCTAssertEqual(now.addingTimeInterval(3 * 3600 + 9 * 60).span(from: now, in: wien), "3 h 09 min")
        XCTAssertEqual(now.addingTimeInterval(3 * 3600).span(from: now, in: wien), "3 h", "ohne „00 min“")
        XCTAssertEqual(now.addingTimeInterval(27 * 3600).span(from: now, in: wien), "27 h")
        XCTAssertEqual(now.addingTimeInterval(3 * 86_400).span(from: now, in: wien), T("time.days", 3))
    }

    // Markenzeichen: Das Flugzeug rückt mit jeder Minute vor, nie zurück, und steht an den Stellen aus dem Entwurf.
    func testRunwayCountsTheHours() {
        func nose(_ rest: Double, _ stops: [Double]) -> CGFloat { RunwayTrack(rest: rest, stops: stops, width: 357).nose }
        for (rest, x) in [(1320.0, 41.0), (1200, 55.9), (180, 183.2), (45, 253.6), (30, 308.6)] {
            XCTAssertEqual(nose(rest, [150, 40]), CGFloat(x), accuracy: 0.5, "\(rest) min mit zwei Halten")
        }
        for (rest, x) in [(1320.0, 51.1), (1200, 76.2), (180, 289.4), (45, 317.6)] {
            XCTAssertEqual(nose(rest, []), CGFloat(x), accuracy: 0.5, "\(rest) min ohne Halt")
        }
        XCTAssertEqual(nose(6000, [150, 40]), 26, "mehr als ein Tag: am Bahnanfang")
        let rings = RunwayTrack(rest: 200, stops: [150, 40], width: 357).rings
        XCTAssertEqual(rings[0], 197.9, accuracy: 0.1)
        XCTAssertEqual(rings[1], 265.5, accuracy: 0.1)
        for width in [339.0, 357, 366, 404] as [CGFloat] {
            for stops in [[], [40.0], [150.0], [150.0, 40.0], [45.0, 40.0], [1439.0, 1.0]] {
                var last: CGFloat = 0
                for minute in stride(from: 1440.0, through: 0, by: -1) {
                    let t = RunwayTrack(rest: minute, stops: stops, width: width)
                    let what = "Breite \(width), Halte \(stops), noch \(minute) min"
                    XCTAssertGreaterThanOrEqual(t.nose, last, what)
                    XCTAssertGreaterThanOrEqual(t.tail, 0, what)
                    XCTAssertLessThanOrEqual(t.nose, t.end - 6 + 0.001, what)
                    for ring in t.rings {
                        // Kein Halt liegt unter dem Flugzeug: 6 pt Luft zum Ring auf beiden Seiten.
                        XCTAssertTrue(ring - 5 - 6 >= t.nose - 0.001 || ring + 5 + 6 <= t.tail + 0.001, what)
                    }
                    last = t.nose
                }
            }
        }
        let now = Date()
        XCTAssertEqual(RouteTrace.enRoute(departure: now.addingTimeInterval(-600), arrival: now.addingTimeInterval(1800), now: now), 0.25, accuracy: 0.001)
        XCTAssertEqual(RouteTrace.enRoute(departure: now, arrival: now.addingTimeInterval(60), now: now.addingTimeInterval(90)), 1)
    }

    /// Auf beiden Ausführungen der Bahn kommt das Flugzeug sichtbar voran: 20 und 3 Stunden vorher steht es an klar verschiedenen Stellen.
    func testRunwayProgress() {
        for look in [RunwayLook.line, .wide, .wideSmall] {
            func nose(_ rest: Double) -> CGFloat { RunwayTrack(rest: rest, stops: [], width: 357, look: look).nose }
            XCTAssertEqual(nose(3 * 1440), look.plane, "über einen Tag vorher: am Bahnanfang")
            XCTAssertEqual(nose(720), (nose(1440) + nose(0)) / 2, accuracy: 0.01, "zwölf Stunden: genau die Hälfte")
            XCTAssertGreaterThan(nose(180) - nose(1200), 150)
        }
    }

    // N1: Der Flugtag gilt am Abflugort. JFK 14.12.2026 18:40 ist in Wien schon der 15.12.
    func testDateIsTheOneAtTheDepartureAirport() throws {
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = TimeZone(identifier: "America/New_York")!
        let dep = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 18, minute: 40)))
        let f = Flight(number: "OS88", origin: "JFK", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(525 * 60))
        XCTAssertTrue(dep.shortDay(in: f.originAirport?.timeZone).contains("14"))
        XCTAssertTrue(dep.shortDay(in: TimeZone(identifier: "Europe/Vienna")).contains("15"))
        let brief = dep.fullDay(in: f.originAirport?.timeZone)
        XCTAssertTrue(brief.contains("14") && brief.contains("2026"), brief)
        XCTAssertEqual(LogbookStats.csv([f]).split(separator: "\n")[1].prefix(10), "2026-12-14")
        // „Morgen“ zählt in New York, auch wenn das iPhone in Wien ist.
        let now = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 13, hour: 20)))
        XCTAssertEqual(dep.daysAhead(of: now, in: ny.timeZone), 1)
    }

    // N2: zwanzig Städte in jeder Sprache der App, richtiger Flughafen unter den ersten drei.
    func testCitiesAreFoundInEveryLanguage() {
        let codes = ["VIE", "MUC", "LIS", "PRG", "GVA", "CGN", "HND", "SIN", "CPT", "FCO", "VCE", "ATH", "CPH", "WAW", "BRU", "NCE", "CAI", "PEK", "MXP", "ZRH"]
        for language in CityNames.languages {
            for code in codes {
                let name = CityNames.byCode[code]!.names[CityNames.languages.firstIndex(of: language)!]
                XCTAssertTrue(Airports.search(name).prefix(3).contains { $0.iata == code }, "\(language): \(name) → \(Airports.search(name).prefix(3).map(\.iata))")
            }
        }
        for (word, code) in [("Vienna", "VIE"), ("Munich", "MUC"), ("Rome", "FCO"), ("Tokyo", "HND"), ("Cape Town", "CPT"), ("krakow", "KRK"), ("Lodz", "LCJ")] {
            XCTAssertTrue(Airports.search(word).prefix(3).contains { $0.iata == code }, word)
        }
        XCTAssertTrue(CityNames.byCode.keys.allSatisfy { Airports.find($0) != nil })
    }

    // N4: „Ja“ für Q9, danach wird die Nummer auf United geändert.
    func testKnownAirlineBeatsOldAnswer() {
        var d = FlightDraft(number: "Q9 12", day: .now.addingTimeInterval(-3 * 86_400))
        d.from = "JFK"; d.to = "FRA"; d.depText = "1840"; d.arrText = "0825"
        guard let f = d.flight() else { return XCTFail("kein Flug") }
        f.actualArrival = f.scheduledArrival.addingTimeInterval(300 * 60)
        f.cause = .airline
        XCTAssertEqual(f.rights.verdict, .needsAirline)
        f.airlineInEU = true
        XCTAssertEqual(f.rights.verdict, .likely(amount: 600))
        var again = FlightDraft(flight: f)
        again.number = "UA 12"
        again.apply(to: f)
        XCTAssertNil(f.airlineInEU)
        XCTAssertEqual(f.rights.verdict, .none)
        // Auch eine stehen gebliebene Antwort überstimmt die Tabelle nicht.
        f.airlineInEU = true
        XCTAssertEqual(f.rights.verdict, .none)
    }

    // N5: Ein neues Gate ändert die Planung, die App plant dann neu.
    func testNewGateChangesTheReminder() {
        let f = own(0)
        let now = Date()
        let before = ReminderPlanner.plans(flights: [f], now: now)
        f.gate = "F 27"
        let after = ReminderPlanner.plans(flights: [f], now: now)
        XCTAssertNotEqual(before, after)
        XCTAssertTrue(after.contains { $0.body.contains("F 27") })
    }

    // D4: 110 min Umstieg = 45 Weg + 20 Gateschluss + 45 Reserve, grün ist genau die Reserve.
    func testConnectionReserveIsToScale() {
        let c = Plan.Connection(airport: "FRA", gapMinutes: 110, walkMinutes: 45)
        XCTAssertEqual(c.spareMinutes, 45)
        XCTAssertEqual(ConnectionStrip.share(c), 45.0 / 110, accuracy: 0.0001)
    }

    // M1: Ferieninseln, zweite Schreibweisen und Umlaute ohne Umlaut-Taste.
    func testHolidayPlacesAreFound() {
        for (word, code) in [("Mallorca", "PMI"), ("Majorca", "PMI"), ("Kreta", "HER"), ("Crete", "HER"), ("Zypern", "LCA"), ("Cypr", "LCA"),
                             ("Muenchen", "MUC"), ("Koeln", "CGN"), ("Zuerich", "ZRH"), ("Kiew", "KBP"), ("Cracow", "KRK"), ("Sizilien", "CTA"),
                             ("Kanaren", "LPA"), ("Santorini", "JTR"), ("Malediven", "MLE")] {
            XCTAssertTrue(Airports.search(word).prefix(3).contains { $0.iata == code }, "\(word) → \(Airports.search(word).prefix(3).map(\.iata))")
        }
        XCTAssertTrue(SearchWords.byCode.keys.allSatisfy { Airports.find($0) != nil })
        // Nur für die Suche: Angezeigt wird weiter der Name der Stadt.
        XCTAssertEqual(Airports.find("PMI")?.cityName(in: "de"), "Palma")
    }

    // M3: Löschen nimmt auch die Einstellungen mit.
    func testDeleteAllClearsFlightsAndSettings() throws {
        let container = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container.mainContext.insert(own(0))
        try container.mainContext.save()
        let suite = "test.reset.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let keys = [AppLang.key, Prefs.remindersKey, Prefs.appearanceKey]
        for key in keys { store.set("x", forKey: key) }
        ProfileView.erase(container.mainContext, defaults: store)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Flight>()), 0)
        for key in keys { XCTAssertNil(store.object(forKey: key), key) }
    }

    // D2: Der Titel nennt Tag und Ort, gezählt am Abflugort.
    func testDepartureTitleNamesDayAndCity() throws {
        let wien = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = wien
        let dep = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 6, minute: 50)))
        XCTAssertEqual(dep.departureTitle(from: dep.addingTimeInterval(-20 * 3600), city: "Wien", in: wien), T("hero.tomorrow", "Wien"))
        XCTAssertEqual(dep.departureTitle(from: dep.addingTimeInterval(-3 * 3600), city: "Wien", in: wien), T("hero.today", "Wien"))
        XCTAssertEqual(dep.departureTitle(from: dep.addingTimeInterval(-4 * 86_400), city: "Wien", in: wien), T("hero.from", "Wien"))
        // Das Datum steht immer dabei.
        for h in [3.0, 20, 96] {
            XCTAssertTrue(dep.departureLine(from: dep.addingTimeInterval(-h * 3600), city: "Wien", in: wien).hasSuffix(dep.shortDay(in: wien)))
        }
    }

    // D3: Nur eingetragene Zeiten, die zum Abflug passen, werden zu Halten.
    func testRunwayMarks() {
        let f = own(0)
        XCTAssertTrue(TravelDay(f).stops.isEmpty)
        f.boardingAt = f.departure.addingTimeInterval(-40 * 60)
        f.leaveAt = f.departure.addingTimeInterval(-150 * 60)
        XCTAssertEqual(TravelDay(f).stops.map(\.kind), [.leave, .boarding], "der Abflug ist kein Halt, er steht immer rechts")
        // Drei Stunden vorher: beide kommen noch. Zwei Stunden vorher: Los ist erreicht.
        XCTAssertEqual(RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-3 * 3600), width: 357).passed, 0)
        XCTAssertEqual(RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-7200), width: 357).passed, 1)
        XCTAssertEqual(RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-1800), width: 357).passed, 2)
        // Die Halte stehen immer da, auch 20 Stunden vorher.
        XCTAssertEqual(RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-20 * 3600), width: 357).rings.count, 2)
        // Wörter (100 breit) unter den Halten und die Abflugzeit rechts liegen nie übereinander, auch auf dem kleinen iPhone.
        let klein = RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-3 * 3600), width: 339)
        XCTAssertGreaterThan(klein.rings[1] - klein.rings[0], 62)
        XCTAssertGreaterThan(339 - klein.rings[1], 80)
        // Losfahren nach dem Boarding, eine Zeit nach dem Abflug oder früher als am Vortag ist kein Halt.
        f.leaveAt = f.departure.addingTimeInterval(-30 * 60)
        XCTAssertEqual(TravelDay(f).stops.map(\.kind), [.boarding])
        f.boardingAt = f.departure.addingTimeInterval(600)
        XCTAssertEqual(TravelDay(f).stops.map(\.kind), [.leave])
        f.leaveAt = f.departure.addingTimeInterval(-25 * 3600)
        XCTAssertTrue(TravelDay(f).stops.isEmpty)
    }

    /// Flug in `hours` Stunden, wie ihn das Formular anlegt.
    private func soon(_ hours: Double) -> Flight {
        let dep = Date().addingTimeInterval(hours * 3600)
        return Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(5100))
    }

    // O1, O3: Kein Baustein für den Sperrbildschirm mehr, also kann dort nie ein altes Gate oder 0:00 stehen.
    func testNoLockScreenActivityIsShipped() {
        XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities"))
        let plugins = Bundle.main.builtInPlugInsURL.flatMap { try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil) } ?? []
        XCTAssertFalse(plugins.contains { $0.pathExtension == "appex" })
    }

    // O2: „Annulliert“ so, wie es das Bearbeiten-Blatt speichert (nur `disruptionRaw`), wirkt schon vor dem Abflug überall.
    func testUserCancellationCountsBeforeDeparture() {
        let f = soon(5)
        XCTAssertTrue(f.isUpcoming())
        XCTAssertFalse(f.isRightsCase())
        XCTAssertEqual(ReminderPlanner.plans(flights: [f]).count, 1)
        f.disruptionRaw = Eu261.Disruption.cancellation.rawValue
        XCTAssertEqual(f.status, .scheduled, "die App selbst setzt den Stand nie")
        XCTAssertFalse(f.isUpcoming())
        XCTAssertTrue(f.isRightsCase())
        XCTAssertTrue(ReminderPlanner.plans(flights: [f]).isEmpty)
        XCTAssertEqual(Plan.used([f]), 0)
        // Solange die Ersatzflug-Frage offen ist, bleibt der Weg zu den Rechten auf der Detailseite.
        XCTAssertEqual(f.rights.amount, 0)
        XCTAssertTrue(f.rights.verdict.isOpenQuestion)
        // Zurück auf „Nichts“: wieder ein kommender Flug mit Erinnerung.
        f.disruptionRaw = Eu261.Disruption.none.rawValue
        XCTAssertTrue(f.isUpcoming())
        XCTAssertEqual(ReminderPlanner.plans(flights: [f]).count, 1)
    }

    func testDeniedBoardingIsARightsCaseAtOnce() {
        let f = soon(-0.5)
        XCTAssertFalse(f.isRightsCase())
        f.disruptionRaw = Eu261.Disruption.deniedBoarding.rawValue
        XCTAssertTrue(f.isRightsCase())
        let sample = DemoData.flights()[5]
        XCTAssertFalse(sample.isRightsCase())
    }

    // Logbuch: Ein annullierter Flug wurde nicht geflogen, außer es gab einen Ersatzflug.
    func testCancelledFlightCountsOnlyWithReplacement() {
        let f = soon(-30)
        XCTAssertEqual(LogbookStats.make([f]).flights, 1)
        f.disruptionRaw = Eu261.Disruption.cancellation.rawValue
        XCTAssertEqual(LogbookStats.make([f]).flights, 0)
        XCTAssertTrue(LogbookStats.csv([f]).contains(",cancelled"))
        f.rerouted = true
        XCTAssertEqual(LogbookStats.make([f]).flights, 1)
    }

    // O4: Bis 179 Minuten steht das Flugzeug vor der Schwelle, ab 180 dahinter, genau wie die Rechnung.
    func testDelayPlaneCrossesTheThresholdWithTheClaim() {
        let w: CGFloat = 357
        func track(_ m: Int) -> DelayTrack { DelayTrack(minutes: m, width: w) }
        XCTAssertEqual(track(0).nose, 26)
        XCTAssertLessThanOrEqual(track(179).nose, track(179).key - 6)
        XCTAssertGreaterThanOrEqual(track(180).tail, track(180).key + RunwayTrack.key + 10)
        // Prüfwert aus dem Entwurf: 221 Minuten.
        XCTAssertEqual(track(221).nose, 306.9, accuracy: 0.5)
        XCTAssertEqual(track(221).middle, 293.9, accuracy: 0.5)
        XCTAssertEqual(track(221).label(66), track(221).middle, "mittig über dem Flugzeug")
        for m in stride(from: 0, through: 900, by: 1) {
            let t = track(m)
            XCTAssertGreaterThanOrEqual(t.tail, 0)
            XCTAssertLessThanOrEqual(t.nose, w - 2)
            XCTAssertGreaterThanOrEqual(t.label(80) - 40, 0)
            XCTAssertLessThanOrEqual(t.label(80) + 40, w)
        }
        for minutes in [179, 180, 221] {
            let dep = Calendar.current.startOfDay(for: .now).addingTimeInterval(-86_400)
            let f = Flight(number: "EW 9581", origin: "PMI", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(8400))
            f.actualArrival = f.scheduledArrival.addingTimeInterval(TimeInterval(minutes) * 60)
            XCTAssertEqual(f.rights.amount > 0, track(minutes).tail > track(minutes).key, "\(minutes) Minuten")
        }
    }

    // Logbuch: Der weiteste Flug füllt die Zeile.
    func testRunwayScales() {
        XCTAssertEqual(LogbookView.share(2305, longest: 2305), 1)
        XCTAssertEqual(LogbookView.share(1152.5, longest: 2305), 0.5)
        XCTAssertEqual(LogbookView.share(nil, longest: 0), 0.12)
    }

    func testSubscriptionIsAlwaysCalledPlus() {
        XCTAssertFalse(AppRecipe.plusTexts.values.contains { $0.localizedCaseInsensitiveContains("premium") })
    }

    // Bezahlseite: Der Monatsbetrag kommt aus dem Jahrespreis.
    func testMonthlyAmountIsCalculated() {
        let config = AppRecipe.config.subscriptions
        XCTAssertEqual(Tarif.muster(config).first?.proMonat, (config.sampleYearlyPrice / 12).formatted(.currency(code: "EUR").locale(KassenStil.locale)))
        XCTAssertNil(Tarif.muster(config).last?.proMonat)
    }

    // MARK: Runde 6, welches Ereignis als Nächstes zählt

    private func wien(_ day: Int, _ hour: Int, _ minute: Int, second: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute, second: second))!
    }

    /// OS 111 am 24. Dez. 06:50, Los 04:20, Boarding 06:10, Ankunft 08:15.
    private func reisetag(leave: Bool = true, boarding: Bool = true) -> TravelDay {
        TravelDay(departure: wien(24, 6, 50), arrival: wien(24, 8, 15), leave: leave ? wien(24, 4, 20) : nil, boarding: boarding ? wien(24, 6, 10) : nil)
    }

    /// Prüfwerte aus der Vorgabe und jede Grenze dazwischen.
    func testNextEventAtEveryBoundary() {
        let d = reisetag(), tz = TimeZone(identifier: "Europe/Vienna")
        let faelle: [(Date, TravelDay.Kind, String, String)] = [
            (wien(20, 6, 50), .departure, T("next.in.departure", T("time.days", 4)), "06:50"),
            (wien(23, 10, 50), .departure, T("next.in.departure", "20 h"), "06:50"),
            (wien(24, 1, 19), .departure, T("next.in.departure", "5 h 31 min"), "06:50"),
            (wien(24, 1, 20), .leave, T("next.in.leave", "3 h"), "04:20"),
            (wien(24, 3, 50), .leave, T("next.in.leave", "30 min"), "04:20"),
            (wien(24, 4, 19, second: 30), .leave, T("next.in.leave", "1 min"), "04:20"),
            (wien(24, 4, 20), .leave, T("next.now.leave"), "04:20"),
            (wien(24, 4, 20, second: 59), .leave, T("next.now.leave"), "04:20"),
            (wien(24, 4, 21), .boarding, T("next.in.boarding", "1 h 49 min"), "06:10"),
            (wien(24, 6, 5), .boarding, T("next.in.boarding", "5 min"), "06:10"),
            (wien(24, 6, 10), .boarding, T("next.now.boarding"), "06:10"),
            (wien(24, 6, 11), .departure, T("next.in.departure", "39 min"), "06:50"),
            (wien(24, 6, 20), .departure, T("next.in.departure", "30 min"), "06:50"),
            (wien(24, 6, 50), .departure, T("next.now.departure"), "06:50"),
            (wien(24, 6, 51), .arrival, T("next.in.arrival", "1 h 24 min"), "08:15"),
            (wien(24, 7, 32), .arrival, T("next.in.arrival", "43 min"), "08:15")
        ]
        for (now, kind, title, clock) in faelle {
            let next = d.next(now)
            XCTAssertEqual(next.kind, kind, title)
            XCTAssertEqual(next.title(from: now, in: tz), title)
            XCTAssertEqual(next.at.clock(in: tz), clock, title)
        }
    }

    /// Fehlt eine Uhrzeit, zählt die andere; fehlen beide, immer der Abflug.
    func testNextEventWithMissingTimes() {
        let ohne = reisetag(leave: false, boarding: false)
        for minute in stride(from: 1500, through: 0, by: -10) {
            XCTAssertEqual(ohne.next(ohne.departure.addingTimeInterval(TimeInterval(-minute * 60))).kind, .departure)
        }
        let nurBoarding = reisetag(leave: false)
        XCTAssertEqual(nurBoarding.next(wien(24, 3, 9)).kind, .departure)
        XCTAssertEqual(nurBoarding.next(wien(24, 3, 10)).kind, .boarding)
        let nurLos = reisetag(boarding: false)
        XCTAssertEqual(nurLos.next(wien(24, 4, 20)).kind, .leave)
        XCTAssertEqual(nurLos.next(wien(24, 4, 21)).kind, .departure)
    }

    /// Verspäteter Abflug: Titel, Zahl und Bahn rechnen mit der neuen Zeit.
    func testNextEventFollowsTheNewDeparture() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.boardingAt = wien(24, 6, 10)
        f.estimatedDeparture = wien(24, 7, 50)
        f.estimatedArrival = wien(24, 9, 15)
        let d = TravelDay(f)
        let next = d.next(wien(24, 6, 55))
        XCTAssertEqual(next.kind, .departure, "um 6:55 ist der verspätete Flug noch am Boden")
        XCTAssertEqual(next.minutes, 55)
        XCTAssertEqual(next.at, wien(24, 7, 50))
        XCTAssertEqual(RunwayTrack(day: d, now: wien(24, 6, 55), width: 357).passed, 1)
        XCTAssertEqual(d.next(wien(24, 8, 0)).at, wien(24, 9, 15))
        // So weit verspätet, dass das alte Boarding über einen Tag zurückliegt: kein Halt mehr.
        f.estimatedDeparture = wien(25, 7, 50)
        XCTAssertTrue(TravelDay(f).stops.isEmpty)
    }

    /// Minuten zählen überall gleich, Tage am Abflugort. New York 18:40 ist in Wien schon der nächste Tag.
    func testNextEventAcrossTimeZones() throws {
        let ny = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = ny
        let dep = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 29, hour: 18, minute: 40)))
        let d = TravelDay(departure: dep, arrival: dep.addingTimeInterval(525 * 60))
        let now = dep.addingTimeInterval(-96 * 3600)
        XCTAssertEqual(d.next(now).title(from: now, in: ny), T("next.in.departure", T("time.days", 4)))
        XCTAssertEqual(d.next(now).at.clock(in: ny), "18:40")
        let bald = dep.addingTimeInterval(-90 * 60)
        XCTAssertEqual(d.next(bald).title(from: bald, in: ny), d.next(bald).title(from: bald, in: TimeZone(identifier: "Asia/Tokyo")))
        // Ankunft am Folgetag steht mit ihrem Datum da, in der Ortszeit des Ziels.
        let f = Flight(number: "OS88", origin: "JFK", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(525 * 60))
        XCTAssertTrue(FlightsView.details(f, connected: false).contains(T("flights.arrivalOn", "09:25", f.arrival.shortDay(in: TimeZone(identifier: "Europe/Vienna")))))
        XCTAssertFalse(FlightsView.details(f, connected: true).contains("09:25"))
    }

    /// Losfahren und Boarding als getippte Uhrzeit: das letzte Mal vor dem Abflug, auch am Vorabend; Ändern behält sie.
    func testTravelTimesAreReadAtTheDepartureAirport() throws {
        var d = FlightDraft(number: "OS 111", day: wien(24, 12, 0))
        d.from = "VIE"; d.to = "FRA"; d.depText = "06:50"; d.arrText = "08:15"
        d.leaveText = "0420"; d.boardingText = "0610"; d.gate = "f 27"; d.seat = "14a"; d.terminal = "3"
        let f = try XCTUnwrap(d.flight())
        let tz = f.originAirport?.timeZone
        XCTAssertEqual(f.leaveAt?.clock(in: tz), "04:20")
        XCTAssertEqual(f.departure.timeIntervalSince(try XCTUnwrap(f.boardingAt)), 40 * 60)
        XCTAssertEqual([f.gate, f.seat, f.terminal], ["F 27", "14A", "3"])
        var again = FlightDraft(flight: f)
        XCTAssertEqual([again.leaveText, again.boardingText, again.gate, again.terminal], ["04:20", "06:10", "F 27", "3"])
        again.leaveText = "23:30"
        again.boardingText = ""
        again.apply(to: f)
        XCTAssertEqual(f.departure.timeIntervalSince(try XCTUnwrap(f.leaveAt)), (7 * 60 + 20) * 60, accuracy: 1)
        XCTAssertNil(f.boardingAt)
        XCTAssertEqual(f.seat, "14A")
    }

    /// Nach Mitternacht, beim Zurückkommen und in einer anderen Zeitzone stellt sich die Uhr, und die Seiten zeichnen neu.
    func testClockRedrawsAfterMidnightAndTimeZoneChange() async throws {
        let zentrale = NotificationCenter()
        let abends = wien(23, 23, 50), nachts = wien(24, 0, 10)
        var stand = abends
        let uhr = Tagesuhr(zentrale: zentrale) { stand }
        let tz = TimeZone(identifier: "Europe/Vienna")
        XCTAssertEqual(wien(24, 6, 50).departureTitle(from: uhr.jetzt, city: "Wien", in: tz), T("hero.tomorrow", "Wien"))
        for name in Tagesuhr.anlaesse {
            stand = abends
            uhr.stelle()
            let gezeichnet = Merker()
            withObservationTracking { _ = uhr.jetzt } onChange: { gezeichnet.an = true }
            stand = nachts
            zentrale.post(name: name, object: nil)
            for _ in 0..<50 where uhr.jetzt != stand { try await Task.sleep(for: .milliseconds(10)) }
            XCTAssertTrue(gezeichnet.an, name.rawValue)
            XCTAssertEqual(uhr.jetzt, stand, name.rawValue)
            XCTAssertEqual(wien(24, 6, 50).departureTitle(from: uhr.jetzt, city: "Wien", in: tz), T("hero.today", "Wien"), name.rawValue)
        }
        // Auch die Tagesauswahl beginnt mit dem neuen Heute.
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = try XCTUnwrap(tz)
        XCTAssertEqual(AddFlightView.days(from: abends, calendar: cal).first, wien(23, 0, 0))
        XCTAssertEqual(AddFlightView.days(from: nachts, calendar: cal).first, wien(24, 0, 0))
        XCTAssertEqual(AddFlightView.days(from: nachts, calendar: cal).count, 4)
    }

    /// Ein gelandeter Flug verlässt den Start, sobald die Uhr weiter ist.
    func testLandedFlightLeavesTheStart() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        XCTAssertTrue(f.isUpcoming(now: wien(24, 8, 14)))
        XCTAssertFalse(f.isUpcoming(now: wien(24, 8, 15)))
        XCTAssertTrue(f.isFlown(now: wien(24, 8, 15)))
    }

    /// „Ab 3 h Verspätung voraussichtlich 250 €“: Betrag aus der Strecke, und nur wo die Verordnung gilt.
    func testRightsPromiseMatchesTheCalculation() throws {
        func flug(_ from: String, _ to: String, _ number: String) -> Flight {
            Flight(number: number, origin: from, destination: to, scheduledDeparture: .now.addingTimeInterval(86_400), scheduledArrival: .now.addingTimeInterval(100_000))
        }
        let kurz = try XCTUnwrap(Eu261.promise(flug("VIE", "FRA", "OS111")))
        XCTAssertEqual(kurz.hours, 3)
        XCTAssertEqual(kurz.amount, 250)
        XCTAssertEqual(Eu261.promise(flug("VIE", "LIS", "TP1271"))?.amount, 400)
        // Über 3.500 km gibt es zwischen drei und vier Stunden nur die Hälfte, den vollen Betrag ab vier.
        let weit = try XCTUnwrap(Eu261.promise(flug("FRA", "JFK", "LH400")))
        XCTAssertEqual(weit.hours, 4)
        XCTAssertEqual(weit.amount, 600)
        XCTAssertNil(Eu261.promise(flug("JFK", "LAX", "UA12")))
        XCTAssertNil(Eu261.promise(flug("JFK", "FRA", "UA12")))
    }

    /// Ohne eingetragene Ankunft behauptet die App keine Pünktlichkeit.
    func testUnknownArrivalIsNotCalledOnTime() {
        let f = soon(-30)
        XCTAssertNil(f.delayOnRunway)
        XCTAssertEqual(RightsView.summary(f), "")
        f.actualArrival = f.scheduledArrival
        XCTAssertEqual(f.delayOnRunway, 0)
        XCTAssertEqual(RightsView.summary(f), T("rights.onTime"))
        f.actualArrival = f.scheduledArrival.addingTimeInterval(12 * 60)
        XCTAssertEqual(RightsView.summary(f), T("rights.later", "12 min"))
    }

    /// Tag auf der Bezahlseite und Tag der geplanten Mitteilung sind derselbe: zwei Tage vor dem Ende.
    func testTrialReminderDayMatchesTheNotification() throws {
        let jahr = try XCTUnwrap(Tarif.muster(AppRecipe.config.subscriptions).first)
        XCTAssertEqual(jahr.erinnerungsTag, 5)
        let kauf = Date()
        let mitteilung = try XCTUnwrap(jahr.erinnerung(ab: kauf))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: kauf, to: mitteilung).day, 5)
        XCTAssertGreaterThan(jahr.ersteAbbuchung(ab: kauf).timeIntervalSince(mitteilung), 86_400, "vor der Kündigungsgrenze von 24 Stunden")
        XCTAssertNil(Tarif.muster(AppRecipe.config.subscriptions).last?.erinnerungsTag)
        XCTAssertTrue(T("pay.notification").contains(T("tab.me")))
        XCTAssertTrue(T("pay.notification").contains(T("ich.manage")))
    }

    /// Die Zeichnung ist kein Code: 15 × 15 feste Punkte, die Mitte bleibt frei für den Rahmen.
    func testCodeDrawingIsFixed() {
        XCTAssertEqual(CodeArt.dots.count, 15)
        for (y, row) in CodeArt.dots.enumerated() {
            XCTAssertEqual(row.count, 15)
            for (x, dot) in row.enumerated() where max(abs(x - 7), abs(y - 7)) < 4 { XCTAssertEqual(dot, ".") }
        }
    }

    // MARK: Runde 7

    /// Vergangener Flug mit bekannter Ankunft.
    private func gelandet(_ from: String, _ to: String, _ number: String, late: Int?, cause: Eu261.Cause = .unknown) -> Flight {
        let dep = Date().addingTimeInterval(-3 * 86_400)
        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(6 * 3600))
        f.actualArrival = late.map { f.scheduledArrival.addingTimeInterval(TimeInterval($0 * 60)) }
        f.cause = cause
        return f
    }

    /// O5: „Ab 3 Stunden gibt es Geld“ (Satz, Bahn, VoiceOver) nur, wo die Verordnung gilt und der Grund nicht außergewöhnlich ist.
    func testMoneyIsOnlyPromisedWhereTheRegulationApplies() {
        for late in [20, 240] {
            let usa = gelandet("JFK", "LAX", "UA12", late: late)
            XCTAssertEqual(Eu261.delayRule(usa.rightsInput), .outside)
            XCTAssertEqual(Eu261.delayRule(usa.rightsInput).noteKey, "rights.outside")
            XCTAssertNil(usa.delayOnRunway, "keine Bahn mit Schwelle, \(late) Minuten")
            XCTAssertEqual(usa.rights.verdict, .none)
            // Ohne Bahn steht die Verspätung in der Kopfzeile.
            XCTAssertEqual(RightsView.summary(usa), T("rights.later", late.hoursMinutes))
        }
        let sturm = gelandet("VIE", "FRA", "OS111", late: 240, cause: .extraordinary)
        XCTAssertEqual(Eu261.delayRule(sturm.rightsInput), .excused)
        XCTAssertEqual(Eu261.delayRule(sturm.rightsInput).noteKey, "rights.excused")
        XCTAssertNil(sturm.delayOnRunway)
        XCTAssertEqual(sturm.rights.verdict, .none)
        // Hier gilt sie: Bahn ja, kein Zusatzsatz.
        let gilt = gelandet("VIE", "FRA", "OS111", late: 240)
        XCTAssertEqual(gilt.delayOnRunway, 240)
        XCTAssertNil(Eu261.delayRule(gilt.rightsInput).noteKey)
        XCTAssertEqual(gilt.rights.amount, 250)
        // Unbekannte Airline: weder Versprechen noch Absage.
        let offen = gelandet("JFK", "FRA", "Q912", late: 240)
        XCTAssertEqual(Eu261.delayRule(offen.rightsInput), .unclear)
        XCTAssertNil(offen.delayOnRunway)
        offen.airlineInEU = false
        XCTAssertEqual(Eu261.delayRule(offen.rightsInput), .outside)
        // Wo die Bahn steht, gibt es ab drei Stunden immer Geld, sonst nie.
        for (from, to, number) in [("JFK", "LAX", "UA12"), ("VIE", "FRA", "OS111"), ("JFK", "FRA", "UA12"), ("JFK", "FRA", "LH401"), ("IST", "DXB", "TK1"), ("LHR", "JFK", "BA1")] {
            let f = gelandet(from, to, number, late: 200)
            XCTAssertEqual(f.delayOnRunway != nil, f.rights.amount > 0, "\(from)–\(to) \(number)")
        }
    }

    /// O6: Ohne Ankunft fragt die App danach, statt „kein Anspruch“ zu sagen.
    func testMissingArrivalIsAskedFor() {
        let f = gelandet("VIE", "FRA", "OS111", late: nil)
        XCTAssertEqual(f.rights.verdict, .needsArrival)
        f.disruption = .delay
        XCTAssertEqual(f.rights.verdict, .needsArrival)
        XCTAssertEqual(f.rights.amount, 0)
        XCTAssertFalse(f.rights.checks.contains { $0.key == "rights.check.delay" }, "keine erfundenen 0 Minuten")
        f.actualArrival = f.scheduledArrival.addingTimeInterval(200 * 60)
        XCTAssertEqual(f.rights.verdict, .depends(amount: 250))
        f.actualArrival = f.scheduledArrival.addingTimeInterval(100 * 60)
        XCTAssertEqual(f.rights.verdict, .none)
        // Wo es nie etwas gibt, muss auch niemand suchen.
        XCTAssertEqual(gelandet("JFK", "LAX", "UA12", late: nil).rights.verdict, .none)
        XCTAssertEqual(gelandet("VIE", "FRA", "OS111", late: nil, cause: .extraordinary).rights.verdict, .none)
        // Unbekannte Airline und britische Regelung: erst die Ankunft.
        XCTAssertEqual(gelandet("JFK", "FRA", "Q912", late: nil).rights.verdict, .needsArrival)
        XCTAssertEqual(gelandet("LHR", "JFK", "BA1", late: nil).rights.verdict, .needsArrival)
    }

    /// O7: Der neue Abflug zählt auf dem Start, in den Erinnerungen und in den Rechten; geplant bleibt geplant.
    func testNewDepartureCountsEverywhere() throws {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.boardingAt = wien(24, 6, 10)
        f.setNewDeparture(wien(24, 10, 0))
        XCTAssertEqual(f.scheduledDeparture, wien(24, 6, 50))
        XCTAssertEqual(f.departureDelayMinutes, 190)
        XCTAssertEqual(f.arrival, wien(24, 11, 25), "die erwartete Ankunft rückt mit")
        // Start: um 6:55 noch am Boden, nicht „laut Plan unterwegs“.
        let next = TravelDay(f).next(wien(24, 6, 55))
        XCTAssertEqual(next.kind, .departure)
        XCTAssertEqual(next.at, wien(24, 10, 0))
        XCTAssertTrue(FlightsView.details(f, connected: true).contains(T("detail.planned", "06:50")), "dort steht auch, was geplant war")
        // Erinnerungen: drei Stunden vor dem neuen Abflug.
        let plans = ReminderPlanner.plans(flights: [f], now: wien(24, 5, 0))
        XCTAssertEqual(plans.map(\.date), [wien(24, 7, 0)])
        XCTAssertTrue(plans[0].body.contains("10:00"))
        // Rechte: geschätzt 3 h 10 min, erst die echte Ankunft macht daraus ein Schreiben.
        XCTAssertTrue(f.isRightsCase(now: wien(24, 7, 0)))
        XCTAssertEqual(f.rights.verdict, .depends(amount: 250))
        XCTAssertTrue(f.arrivalIsEstimate)
        f.actualArrival = wien(24, 11, 0)
        XCTAssertFalse(f.arrivalIsEstimate)
        XCTAssertEqual(f.arrivalDelayMinutes, 165)
        XCTAssertEqual(f.rights.verdict, .none)
        f.actualArrival = nil

        // „Strecke und Zeiten“ danach: Der neue Abflug bleibt, Boarding zählt vor ihm und rutscht nicht auf den Vortag.
        var d = FlightDraft(flight: f)
        XCTAssertEqual(d.depText, "06:50", "dort stehen die geplanten Zeiten")
        d.boardingText = "09:20"
        d.apply(to: f)
        XCTAssertEqual(f.departure, wien(24, 10, 0))
        XCTAssertEqual(f.boardingAt, wien(24, 9, 20))
        XCTAssertEqual(f.departureDelayMinutes, 190)
        // Auf einen anderen Tag umgebucht: Der alte neue Abflug passt nicht mehr.
        d.day = wien(27, 12, 0)
        d.apply(to: f)
        XCTAssertNil(f.estimatedDeparture)
        XCTAssertEqual(f.arrival, wien(27, 8, 15))
        f.setNewDeparture(wien(27, 8, 0))
        f.setNewDeparture(nil)
        XCTAssertEqual(f.departureDelayMinutes, 0)
        XCTAssertEqual(f.arrivalDelayMinutes, 0)
    }

    /// O8: Bei Verspätung über 3.500 km ist die Zeit der Grund für die Hälfte, nicht ein Ersatzflug.
    func testHalfAmountNamesItsReason() {
        let f = gelandet("FRA", "JFK", "LH400", late: 200)
        XCTAssertTrue(f.rights.reduced)
        XCTAssertEqual(f.rights.amount, 300)
        XCTAssertEqual(RightsDetailView.reducedKey(f.rightsInput.disruption), "rights.reducedDelay")
        XCTAssertEqual(RightsDetailView.reducedKey(.cancellation), "rights.reduced")
        XCTAssertEqual(RightsDetailView.reducedKey(.deniedBoarding), "rights.reduced")
    }

    /// O9: Das Flugjahr zählt am Abflugort. Silvester 23:30 in New York ist in Wien schon das neue Jahr.
    func testDeadlineYearIsTheOneAtTheDepartureAirport() throws {
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let dep = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 23, minute: 30)))
        var wienKalender = Calendar(identifier: .gregorian)
        wienKalender.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        XCTAssertEqual(wienKalender.component(.year, from: dep), 2027)
        let input = Eu261.Input(from: "JFK", to: "FRA", airlineCode: "LH", disruption: .delay, arrivalDelayMinutes: 300, cause: .airline, flightDate: dep)
        let frist = Eu261.evaluate(input, calendar: wienKalender).deadline
        let c = ny.dateComponents([.year, .month, .day], from: frist)
        XCTAssertEqual([c.year, c.month, c.day], [2029, 12, 31])
        XCTAssertTrue(frist.day(.dateTime.day().month(.twoDigits).year(), in: ny.timeZone).contains("2029"))
    }

    /// D4: Ohne Anspruch steht der Grund als erste Zeile.
    func testReasonForNoClaimComesFirst() {
        let kurz = gelandet("VIE", "LIS", "TP1271", late: 12).rights
        XCTAssertEqual(kurz.checks.first, Eu261.Check(key: "rights.check.delay", value: "12 min", passed: false))
        XCTAssertEqual(kurz.checks.count, 3)
        XCTAssertEqual(gelandet("JFK", "LAX", "UA12", late: 240).rights.checks.first?.key, "rights.check.arriveEU")
        XCTAssertEqual(gelandet("VIE", "FRA", "OS111", late: 240, cause: .extraordinary).rights.checks.first?.key, "rights.check.cause")
        // Mit Anspruch bleibt die gewohnte Reihenfolge.
        XCTAssertEqual(gelandet("VIE", "FRA", "OS111", late: 240).rights.checks.first?.key, "rights.check.departEU")
    }

    /// D1: Ab drei Stunden vor dem ersten Schritt bis zum Abheben ist die große Startbahn da, vorher der feine Strich.
    func testWideRunwayStartsThreeHoursBeforeTheFirstStep() {
        let d = reisetag()
        XCTAssertFalse(d.onRunway(wien(23, 8, 50)))
        XCTAssertFalse(d.onRunway(wien(24, 1, 19)))
        XCTAssertTrue(d.onRunway(wien(24, 1, 20)), "Los 04:20")
        XCTAssertTrue(d.onRunway(wien(24, 6, 50)))
        let ohne = reisetag(leave: false, boarding: false)
        XCTAssertFalse(ohne.onRunway(wien(24, 3, 49)))
        XCTAssertTrue(ohne.onRunway(wien(24, 3, 50)), "Abflug 06:50")
        // Titel und Bahn wechseln in derselben Minute zum ersten Schritt.
        XCTAssertEqual(d.next(wien(24, 1, 20)).kind, .leave)
        // „Bewegung reduzieren“: gleich das Endbild.
        XCTAssertNil(RunwayLine.motion(.easeOut(duration: 0.6), reduced: true, shot: false))
        XCTAssertNotNil(RunwayLine.motion(.easeOut(duration: 0.6), reduced: false, shot: false))
    }

    /// Auch auf der großen Bahn rückt das Flugzeug nur vor, verdeckt keinen Halt und bleibt vor der Schwelle, bis hinunter zu 320 pt Breite.
    func testWideRunwayKeepsStopsAndThresholdFree() {
        let faelle: [(CGFloat, RunwayLook)] = [(284, .wideSmall), (339, .wideSmall), (339, .wide), (357, .wide), (366, .wide), (404, .wide)]
        for (width, look) in faelle {
            for stops in [[], [40.0], [150.0], [150.0, 40.0], [45.0, 40.0]] {
                var last: CGFloat = 0
                for minute in stride(from: 330.0, through: 0, by: -1) {
                    let t = RunwayTrack(rest: minute, stops: stops, width: width, look: look)
                    let what = "Breite \(width), Halte \(stops), noch \(minute) min"
                    XCTAssertGreaterThanOrEqual(t.nose, last, what)
                    XCTAssertGreaterThanOrEqual(t.tail, 0, what)
                    XCTAssertLessThanOrEqual(t.nose, t.end - 6 + 0.001, what)
                    for ring in t.rings {
                        XCTAssertTrue(ring - 5 >= t.nose - 0.001 || ring + 5 <= t.tail + 0.001, what)
                    }
                    last = t.nose
                }
            }
        }
        // Mittellinie: Vor der Schwelle endet ein ganzer Strich, hinter dem Flugzeug beginnt einer.
        for end in stride(from: 252.0, through: 330, by: 7) as StrideThrough<CGFloat> {
            let step = RunwayLine.dash + RunwayLine.space
            XCTAssertEqual((end + RunwayLine.phase(end: end)).truncatingRemainder(dividingBy: step), RunwayLine.dash, accuracy: 0.001)
            for x in stride(from: 40.0, through: 330, by: 3) as StrideThrough<CGFloat> {
                let first = RunwayLine.firstDash(after: x, end: end)
                XCTAssertTrue(first >= x || first == end)
                let back = (end - first + RunwayLine.space).truncatingRemainder(dividingBy: step)
                XCTAssertTrue(first == end || back < 0.001 || step - back < 0.001, "ab \(x) bis \(end)")
            }
        }
        XCTAssertEqual(RunwayLook.wide.height, 64)
        XCTAssertEqual(CGFloat(RunwayLook.wide.stripes) * RunwayLook.wide.stripe + CGFloat(RunwayLook.wide.stripes - 1) * RunwayLook.wide.gap, 40)
    }

    /// D5: Zwischen zwei Beschriftungen bleiben mindestens 12 pt, in jeder Sprache und auf jeder Breite; rechts schließt der Abflug ab.
    func testCaptionsKeepTheirDistance() {
        for width in [284.0, 339, 357, 404] as [CGFloat] {
            for look in [RunwayLook.line, .wide, .wideSmall] {
                let stops = RunwayTrack(rest: 200, stops: [150, 40], width: width, look: look).rings
                for widths in [[40, 56, 42], [44, 66, 70], [52, 72, 78], [30, 30, 30]] as [[CGFloat]] {
                    let c = RunwayCaptions.centers(stops: stops, widths: widths, width: width)
                    XCTAssertEqual(c[2] + widths[2] / 2, width, accuracy: 0.001)
                    XCTAssertGreaterThanOrEqual(c[2] - widths[2] / 2 - (c[1] + widths[1] / 2), 12 - 0.001)
                    XCTAssertGreaterThanOrEqual(c[1] - widths[1] / 2 - (c[0] + widths[0] / 2), 12 - 0.001)
                    XCTAssertGreaterThanOrEqual(c[0] - widths[0] / 2, 0)
                    XCTAssertLessThanOrEqual(c[1], stops[1], "rückt nur nach links")
                }
            }
        }
        // Wo Platz ist, steht die Beschriftung genau unter ihrem Halt.
        XCTAssertEqual(RunwayCaptions.centers(stops: [100, 200], widths: [40, 56, 42], width: 357)[0], 100)
    }

    /// D3: In der Luft stehen beide Enden mit ihrer Ortszeit an der Strecke.
    func testRouteEndsCarryTheirLocalTimes() throws {
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let dep = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 29, hour: 18, minute: 40)))
        let f = Flight(number: "OS88", origin: "JFK", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(525 * 60))
        let ends = FlightsView.ends(f)
        XCTAssertEqual([ends.from.code, ends.from.clock, ends.to.code, ends.to.clock], ["JFK", "18:40", "VIE", "09:25"])
    }
}
