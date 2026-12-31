import Foundation
import UserNotifications
import PhotoCore

// Kleine Merkzettel in den Einstellungen der App, nur auf dem iPhone. Alle Schlüssel beginnen mit „stilfaden.“,
// damit „Alles löschen“ sie sicher findet.

/// Vorgemerkte Kombi für einen Tag.
enum PlanStore {
    static let prefix = "stilfaden.plan."

    static func key(for date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return prefix + String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func ids(for date: Date, defaults: UserDefaults = .standard) -> [UUID] {
        UUIDList.parse(defaults.string(forKey: key(for: date)))
    }

    static func set(_ ids: [UUID], for date: Date, defaults: UserDefaults = .standard) {
        write(ids, key: key(for: date), defaults: defaults)
    }

    static var tomorrow: Date { Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now }

    /// Alle Pläne, Schlüssel → Kennungen (für die Sicherung).
    static func all(defaults: UserDefaults = .standard) -> [String: String] {
        var out: [String: String] = [:]
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(prefix) {
            if let value = defaults.string(forKey: key) { out[key] = value }
        }
        return out
    }

    /// Vergangene Tage aufräumen. Das Datum im Schlüssel sortiert sich als Text richtig.
    static func purge(before date: Date = .now, defaults: UserDefaults = .standard) {
        let limit = key(for: date)
        for key in all(defaults: defaults).keys where key < limit { defaults.removeObject(forKey: key) }
    }

    /// Ein Teil in allen Plänen ersetzen; `nil` = der Plan mit diesem Teil entfällt.
    static func replace(_ old: UUID, with new: UUID?, defaults: UserDefaults = .standard) {
        for (key, value) in all(defaults: defaults) {
            let ids = UUIDList.parse(value)
            guard ids.contains(old) else { continue }
            write(new.map { UUIDList.replacing(old, with: $0, in: ids) } ?? [], key: key, defaults: defaults)
        }
    }

    private static func write(_ ids: [UUID], key: String, defaults: UserDefaults) {
        if ids.isEmpty { defaults.removeObject(forKey: key) } else { defaults.set(UUIDList.text(ids), forKey: key) }
    }
}

enum UUIDList {
    static func parse(_ text: String?) -> [UUID] {
        (text ?? "").split(separator: ",").compactMap { UUID(uuidString: String($0)) }
    }

    static func text(_ ids: [UUID]) -> String { ids.map(\.uuidString).joined(separator: ",") }

    static func replacing(_ old: UUID, with new: UUID, in ids: [UUID]) -> [UUID] {
        var seen = Set<UUID>()
        return ids.map { $0 == old ? new : $0 }.filter { seen.insert($0).inserted }
    }
}

/// Anlass je Wochentag (sieben Einträge, Stelle 0 = Sonntag). Gilt jede Woche, hängt also am Wochentag und nicht daran,
/// wann der Plan geöffnet wird.
enum WeekOccasions {
    static let key = "stilfaden.week.weekdays"

    static func load(defaults: UserDefaults = .standard) -> [Occasion]? {
        let saved = (defaults.string(forKey: key) ?? "").split(separator: ",").compactMap { Occasion(rawValue: String($0)) }
        return saved.count == 7 ? saved : nil
    }

    static func save(_ occasions: [Occasion], defaults: UserDefaults = .standard) {
        defaults.set(occasions.map(\.rawValue).joined(separator: ","), forKey: key)
    }

    static func index(of date: Date, calendar: Calendar = TextLanguage.calendar) -> Int { calendar.component(.weekday, from: date) - 1 }

    /// Anlass für einen Tag, nil wenn die Woche noch nicht eingestellt ist.
    static func occasion(on date: Date, calendar: Calendar = TextLanguage.calendar, defaults: UserDefaults = .standard) -> Occasion? {
        load(defaults: defaults).map { $0[index(of: date, calendar: calendar)] }
    }
}

/// Reise: Anlässe und schon eingepackte Teile bleiben gemerkt, bis der Nutzer neu beginnt.
enum TripStore {
    static let occasionsKey = "stilfaden.trip.occasions"
    static let packedKey = "stilfaden.trip.packed"

    static func occasions(defaults: UserDefaults = .standard) -> Set<Occasion> {
        let saved = (defaults.string(forKey: occasionsKey) ?? "").split(separator: ",").compactMap { Occasion(rawValue: String($0)) }
        return saved.isEmpty ? [.casual] : Set(saved)
    }

    static func save(occasions: Set<Occasion>, defaults: UserDefaults = .standard) {
        defaults.set(Occasion.allCases.filter(occasions.contains).map(\.rawValue).joined(separator: ","), forKey: occasionsKey)
    }

    static func packed(defaults: UserDefaults = .standard) -> Set<UUID> { Set(UUIDList.parse(defaults.string(forKey: packedKey))) }

    static func save(packed: Set<UUID>, defaults: UserDefaults = .standard) {
        defaults.set(UUIDList.text(packed.sorted { $0.uuidString < $1.uuidString }), forKey: packedKey)
    }
}

/// Von Hand gebaute Kombis. In der Sicherung enthalten.
enum OwnOutfits {
    struct Entry: Codable, Equatable, Identifiable {
        var id = UUID()
        var pieceIDs: [UUID]
        var createdAt = Date()
    }

    static let key = "stilfaden.own.outfits"
    /// Nicht lesbare Kombis liegen hier, statt überschrieben zu werden.
    static let damagedKey = "stilfaden.own.outfits.damaged"

    static func all(defaults: UserDefaults = .standard) -> [Entry] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }

    static func replaceAll(_ entries: [Entry], defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        if let old = defaults.data(forKey: key), (try? JSONDecoder().decode([Entry].self, from: old)) == nil {
            defaults.set(old, forKey: damagedKey)
        }
        defaults.set(data, forKey: key)
    }

    /// Speichert eine Kombi vorn in der Liste; dieselbe Auswahl gibt es nur einmal. Gibt false zurück, wenn zu wenig Teile.
    @discardableResult
    static func add(_ ids: [UUID], defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        guard ids.count >= 2 else { return false }
        var list = all(defaults: defaults).filter { Set($0.pieceIDs) != Set(ids) }
        list.insert(Entry(pieceIDs: ids, createdAt: now), at: 0)
        replaceAll(list, defaults: defaults)
        return true
    }

    /// Eine gelöschte oder gekürzte Kombi wieder an ihre Stelle legen, so wie sie war.
    static func putBack(_ entry: Entry, at place: Int, defaults: UserDefaults = .standard) {
        var list = all(defaults: defaults).filter { $0.id != entry.id }
        list.insert(entry, at: min(max(place, 0), list.count))
        replaceAll(list, defaults: defaults)
    }

    static func remove(_ id: UUID, defaults: UserDefaults = .standard) {
        replaceAll(all(defaults: defaults).filter { $0.id != id }, defaults: defaults)
    }

    /// Ein Teil in allen Kombis ersetzen; `nil` = Teil ist weg. Kombis mit weniger als zwei Teilen entfallen.
    static func replace(_ old: UUID, with new: UUID?, defaults: UserDefaults = .standard) {
        let list = all(defaults: defaults).compactMap { entry -> Entry? in
            guard entry.pieceIDs.contains(old) else { return entry }
            var copy = entry
            copy.pieceIDs = new.map { UUIDList.replacing(old, with: $0, in: entry.pieceIDs) } ?? entry.pieceIDs.filter { $0 != old }
            return copy.pieceIDs.count >= 2 ? copy : nil
        }
        replaceAll(list, defaults: defaults)
    }
}

/// Morgendliche Erinnerung, Uhrzeit frei wählbar.
enum MorningReminder {
    static let key = "stilfaden.reminder.minutes"
    static let id = "stilfaden.morning"
    static let standard = 7 * 60 + 15

    /// Minuten seit Mitternacht, nil = aus.
    static func minutes(defaults: UserDefaults = .standard) -> Int? {
        guard defaults.object(forKey: key) != nil else { return nil }
        // Die Seite „Ich“ merkt sich „aus“ als -1.
        let value = defaults.integer(forKey: key)
        return value >= 0 ? value : nil
    }

    static let readyKey = "stilfaden.reminder.ready"

    /// Die Mitteilung verspricht nur dann Kombis, wenn der Schrank welche hergibt.
    static func body(ready: Bool) -> String { ready ? T("rem.morning") : T("rem.morning.empty") }

    /// „Heute“ meldet, ob es eine Kombi gibt. Ändert sich das, wird die Mitteilung neu geplant.
    static func note(ready: Bool, defaults: UserDefaults = .standard) {
        guard defaults.object(forKey: readyKey) == nil || defaults.bool(forKey: readyKey) != ready else { return }
        defaults.set(ready, forKey: readyKey)
        Task { await refresh() }
    }

    /// Merkt sich die Zeit und plant die Mitteilung. Gibt false zurück, wenn Mitteilungen nicht erlaubt sind.
    static func set(_ minutes: Int) async -> Bool {
        UserDefaults.standard.set(minutes, forKey: key)
        guard await Reminders.requestPermission() else { return false }
        await schedule(minutes)
        return true
    }

    static func off() {
        UserDefaults.standard.removeObject(forKey: key)
        Reminders.cancel([id])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
    }

    /// Nach Sprachwechsel oder Rückkehr aus den iPhone-Einstellungen neu planen, ohne zu fragen.
    static func refresh() async {
        guard let minutes = minutes(), await Reminders.isAuthorized() else { return }
        await schedule(minutes)
    }

    private static func schedule(_ minutes: Int) async {
        Reminders.cancel([id])
        await Reminders.scheduleDaily(id: id, hour: minutes / 60, minute: minutes % 60, title: "Stilfaden", body: body(ready: UserDefaults.standard.bool(forKey: readyKey)))
    }
}
