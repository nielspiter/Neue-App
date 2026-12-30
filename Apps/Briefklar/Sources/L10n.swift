import Foundation
import PhotoCore

/// Sprache der App: „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, nur lokal gespeichert.
enum AppLang {
    static let key = "briefklar.language"
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var selected: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Sprache, die tatsächlich gezeigt wird.
    static var effective: String {
        let chosen = selected
        if options.contains(where: { $0.id == chosen }) { return chosen }
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if options.contains(where: { $0.id == code }) { return code }
        }
        return "en"
    }

    /// Sprache der App mit dem Land des iPhones (für Datum und Beträge).
    static var locale: Locale { locale(for: effective) }

    /// Für Preise und Beträge: Komma, Punkt und Währungszeichen folgen der Sprache des Textes, nicht dem Land des iPhones.
    static var numbers: Locale { TextLanguage.numbers(language: effective, device: .current) }

    /// Grundform jeder Datumsanzeige: immer gregorianisch. Ohne Kalenderangabe zeigt z. B. ein iPhone mit Region Saudi-Arabien islamische Daten.
    static func dateStyle(_ locale: Locale = AppLang.locale, device: Calendar = .current) -> Date.FormatStyle {
        let calendar = TextLanguage.calendar(device: device)
        return Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }

    /// „20.11.2026“, so wie es im deutschen Brief steht.
    static func printedDay(_ date: Date, device: Calendar = .current) -> String {
        date.formatted(dateStyle(Locale(identifier: "de_DE"), device: device).day(.twoDigits).month(.twoDigits).year())
    }

    static func locale(for code: String) -> Locale {
        guard let region = Locale.current.region?.identifier else { return Locale(identifier: code) }
        return Locale(identifier: "\(code)_\(region)")
    }

    /// Name der Sprache für die Auswertung. Er wird immer mitgeschickt, damit die Erklärung in jeder der 8 Sprachen kommt.
    static func englishName(_ code: String) -> String {
        switch code {
        case "de": return "German"
        case "fr": return "French"
        case "es": return "Spanish"
        case "it": return "Italian"
        case "pt": return "Portuguese"
        case "nl": return "Dutch"
        case "pl": return "Polish"
        default: return "English"
        }
    }

    /// Wahl anwenden, sofort für alle Seiten. Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start.
    static func choose(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(code, forKey: key)
            defaults.set([code], forKey: "AppleLanguages")
        }
        applyToCore()
    }

    /// Kamera, Bezahlseite, Zustimmung und Einstellungen in derselben Sprache wie der Rest.
    static func applyToCore() {
        CoreText.apply(language: effective, overrides: AppRecipe.coreTexts)
    }

    static var bundle: Bundle { BundleCache.shared.bundle(for: effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class BundleCache: @unchecked Sendable {
    static let shared = BundleCache()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]

    func bundle(for code: String) -> Bundle {
        lock.lock()
        defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap { Bundle(path: $0) } ?? .main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
    // Fehlt ein Schlüssel, lieber Englisch zeigen als den Schlüssel.
    if text == key { return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil) }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

extension Date {
    /// „28. Dezember“
    var dayMonth: String { formatted(AppLang.dateStyle().day().month(.wide)) }
    /// „28. Dez.“
    var dayMonthShort: String { formatted(AppLang.dateStyle().day().month(.abbreviated)) }
    /// „28. Dez. 2026“
    var dayMonthYear: String { formatted(AppLang.dateStyle().day().month(.abbreviated).year()) }
    /// „Freitag“
    var weekdayName: String { formatted(AppLang.dateStyle().weekday(.wide)) }
    /// „28. Dez., 09:00“
    var dayAndTime: String { formatted(AppLang.dateStyle().day().month(.abbreviated).hour().minute()) }
}

extension String {
    /// Erster Buchstabe groß („noch 4 Tage“ → „Noch 4 Tage“).
    var sentenceStart: String { String(self.prefix(1)).uppercased(with: AppLang.locale) + String(self.dropFirst()) }

    /// Erster Buchstabe klein, für die Mitte eines Satzes („Bis 24. Dezember“ → „bis 24. Dezember“).
    var sentenceMiddle: String { String(self.prefix(1)).lowercased(with: AppLang.locale) + String(self.dropFirst()) }

    /// Arabisch, Persisch, Hebräisch: Text läuft von rechts nach links.
    var isRightToLeft: Bool {
        let letters = unicodeScalars.filter { $0.properties.isAlphabetic }.prefix(40)
        guard !letters.isEmpty else { return false }
        let rtl = letters.filter { (0x0590...0x08FF).contains(Int($0.value)) || (0xFB1D...0xFEFC).contains(Int($0.value)) }
        return rtl.count * 2 > letters.count
    }
}
