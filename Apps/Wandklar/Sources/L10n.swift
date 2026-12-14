import Foundation

/// Sprachwahl in der App (Profil → Sprache). Leer = wie das iPhone. Die Wahl liegt nur lokal in UserDefaults.
enum AppLanguage {
    static let key = "wandklar.language"
    /// Die Sprachen der ersten Fassung (koordination/SOLL.md, Nachtrag 04:30/04:40).
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache oder nil für „Wie das iPhone“.
    static func selected(defaults: UserDefaults = .standard) -> String? {
        guard let code = defaults.string(forKey: key), codes.contains(code) else { return nil }
        return code
    }

    /// Bundle mit den Texten der gewählten Sprache; ohne Wahl das normale Bundle (Sprache des iPhones).
    static var bundle: Bundle {
        guard let code = selected(),
              let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Locale für Zahlen und Datum: gewählte Sprache mit der Region des iPhones, sonst die Locale des iPhones.
    static var locale: Locale {
        guard let code = selected() else { return .current }
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(code)_\(region)") }
        return Locale(identifier: code)
    }

    /// Name der Sprache in ihr selbst („Deutsch“, „Français“).
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings), in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}
