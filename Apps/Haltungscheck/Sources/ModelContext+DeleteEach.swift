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

    /// „Alle Daten löschen“: Trainings, Routinen, eigene Übungen, Körpermaße und Technik-Aufnahmen. Ganz oder gar nicht;
    /// `false`: Es ging nicht, alles ist noch da. `saving` ist nur für Tests austauschbar.
    func deleteEverything(saving: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        do {
            try deleteEach(TechniqueCheck.self)
            try deleteEach(DrillLog.self)
            try deleteEach(Workout.self)
            try deleteEach(Routine.self)
            try deleteEach(CustomLift.self)
            try deleteEach(BodyMeasure.self)
            try saving(self)
            return true
        } catch {
            rollback()
            return false
        }
    }
}

/// Meldung, dass „Alle Daten löschen“ nicht ging. Sie steht an der Wurzel, weil der Kern die Einstellungen gleich danach schließt.
@MainActor
@Observable
final class DeleteFailure {
    static let shared = DeleteFailure()
    var isShown = false

    /// Der Kern beginnt nach dem Löschen den Fragebogen. Ist noch alles da, geht es zurück in die App.
    func report() {
        Task { @MainActor in
            UserDefaults.standard.set(2, forKey: SetfolioRoot.stageKey)
            try? await Task.sleep(nanoseconds: 600_000_000)
            isShown = true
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
