import SwiftUI

// Kleine Bausteine: Zettel mit umgeknickter Ecke (Markenzeichen), Urteil, Nummern, Hinweis-Fläche, Listenzeilen.
// Alle Maße und Farben aus `Look` (Style.swift).

/// Umriss des Zettels: runde Ecken, oben rechts schräg abgeschnitten.
struct FoldedShape: InsettableShape {
    var fold: CGFloat
    var radius: CGFloat
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        let round = min(radius, min(r.width, r.height) / 2)
        var path = Path()
        path.move(to: CGPoint(x: r.minX + round, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - fold, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX, y: r.minY + fold))
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY - round))
        path.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY), tangent2End: CGPoint(x: r.maxX - round, y: r.maxY), radius: round)
        path.addLine(to: CGPoint(x: r.minX + round, y: r.maxY))
        path.addArc(tangent1End: CGPoint(x: r.minX, y: r.maxY), tangent2End: CGPoint(x: r.minX, y: r.maxY - round), radius: round)
        path.addLine(to: CGPoint(x: r.minX, y: r.minY + round))
        path.addArc(tangent1End: CGPoint(x: r.minX, y: r.minY), tangent2End: CGPoint(x: r.minX + round, y: r.minY), radius: round)
        path.closeSubpath()
        return path
    }

    func inset(by amount: CGFloat) -> FoldedShape {
        var copy = self
        copy.inset += amount
        return copy
    }
}

/// Das umgeklappte Dreieck selbst.
struct FoldCorner: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// DER ZETTEL (Markenzeichen): weiße Fläche, feiner Rand, Ecke oben rechts umgeknickt. Der Inhalt bringt seinen Innenabstand mit.
struct PaperNote<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    private var shape: FoldedShape { FoldedShape(fold: Look.fold, radius: Look.radius) }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.paper, in: shape)
            .overlay(shape.strokeBorder(Look.noteEdge, lineWidth: Look.border))
            .overlay(alignment: .topTrailing) {
                FoldCorner()
                    .fill(Look.foldFill)
                    .overlay(FoldCorner().stroke(Look.noteEdge, lineWidth: Look.border))
                    .frame(width: Look.fold, height: Look.fold)
                    .accessibilityHidden(true)
            }
    }
}

/// Kleiner Zettel mit derselben Ecke: vor jeder Zeile in „Meine Zettel“ und als Zeichen auf der Bezahlseite.
struct FoldedNoteMark: View {
    let side: CGFloat
    var color: Color = Look.accent

    private var fold: CGFloat { side * 0.36 }

    var body: some View {
        FoldedShape(fold: fold, radius: side * 0.16)
            .fill(Look.highlight)
            .overlay(FoldedShape(fold: fold, radius: side * 0.16).strokeBorder(color, lineWidth: max(1.5, side / 28)))
            .overlay(alignment: .topTrailing) { FoldCorner().fill(color).frame(width: fold, height: fold) }
            .frame(width: side * 0.84, height: side)
            .accessibilityHidden(true)
    }
}

/// Begrüßung: ein echter kleiner Zettel statt eines Symbols. Zeigt sofort, was man bekommt.
struct ExampleNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("demo.q2.question"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
            PaperNote {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("demo.q2.title"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                        .padding(.trailing, Look.fold)
                    NumberedList([T("demo.q2.step1"), T("demo.q2.step2")])
                }
                .padding(16)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Urteil klein in Listen: Farbpunkt und Wort.
struct VerdictTag: View {
    let verdict: ScamVerdict
    @ScaledMetric(relativeTo: .body) private var dot: CGFloat = 9

    init(verdict: ScamVerdict) {
        self.verdict = verdict
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(VerdictHeader.color(verdict)).frame(width: dot, height: dot).accessibilityHidden(true)
            Text(ScamWords.title(verdict))
                .font(Look.capsLabel)
                .foregroundStyle(VerdictHeader.color(verdict))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Urteil groß, ganz oben auf dem Ergebnis: ein Wort und ein Satz. Bedeutung nie nur über die Farbe.
struct VerdictHeader: View {
    let verdict: ScamVerdict

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(ScamWords.title(verdict))
                .font(Look.verdict)
                .foregroundStyle(Self.color(verdict))
                .minimumScaleFactor(0.6)
            Text(ScamWords.subtitle(verdict))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    static func color(_ verdict: ScamVerdict) -> Color {
        switch verdict {
        case .caution: return Look.caution
        case .likelyHarmless: return Look.harmless
        case .unclear, .none: return Look.unclear
        }
    }
}

extension View {
    /// Markiert das Stück, das gerade vorgelesen wird.
    func spokenMark(_ isOn: Bool) -> some View {
        background {
            if isOn {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Look.highlight)
                    .padding(.horizontal, -6)
                    .padding(.vertical, -3)
            }
        }
    }
}

/// Nummer im Kreis (Schritte und Gründe), helle Akzent-Tönung.
struct NumberCircle: View {
    let number: Int
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 30

    init(_ number: Int) {
        self.number = number
    }

    var body: some View {
        Text(verbatim: String(number))
            .font(Look.stepNumber)
            .foregroundStyle(Look.onHighlight)
            .minimumScaleFactor(0.6)
            .frame(width: side, height: side)
            .background(Look.highlight, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Nummerierte Liste. `prefix` und `current` markieren die Zeile, die gerade vorgelesen wird („step.2“).
struct NumberedList: View {
    let items: [String]
    let prefix: String
    let current: String?

    init(_ items: [String], prefix: String = "", current: String? = nil) {
        self.items = items
        self.prefix = prefix
        self.current = current
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 12) {
                    NumberCircle(index + 1)
                    Text(item)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .spokenMark(current == "\(prefix).\(index)")
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(index + 1). \(item)")
            }
        }
    }
}

/// Ruhige Hinweis-Fläche.
struct HintBox<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
    }
}

/// Listenzeile zum Antippen: Symbol, Wort, Pfeil; feine Linie darunter.
struct ActionRow: View {
    let symbol: String
    let title: String
    var showsLine = true
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(Look.bodyStrong)
                    .foregroundStyle(isEnabled ? Look.accent : Look.mute)
                    .frame(minWidth: 30)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Look.bodyStrong)
                    .foregroundStyle(isEnabled ? Look.ink : Look.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 60)
            .overlay(alignment: .bottom) {
                if showsLine { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Knopf, der eine Nummer wählt. Kann das Gerät nicht telefonieren, bleibt die Nummer sichtbar und ein Hinweis erscheint.
struct CallButton: View {
    let title: String
    let url: URL?
    var kind: WordButtonStyle.Kind = .filled
    @Environment(\.openURL) private var openURL
    @State private var failed = false

    init(title: String, url: URL?, kind: WordButtonStyle.Kind = .filled) {
        self.title = title
        self.url = url
        self.kind = kind
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button(title) {
                guard let url else { failed = true; return }
                openURL(url) { accepted in failed = !accepted }
            }
            .buttonStyle(WordButtonStyle(kind: kind))
            if failed {
                Text(T("call.failed"))
                    .font(Look.small)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Seelische Krise: ruhige Worte, Krisentelefon des Landes, Notruf und die Vertrauensperson. Funktioniert ohne KI und ohne Internet.
struct CrisisBox: View {
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @Environment(\.openURL) private var openURL

    var body: some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        VStack(alignment: .leading, spacing: 12) {
            Text(T("crisis.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("crisis.text"))
                .font(Look.lead)
                .foregroundStyle(Look.ink)
            if let line = CrisisLine.current {
                CallButton(title: T("crisis.call", line.display), url: line.dialURL)
                Text(T("crisis.line", line.name))
                    .font(Look.body)
                    .foregroundStyle(Look.mute)
            } else {
                Button(T("crisis.directory")) { openURL(CrisisLine.directory) }
                    .buttonStyle(.word)
            }
            if let call = person.callURL {
                CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .outlined)
            }
            Text(T("crisis.danger"))
                .font(Look.body)
                .foregroundStyle(Look.ink)
            CallButton(title: T("emergency.call", EmergencyNumber.current), url: URL(string: "tel:\(EmergencyNumber.current)"), kind: .outlined)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Look.highlight, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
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

/// Zwei Wort-Schalter als ruhige Umschalt-Leiste („Kleiner | Größer“, „An | Aus“, „Alle | Prüfungen“).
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
                .foregroundStyle(isOn ? selectedInk : (enabled ? Look.ink : Look.mute))
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(isOn ? selectedFill : Color.clear, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .zIndex(isOn ? 1 : 0)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
