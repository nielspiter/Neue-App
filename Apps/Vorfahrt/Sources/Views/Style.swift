import SwiftUI
import UIKit

/// Grundstil „Etappe“: Weiß, viel Luft, Haarlinien statt Rahmen, Knöpfe in Tinte als Pille, dazu als Markenzeichen
/// die Straße (`RoadView`) mit dem gelben Auto. Gelb heißt nur eigenes Auto oder Fortschritt, Schachbrett heißt Ziel. Dunkel: echtes Dunkel (#0B0B0F), Tinte und Papier tauschen.
/// Alle Farben und Schriften nur hier.
enum Palette {
    static let bg = Color(light: 0xFFFFFF, dark: 0x0B0B0F)
    static let ink = Color(light: 0x121417, dark: 0xF2F3F5)
    static let muted = Color(light: 0x626870, dark: 0xA3A8B0)
    /// Begründungen und nicht gewählte Antworten: ruhiger als Tinte, aber zum Lesen gemacht (mindestens 7:1).
    static let reading = Color(light: 0x434951, dark: 0xC4C8CE)
    /// Hauptknöpfe und aktive Elemente (Tinte); Text darauf `onAccent`.
    static let accent = Color(light: 0x121417, dark: 0xF2F3F5)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x121417)
    /// Gelb aus dem App-Symbol: nur das eigene Auto und die Markierungen für Geschafftes, nie Flächen.
    static let marker = Color(hex: 0xFFD02E)
    static let card = Color(light: 0xF5F6F8, dark: 0x1A1B21)
    static let line = Color(light: 0xE6E8EB, dark: 0x2C2E35)
    static let ok = Color(light: 0x14784A, dark: 0x4CC38A)
    static let warn = Color(light: 0x9A5B00, dark: 0xF0A840)
    static let bad = Color(light: 0xC9343A, dark: 0xFF7A7E)
    /// Ruhige Umrisse, die noch gut zu sehen sind (leere Punkte, Kästchen).
    static let outline = Color(light: 0x9AA0A6, dark: 0x6F757D)
    /// Noch nicht gesehene Fragen im Balken auf „Themen“.
    static let unseen = Color(light: 0xD3D7DC, dark: 0x4A4E57)
    /// Eingeschalteter Schalter: Sein Knopf ist immer weiß, darum im Dunkeln nicht die helle Tinte.
    static let toggle = Color(light: 0x121417, dark: 0x6F757D)
    /// Schmaler heller Streifen neben jeder Fahrbahn.
    static let shoulder = Color(light: 0xECEEF1, dark: 0x1C1E24)
    /// Neben der Fahrbahn einer gezeichneten Kreuzung.
    static let ground = Color(light: 0xEAEDF1, dark: 0x1C1E24)
    /// Hinter einem Schild in der Frage.
    static let sky = Color(light: 0xD9E1EA, dark: 0x2A3038)
    static let signRed = Color(hex: 0xC1121C)
    static let signYellow = Color(hex: 0xFFC400)
    static let signBlue = Color(hex: 0x154889)
    static let signInk = Color(hex: 0x121417)
}

enum Radius {
    static let small: CGFloat = 12
    static let card: CGFloat = 16
    static let sheet: CGFloat = 24
}

/// Schrift: Nata Sans (SIL OFL 1.1, Resources/Fonts/OFL-NataSans.txt; „Th“ gelockert, siehe tools/schrift.py) – Light für große Zahlen, Regular für Text, SemiBold für Titel/Beschriftungen.
/// Größen wachsen mit der Systemschrift (relativeTo).
enum AppFont {
    static func head(_ size: CGFloat, bold: Bool = true, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom(bold ? "NataSans-SemiBold" : "NataSans-Regular", size: size, relativeTo: style)
    }
    /// Große, leichte Zahlen (Etappe, Bestehens-Chance, Fehlerpunkte).
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("NataSans-Light", size: size, relativeTo: style)
    }
    static func text(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        let name = weight == .heavy || weight == .black || weight == .bold || weight == .semibold ? "NataSans-SemiBold" : "NataSans-Regular"
        return .custom(name, size: size, relativeTo: style)
    }
    static let pageTitle = head(36, relativeTo: .largeTitle)
    static let section = head(19, relativeTo: .title3)
    static let body = text(16)
    static let bodyBold = text(16, weight: .bold)
    static let small = text(13, relativeTo: .footnote)
    static let smallBold = text(13, weight: .bold, relativeTo: .footnote)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

extension Color {
    /// Eigene Farbe je Aussehen (hell/dunkel).
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(hex: dark)) : UIColor(Color(hex: light)) })
    }
}

/// Feine Haarlinie als Trenner.
struct StopLine: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Weicher Übergang unter der Uhr.
struct SoftEdge: View {
    var body: some View {
        LinearGradient(colors: [Palette.bg, Palette.bg.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: 10).allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Hauptknopf: breite Pille in Tinte, Text links, Pfeil rechts; Nebenknopf mit Haarlinie.
struct LaneButton: View {
    let title: String
    var systemImage = "arrow.right"
    var filled = true
    let action: () -> Void
    @Environment(\.isEnabled) private var enabled
    @Environment(\.dynamicTypeSize) private var typeSize
    var body: some View {
        Button(action: { Haptic.tap(); action() }) {
            HStack {
                Text(title).font(AppFont.text(17, weight: .semibold, relativeTo: .headline))
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .center : .leading)
                    .minimumScaleFactor(0.7)
                // Sehr große Schrift: Das Wort braucht den Platz, der Pfeil entfällt.
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: 12)
                    Image(systemName: systemImage).font(.headline.weight(.regular)).accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            // Gesperrt: nur die Kontur mit lesbarer Schrift, keine Füllung.
            .foregroundStyle(!enabled ? Palette.muted : filled ? Palette.onAccent : Palette.ink)
            .background(enabled && filled ? Palette.accent : Palette.bg, in: Capsule())
            .overlay { if !filled || !enabled { Capsule().strokeBorder(Palette.outline, lineWidth: 1.2) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

/// Wie `.plain`, aber ohne die eigene Abdunklung von iOS bei gesperrten Knöpfen: Die Farben wählt der Knopf selbst.
struct QuietPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Pfeil am Ende einer antippbaren Zeile, überall gleich.
struct Chevron: View {
    var symbol = "chevron.right"
    var body: some View {
        Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
    }
}

/// Seitentitel. Alle fünf Reiter beginnen damit, in gleicher Höhe (`top`) und mit dem Wort aus der Menüleiste.
struct ScreenTitle: View {
    static let top: CGFloat = 8
    let text: String
    var body: some View {
        Text(text).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            .fixedSize(horizontal: false, vertical: true)
            // Darüber würden lange Wörter wie „Onderwerpen“ zerbrechen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Kreis zum Schließen auf einem Foto.
struct RoundClose: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).background(Palette.bg, in: Circle())
        }
        .buttonStyle(.plain).accessibilityLabel(T("common.close"))
    }
}

/// Unterstrichener Textknopf für Nebenwege („Fertig“, „ändern“).
struct UnderlineButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(AppFont.bodyBold).underline().foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Gleichseitiges Dreieck, Spitze oben (Teil einiger gezeichneter Schilder).
struct TriangleShape: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.05))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - r.height * 0.05))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY - r.height * 0.05))
            p.closeSubpath()
        }
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func result(_ ok: Bool) { UINotificationFeedbackGenerator().notificationOccurred(ok ? .success : .error) }
}

extension View {
    /// Grundfarbe über den ganzen Bildschirm.
    func asphalt() -> some View { background(Palette.bg.ignoresSafeArea()) }

    /// Fester Fuß unter einer Seite: deckend, mit klarer Haarlinie wie die Menüleiste. Kein Verlauf, sonst wirkt Text darüber blass.
    func fixedFooter() -> some View {
        background(Palette.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { StopLine() }
    }
}
