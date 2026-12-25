import Foundation

/// Wind zu einem Zeitpunkt des Tages: jetzt oder zu einer vollen Stunde.
struct WindSlot: Equatable, Identifiable {
    var date: Date
    var isNow: Bool
    var direction: WindDir
    var strength: Int?
    var id: Date { date }
}

/// Der Wind von jetzt bis zum Ende des Büchsenlichts, Stunde für Stunde.
/// Regel: Nur wenn der jetzige Wert von Apple Wetter kommt UND für jede volle Stunde bis zum Lichtende eine Vorhersage da ist, wird etwas
/// über später gesagt (`lightEnd` gesetzt). Bei Handwind, ohne Netz, mit einer Lücke oder nach dem Büchsenlicht bleibt nur „jetzt“.
struct WindTimeline: Equatable {
    var slots: [WindSlot] = []
    var lightEnd: Date?

    var now: WindSlot? { slots.first }
    var hasForecast: Bool { lightEnd != nil }

    static func make(now: Date, current: WindStore.HourWind?, isForecast: Bool, hourly: [WindStore.HourWind], dusk: Date?,
                     calendar: Calendar = .current) -> WindTimeline {
        guard let current else { return WindTimeline() }
        let first = WindSlot(date: now, isNow: true, direction: current.direction, strength: current.strength)
        let onlyNow = WindTimeline(slots: [first], lightEnd: nil)
        guard isForecast, let dusk, now < dusk, let thisHour = calendar.dateInterval(of: .hour, for: now)?.start else { return onlyNow }
        var slots = [first]
        var hour = thisHour.addingTimeInterval(3600)
        while hour < dusk {
            // Der Stundenwert muss zu dieser Stunde gehören; ein Nachbarwert wäre geraten.
            guard let value = hourly.first(where: { abs($0.date.timeIntervalSince(hour)) < 60 }) else { return onlyNow }
            slots.append(WindSlot(date: hour, isNow: false, direction: value.direction, strength: value.strength))
            hour = hour.addingTimeInterval(3600)
        }
        return WindTimeline(slots: slots, lightEnd: dusk)
    }

    /// Die vier Felder der Stundenleiste: jetzt, dann drei Stunden in gleichem Abstand; die letzte volle Stunde ist immer dabei.
    var picks: [WindSlot] {
        guard hasForecast, let first = slots.first else { return [] }
        let hours = Array(slots.dropFirst())
        guard hours.count > 3 else { return hours.isEmpty ? [] : [first] + hours }
        let step = hours.count / 3, last = hours.count - 1
        return [first, hours[last - 2 * step], hours[last - step], hours[last]]
    }

    /// Erste Stunde, in der der Wind aus einer anderen Richtung kommt als jetzt.
    var turn: WindSlot? { slots.first { $0.direction != slots.first?.direction } }

    /// Der Tag ab einer gewählten Stunde (Stundenleiste).
    func starting(at date: Date?) -> WindTimeline {
        guard let date, let i = slots.firstIndex(where: { $0.date == date }) else { return self }
        return WindTimeline(slots: Array(slots[i...]), lightEnd: lightEnd)
    }

    func outlook(good: [WindDir]) -> SeatOutlook {
        let fits = slots.map { WindFit.rate(wind: $0.direction, good: good) }
        guard let fit = fits.first, fit != .unknown else { return SeatOutlook() }
        let change = fits.firstIndex { $0 != fit }
        return SeatOutlook(
            fit: fit,
            goodUntil: fit == .good ? (change.map { slots[$0].date } ?? lightEnd) : nil,
            fitsToTheEnd: fit == .good && change == nil && lightEnd != nil,
            change: change.map { SeatOutlook.Change(date: slots[$0].date, fit: fits[$0]) },
            nextGood: fit == .good ? nil : fits.firstIndex(of: .good).map { slots[$0] }
        )
    }
}

/// Was der Tag für einen Sitz bringt.
struct SeatOutlook: Equatable {
    struct Change: Equatable {
        var date: Date
        var fit: WindFit
    }

    /// Jetzt.
    var fit: WindFit = .unknown
    /// Passt jetzt und bis dahin; `nil`, wenn er jetzt nicht passt oder niemand weiß, wie es weitergeht.
    var goodUntil: Date?
    /// Passt bis zum Ende des Büchsenlichts.
    var fitsToTheEnd = false
    /// Erste Stunde mit einem anderen Urteil als jetzt.
    var change: Change?
    /// Passt jetzt nicht, aber ab dieser Stunde.
    var nextGood: WindSlot?
}

/// Reihenfolge der Sitze und die beste Wahl.
enum SeatRanking {
    /// Passende zuerst, dann knappe, dann unpassende, zuletzt Sitze ohne Angabe; bei Gleichstand nach Name.
    static func sorted(_ seats: [Facility], wind: WindDir?) -> [Facility] {
        seats.sorted { ($0.fit(wind), $0.name) < ($1.fit(wind), $1.name) }
    }

    /// Beste Wahl: passt jetzt („knapp“ zählt nicht) und bleibt am längsten passend. Bei Gleichstand der nähere Sitz, sonst nach Name.
    /// Die Entfernung zählt nur, wenn man in der Gegend ist (bis 20 km), sonst wäre sie Zufall.
    static func best(_ seats: [Facility], timeline: WindTimeline, near here: Coord? = nil) -> Facility? {
        struct Candidate { let seat: Facility; let until: Date; let meters: Double }
        let candidates = seats.compactMap { seat -> Candidate? in
            let outlook = timeline.outlook(good: seat.goodWinds)
            guard outlook.fit == .good else { return nil }
            let meters = here.map { seat.coord.distance(to: $0) } ?? .infinity
            return Candidate(seat: seat, until: outlook.goodUntil ?? .distantPast, meters: meters > 20_000 ? .infinity : meters.rounded())
        }
        return candidates.min { a, b in
            if a.until != b.until { return a.until > b.until }
            if a.meters != b.meters { return a.meters < b.meters }
            return a.seat.name < b.seat.name
        }?.seat
    }

    /// Passt jetzt keiner: der Sitz, der als Erster passend wird.
    static func next(_ seats: [Facility], timeline: WindTimeline) -> (seat: Facility, slot: WindSlot)? {
        seats.compactMap { seat in timeline.outlook(good: seat.goodWinds).nextGood.map { (seat: seat, slot: $0) } }
            .min { ($0.slot.date, $0.seat.name) < ($1.slot.date, $1.seat.name) }
    }
}

/// Sätze zu Wind und Sitz, überall dieselben.
enum SeatText {
    /// „16 Uhr“ (Deutsch), „16 h“ (Französisch), „16 uur“ (Niederländisch), sonst die Uhrzeit.
    static func hour(_ date: Date, language: String = LanguageChoice.effective, calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)
        guard calendar.component(.minute, from: date) == 0 else { return date.clock }
        switch language {
        case "de": return "\(hour)\u{00A0}Uhr"
        case "fr": return "\(hour)\u{00A0}h"
        case "nl": return "\(hour)\u{00A0}uur"
        default: return date.clock
        }
    }

    /// „16:59“ bis zum Lichtende, sonst die Stunde.
    static func until(_ outlook: SeatOutlook) -> String? {
        outlook.goodUntil.map { outlook.fitsToTheEnd ? $0.clock : hour($0) }
    }

    /// „passt bis 16:59“, „passt bis 16 Uhr“, ohne Vorhersage nur das Urteil.
    static func state(_ outlook: SeatOutlook) -> String {
        until(outlook).map { T("fit.goodUntil", $0) } ?? outlook.fit.title
    }

    /// Eine graue Zeile je Sitz: was sich heute noch ändert, sonst bei welchem Wind er gut ist.
    static func note(_ outlook: SeatOutlook, good: [WindDir]) -> String {
        guard !good.isEmpty else { return T("sit.reason.noWinds") }
        if let next = outlook.nextGood { return T("seat.fitsFrom", hour(next.date)) }
        if let change = outlook.change, outlook.fit == .good {
            return T(change.fit == .borderline ? "seat.tightFrom" : "seat.badFrom", hour(change.date))
        }
        return T("seat.goodWith", andList(good.map(\.title)))
    }

    /// Der eine Satz im Sitzblatt.
    static func advice(_ outlook: SeatOutlook, good: [WindDir], wind: WindDir?) -> String {
        guard !good.isEmpty else { return T("seat.noWinds") }
        guard let wind, outlook.fit != .unknown else { return T("seat.goodWinds", orList(good.map(\.title))) }
        if outlook.fit == .good {
            if outlook.change != nil { return note(outlook, good: good) + "." }
            return T("wind.scentTo", WindDir.nearest(wind.scentDegrees).longTitle) + "."
        }
        // Erst warum, dann ab wann.
        let why = T(outlook.fit == .borderline ? "seat.nearMiss" : "seat.better", orList(good.map(\.title))) + "."
        return outlook.nextGood.map { why + " " + T("seat.fitsFrom", hour($0.date)) + "." } ?? why
    }

    /// „aus SW 3 Bft“, ohne Stärke nur „aus SW“.
    static func wind(_ dir: WindDir, _ strength: Int?) -> String {
        WindText.from(dir, strength) + (strength == nil ? "" : "\u{00A0}Bft")
    }
}

/// „W, NW oder SW“ in der App-Sprache.
func orList(_ items: [String]) -> String { wordList(items, last: T("list.or")) }

/// „N und NO“.
func andList(_ items: [String]) -> String { wordList(items, last: T("list.and")) }

private func wordList(_ items: [String], last: String) -> String {
    guard items.count > 1 else { return items.first ?? "" }
    return items.dropLast().joined(separator: ", ") + " " + last + " " + items[items.count - 1]
}
