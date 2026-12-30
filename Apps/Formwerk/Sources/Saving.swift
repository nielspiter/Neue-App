import SwiftData
import SwiftUI
import Observation

/// Etwas ließ sich nicht sichern (meist ist der Speicher voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells`: Blätter über `RootView` sagen es selbst und bleiben mit dem Getippten offen.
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
}

private struct SaveNoticeAlert: ViewModifier {
    @Bindable var notice: SaveNotice

    func body(content: Content) -> some View { content.saveAlert($notice.isShown) }
}

extension View {
    /// Für `RootView`: meldet, was irgendwo darunter nicht gesichert werden konnte.
    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }

    /// „Speichern hat nicht geklappt“.
    @MainActor
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed"), isPresented: isShown) { Button(T("common.ok"), role: .cancel) {} }
    }
}
