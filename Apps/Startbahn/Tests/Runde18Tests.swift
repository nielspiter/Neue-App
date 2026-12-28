import XCTest
@testable import Startbahn

/// Runde 18: dieselbe Strecke gestern, heute und morgen (Y1 bis Y5 aus dem Prüfbericht). Die Regel dazu steht in `REISEREGEL.md`, „Wo eine neue
/// Reise beginnt“. Jeder Fall steht auch als Spiegelbild da.
@MainActor
final class Runde18Tests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ arr: Date) -> Flight {
        Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: arr)
    }

    /// Früh Wien–Frankfurt, abends zurück.
    private func pendeln(_ day: Int) -> [Flight] {
        [flug("OS\(day)1", "VIE", "FRA", wien(day, 7, 0), wien(day, 8, 24)), flug("OS\(day)2", "FRA", "VIE", wien(day, 19, 0), wien(day, 20, 20))]
    }

    /// Wien–Frankfurt–Hamburg und abends über Frankfurt zurück, eine Buchung je Richtung.
    private func tagesreise(_ day: Int) -> [Flight] {
        let all = [flug("OS\(day)1", "VIE", "FRA", wien(day, 6, 42), wien(day, 8, 0)), flug("LH\(day)2", "FRA", "HAM", wien(day, 9, 30), wien(day, 10, 35)),
                   flug("LH\(day)3", "HAM", "FRA", wien(day, 17, 0), wien(day, 18, 6)), flug("OS\(day)4", "FRA", "VIE", wien(day, 19, 30), wien(day, 20, 54))]
        all[1].bookedTogether = true
        all[3].bookedTogether = true
        return all
    }

    private func aus(_ f: Flight, _ art: Eu261.Disruption = .cancellation) {
        f.disruption = art
        f.cancellationNoticeDays = 0
        f.cause = .airline
        f.rerouted = true
    }

    private func gelandet(_ flights: [Flight]) { for f in flights { f.setArrival(f.scheduledArrival) } }

    private func nummern(_ f: Flight, _ all: [Flight]) -> Set<String> { Set(Trips(all).claim(of: f).flights.map(\.number)) }

    // MARK: Y1

    /// Gestern und heute dieselbe Tagesreise: Fällt heute etwas aus, ist der Flug von gestern nie der Ersatz. Die App fragt nach der Ankunft.
    func testYesterdayIsNeverTheReplacement() {
        for i in [0, 1] {
            for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
                let gestern = pendeln(14), heute = pendeln(15), all = gestern + heute
                gelandet(gestern + heute.filter { $0 !== heute[i] })
                aus(heute[i], art)
                let c = Trips(all).claim(of: heute[i])
                XCTAssertEqual(c.rights.amount, 0, "\(i) \(art)")
                XCTAssertNil(c.input.arrivalDelayMinutes, "\(i) \(art): Das Blatt für die Ankunft öffnet sich")
                XCTAssertEqual(c.arriving.number, heute[i].number)
                XCTAssertTrue(nummern(heute[i], all).isDisjoint(with: gestern.map(\.number)), "\(i) \(art)")
                for f in gestern { XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0, f.number) }
                heute[i].setArrival(heute[i].scheduledArrival + 5 * 3600)
                XCTAssertEqual(Trips(all).claim(of: heute[i]).rights.amount, 250, "\(i) \(art)")
            }
        }
    }

    /// Spiegelbild: gestern ausgefallen, heute dieselbe Reise geflogen. Der Rückweg von gestern steht da, also zählt heute nicht.
    func testTodayIsNoReplacementForYesterday() {
        let gestern = pendeln(14), heute = pendeln(15), all = gestern + heute
        gelandet([gestern[1]] + heute)
        aus(gestern[0])
        XCTAssertNil(Trips(all).claim(of: gestern[0]).input.arrivalDelayMinutes)
        XCTAssertTrue(nummern(gestern[0], all).isDisjoint(with: heute.map(\.number)))
    }

    /// Der Ersatz ging nach Köln und ist eingetragen; auch auf langen Strecken gilt der ganze Betrag erst nach der Ankunft.
    func testYesterdayStaysOutWithDetourAndOnLongRoutes() {
        let gestern = pendeln(14), heute = pendeln(15), köln = flug("OS99", "VIE", "CGN", wien(15, 9, 0), wien(15, 10, 40)), all = gestern + heute + [köln]
        gelandet(gestern + [heute[1], köln])
        aus(heute[0])
        XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 0)
        XCTAssertTrue(nummern(heute[0], all).isDisjoint(with: gestern.map(\.number)))
        for (ab, ziel, dauer, betrag) in [("VIE", "MAD", 3.0, 400), ("FRA", "JFK", 9.0, 600)] {
            let hin = flug("LH1", ab, ziel, wien(13, 8, 0), wien(13, 8, 0) + dauer * 3600), her = flug("LH2", ziel, ab, wien(14, 8, 0) - dauer * 3600, wien(14, 8, 0))
            let neu = flug("LH3", ab, ziel, wien(14, 13, 0), wien(14, 13, 0) + dauer * 3600), all = [hin, her, neu]
            gelandet([hin, her])
            aus(neu)
            XCTAssertEqual(Trips(all).claim(of: neu).rights.amount, 0, ziel)
            XCTAssertNil(Trips(all).claim(of: neu).input.arrivalDelayMinutes, ziel)
            neu.setArrival(neu.scheduledArrival + 5 * 3600)
            XCTAssertEqual(Trips(all).claim(of: neu).rights.amount, betrag, ziel)
        }
    }

    /// Ein echter Ersatz vom Vorabend bleibt Teil des Falls. Einer vom Morgen davor, ohne Rückweg, ist unklar: Die App fragt.
    func testEveningBeforeStillCounts() {
        for (stunde, zählt) in [(17, true), (14, true), (7, false)] {
            let vorher = flug("OS55", "VIE", "FRA", wien(14, stunde, 0), wien(14, stunde + 1, 24)), heute = pendeln(15), all = [vorher] + heute
            gelandet([vorher, heute[1]])
            aus(heute[0])
            XCTAssertEqual(nummern(heute[0], all).contains("OS55"), zählt, "\(stunde)")
            XCTAssertEqual(Trips(all).claim(of: heute[0]).input.arrivalDelayMinutes == nil, !zählt, "\(stunde)")
        }
        // Auch mit einer Reise am Tag davor: Danach war man wieder in Wien.
        let gestern = [flug("OS51", "VIE", "FRA", wien(14, 6, 0), wien(14, 7, 24)), flug("OS52", "FRA", "VIE", wien(14, 12, 0), wien(14, 13, 20))]
        let vorabend = flug("OS55", "VIE", "FRA", wien(14, 17, 0), wien(14, 18, 24)), heute = pendeln(15), all = gestern + [vorabend] + heute
        gelandet(gestern + [vorabend, heute[1]])
        aus(heute[0])
        XCTAssertEqual(nummern(heute[0], all).intersection(["OS51", "OS52", "OS55"]), ["OS55"])
    }

    /// Mit Umstieg: Fällt der Anschluss aus, gehören weder gestern noch morgen dazu.
    func testConnectionTakesNothingFromYesterdayOrTomorrow() {
        for andere in [14, 16] {
            for i in 0..<4 {
                let heute = tagesreise(15), daneben = tagesreise(andere), all = heute + daneben
                gelandet(daneben + heute.filter { $0 !== heute[i] })
                aus(heute[i])
                XCTAssertTrue(nummern(heute[i], all).isDisjoint(with: daneben.map(\.number)), "\(andere) \(i)")
            }
        }
    }

    /// Zwei Wochen lang täglich dieselbe Strecke. Fällt ein Flug aus, bleibt der Fall bei ihm; mit der Ankunft stimmt der Betrag.
    func testCommuterForTwoWeeks() {
        let tage = (7...20).map { pendeln($0) }, all = tage.flatMap { $0 }
        gelandet(all)
        for f in all {
            aus(f)
            f.actualArrival = nil
            XCTAssertEqual(nummern(f, all), [f.number])
            XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0, f.number)
            XCTAssertNil(Trips(all).claim(of: f).input.arrivalDelayMinutes, f.number)
            f.setArrival(f.scheduledArrival + 5 * 3600)
            XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 250, f.number)
            for x in all where x !== f { XCTAssertEqual(Trips(all).claim(of: x).rights.amount, 0, "\(f.number) \(x.number)") }
            // Mit eingetragenem Ersatz am selben Tag gehört genau der dazu.
            f.actualArrival = nil
            let ersatz = flug("OS99", f.origin, f.destination, f.scheduledDeparture + 2 * 3600, f.scheduledArrival + 2 * 3600)
            gelandet([ersatz])
            XCTAssertEqual(nummern(f, all + [ersatz]), [f.number, "OS99"])
            f.disruption = .none
            f.rerouted = nil
            f.cause = .unknown
            f.cancellationNoticeDays = nil
            f.setArrival(f.scheduledArrival)
        }
    }

    // MARK: Zweite Schleife in `Instead`

    /// Der Ersatz kam erst nach dem Anschluss an, abends ging es vom Ziel zurück: Der Flug von morgen trug nicht weiter.
    func testLateReplacementTakesNoConnectionFromTomorrow() {
        for zurück in [false, true] {
            let heute = tagesreise(15), ersatz = flug("OS99", "VIE", "FRA", wien(15, 9, 0), wien(15, 10, 24)), morgen = flug("LH162", "FRA", "HAM", wien(16, 9, 30), wien(16, 10, 35))
            let all = [heute[0], heute[1], ersatz, morgen] + (zurück ? [heute[2]] : [])
            aus(heute[0])
            gelandet([ersatz, morgen] + (zurück ? [heute[2]] : []))
            XCTAssertEqual(Instead(all.map { Trips.Leg($0) }).owner[morgen.uuid] == nil, zurück, "\(zurück)")
        }
    }

    // MARK: Y2

    /// Erst die Verspätung, dann die Reise von morgen, in jeder Reihenfolge eingetragen: Nichts wird mit heute verknüpft.
    func testTomorrowEnteredAfterTheDelay() {
        for minuten in [45, 200] {
            for folge in [[1, 0], [0, 1], [1, 0, 2, 3], [3, 2, 1, 0]] {
                let heute = tagesreise(15), morgen = tagesreise(16)
                var all = heute
                heute[0].setArrival(heute[0].scheduledArrival + Double(minuten) * 60)
                Plan.relink(after: heute[0], in: all)
                for i in folge {
                    Plan.add(morgen[i], to: all)
                    all.append(morgen[i])
                }
                XCTAssertNil(heute[1].replacedBy, "\(minuten) \(folge)")
            }
        }
    }

    /// Nur der Anschlussflug von morgen: Nach einem knappen Umstieg fragt die App, nach einem verlorenen Anschluss ist er der neue.
    func testOnlyTomorrowsConnection() {
        for minuten in [45, 200] {
            let heute = tagesreise(15), morgen = tagesreise(16)[1], all = [heute[0], heute[1]]
            heute[0].setArrival(heute[0].scheduledArrival + Double(minuten) * 60)
            Plan.add(morgen, to: all)
            XCTAssertEqual(heute[1].replacedBy == nil, minuten == 45, "\(minuten)")
            gelandet([morgen])
            if minuten == 45 { XCTAssertEqual(Trips(all + [morgen]).claim(of: heute[0]).rights.amount, 0) }
        }
        // Am selben Tag eingetragen, bleibt er auch nach einem knappen Umstieg der neue.
        let heute = tagesreise(15), neu = flug("LH99", "FRA", "HAM", wien(15, 12, 0), wien(15, 13, 5))
        heute[0].setArrival(heute[0].scheduledArrival + 45 * 60)
        Plan.add(neu, to: heute)
        XCTAssertEqual(heute[1].replacedBy, neu.uuid)
        // Auch drei Stunden später in derselben Nacht, obwohl der Kalendertag wechselt.
        let hin = flug("OS1", "VIE", "FRA", wien(15, 18, 0), wien(15, 19, 24)), weiter = flug("LH2", "FRA", "HAM", wien(15, 21, 30), wien(15, 22, 35))
        let nachts = flug("LH3", "FRA", "HAM", wien(16, 0, 30), wien(16, 1, 35))
        hin.setArrival(wien(15, 20, 45))
        Plan.add(nachts, to: [hin, weiter])
        XCTAssertEqual(weiter.replacedBy, nachts.uuid)
    }

    // MARK: Y3

    /// Zubringer aus, im Anschluss saß man nicht, abends direkt nach Hause: Der Anschluss von morgen gehört nicht zu heute.
    func testDirectFlightHomeEndsTheTrip() {
        for direkt in [false, true] {
            let heute = tagesreise(15), heim = flug("OS99", "HAM", "VIE", wien(15, 18, 0), wien(15, 19, 30)), morgen = tagesreise(16)
            let all = [heute[0], heute[1]] + (direkt ? [heim] : []) + morgen
            aus(heute[0])
            Claim.answerFlew(false, for: heute[1], in: all)
            XCTAssertEqual(heute[1].replacedBy == nil, direkt, "\(direkt): ohne Heimflug kann es der neue Anschluss sein")
        }
    }

    // MARK: Y4

    /// Hin und zurück ausgefallen, morgen dieselbe Reise: Ob sie der Ersatz ist oder ohnehin geplant war, weiß die App nicht. Sie fragt nach der
    /// Ankunft (Runde 19); ist sie eingetragen und passt der Flug von morgen dazu, gehört er zum Fall.
    func testWholeDayTripMovedToTomorrow() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let heute = pendeln(15), morgen = pendeln(16), all = heute + morgen
            heute.forEach { aus($0, art) }
            gelandet(morgen)
            XCTAssertEqual(nummern(heute[0], all), [heute[0].number])
            XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 0)
            XCTAssertNil(Trips(all).claim(of: heute[0]).input.arrivalDelayMinutes)
            heute[0].setArrival(morgen[0].arrival)
            XCTAssertEqual(nummern(heute[0], all), [heute[0].number, morgen[0].number])
            XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 250)
        }
    }

    /// Spiegelbild: Die Tagesreise von morgen fiel aus, gestern flog man sie. Das ist kein Ersatz.
    func testWholeDayTripCancelledAfterTheSameYesterday() {
        let gestern = pendeln(14), heute = pendeln(15), all = gestern + heute
        gelandet(gestern)
        heute.forEach { aus($0) }
        XCTAssertTrue(nummern(heute[0], all).isDisjoint(with: gestern.map(\.number)))
        XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 0)
    }

    // MARK: Y5

    /// Ersatz nach Orly statt nach Charles de Gaulle, abends über Orly zurück: Orly ist kein späteres Ziel. Auch andersherum.
    func testNeighbourAirportIsNoLaterDestination() {
        for (erst, neben) in [("CDG", "ORY"), ("ORY", "CDG")] {
            let ausfall = flug("OS1", "VIE", erst, wien(15, 6, 30), wien(15, 8, 35)), ersatz = flug("OS2", "VIE", neben, wien(15, 7, 30), wien(15, 9, 35))
            let hin = flug("AF3", erst, "NCE", wien(15, 12, 30), wien(15, 14, 0)), her = flug("AF4", "NCE", neben, wien(15, 17, 0), wien(15, 18, 30))
            let heim = flug("OS5", neben, "VIE", wien(15, 20, 0), wien(15, 22, 0)), all = [ausfall, ersatz, hin, her, heim]
            ausfall.disruption = .cancellation
            guard case .next(let f) = StartPage.of(all, now: wien(15, 11, 0)) else { return XCTFail(erst) }
            XCTAssertEqual(f.number, "AF3", erst)
            let geplant = ReminderPlanner.plans(flights: all, now: wien(14, 12, 0))
            for f in all { XCTAssertEqual(geplant.contains { $0.id.hasSuffix(f.uuid.uuidString) }, f !== ausfall, "\(erst) \(f.number)") }
            XCTAssertEqual(Set(Plan.flown(all, now: wien(16, 3, 0)).map(\.number)), ["OS2", "AF3", "AF4", "OS5"], erst)
        }
    }

    /// Gleich ans letzte Ziel zählt weiter, auch wenn es näher liegt als der Umstieg: Wien–Berlin statt Wien–Frankfurt–Berlin.
    func testDirectToALaterDestinationStillCounts() {
        let a = flug("OS1", "VIE", "FRA", wien(15, 7, 0), wien(15, 8, 24)), b = flug("LH2", "FRA", "BER", wien(15, 10, 0), wien(15, 11, 10)), direkt = flug("OS3", "VIE", "BER", wien(15, 9, 0), wien(15, 10, 15))
        a.disruption = .cancellation
        XCTAssertEqual(Plan.detour(for: a, in: [a, b, direkt])?.skipped.map(\.number), ["LH2"])
    }
}
