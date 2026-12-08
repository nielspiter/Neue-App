import Foundation
import PhotoCore

/// Paket WW-0097 (Nachtrag WW-0079, Niels' Video 03:34–04:17; nur mit `NewSurface.isOn`): Preis-Vorliebe aus der
/// Einrichtung. Der im Ergebnis vorgewählte Preis (Mitte der groben Orientierung) wird danach etwas gesenkt oder erhöht.
/// Nur lokal (UserDefaults), Standard „Mitte der Orientierung“. Eine Wahl für alle Börsen; je Börse getrennt später.
enum PricePreference: String, CaseIterable, Identifiable {
    case lower, same, higher

    static let key = "wiederwert.boerse.pricePref"

    var id: String { rawValue }
    var label: String { T("pricePref.\(rawValue)") }

    /// Faktor auf die Mitte der Orientierung.
    var factor: Double {
        switch self {
        case .lower: return 0.9
        case .same: return 1
        case .higher: return 1.1
        }
    }

    static func load(defaults: UserDefaults = .standard) -> PricePreference {
        PricePreference(rawValue: defaults.string(forKey: key) ?? "") ?? .same
    }

    /// Angewendet auf einen Betrag, freundlich gerundet (wie der Ladenhüter-Vorschlag), nie unter 1.
    func applied(to price: Double) -> Double {
        guard price > 0 else { return price }
        return self == .same ? price : max(Money.roundedToFriendly(price * factor), 1)
    }
}
