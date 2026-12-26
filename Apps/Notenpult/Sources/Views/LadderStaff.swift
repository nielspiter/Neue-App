import SwiftUI
import PhotoCore

/// Die Tempotreppe, das Zeichen von NotaVolta: jede Stufe eine Notenlinie. Geschafft dunkel, heute blau, offen hell. Auf der heutigen
/// Stufe steht die Note; nach „Sauber“ hüpft sie im Bogen eine Stufe höher.
struct LadderStaff: View {
    let ladder: TempoLadder
    let state: SectionState
    var noteHeight: CGFloat = 58
    var thickness: CGFloat = 4
    var showsLabels = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// So lange dauert ein Hüpfer.
    static let hop = 0.45

    /// Nur für Bildschirmfotos (`-shotHop 3.5`): die Note in der Luft.
    private static var still: CGFloat? {
        #if DEBUG
        let place = UserDefaults.standard.double(forKey: "shotHop")
        return place > 0 ? CGFloat(place) : nil
        #else
        return nil
        #endif
    }

    var body: some View {
        GeometryReader { geo in
            let g = LadderGeometry(count: ladder.steps.count, size: geo.size, noteHeight: noteHeight, thickness: thickness, hasLabels: showsLabels)
            let step = ladder.stepIndex(state.currentBpm)
            ZStack(alignment: .topLeading) {
                LadderSteps(ladder: ladder, state: state, g: g)
                HoppingNote(place: Self.still ?? CGFloat(step), g: g, height: g.note)
                    .animation(reduceMotion ? nil : .easeInOut(duration: Self.hop), value: step)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.ladder", state.currentBpm, ladder.startBpm, ladder.targetBpm))
    }
}

/// Die Note auf der Treppe. `place` läuft von Stufe zu Stufe; dazwischen ist sie in der Luft.
private struct HoppingNote: View, Animatable {
    var place: CGFloat
    let g: LadderGeometry
    let height: CGFloat

    var animatableData: CGFloat {
        get { place }
        set { place = newValue }
    }

    var body: some View { NoteHead(height: height).position(NoteHead.center(foot: g.foot(at: place), height: height)) }
}

/// Die Stufen und darunter „Start 64“ und „Ziel 120“ auf einer Zeile, damit nie etwas an die Note stößt.
struct LadderSteps: View {
    let ladder: TempoLadder
    let state: SectionState
    let g: LadderGeometry

    var body: some View {
        let current = ladder.stepIndex(state.currentBpm)
        ZStack(alignment: .topLeading) {
            ForEach(0..<g.count, id: \.self) { index in
                Capsule().fill(color(index, current))
                    .frame(width: g.lineWidth, height: g.thickness)
                    .position(g.center(index))
            }
            if g.hasLabels {
                HStack {
                    Text(T("ladder.start", ladder.startBpm))
                    Spacer(minLength: 8)
                    Text(T("ladder.target", ladder.targetBpm))
                }
                .lineLimit(1)
                .font(.custom(NotenpultStyle.face(.regular), fixedSize: 13))
                .foregroundStyle(Stil.muted)
                .frame(width: g.size.width)
                .position(x: g.size.width / 2, y: g.center(0).y + 16)
            }
        }
    }

    private func color(_ index: Int, _ current: Int) -> Color {
        if state.status == .clean || index < current { return Stil.ink }
        return index == current ? Stil.accent : Stil.staff
    }
}

/// Wo die Stufen liegen: die erste beginnt an der Textkante, die letzte endet am rechten Rand. Ohne Ansicht, damit es prüfbar ist.
struct LadderGeometry {
    let count: Int
    let size: CGSize
    /// Gewünschte Höhe der Note; in einem flachen Rahmen wird sie kleiner, damit noch eine Treppe zu sehen ist.
    var noteHeight: CGFloat = 58
    var thickness: CGFloat = 4
    var hasLabels = true

    /// Über dem Rahmen steht Text. Darum bleibt die Note immer darin, auf jeder Stufe und in jedem Sprung.
    var note: CGFloat { max(8, min(noteHeight, 0.55 * (size.height - below))) }
    private var above: CGFloat { note + thickness / 2 + 3 }
    private var below: CGFloat { hasLabels ? 26 : 8 }
    private var gap: CGFloat { size.width / CGFloat(max(count, 1)) > 12 ? 5 : 1 }

    var lineWidth: CGFloat { max(1, (size.width + gap) / CGFloat(max(count, 1)) - gap) }

    func center(_ index: Int) -> CGPoint {
        let share = count > 1 ? CGFloat(index) / CGFloat(count - 1) : 0
        return CGPoint(x: CGFloat(index) * (lineWidth + gap) + lineWidth / 2, y: size.height - below - share * max(0, size.height - above - below))
    }

    /// Fuß der Note, 1 über dem Strich.
    func foot(_ index: Int) -> CGPoint { CGPoint(x: center(index).x, y: center(index).y - thickness / 2 - 1) }

    /// Zwischen zwei Stufen: ein Bogen, dessen Scheitel gut eine halbe Notenlänge über der Geraden liegt; ist darüber weniger Platz, flacher.
    func foot(at place: CGFloat) -> CGPoint {
        let from = Int(place.rounded(.down)), share = place - place.rounded(.down)
        let a = foot(from), b = foot(from + 1)
        // So hoch, dass die Spitze des Halses an keiner Stelle des Bogens über den Rahmen kommt.
        let room: CGFloat = max(0, b.y - note + (a.y - b.y) / 4)
        let arc: CGFloat = 4 * min(0.55 * note, size.height / 8, room) * share * (1 - share)
        let x: CGFloat = a.x + (b.x - a.x) * share, y: CGFloat = a.y + (b.y - a.y) * share
        return CGPoint(x: x, y: y - arc)
    }
}

/// Viertelnote: schräger Kopf mit Hals. `height` vom Fuß bis zur Spitze des Halses.
struct NoteHead: View {
    var height: CGFloat = 42
    var color: Color = Stil.accent

    /// Mitte des Bildes, wenn der Fuß (Mitte unter dem Kopf) auf `foot` steht.
    static func center(foot: CGPoint, height: CGFloat) -> CGPoint { CGPoint(x: foot.x, y: foot.y - height / 2) }

    var body: some View {
        let k = height / 42
        ZStack(alignment: .topLeading) {
            Ellipse().fill(color).frame(width: 18 * k, height: 13 * k).rotationEffect(.degrees(-22)).position(x: 10 * k, y: 35 * k)
            Capsule().fill(color).frame(width: 2.2 * k, height: 34 * k).position(x: 17.6 * k, y: 17 * k)
        }
        .frame(width: 20 * k, height: height)
        .accessibilityHidden(true)
    }
}

/// Beispiel-Treppe für Begrüßung und Bezahlseite; die Note steigt einmal Stufe für Stufe.
struct LadderSketch: View {
    var noteHeight: CGFloat = 96
    var thickness: CGFloat = 4
    /// Leeres Pult: Die Note wartet auf der ersten Stufe.
    var climbs = true
    private let ladder = TempoLadder(start: 60, target: 100)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bpm = 60

    var body: some View {
        LadderStaff(ladder: ladder, state: SectionState(status: .shaky, currentBpm: bpm), noteHeight: noteHeight, thickness: thickness, showsLabels: false)
            .accessibilityHidden(true)
            .task {
                guard climbs else { return }
                guard !reduceMotion else {
                    bpm = 80
                    return
                }
                for next in stride(from: 64, through: 80, by: 4) {
                    try? await Task.sleep(nanoseconds: 520_000_000)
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
    var thickness: CGFloat = 10
    var onSelect: ((PieceSection) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Taktzahl 13, bei sehr großer Schrift 20.
    private var digits: CGFloat { typeSize.isAccessibilitySize ? 20 : 13 }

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
        .frame(height: showsBars ? digits + thickness + 10 : thickness)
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
        let content = VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .leading) {
                Capsule().fill(Stil.staff)
                Capsule().fill(on ? Stil.accent : Stil.ink)
                    .frame(width: fill(section, width))
            }
            .frame(width: width, height: thickness)
            if showsBars {
                Text(verbatim: width > 24 ? "\(section.fromBar)" : "")
                    .font(.custom(NotenpultStyle.face(on ? .medium : .regular), fixedSize: digits))
                    .foregroundStyle(on ? Stil.accent : Stil.muted)
                    .fixedSize()
            }
        }
        .frame(width: width, alignment: .leading)
        .contentShape(Rectangle().inset(by: showsBars ? -8 : (thickness - 44) / 2))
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
