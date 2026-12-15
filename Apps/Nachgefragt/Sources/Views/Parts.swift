import SwiftUI

// Kleine Bausteine des Grundstils v2 „Smaragd leicht“ (DESIGN_STANDARD 23:25): Zettel-Karte, Urteils-Zeichen, Betrugs-Check-Skala
// (Markenzeichen 2), Nummern-Kreise, Hinweis-Fläche. Typnamen aus Grundstil v1 bleiben, damit die Bildschirme unverändert bleiben.
// Alle Maße und Farben aus `Look` (Style.swift).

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

/// Früher Lochrand des Blockzettels; im Grundstil v2 bewusst leer (keine Papier-Optik).
struct PunchedEdge: View {
    var color: Color = Look.rule

    init(color: Color = Look.rule) {
        self.color = color
    }

    var body: some View {
        EmptyView()
    }
}

/// Zettel als ruhige Karte: hellgraue Fläche, Radius 20, feine Linie. Der Inhalt bringt seinen Innenabstand selbst mit.
struct PaperNote<Content: View>: View {
    let fill: Color
    let content: Content

    init(fill: Color = Look.card, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(Look.rule, lineWidth: Look.border))
    }
}

/// Urteil („Vorsicht“): groß als leichtes, großes Wort mit Farbpunkt, klein als Punkt + Wort in Listen. Kein Stempel, nicht gedreht.
struct Stamp: View {
    let text: String
    let color: Color
    let mini: Bool
    @ScaledMetric(relativeTo: .body) private var dot: CGFloat = 10

    init(text: String, color: Color, mini: Bool = false) {
        self.text = text
        self.color = color
        self.mini = mini
    }

    var body: some View {
        HStack(spacing: mini ? 6 : 10) {
            Circle().fill(color).frame(width: mini ? dot * 0.8 : dot * 1.4, height: mini ? dot * 0.8 : dot * 1.4)
            Text(text)
                .font(mini ? Look.stampMini : Look.stamp)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(color)
        }
        .padding(.vertical, mini ? 0 : 4)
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

/// Betrugs-Check-Skala (Markenzeichen 2): feiner dreiteiliger Balken, die zutreffende Stufe in voller Farbe mit Punkt,
/// darunter die drei Wörter. Bedeutung nie nur über Farbe: das Wort der Stufe ist fett.
struct StampScale: View {
    let verdict: ScamVerdict

    init(verdict: ScamVerdict) {
        self.verdict = verdict
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(ScamVerdict.scale, id: \.self) { level in
                    let active = level == verdict.scaleLevel
                    Capsule()
                        .fill(VerdictStamp.color(level).opacity(active ? 1 : 0.22))
                        .frame(height: 8)
                        .overlay {
                            if active {
                                Circle().fill(Look.card).frame(width: 20, height: 20)
                                    .overlay(Circle().strokeBorder(Look.ink, lineWidth: 3))
                            }
                        }
                }
            }
            HStack(spacing: 4) {
                ForEach(ScamVerdict.scale, id: \.self) { level in
                    let active = level == verdict.scaleLevel
                    Text(VerdictStamp.title(level))
                        .font(active ? Look.bodyStrong : Look.small)
                        .foregroundStyle(active ? VerdictStamp.color(level) : Look.mute)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scam.scale.a11y", VerdictStamp.title(verdict.scaleLevel)))
    }
}

/// Nummer im Kreis (Schritte und Gründe), helle Akzent-Tönung, Rounded-Ziffern.
struct NumberSquare: View {
    let number: Int
    let fill: Color
    let ink: Color
    let framed: Bool
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 30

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
            .background(fill, in: Circle())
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

/// Hinweis-Fläche mit feinem Farbstrich links („Was Sie jetzt tun“, Hinweise), Radius 20.
struct SideBarBox<Content: View>: View {
    let bar: Color
    let fill: Color
    let framed: Bool
    let content: Content

    init(bar: Color, fill: Color = Look.card, framed: Bool = true, @ViewBuilder content: () -> Content) {
        self.bar = bar
        self.fill = fill
        self.framed = framed
        self.content = content()
    }

    var body: some View {
        HStack(spacing: 0) {
            Capsule().fill(bar).frame(width: Look.sideBar).padding(.vertical, 12).padding(.leading, 12)
            content
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(fill, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
        .overlay {
            if framed {
                RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(Look.rule, lineWidth: Look.border)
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

/// Zwei Wort-Schalter als ruhige Umschalt-Leiste („Kleiner | Größer“, „An | Aus“, „Alle | Nur Prüfungen“).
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
        HStack(spacing: 4) {
            segment(left, isOn: selected == 0, enabled: leftEnabled, action: onLeft)
            segment(right, isOn: selected == 1, enabled: rightEnabled, action: onRight)
        }
        .padding(4)
        .background(Look.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Look.rule, lineWidth: Look.border))
    }

    private func segment(_ title: String, isOn: Bool, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Look.button)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? selectedInk : Look.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(isOn ? selectedFill : Color.clear, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .opacity(enabled ? 1 : 0.4)
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .zIndex(isOn ? 1 : 0)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
