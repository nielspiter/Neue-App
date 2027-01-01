import SwiftUI
import SwiftData

extension ModelContext {
    /// Sichert. Geht es nicht (etwa weil der Speicher voll ist), bleibt der alte Stand, und die Antwort ist `false`: Dann muss es jemand sagen.
    @MainActor
    func saveOrRestore() -> Bool {
        do {
            try save()
            return true
        } catch {
            rollback()
            return false
        }
    }

    /// Löscht erst, wenn das Blatt zu ist: Solange es noch gezeichnet wird, liest es den Eintrag – bei einem schon gelöschten stürzt SwiftData ab.
    @MainActor
    func deleteAfterDismiss(_ model: some PersistentModel, focus: MapFocus) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(500))
            // Zweiter Tipp auf „Löschen“: Der Eintrag ist schon weg.
            guard !model.isGone else { return }
            self.delete(model)
            if !self.saveOrRestore() { focus.reportNotSaved() }
        }
    }
}

/// Was in einem Formular steht. Unterscheidet es sich vom Stand beim Öffnen, fragt das Kreuz nach, statt es still wegzuwerfen.
struct HarvestInput: Equatable {
    var species: Species?
    var sex: Sex
    var age: AgeClass
    var weight: String
    var date: Date
    var seat: UUID?
    var hunt: HuntType
    /// Nur gewählter Wind; der von selbst eingetragene ändert sich mit der Zeit und ist keine Eingabe.
    var wind: EntryWind
    var note: String
    /// Größe statt Bild: Das Vergleichen bleibt schnell.
    var photoBytes: Int?
    var place: Coord?
}

struct SightingInput: Equatable {
    var species: Species?
    var count: Int
    var date: Date
    var seat: UUID?
    var note: String
    var place: Coord?
}

struct FacilityInput: Equatable {
    var name: String
    var kind: FacilityKind
    var winds: [WindDir]
    var note: String
    /// `nil`, solange keine Kontrolle eingetragen ist.
    var lastCheck: Date?
    var place: Coord?
}

private struct DropQuestion: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let keep: String
    let onDrop: () -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(title, isPresented: $isPresented, titleVisibility: .visible) {
            Button(T("draw.file.discard"), role: .destructive, action: onDrop)
            Button(keep, role: .cancel) {}
        } message: {
            Text(message)
        }
    }
}

extension View {
    /// Frage vor dem Verwerfen von Eingaben: Zurückholen ließen sie sich nicht.
    func askBeforeDropping(_ isPresented: Binding<Bool>, hasPhoto: Bool = false, onDrop: @escaping () -> Void) -> some View {
        modifier(DropQuestion(isPresented: isPresented, title: T("form.drop.q"), message: T(hasPhoto ? "form.drop.photo" : "form.drop.msg"),
                              keep: T("form.drop.keep"), onDrop: onDrop))
    }

    /// Dieselbe Frage beim Zeichnen einer Grenze.
    func askBeforeDropping(_ isPresented: Binding<Bool>, points: Int, onDrop: @escaping () -> Void) -> some View {
        modifier(DropQuestion(isPresented: isPresented, title: T("draw.drop.q"), message: T("draw.drop.msg", points), keep: T("draw.drop.keep"), onDrop: onDrop))
    }

    /// Das Sichern ist gescheitert, das Formular bleibt offen.
    func formNotSavedAlert(_ isPresented: Binding<Bool>) -> some View {
        alert(T("save.failed"), isPresented: isPresented) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.form"))
        }
    }

    /// Das Sichern außerhalb eines Formulars ist gescheitert, alles ist wie vorher.
    func notSavedAlert(_ isPresented: Binding<Bool>) -> some View {
        alert(T("save.failed"), isPresented: isPresented) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.other"))
        }
    }
}
