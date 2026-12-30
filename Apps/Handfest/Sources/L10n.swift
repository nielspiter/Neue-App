import Foundation
import Observation
import PhotoCore

/// Sprachen der App (Inhaber 14.12.2026: Sprachauswahl in jeder App, 8 Sprachen, „Wie das iPhone“ als Standard).
enum AppLanguageChoice: String, CaseIterable, Identifiable {
    case system = ""
    case de, en, fr, es, it, pt, nl, pl

    var id: String { rawValue }

    /// Name der Sprache in ihr selbst (Deutsch, English, Français …); „Wie das iPhone“ in der gewählten Sprache.
    var nativeName: String {
        switch self {
        case .system: return T("language.system")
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
}

/// Gewählte Sprache. Wird nur lokal gespeichert (UserDefaults). Umschalten wirkt sofort: `T()` liest `bundle`,
/// und SwiftUI zeichnet jede Ansicht neu, die dabei `T()` aufgerufen hat (Observation).
@Observable
final class LanguageSettings {
    static let shared = LanguageSettings()
    private static let key = "handfest.language"

    private(set) var choice: AppLanguageChoice
    /// Bundle mit den Texten der gewählten Sprache (`Resources/<sprache>.lproj`).
    private(set) var bundle: Bundle
    /// Für Zahlen, Beträge und Datum.
    private(set) var locale: Locale

    private init() {
        let stored = UserDefaults.standard.string(forKey: Self.key).flatMap(AppLanguageChoice.init(rawValue:)) ?? .system
        choice = stored
        bundle = Self.bundle(for: stored)
        locale = Self.locale(for: stored)
    }

    func select(_ new: AppLanguageChoice) {
        guard new != choice else { return }
        choice = new
        bundle = Self.bundle(for: new)
        locale = Self.locale(for: new)
        let defaults = UserDefaults.standard
        if new == .system {
            defaults.removeObject(forKey: Self.key)
            // Fenster von iOS und die Sprache der KI-Vorschläge folgen ab dem nächsten Start wieder dem iPhone.
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(new.rawValue, forKey: Self.key)
            // Dasselbe für die gewählte Sprache: Der Kern liest die Sprache beim Start (ohne Änderung am Kern).
            defaults.set([new.rawValue], forKey: "AppleLanguages")
        }
        // Abo, Datenschutz und Löschen (Texte des Kerns) wechseln sofort mit.
        CoreTexts.apply()
    }

    /// Sprachcode, der gerade angezeigt wird (bei „Wie das iPhone“ die vom iPhone gewählte Sprache dieser App).
    var effectiveCode: String {
        choice == .system ? (Bundle.main.preferredLocalizations.first ?? "de") : choice.rawValue
    }

    private static func bundle(for choice: AppLanguageChoice) -> Bundle {
        guard choice != .system,
              let path = Bundle.main.path(forResource: choice.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    private static func locale(for choice: AppLanguageChoice) -> Locale {
        guard choice != .system else { return .current }
        // Land vom iPhone behalten (z. B. Französisch in Belgien), sonst nur die Sprache.
        if let region = Locale.current.region?.identifier {
            return Locale(identifier: "\(choice.rawValue)_\(region)")
        }
        return Locale(identifier: choice.rawValue)
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = LanguageSettings.shared.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    // Fehlt ein Text in der gewählten Sprache, Englisch zeigen statt des Schlüssels.
    if let path = Bundle.main.path(forResource: "en", ofType: "lproj"), let en = Bundle(path: path) {
        return en.localizedString(forKey: key, value: nil, table: nil)
    }
    return key
}

/// Derselbe Text in allen Sprachen der App (um einen früher eingesetzten Hinweis wiederzuerkennen).
func allTexts(_ key: String) -> [String] {
    AppLanguageChoice.allCases.compactMap { choice in
        guard choice != .system, let path = Bundle.main.path(forResource: choice.rawValue, ofType: "lproj") else { return nil }
        return Bundle(path: path)?.localizedString(forKey: key, value: nil, table: nil)
    }
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LanguageSettings.shared.locale, arguments: args)
}

extension Calendar {
    /// Rechnungen zählen immer gregorianisch, auch wenn das iPhone einen anderen Kalender führt: Sonst hieße die erste Rechnung in
    /// Bangkok „RE-2569-001“. Zeitzone und Wochenbeginn bleiben die des iPhones.
    static var inApp: Calendar { TextLanguage.calendar }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// Datum in Worten und Ziffern mit dem Kalender der App; die Sprache setzt weiter `.locale(…)`.
    static var inApp: Date.FormatStyle { Date.FormatStyle(calendar: .inApp) }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(LanguageSettings.shared.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(LanguageSettings.shared.locale)) }
}
