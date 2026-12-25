import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Saldo“ (Projektstandard Design 14.12.2026 23:25): weiße Auszüge auf kühlem Hellgrau (`Statement.swift`), IBM Plex Sans, große Zahlen leicht, eine Farbe: Tinte.
/// Alle Werte stehen nur hier, damit sich der Stil an einer Stelle tauschen lässt.
enum LStyle {
    // MARK: Farben (hell / dunkel)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Grund unter dem Auszug: kühles Hellgrau / fast Schwarz
    static let bg = dynamic(0xEDEFF3, 0x0C0D10)
    /// Papier des Auszugs
    static let card = dynamic(0xFFFFFF, 0x191B21)
    /// Text
    static let fg = dynamic(0x14171F, 0xF1F2F5)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x5C6472, 0x9BA3B1)
    /// Tinte, die einzige Markenfarbe (25.12.2026, vorher Azur: das war zu nah am Systemblau). Überall derselbe Ton: Text, Knöpfe, Balken.
    static let ac = dynamic(0x27406F, 0xA9BEEA)
    /// Fläche gefüllter Knöpfe und die Schrift darauf
    static let acFill = ac
    static let onFill = dynamic(0xFFFFFF, 0x10182B)
    /// Helle Tönung der Tinte (Hinweisflächen)
    static let ac2 = dynamic(0xE8ECF4, 0x232A3A)
    static let line = dynamic(0xE3E6EC, 0x2A2C33)
    /// Neutrale Fläche für Bildplatzhalter und Balken-Grund
    static let tint = dynamic(0xDFE3EA, 0x2B2E37)

    static let radius: CGFloat = 10
    static let smallRadius: CGFloat = 12
    /// Kleine Vorschaubilder in Zeilen
    static let thumbRadius: CGFloat = 8
    static let gutter: CGFloat = 20

    /// Unterzeile zur großen Zahl
    static let sub = dynamic(0x56606F, 0xA9B1BF)
    /// Rand heller Knöpfe
    static let edge = dynamic(0xC9CFDA, 0x3A3E49)

    /// Akzent als Schrift
    static let link = ac
    /// Nur für „Alle Daten löschen“
    static let danger = dynamic(0xC62828, 0xFF6B60)
    /// Punkte der Führungslinie und Pfeile
    static let leader = dynamic(0xAEB6C4, 0x50555F)
    static let chevron = dynamic(0x9AA3AF, 0x6B7280)
    /// Kopf jeder Seite: Abstand zum sicheren Bereich
    static let titleTop: CGFloat = 12

    /// Stufen des einen Akzents, kräftig nach hell. Der größte Posten ist der kräftigste, im Balken wie in den Zeilen.
    static func step(_ index: Int) -> Color {
        switch index {
        case 0: return ac
        case 1: return dynamic(0x6880AE, 0x7188B8)
        case 2: return dynamic(0xA3B3D1, 0x4A5F8C)
        default: return dynamic(0xD3DBEA, 0x303E5E)
        }
    }
    /// Ruhige Stufe für frühere Monate
    static let past = step(2)
}

// MARK: Schrift

/// IBM Plex Sans (Dateien in Resources/Fonts): Ziffern gleich breit und mit eigenem Schnitt, wie auf einem Kontoauszug.
enum LType {
    static let light = "IBMPlexSans-Light"
    static let regular = "IBMPlexSans"
    static let strong = "IBMPlexSans-SmBld"
    /// Dieselbe Schrift für die Seiten und Textrollen des Kerns.
    static let core = Theme.Typeface(regular: regular, strong: strong)

    static func name(_ weight: Font.Weight) -> String {
        if weight == .light { return light }
        return weight == .semibold || weight == .bold ? strong : regular
    }

    /// Kleine Texte neben den Textrollen: 13 (`.footnote`) und 15 (`.subheadline`).
    static func font(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .custom(name(weight), size: style == .footnote ? 13 : 15, relativeTo: style)
    }
}

/// Schriftrollen. Alle wachsen mit der eingestellten Schriftgröße.
enum LFont {
    /// Große Zahl (Megabyte), leicht, gleich breite Ziffern.
    case display(CGFloat)
    /// Zahlen und kleine Werte (gleich breite Ziffern; Name bleibt aus Fassung 1).
    case mono(CGFloat, Font.Weight)
    /// Kleine Gruppen-Überschrift (normale Schreibung, grau).
    case label
    /// Überschrift einer Ansicht.
    case head(CGFloat)
}

private struct LFontModifier: ViewModifier {
    let role: LFont
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    func body(content: Content) -> some View {
        switch role {
        case .display(let size):
            content.font(.custom(LType.light, fixedSize: size * scale)).monospacedDigit().tracking(-1.5)
        case .mono(let size, let weight):
            content.font(.custom(LType.name(weight), fixedSize: size * scale)).monospacedDigit()
        case .label:
            content.font(.custom(LType.strong, fixedSize: 13 * scale))
        case .head(let size):
            content.font(.custom(LType.strong, fixedSize: size * scale)).tracking(-0.4)
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Feiner Rand statt der dicken Rahmen aus Fassung 1.
    func lEdge(_ color: Color = LStyle.line, radius: CGFloat = LStyle.smallRadius, width: CGFloat = 1) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(color, lineWidth: width))
    }
}

// MARK: Bausteine

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1) }
}

/// Längenbalken am gemeinsamen Maßstab.
struct LengthBar: View {
    let fraction: Double
    var color: Color = LStyle.fg
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(LStyle.tint)
                // Bei 0 bleibt der Balken leer, ohne Punkt am Anfang.
                if fraction > 0 { Capsule().fill(color).frame(width: max(height, geo.size.width * min(1, fraction))) }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Knopf in Pillenform: gefüllt im Akzent (Haupthandlung) oder weiß mit feinem Rand.
struct LButtonStyle: ButtonStyle {
    /// `danger` = heller Knopf mit roter Schrift (löscht etwas Eigenes)
    enum Kind { case filled, outline, danger }
    var kind: Kind = .filled

    func makeBody(configuration: Configuration) -> some View {
        LButtonBody(configuration: configuration, kind: kind)
    }
}

/// Aussehen des Knopfs; gesperrt = graue Fläche mit gut lesbarer grauer Schrift statt blasser Akzentfarbe.
private struct LButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LButtonStyle.Kind
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let isLight = kind != .filled
        let fill: Color = isLight ? LStyle.card : (isEnabled ? LStyle.acFill : LStyle.tint)
        let text: Color = !isEnabled ? LStyle.mute : (kind == .danger ? LStyle.danger : (isLight ? LStyle.fg : LStyle.onFill))
        configuration.label
            .textRole(.bodyStrong)
            // Bei sehr großer Schrift wird eher verkleinert als abgeschnitten.
            .lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, 22)
            .padding(.vertical, 4)
            .frame(minHeight: 52)
            .foregroundStyle(text)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(isLight ? LStyle.edge : Color.clear, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule())
    }
}

/// Auswahl-Kreis (gefüllt = gewählt), wie in iOS Fotos.
struct CheckBox: View {
    let on: Bool

    var body: some View {
        ZStack {
            Circle().fill(on ? LStyle.acFill : LStyle.card)
            Circle().strokeBorder(on ? LStyle.acFill : LStyle.mute.opacity(0.6), lineWidth: 1.5)
            if on {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(LStyle.onFill)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
