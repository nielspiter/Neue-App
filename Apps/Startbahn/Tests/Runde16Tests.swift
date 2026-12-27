import XCTest
@testable import Startbahn

/// Runde 16: Abläufe aus dem Prüfbericht (W1 bis W9) als feste Fälle. Die Regel steht in `REISEREGEL.md`, die Zufallsreisen dazu in
/// `ReisemodellTests`.
@MainActor
final class Runde16Tests: XCTestCase {
    private let zone = TimeZone(identifier: "Europe/Vienna")
    private let arten = [Eu261.Disruption.cancellation, .deniedBoarding]

    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone!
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

    // MARK: W1

    /// Wien–Frankfurt–Hamburg und abends zurück.
    private func pendler(_ day: Int, _ n: Int) -> [Flight] {
        [flug("OS\(n)1", "VIE", "FRA", wien(day, 6, 40), wien(day, 8, 0)), flug("LH\(n)2", "FRA", "HAM", wien(day, 10, 0), wien(day, 11, 5)),
         flug("LH\(n)3", "HAM", "FRA", wien(day, 18, 0), wien(day, 19, 5)), flug("OS\(n)4", "FRA", "VIE", wien(day, 20, 30), wien(day, 21, 50))]
    }

    /// Der Ersatz lässt 30 bis 60 Minuten Umstieg, und dieselbe Reise steht in den nächsten Tagen noch einmal da: Nichts von heute verschwindet.
    func testNextTripOnTheSameRouteIsNoReplacement() {
        for art in arten {
            for tage in 1...4 {
                for minuten in [30, 40, 50, 60, 70] {
                    let heute = pendler(14, 1), an = wien(14, 10, 0).addingTimeInterval(Double(-minuten) * 60), neu = flug("OS9", "VIE", "FRA", an.addingTimeInterval(-4800), an)
                    let all = heute + [neu] + pendler(14 + tage, 2)
                    heute[0].disruption = art
                    XCTAssertEqual(thema(all, wien(14, 9, 31)), "\(minuten)" == "30" ? "LH12" : thema(all, an))
                    XCTAssertEqual(thema(all, an), "LH12", "\(tage) Tage, \(minuten) Minuten")
                    XCTAssertEqual(Plan.used(all, now: wien(14, 5, 0)), 8)
                    XCTAssertEqual(Plan.flown(all, now: wien(14, 23, 0)).map(\.number), ["LH12", "LH13", "OS14", "OS9"])
                }
            }
        }
    }

    /// Gar kein Ersatz, und morgen dieselbe Tagesreise: Der Flug von morgen ist keiner. Auch nicht bei „Ersatzflug: Nein“.
    func testTomorrowsTripIsNoReplacement() {
        for antwort in [nil, false] as [Bool?] {
            let heute = pendler(14, 1), all = heute + pendler(15, 2)
            heute[0].disruption = .cancellation
            heute[0].rerouted = antwort
            XCTAssertEqual(thema(all, wien(14, 6, 0)), "ohne einen OS11")
            XCTAssertEqual(Set(StartPage.upcoming(all, now: wien(14, 6, 0)).prefix(3).map(\.number)), ["LH12", "LH13", "OS14"])
            XCTAssertFalse(Set(Plan.flown(all, now: wien(16, 0, 0)).map(\.number)).isDisjoint(with: ["OS21"]))
        }
        // „Nein“ gilt auch, wenn sonst nichts gegen den Flug von morgen spricht.
        let a = flug("OS1", "VIE", "FRA", wien(14, 8, 0), wien(14, 9, 20)), b = flug("OS2", "VIE", "FRA", wien(15, 8, 0), wien(15, 9, 20))
        a.disruption = .cancellation
        XCTAssertEqual(thema([a, b], wien(14, 7, 0)), "OS2")
        a.rerouted = false
        XCTAssertEqual(thema([a, b], wien(14, 7, 0)), "ohne einen OS1")
    }

    // MARK: W2

    /// Auf morgen früh verschoben und das Blatt neu geöffnet: Eine andere Uhrzeit bleibt morgen.
    func testClockKeepsTomorrow() {
        let plan = wien(24, 20, 0)
        for (h, m) in [(9, 0), (12, 0), (18, 0)] {
            var uhr = ClockChoice()
            uhr.set(wien(25, 7, 0), plan: plan, in: zone)
            XCTAssertEqual(uhr.pick(wien(25, h, m), was: wien(25, 7, 0), plan: plan, in: zone), wien(25, h, m))
        }
        // Eben erst über Mitternacht gerückt: zurück auf den geplanten Tag.
        var uhr = ClockChoice()
        uhr.set(wien(25, 0, 20), plan: wien(24, 23, 50), in: zone)
        XCTAssertEqual(uhr.pick(wien(25, 23, 40), was: wien(25, 0, 20), plan: wien(24, 23, 50), in: zone), wien(24, 23, 40))
    }

    // MARK: W3

    /// Der Ersatz landet erst nach dem Abflug von LH 400: Man steht in Frankfurt.
    func testLateReplacementStrands() {
        for art in arten {
            for bekannt in [false, true] {
                let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15)), neu = flug("OS113", "VIE", "FRA", wien(24, 9, 5), wien(24, 10, 30))
                let b = flug("LH400", "FRA", "JFK", wien(24, 10, 0), wien(24, 19, 0)), all = [a, neu, b]
                a.disruption = art
                XCTAssertEqual(thema(all, wien(24, 8, 30)), "OS113")
                XCTAssertEqual(thema(all, wien(24, 10, 15)), "OS113", "noch in der Luft")
                if bekannt { neu.setArrival(wien(24, 10, 30)) }
                for h in [11, 15] { XCTAssertEqual(thema(all, wien(24, h, 0)), "gestrandet OS113 LH400") }
                XCTAssertNotEqual(thema(all, wien(24, 19, 30)), "gelandet LH400")
                XCTAssertEqual(Plan.flown(all, now: wien(26, 0, 0)).map(\.number), ["OS113"])
                XCTAssertEqual(FlightDetailView.mark(b, flights: all, now: wien(24, 11, 0)).text, T("state.gone"))
                XCTAssertFalse(ReminderPlanner.plans(flights: all, now: wien(22, 0, 0)).contains { $0.id.contains(b.uuid.uuidString) })
                XCTAssertEqual(Plan.lostConnection(from: neu, to: b).buffer, .gone)
                // Weiter über London: Auch das ist der neue Anschluss.
                let eins = flug("BA1", "FRA", "LHR", wien(24, 12, 30), wien(24, 14, 10)), zwei = flug("BA2", "LHR", "JFK", wien(24, 16, 0), wien(25, 0, 0)), weiter = all + [eins, zwei]
                XCTAssertEqual([11, 13, 15, 23].map { thema(weiter, wien(24, $0, 0)) }, ["BA1", "BA1", "BA2", "BA2"])
                XCTAssertEqual(Plan.flown(weiter, now: wien(26, 0, 0)).map(\.number), ["OS113", "BA1", "BA2"])
            }
        }
        // Landet er viele Stunden danach, gibt es den Umstieg trotzdem noch zu zeigen.
        let spaet = flug("OS115", "VIE", "FRA", wien(24, 14, 0), wien(24, 15, 20)), b = flug("LH400", "FRA", "JFK", wien(24, 10, 0), wien(24, 19, 0))
        XCTAssertEqual(Plan.lostConnection(from: spaet, to: b).buffer, .gone)
    }

    // MARK: W4

    /// Mit Zug oder Bus dazwischen: Der eingetragene Flug ist das Thema, der ausgefallene steht darunter. Für Geld nimmt die App nichts an.
    func testReplacementFromAnotherAirport() {
        let wege = [[flug("LH410", "MUC", "JFK", wien(24, 15, 0), wien(25, 0, 5))],
                    [flug("BA1", "VIE", "LHR", wien(24, 9, 0), wien(24, 11, 30)), flug("BA2", "LGW", "JFK", wien(24, 14, 30), wien(24, 22, 40))],
                    [flug("OS89", "VIE", "EWR", wien(24, 11, 0), wien(24, 21, 0))]]
        for art in arten {
            for weg in wege {
                for antwort in [nil, true] as [Bool?] {
                    let a = flug("OS87", "VIE", "JFK", wien(24, 9, 30), wien(24, 19, 30)), all = [a] + weg
                    a.disruption = art
                    a.rerouted = antwort
                    for h in [8, 14, 17] {
                        let now = wien(24, h, 0), soll = weg.first { $0.arrival > now }!.number
                        XCTAssertEqual(thema(all, now), soll, "um \(h)")
                        XCTAssertEqual(StartPage.grounded(all, now: now).map(\.number), ["OS87"])
                    }
                    XCTAssertEqual(Plan.flown(all, now: wien(27, 0, 0)).map(\.number), weg.map(\.number), "einmal gezählt")
                }
            }
        }
        // Ein Flug in eine andere Richtung ist kein Ersatz, und wer nur ein Stück weit kommt, sucht danach weiter.
        let a = flug("OS87", "VIE", "JFK", wien(24, 9, 30), wien(24, 19, 30)), ost = flug("OS9", "VIE", "IST", wien(24, 14, 0), wien(24, 16, 10))
        a.disruption = .cancellation
        XCTAssertEqual(thema([a, ost], wien(24, 8, 0)), "ohne einen OS87")
        XCTAssertEqual(thema([a, ost], wien(24, 15, 0)), "OS9", "wer fliegt, sucht keinen Ersatz")
        let halb = flug("BA1", "VIE", "LHR", wien(24, 11, 0), wien(24, 13, 30))
        XCTAssertEqual([12, 14].map { thema([a, halb], wien(24, $0, 0)) }, ["BA1", "ohne einen OS87"])
    }

    // MARK: W5

    /// Der zweite Teil des Umwegs fällt aus: bis zur ersten Landung der erste, dann der ausgefallene.
    func testSecondPartOfTheDetourFails() {
        for art in arten {
            let a = flug("OS87", "VIE", "JFK", wien(24, 9, 30), wien(24, 19, 30))
            let eins = flug("BA1", "VIE", "LHR", wien(24, 11, 0), wien(24, 13, 30)), zwei = flug("BA2", "LHR", "JFK", wien(24, 15, 30), wien(24, 23, 30))
            a.disruption = art
            zwei.disruption = art
            XCTAssertEqual([8, 12, 14, 18].map { thema([a, eins, zwei], wien(24, $0, 0)) }, ["BA1", "BA1", "ohne einen BA2", "ohne einen BA2"])
            // Mit dessen Ersatz geht es weiter.
            let drei = flug("BA3", "LHR", "JFK", wien(24, 18, 0), wien(25, 2, 0))
            XCTAssertEqual([12, 14, 20].map { thema([a, eins, zwei, drei], wien(24, $0, 0)) }, ["BA1", "BA3", "BA3"])
        }
    }

    // MARK: W6, W9

    /// OS 111 aus, kein Ersatz: Nach New York kam er nur mit LH 400, also zählt auch Chicago neun Stunden später nicht. Gefragt wird nach beiden.
    func testLogbookStopsWhereTheChainBroke() {
        let now = wien(28, 0, 0)
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15)), b = flug("LH400", "FRA", "JFK", wien(24, 10, 0), wien(24, 18, 50)), c = flug("AA1", "JFK", "ORD", wien(25, 3, 50), wien(25, 6, 30))
            a.disruption = art
            XCTAssertEqual(Plan.flown([a, b, c], now: now).map(\.number), [])
            XCTAssertEqual(Plan.unsure([a, b, c], now: now).map(\.number), ["LH400", "AA1"])
            XCTAssertEqual(HeadLine.of(b, link: nil, flights: [a, b, c], now: wien(24, 12, 0)).flag, T("state.risk"), "nicht „unterwegs“")
            // Mit dem Zug nach Frankfurt: eine Antwort genügt für beide.
            b.flew = true
            XCTAssertEqual(Plan.flown([a, b, c], now: now).map(\.number), ["LH400", "AA1"])
            XCTAssertEqual(Plan.unsure([a, b, c], now: now).map(\.number), [])
            b.flew = false
            XCTAssertEqual(Plan.flown([a, b, c], now: now).map(\.number), [])
        }
        // Ohne Ausfall: OS 111 kam zu spät, LH 400 ist weg, nichts Neues eingetragen.
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15)), b = flug("LH400", "FRA", "JFK", wien(24, 10, 0), wien(24, 18, 50)), c = flug("AA1", "JFK", "ORD", wien(25, 3, 50), wien(25, 6, 30))
        a.setArrival(wien(24, 12, 0))
        XCTAssertEqual(Plan.flown([a, b, c], now: now).map(\.number), ["OS111"])
        XCTAssertEqual(Plan.unsure([a, b, c], now: now).map(\.number), ["AA1"])
        // Gewöhnlich: Es gibt nichts zu fragen.
        a.setArrival(wien(24, 8, 20))
        XCTAssertEqual(Plan.flown([a, b, c], now: now).count, 3)
        XCTAssertEqual(Plan.unsure([a, b, c], now: now).count, 0)
    }

    // MARK: W7

    /// Getrennt gebucht macht für den Sitz keinen Unterschied.
    func testSeparateBookingIsCoveredToo() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 0), wien(24, 7, 25)), b = flug("LH400", "FRA", "JFK", wien(24, 9, 0), wien(24, 17, 50)), neu = flug("OS87", "VIE", "JFK", wien(24, 10, 0), wien(24, 20, 0))
            a.disruption = art
            b.bookedTogether = false
            for h in [5, 8, 12, 18] { XCTAssertEqual(thema([a, b, neu], wien(24, h, 0)), "OS87") }
            XCTAssertFalse(ReminderPlanner.plans(flights: [a, b, neu], now: wien(22, 0, 0)).contains { $0.id.contains(b.uuid.uuidString) })
            XCTAssertNil(Plan.detour(for: a, in: [b, neu]), "die Rechte nehmen das nicht an")
        }
    }

    // MARK: W8

    /// Abflug 00:30, der Ersatz flog am Vorabend.
    func testReplacementOnTheEveningBefore() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(25, 0, 30), wien(25, 2, 0)), neu = flug("OS109", "VIE", "FRA", wien(24, 20, 0), wien(24, 21, 30))
            a.disruption = art
            XCTAssertEqual([19, 21, 22, 23].map { thema([a, neu], wien(24, $0, 0)) }, ["OS109", "OS109", "gelandet OS109", "gelandet OS109"])
            XCTAssertEqual(thema([a, neu], wien(25, 1, 0)), "gelandet OS109")
        }
    }

    // MARK: Gewöhnliche Reisen

    /// Ohne Ausfall und ohne verpassten Anschluss bleibt jeder Flug, wie er ist.
    func testOrdinaryTripsKeepEveryFlight() {
        let all = pendler(14, 1) + pendler(15, 2) + pendler(17, 3)
        XCTAssertEqual(Plan.taken(all).map(\.uuid), all.map(\.uuid))
        XCTAssertEqual(Plan.flown(all, now: wien(20, 0, 0)).count, 12)
        XCTAssertEqual(Plan.unsure(all, now: wien(20, 0, 0)).count, 0)
        XCTAssertTrue(all.allSatisfy { Plan.isTaken($0, in: all) && Plan.gone($0, in: all) == nil })
    }
}
