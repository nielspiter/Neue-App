import Foundation

/// Paket WW-0113 (Soll Fassung 3, Kaskade „Preise bewegen“: „14 Tage ohne Anfrage. Um 10 % senken?“, nur mit
/// `NewSurface.isOn`): Liegen mindestens zwei Teile lange online, schlägt der Stapel von selbst „Preise anpassen“ vor.
/// Ein Tipp öffnet das Blatt mit den Ladenhütern vorausgewählt (`BulkPriceSheet`); nichts ändert sich ohne Bestätigung.
/// „Nicht jetzt“ blendet den Vorschlag für 14 Tage aus. Nur lokal. Reine Regeln, damit Tests sie prüfen.
enum BulkSuggest {
    static let dismissedKey = "wiederwert.bulkSuggest.dismissedAt"
    /// Ab so vielen Ladenhütern lohnt der Sammel-Vorschlag (einer allein hat seinen eigenen Hinweis).
    static let minimum = 2
    /// So lange bleibt „Nicht jetzt“ gültig.
    static let pause: TimeInterval = 14 * 86_400

    static func shows(staleCount: Int, surfaceOn: Bool, showPrice: Bool, dismissedAt: Date?, now: Date) -> Bool {
        guard surfaceOn, showPrice, staleCount >= minimum else { return false }
        guard let dismissedAt else { return true }
        return now.timeIntervalSince(dismissedAt) >= pause
    }

    static func dismissedAt(defaults: UserDefaults = .standard) -> Date? {
        defaults.object(forKey: dismissedKey) as? Date
    }

    static func dismiss(now: Date, defaults: UserDefaults = .standard) {
        defaults.set(now, forKey: dismissedKey)
    }
}
