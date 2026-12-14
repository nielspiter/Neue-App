import SwiftUI
import UIKit

/// Grundstil „Leitlinie“ (Platz 1, entwuerfe/stile.json): Asphalt bei Nacht, Signalgelb nur für das, was heute zu tun ist,
/// gestrichelte Leitlinien als Trenner, Haltelinien als Abschluss, 2-pt-Ecken, keine Schatten.
/// Alle Farben und Schriften nur hier, damit ein anderer Grundstil ohne Umbau der Bildschirme geht.
enum Palette {
    static let bg = Color(hex: 0x1E2023)
    static let ink = Color(hex: 0xF2F2EC)
    static let muted = Color(hex: 0xBCC0C7)
    static let accent = Color(hex: 0xFFD23F)
    static let onAccent = Color(hex: 0x1E2023)
    static let card = Color(hex: 0x2A2D31)
    static let line = Color(hex: 0x474B52)
    static let ok = Color(hex: 0x5FD38D)
    static let warn = Color(hex: 0xF59E0B)
    static let bad = Color(hex: 0xFF6B5E)
    static let newLane = Color(hex: 0x4A4E55)
    static let signRed = Color(hex: 0xD7262B)
    static let signYellow = Color(hex: 0xFFC400)
    static let signBlue = Color(hex: 0x1F5FAF)

    static func stage(_ s: Stage) -> Color {
        switch s { case .new: newLane; case .shaky: bad; case .almost: warn; case .solid: ok }
    }
}

/// Schriften: Oswald (schmale Versal-Titel wie Fahrbahn-Wörter) und Nunito Sans (Lesetext). Beide SIL OFL 1.1.
/// Größen wachsen mit der Systemschrift (relativeTo).
enum AppFont {
    static func head(_ size: CGFloat, bold: Bool = true, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom(bold ? "Oswald-Bold" : "Oswald-Medium", size: size, relativeTo: style)
    }
    static func text(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        let name = weight == .heavy || weight == .black ? "NunitoSans-ExtraBold"
            : weight == .bold || weight == .semibold ? "NunitoSans-Bold" : "NunitoSans-Regular"
        return .custom(name, size: size, relativeTo: style)
    }
    static let hero = head(56, relativeTo: .largeTitle)
    static let pageTitle = head(34, relativeTo: .largeTitle)
    static let section = head(20, relativeTo: .title3)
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

/// Gestrichelte Leitlinie als Trenner.
struct LaneDivider: View {
    var color: Color = Palette.line
    var body: some View {
        Line().stroke(color, style: StrokeStyle(lineWidth: 1, dash: [8, 6])).frame(height: 1).accessibilityHidden(true)
    }
    private struct Line: Shape {
        func path(in r: CGRect) -> Path { Path { $0.move(to: CGPoint(x: 0, y: r.midY)); $0.addLine(to: CGPoint(x: r.maxX, y: r.midY)) } }
    }
}

/// Haltelinie: dicker Querbalken als Abschluss eines Blocks.
struct StopLine: View {
    var body: some View { Rectangle().fill(Palette.ink).frame(height: 4).accessibilityHidden(true) }
}

/// Hauptknopf: breit, Signalgelb, Text links, Pfeil rechts (kein rundes Plus).
struct LaneButton: View {
    let title: String
    var systemImage = "arrow.right"
    var filled = true
    let action: () -> Void
    var body: some View {
        Button(action: { Haptic.tap(); action() }) {
            HStack {
                Text(title).font(AppFont.head(19, bold: false, relativeTo: .headline)).multilineTextAlignment(.leading)
                Spacer(minLength: 12)
                Image(systemName: systemImage).font(.system(size: 22, weight: .bold)).accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 58)
            .foregroundStyle(filled ? Palette.onAccent : Palette.accent)
            .background(filled ? Palette.accent : .clear, in: RoundedRectangle(cornerRadius: 2))
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Palette.accent, lineWidth: filled ? 0 : 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Unterstrichener Textknopf für Nebenwege („Fertig“, „ändern“).
struct UnderlineButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(AppFont.bodyBold).underline().foregroundStyle(Palette.ink)
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
    }
}

/// Lernkasten als Fahrbahn: vier Abschnitte nebeneinander, Breite nach Anzahl, gestrichelte Mittellinie.
struct LaneBar: View {
    let counts: [Stage: Int]
    var height: CGFloat = 40
    var dashed = true
    var body: some View {
        let total = max(1, Stage.allCases.reduce(0) { $0 + (counts[$1] ?? 0) })
        GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach(Stage.allCases, id: \.self) { s in
                    Rectangle().fill(Palette.stage(s))
                        .frame(width: geo.size.width * CGFloat(counts[s] ?? 0) / CGFloat(total))
                }
            }
            .overlay {
                if dashed { LaneDivider(color: Palette.bg.opacity(0.85)) }
            }
            .overlay(alignment: .top) { Rectangle().fill(Palette.ink).frame(height: 2) }
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.ink).frame(height: 2) }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel(Stage.allCases.map { "\(T($0.titleKey)) \(counts[$0] ?? 0)" }.joined(separator: ", "))
    }
}

/// Symbole der Menüleiste und kleine Marker in Verkehrszeichen-Formen.
enum SignForm { case diamond, square, octagon, triangle, circle }

struct SignFormShape: Shape {
    let form: SignForm
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY), w = r.width, h = r.height
        switch form {
        case .diamond:
            p.move(to: CGPoint(x: c.x, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: c.y))
            p.addLine(to: CGPoint(x: c.x, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: c.y)); p.closeSubpath()
        case .square:
            p.addRect(r.insetBy(dx: w * 0.08, dy: h * 0.08))
        case .octagon:
            let k = w * 0.29
            p.move(to: CGPoint(x: r.minX + k, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX - k, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY + k)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - k))
            p.addLine(to: CGPoint(x: r.maxX - k, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX + k, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY - k)); p.addLine(to: CGPoint(x: r.minX, y: r.minY + k)); p.closeSubpath()
        case .triangle:
            p.move(to: CGPoint(x: c.x, y: r.minY + h * 0.05)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - h * 0.05))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY - h * 0.05)); p.closeSubpath()
        case .circle:
            p.addEllipse(in: r.insetBy(dx: w * 0.04, dy: h * 0.04))
        }
        return p
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func result(_ ok: Bool) { UINotificationFeedbackGenerator().notificationOccurred(ok ? .success : .error) }
}

extension View {
    /// Asphalt-Hintergrund über den ganzen Bildschirm.
    func asphalt() -> some View { background(Palette.bg.ignoresSafeArea()) }
}
