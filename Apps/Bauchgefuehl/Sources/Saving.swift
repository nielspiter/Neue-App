import SwiftUI
import SwiftData
import PhotoCore

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). Der Hauptbereich sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
    /// Getipptes steht noch da und wird beim nächsten Sichern wieder versucht.
    var keepsEdits = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells`: Blätter sagen es selbst (`saveAlert`) und bleiben mit dem Getippten offen.
    /// `reverts: false`: Getippter Text bleibt stehen und wird beim nächsten Mal wieder versucht.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, reverts: Bool = true, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            if reverts { rollback() }
            if tells {
                SaveNotice.shared.keepsEdits = !reverts
                SaveNotice.shared.isShown = true
            }
            return false
        }
    }
}

private struct SaveNoticeAlert: ViewModifier {
    @Bindable var notice: SaveNotice

    func body(content: Content) -> some View { content.saveAlert($notice.isShown, keepsEdits: notice.keepsEdits) }
}

extension View {
    /// „Nicht gesichert“ mit dem, was zu tun ist.
    @MainActor
    func saveAlert(_ isShown: Binding<Bool>, keepsEdits: Bool = false) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: {
            Text(keepsEdits ? T("save.failed.kept") : T("save.failed.text"))
        }
    }

    @MainActor
    func tellsWhenNotSaved() -> some View { modifier(SaveNoticeAlert(notice: SaveNotice.shared)) }
}
