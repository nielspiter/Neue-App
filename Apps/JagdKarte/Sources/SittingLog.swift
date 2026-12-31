import Foundation
import Observation
import PhotoCore

/// Ein Ansitz: wo, von wann bis wann. Der Name steht mit dabei, damit der Eintrag lesbar bleibt, wenn der Sitz gelöscht wird.
struct Sitting: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var seatID: UUID
    var seatName: String
    var revierID: UUID?
    var start: Date
    /// `nil`, solange er läuft.
    var end: Date?

    /// Dauer bis zum Ende, beim laufenden bis jetzt; nie negativ.
    func duration(now: Date) -> TimeInterval { max((end ?? now).timeIntervalSince(start), 0) }

    /// „15:40“, an einem anderen Tag „20. Dez., 15:40“.
    func startText(now: Date = ScreenshotSupport.now, calendar: Calendar = TextLanguage.calendar) -> String {
        calendar.isDate(start, inSameDayAs: now) ? start.clock : start.shortDay + ", " + start.clock
    }

    /// „15:40 bis 17:10“
    var span: String { end.map { T("sitting.span", start.clock, $0.clock) } ?? T("sitting.since", start.clock) }
}

/// Der laufende Ansitz als Streifen vom Beginn bis zum letzten Licht: wie viel schon gesessen ist und wo es am Morgen hell wird.
struct SittingBar: Equatable {
    /// Gesessen, 0…1.
    let done: Double
    /// Bis hier ist es noch dunkel, 0…1; `nil`, sobald es hell ist.
    let dawn: Double?

    /// `nil` ohne Licht an diesem Tag und nach dem letzten Licht: Dann gibt es nichts mehr zu messen.
    init?(start: Date, now: Date, dawn: Date?, dusk: Date?) {
        guard let dusk, start <= now, now < dusk else { return nil }
        let whole = dusk.timeIntervalSince(start)
        done = now.timeIntervalSince(start) / whole
        self.dawn = dawn.flatMap { $0 > now ? $0.timeIntervalSince(start) / whole : nil }
    }
}

/// Merkt sich den laufenden Ansitz und die beendeten. Nur auf dem iPhone, ohne Ortung und ohne Mitteilungen.
/// Liegt neben der Datenbank (wie der Wind), damit bestehende Datenbanken unverändert bleiben.
@MainActor
@Observable
final class SittingLog {
    private static let runningKey = "sitting.running"
    private static let finishedKey = "sitting.finished"
    private static let damagedSuffix = ".damaged"
    /// So lange sitzt niemand am Stück: Dann wurde das Beenden vergessen, und die App fragt nach der Zeit, statt sie zu erfinden.
    nonisolated static let forgottenAfter: TimeInterval = 16 * 3600

    private let defaults: UserDefaults
    /// Bildschirmfotos schreiben nichts.
    private let keeps: Bool

    private(set) var running: Sitting?
    /// Neueste zuerst.
    private(set) var finished: [Sitting] = []

    init(defaults: UserDefaults = .standard, keeps: Bool = !ScreenshotSupport.isShot) {
        self.defaults = defaults
        self.keeps = keeps
        guard keeps else { return }
        running = Self.read(Sitting.self, Self.runningKey, defaults)
        finished = Self.read([Sitting].self, Self.finishedKey, defaults) ?? []
    }

    /// Beginnt einen Ansitz. Läuft schon einer an einem anderen Sitz, wird er zu diesem Zeitpunkt beendet und eingetragen.
    func begin(seatID: UUID, name: String, revierID: UUID?, at now: Date) {
        guard running?.seatID != seatID else { return }
        finish(at: now)
        running = Sitting(seatID: seatID, seatName: name, revierID: revierID, start: now)
        save()
    }

    /// Beendet den laufenden Ansitz und trägt ihn ein.
    func finish(at now: Date) {
        guard var done = running else { return }
        done.end = max(now, done.start)
        running = nil
        insert(done)
        save()
    }

    /// Verwirft den laufenden Ansitz ohne Eintrag (aus Versehen begonnen).
    func discard() {
        running = nil
        save()
    }

    /// Seit dem Beginn ist zu viel Zeit vergangen, um „jetzt“ als Ende einzutragen.
    func isForgotten(now: Date) -> Bool { running.map { $0.duration(now: now) > Self.forgottenAfter } ?? false }

    /// Beginn und Ende von Hand; gilt für beendete und für den laufenden (der damit beendet ist).
    func correct(_ id: UUID, start: Date, end: Date) {
        let known = running?.id == id ? running : finished.first { $0.id == id }
        guard var item = known else { return }
        if running?.id == id { running = nil }
        finished.removeAll { $0.id == id }
        item.start = min(start, end)
        item.end = max(start, end)
        insert(item)
        save()
    }

    func remove(_ id: UUID) {
        if running?.id == id { running = nil }
        finished.removeAll { $0.id == id }
        save()
    }

    /// Für die Sicherung: der laufende zuerst, dann die beendeten.
    var all: [Sitting] { (running.map { [$0] } ?? []) + finished }

    /// Was beim Einlesen mit den Ansitzen geschah.
    struct Merge: Equatable {
        /// Neu hier, der weiterlaufende mitgezählt.
        var added = 0
        /// Läuft jetzt hier weiter.
        var resumed: Sitting?
        /// Läuft in der Sicherung, hier aber schon ein anderer: nicht übernommen.
        var left: [Sitting] = []
        /// Ende vor dem Beginn oder Beginn in der Zukunft.
        var unreadable = 0
    }

    /// Aus einer Sicherung: was noch nicht da ist. Einer ohne Ende läuft hier weiter, wenn nicht schon einer läuft; sonst steht er in `left`.
    func merge(_ items: [Sitting], now: Date = ScreenshotSupport.now) -> Merge {
        var known = Set(finished.map(\.id))
        var result = Merge()
        // Die beendeten zuerst: Einer davon kann der sein, der hier noch läuft.
        for item in items.filter({ $0.end != nil }) + items.filter({ $0.end == nil }) where !known.contains(item.id) {
            if let end = item.end {
                guard end >= item.start else { result.unreadable += 1; continue }
                // Hier läuft er noch, in der Sicherung ist er schon beendet.
                if running?.id == item.id { running = nil }
                insert(item)
                known.insert(item.id)
            } else {
                if running?.id == item.id { continue }
                guard item.start <= now else { result.unreadable += 1; continue }
                guard running == nil else { result.left.append(item); continue }
                running = item
                result.resumed = item
            }
            result.added += 1
        }
        if result.added > 0 { save() }
        return result
    }

    /// „Alle Daten löschen“.
    func reset() {
        running = nil
        finished = []
        save()
        guard keeps else { return }
        for key in [Self.runningKey, Self.finishedKey] { defaults.removeObject(forKey: key + Self.damagedSuffix) }
    }

    private func insert(_ item: Sitting) {
        finished.append(item)
        finished.sort { $0.start > $1.start }
    }

    private func save() {
        guard keeps else { return }
        if let running, let data = try? JSONEncoder().encode(running) {
            defaults.set(data, forKey: Self.runningKey)
        } else {
            defaults.removeObject(forKey: Self.runningKey)
        }
        if finished.isEmpty {
            defaults.removeObject(forKey: Self.finishedKey)
        } else if let data = try? JSONEncoder().encode(finished) {
            defaults.set(data, forKey: Self.finishedKey)
        }
    }

    /// Unlesbar Gewordenes bleibt daneben liegen, statt beim nächsten Sichern überschrieben zu werden.
    private static func read<Value: Decodable>(_ type: Value.Type, _ key: String, _ defaults: UserDefaults) -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        if let value = try? JSONDecoder().decode(type, from: data) { return value }
        defaults.set(data, forKey: key + damagedSuffix)
        return nil
    }
}
