import Foundation
import SwiftData

/// Das eine Angebot von selbst: nach dem ersten eigenen Ergebnis. Der Merker ist derselbe wie im Kern, es kommt also nie ein zweites.
enum FirstOffer {
    static let key = "core.firstOfferShown"

    /// `true` = jetzt die Bezahlseite zeigen. Merkt sich das gleich.
    static func take(hasResult: Bool, hasAccess: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard hasResult, !hasAccess, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
    }
}

/// Neues sichern: Schlägt es fehl (zum Beispiel, weil der Speicher voll ist), kommt der Eintrag wieder heraus, und die Seite bleibt mit
/// einer Meldung offen, statt so zu tun, als wäre alles gesichert.
@MainActor
enum Keep {
    /// Ein Beispiel gehört nicht zum eigenen Foto und lässt sich nie sichern.
    static func canSave(isDemo: Bool) -> Bool { !isDemo }

    /// Wird das Ergebnis ohne Wahl geschlossen, kommt der Fund ins Herbar. Nicht doppelt, nie das Beispiel, und nach einer
    /// Fehlmeldung beim Sichern nicht noch einmal: Dann schließt das zweite Tippen.
    static func keepsOnClose(isDemo: Bool, isSaved: Bool, hasFailed: Bool) -> Bool { canSave(isDemo: isDemo) && !isSaved && !hasFailed }

    /// „Neu aufnehmen“ ohne freie Auswertung schließt das Ergebnis und zeigt die Bezahlseite: Dann gilt dasselbe wie beim Schließen.
    static func keepsOnRetake(isDemo: Bool, isSaved: Bool, hasFailed: Bool, canScan: Bool) -> Bool {
        !canScan && keepsOnClose(isDemo: isDemo, isSaved: isSaved, hasFailed: hasFailed)
    }

    /// Eine Diagnose wird nicht von selbst gesichert. Vor dem Verwerfen fragt die App, außer beim Beispiel oder nach dem Sichern.
    static func asksBeforeDiscard(isDemo: Bool, isSaved: Bool) -> Bool { canSave(isDemo: isDemo) && !isSaved }

    static func insert<Model: PersistentModel>(_ item: Model, context: ModelContext,
                                               save: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        context.insert(item)
        do {
            try save(context)
            return true
        } catch {
            context.delete(item)
            return false
        }
    }
}
