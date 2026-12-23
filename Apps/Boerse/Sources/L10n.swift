import Foundation

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum AppSprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "app.language"
    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihrer eigenen Sprache (wird nicht übersetzt).
    static func nativeName(_ code: String) -> String {
        switch code {
        case "de": return "Deutsch"
        case "en": return "English"
        case "fr": return "Français"
        case "es": return "Español"
        case "it": return "Italiano"
        case "pt": return "Português"
        case "nl": return "Nederlands"
        case "pl": return "Polski"
        default: return code
        }
    }

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return supported.contains(value) ? value : ""
    }

    /// Tatsächlich angezeigte Sprache.
    static var code: String {
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        chosen.isEmpty ? Locale.autoupdatingCurrent : Locale(identifier: chosen)
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.locale, arguments: args)
}

/// Wörter in der richtigen Zahl: „1 Beleg“, „16 Belege“; Polnisch kennt dazwischen eine eigene Form für 2 bis 4.
enum Anzahl {
    static func form(_ n: Int, sprache: String) -> String {
        if n == 1 || (n == 0 && sprache == "fr") { return "one" }
        if sprache == "pl", (2...4).contains(n % 10), !(12...14).contains(n % 100) { return "few" }
        return "many"
    }

    static func text(_ n: Int, _ schluessel: String) -> String {
        T(schluessel + "." + form(n, sprache: AppSprache.code), String(n))
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)) }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `night.local(.dateTime.weekday(.wide))`.
    func local(_ style: Date.FormatStyle) -> String {
        formatted(style.locale(AppSprache.locale))
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: date, time: time).locale(AppSprache.locale))
    }
}

/// „Beträge ausblenden“ (Auge oben im Depot): alle Geldbeträge erscheinen als „•••• €“, Prozente bleiben sichtbar.
enum BetraegeAusblenden {
    static let key = "hideAmounts"
    static var aktiv: Bool { UserDefaults.standard.bool(forKey: key) }
    static var platzhalter: String { "•••• " + (Locale(identifier: "de_DE@currency=" + Steuerland.aktuell.waehrung).currencySymbol ?? "") }
}

extension Double {
    /// Geldbetrag in der Währung des gewählten Landes, z. B. "2.960,50 €".
    var geld: String {
        if BetraegeAusblenden.aktiv { return BetraegeAusblenden.platzhalter }
        return formatted(.currency(code: Steuerland.aktuell.waehrung).locale(AppSprache.locale))
    }

    /// Wie `geld`, auch bei ausgeblendeten Beträgen (nur für Musterbilder ohne eigene Daten).
    var geldImmer: String { formatted(.currency(code: Steuerland.aktuell.waehrung).locale(AppSprache.locale)) }

    /// Geldbetrag ohne Nachkommastellen, z. B. "26.275 €".
    var geldGanz: String {
        if BetraegeAusblenden.aktiv { return BetraegeAusblenden.platzhalter }
        return formatted(.currency(code: Steuerland.aktuell.waehrung).precision(.fractionLength(0)).locale(AppSprache.locale))
    }

    /// Prozentwert (0–100) mit einer Nachkommastelle, z. B. "20,2 %".
    var prozent: String {
        (self / 100).formatted(.percent.precision(.fractionLength(1)).locale(AppSprache.locale))
    }

    /// Volle Genauigkeit zum Bearbeiten (Bruchstücke wie 0,587312).
    var genau: String {
        formatted(.number.precision(.fractionLength(0...8)).grouping(.never).locale(AppSprache.locale))
    }

    /// Betrag im Eingabefeld mit Tausenderpunkt, ohne Währung, z. B. „1.000“.
    var betragsEingabe: String {
        formatted(.number.precision(.fractionLength(0...2)).locale(AppSprache.locale))
    }

    /// Zahl zum Bearbeiten in einem Eingabefeld (ohne Tausenderpunkt), z. B. "118,42".
    var eingabe: String {
        formatted(.number.precision(.fractionLength(0...4)).grouping(.never).locale(AppSprache.locale))
    }
}
