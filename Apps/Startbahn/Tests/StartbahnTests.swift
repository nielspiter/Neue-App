import XCTest
@testable import Startbahn

final class DistanceTests: XCTestCase {
    func testKnownDistances() throws {
        // Richtwerte (Großkreis): FRA–JFK ≈ 6.200 km, VIE–FRA ≈ 620 km, PMI–VIE ≈ 1.460 km.
        XCTAssertEqual(try XCTUnwrap(Airports.distanceKm("FRA", "JFK")), 6200, accuracy: 40)
        XCTAssertEqual(try XCTUnwrap(Airports.distanceKm("VIE", "FRA")), 621, accuracy: 10)
        XCTAssertEqual(try XCTUnwrap(Airports.distanceKm("PMI", "VIE")), 1458, accuracy: 10)
        XCTAssertNil(Airports.distanceKm("VIE", "XXX"))
    }

    func testFlightNumbers() {
        XCTAssertEqual(FlightNumber.normalize("lh 0400"), "LH400")
        XCTAssertEqual(FlightNumber.normalize("EW9581"), "EW9581")
        XCTAssertEqual(FlightNumber.normalize("4Y 12"), "4Y12")
        XCTAssertEqual(FlightNumber.normalize("LH400A"), "LH400A")
        XCTAssertEqual(FlightNumber.normalize("hallo"), "")
        XCTAssertEqual(FlightNumber.normalize("12345"), "")
        XCTAssertEqual(FlightNumber.display("LH400"), "LH 400")
    }
}

/// Sperrfehler „falsche Stufe“ (SOLL.md 3): jede Stufe und jede Ausnahme einzeln.
final class Eu261Tests: XCTestCase {
    let day = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 11, day: 2))!

    func input(_ from: String, _ to: String, _ airline: String = "OS", _ d: Eu261.Disruption = .delay,
               late: Int? = 200, notice: Int? = nil, cause: Eu261.Cause = .airline, carrier: Eu261.Carrier? = .ticket) -> Eu261.Input {
        Eu261.Input(from: from, to: to, airlineCode: airline, disruption: d, arrivalDelayMinutes: late,
                    cancellationNoticeDays: notice, cause: cause, flightDate: day, carrier: carrier)
    }

    func testTiers() {
        XCTAssertEqual(Eu261.tier(distanceKm: 1500, intraEU: false), 250)
        XCTAssertEqual(Eu261.tier(distanceKm: 1501, intraEU: true), 400)
        XCTAssertEqual(Eu261.tier(distanceKm: 3600, intraEU: true), 400)   // innerhalb der EU nie 600 (z. B. Kanaren)
        XCTAssertEqual(Eu261.tier(distanceKm: 3500, intraEU: false), 400)
        XCTAssertEqual(Eu261.tier(distanceKm: 3501, intraEU: false), 600)
    }

    func testShortDelayThreeHours() {
        XCTAssertEqual(Eu261.evaluate(input("PMI", "VIE", "EW", late: 221)).verdict, .likely(amount: 250))
        XCTAssertEqual(Eu261.evaluate(input("PMI", "VIE", "EW", late: 179)).verdict, .none)
        XCTAssertEqual(Eu261.evaluate(input("PMI", "VIE", "EW", late: 180)).verdict, .likely(amount: 250))
    }

    func testMediumAndLong() {
        XCTAssertEqual(Eu261.evaluate(input("VIE", "LIS", "TP", late: 200)).verdict, .likely(amount: 400))
        XCTAssertEqual(Eu261.evaluate(input("FRA", "JFK", "LH", late: 300)).verdict, .likely(amount: 600))
        // Über 3.500 km: 3 bis unter 4 h nur die Hälfte.
        let half = Eu261.evaluate(input("FRA", "JFK", "LH", late: 200))
        XCTAssertEqual(half.verdict, .likely(amount: 300))
        XCTAssertTrue(half.reduced)
    }

    func testScope() {
        // Abflug außerhalb, Airline nicht aus der EU: keine Anwendung.
        XCTAssertEqual(Eu261.evaluate(input("JFK", "FRA", "UA", late: 300)).verdict, .none)
        // Abflug außerhalb, EU-Airline, Ankunft in der EU: gilt.
        XCTAssertEqual(Eu261.evaluate(input("JFK", "FRA", "LH", late: 300)).verdict, .likely(amount: 600))
        // Abflug in der EU gilt für jede Airline.
        XCTAssertEqual(Eu261.evaluate(input("FRA", "JFK", "UA", late: 300)).verdict, .likely(amount: 600))
        // Ziel außerhalb und Airline außerhalb, Abflug außerhalb: nicht.
        XCTAssertEqual(Eu261.evaluate(input("IST", "DXB", "TK", late: 300)).verdict, .none)
    }

    func testCancellation() {
        // M2: Ohne Angabe zum Ersatzflug steht kein Betrag fest; „kein Ersatzflug“ ergibt die volle Stufe.
        var offen = input("ZRH", "VIE", "LX", .cancellation, late: nil, notice: 3)
        XCTAssertEqual(Eu261.evaluate(offen).verdict, .needsReroute)
        XCTAssertEqual(Eu261.evaluate(offen).amount, 0)
        offen.rerouted = true
        XCTAssertEqual(Eu261.evaluate(offen).verdict, .needsReroute, "ja, aber Ankunft fehlt noch")
        offen.rerouted = false
        XCTAssertEqual(Eu261.evaluate(offen).verdict, .likely(amount: 250))
        // Eine stehen gebliebene Ankunftszeit ändert daran nichts.
        offen.arrivalDelayMinutes = 30
        XCTAssertEqual(Eu261.evaluate(offen).verdict, .likely(amount: 250))
        // Unwetter: nichts zu holen, also auch keine Frage.
        XCTAssertEqual(Eu261.evaluate(input("ZRH", "VIE", "LX", .cancellation, late: nil, notice: 3, cause: .extraordinary)).verdict, .none)
        // Nicht bei Verspätung. Bei Nichtbeförderung schon: Kam der Ersatz bald an, darf die Airline halbieren (Art. 4 Abs. 3 mit Art. 7 Abs. 2).
        XCTAssertFalse(Eu261.asksIfRerouted(input("ZRH", "VIE", "LX", .delay, late: nil)))
        XCTAssertTrue(Eu261.asksIfRerouted(input("ZRH", "VIE", "LX", .deniedBoarding, late: nil)))
        XCTAssertEqual(Eu261.evaluate(input("ZRH", "VIE", "LX", .cancellation, late: nil, notice: 14)).verdict, .none)
        // Ersatzflug 90 min später am Ziel, 3 Tage vorher mitgeteilt: Ohne den Abflug des Ersatzflugs steht nichts fest.
        var i = input("ZRH", "VIE", "LX", .cancellation, late: 90, notice: 3)
        XCTAssertEqual(Eu261.evaluate(i).verdict, .needsReroute)
        XCTAssertEqual(Eu261.evaluate(i).amount, 0)
        i.rerouteEarlierMinutes = 0
        XCTAssertEqual(Eu261.evaluate(i).verdict, .none)
        i.rerouteEarlierMinutes = 60
        XCTAssertEqual(Eu261.evaluate(i).verdict, .none)
        // 2 h früher ab: Anspruch, wegen der kleinen Verspätung halbiert.
        i.rerouteEarlierMinutes = 120
        XCTAssertEqual(Eu261.evaluate(i).verdict, .likely(amount: 125))
        XCTAssertTrue(Eu261.evaluate(i).reduced)
        // 7 bis 13 Tage vorher gelten 2 h früher und 4 h später.
        var w = input("ZRH", "VIE", "LX", .cancellation, late: 180, notice: 10)
        XCTAssertEqual(Eu261.evaluate(w).verdict, .needsReroute)
        w.rerouteEarlierMinutes = 120
        XCTAssertEqual(Eu261.evaluate(w).verdict, .none)
        w.rerouteEarlierMinutes = 180
        XCTAssertEqual(Eu261.evaluate(w).verdict, .likely(amount: 250))
        // Ab der Grenze braucht es die Frage nicht.
        XCTAssertEqual(Eu261.evaluate(input("ZRH", "VIE", "LX", .cancellation, late: 120, notice: 3)).verdict, .likely(amount: 125))
    }

    /// N6: Abflug in Großbritannien ist nicht „kein Anspruch“, sondern eine andere Regelung.
    func testBritishFlightsPointToUKRules() {
        XCTAssertEqual(Eu261.evaluate(input("LHR", "JFK", "BA", late: 300)).verdict, .ukRules)
        XCTAssertEqual(Eu261.evaluate(input("LHR", "VIE", "BA", late: 300)).verdict, .ukRules)
        XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", "BA", late: 300)).verdict, .ukRules)
        XCTAssertEqual(Eu261.evaluate(input("LHR", "JFK", "BA", late: 60)).verdict, .none)
        // Runde 9: Ankunft in Großbritannien von außerhalb. Unter einer US-Nummer fliegt dort oft British Airways oder Virgin; wer flog, weiß
        // die App nicht. Darum der Hinweis mit seiner Bedingung statt „kein Anspruch“, egal welche Nummer.
        for airline in ["UA", "AA", "DL", "Q9"] {
            XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", airline, late: 300)).verdict, .ukRules, airline)
            XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", airline, late: 60)).verdict, .none, airline)
            XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", airline, late: 300)).amount, 0, "nie eine Zusage")
            XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", airline, .cancellation, late: nil, notice: 2)).verdict, .ukRules, airline)
            XCTAssertEqual(Eu261.evaluate(input("JFK", "LHR", airline, .deniedBoarding, late: nil)).verdict, .ukRules, airline)
        }
        // Aus der EU nach London gilt EU-Recht, und wo Großbritannien nicht vorkommt, bleibt es bei „gilt nicht“.
        XCTAssertEqual(Eu261.evaluate(input("VIE", "LHR", "OS", late: 300)).verdict, .likely(amount: 250))
        XCTAssertEqual(Eu261.evaluate(input("JFK", "LAX", "UA", late: 300)).verdict, .none)
        // Mit einer EU-Airline in die EU gilt weiter EU-Recht.
        XCTAssertEqual(Eu261.evaluate(input("LHR", "VIE", "OS", late: 300)).verdict, .likely(amount: 250))
    }

    func testCauseAndDeniedBoarding() {
        XCTAssertEqual(Eu261.evaluate(input("PMI", "VIE", "EW", late: 221, cause: .unknown)).verdict, .depends(amount: 250))
        XCTAssertEqual(Eu261.evaluate(input("PMI", "VIE", "EW", late: 221, cause: .extraordinary)).verdict, .none)
        var stehen = input("VIE", "FRA", "OS", .deniedBoarding, late: nil, cause: .extraordinary)
        XCTAssertEqual(Eu261.evaluate(stehen).verdict, .needsReroute)
        stehen.rerouted = false
        XCTAssertEqual(Eu261.evaluate(stehen).verdict, .likely(amount: 250))
        stehen.rerouted = true
        stehen.arrivalDelayMinutes = 60
        XCTAssertEqual(Eu261.evaluate(stehen).verdict, .likely(amount: 125), "Ersatz höchstens zwei Stunden später")
    }

    func testUnknownAirport() {
        XCTAssertEqual(Eu261.evaluate(input("VIE", "XXX")).verdict, .unknown)
    }

    func testDeadlineEndOfThirdYear() {
        let cal = Calendar(identifier: .gregorian)
        let d = Eu261.deadline(for: day, calendar: cal)
        let c = cal.dateComponents([.year, .month, .day], from: d)
        XCTAssertEqual(c.year, 2029)
        XCTAssertEqual(c.month, 12)
        XCTAssertEqual(c.day, 31)
    }
}

final class FlightTests: XCTestCase {
    func testRightsFromFlight() {
        let dep = Date(timeIntervalSince1970: 1_790_000_000)
        let f = Flight(number: "EW9581", origin: "PMI", destination: "VIE", scheduledDeparture: dep,
                       scheduledArrival: dep.addingTimeInterval(135 * 60))
        f.actualArrival = f.scheduledArrival.addingTimeInterval(221 * 60)
        f.cause = .airline
        XCTAssertEqual(f.rightsInput.disruption, .delay)
        XCTAssertEqual(f.rights.verdict, .likely(amount: 250))
        f.status = .cancelled
        f.actualArrival = nil
        f.cancellationNoticeDays = 20
        XCTAssertEqual(f.rights.verdict, .none)
    }

    func testFreeLimitAndConnection() {
        XCTAssertTrue(Plan.canAdd(upcomingCount: 2, hasAccess: false))
        XCTAssertFalse(Plan.canAdd(upcomingCount: 3, hasAccess: false))
        XCTAssertTrue(Plan.canAdd(upcomingCount: 9, hasAccess: true))

        let flights = DemoData.flights()
        let a = flights[0], b = flights[1]
        let c = Plan.connection(from: a, to: b)
        XCTAssertEqual(c?.airport, "FRA")
        XCTAssertEqual(c?.gapMinutes, 110)
        XCTAssertEqual(c?.buffer, .good)
        XCTAssertNil(Plan.connection(from: b, to: a))
        XCTAssertTrue(flights.allSatisfy(\.isSample))
    }

    func testLogbookAndCSV() {
        let flights = DemoData.flights(source: .user)
        let s = LogbookStats.make(flights)
        XCTAssertEqual(s.flights, 2) // annullierter Flug zählt nicht, kommende nicht
        XCTAssertTrue(s.airports.contains("PMI"))
        XCTAssertGreaterThan(s.km, 3000)
        let csv = LogbookStats.csv(flights, locale: Locale(identifier: "en_US"))
        XCTAssertTrue(csv.hasPrefix("date,flight,from,to"))
        XCTAssertEqual(csv.split(separator: "\n").count, flights.count + 1)
    }

    func testReminderPlans() {
        let flights = DemoData.flights(source: .user)
        let plans = ReminderPlanner.plans(flights: flights)
        XCTAssertFalse(plans.isEmpty)
        XCTAssertTrue(plans.allSatisfy { $0.date > .now })
        XCTAssertTrue(plans.allSatisfy { $0.id.hasPrefix("flug.") })
        // nichts für vergangene oder annullierte Flüge
        let past = Set(flights.filter { !$0.isUpcoming() }.map(\.uuid.uuidString))
        XCTAssertFalse(plans.contains { p in past.contains { p.id.hasSuffix($0) } })
    }
}

/// Bordkarte scannen (IATA BCBP): Pflichtfelder, mehrere Teilstrecken, Sitz, Datum ohne Jahr, Fehler.
final class BoardingPassTests: XCTestCase {
    let one = "M1DESMARAIS/LUC       EABC123 YULFRAAC 0834 326J001A0025 100"
    let two = "M2DESMARAIS/LUC       EXYZ987 VIEFRAOS 0121 349Y023C0042 105>5180XYZ987 FRAJFKLH 0400 349Y041K0107 100"

    func testSingleLeg() throws {
        let p = try BoardingPass.parse(one)
        XCTAssertEqual(p.legs.count, 1)
        let l = p.legs[0]
        XCTAssertEqual(l.number, "AC834")
        XCTAssertEqual(l.origin, "YUL")
        XCTAssertEqual(l.destination, "FRA")
        XCTAssertEqual(l.dayOfYear, 326)
        XCTAssertEqual(l.seat, "1A")
        XCTAssertEqual(l.bookingCode, "ABC123")
        XCTAssertEqual(l.cabin, "J")
    }

    func testTwoLegsWithConditionalPart() throws {
        let p = try BoardingPass.parse(two)
        XCTAssertEqual(p.legs.map(\.number), ["OS121", "LH400"])
        XCTAssertEqual(p.legs.map(\.origin), ["VIE", "FRA"])
        XCTAssertEqual(p.legs.map(\.destination), ["FRA", "JFK"])
        XCTAssertEqual(p.legs.map(\.seat), ["23C", "41K"])
    }

    func testErrors() {
        XCTAssertThrowsError(try BoardingPass.parse("https://example.com")) { XCTAssertEqual($0 as? BoardingPass.ParseError, .notBCBP) }
        XCTAssertThrowsError(try BoardingPass.parse("M1DESMARAIS/LUC       EABC123 YUL")) { XCTAssertEqual($0 as? BoardingPass.ParseError, .tooShort) }
        let badDate = one.replacingOccurrences(of: "326J", with: "999J")
        XCTAssertThrowsError(try BoardingPass.parse(badDate))
    }

    func testSeat() {
        XCTAssertEqual(BoardingPass.seat("012A"), "12A")
        XCTAssertEqual(BoardingPass.seat("INF "), "")
        XCTAssertEqual(BoardingPass.seat("    "), "")
    }

    func testDateNearestToToday() throws {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 30)))
        // Tag 2 → 2. Januar 2027 (3 Tage voraus), nicht 2. Januar 2026.
        let d = try XCTUnwrap(BoardingPass.date(dayOfYear: 2, near: now, calendar: cal))
        XCTAssertEqual([cal.component(.year, from: d), cal.component(.month, from: d), cal.component(.day, from: d)], [2027, 1, 2])
        // Tag 349 → 15. Dezember 2026 (Nachtrag fürs Logbuch).
        let e = try XCTUnwrap(BoardingPass.date(dayOfYear: 349, near: now, calendar: cal))
        XCTAssertEqual([cal.component(.year, from: e), cal.component(.month, from: e), cal.component(.day, from: e)], [2026, 12, 15])
    }
}
