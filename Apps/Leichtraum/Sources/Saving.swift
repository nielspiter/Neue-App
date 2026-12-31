import SwiftData
import SwiftUI
import PhotoCore

/// Etwas ließ sich nicht sichern, und die Seite dazu ist schon zu. `LeichtraumApp` sagt es.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Für Löschungen, nach denen die Seite nicht mehr da ist.
    @MainActor
    @discardableResult
    func keepOrTell(by write: (() throws -> Void)? = nil) -> Bool {
        let isKept = keep(by: write)
        if !isKept { SaveNotice.shared.isShown = true }
        return isKept
    }

    /// Sichert und sagt, ob es geklappt hat. Nichts wird zurückgenommen: Die Änderung bleibt stehen, SwiftData versucht es von selbst
    /// wieder, und die Seite sagt, dass noch nicht gesichert ist.
    @discardableResult
    func keep(by write: (() throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write() } else { try save() }
            return true
        } catch {
            return false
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
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }
}
