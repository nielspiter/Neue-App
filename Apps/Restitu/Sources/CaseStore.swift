import SwiftData

/// Sichert, was jemand ausdrücklich anlegt, löscht oder einspielt, und sagt, ob es ging. `false` heißt immer: Der Stand ist wie davor.
@MainActor
enum CaseStore {
    typealias Save = (ModelContext) throws -> Void

    static func add(_ cases: [CaseFile], to context: ModelContext, saving: Save = { try $0.save() }) -> Bool {
        for c in cases { context.insert(c) }
        do {
            try saving(context)
            return true
        } catch {
            // Nur die neuen wieder weg: Ein Zurückrollen nähme auch andere noch offene Änderungen mit.
            for c in cases { context.delete(c) }
            return false
        }
    }

    static func remove(_ cases: [CaseFile], from context: ModelContext, saving: Save = { try $0.save() }) -> Bool {
        do {
            // Erst sichern, was noch offen ist: Das Zurückrollen nähme es sonst mit.
            try saving(context)
        } catch {
            return false
        }
        for c in cases { context.delete(c) }
        do {
            try saving(context)
            return true
        } catch {
            context.rollback()
            return false
        }
    }
}
