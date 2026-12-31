import Foundation
import Observation
import SwiftData
import UIKit
import PhotoCore

/// Nach dem Löschen steht „Zurücknehmen“ da, statt vorher zu fragen. Das Angebot läuft nicht von selbst ab: Es bleibt, bis man es nutzt,
/// schließt oder an anderer Stelle weitermacht. Nur im Arbeitsspeicher.
@MainActor @Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was gerade weg ist: „Hellblaues Hemd entfernt.“
        let text: String
        let restore: Wardrobe.Restore
    }

    private(set) var offer: Offer?
    /// Wie oft schon etwas zurückgeholt wurde. Listen, die ihren Stand selbst halten, lesen danach neu.
    private(set) var restored = 0
    @ObservationIgnored private var announced: UUID?

    func propose(_ text: String, restore: @escaping Wardrobe.Restore) { offer = Offer(text: text, restore: restore) }

    /// Klappt es nicht, bleibt das Angebot stehen; die Meldung dazu kommt vom Speichern.
    func undo() {
        guard let current = offer, current.restore() else { return }
        offer = nil
        restored += 1
    }

    func clear() { offer = nil }

    /// Steht die Zeile auf zwei Seiten übereinander, sagt VoiceOver sie nur einmal.
    func shouldAnnounce(_ id: UUID) -> Bool {
        defer { announced = id }
        return announced != id
    }
}

extension ModelContext {
    /// Der eine Weg zu speichern. Geht es nicht (meist ist das iPhone voll), steht alles wieder wie davor, und die App sagt es.
    /// Gibt zurück, ob wirklich gespeichert ist.
    /// `keepsEdits`: für Getipptes. Es bleibt dann stehen und wird beim nächsten Speichern noch einmal versucht.
    @MainActor
    @discardableResult
    func keep(tells: Bool = true, keepsEdits: Bool = false, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            if !keepsEdits { rollback() }
            if tells { SaveNotice.show(keepsEdits: keepsEdits) }
            return false
        }
    }
}

/// „Nicht gespeichert“ über der Seite, die gerade zu sehen ist, auch über Blättern und Vollbildern.
@MainActor
enum SaveNotice {
    static func show(keepsEdits: Bool = false) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow), var top = window.rootViewController else { return }
        while let next = top.presentedViewController, !next.isBeingDismissed { top = next }
        guard !(top is UIAlertController) else { return }
        let alert = UIAlertController(title: T("save.failed.title"), message: T(keepsEdits ? "save.failed.kept" : "save.failed.body"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: T("common.close"), style: .cancel))
        top.present(alert, animated: true)
    }
}
