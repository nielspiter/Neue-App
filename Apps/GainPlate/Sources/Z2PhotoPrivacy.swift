import Foundation

/// GP-0061 (D231, Inventar Nr. 79): kurze Seite vor dem ersten Fortschrittsfoto – wo die Fotos liegen, wer sie sieht,
/// wie man sie löscht. Nur Stufe 2 der neuen Oberfläche; Stufe 1 und alte Oberfläche fügen Fotos weiter direkt hinzu.
/// Jede Aussage der Seite ist am Code belegt (Belegtabelle im PR zu GP-0061).
enum Z2PhotoPrivacy {
    /// Merker: Seite einmal mit „Foto auswählen“ bestätigt. Schließen ohne Bestätigen zeigt sie beim nächsten Versuch
    /// noch einmal (wie die Foto-Kurzanleitung D54), solange es noch kein Fortschrittsfoto gibt.
    static let seenKey = "z2.photoPrivacySeen"

    /// Stufe 2 der neuen Oberfläche, nur über `NewSurface.isOn` und `SurfaceStyle.isStage2` (nie den Schlüssel roh).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Seite vor dem Hinzufügen zeigen? Nur Stufe 2, nur solange es noch kein Fortschrittsfoto gibt und nur, bis sie
    /// einmal bestätigt wurde.
    static func shows(photoCount: Int, defaults: UserDefaults = .standard) -> Bool {
        isStage2(defaults: defaults) && photoCount == 0 && !defaults.bool(forKey: seenKey)
    }

    /// Merker, die „Alle Daten löschen“ zurücksetzt (`AppDataScreen.deleteAllData`): danach kommt die Seite wieder.
    static let deleteAllKeys: [String] = [seenKey]

    /// Satz unter der Fotokarte: Stufe 2 mit Löschweg im Profil, sonst der bisherige Satz.
    static func caption(defaults: UserDefaults = .standard) -> String {
        isStage2(defaults: defaults) ? T("photos.private.s2") : T("photos.private")
    }

    /// „Foto auswählen“ auf der Seite: danach erscheint sie nicht wieder.
    static func markSeen(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: seenKey)
    }

    /// Abschnitte der Seite, schon übersetzt: Überschrift und Text (DE + EN in Localizable.strings neben `photos.private`).
    static var sections: [(title: String, text: String)] {
        [(title: T("photos.privacyPage.where.title"), text: T("photos.privacyPage.where.text")),
         (title: T("photos.privacyPage.who.title"), text: T("photos.privacyPage.who.text")),
         (title: T("photos.privacyPage.delete.title"), text: T("photos.privacyPage.delete.text"))]
    }

    /// Alle Schlüssel der Seite (für den Test „DE und EN vorhanden“).
    static let textKeys: [String] = [
        "photos.privacyPage.title",
        "photos.privacyPage.where.title", "photos.privacyPage.where.text",
        "photos.privacyPage.who.title", "photos.privacyPage.who.text",
        "photos.privacyPage.delete.title", "photos.privacyPage.delete.text",
        "photos.privacyPage.continue"
    ]
}

extension ScreenshotSupport {
    /// GP-0061: `-shotPhotoPrivacy YES` öffnet die Seite auf „Fortschritt“ (nur Bildpaar, nur Stufe 2 der neuen
    /// Oberfläche; in Stufe 1 bleibt die Karte wie bisher).
    static var showsPhotoPrivacy: Bool { UserDefaults.standard.bool(forKey: "shotPhotoPrivacy") }
}
