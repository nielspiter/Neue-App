import Foundation
import SwiftData

// MARK: - Gespeichert nur auf dem iPhone (SwiftData). Nichts davon geht zur Auswertung.

/// Eine Runde „Tritte zählen“. Kann live oder nachträglich eingetragen werden.
@Model
final class KickSession {
    var id: UUID = UUID()
    var start: Date = Date.now
    var end: Date?
    var count: Int = 0
    var manual: Bool = false
    /// Letzter Tipp. Daran endet eine Runde, die niemand beendet hat.
    var last: Date?

    init(start: Date = .now, end: Date? = nil, count: Int = 0, manual: Bool = false) {
        self.id = UUID()
        self.start = start
        self.end = end
        self.count = count
        self.manual = manual
    }

    var duration: TimeInterval { (end ?? .now).timeIntervalSince(start) }
}

enum KickRules {
    /// Nach so langer Pause gehört ein Tritt zu einer neuen Runde, nicht mehr zur Runde vom Vortag.
    static let pause: TimeInterval = 2 * 3600

    /// Schließt vergessene Runden beim letzten Tipp. `true`, wenn etwas geändert wurde.
    @discardableResult
    static func closeForgotten(_ sessions: [KickSession], now: Date = .now) -> Bool {
        let forgotten = sessions.filter { $0.end == nil && now.timeIntervalSince($0.last ?? $0.start) > pause }
        for session in forgotten { session.end = session.last ?? session.start }
        return !forgotten.isEmpty
    }

    static func text(_ session: KickSession) -> String {
        let time = DurationText.clock(session.duration)
        return session.count == 1 ? T("kick.row.one", time) : T("kick.row", session.count, time)
    }
}

/// Eine Wehe (Beginn bis Ende).
@Model
final class Contraction {
    var id: UUID = UUID()
    var start: Date = Date.now
    var end: Date?

    init(start: Date = .now, end: Date? = nil) {
        self.id = UUID()
        self.start = start
        self.end = end
    }

    /// `nil`, solange sie läuft oder wenn das Ende nicht gemessen wurde (`end == start`, siehe `ContractionMath.finish`).
    var duration: TimeInterval? { end.flatMap { $0 > start ? $0.timeIntervalSince(start) : nil } }
}

/// Messwert: Gewicht (kg), Blutdruck (oben/unten) oder Blutzucker (mg/dl bzw. mmol/l, wie eingegeben).
@Model
final class HealthValue {
    var id: UUID = UUID()
    var date: Date = Date.now
    var kindRaw: String = MeasureKind.weight.rawValue
    var value: Double = 0
    var value2: Double = 0
    var unit: String = ""

    init(date: Date = .now, kind: MeasureKind, value: Double, value2: Double = 0, unit: String = "") {
        self.id = UUID()
        self.date = date
        self.kindRaw = kind.rawValue
        self.value = value
        self.value2 = value2
        self.unit = unit
    }

    var kind: MeasureKind { MeasureKind(rawValue: kindRaw) ?? .weight }
}

enum MeasureKind: String, CaseIterable, Identifiable {
    case weight, bloodPressure, glucose
    var id: String { rawValue }
    var title: String { T("measure.\(rawValue)") }
    var symbol: String {
        switch self {
        case .weight: return "scalemass"
        case .bloodPressure: return "heart.text.square"
        case .glucose: return "drop"
        }
    }
}

/// Beschwerden und Stimmung eines Tages.
@Model
final class SymptomLog {
    var id: UUID = UUID()
    var date: Date = Date.now
    var symptomsRaw: String = ""
    var mood: Int = 0
    var note: String = ""

    init(date: Date = .now, symptoms: [String], mood: Int, note: String) {
        self.id = UUID()
        self.date = date
        self.symptomsRaw = symptoms.joined(separator: ",")
        self.mood = mood
        self.note = note
    }

    var symptoms: [String] { symptomsRaw.split(separator: ",").map(String.init) }
}

enum Symptoms {
    static let all = ["nausea", "heartburn", "back", "tired", "swelling", "headache", "sleep", "cramps", "constipation", "cravings"]

    /// Beschwerden als Text; unbekannte Schlüssel aus älteren Fassungen fallen weg.
    static func text(_ log: SymptomLog) -> String {
        log.symptoms.filter(all.contains).map { T("sym.\($0)") }.joined(separator: ", ")
    }
}

/// Termin (Vorsorge, Ultraschall …) mit Erinnerung am Vortag.
@Model
final class Appointment {
    var id: UUID = UUID()
    var date: Date = Date.now
    var kindRaw: String = "checkup"
    var note: String = ""
    var remind: Bool = true

    init(date: Date, kind: String, note: String, remind: Bool) {
        self.id = UUID()
        self.date = date
        self.kindRaw = kind
        self.note = note
        self.remind = remind
    }

    static let kinds = ["checkup", "ultrasound", "glucose", "midwife", "class", "other"]
    /// Nach dem Ende keine Schwangerschafts-Termine mehr zur Auswahl; die Art eines alten Eintrags bleibt.
    static func kinds(closed: Bool, current: String?) -> [String] {
        closed ? kinds.filter { ["midwife", "other"].contains($0) || $0 == current } : kinds
    }

    var title: String { T("appt.\(kindRaw)") }
}

/// Eintrag in einer Liste (Kliniktasche, Geburtsplan, Namen).
@Model
final class ListItem {
    var id: UUID = UUID()
    var list: String = "bag"
    var key: String = ""
    /// Eigener Eintrag; bei einer Frage aus dem Geburtsplan die Antwort.
    var custom: String = ""
    var done: Bool = false
    var order: Int = 0

    init(list: String, key: String = "", custom: String = "", done: Bool = false, order: Int = 0) {
        self.id = UUID()
        self.list = list
        self.key = key
        self.custom = custom
        self.done = done
        self.order = order
    }

    /// Vorgegebene Einträge sind übersetzt, eigene stehen wie eingegeben.
    var title: String { key.isEmpty ? custom : T(key) }
}

/// Bauchfoto einer Woche. Bleibt auf dem iPhone.
@Model
final class BumpPhoto {
    var id: UUID = UUID()
    var date: Date = Date.now
    var week: Int = 0
    @Attribute(.externalStorage) var photo: Data?

    init(date: Date = .now, week: Int, photo: Data?) {
        self.id = UUID()
        self.date = date
        self.week = week
        self.photo = photo
    }

    /// Schwangerschaftswoche am Aufnahmetag. 0 ohne Termin und bei einem Foto von vor der Schwangerschaft: Dann steht das Datum darunter.
    static func week(on date: Date, due: Date?) -> Int {
        guard let due, Pregnancy.gestationalDays(due: due, now: date) >= 0 else { return 0 }
        return Pregnancy.progress(due: due, now: date).week
    }
}

// MARK: - Rechnungen

enum ContractionMath {
    /// Länger dauert keine Messung: Dann wurde „Wehe endet“ vergessen.
    static let forgottenAfter: TimeInterval = 10 * 60

    /// Beendet eine Messung. Kam der Tipp viel zu spät, zählt nur der Beginn; eine Dauer von zwei Stunden verfälschte sonst den Mittelwert.
    static func finish(_ item: Contraction, now: Date = .now) {
        item.end = now.timeIntervalSince(item.start) > forgottenAfter ? item.start : now
    }

    @discardableResult
    static func closeForgotten(_ all: [Contraction], now: Date = .now) -> Bool {
        let forgotten = all.filter { $0.end == nil && now.timeIntervalSince($0.start) > forgottenAfter }
        for item in forgotten { finish(item, now: now) }
        return !forgotten.isEmpty
    }

    /// Abstand von Beginn zu Beginn der vorigen Wehe.
    static func interval(_ sorted: [Contraction], at index: Int) -> TimeInterval? {
        guard index + 1 < sorted.count else { return nil }
        return sorted[index].start.timeIntervalSince(sorted[index + 1].start)
    }

    /// Wehen der letzten Stunde (neueste zuerst, nur abgeschlossene).
    static func lastHour(_ all: [Contraction], now: Date = .now) -> [Contraction] {
        all.filter { $0.end != nil && now.timeIntervalSince($0.start) <= 3600 }.sorted { $0.start > $1.start }
    }

    static func averageDuration(_ items: [Contraction]) -> TimeInterval? {
        let values = items.compactMap(\.duration)
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    static func averageInterval(_ items: [Contraction]) -> TimeInterval? {
        let sorted = items.sorted { $0.start > $1.start }
        let values = sorted.indices.compactMap { interval(sorted, at: $0) }
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    /// Hinweis zum Anrufen, nie eine Entwarnung.
    enum Advice: Equatable {
        case none
        /// Regelmäßig nach der Faustregel oder sehr dicht.
        case call
        /// Vor 37+0: mindestens vier Wehen in einer Stunde sind früh und gehören sofort abgeklärt.
        case early
        /// Dasselbe ohne eingetragenen Termin: Die App weiß nicht, ob es zu früh ist, und sagt das.
        case unknownWeek
    }

    static func advice(_ all: [Contraction], week: Int?, now: Date = .now) -> Advice {
        let several = lastHour(all, now: now).count >= 4
        if several, let week, week < 37 { return .early }
        if suggestsCalling(all, now: now) || isDense(all, now: now) { return .call }
        return several && week == nil ? .unknownWeek : .none
    }

    /// Mindestens sechs Wehen in 20 Minuten, im Mittel 45 Sekunden oder länger: nicht erst eine Stunde abwarten.
    static func isDense(_ all: [Contraction], now: Date = .now) -> Bool {
        let recent = lastHour(all, now: now).filter { now.timeIntervalSince($0.start) <= 20 * 60 }
        guard recent.count >= 6, let duration = averageDuration(recent) else { return false }
        return duration >= 45
    }

    /// Faustregel 5-1-1: seit mindestens einer Stunde alle 5 Minuten oder öfter, je mindestens 1 Minute.
    /// Nur ein Hinweis zum Anrufen, keine Diagnose.
    static func suggestsCalling(_ all: [Contraction], now: Date = .now) -> Bool {
        let hour = lastHour(all, now: now)
        guard hour.count >= 6, let oldest = hour.last, now.timeIntervalSince(oldest.start) >= 50 * 60,
              let duration = averageDuration(hour), let gap = averageInterval(hour) else { return false }
        return duration >= 60 && gap <= 5 * 60
    }
}

enum DurationText {
    /// „1:05“ (Minuten:Sekunden) bzw. „1:02:05“.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(Int(seconds.rounded()), 0)
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}

enum Checklists {
    static let bag = (1...18).map { "bag.\($0)" }
    static let plan = (1...10).map { "plan.\($0)" }

    /// Hat sie in einer Liste schon etwas Eigenes (abgehakt oder ergänzt)? Das bleibt auch ohne Abo offen.
    static func hasOwnEntries(_ items: [ListItem], list: String) -> Bool {
        items.contains { $0.list == list && isOwn($0) }
    }

    /// Nach dem Ende nur, was sie selbst abgehakt oder geschrieben hat. Die Vorschläge handeln vom Baby.
    static func shown(_ items: [ListItem], list: String, closed: Bool) -> [ListItem] {
        items.filter { $0.list == list && (!closed || isOwn($0)) }
    }

    /// Abgehakt, beantwortet oder selbst geschrieben.
    private static func isOwn(_ item: ListItem) -> Bool { item.done || item.key.isEmpty || !item.custom.isEmpty }

    /// Frage aus dem Geburtsplan: Sie bekommt eine Antwort, keinen Haken.
    static func isQuestion(_ item: ListItem) -> Bool { item.list == "plan" && !item.key.isEmpty }

    static func isAnswered(_ text: String) -> Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    static func shareLine(_ item: ListItem) -> String {
        if isQuestion(item) { return item.title + "\n" + (isAnswered(item.custom) ? item.custom : "–") }
        return (item.done ? "✓ " : "○ ") + item.title
    }

    /// Legt die Vorschläge einmal an.
    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<ListItem>())) ?? 0
        guard existing == 0 else { return }
        for (i, key) in bag.enumerated() { context.insert(ListItem(list: "bag", key: key, order: i)) }
        for (i, key) in plan.enumerated() { context.insert(ListItem(list: "plan", key: key, order: i)) }
        try? context.save()
    }
}
