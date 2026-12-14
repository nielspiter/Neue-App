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
}

extension HTStilSatz {
    /// Platz 1: „Statuslampen“ (Gehäusegrau, Leuchten, Wipp- und Schiebeschalter). Schriften liegen in `Resources/Fonts`.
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

    static let alle: [HTStilSatz] = [statuslampen, schaltplan, zimmerkarte, abfahrtstafel, patchfeld]
}

/// Einzige Stelle für Farben, Schriften, Abstände und Radien der App.
/// Regeln (SOLL „Kein KI-Look“): keine Schatten, keine Verläufe, keine Karten-Stapel, keine Symbole im Kreis.
/// Farbe kommt nur als Leuchte vor; Flächen bleiben Schwarz/Grau.
enum HTStyle {
    /// Aktiver Grundstil. Ein Wechsel ist nur dieser eine Wert.
    static let aktiv: HTStilSatz = .statuslampen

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

    /// Schriften wachsen mit Dynamic Type (`relativeTo`). Fehlt eine Datei, nimmt die App die Systemschrift.
    enum Schrift {
        // Titel (Bai Jamjuree)
        static let ort = kopfSchrift(HTStyle.aktiv.titelFett, 22, .title2, .bold)
        static let titel = kopfSchrift(HTStyle.aktiv.titelFett, 24, .title2, .bold)
        static let titelGross = kopfSchrift(HTStyle.aktiv.titelFett, 26, .title, .bold)
        static let frage = kopfSchrift(HTStyle.aktiv.titelFett, 23, .title2, .bold)
        static let zielName = kopfSchrift(HTStyle.aktiv.titelFett, 19, .title3, .bold)
        static let wippe = kopfSchrift(HTStyle.aktiv.titelFett, 20, .title3, .bold)
        static let preis = kopfSchrift(HTStyle.aktiv.titelFett, 52, .largeTitle, .bold)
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
        static let mini = textSchrift(HTStyle.aktiv.textNormal, 12, .caption, .regular)
        static let miniStark = textSchrift(HTStyle.aktiv.textFett, 12, .caption, .bold)
        static let abschnitt = textSchrift(HTStyle.aktiv.textMittel, 14, .subheadline, .medium)
        static let station = textSchrift(HTStyle.aktiv.textFett, 13, .footnote, .bold)
        static let streckenText = textSchrift(HTStyle.aktiv.textFett, 11, .caption2, .bold)
        static let reiter = textSchrift(HTStyle.aktiv.textMittel, 11, .caption2, .medium)
        static let reiterAktiv = textSchrift(HTStyle.aktiv.textFett, 11, .caption2, .bold)
        static let wippeUnter = textSchrift(HTStyle.aktiv.textMittel, 13, .footnote, .medium)

        // Zahlen und Herkunft (Sometype Mono)
        static let etikett = monoSchrift(HTStyle.aktiv.monoNormal, 11, .caption2, .regular)
        static let uhrzeit = monoSchrift(HTStyle.aktiv.monoNormal, 13, .footnote, .regular)
        static let zahl = monoSchrift(HTStyle.aktiv.monoHalbfett, 20, .title3, .semibold)
        static let zaehlwerk = monoSchrift(HTStyle.aktiv.monoHalbfett, 64, .largeTitle, .semibold)

        private static func vorhanden(_ name: String) -> Bool {
            UIFont(name: name, size: 12) != nil
        }

        private static func kopfSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name) ? Font.custom(name, size: groesse, relativeTo: stil) : Font.system(size: groesse, weight: gewicht)
        }

        private static func textSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name) ? Font.custom(name, size: groesse, relativeTo: stil) : Font.system(size: groesse, weight: gewicht)
        }

        private static func monoSchrift(_ name: String, _ groesse: CGFloat, _ stil: Font.TextStyle, _ gewicht: Font.Weight) -> Font {
            vorhanden(name)
                ? Font.custom(name, size: groesse, relativeTo: stil)
                : Font.system(size: groesse, weight: gewicht, design: .monospaced)
        }
    }

    enum Mass {
        static let rand: CGFloat = 20
        static let randFeld: CGFloat = 16
        static let abstand: CGFloat = 16
        static let eng: CGFloat = 8
        static let radius: CGFloat = HTStyle.aktiv.radius
        static let radiusEtikett: CGFloat = 2
        static let radiusTaste: CGFloat = 3
        static let linie: CGFloat = 1
        static let rahmen: CGFloat = 2
        static let strecke: CGFloat = HTStyle.aktiv.strecke
        static let station: CGFloat = 24
        static let stationRahmen: CGFloat = 3
        static let leuchte: CGFloat = 12
        static let leuchteReiter: CGFloat = 8
        static let wippeHoehe: CGFloat = 72
        static let wippeAus: CGFloat = 74
        static let tastenUnterkante: CGFloat = 6
        static let schalterBreite: CGFloat = 58
        static let schalterHoehe: CGFloat = 30
        static let symbol: CGFloat = 26
        static let symbolStrich: CGFloat = 2
        static let reiterHoehe: CGFloat = 50
        static let knopfHoehe: CGFloat = 58
        static let minZiel: CGFloat = 44
        /// Strichmuster der ungeschützten Strecke (3 Strich, 9 Lücke).
        static let strichMuster: [CGFloat] = [3, 9]
    }
}

/// Hauptknopf als Taste: schwarze Fläche, 2-pt-Rahmen, dicke Unterkante (gedrückt: dünn).
struct HTHauptKnopf: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        let unterkante = configuration.isPressed ? HTStyle.Mass.rahmen : HTStyle.Mass.tastenUnterkante
        return configuration.label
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
                ZStack {
                    RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                        .fill(HTStyle.Farbe.flaeche)
                    RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                        .stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen)
                    HStack(spacing: 0) {
                        if configuration.isOn {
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
}
