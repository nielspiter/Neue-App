import Foundation
import Observation
import SwiftData

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot bleibt, bis es jemand nutzt, schließt oder den Reiter
/// wechselt; es läuft nicht von selbst ab. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    struct Offer: Identifiable {
        let id = UUID()
        let text: String
        let restore: @MainActor () throws -> Void
    }

    private(set) var offer: Offer?
    /// Das Zurückholen hat nicht geklappt. Das Angebot bleibt stehen.
    private(set) var hasFailed = false

    func propose(_ text: String, restore: @escaping @MainActor () throws -> Void) {
        offer = Offer(text: text, restore: restore)
        hasFailed = false
    }

    func undo() {
        guard let current = offer else { return }
        do {
            try current.restore()
            clear()
        } catch {
            hasFailed = true
        }
    }

    func clear() {
        offer = nil
        hasFailed = false
    }
}

/// Löschen hat nicht geklappt, und die Seite dazu ist schon zu. `RootView` sagt es, sobald sie wieder zu sehen ist.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

/// Alles, was einen gelöschten Tagebuch-Eintrag ausmachte.
struct EntryBackup {
    let createdAt: Date
    let zoneID: String?
    let mood: Int
    let text: String
    let photo: Data?
    let keywords: [String]
    let reflection: String
    let transitKeys: [String]
    let fits: Bool?

    init(_ entry: DiaryEntry) {
        createdAt = entry.createdAt
        zoneID = entry.zoneID
        mood = entry.mood
        text = entry.text
        photo = entry.photo
        keywords = entry.keywords
        reflection = entry.reflection
        transitKeys = entry.transitKeys
        fits = entry.fits
    }

    @MainActor func restore(context: ModelContext) throws {
        let entry = DiaryEntry(createdAt: createdAt, zoneID: zoneID, mood: mood, text: text, photo: photo, keywords: keywords,
                               reflection: reflection, transitKeys: transitKeys)
        entry.fits = fits
        context.insert(entry)
        do { try context.save() } catch {
            context.delete(entry)
            throw error
        }
    }
}

/// Eine gelöschte Person zum Vergleich. Mit demselben Anlegedatum steht sie wieder an ihrem alten Platz.
struct CompanionBackup {
    let name: String
    let birthJSON: Data
    let createdAt: Date

    init(_ person: Companion) {
        name = person.name
        birthJSON = person.birthJSON
        createdAt = person.createdAt
    }

    @MainActor func restore(context: ModelContext) throws {
        let person = Companion(name: name, birth: .demo, createdAt: createdAt)
        person.birthJSON = birthJSON
        context.insert(person)
        do { try context.save() } catch {
            context.delete(person)
            throw error
        }
    }
}

extension Companion {
    /// Löschen; klappt das Sichern nicht, ist die Person noch da.
    @MainActor func delete(context: ModelContext) throws {
        context.delete(self)
        do { try context.save() } catch {
            context.rollback()
            throw error
        }
    }
}
