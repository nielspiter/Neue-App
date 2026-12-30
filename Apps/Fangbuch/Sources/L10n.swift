import Foundation
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum FangLanguage {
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
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current)
    }

    /// Tag, Monat und Jahr stehen und zählen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen
    /// führt: Schonzeiten und Fangmeldung rechnen damit. Zeitzone und erster Wochentag bleiben die des iPhones (reine Logik, getestet).
    static func calendar(device: Calendar = .current) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }

    /// Merker: Die Systemsprache dieser App haben wir gesetzt (und dürfen sie wieder entfernen).
    static let systemKey = "app.language.system"

    /// Gewählte Sprache auch an iOS melden, damit Bezahlseite und Kern-Seiten ab dem nächsten Öffnen folgen.
    static func syncSystem(_ defaults: UserDefaults = .standard) {
        let chosen = defaults.string(forKey: key) ?? ""
        if codes.contains(chosen) {
            defaults.set([chosen], forKey: "AppleLanguages")
            defaults.set(true, forKey: systemKey)
        } else if defaults.bool(forKey: systemKey) {
            defaults.removeObject(forKey: "AppleLanguages")
            defaults.removeObject(forKey: systemKey)
        }
    }

    /// Sprache auch für die Seiten des Kerns (Bezahlseite, Zustimmung, Einstellungen), sofort und ohne Neustart.
    /// Vor dem Zeichnen aufrufen.
    static func syncCore() {
        CoreText.apply(language: codes.contains(choice) ? choice : nil, overrides: AppRecipe.coreTexts)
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

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    FangLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

/// Mit Angaben. Die erste ganze Zahl wählt Einzahl oder Mehrzahl, falls es zum Schlüssel eigene Formen gibt (`Plural`).
func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: Plural.template(key, count: args.compactMap { $0 as? Int }.first), locale: FangLanguage.locale, arguments: args)
}

/// Einzahl und Mehrzahl stehen in `Localizable.strings` als `key.one`, `key.few` (Polnisch 2 bis 4) und `key` für alle übrigen Zahlen.
/// Bewusst keine `.stringsdict`: Sie überstimmte gleichnamige Schlüssel unbemerkt mit altem Text.
enum Plural {
    static func suffix(_ number: Int, language: String) -> String {
        let count = abs(number)
        switch language {
        case "fr":
            return count < 2 ? ".one" : ""
        case "pl":
            if count == 1 { return ".one" }
            let isTeen = (12...14).contains(count % 100)
            return (2...4).contains(count % 10) && !isTeen ? ".few" : ""
        default:
            return count == 1 ? ".one" : ""
        }
    }

    static func template(_ key: String, count: Int?) -> String {
        guard let count else { return T(key) }
        let form = key + suffix(count, language: FangLanguage.current)
        let found = T(form)
        return found == form ? T(key) : found
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(FangLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(FangLanguage.locale)) }
}
