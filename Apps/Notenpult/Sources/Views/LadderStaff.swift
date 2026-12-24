import SwiftUI
import PhotoCore

/// Die Tempo-Leiter, das Zeichen von NotaVolta: jede Stufe eine Notenlinie, versetzt wie eine Treppe. Geschafft dunkel, heute blau,
/// offen hell. Auf der heutigen Stufe sitzt ein Notenkopf; läuft das Metronom, hüpft er im Takt, nach „Sauber“ springt er höher.
struct LadderStaff: View {
    let ladder: TempoLadder
    let state: SectionState
    var height: CGFloat = 180
    /// Zählt mit jedem Schlag hoch (`Metronome.pulse`); 0 = ruht.
    var pulse = 0
    var showsLabels = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lift: CGFloat = 0

    /// Niedrige Fassung für die Übe-Seite und die Bezahlseite.
    private var isFlat: Bool { height < 100 }

    var body: some View {
        GeometryReader { geo in
            let g = LadderGeometry(count: ladder.steps.count, size: geo.size, isFlat: isFlat)
            let current = ladder.stepIndex(state.currentBpm)
            ZStack(alignment: .topLeading) {
                ForEach(0..<ladder.steps.count, id: \.self) { index in
                    Capsule()
                        .fill(color(index, current))
                        .frame(width: g.lineWidth, height: 3)
                        .position(g.center(index))
                }
                if showsLabels { labels(g) }
                NoteHead()
                    .scaleEffect(isFlat ? 0.68 : 1)
                    .position(x: g.center(current).x, y: g.center(current).y - (isFlat ? 6 : 8) - lift)
                    .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.35), value: current)
            }
        }
        .frame(height: height)
        .onChange(of: pulse) { _, _ in hop() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.ladder", state.currentBpm, ladder.startBpm, ladder.targetBpm))
    }

    private func color(_ index: Int, _ current: Int) -> Color {
        if state.status == .clean || index < current { return Stil.ink }
        return index == current ? Stil.accent : Stil.staff
    }

    /// Start links unter der ersten, Ziel rechts über der letzten Linie.
    private func labels(_ g: LadderGeometry) -> some View {
        ZStack(alignment: .topLeading) {
            Text(verbatim: "\(ladder.startBpm)").fixedSize().position(x: 14, y: g.center(0).y + (isFlat ? 12 : 16))
            if ladder.steps.count > 1 {
                Text(verbatim: "\(ladder.targetBpm)").fixedSize().position(x: g.size.width - 16, y: g.center(ladder.steps.count - 1).y - (isFlat ? 13 : 16))
            }
        }
        .font(Stil.text(.footnote))
        .monospacedDigit()
        .foregroundStyle(Stil.muted)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func hop() {
        guard !reduceMotion else { return }
        withAnimation(.easeOut(duration: 0.07)) { lift = isFlat ? 6 : 11 }
        withAnimation(.easeIn(duration: 0.12).delay(0.07)) { lift = 0 }
    }
}

/// Wo die Stufen liegen. Ohne Ansicht, damit es prüfbar ist.
struct LadderGeometry {
    let count: Int
    let size: CGSize
    var isFlat = false
    /// Platz für den Notenkopf mit Hals oben und die Startzahl unten.
    private var top: CGFloat { isFlat ? min(30, size.height * 0.42) : 46 }
    private var bottom: CGFloat { isFlat ? min(20, size.height * 0.28) : 26 }

    var lineWidth: CGFloat {
        let step = size.width / CGFloat(max(count, 1))
        return count == 1 ? size.width : max(3, step - (step > 12 ? 4 : 1))
    }

    func center(_ index: Int) -> CGPoint {
        guard count > 1 else { return CGPoint(x: size.width / 2, y: size.height - bottom) }
        let share = CGFloat(index) / CGFloat(count - 1)
        let x = size.width * (CGFloat(index) + 0.5) / CGFloat(count)
        return CGPoint(x: x, y: size.height - bottom - share * (size.height - top - bottom))
    }
}

/// Viertelnote: schräger Kopf mit Hals.
struct NoteHead: View {
    var color: Color = Stil.accent

    var body: some View {
        ZStack {
            Ellipse().fill(color).frame(width: 18, height: 13).rotationEffect(.degrees(-22))
            Capsule().fill(color).frame(width: 2.2, height: 34).offset(x: 7.6, y: -18)
        }
        .frame(width: 24, height: 16)
        .accessibilityHidden(true)
    }
}

/// Beispiel-Leiter für Begrüßung und Bezahlseite; der Notenkopf steigt einmal Stufe für Stufe.
struct LadderSketch: View {
    var height: CGFloat = 230
    private let ladder = TempoLadder(start: 60, target: 100)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bpm = 60

    var body: some View {
        LadderStaff(ladder: ladder, state: SectionState(status: .shaky, currentBpm: bpm), height: height, showsLabels: false)
            .accessibilityHidden(true)
            .task {
                guard !reduceMotion else {
                    bpm = 80
                    return
                }
                for next in stride(from: 64, through: 80, by: 4) {
                    try? await Task.sleep(nanoseconds: 420_000_000)
                    guard !Task.isCancelled else { return }
                    bpm = next
                }
            }
    }
}

/// Das Stück als Band: je Abschnitt ein Strich, so breit wie seine Takte, so weit gefüllt wie sein Tempo schon steht.
/// Voll = im Zieltempo sauber. Der heutige Abschnitt ist blau. Ohne Legende verständlich.
struct SectionBand: View {
    let piece: Piece
    var selected: UUID?
    var showsBars = true
    var onSelect: ((PieceSection) -> Void)?
    @ScaledMetric(relativeTo: .caption) private var labelHeight: CGFloat = 16

    private static let spacing: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let widths = Self.widths(piece.sections.map(\.bars), in: geo.size.width)
            HStack(alignment: .top, spacing: Self.spacing) {
                ForEach(Array(piece.sections.enumerated()), id: \.element.id) { index, section in
                    cell(section, width: index < widths.count ? widths[index] : 0)
                }
            }
        }
        .frame(height: showsBars ? 26 + min(labelHeight, 26) : 14)
    }

    /// Breiten nach Taktzahl; kein Abschnitt unter 10 Punkten, und zusammen nie breiter als das Band.
    static func widths(_ bars: [Int], in total: CGFloat) -> [CGFloat] {
        guard !bars.isEmpty else { return [] }
        let usable = max(0, total - spacing * CGFloat(bars.count - 1))
        let minimum = min(10, usable / CGFloat(bars.count))
        let rest = usable - minimum * CGFloat(bars.count)
        let sum = CGFloat(max(1, bars.reduce(0, +)))
        return bars.map { minimum + rest * CGFloat($0) / sum }
    }

    @ViewBuilder
    private func cell(_ section: PieceSection, width: CGFloat) -> some View {
        let on = section.id == selected
        let content = VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .leading) {
                Capsule().fill(Stil.staff)
                Capsule().fill(on ? Stil.accent : Stil.ink)
                    .frame(width: fill(section, width))
            }
            .frame(width: width, height: 10)
            if showsBars {
                Text(verbatim: width > 24 ? "\(section.fromBar)" : "")
                    .font(Stil.text(.caption, weight: on ? .medium : .regular))
                    .monospacedDigit()
                    .foregroundStyle(on ? Stil.accent : Stil.muted)
                    .fixedSize()
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
        }
        .frame(width: width, alignment: .leading)
        .padding(.vertical, showsBars ? 0 : 2)
        .contentShape(Rectangle().inset(by: -6))
        if let onSelect {
            Button { onSelect(section) } label: { content }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.accessibility(section, piece))
                .accessibilityAddTraits(on ? .isSelected : [])
        } else {
            content.accessibilityElement().accessibilityLabel(Self.accessibility(section, piece))
        }
    }

    private func fill(_ section: PieceSection, _ width: CGFloat) -> CGFloat {
        let share = piece.ladder(for: section).progress(section.state)
        if share <= 0 { return section.state.status == .open ? 0 : min(10, width) }
        return max(min(10, width), width * CGFloat(share))
    }

    static func accessibility(_ section: PieceSection, _ piece: Piece) -> String {
        section.title + ", " + SectionText.status(section, piece)
    }
}

/// Stand eines Abschnitts in Worten.
enum SectionText {
    static func status(_ section: PieceSection, _ piece: Piece) -> String {
        switch section.state.status {
        case .open: return T("status.open")
        case .shaky: return T("piece.section.tempo", section.state.currentBpm, piece.targetBpm)
        case .clean: return T("status.clean")
        }
    }
}
