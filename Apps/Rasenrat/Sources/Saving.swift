import SwiftUI
import SwiftData
import PhotoCore

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). Die Seite, die gerade oben liegt, sagt es.
@MainActor
@Observable
final class SaveNotice {
    static let shared = SaveNotice()
    var isShown = false
    /// Das Ergebnis nach dem Foto liegt über allem und sagt es dann selbst.
    var isCovered = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `tells: false`: Blätter mit eigenen Eingaben sagen es selbst (`saveAlert`) und bleiben mit dem Getippten offen.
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
    let isCover: Bool

    func body(content: Content) -> some View {
        let notice = SaveNotice.shared
        let isShown = Binding(get: { notice.isShown && notice.isCovered == isCover }, set: { notice.isShown = $0 })
        content
            .saveAlert(isShown)
            .onAppear { if isCover { notice.isCovered = true } }
            .onDisappear { if isCover { notice.isCovered = false } }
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

    /// `isCover`: für das Ergebnis, das über den Bereichen liegt.
    func tellsWhenNotSaved(isCover: Bool = false) -> some View { modifier(SaveNoticeAlert(isCover: isCover)) }
}
