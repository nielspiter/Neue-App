import Foundation

/// Paket WW-0094 (Soll Fassung 3, Kaskade „ab dem 3. Inserat“, nur mit `NewSurface.isOn`): „Deine Handschrift“.
/// Ein fester Satz am Ende jedes Inseratstexts (z. B. „Tierfreier Nichtraucherhaushalt.“). Vorher gilt keiner; Wiederwert
/// fragt einmal, wenn drei Teile übergeben sind, und nie vor jedem Artikel. Änderbar im Profil. Bleibt in der App auf dem
/// Gerät und geht nicht zur KI-Auswertung; er steht nur im Text, den der Verkäufer selbst weitergibt.
enum ListingSignature {
    static let key = "wiederwert.signature"
    static let askedKey = "wiederwert.signature.asked"
    /// Höchstens so viele Zeichen: ein Satz, kein zweiter Inseratstext.
    static let maxLength = 120
    /// Ab so vielen übergebenen Teilen fragt Wiederwert einmal.
    static let askAfter = 3

    static func current(defaults: UserDefaults = .standard) -> String {
        clean(defaults.string(forKey: key) ?? "")
    }

    static func save(_ text: String, defaults: UserDefaults = .standard) {
        defaults.set(clean(text), forKey: key)
        defaults.set(true, forKey: askedKey)
    }

    /// „Kein Satz“: nicht wieder fragen.
    static func decline(defaults: UserDefaults = .standard) { defaults.set(true, forKey: askedKey) }

    static func reset(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key)
        defaults.removeObject(forKey: askedKey)
    }

    /// Eine Zeile, ohne doppelte Leerzeichen, gekürzt auf `maxLength`.
    /// WW-0130: Während des Tippens: nur Länge begrenzen und Zeilenumbrüche zu Leerzeichen, Leerzeichen bleiben stehen.
    static func typing(_ text: String) -> String {
        String(text.replacingOccurrences(of: "\n", with: " ").prefix(maxLength))
    }

    static func clean(_ text: String) -> String {
        let one = text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        return String(one.prefix(maxLength))
    }

    /// Wie viele Teile schon übergeben (Inserat kopiert oder geteilt) oder weiter sind.
    static func handedOverCount(_ items: [ClosetItem]) -> Int {
        items.filter { $0.listingReadyAt != nil || $0.stage >= .listed }.count
    }

    /// Einmal fragen: neue Oberfläche, noch nicht gefragt, kein Satz gespeichert, mindestens drei Teile übergeben.
    static func shouldAsk(handedOver: Int, surfaceOn: Bool, defaults: UserDefaults = .standard) -> Bool {
        surfaceOn && !defaults.bool(forKey: askedKey) && current(defaults: defaults).isEmpty && handedOver >= askAfter
    }

    /// Satz als letzter Absatz; steht er schon im Text, nichts doppelt.
    static func appended(to text: String, signature: String) -> String {
        let sentence = clean(signature)
        guard !sentence.isEmpty, !text.contains(sentence) else { return text }
        return text.isEmpty ? sentence : text + "\n\n" + sentence
    }
}
