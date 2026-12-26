import XCTest
import SwiftData
import UIKit
@testable import Startbahn

/// Runde 10: verpasster Anschluss, neuer Anschluss und eine Buchung für mehrere Flüge. Jeder Test stellt den Ablauf aus dem Prüfbericht nach.
@MainActor
final class ReiseTests: XCTestCase {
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

    /// OS 111 Wien–Frankfurt 06:50, LH 400 Frankfurt–New York 10:05.
    private func newYork(late: Int? = nil) -> (Flight, Flight) {
        (flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: late), flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530))
    }

    private func fall(_ f: Flight, _ flights: [Flight], _ now: Date) -> RightsCase { RightsCase.make(Claim.of(f, in: flights), now: now) }

    private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try body(code)
        }
    }

    // MARK: Q1

    /// OS 111 gut zwei Stunden zu spät, LH 400 weg, neuer Flug um 17:00, eine Buchung, rund sieben Stunden später in New York: bis zu 600 €.
    func testRebookedConnectionKeepsTheClaim() throws {
        let container = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let (a, b) = newYork(late: 130)
        b.gate = "Z 50"
        b.seat = "32K"
        b.boardingAt = wien(24, 9, 25)
        b.setNewDeparture(wien(24, 10, 10))
        [a, b].forEach { context.insert($0) }
        XCTAssertEqual(Plan.connection(from: a, to: b)?.buffer, .gone)

        // Das Formular kennt nur Strecke und Tag.
        var d = FlightDraft(instead: b, after: a)
        XCTAssertEqual([d.from, d.to], ["FRA", "JFK"])
        XCTAssertEqual([d.number, d.depText, d.arrText, d.seat, d.gate, d.terminal, d.boardingText, d.leaveText, d.bookingCode], Array(repeating: "", count: 9))
        XCTAssertEqual([Calendar.current.component(.month, from: d.day), Calendar.current.component(.day, from: d.day)], [12, 24])
        d.number = "LH 402"
        d.depText = "17:00"
        d.arrText = "19:50"
        NextSteps.replace(b, with: d, flights: [a, b], context: context)
        let all = try context.fetch(FetchDescriptor<Flight>())
        XCTAssertEqual(all.count, 3, "zusätzlich, nicht überschrieben")
        let c = try XCTUnwrap(all.first { $0.number == "LH402" })
        XCTAssertEqual([b.number, b.gate], ["LH400", "Z 50"])
        XCTAssertEqual(b.scheduledArrival, wien(24, 18, 55))
        XCTAssertEqual(c.departure, wien(24, 17, 0), "kein alter neuer Abflug")
        XCTAssertTrue(b.isMissed)

        // Start, Erinnerungen, Gratis-Plätze: nur noch der neue.
        let mittags = wien(24, 12, 0)
        guard case .next(let next) = StartPage.of(all, now: mittags) else { return XCTFail("kein nächster Flug") }
        XCTAssertEqual(next.number, "LH402")
        XCTAssertEqual(StartPage.upcoming(all, now: mittags).map(\.number), ["LH402"])
        XCTAssertFalse(ReminderPlanner.plans(flights: all, now: wien(24, 5, 0)).contains { $0.title.contains("LH 400") })
        XCTAssertEqual(Plan.used(all, now: mittags), 1)

        // Vor der Antwort steht nirgends „kein Anspruch“ und kein Betrag, bei allen dreien dieselbe Frage und in der Liste eine Zeile.
        for f in [a, b, c] {
            XCTAssertEqual(fall(f, all, wien(25, 12, 0)).question, .booking, f.number)
            XCTAssertEqual(fall(f, all, wien(25, 12, 0)).amount, 0)
        }
        XCTAssertEqual(RightsView.claims(all, now: wien(25, 12, 0)).map(\.numbers), ["OS\u{00A0}111 + LH\u{00A0}400"])

        // Eine Buchung: vor der Landung zählt noch nichts, danach fragt die App nach der Ankunft, dann steht der Betrag da, einmal.
        Claim.answer(true, for: Claim.of(a, in: all).legs)
        XCTAssertEqual(fall(a, all, wien(24, 20, 0)).title, T("rights.head.before"))
        XCTAssertNil(fall(a, all, wien(24, 20, 0)).action)
        XCTAssertEqual(fall(a, all, wien(25, 12, 0)).action, .enterArrival)
        XCTAssertEqual(Claim.of(a, in: all).arriving.number, "LH402")
        c.setArrival(wien(25, 1, 55))
        for f in [a, b, c] {
            let ergebnis = fall(f, all, wien(25, 12, 0)), claim = Claim.of(f, in: all)
            XCTAssertEqual(claim.input.arrivalDelayMinutes, 420, "gegen die geplante Ankunft von LH 400")
            XCTAssertEqual(claim.rights.verdict, .depends(amount: 600))
            XCTAssertEqual(try XCTUnwrap(claim.rights.distanceKm), try XCTUnwrap(Airports.distanceKm("VIE", "JFK")), accuracy: 0.1)
            XCTAssertEqual([ergebnis.title, ergebnis.note, ergebnis.basis], [T("rights.head.cause"), T("rights.perPersonDepends"), T("rights.trip")], "nur bedingt")
        }
        let faelle = RightsView.claims(all, now: wien(25, 12, 0))
        XCTAssertEqual(faelle.filter { RightsView.counts($0) }.map(\.rights.amount), [600])

        // Logbuch: nur, worin man saß.
        XCTAssertEqual(Set(Plan.flown(all, now: wien(25, 12, 0)).map(\.number)), ["OS111", "LH402"])
        XCTAssertEqual(LogbookStats.make(all, now: wien(25, 12, 0)).flights, 2)

        // Getrennt gebucht: jeder für sich, und für den verpassten allein gibt es nichts.
        Claim.answer(false, for: Claim.of(a, in: all).linked)
        XCTAssertEqual(fall(a, all, wien(25, 12, 0)).title, T("rights.head.none"))
        XCTAssertEqual(fall(b, all, wien(25, 12, 0)).note, T("rights.missedAlone"))
        XCTAssertEqual(RightsView.summary(Claim.of(b, in: all)), T("state.missed"))
        XCTAssertEqual(fall(c, all, wien(25, 12, 0)).title, T("rights.head.none"))

        // Der neue Anschluss wird wieder gelöscht: LH 400 gilt wieder.
        Plan.forget(c, in: all)
        XCTAssertFalse(b.isMissed)
    }

    /// Auch wer den neuen Anschluss über „Neu“ einträgt, bekommt kein „Anschluss weg“ mehr; er kostet keinen zusätzlichen Gratis-Platz.
    func testReplacementEnteredByHandIsRecognised() {
        let (a, b) = newYork(late: 130)
        let neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530)
        XCTAssertEqual(Plan.lostFlight(replacedBy: neu, in: [a, b])?.number, "LH400")
        let mehr = [a, b, flug("OS88", "JFK", "VIE", wien(29, 18, 40), 525), flug("OS501", "VIE", "FCO", wien(31, 7, 0), 100)]
        XCTAssertEqual(Plan.used(mehr, now: wien(24, 11, 0)), 3)
        XCTAssertTrue(Plan.canSave(neu, among: mehr, hasAccess: false, now: wien(24, 11, 0)))
        XCTAssertFalse(Plan.canSave(flug("OS7", "VIE", "BER", wien(28, 7, 0), 75), among: mehr, hasAccess: false, now: wien(24, 11, 0)))
        // Passt der Umstieg, ersetzt ein zweiter Flug auf der Strecke nichts.
        let (c, d) = newYork()
        XCTAssertNil(Plan.lostFlight(replacedBy: neu, in: [c, d]))
        // Umbuchung über einen anderen Ort: Erst der letzte Flug kommt am Ziel an.
        let eins = flug("BA903", "FRA", "LHR", wien(24, 13, 0), 100), zwei = flug("BA177", "LHR", "JFK", wien(24, 17, 0), 480, late: 0)
        Plan.replace(b, with: eins, in: [a, b, eins, zwei])
        XCTAssertEqual(Plan.route(of: b, in: [a, b, eins, zwei]).map(\.number), ["BA903", "BA177"])
        b.bookedTogether = true
        XCTAssertEqual(Claim.of(zwei, in: [a, b, eins, zwei]).arriving.number, "BA177")
        XCTAssertEqual(Claim.of(zwei, in: [a, b, eins, zwei]).input.arrivalDelayMinutes, 365)
        // Ein Ersatz, der nicht ans Ziel führt, ergibt keine erfundene Ankunft.
        Plan.replace(b, with: eins, in: [a, b, eins])
        XCTAssertNil(Claim.of(a, in: [a, b, eins]).input.arrivalDelayMinutes)
    }

    // MARK: Q2

    /// Um 12:15 landet OS 111 laut Schätzung, LH 400 ging um 10:05: Um 12:20 geht es um den verlorenen Anschluss, nicht um „laut Plan unterwegs“.
    func testAfterLandingTheLostConnectionStaysTheSubject() {
        let (a, b) = newYork()
        a.setNewDeparture(wien(24, 10, 50))
        func thema(_ hour: Int, _ minute: Int, _ flights: [Flight]) -> String {
            switch StartPage.of(flights, now: wien(24, hour, minute)) {
            case .stranded(let f, let next): return f.number + " vor " + next.number
            case .next(let f): return f.number
            case .landed(let f): return "gelandet " + f.number
            case .cancelled: return "annulliert"
            case .empty: return "leer"
            }
        }
        XCTAssertEqual(thema(10, 30, [a, b]), "OS111")
        XCTAssertEqual(thema(12, 14, [a, b]), "OS111")
        XCTAssertEqual(thema(12, 20, [a, b]), "OS111 vor LH400")
        XCTAssertEqual(thema(18, 54, [a, b]), "OS111 vor LH400", "bis zur geplanten Ankunft des Anschlusses")
        XCTAssertEqual(thema(19, 0, [a, b]), "gelandet OS111", "nie „gelandet LH 400“")
        XCTAssertEqual(ConnectionStrip.askKey(a, now: wien(24, 10, 30)), "conn.goneAsk")
        XCTAssertEqual(ConnectionStrip.askKey(a, now: wien(24, 11, 30)), "conn.goneAskLanding")
        XCTAssertEqual(ConnectionStrip.askKey(a, now: wien(24, 12, 20)), "conn.goneAskNow")
        XCTAssertEqual(FlightDetailView.mark(b, flights: [a, b], now: wien(24, 12, 20)).text, T("state.gone"))
        XCTAssertFalse(Plan.flown([a, b], now: wien(24, 23, 0)).contains { $0.number == "LH400" })
        // Die echte Ankunft war doch früher: Dann ist der Anschluss wieder das Thema.
        a.setNewDeparture(nil)
        a.setArrival(wien(24, 9, 0))
        XCTAssertEqual(thema(9, 5, [a, b]), "LH400")
    }

    // MARK: Q3

    /// (a) Wien–Istanbul–Bangkok: In einer Buchung ab Wien gilt die Verordnung auch für den zweiten Flug (EuGH C-537/17).
    func testOneBookingFromTheEUCoversTheSecondFlight() {
        let a = flug("TK1886", "VIE", "IST", wien(20, 14, 0), 140, late: 90), b = flug("TK68", "IST", "BKK", wien(20, 17, 20), 570, late: 480)
        XCTAssertEqual(Eu261.delayRule(b.rightsInput), .outside)
        XCTAssertEqual(fall(b, [a, b], wien(23, 12, 0)).question, .booking)
        b.bookedTogether = true
        let c = Claim.of(b, in: [a, b])
        XCTAssertEqual(c.rights.verdict, .depends(amount: 600))
        XCTAssertEqual(c.rule, .counts)
        b.bookedTogether = false
        XCTAssertEqual(fall(b, [a, b], wien(23, 12, 0)).note, T("rights.outside"))
        XCTAssertEqual(Claim.of(b, in: [a, b]).rights.amount, 0)
    }

    /// (b) New York–Frankfurt–Wien mit Lufthansa: Es zählt die Strecke vom ersten Abflug bis zum letzten Ziel (EuGH C-559/16), auch im Schreiben.
    func testOneBookingUsesTheWholeDistance() throws {
        let a = flug("LH401", "JFK", "FRA", wien(20, 22, 0), 440, late: 290), b = flug("OS126", "FRA", "VIE", wien(21, 7, 30), 85, late: 300)
        let jetzt = wien(23, 12, 0)
        XCTAssertEqual(fall(b, [a, b], jetzt).question, .booking)
        XCTAssertEqual(b.rights.amount, 250, "für sich allein")
        b.bookedTogether = true
        XCTAssertEqual(fall(b, [a, b], jetzt).question, .carrier, "erst, wer die Strecke in die EU flog")
        a.carrier = .ticket
        let c = Claim.of(b, in: [a, b])
        XCTAssertEqual(c.rights.verdict, .depends(amount: 600))
        XCTAssertGreaterThan(try XCTUnwrap(c.rights.distanceKm), 6700)
        b.bookingCode = "K7Q2MX"
        try inEveryLanguage { code in
            let brief = ClaimLetter(claim: Claim.of(b, in: [a, b]), amount: 600)
            XCTAssertEqual(brief.paragraphs.count, 7, code)
            XCTAssertTrue(brief.paragraphs[brief.accountIndex].contains("14"), code)
            for teil in ["LH\u{00A0}401", "OS\u{00A0}126", 600.0.money(), "K7Q2MX", 300.hoursMinutes] { XCTAssertTrue(brief.paragraphs[3].contains(teil), "\(code): \(teil)") }
            XCTAssertFalse(brief.plain.contains(250.0.money()), code)
        }
        // Flog eine Airline von außerhalb in die EU, sagt die App „unklar“ statt eines Betrags oder einer Absage.
        a.carrier = .otherOutside
        XCTAssertEqual(Claim.of(b, in: [a, b]).rights.verdict, .unclear)
        XCTAssertEqual([fall(b, [a, b], jetzt).title, fall(b, [a, b], jetzt).note], [T("rights.head.unclear"), T("rights.unclearText")])
        XCTAssertNil(fall(b, [a, b], jetzt).action)
        XCTAssertTrue(fall(b, [a, b], jetzt).lines.contains(.carrier), "weiter änderbar")
    }

    /// Anfang und Ende außerhalb der EU mit Umstieg darin: unklar. Unter drei Stunden bleibt es bei „kein Anspruch“.
    func testTransitThroughTheEUIsUnclear() {
        for (late, verdict) in [(400, Eu261.Verdict.unclear), (100, Eu261.Verdict.none)] {
            let a = flug("LH401", "JFK", "FRA", wien(20, 22, 0), 440, late: 240), b = flug("EK48", "FRA", "DXB", wien(21, 8, 0), 370, late: late)
            b.bookedTogether = true
            XCTAssertEqual(Claim.of(b, in: [a, b]).rights.verdict, verdict)
            XCTAssertEqual(Claim.of(b, in: [a, b]).rights.amount, 0)
        }
    }

    /// Annulliert in einer Buchung: Vorlauf, Ersatzflug und Grund gehören zum gestörten Flug, Strecke und Ankunft zur ganzen Reise.
    func testCancelledLegCountsForTheWholeTrip() {
        let (a, b) = newYork()
        a.disruption = .cancellation
        XCTAssertEqual(fall(a, [a, b], wien(25, 12, 0)).question, .booking)
        b.bookedTogether = true
        XCTAssertEqual(fall(b, [a, b], wien(25, 12, 0)).question, .notice)
        a.cancellationNoticeDays = 2
        XCTAssertEqual(fall(b, [a, b], wien(25, 12, 0)).question, .rerouted)
        a.rerouted = false
        XCTAssertEqual(Claim.of(b, in: [a, b]).rights.verdict, .depends(amount: 600))
        // Lange vorher annulliert gibt es dafür nichts; LH 400 zählt dann für sich weiter (R3). Womit man nach Frankfurt kam, steht nirgends:
        // erst fragen, ob man darin saß, dann nach der Ankunft.
        a.cancellationNoticeDays = 20
        XCTAssertEqual(Claim.of(a, in: [a, b]).rights.verdict, .none)
        XCTAssertEqual(Claim.of(b, in: [a, b]).rights.verdict, .needsFlew)
        Claim.answerFlew(true, for: b, in: [a, b])
        XCTAssertEqual(Claim.of(b, in: [a, b]).rights.verdict, .needsArrival)
    }

    /// Gefragt wird nur, wenn etwas schiefging; Hin- und Rückflug, Beispiele und alte Flüge ohne Störung sind keine Reise.
    func testBookingIsOnlyAskedWhenItMatters() {
        let (a, b) = newYork(late: 20)
        b.setArrival(b.scheduledArrival)
        XCTAssertEqual(Claim.of(a, in: [a, b]).booking, .alone)
        XCTAssertEqual(RightsView.claims([a, b], now: wien(26, 0, 0)).count, 2)
        let hin = flug("OS201", "VIE", "BER", wien(24, 7, 0), 75, late: 200), zurueck = flug("OS240", "BER", "VIE", wien(24, 18, 0), 75, late: 0)
        XCTAssertEqual(Plan.trip(with: hin, in: [hin, zurueck]).count, 1)
        XCTAssertEqual(Claim.of(hin, in: [hin, zurueck]).rights.amount, 250)
        let spaeter = flug("LH1", "FRA", "HAM", wien(26, 9, 0), 60)
        XCTAssertEqual(Plan.trip(with: a, in: [a, spaeter]).count, 1, "über 24 Stunden später")
        // Vor dem Flug steht der Betrag nur für diesen Flug allein da.
        let (c, d) = newYork()
        XCTAssertEqual(FlightRightsRow.entry(c, flights: [c, d], now: wien(23, 12, 0))?.text, T("rights.promiseAlone", 3, 250.0.money()))
        XCTAssertEqual(FlightRightsRow.entry(c, flights: [c], now: wien(23, 12, 0))?.text, T("rights.promise", 3, 250.0.money()))
    }

    /// Gefordert ist die Reise einmal, egal von welchem Flug aus.
    func testTripIsClaimedOnce() {
        let (a, b) = newYork(late: 130)
        b.setArrival(b.scheduledArrival.addingTimeInterval(400 * 60))
        b.bookedTogether = true
        XCTAssertEqual(RightsView.claims([a, b], now: wien(26, 0, 0)).filter { RightsView.counts($0) }.count, 1)
        Claim.of(a, in: [a, b]).markClaimed(letterCopied: true, now: wien(26, 9, 0))
        XCTAssertTrue(fall(a, [a, b], wien(26, 10, 0)).title.contains(wien(26, 9, 0).dayMonth()))
        XCTAssertEqual(RightsView.claims([a, b], now: wien(26, 10, 0)).filter { RightsView.counts($0) }.count, 0)
    }

    /// Alte Daten kennen beide neuen Angaben nicht: Sie öffnen sich, nichts gilt als verpasst oder beantwortet.
    func testOldFlightsHaveNoTripAnswers() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("alt-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = ordner.appendingPathComponent("fluege.store")
        try autoreleasepool {
            let c = try ModelContainer(for: AlteFassung.Flight.self, configurations: ModelConfiguration(url: datei))
            for (number, from, to, dep, minutes, late) in [("OS111", "VIE", "FRA", wien(24, 6, 50), 85.0, 130.0), ("LH400", "FRA", "JFK", wien(24, 10, 5), 530.0, 400.0)] {
                let alt = AlteFassung.Flight()
                alt.number = number
                alt.origin = from
                alt.destination = to
                alt.scheduledDeparture = dep
                alt.scheduledArrival = dep.addingTimeInterval(minutes * 60)
                alt.actualArrival = alt.scheduledArrival.addingTimeInterval(late * 60)
                c.mainContext.insert(alt)
            }
            try c.mainContext.save()
        }
        let c = try ModelContainer(for: Flight.self, configurations: ModelConfiguration(url: datei))
        let all = try c.mainContext.fetch(FetchDescriptor<Flight>())
        XCTAssertEqual(all.count, 2)
        XCTAssertTrue(all.allSatisfy { !$0.isMissed && $0.bookedTogether == nil && $0.flew == nil && $0.link == nil && $0.claimedAlone == nil })
        XCTAssertEqual(Claim.of(all[0], in: all).booking, .open)
        Claim.answer(true, for: Claim.of(all[0], in: all).legs)
        try c.mainContext.save()
        XCTAssertEqual(Claim.of(all[1], in: all).rights.amount, 600)
    }

    // MARK: Q4 bis Q11

    /// Q4: 23:50 auf 00:10 des Folgetags berichtigt ist kein anderer Reisetag; rückt der Tag, rücken Ankunft und neuer Abflug mit.
    func testCorrectedDepartureAroundMidnight() {
        let f = flug("OS25", "VIE", "BKK", wien(24, 23, 50), 605)
        f.setArrival(f.scheduledArrival.addingTimeInterval(10 * 60))
        let an = f.actualArrival
        var d = FlightDraft(flight: f)
        d.day = wien(25, 12, 0)
        d.depText = "00:10"
        d.apply(to: f)
        XCTAssertEqual(f.scheduledDeparture, wien(25, 0, 10))
        XCTAssertEqual(f.actualArrival, an)
        XCTAssertLessThan(abs(f.arrivalDelayMinutes), 60)
        XCTAssertEqual(f.rights.amount, 0)
        let g = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85)
        g.setNewDeparture(wien(24, 7, 50))
        d = FlightDraft(flight: g)
        d.day = wien(25, 12, 0)
        d.apply(to: g)
        XCTAssertEqual(g.departure, wien(25, 7, 50))
        XCTAssertEqual(g.departureDelayMinutes, 60, "nicht 23 Stunden früher")
    }

    /// Q5: Vor der Landung fragt die Zeile nach der Airline und öffnet genau das; eine Ankunft in der Zukunft wird nicht gespeichert.
    func testNoArrivalQuestionBeforeLanding() {
        let f = flug("LH401", "JFK", "FRA", wien(24, 22, 0), 440)
        f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(240 * 60))
        let vorher = wien(24, 20, 0), nachher = wien(25, 12, 0)
        XCTAssertEqual(FlightRightsRow.entry(f, flights: [f], now: vorher)?.text, T("rights.carrierAsk"))
        XCTAssertEqual(FlightRightsRow.entry(f, flights: [f], now: vorher)?.picksAirline, true, "die Zeile sagt „Wählen“")
        XCTAssertEqual(fall(f, [f], vorher).question, .carrier)
        XCTAssertNil(fall(f, [f], vorher).action)
        XCTAssertEqual(RightsView.openKey(Claim(f), now: vorher), "rights.afterLanding")
        XCTAssertEqual(fall(f, [f], nachher).action, .enterArrival)
        XCTAssertEqual(RightsView.openKey(Claim(f), now: nachher), "rights.addArrival")
        f.carrier = .ticket
        XCTAssertEqual(fall(f, [f], vorher).title, T("rights.head.before"))
        XCTAssertEqual(fall(f, [f], vorher).amount, 0)
        XCTAssertEqual(ArrivalEntry.problem(f.arrival, earliest: f.earliestArrival, now: vorher), "edit.arrivalFuture")
        XCTAssertNil(ArrivalEntry.problem(f.arrival, earliest: f.earliestArrival, now: nachher))
        XCTAssertEqual(ArrivalEntry.problem(f.departure, earliest: f.earliestArrival, now: nachher), "edit.arrivalTooEarly")
    }

    /// Q6: Annulliert ohne Angabe des Vorlaufs ist eine Frage, kein „0 Tage vorher“ mit Betrag.
    func testCancellationAsksForItsNotice() {
        let f = flug("OS205", "VIE", "BER", wien(20, 8, 20), 75)
        f.disruption = .cancellation
        f.rerouted = false
        XCTAssertEqual(f.rights.verdict, .needsNotice)
        let c = fall(f, [f], wien(23, 12, 0))
        XCTAssertEqual(c.question, .notice)
        XCTAssertEqual(c.amount, 0)
        XCTAssertFalse(c.lines.contains(.notice))
        XCTAssertEqual(RightsView.openKey(Claim(f)), "rights.noticeAsk")
        f.cancellationNoticeDays = Notice.week.rawValue
        XCTAssertEqual(f.rights.amount, 250)
        XCTAssertTrue(fall(f, [f], wien(23, 12, 0)).lines.contains(.notice), "bleibt änderbar")
        f.cancellationNoticeDays = Notice.more.rawValue
        XCTAssertEqual(f.rights.verdict, .none)
        f.cancellationNoticeDays = nil
        f.cause = .extraordinary
        XCTAssertEqual(f.rights.verdict, .none, "dann muss niemand antworten")
        XCTAssertEqual([0, 6, 7, 13, 14, 60].map { Notice(days: $0) }, [.week, .week, .two, .two, .more, .more], "auch Tage aus älteren Fassungen")
    }

    /// Q7: Die Zeile im Flug nennt die Bedingung, solange der Grund offen ist.
    func testRowNamesTheOpenCause() {
        let f = flug("EW9581", "PMI", "VIE", wien(20, 17, 15), 135, late: 221)
        XCTAssertEqual(FlightRightsRow.entry(f, flights: [f], now: wien(23, 12, 0))?.text, T("detail.rightsDepends", 250))
        f.cause = .airline
        XCTAssertEqual(FlightRightsRow.entry(f, flights: [f], now: wien(23, 12, 0))?.text, T("detail.rights", 250))
    }

    /// Q8, Q9: Auch der Umbuchungstext bleibt auf diesem iPhone; ist die App nicht vorn, sind Name und Konto ganz abgedeckt.
    func testPrivateTextsStayPrivate() {
        LetterView.put("Buchungscode K7Q2MX")
        XCTAssertEqual(UIPasteboard.general.string, "Buchungscode K7Q2MX")
        XCTAssertEqual(LetterView.pasteOptions(now: wien(24, 0, 0))[.localOnly] as? Bool, true)
        XCTAssertEqual(LetterView.fieldOpacity(shows: true, covered: true), 0)
        XCTAssertEqual(LetterView.fieldOpacity(shows: true, covered: false), 1)
        XCTAssertGreaterThan(LetterView.fieldOpacity(shows: false, covered: false), 0, "die leere Lücke bleibt antippbar")
    }

    /// Q10: Annulliert mit „Ersatzflug: Ja“ und eingetragenem Ersatzflug ist ein Flug im Logbuch, nicht zwei.
    func testReplacementCountsOnce() {
        let weg = flug("OS111", "VIE", "FRA", wien(20, 6, 50), 85), ersatz = flug("OS113", "VIE", "FRA", wien(20, 9, 0), 85, late: 0)
        weg.disruption = .cancellation
        weg.rerouted = true
        XCTAssertEqual(LogbookStats.make([weg], now: wien(23, 0, 0)).flights, 1)
        XCTAssertEqual(LogbookStats.make([weg, ersatz], now: wien(23, 0, 0)).flights, 1)
        XCTAssertEqual(Plan.flown([weg, ersatz], now: wien(23, 0, 0)).map(\.number), ["OS113"])
        // Mit dem Ersatz kam man an einem anderen Tag an: Dann ist OS 113 ein anderer Flug.
        weg.setArrival(wien(21, 12, 0))
        XCTAssertEqual(LogbookStats.make([weg, ersatz], now: wien(23, 0, 0)).flights, 2)
    }

    /// Q11: Eine geplante Zeit heißt auf Englisch nicht „as planned“, das klingt nach pünktlich.
    func testScheduledIsNotCalledPunctual() {
        inEveryLanguage { code in
            guard code == "en" else { return }
            for key in ["flights.landed.title", "detail.landed", "flights.underway", "flights.connecting"] {
                XCTAssertFalse(T(key).localizedCaseInsensitiveContains("as planned"), key)
            }
        }
    }

    // MARK: Oberfläche

    /// Der Richtwert ist in jeder Sprache ein eigener, unterstrichener Teil des Satzes, und nichts vom Satz geht verloren.
    func testGuideIsPartOfTheSentence() {
        inEveryLanguage { code in
            for (gap, planned) in [(110, 110), (75, 110), (45, 45)] {
                let c = Plan.Connection(airport: "FRA", gapMinutes: gap, plannedMinutes: planned, walkMinutes: 45)
                let rest = ConnectionStrip.words(c).rest, teile = ConnectionStrip.guideParts(rest, need: c.needMinutes)
                XCTAssertEqual(teile.before + teile.guide + teile.after, rest, code)
                XCTAssertFalse(teile.before.isEmpty, "\(code): \(rest)")
                XCTAssertTrue(teile.guide.contains("65"), code)
            }
        }
    }

    /// Von Bahn zu Bahn: Das Flugzeug steigt, neigt sich in Flugrichtung, bleibt im Bild und steht am Ende waagrecht auf der Landebahn.
    func testRouteRunsFromRunwayToRunway() {
        for (width, height) in [(375.0, 56.0), (402, 64), (440, 64)] as [(CGFloat, CGFloat)] {
            let course = RouteCourse(width: width, height: height)
            XCTAssertLessThan(course.plane(0).degrees, -10, "steigt")
            XCTAssertEqual(course.plane(0.5).degrees, 0, accuracy: 0.5)
            XCTAssertGreaterThan(course.plane(1).degrees, 10, "sinkt")
            var last: CGFloat = 0
            for step in stride(from: 0.0, through: 2, by: 0.05) {
                let p = course.plane(CGFloat(step))
                XCTAssertGreaterThan(p.center.x, last)
                XCTAssertGreaterThanOrEqual(p.center.y, RouteCourse.plane / 2)
                XCTAssertLessThanOrEqual(p.center.y, height)
                last = p.center.x
            }
            let stand = course.plane(2)
            XCTAssertEqual(stand.degrees, 0, accuracy: 0.001)
            XCTAssertEqual(stand.center.y, course.ground, accuracy: 0.001)
            XCTAssertGreaterThan(stand.center.x - RouteCourse.plane / 2, width - RouteCourse.landing + RouteCourse.keys)
            XCTAssertLessThan(stand.center.x + RouteCourse.plane / 2, width - 20)
            XCTAssertLessThan(course.gap(0.5).flown, course.gap(0.5).ahead)
        }
        XCTAssertEqual(RouteArc.stage(0.4), 0.4)
        XCTAssertEqual(RouteArc.stage(1), 2)
    }

    /// Früheren Flug eintragen: gestern, also unter „Datum“ und nicht unter den vier Tagen.
    func testPastFlightStartsYesterday() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let gestern = AddFlightView.yesterday(wien(24, 9, 0), calendar: cal)
        XCTAssertEqual(gestern, wien(23, 0, 0))
        XCTAssertFalse(AddFlightView.days(from: wien(24, 9, 0), calendar: cal).contains(gestern))
    }

    /// Bezahlseite: Verlängerung und Kündigung in einem Satz, Betrag, Zeitraum und Tag der Abbuchung am Knopf, nichts davon doppelt.
    func testPaywallSaysEverythingOnce() throws {
        let tarife = Tarif.muster(AppRecipe.config.subscriptions)
        let jahr = try XCTUnwrap(tarife.first), monat = try XCTUnwrap(tarife.last)
        inEveryLanguage { code in
            let klein = T("pay.fine.short"), test = T("pay.line.trial", "1. 1. 2027", jahr.preis, jahr.zeitraum), sofort = T("pay.line", monat.preis, monat.zeitraum)
            XCTAssertTrue(klein.contains("24"), code)
            XCTAssertFalse(klein.contains(jahr.preis))
            XCTAssertTrue(test.contains("1. 1. 2027") && test.contains(jahr.preis) && test.contains(jahr.zeitraum), code)
            XCTAssertTrue(sofort.contains(monat.preis) && sofort.contains(monat.zeitraum), code)
            XCTAssertFalse(test.contains("24") || sofort.contains("24"), code)
        }
    }
}
