import SwiftData
import UIKit
import PhotoCore

/// Sichern der Sammlung, das nie still scheitert (Speicher voll, iPhone gesperrt). Die Meldung kommt über jeder offenen Seite.
@MainActor
enum SaveTrouble {
    /// Nur für Tests austauschbar.
    typealias Save = (ModelContext) throws -> Void
    nonisolated static let standard: Save = { try $0.save() }

    /// Sichert eine Änderung. Geht das nicht, bleibt sie stehen und lässt sich aus der Meldung heraus noch einmal sichern.
    @discardableResult
    static func save(_ context: ModelContext, save: @escaping Save = SaveTrouble.standard) -> Bool {
        do {
            try save(context)
            return true
        } catch {
            tell { SaveTrouble.save(context, save: save) }
            return false
        }
    }

    /// Legt ein neues Stück ab. Geht das nicht, liegt es auch nicht scheinbar in der Sammlung.
    static func insert<Piece: PersistentModel>(_ piece: Piece, into context: ModelContext, save: Save = SaveTrouble.standard) -> Bool {
        context.insert(piece)
        do {
            try save(context)
            return true
        } catch {
            context.delete(piece)
            tell()
            return false
        }
    }

    /// Entfernt Stücke. Geht das nicht, bleiben sie, wie sie waren.
    static func delete<Piece: PersistentModel>(_ pieces: [Piece], from context: ModelContext, save: Save = SaveTrouble.standard) -> Bool {
        do {
            // Erst offene Änderungen sichern, damit `rollback` nur das Entfernen zurücknimmt.
            try save(context)
        } catch {
            tell()
            return false
        }
        do {
            for piece in pieces { context.delete(piece) }
            try save(context)
            return true
        } catch {
            context.rollback()
            tell()
            return false
        }
    }

    // MARK: Meldung

    private static weak var shown: UIAlertController?

    /// Wartet, bis ein gerade schließendes Blatt weg ist; sonst verschluckt iOS die Meldung.
    static func tell(retry: (() -> Void)? = nil) {
        Task { @MainActor in
            for _ in 0..<12 {
                try? await Task.sleep(nanoseconds: 300_000_000)
                if shown?.presentingViewController != nil { return }
                guard let page = topPage() else { continue }
                let alert = UIAlertController(title: T("save.failed.title"), message: T("save.failed.body"), preferredStyle: .alert)
                if let retry { alert.addAction(UIAlertAction(title: coreText("common.retry"), style: .default) { _ in retry() }) }
                alert.addAction(UIAlertAction(title: coreText(retry == nil ? "common.ok" : "common.close"), style: .cancel))
                shown = alert
                page.present(alert, animated: true)
                return
            }
        }
    }

    /// Die oberste Seite; `nil`, solange eine kommt oder geht.
    private static func topPage() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        guard var page = windows.first(where: \.isKeyWindow)?.rootViewController else { return nil }
        while let next = page.presentedViewController {
            if next.isBeingDismissed || next.isBeingPresented { return nil }
            page = next
        }
        return page
    }
}
