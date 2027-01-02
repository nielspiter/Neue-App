import XCTest
import UserNotifications
import PhotoCore
@testable import Startbahn

/// Mitteilungen, die sich beim Eintragen Zeit lassen wie das echte System.
private actor SlowCenter: ReminderCenter {
    private(set) var planned: [String] = []
    func promise() async -> Reminders.Promise { .sure }
    func ask() async -> Bool { true }
    func schedule(id: String, at date: Date, title: String, body: String) async {
        try? await Task.sleep(for: .milliseconds(150))
        planned.append(id)
    }
    func removePending(prefix: String) async { planned.removeAll { $0.hasPrefix(prefix) } }
}

/// Runde 21: der Start als senkrechte Bahn (neue Gestaltung).
@MainActor
final class Runde21Tests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ minutes: Int) -> Flight {
        Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(TimeInterval(minutes * 60)))
    }

    /// Zahlen und Einheiten hängen mit festen Leerzeichen zusammen; hier zählt nur der Text.
    private func glatt(_ text: String?) -> String? { text?.replacingOccurrences(of: "\u{00A0}", with: " ") }

    /// Wien–Frankfurt 06:50 bis 08:15, Boarding 06:10, dann LH 400 um 10:05.
    private func reise(spaeter: Int = 0) -> (Flight, Flight) {
        let first = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), next = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530)
        first.boardingAt = wien(24, 6, 10)
        if spaeter > 0 { first.setNewDeparture(first.scheduledDeparture.addingTimeInterval(TimeInterval(spaeter * 60))) }
        return (first, next)
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AppLang.key)
    }

    // MARK: Zeiten

    func testOnTimeShowsOneColumn() {
        let (f, _) = reise(), part = DayPlan.lead(f, now: wien(24, 6, 5))
        XCTAssertEqual(part.stops.map(\.mark), [.lane, .takeoff, .ring])
        XCTAssertEqual(part.stops.map(\.clock), ["06:10", "06:50", "08:15"])
        XCTAssertTrue(part.stops.allSatisfy { $0.planned.isEmpty })
        XCTAssertEqual(part.stops.filter(\.strong).map(\.id), ["departure"])
        XCTAssertEqual(part.stops.filter(\.isOnPlan).map(\.id), ["departure"])
        XCTAssertEqual(part.flight, f.uuid)
    }

    func testDelayShowsPlannedAndEstimated() throws {
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let (f, _) = reise(spaeter: 60), part = DayPlan.lead(f, now: wien(24, 7, 5))
        XCTAssertEqual(part.stops.map(\.clock), ["07:10", "07:50", "09:15"])
        XCTAssertEqual(part.stops.map(\.planned), ["", "06:50", "08:15"])
        XCTAssertTrue(part.stops[1].strong)
        XCTAssertFalse(part.stops.contains(where: \.isOnPlan), "eine verspätete Zeit ist nie grün")
        XCTAssertEqual(glatt(part.stops[1].subs.first?.first), "1 h später")
        XCTAssertEqual(part.stops[2].subs, [["Frankfurt, geschätzt"], ["FRA, geschätzt"]])
        XCTAssertTrue(part.spoken.contains("Frankfurt, geschätzt") && part.spoken.contains("geplant 06:50"), part.spoken)
    }

    /// Das Gate des Anschlusses steht fett in der Nebenzeile; ohne Gate das Terminal.
    func testOnwardFlightMarksGate() throws {
        let (f, next) = reise()
        XCTAssertEqual(DayPlan.onward(next, base: f, lands: false, id: "n").stops.first?.gate, "")
        next.terminal = "1"
        XCTAssertEqual(DayPlan.onward(next, base: f, lands: false, id: "n").stops.first?.gate, T("detail.terminal") + "\u{00A0}1")
        next.gate = "Z 50"
        let stop = try XCTUnwrap(DayPlan.onward(next, base: f, lands: false, id: "n").stops.first)
        XCTAssertEqual(stop.gate, T("detail.gate") + "\u{00A0}Z\u{00A0}50")
        let lines: [String] = stop.subs.flatMap { $0 }
        XCTAssertTrue(lines.contains { $0.contains(stop.gate) })
        XCTAssertEqual(DayPlan.lead(f, now: wien(24, 6, 5)).stops.map(\.gate), ["", "", ""])
    }

    /// Was vorbei ist, fehlt. In der Luft bleiben beide Enden, das Ziel ist hervorgehoben.
    func testPassedStopsLeaveAndFlightShowsBothEnds() {
        let (f, _) = reise()
        XCTAssertEqual(DayPlan.lead(f, now: wien(24, 6, 20)).stops.map(\.mark), [.takeoff, .ring])
        let air = DayPlan.lead(f, now: wien(24, 7, 32)).stops
        XCTAssertEqual(air.map(\.mark), [.ring, .air, .ring])
        XCTAssertEqual(air.filter(\.strong).map(\.id), ["arrival"])
    }

    func testNightFlightSaysNextDay() throws {
        let f = flug("OS25", "VIE", "BKK", wien(24, 23, 25), 605), arrival = try XCTUnwrap(DayPlan.lead(f, now: wien(24, 22, 35)).stops.last)
        XCTAssertEqual(arrival.shift, 1)
        XCTAssertEqual(arrival.shiftText, "+1")
        XCTAssertEqual(DayStop(id: "x", mark: .ring, shift: -1).shiftText, "\u{2212}1")
        XCTAssertEqual(DayStop(id: "x", mark: .ring).shiftText, "")
        XCTAssertEqual(arrival.clock, "15:30")
        XCTAssertTrue(arrival.spoken.contains(f.arrival.shortDay(in: f.destinationAirport?.timeZone)))
        XCTAssertEqual(DayPlan.shift(wien(24, 8, 0), .gmt, from: wien(24, 7, 0), .gmt), 0)
    }

    // MARK: Umstiege

    func testTransferWords() {
        UserDefaults.standard.set("de", forKey: AppLang.key)
        func words(_ late: Int) -> DayPlan.Words? {
            let (f, next) = reise(spaeter: late), now = wien(24, 6, 5)
            return DayPlan.chain(from: f, upcoming: [f, next]).first.map { DayPlan.words($0, now: now) }
        }
        XCTAssertEqual(glatt(words(0)?.title), "Umstieg 1 h 50 min")
        XCTAssertEqual(words(0).map { glatt($0.strong + $0.before + $0.guide + $0.after) }, "45 min Reserve, Richtwert 65 min")
        XCTAssertEqual(words(35)?.title, "Umstieg knapp")
        let short = words(60)
        XCTAssertEqual(glatt(short?.title), "Umstieg 15 min zu kurz")
        XCTAssertEqual(glatt((short?.before ?? "") + (short?.guide ?? "")), "50 min, Richtwert 65 min")
        XCTAssertEqual(glatt(words(240)?.title), "LH 400 fliegt, bevor Sie landen")
    }

    /// Der Richtwert steht bei jedem Umstieg, den man noch erreichen kann, in jeder Sprache; kein Platzhalter bleibt stehen.
    func testGuideIsNamedInEveryLanguage() {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for late in [0, 35, 60, 240] {
                let (f, next) = reise(spaeter: late), now = wien(24, 6, 5)
                let parts = DayPlan.parts(f, transfers: DayPlan.chain(from: f, upcoming: [f, next]), now: now)
                XCTAssertEqual(parts.count, 3)
                guard let t = parts[1].transfer else { return XCTFail("Umstieg fehlt") }
                let words = DayPlan.words(t, now: now)
                if late < 240 { XCTAssertTrue(words.guide.contains("65"), "\(code) \(late)") }
                for text in parts.map(\.spoken) + [words.title, words.before] { XCTAssertFalse(text.contains("%"), "\(code): \(text)") }
            }
        }
    }

    func testTwoTransfersAndWhereTheRunwayEnds() {
        let first = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), second = flug("SQ25", "FRA", "SIN", wien(24, 10, 5), 740), third = flug("SQ221", "SIN", "SYD", wien(25, 1, 0), 470)
        let all = [first, second, third], now = wien(24, 5, 50)
        let chain = DayPlan.chain(from: first, upcoming: all)
        XCTAssertEqual(chain.map(\.next.uuid), [second.uuid, third.uuid])
        let parts = DayPlan.parts(first, transfers: chain, now: now)
        XCTAssertEqual(parts.map(\.stops.count), [2, 1, 2, 1, 1], "die Ankunft in Singapur steht vor dem zweiten Umstieg")
        XCTAssertEqual(Set(parts.flatMap(\.stops).map(\.id)).count, 7, "jede Zeile hat ihren eigenen Platz")
        // Reicht der erste Umstieg nicht, bleibt der dritte Flug in der Liste.
        first.setNewDeparture(wien(24, 7, 50))
        XCTAssertEqual(DayPlan.chain(from: first, upcoming: all).count, 1)
        // Wer dort bleibt, steigt nicht um; ohne gemeinsamen Ort gibt es keinen Umstieg.
        first.setNewDeparture(nil)
        third.stayed = true
        XCTAssertEqual(DayPlan.chain(from: first, upcoming: all).count, 1)
        XCTAssertTrue(DayPlan.chain(from: first, upcoming: [first, third]).isEmpty)
    }

    // MARK: Annulliert, leer, Kopf

    func testCancelledIsClosedDeniedIsNot() {
        let (f, _) = reise()
        f.disruption = .cancellation
        XCTAssertTrue(DayPlan.grounded(f).stops.allSatisfy { $0.struck && $0.mark == .closed })
        XCTAssertTrue(DayPlan.grounded(f).spoken.contains(T("flights.closed.a11y")))
        f.disruption = .deniedBoarding
        XCTAssertTrue(DayPlan.grounded(f).stops.allSatisfy { !$0.struck && $0.mark == .ring })
        XCTAssertTrue(DayPlan.blank.stops.allSatisfy(\.clock.isEmpty))
        XCTAssertNil(DayPlan.blank.flight)
    }

    func testHeadNamesGateOrDay() {
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let (f, _) = reise(), now = wien(24, 6, 5)
        XCTAssertEqual(DayHead.of(f, flights: [f], now: now).strong, "")
        XCTAssertEqual(DayHead.of(f, flights: [f], now: now).line.first, "Heute ab Wien")
        f.gate = "F 27"
        f.terminal = "3"
        let head = DayHead.of(f, flights: [f], now: now)
        XCTAssertEqual(head.strong, "Gate\u{00A0}F\u{00A0}27")
        XCTAssertEqual(head.rest, ["Terminal\u{00A0}3", "Wien"])
        XCTAssertTrue(head.line.isEmpty)
        XCTAssertEqual(DayHead.of(f, flights: [f], now: wien(23, 10, 0)).line.first, "Morgen ab Wien")
        f.sourceRaw = FlightSource.sample.rawValue
        XCTAssertTrue(DayHead.of(f, flights: [f], now: now).line.contains(T("sample.tag")), "Beispiele sehen nie wie echte Flüge aus")
    }

    // MARK: Fehlersuche 1.1.2027

    /// Silvester 22:00 ab New York ist in Wien schon 04:00 im neuen Jahr. Der Flug steht mit „31. Dez.“ da und gehört ins alte Jahr.
    func testLogbookYearIsTheOneAtTheDepartureAirport() throws {
        var vienna = Calendar(identifier: .gregorian)
        vienna.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let dep = try XCTUnwrap(vienna.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 4)))
        let f = flug("OS88", "JFK", "VIE", dep, 525)
        XCTAssertEqual(f.logYear(vienna), 2025)
        let now = wien(1, 12, 0)
        XCTAssertEqual(LogbookStats.make([f], year: 2025, now: now, calendar: vienna).flights, 1)
        XCTAssertEqual(LogbookStats.make([f], year: 2026, now: now, calendar: vienna).flights, 0)
    }

    /// Die geteilte Tabelle ist eine Datei mit Kennung für Umlaute; ein Sitz wie „=1+1“ wird keine Formel.
    func testSharedTableIsSafeToOpen() {
        let f = flug("OS111", "VIE", "FRA", wien(1, 6, 50), 85)
        f.seat = "=1+1"
        let csv = LogbookStats.csv([f], locale: Locale(identifier: "en_US"))
        XCTAssertTrue(csv.contains(",'=1+1,"), csv)
        XCTAssertEqual(Array(LogbookFile(csv: csv).data.prefix(3)), [0xEF, 0xBB, 0xBF])
    }

    /// Deutsches Excel trennt Spalten am Semikolon; mit Komma stand alles in einer Spalte.
    func testSharedTableOpensInColumnsInEveryRegion() {
        let f = flug("OS111", "VIE", "FRA", wien(1, 6, 50), 85)
        f.seat = "12A; Fenster, \"vorn\""
        f.aircraft = "A320\r\nneo"
        let german = LogbookStats.csv([f], locale: Locale(identifier: "de_DE"))
        XCTAssertTrue(german.hasPrefix("date;flight;from;to;"), german)
        XCTAssertTrue(german.contains(";OS111;VIE;FRA;"), german)
        XCTAssertTrue(german.contains(";85;\"A320\r\nneo\";\"12A; Fenster, \"\"vorn\"\"\";"), german)
        let american = LogbookStats.csv([f], locale: Locale(identifier: "en_US"))
        XCTAssertTrue(LogbookStats.csv([f], locale: Locale(identifier: "de_CH")).hasPrefix("date;flight"), "Schweiz: Excel trennt mit Semikolon")
        XCTAssertTrue(american.hasPrefix("date,flight,from,to,"), american)
        XCTAssertTrue(american.contains(",OS111,VIE,FRA,"), american)
        XCTAssertTrue(american.contains(",\"12A; Fenster, \"\"vorn\"\"\","), american)
    }

    /// Gelöscht, während die Erinnerungen noch eingetragen werden: Danach ist keine mehr geplant.
    func testDeletedFlightIsNotRemindedByAnOlderRun() async throws {
        UserDefaults.standard.removeObject(forKey: Prefs.remindersKey)
        let f = flug("OS111", "VIE", "FRA", Date().addingTimeInterval(3 * 86_400), 85), center = SlowCenter()
        let older = Task { await ReminderPlanner.refresh(flights: [f], hasAccess: true, center: center) }
        try await Task.sleep(for: .milliseconds(50))
        await ReminderPlanner.refresh(flights: [], hasAccess: true, center: center)
        _ = await older.value
        let planned = await center.planned
        XCTAssertEqual(planned, [])
    }

    /// Auch bei offener App erscheint die Erinnerung.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is AlertPresenter)
    }
}
