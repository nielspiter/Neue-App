import SwiftData
import SwiftUI
import Observation

/// Etwas ließ sich nicht sichern (meist ist der Speicher voll). `RootView` sagt es.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Sichern. Geht es nicht, steht alles wieder wie davor: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells`: Seiten, die über `RootView` liegen, sagen es selbst (`saveAlert`).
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
    /// Für `RootView`: meldet, was darunter nicht gesichert werden konnte.
    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }

    /// „Nicht gesichert“ mit dem, was zu tun ist.
    @MainActor
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }
}
