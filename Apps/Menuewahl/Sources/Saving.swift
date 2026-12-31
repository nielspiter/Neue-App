import SwiftData
import SwiftUI
import PhotoCore

extension ModelContext {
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

/// Löschen hat nicht geklappt, und die Seite dazu ist schon zu. `RootView` sagt es.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
}

extension ModelContext {
    /// Löscht und sichert. Geht es nicht, ist alles noch da, und die App sagt es. `write` nur für Tests.
    @MainActor
    @discardableResult
    func remove(by write: ((ModelContext) throws -> Void)? = nil, _ change: (ModelContext) throws -> Void) -> Bool {
        do {
            try change(self)
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            SaveNotice.shared.isShown = true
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
