import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Saldo“ (Projektstandard Design 14.12.2026 23:25): weiße Auszüge auf kühlem Hellgrau (`Statement.swift`), IBM Plex Sans, große Zahlen leicht, eine Akzentfarbe Azur.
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

    /// Grund: kühles Hellgrau / Schwarz. Genau die Systemfarbe, die auch der Kern hinter Fragebogen, Bezahlseite und „Ich“ legt,
    /// damit alle Seiten nebeneinander denselben Grund haben (Nachprüfung 22.12.2026, Gestaltung 5).
    static let bg = Color(uiColor: .systemGroupedBackground)
    /// Text
    static let fg = dynamic(0x0B0B0F, 0xF4F5F7)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x5F6672, 0x9CA3AF)
    /// Akzent Azur (einzige Markenfarbe), eine Stufe dunkler als im Stilregister (#1D7CF2), damit blaue Schrift auf Weiß und weiße
    /// Schrift auf Blau 4,5 : 1 erreichen (Nachprüfung 22.12.2026, Fehler 4.8). Überall derselbe Ton: Text, Knöpfe, Balken.
    static let ac = dynamic(0x1069DB, 0x4C9AFF)
    /// Fläche gefüllter Knöpfe, auch im Dunkeln kräftig genug für weiße Schrift
    static let acFill = dynamic(0x1069DB, 0x1470E6)
    /// Helle Tönung des Akzents (Chips, Hinweisflächen)
    static let ac2 = dynamic(0xEAF3FE, 0x152437)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Neutrale Fläche für Bildplatzhalter und Balken-Grund
    static let tint = dynamic(0xE6E8EC, 0x23252B)

    static let radius: CGFloat = 20
    static let smallRadius: CGFloat = 12
    /// Kleine Vorschaubilder in Zeilen
    static let thumbRadius: CGFloat = 8
    static let gutter: CGFloat = 20

    /// Unterzeile zur großen Zahl
    static let sub = dynamic(0x5B6673, 0xA7B0BC)
    /// Rand heller Knöpfe
    static let edge = dynamic(0xD6DEE6, 0x3A3D46)

    /// Akzent als Schrift
    static let link = ac
    /// Nur für „Alle Daten löschen“
    static let danger = dynamic(0xC62828, 0xFF6B60)
    /// Punkte der Führungslinie und Pfeile
    static let leader = dynamic(0xBCC4CE, 0x4A4E59)
    static let chevron = dynamic(0x9AA3AF, 0x6B7280)
    /// Kopf jeder Seite: Abstand zum sicheren Bereich
    static let titleTop: CGFloat = 4

    /// Stufen des einen Akzents, kräftig nach hell. Der größte Posten ist der kräftigste, im Balken wie in den Zeilen.
    static func step(_ index: Int) -> Color {
        switch index {
        case 0: return ac
        case 1: return dynamic(0x5BA3F7, 0x3A78C4)
        case 2: return dynamic(0x9CC8FA, 0x2C5B94)
        default: return dynamic(0xCBE1FC, 0x24446B)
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
    enum Kind { case filled, outline }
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
        let fill: Color = !isEnabled && kind != .outline ? LStyle.tint
            : kind == .filled ? LStyle.acFill : LStyle.card
        let text: Color = !isEnabled ? LStyle.mute : kind == .outline ? LStyle.fg : Color.white
        configuration.label
            .textRole(.bodyStrong)
            // Bei sehr großer Schrift wird eher verkleinert als abgeschnitten.
            .lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, 22)
            .padding(.vertical, 4)
            .frame(minHeight: 54)
            .foregroundStyle(text)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(kind == .outline ? LStyle.edge : Color.clear, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule())
    }
}

/// Auswahl-Kreis (gefüllt = gewählt), wie in iOS Fotos.
struct CheckBox: View {
    let on: Bool

    var body: some View {
        ZStack {
            Circle().fill(on ? LStyle.acFill : Color.clear)
            Circle().strokeBorder(on ? LStyle.acFill : LStyle.mute.opacity(0.6), lineWidth: 1.5)
            if on {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.white)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
