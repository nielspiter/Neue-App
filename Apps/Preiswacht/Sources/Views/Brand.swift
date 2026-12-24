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
    /// Türkis auf einer Fläche in Textfarbe (Streifen „Rückgängig“): die Werte getauscht.
    static let accentOnInk = dynamic(0x3CC8D6, 0x007B83)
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
    /// Platzhalter in Feldern: deutlich blasser als eine Eingabe.
    static let placeholder = dynamic(0x8593A3, 0x7C8B99)
    /// Strichlinien: früherer Wunschpreis, bezahlter Preis, die Treppe, die es noch nicht gibt.
    static let ghost = dynamic(0x9AA8B8, 0x71808E)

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

/// Markenzeichen „Preistreppe“. Eine Zeichenregel für alle Treppen: waagerecht echte Zeit vom ersten Messpunkt bis heute,
/// senkrecht echter Preis (mit Versand). Der Punkt ist heute, die gelbe Linie der Wunschpreis.
struct StairLine: View {
    let steps: [StairGeometry.Step]
    let target: Double?
    let now: Date
    /// So weit läuft die gelbe Linie links und rechts über den Text hinaus.
    var bleed: CGFloat = 0
    var big = true

    /// Solange etwas fehlt, liegt die Mitte des Punkts mindestens so weit über der Linie.
    static let clearance: CGFloat = 11
    private static let top: CGFloat = 2, bottom: CGFloat = 2

    /// Anteil eines Zeitpunkts zwischen erstem Messpunkt und heute.
    static func share(_ date: Date, of steps: [StairGeometry.Step], now: Date) -> CGFloat {
        guard let first = steps.first?.date, let last = steps.last?.date else { return 0 }
        let end = max(now, last)
        guard end > first else { return 0 }
        return CGFloat(date.timeIntervalSince(first) / end.timeIntervalSince(first))
    }

    private static func height(_ price: Double, _ steps: [StairGeometry.Step], _ target: Double?, _ size: CGSize) -> CGFloat {
        let all = steps.map(\.price) + (target.map { [$0] } ?? [])
        guard let low = all.min(), let high = all.max(), high - low >= 0.005 else { return size.height / 2 }
        return top + CGFloat((high - price) / (high - low)) * (size.height - top - bottom)
    }

    /// Eckpunkte der Treppe in einer Fläche; jede Stufe schließt an die vorige an.
    static func corners(_ steps: [StairGeometry.Step], target: Double?, in size: CGSize, now: Date) -> [CGPoint] {
        guard let first = steps.first else { return [] }
        let line = targetY(steps, target: target, in: size)
        func y(_ price: Double) -> CGFloat {
            let raw = height(price, steps, target, size)
            guard let line, let target, price > target + 0.004 else { return raw }
            return max(1, min(raw, line - clearance))
        }
        var out = [CGPoint(x: 0, y: y(first.price))]
        var level = y(first.price)
        for step in steps.dropFirst() {
            let x = share(step.date, of: steps, now: now) * size.width
            out.append(CGPoint(x: x, y: level))
            level = y(step.price)
            out.append(CGPoint(x: x, y: level))
        }
        out.append(CGPoint(x: size.width, y: level))
        return out
    }

    static func targetY(_ steps: [StairGeometry.Step], target: Double?, in size: CGSize) -> CGFloat? {
        guard let target, !steps.isEmpty else { return nil }
        return height(target, steps, target, size)
    }

    var body: some View {
        Canvas { ctx, size in
            let area = CGSize(width: max(1, size.width - 2 * bleed - 6), height: size.height)
            if let y = Self.targetY(steps, target: target, in: area) {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                ctx.stroke(line, with: .color(Palette.mark), lineWidth: big ? 3 : 2)
            }
            let points = Self.corners(steps, target: target, in: area, now: now).map { CGPoint(x: $0.x + bleed, y: $0.y) }
            guard let end = points.last else { return }
            var stairs = Path()
            stairs.addLines(points)
            ctx.stroke(stairs, with: .color(Palette.accent), style: StrokeStyle(lineWidth: big ? 2.5 : 2, lineCap: .round, lineJoin: .round))
            let r: CGFloat = big ? 4.5 : 3.5
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - r, y: end.y - r, width: 2 * r, height: 2 * r)), with: .color(Palette.accent))
        }
        .accessibilityHidden(true)
    }
}

/// Kleine Treppe in der Liste: dieselbe Zeichenregel, senkrecht in allen Zeilen im selben Maßstab. Wer doppelt so weit vom
/// Wunschpreis weg ist, hängt doppelt so hoch. Ist er erreicht, gibt die Linie nach wie beim großen Treffer.
struct ScaleStairs: View {
    let steps: [StairGeometry.Step]
    let target: Double
    let now: Date

    /// Ab 25 % über dem Wunschpreis ist die volle Höhe erreicht.
    static let full = 0.25
    static let height: CGFloat = 34
    /// So viel Weiß bleibt immer zwischen Punkt und Linie, solange noch etwas fehlt.
    static let least: CGFloat = 5
    private static let base: CGFloat = 30, dentDepth: CGFloat = 8, dentWidth: CGFloat = 36

    private var hit: Bool { (steps.last?.price ?? .infinity) <= target + 0.004 }

    /// Höhe über der gelben Linie.
    static func rise(_ price: Double, target: Double) -> CGFloat {
        guard target > 0, price > target + 0.004 else { return 0 }
        return least + CGFloat(min(1, (price - target) / target / full)) * (28 - least)
    }

    /// Eckpunkte der Treppe bis zum Punkt. Beim Treffer endet die Zeitachse mit dem Preis, der ihn brachte.
    static func corners(_ steps: [StairGeometry.Step], target: Double, now: Date, end: CGFloat, hit: Bool) -> [CGPoint] {
        guard let first = steps.first, let last = steps.last else { return [] }
        let until = hit ? last.date : now
        var level = base - rise(first.price, target: target)
        var out = [CGPoint(x: 1, y: level)]
        for step in steps.dropFirst() {
            let x = max(1, StairLine.share(step.date, of: steps, now: until) * end)
            out.append(CGPoint(x: x, y: level))
            level = base - rise(step.price, target: target)
            out.append(CGPoint(x: x, y: level))
        }
        if !hit { out.append(CGPoint(x: end, y: level)) }
        return out
    }

    var body: some View {
        Canvas { ctx, size in
            let end: CGFloat = hit ? 100 : size.width - 4
            ctx.stroke(goldLine(size.width, dent: end), with: .color(Palette.mark), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
            var points = Self.corners(steps, target: target, now: now, end: end, hit: hit)
            guard let last = points.last else { return }
            let dot = CGPoint(x: end, y: hit ? Self.base + Self.dentDepth - 4.5 : last.y)
            if hit, points.count > 1 { points[points.count - 1] = dot }
            if points.count > 1 {
                var stairs = Path()
                stairs.addLines(points)
                ctx.stroke(stairs, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: dot.x - 3.5, y: dot.y - 3.5, width: 7, height: 7)), with: .color(Palette.accent))
        }
        .frame(width: 120, height: hit ? Self.height + 7 : Self.height)
        .accessibilityHidden(true)
    }

    private func goldLine(_ width: CGFloat, dent x: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: Self.base))
        if hit { p.addDent(x: x, y: Self.base, width: Self.dentWidth, depth: Self.dentDepth) }
        p.addLine(to: CGPoint(x: width, y: Self.base))
        return p
    }
}

extension Path {
    /// Gerade bis zur Mulde, hinunter und wieder herauf.
    mutating func addDent(x: CGFloat, y: CGFloat, width: CGFloat, depth: CGFloat) {
        let half = width / 2, low = y + depth
        addLine(to: CGPoint(x: x - half, y: y))
        addCurve(to: CGPoint(x: x, y: low), control1: CGPoint(x: x - half / 2, y: y), control2: CGPoint(x: x - half / 2, y: low))
        addCurve(to: CGPoint(x: x + half, y: y), control1: CGPoint(x: x + half / 2, y: low), control2: CGPoint(x: x + half / 2, y: y))
    }
}

extension Watch {
    /// Alle Messpunkte als Stufen, mit Versand wie der Wunschpreis.
    var steps: [StairGeometry.Step] {
        let ship = max(0, shipping ?? 0)
        return sortedMarks.map { StairGeometry.Step(date: $0.date, price: $0.price + ship) }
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
    /// Mit Shop-Namen: eine Zeile, ein langer Name wird in der Mitte gekürzt.
    var oneLine = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { BlockLabel(title: title, symbol: symbol, filled: filled, oneLine: oneLine) }
            .buttonStyle(.plain)
    }
}

/// Aussehen des großen Knopfs, auch für Bilder-Auswahl und Teilen.
struct BlockLabel: View {
    let title: String
    var symbol: String? = nil
    var filled = true
    var oneLine = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            if let symbol { Image(systemName: symbol) }
            Text(title).multilineTextAlignment(.center).lineLimit(oneLine ? 1 : nil).truncationMode(.middle)
        }
        .font(Typo.text(17, .medium, .headline))
        // Höchstens 34 pt.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 84 : 56)
        // Gesperrt bleibt lesbar: eigene Farben statt Durchsichtigkeit.
        .foregroundStyle(!isEnabled ? Palette.muted : filled ? Palette.onAccent : Palette.ink)
        .background(!isEnabled ? Palette.hair : filled ? Palette.accent : Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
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

/// Der eine große Preis einer Seite: einzeilig, höchstens 88 pt, an derselben Kante wie der Text.
struct BigPrice: View {
    let text: String
    static let size: CGFloat = 64, line: CGFloat = 72, most: CGFloat = 88
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    init(_ text: String) { self.text = text }

    var body: some View {
        let size = min(Self.size * unit, Self.most)
        let gap = (text.first.flatMap { NumberEdge.bearing[$0] } ?? 0) / 1000 * size
        Text(text)
            .font(.custom(Typo.face(.light), fixedSize: size).monospacedDigit())
            .tracking(-0.02 * size)
            .foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.4)
            .frame(height: size * Self.line / Self.size)
            .padding(.leading, -max(0, gap - 1))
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

    var body: some View { TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.placeholder)) }
}

/// Markenzeichen „Die Linie schlägt an“: Die Treppe fällt mit ihrer letzten Stufe durch die Goldlinie. Vor dem Treffer liegt die Linie
/// gespannt da, beim Treffer gibt sie wie eine Glockensaite unter dem Punkt nach und behält die Mulde.
struct StringGeometry: Equatable {
    /// Waagerechte Stufen bis zur letzten Kante; der Fall danach gehört zum Punkt.
    let stairs: [CGPoint]
    /// Stelle, an der der Preis die Linie trifft: heute.
    let hitX: CGFloat
    let line: CGFloat
    static let dot: CGFloat = 14, thick: CGFloat = 4, depth: CGFloat = 28, reach: CGFloat = 110
    /// So viel Platz braucht die Mulde unter der Linie.
    static let below: CGFloat = 34

    /// Die Zeitachse endet mit dem Preis, der den Treffer brachte.
    init(steps: [StairGeometry.Step], target: Double, size: CGSize, start: CGFloat = 20) {
        let line = size.height - Self.below
        let hitX = start + (size.width - 2 * start) * 0.74
        self.line = line
        self.hitX = hitX
        guard steps.count > 1, let last = steps.last, hitX > start else { stairs = []; return }
        let before = Array(steps.dropLast()), base = line - Self.thick / 2 - 2
        let high = max(before.map(\.price).max() ?? target, target), span = high - target
        func y(_ price: Double) -> CGFloat {
            guard span >= 0.005, price > target + 0.004 else { return base }
            return min(2 + CGFloat((high - price) / span) * (line - 2), line - StairLine.clearance)
        }
        func x(_ date: Date) -> CGFloat { start + StairLine.share(date, of: steps, now: last.date) * (hitX - start) }
        var out: [CGPoint] = []
        for (i, step) in before.enumerated() {
            let next = i + 1 < before.count ? before[i + 1].date : last.date
            out.append(CGPoint(x: x(step.date), y: y(step.price)))
            out.append(CGPoint(x: x(next), y: y(step.price)))
        }
        stairs = out
    }

    /// So tief gibt die Saite nach. Das Nachschwingen macht die Feder der Bewegung, sie geht kurz über 1 hinaus.
    static func sag(_ phase: CGFloat) -> CGFloat { depth * max(0, phase) }

    /// Mitte des Punkts, der auf der Saite liegt.
    func dotY(fall: CGFloat, ring: CGFloat) -> CGFloat {
        let rest = line - Self.thick / 2 - Self.dot / 2
        let from = stairs.last?.y ?? rest
        return from + (rest - from) * min(1, max(0, fall)) + (fall >= 1 ? Self.sag(ring) : 0)
    }
}

/// Die Goldlinie von Bildkante zu Bildkante, mit der Mulde unter dem Punkt.
struct GoldString: Shape {
    let geometry: StringGeometry
    var ring: CGFloat
    var animatableData: CGFloat {
        get { ring }
        set { ring = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: geometry.line))
        p.addDent(x: geometry.hitX, y: geometry.line, width: StringGeometry.reach, depth: StringGeometry.sag(ring))
        p.addLine(to: CGPoint(x: rect.maxX, y: geometry.line))
        return p
    }
}

/// Die Treppe mit ihrer letzten Stufe, die bis zum Punkt herunterfällt (`dot`: nur der Punkt).
struct FallingStairs: Shape {
    let geometry: StringGeometry
    var fall: CGFloat
    var ring: CGFloat
    var dot = false
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(fall, ring) }
        set { fall = newValue.first; ring = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let y = geometry.dotY(fall: fall, ring: ring), r = StringGeometry.dot / 2
        var p = Path()
        if dot {
            p.addEllipse(in: CGRect(x: geometry.hitX - r, y: y - r, width: 2 * r, height: 2 * r))
        } else if !geometry.stairs.isEmpty {
            p.addLines(geometry.stairs)
            p.addLine(to: CGPoint(x: geometry.hitX, y: y))
        }
        return p
    }
}

/// Welche Treffer schon einmal gespielt haben, damit jeder nur einmal schwingt, auch nach einem Neustart.
enum PlayedHits {
    static func key(_ id: UUID, price: Double) -> String { id.uuidString + "." + String(Int((price * 100).rounded())) }

    /// Die Begrüßung schwingt ein einziges Mal, beim ersten Eindruck.
    static let welcome = "willkommen"

    static func known(_ key: String, defaults: UserDefaults = .standard) -> Bool {
        defaults.stringArray(forKey: Prefs.playedHitsKey)?.contains(key) ?? false
    }

    /// `true` beim ersten Mal; danach nie wieder für denselben Treffer.
    static func first(_ key: String, defaults: UserDefaults = .standard) -> Bool {
        var known = defaults.stringArray(forKey: Prefs.playedHitsKey) ?? []
        guard !known.contains(key) else { return false }
        known.append(key)
        defaults.set(Array(known.suffix(100)), forKey: Prefs.playedHitsKey)
        return true
    }
}

/// Markenzeichen in Bewegung, randlos: Die Treppe zeichnet sich, der Punkt fällt, iPhone tippt, die Linie gibt nach und schwingt wie eine
/// angeschlagene Saite zweimal aus. Danach bleibt die Mulde. Nur beim ersten Eindruck und einmal je Treffer, sonst steht gleich das Endbild.
struct RingingStairs: View {
    let steps: [StairGeometry.Step]
    let target: Double
    /// Unter diesem Schlüssel wird gemerkt, dass es schon geschwungen hat.
    let key: String
    /// Hier beginnt die Treppe; die Linie läuft immer von Kante zu Kante.
    let start: CGFloat
    @State private var drawn: CGFloat
    @State private var fall: CGFloat
    @State private var ring: CGFloat
    @State private var dot: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(steps: [StairGeometry.Step], target: Double, key: String, start: CGFloat = 20) {
        self.steps = steps
        self.target = target
        self.key = key
        self.start = start
        // Schwingt sie gleich, ist das erste Bild leer; sonst blitzte kurz das Ende auf.
        let waits = !ShotDemo.isShot && !ShotDemo.isOn && !UIAccessibility.isReduceMotionEnabled && !PlayedHits.known(key)
        _drawn = State(initialValue: waits ? 0 : 1)
        _fall = State(initialValue: waits ? 0 : 1)
        _ring = State(initialValue: waits ? 0 : 1)
        _dot = State(initialValue: !waits)
    }

    static let drawing = 1.2, falling = 0.25
    /// Dämpfung der Saite: 25 % über die Mulde hinaus, einmal zurück, dann still.
    static let damping = 0.4

    var body: some View {
        GeometryReader { geo in
            let g = StringGeometry(steps: steps, target: target, size: geo.size, start: start)
            GoldString(geometry: g, ring: ring)
                .stroke(Palette.mark, style: StrokeStyle(lineWidth: StringGeometry.thick, lineJoin: .round))
            FallingStairs(geometry: g, fall: fall, ring: ring)
                .trim(from: 0, to: drawn)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            FallingStairs(geometry: g, fall: fall, ring: ring, dot: true).fill(Palette.accent).opacity(dot ? 1 : 0)
        }
        .accessibilityHidden(true)
        .task(id: key) { await play() }
    }

    private func play() async {
        guard !ShotDemo.isShot, !ShotDemo.isOn, PlayedHits.first(key) else { return }
        guard !reduceMotion else {
            Haptics.tap()
            return
        }
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            drawn = 0
            fall = 0
            ring = 0
            dot = false
        }
        // Erst muss der Anfang auf dem Schirm sein, sonst hebt SwiftUI beides gegeneinander auf.
        try? await Task.sleep(for: .milliseconds(40))
        withAnimation(.easeInOut(duration: Self.drawing)) { drawn = 1 }
        try? await Task.sleep(for: .seconds(Self.drawing))
        dot = true
        withAnimation(.easeIn(duration: Self.falling)) { fall = 1 }
        try? await Task.sleep(for: .seconds(Self.falling))
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: Self.damping)) { ring = 1 }
    }
}

/// Noch kein Preis: gepunktet, wie es laufen soll, von „Heute“ bis genau auf die Goldlinie.
struct EmptyStairs: View {
    /// Ecken bei 393 Breite; senkrecht als Anteil der Höhe bis zur Linie.
    private static let plan: [(x: CGFloat, y: CGFloat)] = [(20, 0), (86, 0), (86, 0.237), (152, 0.237), (152, 0.45), (218, 0.45), (218, 0.704), (284, 0.704)]

    var body: some View {
        GeometryReader { geo in
            let line = geo.size.height - 18, top: CGFloat = 24, scale = geo.size.width / 393
            let hit = CGPoint(x: 284 * scale, y: line)
            Path { p in
                p.move(to: CGPoint(x: 0, y: line))
                p.addLine(to: CGPoint(x: geo.size.width, y: line))
            }
            .stroke(Palette.mark, lineWidth: 3)
            Path { p in
                p.addLines(Self.plan.map { CGPoint(x: $0.x * scale, y: top + $0.y * (line - top)) })
                p.addLine(to: CGPoint(x: hit.x, y: line - 10))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round, dash: [1, 6]))
            Circle().fill(Palette.accent).frame(width: 12, height: 12).position(hit)
            word(T("day.today")).frame(width: 140, alignment: .leading).position(x: 20 + 70, y: 9)
            word(T("empty.yours")).frame(width: max(1, geo.size.width - hit.x - 16), alignment: .leading)
                .position(x: hit.x + 12 + (geo.size.width - hit.x - 16) / 2, y: line - 14)
        }
        .accessibilityHidden(true)
    }

    private func word(_ text: String) -> some View {
        Text(text).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Ein Preisschild am Faden: zeigt, was fotografiert wird, statt ein leeres Kamerabild vorzutäuschen.
struct PriceTag: View {
    /// Schriftgröße des Preises; eine Adresse steht kleiner auf demselben Schild.
    static let big: CGFloat = 44
    let text: String
    var size = PriceTag.big

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).fill(Palette.paper)
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1.5))
            Path { p in
                p.move(to: CGPoint(x: 23, y: 23))
                p.addCurve(to: CGPoint(x: -34, y: -26), control1: CGPoint(x: 6, y: 10), control2: CGPoint(x: -4, y: -34))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            Circle().stroke(Palette.ghost, lineWidth: 1.5).frame(width: 14, height: 14).offset(x: 16, y: 16)
            VStack(spacing: 8) {
                Text(text).font(.custom("Onest-Light", fixedSize: size)).foregroundStyle(Palette.ink)
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                    // Kleinere Schrift steht auf derselben Goldlinie wie der Preis.
                    .frame(height: size < Self.big ? Self.big * 1.275 : nil, alignment: .bottom)
                Capsule().fill(Palette.mark).frame(width: 150, height: 3)
            }
            .padding(.horizontal, 16)
            .frame(width: 226, height: 146).offset(y: 8)
        }
        .frame(width: 226, height: 146)
        .rotationEffect(.degrees(-4))
        .offset(x: 14, y: 8)
        .frame(width: 300, height: 190)
        .accessibilityHidden(true)
    }
}
