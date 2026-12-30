import Foundation
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum AppLanguage {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Montag“ / „lundi“).
    static var locale: Locale {
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current)
    }

    /// Grundform für Datum und Wochentag: Sprache der App, immer gregorianisch (Region Saudi-Arabien führt sonst den islamischen
    /// Kalender, und im Plan stünde „10“ für den 30. Dezember).
    static var dateStyle: Date.FormatStyle { Date.FormatStyle(locale: locale, calendar: TextLanguage.calendar) }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    /// Die Kern-Seiten (Fragebogen, Bezahlseite) folgen der Sprachwahl und sprechen von Importen statt Auswertungen.
    /// Vor dem Zeichnen aufrufen (App-Start und Sprachwechsel).
    static func syncCore() {
        var texts = [
            "onboarding.price.nofree": T("core.price"),
            "onboarding.price.nofree.trial": T("core.price.trial"),
            "onboarding.price.nofree.unknown": T("core.price.unknown"),
            "paywall.pending.message": T("core.pending"),
            "paywall.col.premium": "Plus"
        ]
        if current == "de" { texts.merge(formalGerman) { _, own in own } }
        if current == "fr" { texts.merge(roundApostrophes("fr")) { own, _ in own } }
        CoreText.apply(language: current, overrides: texts)
        // Das Teilen-Blatt läuft als eigenes Programm und kennt die Sprachwahl nur über die App-Gruppe.
        SharedInbox().language = current
    }

    /// Texte des Kerns mit geradem Apostroph (l'essai), hier mit dem runden der App (l’essai). Der Kern bleibt, wie er ist.
    static func roundApostrophes(_ language: String) -> [String: String] {
        guard let kern = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap({ Bundle(url: $0) }),
              let file = kern.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let texts = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return texts.filter { $0.value.contains("'") }.mapValues { $0.replacingOccurrences(of: "'", with: "’") }
    }

    /// Der Kern sagt „du“, CookTab auf Deutsch „Sie“.
    private static let formalGerman = [
        "paywall.unavailable": "Die Abos konnten gerade nicht geladen werden. Bitte prüfen Sie Ihre Internetverbindung.",
        "trial.reminder.detail": "Wir erinnern Sie per Mitteilung, dass der Test bald endet.",
        "trial.reminder.detail.ask": "Wenn Sie Mitteilungen erlauben, erinnern wir Sie, dass der Test bald endet.",
        "trial.notification": "Ihr Gratis-Test endet bald. Wenn Sie nicht weitermachen möchten, kündigen Sie spätestens 24 Stunden vor dem Ende: iPhone-Einstellungen, Ihr Name, Abonnements.",
        "paywall.trialNote": "Wir erinnern Sie an Tag %d per Mitteilung, bevor der Gratis-Test endet.",
        "paywall.trialNote.ask": "Wenn Sie Mitteilungen erlauben, erinnern wir Sie an Tag %d, bevor der Gratis-Test endet."
    ]

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: current, ofType: "lproj"), let b = Bundle(path: path) { return b }
        return .main
    }
}

/// Text in der Sprache eines Rezepts (Einheiten); nil = Sprache der App.
func T(_ key: String, in language: String?) -> String {
    guard let language, language != AppLanguage.current, let path = Bundle.main.path(forResource: language, ofType: "lproj"),
          let bundle = Bundle(path: path) else { return T(key) }
    return bundle.localizedString(forKey: key, value: nil, table: nil)
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

/// Text mit einer Anzahl als erstem Platzhalter: bei genau 1 die Einzahl (`<key>.one`), sonst der Text selbst.
/// Die polnischen Texte nennen die Zahl hinter einem Doppelpunkt („Porcje: 5“) und brauchen keine weiteren Formen.
func TN(_ key: String, _ count: Int) -> String {
    if count == 1 {
        let one = key + ".one"
        if T(one) != one { return T(one, count) }
    }
    return T(key, count)
}

extension String {
    /// Kein Wort steht allein in der letzten Zeile: Die letzten Wörter (zusammen mindestens 14 Zeichen) bleiben beieinander.
    var ohneWaise: String {
        var words = components(separatedBy: " ")
        var tail = words.popLast() ?? ""
        while tail.count < 14, let word = words.popLast() { tail = word + "\u{00A0}" + tail }
        return (words + [tail]).joined(separator: " ")
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}
