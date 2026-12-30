import Foundation

/// Schreibweise von Zahlen, Preisen und Datum: immer passend zur Sprache der Texte, nicht zur Region des iPhones.
/// Sonst steht „34.99 €“ oder „December 28“ im deutschen Satz, wenn im iPhone die USA oder eine andere Sprache eingestellt ist.
public enum TextLanguage {
    /// Eigene Sprachwahl der App, z. B. "de". `CoreText.apply(language:)` setzt sie mit; wer das nicht benutzt, setzt sie beim Start und bei jedem Wechsel.
    /// `nil` = die Sprache, in der iOS die Texte des Kerns zeigt.
    public static var chosen: String?

    /// Sprache der Texte, z. B. "de".
    public static var code: String {
        short(chosen) ?? short(CoreText.bundle.preferredLocalizations.first) ?? "en"
    }

    /// Für Zahlen und Preise.
    public static var numbers: Locale { numbers(language: code, device: .current) }

    /// Für Datum und Uhrzeit: Sprache der Texte, Region des iPhones.
    public static var dates: Locale { dates(language: code, device: .current) }

    /// Daten zählen immer gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt: Sonst hieße der
    /// 30. Dezember „10. Radschab“. Zeitzone und erster Wochentag bleiben die des iPhones.
    public static var calendar: Calendar { calendar(device: .current) }

    public static func calendar(device: Calendar) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = device.locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }

    /// Komma, Punkt und Platz des Währungszeichens folgen der Sprache. Das Land zählt nur, wo man sie spricht, etwa Deutsch in der Schweiz.
    public static func numbers(language: String, device: Locale) -> Locale {
        if speaks(language, in: device.region?.identifier) { return dates(language: language, device: device) }
        // Ohne Land nähme das System Brasilien; die Texte sind wie in Portugal geschrieben.
        return Locale(identifier: language == "pt" ? "pt_PT" : language)
    }

    public static func dates(language: String, device: Locale) -> Locale {
        // Gleiche Sprache: Einstellungen des Nutzers (eigene Trennzeichen, 24 Stunden) bleiben.
        if device.language.languageCode?.identifier == language { return device }
        return Locale(identifier: device.region.map { "\(language)_\($0.identifier)" } ?? language)
    }

    static func speaks(_ language: String, in region: String?) -> Bool {
        region.map { homes[language]?.contains($0) == true } ?? false
    }

    private static func short(_ code: String?) -> String? {
        guard let code, let language = Locale(identifier: code).language.languageCode?.identifier, homes[language] != nil else { return nil }
        return language
    }

    private static let homes: [String: Set<String>] = [
        "de": ["DE", "AT", "CH", "LI", "LU", "BE", "IT"],
        "en": ["US", "GB", "IE", "CA", "AU", "NZ", "IN", "SG", "HK", "ZA", "MT", "PH", "NG", "KE"],
        "fr": ["FR", "BE", "CH", "LU", "CA", "MC"],
        "es": ["ES", "MX", "AR", "CO", "CL", "PE", "UY", "PY", "BO", "EC", "VE", "CR", "PA", "GT", "HN", "NI", "SV", "DO", "CU", "PR", "US"],
        "it": ["IT", "CH", "SM", "VA"],
        "pt": ["PT", "BR", "AO", "MZ"],
        "nl": ["NL", "BE", "SR"],
        "pl": ["PL"]
    ]
}

public extension Date {
    /// Datum in der Sprache der Texte, z. B. „28. Dezember 2026“.
    func inTextLanguage(date: Date.FormatStyle.DateStyle = .long, time: Date.FormatStyle.TimeStyle = .omitted) -> String {
        formatted(Date.FormatStyle(date: date, time: time, locale: TextLanguage.dates, calendar: TextLanguage.calendar))
    }
}
