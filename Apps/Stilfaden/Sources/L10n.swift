import Foundation

/// Sprache der App (Auswahl unter „Ich“: wie das iPhone oder eine von 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum AppLang {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Montag“ / „lundi“).
    static var locale: Locale {
        // „English“ in der App ist britisches Englisch, also auch das Datum: 31/01 statt 01/31.
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current == "en" ? "en_GB" : current)
    }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: current, ofType: "lproj"), let b = Bundle(path: path) { return b }
        return .main
    }
}

/// Eigene Wortlaute der App für Texte des Kerns (Schlüssel „kern.…“ in Localizable.strings), in der gewählten Sprache.
enum KernTexts {
    static func own(language: String = AppLang.current) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil),
              let table = plist as? [String: String] else { return [:] }
        var out: [String: String] = [:]
        for (key, value) in table where key.hasPrefix("kern.") { out[String(key.dropFirst(5))] = value }
        return out
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

/// Ist die erste Zahl eine 1 und gibt es den Text auch in der Einzahl („<schlüssel>.one“), wird dieser genommen.
func T(_ key: String, _ args: CVarArg...) -> String {
    var format = T(key)
    if args.lazy.compactMap({ $0 as? Int }).first == 1 {
        let one = T(key + ".one")
        if one != key + ".one" { format = one }
    }
    return String(format: format, locale: AppLang.locale, arguments: args)
}

extension Double {
    /// Betrag in der Währung des Geräts, z. B. "2,40 €".
    var money: String { currency(2) }

    /// Betrag ohne Nachkommastellen, z. B. "480 €".
    var moneyWhole: String { currency(0) }

    private func currency(_ digits: Int) -> String {
        let code = Locale.current.currency?.identifier ?? "EUR"
        return formatted(.currency(code: code).precision(.fractionLength(digits)).locale(AppLang.locale))
    }

    /// Für das Eingabefeld: ohne Tausenderpunkt, damit beim Lesen nichts verwechselt wird, z. B. "1299" oder "49,9".
    var priceInput: String {
        formatted(.number.grouping(.never).precision(.fractionLength(0...2)).locale(AppLang.locale))
    }
}
