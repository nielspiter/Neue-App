import SwiftData

extension ModelContext {
    /// Löscht alle Einträge einer Art einzeln. `delete(model:)` löscht an den offenen Seiten vorbei:
    /// Sie halten den Eintrag dann noch, und das Lesen seiner ausgelagerten Fotos beendet die App.
    func deleteEach<Model: PersistentModel>(_ type: Model.Type) throws {
        for entry in try fetch(FetchDescriptor<Model>()) { delete(entry) }
    }
}
