import Foundation
import SwiftData

/// Neues sichern: Schlägt es fehl (zum Beispiel, weil der Speicher voll ist), kommt der Eintrag wieder heraus, und die Seite bleibt mit
/// einer Meldung offen, statt so zu tun, als wäre alles gesichert.
@MainActor
enum Keep {
    /// Ein Beispiel gehört nicht zum eigenen Foto und lässt sich nie sichern.
    static func canSave(isDemo: Bool) -> Bool { !isDemo }

    static func insert<Model: PersistentModel>(_ item: Model, context: ModelContext,
                                               save: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        context.insert(item)
        do {
            try save(context)
            return true
        } catch {
            context.delete(item)
            return false
        }
    }
}
