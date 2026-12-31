import Foundation
import SwiftData
import SwiftUI
import UIKit

/// Nur für Bildschirmfotos in der CI (`-shotStage`): feste Uhr und feste Fälle. In der App aus dem App Store ist hier nichts wirksam.
enum ShotTime {
    /// Automatisches Foto: Bewegungen zeigen sofort ihr Ende.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    /// `-shotDay 1 -shotClock 7:05`: Die App steht an diesem Tag ab heute und in dieser Minute, Wiener Zeit. Ohne `-shotDay` gilt die echte Uhr.
    static func now(_ real: Date) -> Date {
        #if DEBUG
        let d = UserDefaults.standard
        guard isShot, d.object(forKey: "shotDay") != nil, let clock = d.string(forKey: "shotClock"), let time = ClockTime(clock.count == 4 ? "0" + clock : clock) else { return real }
        return at(d.integer(forKey: "shotDay"), time.hour, time.minute, real: real)
        #else
        return real
        #endif
    }

    #if DEBUG
    /// Das Foto soll ein Blatt oder eine zweite Ebene zeigen. Bis sie offen ist, bleibt die Seite leer, damit kein Foto ohne sie entsteht.
    static var wantsSheet: Bool {
        let d = UserDefaults.standard
        return isShot && ["shotEdit", "shotManual", "shotCase", "shotFlight", "shotSteps", "shotScan", "shotData", "shotGuide"].contains { d.object(forKey: $0) != nil }
    }

    /// Legt eine Datei an, sobald die App wirklich vorn steht. Der Foto-Ablauf wartet darauf, sonst zeigt ein Bild noch den Startbildschirm.
    @MainActor
    static func markVisible() async {
        guard isShot else { return }
        while UIApplication.shared.applicationState != .active {
            do { try await Task.sleep(for: .milliseconds(200)) } catch { return }
        }
        try? await Task.sleep(for: .milliseconds(800))
        FileManager.default.createFile(atPath: NSTemporaryDirectory() + "shot-visible", contents: nil)
    }

    /// Tag und Uhrzeit am Flughafen `zone`, gezählt ab heute.
    static func at(_ day: Int, _ hour: Int, _ minute: Int, in zone: String = "Europe/Vienna", real: Date = .now) -> Date {
        let today = Calendar.app.dateComponents([.year, .month, .day], from: real)
        var there = Calendar(identifier: .gregorian)
        there.timeZone = TimeZone(identifier: zone) ?? .gmt
        return there.date(from: DateComponents(year: today.year, month: today.month, day: (today.day ?? 1) + day, hour: hour, minute: minute)) ?? real
    }
    #endif
}

extension View {
    /// `-shotBottom YES`: Die Seite beginnt für das Foto am Ende.
    @ViewBuilder func shotBottom() -> some View {
        #if DEBUG
        defaultScrollAnchor(ShotTime.isShot && UserDefaults.standard.bool(forKey: "shotBottom") ? .bottom : nil)
        #else
        self
        #endif
    }
}

#if DEBUG
extension DemoData {
    /// `-seedDemo YES` die Reise und drei vergangene Flüge, `-shotTrip <Name>` eine andere Reise, `-shotSample YES` als Beispiele,
    /// `-shotCase <Nummer>` ein Rechte-Fall, `-shotDelay 60` verspäteter erster Flug, `-shotArrived 195` so viel später gelandet, `-shotCancel YES` annulliert,
    /// `-shotLeft YES` nicht mitgenommen, `-shotLeft OS113` dazu der eingetragene Ersatz,
    /// `-shotClaimed letter|plain` gefordert, mit `-shotClaimedFlight OS111` dieser Flug.
    /// `-shotRebooked YES` neuer Anschluss LH 402 statt LH 400, `-shotBooked YES|NO` die Antwort auf „Alle Flüge in einer Buchung?“,
    /// `-shotParts first|all` bei `-shotTrip mixed` die Antwort je Umstieg.
    @MainActor
    static func seedShot(into context: ModelContext) {
        let d = UserDefaults.standard
        if d.bool(forKey: "shotSample") { seed(into: context) }
        if d.bool(forKey: "seedDemo") { seed(into: context, source: .user) }
        if let trip = d.string(forKey: "shotTrip") { shotTrip(trip).forEach { context.insert($0) } }
        if let number = d.string(forKey: "shotCase"), let f = shotCase(number) { context.insert(f) }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        if let first = all.filter({ $0.scheduledArrival > .now }).min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) {
            let delay = d.integer(forKey: "shotDelay")
            if delay > 0 { first.setNewDeparture(first.scheduledDeparture.addingTimeInterval(TimeInterval(delay * 60))) }
            if d.object(forKey: "shotArrived") != nil { first.setArrival(first.scheduledArrival.addingTimeInterval(TimeInterval(d.integer(forKey: "shotArrived") * 60))) }
            if d.bool(forKey: "shotCancel") { first.disruption = .cancellation }
            if let left = d.string(forKey: "shotLeft") {
                first.disruption = .deniedBoarding
                if left != "YES" { context.insert(make(left, first.origin, first.destination, first.scheduledDeparture.addingTimeInterval(3600), 85, seat: "21C")) }
            }
        }
        if d.bool(forKey: "shotRebooked"), let missed = all.first(where: { $0.number == "LH400" }) {
            let new = make("LH402", "FRA", "JFK", missed.scheduledDeparture.addingTimeInterval(415 * 60), 530)
            // Bei einer vergangenen Reise ist man damit auch angekommen.
            if missed.scheduledDeparture < .now { new.setArrival(new.scheduledArrival.addingTimeInterval(5 * 60)) }
            context.insert(new)
            Plan.replace(missed, with: new, in: all)
        }
        if d.object(forKey: "shotBooked") != nil {
            for f in all where f.number == "LH400" || f.number == "OS811" || f.number == "EK48" { f.bookedTogether = d.bool(forKey: "shotBooked") }
        }
        if let parts = d.string(forKey: "shotParts") {
            all.first { $0.number == "SQ25" }?.bookedTogether = false
            if parts == "all" { all.first { $0.number == "SQ221" }?.bookedTogether = true }
        }
        if let claimed = d.string(forKey: "shotClaimed"), let f = all.first(where: { $0.number == d.string(forKey: "shotClaimedFlight") ?? "EW9581" }) {
            f.markClaimed(letterCopied: claimed == "letter", now: .now.addingTimeInterval(d.object(forKey: "shotClaimedFlight") == nil ? -3 * 86_400 : -86_400))
        }
        try? context.save()
    }

    private static func make(_ number: String, _ from: String, _ to: String, _ dep: Date, _ minutes: Int, seat: String = "", gate: String = "",
                             terminal: String = "", leave: Double? = nil, boarding: Double? = nil) -> Flight {
        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(TimeInterval(minutes * 60)))
        f.seat = seat
        f.gate = gate
        f.terminal = terminal
        f.leaveAt = leave.map { dep.addingTimeInterval(-$0 * 60) }
        f.boardingAt = boarding.map { dep.addingTimeInterval(-$0 * 60) }
        return f
    }

    private static func shotTrip(_ name: String) -> [Flight] {
        func at(_ day: Int, _ h: Int, _ m: Int, _ zone: String = "Europe/Vienna") -> Date { ShotTime.at(day, h, m, in: zone) }
        let ny = "America/New_York"
        switch name {
        case "back": return [make("OS88", "JFK", "VIE", at(6, 18, 40, ny), 525)]
        case "home": return [make("OS88", "JFK", "VIE", at(6, 18, 40, ny), 525), make("OS501", "VIE", "FCO", at(16, 7, 15), 100)]
        case "two":
            return [make("OS111", "VIE", "FRA", at(1, 6, 50), 85, seat: "14A", gate: "F 27", terminal: "3", boarding: 40),
                    make("SQ25", "FRA", "SIN", at(1, 10, 5), 740, seat: "41C", gate: "B 46", terminal: "1"),
                    make("SQ221", "SIN", "SYD", at(2, 1, 0), 470, terminal: "3")]
        case "munich":
            return [make("LH2323", "VIE", "MUC", at(1, 6, 55), 65, seat: "9C", gate: "G 12", terminal: "3", leave: 150, boarding: 40),
                    make("LH1816", "MUC", "BCN", at(1, 8, 45), 125), make("OS392", "BCN", "VIE", at(10, 16, 20), 145)]
        case "long":
            return [make("EW9583", "PMI", "DUS", at(1, 11, 25), 155, seat: "31F", gate: "C 104", terminal: "A", leave: 135),
                    make("EW1122", "DUS", "EWR", at(1, 17, 5), 510), make("LH403", "EWR", "FRA", at(17, 21, 35, ny), 460)]
        case "longcity":
            let f = make("EW9583", "PMI", "FRA", at(1, 11, 25), 145, seat: "31F", gate: "C 104", terminal: "A", leave: 135, boarding: 20)
            f.aircraft = "A321neo"
            return [f]
        case "bangkok": return [make("OS25", "VIE", "BKK", at(1, 23, 25), 605, seat: "22A", gate: "F 27", terminal: "3", leave: 150, boarding: 40)]
        case "pacific":
            return [make("NZ10", "AKL", "HNL", at(2, 23, 55, "Pacific/Auckland"), 525, seat: "7K", gate: "16", boarding: 45),
                    make("NZ9", "HNL", "AKL", at(17, 23, 59, "Pacific/Honolulu"), 545)]
        case "night":
            return [make("LH1243", "VIE", "FRA", at(1, 20, 10), 90, seat: "3C", gate: "F 27", terminal: "3", leave: 150, boarding: 35),
                    make("LH400", "FRA", "JFK", at(2, 10, 5), 530), make("OS88", "JFK", "VIE", at(6, 18, 40, ny), 525)]
        case "longrights":
            let late = make("EW9581", "PMI", "FRA", at(-42, 17, 15), 145), off = make("LX1571", "BSL", "SKG", at(-120, 7, 30), 150)
            late.actualArrival = late.scheduledArrival.addingTimeInterval(221 * 60)
            off.disruption = .cancellation
            off.cancellationNoticeDays = 2
            off.cause = .airline
            off.rerouted = false
            let fine = make("TP1271", "VIE", "LIS", at(-185, 11, 20), 225)
            fine.actualArrival = fine.scheduledArrival.addingTimeInterval(12 * 60)
            return [late, off, fine]
        case "missed":
            let first = make("OS111", "VIE", "FRA", at(-2, 6, 50), 85), next = make("LH400", "FRA", "JFK", at(-2, 10, 5), 530)
            first.actualArrival = first.scheduledArrival.addingTimeInterval(130 * 60)
            return [first, next]
        case "mixed":
            // Wien–Frankfurt extra gebucht, Frankfurt–Singapur–Sydney zusammen, am Ende 3 h 59 min zu spät.
            let first = make("OS111", "VIE", "FRA", at(-4, 6, 50), 85), second = make("SQ25", "FRA", "SIN", at(-4, 10, 5), 740), third = make("SQ221", "SIN", "SYD", at(-3, 1, 0), 470)
            first.setArrival(first.scheduledArrival)
            second.setArrival(second.scheduledArrival)
            third.setArrival(third.scheduledArrival.addingTimeInterval(239 * 60))
            return [first, second, third]
        case "unclear":
            // OS 111 pünktlich, trotzdem mit einem späteren Flug weiter: Warum, sagen die Zeiten nicht.
            let first = make("OS111", "VIE", "FRA", at(-2, 6, 50), 85), missed = make("LH400", "FRA", "JFK", at(-2, 10, 5), 530), new = make("LH402", "FRA", "JFK", at(-2, 17, 0), 530)
            first.setArrival(first.scheduledArrival)
            new.setArrival(new.scheduledArrival)
            missed.bookedTogether = true
            missed.replacedBy = new.uuid
            return [first, missed, new]
        case "detour":
            // OS 87 überbucht, Ersatz über London: Nach der ersten Landung geht es um BA 2.
            let off = make("OS87", "VIE", "JFK", at(1, 9, 30), 600), first = make("BA701", "VIE", "LHR", at(1, 11, 0), 150)
            let second = make("BA117", "LHR", "JFK", at(1, 15, 30), 480, seat: "24K", gate: "B 36", terminal: "5", boarding: 45)
            off.disruption = .deniedBoarding
            return [off, first, second]
        case "tolate":
            // OS 111 annulliert, der Ersatz landet erst nach dem Abflug von LH 400.
            let off = make("OS111", "VIE", "FRA", at(1, 6, 50), 85), new = make("OS115", "VIE", "FRA", at(1, 9, 20), 85, seat: "21C"), next = make("LH400", "FRA", "JFK", at(1, 10, 5), 530)
            off.disruption = .cancellation
            return [off, new, next]
        case "secondoff":
            // Über London, und dort fällt auch der zweite Flug aus.
            let all = shotTrip("detour")
            all[2].disruption = .cancellation
            return all
        case "train":
            // OS 87 annulliert, mit der Bahn nach München und von dort weiter.
            let off = make("OS87", "VIE", "JFK", at(1, 9, 30), 600), new = make("LH410", "MUC", "JFK", at(1, 15, 0), 545, seat: "31A", gate: "L 12", terminal: "2")
            off.disruption = .cancellation
            return [off, new]
        case "unsure":
            // OS 111 annulliert, kein Ersatz eingetragen: Ob es mit LH 400 weiterging, weiß die App nicht.
            let off = make("OS111", "VIE", "FRA", at(-2, 6, 50), 85), next = make("LH400", "FRA", "JFK", at(-2, 10, 5), 530), before = make("OS391", "VIE", "BCN", at(-20, 9, 0), 145)
            off.disruption = .cancellation
            before.setArrival(before.scheduledArrival)
            return [off, next, before]
        case "denied":
            // OS 111 überbucht, Ersatz eine Stunde später, LH 400 erreicht und pünktlich: 300 € für die ganze Reise.
            let off = make("OS111", "VIE", "FRA", at(-2, 6, 50), 85), new = make("OS113", "VIE", "FRA", at(-2, 7, 50), 85), next = make("LH400", "FRA", "JFK", at(-2, 10, 5), 530)
            off.disruption = .deniedBoarding
            next.bookedTogether = true
            new.setArrival(new.scheduledArrival)
            next.setArrival(next.scheduledArrival)
            return [off, new, next]
        case "halved":
            // Überbucht, von dem Ersatz steht nur die Ankunft da.
            let off = make("VY8711", "VIE", "BCN", at(-3, 12, 0), 145)
            off.disruption = .deniedBoarding
            off.setArrival(off.scheduledArrival.addingTimeInterval(110 * 60))
            return [off]
        case "second":
            // Zwei Tage vorher annulliert, und der Ersatzflug kam selbst 3 h 20 min zu spät.
            let off = make("OS207", "VIE", "BER", at(-3, 8, 20), 75), new = make("OS213", "VIE", "BER", at(-3, 14, 0), 75)
            off.disruption = .cancellation
            off.cancellationNoticeDays = 2
            off.rerouted = true
            new.setArrival(new.scheduledArrival.addingTimeInterval(200 * 60))
            return [off, new]
        case "log1", "log12", "log60":
            let ways = [("OS111", "VIE", "FRA", 85), ("OS455", "VIE", "LHR", 150), ("OS391", "VIE", "BCN", 145), ("OS25", "VIE", "BKK", 605), ("OS417", "VIE", "CDG", 125),
                        ("TP1271", "VIE", "LIS", 225), ("OS87", "VIE", "JFK", 595), ("OS501", "VIE", "FCO", 100), ("OS801", "VIE", "ATH", 130), ("AY1472", "VIE", "HEL", 155)]
            return (0..<(Int(name.dropFirst(3)) ?? 1)).map { i in
                let way = ways[i % ways.count], f = make(way.0, way.1, way.2, at(-3 - 5 * i, 9, 0), way.3)
                f.setArrival(f.scheduledArrival)
                return f
            }
        case "daytrip":
            // Morgens Wien–Hamburg vier Stunden zu spät, abends über München zurück, eine Buchung.
            let out = make("OS171", "VIE", "HAM", at(-2, 7, 0), 95)
            let back = [make("LH2085", "HAM", "MUC", at(-2, 18, 0), 75), make("LH2332", "MUC", "VIE", at(-2, 20, 30), 60)]
            out.setArrival(out.scheduledArrival.addingTimeInterval(240 * 60))
            back.forEach { $0.setArrival($0.scheduledArrival) }
            return [out] + back
        case "inbound":
            // New York–Frankfurt–Wien mit Lufthansa: Die ganze Strecke zählt, nicht nur die letzten 620 km.
            let first = make("LH401", "JFK", "FRA", at(-3, 16, 0, ny), 440), next = make("OS811", "FRA", "VIE", at(-2, 7, 30), 85)
            first.carrier = .ticket
            first.actualArrival = first.scheduledArrival.addingTimeInterval(290 * 60)
            next.actualArrival = next.scheduledArrival.addingTimeInterval(300 * 60)
            return [first, next]
        case "transit":
            // New York–Frankfurt–Dubai: Anfang und Ende außerhalb der EU.
            let first = make("LH401", "JFK", "FRA", at(-3, 16, 0, ny), 440), next = make("EK48", "FRA", "DXB", at(-2, 8, 0), 370)
            first.carrier = .ticket
            first.actualArrival = first.scheduledArrival.addingTimeInterval(240 * 60)
            next.actualArrival = next.scheduledArrival.addingTimeInterval(400 * 60)
            return [first, next]
        default: return []
        }
    }

    /// Je Nummer ein Fall der Rechte-Seite, alle in den letzten Tagen.
    private static func shotCase(_ number: String) -> Flight? {
        func at(_ day: Int, _ h: Int, _ m: Int, _ zone: String = "Europe/Vienna") -> Date { ShotTime.at(day, h, m, in: zone) }
        func arrived(_ f: Flight, _ late: Int) -> Flight {
            f.actualArrival = f.scheduledArrival.addingTimeInterval(TimeInterval(late * 60))
            return f
        }
        let ny = "America/New_York", d = UserDefaults.standard
        switch number {
        case "OS235":
            let f = arrived(make("OS235", "VIE", "BER", at(-15, 9, 0), 75), 245)
            f.cause = .extraordinary
            return f
        case "UA12": return arrived(make("UA12", "JFK", "LAX", at(-6, 9, 0, ny), 380), 240)
        case "OS455": return make("OS455", "VIE", "LHR", at(-6, 9, 0), 150)
        case "LH401":
            let f = make("LH401", "JFK", "FRA", at(-6, 16, 0, ny), 440), late = d.integer(forKey: "shotLate")
            if d.bool(forKey: "shotGuess") { f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(TimeInterval(late * 60))) } else { _ = arrived(f, late) }
            f.carrier = d.string(forKey: "shotCarrier").flatMap(Eu261.Carrier.init(rawValue:))
            if d.bool(forKey: "shotAirline") { f.cause = .airline }
            return f
        case "Q9171":
            let f = arrived(make("Q9171", "AYT", "VIE", at(-12, 12, 0, "Europe/Istanbul"), 170), 245)
            f.carrier = .ticket
            return f
        case "OS453":
            let f = make("OS453", "VIE", "LHR", at(-6, 9, 0), 150)
            f.setNewDeparture(f.scheduledDeparture.addingTimeInterval(-95 * 60))
            return f
        case "OS205":
            let f = make("OS205", "VIE", "BER", at(-14, 8, 20), 75)
            f.disruption = .cancellation
            f.cancellationNoticeDays = d.bool(forKey: "shotNotice") ? nil : 2
            if d.bool(forKey: "shotRerouted") { f.rerouted = true; return arrived(f, 70) }
            return f
        case "VY8711":
            let f = make("VY8711", "VIE", "BCN", at(-18, 12, 0), 145)
            f.disruption = .deniedBoarding
            f.rerouted = false
            return f
        case "AA100": return arrived(make("AA100", "JFK", "LHR", at(-6, 18, 0, ny), 420), 300)
        case "EW4021": return make("EW4021", "VIE", "XQZ", at(-22, 9, 0), 90)
        default: return nil
        }
    }

    /// `full`: alles eingetragen, `pass`: von der Bordkarte gelesen, Zeiten fehlen, `unknown`: Kürzel, das die Tabelle nicht kennt.
    static func shotDraft(_ state: String, day: Date) -> FlightDraft {
        var draft = FlightDraft(number: "OS 111", day: day)
        draft.from = "VIE"
        draft.to = state == "unknown" ? "XQZ" : "FRA"
        draft.seat = "14A"
        draft.fromPass = state != "full"
        if state != "pass" { draft.depText = "06:50"; draft.arrText = "08:15" }
        if state == "full" { draft.leaveText = "04:20"; draft.boardingText = "06:10"; draft.gate = "F 27" }
        return draft
    }
}
#endif
