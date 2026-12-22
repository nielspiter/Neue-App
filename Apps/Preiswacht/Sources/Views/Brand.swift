import SwiftUI
import UIKit

/// Grundstil „Tiefenlot in LimitBell-Türkis“ (Runde 2, Einigung Claude-Blindprüfung + Astra 15.12.): reines Weiß, Tinte statt Schwarz,
/// Haarlinien statt schwerer Karten, große leichte Differenzbeträge, Türkis des App-Symbols als einziger Akzent, Gelb nur für die Schwelle.
/// Alle Farben und Maße nur hier.
enum Palette {
    static let accent = dynamic(0x007B83, 0x3CC8D6)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x14243B, 0xEEF3F6)
    /// Wunschpreis-Schwelle (nur dafür).
    static let mark = hex(0xF0BE00)
    static let onMark = hex(0x14243B)
    /// Was bis zum Wunschpreis noch fehlt.
    static let gapFill = dynamic(0xFFF6D1, 0x3A3010)
    static let down = dynamic(0x007463, 0x4FD6B5)
    static let up = dynamic(0xAD3B55, 0xFF8AA0)
    static let muted = dynamic(0x52647A, 0x9AA9B6)
    static let line = dynamic(0xD9E2EE, 0x2C3740)
    static let hair = dynamic(0xE6ECF3, 0x232D35)
    static let paper = dynamic(0xFFFFFF, 0x0B1116)
    static let wash = dynamic(0xF5F8FC, 0x141C22)
    static let soft = dynamic(0xE3F2F4, 0x123038)
    static let radius: CGFloat = 14
    static let rule: CGFloat = 1
    /// Kartenrand und knappe Frist (Design-Abnahme D4).
    static let border = dynamic(0xE1E8EE, 0x2C3740)
    static let soon = dynamic(0x8A5A00, 0xFFB45E)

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

/// Feine Trennlinie (ersetzt die Teilstrich-Leiste der schweren Fassung).
struct GaugeRule: View {
    var body: some View {
        Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true)
    }
}

/// Markenzeichen „Preistreppe“ (Design-Abnahme D1): die letzten Preise als eine durchgehende Treppe, heutiger Preis als Punkt am Ende,
/// Wunschpreis als gelbe Linie. Der Abstand zwischen Punkt und gelber Linie zeigt, wie viel noch fehlt.
struct StairLine: View {
    /// Preise in zeitlicher Folge (mit Versand).
    let prices: [Double]
    let target: Double?

    /// Eckpunkte der Treppe in einer Fläche; jede Stufe schließt an die vorige an.
    static func corners(_ prices: [Double], target: Double?, in size: CGSize, inset: CGFloat = 5) -> [CGPoint] {
        guard let first = prices.first else { return [] }
        let all = prices + (target.map { [$0] } ?? [])
        let low = all.min() ?? first, high = all.max() ?? first
        func y(_ v: Double) -> CGFloat {
            high - low < 0.005 ? size.height / 2 : inset + CGFloat((high - v) / (high - low)) * (size.height - 2 * inset)
        }
        let end = size.width - inset
        let step = end / CGFloat(prices.count)
        var out = [CGPoint(x: 1, y: y(first))]
        for (i, v) in prices.enumerated() {
            let x = i == prices.count - 1 ? end : step * CGFloat(i + 1)
            if i > 0, let last = out.last { out.append(CGPoint(x: last.x, y: y(v))) }
            out.append(CGPoint(x: x, y: y(v)))
        }
        return out
    }

    static func targetY(_ prices: [Double], target: Double?, in size: CGSize, inset: CGFloat = 5) -> CGFloat? {
        guard let target, let first = prices.first else { return nil }
        let all = prices + [target]
        let low = all.min() ?? first, high = all.max() ?? first
        return high - low < 0.005 ? size.height / 2 : inset + CGFloat((high - target) / (high - low)) * (size.height - 2 * inset)
    }

    var body: some View {
        Canvas { ctx, size in
            if let y = Self.targetY(prices, target: target, in: size) {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                ctx.stroke(line, with: .color(Palette.mark), lineWidth: 2)
            }
            let points = Self.corners(prices, target: target, in: size)
            guard let start = points.first, let end = points.last else { return }
            var stairs = Path()
            stairs.move(to: start)
            for p in points.dropFirst() { stairs.addLine(to: p) }
            ctx.stroke(stairs, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - 3.5, y: end.y - 3.5, width: 7, height: 7)), with: .color(Palette.accent))
        }
        .accessibilityHidden(true)
    }
}

extension StairLine {
    /// Die letzten zehn Preise einer Wache, mit Versand wie der Wunschpreis.
    init(watch: Watch) {
        let ship = max(0, watch.shipping ?? 0)
        self.init(prices: watch.sortedMarks.suffix(10).map { $0.price + ship }, target: watch.targetPrice)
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

/// Großer Knopf, überall gleich: 56 pt hoch, Radius 14; gefüllt in Türkis (Hauptaktion) oder zart getönt (Nebenaktion).
struct BlockButton: View {
    let title: String
    var symbol: String? = nil
    var filled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) { BlockLabel(title: title, symbol: symbol, filled: filled) }
            .buttonStyle(.plain)
    }
}

/// Aussehen des großen Knopfs, auch für Bilder-Auswahl und Teilen.
struct BlockLabel: View {
    let title: String
    var symbol: String? = nil
    var filled = true

    var body: some View {
        HStack(spacing: 8) {
            if let symbol { Image(systemName: symbol) }
            Text(title).multilineTextAlignment(.center)
        }
        .font(Typo.text(16, .medium, .headline))
        .padding(.horizontal, 10).padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 56)
        .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
        .background(filled ? Palette.accent : Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .contentShape(Rectangle())
    }
}

/// Wunschpreis-Schild: die einzige gelbe Fläche der App.
struct TargetTag: View {
    let text: String

    var body: some View {
        Text(text).font(Typo.label).foregroundStyle(Palette.onMark).lineLimit(1)
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(Palette.mark, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
    }
}

extension String {
    /// Früher Großbuchstaben (schwere Fassung); im leichten Stil bleibt die normale Schreibweise.
    var upper: String { self }
}
