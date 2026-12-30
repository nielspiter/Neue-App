import SwiftData
import SwiftUI

extension ModelContext {
    /// Löscht alle Einträge einer Art einzeln. `delete(model:)` löscht an den offenen Seiten vorbei:
    /// Sie halten den Eintrag dann noch, und das Lesen seiner ausgelagerten Fotos beendet die App.
    func deleteEach<Model: PersistentModel>(_ type: Model.Type) throws {
        for entry in try fetch(FetchDescriptor<Model>()) { delete(entry) }
    }

    /// Sichert. Geht das nicht (Speicher voll), bleibt alles, wie es war. Antwort: ob es geklappt hat.
    func saveOrRestore() -> Bool {
        do {
            try save()
            return true
        } catch {
            rollback()
            return false
        }
    }
}

extension View {
    /// „Nicht gespeichert“ mit dem, was zu tun ist. Eingaben auf der Seite bleiben stehen.
    func saveFailedAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("edit.failed.msg"))
        }
    }
}
