import Foundation
import Observation
import PhotoCore

/// Der Hinweis bei sehr hohem Wert auf „Heute“: Er bleibt stehen, bis ihn jemand gesehen und geschlossen hat, auch am nächsten Tag und
/// auch, wenn danach niedrigere Werte eingetragen werden. Gemerkt je Person, nur auf dem iPhone.
@MainActor
@Observable
final class VeryHighNotes {
    struct Marks: Codable, Equatable, Sendable {
        /// Zeitpunkte der Messungen, deren Hinweis noch offen ist.
        var open: [Date] = []
        /// Zeitpunkte der Messungen, deren Hinweis geschlossen wurde.
        var closed: [Date] = []
    }

    nonisolated static let key = "pulsbuch.veryHigh"
    /// Nur eine frische Messung öffnet den Hinweis. Wer alte Werte nachträgt oder ein Jahr aus Apple Health übernimmt, soll nicht für einen
    /// Wert vom Frühjahr „in 30 Minuten noch einmal messen“ lesen.
    nonisolated static let fresh: TimeInterval = 24 * 3600

    private var marks: [String: Marks]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        marks = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode([String: Marks].self, from: $0) } ?? [:]
    }

    /// Alle Messungen mit offenem Hinweis, neueste zuerst.
    nonisolated static func open(_ readings: [ReadingValue], marks: Marks, now: Date) -> [ReadingValue] {
        readings.filter { item in
            guard Insights.isVeryHigh(systolic: item.systolic, diastolic: item.diastolic) else { return false }
            if contains(marks.open, item.instant) { return true }
            return now.timeIntervalSince(item.instant) < fresh && !contains(marks.closed, item.instant)
        }
        .sorted { $0.instant > $1.instant }
    }

    nonisolated private static func contains(_ dates: [Date], _ date: Date) -> Bool {
        dates.contains { abs($0.timeIntervalSince(date)) < 0.5 }
    }

    /// Die Messung, um die es im Hinweis geht: die neueste, deren Hinweis noch offen ist.
    func current(_ readings: [ReadingValue], person: String, now: Date = AppClock.now) -> ReadingValue? {
        Self.open(readings, marks: marks[person] ?? Marks(), now: now).first
    }

    /// Nach jeder Änderung: neue sehr hohe Werte merken, gelöschte und berichtigte vergessen.
    func update(_ readings: [ReadingValue], person: String, now: Date = AppClock.now) {
        let old = marks[person] ?? Marks()
        let new = Marks(open: Self.open(readings, marks: old, now: now).map(\.instant),
                        closed: old.closed.filter { now.timeIntervalSince($0) < 2 * Self.fresh })
        guard new != old else { return }
        marks[person] = new
        save()
    }

    /// Gesehen und geschlossen.
    func close(_ readings: [ReadingValue], person: String, now: Date = AppClock.now) {
        var own = marks[person] ?? Marks()
        own.closed += Self.open(readings, marks: own, now: now).map(\.instant)
        own.open = []
        marks[person] = own
        save()
    }

    /// Steht der Hinweis zu dieser Messung noch offen?
    func isOpen(_ instant: Date, person: String) -> Bool { Self.contains(marks[person]?.open ?? [], instant) }

    /// Die Messung wurde gelöscht und zurückgeholt: Ihr offener Hinweis steht wieder da, auch wenn sie älter als ein Tag ist.
    func reopen(_ instant: Date, person: String) {
        guard !isOpen(instant, person: person) else { return }
        marks[person, default: Marks()].open.append(instant)
        save()
    }

    /// Der Zeitpunkt der Messung wurde geändert: Ein offener Hinweis zieht mit, auch wenn sie danach älter als ein Tag ist. Vor `update` rufen;
    /// ist der Wert nicht mehr sehr hoch, fällt der Hinweis dort weg.
    func move(from old: Date, to new: Date, person: String) {
        guard isOpen(old, person: person) else { return }
        reopen(new, person: person)
    }

    /// Eine Person wurde entfernt.
    func forget(_ person: String) {
        marks[person] = nil
        save()
    }

    func reset() {
        marks = [:]
        defaults.removeObject(forKey: Self.key)
    }

    /// Steht bei irgendjemandem noch ein Hinweis offen?
    var hasOpen: Bool { marks.values.contains { !$0.open.isEmpty } }

    /// Ein Tag mit sehr hohem Wert: keine Frage nach einer Bewertung, keine Feier, kein Abzeichen.
    nonisolated static func isQuietDay(_ readings: [ReadingValue], now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        readings.contains { item in
            guard Insights.isVeryHigh(systolic: item.systolic, diastolic: item.diastolic) else { return false }
            return abs(now.timeIntervalSince(item.instant)) < fresh || calendar.isDate(item.instant, inSameDayAs: now)
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(marks) { defaults.set(data, forKey: Self.key) }
    }
}
