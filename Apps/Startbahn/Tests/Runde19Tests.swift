import XCTest
@testable import Startbahn

/// Runde 19: die Ankunft nie bei der Reise von morgen (N1 bis N4 aus dem Prüfbericht), der Rat nach der Landung, vergangene Zeiten, leere Angaben.
@MainActor
final class Runde19Tests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ arr: Date) -> Flight {
        Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: arr)
    }

    private func pendeln(_ day: Int, _ ziel: String = "FRA", dauer: Double = 1.4) -> [Flight] {
        [flug("OS\(day)1", "VIE", ziel, wien(day, 7, 0), wien(day, 7, 0) + dauer * 3600), flug("OS\(day)2", ziel, "VIE", wien(day, 19, 0), wien(day, 19, 0) + dauer * 3600)]
    }

    private func aus(_ f: Flight, _ art: Eu261.Disruption = .cancellation, ersatz: Bool? = true) {
        f.disruption = art
        f.cancellationNoticeDays = 0
        f.cause = .airline
        f.rerouted = ersatz
    }

    private func gelandet(_ flights: [Flight]) { for f in flights { f.setArrival(f.scheduledArrival) } }

    // MARK: N1, N4

    /// Hin- und Rückflug von heute fallen aus, morgen ist dieselbe Reise geplant und wird geflogen: Gefragt wird beim ausgefallenen Flug.
    func testArrivalIsNeverTakenFromTomorrow() {
        for (ziel, dauer, betrag) in [("FRA", 1.4, 250), ("MAD", 3.0, 400)] {
            for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
                let heute = pendeln(15, ziel, dauer: dauer), morgen = pendeln(16, ziel, dauer: dauer), all = heute + morgen
                heute.forEach { aus($0, art) }
                gelandet(morgen)
                for f in heute {
                    // Der Rückflug zählt erst, wenn feststeht, dass man heute noch ankam.
                    if f === heute[1] { heute[0].setArrival(heute[0].scheduledArrival + 3600) }
                    let c = Trips(all).claim(of: f)
                    XCTAssertEqual(c.rights.amount, 0, "\(ziel) \(f.number)")
                    XCTAssertNil(c.input.arrivalDelayMinutes, "\(ziel) \(f.number): Das Blatt öffnet sich")
                    XCTAssertEqual(c.arriving.uuid, f.uuid, "und zwar für den ausgefallenen Flug")
                    XCTAssertEqual(c.flights.map(\.number), [f.number])
                    XCTAssertEqual(RightsCase.make(c, now: wien(18, 12, 0)).question, .rerouted, "„Ja, ich trage die Ankunft ein“ bleibt antippbar")
                    // Der Ersatz kam eine Stunde später an: Eine Annullierung ist damit noch nicht entschieden, bei Nichtbeförderung gibt es die Hälfte.
                    f.setArrival(f.scheduledArrival + 3600)
                    XCTAssertEqual(Trips(all).claim(of: f).rights.amount, art == .cancellation ? 0 : betrag / 2, "\(ziel) \(f.number)")
                    if art == .cancellation {
                        f.rerouteEarlierMinutes = 0
                        XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0)
                        XCTAssertEqual(Trips(all).claim(of: f).rights.verdict, .none)
                    }
                    f.setArrival(f.scheduledArrival + 6 * 3600)
                    XCTAssertEqual(Trips(all).claim(of: f).rights.amount, betrag, "\(ziel) \(f.number)")
                    f.setArrival(nil)
                }
                for f in morgen { XCTAssertEqual(Trips(all).claim(of: f).rights.amount, 0, f.number) }
            }
        }
    }

    /// Pendler, zwei Wochen lang: Fällt an einem Tag beides aus, gehört kein Flug eines anderen Tages in einen der beiden Fälle.
    func testCommuterLosesBothFlightsOfADay() {
        let tage = (7...20).map { pendeln($0) }, all = tage.flatMap { $0 }
        gelandet(all)
        for tag in tage {
            tag.forEach { $0.setArrival(nil); aus($0) }
            for f in tag {
                let c = Trips(all).claim(of: f)
                XCTAssertEqual(c.flights.map(\.number), [f.number])
                XCTAssertEqual(c.rights.amount, 0, f.number)
                XCTAssertNil(c.input.arrivalDelayMinutes, f.number)
            }
            for f in tag { f.disruption = .none; f.rerouted = nil; f.cancellationNoticeDays = nil; f.cause = .unknown; f.setArrival(f.scheduledArrival) }
        }
    }

    /// N4: Rückflug abends aus, zwei Tage später fällt auch der Hinflug aus.
    func testReturnTwoDaysLaterIsNoReplacement() {
        let montag = pendeln(14), mittwoch = pendeln(16), all = montag + mittwoch
        mittwoch[1].scheduledDeparture = wien(16, 17, 0)
        gelandet([montag[0], mittwoch[1]])
        aus(montag[1])
        aus(mittwoch[0])
        let c = Trips(all).claim(of: montag[1])
        XCTAssertEqual(c.rights.amount, 0)
        XCTAssertEqual(c.arriving.uuid, montag[1].uuid)
        XCTAssertEqual(c.flights.map(\.number), [montag[1].number])
    }

    /// Der eingetragene Umweg von heute geht vor, auch wenn morgen dieselbe Reise steht.
    func testDetourOfTodayBeatsTomorrow() {
        let heute = pendeln(15), morgen = pendeln(16)
        let umweg = [flug("KL1", "VIE", "AMS", wien(15, 9, 0), wien(15, 11, 0)), flug("KL2", "AMS", "FRA", wien(15, 12, 0), wien(15, 13, 10))], all = heute + morgen + umweg
        heute.forEach { aus($0) }
        gelandet(morgen + umweg)
        let c = Trips(all).claim(of: heute[0])
        XCTAssertEqual(Set(c.flights.map(\.number)), [heute[0].number, "KL1", "KL2"])
        XCTAssertEqual(c.arriving.number, "KL2")
        // Fällt auch morgen der Hinflug aus, gehört der Umweg von heute nicht zu ihm, auch nicht mit eingetragener Ankunft.
        morgen[0].setArrival(nil)
        aus(morgen[0])
        for ankunft in [nil, wien(16, 9, 24)] {
            morgen[0].setArrival(ankunft)
            XCTAssertEqual(Trips(all).claim(of: morgen[0]).flights.map(\.number), [morgen[0].number])
        }
    }

    /// Steht nur der Ausfall da und kein ausgefallener Weg zurück, bleibt der Flug vom nächsten Tag der Ersatz. Ein zweimal ausgefallener Zubringer ist
    /// kein Weg zurück.
    func testRealReplacementOnTheNextDayStays() {
        let heute = pendeln(15), neu = flug("OS99", "VIE", "FRA", wien(16, 9, 0), wien(16, 10, 24)), all = [heute[0], neu]
        aus(heute[0])
        gelandet([neu])
        XCTAssertEqual(Trips(all).claim(of: heute[0]).arriving.number, "OS99")
        XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 250)
        let a = flug("OS1", "VIE", "FRA", wien(15, 7, 0), wien(15, 8, 24)), b = flug("LH2", "FRA", "HAM", wien(15, 10, 0), wien(15, 11, 5))
        let a2 = flug("OS3", "VIE", "FRA", wien(16, 7, 0), wien(16, 8, 24)), a3 = flug("OS5", "VIE", "FRA", wien(16, 9, 0), wien(16, 10, 24))
        let b2 = flug("LH4", "FRA", "HAM", wien(16, 12, 0), wien(16, 13, 5)), reise = [a, b, a2, a3, b2]
        [a, b, a2].forEach { aus($0) }
        gelandet([a3, b2])
        XCTAssertTrue(Trips(reise).claim(of: b).flights.contains { $0.number == "LH4" })
    }

    // MARK: N2

    /// Gestern dieselbe Strecke, zurück mit dem Zug: ohne Antwort kein Betrag, sondern die Frage.
    func testFlightOfYesterdayAsksFirst() {
        for stunde in [17, 18, 20] {
            let vorher = flug("OS55", "VIE", "FRA", wien(14, stunde, 0), wien(14, stunde + 1, 24)), heute = pendeln(15), all = [vorher] + heute
            // Der Rückflug heute passt zu beiden: Daran erkannte die App bisher den Ersatz.
            heute[1].scheduledDeparture = wien(15, 16, 0)
            heute[1].scheduledArrival = wien(15, 17, 20)
            gelandet([vorher, heute[1]])
            aus(heute[0], ersatz: nil)
            let c = Trips(all).claim(of: heute[0])
            XCTAssertEqual(c.rights.amount, 0, "\(stunde)")
            XCTAssertEqual(RightsCase.make(c, now: wien(18, 12, 0)).question, .rerouted, "\(stunde)")
            heute[0].rerouted = false
            XCTAssertEqual(Trips(all).claim(of: heute[0]).rights.amount, 250, "\(stunde)")
            XCTAssertEqual(Trips(all).claim(of: heute[0]).flights.count, 1)
        }
    }

    // MARK: N3

    /// Verpasster Rückflug mit Umstieg in einer Buchung: Der Text spricht nicht von getrennter Buchung.
    func testMissedReturnTripDoesNotContradictItself() {
        let hin = flug("OS1", "VIE", "HAM", wien(15, 7, 0), wien(15, 8, 30)), b = flug("LH2", "HAM", "FRA", wien(15, 17, 0), wien(15, 18, 6))
        let c = flug("OS4", "FRA", "VIE", wien(15, 19, 30), wien(15, 20, 54)), all = [hin, b, c]
        c.bookedTogether = true
        hin.cause = .airline
        hin.setArrival(wien(15, 18, 30))
        b.flew = false
        b.stayed = true
        let f = Trips(all).claim(of: b), fall = RightsCase.make(f, now: wien(18, 12, 0))
        XCTAssertEqual(f.legs.map(\.number), ["LH2", "OS4"])
        XCTAssertEqual([fall.title, fall.note, fall.basis], [T("rights.head.none"), T("rights.missedTrip"), T("rights.trip")])
        XCTAssertEqual(Trips(all).claim(of: hin).rights.amount, 250, "Das Geld steht beim Flug davor")
    }

    // MARK: Nach der Landung

    /// Gelandet und zu wenig Zeit: wohin und wie lange noch, bis der Anschluss abfliegt. Reicht die Zeit, steht nichts da.
    func testRushAfterLanding() throws {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15)), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), wien(24, 18, 55)), all = [a, b]
        b.gate = "Z 50"
        XCTAssertNil(StartPage.rush(b, in: all, now: wien(24, 9, 30)))
        a.setNewDeparture(wien(24, 7, 50))
        XCTAssertNil(StartPage.rush(b, in: all, now: wien(24, 9, 0)), "noch in der Luft")
        let rat = try XCTUnwrap(StartPage.rush(b, in: all, now: wien(24, 9, 30)))
        XCTAssertEqual([rat.go, rat.left], [T("conn.now", "Z 50".unbroken), T("conn.nowLeft", 35.hoursMinutes)])
        b.gate = ""
        XCTAssertEqual(StartPage.rush(b, in: all, now: wien(24, 9, 30))?.go, T("conn.nowNoGate"))
        XCTAssertNil(StartPage.rush(b, in: all, now: wien(24, 10, 5)), "abgeflogen")
    }

    // MARK: Vergangene Zeiten

    /// „Losfahren rückt auf …“ nie mit einer Zeit, die schon vorbei ist; am Vortag steht sie da.
    func testShiftNeverRecommendsThePast() {
        let f = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15))
        f.leaveAt = wien(24, 4, 20)
        f.boardingAt = wien(24, 6, 10)
        let vortag = f.dayBase(now: wien(23, 18, 0))
        f.setNewDeparture(wien(24, 7, 50), from: vortag)
        let boarding = T("edit.moves.boarding", "07:10"), los = T("edit.moves.leave", "05:20")
        XCTAssertEqual(Array(FlightEditView.shift(f, base: vortag, now: wien(23, 18, 0)).suffix(2)), [boarding, los])
        for base in [vortag, nil] {
            let texte = FlightEditView.shift(f, base: base, now: wien(24, 6, 20))
            XCTAssertTrue(texte.contains(boarding))
            XCTAssertFalse(texte.contains(los))
            XCTAssertFalse(FlightEditView.shift(f, base: base, now: wien(24, 7, 10)).contains(boarding), "genau jetzt ist kein Rat mehr")
        }
        // Vorverlegt: Um vier Uhr wäre Losfahren schon um 3:50 gewesen.
        f.setNewDeparture(nil, from: vortag)
        let nachts = f.dayBase(now: wien(24, 4, 0))
        f.setNewDeparture(wien(24, 6, 20), from: nachts)
        XCTAssertEqual(f.leaveAt, wien(24, 3, 50))
        XCTAssertEqual(FlightEditView.shift(f, base: nachts, now: wien(24, 4, 0)),
                       [T("edit.sooner", 30.hoursMinutes), T("edit.moves.arrival", "07:45"), T("edit.moves.boarding", "05:40")])
    }

    // MARK: Bordkarte

    /// Auf der Karte steht nur, was eingetragen ist.
    func testPassShowsOnlyWhatIsKnown() {
        let f = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15))
        XCTAssertTrue(WidePass(flight: f).shown.isEmpty)
        f.seat = "14A"
        XCTAssertEqual(WidePass(flight: f).shown.map(\.value), ["14A"])
        f.gate = "F 27"
        f.terminal = "3"
        XCTAssertEqual(WidePass(flight: f).shown.map(\.label), [T("detail.gate"), T("detail.seat"), T("detail.terminal")])
    }
}
