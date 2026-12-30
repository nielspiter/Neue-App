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

    /// Für Datum und Zahlen: Sprache wie angezeigt, Land und 12- oder 24-Stunden-Uhr wie im iPhone.
    static var locale: Locale { locale(code: code, device: .current) }

    static func locale(code: String, device: Locale) -> Locale {
        if device.language.languageCode?.identifier == code { return device }
        var parts = Locale.Components(languageCode: Locale.LanguageCode(code), languageRegion: device.region)
        parts.hourCycle = device.hourCycle
        return Locale(components: parts)
    }

    /// Tage, Monate und Jahre stehen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen führt.
    /// Zeitzone und erster Wochentag bleiben die des iPhones. Ein gregorianisches iPhone behält seinen Kalender unverändert.
    /// Der Wecker braucht das nicht: Er rechnet nur mit Uhrzeit und Tagesbeginn, und die sind in jedem Kalender dieselben.
    static func calendar(device: Calendar = .current) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }

    /// Wahl anwenden: ab dem nächsten Start sprechen auch Systemfenster und Datumsangaben des Kerns diese Sprache.
    static func applyToSystem(_ code: String, defaults: UserDefaults = .standard) {
        if code.isEmpty {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([code], forKey: "AppleLanguages")
        }
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }
}

/// Texte des Kerns (Bezahlseite) in der gewählten Sprache. Der Kern selbst folgt nur der Sprache des iPhones.
enum KernTexte {
    static func table(_ code: String = AppSprache.code) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let kern = Bundle(url: url),
              let file = kern.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code),
              let table = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return table
    }

    /// Eigene Wortlaute: durchgehend „Sie“, kurze Verweise in einer Zeile, keine Rede von „Auswertungen“, die es hier nicht gibt.
    static let ownKeys = ["paywall.trialNote", "paywall.trialNote.ask", "paywall.unavailable", "paywall.calm.charge",
                          "paywall.calm.cancel", "paywall.fine.trialDate", "paywall.fine.plain", "paywall.restore",
                          "paywall.terms", "paywall.privacy", "trial.notification", "paywall.pending.message"]

    static var all: [String: String] {
        var texts = table()
        for key in ownKeys {
            let own = "core.\(key)"
            texts[key] = T(own)
        }
        return texts
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)) }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `night.local(.dateTime.weekday(.wide))`.
    /// `zone` = Zeitzone der Nacht; ohne sie gilt die des Stils (sonst die des iPhones).
    func local(_ style: Date.FormatStyle, zone: TimeZone? = nil, device: Calendar = .current) -> String {
        var style = style.locale(AppSprache.locale)
        if let zone { style.timeZone = zone }
        if device.identifier != .gregorian {
            var calendar = AppSprache.calendar(device: device)
            calendar.timeZone = style.timeZone
            style.calendar = calendar
        }
        return formatted(style).keepingDayAndMonth
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle, zone: TimeZone? = nil, device: Calendar = .current) -> String {
        local(Date.FormatStyle(date: date, time: time), zone: zone, device: device)
    }
}

extension String {
    /// Die letzten beiden Wörter bleiben zusammen: Nie steht eine Uhrzeit allein in der letzten Zeile.
    var keepingEnd: String {
        guard let space = range(of: " ", options: .backwards) else { return self }
        return replacingCharacters(in: space, with: "\u{00A0}")
    }

    /// Geschütztes Leerzeichen zwischen Tag und Monat („2. Januar“, „January 2“), damit keine Zahl allein am Zeilenende steht.
    var keepingDayAndMonth: String {
        replacingOccurrences(of: "(?<=\\d)(\\.?) (?=\\p{L})", with: "$1\u{00A0}", options: .regularExpression)
            .replacingOccurrences(of: "(?<=\\p{L}) (?=\\d{1,2}(?!\\d))", with: "\u{00A0}", options: .regularExpression)
    }
}
