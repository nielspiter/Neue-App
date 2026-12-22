import SwiftUI
import PhotoCore

/// Markenzeichen Zollstock: grüner Strich mit Teilstrichen unter der wichtigsten Zahl eines Blatts (4 pt, alle 8 pt).
struct RulerLine: View {
    var height: CGFloat = 4

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: height)), with: .color(Palette.ruler))
            var index = 0
            var x: CGFloat = 0
            while x <= size.width - 1.5 {
                let length: CGFloat = index % 5 == 0 ? height + 8 : height + 4
                context.fill(Path(CGRect(x: x, y: 0, width: 1.5, height: length)), with: .color(Palette.ruler))
                x += 8
                index += 1
            }
        }
        .frame(height: height + 8)
        .accessibilityHidden(true)
    }
}

/// Zollstock als Mengenleiste (12 pt hoch): Teile in Farbe, Teilstriche in festen Beträgen (je 500 €, bei großen Summen gröber).
struct RulerBar: View {
    struct Segment: Identifiable {
        let id: String
        let cents: Int
        let color: Color
    }

    let segments: [Segment]
    var stepCents = RulerBar.baseStep
    static let baseStep = 50_000

    /// Teilstrich-Abstand, der auf dem iPhone noch zu zählen ist: höchstens rund 40 Striche.
    static func step(for total: Int) -> Int {
        for step in [baseStep, 100_000, 250_000, 500_000, 1_000_000, 5_000_000, 10_000_000] where total / step <= 40 { return step }
        return max(baseStep, total / 40)
    }

    /// Breite je Teil, damit die Anteile auf den Cent stimmen.
    static func widths(_ cents: [Int], width: CGFloat) -> [CGFloat] {
        let total = max(1, cents.reduce(0, +))
        return cents.map { width * CGFloat($0) / CGFloat(total) }
    }

    var body: some View {
        Canvas { context, size in
            let visible = segments.filter { $0.cents > 0 }
            let total = visible.reduce(0) { $0 + $1.cents }
            guard total > 0 else { return }
            let shape = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 2)
            context.clip(to: shape)
            var x: CGFloat = 0
            for (segment, width) in zip(visible, Self.widths(visible.map(\.cents), width: size.width)) {
                context.fill(Path(CGRect(x: x, y: 0, width: width, height: size.height)), with: .color(segment.color))
                x += width
            }
            var index = 1
            while index * stepCents < total {
                let position = size.width * CGFloat(index * stepCents) / CGFloat(total)
                let length = index % 5 == 0 ? size.height * 0.75 : size.height * 0.42
                context.fill(Path(CGRect(x: position - 0.5, y: size.height - length, width: 1, height: length)), with: .color(Palette.canvas))
                index += 1
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

/// Unterer fester Bereich auf Schreib- und Sendeseiten: weiß, obere Linie 1 pt (Prüfbericht D1).
struct ActionBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background {
                Palette.card
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.edge).frame(height: 1) }
            }
    }
}

/// Links die Summe (28 pt), rechts der Hauptknopf (56 pt). Bei sehr großer Schrift untereinander.
struct SumAndButton<Label: View>: View {
    let title: String
    let amount: String
    @ViewBuilder let button: () -> Label
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 28

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                sum.fixedSize()
                button().frame(minWidth: 132)
            }
            // Schmal oder große Schrift: Summe in einer Zeile, Knopf darunter über die ganze Breite.
            VStack(spacing: 10) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        titleText
                        Spacer(minLength: 0)
                        amountText
                    }
                    sum.frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                button()
            }
        }
    }

    private var titleText: some View { Text(title).font(.footnote).foregroundStyle(Palette.muted) }

    private var amountText: some View {
        Text(amount)
            .font(.system(size: min(size, 44), weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private var sum: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleText
            amountText
        }
        .accessibilityElement(children: .combine)
    }
}

/// Schrägstempel auf dem Blatt: „Angebot“ klappt beim Umwandeln zu „Rechnung“ um. Auch „Bezahlt“ und „Storniert“.
struct PaperStamp: View {
    enum Kind: Equatable {
        case offer, invoice, paid, cancelled

        var text: String {
            switch self {
            case .offer: T("kind.offer")
            case .invoice: T("kind.invoice")
            case .paid: T("stamp.paid")
            case .cancelled: T("stamp.cancelled")
            }
        }

        var color: Color {
            switch self {
            case .offer: Palette.stamp
            case .invoice, .paid: Palette.ok
            case .cancelled: Palette.alert
            }
        }
    }

    let kind: Kind
    /// 0 = Vorderseite, 1 = umgeklappt zu „Rechnung“.
    var flip: Double = 0

    var body: some View {
        FlipStamp(kind: kind, angle: flip * 180)
            .rotationEffect(.degrees(-9))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(flip > 0.5 ? Kind.invoice.text : kind.text)
    }
}

/// Dreht sich um die Längsachse; ab der Hälfte steht das neue Wort da.
private struct FlipStamp: View, Animatable {
    let kind: PaperStamp.Kind
    var angle: Double

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        let shown: PaperStamp.Kind = angle > 90 ? .invoice : kind
        Text(shown.text)
            .font(.system(size: 17, weight: .bold))
            .kerning(0.6)
            .lineLimit(1)
            .foregroundStyle(shown.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(shown.color, lineWidth: 2))
            .rotation3DEffect(.degrees(angle > 90 ? angle - 180 : angle), axis: (x: 1, y: 0, z: 0), perspective: 0.4)
    }
}
