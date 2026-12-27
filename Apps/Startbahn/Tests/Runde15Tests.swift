import XCTest
@testable import Startbahn

/// Runde 15: Abläufe aus dem Prüfbericht (V1 bis V6). In welchen Flügen man sitzt, sagt überall dieselbe Regel (`Plan.taken`), und der Start
/// stimmt an jeder Minute des Reisetags, nicht nur vor dem ersten Abflug.
@MainActor
final class Runde15Tests: XCTestCase {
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

    /// Alle Themen des Starts der Reihe nach, Minute für Minute: „ab 00:00 A, ab 08:15 B“.
    private func tag(_ flights: [Flight], from: Date, to: Date) -> [String] {
        var out: [String] = [], last = "", at = from
        while at <= to {
            let now = thema(flights, at)
            if now != last { out.append(at.clock(in: zone) + " " + now) }
            last = now
            at = at.addingTimeInterval(60)
        }
        return out
    }

    // MARK: V1

    /// OS 87 nach New York geht ohne einen, Ersatz über London: vom Morgen bis zur Landung steht immer da, worin man sitzt oder als Nächstes sitzt.
    func testDetourLeadsTheWholeDay() {
        for art in arten {
            let a = flug("OS87", "VIE", "JFK", wien(24, 9, 30), wien(24, 19, 30))
            let eins = flug("BA1", "VIE", "LHR", wien(24, 11, 0), wien(24, 13, 30)), zwei = flug("BA2", "LHR", "JFK", wien(24, 15, 30), wien(24, 23, 30))
            a.disruption = art
            for all in [[a, eins, zwei], [zwei, eins, a]] {
                eins.actualArrival = nil
                XCTAssertEqual(tag(all, from: wien(24, 0, 0), to: wien(24, 23, 29)), ["00:00 BA1", "13:30 BA2"])
                eins.setArrival(wien(24, 13, 35))
                XCTAssertEqual(tag(all, from: wien(24, 13, 36), to: wien(24, 23, 29)), ["13:36 BA2"], "auch mit eingetragener Ankunft")
            }
            XCTAssertEqual(thema([a, eins, zwei], wien(24, 23, 45)), "gelandet BA2")
            XCTAssertEqual(StartPage.grounded([a, eins, zwei], now: wien(24, 16, 0)).map(\.number), ["OS87"], "steht weiter unten, mit dem Weg zu den Rechten")
        }
    }

    /// Über Nacht: Der erste Teil des Umwegs flog schon am Abend vorher.
    func testDetourOverNight() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(25, 8, 0), wien(25, 12, 0))
            let eins = flug("SN1", "VIE", "BRU", wien(24, 20, 0), wien(24, 21, 40)), zwei = flug("SN2", "BRU", "FRA", wien(25, 7, 0), wien(25, 8, 10))
            a.disruption = art
            XCTAssertEqual(tag([a, eins, zwei], from: wien(24, 12, 0), to: wien(25, 11, 59)), ["12:00 SN1", "21:40 SN2", "08:10 gelandet SN2"])
        }
    }

    /// Fiel der Ersatz selbst aus, steht wieder da, dass etwas fehlt.
    func testCancelledDetourIsShownAgain() {
        let a = flug("OS87", "VIE", "JFK", wien(24, 9, 30), wien(24, 19, 30))
        let eins = flug("BA1", "VIE", "LHR", wien(24, 11, 0), wien(24, 13, 30)), zwei = flug("BA2", "LHR", "JFK", wien(24, 15, 30), wien(24, 23, 30))
        a.disruption = .cancellation
        zwei.disruption = .cancellation
        XCTAssertTrue(thema([a, eins, zwei], wien(24, 14, 0)).hasPrefix("ohne einen"))
    }

    // MARK: V2

    /// Abends ohne einen nach Wien, mit der Bahn heim, am nächsten Morgen nach London und zurück: Beide Flüge zählen.
    func testLogbookKeepsTheNextTrip() {
        let now = wien(28, 12, 0)
        for fall in 0..<3 {
            let a = flug("LH9", "FRA", "VIE", wien(24, 19, 5), wien(24, 20, 30))
            let hin = flug("OS451", "VIE", "LHR", wien(25, 8, 0), wien(25, 10, 30)), her = flug("OS452", "LHR", "VIE", wien(26, 9, 0), wien(26, 11, 20))
            if fall == 2 { a.flew = false } else { a.disruption = arten[fall] }
            for antwort in [nil, false] as [Bool?] {
                a.rerouted = antwort
                XCTAssertEqual(Plan.flown([a, hin, her], now: now).map(\.number), ["OS451", "OS452"])
            }
            // Kurze Pause: Nur wer dort blieb, saß sicher darin.
            hin.scheduledDeparture = wien(24, 22, 30)
            hin.scheduledArrival = wien(25, 1, 0)
            XCTAssertEqual(Plan.flown([a, hin], now: now).map(\.number), [])
            hin.stayed = true
            XCTAssertEqual(Plan.flown([a, hin], now: now).map(\.number), ["OS451"])
            // Lange Pause, aber laut Nutzer nur umgestiegen.
            hin.scheduledDeparture = wien(25, 8, 0)
            hin.scheduledArrival = wien(25, 10, 30)
            hin.stayed = false
            XCTAssertEqual(Plan.flown([a, hin], now: now).map(\.number), [])
        }
    }

    // MARK: V3

    /// Der Ersatz fliegt gleich nach New York, später als der Anschluss: In LH 400 sitzt niemand, nirgends in der App.
    func testDirectReplacementCoversTheConnection() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 0), wien(24, 7, 25)), b = flug("LH400", "FRA", "JFK", wien(24, 9, 0), wien(24, 17, 50))
            let neu = flug("OS87", "VIE", "JFK", wien(24, 10, 0), wien(24, 20, 0)), all = [a, b, neu]
            a.disruption = art
            XCTAssertEqual(tag(all, from: wien(24, 0, 0), to: wien(24, 19, 59)), ["00:00 OS87"])
            XCTAssertEqual(thema(all, wien(24, 20, 30)), "gelandet OS87")
            XCTAssertEqual(StartPage.upcoming(all, now: wien(24, 5, 0)).map(\.number), ["OS87"])
            XCTAssertNil(Plan.risk(for: b, in: all))
            XCTAssertFalse(ReminderPlanner.plans(flights: all, now: wien(22, 0, 0)).contains { $0.id.contains(b.uuid.uuidString) })
            XCTAssertEqual(Plan.used(all, now: wien(24, 5, 0)), 1)
            XCTAssertEqual(Plan.flown(all, now: wien(28, 0, 0)).map(\.number), ["OS87"])
            // Zwei weitere Flüge: Der Ersatz nimmt den Platz von LH 400 ein und passt ohne Plus.
            let c = flug("OS88", "JFK", "VIE", wien(30, 18, 0), wien(31, 3, 0)), d = flug("OS1", "VIE", "GRZ", wien(31, 9, 0), wien(31, 9, 40))
            XCTAssertTrue(Plan.canSave(neu, among: [a, b, c, d], hasAccess: false, now: wien(24, 5, 0)))
            XCTAssertFalse(Plan.canSave(flug("OS5", "VIE", "ZRH", wien(31, 12, 0), wien(31, 13, 20)), among: [a, b, c, d], hasAccess: false, now: wien(24, 5, 0)))
            // Sagt der Nutzer, in LH 400 gesessen zu haben, gilt das.
            b.flew = true
            XCTAssertTrue(Plan.taken(all).contains { $0.uuid == b.uuid })
        }
    }

    /// Dasselbe, wenn der Ersatz erst nach dem Anschluss ankommt und der neue Anschluss eingetragen ist.
    func testLateReplacementAndNewConnection() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15)), b = flug("LH400", "FRA", "JFK", wien(24, 10, 5), wien(24, 18, 55))
            let neu = flug("OS115", "VIE", "FRA", wien(24, 9, 20), wien(24, 10, 45)), c = flug("LH402", "FRA", "JFK", wien(24, 17, 0), wien(25, 1, 50))
            a.disruption = art
            a.rerouted = true
            XCTAssertEqual(tag([a, neu, b, c], from: wien(24, 0, 0), to: wien(25, 1, 49)), ["00:00 OS115", "10:45 LH402"])
        }
    }

    /// Verspätet statt ausgefallen: Der neue Anschluss verpasst den nächsten, und auch dafür steht ein neuer da.
    func testChainOfNewConnections() {
        let a = flug("LH1", "BCN", "VIE", wien(24, 6, 0), wien(24, 8, 0)), b = flug("LH2", "VIE", "MAD", wien(24, 9, 30), wien(24, 12, 30)), c = flug("LH3", "MAD", "LIS", wien(24, 14, 0), wien(24, 15, 20))
        let b2 = flug("OS2", "VIE", "MAD", wien(24, 12, 30), wien(24, 15, 30)), c2 = flug("OS3", "MAD", "LIS", wien(24, 18, 0), wien(24, 19, 20)), all = [a, b, c, b2, c2]
        a.setArrival(wien(24, 11, 0))
        Plan.replace(b, with: b2, in: all)
        XCTAssertEqual(StartPage.upcoming(all, now: wien(24, 11, 30)).map(\.number), ["OS2", "OS3"])
        XCTAssertEqual(Plan.flown(all, now: wien(28, 0, 0)).map(\.number), ["LH1", "OS2", "OS3"])
        // Und den übernächsten.
        let d = flug("LH4", "LIS", "JFK", wien(24, 17, 0), wien(25, 1, 0)), d2 = flug("OS4", "LIS", "JFK", wien(24, 21, 0), wien(25, 5, 0))
        XCTAssertEqual(StartPage.upcoming(all + [d, d2], now: wien(24, 11, 30)).map(\.number), ["OS2", "OS3", "OS4"])
    }

    // MARK: V4

    /// Vier Stunden verspätet, dann ausgefallen: Er bleibt bis zur erwarteten Ankunft das Thema.
    func testDelayedFlightStaysUntilItsExpectedArrival() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 6, 50), wien(24, 8, 15))
            a.setNewDeparture(wien(24, 10, 50))
            a.disruption = art
            XCTAssertEqual(tag([a], from: wien(24, 9, 36), to: wien(24, 13, 0)), ["09:36 ohne einen OS111", "12:15 leer"])
        }
    }

    // MARK: V5

    /// 00:20 ist gespeichert, das Blatt wird neu geöffnet, dann 23:40: wieder der geplante Tag.
    func testClockRemembersMidnightAfterReopening() {
        let plan = wien(24, 23, 50)
        var uhr = ClockChoice()
        uhr.set(wien(25, 0, 20), plan: plan, in: zone)
        XCTAssertEqual(uhr.pick(wien(25, 23, 40), was: wien(25, 0, 20), plan: plan, in: zone), wien(24, 23, 40))
        // Ohne neuen Abflug, und auf den nächsten Tag gelegt: Den Tag hat der Nutzer gewählt.
        for start in [plan, wien(25, 14, 0)] {
            uhr = ClockChoice()
            uhr.set(start, plan: plan, in: zone)
            XCTAssertFalse(uhr.dayByApp)
        }
        XCTAssertEqual(uhr.pick(wien(25, 23, 40), was: wien(25, 14, 0), plan: plan, in: zone), wien(25, 23, 40))
    }

    // MARK: V6

    /// Der frühere Ersatz ist schon gelandet: Es geht nicht zurück zum ausgefallenen Flug.
    func testLandedEarlierReplacementCounts() {
        for art in arten {
            let a = flug("OS111", "VIE", "FRA", wien(24, 8, 0), wien(24, 9, 30)), neu = flug("OS109", "VIE", "FRA", wien(24, 6, 0), wien(24, 7, 30))
            a.disruption = art
            XCTAssertEqual(tag([a, neu], from: wien(24, 0, 0), to: wien(24, 12, 0)), ["00:00 OS109", "07:30 gelandet OS109"])
        }
    }

    /// Morgens hin, mittags zurück, abends fällt derselbe Weg aus: Der Flug vom Morgen ist kein Ersatz. Der vom Vortag auch nicht.
    func testEarlierTripIsNoReplacement() {
        let a = flug("OS119", "VIE", "FRA", wien(24, 18, 0), wien(24, 19, 25))
        a.disruption = .cancellation
        let hin = flug("OS111", "VIE", "FRA", wien(24, 6, 0), wien(24, 7, 25)), her = flug("OS112", "FRA", "VIE", wien(24, 12, 0), wien(24, 13, 20))
        XCTAssertEqual(thema([hin, her, a], wien(24, 17, 0)), "ohne einen OS119")
        XCTAssertEqual(thema([flug("OS111", "VIE", "FRA", wien(23, 18, 0), wien(23, 19, 25)), a], wien(24, 17, 0)), "ohne einen OS119")
        // Steht der echte Ersatz da, gilt er, auch wenn der vom Vortag zeitlich näher liegt.
        XCTAssertEqual(thema([flug("OS111", "VIE", "FRA", wien(23, 18, 0), wien(23, 19, 25)), a, flug("OS111", "VIE", "FRA", wien(25, 20, 0), wien(25, 21, 25))], wien(24, 17, 0)), "OS111")
    }
}
