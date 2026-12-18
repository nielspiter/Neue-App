import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Saldo Karten“ (Entwürfe Fassung 2, Projektstandard Design 14.12.2026 23:25, Platz 1 blind):
/// kühles Hellgrau, weiße Karten mit feinem Schatten, SF Pro, große Zahlen leicht, eine Akzentfarbe Azur #1D7CF2.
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

    /// Grund: kühles Hellgrau / echtes Dunkel
    static let bg = dynamic(0xF6F7F9, 0x0B0B0F)
    /// Text
    static let fg = dynamic(0x0B0B0F, 0xF4F5F7)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x6B7280, 0x9CA3AF)
    /// Akzent Azur (einzige Markenfarbe)
    static let ac = dynamic(0x1D7CF2, 0x4C9AFF)
    /// Helle Tönung des Akzents (Chips, Hinweisflächen)
    static let ac2 = dynamic(0xEAF3FE, 0x152437)
    static let card = dynamic(0xFFFFFF, 0x16171C)
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    static let ok = dynamic(0x0B0B0F, 0xF4F5F7)
    static let warn = dynamic(0xB45309, 0xF59E0B)
    /// Neutrale Fläche für Bildplatzhalter und Balken-Grund
    static let tint = dynamic(0xF1F2F4, 0x23252B)
    /// Text auf Akzent / Schwarz
    static let onDark = dynamic(0xFFFFFF, 0x0B0B0F)

    static let radius: CGFloat = 20
    static let smallRadius: CGFloat = 12
    static let gutter: CGFloat = 20

    /// Farbe eines Bereichs im MB-Maßstab.
    static func color(_ area: AreaKind) -> Color {
        switch area {
        case .expired: return ac
        case .series: return fg
        case .duplicates: return mute
        case .oldScreenshots: return Color(white: 0.79)
        case .videos: return Color(white: 0.45)
        }
    }
}

// MARK: Schrift

/// Schriftrollen (SF Pro). Alle wachsen mit der eingestellten Schriftgröße.
enum LFont {
    /// Große Zahl (Megabyte), leicht, gleich breite Ziffern.
    case display(CGFloat)
    /// Zahlen und kleine Werte (SF Pro, gleich breite Ziffern; Name bleibt aus Fassung 1).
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
            content.font(.system(size: size * scale, weight: .light, design: .default)).monospacedDigit().tracking(-1)
        case .mono(let size, let weight):
            content.font(.system(size: size * scale, weight: weight, design: .default)).monospacedDigit()
        case .label:
            content.font(.system(size: 13 * scale, weight: .semibold, design: .default))
        case .head(let size):
            content.font(.system(size: size * scale, weight: .bold, design: .default)).tracking(-0.4)
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Hintergrund (kühles Hellgrau).
    func lichtBackground() -> some View {
        background(LStyle.bg.ignoresSafeArea())
    }

    /// Weiße Karte mit feinem Schatten (Projektstandard).
    func lCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .background(RoundedRectangle(cornerRadius: LStyle.radius, style: .continuous).fill(LStyle.card))
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    /// Feiner Rand statt der dicken Rahmen aus Fassung 1.
    func lEdge(_ color: Color = LStyle.line, radius: CGFloat = LStyle.smallRadius, width: CGFloat = 1) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(color, lineWidth: width))
    }
}

// MARK: Bausteine

/// Grund-Chip („Flug vorbei · 3.11.“, „Am schärfsten“): Akzent auf heller Tönung, Pillenform.
/// Name `Stamp` bleibt aus Fassung 1; `dashed` = vermutet (grau), `rotation` wird nicht mehr genutzt.
struct Stamp: View {
    let text: String
    var dashed = false
    var rotation: Double = 0
    var size: CGFloat = 12

    var body: some View {
        Text(text)
            .lFont(.mono(size, .semibold))
            .lineLimit(1)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .foregroundStyle(dashed ? LStyle.mute : LStyle.ac)
            .background(Capsule().fill(dashed ? LStyle.tint : LStyle.ac2))
    }
}

/// Trennlinie zur Summe (Name aus Fassung 1; jetzt fein).
struct HeavyRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1) }
}

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1) }
}

/// Kreuz über verworfenen Bildern (fein, Akzent).
struct CrossMark: View {
    var body: some View {
        GeometryReader { geo in
            Path { p in
                p.move(to: .zero)
                p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                p.move(to: CGPoint(x: geo.size.width, y: 0))
                p.addLine(to: CGPoint(x: 0, y: geo.size.height))
            }
            .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 2, lineCap: .round))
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
                Capsule().fill(LStyle.tint)
                Capsule().fill(color).frame(width: max(4, geo.size.width * min(1, max(0, fraction))))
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
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(visible) { seg in
                    Rectangle().fill(LStyle.color(seg.area))
                        .frame(width: max(3, (geo.size.width - CGFloat(visible.count) * 2) * CGFloat(seg.bytes) / CGFloat(total)))
                }
            }
            .clipShape(Capsule())
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Knopf in Pillenform: Schwarz (Haupthandlung), Akzent (Löschen) oder feiner Umriss.
/// `.red` heißt aus Fassung 1 so und ist jetzt die Akzentfarbe.
struct LButtonStyle: ButtonStyle {
    enum Kind { case black, red, outline }
    var kind: Kind = .black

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
            : kind == .black ? LStyle.fg : kind == .red ? LStyle.ac : Color.clear
        let text: Color = !isEnabled ? LStyle.mute : kind == .outline ? LStyle.fg : LStyle.onDark
        configuration.label
            .textRole(.bodyStrong)
            .padding(.horizontal, 22)
            .frame(minHeight: 52)
            .foregroundStyle(text)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(kind == .outline ? LStyle.line : Color.clear, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule())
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
            ThinRule()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    Text(detail).textRole(.note).foregroundStyle(LStyle.mute)
                }
                Spacer(minLength: 8)
                Button(T("action.delete"), action: action)
                    .buttonStyle(LButtonStyle(kind: .red))
                    .disabled(!enabled)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 12)
        }
        .background(LStyle.card)
    }
}

/// Auswahl-Kreis (gefüllt = gewählt), wie in iOS Fotos.
struct CheckBox: View {
    let on: Bool
    var dashed = false

    var body: some View {
        ZStack {
            Circle().fill(on ? LStyle.ac : Color.clear)
            Circle().strokeBorder(on ? LStyle.ac : LStyle.mute.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: dashed ? [3, 2] : []))
            if on {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.white)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
