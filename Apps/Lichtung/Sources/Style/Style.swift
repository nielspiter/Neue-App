import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Kontaktbogen“ (Entwürfe v1, Platz 1): Fotopapier-Weiß, Filmschwarz, Fettstift-Rot nur für Markierungen
/// und Stempel. Alle Werte stehen nur hier, damit sich der Stil später an einer Stelle tauschen lässt.
enum LStyle {
    // MARK: Farben (hell / dunkel)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Fotopapier
    static let bg = dynamic(0xF1F2F0, 0x121212)
    /// Filmschwarz (Text)
    static let fg = dynamic(0x141414, 0xF1F2F0)
    /// Nebentext (mindestens 4,5:1 auf `bg`)
    static let mute = dynamic(0x5A5B55, 0xA9AAA4)
    /// Fettstift-Rot
    static let ac = dynamic(0xD7261E, 0xFF5A4F)
    /// Gelb (selten, z. B. „vermutlich“)
    static let ac2 = dynamic(0xF2C200, 0xF2C200)
    static let card = dynamic(0xFFFFFF, 0x1E1E1E)
    static let line = dynamic(0xC9CAC4, 0x3A3B38)
    static let ok = dynamic(0x1E7A46, 0x4CC27E)
    static let warn = dynamic(0xB86E00, 0xE6A23C)
    /// Blau-Grau für Bildflächen
    static let tint = dynamic(0x8A97A3, 0x5E6A75)
    /// Text auf Rot / Schwarz
    static let onDark = dynamic(0xFFFFFF, 0x141414)

    static let radius: CGFloat = 2
    static let gutter: CGFloat = 20

    /// Farbe eines Bereichs im MB-Maßstab.
    static func color(_ area: AreaKind) -> Color {
        switch area {
        case .expired: return ac
        case .series: return fg
        case .duplicates: return tint
        case .oldScreenshots: return line
        case .videos: return mute
        }
    }
}

// MARK: Schrift

/// Schriftrollen des Kontaktbogens. Alle wachsen mit der eingestellten Schriftgröße.
enum LFont {
    /// Große Zahl (Megabyte), fett, eng.
    case display(CGFloat)
    /// Ziffern und Etiketten in Monospace.
    case mono(CGFloat, Font.Weight)
    /// Kleine Überschrift in Versalien (z. B. „ALS NÄCHSTES · 1 VON 5“).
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
            content.font(.system(size: size * scale, weight: .heavy, design: .default)).monospacedDigit()
        case .mono(let size, let weight):
            content.font(.system(size: size * scale, weight: weight, design: .monospaced))
        case .label:
            content.font(.system(size: 11 * scale, weight: .bold, design: .monospaced)).tracking(0.8).textCase(.uppercase)
        case .head(let size):
            content.font(.system(size: size * scale, weight: .heavy, design: .default))
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Hintergrund Fotopapier.
    func lichtBackground() -> some View {
        background(LStyle.bg.ignoresSafeArea())
    }
}

// MARK: Bausteine

/// Stempel wie mit Fettstift: roter Rahmen, Versalien, leicht schräg („ABGELAUFEN 3.11.“, „SCHÄRFSTES“).
struct Stamp: View {
    let text: String
    var dashed = false
    var rotation: Double = -3
    var size: CGFloat = 10

    var body: some View {
        Text(text)
            .lFont(.mono(size, .bold))
            .textCase(.uppercase)
            .lineLimit(1)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .foregroundStyle(LStyle.ac)
            .background(LStyle.bg.opacity(0.85))
            .overlay(
                Rectangle().strokeBorder(LStyle.ac, style: StrokeStyle(lineWidth: 2, dash: dashed ? [4, 3] : []))
            )
            .rotationEffect(.degrees(rotation))
    }
}

/// Dicke Trennlinie in Schwarz.
struct HeavyRule: View {
    var body: some View { Rectangle().fill(LStyle.fg).frame(height: 2) }
}

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1) }
}

/// Rotes Kreuz über verworfenen Bildern.
struct CrossMark: View {
    var body: some View {
        GeometryReader { geo in
            Path { p in
                p.move(to: .zero)
                p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                p.move(to: CGPoint(x: geo.size.width, y: 0))
                p.addLine(to: CGPoint(x: 0, y: geo.size.height))
            }
            .stroke(LStyle.ac, style: StrokeStyle(lineWidth: 3, lineCap: .square))
        }
        .accessibilityHidden(true)
    }
}

/// Längenbalken am gemeinsamen Maßstab.
struct LengthBar: View {
    let fraction: Double
    var color: Color = LStyle.fg
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(LStyle.line.opacity(0.5))
                Rectangle().fill(color).frame(width: max(2, geo.size.width * min(1, max(0, fraction))))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// MB-Maßstab: Striche wie ein Lineal, darunter Bereiche als Streifen nach Größe.
struct RulerSegment: Identifiable {
    let area: AreaKind
    let bytes: Int64
    var id: String { area.rawValue }
}

struct MBRuler: View {
    let segments: [RulerSegment]

    private var visible: [RulerSegment] { segments.filter { $0.bytes > 0 } }
    private var total: Int64 { max(1, visible.reduce(0) { $0 + $1.bytes }) }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Canvas { context, size in
                let ticks = 60
                for i in 0...ticks {
                    let x = size.width * CGFloat(i) / CGFloat(ticks)
                    let h: CGFloat = i % 10 == 0 ? size.height : (i % 5 == 0 ? size.height * 0.7 : size.height * 0.45)
                    context.fill(Path(CGRect(x: min(x, size.width - 1), y: size.height - h, width: 1, height: h)), with: .color(LStyle.fg))
                }
            }
            .frame(height: 9)
            GeometryReader { geo in
                HStack(spacing: 2) {
                    ForEach(visible) { seg in
                        Rectangle().fill(LStyle.color(seg.area))
                            .frame(width: max(3, (geo.size.width - CGFloat(visible.count) * 2) * CGFloat(seg.bytes) / CGFloat(total)))
                    }
                }
            }
            .frame(height: 12)
        }
        .accessibilityHidden(true)
    }
}

/// Knopf: Schwarz gefüllt (Haupthandlung) oder Rot (Löschen) oder Umriss.
struct LButtonStyle: ButtonStyle {
    enum Kind { case black, red, outline }
    var kind: Kind = .black

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .padding(.horizontal, 18)
            .frame(minHeight: 50)
            .foregroundStyle(kind == .outline ? LStyle.fg : Color.white)
            .background(
                Rectangle().fill(kind == .black ? Color(uiColor: UIColor(red: 0.08, green: 0.08, blue: 0.08, alpha: 1))
                                 : kind == .red ? Color(uiColor: UIColor(red: 0.843, green: 0.149, blue: 0.118, alpha: 1)) : Color.clear)
            )
            .overlay(Rectangle().strokeBorder(kind == .outline ? LStyle.fg : Color.clear, lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: LStyle.radius))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Rectangle())
    }
}

/// Untere Leiste mit Auswahl und Lösch-Knopf („5 gewählt · 8,5 MB“ / „iOS fragt danach noch einmal“ / „Löschen …“).
struct DeleteBar: View {
    let title: String
    let detail: String
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HeavyRule()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    Text(detail).textRole(.note).foregroundStyle(LStyle.mute)
                }
                Spacer(minLength: 8)
                Button(T("action.delete"), action: action)
                    .buttonStyle(LButtonStyle(kind: .black))
                    .disabled(!enabled)
                    .opacity(enabled ? 1 : 0.4)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 12)
        }
        .background(LStyle.bg)
    }
}

/// Kästchen zum Auswählen (gefüllt = gewählt).
struct CheckBox: View {
    let on: Bool
    var dashed = false

    var body: some View {
        ZStack {
            Rectangle().fill(on ? LStyle.fg : Color.clear)
            Rectangle().strokeBorder(LStyle.fg, style: StrokeStyle(lineWidth: 1.5, dash: dashed ? [3, 2] : []))
            if on {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundStyle(LStyle.bg)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
