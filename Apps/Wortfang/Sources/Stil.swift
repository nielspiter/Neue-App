import SwiftUI
import UIKit
import PhotoCore

/// Zentrales Aussehen von Wortfang: Grundstil „Prägeband“ (Platz 1 der Entwürfe, `entwuerfe/bewertung.md`).
/// Kühlgrau als Grund, Tinte, Prägeband-Blau und -Rot; Schriften Assistant (Text) und Staatliches (Titel, Bänder);
/// 3-pt-Ecken, 2-pt-Linien statt Schatten, Bandstreifen mit schrägem Anschnitt.
/// Alle Ansichten nehmen Farben, Maße, Formen und Schriften nur von hier.
/// Verboten (SOLL Abschnitt 12, KI-Look): Verläufe, weiche Schatten, runde Karten, Emoji, Symbol im Farbkreis.
enum Stil {
    // MARK: Farben (hell / dunkel). Schriftfarben auf `papier` und `karte` mindestens 4,5:1.

    /// Grund jeder Seite: Kühlgrau.
    static let papier = dyn(0xEDEEF0, 0x121417)
    /// Flächen (Tabellen, Rundenblock, Antwort-Streifen).
    static let karte = dyn(0xFFFFFF, 0x1C1F24)
    /// Tinte: Text und 2-pt-Linien.
    static let tinte = dyn(0x141414, 0xECEDEF)
    /// Leiser Text (Etiketten, Erklärungen).
    static let leise = dyn(0x5D6168, 0xA3A8B0)
    /// Rahmenlinie (2 pt) in Tinte.
    static let linie = dyn(0x141414, 0xD5D8DD)
    /// Feine Trennlinie zwischen Zeilen.
    static let regel = dyn(0xC9CCD1, 0x3A3F47)
    /// Prägeband-Blau als Fläche (Bänder, Haupttaste); Weiß darauf etwa 8:1 (hell) und 5,8:1 (dunkel).
    static let akzent = dyn(0x1747A6, 0x2B5FC7)
    /// Blau als Schriftfarbe auf dem Grund.
    static let akzentText = dyn(0x1747A6, 0x8FB1FF)
    /// Schrift auf Blau und Rot.
    static let aufAkzent = dyn(0xFFFFFF, 0xFFFFFF)
    /// Prägeband-Rot als Fläche (Stufe 1, freier Tag, Markierung); Weiß darauf etwa 4,9:1.
    static let rot = dyn(0xD7261E, 0xC8302A)
    /// Rot als Schriftfarbe („bitte prüfen“, Hinweise).
    static let signal = dyn(0xB71F18, 0xFF8C84)
    static let richtig = dyn(0x1F7A47, 0x7BD99A)
    static let falsch = dyn(0xB71F18, 0xFF8C84)
    /// Platzhalter-Fläche für Szenen ohne Foto.
    static let fotoGrund = dyn(0xC4C9D0, 0x3A3F47)
    /// Zarter Grund hinter gewählten Dingen (z. B. Paar-Aufgabe).
    static let hauch = dyn(0xE3E8F3, 0x1E2738)

    // MARK: Maße

    static let rand: CGFloat = 20
    static let abstand: CGFloat = 12
    /// Ecken: 3 pt.
    static let radius: CGFloat = 3
    /// Rahmenlinien: 2 pt statt Schatten.
    static let strich: CGFloat = 2
    /// Feine Linie.
    static let haar: CGFloat = 1
    /// Schräger Anschnitt der Bänder.
    static let anschnitt: CGFloat = 5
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

/// Eingebundene Schriften (SIL Open Font License, `Resources/Fonts`, in `project.yml` unter `UIAppFonts`).
/// Fehlt eine Schrift, nimmt die App die Systemschrift in derselben Rolle.
enum Schrift {
    static let kopf = "Staatliches-Regular"
    static let text = "Assistant-Regular"
    static let halb = "Assistant-SemiBold"
    static let fett = "Assistant-ExtraBold"
    static let alle = [kopf, text, halb, fett]

    /// Welche Schriften wirklich geladen sind.
    static let geladen: Set<String> = Set(alle.filter { UIFont(name: $0, size: 12) != nil })

    /// Assistant hat nicht alle polnischen Buchstaben (ą, ć, ń, ź, ż): bei Polnisch als App- oder Lernsprache Systemschrift.
    static var textSchriftPasst: Bool {
        AppSprache.code != "pl" && Lernsprache.code != "pl"
    }

    /// Titel und Bänder (Staatliches, nur Großbuchstaben), wächst mit der Textgröße des iPhones.
    static func titel(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        if geladen.contains(kopf) { return .custom(kopf, size: size, relativeTo: style) }
        return Font.system(style).weight(.heavy).width(.condensed)
    }

    /// Fließtext (Assistant), wächst mit der Textgröße des iPhones.
    static func lauf(_ size: CGFloat, relativeTo style: Font.TextStyle, gewicht: Font.Weight) -> Font {
        let name: String
        switch gewicht {
        case .regular, .light, .thin, .ultraLight: name = text
        case .medium, .semibold: name = halb
        default: name = fett
        }
        if textSchriftPasst && geladen.contains(name) { return .custom(name, size: size, relativeTo: style) }
        return Font.system(style).weight(gewicht)
    }
}

/// Schrift-Rollen (Hierarchie): Kopf 32 · Band-Zahl 22 · Titel/Wort 20 · Text 16 · Band 15 · Notiz 13 · Etikett 11 (Versalien).
enum SchriftRolle {
    /// Große Überschrift (Staatliches 32), z. B. „14 KARTEN FÄLLIG“.
    case kopf
    /// Zwischentitel (Staatliches 20), z. B. „WORTFANG“, Frage in der Runde.
    case titel
    /// Zahl oder Wort auf einem Band (Staatliches 22).
    case bandZahl
    /// Wort auf einem Etikett im Foto (Assistant fett 15, Versalien).
    case band
    /// Fließtext (Assistant 16).
    case text
    /// Hervorgehobener Text (Assistant fett 16).
    case textStark
    /// Großes Lernwort (Assistant fett 20).
    case wort
    /// Notiz (Assistant 13).
    case notiz
    /// Fette Notiz (Assistant fett 13), z. B. Stufen-Beschriftung.
    case notizStark
    /// Kleine Überschrift in Versalien (Assistant fett 11, gesperrt).
    case etikett

    var font: Font {
        switch self {
        case .kopf: return Schrift.titel(32, relativeTo: .largeTitle)
        case .titel: return Schrift.titel(20, relativeTo: .title3)
        case .bandZahl: return Schrift.titel(22, relativeTo: .title2)
        case .band: return Schrift.lauf(15, relativeTo: .subheadline, gewicht: .heavy)
        case .text: return Schrift.lauf(16, relativeTo: .body, gewicht: .regular)
        case .textStark: return Schrift.lauf(16, relativeTo: .body, gewicht: .heavy)
        case .wort: return Schrift.lauf(20, relativeTo: .title3, gewicht: .heavy)
        case .notiz: return Schrift.lauf(13, relativeTo: .footnote, gewicht: .regular)
        case .notizStark: return Schrift.lauf(13, relativeTo: .footnote, gewicht: .heavy)
        case .etikett: return Schrift.lauf(11, relativeTo: .caption2, gewicht: .heavy)
        }
    }

    var sperrung: CGFloat {
        switch self {
        case .etikett: return 1.0
        case .band: return 0.8
        default: return 0
        }
    }

    var versalien: Bool {
        switch self {
        case .etikett, .band: return true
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

    /// Fläche mit 2-pt-Rand in Tinte, 3-pt-Ecken, ohne Schatten.
    func wortFlaeche(_ farbe: Color = Stil.karte, rand: Color = Stil.linie) -> some View {
        background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(farbe))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(rand, lineWidth: Stil.strich))
    }

    /// Fläche mit rotem Kopfstreifen (Rundenblock, Lernausweis, Ergebnisliste).
    func wortBlock(kopf: Color = Stil.rot) -> some View {
        wortFlaeche()
            .overlay(alignment: .top) { Rectangle().fill(kopf).frame(height: 5) }
    }
}

// MARK: - Prägeband

/// Bandstreifen mit schrägem Anschnitt links unten und rechts oben (wie ein geprägtes Etikett).
struct BandForm: Shape {
    var schnitt: CGFloat = Stil.anschnitt

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + schnitt, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - schnitt, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Wiederverwendbares Prägeband-Etikett: weiße Schrift auf Blau (oder Rot/Tinte), schräg angeschnitten.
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
            .padding(.vertical, 3)
            .frame(maxWidth: breit ? .infinity : nil)
            .background(BandForm().fill(farbe))
    }
}

/// Stempel „bitte prüfen“: roter Rahmen, rote Versalien.
struct PruefStempel: View {
    var body: some View {
        Text(T("word.review"))
            .schrift(.etikett)
            .foregroundStyle(Stil.signal)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .overlay(Rectangle().stroke(Stil.signal, lineWidth: Stil.strich))
    }
}

/// Kleine Überschrift in Versalien (z. B. „MERKTREPPE · 131 WÖRTER“).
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

/// Haupttaste: Prägeband-Blau, 2-pt-Rand in Tinte, Titel in Staatliches.
struct WortTaste: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Schrift.titel(18, relativeTo: .headline))
            .foregroundStyle(Stil.aufAkzent)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous)
                .fill(aktiv ? Stil.akzent : Stil.leise))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweite Taste: Rand in Tinte statt Fläche.
struct WortRandTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Schrift.titel(17, relativeTo: .headline))
            .foregroundStyle(Stil.tinte)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
            .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(Stil.karte))
            .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).stroke(Stil.linie, lineWidth: Stil.strich))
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
