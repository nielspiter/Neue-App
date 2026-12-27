import XCTest
@testable import Startbahn

/// Runde 17: Hin- und Rückreise am selben oder nächsten Tag (X1 bis X6 aus dem Prüfbericht). Die Regel dazu steht in `REISEREGEL.md`, „Wo eine neue
/// Reise beginnt“.
@MainActor
final class Runde17Tests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ arr: Date) -> Flight {
        Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: arr)
    }

    private func thema(_ flights: [Flight], _ at: Date) -> String {
        switch StartPage.of(flights, now: at) {
        case .empty: return "leer"
        case .cancelled(let f): return "ohne einen " + f.number
        case .landed(let f): return "gelandet " + f.number
        case .stranded(let f, let next): return "gestrandet " + f.number + " " + next.number
        case .next(let f): return f.number
        }
    }

    private func logbuch(_ flights: [Flight], _ at: Date) -> Set<String> { Set(Plan.flown(flights, now: at).map(\.number)) }

    private func erinnert(_ f: Flight, in flights: [Flight], _ at: Date) -> Bool {
        ReminderPlanner.plans(flights: flights, now: at).contains { $0.id.hasSuffix(f.uuid.uuidString) }
    }

    /// Wien–Frankfurt–Hamburg und abends zurück, eine Buchung je Richtung.
    private func tagesreise(_ day: Int, _ n: Int) -> [Flight] {
        let all = [flug("OS\(n)1", "VIE", "FRA", wien(day, 6, 42), wien(day, 8, 0)), flug("LH\(n)2", "FRA", "HAM", wien(day, 9, 30), wien(day, 10, 35)),
                   flug("LH\(n)3", "HAM", "FRA", wien(day, 17, 0), wien(day, 18, 6)), flug("OS\(n)4", "FRA", "VIE", wien(day, 19, 30), wien(day, 20, 54))]
        all[1].bookedTogether = true
        all[3].bookedTogether = true
        return all
    }

    // MARK: X1

    /// Ersatz nach Köln, mit der Bahn nach Frankfurt, abends zurück: Der Rückflug ist kein Teil des Ersatzwegs.
    func testReturnFlightIsNoPartOfTheDetour() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), ersatz = flug("OS21", "VIE", "CGN", wien(14, 7, 20), wien(14, 9, 0))
        let hin = flug("LH12", "FRA", "HAM", wien(14, 13, 0), wien(14, 14, 5)), rück = flug("LH13", "HAM", "FRA", wien(14, 18, 0), wien(14, 19, 5))
        let heim = flug("OS14", "FRA", "VIE", wien(14, 21, 0), wien(14, 22, 24)), all = [aus, ersatz, hin, rück, heim]
        aus.disruption = .cancellation
        XCTAssertEqual(thema(all, wien(14, 9, 30)), "LH12")
        XCTAssertEqual(thema(all, wien(14, 15, 0)), "LH13")
        XCTAssertEqual(logbuch(all, wien(15, 2, 0)), ["OS21", "LH12", "LH13", "OS14"])
        for f in all { XCTAssertEqual(erinnert(f, in: all, wien(13, 12, 0)), f.uuid != aus.uuid, f.number) }
        XCTAssertEqual(Plan.used(all, now: wien(14, 5, 0)), 4)
    }

    /// Dasselbe mit einer Nacht dazwischen und Gatwick statt Heathrow.
    func testReturnFlightIsNoPartOfTheDetourNextDay() {
        let aus = flug("LX1", "ZRH", "LHR", wien(14, 7, 0), wien(14, 8, 50)), ersatz = flug("LX2", "ZRH", "LGW", wien(14, 8, 0), wien(14, 9, 45))
        let hin = flug("EI3", "LHR", "DUB", wien(14, 14, 0), wien(14, 15, 20)), rück = flug("EI4", "DUB", "LHR", wien(15, 9, 0), wien(15, 10, 20))
        let heim = flug("LX5", "LHR", "ZRH", wien(15, 12, 30), wien(15, 14, 10)), all = [aus, ersatz, hin, rück, heim]
        aus.disruption = .cancellation
        XCTAssertEqual(thema(all, wien(14, 10, 0)), "EI3")
        XCTAssertEqual(logbuch(all, wien(16, 0, 0)), ["LX2", "EI3", "EI4", "LX5"])
    }

    // MARK: X2

    /// Heute etwas Verspätung, der Anschluss passt, morgen dieselbe Reise: Nichts wird mit morgen verknüpft, und „Rechte“ nennt keinen Betrag.
    func testDelayNeverLinksToTomorrow() {
        for minuten in [30, 45, 120] {
            for mitAnkunft in [false, true] {
                let heute = tagesreise(14, 1), morgen = tagesreise(15, 2), all = heute + morgen, spät = Double(minuten) * 60
                if mitAnkunft { heute[0].setArrival(heute[0].scheduledArrival + spät) } else { heute[0].setNewDeparture(heute[0].scheduledDeparture + spät) }
                Plan.relink(after: heute[0], in: all)
                XCTAssertTrue(all.allSatisfy { $0.replacedBy == nil }, "\(minuten)")
                if minuten < 90 {
                    XCTAssertEqual(thema(all, wien(14, 8, 50)), "LH12", "\(minuten)")
                    XCTAssertEqual(Plan.used(all, now: wien(14, 5, 0)), 8)
                }
                for f in heute[2...] + morgen { f.setArrival(f.scheduledArrival) }
                Plan.relink(after: heute[0], in: all)
                for f in heute { XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0, "\(minuten) \(f.number)") }
            }
        }
    }

    /// „Mitgeflogen: Nein“ und morgen dieselbe Reise: Der Flug von morgen ist nicht der neue Anschluss.
    func testNotFlownNeverLinksToTomorrow() {
        let heute = tagesreise(14, 1), morgen = tagesreise(15, 2), all = heute + morgen
        for f in [heute[0], heute[2], heute[3]] + morgen { f.setArrival(f.scheduledArrival) }
        Claim.answerFlew(false, for: heute[1], in: all)
        XCTAssertTrue(all.allSatisfy { $0.replacedBy == nil })
        for f in heute { XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0, f.number) }
    }

    /// Annulliert, „Ersatzflug: Ja“, aber keiner eingetragen: Die Ankunft von morgen belegt nichts.
    func testRerouteYesTakesNothingFromTomorrow() {
        for i in [0, 2] {
            let heute = tagesreise(14, 1), morgen = tagesreise(15, 2), all = heute + morgen
            heute[i].disruption = .cancellation
            heute[i].cancellationNoticeDays = 1
            heute[i].cause = .airline
            heute[i].rerouted = true
            for f in heute where !f.isGrounded { if i == 2 && f.number == "OS14" { continue }; f.setArrival(f.scheduledArrival) }
            for f in morgen { f.setArrival(f.scheduledArrival) }
            if i == 0 { heute[1].actualArrival = nil }
            Plan.relink(after: heute[i], in: all)
            let claim = Trips(all).claim(of: heute[i])
            XCTAssertTrue(Set(claim.flights.map(\.number)).isDisjoint(with: morgen.map(\.number)), "\(claim.flights.map(\.number))")
        }
    }

    /// Morgen steht nur derselbe Anschlussflug noch einmal da: Ein knapper Umstieg heute verknüpft ihn nicht.
    func testShortConnectionNeverLinksToTheNextDay() {
        let heute = tagesreise(14, 1), morgen = flug("LH22", "FRA", "HAM", wien(15, 9, 30), wien(15, 10, 35)), all = [heute[0], heute[1], morgen]
        heute[0].setArrival(wien(14, 8, 50))
        XCTAssertNotNil(Plan.tooShort(heute[1], in: all))
        Plan.relink(after: heute[0], in: all)
        XCTAssertNil(heute[1].replacedBy)
    }

    /// Erst „Nein“ für heute, dann „Ja“ für den Flug von morgen: Auch andersherum gehören sie nicht zusammen.
    func testFlownTomorrowIsNoReplacementForToday() {
        let heute = tagesreise(14, 1), morgen = tagesreise(15, 2), all = heute + morgen
        Claim.answerFlew(false, for: heute[1], in: all)
        Claim.answerFlew(true, for: morgen[1], in: all)
        XCTAssertNil(heute[1].replacedBy)
    }

    /// Der Ersatz kam zu spät, oder morgen geht es über München: Auch dann gehört kein Flug von morgen zum Fall von heute.
    func testLateReplacementAndDetourTakeNothingFromTomorrow() {
        for umweg in [false, true] {
            let heute = tagesreise(14, 1), ersatz = flug("OS19", "VIE", "FRA", wien(14, 9, 0), wien(14, 10, 24))
            let über = [flug("LH31", "VIE", "MUC", wien(15, 6, 0), wien(15, 7, 0)), flug("LH32", "MUC", "FRA", wien(15, 8, 0), wien(15, 9, 0))]
            let morgen = umweg ? über : tagesreise(15, 2), all = heute + (umweg ? [] : [ersatz]) + morgen
            heute[0].disruption = .cancellation
            heute[0].rerouted = true
            for f in heute[2...] + morgen { f.setArrival(f.scheduledArrival) }
            if !umweg { ersatz.setArrival(ersatz.scheduledArrival) }
            for f in heute { XCTAssertTrue(Set(Trips(all).claim(of: f).flights.map(\.number)).isDisjoint(with: morgen.map(\.number)), "\(umweg) \(f.number)") }
        }
    }

    /// Ein später noch am selben Tag eingetragener Flug auf derselben Strecke bleibt der neue Anschluss, auch mit der Reise von morgen daneben.
    func testReplacementOnTheSameDayStillCounts() {
        let heute = tagesreise(14, 1), neu = flug("LH19", "FRA", "HAM", wien(14, 12, 0), wien(14, 13, 5)), all = heute + [neu] + tagesreise(15, 2)
        heute[0].setNewDeparture(heute[0].scheduledDeparture + 7200)
        Plan.relink(after: heute[0], in: all)
        XCTAssertEqual(heute[1].replacedBy, neu.uuid)
        XCTAssertEqual(thema(all, wien(14, 10, 30)), "LH19")
    }

    // MARK: X3

    /// Tagesreise, der Rückflug kommt nach dem Abflug des Anschlusses an: Der Flug vom Morgen führt nicht zum Rückflug am Abend.
    func testMissedConnectionOnTheWayBack() {
        let all = tagesreise(14, 1)
        all[2].setNewDeparture(all[2].scheduledDeparture + 7200)
        XCTAssertEqual(thema(all, wien(14, 20, 0)), "LH13")
        XCTAssertEqual(thema(all, wien(14, 20, 30)), "gestrandet LH13 OS14")
        XCTAssertEqual(logbuch(all, wien(15, 2, 0)), ["OS11", "LH12", "LH13"])
        let neu = flug("OS19", "FRA", "VIE", wien(14, 21, 30), wien(14, 22, 54)), mit = all + [neu]
        Plan.lostFlight(replacedBy: neu, in: mit).map { Plan.replace($0, with: neu, in: mit) }
        XCTAssertEqual(all[3].replacedBy, neu.uuid)
        XCTAssertEqual(Plan.used(mit, now: wien(14, 5, 0)), 4)
        XCTAssertEqual(logbuch(mit, wien(15, 2, 0)), ["OS11", "LH12", "LH13", "OS19"])
    }

    /// Dort reicht die Zeit gerade nicht mehr: Der Start fragt nach dem Anschluss am Abend.
    func testShortConnectionOnTheWayBack() {
        let all = tagesreise(14, 1)
        all[2].setNewDeparture(all[2].scheduledDeparture + 3900)
        XCTAssertEqual(StartPage.perhapsMissed(all[3], in: all, now: wien(14, 19, 20))?.number, "LH13")
    }

    // MARK: X4

    /// Der Ersatz landet nach dem Abflug nach New York, umgebucht nach Newark: Dort sitzt man.
    func testNewConnectionToTheNeighbourAirport() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), ersatz = flug("OS21", "VIE", "FRA", wien(14, 9, 30), wien(14, 10, 50))
        let weg = flug("LH400", "FRA", "JFK", wien(14, 10, 10), wien(14, 18, 50)), neu = flug("UA961", "FRA", "EWR", wien(14, 13, 0), wien(14, 21, 40))
        let all = [aus, ersatz, weg, neu]
        aus.disruption = .cancellation
        XCTAssertEqual(thema(all, wien(14, 11, 0)), "UA961")
        XCTAssertEqual(thema(all, wien(14, 15, 0)), "UA961")
        XCTAssertEqual(logbuch(all, wien(15, 2, 0)), ["OS21", "UA961"])
    }

    // MARK: X5

    /// Der Ersatz landet erst nach dem Abflug des Anschlusses, und das anderswo: Den Anschluss hat man sicher nicht erreicht.
    func testLateReplacementAtTheNeighbourAirport() {
        for an in [wien(14, 10, 24), wien(14, 9, 10)] {
            let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), ersatz = flug("OS21", "VIE", "CGN", an.addingTimeInterval(-6000), an)
            let weg = flug("LH12", "FRA", "HAM", wien(14, 9, 30), wien(14, 10, 35)), all = [aus, ersatz, weg]
            aus.disruption = .cancellation
            XCTAssertFalse(logbuch(all, wien(15, 2, 0)).contains("LH12"))
            for minute in stride(from: 0, to: 240, by: 10) { XCTAssertNotEqual(thema(all, wien(14, 8, 30).addingTimeInterval(Double(minute) * 60)), "LH12") }
            let neu = flug("LH19", "FRA", "HAM", wien(14, 15, 0), wien(14, 16, 5)), mit = all + [neu]
            XCTAssertEqual(thema(mit, wien(14, 13, 0)), "LH19")
            XCTAssertEqual(logbuch(mit, wien(15, 2, 0)), ["OS21", "LH19"])
        }
    }

    /// Knapp mit der Bahn zu schaffen oder nicht: Das weiß die App nicht und fragt.
    func testPerhapsReachedByTrainIsAsked() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), ersatz = flug("OS21", "VIE", "CGN", wien(14, 6, 20), wien(14, 8, 0))
        let hin = flug("LH12", "FRA", "HAM", wien(14, 9, 45), wien(14, 10, 50)), all = [aus, ersatz, hin]
        aus.disruption = .cancellation
        XCTAssertEqual(Journey(all).seat(hin), .open)
        XCTAssertEqual(Plan.unsure(all, now: wien(15, 2, 0)).map(\.number), ["LH12"])
    }

    // MARK: X6

    /// „Mitgeflogen: Ja“ nimmt den Hinweis „Anschluss gefährdet“ weg.
    func testFlownIsNoLongerAtRisk() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), hin = flug("LH400", "FRA", "JFK", wien(14, 10, 10), wien(14, 18, 50)), all = [aus, hin]
        aus.disruption = .cancellation
        XCTAssertEqual(Plan.risk(for: hin, in: all)?.uuid, aus.uuid)
        XCTAssertEqual(Journey(all).seat(hin), .open)
        hin.flew = true
        XCTAssertNil(Plan.risk(for: hin, in: all))
        XCTAssertEqual(HeadLine.of(hin, link: nil, flights: all, now: wien(14, 12, 0)).flag, "")
    }

    // MARK: Aus dem Vergleichsmodell

    /// Zug zum Anschluss, ihn trotzdem verpasst, neuer Flug noch am selben Tag: Der neue gilt.
    func testMissedAfterTheTrain() {
        for ziel in ["HAM", "BRE"] {
            let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), weg = flug("LH12", "FRA", "HAM", wien(14, 13, 0), wien(14, 14, 5))
            let neu = flug("LH19", "FRA", ziel, wien(14, ziel == "HAM" ? 18 : 13, 30), wien(14, ziel == "HAM" ? 19 : 14, 35)), all = [aus, weg, neu]
            aus.disruption = .cancellation
            aus.rerouted = false
            XCTAssertFalse(logbuch(all, wien(15, 2, 0)).contains("LH12"), ziel)
            XCTAssertEqual(Journey(all).seat(weg), .no, ziel)
            XCTAssertEqual(Plan.used(all, now: wien(14, 5, 0)), 1, ziel)
            XCTAssertEqual(thema(all, neu.departure.addingTimeInterval(120)), "LH19", ziel)
        }
    }

    /// Lange Pause nach dem Ausfall, aber danach geht es noch einmal ab demselben Ort los: Die App behauptet nichts und fragt.
    func testContradictionIsAsked() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 0), wien(14, 7, 20)), hin = flug("LH12", "FRA", "HAM", wien(14, 13, 0), wien(14, 14, 5))
        let später = flug("LH19", "FRA", "HAM", wien(15, 8, 0), wien(15, 9, 5)), all = [aus, hin, später]
        aus.disruption = .cancellation
        XCTAssertEqual(logbuch([aus, hin], wien(16, 0, 0)), ["LH12"])
        XCTAssertEqual(logbuch(all, wien(16, 0, 0)), ["LH19"])
        XCTAssertEqual(Plan.unsure(all, now: wien(16, 0, 0)).map(\.number), ["LH12"])
    }

    /// Über Kopenhagen weiter statt über Hamburg zurück: Im geplanten Rückflug ab Frankfurt saß man kaum, denn der nächste Flug beginnt in Kopenhagen.
    func testReturnFlightDuringTheDetourIsAsked() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 30), wien(14, 7, 50)), ersatz = flug("OS21", "VIE", "FRA", wien(14, 17, 0), wien(14, 18, 20))
        let weg = flug("LH12", "FRA", "HAM", wien(14, 9, 0), wien(14, 10, 5)), zurück = flug("LH13", "HAM", "FRA", wien(14, 18, 40), wien(14, 19, 45)), heim = flug("OS14", "FRA", "VIE", wien(15, 0, 30), wien(15, 1, 50))
        let nord = flug("SK5", "FRA", "CPH", wien(14, 20, 20), wien(14, 21, 45)), süd = flug("SK6", "CPH", "HAM", wien(15, 1, 10), wien(15, 2, 5)), all = [aus, ersatz, weg, zurück, heim, nord, süd]
        aus.disruption = .cancellation
        XCTAssertEqual(Journey(all).seat(heim), .open)
        XCTAssertEqual(thema(all, wien(15, 1, 20)), "SK6")
    }

    /// Der zweite Teil des Umwegs wurde selbst ersetzt und kam zu spät: Der verpasste Anschluss bleibt nicht das Thema.
    func testReplacedPartOfTheDetourIsNoReturn() {
        let aus = flug("LH1", "BER", "MUC", wien(14, 6, 0), wien(14, 7, 10)), eins = flug("KL2", "BER", "AMS", wien(14, 8, 0), wien(14, 9, 20)), zwei = flug("KL3", "AMS", "MUC", wien(14, 11, 0), wien(14, 12, 25))
        let neu = flug("KL4", "AMS", "MUC", wien(14, 16, 0), wien(14, 17, 25)), weg = flug("LH5", "MUC", "LAX", wien(14, 10, 30), wien(14, 22, 30))
        let ab = flug("LH6", "MUC", "ORD", wien(14, 20, 0), wien(15, 5, 0)), an = flug("UA7", "ORD", "LAX", wien(15, 8, 0), wien(15, 12, 30)), all = [aus, eins, zwei, neu, weg, ab, an]
        aus.disruption = .cancellation
        eins.setNewDeparture(eins.scheduledDeparture + 10_800)
        Plan.replace(zwei, with: neu, in: all)
        XCTAssertEqual(thema(all, wien(14, 18, 0)), "LH6")
        XCTAssertEqual(thema(all, wien(14, 21, 0)), "LH6")
        XCTAssertEqual(logbuch(all, wien(16, 0, 0)), ["KL2", "KL4", "LH6", "UA7"])
    }

    /// Man sitzt nach den Einträgen gerade in einem Flug: Er geht vor einem, bei dem es niemand weiß.
    func testSeatInTheAirComesFirst() {
        let aus = flug("OS11", "VIE", "FRA", wien(14, 6, 42), wien(14, 8, 0)), hin = flug("LH12", "FRA", "HAM", wien(14, 10, 0), wien(14, 11, 5))
        let rück = flug("LH13", "HAM", "FRA", wien(14, 20, 0), wien(14, 21, 5)), heim = flug("OS14", "FRA", "VIE", wien(15, 0, 30), wien(15, 1, 50))
        let neu = flug("EW5", "CGN", "HAM", wien(15, 1, 0), wien(15, 2, 0)), all = [aus, hin, rück, heim, neu]
        aus.disruption = .cancellation
        aus.rerouted = false
        XCTAssertEqual(thema(all, wien(15, 1, 10)), "EW5")
    }

    /// Ohne jede Störung bleibt alles, wie es war: Tagesreisen an zwei Tagen hintereinander.
    func testOrdinaryDayTripsStayAsTheyAre() {
        let all = tagesreise(14, 1) + tagesreise(15, 2)
        for f in all {
            XCTAssertEqual(thema(all, f.departure.addingTimeInterval(-60)), f.number)
            XCTAssertEqual(thema(all, f.departure.addingTimeInterval(600)), f.number)
            XCTAssertTrue(erinnert(f, in: all, wien(13, 0, 0)))
        }
        XCTAssertEqual(Plan.used(all, now: wien(14, 5, 0)), 8)
        XCTAssertEqual(logbuch(all, wien(16, 0, 0)).count, 8)
    }
}
