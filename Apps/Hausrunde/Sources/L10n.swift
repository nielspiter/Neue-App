import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026, SOLL-Nachtrag 04:40): „Wie das iPhone“ oder eine der 8 Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults) und wirkt sofort: `T()` liest aus dem passenden `<sprache>.lproj`,
/// die Wurzel der App wird über `.id(code)` neu gezeichnet.
enum LanguageChoice {
    static let storageKey = "hr.language"
    /// Leer = wie das iPhone.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihr selbst (Deutsch, English, Français …).
    static func ownName(_ code: String) -> String {
        Locale(identifier: code).localizedString(forLanguageCode: code)?.capitalized(with: Locale(identifier: code)) ?? code
    }

    /// Gewählter Code oder leer.
    static var stored: String { UserDefaults.standard.string(forKey: storageKey) ?? "" }

    /// Tatsächlich verwendete Sprache: Wahl, sonst die erste unterstützte Sprache des iPhones, sonst Englisch.
    static var effective: String {
        let s = stored
        if codes.contains(s) { return s }
        for pref in Locale.preferredLanguages {
            let c = String(pref.prefix(2))
            if codes.contains(c) { return c }
        }
        return "en"
    }

    /// Schreibweise von Zahlen: immer die der Texte, auch wenn das iPhone eine Sprache spricht, die Lapio nicht kennt.
    static var locale: Locale { TextLanguage.numbers(language: effective, device: .current) }

    /// Schreibweise von Tagen: Sprache der Texte, Region des iPhones.
    static var dates: Locale { TextLanguage.dates(language: effective, device: .current) }

    private static var cache: (code: String, bundle: Bundle)?
    static var bundle: Bundle {
        let code = effective
        if let c = cache, c.code == code { return c.bundle }
        let b = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, b)
        return b
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = LanguageChoice.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LanguageChoice.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(LanguageChoice.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(LanguageChoice.locale)) }
}

extension Date {
    /// Datum/Uhrzeit in der gewählten App-Sprache (nicht nur der des iPhones).
    func shown(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: date, time: time, locale: LanguageChoice.dates, calendar: TextLanguage.calendar))
    }
}

/// Jeder Tag zählt gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt: Sonst hieße der
/// 30. Dezember im Verlauf „10. Radschab“. Dazu in der Sprache der Texte.
extension FormatStyle where Self == Date.FormatStyle {
    static var appDate: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime.locale(LanguageChoice.dates)
        style.calendar = TextLanguage.calendar
        return style
    }
}

/// Auswahl „Sprache“ im Profil: Wie das iPhone + 8 Sprachen, sofort wirksam. In der Hausschrift, bündig mit den anderen Zeilen.
struct LanguagePicker: View {
    @AppStorage(LanguageChoice.storageKey) private var code = ""

    private var chosen: String { code.isEmpty ? T("me.language.system") : LanguageChoice.ownName(code) }

    var body: some View {
        Menu {
            Picker(T("me.language"), selection: $code) {
                Text(T("me.language.system")).tag("")
                ForEach(LanguageChoice.codes, id: \.self) { Text(LanguageChoice.ownName($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(chosen).font(S.text(17)).multilineTextAlignment(.leading)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(S.sub)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("me.language"))
        .accessibilityValue(chosen)
    }
}
