import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App: „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, nur lokal gespeichert.
enum SeasonLanguage {
    static let key = "farbsaison.language"
    /// Kennung, eigener Name. Leere Kennung = wie das iPhone.
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache ("" = wie das iPhone).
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

    /// Sprache der App mit dem Land des iPhones (Datum, Zahlen).
    static var locale: Locale {
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(effective)_\(region)") }
        return Locale(identifier: effective)
    }

    /// Sprache wählen ("" = wie das iPhone). Eigene Seiten, Seiten des Kerns und Antworten der KI wechseln sofort;
    /// `AppleLanguages` sorgt dafür, dass auch Apples eigene Seiten (Kamera, Fotos) beim nächsten Start folgen.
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

    /// Kern auf dieselbe Sprache stellen, samt eigenen Wortlauten.
    static func applyToCore() {
        CoreText.apply(language: effective, overrides: AppRecipe.coreTexts)
    }

    /// Bundle der gezeigten Sprache; fehlt es, das Haupt-Bundle.
    static var bundle: Bundle { BundleCache.shared.app(effective) }
    static var coreBundle: Bundle? { BundleCache.shared.core(effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class BundleCache: @unchecked Sendable {
    static let shared = BundleCache()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]
    private var coreBundles: [String: Bundle] = [:]

    func app(_ code: String) -> Bundle {
        lock.lock()
        defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap { Bundle(path: $0) } ?? .main
        bundles[code] = found
        return found
    }

    /// Texte des Kerns in der gewählten Sprache (für die eigene Bezahlseite).
    func core(_ code: String) -> Bundle? {
        lock.lock()
        defer { lock.unlock() }
        if let found = coreBundles[code] { return found }
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let package = Bundle(url: url),
              let path = package.path(forResource: code, ofType: "lproj"),
              let found = Bundle(path: path) else { return nil }
        coreBundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = SeasonLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text == key {
        // Fehlt ein Schlüssel in der gewählten Sprache, lieber Englisch zeigen als den Schlüssel.
        return BundleCache.shared.app("en").localizedString(forKey: key, value: nil, table: nil)
    }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: SeasonLanguage.locale, arguments: args)
}

/// Text des Kerns in der gewählten Sprache (Preise, Kündigen, Wiederherstellen).
func coreText(_ key: String) -> String {
    if let text = SeasonLanguage.coreBundle?.localizedString(forKey: key, value: nil, table: nil), text != key { return text }
    return CoreText.current(key)
}

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: coreText(key), locale: SeasonLanguage.locale, arguments: args)
}

extension Date {
    /// Datum in der Sprache der App, immer gregorianisch: Mit Region Saudi-Arabien stünden sonst islamische Daten da.
    func shown(_ style: Date.FormatStyle, locale: Locale = SeasonLanguage.locale) -> String {
        var fixed = style.locale(locale)
        fixed.calendar = TextLanguage.calendar
        return formatted(fixed)
    }

    /// „22. Dez.“ in der Sprache der App.
    var dayMonth: String { shown(.dateTime.day().month(.abbreviated)) }
    /// „22. Dez. 2026“
    var dayMonthYear: String { shown(.dateTime.day().month(.abbreviated).year()) }
    /// „22. Dezember 2026“
    var longDay: String { shown(.dateTime.day().month(.wide).year()) }
}

/// Zeile „Sprache“ unter „Ich“.
struct LanguagePicker: View {
    @AppStorage(SeasonLanguage.key) private var language = ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { change($0) })) {
            Text(T("profile.language.system")).tag("")
            ForEach(SeasonLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
    }

    private func change(_ code: String) {
        SeasonLanguage.choose(code)
        language = code
        Task { await ConfirmReminder.updateLanguage() }
    }
}
