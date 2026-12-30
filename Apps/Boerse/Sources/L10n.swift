import Foundation
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum AppSprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "app.language"
    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihrer eigenen Sprache (wird nicht übersetzt).
    static func nativeName(_ code: String) -> String {
        switch code {
        case "de": return "Deutsch"
        case "en": return "English"
        case "fr": return "Français"
        case "es": return "Español"
        case "it": return "Italiano"
        case "pt": return "Português"
        case "nl": return "Nederlands"
        case "pl": return "Polski"
        default: return code
        }
    }

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return supported.contains(value) ? value : ""
    }

    /// Tatsächlich angezeigte Sprache.
    static var code: String {
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        chosen.isEmpty ? Locale.autoupdatingCurrent : Locale(identifier: chosen)
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.locale, arguments: args)
}

/// Wörter in der richtigen Zahl: „1 Beleg“, „16 Belege“; Polnisch kennt dazwischen eine eigene Form für 2 bis 4.
enum Anzahl {
    static func form(_ n: Int, sprache: String) -> String {
        if n == 1 || (n == 0 && sprache == "fr") { return "one" }
        if sprache == "pl", (2...4).contains(n % 10), !(12...14).contains(n % 100) { return "few" }
        return "many"
    }

    static func text(_ n: Int, _ schluessel: String) -> String {
        T(schluessel + "." + form(n, sprache: AppSprache.code), String(n))
    }
}

/// „+ 5 Stück“, „1 title“: Zahl vor dem Wort und die Einzahl, wo es eine gibt, überall gleich geschrieben.
enum Stueckzahl {
    static func text(_ wert: Double, vorzeichen: String = "", sprache: String = AppSprache.code) -> String {
        let betrag = abs(wert), eins = sprache == "fr" ? betrag < 2 : betrag == 1
        return T(eins ? "position.piece" : "position.pieces", vorzeichen + betrag.eingabe)
    }
}

/// Tausender werden in jeder Sprache getrennt, auch bei vier Stellen (Spanisch, Polnisch und Portugiesisch lassen das sonst weg).
enum Tausender {
    static func trenne(_ text: String, locale: Locale = AppSprache.locale) -> String {
        var zeichen = locale.groupingSeparator ?? ""
        var ergebnis = text
        // Leerraum als Trenner immer geschützt. U+00A0, weil Sora und Figtree den schmalen Abstand U+202F nicht kennen:
        // Die Ersatzschrift macht ihn neben großen Ziffern breiter statt schmaler.
        if zeichen.isEmpty || zeichen.allSatisfy(\.isWhitespace) {
            zeichen = "\u{00A0}"
            ergebnis = ergebnis.replacingOccurrences(of: "(?<=\\d)[\u{202F}\u{0020}\u{2009}](?=\\d{3}(?!\\d))", with: zeichen, options: .regularExpression)
        }
        return ergebnis.replacingOccurrences(of: "(?<!\\d)(\\d)(\\d{3})(?!\\d)", with: "$1" + NSRegularExpression.escapedTemplate(for: zeichen) + "$2",
                                             options: .regularExpression)
    }
}

extension String {
    /// Erster Buchstabe groß.
    var satzanfang: String { prefix(1).uppercased(with: AppSprache.locale) + dropFirst() }

    /// Nur zum Anzeigen: Um jeden Bindestrich steht ein unsichtbares Verbindungszeichen, sonst bräche „All-World“ im Wort um.
    var festeStriche: String { replacingOccurrences(of: "-", with: "\u{2060}-\u{2060}") }

    /// Nur zum Anzeigen: Hier darf nichts umbrechen, z. B. „Stand 18.12.2026“.
    var zusammen: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { Tausender.trenne(formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { Tausender.trenne(formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale))) }
}

extension Calendar {
    /// Jahr, Monat und Tag zählt die App immer gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien oder Thailand) anders zählt:
    /// Belege, Steuerjahr und Freibetrag tun es auch. Zeitzone und erster Wochentag bleiben die des iPhones.
    static var app: Calendar { TextLanguage.calendar }
}

extension Date {
    /// Tag und Monat ohne Jahr, z. B. „18.11.“.
    var tagMonat: String { local(.dateTime.day().month(.defaultDigits)) }

    /// „Stand 18.12.2026“ am Zeilenanfang; mitten im Satz schreiben die meisten Sprachen es klein.
    var stand: String { T("depot.asof", local(date: .numeric, time: .omitted)).satzanfang }

    /// Datum in der gewählten Sprache, z. B. `night.local(.dateTime.weekday(.wide))`.
    func local(_ style: Date.FormatStyle) -> String {
        var gregorianisch = style.locale(AppSprache.locale)
        gregorianisch.calendar = .app
        return formatted(gregorianisch)
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        local(Date.FormatStyle(date: date, time: time))
    }
}

/// „Beträge ausblenden“ (Auge oben im Depot): alle Geldbeträge erscheinen als „•••“, Prozente bleiben sichtbar.
enum BetraegeAusblenden {
    static let key = "hideAmounts"
    static var aktiv: Bool { UserDefaults.standard.bool(forKey: key) }
    static let platzhalter = "•••"
}

extension Double {
    /// Geldbetrag in der Währung des gewählten Landes, z. B. "2.960,50 €".
    var geld: String {
        if BetraegeAusblenden.aktiv { return BetraegeAusblenden.platzhalter }
        return geldImmer
    }

    /// Wie `geld`, auch bei ausgeblendeten Beträgen (nur für Musterbilder ohne eigene Daten).
    var geldImmer: String { Tausender.trenne(formatted(.currency(code: Steuerland.aktuell.waehrung).locale(AppSprache.locale))) }

    /// Geldbetrag ohne Nachkommastellen, z. B. "26.275 €".
    var geldGanz: String {
        if BetraegeAusblenden.aktiv { return BetraegeAusblenden.platzhalter }
        return Tausender.trenne(formatted(.currency(code: Steuerland.aktuell.waehrung).precision(.fractionLength(0)).locale(AppSprache.locale)))
    }

    /// Prozentwert (0–100) mit einer Nachkommastelle, z. B. "20,2 %".
    var prozent: String {
        (self / 100).formatted(.percent.precision(.fractionLength(1)).locale(AppSprache.locale))
    }

    /// Volle Genauigkeit zum Bearbeiten (Bruchstücke wie 0,587312).
    var genau: String { genau() }

    func genau(locale: Locale = AppSprache.locale) -> String {
        formatted(.number.precision(.fractionLength(0...8)).grouping(.never).locale(locale))
    }

    /// Geldbetrag oder Kurs im Eingabefeld, ohne Währung, z. B. „2.960,50“. Getrennt werden nur die Tausender vor dem Komma.
    func feld(_ stellen: ClosedRange<Int> = 2...2, locale: Locale = AppSprache.locale) -> String {
        let text = formatted(.number.precision(.fractionLength(stellen)).locale(locale)), komma = locale.decimalSeparator ?? ","
        let teile = text.components(separatedBy: komma)
        return teile.count == 2 ? Tausender.trenne(teile[0], locale: locale) + komma + teile[1] : Tausender.trenne(text, locale: locale)
    }

    /// Kurs mit Währung und allen Stellen, die er hat, z. B. „466,7333 €“.
    var kursGenau: String { formatted(.currency(code: Steuerland.aktuell.waehrung).precision(.fractionLength(2...4)).locale(AppSprache.locale)) }

    /// Betrag im Eingabefeld mit Tausenderpunkt, ohne Währung, z. B. „1.000“.
    var betragsEingabe: String { feld(0...2) }

    /// Zahl zum Bearbeiten in einem Eingabefeld (ohne Tausenderpunkt), z. B. "118,42".
    var eingabe: String {
        formatted(.number.precision(.fractionLength(0...4)).grouping(.never).locale(AppSprache.locale))
    }
}
