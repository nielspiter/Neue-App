import SwiftUI

extension View {
    /// „Nicht gesichert“: Zuhause, Einstellungen oder Tagebuch ließen sich nicht auf das iPhone schreiben. `offen` ist falsch, solange ein Blatt
    /// darüber liegt; dann sagt es das Blatt.
    @MainActor
    func sichernHinweis(_ daten: AppDaten, offen: Bool = true) -> some View {
        alert(T("save.failed.title"), isPresented: Binding(get: { offen && daten.sichernGescheitert },
                                                           set: { if !$0 { daten.sichernGescheitert = false } })) {
            Button(role: .cancel) {} label: { Text(verbatim: "OK") }
        } message: {
            Text(T("save.failed.text"))
        }
    }
}
