import SwiftData
import UIKit

extension ModelContext {
    /// Für Löschungen: ganz oder gar nicht. Lässt sich das Löschen nicht sichern, steht alles wieder wie davor.
    /// `write` gibt es nur für Tests.
    func sichern(_ write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            return false
        }
    }

    /// Für Eingaben und Fotos: Geht es nicht, sagt die App es. Das Eingegebene bleibt stehen und wird beim nächsten Sichern noch einmal
    /// versucht.
    @MainActor @discardableResult
    func sichernOderMelden() -> Bool {
        do {
            try save()
            return true
        } catch {
            Sicherungsfehler.zeigen()
            return false
        }
    }
}

/// Hinweis, dass etwas nicht gesichert oder gelöscht werden konnte. Liegt über allem, was gerade offen ist: Oft schließt sich die Seite
/// oder das Blatt, das ihn auslöst, im selben Augenblick.
@MainActor
enum Sicherungsfehler {
    private static var wartet = false

    static func zeigen() { zeigen(T("save.failed.title"), T("save.failed.body")) }
    static func zeigenNichtGeloescht() { zeigen(T("delete.failed"), nil) }
    /// Aufgenommen oder gewählt, aber es kam kein brauchbares Bild an.
    static func zeigenFotoFehler() { zeigen(T("photo.failed"), nil) }

    private static func zeigen(_ titel: String, _ text: String?) {
        guard !wartet else { return }
        wartet = true
        Task { @MainActor in
            defer { wartet = false }
            // Warten, bis sich nichts mehr öffnet oder schließt und kein anderer Hinweis steht.
            for _ in 0..<120 {
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard UIApplication.shared.applicationState == .active, let oben = oberste() else { continue }
                let hinweis = UIAlertController(title: titel, message: text, preferredStyle: .alert)
                hinweis.addAction(UIAlertAction(title: coreText("common.ok"), style: .cancel))
                oben.present(hinweis, animated: true)
                return
            }
        }
    }

    /// Oberste ruhende Seite; `nil`, solange gerade etwas wechselt oder ein Hinweis offen ist.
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
