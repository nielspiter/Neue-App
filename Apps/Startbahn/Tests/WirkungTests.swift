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
        XCTAssertEqual(Airports.find("VIE")?.city, "Wien")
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

    // D1: Restzeit in Stunden, auch über einen Tag.
    func testCountdownUsesHours() {
        let now = Date()
        XCTAssertTrue(now.addingTimeInterval(27.5 * 3600).until(from: now).contains("27"))
    }

    // D2: Flugzeug rückt mit der Zeit vor.
    func testRunwayProgress() {
        let now = Date()
        XCTAssertEqual(RunwayLine.untilDeparture(now.addingTimeInterval(3 * 86_400), now: now), 0)
        XCTAssertEqual(RunwayLine.untilDeparture(now.addingTimeInterval(43_200), now: now), 0.5, accuracy: 0.001)
        XCTAssertEqual(RunwayLine.enRoute(departure: now.addingTimeInterval(-600), arrival: now.addingTimeInterval(1800), now: now), 0.25, accuracy: 0.001)
        XCTAssertEqual(RunwayLine.enRoute(departure: now, arrival: now.addingTimeInterval(60), now: now.addingTimeInterval(90)), 1)
    }

    func testSubscriptionIsAlwaysCalledPlus() {
        XCTAssertFalse(AppRecipe.plusTexts.values.contains { $0.localizedCaseInsensitiveContains("premium") })
    }
}
