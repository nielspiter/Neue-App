import SwiftUI
import UIKit
import PhotoCore

/// Zentrales Aussehen von Pictolex: Grundstil „Mohn leicht“ nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md):
/// kühles Hellgrau, weiße Karten mit feiner Linie (Radius 20), Systemschrift SF Pro, schwarze Pillen-Haupttaste,
/// eine Akzentfarbe Mohnrot. Markenzeichen: Merktreppe und Wort-Marken im eigenen Foto.
/// Alle Ansichten nehmen Farben, Maße, Formen und Schriften nur von hier (ein Wechsel des Grundstils = diese Datei).
/// Verboten: Beige/Papier, Serifen- oder Versalien-Titel, dicke dunkle Rahmen, Stempel, Etiketten-Optik.
enum Stil {
    // MARK: Farben (hell / dunkel). Schriftfarben auf `papier` und `karte` mindestens 4,5:1.

    /// Aktiver Grundstil (Schalter für die vorbereiteten Alternativen, siehe `BEGRUENDUNG.md`).
    /// Startargument `-stil mohn` (Standard), `-stil tinte` (Schwarz/Monochrom) oder `-stil blau` (frühere Prägeband-Farbe, leicht).
    static let variante: String = UserDefaults.standard.string(forKey: "stil") ?? "mohn"

    /// Grund jeder Seite: kühles Hellgrau (Projektstandard Design, wie Cal AI).
    static let papier = dyn(0xF6F7F9, 0x0B0B0F)
    /// Karten und Flächen: Weiß auf dem hellgrauen Grund.
    static let karte = dyn(0xFFFFFF, 0x16171C)
    /// Haupttext.
    static let tinte = dyn(0x111318, 0xF2F3F5)
    /// Nebentext (Erklärungen, Beschriftungen).
    static let leise = dyn(0x6B7280, 0x9CA3AF)
    /// Feine Kartenlinie.
    static let linie = dyn(0xE6E8EC, 0x2A2C33)
    /// Feine Trennlinie zwischen Zeilen.
    static let regel = dyn(0xECEDF0, 0x24262C)
    /// Die eine Akzentfarbe: Mohnrot (aus dem „LEX“-Band des Logos). Weiß darauf 5,0:1 (hell) und 4,6:1 (dunkel).
    static let akzent: Color = {
        switch variante {
        case "tinte": return dyn(0x111318, 0x3A3F47)
        case "blau": return dyn(0x2346C8, 0x3D63E0)
        default: return dyn(0xD52B23, 0xE5443A)
        }
    }()
    /// Akzent als Schriftfarbe auf hellem Grund.
    static let akzentText: Color = {
        switch variante {
        case "tinte": return dyn(0x111318, 0xF2F3F5)
        case "blau": return dyn(0x2346C8, 0x9DB4FF)
        default: return dyn(0xC2261F, 0xFF7A70)
        }
    }()
    /// Schrift auf Akzent, Markierung und Haupttaste.
    static let aufAkzent = dyn(0xFFFFFF, 0xFFFFFF)
    /// Zweite Markierung (Stufe 1, freier Tag, nicht gewusst): ruhiges Graphit statt Strafrot (SOLL: ohne Strafe).
    static let rot = dyn(0x2B2E35, 0x4A4F58)
    /// Hinweis-Schrift („bitte prüfen“).
    static let signal = dyn(0xB4261F, 0xFF8C84)
    static let richtig = dyn(0x13804B, 0x4CC38A)
    static let falsch = dyn(0x2B2E35, 0xC9CDD4)
    /// Platzhalter-Fläche für Szenen ohne Foto.
    static let fotoGrund = dyn(0xE4E7EB, 0x2A2C33)
    /// Zarte Akzent-Tönung hinter gewählten Dingen.
    static let hauch: Color = {
        switch variante {
        case "tinte": return dyn(0xF0F1F3, 0x1E2026)
        case "blau": return dyn(0xEAF0FD, 0x1B2340)
        default: return dyn(0xFDECEA, 0x2A1716)
        }
    }()
    /// Haupttaste: Schwarz (hell) bzw. Weiß (dunkel), Pillenform.
    static let knopf = dyn(0x111318, 0xF2F3F5)
    static let aufKnopf = dyn(0xFFFFFF, 0x111318)
    /// Zweite Taste: helle Fläche.
    static let knopfLeise = dyn(0xEEF0F3, 0x22242A)

    // MARK: Maße (8er-Raster)

    static let rand: CGFloat = 20
    static let abstand: CGFloat = 12
    /// Ecken großer Karten.
    static let radius: CGFloat = 20
    /// Ecken kleiner Kacheln und Felder.
    static let radiusKlein: CGFloat = 12
    /// Linienstärke: fein.
    static let strich: CGFloat = 1
    /// Feine Linie.
    static let haar: CGFloat = 1
    static let anschnitt: CGFloat = 0
    static let kachelHoehe: CGFloat = 54

    /// Farbe für hell und dunkel aus zwei Hex-Werten.
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

// MARK: - Schriften

/// Systemschrift SF Pro (Projektstandard Design). Zahlen in SF Pro Rounded.
enum Schrift {
    /// Titel: SF Pro semibold, wächst mit der Textgröße des iPhones.
    static func titel(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .system(size: size, weight: .semibold).leading(.tight)
    }

    /// Fließtext: SF Pro.
    static func lauf(_ size: CGFloat, relativeTo style: Font.TextStyle, gewicht: Font.Weight) -> Font {
        let w: Font.Weight
        switch gewicht {
        case .heavy, .black, .bold: w = .semibold
        default: w = gewicht
        }
        return Font.system(style).weight(w)
    }

    /// Große Zahl: leicht, gerundet.
    static func zahl(_ style: Font.TextStyle) -> Font {
        Font.system(style, design: .rounded).weight(.regular)
    }
}

/// Schrift-Rollen (Hierarchie, SF Pro, wächst mit der Textgröße): Kopf 28 semibold · Zahl 22 gerundet · Titel/Wort 20 · Text 17 · Notiz 13 · Abschnitt 13 semibold grau.
enum SchriftRolle {
    /// Große Überschrift, z. B. „14 Aufgaben“.
    case kopf
    /// Zwischentitel, z. B. Frage in der Runde.
    case titel
    /// Zahl (gerundet, leicht).
    case bandZahl
    /// Wort-Marke im Foto.
    case band
    /// Fließtext.
    case text
    /// Hervorgehobener Text (semibold).
    case textStark
    /// Großes Lernwort.
    case wort
    /// Notiz.
    case notiz
    /// Hervorgehobene Notiz, z. B. Stufen-Beschriftung.
    case notizStark
    /// Abschnittsüberschrift: klein, semibold, grau (keine Versalien).
    case etikett

    var font: Font {
        switch self {
        case .kopf: return Font.system(.title, design: .default).weight(.semibold)
        case .titel: return Font.system(.title3).weight(.semibold)
        case .bandZahl: return Schrift.zahl(.title2)
        case .band: return Font.system(.subheadline).weight(.semibold)
        case .text: return Font.system(.body)
        case .textStark: return Font.system(.body).weight(.semibold)
        case .wort: return Font.system(.title3).weight(.semibold)
        case .notiz: return Font.system(.footnote)
        case .notizStark: return Font.system(.footnote).weight(.semibold)
        case .etikett: return Font.system(.footnote).weight(.semibold)
        }
    }

    var sperrung: CGFloat {
        switch self {
        default: return 0
        }
    }

    var versalien: Bool {
        switch self {
        default: return false
        }
    }
}

extension View {
    /// Schrift einer Rolle (mit Sperrung und Versalien, wo die Rolle es verlangt).
    func schrift(_ rolle: SchriftRolle) -> some View {
        font(rolle.font)
            .tracking(rolle.sperrung)
            .textCase(rolle.versalien ? .uppercase : nil)
    }

    /// Hintergrund jeder Seite.
    func wortGrund() -> some View {
        background(Stil.papier.ignoresSafeArea())
    }

    /// Karte: Weiß, Radius 20, feine Linie und ein sehr leichter Schatten.
    func wortFlaeche(_ farbe: Color = Stil.karte, rand: Color = Stil.linie) -> some View {
        background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(farbe)
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(rand, lineWidth: Stil.haar))
    }

    /// Hervorgehobene Karte (Tagesrunde, Lernausweis, Ergebnisliste): wie `wortFlaeche`, ohne Kopfstreifen.
    func wortBlock(kopf: Color = Stil.akzent) -> some View {
        wortFlaeche()
    }
}

// MARK: - Marken (früher „Prägeband“)

/// Form der Wort-Marken: Kapsel (früher schräg angeschnittenes Band).
struct BandForm: Shape {
    var schnitt: CGFloat = Stil.anschnitt

    func path(in rect: CGRect) -> Path {
        Capsule(style: .continuous).path(in: rect)
    }
}

/// Wort- oder Zahlmarke: weiße Schrift auf Akzent (oder Graphit), Kapselform.
struct PraegeBand: View {
    let text: String
    var farbe: Color = Stil.akzent
    var rolle: SchriftRolle = .band
    /// Volle Breite (z. B. Zahl auf einer Treppenstufe).
    var breit = false

    var body: some View {
        Text(text)
            .schrift(rolle)
            .foregroundStyle(Stil.aufAkzent)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .frame(maxWidth: breit ? .infinity : nil)
            .background(BandForm().fill(farbe))
    }
}

/// Hinweis „bitte prüfen“: zarte Pille mit Hinweis-Schrift.
struct PruefStempel: View {
    var body: some View {
        Text(T("word.review"))
            .schrift(.notizStark)
            .foregroundStyle(Stil.signal)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(Stil.hauch))
    }
}

/// Abschnittsüberschrift (z. B. „Merktreppe · 131 Wörter“).
struct Etikett: View {
    let text: String
    var farbe: Color = Stil.leise

    init(_ text: String, farbe: Color = Stil.leise) {
        self.text = text
        self.farbe = farbe
    }

    var body: some View {
        Text(text)
            .schrift(.etikett)
            .foregroundStyle(farbe)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Tasten

/// Haupttaste: schwarze Pille (dunkel: weiß), SF Pro semibold.
struct WortTaste: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline).weight(.semibold))
            .foregroundStyle(aktiv ? Stil.aufKnopf : Stil.leise)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(Capsule(style: .continuous).fill(aktiv ? Stil.knopf : Stil.knopfLeise))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

/// Zweite Taste: helle Pille.
struct WortRandTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline).weight(.semibold))
            .foregroundStyle(Stil.tinte)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(Capsule(style: .continuous).fill(Stil.knopfLeise))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Leise Text-Taste (z. B. „Nochmal fotografieren“).
struct WortLinkTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .schrift(.textStark)
            .foregroundStyle(Stil.akzentText)
            .frame(minHeight: 44)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
