import SwiftUI
import SwiftData
import PhotoCore

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells`: Blätter, die über `RootView` liegen, sagen es selbst (`saveAlert`) und bleiben mit dem Getippten offen.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            if tells { SaveNotice.shared.isShown = true }
            return false
        }
    }

    /// „Alle Daten löschen“: Teller, Einnahmen und Einkaufsliste. `false`: nicht gelöscht, alles ist noch da.
    @MainActor
    func deleteEverything(by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        keep { context in
            try context.deleteEach(Plate.self)
            try context.deleteEach(SupplementLog.self)
            try context.deleteEach(ShoppingItem.self)
            if let write { try write(context) } else { try context.save() }
        }
    }
}

private struct SaveNoticeAlert: ViewModifier {
    @Bindable var notice: SaveNotice

    func body(content: Content) -> some View { content.saveAlert($notice.isShown) }
}

extension View {
    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }

    /// „Nicht gesichert“ mit dem, was zu tun ist.
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }
}
