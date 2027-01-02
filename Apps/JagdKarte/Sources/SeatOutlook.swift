import Foundation
import PhotoCore

/// Wind zu einem Zeitpunkt des Tages: jetzt oder zu einer vollen Stunde.
struct WindSlot: Equatable, Identifiable {
    var date: Date
    var isNow: Bool
    var direction: WindDir
    var strength: Int?
    /// Der Wert kommt von Apple Wetter (sonst von Hand): Dann gehört Apples Hinweis dazu.
    var isApple = false
    /// Uhrzeit eines Werts, der nicht mehr von jetzt ist (älter als eine Stunde). Dann steht sie überall dabei und nirgends „jetzt“.
    var old: Date?
    /// Für jetzt gilt die geladene Vorhersage dieser Stunde, keine Messung.
    var forecastHour: Date?
    /// Wann die Vorhersage geladen wurde; bei Stunden nach jetzt und anderen Tagen nur, wenn das lange her ist.
    var loaded: Date?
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
                     calendar: Calendar = TextLanguage.calendar, loaded: Date? = nil) -> WindTimeline {
        guard let current else { return WindTimeline() }
        let first = WindSlot(date: now, isNow: true, direction: current.direction, strength: current.strength)
        let onlyNow = WindTimeline(slots: [first], lightEnd: nil)
        guard isForecast, let dusk, now < dusk else { return onlyNow }
        var slots = [first]
        // Die nächste volle Stunde aus den Minuten gerechnet: So stimmt sie auch in der doppelten Stunde der Zeitumstellung.
        let past = Double(calendar.component(.minute, from: now) * 60 + calendar.component(.second, from: now))
        var hour = Date(timeIntervalSinceReferenceDate: now.timeIntervalSinceReferenceDate.rounded(.down) - past + 3600)
        while hour < dusk {
            // Der Stundenwert muss zu dieser Stunde gehören; ein Nachbarwert wäre geraten.
            guard let value = hourly.first(where: { abs($0.date.timeIntervalSince(hour)) < 60 }) else { return onlyNow }
            slots.append(WindSlot(date: hour, isNow: false, direction: value.direction, strength: value.strength, isApple: true, loaded: loaded))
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

/// Ein Stück des Tages mit gleichbleibendem Urteil: ein Balken im Plan der Seite „Ansitz“.
struct FitSpan: Equatable {
    var from: Date
    var to: Date
    var fit: WindFit
}

extension WindTimeline {
    /// Der Tag eines Sitzes von jetzt bis zum Lichtende. Leer ohne Vorhersage und ohne gute Windrichtungen: Dann ist über später nichts bekannt.
    func spans(good: [WindDir]) -> [FitSpan] {
        guard let lightEnd else { return [] }
        var result: [FitSpan] = []
        for (i, slot) in slots.enumerated() {
            let fit = WindFit.rate(wind: slot.direction, good: good)
            guard fit != .unknown else { return [] }
            let end = i + 1 < slots.count ? slots[i + 1].date : lightEnd
            if let last = result.last, last.fit == fit { result[result.count - 1].to = end } else { result.append(FitSpan(from: slot.date, to: end, fit: fit)) }
        }
        return result
    }
}

/// Die gemeinsame Tagesachse des Plans: jede Minute gleich lang, links jetzt, rechts das letzte Licht.
struct PlanScale: Equatable {
    let start: Date
    let end: Date
    let width: CGFloat

    func x(_ date: Date) -> CGFloat {
        let whole = end.timeIntervalSince(start)
        guard whole > 0 else { return 0 }
        return CGFloat(min(max(date.timeIntervalSince(start) / whole, 0), 1)) * width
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

extension SeatRanking {
    /// Passt keiner: der Sitz, der am nächsten dran ist. Bringt der Tag noch einen, ist es der erste davon; sonst zählt, wie viele Richtungen
    /// (45°) zum nächsten guten Wind fehlen, bei Gleichstand der nähere Sitz, dann der Name. `nil`, wenn einer passt oder kein Urteil möglich ist.
    static func nearest(_ seats: [Facility], timeline: WindTimeline, near here: Coord? = nil) -> Facility? {
        guard let wind = timeline.now?.direction, !seats.contains(where: { $0.fit(wind) == .good }) else { return nil }
        if let later = Self.next(seats, timeline: timeline) { return later.seat }
        struct Candidate { let seat: Facility; let steps: Int; let meters: Double }
        let candidates = seats.compactMap { seat -> Candidate? in
            guard let steps = seat.goodWinds.map({ $0.steps(to: wind) }).min() else { return nil }
            let meters = here.map { seat.coord.distance(to: $0) } ?? .infinity
            return Candidate(seat: seat, steps: steps, meters: meters > 20_000 ? .infinity : meters.rounded())
        }
        return candidates.min { a, b in
            if a.steps != b.steps { return a.steps < b.steps }
            if a.meters != b.meters { return a.meters < b.meters }
            return a.seat.name < b.seat.name
        }?.seat
    }
}

/// Sätze zu Wind und Sitz, überall dieselben.
enum SeatText {
    /// „6°“ oder „43°“, je nach Region des iPhones.
    static func temperature(_ celsius: Double, locale: Locale = .current) -> String {
        // Selbst umgerechnet: `MeasurementFormatter` lässt mit `.temperatureWithoutUnit` auch in den USA Celsius stehen.
        let value = locale.measurementSystem == .us ? celsius * 9 / 5 + 32 : celsius
        return Int(value.rounded()).formatted(.number.locale(locale)) + "°"
    }

    /// „Regen 30 %“; gemeint ist die Wahrscheinlichkeit für diese Stunde.
    static func rain(_ hour: WindStore.HourWind) -> String? {
        hour.rainChance.map { T(hour.isSnow ? "sit.snow" : "sit.rain", $0.formatted(.percent.precision(.fractionLength(0)).locale(LanguageChoice.locale))) }
    }

    /// „16 Uhr“ (Deutsch), „16 h“ (Französisch), „16 uur“ (Niederländisch), sonst die Uhrzeit.
    static func hour(_ date: Date, language: String = LanguageChoice.effective, calendar: Calendar = TextLanguage.calendar) -> String {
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

    /// „passt bis zum letzten Licht“, „passt bis 16 Uhr“, ohne Vorhersage nur das Urteil.
    static func state(_ outlook: SeatOutlook) -> String {
        if outlook.fitsToTheEnd { return T("fit.toLastLight") }
        return until(outlook).map { T("fit.goodUntil", $0) } ?? outlook.fit.title
    }

    /// Dasselbe als Überschrift: großer Anfangsbuchstabe.
    static func headline(_ outlook: SeatOutlook) -> String {
        capital(state(outlook))
    }

    /// Der Grund für „knapp“ und „passt nicht“ auf der Karte: „braucht N/NO“. Zwei oder drei Winde, die nächsten zum jetzigen zuerst.
    static func needs(good: [WindDir], wind: WindDir?) -> String? {
        guard let wind, [.borderline, .bad].contains(WindFit.rate(wind: wind, good: good)) else { return nil }
        let near = good.enumerated().sorted { ($0.element.steps(to: wind), $0.offset) < ($1.element.steps(to: wind), $1.offset) }.map(\.element.title)
        // Drei Winde stehen ganz da: „braucht S/SW …" las sich wie abgeschnitten.
        let shown = near.count == 3 ? 3 : 2
        return T("fit.needs", near.prefix(shown).joined(separator: "/") + (near.count > shown ? " …" : ""))
    }

    /// Der eine Satz je Sitz auf der Karte und im Plan. Er sagt dasselbe wie das Zeichen daneben: „Passt bis 16 Uhr“, „Knapp“, „Passt nicht“.
    /// Was später kommt, zeigen das Lichtband und der Plan. `nil` = kein Urteil möglich.
    static func now(_ outlook: SeatOutlook) -> String? {
        guard outlook.fit != .unknown else { return nil }
        return capital(until(outlook).map { T("fit.goodUntil", $0) } ?? outlook.fit.title)
    }

    /// Die Zeile unter einem Sitz auf der Karte, immer in derselben Richtung wie das Zeichen: Haken = bis wann er passt, sonst ab wann oder welcher
    /// Wind ihm fehlt. Unter einem Haken steht nie „knapp“, unter einem anderen Zeichen nie „passt bis“.
    static func mapLine(_ outlook: SeatOutlook, good: [WindDir], wind: WindDir?) -> String? {
        // Ohne Urteil auch kein „Braucht N“: Das verriete es (Sitze eines Mitjägers ohne Abo).
        guard outlook.fit != .unknown else { return nil }
        if outlook.fit == .good { return now(outlook) }
        if let next = outlook.nextGood { return T("seat.fitsFrom", hour(next.date)) }
        return needs(good: good, wind: wind).map { capital($0) } ?? now(outlook)
    }

    /// Die Stunden, unter denen der Wind steht: nur dort, wo er aus einer anderen Richtung kommt als bei der Beschriftung davor.
    static func windChanges(_ slots: [WindSlot]) -> Set<Date> {
        let sorted = slots.sorted { $0.date < $1.date }
        return Set(zip(sorted, sorted.dropFirst()).compactMap { before, slot in slot.direction == before.direction ? nil : slot.date })
    }

    /// Vorgelesen zum Sitz auf der Karte: was sich heute noch ändert, sonst was ihm fehlt. Passt er und bleibt es so, steht nichts da.
    static func mapNote(_ outlook: SeatOutlook, good: [WindDir], wind: WindDir?) -> String? {
        guard outlook.fit != .unknown else { return nil }
        if let next = outlook.nextGood { return T("seat.fitsFrom", hour(next.date)) }
        if outlook.fit == .good {
            return outlook.change.map { T($0.fit == .borderline ? "seat.tightFrom" : "seat.badFrom", hour($0.date)) }
        }
        return needs(good: good, wind: wind).map { capital($0) }
    }

    /// Großer Anfangsbuchstabe.
    static func capital(_ text: String) -> String { text.prefix(1).uppercased(with: LanguageChoice.locale) + text.dropFirst() }

    /// Zeile über der besten Wahl und die grüne darunter. „Beste Wahl“ und „am längsten“ nur, wenn es wirklich nur einen solchen Sitz gibt.
    static func lead(_ seats: [Facility], timeline: WindTimeline, best: Facility) -> (title: String, state: String) {
        let own = timeline.outlook(good: best.goodWinds)
        let others = seats.filter { $0.id != best.id }.map { timeline.outlook(good: $0.goodWinds) }.filter { $0.fit == .good }
        let title: String
        if let slot = timeline.now, !slot.isNow {
            title = T("sit.best.at", hour(slot.date))
        } else if let old = timeline.now?.old {
            title = T("sit.best.at", T("wind.asOf", old.clock))
        } else {
            title = T(timeline.hasForecast ? "sit.best.today" : "sit.best.now")
        }
        guard let end = own.goodUntil, let time = until(own), !others.isEmpty else { return (title, state(own)) }
        if others.allSatisfy({ ($0.goodUntil ?? .distantPast) < end }) { return (title, T("fit.longest", time)) }
        // Mehrere passen gleich lang: Dann ist keiner der beste.
        return (timeline.now?.isNow == true ? T("sit.fits.today") : title, state(own))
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

    /// Zum Sitz, der am nächsten dran ist: „Knapp.“ und dahinter „Gut bei N und NO“ oder „Passt ab 16 Uhr“.
    static func nearest(_ outlook: SeatOutlook, good: [WindDir]) -> (verdict: String, note: String) {
        (capital(outlook.fit.title) + ".", note(outlook, good: good))
    }

    /// Welchen Wind ein Sitz braucht, der jetzt nicht passt: „Braucht Wind aus N oder NO“. Ohne eingetragene Winde `nil`.
    static func needsWind(_ good: [WindDir]) -> String? {
        good.isEmpty ? nil : T("seat.needsWind", orList(good.map(\.title)))
    }

    /// Passt er jetzt nicht, aber später: „Passt ab 16 Uhr“. Das ist die Antwort und steht auf der Sitzseite groß über dem Urteil für jetzt.
    static func later(_ outlook: SeatOutlook) -> String? {
        guard outlook.fit == .borderline || outlook.fit == .bad else { return nil }
        return outlook.nextGood.map { T("seat.fitsFrom", hour($0.date)) }
    }

    /// Darunter das Urteil für jetzt: „Jetzt knapp“; zu einer gewählten Stunde „14 Uhr: knapp“.
    static func atPresent(_ fit: WindFit, slot: WindSlot?) -> String {
        if let slot, !slot.isNow { return hour(slot.date) + ": " + fit.title }
        if let old = slot?.old { return capital(T("wind.asOf", old.clock)) + ": " + fit.title }
        return T(fit == .borderline ? "seat.now.tight" : "seat.now.bad")
    }

    /// Zeile unter dem Namen auf der Sitzseite: „Wind SW 3 Bft“, zu einer gewählten Stunde „16 Uhr, Wind …“, an einem anderen Tag mit dem Tag davor.
    static func windLine(_ slot: WindSlot?, day: Date?) -> String {
        guard let slot else { return day.map { $0.shortDay + ": " + T("sit.wind.unknownDay") } ?? T("sit.reason.noWind") }
        let value = T("map.wind", wind(slot.direction, slot.strength))
        return [day?.shortDay, slot.isNow ? nil : hour(slot.date), value, source(slot)].compactMap { $0 }.joined(separator: ", ")
    }

    /// Setzt den Abruf der Vorhersage ein: „14:05“, an einem anderen Tag „20. Dez., 14:05“. Dafür gibt es je Satz einen zweiten Text („.day“), sonst
    /// hieße es auf Spanisch „de las 20 dic“. Ein älterer Wind selbst ist nie von gestern oder höchstens 3 Stunden alt: Dort genügt die Uhrzeit.
    static func loaded(_ key: String, _ date: Date, now: Date = ScreenshotSupport.now, calendar: Calendar = TextLanguage.calendar) -> String {
        calendar.isDate(date, inSameDayAs: now) ? T(key, date.clock) : T(key + ".day", date.shortDay + ", " + date.clock)
    }

    /// Woher ein Wert stammt, der nicht von jetzt ist: „Stand 14:05“ oder „Vorhersage, Stand 14:05“. `nil` = von jetzt oder frisch geladen.
    static func source(_ slot: WindSlot, now: Date = ScreenshotSupport.now) -> String? {
        if let old = slot.old { return T("wind.asOf", old.clock) }
        guard slot.forecastHour != nil else { return slot.loaded.map { loaded("wind.asOf", $0, now: now) } }
        return slot.loaded.map { loaded("wind.forecast.asOf", $0, now: now) } ?? T("seat.wind.forecast")
    }

    /// Am Zeiger der Rose: „Wind jetzt“ nur bei einem Wert von jetzt, sonst „Wind um 14:05“, „Vorhersage“ oder „Wind 16 Uhr“.
    static func pointer(_ slot: WindSlot) -> String {
        if !slot.isNow { return T("seat.wind.at", hour(slot.date)) }
        if let old = slot.old { return T("wind.at", old.clock) }
        return T(slot.forecastHour == nil ? "seat.wind.now" : "seat.wind.forecast")
    }

    /// An der Fahne des laufenden Ansitzes, kürzer: „jetzt“, „14:05“, „Vorhersage“ oder „16 Uhr“.
    static func tip(_ slot: WindSlot) -> String {
        if !slot.isNow { return hour(slot.date) }
        return slot.old.map(\.clock) ?? T(slot.forecastHour == nil ? "sit.now" : "seat.wind.forecast")
    }

    /// Fußzeile: „Apple Wetter · Stand 14:05“, „Apple Wetter · Vorhersage für 16:00, Stand 14:05“ oder „von Hand · Stand 6:00“.
    static func origin(_ slot: WindSlot, measured: Date?, now: Date = ScreenshotSupport.now) -> String {
        if let hour = slot.forecastHour ?? (slot.isNow ? nil : slot.date) {
            return [T("wind.forecastHour", hour.clock), slot.loaded.map { loaded("wind.asOf", $0, now: now) }].compactMap { $0 }.joined(separator: ", ")
        }
        return T(slot.isApple ? "wind.asOf.apple" : "wind.asOf.hand", (slot.old ?? measured ?? slot.date).clock)
    }

    /// Der eine Satz im Sitzblatt. `turn`: erste Stunde mit einer anderen Windrichtung; passt sie auch, steht das dabei.
    /// `tellsWhen` = false, wenn „Passt ab“ schon als Überschrift dasteht.
    static func advice(_ outlook: SeatOutlook, good: [WindDir], wind: WindDir?, turn: WindSlot? = nil, tellsWhen: Bool = true) -> String {
        guard !good.isEmpty else { return T("seat.noWinds") }
        guard let wind, outlook.fit != .unknown else { return T("seat.goodWinds", orList(good.map(\.title))) }
        if outlook.fit == .good {
            if outlook.change != nil { return note(outlook, good: good) + "." }
            if let turn { return T("seat.turn.also", hour(turn.date), turn.direction.longTitle) }
            return T("wind.scentTo", WindDir.nearest(wind.scentDegrees).longTitle) + "."
        }
        // Erst warum, dann ab wann.
        let why = T(outlook.fit == .borderline ? "seat.nearMiss" : "seat.better", orList(good.map(\.title))) + "."
        guard tellsWhen else { return why }
        return outlook.nextGood.map { why + " " + T("seat.fitsFrom", hour($0.date)) + "." } ?? why
    }

    /// „SW 3 Bft“, ohne Stärke nur „SW“. Davor steht überall „Wind“; vorgelesen wird „Wind aus Südwesten“.
    static func wind(_ dir: WindDir, _ strength: Int?) -> String {
        WindText.short(dir, strength) + (strength == nil ? "" : "\u{00A0}Bft")
    }
}

/// „W, NW oder SW“ in der App-Sprache.
func orList(_ items: [String]) -> String {
    let word: String = T("list.or")
    // Spanisch: vor einem „o“ heißt es „u“ („S u O“).
    let clashes: Bool = word == "o" && LanguageChoice.locale.language.languageCode?.identifier == "es" && items.count > 1
        && (items.last?.lowercased().hasPrefix("o") ?? false)
    return wordList(items, last: clashes ? "u" : word)
}

/// „N und NO“.
func andList(_ items: [String]) -> String { wordList(items, last: T("list.and")) }

private func wordList(_ items: [String], last: String) -> String {
    guard items.count > 1 else { return items.first ?? "" }
    return items.dropLast().joined(separator: ", ") + " " + last + " " + items[items.count - 1]
}

/// Maßstab des Lichtbands: jede Minute ist gleich lang, von „jetzt“ (Mitte des Griffs) bis zum Ende des Büchsenlichts. Dahinter ein dunkles Stück.
struct LightScale: Equatable {
    static let knob: CGFloat = 13
    static let night: CGFloat = 22

    let start: Date
    let end: Date
    let width: CGFloat
    /// Breite des dunklen Stücks am Ende.
    var tail: CGFloat = LightScale.night

    var dusk: CGFloat { max(width - tail, Self.knob) }

    func x(_ date: Date) -> CGFloat {
        let whole = end.timeIntervalSince(start)
        guard whole > 0 else { return Self.knob }
        let part = min(max(date.timeIntervalSince(start) / whole, 0), 1)
        return Self.knob + CGFloat(part) * (dusk - Self.knob)
    }

    /// Mitte von „ab 16:59“: genau unter dem Wort im dunklen Stück, zusammen gelesen „dunkel ab 16:59“. Nie aus dem Bild.
    func endLabel(_ label: CGFloat) -> CGFloat { min((dusk + width) / 2, width - label / 2) }

    /// Die Stunde, die dem Finger am nächsten liegt.
    func nearest(_ x: CGFloat, in slots: [WindSlot]) -> WindSlot? {
        slots.min { abs(self.x($0.date) - x) < abs(self.x($1.date) - x) }
    }

    /// Welche Beschriftungen nebeneinander Platz haben. Wer vorn in der Liste steht, hat Vorrang; das Ergebnis ist die Mitte je Kennung.
    /// Eine Beschriftung steht mittig unter ihrer Stelle und wird nur am Rand ins Bild geschoben. `slack`: So weit darf sie neben einem breiten
    /// Nachbarn ausweichen („Maintenant“), statt zu fehlen.
    static func labels(_ wanted: [(id: Date, x: CGFloat, width: CGFloat)], in width: CGFloat, gap: CGFloat = 8, slack: CGFloat = 0) -> [Date: CGFloat] {
        var taken: [ClosedRange<CGFloat>] = []
        var result: [Date: CGFloat] = [:]
        for label in wanted where result[label.id] == nil && label.width <= width {
            let half = label.width / 2
            let ideal = min(max(label.x, half), width - half)
            var beside: [CGFloat] = []
            for range in taken {
                let spots: [CGFloat] = [range.upperBound + gap + half, range.lowerBound - gap - half]
                beside += spots.filter { (spot: CGFloat) -> Bool in abs(spot - ideal) <= slack && spot >= half && spot <= width - half }
            }
            beside.sort { (a: CGFloat, b: CGFloat) -> Bool in abs(a - ideal) < abs(b - ideal) }
            let free = ([ideal] + beside).first { (mid: CGFloat) -> Bool in
                !taken.contains { (range: ClosedRange<CGFloat>) -> Bool in
                    mid - half < range.upperBound + gap - 0.01 && mid + half > range.lowerBound - gap + 0.01
                }
            }
            guard let mid = free else { continue }
            taken.append((mid - half)...(mid + half))
            result[label.id] = mid
        }
        return result
    }
}
