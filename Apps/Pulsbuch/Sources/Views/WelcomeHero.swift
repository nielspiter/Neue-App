import SwiftUI
import PhotoCore

/// Begrüßung: ein Messgerät, dessen zwei Zahlen zum Strich werden. An seinen Enden stehen dieselben Zahlen: So liest man ihn überall. Darunter in zwei Sätzen, was die App tut und was nicht.
struct WelcomeHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.theme) private var theme
    @State private var progress: CGFloat = 0

    var body: some View {
        HeroLayout(isLarge: dynamicTypeSize.isAccessibilitySize, line: Praxis.lineHeight(Praxis.size(17))) {
            DeviceDrawing(progress: progress)
                // Bis an den Bildschirmrand: Das Gerät ragt links hinaus.
                .padding(.horizontal, -Praxis.gutter)
                .accessibilityHidden(true)
            Text(T("q.welcome.title")).font(Praxis.title(36)).kerning(-0.8).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
            Text(T("disclaimer.short") + " " + T("q.welcome.foot")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            // Zwei Messlatten, nie zu sehen: die Höhe des Ausschnitts und der leere Titel, den der Kern über das Bild setzt.
            Color.clear.containerRelativeFrame(.vertical).allowsHitTesting(false).accessibilityHidden(true)
            Text(verbatim: "").font(theme.heading(.largeTitle)).accessibilityHidden(true)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Der Kern hält über dem Bild Platz für einen Titel frei; hier steht er unter dem Bild.
        .padding(.top, -64)
        .padding(.bottom, -16)
        .overlay(alignment: .top) { if dynamicTypeSize.isAccessibilitySize { ScrollFade() } }
        .onAppear {
            guard !reduceMotion else { progress = 1; return }
            withAnimation(.easeOut(duration: 0.9).delay(0.35)) { progress = 1 }
        }
    }
}

/// Größte Schrift: Der Text läuft über dem Knopf „Weiter“ weich aus, statt mitten in einer Zeile an ihn zu stoßen. Der rollende Bereich
/// gehört dem Kern; der Auslauf liegt deshalb im Inhalt und wandert beim Rollen mit dessen unterem Rand.
private struct ScrollFade: View {
    private static let height: CGFloat = 44
    /// So weit reicht der Inhalt des Kerns unter dieses Bild (16 + 24).
    private static let below: CGFloat = 40

    var body: some View {
        GeometryReader { hero in
            let end: CGFloat = hero.size.height + Self.below
            let height: CGFloat = Self.height
            LinearGradient(stops: [.init(color: Praxis.paper.opacity(0), location: 0), .init(color: Praxis.paper, location: 0.7),
                                   .init(color: Praxis.paper, location: 1)], startPoint: .top, endPoint: .bottom)
                // Der Kern lässt links und rechts 24 Punkte Rand.
                .frame(width: hero.size.width + 48, height: height)
                .visualEffect { content, area in
                    let edge: CGFloat = area.bounds(of: .scrollView)?.maxY ?? end
                    // Ganz unten angekommen, steht die letzte Zeile klar da.
                    let share: CGFloat = min(max((end - edge) / 40, 0), 1)
                    return content.opacity(Double(share)).offset(y: edge - height)
                }
                .offset(x: -24)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Bild, Überschrift, zwei Sätze. Das Bild ist so groß, dass darunter alles ohne Rollen über „Weiter“ steht. Geht das nicht (größte Schrift),
/// so groß, dass die ganze Überschrift und der Anfang des Textes zu sehen sind; bleibt dafür zu wenig, entfällt es.
struct HeroLayout: Layout {
    let isLarge: Bool
    /// Höhe einer Textzeile.
    let line: CGFloat

    static let full: CGFloat = 376
    /// Kleiner ist auf dem Bild nichts mehr zu erkennen.
    static let least: CGFloat = 120
    private static let gap: CGFloat = 12
    /// Was der Kern um das Bild herum lässt (18 + 22 + 16 oben, 16 + 24 unten), weniger dem Rand, den `WelcomeHero` zurücknimmt (64 + 16).
    private static let around: CGFloat = 16

    /// `room`: Höhe für Bild und Texte zusammen. `title`: Überschrift, `rest`: die Sätze darunter, beide mit ihren Abständen.
    static func picture(room: CGFloat, title: CGFloat, rest: CGFloat, line: CGFloat, isLarge: Bool) -> CGFloat {
        guard room > 0 else { return full }
        let whole = room - title - rest
        if whole >= least { return min(whole, full) }
        // Es rollt ohnehin: Eine angeschnittene Zeile unter der Überschrift zeigt, dass es weitergeht.
        let start = room - title - gap - line * 1.5
        return isLarge && start >= least ? min(start, full) : 0
    }

    private struct Plan {
        var picture: CGFloat = 0
        var heights: [CGFloat] = []
        var total: CGFloat { picture + heights.reduce(0) { $0 + $1 + HeroLayout.gap } }
    }

    private func measure(_ width: CGFloat, _ subviews: Subviews) -> Plan {
        guard subviews.count == 6 else { return Plan() }
        let texts = (1...3).map { subviews[$0].sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        let shown = subviews[4].sizeThatFits(.unspecified).height
        let empty = subviews[5].sizeThatFits(.unspecified).height
        let picture = Self.picture(room: shown > 0 ? shown - empty - Self.around : 0, title: texts[0] + Self.gap,
                                   rest: texts[1] + texts[2] + 2 * Self.gap, line: line, isLarge: isLarge)
        return Plan(picture: picture, heights: texts)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: measure(width, subviews).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 6 else { return }
        let plan = measure(bounds.width, subviews)
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: plan.picture))
        // Ohne Bild hält der Abstand die Überschrift vom Fortschritt oben fern.
        var y = bounds.minY + plan.picture
        for (index, height) in plan.heights.enumerated() {
            y += Self.gap
            subviews[index + 1].place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading,
                                      proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
        for index in 4...5 { subviews[index].place(at: bounds.origin, anchor: .topLeading, proposal: .zero) }
    }
}

/// Gezeichnetes Blutdruck-Messgerät mit 132 zu 84, daneben derselbe Wert als Strich mit beiden Zahlen.
private struct DeviceDrawing: View, Animatable {
    /// 0 bis 1: erst laufen die Linien vom Gerät zum Strich, dann wächst er.
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    static let size = CGSize(width: 393, height: HeroLayout.full)
    private let casing = CGRect(x: -46, y: 4, width: 282, height: 344)
    private static let digit = CGSize(width: 37, height: 76)
    private static let small = CGSize(width: 16, height: 31)
    /// Höhe der oberen und der unteren Kante der Ziffern, zugleich die Enden des Strichs.
    private let upper: CGFloat = 48
    private let lower: CGFloat = 222

    var body: some View {
        Canvas { context, size in
            // Weniger Höhe: dieselbe Zeichnung im Ganzen kleiner, in der Mitte.
            let scale = min(size.height / Self.size.height, 1)
            guard scale > 0 else { return }
            if scale < 1 {
                context.translateBy(x: max(size.width - Self.size.width * scale, 0) / 2, y: 0)
                context.scaleBy(x: scale, y: scale)
            }
            drawDevice(in: context)
            let right = casing.maxX - 40
            // Unbenutzte Balken schimmern schwach durch, wie auf einer echten Anzeige.
            for top in [upper, lower - Self.digit.height] {
                drawNumber([8, 8, 8], right: right, top: top, digit: Self.digit, color: Praxis.ink.opacity(0.045), in: context)
            }
            drawNumber([1, 3, 2], right: right, top: upper, digit: Self.digit, color: Praxis.ink, in: context)
            drawNumber([8, 4], right: right, top: lower - Self.digit.height, digit: Self.digit, color: Praxis.ink, in: context)
            drawNumber([6, 8], right: right, top: lower + 18, digit: Self.small, color: Praxis.ink, in: context)
            drawStroke(in: context)
        }
    }

    private func gradient(_ top: Color, _ bottom: Color, in rect: CGRect) -> GraphicsContext.Shading {
        .linearGradient(Gradient(colors: [top, bottom]), startPoint: CGPoint(x: rect.midX, y: rect.minY), endPoint: CGPoint(x: rect.midX, y: rect.maxY))
    }

    private func drawDevice(in context: GraphicsContext) {
        var soft = context
        soft.addFilter(.blur(radius: 14))
        soft.fill(Path(roundedRect: CGRect(x: casing.minX + 14, y: casing.minY + 30, width: casing.width - 28, height: casing.height - 26), cornerRadius: 44),
                  with: .color(Color.black.opacity(0.12)))
        context.fill(Path(roundedRect: casing, cornerRadius: 50), with: .color(Praxis.shellEdge))
        let front = CGRect(x: casing.minX, y: casing.minY, width: casing.width - 1.5, height: casing.height - 3)
        context.fill(Path(roundedRect: front, cornerRadius: 49), with: gradient(Praxis.shellTop, Praxis.shellBottom, in: front))
        let screen = CGRect(x: casing.minX + 18, y: casing.minY + 18, width: casing.width - 36, height: 256)
        context.fill(Path(roundedRect: screen, cornerRadius: 28), with: gradient(Praxis.screenTop, Praxis.screenBottom, in: screen))
        label("SYS", at: CGPoint(x: 20, y: upper), in: context)
        label("DIA", at: CGPoint(x: 20, y: lower - Self.digit.height), in: context)
        label("PUL", at: CGPoint(x: 20, y: lower + 34), in: context)

        let key = CGRect(x: casing.midX - 21, y: casing.maxY - 56, width: 42, height: 42)
        context.fill(Path(ellipseIn: key), with: gradient(Praxis.keyTop, Praxis.keyBottom, in: key))
        var power = Path()
        power.addArc(center: CGPoint(x: key.midX, y: key.midY + 1), radius: 8, startAngle: .degrees(-50), endAngle: .degrees(230), clockwise: false)
        power.move(to: CGPoint(x: key.midX, y: key.midY - 10))
        power.addLine(to: CGPoint(x: key.midX, y: key.midY - 1))
        context.stroke(power, with: .color(Praxis.paper), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }

    private func label(_ text: String, at point: CGPoint, in context: GraphicsContext) {
        context.draw(Text(verbatim: text).font(.system(size: 13, weight: .semibold)).foregroundColor(Praxis.mute), at: point, anchor: .topLeading)
    }

    private func drawStroke(in context: GraphicsContext) {
        let x: CGFloat = 290
        let reach = min(progress / 0.4, 1)
        let grown = min(max((progress - 0.4) / 0.6, 0), 1)
        let start = casing.maxX + 9
        for y in [upper + 1, lower - 1] {
            var line = Path()
            line.move(to: CGPoint(x: start, y: y))
            line.addLine(to: CGPoint(x: start + (x - 9 - start) * reach, y: y))
            context.stroke(line, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        }
        guard grown > 0 else { return }
        let bar = CGRect(x: x, y: upper, width: 24, height: max((lower - upper) * grown, 24))
        context.fill(Path(roundedRect: bar, cornerRadius: 12), with: .color(Praxis.data))
        // Dieselben zwei Zahlen wie auf dem Gerät, jede genau an ihrem Ende des Strichs, der Name zur Mitte hin.
        let height = InkMetrics("0", size: Self.number).height
        number("132", at: CGPoint(x: x + 34, y: upper + height), in: context)
        number("84", at: CGPoint(x: x + 34, y: lower), in: context)
        name(T("value.top"), at: CGPoint(x: x + 34, y: upper + height + 6), anchor: .topLeading, in: context)
        name(T("value.bottom"), at: CGPoint(x: x + 34, y: lower - height - 6), anchor: .bottomLeading, in: context)
    }

    /// So groß stehen die zwei Zahlen neben dem Strich.
    private static let number: CGFloat = 28

    /// `point`: linke Kante auf der Grundlinie.
    private func number(_ text: String, at point: CGPoint, in context: GraphicsContext) {
        let word = context.resolve(Text(verbatim: text).font(.system(size: Self.number)).foregroundColor(Praxis.ink))
        let room = CGSize(width: 200, height: 100)
        context.draw(word, at: CGPoint(x: point.x, y: point.y - word.firstBaseline(in: room)), anchor: .topLeading)
    }

    private func name(_ text: String, at point: CGPoint, anchor: UnitPoint, in context: GraphicsContext) {
        // Rechts bleiben etwa 60 Punkte; längere Wörter werden kleiner.
        let size = min(17, 17 * 64 / max(Praxis.width(text, 17), 1))
        context.draw(Text(verbatim: text).font(.system(size: size)).foregroundColor(Praxis.mute), at: point, anchor: anchor)
    }

    // MARK: Ziffern der Anzeige

    /// Sieben Balken: oben, rechts oben, rechts unten, unten, links unten, links oben, Mitte.
    private static let segments: [Int: String] = [1: "bc", 2: "abged", 3: "abgcd", 4: "fgbc", 6: "afgedc", 8: "abcdefg"]

    private func drawNumber(_ digits: [Int], right: CGFloat, top: CGFloat, digit size: CGSize, color: Color, in context: GraphicsContext) {
        // Leicht nach rechts geneigt, der Fuß jeder Zahl bleibt stehen.
        var leaning = context
        leaning.concatenate(CGAffineTransform(a: 1, b: 0, c: -0.07, d: 1, tx: 0.07 * (top + size.height), ty: 0))
        for (index, digit) in digits.reversed().enumerated() {
            let x = right - CGFloat(index + 1) * size.width - CGFloat(index) * size.width * 0.3
            for segment in Self.segments[digit] ?? "" {
                leaning.fill(Self.shape(segment, in: CGRect(origin: CGPoint(x: x, y: top), size: size)), with: .color(color))
            }
        }
    }

    /// Ein Balken: Sechseck mit spitzen Enden, dazwischen ein schmaler Spalt.
    private static func shape(_ segment: Character, in rect: CGRect) -> Path {
        let thick = rect.height * 0.106
        let half = thick / 2
        let space = rect.height * 0.015
        let isFlat = segment == "a" || segment == "g" || segment == "d"
        let left = rect.minX + half
        let right = rect.maxX - half
        let top = rect.minY + half
        let middle = rect.midY
        let bottom = rect.maxY - half
        var from = CGPoint(x: left, y: top)
        var to = CGPoint(x: right, y: top)
        switch segment {
        case "g": from.y = middle; to.y = middle
        case "d": from.y = bottom; to.y = bottom
        case "b": from = CGPoint(x: right, y: top); to = CGPoint(x: right, y: middle)
        case "c": from = CGPoint(x: right, y: middle); to = CGPoint(x: right, y: bottom)
        case "f": to = CGPoint(x: left, y: middle)
        case "e": from = CGPoint(x: left, y: middle); to = CGPoint(x: left, y: bottom)
        default: break
        }
        var path = Path()
        if isFlat {
            from.x += space
            to.x -= space
            path.addLines([from, CGPoint(x: from.x + half, y: from.y - half), CGPoint(x: to.x - half, y: to.y - half), to,
                           CGPoint(x: to.x - half, y: to.y + half), CGPoint(x: from.x + half, y: from.y + half)])
        } else {
            from.y += space
            to.y -= space
            path.addLines([from, CGPoint(x: from.x + half, y: from.y + half), CGPoint(x: to.x + half, y: to.y - half), to,
                           CGPoint(x: to.x - half, y: to.y - half), CGPoint(x: from.x - half, y: from.y + half)])
        }
        path.closeSubpath()
        return path
    }
}
