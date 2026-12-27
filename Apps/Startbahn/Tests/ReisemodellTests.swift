import XCTest
@testable import Startbahn

/// Vergleichsmodell zur Reiseregel (`REISEREGEL.md`): Zufallsreisen, bei denen feststeht, was der Reisende wirklich tut. Daraus folgt ohne die
/// Regel der App, was Start, Plätze, Erinnerungen und Logbuch in jeder Phase des Tages zeigen müssen. Der Reisende weiß es, die App nur, was er
/// einträgt; wo sie es nicht wissen kann, prüft das Modell nur, dass sie nichts Falsches behauptet.
@MainActor
final class ReisemodellTests: XCTestCase {
    /// Immer dieselbe Folge je Startzahl.
    struct Zufall: RandomNumberGenerator {
        var s: UInt64
        mutating func next() -> UInt64 {
            s &+= 0x9E37_79B9_7F4A_7C15
            var z = s
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    enum Weg: String, CaseIterable {
        case strecke, umweg, umwegMitBus, zugVorher, direkt, direktAndererFlughafen, zweiterTeilAus, zweiterTeilErsetzt, keiner, verspaetet
    }

    /// Eine Reise, wie sie eingetragen ist, und was wirklich geschah.
    struct Reise {
        var alle: [Flight] = []
        /// Darin sitzt er.
        var an: [Flight] = []
        /// Ob er darin sitzt, geht aus den Einträgen nicht hervor.
        var offen: [Flight] = []
        /// Von den offenen: im Logbuch nicht falsch.
        var moeglich: [Flight] = []
        /// Dafür fehlt der Ersatz.
        var fehlt: Flight?
        /// Gelandet, und der Anschluss ist weg.
        var steht: (Flight, Flight)?
        var weg = Weg.keiner
        var wiederholt = 0
        /// Wo er hängen blieb.
        var ort = ""
    }

    private static let start = Date(timeIntervalSince1970: 1_797_984_000)
    private static func um(_ m: Int) -> Date { start.addingTimeInterval(Double(m) * 60) }
    private static func min(_ d: Date) -> Int { Int((d.timeIntervalSince(start) / 60).rounded()) }

    private static let strecken = [["VIE", "FRA", "JFK"], ["VIE", "FRA", "HAM"], ["BCN", "VIE", "WAW"], ["VIE", "JFK"], ["VIE", "FRA"], ["MUC", "MAD", "LIS"], ["BER", "ZRH", "DXB", "SIN"], ["VIE", "FRA", "JFK", "ORD"], ["HAM", "MUC", "FCO"]]
    /// Mit dem Zug erreichbar, je Abflugort.
    private static let zug = ["VIE": "MUC", "FRA": "CGN", "MUC": "STR", "BER": "HAM", "HAM": "BER", "ZRH": "STR", "MAD": "LIS", "BCN": "MAD", "DXB": "DOH"]
    /// Ein zweiter Flughafen derselben Stadt.
    private static let nahe = ["JFK": "EWR", "LHR": "LGW", "CDG": "ORY"]

    /// `nil`: Die Lage ist so knapp, dass zwei Antworten richtig wären.
    static func reise(_ g: inout Zufall) -> Reise? {
        func r(_ a: Int, _ b: Int) -> Int { Int.random(in: a...b, using: &g) }
        let orte = strecken.randomElement(using: &g)!, n = orte.count - 1, d = r(0, n - 1)
        var w = Reise(), nr = 100
        w.weg = Weg.allCases.randomElement(using: &g)!
        func dauer(_ a: String, _ b: String) -> Int { 35 + Int((Airports.distanceKm(a, b) ?? 1000) / 14) }
        func flug(_ code: String, _ a: String, _ b: String, _ ab: Int) -> Flight {
            nr += 1
            return Flight(number: code + String(nr), origin: a, destination: b, scheduledDeparture: um(ab), scheduledArrival: um(ab + dauer(a, b)))
        }
        /// So trägt es die App ein: Ein neuer Flug auf der Strecke eines verlorenen Anschlusses gehört zu ihm.
        func dazu(_ f: Flight) {
            let lost = Plan.lostFlight(replacedBy: f, in: w.alle)
            w.alle.append(f)
            if let lost { Plan.replace(lost, with: f, in: w.alle, by: .app) }
        }
        func sitzt(_ f: Flight) { dazu(f); w.an.append(f) }

        // Der Plan, oft mit Rückreise, manchmal dieselbe Reise einige Tage später noch einmal.
        func folge(_ code: String, _ orte: [String], _ ab: Int) -> [Flight] {
            var out: [Flight] = [], t = ab
            for i in 0..<(orte.count - 1) {
                let f = flug(code, orte[i], orte[i + 1], t)
                out.append(f)
                t = min(f.scheduledArrival) + (r(0, 5) == 0 ? r(240, 500) : r(70, 230))
            }
            return out
        }
        let hin = folge("LH", orte, r(0, 1439)), ende = min(hin[n - 1].scheduledArrival)
        let her = r(0, 1) == 0 ? folge("LB", orte.reversed(), ende + r(300, 2000)) : []
        let tage = r(0, 1) == 0 ? r(1, 4) : 0
        var nochmal: [Flight] = []
        if tage > 0 {
            guard min((her.last ?? hin[n - 1]).scheduledArrival) + 300 < min(hin[0].scheduledDeparture) + tage * 1440 else { return nil }
            for f in hin { nochmal.append(flug("LW", f.origin, f.destination, min(f.scheduledDeparture) + tage * 1440)) }
            w.wiederholt = tage
        }
        w.alle = hin + her + nochmal
        for f in w.alle {
            f.bookedTogether = [nil, true, false][r(0, 2)]
            if f.scheduledDeparture > um(ende + 299), r(0, 2) == 0 { f.stayed = true }
        }

        let c = hin[d], ab = min(c.scheduledDeparture), da = d > 0 ? min(hin[d - 1].scheduledArrival) : ab - 900
        w.an = Array(hin[..<d])
        let art = r(0, 1) == 0 ? Eu261.Disruption.cancellation : .deniedBoarding
        if w.weg != .verspaetet { c.disruption = art }
        // Alter Flug auf derselben Strecke, mit oder ohne Rückflug.
        if r(0, 4) == 0 {
            let f = flug("AL", c.origin, c.destination, ab - r(1700, 4000))
            guard min(f.scheduledArrival) + 60 < min(hin[0].scheduledDeparture) - 60 else { return nil }
            w.alle.append(f)
            w.an.append(f)
        }
        // Frühestens zwölf Stunden vor dem Plan; wer nicht mitdurfte, stand beim Abflug noch da.
        let neu = max(da + 70, ab + (art == .cancellation ? r(-600, 500) : r(20, 500)))
        var hier = d + 1, an = 0, amOrt = true
        let mitte = ["BRU", "CPH", "IST", "ATH"].filter { !orte.contains($0) }.randomElement(using: &g)!
        func umweg(_ a: String, _ b: String, _ t: Int, bus: Bool = false) -> (Flight, Flight) {
            let x = bus ? "LHR" : mitte, y = bus ? "LGW" : mitte
            let e = flug("OS", a, x, t)
            return (e, flug("OS", y, b, min(e.scheduledArrival) + r(bus ? 150 : 70, 230)))
        }
        switch w.weg {
        case .strecke:
            let f = flug("OS", c.origin, c.destination, neu)
            sitzt(f)
            an = min(f.scheduledArrival)
        case .umweg:
            let (e, z) = umweg(c.origin, c.destination, neu)
            sitzt(e); sitzt(z)
            an = min(z.scheduledArrival)
        case .umwegMitBus:
            // Nur wo London auf dem Weg liegt.
            guard c.destination == "JFK" else { return nil }
            let (e, z) = umweg(c.origin, c.destination, neu, bus: true)
            sitzt(e); sitzt(z)
            an = min(z.scheduledArrival)
        case .zugVorher:
            guard let x = zug[c.origin], x != c.destination, let nah = Airports.distanceKm(x, c.destination), nah > 250 else { return nil }
            let f = flug("OS", x, c.destination, max(da + 400, ab + r(30, 700)))
            sitzt(f)
            an = min(f.scheduledArrival)
        case .direkt:
            guard d < n - 1 else { return nil }
            let f = flug("OS", c.origin, orte[n], neu)
            guard min(f.scheduledArrival) > min(hin[n - 1].scheduledDeparture) else { return nil }
            sitzt(f)
            an = min(f.scheduledArrival)
            hier = n
        case .direktAndererFlughafen:
            guard let ziel = nahe[orte[n]] else { return nil }
            let f = flug("OS", c.origin, ziel, neu)
            guard d == n - 1 || min(f.scheduledArrival) > min(hin[n - 1].scheduledDeparture) else { return nil }
            sitzt(f)
            an = min(f.scheduledArrival)
            hier = n
        case .zweiterTeilAus, .zweiterTeilErsetzt:
            if w.weg == .zweiterTeilAus, tage > 0, her.isEmpty { return nil }
            let (e, z) = umweg(c.origin, c.destination, neu)
            // Laut Plan war er da schon wieder zurück: Den Einträgen nach beginnt damit eine neue Reise.
            if her.contains(where: { $0.destination == c.origin && $0.scheduledArrival <= e.scheduledDeparture }) { return nil }
            sitzt(e)
            dazu(z)
            z.disruption = art
            if w.weg == .zweiterTeilErsetzt {
                let z2 = flug("OS", z.origin, z.destination, min(z.scheduledDeparture) + r(30, 400))
                sitzt(z2)
                an = min(z2.scheduledArrival)
            } else {
                w.fehlt = z
                w.ort = z.origin
                amOrt = false
            }
        case .keiner:
            // Ohne Rückreise sähe dieselbe Strecke morgen wie der Ersatz aus.
            if tage > 0, her.isEmpty { return nil }
            w.fehlt = c
            w.ort = c.origin
            amOrt = false
        case .verspaetet:
            let spaet = r(20, 500)
            c.setNewDeparture(um(ab + spaet))
            w.an.append(c)
            an = min(c.arrival)
        }
        if w.weg != .verspaetet, r(0, 1) == 0 { c.rerouted = w.weg != .keiner }

        // Weiter nach Plan, soweit er die Anschlüsse erreicht.
        while amOrt, hier < n {
            let p = hin[hier], luft = min(p.scheduledDeparture) - an
            if luft >= 30 { w.an.append(p); an = min(p.scheduledArrival); hier += 1; continue }
            if luft > -10 { return nil }
            switch r(0, 2) {
            case 0:
                let f = flug("NX", p.origin, p.destination, an + r(70, 400))
                sitzt(f)
                an = min(f.scheduledArrival)
            case 1:
                let (e, z) = umweg(p.origin, p.destination, an + r(70, 400))
                sitzt(e); sitzt(z)
                an = min(z.scheduledArrival)
            default:
                w.steht = (w.an.max { $0.arrival < $1.arrival }!, p)
                w.ort = p.origin
                amOrt = false
            }
            hier += 1
        }
        if amOrt {
            // Zu spät am Ziel für die Rückreise: Was dann geschah, steht nirgends.
            if let f = her.first, min(f.scheduledDeparture) - an < 90 { return nil }
            w.an += her + nochmal
            if let f = nochmal.first, her.isEmpty, min(f.scheduledDeparture) - an < 300 { return nil }
        } else {
            let ab = hier
            // Was ging, während er noch in der Luft war, sicher ohne ihn.
            let da = w.an.map(\.arrival).max() ?? .distantPast
            w.offen = Array(hin[(w.steht == nil ? d + 1 : ab)...]).filter { w.fehlt?.uuid == c.uuid || $0.scheduledDeparture > da } + her
            // Ab dort, wo er hängen blieb, kann es nach Plan heimgegangen sein.
            w.moeglich = Array(her.drop { $0.origin != w.ort })
            // Mehr als einen Tag nach dem letzten Flug hin sieht niemand den Zusammenhang.
            for (i, f) in her.enumerated() where !Plan.belongs(i == 0 ? hin[n - 1] : her[i - 1], before: f) { w.moeglich += her[i...] }
            for f in w.offen { f.stayed = nil }
            // Nach einer langen Pause kann er auch ohne den ausgefallenen Flug dorthin gekommen und weitergeflogen sein.
            if let f = w.offen.first, let o = w.fehlt, min(f.scheduledDeparture) - min(c.scheduledArrival) >= 240, Airports.distanceKm(o.origin, f.origin) ?? 0 < 800 { w.moeglich += w.offen }
            // Die nächste Reise trat er wieder an. Geht der Plan bis dahin durch, weiß die App das nicht sicher.
            if let f = nochmal.first, let l = her.last, Plan.belongs(l, before: f), w.ort != orte[0] { w.offen += nochmal; w.moeglich += nochmal } else { w.an += nochmal }
        }
        for f in w.an where !f.isGrounded && r(0, 3) == 0 && f.uuid != c.uuid { f.gate = "A1" }
        w.alle.shuffle(using: &g)
        return w
    }

    // MARK: Vergleich

    static func hat(_ all: [Flight], _ f: Flight) -> Bool { all.contains { $0.uuid == f.uuid } }

    /// Alle Abweichungen einer Reise, jede Art einmal.
    static func pruefe(_ w: Reise) -> [String: String] {
        var out: [String: String] = [:]
        func melde(_ art: String, _ m: Int, _ text: String) { if out[art] == nil { out[art] = "um \(m): " + text } }
        // Jede Phase: kurz vor, bei und nach jedem Ereignis, und dazwischen.
        let ereignisse = Set(w.alle.flatMap { [min($0.departure), min($0.arrival), min($0.scheduledDeparture), min($0.scheduledArrival)] }).sorted()
        var zeiten: [Int] = [ereignisse[0] - 700, ereignisse[0] - 90]
        for (i, e) in ereignisse.enumerated() {
            zeiten += [e - 1, e, e + 1]
            if i + 1 < ereignisse.count { zeiten.append((e + ereignisse[i + 1]) / 2) }
        }
        let falsch = w.alle.filter { !hat(w.an, $0) && !hat(w.offen, $0) }
        for m in zeiten {
            let now = um(m), rest = w.an.filter { $0.arrival > now }.sorted { $0.departure < $1.departure }, unklar = w.offen.filter { $0.arrival > now }
            let next = rest.first, soon = next.map { $0.departure < now.addingTimeInterval(86_400) } ?? false
            let soll: String?
            // Ist nach den Einträgen gerade ein Flug in der Luft, in dem er sitzen könnte, stehen zwei Antworten offen.
            if w.fehlt != nil, w.moeglich.contains(where: { $0.departure <= now && $0.arrival > now }) { soll = nil }
            else if let o = w.fehlt, o.scheduledArrival > now, o.scheduledDeparture <= next?.departure ?? .distantFuture { soll = "ohne " + o.number }
            else if let (a, b) = w.steht, a.arrival <= now, b.scheduledArrival > now { soll = "gestrandet " + a.number + " " + b.number }
            else if let next, soon, !unklar.contains(where: { $0.departure < next.departure }) { soll = next.number }
            else { soll = nil }
            let ist: String, genannt: Flight?
            switch StartPage.of(w.alle, now: now) {
            case .empty: (ist, genannt) = ("leer", nil)
            case .cancelled(let f): (ist, genannt) = ("ohne " + f.number, f)
            case .landed(let f): (ist, genannt) = ("gelandet " + f.number, f)
            case .stranded(let a, let b): (ist, genannt) = ("gestrandet " + a.number + " " + b.number, a)
            case .next(let f): (ist, genannt) = (f.number, f)
            }
            if let soll { if ist != soll { melde("Start", m, ist + " statt " + soll) } }
            else if let f = genannt, hat(falsch, f), f.uuid != w.fehlt?.uuid { melde("Start nennt fremden Flug", m, ist) }

            // Der weggefahrene Anschluss belegt seinen Platz, bis Neues eingetragen ist.
            let haengt = w.steht == nil ? 0 : falsch.filter { !$0.isGrounded && !$0.isMissed && $0.arrival > now }.count, plaetze = Plan.used(w.alle, now: now)
            if plaetze < rest.count || plaetze > rest.count + unklar.count + haengt { melde("Plätze", m, "\(plaetze) statt \(rest.count)") }

            let ids = Set(ReminderPlanner.plans(flights: w.alle, now: now).map { String($0.id.suffix(36)) })
            for f in w.alle where ids.contains(f.uuid.uuidString) && !hat(w.an, f) && !hat(w.offen, f) { melde("Erinnerung an fremden Flug", m, f.number) }
            for f in w.an where f.departure.timeIntervalSince(now) > 3 * 3600 && !ids.contains(f.uuid.uuidString) { melde("Erinnerung fehlt", m, f.number) }
        }
        let buch = Plan.flown(w.alle, now: um(ereignisse.last! + 5000)), ende = ereignisse.last!
        for f in w.an where !hat(buch, f) { melde("Logbuch: fehlt", ende, f.number) }
        for f in buch where !hat(w.an, f) {
            // Weit weg von dort, wo er hängen blieb: Dorthin kam er nicht.
            if hat(w.moeglich, f) { continue }
            if hat(w.offen, f), Airports.distanceKm(w.ort, f.origin) ?? 0 < 1200 { continue }
            melde("Logbuch: zu viel", ende, f.number)
        }
        return out
    }

    static func text(_ w: Reise) -> String {
        w.alle.sorted { $0.scheduledDeparture < $1.scheduledDeparture }.map { f in
            "  \(f.number) \(f.origin)-\(f.destination) \(min(f.departure))-\(min(f.arrival))"
                + (f.isGrounded ? " AUS" : "") + (hat(w.an, f) ? " an Bord" : hat(w.offen, f) ? " offen" : "") + (f.replacedBy != nil ? " ersetzt" : "")
                + (f.stayed == true ? " Aufenthalt" : "") + (f.rerouted.map { " Ersatz: \($0)" } ?? "") + (f.bookedTogether == false ? " getrennt" : "")
        }.joined(separator: "\n")
    }

    /// Kein Widerspruch in keiner Phase. Im Simulator dauert jede Reise viel länger als unter Linux, darum hier nur 300 Versuche. Mehr Reisen: Umgebungsvariable `REISEN`, andere: `STARTZAHL`.
    func testRandomJourneys() {
        let env = ProcessInfo.processInfo.environment
        var g = Zufall(s: env["STARTZAHL"].flatMap(UInt64.init) ?? 16), geprueft: [String: Int] = [:], fehler: [String: Int] = [:], gezeigt = 0
        for i in 0..<(env["REISEN"].flatMap(Int.init) ?? 300) {
            guard let w = Self.reise(&g) else { continue }
            geprueft[w.weg.rawValue, default: 0] += 1
            for (art, was) in Self.pruefe(w).sorted(by: { $0.key < $1.key }) {
                fehler["\(art) (\(w.weg.rawValue))", default: 0] += 1
                if gezeigt < (env["ZEIGE"].flatMap(Int.init) ?? 12) { gezeigt += 1; XCTFail("[\(i)] \(w.weg.rawValue), wiederholt nach \(w.wiederholt) Tagen, \(art) \(was)\n" + Self.text(w)) }
            }
        }
        print("Reisen:", geprueft.values.reduce(0, +), geprueft.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: ", "))
        for (k, n) in fehler.sorted(by: { $0.key < $1.key }) { print("Abweichung \(k): \(n)") }
        for weg in Weg.allCases { XCTAssertGreaterThan(geprueft[weg.rawValue] ?? 0, 5, weg.rawValue) }
        XCTAssertEqual(fehler, [:])
    }
}
