import XCTest
@testable import Startbahn

/// Runde 14: Abläufe aus dem Prüfbericht (U1 bis U7). „Nicht mitgenommen“ gilt überall wie „annulliert“: In dem Flug sitzt niemand mehr.
@MainActor
final class Runde14Tests: XCTestCase {
    private let zone = TimeZone(identifier: "Europe/Vienna")

    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ from: String, _ to: String, _ dep: Date, _ minutes: Int, late: Int? = nil) -> Flight {
        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(TimeInterval(minutes * 60)))
        if let late { f.setArrival(f.scheduledArrival.addingTimeInterval(TimeInterval(late * 60))) }
        return f
    }

    private var jetzt: Date { wien(28, 12, 0) }
    private func fall(_ f: Flight, _ flights: [Flight]) -> RightsCase { RightsCase.make(Claim.of(f, in: flights), now: jetzt) }
    private func geflogen(_ flights: [Flight]) -> [String] { Plan.flown(flights, now: jetzt).map(\.number).sorted() }

    /// OS 111 um 6:50, überbucht; LH 400 um 10:05.
    private func reise() -> (a: Flight, b: Flight) {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530)
        a.disruption = .deniedBoarding
        return (a, b)
    }

    private func thema(_ page: StartPage) -> String {
        switch page {
        case .empty: return "leer"
        case .cancelled(let f): return "ohne einen " + f.number
        case .landed(let f): return "gelandet " + f.number
        case .stranded(let f, let next): return "gestrandet " + f.number + " " + next.number
        case .next(let f): return "nächster " + f.number
        }
    }

    // MARK: U1

    /// Der Start zeigt den Ersatz, vor und nach dem Abflug des überbuchten Flugs. Nie sitzt man in dem.
    func testDeniedFlightLeavesTheStart() {
        let (a, b) = reise(), neu = flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85), all = [a, neu, b]
        for at in [wien(24, 5, 0), wien(24, 6, 52), wien(24, 7, 0)] {
            XCTAssertEqual(thema(StartPage.of(all, now: at)), "nächster OS113")
            XCTAssertEqual(StartPage.upcoming(all, now: at).map(\.number), ["OS113", "LH400"])
            XCTAssertEqual(StartPage.grounded(all, now: at).map(\.number), ["OS111"], "steht weiter unten, mit dem Weg zu den Rechten")
        }
        // Ohne Ersatz ist er das Thema, bis zu seiner geplanten Ankunft; danach fragt niemand, wann er landete.
        XCTAssertEqual(thema(StartPage.of([a, b], now: wien(24, 7, 0))), "ohne einen OS111")
        XCTAssertEqual(thema(StartPage.of([a, b], now: wien(24, 8, 20))), "nächster LH400")
        XCTAssertEqual(thema(StartPage.of([a], now: wien(24, 8, 20))), "leer")
        XCTAssertNil(StartPage.feeder(of: b, in: [a, b], now: wien(24, 9, 0)), "man steht nicht am Umsteigeort")
        XCTAssertNil(Plan.missed(after: a, in: [a, b]))
    }

    /// Auch ein Ersatz über einen anderen Ort löst ihn ab, bei beiden Arten.
    func testReplacementByAnotherRouteLeadsTheStart() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let (a, b) = reise(), eins = flug("SN1", "VIE", "BRU", wien(24, 7, 30), 60), zwei = flug("SN2", "BRU", "FRA", wien(24, 9, 0), 30)
            a.disruption = art
            XCTAssertEqual(thema(StartPage.of([a, eins, zwei, b], now: wien(24, 7, 0))), "nächster SN1")
        }
    }

    /// Der Gratis-Platz wird frei: Der Ersatz lässt sich ohne Plus speichern.
    func testDeniedFlightFreesItsPlace() {
        let (a, b) = reise(), c = flug("OS88", "JFK", "VIE", wien(29, 18, 40), 525), neu = flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85), now = wien(24, 7, 0)
        a.disruption = .none
        XCTAssertFalse(Plan.canSave(neu, among: [a, b, c], hasAccess: false, now: now))
        a.disruption = .deniedBoarding
        XCTAssertEqual(Plan.used([a, b, c], now: now), 2)
        XCTAssertTrue(Plan.canSave(neu, among: [a, b, c], hasAccess: false, now: now))
    }

    /// Der Anschluss ist gefährdet, bis ein anderer Flug rechtzeitig dort landet.
    func testDeniedFeederPutsTheConnectionAtRisk() {
        let (a, b) = reise(), now = wien(24, 7, 0)
        XCTAssertEqual(Plan.risk(for: b, in: [a, b])?.number, "OS111")
        XCTAssertEqual(HeadLine.of(b, link: nil, flights: [a, b], now: now).flag, T("state.risk"))
        XCTAssertEqual(FlightDetailView.mark(b, flights: [a, b], now: now).text, T("state.risk"))
        XCTAssertNil(Plan.risk(for: b, in: [a, flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85), b]))
        // Ging auch der zweite ohne ihn, ist der nicht mehr „gefährdet“.
        b.disruption = .deniedBoarding
        XCTAssertNil(Plan.risk(for: b, in: [a, b]))
        // Mit großer Verspätung abgeflogen: Den Anschluss verpasst nur, wer darin saß.
        b.disruption = .none
        a.setNewDeparture(a.scheduledDeparture.addingTimeInterval(240 * 60))
        XCTAssertNil(Plan.missed(after: a, in: [a, b]))
        a.disruption = .none
        XCTAssertEqual(Plan.missed(after: a, in: [a, b])?.number, "LH400")
    }

    /// Vor dem Abflug eingetragen: keine Erinnerung mehr an OS 111, nur an den Ersatz.
    func testDeniedFlightIsNotRemindedOf() {
        let (a, b) = reise(), neu = flug("OS113", "VIE", "FRA", wien(24, 7, 50), 85), items = ReminderPlanner.plans(flights: [a, neu, b], now: wien(22, 12, 0))
        XCTAssertFalse(items.contains { $0.id.contains(a.uuid.uuidString) || $0.title.contains("OS 111") })
        XCTAssertEqual(items.count, 4)
    }

    /// Schreiben und Hinweis sagen, was war: nicht mitgenommen, nicht „annulliert“.
    func testNextStepsSayWhatHappened() {
        let (a, b) = reise()
        XCTAssertTrue(NextSteps.letter(.cancelled, first: a, next: b).hasPrefix(String(T("steps.letterDenied").prefix(12))))
        XCTAssertEqual(NextSteps.note(.cancelled, first: a, next: b), T("steps.riskNoteDenied", "OS 111"))
        XCTAssertFalse(NextSteps.letter(.cancelled, first: a, next: b).contains("\u{1}"))
        XCTAssertNotEqual(T("steps.letterDenied"), "steps.letterDenied")
        a.disruption = .cancellation
        XCTAssertEqual(NextSteps.note(.cancelled, first: a, next: b), T("steps.riskNote", "OS 111"))
        XCTAssertNotEqual(T("steps.riskNote"), T("steps.riskNoteDenied"))
    }

    /// In der Tabelle zum Teilen stand er als „scheduled“.
    func testDeniedFlightInTheTable() {
        let (a, b) = reise()
        XCTAssertTrue(LogbookStats.csv([a], locale: Locale(identifier: "en_US")).contains(",denied"))
        XCTAssertFalse(LogbookStats.csv([b], locale: Locale(identifier: "en_US")).contains(",denied"))
    }

    /// Eine Ankunft mit dem Ersatz muss auch bei „Nicht mitgenommen“ zu keinem Plan passen.
    func testArrivalWithTheReplacementSurvivesACorrection() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), an = wien(24, 11, 0)
            a.disruption = art
            a.setArrival(an)
            var d = FlightDraft(flight: a)
            d.depText = "03:30"
            d.arrText = "04:55"
            d.apply(to: a)
            XCTAssertEqual(a.actualArrival, an, "nur die geplante Zeit war falsch")
            d = FlightDraft(flight: a)
            d.day = wien(22, 12, 0)
            d.apply(to: a)
            XCTAssertNil(a.actualArrival, "anderer Tag: neu fragen")
        }
    }

    // MARK: U2

    /// Der Ersatz kommt nach dem Abflug von LH 400 an, LH 402 trägt weiter: In LH 400 saß niemand.
    func testLogbookSkipsTheLostConnection() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let (a, b) = reise(), neu = flug("OS115", "VIE", "FRA", wien(24, 9, 20), 85, late: 0), c = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530, late: 0)
            a.disruption = art
            a.rerouted = true
            XCTAssertEqual(geflogen([a, neu, b, c]), ["LH402", "OS115"])
            XCTAssertEqual(geflogen([a, neu, b]), ["OS115"], "auch ohne den neuen Anschluss")
            b.flew = true
            XCTAssertEqual(geflogen([a, neu, b]), ["LH400", "OS115"], "der Nutzer weiß es besser")
        }
    }

    /// Ohne Ersatz kam man nicht nach Frankfurt, also flog man auch nicht weiter; mit eingetragener Ankunft schon.
    func testLogbookWithoutReplacementIsEmpty() {
        let (a, b) = reise(), weiter = flug("AA1", "JFK", "ORD", wien(24, 21, 0), 150)
        for antwort in [false, nil] as [Bool?] {
            a.rerouted = antwort
            XCTAssertEqual(geflogen([a, b, weiter]), [], "die ganze Kette")
        }
        a.rerouted = true
        XCTAssertEqual(geflogen([a, b]), ["LH400", "OS111"], "Ersatz nicht eingetragen: einmal, und der Anschluss zählt")
        a.rerouted = false
        b.setArrival(b.scheduledArrival)
        XCTAssertEqual(geflogen([a, b, weiter]), ["AA1", "LH400"])
        // Lange vorher annulliert: Wie es dann weiterging, steht nur nicht da.
        b.setArrival(nil)
        a.disruption = .cancellation
        a.cancellationNoticeDays = 30
        XCTAssertEqual(geflogen([a, b]), ["LH400"])
        // Ein anderer eigener Flug brachte ihn hin.
        a.cancellationNoticeDays = 1
        XCTAssertEqual(geflogen([a, flug("LH1", "MUC", "FRA", wien(24, 7, 0), 60), b]), ["LH1", "LH400"])
    }

    // MARK: U3

    /// Getrennt gebucht, der Ersatz landet 33 Minuten vor dem nächsten Flug: Geplant war mehr, also erst fragen, ob man mitflog.
    func testShortStopAfterTheReplacementIsAsked() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let a = flug("OS1", "BCN", "MAD", wien(24, 19, 16), 77), neu = flug("OS2", "BCN", "MAD", wien(24, 22, 17), 77, late: 0), b = flug("OS3", "MAD", "MUC", wien(25, 0, 7), 155)
            let all = [a, neu, b]
            a.disruption = art
            a.cancellationNoticeDays = 1
            a.rerouted = true
            b.bookedTogether = false
            XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
            b.setArrival(b.scheduledArrival.addingTimeInterval(360 * 60))
            XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
            XCTAssertEqual(fall(b, all).amount, 0)
            // Diesen knappen Umstieg selbst so gebucht: keine Frage.
            a.rerouted = false
            XCTAssertNotEqual(fall(b, all).question, .flew(b.uuid))
        }
    }

    // MARK: U4

    /// Unwetter, über Lissabon weiter, der zweite Ersatzflug über fünf Stunden zu spät, der dritte pünktlich: Erst fragen, ob das der Ersatz war.
    func testLateDetourAsksForTheReplacement() {
        let a = flug("LH1", "MUC", "VIE", wien(24, 6, 0), 67), b = flug("LH2", "VIE", "BCN", wien(24, 10, 0), 145)
        let eins = flug("OS1", "MUC", "LIS", wien(24, 17, 0), 192, late: 0), zwei = flug("OS2", "LIS", "VIE", wien(24, 23, 0), 217, late: 323)
        let drei = flug("OS3", "VIE", "BCN", wien(25, 14, 30), 145, late: 0), all = [a, b, eins, zwei, drei]
        a.disruption = .cancellation
        a.cause = .extraordinary
        a.cancellationNoticeDays = 0
        eins.stayed = false
        drei.stayed = false
        for f in all { f.bookedTogether = true }
        XCTAssertEqual(Claim.of(zwei, in: all).rights.verdict, .needsReroute)
        XCTAssertEqual(Claim.of(zwei, in: all).subject.uuid, a.uuid)
        XCTAssertNotEqual(fall(zwei, all).title, T("rights.head.none"))
        // Pünktlich: Dann gibt es dafür nichts, und niemand fragt.
        zwei.setArrival(zwei.scheduledArrival)
        XCTAssertEqual(Claim.of(zwei, in: all).rights.verdict, .none)
    }

    // MARK: U5

    /// Frankfurt–Istanbul–Dubai: Der zweite Flug allein liegt außerhalb der EU, die Reise nicht.
    func testUnknownReplacementOutsideTheEUIsMentioned() {
        let a = flug("TK1", "FRA", "IST", wien(24, 8, 0), 180, late: 0), b = flug("TK2", "IST", "DXB", wien(24, 13, 0), 270), satz = T("rights.replacementLate")
        b.disruption = .cancellation
        b.cause = .extraordinary
        b.cancellationNoticeDays = 1
        b.rerouted = true
        b.setArrival(b.scheduledArrival.addingTimeInterval(400 * 60))
        XCTAssertEqual(Claim.of(b, in: [a, b]).rule, .outside)
        XCTAssertTrue(fall(b, [a, b]).note.contains(satz))
        XCTAssertFalse(fall(b, [b]).note.contains(satz), "allein gilt die Verordnung sicher nicht")
        a.bookedTogether = nil
        b.bookedTogether = false
        XCTAssertFalse(fall(b, [a, b]).note.contains(satz), "getrennt gebucht auch nicht")
    }

    // MARK: U6

    /// 23:50 geplant, 00:20 gewählt, dann 23:40: wieder der geplante Tag. Nur wenn die App den nächsten Tag gesetzt hat.
    func testClockBackBeforeThePlan() {
        let plan = wien(24, 23, 50)
        var uhr = ClockChoice()
        XCTAssertEqual(uhr.pick(wien(24, 0, 20), was: plan, plan: plan, in: zone), wien(25, 0, 20))
        XCTAssertTrue(uhr.dayByApp)
        XCTAssertEqual(uhr.pick(wien(25, 0, 40), was: wien(25, 0, 20), plan: plan, in: zone), wien(25, 0, 40))
        XCTAssertEqual(uhr.pick(wien(25, 23, 40), was: wien(25, 0, 40), plan: plan, in: zone), wien(24, 23, 40))
        XCTAssertFalse(uhr.dayByApp)
        // „+30 min“ rückt ebenso über Mitternacht.
        uhr.set(wien(25, 0, 20), plan: plan, in: zone)
        XCTAssertEqual(uhr.pick(wien(25, 23, 40), was: wien(25, 0, 20), plan: plan, in: zone), wien(24, 23, 40))
        // Den Tag selbst gewählt: 13 Stunden später bleibt 13 Stunden später.
        uhr = ClockChoice()
        XCTAssertEqual(uhr.pick(wien(25, 23, 50), was: plan, plan: plan, in: zone), wien(25, 23, 50))
        XCTAssertEqual(uhr.pick(wien(25, 0, 20), was: wien(25, 23, 50), plan: plan, in: zone), wien(25, 0, 20))
        XCTAssertEqual(uhr.pick(wien(25, 13, 0), was: wien(25, 0, 20), plan: plan, in: zone), wien(25, 13, 0))
    }

    // MARK: U7

    /// OS 111 fiel aus, mit dem Direktflug vor dem Abflug des Anschlusses angekommen: Wer nur den Sitz ändert, verliert die Ankunft nicht.
    func testEarlyArrivalSurvivesASeatChange() {
        for art in [Eu261.Disruption.cancellation, .deniedBoarding] {
            let a = flug("OS1", "VIE", "BER", wien(24, 6, 0), 75), b = flug("LH2", "BER", "HAM", wien(24, 12, 0), 55), an = wien(24, 9, 0), all = [a, b]
            a.disruption = art
            b.setArrival(an, earliest: Plan.earliestArrival(of: b, in: all))
            var entry = ArrivalEntry(), d = FlightDraft(flight: b)
            entry.isKnown = true
            entry.at = an
            d.seat = "14A"
            entry.replan(b, with: d, among: all, now: jetzt)
            XCTAssertEqual(b.actualArrival, an)
            XCTAssertEqual(b.seat, "14A")
            XCTAssertFalse(entry.wasDropped)
            // Gerade erst im Feld geändert, noch nicht gespeichert.
            entry.at = wien(24, 9, 30)
            entry.isTouched = true
            entry.replan(b, with: FlightDraft(flight: b), among: all, now: jetzt)
            XCTAssertEqual(b.actualArrival, wien(24, 9, 30))
            // Fiel davor nichts aus, bleibt sie unmöglich.
            a.disruption = .none
            entry.replan(b, with: FlightDraft(flight: b), among: all, now: jetzt)
            XCTAssertNil(b.actualArrival)
            XCTAssertTrue(entry.wasDropped)
        }
    }
}
