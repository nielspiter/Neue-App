import SwiftUI
import UIKit

/// Grundstil „Etappe“: Weiß, viel Luft, Haarlinien statt Rahmen, Knöpfe in Tinte als Pille, dazu als Markenzeichen
/// die Straße (`RoadView`) mit dem gelben Auto. Dunkel: echtes Dunkel (#0B0B0F), Tinte und Papier tauschen.
/// Alle Farben und Schriften nur hier.
enum Palette {
    static let bg = Color(light: 0xFFFFFF, dark: 0x0B0B0F)
    static let ink = Color(light: 0x121417, dark: 0xF2F3F5)
    static let muted = Color(light: 0x666C74, dark: 0xA3A8B0)
    /// Hauptknöpfe und aktive Elemente (Tinte); Text darauf `onAccent`.
    static let accent = Color(light: 0x121417, dark: 0xF2F3F5)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x121417)
    /// Gelb aus dem App-Symbol: das eigene Auto und kleine Markierungen, nie Flächen.
    static let marker = Color(hex: 0xFFD02E)
    static let card = Color(light: 0xF5F6F8, dark: 0x1A1B21)
    static let line = Color(light: 0xE6E8EB, dark: 0x2C2E35)
    static let ok = Color(light: 0x14784A, dark: 0x4CC38A)
    static let warn = Color(light: 0x9A5B00, dark: 0xF0A840)
    static let bad = Color(light: 0xC9343A, dark: 0xFF7A7E)
    /// Ruhige Umrisse, die noch gut zu sehen sind (leere Punkte, Kästchen).
    static let outline = Color(light: 0x9AA0A6, dark: 0x6F757D)
    /// Straße: deutlich heller als die schwarzen Knöpfe, damit es je Seite nur eine kräftige Fläche gibt.
    static let asphalt = Color(light: 0x5B626B, dark: 0x3F444C)
    static let signRed = Color(hex: 0xD7262B)
    static let signYellow = Color(hex: 0xFFC400)
    static let signBlue = Color(hex: 0x1F5FAF)
    static let signInk = Color(hex: 0x121417)
}

enum Radius {
    static let small: CGFloat = 12
    static let card: CGFloat = 16
    static let sheet: CGFloat = 24
}

/// Schrift: Nata Sans (SIL OFL 1.1, Resources/Fonts/OFL-NataSans.txt) – Light für große Zahlen, Regular für Text, SemiBold für Titel/Beschriftungen.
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
    static let hero = number(52)
    static let pageTitle = head(32, relativeTo: .largeTitle)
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

/// Weicher Übergang vom Inhalt zur Seitenfarbe.
struct SoftEdge: View {
    static let height: CGFloat = 18
    static let topHeight: CGFloat = 10
    /// true = deckend oben (unter der Uhr), false = deckend unten (über einem Fuß).
    let toTop: Bool
    var body: some View {
        LinearGradient(colors: [Palette.bg, Palette.bg.opacity(0)], startPoint: toTop ? .top : .bottom, endPoint: toTop ? .bottom : .top)
            .frame(height: toTop ? Self.topHeight : Self.height).allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Hauptknopf: breite Pille in Tinte, Text links, Pfeil rechts; Nebenknopf mit Haarlinie.
struct LaneButton: View {
    let title: String
    var systemImage = "arrow.right"
    var filled = true
    let action: () -> Void
    @Environment(\.isEnabled) private var enabled
    var body: some View {
        Button(action: { Haptic.tap(); action() }) {
            HStack {
                Text(title).font(AppFont.text(17, weight: .semibold, relativeTo: .headline)).multilineTextAlignment(.leading)
                Spacer(minLength: 12)
                Image(systemName: systemImage).font(.system(size: 18, weight: .regular)).accessibilityHidden(true)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity, minHeight: 54)
            // Gesperrt: ruhige Fläche mit lesbarer Schrift statt eines durchscheinenden Knopfs.
            .foregroundStyle(!enabled ? Palette.muted : filled ? Palette.onAccent : Palette.ink)
            .padding(.vertical, 6)
            .background(!enabled ? Palette.card : filled ? Palette.accent : Palette.bg, in: Capsule())
            .overlay { if !filled { Capsule().stroke(Palette.outline, lineWidth: 1) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

/// Seitentitel.
struct ScreenTitle: View {
    let text: String
    var body: some View {
        Text(text).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            .fixedSize(horizontal: false, vertical: true)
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

/// Grundformen der Verkehrszeichen.
enum SignForm { case diamond, octagon, triangle }

struct SignFormShape: Shape {
    let form: SignForm
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY), w = r.width, h = r.height
        switch form {
        case .diamond:
            p.move(to: CGPoint(x: c.x, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: c.y))
            p.addLine(to: CGPoint(x: c.x, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: c.y)); p.closeSubpath()
        case .octagon:
            let k = w * 0.29
            p.move(to: CGPoint(x: r.minX + k, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX - k, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY + k)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - k))
            p.addLine(to: CGPoint(x: r.maxX - k, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX + k, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY - k)); p.addLine(to: CGPoint(x: r.minX, y: r.minY + k)); p.closeSubpath()
        case .triangle:
            p.move(to: CGPoint(x: c.x, y: r.minY + h * 0.05)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - h * 0.05))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY - h * 0.05)); p.closeSubpath()
        }
        return p
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func result(_ ok: Bool) { UINotificationFeedbackGenerator().notificationOccurred(ok ? .success : .error) }
}

extension View {
    /// Grundfarbe über den ganzen Bildschirm.
    func asphalt() -> some View { background(Palette.bg.ignoresSafeArea()) }

    /// Fester Fuß unter einer Liste: Der Inhalt läuft darüber weich aus, statt hart abgeschnitten zu werden.
    func softFooter() -> some View {
        background(Palette.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { SoftEdge(toTop: false).offset(y: -SoftEdge.height) }
    }
}
