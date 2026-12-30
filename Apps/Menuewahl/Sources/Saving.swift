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

extension View {
    /// „Nicht gesichert“ mit dem, was zu tun ist.
    func saveAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }
}
