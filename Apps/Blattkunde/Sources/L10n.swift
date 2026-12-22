import Foundation
import SwiftUI

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum PlantLanguage {
    static let key = "pflanzen.language"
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
        if !chosen.isEmpty { return chosen }
        let available = Set(options.map(\.id))
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if available.contains(code) { return code }
        }
        return "en"
    }

    static var locale: Locale { Locale(identifier: effective) }

    /// Wahl speichern. Zusätzlich die bevorzugte Sprache dieser App setzen: Dann sprechen auch die allgemeinen Seiten des Kerns
    /// und die Antworten der KI (Kern sendet `Locale.preferredLanguages`) diese Sprache, spätestens ab dem nächsten Start.
    static func choose(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([code], forKey: "AppleLanguages")
        }
    }

    /// Bundle der gezeigten Sprache; fehlt es, das Haupt-Bundle.
    static var bundle: Bundle { BundleCache.shared.bundle(for: effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class BundleCache: @unchecked Sendable {
    static let shared = BundleCache()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]

    func bundle(for code: String) -> Bundle {
        lock.lock(); defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = PlantLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text == key, PlantLanguage.bundle != .main {
        // Fehlt ein Schlüssel in der gewählten Sprache, lieber Englisch zeigen als den Schlüssel.
        return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil)
    }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: PlantLanguage.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(PlantLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(PlantLanguage.locale)) }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(PlantLanguage.key) private var language = ""
    /// Sprache beim Start: Die allgemeinen Seiten (Bezahlseite, Zustimmung) wechseln erst nach einem Neustart (Blattkunde-P6).
    private static let atLaunch = UserDefaults.standard.string(forKey: PlantLanguage.key) ?? ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { PlantLanguage.choose($0); language = $0 })) {
            Text(T("profile.language.system")).tag("")
            ForEach(PlantLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
        if language != Self.atLaunch {
            Text(T("profile.language.restart"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
