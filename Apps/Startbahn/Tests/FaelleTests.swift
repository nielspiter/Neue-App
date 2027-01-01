import XCTest
import SwiftData
@testable import Startbahn

/// Alle Fälle für „Rechte“ entstehen an einer Stelle (`Trips`). Die Tabelle prüft sie gegen einen eigenen Nachbau in Python und gegen das, was
/// für die wirkliche Reise zusteht; darunter stehen die Abläufe aus dem Prüfbericht der Runde 11 (R1 bis R8).
@MainActor
final class FaelleTests: XCTestCase {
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

    private func fall(_ f: Flight, _ flights: [Flight]) -> RightsCase { RightsCase.make(Claim.of(f, in: flights), now: wien(28, 12, 0)) }
    private func liste(_ flights: [Flight]) -> [Claim] { RightsView.claims(flights, now: wien(28, 12, 0)) }
    private func summe(_ flights: [Flight]) -> Int { liste(flights).filter { RightsView.counts($0) }.reduce(0) { $0 + $1.rights.amount } }

    // MARK: Tabelle

    private static func fields(_ s: Substring, _ mark: Character) -> [Substring] { s.split(separator: mark, omittingEmptySubsequences: false) }

    private func fluege(_ text: Substring) -> [Flight] {
        let zero = wien(1, 0, 0)
        func at(_ s: Substring) -> Date? { Double(s).map { zero.addingTimeInterval($0 * 60) } }
        var ersatz: [(Flight, String)] = []
        let all = Self.fields(text, ";").map { zeile -> Flight in
            let t = Self.fields(zeile, ",")
            let ab = at(t[3]) ?? zero, dauer = Double(t[4]) ?? 0
            let f = Flight(number: "X", origin: String(t[1]), destination: String(t[2]), scheduledDeparture: ab, scheduledArrival: ab.addingTimeInterval(dauer * 60))
            f.number = String(t[0])
            f.actualArrival = at(t[5])
            if t[6] == "1" { f.disruption = .cancellation } else if t[7] == "1" { f.disruption = .deniedBoarding }
            f.rerouted = t[8].isEmpty ? nil : t[8] == "1"
            if t[9] == "ext" { f.cause = .extraordinary }
            if !t[10].isEmpty { ersatz.append((f, String(t[10]))) }
            if !t[11].isEmpty { f.claimedAt = zero }
            return f
        }
        for (f, number) in ersatz { f.replacedBy = all.first { $0.number == number }?.uuid }
        return all
    }

    private func wort(_ v: Eu261.Verdict) -> String {
        switch v {
        case .likely: return "likely"
        case .depends: return "depends"
        case .none: return "none"
        case .needsAirline: return "carrier"
        case .needsReroute: return "needsReroute"
        case .needsNotice: return "needsNotice"
        case .needsBooking: return "booking"
        case .needsFlew: return "flew"
        case .advise: return "advise"
        case .needsStay: return "stay"
        case .unclear: return "unclear"
        case .ukRules: return "uk"
        case .needsArrival: return "arrival"
        case .movedForward: return "forward"
        case .unknown: return "unknown"
        }
    }

    private func bild(_ claims: [Claim]) -> String {
        claims.map { c in c.flights.map(\.number).sorted().joined(separator: "+") + ":" + wort(c.rights.verdict) + ":" + String(c.rights.amount) }.joined(separator: " ")
    }

    /// Beantwortet die offene Frage eines Falls wahrheitsgemäß. `false`: Sie ist nicht offen, oder der Nutzer weiß es nicht.
    private func antworte(_ c: Claim, _ wahr: [String: [Substring]], _ all: [Flight]) -> Bool {
        func value(_ f: Flight, _ i: Int) -> Substring? { wahr[f.number].flatMap { $0[i].isEmpty ? nil : $0[i] } }
        switch c.rights.verdict {
        case .needsStay:
            guard let f = c.stayAt, let v = value(f, 2) else { return false }
            f.stayed = v == "1"
        case .needsBooking:
            // Alle gleich: die eine Antwort für alle. Sonst „Nur ein Teil“ und je Umstieg.
            let offen = c.askLeg.map { [$0] } ?? Array(c.legs.dropFirst()), antworten = offen.compactMap { value($0, 1) }
            guard antworten.count == offen.count, let v = antworten.first else { return false }
            if c.askLeg == nil, Set(antworten).count == 1 { Claim.answer(v == "1", for: c.legs) } else { offen[0].bookedTogether = v == "1" }
        case .needsFlew:
            guard let f = c.flewLeg, let v = value(f, 7) else { return false }
            Claim.answerFlew(v == "1", for: f, in: all)
        case .needsNotice:
            guard let v = value(c.subject, 3) else { return false }
            c.subject.cancellationNoticeDays = Int(v)
        case .needsReroute:
            if c.subject.rerouted == nil, let v = value(c.subject, 4) { c.subject.rerouted = v == "1" } else { return ankunft(c, wahr, all) }
        case .needsAirline:
            guard let v = value(c.carrierLeg, 5) else { return false }
            c.carrierLeg.carrier = v == "EU" ? .otherEU : .otherOutside
        case .needsArrival: return ankunft(c, wahr, all)
        default: return false
        }
        return true
    }

    private func ankunft(_ c: Claim, _ wahr: [String: [Substring]], _ all: [Flight]) -> Bool {
        guard c.arriving.actualArrival == nil, let v = wahr[c.arriving.number]?[6], let minutes = Double(v) else { return false }
        c.arriving.setArrival(wien(1, 0, 0).addingTimeInterval(minutes * 60), earliest: Plan.earliestArrival(of: c.arriving, in: all))
        return true
    }

    /// Über 1.400 Reisen, auch mit gemischter Buchung: jeder Flug in genau einem Fall, bei keinem Schritt mehr, als zusteht, nie verneint, was
    /// möglich ist, am Ende genau der richtige Betrag oder „prüfen lassen“, und nach dem Fordern bei keiner anderen Antwort ein zweites Mal.
    func testManyTripsNeverTooMuchAndNeverDenied() {
        let zeilen = (FallTabelle.reisen + "\n" + FallTabelle.runde13).split(separator: "\n")
        XCTAssertGreaterThan(zeilen.count, 1400)
        for zeile in zeilen {
            let t = Self.fields(zeile, "|"), name = String(t[0])
            var all = fluege(t[1])
            var wahr: [String: [Substring]] = [:]
            for a in Self.fields(t[2], ";") where !a.isEmpty {
                let w = Self.fields(a, ",")
                wahr[String(w[0])] = w
            }
            let soll = Int(t[3]) ?? -1
            func offen(_ claims: [Claim]) -> Int { claims.filter { RightsView.counts($0) }.reduce(0) { $0 + $1.rights.amount } }
            XCTAssertEqual(bild(Trips(all).claims), String(t[5]), name + ", am Anfang")
            var claims: [Claim] = []
            for schritt in 0..<40 {
                claims = Trips(all).claims
                XCTAssertEqual(claims.flatMap { $0.flights.map(\.number) }.sorted(), all.map(\.number).sorted(), "\(name): jeder Flug einmal")
                XCTAssertLessThanOrEqual(offen(claims), soll, "\(name), Schritt \(schritt): zu viel")
                if soll > 0 { XCTAssertFalse(claims.allSatisfy { $0.rights.verdict == .none }, "\(name), Schritt \(schritt): verneint") }
                // Solange gefragt wird, steht nirgends „kein Anspruch“ und kein Betrag.
                for c in claims where c.booking == .open {
                    let seite = RightsCase.make(c, now: wien(28, 12, 0))
                    var erlaubt: [RightsCase.Question] = [.booking, .stay]
                    if let f = c.askLeg { erlaubt.append(.bookingLeg(f.uuid)) }
                    XCTAssertTrue(erlaubt.contains { $0 == seite.question }, name)
                    XCTAssertEqual(seite.amount, 0, name)
                    XCTAssertNotEqual(seite.title, T("rights.head.none"), name)
                }
                all.reverse()
                guard claims.contains(where: { antworte($0, wahr, all) }) else { break }
            }
            let sicher = !claims.contains { [.advise, .unclear].contains($0.rights.verdict) }
            if sicher { XCTAssertEqual(offen(claims), soll, "\(name), am Ende") }
            XCTAssertEqual(bild(claims), String(t[6]), name + ", am Ende")
            if !t[4].isEmpty { XCTAssertTrue(claims.contains { wort($0.rights.verdict) == t[4] }, "\(name): \(t[4])") }
            // Welchen Flug man öffnet, ändert nichts.
            for f in all { XCTAssertTrue(Claim.of(f, in: all).flights.contains { $0.uuid == f.uuid }, name) }
            guard soll > 0, sicher else { continue }
            claims.filter { RightsView.counts($0) }.forEach { $0.markClaimed(letterCopied: true) }
            for antwort in [true, false, nil] as [Bool?] {
                all.forEach { $0.bookedTogether = antwort }
                XCTAssertEqual(offen(Trips(all).claims), 0, "\(name): zweimal gefordert")
            }
            for antwort in [true, false, nil] as [Bool?] {
                all.forEach { $0.stayed = antwort }
                XCTAssertEqual(offen(Trips(all).claims), 0, "\(name): zweimal gefordert")
            }
        }
    }

    /// Über 1.000 Berichtigungen von Abflug und Ankunft um 1 bis 48 Stunden: Wer pünktlich war, bekommt dadurch nie Geld; passt die Ankunft nicht
    /// mehr, ist sie wieder offen.
    func testCorrectionsNeverInventADelay() {
        let zero = wien(1, 0, 0), zeilen = FallTabelle.berichtigungen.split(separator: "\n")
        XCTAssertGreaterThan(zeilen.count, 1000)
        func at(_ minutes: Int) -> Date { zero.addingTimeInterval(TimeInterval(minutes * 60)) }
        for zeile in zeilen {
            let t = Self.fields(zeile, ",").map { Int($0) }
            guard let ab = t[0], let spaet = t[1], let neu = t[2], let an = t[3] else { XCTFail(String(zeile)); continue }
            let f = flug("OS111", "VIE", "FRA", at(ab), 85, late: spaet)
            var d = FlightDraft(flight: f)
            d.day = wien(1 + neu / 1440, 12, 0)
            d.depText = String(format: "%02d:%02d", neu % 1440 / 60, neu % 60)
            d.arrText = String(format: "%02d:%02d", an % 1440 / 60, an % 60)
            d.apply(to: f)
            XCTAssertEqual([f.scheduledDeparture, f.scheduledArrival], [at(neu), at(an)], String(zeile))
            XCTAssertEqual(f.actualArrival, t[4].map(at), String(zeile))
            if spaet < 60 { XCTAssertEqual(f.rights.amount, 0, String(zeile)) }
        }
    }

    // MARK: R1

    /// (a) Morgens Wien–Hamburg vier Stunden zu spät, abends über München zurück, ein Code: Der Fall fehlt nie, und ein ehrliches Ja verneint nichts.
    func testReturnTripKeepsTheMorningCase() {
        let hin = flug("OS171", "VIE", "HAM", wien(24, 7, 0), 95, late: 240)
        let eins = flug("LH2085", "HAM", "MUC", wien(24, 18, 0), 75, late: 0), zwei = flug("LH2332", "MUC", "VIE", wien(24, 20, 30), 60, late: 0)
        let all = [hin, eins, zwei]
        XCTAssertEqual(liste(all).count, 1)
        for f in all {
            XCTAssertEqual(fall(f, all).question, .stay, f.number)
            XCTAssertTrue(fall(f, all).title.contains(hin.destinationAirport?.city ?? "?"), "zuerst nach der langen Pause")
        }
        XCTAssertEqual(RightsView.openKey(Claim.of(hin, in: all)), "rights.stayAsk")
        XCTAssertEqual(Claim.of(hin, in: all).route.components(separatedBy: " → ").count, 3, "nicht „Wien → Wien“")
        eins.stayed = true
        XCTAssertEqual(Claim.of(hin, in: all).rights.amount, 250)
        XCTAssertEqual(summe(all), 250)
        XCTAssertTrue(fall(hin, all).lines.contains(.stay(eins.uuid)), "die Antwort bleibt änderbar")
        // Alles in einer Buchung ändert daran nichts.
        all.forEach { $0.bookedTogether = true }
        XCTAssertEqual(summe(all), 250)
        // Nur umgestiegen in Hamburg: Dann lag der Aufenthalt in München.
        eins.stayed = false
        XCTAssertEqual(Trips(all).claims.map { $0.legs.count }, [2, 1])
    }

    /// (b) Hin mit Umstieg, zweiter Flug zu spät, abends direkt zurück: ein Fall bis Hamburg, nie „kein Anspruch“ bis Wien.
    func testOutboundWithConnectionIsOneCase() {
        let a = flug("LH1", "VIE", "MUC", wien(24, 6, 0), 60, late: 0), b = flug("LH2", "MUC", "HAM", wien(24, 8, 0), 75, late: 240)
        let c = flug("OS3", "HAM", "VIE", wien(24, 19, 0), 95, late: 0), all = [a, b, c]
        c.stayed = true
        XCTAssertEqual(fall(a, all).question, .booking)
        b.bookedTogether = true
        c.bookedTogether = true
        XCTAssertEqual(liste(all).filter { $0.rights.amount > 0 }.map(\.numbers), ["LH\u{00A0}1 + LH\u{00A0}2"])
        XCTAssertEqual(summe(all), 250)
    }

    /// (c) Wien–Frankfurt–Berlin–Wien, mittlerer Flug annulliert: derselbe Flug nie in zwei Fällen.
    func testCancelledMiddleLegCountsOnce() {
        let a = flug("LH1", "VIE", "FRA", wien(24, 7, 0), 85, late: 0), b = flug("LH2", "FRA", "BER", wien(24, 18, 0), 70), c = flug("OS3", "BER", "VIE", wien(25, 15, 0), 75, late: 0)
        b.disruption = .cancellation
        b.cancellationNoticeDays = 1
        b.rerouted = false
        let all = [a, b, c]
        XCTAssertEqual(summe(all), 0, "erst fragen")
        for _ in 0..<2 { liste(all).first { $0.stayAt != nil }?.stayAt?.stayed = true }
        XCTAssertEqual(summe(all), 250)
        XCTAssertEqual(liste(all).filter { $0.rights.amount > 0 }.count, 1)
    }

    // MARK: R2

    /// OS 111 schon in einer älteren Fassung gefordert, dann LH 400 deshalb verpasst: Der Vermerk bleibt sichtbar, es zählt nichts doppelt.
    func testOldClaimSurvivesTheTrip() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 240), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 420), all = [a, b]
        a.markClaimed(letterCopied: true, now: wien(26, 9, 0))
        let am = wien(26, 9, 0).dayMonth(), teil = T("rights.head.claimedPart", "OS\u{00A0}111", am.unbroken)
        XCTAssertEqual(fall(a, all).question, .booking)
        XCTAssertEqual(fall(a, all).title, T("rights.bookingQuestion"), "sonst passen die Antworten nicht zum Titel")
        XCTAssertTrue(fall(a, all).reply.hasPrefix(teil + " · "), "Vermerk und Antwortdatum bleiben")
        XCTAssertTrue(fall(a, all).replyLeads)
        XCTAssertEqual(summe(all), 0)
        Claim.answer(true, for: all)
        let c = fall(b, all)
        XCTAssertEqual([c.title, c.basis], [teil, T("rights.claimedPart")])
        XCTAssertNil(c.action, "kein zweites Schreiben")
        XCTAssertEqual(summe(all), 0)
        Claim.answer(false, for: all)
        XCTAssertEqual(fall(a, all).title, T("rights.head.claimed", am))
        // S2: LH 400 war nach den Zeiten weg. Geld nur, wenn man wirklich darin saß.
        XCTAssertEqual(fall(b, all).question, .flew(b.uuid))
        XCTAssertEqual(summe(all), 0)
        Claim.answerFlew(false, for: b, in: all)
        XCTAssertEqual([fall(b, all).title, fall(b, all).note], [T("rights.head.none"), T("rights.missedAlone")])
        XCTAssertEqual(summe(all), 0)
        Claim.answerFlew(true, for: b, in: all)
        XCTAssertEqual(summe(all), 600, "nur LH 400, getrennt gebucht")
    }

    /// Als ganze Reise gefordert, dann auf „getrennt“ gestellt: OS 111 ist nicht wieder offen, auch wenn der Vermerk alt ist und nur an LH 400 hing.
    func testClaimedTripStaysClaimedWhenSplit() {
        for alt in [false, true] {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 240), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 420), all = [a, b]
            b.bookedTogether = true
            if alt { b.markClaimed(letterCopied: false, now: wien(26, 9, 0)) } else { Claim.of(a, in: all).markClaimed(letterCopied: false, now: wien(26, 9, 0)) }
            Claim.answer(false, for: Claim.of(a, in: all).linked)
            XCTAssertEqual(summe(all), 0)
            XCTAssertNotNil(a.claimedAt)
            Claim.answer(true, for: all)
            Claim.of(b, in: all).unmarkClaimed()
            XCTAssertTrue(all.allSatisfy { $0.claimedAt == nil && $0.replyBy == nil })
            XCTAssertEqual(summe(all), 600)
        }
    }

    // MARK: R3

    /// OS 111 zwanzig Tage vorher annulliert, OS 109 pünktlich geflogen, LH 400 aus eigenem Grund fünf Stunden zu spät: OS 109 rückt in die Reise nach.
    func testEarlyCancelledFeederDoesNotEraseTheTrip() {
        for vorher in [true, false] {
            let weg = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), ersatz = flug("OS109", "VIE", "FRA", wien(24, 6, 20), 85, late: 0)
            let b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 300)
            weg.disruption = .cancellation
            weg.cancellationNoticeDays = 20
            let all = vorher ? [ersatz, weg, b] : [weg, b, ersatz]
            XCTAssertEqual(fall(b, all).question, .booking)
            b.bookedTogether = true
            for f in [ersatz, b] { XCTAssertEqual(Claim.of(f, in: all).rights.verdict, .depends(amount: 600), f.number) }
            XCTAssertEqual(Claim.of(weg, in: all).rights.verdict, .none)
            XCTAssertEqual(summe(all), 600)
            // Kurzfristig annulliert: eine Reise, und der eingetragene Ersatz beantwortet, wann er abflog.
            weg.cancellationNoticeDays = 3
            XCTAssertEqual(liste(all).count, 1)
            XCTAssertNil(fall(weg, all).question)
            XCTAssertEqual(summe(all), 600)
        }
    }

    /// Annulliert, der Ersatz steht mit seiner Ankunft da: ein Fall, ein Betrag. „Kein Ersatz“ trennt sie wieder.
    func testReplacementBelongsToTheCancelledFlight() {
        let weg = flug("OS205", "VIE", "BER", wien(24, 8, 20), 75), ersatz = flug("OS209", "VIE", "BER", wien(24, 14, 0), 75, late: 200)
        weg.disruption = .cancellation
        weg.cancellationNoticeDays = 2
        let all = [weg, ersatz]
        XCTAssertEqual(fall(weg, all).question, .rerouted, "dieselbe Strecke allein könnte auch eine andere Reise sein")
        weg.rerouted = true
        XCTAssertEqual(liste(all).count, 1)
        XCTAssertEqual(Claim.of(ersatz, in: all).input.arrivalDelayMinutes, 340 + 200)
        XCTAssertEqual(summe(all), 250)
        // Unwetter, aber der Ersatzflug kam aus eigenem Grund zu spät: Das bleibt möglich.
        weg.cause = .extraordinary
        XCTAssertEqual(summe(all), 250)
        XCTAssertEqual(Claim.of(weg, in: all).subject.number, "OS209")
        weg.cause = .unknown
        weg.rerouted = false
        XCTAssertEqual(liste(all).count, 2)
    }

    // MARK: R4

    /// 07:00 statt 19:00 eingetragen, Ankunft 21:20 schon erfasst: berichtigt sind es 55 Minuten, nicht 25 Stunden.
    func testTwelveHourCorrectionDoesNotMoveTheArrival() {
        let f = flug("OS117", "VIE", "FRA", wien(24, 7, 0), 85)
        f.setArrival(wien(24, 21, 20))
        var d = FlightDraft(flight: f)
        d.depText = "19:00"
        d.arrText = "20:25"
        d.apply(to: f)
        XCTAssertEqual(f.actualArrival, wien(24, 21, 20))
        XCTAssertEqual(f.arrivalDelayMinutes, 55)
        XCTAssertEqual(f.rights.amount, 0)
        // Der neue Abflug gehörte zum falschen Plan und wird nicht zu „elf Stunden früher“.
        let g = flug("OS117", "VIE", "FRA", wien(24, 7, 0), 85)
        g.setNewDeparture(wien(24, 8, 0))
        d = FlightDraft(flight: g)
        d.depText = "19:00"
        d.arrText = "20:25"
        d.apply(to: g)
        XCTAssertNil(g.estimatedDeparture)
        XCTAssertNotEqual(g.rights.verdict, .movedForward)
    }

    // MARK: R5

    func testAreaIsOnlyUnclearWhereItIs() {
        func reise(_ a: Flight, _ b: Flight, _ first: Eu261.Carrier? = nil, _ second: Eu261.Carrier? = nil) -> RightsCase {
            a.carrier = first
            b.carrier = second
            b.bookedTogether = true
            return fall(b, [a, b])
        }
        // Manchester–London–New York berührt die EU nicht: der Hinweis auf die britische Regelung.
        let uk = reise(flug("BA1", "MAN", "LHR", wien(24, 8, 0), 60, late: 0), flug("BA177", "LHR", "JFK", wien(24, 11, 0), 480, late: 300))
        XCTAssertEqual(uk.title, T("rights.head.uk"))
        // Los Angeles–New York–Frankfurt: bei jedem Abflug außerhalb zählt, wer flog.
        func usa() -> (Flight, Flight) { (flug("LH1", "LAX", "JFK", wien(23, 18, 0), 330, late: 0), flug("LH401", "JFK", "FRA", wien(24, 2, 0), 440, late: 300)) }
        var (a, b) = usa()
        XCTAssertEqual(reise(a, b).question, .carrier)
        XCTAssertTrue(reise(a, b).title.hasPrefix("LH\u{00A0}1: "), "sagt, um welchen Flug es geht")
        XCTAssertTrue(reise(a, b, .ticket).title.hasPrefix("LH\u{00A0}401: "))
        let eu = reise(a, b, .ticket, .otherEU)
        XCTAssertEqual(eu.amount, 600)
        XCTAssertTrue(eu.lines.contains(.carrier) && eu.lines.contains(.otherCarrier(b.uuid)), "beide Antworten bleiben änderbar")
        (a, b) = usa()
        let fremd = reise(a, b, .otherOutside, .ticket)
        XCTAssertEqual(fremd.title, T("rights.head.unclear"))
        XCTAssertTrue(fremd.lines.contains(.carrier))
    }

    // MARK: R6, R7

    /// Zu kurzer Umstieg: Nach der Landung fragt der Start, ob der Anschluss weg ist, auch wenn dieser laut Plan schon fliegt.
    func testShortConnectionIsAskedAfterLanding() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530)
        a.setNewDeparture(wien(24, 7, 50))
        let all = [a, b]
        XCTAssertEqual(Plan.connection(from: a, to: b)?.buffer, .short)
        XCTAssertNil(StartPage.perhapsMissed(b, in: all, now: wien(24, 9, 0)), "noch in der Luft")
        for (hour, minute) in [(9, 20), (11, 0), (18, 50)] { XCTAssertEqual(StartPage.perhapsMissed(b, in: all, now: wien(24, hour, minute))?.number, "OS111") }
        XCTAssertNil(StartPage.perhapsMissed(b, in: all, now: wien(24, 19, 0)))
        // Von Hand eingetragen: Der spätere Flug auf derselben Strecke ist der neue Anschluss, das Logbuch zählt nicht beide.
        let neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530)
        XCTAssertEqual(Plan.lostFlight(replacedBy: neu, in: all)?.number, "LH400")
        Plan.replace(b, with: neu, in: all)
        XCTAssertNil(StartPage.perhapsMissed(neu, in: all + [neu], now: wien(24, 18, 0)))
        XCTAssertEqual(Set(Plan.flown(all + [neu], now: wien(26, 0, 0)).map(\.number)), ["OS111", "LH402"])
        // Reichte die Zeit doch, fragt niemand.
        let (c, d) = (flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 60), flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 0))
        XCTAssertNil(StartPage.perhapsMissed(d, in: [c, d], now: wien(24, 12, 0)))
        XCTAssertNil(Plan.lostFlight(replacedBy: neu, in: [c, d]))
    }

    /// Erst den neuen Flug eingetragen, danach die Verspätung: Er wird trotzdem der neue Anschluss.
    func testLaterDelayLinksTheNewFlight() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530), neu = flug("LH402", "FRA", "JFK", wien(24, 17, 0), 530)
        let all = [a, b, neu]
        Plan.relink(after: a, in: all)
        XCTAssertFalse(b.isMissed, "der Umstieg passt")
        a.setNewDeparture(wien(24, 9, 30))
        Plan.relink(after: a, in: all)
        XCTAssertEqual(b.replacedBy, neu.uuid)
        XCTAssertFalse(neu.isMissed)
        XCTAssertNil(Plan.lost(neu, in: all))
        // S6: Die Verspätung war vertippt. Was die App verknüpft hat, löst sie wieder; was der Nutzer eintrug, bleibt.
        a.setNewDeparture(nil)
        Plan.relink(after: a, in: all)
        XCTAssertFalse(b.isMissed)
        XCTAssertNil(b.link)
        Plan.replace(b, with: neu, in: all)
        Plan.relink(after: a, in: all)
        XCTAssertTrue(b.isMissed)
    }

    // MARK: R8

    func testLetterWithoutCodeAndTableOfMissedFlights() {
        let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85, late: 240), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), 530, late: 420)
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            b.bookedTogether = nil
            a.bookingCode = "K7Q2MX"
            let mit = ClaimLetter(claim: Claim(a), amount: 250)
            XCTAssertTrue(mit.plain.contains("K7Q2MX"), code)
            a.bookingCode = ""
            let ohne = ClaimLetter(claim: Claim(a), amount: 250)
            b.bookedTogether = true
            let reise = ClaimLetter(claim: Claim.of(a, in: [a, b]), amount: 600)
            for brief in [ohne, reise] {
                XCTAssertEqual(brief.paragraphs.count, 7, code)
                XCTAssertFalse(brief.plain.contains("—") || brief.plain.contains("\u{1}"), code)
                XCTAssertTrue(brief.paragraphs[3].hasSuffix(".") && !brief.paragraphs[3].hasSuffix(".."), "\(code): \(brief.paragraphs[3])")
            }
            XCTAssertLessThan(ohne.paragraphs[3].count, mit.paragraphs[3].count - 8, code)
            XCTAssertTrue(ohne.paragraphs[3].contains(250.0.money()), code)
        }
        b.replacedBy = UUID()
        XCTAssertTrue(LogbookStats.csv([b], locale: Locale(identifier: "en_US")).contains(",missed"))
    }

    // MARK: Größte Schrift

    /// Kurz vor dem Boarding steht das Gate als erste Zeile unter der Bahn; „Los“ ist vorbei und macht Platz.
    func testGateIsTheFirstLineUnderTheRunway() {
        let f = flug("OS111", "VIE", "FRA", wien(24, 6, 50), 85), now = wien(24, 6, 5)
        f.leaveAt = wien(24, 4, 20)
        f.boardingAt = wien(24, 6, 10)
        let ohne = DepartureRunway(flight: f, now: now, ends: FlightsView.ends(f, now: now)).lines
        XCTAssertEqual(ohne.map(\.0), [T("runway.leave"), T("runway.boarding"), T("runway.departure")])
        f.gate = "F 27"
        let mit = DepartureRunway(flight: f, now: now, ends: FlightsView.ends(f, now: now)).lines
        XCTAssertEqual(mit.map(\.0), [T("detail.gate"), T("runway.boarding"), T("runway.departure")])
        XCTAssertEqual(mit.first?.1, "F\u{00A0}27")
        // Das Terminal steht dabei, ohne Gate für sich: So bleiben darunter zwei Zeilen Angaben, und der Umstieg ist ohne Rollen zu sehen.
        f.terminal = "3"
        let beide = DepartureRunway(flight: f, now: now, ends: FlightsView.ends(f, now: now)).lines
        XCTAssertEqual(beide.count, 3)
        XCTAssertTrue(beide[0].0.hasPrefix(T("detail.gate")) && beide[0].0.contains(T("detail.terminal")) && beide[0].0.hasSuffix("3"))
        f.gate = ""
        let ohneGate = DepartureRunway(flight: f, now: now, ends: FlightsView.ends(f, now: now)).lines
        XCTAssertEqual([ohneGate[0].0, ohneGate[0].1], [T("detail.terminal"), "3"])
        XCTAssertFalse(DepartureRunway(flight: f, now: now, ends: nil).lines.contains { $0.0 == T("detail.gate") }, "im Flug nennt es die Bordkarte")
    }
}
