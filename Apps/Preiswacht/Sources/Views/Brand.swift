import SwiftUI
import UIKit

/// Grundstil „Klarwasser“ (Runde 2, leicht und modern; Platz 1 Claude + Blindprüfung, Astra-Abstimmung läuft): reines Weiß, kühle Flächen,
/// Lagunen-Türkis als einziger Akzent, Zitronengelb nur für die Kerbe (Wunschpreis). Alle Farben und Maße nur hier.
enum Palette {
    static let accent = dynamic(0x0898A8, 0x3CC8D6)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x0F1B24, 0xEEF3F6)
    /// Wunschpreis-Kerbe (nur dafür).
    static let mark = hex(0xFFCF1F)
    static let onMark = hex(0x0F1B24)
    static let down = dynamic(0x10A36B, 0x4FD69B)
    static let up = dynamic(0xE5484D, 0xFF8A80)
    static let muted = dynamic(0x66788A, 0x9AA9B6)
    static let line = dynamic(0xDCE3E8, 0x2C3740)
    static let hair = dynamic(0xE6ECF0, 0x232D35)
    static let paper = dynamic(0xFFFFFF, 0x0B1116)
    static let wash = dynamic(0xF4F8FA, 0x141C22)
    static let soft = dynamic(0xE3F4F6, 0x123038)
    static let radius: CGFloat = 22
    static let rule: CGFloat = 1

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static func hex(_ v: UInt32) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

/// Schrift: Onest (moderne Grotesk) in vier Schnitten; Preise groß und leicht mit gleich breiten Ziffern.
enum Typo {
    static func face(_ weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin, .light: return "Onest-Light"
        case .medium: return "Onest-Medium"
        case .semibold, .bold, .heavy, .black: return "Onest-SemiBold"
        default: return "Onest-Regular"
        }
    }

    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom(face(.medium), size: size, relativeTo: style)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom(face(weight == .bold || weight == .heavy ? .medium : weight), size: size, relativeTo: style)
    }

    /// Preise und Zahlen: groß leicht, klein normal; gleich breite Ziffern.
    static func price(_ size: CGFloat, _ weight: Font.Weight = .bold, _ style: Font.TextStyle = .title) -> Font {
        .custom(face(size >= 28 ? .light : .regular), size: size, relativeTo: style).monospacedDigit()
    }

    /// Kleine Bezeichnung in normaler Schreibweise.
    static let label = text(13, .regular, .caption)
}

/// Kerben-Leiste: feine runde Spur, gefüllt bis zum aktuellen Stand, gelbe Kerbe am Ende = Wunschpreis (Markenzeichen 1).
struct PegelBar: View {
    /// 0 … 1, 1 = Wunschpreis erreicht.
    let fill: Double
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.hair)
                Capsule().fill(Palette.accent).frame(width: max(height, geo.size.width * CGFloat(min(max(fill, 0), 1))))
                RoundedRectangle(cornerRadius: 1.5).fill(Palette.mark).frame(width: 3, height: height + 10)
                    .offset(x: geo.size.width - 2)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Feine Trennlinie (ersetzt die Teilstrich-Leiste der schweren Fassung).
struct GaugeRule: View {
    var body: some View {
        Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true)
    }
}

/// Trend-Pfeil als Treppenstufe statt Standard-Pfeil.
struct TrendMark: View {
    let trend: PriceRules.Trend

    var body: some View {
        Path { p in
            switch trend {
            case .down:
                p.move(to: CGPoint(x: 0, y: 2)); p.addLine(to: CGPoint(x: 6, y: 2)); p.addLine(to: CGPoint(x: 6, y: 12)); p.addLine(to: CGPoint(x: 14, y: 12))
            case .up:
                p.move(to: CGPoint(x: 0, y: 12)); p.addLine(to: CGPoint(x: 6, y: 12)); p.addLine(to: CGPoint(x: 6, y: 2)); p.addLine(to: CGPoint(x: 14, y: 2))
            case .flat:
                p.move(to: CGPoint(x: 0, y: 7)); p.addLine(to: CGPoint(x: 14, y: 7))
            }
        }
        .stroke(trend == .down ? Palette.down : trend == .up ? Palette.up : Palette.muted, style: StrokeStyle(lineWidth: 2.5, lineCap: .square))
        .frame(width: 14, height: 14)
        .accessibilityLabel(T(trend == .down ? "trend.down" : trend == .up ? "trend.up" : "trend.flat"))
    }
}

/// Umriss des LimitBell-Anhängers: Rechteck, unten spitz zulaufend (Logo „Kerbe“).
struct TagOutline: Shape {
    func path(in r: CGRect) -> Path {
        let tip = r.width * 0.42
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - tip))
        p.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - tip))
        p.closeSubpath()
        return p
    }
}

/// Kleines Markenzeichen wie das App-Symbol: Anhänger mit Lochkreis und gelber Wunschpreis-Kerbe.
struct TagMark: View {
    var width: CGFloat = 18

    var body: some View {
        let h = width * 1.73
        ZStack(alignment: .top) {
            TagOutline().fill(Palette.accent)
            Circle().fill(Palette.paper).frame(width: width * 0.24, height: width * 0.24)
                .padding(.top, width * 0.2)
            Rectangle().fill(Palette.mark).frame(width: width * 1.3, height: width * 0.16)
                .padding(.top, h * 0.56)
        }
        .frame(width: width, height: h)
        .accessibilityHidden(true)
    }
}

/// Großer Knopf: Pille; gefüllt in Tinte (Hauptaktion) oder zart getönt (Nebenaktion).
struct BlockButton: View {
    let title: String
    var symbol: String? = nil
    var filled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(Typo.text(16, .medium, .headline))
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(filled ? Palette.paper : Palette.ink)
            .background(filled ? Palette.ink : Palette.soft, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

extension String {
    /// Früher Großbuchstaben (schwere Fassung); im leichten Stil bleibt die normale Schreibweise.
    var upper: String { self }
}
