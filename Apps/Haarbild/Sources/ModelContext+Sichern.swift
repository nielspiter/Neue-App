import SwiftData
import UIKit

extension ModelContext {
    /// Sichert und sagt, ob es geklappt hat. Wenn nicht, steht alles wieder wie davor: Nichts sieht gesichert aus, das es nicht ist.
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

    /// Wie `sichern`, zeigt einen Fehler aber gleich an. `behalten`: für getippte Angaben. Sie bleiben dann stehen und werden beim
    /// nächsten Sichern noch einmal versucht.
    @MainActor @discardableResult
    func sichernOderMelden(behalten: Bool = false) -> Bool {
        if behalten {
            do {
                try save()
                return true
            } catch {
                Sicherungsfehler.zeigen()
                return false
            }
        }
        guard sichern() else {
            Sicherungsfehler.zeigen()
            return false
        }
        return true
    }
}

/// Hinweis, dass etwas nicht gesichert werden konnte. Liegt über allem, was gerade offen ist: Oft schließt sich die Seite oder das
/// Blatt, das ihn auslöst, im selben Augenblick.
@MainActor
enum Sicherungsfehler {
    private static var wartet = false

    static func zeigen(_ text: String? = nil) {
        guard !wartet else { return }
        wartet = true
        Task { @MainActor in
            defer { wartet = false }
            // Warten, bis sich nichts mehr öffnet oder schließt und kein anderer Hinweis steht.
            for _ in 0..<120 {
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard UIApplication.shared.applicationState == .active, let oben = oberste() else { continue }
                let hinweis = UIAlertController(title: text ?? T("save.failed"), message: nil, preferredStyle: .alert)
                hinweis.addAction(UIAlertAction(title: T("common.ok"), style: .cancel))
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
