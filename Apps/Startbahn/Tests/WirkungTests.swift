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

/// Zahl und Einheit stehen mit geschütztem Zwischenraum da.
private func nb(_ s: String) -> String { s.replacingOccurrences(of: " h", with: "\u{00A0}h").replacingOccurrences(of: " min", with: "\u{00A0}min") }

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
                                cancellationNoticeDays: nil, cause: .airline, flightDate: .now, carrier: .ticket)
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
        XCTAssertEqual(now.addingTimeInterval(21 * 3600 + 9 * 60).span(from: now, in: wien), nb("21 h"))
        XCTAssertEqual(now.addingTimeInterval(3 * 3600 + 9 * 60).span(from: now, in: wien), nb("3 h 9 min"), "ohne führende Null")
        XCTAssertEqual(now.addingTimeInterval(3 * 3600).span(from: now, in: wien), nb("3 h"), "ohne „0 min“")
        XCTAssertEqual(now.addingTimeInterval(27 * 3600).span(from: now, in: wien), nb("27 h"))
        XCTAssertEqual(now.addingTimeInterval(3 * 86_400).span(from: now, in: wien), T("time.days", 3))
    }

    /// Markenzeichen, Runde 9: Die Bahn ist maßstäblich. Prüfwerte aus der Vorgabe; das Flugzeug rückt mit jeder Minute vor, nie zurück.
    func testRunwayIsToScale() {
        func track(_ rest: Double, _ stops: [Double], _ width: CGFloat = 353, _ look: RunwayLook = .wide) -> RunwayTrack {
            RunwayTrack(rest: rest, stops: stops, width: width, look: look)
        }
        XCTAssertEqual(track(30, [150, 40]).stops[0], 43, accuracy: 0.1)
        XCTAssertEqual(track(30, [150, 40]).stops[1], 229.3, accuracy: 0.1)
        XCTAssertEqual(track(30, [150, 40]).end, 317)
        for (rest, x) in [(180.0, 48.0), (45, 240.8), (30, 266.2), (0, 317)] {
            XCTAssertEqual(track(rest, [150, 40]).nose, CGFloat(x), accuracy: 0.1, "\(rest) min, große Bahn")
        }
        XCTAssertEqual(track(1200, [150, 40], 353, .line).stops[0], 106, accuracy: 0.1)
        XCTAssertEqual(track(1200, [150, 40], 353, .line).stops[1], 269.5, accuracy: 0.1)
        XCTAssertEqual(track(1200, [150, 40], 353, .line).nose, 26, "steht links, bis zum ersten Halt gepunktet")
        XCTAssertEqual(track(1200, [150, 40], 353, .line).dottedTo, 100)
        XCTAssertNil(track(1200, [], 353, .line).dottedTo)
        XCTAssertEqual(track(45, [150, 40], 335, .wideSmall).stops[0], 39, accuracy: 0.1)
        XCTAssertEqual(track(45, [150, 40], 335, .wideSmall).stops[1], 220.9, accuracy: 0.1)
        XCTAssertEqual(track(45, [150, 40], 335, .wideSmall).nose, 228.6, accuracy: 0.1)
        XCTAssertEqual(track(1200, [], 353, .line).nose, 76.5, accuracy: 0.1)
        XCTAssertEqual(track(45, []).nose, 247.8, accuracy: 0.1)
        // Die Mitte des Flugzeugs steht genau bei der Uhrzeit: um 6:05 links vom Boarding, um 6:10 darauf, um 6:20 nach einem Viertel des Wegs
        // zum Abflug; dort bleibt Abstand zur Schwelle.
        for (look, width) in [(RunwayLook.wide, 353.0), (.wide, 280), (.wideSmall, 335), (.wideSmall, 280)] as [(RunwayLook, CGFloat)] {
            func middle(_ rest: Double) -> CGFloat { track(rest, [150, 40], width, look).nose - look.plane / 2 }
            let boarding = track(45, [150, 40], width, look).stops[1]
            XCTAssertLessThan(middle(45), boarding)
            XCTAssertEqual(middle(40), boarding, accuracy: 0.01)
            XCTAssertEqual(middle(30), boarding + (middle(0) - boarding) / 4, accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(width - look.key - track(0, [150, 40], width, look).nose, 6)
        }
        for look in [RunwayLook.line, .wide, .wideSmall] {
            for width in [280.0, 335, 353, 362, 400] as [CGFloat] {
                for stops in [[], [40.0], [150.0], [150.0, 40.0], [45.0, 40.0], [1439.0, 1.0]] {
                    var last: CGFloat = 0
                    for minute in stride(from: 1500.0, through: 0, by: -1) {
                        let t = track(minute, stops, width, look)
                        let what = "Breite \(width), Halte \(stops), noch \(minute) min"
                        XCTAssertGreaterThanOrEqual(t.nose, last, what)
                        XCTAssertGreaterThanOrEqual(t.tail, 0, what)
                        XCTAssertLessThanOrEqual(t.nose, t.end + 0.001, what)
                        last = t.nose
                    }
                    let end = track(0, stops, width, look)
                    XCTAssertEqual(end.passed, stops.count)
                    // Gleich viele Minuten sind zwischen dem ersten Halt und dem Abflug gleich viel Breite.
                    if stops.count == 2, stops[0] > stops[1] {
                        let there = look.isWide ? end.end - look.plane / 2 : end.end
                        XCTAssertEqual((end.stops[1] - end.stops[0]) / (there - end.stops[0]), CGFloat((stops[0] - stops[1]) / stops[0]), accuracy: 0.001)
                    }
                }
            }
        }
        let now = Date()
        XCTAssertEqual(RouteTrace.enRoute(departure: now.addingTimeInterval(-600), arrival: now.addingTimeInterval(1800), now: now), 0.25, accuracy: 0.001)
        XCTAssertEqual(RouteTrace.enRoute(departure: now, arrival: now.addingTimeInterval(60), now: now.addingTimeInterval(90)), 1)
    }

    /// Versetzte Schwelle: Winkel ab 15 Minuten, mehr Verspätung sind mehr Winkel; pünktlich oder früher nie. Überrolltes verschwindet.
    func testDelayShowsAsChevrons() {
        func chevrons(_ late: Int, _ rest: Double = 300, _ look: RunwayLook = .wide) -> Int {
            RunwayTrack(rest: rest, stops: [150, 40], late: late, width: 353, look: look).chevrons
        }
        for late in [-60, 0, 14] { XCTAssertNil(RunwayTrack(rest: 45, stops: [], late: late, width: 353, look: .wide).planned) }
        XCTAssertEqual(chevrons(15), 1)
        XCTAssertEqual(chevrons(60), 7)
        XCTAssertGreaterThan(chevrons(120), chevrons(60))
        XCTAssertEqual(chevrons(60, 45), 5, "Boarding in 5 min: fünf Winkel wie im Entwurf")
        XCTAssertEqual(chevrons(60, 0), 0)
        XCTAssertGreaterThan(chevrons(60, 1200, .line), 0)
        // Mittelstriche: von der Schwelle her gezählt, keiner unter 6 pt.
        for from in stride(from: 40.0, through: 330, by: 3) as StrideThrough<CGFloat> {
            let dashes = RunwayDashes.of(from: from, to: 317)
            XCTAssertTrue(dashes.allSatisfy { $0.upperBound - $0.lowerBound >= 6 && $0.lowerBound >= from })
            if let first = dashes.first { XCTAssertEqual(first.upperBound, 317) }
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
        f.carrier = .ticket
        XCTAssertEqual(f.rights.verdict, .needsAirline, "Q9 flog selbst, ihr Sitz ist unbekannt")
        f.airlineInEU = true
        XCTAssertEqual(f.rights.verdict, .likely(amount: 600))
        var again = FlightDraft(flight: f)
        again.number = "UA 12"
        again.apply(to: f)
        XCTAssertNil(f.airlineInEU)
        XCTAssertNil(f.carrier, "neue Nummer: Wer fliegt, ist wieder offen")
        XCTAssertEqual(f.rights.verdict, .needsAirline)
        f.carrier = .ticket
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
        let c = Plan.Connection(airport: "FRA", gapMinutes: 110, plannedMinutes: 110, walkMinutes: 45)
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
        XCTAssertEqual(RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-20 * 3600), width: 353).stops.count, 2)
        // Wörter (100 breit) unter den Halten und die Abflugzeit rechts liegen nie übereinander, auch auf dem kleinen iPhone.
        let klein = RunwayTrack(day: TravelDay(f), now: f.departure.addingTimeInterval(-3 * 3600), width: 335)
        XCTAssertGreaterThan(klein.stops[1] - klein.stops[0], 62)
        XCTAssertGreaterThan(335 - klein.stops[1], 75)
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

    // O1, O3: Seit FM3 gibt es den Zähler auf dem Sperrbildschirm. Er sagt dort immer, dass es keine Live-Daten sind, und nach dem Abflug gibt es keinen mehr.
    func testLockScreenCountdownIsHonest() throws {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities") as? Bool, true)
        let plugins = Bundle.main.builtInPlugInsURL.flatMap { try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil) } ?? []
        XCTAssertEqual(plugins.filter { $0.pathExtension == "appex" }.count, 1, "nur der Zähler")
        let f = soon(2)
        let plan = try XCTUnwrap(LiveCountdown.plan(flights: [f]))
        XCTAssertEqual(plan.state.note, T("live.note"))
        XCTAssertEqual(plan.state.gateText, "", "ohne eingetragenes Gate steht keines da")
        XCTAssertNil(LiveCountdown.plan(flights: [f], now: f.departure.addingTimeInterval(1)), "nach dem Abflug kein neuer Zähler")
        // Auch ohne die App je wieder zu öffnen: iOS zeichnet zum Abflug neu, und dann steht dort kein Zähler und kein Boarding mehr.
        XCTAssertEqual(LiveCountdown.content(plan).staleDate, f.departure)
        XCTAssertEqual(plan.state.lines(isStale: false).first?.until, f.departure)
        XCTAssertEqual(plan.state.footer(isStale: false), T("live.note"))
        for lines in [plan.state.lines(isStale: true), plan.state.lines(isStale: false, now: f.departure)] {
            XCTAssertEqual(lines, [.init(text: plan.state.departureText, until: nil)], "nach dem Abflug kein 0:00")
        }
        XCTAssertEqual(plan.state.footer(isStale: true), T("live.over"))
        XCTAssertNotEqual(T("live.over"), "live.over")
    }

    /// Sprache fest auf Deutsch, danach wieder wie vorher.
    private func inGerman(_ check: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        try check()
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
        let w: CGFloat = 353
        func track(_ m: Int) -> DelayTrack { DelayTrack(minutes: m, width: w) }
        XCTAssertEqual(track(0).nose, 24)
        XCTAssertLessThanOrEqual(track(179).nose, track(179).key - 16)
        XCTAssertGreaterThanOrEqual(track(180).tail, track(180).key + 3.99)
        // Prüfwert aus dem Entwurf: 221 Minuten, Schwelle bei 70 %.
        XCTAssertEqual(track(221).key, 247.1, accuracy: 0.1)
        XCTAssertEqual(track(221).nose, 303.4, accuracy: 0.1)
        for m in stride(from: 0, through: 1500, by: 1) {
            let t = track(m)
            XCTAssertGreaterThanOrEqual(t.tail, 0)
            XCTAssertLessThanOrEqual(t.nose, w)
            XCTAssertGreaterThanOrEqual(t.nose, track(max(0, m - 1)).nose - (m == 258 ? 7 : 0.001), "\(m) Minuten")
            // Außer direkt um die Schwelle stimmt das Maß immer, auch bei sehr großer Verspätung.
            if m > 200 { XCTAssertEqual(t.nose / t.key, CGFloat(m) / 180, accuracy: 0.001) }
        }
        for minutes in [179, 180, 221] {
            let dep = Calendar.current.startOfDay(for: .now).addingTimeInterval(-86_400)
            let f = Flight(number: "EW 9581", origin: "PMI", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(8400))
            f.actualArrival = f.scheduledArrival.addingTimeInterval(TimeInterval(minutes) * 60)
            XCTAssertEqual(f.rights.amount > 0, track(minutes).tail > track(minutes).key, "\(minutes) Minuten")
        }
    }

    /// Logbuch: eine Runde um die Erde. Zahl, Bild und Text rechnen mit denselben ganzen Kilometern, auch genau an der Grenze.
    func testLogbookShowsOneLapAroundTheEarth() {
        for (km, number, share, left) in [(0.0, 1, 0.0, 40_075.0), (621, 1, 0.0155, 39_454), (27_275, 1, 0.6806, 12_800), (40_074, 1, 0.99998, 1),
                                          (40_074.4, 1, 0.99998, 1), (40_074.6, 2, 0, 40_075), (40_075, 2, 0, 40_075), (152_278, 4, 0.7998, 8_022)] {
            let lap = EarthLap(km: km)
            XCTAssertEqual(lap.number, number, "\(km) km")
            XCTAssertEqual(lap.share, share, accuracy: 0.0001, "\(km) km")
            XCTAssertEqual(lap.leftKm, left, accuracy: 0.001, "\(km) km")
            for width in [272.0, 327, 345, 392] as [CGFloat] {
                let course = EarthCourse(width: width), plane = course.plane(lap.share), box = course.arc.boundingRect
                XCTAssertEqual((plane.center.x - course.from.x) / (course.to.x - course.from.x), CGFloat(share), accuracy: 0.0001, "genau beim Anteil")
                XCTAssertGreaterThanOrEqual(plane.center.x - EarthCourse.plane / 2, EarthCourse.keys, "nie auf der Schwelle")
                XCTAssertLessThanOrEqual(plane.center.x + EarthCourse.plane / 2, width - EarthCourse.keys)
                XCTAssertGreaterThanOrEqual(min(box.minY, plane.center.y) - EarthCourse.plane / 2, 0)
                XCTAssertLessThanOrEqual(plane.center.y, course.ground)
                XCTAssertLessThan(abs(plane.degrees), 45, "ein flacher Bogen")
                let gap = course.gap(lap.share)
                XCTAssertTrue(gap.flown <= CGFloat(lap.share) && gap.ahead >= CGFloat(lap.share) && gap.ahead <= 1)
            }
        }
        inEveryLanguage { code in
            XCTAssertTrue(T("log.earth", 4).contains("4"), code)
            XCTAssertTrue(T("log.earthLeft", 8022.0.whole).contains(8022.0.whole), code)
            XCTAssertNotEqual(T("log.airlines.one"), "log.airlines.one", code)
        }
    }

    func testSubscriptionIsAlwaysCalledPlus() {
        XCTAssertFalse(AppRecipe.plusTexts.values.contains { $0.localizedCaseInsensitiveContains("premium") })
    }

    // Bezahlseite: Der Monatsbetrag kommt aus dem Jahrespreis.
    func testMonthlyAmountIsCalculated() {
        let config = AppRecipe.config.subscriptions
        XCTAssertEqual(Tarif.muster(config).first?.proMonat, (config.sampleYearlyPrice / 12).formatted(.currency(code: "EUR").locale(AppLang.locale)))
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
            (wien(23, 10, 50), .departure, T("next.in.departure", nb("20 h")), "06:50"),
            (wien(24, 1, 19), .departure, T("next.in.departure", nb("5 h 31 min")), "06:50"),
            (wien(24, 1, 20), .leave, T("next.in.leave", nb("3 h")), "04:20"),
            (wien(24, 3, 50), .leave, T("next.in.leave", nb("30 min")), "04:20"),
            (wien(24, 4, 19, second: 30), .leave, T("next.in.leave", nb("1 min")), "04:20"),
            (wien(24, 4, 20), .leave, T("next.now.leave"), "04:20"),
            (wien(24, 4, 20, second: 59), .leave, T("next.now.leave"), "04:20"),
            (wien(24, 4, 21), .boarding, T("next.in.boarding", nb("1 h 49 min")), "06:10"),
            (wien(24, 6, 5), .boarding, T("next.in.boarding", nb("5 min")), "06:10"),
            (wien(24, 6, 10), .boarding, T("next.now.boarding"), "06:10"),
            (wien(24, 6, 11), .departure, T("next.in.departure", nb("39 min")), "06:50"),
            (wien(24, 6, 20), .departure, T("next.in.departure", nb("30 min")), "06:50"),
            (wien(24, 6, 50), .departure, T("next.now.departure"), "06:50"),
            (wien(24, 6, 51), .arrival, T("next.in.arrival", nb("1 h 24 min")), "08:15"),
            (wien(24, 7, 32), .arrival, T("next.in.arrival", nb("43 min")), "08:15")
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
        XCTAssertTrue(FlightsView.detailParts(f, connected: false).contains(T("flights.arrivalOn", "09:25", f.arrival.shortDay(in: TimeZone(identifier: "Europe/Vienna")))))
        XCTAssertFalse(FlightsView.detailParts(f, connected: true).joined().contains("09:25"))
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
        XCTAssertEqual(RightsView.summary(f), T("rights.later", nb("12 min")))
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
        XCTAssertEqual(Eu261.delayRule(offen.rightsInput), .unclear, "noch offen, wer flog")
        offen.carrier = .ticket
        XCTAssertEqual(Eu261.delayRule(offen.rightsInput), .outside)
        // Wo die Bahn steht, gibt es ab drei Stunden immer Geld, sonst nie.
        for (from, to, number) in [("JFK", "LAX", "UA12"), ("VIE", "FRA", "OS111"), ("JFK", "FRA", "UA12"), ("JFK", "FRA", "LH401"), ("IST", "DXB", "TK1"), ("LHR", "JFK", "BA1")] {
            let f = gelandet(from, to, number, late: 200)
            for carrier in [nil, .ticket, .otherEU, .otherOutside] as [Eu261.Carrier?] {
                f.carrier = carrier
                XCTAssertEqual(f.delayOnRunway != nil, f.rights.amount > 0, "\(from)–\(to) \(number), \(carrier?.rawValue ?? "offen")")
            }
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
        // Start: um 6:55 noch am Boden, nicht „laut Plan unterwegs“. Das Boarding ist mitgerückt und kommt als Nächstes.
        let next = TravelDay(f).next(wien(24, 6, 55))
        XCTAssertEqual(next.kind, .boarding)
        XCTAssertEqual(next.at, wien(24, 9, 20))
        XCTAssertEqual(TravelDay(f).next(wien(24, 9, 30)).at, wien(24, 10, 0))
        XCTAssertTrue(FlightsView.detailParts(f, connected: true).contains(T("detail.planned", "06:50")), "dort steht auch, was geplant war")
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
        // Der Reisetag war falsch eingetragen: Der neue Abflug zieht mit (Q4), die Verspätung bleibt dieselbe.
        d.day = wien(27, 12, 0)
        d.apply(to: f)
        XCTAssertEqual(f.estimatedDeparture, wien(27, 10, 0))
        XCTAssertEqual(f.departureDelayMinutes, 190)
        XCTAssertEqual(f.arrival, wien(27, 11, 25))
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
        XCTAssertEqual(RightsCase.reducedKey(f.rightsInput.disruption), "rights.reducedDelay")
        XCTAssertEqual(RightsCase.reducedKey(.cancellation), "rights.reduced")
        XCTAssertEqual(RightsCase.reducedKey(.deniedBoarding), "rights.reduced")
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
        XCTAssertEqual(kurz.checks.first, Eu261.Check(key: "rights.check.delay", value: nb("12 min"), passed: false))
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
        XCTAssertNil(Moving.animation(.easeOut(duration: 0.6), reduced: true, shot: false))
        XCTAssertNotNil(Moving.animation(.easeOut(duration: 0.6), reduced: false, shot: false))
    }

    /// D5: Zwischen zwei Beschriftungen bleiben mindestens 12 pt, in jeder Sprache und auf jeder Breite; rechts schließt der Abflug ab.
    func testCaptionsKeepTheirDistance() {
        for width in [280.0, 335, 353, 400] as [CGFloat] {
            for look in [RunwayLook.line, .wide, .wideSmall] {
                let stops = RunwayTrack(rest: 200, stops: [150, 40], width: width, look: look).stops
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
        let ends = FlightsView.ends(f, now: dep.addingTimeInterval(1800))
        XCTAssertEqual([ends.from.code, ends.from.clock, ends.to.code], ["JFK", "18:40", "VIE"])
        // 30.12.2026 ist ein Mittwoch; der Punkt gehört im Deutschen dazu, gleich ob iOS ihn selbst schreibt.
        inGerman { XCTAssertEqual(FlightsView.ends(f, now: dep.addingTimeInterval(1800)).to.clock, "Mi.\u{00A0}09:25", "am Folgetag mit Wochentag") }
        // Seit Mitternacht in New York ist der Abflug gestern.
        XCTAssertTrue(FlightsView.ends(f, now: dep.addingTimeInterval(6 * 3600)).from.clock.hasSuffix("\u{00A0}18:40"))
        // Gelandet steht der Tag schon unter dem Titel.
        let after = FlightsView.ends(f, now: f.arrival.addingTimeInterval(900))
        XCTAssertEqual([after.from.clock, after.to.clock], ["18:40", "09:25"])
    }

    // MARK: Runde 8

    /// O12: Bei Abflug außerhalb und Ankunft in der EU entscheidet, wer flog. Ohne Antwort gibt es weder Zusage noch Absage, nirgends.
    func testTheOperatingAirlineDecides() {
        for number in ["LH401", "UA12"] {
            let f = gelandet("JFK", "FRA", number, late: 240)
            XCTAssertTrue(f.asksCarrier)
            XCTAssertEqual(f.rights.verdict, .needsAirline, number)
            XCTAssertEqual(f.rights.amount, 0)
            XCTAssertEqual(Eu261.delayRule(f.rightsInput), .unclear)
            XCTAssertNil(Eu261.delayRule(f.rightsInput).noteKey, "kein „gilt nicht“")
            XCTAssertNil(f.delayOnRunway, "keine Bahn, also auch kein Vorlesetext mit Geld")
            XCTAssertFalse(RightsView.counts(f))
            XCTAssertEqual(RightsView.openKey(f), "rights.airlineAsk")
            XCTAssertNil(Eu261.promise(f))
            XCTAssertEqual(FlightRightsRow.outlook(f), T("rights.carrierAsk"))
            f.carrier = .otherEU
            XCTAssertEqual(f.rights.amount, 600, number)
            XCTAssertEqual(f.delayOnRunway, 240)
            XCTAssertTrue(RightsView.counts(f))
            XCTAssertNil(RightsView.openKey(f))
            XCTAssertEqual(Eu261.promise(f)?.amount, 600)
            f.carrier = .otherOutside
            XCTAssertEqual(f.rights.verdict, .none, number)
            XCTAssertEqual(Eu261.delayRule(f.rightsInput), .outside)
            XCTAssertNil(f.delayOnRunway)
            XCTAssertFalse(RightsView.counts(f))
            XCTAssertEqual(FlightRightsRow.outlook(f), T("rights.outside"))
        }
        // Fliegt die Airline der Nummer selbst, gilt die Tabelle.
        let lh = gelandet("JFK", "FRA", "LH401", late: 240), ua = gelandet("JFK", "FRA", "UA12", late: 240)
        lh.carrier = .ticket
        ua.carrier = .ticket
        XCTAssertEqual(lh.rights.amount, 600)
        XCTAssertEqual(ua.rights.verdict, .none)
        // Wo die Antwort nichts ändert, wird nicht gefragt; ab der EU zählt sie nie.
        XCTAssertEqual(gelandet("JFK", "FRA", "LH401", late: 20).rights.verdict, .none)
        for carrier in [nil, .ticket, .otherEU, .otherOutside] as [Eu261.Carrier?] {
            let ab = gelandet("VIE", "JFK", "UA12", late: 300, cause: .airline)
            ab.carrier = carrier
            XCTAssertFalse(ab.asksCarrier)
            XCTAssertEqual(ab.rights.verdict, .likely(amount: 600))
        }
        XCTAssertNil(FlightRightsRow.outlook(gelandet("JFK", "LAX", "UA12", late: nil)))
    }

    /// O12: Daten der vorigen Fassung (ohne das neue Feld) öffnen sich ohne Verlust, die Frage ist dann offen.
    func testOldFlightsStayReadable() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("alt-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = ordner.appendingPathComponent("fluege.store")
        let ab = Date(timeIntervalSinceReferenceDate: 780_000_000)
        try autoreleasepool {
            let c = try ModelContainer(for: AlteFassung.Flight.self, configurations: ModelConfiguration(url: datei))
            let alt = AlteFassung.Flight()
            alt.number = "Q912"
            alt.origin = "JFK"
            alt.destination = "FRA"
            alt.scheduledDeparture = ab
            alt.scheduledArrival = ab.addingTimeInterval(440 * 60)
            alt.actualArrival = ab.addingTimeInterval(740 * 60)
            alt.airlineInEU = true
            alt.seat = "14A"
            c.mainContext.insert(alt)
            try c.mainContext.save()
        }
        let c = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(url: datei))
        let f = try XCTUnwrap(try c.mainContext.fetch(FetchDescriptor<Flight>()).first)
        XCTAssertEqual([f.number, f.origin, f.destination, f.seat], ["Q912", "JFK", "FRA", "14A"])
        XCTAssertEqual(f.arrivalDelayMinutes, 300)
        XCTAssertNil(f.carrier)
        XCTAssertEqual(f.rights.verdict, .needsAirline)
        // Die alte Antwort zum Sitz zählt weiter, sobald feststeht, dass diese Airline flog.
        f.carrier = .ticket
        XCTAssertEqual(f.rights.amount, 600)
    }

    /// O13: Mehr als eine Stunde vorverlegt zählt wie eine Annullierung, ohne dass die App Geld verspricht.
    func testMovedForwardIsNotCalledPunctual() {
        func vor(_ minutes: Int, _ from: String = "VIE", _ to: String = "LHR", _ number: String = "OS453") -> Flight {
            let f = gelandet(from, to, number, late: nil)
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(TimeInterval(-minutes * 60)))
            return f
        }
        let f = vor(95)
        XCTAssertEqual(f.rights.verdict, .movedForward)
        XCTAssertEqual(f.rights.amount, 0)
        XCTAssertFalse(f.rights.verdict.showsAmount)
        XCTAssertEqual(f.rights.checks.last, Eu261.Check(key: "rights.check.early", value: nb("1 h 35 min"), passed: true))
        XCTAssertNil(f.delayOnRunway)
        XCTAssertFalse(RightsView.counts(f))
        XCTAssertNil(RightsView.openKey(f))
        XCTAssertEqual(RightsView.summary(f), T("rights.earlier", nb("1 h 35 min")))
        XCTAssertEqual(FlightsView.planned(f), T("detail.planned", f.scheduledDeparture.clock(in: f.originAirport?.timeZone, unless: f.departure)), "was geplant war, steht auch hier")
        XCTAssertTrue(f.isRightsCase(now: f.departure.addingTimeInterval(-3600)))
        // Genau eine Stunde ist noch nicht „mehr als“.
        XCTAssertNotEqual(vor(60).rights.verdict, .movedForward)
        XCTAssertEqual(vor(61).rights.verdict, .movedForward)
        // Unwetter: kein Hinweis auf Geld. Außerhalb der EU auch nicht, und wer flog, entscheidet zuerst.
        f.cause = .extraordinary
        XCTAssertEqual(f.rights.verdict, .none)
        XCTAssertEqual(vor(95, "JFK", "LAX", "UA12").rights.verdict, .none)
        XCTAssertEqual(vor(95, "JFK", "FRA", "LH401").rights.verdict, .needsAirline)
        // Trotzdem drei Stunden zu spät am Ziel: Das rechnet wie jede Verspätung.
        let spaet = vor(95)
        spaet.actualArrival = spaet.scheduledArrival.addingTimeInterval(200 * 60)
        XCTAssertEqual(spaet.rights.amount, 250)
        // Als Annullierung eingetragen: mit dem früheren Flug geflogen bleibt es ohne Betrag, ohne Ersatzflug gilt die volle Stufe,
        // ab 14 Tagen Vorlauf nichts.
        let weg = vor(95)
        weg.disruption = .cancellation
        weg.cancellationNoticeDays = 3
        XCTAssertEqual(weg.rights.verdict, .needsReroute)
        weg.rerouted = true
        XCTAssertEqual(weg.rights.verdict, .movedForward)
        weg.rerouted = false
        XCTAssertEqual(weg.rights.amount, 250)
        weg.rerouted = true
        weg.cancellationNoticeDays = 14
        XCTAssertEqual(weg.rights.verdict, .none)
    }

    /// O14: Eine geschätzte Ankunft sieht nirgends fertig aus.
    func testEstimatedArrivalStaysAnOpenQuestion() {
        let f = gelandet("VIE", "FRA", "OS111", late: nil)
        for minutes in [100, 200] {
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(TimeInterval(minutes * 60)))
            XCTAssertTrue(f.arrivalIsEstimate)
            XCTAssertTrue(f.awaitsArrival)
            XCTAssertEqual(RightsView.openKey(f), "rights.addArrival", "\(minutes) Minuten geschätzt")
            XCTAssertFalse(RightsView.counts(f), "zählt nicht zur Summe")
        }
        f.setArrival(f.scheduledArrival.addingTimeInterval(200 * 60))
        XCTAssertNil(RightsView.openKey(f))
        XCTAssertTrue(RightsView.counts(f))
        // Wo die Verordnung nicht gilt, fragt niemand nach der Ankunft.
        let usa = gelandet("JFK", "LAX", "UA12", late: nil)
        usa.setNewDeparture(usa.scheduledDeparture.addingTimeInterval(100 * 60))
        XCTAssertFalse(usa.awaitsArrival)
        XCTAssertNil(RightsView.openKey(usa))
    }

    /// OS 111 Wien–Frankfurt und LH 400 Frankfurt–New York mit 110 Minuten Umstieg; `night`: der Anschluss geht kurz vor Mitternacht.
    private func reise(night: Bool = false) -> (Flight, Flight) {
        let ab = night ? wien(24, 20, 35) : wien(24, 6, 50)
        let a = Flight(number: "OS111", origin: "VIE", destination: "FRA", scheduledDeparture: ab, scheduledArrival: ab.addingTimeInterval(85 * 60))
        let b = Flight(number: "LH400", origin: "FRA", destination: "JFK", scheduledDeparture: ab.addingTimeInterval(195 * 60), scheduledArrival: ab.addingTimeInterval(725 * 60))
        return (a, b)
    }

    /// O15, D1: Wie viel fehlt, stimmt auf die Minute, und ein verpasster Umstieg bleibt stehen, auch über Mitternacht und zwischen zwei Zeitzonen.
    func testMissedConnectionStaysAndCountsTheMissingMinutes() throws {
        for night in [false, true] {
            for (late, gap, short, gone) in [(0, 110, 0, false), (45, 65, 0, false), (46, 64, 1, false), (60, 50, 15, false), (110, 0, 65, true), (240, -130, 195, true), (600, -490, 555, true)] {
                let (a, b) = reise(night: night)
                a.setNewDeparture(a.scheduledDeparture.addingTimeInterval(TimeInterval(late * 60)))
                let c = try XCTUnwrap(Plan.connection(from: a, to: b), "\(late) Minuten später")
                XCTAssertEqual(c.gapMinutes, gap)
                XCTAssertEqual(c.needMinutes, 65)
                XCTAssertEqual(c.shortMinutes, short)
                XCTAssertEqual(c.buffer == .gone, gone)
                XCTAssertEqual(c.buffer.isAlarm, short > 0)
            }
        }
        // Zwei Zeitzonen: New York–Wien, dann Wien–Frankfurt. Der Anschluss geht 10:35, die Verspätung bringt die Ankunft auf 12:25.
        var ny = Calendar(identifier: .gregorian)
        ny.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let ab = try XCTUnwrap(ny.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 18, minute: 40)))
        let a = Flight(number: "OS88", origin: "JFK", destination: "VIE", scheduledDeparture: ab, scheduledArrival: ab.addingTimeInterval(525 * 60))
        let b = Flight(number: "OS121", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 10, 35), scheduledArrival: wien(24, 12, 5))
        XCTAssertEqual(Plan.connection(from: a, to: b)?.gapMinutes, 70)
        XCTAssertEqual(Plan.connection(from: a, to: b)?.shortMinutes, 0)
        a.setNewDeparture(ab.addingTimeInterval(20 * 60))
        XCTAssertEqual(Plan.connection(from: a, to: b)?.shortMinutes, 15)
        a.setNewDeparture(ab.addingTimeInterval(180 * 60))
        let weg = try XCTUnwrap(Plan.connection(from: a, to: b))
        XCTAssertEqual(weg.buffer, .gone)
        XCTAssertEqual(weg.gapMinutes, -110)
        // Der Tag steht nur dabei, wenn die Ankunft auf einen anderen fällt als der Abflug des Anschlusses.
        let tz = TimeZone(identifier: "Europe/Vienna")
        XCTAssertEqual(ConnectionStrip.arrivalLabel(a, next: b.departure, in: tz), T("conn.estimated"), "aus dem neuen Abflug geschätzt")
        func an(_ date: Date) -> Flight {
            let f = Flight(number: "OS111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 20, 0), scheduledArrival: wien(24, 21, 25))
            f.actualArrival = date
            return f
        }
        XCTAssertEqual(ConnectionStrip.arrivalLabel(an(wien(25, 0, 40)), next: wien(24, 23, 50), in: tz), T("conn.arrive") + " " + wien(25, 0, 40).shortDay(in: tz))
        XCTAssertEqual(ConnectionStrip.arrivalLabel(an(wien(24, 23, 0)), next: wien(25, 0, 50), in: tz), T("conn.arrive"), "ein Umstieg über Mitternacht, der klappt")
        // Zwei Flüge, die schon nach Plan nicht zusammengehören, sind weiter kein Umstieg.
        let (frueh, _) = reise()
        let gestern = Flight(number: "LH1", origin: "FRA", destination: "HAM", scheduledDeparture: wien(23, 9, 0), scheduledArrival: wien(23, 10, 0))
        XCTAssertNil(Plan.connection(from: frueh, to: gestern))
    }

    /// D1: Der Strich sitzt im Maßstab (50 von 65 Minuten); vom fehlenden Rest bleibt immer etwas zu sehen.
    func testShortRunwayIsToScale() {
        func cut(_ gap: Int) -> CGFloat { ConnectionStrip.cut(Plan.Connection(airport: "FRA", gapMinutes: gap, plannedMinutes: 110, walkMinutes: 45), width: 353) }
        XCTAssertEqual(cut(50), 353 * 50 / 65, accuracy: 0.01)
        XCTAssertEqual(cut(64), 335)
        XCTAssertEqual(cut(0), 0)
        XCTAssertEqual(cut(-130), 0)
    }

    /// O16: Was im Blatt steht, geht beim Wegwischen nicht verloren, und Unsinn wird nicht übernommen.
    func testArrivalFromTheSheet() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.setArrival(wien(24, 8, 25))
        XCTAssertEqual(f.actualArrival, wien(24, 8, 25))
        XCTAssertEqual(f.disruption, .none)
        f.setArrival(wien(24, 11, 30))
        XCTAssertEqual(f.disruption, .delay)
        // Vor dem Abflug, auch vor dem neuen, ist niemand angekommen.
        f.setArrival(wien(24, 6, 50))
        XCTAssertNil(f.actualArrival)
        f.setNewDeparture(wien(24, 9, 0))
        f.setArrival(wien(24, 8, 15))
        XCTAssertNil(f.actualArrival)
        XCTAssertEqual(f.arrival, wien(24, 10, 25), "dann gilt weiter die geschätzte")
        f.setArrival(nil)
        XCTAssertNil(f.actualArrival)
        // Annulliert: Der Ersatzflug darf früher gelandet sein, und dass es ihn gab, ist damit gesagt.
        let weg = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        weg.disruption = .cancellation
        weg.setArrival(wien(23, 21, 0))
        XCTAssertEqual(weg.actualArrival, wien(23, 21, 0))
        XCTAssertEqual(weg.rerouted, true)
        // „Strecke und Zeiten“: Wischen sperrt, sobald etwas getippt oder gescannt ist.
        let d = FlightDraft(number: "OS 111", day: wien(24, 12, 0))
        XCTAssertFalse(ManualFlightView.holdsInput(d, opened: d))
        var getippt = d
        getippt.depText = "06"
        XCTAssertTrue(ManualFlightView.holdsInput(getippt, opened: d))
        var gescannt = d
        gescannt.fromPass = true
        XCTAssertTrue(ManualFlightView.holdsInput(gescannt, opened: gescannt))
    }

    /// D2, O16: Losfahren und Boarding rücken mit dem neuen Abflug mit und wieder zurück; am Rad drehen addiert nichts auf.
    func testDayMovesWithTheNewDeparture() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.leaveAt = wien(24, 4, 20)
        f.boardingAt = wien(24, 6, 10)
        let vorher = f.dayBase(now: wien(24, 3, 0))
        for minute in [51, 55, 40, 50] { f.setNewDeparture(wien(24, 7, minute), from: vorher) }
        XCTAssertEqual([f.leaveAt, f.boardingAt, f.arrival], [wien(24, 5, 20), wien(24, 7, 10), wien(24, 9, 15)])
        XCTAssertNil(FlightEditView.offRunway(f))
        f.setNewDeparture(nil, from: vorher)
        XCTAssertEqual([f.leaveAt, f.boardingAt, f.arrival], [wien(24, 4, 20), wien(24, 6, 10), wien(24, 8, 15)])
        // Schon unterwegs: Losfahren bleibt stehen, das Boarding rückt.
        f.setNewDeparture(wien(24, 9, 50), from: f.dayBase(now: wien(24, 5, 30)))
        XCTAssertEqual([f.leaveAt, f.boardingAt], [wien(24, 4, 20), wien(24, 9, 10)])
        XCTAssertEqual(TravelDay(f).next(wien(24, 5, 31)).at, wien(24, 9, 10), "nicht noch einmal „Los“")
        // Eine Zeit nach dem Abflug wird im Blatt genannt statt still vom Start zu verschwinden.
        f.setNewDeparture(nil, from: f.dayBase(now: wien(24, 9, 30)))
        XCTAssertEqual(f.boardingAt, wien(24, 9, 10))
        XCTAssertEqual(FlightEditView.offRunway(f), T("edit.boarding"))
    }

    /// O17: Der Grund für Datei-Zeitstempel ist angegeben; gesammelt wird nichts.
    func testPrivacyManifestIsComplete() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let liste = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: Any])
        XCTAssertEqual(liste["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((liste["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        let zugriffe = try XCTUnwrap(liste["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let zeit = zugriffe.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(zeit?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    /// O18: Nach „Alle Daten löschen“ steht kein Schlüssel der App mehr da, außer dem, der mit Absicht bleibt.
    func testDeleteAllLeavesNoKeyBehind() throws {
        let suite = "test.alles.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        for key in Prefs.erased + Prefs.kept { store.set("x", forKey: key) }
        let container = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        ProfileView.erase(container.mainContext, defaults: store)
        XCTAssertEqual(Set((store.persistentDomain(forName: suite) ?? [:]).keys), Set(Prefs.kept))
        // Was die laufende App wirklich abgelegt hat, muss in einer der beiden Listen stehen.
        let bekannt = Set(Prefs.erased + Prefs.kept)
        let eigene = (UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:]).keys
            .filter { $0.hasPrefix("flug.") || $0.hasPrefix("core.") || $0.hasPrefix("app.") }
        XCTAssertEqual(eigene.filter { !bekannt.contains($0) }, [])
    }

    /// D3, D4: Ohne EU-Bezug keine Entfernung; Angaben brechen nur zwischen zwei Teilen um, nie mit einem Punkt am Ende.
    func testOnlyWhatMattersAndNoLooseDots() {
        XCTAssertEqual(gelandet("JFK", "LAX", "UA12", late: 240).rights.checks.map(\.key), ["rights.check.arriveEU"])
        XCTAssertTrue(gelandet("VIE", "LIS", "TP1271", late: 12).rights.checks.contains { $0.key == "rights.check.distance" })
        let parts = ["OS 111", "1 h 25 min", "621 km", "A320"]
        let breaks = DotText.breaks(parts)
        XCTAssertEqual(breaks.first, ["OS 111 · 1 h 25 min · 621 km · A320"])
        XCTAssertEqual(breaks[1], ["OS 111 · 1 h 25 min · 621 km", "A320"], "die erste Zeile so voll wie möglich")
        XCTAssertEqual(breaks.last, parts)
        for lines in breaks {
            XCTAssertEqual(lines.flatMap { $0.components(separatedBy: " · ") }, parts, "nichts fehlt")
            XCTAssertTrue(lines.allSatisfy { !$0.hasSuffix("·") && !$0.hasPrefix("·") })
        }
        XCTAssertEqual(DotText.breaks(["OS 111", "1 h 25 min"]).last, ["OS 111", "1 h 25 min"])
        XCTAssertEqual(DotText(["", "a", ""]).parts, ["a"])
    }

    // MARK: Runde 9

    /// Führt `body` in jeder Sprache der App aus und stellt danach die Wahl wieder her.
    private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try body(code)
        }
    }

    /// P1: Ankunft in Großbritannien von außerhalb. Der Hinweis nennt immer, wer geflogen sein muss, und verspricht nichts.
    func testBritishArrivalNamesItsCondition() {
        for number in ["AA100", "DL1", "Q912"] {
            let f = gelandet("JFK", "LHR", number, late: 300)
            let c = RightsCase.make(f)
            XCTAssertEqual(f.rights.verdict, .ukRules, number)
            XCTAssertEqual([c.title, c.note], [T("rights.head.uk"), T("rights.ukTextTo")])
            XCTAssertEqual(c.amount, 0)
            XCTAssertNil(c.action)
            XCTAssertFalse(RightsView.counts(f))
            XCTAssertNil(f.delayOnRunway)
            XCTAssertEqual(c.lines, [.fact(T("detail.arrival"), T("rights.later", nb("5 h"))), .check(T("rights.check.arriveEU"), false)])
            XCTAssertEqual(RightsCase.make(gelandet("JFK", "LHR", number, late: 60)).title, T("rights.head.none"))
        }
        XCTAssertEqual(RightsCase.make(gelandet("LHR", "JFK", "BA1", late: 300)).note, T("rights.ukText"), "ab dort zählt keine Airline")
    }

    /// Reise mit einem Umstieg von `gap` Minuten laut Plan.
    private func umstieg(_ gap: Int, late: Int = 0) -> (Flight, Flight) {
        let a = Flight(number: "LH2323", origin: "VIE", destination: "MUC", scheduledDeparture: wien(24, 6, 55), scheduledArrival: wien(24, 8, 0))
        let b = Flight(number: "LH1816", origin: "MUC", destination: "BCN", scheduledDeparture: wien(24, 8, 0).addingTimeInterval(TimeInterval(gap * 60)),
                       scheduledArrival: wien(24, 11, 0))
        if late != 0 { a.setNewDeparture(a.scheduledDeparture.addingTimeInterval(TimeInterval(late * 60))) }
        return (a, b)
    }

    /// P2: Planmäßig 45 Minuten sind kein Alarm: kein Rot auf dem Bildschirm, kein „zu wenig“ im Vorlesetext, in keiner Sprache.
    func testPlannedShortConnectionIsNoAlarm() throws {
        let (a, b) = umstieg(45)
        let c = try XCTUnwrap(Plan.connection(from: a, to: b))
        XCTAssertEqual(c.buffer, .planned)
        XCTAssertFalse(c.buffer.isAlarm)
        XCTAssertNil(HeadLine.connection(a, c))
        let now = wien(23, 10, 55)
        XCTAssertEqual(HeadLine.of(a, link: c, flights: [a, b], now: now).tone, .plain)
        try inEveryLanguage { code in
            let said = ConnectionStrip.spoken(c, title: T("conn.title", "MUC"), arrival: T("conn.arrive") + " 08:00", departure: T("detail.departure") + " 08:45",
                                              assumption: T("conn.plannedOK") + " " + T("conn.assume", c.walkMinutes, Plan.gateCloseMinutes))
            XCTAssertTrue(said.contains(T("conn.planned")), code)
            XCTAssertTrue(said.contains(T("conn.plannedOK")), code)
            for alarm in [T("conn.short", nb("20 min")), T("state.gone"), T("state.tight")] {
                XCTAssertFalse(said.localizedCaseInsensitiveContains(alarm), "\(code): \(alarm)")
            }
            // Die 65 Minuten sind überall als Annahme benannt, nirgends als Vorschrift.
            for key in ["conn.after", "conn.shortFor"] {
                XCTAssertFalse(T(key, 65).localizedCaseInsensitiveContains("minimum") || T(key, 65).localizedCaseInsensitiveContains("mindest"), "\(code) \(key)")
            }
        }
        // Erst eine Verspätung macht daraus Rot, und erst dann.
        let (spaet, danach) = umstieg(45, late: 15)
        XCTAssertEqual(Plan.connection(from: spaet, to: danach)?.buffer, .short)
        XCTAssertEqual(HeadLine.of(spaet, link: Plan.connection(from: spaet, to: danach), flights: [], now: now),
                       HeadLine(day: T("flights.tomorrow"), text: T("flights.delayed", nb("15 min"))), "rot steht es beim Umstieg, nicht noch einmal oben")
        let (weg, fort) = umstieg(45, late: 45)
        XCTAssertEqual(Plan.connection(from: weg, to: fort)?.buffer, .gone)
        // Reserve: ab 30 Minuten gut, darunter knapp, und knapp laut Plan bleibt ohne Farbe in der Unterzeile.
        XCTAssertEqual(Plan.connection(from: umstieg(95).0, to: umstieg(95).1)?.buffer, .good)
        let (k, l) = umstieg(94)
        XCTAssertEqual(Plan.connection(from: k, to: l)?.buffer, .tight)
        XCTAssertNil(HeadLine.connection(k, Plan.connection(from: k, to: l)))
        let (m, n) = umstieg(110, late: 35)
        XCTAssertEqual(HeadLine.connection(m, Plan.connection(from: m, to: n))?.tone, .caution, "eigene Farbe zwischen gut und zu kurz")
    }

    /// Unterzeile: genau ein Fall, der erste zutreffende.
    func testHeadLineSaysOneThing() {
        let now = wien(24, 6, 5)
        func line(_ late: Int, _ flights: ((Flight, Flight)) -> [Flight] = { [$0.0, $0.1] }) -> HeadLine {
            let (a, b) = reise()
            if late != 0 { a.setNewDeparture(a.scheduledDeparture.addingTimeInterval(TimeInterval(late * 60))) }
            return HeadLine.of(a, link: Plan.connection(from: a, to: b), flights: flights((a, b)), now: now)
        }
        let wienHier = Airports.find("VIE")?.city ?? ""
        XCTAssertEqual(line(0), HeadLine(text: T("hero.today", wienHier), date: wien(24, 6, 50).shortDay(in: TimeZone(identifier: "Europe/Vienna"))))
        XCTAssertEqual(line(15), HeadLine(text: T("hero.today", wienHier), flag: T("flights.delayed", nb("15 min")), tone: .strong))
        XCTAssertEqual(line(-35).flag, T("flights.earlier", nb("35 min")))
        XCTAssertEqual([line(35).flag, line(60).flag, line(240).flag], [T("state.tight"), "", ""])
        XCTAssertEqual([line(35).tone, line(60).tone, line(240).tone], [.caution, .plain, .plain], "Rot nur einmal, beim Umstieg")
        XCTAssertEqual(line(240).text, T("flights.delayed", nb("4 h")))
        XCTAssertEqual([line(0).day, line(240).day], ["", T("flights.today")], "bei größter Schrift eine Zeile mit der Verspätung")
        // Am Umsteigeort: laut Plan gelandet, bis die echte Ankunft eingetragen ist.
        let (a, b) = reise()
        XCTAssertEqual(HeadLine.of(b, link: nil, flights: [a, b], now: wien(24, 8, 20)).text, T("flights.connecting", b.originAirport?.city ?? ""))
        a.setArrival(wien(24, 8, 18))
        XCTAssertEqual(HeadLine.of(b, link: nil, flights: [a, b], now: wien(24, 8, 20)).text, T("hero.today", b.originAirport?.city ?? ""))
    }

    /// Im Fall steht nur die Stadt, auf dem Start auch der Flughafen, in jeder Sprache.
    func testRouteNamesTheTownWhereTheAirportIsKnown() {
        let f = Flight(number: "LH401", origin: "JFK", destination: "LHR", scheduledDeparture: wien(24, 6, 0), scheduledArrival: wien(24, 14, 0))
        XCTAssertTrue(f.route.contains(" JFK") && f.route.hasSuffix(" Heathrow"))
        XCTAssertFalse(f.townRoute.contains("JFK") || f.townRoute.contains("Heathrow"))
        XCTAssertTrue(f.townRoute.contains(" → "))
        XCTAssertEqual(CityNames.byCode["JFK"]?.town(in: "de"), "New York")
        XCTAssertEqual(CityNames.byCode["LHR"]?.town(in: "fr"), "Londres")
    }

    /// Der Start hat genau ein Thema: annulliert, gelandet, der nächste Flug oder nichts.
    func testStartHasOneSubject() {
        func name(_ page: StartPage) -> String {
            switch page {
            case .empty: return "leer"
            case .cancelled(let f): return "annulliert " + f.number
            case .landed(let f): return "gelandet " + f.number
            case .stranded(let f, let next): return "gestrandet " + f.number + " vor " + next.number
            case .next(let f): return "nächster " + f.number
            }
        }
        let (a, b) = reise()
        XCTAssertEqual(name(StartPage.of([], now: wien(24, 5, 0))), "leer")
        XCTAssertEqual(name(StartPage.of([b, a], now: wien(24, 5, 0))), "nächster OS111")
        // Annulliert ist der nächste: eigene Seite bis zur geplanten Ankunft, danach der Anschluss.
        a.disruption = .cancellation
        XCTAssertEqual(name(StartPage.of([a, b], now: wien(24, 5, 10))), "annulliert OS111")
        XCTAssertEqual(name(StartPage.of([a, b], now: wien(24, 8, 15))), "nächster LH400")
        // Fliegt vorher noch ein anderer, bleibt dessen Seite. Mit eingetragenem Ersatzflug zählt dieser.
        let davor = Flight(number: "OS1", origin: "GRZ", destination: "VIE", scheduledDeparture: wien(24, 5, 30), scheduledArrival: wien(24, 6, 10))
        XCTAssertEqual(name(StartPage.of([a, b, davor], now: wien(24, 5, 10))), "nächster OS1")
        let ersatz = Flight(number: "OS113", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 7, 30), scheduledArrival: wien(24, 8, 55))
        XCTAssertEqual(name(StartPage.of([a, b, ersatz], now: wien(24, 5, 10))), "nächster OS113")
        // Vier Stunden verspätet, der Anschluss geht vorher: Das Thema bleibt der Flug, auf den man wartet, bis er gelandet ist.
        let (spaet, weg) = reise()
        spaet.setNewDeparture(spaet.scheduledDeparture.addingTimeInterval(240 * 60))
        XCTAssertGreaterThan(spaet.departure, weg.departure)
        XCTAssertEqual(name(StartPage.of([weg, spaet], now: wien(24, 9, 0))), "nächster OS111")
        XCTAssertEqual(name(StartPage.of([weg, spaet], now: wien(24, 10, 30))), "nächster OS111")
        // Am Ziel: höchstens zwölf Stunden, nicht wenn bald ein anderer Flug kommt, nicht mehr nach der Eingabe.
        let ziel = reise().0
        XCTAssertEqual(name(StartPage.of([ziel], now: wien(24, 8, 15))), "gelandet OS111")
        XCTAssertEqual(name(StartPage.of([ziel, b], now: wien(24, 8, 20))), "nächster LH400")
        XCTAssertEqual(name(StartPage.of([ziel], now: wien(24, 20, 16))), "leer")
        ziel.setArrival(wien(24, 8, 25))
        XCTAssertEqual(name(StartPage.of([ziel], now: wien(24, 8, 30))), "leer")
    }

    /// Annullierter Zubringer: Der Anschluss ist gefährdet, nur er, und nur bis ein anderer Flug rechtzeitig dort landet.
    func testCancelledFeederPutsTheConnectionAtRisk() {
        let (a, b) = reise()
        let spaeter = Flight(number: "OS88", origin: "JFK", destination: "VIE", scheduledDeparture: wien(29, 18, 40), scheduledArrival: wien(30, 9, 25))
        XCTAssertNil(Plan.risk(for: b, in: [a, b, spaeter]))
        a.disruption = .cancellation
        XCTAssertEqual(Plan.risk(for: b, in: [a, b, spaeter])?.number, "OS111")
        XCTAssertNil(Plan.risk(for: spaeter, in: [a, b, spaeter]))
        XCTAssertEqual(HeadLine.of(b, link: nil, flights: [a, b], now: wien(24, 9, 0)).flag, T("state.risk"))
        XCTAssertEqual(FlightDetailView.mark(b, flights: [a, b], now: wien(24, 5, 0)).text, T("state.risk"))
        let ersatz = Flight(number: "OS113", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 7, 30), scheduledArrival: wien(24, 8, 55))
        XCTAssertNil(Plan.risk(for: b, in: [a, b, ersatz]))
        // Der Anschluss selbst oder ein Beispiel ist nie gefährdet.
        b.disruption = .cancellation
        XCTAssertNil(Plan.risk(for: b, in: [a, b]))
    }

    /// „Nächste Schritte“: Der Text ist eine Bitte, keine Zusage; ohne Buchungscode endet er davor. Darunter steht immer, was die App nicht weiß.
    func testNextStepsLetter() throws {
        let (a, b) = reise()
        try inEveryLanguage { code in
            for reason in [NextSteps.Reason.gone, .short, .cancelled] {
                a.bookingCode = ""
                b.bookingCode = ""
                let short = NextSteps.letter(reason, first: a, next: b)
                XCTAssertFalse(short.contains("\u{1}"), code)
                XCTAssertTrue(short.hasSuffix(".") && short.contains("OS 111") && short.contains("LH 400"), "\(code): \(short)")
                b.bookingCode = "K7Q2MX"
                let long = NextSteps.letter(reason, first: a, next: b)
                XCTAssertTrue(long.hasSuffix("K7Q2MX"), code)
                XCTAssertTrue(long.hasPrefix(short), "\(code): sonst derselbe Text")
                XCTAssertFalse(NextSteps.note(reason, first: a, next: b).isEmpty)
            }
        }
    }

    /// P3: Auch wenn offen ist, wer flog, und bei möglicher britischer Regelung ist eine geschätzte Ankunft keine Antwort.
    func testEstimateIsAskedForEverywhereItMatters() {
        for (from, to, number) in [("JFK", "FRA", "LH401"), ("LHR", "JFK", "BA1"), ("JFK", "LHR", "AA100")] {
            let f = gelandet(from, to, number, late: nil)
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(100 * 60))
            XCTAssertTrue(f.awaitsArrival, number)
            XCTAssertEqual(RightsView.openKey(f), "rights.addArrival", number)
            let c = RightsCase.make(f)
            XCTAssertEqual([c.title, c.note], [T("rights.head.arrival"), T("rights.estimate", nb("1 h 40 min"))])
            XCTAssertEqual(c.action, .enterArrival)
            XCTAssertEqual(c.amount, 0)
        }
        // Erst die Ankunft, danach wer flog.
        let f = gelandet("JFK", "FRA", "LH401", late: nil)
        XCTAssertTrue(RightsCase.make(f).lines.contains(.fact(T("rights.carrierQuestion"), T("rights.later.step"))))
        f.setArrival(f.scheduledArrival.addingTimeInterval(250 * 60))
        XCTAssertEqual(RightsCase.make(f).question, .carrier)
    }

    /// P5: Wer den Reisetag berichtigt, bekommt keine 24 Stunden Verspätung geschenkt; die Uhrzeit der Ankunft bleibt.
    func testArrivalMovesWithTheTravelDay() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.setArrival(wien(24, 8, 40))
        var d = FlightDraft(flight: f)
        d.day = wien(23, 12, 0)
        d.apply(to: f)
        XCTAssertEqual(f.actualArrival, wien(23, 8, 40))
        XCTAssertEqual(f.arrivalDelayMinutes, 25)
        XCTAssertEqual(f.rights.amount, 0)
        // Eine berichtigte Uhrzeit ändert nicht, wann jemand ankam.
        d = FlightDraft(flight: f)
        d.arrText = "08:20"
        d.apply(to: f)
        XCTAssertEqual(f.actualArrival, wien(23, 8, 40))
        XCTAssertEqual(f.arrivalDelayMinutes, 20)
    }

    /// P6: „Was ist passiert?“ nur, solange nichts gewählt ist.
    func testMovedForwardAsksOnlyOnce() {
        let f = gelandet("VIE", "LHR", "OS453", late: nil)
        f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(-95 * 60))
        XCTAssertEqual(RightsCase.make(f).action, .whatHappened)
        f.disruption = .cancellation
        f.rerouted = true
        f.cancellationNoticeDays = 3
        XCTAssertEqual(f.rights.verdict, .movedForward)
        XCTAssertNil(RightsCase.make(f).action, "sonst führt der Knopf im Kreis")
    }

    /// P7, Runde 10: Kam der erste Flug zu spät für den Anschluss, fragt sein Fall zuerst nach der Buchung, statt auf den letzten Flug zu verweisen.
    /// „Getrennt“ rechnet ihn wie bisher für sich allein; ohne verpassten Anschluss fragt niemand.
    func testMissedConnectionAsksForTheBooking() {
        func fall(_ late: Int, together: Bool?) -> RightsCase {
            let (a, b) = reise()
            a.setArrival(a.scheduledArrival.addingTimeInterval(TimeInterval(late * 60)))
            b.bookedTogether = together
            return RightsCase.make(Claim.of(a, in: [a, b]), now: wien(24, 20, 0))
        }
        for late in [60, 200] {
            XCTAssertEqual(fall(late, together: nil).question, .booking)
            XCTAssertEqual(fall(late, together: nil).amount, 0)
            XCTAssertNotEqual(fall(late, together: nil).title, T("rights.head.none"))
        }
        let kurz = fall(60, together: false)
        XCTAssertEqual([kurz.title, kurz.note], [T("rights.head.none"), T("rights.alone")])
        XCTAssertTrue(kurz.lines.contains(.booking), "die Antwort bleibt änderbar")
        let lang = fall(200, together: false)
        XCTAssertEqual(lang.amount, 250)
        XCTAssertEqual(lang.action, .letter)
        XCTAssertNil(fall(20, together: nil).question, "das reicht noch")
        XCTAssertEqual(fall(20, together: nil).note, T("rights.fromThree"))
    }

    /// Kein Betrag, solange eine entscheidende Frage offen ist; mit Betrag steht die Bedingung direkt dabei, auch nach dem Fordern.
    func testAmountAlwaysCarriesItsCondition() {
        let f = gelandet("PMI", "VIE", "EW9581", late: 221)
        var c = RightsCase.make(f)
        XCTAssertEqual([c.title, c.note], [T("rights.head.cause"), T("rights.perPersonDepends")])
        XCTAssertEqual(c.amount, 250)
        XCTAssertEqual(c.lines.first, .cause)
        XCTAssertEqual(c.lines[1], .deadline, "Frist gleich nach den Menüs")
        f.markClaimed(letterCopied: false)
        c = RightsCase.make(f)
        XCTAssertEqual(c.note, T("rights.perPersonDepends"), "der Grund ist weiter unbekannt")
        XCTAssertNil(c.action)
        f.cause = .airline
        XCTAssertEqual(RightsCase.make(f).note, T("rights.perPerson"))
        for (from, to, number, late) in [("JFK", "FRA", "LH401", 240), ("AYT", "VIE", "Q9171", 245), ("VIE", "XQZ", "OS1", 240)] {
            let offen = gelandet(from, to, number, late: late)
            if number == "Q9171" { offen.carrier = .ticket }
            XCTAssertEqual(RightsCase.make(offen).amount, 0, number)
        }
        let sitz = gelandet("AYT", "VIE", "Q9171", late: 245)
        sitz.carrier = .ticket
        XCTAssertEqual(RightsCase.make(sitz).question, .seat)
        sitz.airlineInEU = true
        XCTAssertNil(RightsCase.make(sitz).question)
        XCTAssertEqual(Array(RightsCase.make(sitz).lines.prefix(2)), [.carrier, .seat], "beide Antworten bleiben änderbar")
        let weg = gelandet("VIE", "BER", "OS205", late: nil)
        weg.disruption = .cancellation
        XCTAssertEqual(RightsCase.make(weg).question, .notice, "erst, wie lange vorher")
        weg.cancellationNoticeDays = 2
        XCTAssertEqual(RightsCase.make(weg).question, .rerouted)
        weg.rerouted = true
        weg.actualArrival = weg.scheduledArrival.addingTimeInterval(70 * 60)
        XCTAssertEqual(RightsCase.make(weg).question, .rerouteDeparture)
        weg.rerouteEarlierMinutes = 0
        XCTAssertNil(RightsCase.make(weg).question)
        XCTAssertEqual(RightsCase.make(weg).amount, 0)
        XCTAssertTrue(RightsCase.make(weg).lines.contains(.rerouteDeparture), "die Antwort bleibt änderbar")
    }

    /// Antwortdatum nur, wenn das Schreiben kopiert und danach markiert wurde; 14 Tage wie im Text.
    func testReplyDateOnlyWithTheCopiedLetter() {
        let f = gelandet("PMI", "VIE", "EW9581", late: 221)
        let heute = wien(14, 15, 30)
        f.markClaimed(letterCopied: false, now: heute)
        XCTAssertNil(f.replyBy)
        XCTAssertEqual(RightsCase.make(f, now: heute).reply, "")
        f.markClaimed(letterCopied: true, now: heute)
        XCTAssertEqual(f.replyBy.map { Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: heute), to: $0).day }, Eu261.replyDays)
        XCTAssertTrue(T("letter.body").contains("14"))
        let tag = f.replyBy?.dayMonth() ?? ""
        XCTAssertEqual(RightsCase.make(f, now: heute).reply, T("rights.replyBy", tag))
        XCTAssertEqual(RightsCase.make(f, now: heute.addingTimeInterval(14 * 86_400)).reply, T("rights.replyBy", tag), "am letzten Tag noch nicht vorbei")
        XCTAssertEqual(RightsCase.make(f, now: heute.addingTimeInterval(15 * 86_400)).reply, T("rights.replyWas", tag))
        f.unmarkClaimed()
        XCTAssertNil(f.replyBy)
        XCTAssertNil(f.claimedAt)
    }

    /// Name und Konto: im kopierten Text ja, sonst nirgends. Nicht in der Datenbank, nicht in den Einstellungen, und es gibt kein Feld dafür.
    func testNameAndAccountAreNeverStored() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("brief-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let c = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(url: ordner.appendingPathComponent("fluege.store")))
        let f = gelandet("PMI", "VIE", "EW9581", late: 221)
        c.mainContext.insert(f)
        var brief = ClaimLetter(flight: f, amount: 250)
        XCTAssertTrue(brief.plain.contains(T("letter.gapIBAN")) && brief.plain.contains(T("letter.gapName")), "Lücken fallen beim Einfügen auf")
        brief.iban = ClaimLetter.grouped("at61 1904 3002 3457 3201")
        brief.name = "Zwetschkenbaum"
        XCTAssertEqual(brief.iban, "AT61 1904 3002 3457 3201")
        XCTAssertTrue(brief.plain.contains(brief.iban) && brief.plain.hasSuffix("Zwetschkenbaum"))
        f.markClaimed(letterCopied: true)
        try c.mainContext.save()
        for datei in try FileManager.default.contentsOfDirectory(at: ordner, includingPropertiesForKeys: nil) {
            let inhalt = try Data(contentsOf: datei)
            for geheim in ["Zwetschkenbaum", "AT61", "3457"] {
                XCTAssertNil(inhalt.range(of: Data(geheim.utf8)), "\(datei.lastPathComponent): \(geheim)")
                XCTAssertNil(inhalt.range(of: geheim.data(using: .utf16LittleEndian) ?? Data()), "\(datei.lastPathComponent): \(geheim)")
            }
        }
        XCTAssertFalse(UserDefaults.standard.dictionaryRepresentation().description.contains("Zwetschkenbaum"))
        let felder = Schema([Flight.self]).entities.flatMap { $0.properties }.map { $0.name }
        XCTAssertTrue(felder.contains("replyBy"))
        XCTAssertFalse(felder.contains { $0.lowercased().contains("iban") || $0.lowercased().contains("name") || $0.lowercased().contains("account") }, "\(felder)")
        // Ein neu geöffnetes Schreiben ist wieder leer, und die Zwischenablage behält es nur zehn Minuten auf diesem iPhone.
        XCTAssertEqual([ClaimLetter(flight: f, amount: 250).iban, ClaimLetter(flight: f, amount: 250).name], ["", ""])
        let jetzt = Date(), regeln = LetterView.pasteOptions(now: jetzt)
        XCTAssertEqual(regeln[.localOnly] as? Bool, true)
        XCTAssertEqual(regeln[.expirationDate] as? Date, jetzt.addingTimeInterval(600))
    }

    /// Das Schreiben hat in jeder Sprache dieselben sieben Absätze; Konto und Name stehen an ihrer Stelle, der Hinweis nennt genau die Lücken.
    func testLetterInEveryLanguage() throws {
        let f = gelandet("PMI", "VIE", "EW9581", late: 221)
        f.bookingCode = "K7Q2MX"
        try inEveryLanguage { code in
            var brief = ClaimLetter(flight: f, amount: 250)
            XCTAssertEqual(brief.paragraphs.count, 7, code)
            XCTAssertTrue(brief.paragraphs[brief.accountIndex].contains("14"), "\(code): das Konto folgt auf die Zahlungsfrist")
            XCTAssertTrue(brief.paragraphs[3].contains(nb("3 h 41 min")) && brief.paragraphs[3].contains("K7Q2MX"), code)
            XCTAssertEqual([brief.afterCopy, brief.fillTitle], [T("letter.copiedGaps"), T("letter.fillBoth")], code)
            brief.name = "A B"
            XCTAssertEqual([brief.afterCopy, brief.fillTitle], [T("letter.copiedGaps"), T("letter.fillIBAN")], code)
            XCTAssertFalse(brief.isComplete)
            brief.iban = "AT61"
            XCTAssertEqual(brief.afterCopy, T("rights.copied"), code)
            XCTAssertNil(brief.fillTitle, code)
            XCTAssertTrue(brief.isComplete)
            brief.name = " "
            XCTAssertEqual([brief.afterCopy, brief.fillTitle], [T("letter.copiedGaps"), T("letter.fillName")], code)
        }
    }

    /// Alte Daten ohne `replyBy` öffnen sich; ein schon geforderter Fall zeigt dann kein Datum.
    func testClaimsFromOlderVersionsHaveNoReplyDate() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("alt-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = ordner.appendingPathComponent("fluege.store"), ab = Date(timeIntervalSinceReferenceDate: 780_000_000)
        try autoreleasepool {
            let c = try ModelContainer(for: AlteFassung.Flight.self, configurations: ModelConfiguration(url: datei))
            let alt = AlteFassung.Flight()
            alt.number = "EW9581"
            alt.origin = "PMI"
            alt.destination = "VIE"
            alt.scheduledDeparture = ab
            alt.scheduledArrival = ab.addingTimeInterval(135 * 60)
            alt.actualArrival = ab.addingTimeInterval(400 * 60)
            alt.claimedAt = ab.addingTimeInterval(86_400)
            c.mainContext.insert(alt)
            try c.mainContext.save()
        }
        let c = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(url: datei))
        let f = try XCTUnwrap(try c.mainContext.fetch(FetchDescriptor<Flight>()).first)
        XCTAssertNil(f.replyBy)
        XCTAssertEqual(f.claimedAt, ab.addingTimeInterval(86_400))
        let fall = RightsCase.make(f)
        XCTAssertEqual(fall.title, T("rights.head.claimed", ab.addingTimeInterval(86_400).dayMonth()))
        XCTAssertEqual([fall.reply, fall.note], ["", T("rights.perPersonDepends")])
    }

    /// Gesperrtes „Speichern“ sagt warum, höchstens zwei Dinge; Unvollständiges bleibt nie als Uhrzeit stehen.
    func testBlockedSavingNamesWhatIsMissing() {
        var d = FlightDraft(number: "OS 111", day: wien(24, 12, 0))
        d.from = "VIE"
        d.to = "FRA"
        XCTAssertEqual(d.missing, [.departure, .arrival])
        XCTAssertTrue(d.blocked?.contains(T("detail.departure")) == true && d.blocked?.contains(T("detail.arrival")) == true)
        d.to = "XQZ"
        XCTAssertEqual(d.missing, [.departure, .destination, .arrival])
        XCTAssertTrue(d.blocked?.hasSuffix("…") == true)
        d.depText = "06:50"
        d.arrText = "08:15"
        XCTAssertEqual(d.blocked, T("manual.missing", T("manual.airportAt", T("manual.to"))))
        d.to = "VIE"
        XCTAssertEqual(d.blocked, T("manual.sameAirport"))
        d.to = "FRA"
        XCTAssertNil(d.blocked)
        XCTAssertEqual(["650", "0650", "06", "2561", ""].map(ClockTime.settled), ["06:50", "06:50", "", "", ""])
    }

    /// Dauer überall gleich geschrieben, Tage nur, wo sie fehlen, und die Datumsgrenze wird genannt.
    func testTimesAreWrittenTheSameEverywhere() throws {
        XCTAssertEqual([0, 45, 60, 65, 221, 1440].map(Eu261.hm), ["0 min", "45 min", "1 h", "1 h 5 min", "3 h 41 min", "24 h"].map(nb))
        let tz = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        XCTAssertEqual(wien(24, 22, 25).clock(in: tz, unless: wien(24, 1, 0)), "22:25")
        inGerman { XCTAssertEqual(wien(24, 22, 25).clock(in: tz, unless: wien(25, 0, 10)), "Do.\u{00A0}22:25") }
        var akl = Calendar(identifier: .gregorian)
        akl.timeZone = try XCTUnwrap(TimeZone(identifier: "Pacific/Auckland"))
        let ab = try XCTUnwrap(akl.date(from: DateComponents(year: 2026, month: 12, day: 26, hour: 23, minute: 55)))
        let f = Flight(number: "NZ10", origin: "AKL", destination: "HNL", scheduledDeparture: ab, scheduledArrival: ab.addingTimeInterval(525 * 60))
        XCTAssertTrue(f.crossesDateLine)
        XCTAssertTrue(f.arrivalNeedsDay, "am selben Kalendertag früher auf der Uhr")
        let (kurz, weit) = reise()
        XCTAssertFalse(kurz.crossesDateLine || weit.crossesDateLine || kurz.arrivalNeedsDay || weit.arrivalNeedsDay)
    }

    /// „Ändern“: genannt wird nur, was wirklich mitrückt.
    func testShiftNamesOnlyWhatMoves() {
        let f = Flight(number: "OS 111", origin: "VIE", destination: "FRA", scheduledDeparture: wien(24, 6, 50), scheduledArrival: wien(24, 8, 15))
        f.leaveAt = wien(24, 4, 20)
        f.boardingAt = wien(24, 6, 10)
        XCTAssertEqual(FlightEditView.shift(f, base: nil, now: wien(24, 5, 30)), [])
        let basis = f.dayBase(now: wien(24, 5, 30))
        f.setNewDeparture(wien(24, 7, 50), from: basis)
        XCTAssertEqual(FlightEditView.shift(f, base: basis, now: wien(24, 5, 30)),
                       [T("edit.later", nb("1 h")), T("edit.moves.arrival", "09:15"), T("edit.moves.boarding", "07:10")], "losgefahren ist man schon")
        f.setArrival(wien(24, 9, 5))
        XCTAssertFalse(FlightEditView.shift(f, base: basis, now: wien(24, 5, 30)).contains(T("edit.moves.arrival", "09:05")), "die echte Ankunft ist keine Schätzung")
    }
}

/// Ein einzelner Flug unter „Rechte“, ohne andere Flüge daneben.
@MainActor
extension RightsView {
    static func counts(_ f: Flight) -> Bool { counts(Claim(f)) }
    static func openKey(_ f: Flight) -> String? { openKey(Claim(f)) }
    static func summary(_ f: Flight) -> String { summary(Claim(f)) }
}

extension RightsCase {
    static func make(_ f: Flight, now: Date = .now) -> RightsCase { make(Claim(f), now: now) }
}

@MainActor
extension FlightRightsRow {
    static func outlook(_ f: Flight) -> String? { outlook(f, flights: [f]) }
}

extension ClaimLetter {
    init(flight: Flight, amount: Int) { self.init(claim: Claim(flight), amount: amount) }
}

/// Der Speicher, wie ihn die Fassung vor Runde 8 angelegt hat: ohne die Angabe, wer fliegt.
enum AlteFassung {
    @Model
    final class Flight {
        var uuid: UUID = UUID()
        var number: String = ""
        var origin: String = ""
        var destination: String = ""
        var scheduledDeparture: Date = Date()
        var scheduledArrival: Date = Date()
        var estimatedDeparture: Date?
        var estimatedArrival: Date?
        var statusRaw: String = "scheduled"
        var terminal: String = ""
        var gate: String = ""
        var arrivalTerminal: String = ""
        var baggageBelt: String = ""
        var seat: String = ""
        var aircraft: String = ""
        var registration: String = ""
        var inboundNumber: String = ""
        var inboundOrigin: String = ""
        var inboundLanded: Bool = false
        var bookingCode: String = ""
        var notes: String = ""
        var sourceRaw: String = "user"
        var updatedAt: Date = Date()
        var createdAt: Date = Date()
        var disruptionRaw: String = "none"
        var causeRaw: String = "unknown"
        var cancellationNoticeDays: Int?
        var rerouteEarlierMinutes: Int?
        var rerouted: Bool?
        var leaveAt: Date?
        var boardingAt: Date?
        var airlineInEU: Bool?
        var actualArrival: Date?
        var claimedAt: Date?

        init() {}
    }
}
