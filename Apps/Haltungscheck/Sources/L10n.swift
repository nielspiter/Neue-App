import Foundation
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026, SOLL.md Nachtrag 04:40): „Wie das iPhone“ oder eine der 8 Sprachen.
/// Die Wahl liegt lokal in UserDefaults; `T()` liest bei jedem Aufruf die gewählte Sprache, die Wurzel-Ansicht
/// wird beim Wechsel über `.id(...)` neu gezeichnet, darum wirkt der Wechsel sofort.
enum AppLanguage {
    static let storageKey = "app.language"
    /// Sprach-Kürzel und Name in der eigenen Sprache (nicht übersetzt, damit jeder seine Sprache findet).
    static let all: [(code: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski"),
    ]

    /// Gewählte Sprache; leer = wie das iPhone.
    static var chosen: String {
        get { UserDefaults.standard.string(forKey: storageKey) ?? "" }
        set {
            UserDefaults.standard.set(newValue, forKey: storageKey)
            // Fenster von iOS selbst (z. B. Fotos wählen) folgen damit ab dem nächsten Start; „wie das iPhone“ nimmt den
            // Eintrag wieder weg. Die Texte der App und des Kerns wechseln sofort (`applyToCore`).
            if !all.contains(where: { $0.code == newValue }) {
                UserDefaults.standard.removeObject(forKey: "AppleLanguages")
            } else {
                UserDefaults.standard.set([newValue], forKey: "AppleLanguages")
            }
        }
    }

    /// Sprache, in der die App tatsächlich läuft (gewählt oder die beste Übereinstimmung mit dem iPhone).
    static var effective: String {
        let pick = chosen
        if !pick.isEmpty, all.contains(where: { $0.code == pick }) { return pick }
        return match(UserDefaults.standard.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages)
    }

    /// Erste Wunschsprache des iPhones, die es in Setfolio gibt; sonst Englisch.
    static func match(_ preferred: [String]) -> String {
        for wish in preferred {
            let code = String(wish.prefix(2)).lowercased()
            if all.contains(where: { $0.code == code }) { return code }
        }
        return "en"
    }

    /// Bezahlseite, Einstellungen und Fragebogen des Kerns auf dieselbe Sprache stellen. Vor dem Neuzeichnen aufrufen.
    static func applyToCore() {
        CoreText.apply(language: effective, overrides: AppRecipe.kernTexts)
    }

    /// Wurde die Sprache inzwischen in den iPhone-Einstellungen unter Setfolio geändert, gilt diese Wahl.
    static func adoptSystemChange() {
        let pick = chosen
        guard !pick.isEmpty, let system = UserDefaults.standard.stringArray(forKey: "AppleLanguages")?.first,
              !system.lowercased().hasPrefix(pick) else { return }
        UserDefaults.standard.removeObject(forKey: storageKey)
    }

    private static var cache: [String: Bundle] = [:]
    private static let lock = NSLock()

    /// Bundle mit den Texten der laufenden Sprache.
    static var bundle: Bundle {
        let code = effective
        lock.lock(); defer { lock.unlock() }
        if let cached = cache[code] { return cached }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache[code] = found
        return found
    }

    /// Für Zahlen und Datum: gewählte Sprache, sonst die Einstellung des iPhones.
    static var locale: Locale {
        let code = effective
        return Locale.current.language.languageCode?.identifier == code ? .current : Locale(identifier: code)
    }

    /// Kalender mit Wochentagen in der App-Sprache; der erste Wochentag bleibt der des iPhones.
    static var calendar: Calendar {
        var calendar = Calendar.current
        let first = calendar.firstWeekday
        calendar.locale = locale
        calendar.firstWeekday = first
        return calendar
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

/// Text des Kerns in der gewählten Sprache (Bezahlseite).
func coreText(_ key: String) -> String {
    CoreText.current(key)
}

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLanguage.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}

extension Double {
    /// Eine Nachkommastelle mit Punkt, unabhängig von der Sprache (für die KI).
    var oneDecimalPlain: String { String(format: "%.1f", self) }
}

extension Date {
    /// Datum in der App-Sprache (`formatted(date:time:)` nähme immer die des iPhones).
    func text(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        let text = formatted(Date.FormatStyle(date: date, time: time, locale: AppLanguage.locale).inAppCalendar)
        // Kurzes Datum ohne Umbruch („19. Dez. 2026“).
        return time == .omitted && date == .abbreviated ? text.replacingOccurrences(of: " ", with: "\u{00A0}") : text
    }

    /// Tag und Monat mit festen Leerzeichen, damit das Datum nie umbricht: „19. Dezember“.
    var dayMonth: String {
        formatted(.appDateTime.day().month(.wide).locale(AppLanguage.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Kurz mit festen Leerzeichen: „19. Dez.“
    var dayMonthShort: String {
        formatted(.appDateTime.day().month(.abbreviated).locale(AppLanguage.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Abstand zu heute in Worten („gestern“, „letzte Woche“, „vor 3 Tagen“) in der App-Sprache, nicht der des iPhones.
    var relativeNamed: String {
        formatted(Date.RelativeFormatStyle(presentation: .named, locale: AppLanguage.locale))
    }
}

extension String {
    /// Unsichtbare Trennstellen für lange Wörter bei großer Schrift, nur dort, wo ein neues Wort beginnt
    /// („Schulter-drücken“, nie „Schulterdrü-cken“). Ohne solche Stelle bleibt ein Wort ganz; nur sehr lange, die in keine
    /// Zeile passen, trennt die Sprachregel des iPhones möglichst nah an der Mitte.
    var softHyphens: String {
        split(separator: " ", omittingEmptySubsequences: false)
            .map { Self.hyphenated(String($0)) }
            .joined(separator: " ")
    }

    /// Zweite Hälften zusammengesetzter Wörter, wie sie in Übungen und Überschriften vorkommen.
    /// Längere zuerst, damit „Frontkniebeuge“ vor „kniebeuge“ und nicht vor „beuge“ trennt.
    private static let secondParts = ["kniebeugen", "kniebeuge", "liegestütz", "seitheben", "drücken", "strecken", "strecker", "maschine",
                                      "training", "springen", "schritte", "schritt", "steiger", "hanteln", "drehung", "drehen",
                                      "drukken", "presse", "körper", "beugen", "ziehen", "brücke", "heben", "heffen", "beuge", "stütz"]

    private static func hyphenated(_ word: String) -> String {
        guard word.count > 10, !word.contains("-"), !word.contains("\u{00AD}") else { return word }
        for part in secondParts {
            guard let found = word.range(of: part, options: [.caseInsensitive, .backwards]),
                  word.distance(from: word.startIndex, to: found.lowerBound) >= 4 else { continue }
            return word.replacingCharacters(in: found.lowerBound..<found.lowerBound, with: "\u{00AD}")
        }
        return word.count > 14 ? brokenNearMiddle(word) : word
    }

    /// Höchstens eine Trennstelle, auf beiden Seiten bleiben mindestens fünf Buchstaben.
    private static func brokenNearMiddle(_ word: String) -> String {
        let locale = AppLanguage.locale as CFLocale
        let text = word as NSString
        guard CFStringIsHyphenationAvailableForLocale(locale) else { return word }
        let limit = text.length / 2 + 2
        let spot = CFStringGetHyphenationLocationBeforeIndex(text as CFString, limit, CFRange(location: 0, length: text.length), 0, locale, nil)
        guard spot != kCFNotFound, spot >= 5, text.length - spot >= 5 else { return word }
        return text.substring(to: spot) + "\u{00AD}" + text.substring(from: spot)
    }
}
