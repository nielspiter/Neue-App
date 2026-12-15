import SwiftUI
import UIKit

/// Grundstil „Tiefenlot in LimitBell-Türkis“ (Runde 2, Einigung Claude-Blindprüfung + Astra 15.12.): reines Weiß, Tinte statt Schwarz,
/// Haarlinien statt schwerer Karten, große leichte Differenzbeträge, Türkis des App-Symbols als einziger Akzent, Gelb nur für die Schwelle.
/// Alle Farben und Maße nur hier.
enum Palette {
    static let accent = dynamic(0x007C89, 0x3CC8D6)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x14243B, 0xEEF3F6)
    /// Wunschpreis-Schwelle (nur dafür).
    static let mark = hex(0xF5C400)
    static let onMark = hex(0x14243B)
    static let down = dynamic(0x007463, 0x4FD6B5)
    static let up = dynamic(0xAD3B55, 0xFF8AA0)
    static let muted = dynamic(0x52647A, 0x9AA9B6)
    static let line = dynamic(0xD9E2EE, 0x2C3740)
    static let hair = dynamic(0xE6ECF3, 0x232D35)
    static let paper = dynamic(0xFFFFFF, 0x0B1116)
    static let wash = dynamic(0xF5F8FC, 0x141C22)
    static let soft = dynamic(0xE3F2F4, 0x123038)
    static let radius: CGFloat = 16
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

/// Umriss des App-Symbols „Schwellenklang“: Preisschild oben (abgeschrägte Schultern), Glocke unten. Koordinaten aus dem Logo (608 × 492).
struct BellOutline: Shape {
    func path(in r: CGRect) -> Path {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.minX + (x - 208) / 608 * r.width, y: r.minY + (y - 166) / 492 * r.height)
        }
        var p = Path()
        p.move(to: pt(432, 166))
        p.addLine(to: pt(592, 166))
        p.addLine(to: pt(730, 304))
        p.addLine(to: pt(730, 416))
        p.addCurve(to: pt(816, 618), control1: pt(730, 504), control2: pt(756, 558))
        p.addLine(to: pt(816, 658))
        p.addLine(to: pt(208, 658))
        p.addLine(to: pt(208, 618))
        p.addCurve(to: pt(294, 416), control1: pt(268, 558), control2: pt(294, 504))
        p.addLine(to: pt(294, 304))
        p.closeSubpath()
        return p
    }
}

/// Kleines Markenzeichen wie das App-Symbol: Glocke in Preisschild-Form, gelbe Schwelle, Klöppel darunter.
struct TagMark: View {
    var width: CGFloat = 18

    var body: some View {
        VStack(spacing: width * 0.06) {
            ZStack(alignment: .top) {
                BellOutline().fill(Palette.accent)
                Circle().fill(Palette.paper).frame(width: width * 0.16, height: width * 0.16)
                    .padding(.top, width * 0.2)
            }
            .frame(width: width * 0.9, height: width * 0.73)
            Capsule().fill(Palette.mark).frame(width: width, height: max(2, width * 0.08))
            Circle().fill(Palette.mark).frame(width: width * 0.18, height: width * 0.18)
        }
        .accessibilityHidden(true)
    }
}

/// Zielspalt (Markenzeichen 2, nach Astra „Tiefenlot“): zwei feine Pfeile, die aufeinander zuzeigen.
/// Je kleiner der Abstand zum Wunschpreis, desto enger der Spalt; am Ziel berühren sie sich mit einem Punkt.
struct ZielSpalt: View {
    /// 0 … 1, 1 = Wunschpreis erreicht.
    let fill: Double
    var width: CGFloat = 110

    var body: some View {
        let f = CGFloat(min(max(fill, 0), 1))
        let gap = (1 - f) * width * 0.5
        let reached = f >= 1
        let color = reached ? Palette.down : Palette.accent
        Canvas { ctx, size in
            let y = size.height / 2
            let mid = size.width / 2
            let l = mid - gap / 2, rgt = mid + gap / 2
            var p = Path()
            p.move(to: CGPoint(x: 1, y: y)); p.addLine(to: CGPoint(x: l, y: y))
            p.move(to: CGPoint(x: l - 5, y: y + 5)); p.addLine(to: CGPoint(x: l, y: y))
            p.move(to: CGPoint(x: size.width - 1, y: y)); p.addLine(to: CGPoint(x: rgt, y: y))
            p.move(to: CGPoint(x: rgt + 5, y: y - 5)); p.addLine(to: CGPoint(x: rgt, y: y))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            if reached {
                ctx.fill(Path(ellipseIn: CGRect(x: mid - 3, y: y - 3, width: 6, height: 6)), with: .color(Palette.mark))
            }
        }
        .frame(width: width, height: 20)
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
