import Foundation
import SwiftData
import PhotoCore

/// Was auf der Eintrageseite steht, bereit zum Speichern.
struct ReadingDraft {
    var systolic: Int
    var diastolic: Int
    var pulse = 0
    var weightKg: Double?
    var tags: Set<ReadingTag> = []
    var note = ""
    /// Selbst gestellte Zeit. `nil`: Bei einer neuen Messung zählt der Augenblick des Speicherns, eine vorhandene behält ihre Zeit.
    var date: Date?
}

/// Speichern, Ändern und Löschen an einer Stelle, ohne Ansicht. Geht es schief, ist danach alles wie vorher, und der Aufrufer erfährt es.
@MainActor
enum ReadingStore {
    /// Schreibt die Datenbank. Austauschbar, damit Tests den Fehlerfall zeigen können.
    typealias Commit = @Sendable (ModelContext) throws -> Void
    nonisolated static let commit: Commit = { try $0.save() }

    /// - Parameter exports: Die Messung geht auch nach Apple Health und braucht dafür eine eigene Kennung.
    static func save(_ draft: ReadingDraft, over existing: Reading?, person: String, exports: Bool = false, in context: ModelContext,
                     now: Date = AppClock.now, commit: Commit = ReadingStore.commit) throws -> Reading {
        let text = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved: Reading
        if let existing {
            existing.systolic = draft.systolic
            existing.diastolic = draft.diastolic
            existing.pulse = draft.pulse
            existing.weightKg = draft.weightKg
            existing.note = text
            existing.tags = draft.tags
            if let date = draft.date {
                existing.date = min(date, now)
                existing.utcOffset = TimeZone.current.secondsFromGMT(for: existing.date)
            }
            saved = existing
        } else {
            saved = Reading(date: min(draft.date ?? now, now), systolic: draft.systolic, diastolic: draft.diastolic, pulse: draft.pulse,
                            weightKg: draft.weightKg, tags: draft.tags, note: text, person: person)
            context.insert(saved)
        }
        if exports, saved.exportID.isEmpty { saved.exportID = UUID().uuidString }
        try write(context, commit)
        return saved
    }

    /// Löscht einzeln statt im Ganzen, damit offene Listen sofort stimmen.
    static func delete(_ items: [Reading], in context: ModelContext, commit: Commit = ReadingStore.commit) throws {
        for item in items { context.delete(item) }
        try write(context, commit)
    }

    /// Holt eine gelöschte Messung zurück.
    @discardableResult
    static func restore(_ backup: ReadingBackup, in context: ModelContext, commit: Commit = ReadingStore.commit) throws -> Reading {
        let reading = backup.reading()
        context.insert(reading)
        try write(context, commit)
        return reading
    }

    /// Entfernt eine weitere Person mit allen ihren Messungen. Klappt das Löschen nicht, bleibt auch die Person.
    static func remove(_ person: Person, people: People, notes: VeryHighNotes, in context: ModelContext,
                       commit: Commit = ReadingStore.commit) throws {
        guard !person.isMain else { return }
        try delete(try all(in: context).filter { $0.person == person.id }, in: context, commit: commit)
        people.remove(person.id)
        notes.forget(person.id)
    }

    /// „Alle Daten löschen“, erster Teil: Messungen, Personen, Ziele, Abzeichen, Schalter, Berichte, Zähler. Danach fehlt nur noch
    /// `eraseStart`, das die Ansicht wechselt.
    static func eraseEverything(people: People, badges: BadgeStore, notes: VeryHighNotes, in context: ModelContext,
                                defaults: UserDefaults = .standard, commit: Commit = ReadingStore.commit) throws {
        try delete(try all(in: context), in: context, commit: commit)
        ShareFiles.clear()
        people.reset()
        badges.reset()
        notes.reset()
        for key in ownKeys(defaults) where !startKeys.contains(where: key.hasPrefix) { defaults.removeObject(forKey: key) }
    }

    /// Zweiter Teil, erst wenn die Einstellungen zu sind: gewählte Sprache und die Antworten vom Anfang.
    static func eraseStart(_ defaults: UserDefaults = .standard) {
        for key in ownKeys(defaults) { defaults.removeObject(forKey: key) }
    }

    /// Alles, was diese App und ihr Kern in den Einstellungen ablegen.
    static func ownKeys(_ defaults: UserDefaults) -> [String] {
        defaults.dictionaryRepresentation().keys.filter { key in
            key == LookVariant.storageKey || ["pulsbuch.", "pb.", "core."].contains(where: key.hasPrefix)
        }
    }

    /// Diese wechseln sofort die Sprache oder die Seite, oder die App fragte beim Schließen der Einstellungen nach einer Bewertung.
    private static let startKeys = [LanguageChoice.storageKey, "core.stage", "core.onboarding.", "core.positiveMoments", "core.reviewAskedVersion"]

    /// Alle Personen mit ihren Messungen für die Tabelle, auch solche ohne Messung.
    static func exportGroups(_ people: [Person], readings: [Reading]) -> [Insights.ExportGroup] {
        people.map { person in
            Insights.ExportGroup(name: person.title, readings: readings.filter { $0.person == person.id }.map(\.value))
        }
    }

    private static func all(in context: ModelContext) throws -> [Reading] { try context.fetch(FetchDescriptor<Reading>()) }

    private static func write(_ context: ModelContext, _ commit: Commit) throws {
        do {
            try commit(context)
        } catch {
            context.rollback()
            throw error
        }
    }
}
