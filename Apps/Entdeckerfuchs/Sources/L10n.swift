import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App: „Wie das iPhone“ oder eine der acht Sprachen, sofort wirksam, lokal gespeichert.
enum AppLang {
    static let key = "entdeckerfuchs.language"
    /// Kennung und eigener Name. Leere Kennung = wie das iPhone.
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    static var selected: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Sprache, die tatsächlich gezeigt wird.
    static var effective: String {
        let chosen = selected
        let available = Set(options.map(\.id))
        if available.contains(chosen) { return chosen }
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if available.contains(code) { return code }
        }
        return "en"
    }

    /// Sprache, in der der Fuchs antwortet: Der Kern sendet die bevorzugte Sprache des iPhones; kennt das KI-Rezept sie
    /// nicht, antwortet es auf Englisch.
    static var answerLanguage: String {
        let sent = AppLanguage.current
        return options.contains { $0.id == sent } ? sent : "en"
    }

    /// Zahlen und Daten in der gezeigten Sprache, Schreibweise des Landes vom iPhone.
    static var locale: Locale {
        Locale(identifier: "\(effective)_\(Locale.current.region?.identifier ?? "DE")")
    }

    /// Zusätzlich die bevorzugte Sprache dieser App setzen: Der Kern sendet `Locale.preferredLanguages` an die KI,
    /// damit antwortet der Fuchs ab dem nächsten Foto in dieser Sprache.
    static func choose(_ code: String) {
        if code.isEmpty {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([code], forKey: "AppleLanguages")
        }
    }

    /// Kennung für die Sprachausgabe, z. B. "pl-PL". Bevorzugt die Landesfassung des iPhones (en-US, pt-BR ...).
    static func speechCode(for code: String, preferred: [String] = Locale.preferredLanguages) -> String {
        if let own = preferred.first(where: { $0.hasPrefix(code + "-") && $0.count == 5 }) { return own }
        let defaults = ["de": "de-DE", "en": "en-GB", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL"]
        return defaults[code] ?? code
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
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

/// Text des gemeinsamen Kerns (Bezahlseite, Abo) in der gewählten Sprache.
func C(_ key: String, _ args: CVarArg...) -> String {
    let template = CoreText.current(key)
    return args.isEmpty ? template : String(format: template, locale: AppLang.locale, arguments: args)
}

/// Alle Kern-Texte einer Sprache. Der Kern richtet sich nach der iPhone-Sprache; damit die Sprachwahl der App sofort
/// überall gilt, bekommt er seine eigenen Texte in der gewählten Sprache mit (`AppConfig.texts`).
enum CoreTexts {
    static func all(for code: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let path = Bundle(url: url)?.path(forResource: code, ofType: "lproj"),
              let table = NSDictionary(contentsOfFile: path + "/Localizable.strings") as? [String: String] else { return [:] }
        return table
    }
}

extension Date {
    /// Grundlage aller Datumsanzeigen: Sprache der App, immer gregorianisch (ohne Angabe stünde in Saudi-Arabien ein islamisches Datum da).
    static func dayStyle(_ style: Date.FormatStyle.DateStyle = .omitted) -> Date.FormatStyle {
        Date.FormatStyle(date: style, time: .omitted, locale: AppLang.locale, calendar: TextLanguage.calendar)
    }

    /// Datum in der gewählten Sprache der App.
    func shown(_ style: Date.FormatStyle.DateStyle) -> String {
        formatted(Date.dayStyle(style))
    }
}

/// Startargumente für automatische Bildschirmfotos. In der Fassung aus dem App Store immer ohne Wirkung,
/// damit keine Einstellung die Elternsperre umgehen kann.
enum ShotArgs {
    static func flag(_ key: String) -> Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: key)
        #else
        return false
        #endif
    }

    static func string(_ key: String) -> String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: key)
        #else
        return nil
        #endif
    }

    /// Sagt dem Bildschirmfoto-Lauf, dass das Ergebnis zu sehen ist (leere Datei, auf die `scripts/screenshots.sh` wartet).
    static func markResult() {
        guard flag("shotScan") else { return }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("shot-result-ready")
        FileManager.default.createFile(atPath: file.path, contents: Data())
    }
}
