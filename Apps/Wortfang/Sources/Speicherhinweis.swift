import UIKit

/// „Nicht gesichert“ und „Lernstand nicht lesbar“. Liegt über allem, was gerade offen ist: Ein Hinweis am Hauptbereich erscheint nicht,
/// solange dort ein Blatt oder die Kamera offen ist oder sich gerade schließt.
@MainActor
enum Speicherhinweis {
    private static var wartet = false

    static func zeigen(_ store: WortSpeicher) {
        guard !wartet else { return }
        wartet = true
        Task { @MainActor in
            // Warten, bis sich nichts mehr öffnet oder schließt. Hat das Sichern inzwischen geklappt, gibt es nichts mehr zu sagen.
            while store.speicherfehler || store.beschaedigt {
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard store.speicherfehler || store.beschaedigt else { break }
                guard UIApplication.shared.applicationState == .active, let oben = oberste() else { continue }
                let fehler = store.speicherfehler
                let hinweis = UIAlertController(title: T(fehler ? "store.failed.title" : "store.damaged.title"),
                                                message: T(fehler ? "store.failed.body" : "store.damaged.body"), preferredStyle: .alert)
                hinweis.addAction(UIAlertAction(title: T("common.close"), style: .cancel) { _ in
                    wartet = false
                    store.hinweisGelesen()
                })
                oben.present(hinweis, animated: true)
                return
            }
            wartet = false
        }
    }

    /// Oberste ruhende Seite; `nil`, solange gerade etwas wechselt oder ein anderer Hinweis offen ist.
    private static func oberste() -> UIViewController? {
        let szenen = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let fenster = szenen.flatMap(\.windows).filter { $0.windowLevel == .normal && !$0.isHidden }
        guard var oben = (fenster.first(where: \.isKeyWindow) ?? fenster.first)?.rootViewController else { return nil }
        while let naechste = oben.presentedViewController {
            guard !naechste.isBeingDismissed, !naechste.isBeingPresented, !(naechste is UIAlertController) else { return nil }
            oben = naechste
        }
        return oben
    }
}
