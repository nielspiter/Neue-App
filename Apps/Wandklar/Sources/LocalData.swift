import Foundation
import SwiftData
import PhotoCore

/// Alles, was Murento auf dem iPhone ablegt, an einer Stelle: damit „Alle Daten löschen“ wirklich alles löscht.
@MainActor
enum LocalData {
    /// Vorsatz aller eigenen Einstellungen (Lüftungsplan, Absender der Mängelanzeige, Sprache, Bereiche).
    nonisolated static let prefix = "wandklar."

    static func deleteAll(context: ModelContext, badges: BadgeStore, reminders: ReminderCenter, defaults: UserDefaults = .standard) {
        let ids: [UUID]
        do {
            let spots = try context.fetch(FetchDescriptor<Spot>())
            let checks = try context.fetch(FetchDescriptor<SpotCheck>()), readings = try context.fetch(FetchDescriptor<ClimateReading>())
            ids = spots.map(\.id)
            for spot in spots { context.delete(spot) }
            for check in checks { context.delete(check) }
            for reading in readings { context.delete(reading) }
        } catch {
            // Nicht lesbar heißt nicht gelöscht: Alles bleibt stehen, und die App sagt es.
            SaveNotice.show()
            return
        }
        // Ging das Löschen nicht, bleibt alles stehen, und die App sagt es.
        guard context.keep() else { return }
        reminders.cancelAll(spots: ids)
        UndoCenter.shared.clear()
        badges.reset()
        let hadLanguage = AppLanguage.selected(defaults: defaults) != nil
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(prefix) { defaults.removeObject(forKey: key) }
        defaults.removeObject(forKey: LookVariant.storageKey)
        if hadLanguage { defaults.removeObject(forKey: "AppleLanguages") }
        if defaults === UserDefaults.standard { AppLanguage.applyToCore() }
        DefectPDF.removeFiles()
        KeptDraft.remove()
    }
}
