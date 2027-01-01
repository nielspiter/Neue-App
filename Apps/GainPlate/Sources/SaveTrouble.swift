import SwiftData
import UIKit
import PhotoCore

/// Sichern, das nie still scheitert (Speicher voll, iPhone gesperrt). Für alle Schreibwege, die keine eigene Karte
/// „Konnte nicht gespeichert werden“ haben (`Z2SaveGuard`). Geht es nicht, bleiben die Änderungen im Arbeitsspeicher
/// stehen, und die Meldung mit „Nochmal“ kommt über jeder offenen Seite. Wie `EntryService` bewusst ohne `@MainActor`;
/// aufgerufen wird nur vom Haupt-Thread.
enum SaveTrouble {
    /// Ablage, deren letztes Sichern nicht ging.
    private static var unsaved: ModelContext?
    /// Aufräumen, das warten muss, bis die Änderung dazu wirklich gesichert ist.
    private static var waiting: [() -> Void] = []

    /// `write` ist nur für Tests austauschbar.
    @discardableResult
    static func save(_ context: ModelContext, write: @escaping (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        do {
            try write(context)
        } catch {
            unsaved = context
            tell { SaveTrouble.save(context, write: write) }
            return false
        }
        if unsaved === context {
            unsaved = nil
            let actions: [() -> Void] = waiting
            waiting = []
            actions.forEach { $0() }
        }
        return true
    }

    /// Erst neu sichern, dann Altes löschen: `action` läuft sofort oder, solange ein Sichern offen ist, erst nach dem nächsten,
    /// das klappt. Wird die App vorher beendet, bleibt das Alte liegen.
    static func whenSaved(_ action: @escaping () -> Void) {
        if unsaved?.hasChanges == true { waiting.append(action) } else { action() }
    }

    /// Meldung, mit `retry` auch „Nochmal“. `bodyKey`: wenn nur ein Teil fehlt, zum Beispiel das Foto zur Wiegung.
    static func tell(bodyKey: String = Z2SaveGuard.bodyKey, retry: (() -> Void)? = nil) {
        Task { @MainActor in await SaveTroubleAlert.present(bodyKey: bodyKey, retry: retry) }
    }
}

@MainActor
private enum SaveTroubleAlert {
    private static weak var shown: UIAlertController?

    /// Wartet, bis ein gerade schließendes Blatt weg ist; sonst verschluckt iOS die Meldung.
    static func present(bodyKey: String, retry: (() -> Void)?) async {
        for _ in 0..<12 {
            try? await Task.sleep(nanoseconds: 300_000_000)
            if shown?.presentingViewController != nil { return }
            guard let page = topPage() else { continue }
            let alert = UIAlertController(title: T(Z2SaveGuard.titleKey), message: T(bodyKey), preferredStyle: .alert)
            if let retry { alert.addAction(UIAlertAction(title: T(Z2SaveGuard.retryKey), style: .default) { _ in retry() }) }
            alert.addAction(UIAlertAction(title: T("common.close"), style: .cancel))
            shown = alert
            page.present(alert, animated: true)
            return
        }
    }

    /// Die oberste Seite; `nil`, solange eine kommt oder geht.
    private static func topPage() -> UIViewController? {
        let windows: [UIWindow] = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        guard var page = windows.first(where: \.isKeyWindow)?.rootViewController else { return nil }
        while let next = page.presentedViewController {
            if next.isBeingDismissed || next.isBeingPresented { return nil }
            page = next
        }
        return page
    }
}
