import SwiftUI
import UIKit

/// Eine Farbe mit Wert für Hell und Dunkel (als 0xRRGGBB).
struct HTFarbPaar {
    let hell: UInt32
    let dunkel: UInt32

    init(_ hell: UInt32, _ dunkel: UInt32) {
        self.hell = hell
        self.dunkel = dunkel
    }

    /// Gleicher Wert in Hell und Dunkel.
    init(_ beide: UInt32) {
        self.hell = beide
        self.dunkel = beide
    }
}

/// Ein vollständiger Grundstil: Farben, Schriften (PostScript-Namen), Ecken, Strichstärke.
/// Quelle der Werte: `entwuerfe/quellen/stile.json` (Hell) und `entwuerfe/platz1-fuer-bau.md` (Dunkel für Statuslampen).
struct HTStilSatz {
    let name: String
    /// Hintergrund (bg).
    let grund: HTFarbPaar
    /// Text (fg).
    let text: HTFarbPaar
    /// Nebentext (mute).
    let leise: HTFarbPaar
    /// Fläche von Wippschalter, Tasten, Hauptknopf (ac).
    let akzent: HTFarbPaar
    /// Schrift auf der Akzent-Fläche (on-ac).
    let aufAkzent: HTFarbPaar
    /// Anzeige-Feld, „aus“-Hälfte des Wippschalters, Fahrkarte (card).
    let feld: HTFarbPaar
    /// Rahmen und Leitungen (line).
    let linie: HTFarbPaar
    /// Trennlinien, Tunnel-aus-Strecke (hair).
    let haar: HTFarbPaar
    /// Leuchte grün (ok).
    let gut: HTFarbPaar
    /// Leuchte bernstein (ac2).
    let vorsicht: HTFarbPaar
    /// Leuchte rot, Warn-Rahmen und kurzer Warntext (warn).
    let schlecht: HTFarbPaar

    /// Titel-Schrift (fett / halbfett), Text-Schrift (normal / mittel / fett), Zahlen-Schrift (normal / halbfett).
    let titelFett: String
    let titelHalbfett: String
    let textNormal: String
    let textMittel: String
    let textFett: String
    let monoNormal: String
    let monoHalbfett: String

    /// Eckenradius und Strichstärke der Strecke.
    let radius: CGFloat
    let strecke: CGFloat

    /// Leichter Grundstil (Regel 22:55 „leicht und modern“): Hauptknopf ohne Rahmen/Unterkante mit weichem Schatten,
    /// runde Schiebeschalter, Wippschalter als breiter Knopf, große Zahlen in leichter Schrift.
    var leicht = false
    /// Rahmenstärke von Knöpfen und Feldern.
    var rahmen: CGFloat = 2
    /// Unterkante der Taste (0 = keine).
    var unterkante: CGFloat = 6
    /// Schrift für große Zahlen (Zählwerk, Preis); nil = Zahlen-Schrift.
    var zahlLeicht: String?
}

extension HTStilSatz {
    /// Platz 1 Fassung 2 nach Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12. 23:25): „Stillgrau“ – Weiß, hellgraue Flächen,
    /// Grafit als Markenfarbe (Familie Schwarz/Monochrom), Limette nur als kleiner Punkt für „geschützt“, iOS-Systemschrift (SF Pro) mit
    /// großen leichten Zahlen. Grün/Rot nur als Status-Ampel. Werte: `entwuerfe/quellen/stile.py` (Stillgrau, Schrift auf SF Pro umgestellt).
    /// Die Schriftnamen gibt es absichtlich nicht als Datei → die App nimmt die Systemschrift im angegebenen Gewicht.
    static let stillgrau = HTStilSatz(
        name: "Stillgrau",
        grund: HTFarbPaar(0xFFFFFF, 0x0B0B0F),
        text: HTFarbPaar(0x17181B, 0xF2F2F4),
        leise: HTFarbPaar(0x5A636B, 0xA6ABB3),
        akzent: HTFarbPaar(0x17181B, 0xF2F2F4),
        aufAkzent: HTFarbPaar(0xFFFFFF, 0x0B0B0F),
        feld: HTFarbPaar(0xF6F7F9, 0x16171C),
        linie: HTFarbPaar(0xE2E3E6, 0x2A2B31),
        haar: HTFarbPaar(0xECEDF0, 0x1F2026),
        gut: HTFarbPaar(0x5AA50F, 0xB8E04A),
        vorsicht: HTFarbPaar(0xE8A33D, 0xF0B455),
        schlecht: HTFarbPaar(0xD92D2A, 0xFF6B6F),
        titelFett: "System-Semibold",
        titelHalbfett: "System-Medium",
        textNormal: "System-Regular",
        textMittel: "System-Medium",
        textFett: "System-Semibold",
        monoNormal: "AzeretMono-Light",
        monoHalbfett: "AzeretMono-Medium",
        radius: 16,
        strecke: 2,
        leicht: true,
        rahmen: 1,
        unterkante: 0,
        zahlLeicht: "System-Light"
    )

    /// Vorläufiger Platz 1 bis 14.12. 23:25 (grüner Akzent – nach Projektstandard Design als Markenfarbe nicht mehr erlaubt): „Klarlicht“ – Weiß, Haarlinien, ein grüner Akzent,
    /// große leichte Zahlen (SUSE Light). Werte: `entwuerfe/quellen/stile.py`. Schriften liegen in `Resources/Fonts`.
    static let klarlicht = HTStilSatz(
        name: "Klarlicht",
        grund: HTFarbPaar(0xFFFFFF, 0x0F1413),
        text: HTFarbPaar(0x0E1A17, 0xE8EEEC),
        leise: HTFarbPaar(0x66736F, 0x9AA7A3),
        akzent: HTFarbPaar(0x0E9F6E, 0x14B47F),
        aufAkzent: HTFarbPaar(0xFFFFFF),
        feld: HTFarbPaar(0xF3F6F5, 0x1A2120),
        linie: HTFarbPaar(0xD9E1DE, 0x2C3533),
        haar: HTFarbPaar(0xE8EDEB, 0x222A28),
        gut: HTFarbPaar(0x0E9F6E, 0x2BC48F),
        vorsicht: HTFarbPaar(0xE8A33D, 0xF0B455),
        schlecht: HTFarbPaar(0xE0483E, 0xFF6B60),
        titelFett: "SUSE-SemiBold",
        titelHalbfett: "SUSE-Medium",
        textNormal: "SUSE-Regular",
        textMittel: "SUSE-Medium",
        textFett: "SUSE-SemiBold",
        monoNormal: "AzeretMono-Light",
        monoHalbfett: "AzeretMono-Medium",
        radius: 18,
        strecke: 2,
        leicht: true,
        rahmen: 1,
        unterkante: 0,
        zahlLeicht: "SUSE-Light"
    )

    /// Fassung 1 (bis 14.12. 23:30 gebaut, nach Regel 22:55 zu schwer): „Statuslampen“ (Gehäusegrau, Leuchten, Wipp- und Schiebeschalter). Schriften liegen in `Resources/Fonts`.
    static let statuslampen = HTStilSatz(
        name: "Statuslampen",
        grund: HTFarbPaar(0xDDE0E3, 0x17191B),
        text: HTFarbPaar(0x16181A, 0xE9ECEE),
        leise: HTFarbPaar(0x4A5056, 0xA3AAB1),
        akzent: HTFarbPaar(0x16181A, 0xE9ECEE),
        aufAkzent: HTFarbPaar(0xF2F4F5, 0x17191B),
        feld: HTFarbPaar(0xECEEF0, 0x232629),
        linie: HTFarbPaar(0x16181A, 0xE9ECEE),
        haar: HTFarbPaar(0xB4BAC0, 0x3A3F44),
        gut: HTFarbPaar(0x1E9E4A),
        vorsicht: HTFarbPaar(0xF29100),
        schlecht: HTFarbPaar(0xB3241D, 0xFF5A4E),
        titelFett: "BaiJamjuree-Bold",
        titelHalbfett: "BaiJamjuree-SemiBold",
        textNormal: "Geologica-Regular",
        textMittel: "Geologica-Medium",
        textFett: "Geologica-Bold",
        monoNormal: "SometypeMono-Regular",
        monoHalbfett: "SometypeMono-SemiBold",
        radius: 4,
        strecke: 4
    )

    /// Weitere Grundstile aus der Auswahl (nur Hell-Werte vorhanden; Schriften nicht eingebunden → Systemschrift).
    static let schaltplan = HTStilSatz(
        name: "Schaltplan",
        grund: HTFarbPaar(0xF1F2EE), text: HTFarbPaar(0x15171A), leise: HTFarbPaar(0x55595F),
        akzent: HTFarbPaar(0xC2381A), aufAkzent: HTFarbPaar(0xFFFFFF), feld: HTFarbPaar(0xE4E6E1),
        linie: HTFarbPaar(0x15171A), haar: HTFarbPaar(0xC9CCC5), gut: HTFarbPaar(0x15171A),
        vorsicht: HTFarbPaar(0x15171A), schlecht: HTFarbPaar(0xC2381A),
        titelFett: "AnekLatin-ExtraBold", titelHalbfett: "AnekLatin-SemiBold",
        textNormal: "SplineSans-Regular", textMittel: "SplineSans-Medium", textFett: "SplineSans-Bold",
        monoNormal: "VictorMono-Regular", monoHalbfett: "VictorMono-SemiBold",
        radius: 0, strecke: 3
    )

    static let zimmerkarte = HTStilSatz(
        name: "Zimmerkarte",
        grund: HTFarbPaar(0xFF7A5C), text: HTFarbPaar(0x17130F), leise: HTFarbPaar(0x4A2016),
        akzent: HTFarbPaar(0x17130F), aufAkzent: HTFarbPaar(0xFF7A5C), feld: HTFarbPaar(0xFFD9CE),
        linie: HTFarbPaar(0x17130F), haar: HTFarbPaar(0xE0543A), gut: HTFarbPaar(0xFFFFFF),
        vorsicht: HTFarbPaar(0xFFFFFF), schlecht: HTFarbPaar(0x17130F),
        titelFett: "WixMadeforDisplay-ExtraBold", titelHalbfett: "WixMadeforDisplay-Bold",
        textNormal: "WixMadeforText-Regular", textMittel: "WixMadeforText-SemiBold", textFett: "WixMadeforText-Bold",
        monoNormal: "UbuntuSansMono-Regular", monoHalbfett: "UbuntuSansMono-SemiBold",
        radius: 16, strecke: 5
    )

    static let abfahrtstafel = HTStilSatz(
        name: "Abfahrtstafel",
        grund: HTFarbPaar(0x0C0C0D), text: HTFarbPaar(0xF3F1EC), leise: HTFarbPaar(0x94959A),
        akzent: HTFarbPaar(0xFFB21C), aufAkzent: HTFarbPaar(0x0C0C0D), feld: HTFarbPaar(0x18191B),
        linie: HTFarbPaar(0xFFB21C), haar: HTFarbPaar(0x2E2F33), gut: HTFarbPaar(0xFFB21C),
        vorsicht: HTFarbPaar(0xFF7A2F), schlecht: HTFarbPaar(0xFF4A3D),
        titelFett: "Doto-Black", titelHalbfett: "Doto-Bold",
        textNormal: "RadioCanadaBig-Regular", textMittel: "RadioCanadaBig-Medium", textFett: "RadioCanadaBig-Bold",
        monoNormal: "Doto-Bold", monoHalbfett: "Doto-Black",
        radius: 0, strecke: 4
    )

    static let patchfeld = HTStilSatz(
        name: "Patchfeld",
        grund: HTFarbPaar(0xE9ECEF), text: HTFarbPaar(0x111315), leise: HTFarbPaar(0x565E66),
        akzent: HTFarbPaar(0xC8266D), aufAkzent: HTFarbPaar(0xFFFFFF), feld: HTFarbPaar(0xFFFFFF),
        linie: HTFarbPaar(0x111315), haar: HTFarbPaar(0xC3C9CF), gut: HTFarbPaar(0x0096CF),
        vorsicht: HTFarbPaar(0x0096CF), schlecht: HTFarbPaar(0xC8401A),
        titelFett: "RedditSansCondensed-ExtraBold", titelHalbfett: "RedditSansCondensed-SemiBold",
        textNormal: "RedditSans-Regular", textMittel: "RedditSans-Medium", textFett: "RedditSans-Bold",
        monoNormal: "RedditMono-Regular", monoHalbfett: "RedditMono-SemiBold",
        radius: 8, strecke: 5
    )

    static let alle: [HTStilSatz] = [stillgrau, klarlicht, statuslampen, schaltplan, zimmerkarte, abfahrtstafel, patchfeld]
}

/// Einzige Stelle für Farben, Schriften, Abstände und Radien der App.
/// Regeln (SOLL „Kein KI-Look“ + „Grundstil leicht und modern“): keine Verläufe, keine Karten-Stapel, keine Symbole im Kreis;
/// Haarlinien statt Rahmen, Schatten nur weich am Hauptknopf, Status als kleiner Punkt immer mit Wort.
enum HTStyle {
    /// Aktiver Grundstil. Ein Wechsel ist nur dieser eine Wert.
    static let aktiv: HTStilSatz = .stillgrau

    enum Farbe {
        static let grund = farbe(HTStyle.aktiv.grund)
        static let flaeche = farbe(HTStyle.aktiv.feld)
        static let text = farbe(HTStyle.aktiv.text)
        static let leise = farbe(HTStyle.aktiv.leise)
        static let linie = farbe(HTStyle.aktiv.linie)
        static let haar = farbe(HTStyle.aktiv.haar)
        static let akzent = farbe(HTStyle.aktiv.akzent)
        static let aufAkzent = farbe(HTStyle.aktiv.aufAkzent)
        static let gut = farbe(HTStyle.aktiv.gut)
        static let warnung = farbe(HTStyle.aktiv.vorsicht)
        static let schlecht = farbe(HTStyle.aktiv.schlecht)
        static let streckeAus = farbe(HTStyle.aktiv.haar)
        /// Leere Röhre (Markenzeichen, D1).
        static let roehre = farbe(HTFarbPaar(0xE6EAEE, 0x26282E))
        /// Umriss des Tagestunnels, solange nichts war.
        static let tagRand = farbe(HTFarbPaar(0xD5DAE0, 0x3A3E47))
        /// Innenraum der Röhre im Aufbau und nach einem Fehler: ohne Farbe, weil noch nichts geschützt ist.
        static let roehreBau = farbe(HTFarbPaar(0xF1F3F5, 0x1B1C22))
        /// Innenraum der geschlossenen Röhre.
        static let roehreInnen = farbe(HTFarbPaar(0xEEF7E4, 0x1D2A10))
        /// Licht im Fenster: das Haus ist erreicht. Dieses Gelb kommt sonst nirgends vor.
        static let licht = farbe(HTFarbPaar(0xFFC93C))
        /// Noch nicht gebaute Wand.
        static let offeneWand = farbe(HTFarbPaar(0xAEB7C0, 0x5B616B))
        /// Haus, das nicht erreicht wurde.
        static let fern = farbe(HTFarbPaar(0x9AA3AD, 0x737A85))
        /// Weicher Schatten (nur Hauptknopf).
        static let schatten = Color.black.opacity(0.08)

        static func ampel(_ a: Ampel) -> Color {
            switch a {
            case .gruen: return gut
            case .gelb: return warnung
            case .rot: return schlecht
            }
        }

        private static func farbe(_ paar: HTFarbPaar) -> Color {
            let hell = uiFarbe(paar.hell)
            let dunkel = uiFarbe(paar.dunkel)
            return Color(uiColor: UIColor(dynamicProvider: { merkmale in
                merkmale.userInterfaceStyle == .dark ? dunkel : hell
            }))
        }

        private static func uiFarbe(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255.0,
                    green: CGFloat((hex >> 8) & 0xFF) / 255.0,
                    blue: CGFloat(hex & 0xFF) / 255.0,
                    alpha: 1.0)
        }
    }

    /// Schriften wachsen mit Dynamic Type. Die Systemschrift tut das nur als Textstil: Eine feste Punktgröße blieb bei jeder
    /// Einstellung gleich klein (Designprüfung 22.12.2026). Nur die sehr großen Zahlen (ab 40 pt) bleiben fest.
    enum Schrift {
        // Titel (Bai Jamjuree)
        static let ort = kopfSchrift(HTStyle.aktiv.titelFett, 22, .title2, .bold)
        static let titel = kopfSchrift(HTStyle.aktiv.titelFett, 24, .title2, .bold)
        static let titelGross = kopfSchrift(HTStyle.aktiv.titelFett, 26, .title, .bold)
        static let frage = kopfSchrift(HTStyle.aktiv.titelFett, 23, .title2, .bold)
        static let zielName = kopfSchrift(HTStyle.aktiv.titelFett, 19, .title3, .bold)
        static let preis = kopfSchrift(HTStyle.aktiv.zahlLeicht ?? HTStyle.aktiv.titelFett, 52, .largeTitle, HTStyle.aktiv.leicht ? .light : .bold)
        /// Preis auf dem kleinen iPhone.
        static let preisKlein = kopfSchrift(HTStyle.aktiv.zahlLeicht ?? HTStyle.aktiv.titelFett, 36, .largeTitle, HTStyle.aktiv.leicht ? .light : .bold)
        static let zahlTag = kopfSchrift(HTStyle.aktiv.zahlLeicht ?? HTStyle.aktiv.titelFett, 52, .largeTitle, .light)
        static let taste = kopfSchrift(HTStyle.aktiv.titelFett, 19, .headline, .bold)
        static let knopf = kopfSchrift(HTStyle.aktiv.titelFett, 15, .subheadline, .bold)
        static let knopfKlein = kopfSchrift(HTStyle.aktiv.titelHalbfett, 13, .footnote, .semibold)

        // Text (Geologica)
        static let satz = textSchrift(HTStyle.aktiv.textNormal, 17, .body, .regular)
        static let zeile = textSchrift(HTStyle.aktiv.textNormal, 15, .body, .regular)
        static let zeileStark = textSchrift(HTStyle.aktiv.textFett, 15, .body, .bold)
        static let zeileMittel = textSchrift(HTStyle.aktiv.textMittel, 15, .body, .medium)
        static let regel = textSchrift(HTStyle.aktiv.textNormal, 16, .body, .regular)
        static let regelStark = textSchrift(HTStyle.aktiv.textFett, 16, .body, .bold)
        static let klein = textSchrift(HTStyle.aktiv.textNormal, 13, .footnote, .regular)
        static let kleinStark = textSchrift(HTStyle.aktiv.textFett, 13, .footnote, .bold)
        static let mini = textSchrift(HTStyle.aktiv.textNormal, 13, .caption, .regular)
        static let miniStark = textSchrift(HTStyle.aktiv.textFett, 13, .caption, .bold)
        static let abschnitt = textSchrift(HTStyle.aktiv.textMittel, 14, .subheadline, .medium)
        static let station = textSchrift(HTStyle.aktiv.textMittel, 15, .subheadline, .medium)
        static let streckenText = textSchrift(HTStyle.aktiv.textFett, 13, .footnote, .bold)
        static let reiter = textSchrift(HTStyle.aktiv.textMittel, 13, .caption2, .medium)
        static let reiterAktiv = textSchrift(HTStyle.aktiv.textFett, 13, .caption2, .bold)

        // Zahlen und Herkunft (Sometype Mono)
        static let etikett = monoSchrift(HTStyle.aktiv.monoNormal, 13, .caption2, .regular)
        /// Uhrzeiten im Tagebuch: Textschrift mit gleich breiten Ziffern.
        static let uhrzeit = textSchrift(HTStyle.aktiv.textNormal, 15, .subheadline, .regular).monospacedDigit()
        static let zahl = monoSchrift(HTStyle.aktiv.monoHalbfett, 20, .title3, .semibold)
        static let zaehlwerk = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 64, .largeTitle, .light) }
            ?? monoSchrift(HTStyle.aktiv.monoHalbfett, 64, .largeTitle, .semibold)
        /// Großer leichter Ortsname/Titel auf dem Start (nur leichte Stile; sonst wie `ort`).
        static let ortGross = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 34, .largeTitle, .light) } ?? ort
        /// Dieselbe Aussage auf dem kleinen iPhone: eine Zeile statt zwei.
        static let ortMittel = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 28, .title, .light) } ?? ort
        /// „Verbunden“ über der großen Dauer.
        static let zustandKlein = textSchrift(HTStyle.aktiv.textMittel, 20, .title3, .medium)
        /// „Bin ich gerade geschützt?“
        static let schutz = textSchrift(HTStyle.aktiv.textFett, 17, .body, .semibold)
        /// Großer leichter Name des Standard-Ziels („Meine Zuhause“).
        static let zielGross = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 46, .largeTitle, .light) } ?? titelGross
        /// Dasselbe eine Stufe kleiner, wenn der Name sonst mitten im Wort bräche (kleines iPhone).
        static let zielMittel = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 34, .largeTitle, .light) } ?? titelGross
        /// Große leichte Ziffer der nummerierten Schritte beim Einrichten (Astra 4-a).
        static let schrittNummer = HTStyle.aktiv.zahlLeicht.map { kopfSchrift($0, 26, .title, .light) } ?? titel
        /// Urteil in einem Satz (WLAN-Prüfung) und die drei Aussagen vor dem Einrichten.
        static let urteil = kopfSchrift(HTStyle.aktiv.titelHalbfett, 28, .title, .semibold)
        static let grosseAussage = kopfSchrift(HTStyle.aktiv.titelHalbfett, 24, .title2, .semibold)
        /// Dauer der laufenden Verbindung.
        static let dauer = kopfSchrift(HTStyle.aktiv.zahlLeicht ?? HTStyle.aktiv.titelFett, 52, .largeTitle, .light)
        /// Titel einer Zeile (Befund, Schritt, weiteres Zuhause).
        static let aussage = textSchrift(HTStyle.aktiv.textFett, 17, .body, .bold)
        static let zeilenTitel = textSchrift(HTStyle.aktiv.textMittel, 16, .body, .medium)
        /// Herkunft einer Aussage („gemessen“, „vermutet“) in Grotesk statt Mono, gut lesbar.
        static let herkunft = textSchrift(HTStyle.aktiv.textMittel, 13, .footnote, .medium)

        /// Textstil, der bei normaler Einstellung der gewünschten Größe am nächsten liegt; `nil` = große Zahl, feste Größe.
        static func systemStil(_ groesse: CGFloat) -> Font.TextStyle? {
            switch groesse {
            case ..<14: return .footnote
            case ..<16: return .subheadline
            case ..<17: return .callout
            case ..<19: return .body
            case ..<22: return .title3
            case ..<25: return .title2
            case ..<31: return .title
            case ..<40: return .largeTitle
            default: return nil
            }
        }

        private static func system(_ groesse: CGFloat, _ gewicht: Font.Weight, _ design: Font.Design = .default) -> Font {
            guard let stil = systemStil(groesse) else { return .system(size: groesse, weight: gewicht, design: design) }
            return .system(stil, design: design, weight: gewicht)
        }

        private static func vorhanden(_ name: String) -> Bool {
            UIFont(name: name, size: 12) != nil
        }

        private static func kopfSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name) ? Font.custom(name, size: groesse, relativeTo: stil) : system(groesse, gewicht)
        }

        private static func textSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name) ? Font.custom(name, size: groesse, relativeTo: stil) : system(groesse, gewicht)
        }

        private static func monoSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name)
                ? Font.custom(name, size: groesse, relativeTo: stil)
                : system(groesse, gewicht, .monospaced)
        }
    }

    enum Mass {
        static let rand: CGFloat = 20
        static let randFeld: CGFloat = 16
        static let abstand: CGFloat = 16
        static let eng: CGFloat = 8
        static let radius: CGFloat = HTStyle.aktiv.radius
        static let radiusEtikett: CGFloat = HTStyle.aktiv.leicht ? 6 : 2
        static let radiusTaste: CGFloat = HTStyle.aktiv.leicht ? 10 : 3
        static let linie: CGFloat = 1
        static let rahmen: CGFloat = HTStyle.aktiv.rahmen
        static let strecke: CGFloat = HTStyle.aktiv.strecke
        static let station: CGFloat = HTStyle.aktiv.leicht ? 12 : 24
        static let stationRahmen: CGFloat = HTStyle.aktiv.leicht ? 1.5 : 3
        static let leuchte: CGFloat = HTStyle.aktiv.leicht ? 8 : 12
        /// Halt auf der senkrechten Schritt-Linie (ohne / mit Nummer).
        static let halt: CGFloat = 12
        static let haltNummer: CGFloat = 22
        /// Einzug des Inhalts rechts der Schritt-Linie.
        static let haltEinzug: CGFloat = 34
        static let tastenUnterkante: CGFloat = HTStyle.aktiv.unterkante
        static let schalterBreite: CGFloat = HTStyle.aktiv.leicht ? 51 : 58
        static let schalterHoehe: CGFloat = HTStyle.aktiv.leicht ? 31 : 30
        static let symbol: CGFloat = 26
        static let symbolStrich: CGFloat = HTStyle.aktiv.leicht ? 1.5 : 2
        static let reiterHoehe: CGFloat = 50
        static let knopfHoehe: CGFloat = 58
        static let minZiel: CGFloat = 44
        /// Strichmuster der ungeschützten Strecke (3 Strich, 9 Lücke).
        static let strichMuster: [CGFloat] = HTStyle.aktiv.leicht ? [1, 7] : [3, 9]
    }
}

/// Beschriftung eines großen Knopfs: bei sehr großer Schrift eine Zeile mit höchstens 28 pt in 64 pt Höhe, damit der Knopf den Inhalt
/// darüber nicht verdrängt; sonst wie bisher.
struct HTKnopfText<Inhalt: View>: View {
    var hoehe: CGFloat = HTStyle.Mass.knopfHoehe
    @ViewBuilder let inhalt: Inhalt
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        let gross = schrift.isAccessibilitySize
        inhalt
            .font(HTStyle.Schrift.taste)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .lineLimit(gross ? 1 : 2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .padding(.horizontal, HTStyle.Mass.abstand)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: gross ? 64 : hoehe)
    }
}

extension View {
    /// Fester Bereich unten: Der Inhalt darüber läuft auf 24 pt in die Grundfarbe aus, statt mitten im Buchstaben zu enden.
    func htKnopfBereich() -> some View {
        background(HTStyle.Farbe.grund)
            .overlay(alignment: .top) {
                LinearGradient(colors: [HTStyle.Farbe.grund.opacity(0), HTStyle.Farbe.grund], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
            }
    }
}

/// Hauptknopf. Leicht: Akzentfläche, sanft gerundet, weicher Schatten, kein Rahmen.
/// Schwer (Fassung 1): Taste mit schwarzer Fläche, 2-pt-Rahmen, dicke Unterkante (gedrückt: dünn).
struct HTHauptKnopf: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        if HTStyle.aktiv.leicht {
            return AnyView(HTKnopfText { configuration.label }
                .foregroundStyle(aktiv ? HTStyle.Farbe.aufAkzent : HTStyle.Farbe.leise)
                .background(aktiv ? HTStyle.Farbe.akzent : HTStyle.Farbe.flaeche)
                .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous))
                .shadow(color: Color.black.opacity(aktiv ? 0.08 : 0), radius: 12, x: 0, y: 6)
                .opacity(configuration.isPressed ? 0.85 : 1)
                .scaleEffect(configuration.isPressed ? 0.99 : 1))
        }
        let unterkante = configuration.isPressed ? HTStyle.Mass.rahmen : HTStyle.Mass.tastenUnterkante
        let schwer = configuration.label
            .font(HTStyle.Schrift.taste)
            .multilineTextAlignment(.center)
            .foregroundStyle(aktiv ? HTStyle.Farbe.aufAkzent : HTStyle.Farbe.leise)
            .padding(.horizontal, HTStyle.Mass.abstand)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.knopfHoehe)
            .background(aktiv ? HTStyle.Farbe.akzent : HTStyle.Farbe.haar)
            .overlay(alignment: .bottom) {
                Rectangle().fill(HTStyle.Farbe.linie).frame(height: unterkante)
            }
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
        return AnyView(schwer)
    }
}

/// Zweiter Knopf: 2-pt-Rahmen, keine Fläche, volle Breite.
struct HTNebenKnopf: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HTStyle.Schrift.knopf)
            .multilineTextAlignment(.center)
            .foregroundStyle(HTStyle.Farbe.text)
            .padding(.horizontal, HTStyle.Mass.eng)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
            .background(configuration.isPressed ? HTStyle.Farbe.flaeche : Color.clear)
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
            .contentShape(Rectangle())
    }
}

/// Kleiner Rahmenknopf rechts in einer Zeile („Verbinden“, „Prüfen“).
struct HTZeilenKnopf: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(HTStyle.Schrift.knopfKlein)
            .foregroundStyle(HTStyle.Farbe.text)
            .padding(.horizontal, 10)
            .frame(minWidth: HTStyle.Mass.minZiel, minHeight: HTStyle.Mass.minZiel)
            .background(configuration.isPressed ? HTStyle.Farbe.flaeche : Color.clear)
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
            .contentShape(Rectangle())
    }
}

/// Schiebeschalter 58 × 30 pt, eckig: an = schwarzer Schieber rechts + grüne Leuchte links.
struct HTSchiebeschalter: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(alignment: .center, spacing: 14) {
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
                schalterBild(an: configuration.isOn)
                .frame(width: HTStyle.Mass.schalterBreite, height: HTStyle.Mass.schalterHoehe)
                .accessibilityHidden(true)
            }
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(Text(configuration.isOn ? T("common.on") : T("common.off")))
    }

    @ViewBuilder
    private func schalterBild(an: Bool) -> some View {
        if HTStyle.aktiv.leicht {
            // Leicht: runde Spur, weißer Knopf, an = Akzentfarbe (wie ein moderner Schalter, ohne Rahmen).
            ZStack(alignment: an ? .trailing : .leading) {
                Capsule().fill(an ? HTStyle.Farbe.akzent : HTStyle.Farbe.linie)
                Circle().fill(HTStyle.Farbe.grund)
                    .shadow(color: Color.black.opacity(0.12), radius: 2, x: 0, y: 1)
                    .padding(2)
            }
            .animation(.easeOut(duration: 0.15), value: an)
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                    .fill(HTStyle.Farbe.flaeche)
                RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                    .stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen)
                HStack(spacing: 0) {
                    if an {
                        Circle().fill(HTStyle.Farbe.gut).frame(width: 8, height: 8).padding(.leading, 6)
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: HTStyle.Mass.radiusEtikett).fill(HTStyle.Farbe.linie).frame(width: 22, height: 20)
                    } else {
                        RoundedRectangle(cornerRadius: HTStyle.Mass.radiusEtikett).fill(HTStyle.Farbe.leise).frame(width: 22, height: 20)
                        Spacer(minLength: 0)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

}
