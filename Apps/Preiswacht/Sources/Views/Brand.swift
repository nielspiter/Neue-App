import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Tiefenlot in LimitBell-Türkis“ (Runde 2, Einigung Claude-Blindprüfung + Astra 15.12.): reines Weiß, Tinte statt Schwarz,
/// Haarlinien statt schwerer Karten, große leichte Differenzbeträge, Türkis des App-Symbols als einziger Akzent, Gelb nur für die Schwelle.
/// Alle Farben und Maße nur hier.
enum Palette {
    static let accent = dynamic(0x007B83, 0x3CC8D6)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x14243B, 0xEEF3F6)
    /// Der Wunschpreis als Zahl neben der gelben Linie (6,3:1).
    static let markInk = dynamic(0x7A5600, 0xEFBD08)
    /// Wunschpreis-Schwelle (nur dafür).
    static let mark = hex(0xF0BE00)
    static let onMark = hex(0x14243B)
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
    /// Strichlinien: früherer Wunschpreis, leere Treppe.
    static let dash = dynamic(0xC9CED6, 0x566471)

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
        let line = targetY(prices, target: target, in: size, inset: inset)
        func y(_ v: Double) -> CGFloat {
            let raw = high - low < 0.005 ? size.height / 2 : inset + CGFloat((high - v) / (high - low)) * (size.height - 2 * inset)
            // Solange etwas fehlt, bleibt zwischen Punkt und Linie immer Weiß sichtbar.
            guard let line, let target, v > target + 0.004 else { return raw }
            return max(1, min(raw, line - clearance))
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

    /// Punkt (2,5) + 5 pt Weiß + halbe Linie (1).
    static let clearance: CGFloat = 8.5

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
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - 2.5, y: end.y - 2.5, width: 5, height: 5)), with: .color(Palette.accent))
        }
        .accessibilityHidden(true)
    }
}

/// Kleine Treppe in der Liste, in allen Zeilen im selben Maßstab: Wer doppelt so weit vom Wunschpreis weg ist, hängt doppelt so hoch.
struct ScaleStairs: View {
    let prices: [Double]
    let target: Double

    /// Ab 25 % über dem Wunschpreis ist die volle Höhe erreicht.
    static let full = 0.25
    static let height: CGFloat = 32
    /// So viel Weiß bleibt immer zwischen Punkt und Linie, solange noch etwas fehlt.
    static let least: CGFloat = 5

    /// Höhe über der gelben Linie.
    static func rise(_ price: Double, target: Double) -> CGFloat {
        guard target > 0, price > target + 0.004 else { return 0 }
        return least + CGFloat(min(1, (price - target) / target / full)) * (28 - least)
    }

    var body: some View {
        Canvas { ctx, size in
            let base = size.height - 2, end = size.width - 4
            var line = Path()
            line.move(to: CGPoint(x: 0, y: base))
            line.addLine(to: CGPoint(x: size.width, y: base))
            ctx.stroke(line, with: .color(Palette.mark), lineWidth: 2)
            guard let first = prices.first, let last = prices.last else { return }
            var stairs = Path()
            stairs.move(to: CGPoint(x: 1, y: base - Self.rise(first, target: target)))
            for (i, p) in prices.enumerated() {
                let y = base - Self.rise(p, target: target)
                if i > 0 { stairs.addLine(to: CGPoint(x: end / CGFloat(prices.count) * CGFloat(i), y: y)) }
                stairs.addLine(to: CGPoint(x: end / CGFloat(prices.count) * CGFloat(i + 1), y: y))
            }
            ctx.stroke(stairs, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            let y = base - Self.rise(last, target: target)
            ctx.fill(Path(ellipseIn: CGRect(x: end - 3, y: y - 3, width: 6, height: 6)), with: .color(Palette.accent))
        }
        .frame(width: 120, height: Self.height)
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
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: 8) {
            if let symbol { Image(systemName: symbol) }
            Text(title).multilineTextAlignment(.center)
        }
        .font(Typo.text(16, .medium, .headline))
        .padding(.horizontal, 10).padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 56)
        // Gesperrt bleibt lesbar: eigene Farben statt Durchsichtigkeit.
        .foregroundStyle(!isEnabled ? Palette.muted : filled ? Palette.onAccent : Palette.ink)
        .background(!isEnabled ? Palette.wash : filled ? Palette.accent : Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .contentShape(Rectangle())
    }
}

extension String {
    /// Früher Großbuchstaben (schwere Fassung); im leichten Stil bleibt die normale Schreibweise.
    var upper: String { self }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexRow<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout(content).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexGap: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

/// Große Zahlen beginnen an derselben Kante wie der Text darüber: Der Leerraum links der ersten Ziffer wird abgezogen.
struct NumberEdge: ViewModifier {
    let first: Character?
    let size: CGFloat
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    /// Leerraum links je Ziffer in Onest Light mit gleich breiten Ziffern (Tausendstel der Schriftgröße).
    static let bearing: [Character: CGFloat] = ["0": 61, "1": 174, "2": 93, "3": 86, "4": 59, "5": 90, "6": 73, "7": 111, "8": 84, "9": 99]

    func body(content: Content) -> some View {
        let gap = (first.flatMap { Self.bearing[$0] } ?? 0) / 1000 * size * unit
        content.padding(.leading, -max(0, gap - 1))
    }
}

extension View {
    func numberEdge(_ text: String, size: CGFloat) -> some View { modifier(NumberEdge(first: text.first, size: size)) }
}

/// Währung neben einem Preisfeld: sichtbar und mit einem Tipp änderbar.
struct CurrencyMenu: View {
    @Binding var code: String

    var body: some View {
        Menu {
            Picker(T("currency.title"), selection: $code) {
                ForEach(Currencies.choices(including: code), id: \.self) { Text(Currencies.name($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(code)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 11, weight: .semibold))
            }
            .font(Typo.text(16, .medium)).foregroundStyle(Palette.accent)
            .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(T("currency.title"))
        .accessibilityValue(code)
        .accessibilityIdentifier("currencyMenu")
    }
}

/// Eingabefeld mit gut lesbarem Platzhalter (der von iOS ist zu blass).
struct ClearField: View {
    let title: String
    @Binding var text: String

    init(_ title: String, text: Binding<String>) {
        self.title = title
        _text = text
    }

    var body: some View { TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.muted)) }
}

/// Treffer: Die letzte Stufe fällt auf die Goldlinie, die Linie wird dick und schwingt einmal wie eine angeschlagene Glocke.
struct HitStairs: View {
    let id: UUID
    let prices: [Double]
    let target: Double
    @State private var fall: CGFloat = 0
    @State private var ring: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Je Wache einmal pro Start, nicht bei jedem Wechsel des Bereichs.
    @MainActor private static var played: Set<UUID> = []

    var body: some View {
        GeometryReader { geo in
            // Unter dem Ziel liegt die Stufe trotzdem auf der Linie; den genauen Preis sagt der Text.
            let shown = prices.map { max($0, target) }
            let points = StairLine.corners(shown, target: target, in: geo.size)
            let line = StairLine.targetY(shown, target: target, in: geo.size) ?? geo.size.height / 2
            let last = points.last ?? .zero
            let before = points.count >= 4 ? points[points.count - 3].y : last.y
            GoldString(y: line, phase: ring)
                .stroke(Palette.mark, style: StrokeStyle(lineWidth: ring > 0 ? 6 : 2, lineCap: .round))
            FallingStairs(points: points, before: before, fall: fall)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(Palette.accent).frame(width: 9, height: 9)
                .position(x: last.x, y: before + (last.y - before) * fall)
        }
        .accessibilityHidden(true)
        .task {
            guard !reduceMotion, !ShotDemo.isOn, !Self.played.contains(id) else {
                fall = 1
                ring = 1
                return
            }
            Self.played.insert(id)
            withAnimation(.easeIn(duration: 0.6)) { fall = 1 }
            try? await Task.sleep(for: .milliseconds(600))
            Haptics.tap()
            withAnimation(.linear(duration: 0.5)) { ring = 1 }
        }
    }
}

/// Die Goldlinie als Saite: schwingt mit 3 pt Ausschlag zweimal und kommt zur Ruhe.
struct GoldString: Shape {
    let y: CGFloat
    var phase: CGFloat
    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let swing = 3 * sin(phase * 4 * .pi) * (1 - phase)
        var p = Path()
        p.move(to: CGPoint(x: 0, y: y))
        p.addQuadCurve(to: CGPoint(x: rect.width, y: y), control: CGPoint(x: rect.width / 2, y: y + 2 * swing))
        return p
    }
}

/// Treppe, deren letzte Stufe von der vorigen Höhe herunterfällt.
struct FallingStairs: Shape {
    let points: [CGPoint]
    let before: CGFloat
    var fall: CGFloat
    var animatableData: CGFloat {
        get { fall }
        set { fall = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        var shown = points
        for i in shown.indices.suffix(2) where shown.count >= 4 { shown[i].y = before + (shown[i].y - before) * fall }
        p.addLines(shown)
        return p
    }
}

/// Noch kein Preis: die Treppe als Strichlinie über der Goldlinie, randlos.
struct EmptyStairs: View {
    var body: some View {
        Canvas { ctx, size in
            let prices: [Double] = [349, 329, 319, 299, 284]
            let y = StairLine.targetY(prices, target: 265, in: size, inset: 12) ?? size.height - 12
            var line = Path()
            line.move(to: CGPoint(x: 0, y: y))
            line.addLine(to: CGPoint(x: size.width, y: y))
            ctx.stroke(line, with: .color(Palette.mark), lineWidth: 3)
            var stairs = Path()
            stairs.addLines(StairLine.corners(prices, target: 265, in: size, inset: 12))
            ctx.stroke(stairs, with: .color(Palette.dash), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round, dash: [2, 8]))
        }
        .accessibilityHidden(true)
    }
}
