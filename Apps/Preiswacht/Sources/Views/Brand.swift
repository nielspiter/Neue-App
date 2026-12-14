import SwiftUI
import UIKit

/// Grundstil „Pegellatte“ (vorläufig, bis Astra-Abstimmung): Weiß, Tusche, Pegel-Petrol, Signalgelb nur für den Wunschpreis.
/// Alle Farben und Maße nur hier, damit ein späterer Wechsel des Grundstils ohne Umbau der Bildschirme geht.
enum Palette {
    static let accent = dynamic(0x007C89, 0x4DD0D8)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x0D1B1E, 0xEEF4F5)
    /// Wunschpreis-Marke (nur dafür).
    static let mark = hex(0xFFCC00)
    static let onMark = hex(0x0D1B1E)
    static let down = dynamic(0x00744F, 0x52D69B)
    static let up = dynamic(0xB3261E, 0xFF8A80)
    static let muted = dynamic(0x4A5B5F, 0xA7B6B9)
    static let line = dynamic(0x0D1B1E, 0x5D6E72)
    static let hair = dynamic(0xD5DEDF, 0x2A3639)
    static let paper = dynamic(0xFFFFFF, 0x0A1214)
    static let wash = dynamic(0xEEF5F6, 0x132024)
    static let radius: CGFloat = 2
    static let rule: CGFloat = 2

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

/// Schrift-Rangordnung: Hubot Sans (schmal) für Titel, Pathway Extreme für Text, Victor Mono für Preise und Messwerte.
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        .custom("Hubot Sans", size: size, relativeTo: style).weight(.heavy)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom("Pathway Extreme", size: size, relativeTo: style).weight(weight)
    }

    /// Preise und Zahlen, gleich breite Ziffern.
    static func price(_ size: CGFloat, _ weight: Font.Weight = .bold, _ style: Font.TextStyle = .title) -> Font {
        .custom("Victor Mono", size: size, relativeTo: style).weight(weight)
    }

    /// Kleine Bezeichnung in Großbuchstaben (wie die Beschriftung einer Messlatte).
    static let label = text(11.5, .bold, .caption)
}

/// Pegellatte quer: Schwarz-Weiß-Felder, gefüllt bis zum aktuellen Stand, gelbe Marke = Wunschpreis (Markenzeichen 1).
struct PegelBar: View {
    /// 0 … 1, 1 = Wunschpreis erreicht.
    let fill: Double
    var height: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            let n = 12
            let w = geo.size.width / CGFloat(n)
            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    ForEach(0..<n, id: \.self) { i in
                        Rectangle().fill(i % 2 == 0 ? Palette.ink : Palette.paper)
                            .frame(width: w)
                            .opacity(Double(i) < fill * Double(n) ? 1 : 0.18)
                    }
                }
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 1))
                Rectangle().fill(Palette.mark).frame(width: 4, height: height + 8)
                    .offset(x: geo.size.width - 4)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Dünne Tusche-Linie mit Teilstrichen (Abschnitts-Trenner im Stil einer Pegellatte, Markenzeichen 2).
struct GaugeRule: View {
    var body: some View {
        GeometryReader { geo in
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: geo.size.width, y: 0))
                var x: CGFloat = 0
                var i = 0
                while x <= geo.size.width {
                    p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: i % 5 == 0 ? 8 : 4))
                    x += 8; i += 1
                }
            }
            .stroke(Palette.line, lineWidth: 1)
        }
        .frame(height: 8)
        .accessibilityHidden(true)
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

/// Umriss des Lowtag-Anhängers: Rechteck, unten spitz zulaufend (Logo „Kerbe“).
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

/// Großer Knopf im Stil: eckig, gefüllt.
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
            .font(Typo.text(16, .bold, .headline))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
            .background(filled ? Palette.accent : Palette.paper)
            .overlay(Rectangle().stroke(filled ? Color.clear : Palette.ink, lineWidth: Palette.rule))
        }
        .buttonStyle(.plain)
    }
}

extension String {
    var upper: String { uppercased(with: AppLang.locale) }
}
