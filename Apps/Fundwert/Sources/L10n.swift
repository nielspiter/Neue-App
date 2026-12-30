import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum FundLanguage {
    static let key = "fundwert.language"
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

    static var locale: Locale { locale(effective) }

    /// Schreibweise von Beträgen und Datum. Die Texte sind europäisches Portugiesisch; „pt“ allein hieße für das System Brasilien („€ 150“).
    static func locale(_ language: String) -> Locale { Locale(identifier: language == "pt" ? "pt_PT" : language) }

    /// Wahl speichern. Texte, Datum und KI-Antworten folgen sofort (`CoreText.apply` in `AppRecipe.makeCore`). Zusätzlich die bevorzugte
    /// Sprache dieser App setzen, damit nach dem nächsten Start auch Systemfenster (z. B. die Fotoauswahl) diese Sprache sprechen.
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

    /// Datei in der gezeigten Sprache (`<sprache>.lproj/<name>.<ext>`), sonst die allgemeine aus Resources.
    /// Für die Beispieldaten der Bildschirmfotos, damit z. B. ein französisches Bild keinen deutschen Ergebnistext zeigt.
    static func resource(_ name: String, _ ext: String) -> URL? {
        bundle.url(forResource: name, withExtension: ext) ?? Bundle.main.url(forResource: name, withExtension: ext)
    }
}

/// Texte der gemeinsamen Seiten (Bezahlseite, Kamera, Profil, Zustimmung) in einer bestimmten Sprache, gelesen aus dem Paket des Kerns.
/// So folgen auch sie der Wahl in der App sofort. Leer, wenn die Datei fehlt; dann nimmt der Kern die Sprache des iPhones.
enum CoreTexts {
    static func table(_ code: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let bundle = Bundle(url: url),
              let file = bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code),
              let table = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return table
    }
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
    let text = FundLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text == key, FundLanguage.bundle != .main {
        // Fehlt ein Schlüssel in der gewählten Sprache, lieber Englisch zeigen als den Schlüssel.
        return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil)
    }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: FundLanguage.locale, arguments: args)
}

/// Text mit Anzahl: Bei genau einem Stück gilt die Fassung `<schlüssel>.one`, damit nie „1 Stücke“ dasteht.
/// Andere Mehrzahlformen gibt es nicht; polnische Texte sind deshalb so gebaut, dass die Zahl am Ende steht („przedmioty: 5“).
func TZ(_ key: String, _ count: Int, _ args: CVarArg...) -> String {
    String(format: T(count == 1 ? key + ".one" : key), locale: FundLanguage.locale, arguments: args)
}

/// Datum in der Sprache der App (nicht des iPhones), für Berichte, Listen und Tabellen.
enum Datum {
    static func lang(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FundLanguage.locale, calendar: calendar))
    }

    static func kurz(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        date.formatted(Date.FormatStyle(date: .numeric, time: .omitted, locale: FundLanguage.locale, calendar: calendar))
    }

    /// Grundform für eigene Zusammenstellungen (Tag, Monat, Jahr): Sprache der App, immer gregorianisch.
    static var stil: Date.FormatStyle { Date.FormatStyle(locale: FundLanguage.locale, calendar: TextLanguage.calendar) }
}

/// Geldbeträge in der Sprache der App (nicht des iPhones): Der Kern nimmt sonst die Region des Geräts, und ein französischer Text zeigt „1.090 €“.
/// In dieser App immer diese beiden statt `Money.format` und `Money.range` verwenden: `Money.range` setzt das Zeichen auch dort mitten in
/// die Spanne, wo es vorn steht („150–€400“).
enum Geld {
    /// Genau: 12,50 bleibt 12,50; ganze Beträge stehen ohne Nachkommastellen da.
    static func format(_ value: Double, currency: String = "EUR") -> String {
        Money.format(value, currency: currency, cents: hatCent(value), locale: FundLanguage.locale)
    }

    /// Für gerechnete Beträge aus Schätzungen: auf ganze Beträge gerundet, damit keine Scheingenauigkeit entsteht.
    static func grob(_ value: Double, currency: String = "EUR") -> String { format(value.rounded(), currency: currency) }

    static func hatCent(_ value: Double) -> Bool {
        value.isFinite && abs(value) < 1_000_000_000 && Int((value * 100).rounded()) % 100 != 0
    }

    /// Spanne wie „150–400 €“, „€150–400“ oder „€ 150–400“, ohne Nachkommastellen.
    static func range(_ estimate: PriceEstimate) -> String {
        let value = estimate.normalized
        return spanne(Money.format(value.low, currency: value.currency, locale: FundLanguage.locale),
                      Money.format(value.high, currency: value.currency, locale: FundLanguage.locale))
    }

    /// Setzt zwei Beträge in der Schreibweise des Systems zusammen: Was vor der ersten Ziffer steht, nur vor dem kleinen Betrag, was nach
    /// der letzten Ziffer steht, nur hinter dem großen. So steht das Zeichen je Sprache an seiner Stelle und nie nach dem Strich.
    static func spanne(_ low: String, _ high: String) -> String {
        guard let ende = low.lastIndex(where: { $0.isNumber }), let anfang = high.firstIndex(where: { $0.isNumber }) else {
            return low + "–" + high
        }
        return String(low[...ende]) + "–" + String(high[anfang...])
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(FundLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(FundLanguage.locale)) }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(FundLanguage.key) private var language = ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { FundLanguage.choose($0); language = $0 })) {
            Text(T("profile.language.system")).tag("")
            ForEach(FundLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
    }
}
