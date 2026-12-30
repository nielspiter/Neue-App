import SwiftUI
import SwiftData
import Observation

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Sichern, ohne still zu scheitern: Geht es nicht, steht alles wieder wie davor, und Lapio sagt es.
    /// `tells`: Die Auswertung liegt als Blatt über `RootView` und sagt es selbst (`saveAlert`).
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
    /// „Nicht gesichert“ mit dem, was zu tun ist.
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("keep.failed.title"), isPresented: isShown) {
            Button(T("core.common.ok"), role: .cancel) {}
        } message: {
            Text(T("keep.failed.text"))
        }
    }

    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }
}
