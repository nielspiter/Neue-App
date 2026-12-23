import XCTest
import SwiftData
import PhotoCore
@testable import Startbahn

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
        XCTAssertEqual(now.addingTimeInterval(21 * 3600 + 9 * 60).countdown(from: now, in: wien), T("time.hours", 21))
        XCTAssertEqual(now.addingTimeInterval(3 * 3600 + 9 * 60).countdown(from: now, in: wien), T("time.left", "3 h 09 min"))
        XCTAssertEqual(now.addingTimeInterval(3 * 3600).countdown(from: now, in: wien), T("time.hours", 3), "ohne „00 min“")
        XCTAssertEqual(now.addingTimeInterval(27 * 3600).countdown(from: now, in: wien), T("day.tomorrow.low"))
        XCTAssertEqual(now.addingTimeInterval(3 * 86_400).countdown(from: now, in: wien), T("time.inDays", 3))
    }

    // Markenzeichen: Ein Strich ist eine Stunde. Was vor dem Flugzeug liegt, ist genau das, was noch bleibt.
    func testRunwayCountsTheHours() {
        func dashes(_ hours: Double) -> Int { RunwayGeometry(plan: RunwayPlan(rest: hours * 3600), width: 354).dashes.count }
        XCTAssertEqual(dashes(72), 12)
        XCTAssertEqual(dashes(20), 12)
        XCTAssertEqual(dashes(12), 12)
        XCTAssertEqual(dashes(3), 3)
        XCTAssertEqual(dashes(2.5), 3)
        XCTAssertEqual(dashes(2), 2)
        // Die letzte Stunde zählt in Schritten zu fünf Minuten.
        XCTAssertEqual(RunwayPlan(rest: 3600).unit, 300)
        XCTAssertEqual(dashes(1), 12)
        XCTAssertEqual(dashes(0.75), 9)
        XCTAssertEqual(dashes(0), 0)
        XCTAssertEqual(RunwayPlan(rest: -60).count, 0)
        // Innerhalb einer Stunde rollt das Flugzeug vor und bleibt auf der Bahn; kein Strich liegt unter ihm.
        for minute in stride(from: 0.0, through: 1500, by: 7) {
            let g = RunwayGeometry(plan: RunwayPlan(rest: minute * 60), width: 354)
            XCTAssertGreaterThanOrEqual(g.planeX, 0)
            XCTAssertLessThanOrEqual(g.planeX + RunwayGeometry.plane, 354 - RunwayGeometry.key)
            for d in g.dashes {
                XCTAssertGreaterThan(d.lowerBound, g.planeX + RunwayGeometry.plane)
                XCTAssertLessThan(d.upperBound, 354 - RunwayGeometry.key)
            }
        }
        let now = Date()
        XCTAssertEqual(RouteTrace.enRoute(departure: now.addingTimeInterval(-600), arrival: now.addingTimeInterval(1800), now: now), 0.25, accuracy: 0.001)
        XCTAssertEqual(RouteTrace.enRoute(departure: now, arrival: now.addingTimeInterval(60), now: now.addingTimeInterval(90)), 1)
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
        XCTAssertEqual(dep.departureTitle(from: dep.addingTimeInterval(-4 * 86_400), city: "Wien", in: wien), T("hero.day", dep.shortDay(in: wien), "Wien"))
    }

    // D3: Nur eingetragene Zeiten werden zu Marken; Beschriftungen liegen nie übereinander.
    func testRunwayMarks() {
        let f = own(0)
        let now = f.departure.addingTimeInterval(-3 * 3600)
        XCTAssertTrue(DepartureRunway.marks(f, now: now).isEmpty)
        f.boardingAt = f.departure.addingTimeInterval(-40 * 60)
        f.leaveAt = f.departure.addingTimeInterval(-150 * 60)
        let marks = DepartureRunway.marks(f, now: now)
        XCTAssertEqual(marks.map(\.label), [T("runway.leave"), T("runway.boarding")], "die Abflugzeit steht nur oben")
        XCTAssertEqual(marks.map(\.at)[0], 0.5, accuracy: 0.001)
        XCTAssertEqual(marks.map(\.at)[1], 3 - 40.0 / 60, accuracy: 0.001)
        let g = RunwayGeometry(plan: RunwayPlan(rest: 3 * 3600), width: 354)
        let x = DepartureRunway.centers(marks.map { g.x($0.at) }, width: 354, label: 112)
        XCTAssertGreaterThanOrEqual(x[1] - x[0], 112 + 40)
        XCTAssertLessThanOrEqual(x[1] + 56, 354)
        XCTAssertGreaterThanOrEqual(x[0] - 56, 0)
        // Liegen zwei Zeiten dicht beieinander, rücken nur die Wörter auseinander.
        let eng = DepartureRunway.centers([300, 310], width: 354, label: 112)
        XCTAssertGreaterThanOrEqual(eng[1] - eng[0], 112)
        // Wer schon los ist, sieht nur noch, was kommt; früher als drei Stunden vorher steht nichts da.
        XCTAssertEqual(DepartureRunway.marks(f, now: f.departure.addingTimeInterval(-7200)).count, 1)
        XCTAssertTrue(DepartureRunway.marks(f, now: f.departure.addingTimeInterval(-20 * 3600)).isEmpty)
        XCTAssertTrue(DepartureRunway.marks(f, now: f.departure).isEmpty)
        // Eine Zeit nach dem Abflug oder vom Vortag ist keine Marke.
        f.leaveAt = f.departure.addingTimeInterval(-20 * 3600)
        f.boardingAt = f.departure.addingTimeInterval(600)
        XCTAssertTrue(DepartureRunway.marks(f, now: now).isEmpty)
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
        XCTAssertEqual(DelayLine.planeX(0), 0)
        XCTAssertLessThan(DelayLine.planeX(179) + DelayLine.plane, DelayLine.keys)
        XCTAssertGreaterThan(DelayLine.planeX(180), DelayLine.keys + RunwayGeometry.key)
        XCTAssertEqual(DelayLine.planeX(221), DelayLine.planeX(180))
        for minutes in [179, 180, 221] {
            let dep = Calendar.current.startOfDay(for: .now).addingTimeInterval(-86_400)
            let f = Flight(number: "EW 9581", origin: "PMI", destination: "VIE", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(8400))
            f.actualArrival = f.scheduledArrival.addingTimeInterval(TimeInterval(minutes) * 60)
            XCTAssertEqual(f.rights.amount > 0, DelayLine.planeX(minutes) > DelayLine.keys, "\(minutes) Minuten")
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
}
