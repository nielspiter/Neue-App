import SwiftUI

// Kleine Bausteine des Grundstils „Rätselheft“: Lochrand-Zettel, Stempel, Stufenleiste, Nummern-Kästchen,
// Hinweis-Kasten mit Seitenbalken. Alle Maße und Farben aus `Look` (Style.swift).

/// Rechteck ohne obere Kante: Rahmen des Lochrand-Zettels (oben sitzt der Lochrand).
struct OpenTopRectangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

/// Lochrand: eine Reihe runder Punkte wie beim abgerissenen Blockzettel.
struct PunchedEdge: View {
    var color: Color = Look.rule

    init(color: Color = Look.rule) {
        self.color = color
    }

    var body: some View {
        Canvas { context, size in
            let diameter = Look.punch
            let count = max(2, Int((size.width - diameter) / (diameter * 2)) + 1)
            let step = (size.width - diameter) / CGFloat(count - 1)
            for index in 0..<count {
                let dot = CGRect(x: CGFloat(index) * step, y: 0, width: diameter, height: diameter)
                context.fill(Path(ellipseIn: dot), with: .color(color))
            }
        }
        .frame(height: Look.punch)
        .accessibilityHidden(true)
    }
}

/// Zettel mit Lochrand oben, Zettel-Fläche und 3-pt-Rahmen. Der Inhalt bringt seinen Innenabstand selbst mit.
struct PaperNote<Content: View>: View {
    let fill: Color
    let content: Content

    init(fill: Color = Look.card, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PunchedEdge()
            content
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background {
            fill.padding(.top, Look.punch / 2)
        }
        .overlay {
            OpenTopRectangle()
                .stroke(Look.rule, lineWidth: Look.border)
                .padding(.top, Look.punch / 2)
        }
    }
}

/// Gedrehter Rechteck-Stempel („VORSICHT“). Groß mit Doppelrahmen im Betrugs-Ergebnis, klein in Listen.
struct Stamp: View {
    let text: String
    let color: Color
    let mini: Bool

    init(text: String, color: Color, mini: Bool = false) {
        self.text = text
        self.color = color
        self.mini = mini
    }

    var body: some View {
        Text(text)
            .font(mini ? Look.stampMini : Look.stamp)
            .textCase(.uppercase)
            .tracking(mini ? 0.4 : 1.5)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(color)
            .padding(.horizontal, mini ? 5 : 12)
            .padding(.vertical, mini ? 1 : 3)
            .background(Look.paper)
            .overlay(Rectangle().stroke(color, lineWidth: mini ? Look.border : 4))
            .padding(mini ? 0 : 5)
            .overlay {
                if !mini {
                    Rectangle().stroke(color, lineWidth: 2)
                }
            }
            .rotationEffect(.degrees(mini ? Look.stampTiltMini : Look.stampTilt))
            .padding(.vertical, mini ? 2 : 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
    }
}

extension ScamVerdict {
    /// Die drei Stufen der Stempelleiste, von Vorsicht bis Wohl harmlos.
    static let scale: [ScamVerdict] = [.caution, .unclear, .likelyHarmless]

    /// Ohne Urteil zählt der Zettel als „Unklar“ (lieber vorsichtig als harmlos).
    var scaleLevel: ScamVerdict { self == .none ? .unclear : self }
}

/// Dreiteilige Stempelleiste: alle drei Stufen sichtbar, die zutreffende ist in ihrer Stempelfarbe gefüllt.
struct StampScale: View {
    let verdict: ScamVerdict

    init(verdict: ScamVerdict) {
        self.verdict = verdict
    }

    var body: some View {
        HStack(spacing: -Look.border) {
            ForEach(ScamVerdict.scale, id: \.self) { level in
                let active = level == verdict.scaleLevel
                let color = VerdictStamp.color(level)
                Text(VerdictStamp.title(level))
                    .font(Look.capsLabel)
                    .textCase(.uppercase)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(active ? Look.onAccent : Look.mute)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(active ? color : Look.paper)
                    .overlay(Rectangle().stroke(active ? color : Look.rule, lineWidth: Look.border))
                    .zIndex(active ? 1 : 0)
            }
        }
        .padding(.horizontal, Look.border / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scam.scale.a11y", VerdictStamp.title(verdict.scaleLevel)))
    }
}

/// Nummer im Kästchen (Schritte gelb mit Rahmen, Gründe schwarz).
struct NumberSquare: View {
    let number: Int
    let fill: Color
    let ink: Color
    let framed: Bool
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 32

    init(_ number: Int, fill: Color = Look.highlight, ink: Color = Look.onHighlight, framed: Bool = true) {
        self.number = number
        self.fill = fill
        self.ink = ink
        self.framed = framed
    }

    var body: some View {
        Text(verbatim: String(number))
            .font(Look.stepNumber)
            .foregroundStyle(ink)
            .minimumScaleFactor(0.6)
            .frame(width: side, height: side)
            .background(fill)
            .overlay {
                if framed {
                    Rectangle().stroke(Look.rule, lineWidth: Look.border)
                }
            }
            .accessibilityHidden(true)
    }
}

/// Nummerierte Liste mit Kästchen-Nummern.
struct NumberedList: View {
    let items: [String]
    let fill: Color
    let ink: Color
    let framed: Bool

    init(_ items: [String], fill: Color = Look.highlight, ink: Color = Look.onHighlight, framed: Bool = true) {
        self.items = items
        self.fill = fill
        self.ink = ink
        self.framed = framed
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 12) {
                    NumberSquare(index + 1, fill: fill, ink: ink, framed: framed)
                    Text(item)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(index + 1). \(item)")
            }
        }
    }
}

/// Kasten mit 3-pt-Rahmen und dickem farbigem Balken links („Was Sie jetzt tun“, Hinweise).
struct SideBarBox<Content: View>: View {
    let bar: Color
    let fill: Color
    let framed: Bool
    let content: Content

    init(bar: Color, fill: Color = Look.paper, framed: Bool = true, @ViewBuilder content: () -> Content) {
        self.bar = bar
        self.fill = fill
        self.framed = framed
        self.content = content()
    }

    var body: some View {
        HStack(spacing: 0) {
            Rectangle().fill(bar).frame(width: Look.sideBar)
            content
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(fill)
        .overlay {
            if framed {
                Rectangle().stroke(Look.rule, lineWidth: Look.border)
            }
        }
    }
}

/// Zwei gleich breite Knöpfe nebeneinander; reicht der Platz nicht (große Schrift), untereinander.
struct ButtonPair<First: View, Second: View>: View {
    let first: First
    let second: Second

    init(@ViewBuilder first: () -> First, @ViewBuilder second: () -> Second) {
        self.first = first()
        self.second = second()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                first
                second
            }
            VStack(spacing: Look.tight) {
                first
                second
            }
        }
    }
}

/// Zwei aneinanderstoßende Wort-Schalter („Kleiner | Größer“, „An | Aus“, „Alle | Nur Prüfungen“).
/// `selected`: welcher Knopf gefüllt ist (nil = keiner).
struct SegmentPair: View {
    let left: String
    let right: String
    let selected: Int?
    let selectedFill: Color
    let selectedInk: Color
    let selectedBorder: Color
    let leftEnabled: Bool
    let rightEnabled: Bool
    let onLeft: () -> Void
    let onRight: () -> Void

    init(
        left: String, right: String, selected: Int?,
        selectedFill: Color = Look.accent, selectedInk: Color = Look.onAccent, selectedBorder: Color = Look.accent,
        leftEnabled: Bool = true, rightEnabled: Bool = true,
        onLeft: @escaping () -> Void, onRight: @escaping () -> Void
    ) {
        self.left = left
        self.right = right
        self.selected = selected
        self.selectedFill = selectedFill
        self.selectedInk = selectedInk
        self.selectedBorder = selectedBorder
        self.leftEnabled = leftEnabled
        self.rightEnabled = rightEnabled
        self.onLeft = onLeft
        self.onRight = onRight
    }

    var body: some View {
        HStack(spacing: -Look.border) {
            segment(left, isOn: selected == 0, enabled: leftEnabled, action: onLeft)
            segment(right, isOn: selected == 1, enabled: rightEnabled, action: onRight)
        }
        .padding(.horizontal, Look.border / 2)
    }

    private func segment(_ title: String, isOn: Bool, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Look.button)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? selectedInk : Look.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(isOn ? selectedFill : Look.paper)
                .overlay(Rectangle().stroke(isOn ? selectedBorder : Look.rule, lineWidth: Look.border))
                .opacity(enabled ? 1 : 0.4)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .zIndex(isOn ? 1 : 0)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
