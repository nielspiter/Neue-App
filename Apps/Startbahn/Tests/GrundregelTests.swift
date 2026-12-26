import XCTest
@testable import Startbahn

/// Runde 12: Einen Betrag oder „kein Anspruch“ nennt die App nur, wenn der Fall eindeutig ist (`Faelle.swift`). Jeder Test ist ein Ablauf aus dem
/// Prüfbericht der Runde 11 (S1 bis S9) oder ein Fall, in dem sie fragt oder „prüfen lassen“ sagt.
@MainActor
final class GrundregelTests: XCTestCase {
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
    private func fall(_ f: Flight, _ flights: [Flight], parts: Bool = false) -> RightsCase { RightsCase.make(Claim.of(f, in: flights), now: jetzt, parts: parts) }
    private func summe(_ flights: [Flight]) -> Int { RightsView.claims(flights, now: jetzt).filter { RightsView.counts($0) }.reduce(0) { $0 + $1.rights.amount } }

    /// OS 111 Wien–Frankfurt 06:50, LH 400 Frankfurt–New York 10:05.
    private func newYork(late: Int?, _ next: Int? = nil) -> (Flight, Flight) {
        (flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: late), flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: next))
    }

    // MARK: S1

    /// Lissabon–Berlin extra, Berlin–New York–Bangkok zusammen, am Ende 3 h 59 min zu spät: 300 € statt „kein Anspruch“.
    func testPartlyBookedTogetherFindsTheMoney() {
        let a = flug("TP1", "LIS", "BER", wien(23, 6, 0), 205, late: 0), b = flug("UA2", "BER", "JFK", wien(23, 12, 0), 550, late: 0)
        let c = flug("TG3", "JFK", "BKK", wien(24, 0, 10), 1020, late: 239), all = [a, b, c]
        XCTAssertEqual(fall(c, all).question, .booking)
        XCTAssertEqual(fall(c, all, parts: true).question, .bookingLeg(b.uuid), "„Nur ein Teil“ fragt je Umstieg, vorne beginnend")
        b.bookedTogether = false
        XCTAssertEqual(fall(c, all).question, .bookingLeg(c.uuid))
        XCTAssertEqual(summe(all), 0)
        c.bookedTogether = true
        XCTAssertEqual(Claim.of(c, in: all).rights.amount, 300)
        XCTAssertEqual(Claim.of(c, in: all).numbers, "UA\u{00A0}2 + TG\u{00A0}3")
        XCTAssertEqual(summe(all), 300)
        let zeilen = fall(c, all).lines
        XCTAssertTrue(zeilen.contains(.bookingLeg(b.uuid)) && zeilen.contains(.bookingLeg(c.uuid)) && !zeilen.contains(.booking), "beide Antworten bleiben änderbar")
    }

    /// Madrid–Berlin–Wien zusammen, Wien–Lissabon extra, erster Flug vier Stunden zu spät, Anschluss erreicht: nichts statt 400 €.
    func testPartlyBookedTogetherPromisesNothing() {
        let a = flug("IB1", "MAD", "BER", wien(24, 6, 0), 180, late: 240), b = flug("OS2", "BER", "VIE", wien(24, 14, 15), 80, late: 0)
        let c = flug("TP3", "VIE", "LIS", wien(24, 18, 0), 225, late: 0), all = [a, b, c]
        XCTAssertEqual(fall(a, all).question, .stay, "über vier Stunden in Berlin")
        b.stayed = false
        XCTAssertEqual(fall(a, all).question, .booking)
        b.bookedTogether = true
        XCTAssertEqual(fall(a, all).question, .bookingLeg(c.uuid))
        c.bookedTogether = false
        XCTAssertEqual([fall(a, all).title, fall(c, all).title], [T("rights.head.none"), T("rights.head.none")])
        XCTAssertEqual(summe(all), 0)
        Claim.answer(false, for: all)
        XCTAssertEqual(summe(all), 400, "alles getrennt zählt Madrid–Berlin für sich")
    }

    /// Ohne Störung steht bei einer Reise weder „getrennt gebucht“ noch eine Frage, die niemand gestellt hat.
    func testQuietTripSaysNothingAboutTheBooking() {
        let (a, b) = newYork(late: 20, 0)
        XCTAssertEqual(fall(a, [a, b]).note, T("rights.fromThree"))
        XCTAssertFalse(fall(a, [a, b]).lines.contains(.booking))
    }

    // MARK: S2

    /// Getrennt gebucht, Anschluss weg, kein neuer Flug eingetragen: erst fragen, ob man darin saß. Vorher nie Geld für LH 400.
    func testMissedFlightIsNeverPaidUnasked() {
        let (a, b) = newYork(late: 240), all = [a, b]
        Claim.answer(false, for: all)
        XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
        XCTAssertEqual(fall(b, all).title, T("rights.flewQuestion", "LH\u{00A0}400"))
        XCTAssertEqual(RightsView.openKey(Claim.of(b, in: all), now: jetzt), "rights.flewAsk")
        XCTAssertEqual(summe(all), 250)
        // Wer die Ankunft mit dem anderen Flug nennt, bekommt trotzdem zuerst die Frage.
        b.setArrival(b.scheduledArrival.addingTimeInterval(420 * 60))
        XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
        XCTAssertEqual(summe(all), 250)
        Claim.answerFlew(false, for: b, in: all)
        XCTAssertEqual([fall(b, all).title, fall(b, all).note], [T("rights.head.none"), T("rights.missedAlone")])
        XCTAssertTrue(fall(b, all).lines.contains(.flew(b.uuid)), "die Antwort bleibt änderbar")
        XCTAssertEqual(summe(all), 250)
        Claim.answerFlew(nil, for: b, in: all)
        XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
    }

    /// „Nein“ verknüpft den späteren Flug auf derselben Strecke; eine andere Antwort löst ihn wieder.
    func testNotFlownLinksTheLaterFlight() {
        let (a, b) = newYork(late: 240), neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530, late: 0), all = [a, b, neu]
        Claim.answerFlew(false, for: b, in: all)
        XCTAssertEqual(b.replacedBy, neu.uuid)
        XCTAssertEqual(b.link, .answer)
        XCTAssertTrue(b.isMissed && b.flew == nil)
        Claim.answerFlew(true, for: b, in: all)
        XCTAssertNil(b.replacedBy)
        XCTAssertFalse(b.isMissed)
    }

    /// Der Hinflug kam erst nach der Rückreise an: Auch die zählt nicht ungefragt.
    func testLateOutboundAsksAboutTheReturn() {
        let hin = flug("OS171", "VIE", "HAM", wien(24, 7, 0), 95, late: 700), eins = flug("LH2085", "HAM", "MUC", wien(24, 18, 0), 75)
        let zwei = flug("LH2332", "MUC", "VIE", wien(24, 20, 30), 60), all = [hin, eins, zwei]
        eins.stayed = true
        zwei.bookedTogether = true
        XCTAssertEqual(fall(zwei, all).question, .flew(eins.uuid))
        XCTAssertEqual(summe(all), 250)
    }

    // MARK: S3 bis S5

    /// Flug am 24., versehentlich für den 23. eingetragen, Ankunft richtig am 24.: Nach der Berichtigung bleibt sie stehen.
    func testCorrectArrivalStaysWhenTheDayIsCorrected() {
        let f = flug("OS111", "VIE", "FRA", wien(23, 6, 50), 85)
        f.setArrival(wien(24, 10, 30))
        var d = FlightDraft(flight: f)
        d.day = wien(24, 12, 0)
        d.apply(to: f)
        XCTAssertEqual(f.scheduledDeparture, wien(24, 6, 50))
        XCTAssertEqual(f.actualArrival, wien(24, 10, 30), "nicht der 25.")
        XCTAssertEqual(f.arrivalDelayMinutes, 135)
        XCTAssertEqual(f.rights.amount, 0)
    }

    /// Ankunft und Tag im selben Blatt geändert: Die noch nicht gesicherte Ankunft geht denselben Weg wie eine gespeicherte.
    func testArrivalAndDayInOneSheet() {
        let f = flug("OS111", "VIE", "FRA", wien(25, 6, 50), 85)
        var e = ArrivalEntry()
        e.setKnown(true, for: f)
        XCTAssertNil(f.actualArrival, "Einschalten schlägt nur vor")
        e.at = wien(25, 10, 30)
        e.isTouched = true
        var d = FlightDraft(flight: f)
        d.day = wien(24, 12, 0)
        e.replan(f, with: d, now: jetzt)
        XCTAssertEqual([f.scheduledDeparture, f.actualArrival], [wien(24, 6, 50), wien(24, 10, 30)])
        XCTAssertEqual(e.at, wien(24, 10, 30), "das Feld zeigt, was der Flug sagt")
        XCTAssertTrue(e.isKnown && !e.wasDropped && !e.isTouched)
        e.isTouched = true
        e.keep(in: f, now: jetzt)
        XCTAssertEqual(f.arrivalDelayMinutes, 135, "„Fertig“ schreibt nichts Altes zurück")
        XCTAssertEqual(f.rights.amount, 0)
    }

    /// Passt die Ankunft nicht mehr zum Plan, sagt das Blatt es.
    func testDroppedArrivalIsAnnounced() {
        let f = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 10)
        var e = ArrivalEntry()
        e.isKnown = true
        var d = FlightDraft(flight: f)
        d.depText = "12:00"
        d.arrText = "13:25"
        e.replan(f, with: d, now: jetzt)
        XCTAssertNil(f.actualArrival)
        XCTAssertTrue(e.wasDropped && !e.isKnown)
        e.keep(in: f, now: jetzt)
        XCTAssertNil(f.actualArrival)
        e.setKnown(true, for: f)
        XCTAssertFalse(e.wasDropped, "wieder eingeschaltet, Hinweis weg")
    }

    // MARK: S6 bis S8

    /// LH 400 für sich gefordert, „Eine Buchung: Ja“ und zurück auf „Nein“: OS 111 gilt dadurch nicht als gefordert.
    func testAnswerThereAndBackKeepsTheOtherClaimOpen() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 200), b = flug("LH400", "FRA", "JFK", wien(24, 12, 5), 530, late: 300), all = [a, b]
        Claim.answer(false, for: all)
        Claim.answerFlew(true, for: b, in: all)
        XCTAssertEqual(summe(all), 850)
        Claim.of(b, in: all).markClaimed(letterCopied: false, now: wien(26, 9, 0))
        XCTAssertEqual(summe(all), 250)
        Claim.answer(true, for: all)
        XCTAssertEqual(summe(all), 0)
        Claim.answer(false, for: all)
        XCTAssertNil(a.claimedAt)
        XCTAssertEqual(summe(all), 250)
    }

    /// Beginn in Großbritannien ohne EU-Airline: derselbe Hinweis wie bei einem einzelnen Flug.
    func testTripFromBritainPointsToTheUKRules() {
        let a = flug("BA1", "MAN", "LHR", wien(24, 6, 0), 60, late: 0), b = flug("BA2", "LHR", "MAD", wien(24, 9, 0), 150, late: 200)
        for f in [a, b] { f.carrier = .otherOutside }
        b.bookedTogether = true
        XCTAssertEqual(fall(b, [a, b]).title, T("rights.head.uk"))
    }

    /// Zubringer 50 Minuten zu spät (Technik), Anschluss fünf Stunden zu spät (Unwetter): Nur wer LH 400 verpasste, hat Anspruch, also erst fragen.
    func testOnlyAMissedConnectionBlamesTheFeeder() {
        let (a, b) = newYork(late: 50, 300), all = [a, b]
        a.cause = .airline
        b.cause = .extraordinary
        b.bookedTogether = true
        XCTAssertEqual(fall(a, all).question, .flew(b.uuid))
        Claim.answerFlew(true, for: b, in: all)
        XCTAssertEqual(fall(a, all).title, T("rights.head.none"))
        XCTAssertEqual(summe(all), 0)
    }

    // MARK: Zweite Zahlung

    func testLateReplacementMentionsASecondPayment() {
        let weg = flug("OS205", "VIE", "BER", wien(24, 8, 20), 75), ersatz = flug("OS209", "VIE", "BER", wien(24, 14, 0), 75, late: 200), all = [weg, ersatz]
        weg.disruption = .cancellation
        weg.cancellationNoticeDays = 2
        weg.rerouted = true
        XCTAssertEqual(fall(weg, all).amount, 250, "genannt wird weiter nur einer")
        XCTAssertEqual(fall(weg, all).basis, T("rights.second"))
        // Wegen Unwetter annulliert: Dann zählt nur der Ersatzflug.
        weg.cause = .extraordinary
        XCTAssertEqual(fall(weg, all).amount, 250)
        XCTAssertNotEqual(fall(weg, all).basis, T("rights.second"))
        weg.cause = .unknown
        ersatz.setArrival(ersatz.scheduledArrival)
        XCTAssertNotEqual(fall(weg, all).basis, T("rights.second"), "pünktlicher Ersatz")
    }

    // MARK: Fragen statt raten

    /// Verpasst, ohne dass die Zeiten sagen, warum: kein Betrag, kein „kein Anspruch“, kein Schreiben.
    func testUnclearCaseAsksForAdvice() {
        let (a, b) = newYork(late: 0), neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530, late: 0), all = [a, b, neu]
        b.bookedTogether = true
        Plan.replace(b, with: neu, in: all)
        let c = Claim.of(a, in: all), seite = fall(a, all)
        XCTAssertEqual(c.rights.verdict, .advise)
        XCTAssertEqual([seite.title, seite.note, seite.basis], [T("rights.head.advise"), T("rights.adviseText"), ""])
        XCTAssertEqual(seite.amount, 0)
        XCTAssertNil(seite.action)
        XCTAssertNil(seite.question)
        XCTAssertFalse(seite.lines.contains(.deadline))
        XCTAssertTrue(RightsView.needsAdvice(c) && !RightsView.counts(c))
        XCTAssertNil(RightsView.openKey(c, now: jetzt))
        XCTAssertEqual(RightsView.tagKey(c.rights.verdict), "rights.adviseTag")
        XCTAssertNil(c.delayOnRunway, "keine Bahn mit Schwelle ohne Ergebnis")
        // Kam OS 111 doch zu spät, ist der Fall eindeutig.
        a.setArrival(a.scheduledArrival.addingTimeInterval(130 * 60))
        XCTAssertEqual(summe(all), 600)
    }

    /// Zwei Flüge zur selben Zeit: Erst muss feststehen, in welchem man saß.
    func testTwoFlightsAtTheSameTimeAreAskedAbout() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 240), b = flug("OS231", "VIE", "BER", wien(24, 7, 0), 75, late: 0), all = [a, b]
        XCTAssertEqual(fall(a, all).question, .flew(a.uuid))
        XCTAssertEqual(summe(all), 0)
        Claim.answerFlew(true, for: a, in: all)
        XCTAssertEqual(fall(a, all).question, .flew(b.uuid))
        Claim.answerFlew(false, for: b, in: all)
        XCTAssertEqual(summe(all), 250)
    }

    /// Nicht mitgenommen: Ob und wann der Ersatz ankam, entscheidet über den halben Betrag.
    func testDeniedBoardingAsksForTheReplacement() {
        let f = flug("VY8711", "VIE", "BCN", wien(24, 12, 0), 145)
        f.disruption = .deniedBoarding
        XCTAssertEqual(fall(f, [f]).question, .rerouted)
        XCTAssertEqual(fall(f, [f]).amount, 0)
        f.rerouted = false
        XCTAssertEqual(fall(f, [f]).amount, 250)
        XCTAssertTrue(fall(f, [f]).lines.contains(.rerouted), "bleibt änderbar")
        f.rerouted = nil
        f.setArrival(f.scheduledArrival.addingTimeInterval(90 * 60))
        XCTAssertEqual(f.rerouted, true)
        XCTAssertEqual(fall(f, [f]).amount, 125)
    }

    // MARK: Verspätung melden

    /// Nur eine der festen Verspätungen leuchtet; alles andere steht als Uhrzeit da.
    func testDelayPresets() {
        let f = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85)
        XCTAssertNil(FlightEditView.preset(f))
        for minutes in DelayChoice.presets {
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(TimeInterval(minutes * 60)))
            XCTAssertEqual(FlightEditView.preset(f), minutes)
        }
        for minutes in [45, 0, -30] {
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(TimeInterval(minutes * 60)))
            XCTAssertNil(FlightEditView.preset(f))
        }
    }
}
