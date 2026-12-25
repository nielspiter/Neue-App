import Foundation
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum AppLang {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String { resolve(choice: choice, preferred: Locale.preferredLanguages) }

    /// Reine Regel hinter `current` (testbar).
    static func resolve(choice: String, preferred: [String]) -> String {
        if codes.contains(choice) { return choice }
        for pref in preferred {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Samstag“ / „samedi“).
    static var locale: Locale {
        // „Wie das iPhone“ mit einer Sprache, die es hier nicht gibt: Datum und Texte einheitlich auf Englisch.
        let phone = String((Locale.preferredLanguages.first ?? "").prefix(2)).lowercased()
        return choice.isEmpty && phone == current ? .autoupdatingCurrent : Locale(identifier: current)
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
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

/// Text mit Einzahl und Mehrzahl (`<key>.one`, `<key>.few`, `<key>.other`). Die Zahl steht immer an erster Stelle.
func P(_ key: String, _ n: Int, _ args: CVarArg...) -> String {
    let all: [CVarArg] = [n] + args
    return String(format: T(key + "." + Plural.form(n, language: AppLang.current)), locale: AppLang.locale, arguments: all)
}

/// Welche Form eine Zahl verlangt. `few` gibt es nur im Polnischen (2 bis 4, aber nicht 12 bis 14); Null und Eins sind im
/// Französischen Einzahl.
enum Plural {
    static func form(_ n: Int, language: String) -> String {
        switch language {
        case "fr": return n <= 1 ? "one" : "other"
        case "pl":
            if n == 1 { return "one" }
            return (2...4).contains(n % 10) && !(12...14).contains(n % 100) ? "few" : "other"
        default: return n == 1 ? "one" : "other"
        }
    }
}

/// Text des Kerns im Wortlaut dieser App (z. B. „Käufe laden“), für eigene Seiten mit denselben Pflichtangaben.
func C(_ key: String) -> String { CoreText.current(key) }

func C(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLang.locale, arguments: args)
}

/// Texte des Kerns (Bezahlseite, Zustimmung, Kamera, Fehler, Einstellungen) in der gewählten App-Sprache.
/// Der Kern selbst richtet sich nach der iPhone-Sprache; hier bekommt er alle Texte ausdrücklich mit. Grundlage ist seine
/// eigene Übersetzung („Premium“ heißt hier „Plus“), darüber liegen die Texte dieser App mit dem Vorsatz `core.`.
enum CoreWording {
    static let prefix = "core."

    static func table(_ language: String) -> [String: String] {
        var out: [String: String] = [:]
        for (key, value) in kern(language) { out[key] = value.replacingOccurrences(of: "Premium", with: "Plus") }
        for (key, value) in strings(in: .main, language: language) where key.hasPrefix(prefix) {
            out[String(key.dropFirst(prefix.count))] = value
        }
        if !AppRecipe.sellsPlus, let locked = out["onboarding.price.locked"] {
            // Solange Plus nicht verkauft wird, nennt die Begrüßung auch keinen Preis.
            for key in ["onboarding.price.nofree", "onboarding.price.nofree.trial", "onboarding.price.nofree.unknown"] { out[key] = locked }
        }
        return out
    }

    /// Übersetzung des Kerns aus seinem Ressourcen-Paket.
    static func kern(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let bundle = Bundle(url: url) else { return [:] }
        return strings(in: bundle, language: language)
    }

    static func strings(in bundle: Bundle, language: String) -> [String: String] {
        guard let path = bundle.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language),
              let table = NSDictionary(contentsOfFile: path) as? [String: String] else { return [:] }
        return table
    }
}

/// Datumsangaben in der gewählten Sprache. Uhrzeiten immer 24-Stunden („15:00“), wie im Programmheft.
enum Dates {
    static func formatter(_ template: String, fixed: Bool = false) -> DateFormatter {
        let f = DateFormatter()
        f.locale = AppLang.locale
        if fixed { f.dateFormat = template } else { f.setLocalizedDateFormatFromTemplate(template) }
        return f
    }
}

extension Dates {
    /// Tag und Monat bleiben in einer Zeile: geschütztes Leerzeichen zwischen Zahl und Wort („30. Januar“, „January 30“).
    static func glued(_ text: String) -> String {
        text.replacingOccurrences(of: "(?<=[0-9]|[0-9]\\.) (?=\\p{L})|(?<=\\p{L}|\\p{L}\\.) (?=[0-9])", with: "\u{00A0}", options: .regularExpression)
    }

    /// „22.–29. Dez.“, je Sprache richtig geschrieben.
    static func range(from: Date, to: Date) -> String {
        let f = DateIntervalFormatter()
        f.locale = AppLang.locale
        f.dateTemplate = "dMMM"
        return f.string(from: from, to: to)
    }
}

extension Date {
    /// „15:00“
    var timeText: String { Dates.formatter("HH:mm", fixed: true).string(from: self) }
    /// „Sa“ (kurzer Wochentag für die Randspalte).
    var weekdayShort: String {
        let s = Dates.formatter("EEEEEE", fixed: true).string(from: self)
        return s.prefix(1).uppercased() + s.dropFirst()
    }
    /// „19“, ohne Punkt (Tagesleiste).
    var dayPlain: String { "\(Calendar.current.component(.day, from: self))" }
    /// „Samstag, 19. Dezember“
    var longDay: String { Dates.glued(Dates.formatter("EEEEdMMMM").string(from: self)) }
    /// „Sa., 19. Dez.“
    var shortDay: String { Dates.glued(Dates.formatter("EEEdMMM").string(from: self)) }
    /// „Sa., 19. Dez., 15:00“
    var shortDayTime: String { "\(shortDay), \(timeText)" }
    /// „14.12.2026“
    var numericDay: String { Dates.formatter("ddMMyyyy").string(from: self) }
    /// „Samstag“, am Anfang einer Zeile immer groß.
    var weekdayStart: String { weekdayLong.prefix(1).uppercased() + weekdayLong.dropFirst() }
    /// „heute“, „morgen“, „in 2 Tagen“, „gestern“
    func relativeDay(to now: Date, calendar: Calendar = .current) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = AppLang.locale
        f.unitsStyle = .full
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: self)).day ?? 0
        f.dateTimeStyle = abs(days) <= 1 ? .named : .numeric
        return f.localizedString(from: DateComponents(day: days))
    }
    /// „Januar“
    var monthLong: String { Dates.formatter("LLLL", fixed: true).string(from: self) }
    /// „30. Januar“
    var dayAndMonth: String { Dates.glued(Dates.formatter("dMMMM").string(from: self)) }
    /// „Samstag“
    var weekdayLong: String { Dates.formatter("EEEE").string(from: self) }
    /// „19. Dez.“
    var dayMonth: String { Dates.glued(Dates.formatter("dMMM").string(from: self)) }
}
