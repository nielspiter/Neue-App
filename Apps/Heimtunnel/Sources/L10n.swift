import Foundation

/// Sprachen der App (SOLL „Sprachen“): „Wie das iPhone“ und acht Sprachen, sofort umschaltbar im Profil.
enum AppLanguageChoice: String, CaseIterable, Identifiable {
    case system, de, en, fr, es, it, pt, nl, pl

    static let storageKey = "appLanguage"
    static let supported: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    var id: String { rawValue }

    /// Name der Sprache in ihrer eigenen Sprache (wie im iPhone).
    var nativeName: String {
        switch self {
        case .system: return T("lang.system")
        case .de: return "Deutsch"
        case .en: return "English"
        case .fr: return "Français"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .nl: return "Nederlands"
        case .pl: return "Polski"
        }
    }

    static var current: AppLanguageChoice {
        AppLanguageChoice(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .system
    }

    /// Tatsächlich benutzter Sprachcode: gewählte Sprache oder die erste unterstützte Sprache des iPhones (sonst Englisch).
    static var resolvedCode: String {
        let choice = current
        if choice != .system { return choice.rawValue }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2))
            if supported.contains(code) { return code }
        }
        return "en"
    }

    /// Locale für Zahlen und Datum in der gewählten Sprache (Region des iPhones bleibt erhalten).
    static var locale: Locale {
        if current == .system { return .current }
        let region = Locale.current.region?.identifier
        return Locale(identifier: region.map { "\(resolvedCode)_\($0)" } ?? resolvedCode)
    }
}

/// Bündel der gewählten Sprache (zwischengespeichert, beim Umschalten neu geladen).
enum LocalizedBundle {
    private static var cache: (code: String, bundle: Bundle)?

    static var current: Bundle {
        let code = AppLanguageChoice.resolvedCode
        if let cache, cache.code == code { return cache.bundle }
        let bundle = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, bundle)
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    LocalizedBundle.current.localizedString(forKey: key, value: nil, table: nil)
}

/// Text mit Platzhaltern. In den Texten nur %@ benutzen (Zahlen vorher als Text formatieren).
func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguageChoice.locale, arguments: args)
}

extension Calendar {
    /// Jedes Datum zählt gregorianisch, auch wenn das iPhone (zum Beispiel in Saudi-Arabien oder Thailand) einen anderen Kalender führt: Sonst
    /// stünde im Tagebuch „10. Radschab“. Zeitzone und Wochenbeginn bleiben die des iPhones.
    static var app: Calendar { gregorianisch(geraet: .current) }

    static func gregorianisch(geraet: Calendar) -> Calendar {
        guard geraet.identifier != .gregorian else { return geraet }
        var kalender = Calendar(identifier: .gregorian)
        kalender.locale = geraet.locale
        kalender.timeZone = geraet.timeZone
        kalender.firstWeekday = geraet.firstWeekday
        return kalender
    }
}

extension Date.FormatStyle {
    /// In der gewählten Sprache und im Kalender der App.
    var inApp: Date.FormatStyle {
        var stil = self
        stil.locale = AppLanguageChoice.locale
        stil.calendar = .app
        return stil
    }
}

extension Date {
    /// "Mo, 14. Dez., 18:30" in der gewählten Sprache.
    var tagUndZeit: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().inApp)
    }
}

extension Date {
    /// „9:41“ wie in der Statusleiste des iPhones: ohne führende Null, in der Schreibweise der gewählten Sprache.
    var uhrzeit: String {
        let text = formatted(.dateTime.hour().minute().inApp)
        guard text.first == "0", text.dropFirst().first?.isNumber == true else { return text }
        return String(text.dropFirst())
    }
}

extension TimeInterval {
    /// Große Zahl im Tagebuch: „2:15 Std.“, unter einer Stunde „42 Min.“.
    var dauerKurz: String {
        let minuten = Int((self / 60).rounded(.down))
        guard minuten >= 60 else { return dauerText }
        return String(format: "%d:%02d", minuten / 60, minuten % 60) + " " + T("unit.hours")
    }

    /// Dauer in Worten-kurz, z. B. "1 Std. 20 Min." in der gewählten Sprache.
    var dauerText: String {
        let f = DateComponentsFormatter()
        f.allowedUnits = self >= 3600 ? [.hour, .minute] : [.minute]
        f.unitsStyle = .short
        // „1 Std.“, nicht „1 Std., 0 Min.“
        f.zeroFormattingBehavior = .dropAll
        var cal = Calendar.app
        cal.locale = AppLanguageChoice.locale
        f.calendar = cal
        return f.string(from: Swift.max(self, 60)) ?? ""
    }
}
