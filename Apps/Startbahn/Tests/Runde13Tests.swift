import XCTest
@testable import Startbahn

/// Runde 13: Abläufe aus dem Prüfbericht (T1 bis T7) und die Störungen, die bisher in keiner Tabelle standen.
@MainActor
final class Runde13Tests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ minutes: Int, late: Int? = nil) -> Flight {
        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(TimeInterval(minutes * 60)))
        if let late { f.setArrival(f.scheduledArrival.addingTimeInterval(TimeInterval(late * 60))) }
        return f
    }

    private var jetzt: Date { wien(28, 12, 0) }
    private func fall(_ f: Flight, _ flights: [Flight]) -> RightsCase { RightsCase.make(Claim.of(f, in: flights), now: jetzt) }
    private func summe(_ flights: [Flight]) -> Int { RightsView.claims(flights, now: jetzt).filter { RightsView.counts($0) }.reduce(0) { $0 + $1.rights.amount } }

    // MARK: T1

    /// Wien–Frankfurt–New York in einer Buchung, OS 111 überbucht, Ersatz als Flug eingetragen: Es zählt die ganze Reise bis New York.
    func testDeniedFeederCountsForTheWholeTrip() {
        // Ersatz eine Stunde später, Anschluss erreicht, New York pünktlich: 300 €, nicht 125 €.
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), neu = flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85, late: 0)
        let b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 0)
        a.disruption = .deniedBoarding
        for all in [[a, neu, b], [b, neu, a]] {
            b.bookedTogether = nil
            for f in all { XCTAssertEqual(fall(f, all).question, .booking, "\(f.number): zuerst die Buchung") }
            XCTAssertEqual(summe(all), 0)
            b.bookedTogether = true
            XCTAssertEqual(RightsView.claims(all, now: jetzt).count, 1)
            XCTAssertEqual(fall(a, all).amount, 300)
            XCTAssertFalse(fall(a, all).lines.contains(.notice), "ohne die Frage nach dem Vorlauf")
            XCTAssertTrue(ClaimLetter(claim: Claim.of(a, in: all), amount: 300).plain.contains(300.0.money()))
            // Getrennt gebucht: nur Wien–Frankfurt, eine Stunde später da.
            b.bookedTogether = false
            XCTAssertEqual(summe(all), 125)
        }
    }

    /// Kommt der Ersatz zu spät für den Anschluss: 600 €. München–New York–Madrid mit bald angekommenem Ersatz: 125 €, nicht 600 €.
    func testDeniedFeederWithLostConnectionAndShortTrip() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), neu = flug("OS115", "VIE", "FRA", wien(24, 9, 20), 85, late: 0)
        let b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530), c = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530, late: 0), all = [a, neu, b, c]
        a.disruption = .deniedBoarding
        b.bookedTogether = true
        Plan.replace(b, with: c, in: all)
        XCTAssertEqual(summe(all), 600)
        let x = flug("LH410", "MUC", "JFK", wien(23, 9, 0), 538), y = flug("LH412", "MUC", "JFK", wien(23, 14, 0), 538, late: 10), z = flug("IB1", "JFK", "MAD", wien(24, 1, 0), 480, late: 0)
        x.disruption = .deniedBoarding
        z.stayed = false
        z.bookedTogether = true
        XCTAssertEqual(summe([x, y, z]), 125)
    }

    /// Istanbul–Chicago–Berlin mit EU-Airline: Anspruch statt „kein Anspruch“.
    func testDeniedOutsideTheEUIsAsked() {
        let a = flug("TK1", "IST", "ORD", wien(23, 9, 0), 660), neu = flug("TK3", "IST", "ORD", wien(23, 11, 0), 660, late: 0), b = flug("LH2", "ORD", "BER", wien(23, 23, 30), 530, late: 0)
        let all = [a, neu, b]
        a.disruption = .deniedBoarding
        XCTAssertEqual(fall(a, all).question, .booking)
        b.bookedTogether = true
        XCTAssertEqual(fall(a, all).question, .carrier)
        for f in [a, b] { f.carrier = .otherEU }
        XCTAssertEqual(summe(all), 200)
    }

    // MARK: Ersatz auf anderer Strecke

    /// Annulliert oder überbucht, weiter über Brüssel ans Ziel: ein Fall, die Ankunft in Frankfurt zählt.
    func testReplacementByAnotherRoute() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), eins = flug("SN1", "VIE", "BRU", wien(24, 8, 0), 110, late: 0), zwei = flug("SN2", "BRU", "FRA", wien(24, 11, 0), 60, late: 0)
            let all = [a, eins, zwei]
            a.disruption = art
            a.cancellationNoticeDays = 1
            XCTAssertEqual(fall(a, all).question, .rerouted)
            XCTAssertEqual(summe(all), 0, "vorher zählt auch der Umweg nichts")
            a.rerouted = true
            XCTAssertEqual(RightsView.claims(all, now: jetzt).count, 1)
            XCTAssertEqual(Claim.of(zwei, in: all).input.arrivalDelayMinutes, 225)
            XCTAssertEqual(summe(all), 250)
            XCTAssertEqual(Set(Plan.flown(all, now: jetzt).map(\.number)), ["SN1", "SN2"], "im Logbuch nur, worin man saß")
        }
    }

    /// Statt Wien–Frankfurt–New York direkt nach New York: Der Anschluss ist mit abgedeckt, niemand fragt nach ihm.
    func testDirectReplacementCoversTheConnection() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530), direkt = flug("OS87", "VIE", "JFK", wien(24, 10, 30), 595, late: 0)
        let all = [a, b, direkt]
        a.disruption = .deniedBoarding
        a.rerouted = true
        XCTAssertEqual(fall(a, all).question, .booking)
        b.bookedTogether = true
        XCTAssertEqual(RightsView.claims(all, now: jetzt).count, 1)
        XCTAssertEqual(Claim.of(a, in: all).input.arrivalDelayMinutes, 90)
        XCTAssertEqual(summe(all), 300)
        XCTAssertEqual(Plan.flown(all, now: jetzt).map(\.number), ["OS87"])
    }

    /// Mit dem Direktflug war man vor dem geplanten Abflug des Anschlusses da: Diese Ankunft wird angenommen, sonst bliebe die Frage für immer offen.
    func testArrivalBeforeTheConnectionLeft() {
        let a = flug("OS1", "VIE", "BER", wien(24, 6, 0), 75), b = flug("LH2", "BER", "HAM", wien(24, 12, 0), 55), an = wien(24, 9, 0)
        b.setArrival(an)
        XCTAssertNil(b.actualArrival, "ohne Ausfall davor unmöglich")
        a.disruption = .cancellation
        let ab = Plan.earliestArrival(of: b, in: [a, b])
        XCTAssertNil(ArrivalEntry.problem(an, earliest: ab, now: jetzt))
        b.setArrival(an, earliest: ab)
        XCTAssertEqual(b.actualArrival, an)
        b.stayed = true
        XCTAssertEqual(Plan.earliestArrival(of: b, in: [a, b]), b.earliestArrival, "nach einem Aufenthalt zählt der Flug davor nicht")
    }

    // MARK: T2

    func testDeniedFlightIsNotFlown() {
        let a = flug("VY8711", "VIE", "BCN", wien(24, 12, 0), 145), neu = flug("VY8713", "VIE", "BCN", wien(24, 16, 0), 145, late: 0)
        a.disruption = .deniedBoarding
        XCTAssertEqual(LogbookStats.make([a], now: jetzt).flights, 0)
        XCTAssertEqual(Plan.flown([a, neu], now: jetzt).map(\.number), ["VY8713"])
        a.rerouted = false
        XCTAssertEqual(Plan.flown([a, neu], now: jetzt).map(\.number), ["VY8713"])
        a.rerouted = true
        XCTAssertEqual(LogbookStats.make([a], now: jetzt).flights, 1, "Ersatz nicht eingetragen: einmal")
        XCTAssertEqual(LogbookStats.make([a, neu], now: jetzt).km, LogbookStats.make([neu], now: jetzt).km)
        XCTAssertEqual(FlightDetailView.mark(a, flights: [a, neu], now: jetzt).text, T("disruption.deniedBoarding"))
    }

    // MARK: T3

    /// Unwetter beim ersten von drei Flügen, beide Anschlüsse weg, nichts Neues eingetragen: Der Grund steht da, also kein „Der Grund ist noch offen“.
    func testTheBrokenChainStaysBroken() {
        let a = flug("OS1", "VIE", "FRA", wien(24, 6, 0), 85, late: 240), b = flug("LH2", "FRA", "LHR", wien(24, 9, 0), 100), c = flug("BA3", "LHR", "JFK", wien(24, 12, 30), 480, late: 600)
        let all = [a, b, c]
        a.cause = .extraordinary
        Claim.answer(true, for: all)
        XCTAssertEqual(Claim.of(c, in: all).subject.number, "OS1")
        XCTAssertEqual(fall(c, all).title, T("rights.head.none"))
        XCTAssertEqual(summe(all), 0)
        a.cause = .airline
        XCTAssertEqual(summe(all), 600)
        // Saß man im letzten doch, zählt dessen Verspätung.
        a.cause = .extraordinary
        Claim.answerFlew(true, for: c, in: all)
        XCTAssertEqual(Claim.of(c, in: all).subject.number, "BA3")
    }

    // MARK: T4

    /// Wegen Unwetter annulliert, Ersatz selbst über drei Stunden zu spät, Anschluss weg: erst nach der Ankunft fragen.
    func testLateReplacementAsksForTheArrival() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), neu = flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85, late: 200), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530)
        let all = [a, neu, b]
        a.disruption = .cancellation
        a.cause = .extraordinary
        a.cancellationNoticeDays = 0
        a.rerouted = true
        b.bookedTogether = true
        XCTAssertEqual(fall(b, all).action, .enterArrival)
        XCTAssertNotEqual(fall(b, all).title, T("rights.head.none"))
        b.setArrival(wien(25, 1, 0))
        XCTAssertGreaterThan(summe(all), 0)
    }

    // MARK: T5

    /// Von der App nicht zu wissen, aber zu sagen: Der Ersatz kann selbst zu spät gekommen sein.
    func testUnknownReplacementIsMentioned() {
        let a = flug("OS205", "VIE", "BER", wien(24, 8, 20), 75), satz = T("rights.replacementLate")
        a.disruption = .cancellation
        a.cancellationNoticeDays = 20
        a.setArrival(a.scheduledArrival.addingTimeInterval(300 * 60))
        XCTAssertEqual(fall(a, [a]).title, T("rights.head.none"))
        XCTAssertTrue(fall(a, [a]).note.contains(satz))
        a.rerouted = false
        XCTAssertFalse(fall(a, [a]).note.contains(satz), "es gab keinen")
        // Eingetragen steht er für sich da und zählt.
        a.rerouted = true
        let neu = flug("OS209", "VIE", "BER", wien(24, 10, 0), 75, late: 200)
        XCTAssertEqual(summe([a, neu]), 250)
        // Halbiert, weil der Ersatz bald ankam: auch dann.
        let v = flug("VY8711", "VIE", "BCN", wien(24, 12, 0), 145)
        v.disruption = .deniedBoarding
        v.setArrival(v.scheduledArrival.addingTimeInterval(110 * 60))
        XCTAssertEqual(fall(v, [v]).amount, 125)
        XCTAssertTrue(fall(v, [v]).basis.contains(satz))
        v.setArrival(v.scheduledArrival.addingTimeInterval(300 * 60))
        XCTAssertEqual(fall(v, [v]).amount, 250)
        XCTAssertFalse(fall(v, [v]).basis.contains(satz))
    }

    // MARK: T6

    /// 23:50 geplant, 00:20 gewählt: 30 Minuten später. Wieder auf 23:55 gedreht: fünf Minuten später, nicht ein Tag.
    func testClockAcrossMidnight() {
        let plan = wien(24, 23, 50), zone = TimeZone(identifier: "Europe/Vienna")
        func wahl(_ new: Date, _ was: Date) -> Date { FlightEditView.nearPlan(new, was: was, plan: plan, in: zone) }
        XCTAssertEqual(wahl(wien(24, 0, 20), plan), wien(25, 0, 20))
        XCTAssertEqual(wahl(wien(25, 0, 50), wien(25, 0, 20)), wien(25, 0, 50))
        XCTAssertEqual(wahl(wien(25, 23, 55), wien(25, 0, 20)), wien(24, 23, 55))
        XCTAssertEqual(wahl(wien(24, 22, 30), plan), wien(24, 22, 30), "wirklich vorverlegt")
        XCTAssertEqual(wahl(wien(25, 23, 50), plan), wien(25, 23, 50), "der Tag wurde selbst gewählt")
        let frueh = wien(24, 6, 50)
        for h in [6, 7, 12, 22] { XCTAssertEqual(FlightEditView.nearPlan(wien(24, h, 0), was: frueh, plan: frueh, in: zone), wien(24, h, 0)) }
        let f = flug("OS7", "VIE", "BER", plan, 75)
        f.setNewDeparture(wahl(wien(24, 0, 20), plan))
        XCTAssertEqual(f.departureDelayMinutes, 30)
        XCTAssertTrue(f.isUpcoming(now: wien(24, 21, 0)))
        XCTAssertNotEqual(f.rights.verdict, .movedForward)
    }

    // MARK: Berichtigen

    /// Beide verneint, dann der neue doch bejaht: Er ist der Ersatz für den früheren.
    func testLateYesLinksTheEarlierFlight() {
        let b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530), neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530, late: 0), all = [b, neu]
        neu.flew = false
        Claim.answerFlew(false, for: b, in: all)
        XCTAssertNil(b.replacedBy)
        Claim.answerFlew(true, for: neu, in: all)
        XCTAssertEqual(b.replacedBy, neu.uuid)
        XCTAssertEqual(b.link, .answer)
    }

    /// Nur nach dem Fordern lässt sich der Vermerk zurücknehmen, als letzte Zeile der Seite.
    func testUnmarkOnlyWhenClaimed() {
        let f = flug("EW9581", "PMI", "VIE", wien(20, 17, 15), 135, late: 221)
        XCTAssertFalse(RightsDetailView.canUnmark(fall(f, [f])))
        f.markClaimed(letterCopied: false)
        XCTAssertTrue(RightsDetailView.canUnmark(fall(f, [f])))
    }
}
