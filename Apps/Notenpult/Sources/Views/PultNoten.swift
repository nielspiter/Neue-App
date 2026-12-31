import SwiftUI

// Neue Gestaltung des Pults (`LookVariant.bold`): die eigenen Notenzeilen mit Klammern, darunter Zahl und Treppe.

/// Die Notenzeilen rund um den heutigen Abschnitt. Er steht in voller Stärke, die Nachbarn sind zurückgenommen; ein Tipp wählt sie.
struct PultNoten: View {
    let piece: Piece
    let groups: [BoardGroup]
    let today: UUID
    /// Zu jedem Abschnitt sein Ausschnitt; leer = leere Notenzeilen mit Taktzahlen.
    let pictures: [UUID: SheetPicture]
    /// Breite des Bildschirms.
    let width: CGFloat
    let onSelect: (UUID) -> Void

    /// Höhe einer leeren Notenzeile.
    @MainActor static var emptyRow: CGFloat { Stil.isSmall ? 38 : 42 }

    var body: some View {
        VStack(alignment: .leading, spacing: PultBoard.groupGap) {
            ForEach(groups) { group in
                if let section = piece.section(group.id) { row(group, section) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityIdentifier("pultNotes")
    }

    @ViewBuilder
    private func row(_ group: BoardGroup, _ section: PieceSection) -> some View {
        let label = SectionBand.accessibility(section, piece)
        if section.id == today {
            staves(group, section).accessibilityElement(children: .ignore).accessibilityLabel(label)
        } else {
            Button { onSelect(section.id) } label: { staves(group, section).contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(label)
        }
    }

    private func staves(_ group: BoardGroup, _ section: PieceSection) -> some View {
        let isToday = section.id == today
        return VStack(alignment: .leading, spacing: PultBoard.rowGap) {
            ForEach(Array(group.rows), id: \.self) { index in
                if let picture = pictures[section.id] {
                    BoardStrip(picture: picture, index: index, width: width)
                } else {
                    BoardBars(section: section, index: index, width: width, height: Self.emptyRow)
                }
            }
        }
        // Zurückgenommen, aber noch zu lesen.
        .compositingGroup()
        .opacity(isToday ? 1 : 0.6)
        .overlay(alignment: .leading) { BoardBracket(section: section, piece: piece, group: group, isToday: isToday) }
    }
}

/// Eine Notenzeile des eigenen Blatts.
private struct BoardStrip: View {
    let picture: SheetPicture
    let index: Int
    let width: CGFloat

    var body: some View {
        if picture.staves.systems.indices.contains(index) {
            let range = picture.staves.systems[index]
            let image = PultBoard.image(picture.size, picture.staves, width: width, margin: Stil.margin)
            Color.clear
                .frame(width: width, height: CGFloat(range.upperBound - range.lowerBound) * image.height)
                .overlay(alignment: .topLeading) {
                    SheetImage(picture: picture)
                        .frame(width: image.width, height: image.height)
                        .offset(x: image.minX, y: -CGFloat(range.lowerBound) * image.height)
                }
                // Taktzahlen dürfen in den Rand, aber nicht unter die Klammer.
                .mask(alignment: .leading) { Rectangle().padding(.leading, PultBoard.gutter - 13) }
        }
    }
}

/// Eine leere Notenzeile mit Taktzahlen: So ist auch ohne Foto zu sehen, wo im Stück man ist.
private struct BoardBars: View {
    let section: PieceSection
    let index: Int
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let from = section.fromBar + index * PultBoard.barsPerRow
        let last = min(section.toBar, from + PultBoard.barsPerRow - 1)
        let bars = max(1, last - from + 1)
        let bar: CGFloat = max(1, width - PultBoard.gutter - Stil.margin) / CGFloat(PultBoard.barsPerRow)
        ZStack {
            EmptyStaff(bars: bars).stroke(Stil.ink, lineWidth: 1.1)
            HStack(spacing: 0) {
                ForEach(0..<bars, id: \.self) { step in
                    Text(verbatim: "\(from + step)")
                        .font(.custom(NotenpultStyle.face(.medium), fixedSize: 14))
                        .foregroundStyle(Stil.ink)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, 4)
                        .background(Stil.paper)
                        .frame(width: bar)
                }
            }
        }
        .frame(width: bar * CGFloat(bars), height: height)
        .padding(.leading, PultBoard.gutter)
    }
}

/// Fünf Linien in der Mitte und die Taktstriche.
private struct EmptyStaff: Shape {
    let bars: Int
    static let pitch: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top: CGFloat = rect.midY - 2 * Self.pitch, bottom: CGFloat = rect.midY + 2 * Self.pitch
        for line in 0..<5 {
            let y: CGFloat = top + CGFloat(line) * Self.pitch
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        for bar in 0...max(1, bars) {
            let x: CGFloat = rect.minX + rect.width * CGFloat(bar) / CGFloat(max(1, bars))
            path.move(to: CGPoint(x: x, y: top))
            path.addLine(to: CGPoint(x: x, y: bottom))
        }
        return path
    }
}

/// Klammer am linken Rand, von unten gefüllt, so weit das Tempo schon steht; heute blau.
private struct BoardBracket: View {
    let section: PieceSection
    let piece: Piece
    let group: BoardGroup
    let isToday: Bool

    private static let line = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)

    var body: some View {
        let share = CGFloat(piece.ladder(for: section).progress(section.state))
        let shape = OpenBracket(isOpenTop: group.isOpenTop, isOpenBottom: group.isOpenBottom)
        GeometryReader { geo in
            let height: CGFloat = max(8, geo.size.height - 4)
            // Die Enden der Striche sind rund und ragen 2 heraus.
            let filled: CGFloat = share <= 0 ? 0 : height * min(1, share) + (share >= 1 ? 8 : 4)
            ZStack(alignment: .topLeading) {
                shape.stroke(Stil.staff, style: Self.line)
                shape.stroke(isToday ? Stil.accent : Stil.ink, style: Self.line)
                    .mask(alignment: .bottom) { Rectangle().frame(width: 20, height: filled).offset(y: 4) }
            }
            .frame(width: 5, height: height)
            .offset(x: Stil.margin + 2, y: 2)
        }
        .accessibilityHidden(true)
    }
}

/// Eckige Klammer, der oben oder unten der Haken fehlt, wenn der Abschnitt dort weitergeht.
private struct OpenBracket: Shape {
    let isOpenTop: Bool
    let isOpenBottom: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: isOpenTop ? rect.minX : rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        if !isOpenBottom { path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY)) }
        return path
    }
}

/// Das Tempo groß, das Wort daneben auf derselben Grundlinie, und die Treppe, die daran vorbei steigt.
struct PultTreppe: View {
    let ladder: TempoLadder
    let state: SectionState

    @MainActor private static var figure: CGFloat { Stil.isSmall ? 60 : 78 }
    /// Die Ziffern sind 0,7 der Schriftgröße hoch und stehen unten auf der Grundlinie.
    private static let digits: CGFloat = 0.75

    var body: some View {
        GeometryReader { geo in
            let plan = Self.plan(ladder, state, geo.size)
            ZStack(alignment: .topLeading) {
                LadderStaff(ladder: ladder, state: state, noteHeight: plan.note, showsLabels: false)
                    .frame(height: plan.height)
                    .offset(y: plan.top)
                number
                label(T("ladder.start", ladder.startBpm)).offset(y: plan.startY)
                label(T("ladder.target", ladder.targetBpm))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .offset(y: plan.targetY)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }

    @MainActor static func plan(_ ladder: TempoLadder, _ state: SectionState, _ size: CGSize) -> StairsPlan {
        let digits = TextFit.width("\(state.currentBpm)", figure, weight: .light)
        let unit = TextFit.width(T("metronome.unit"), 15, weight: .regular)
        let target = TextFit.width(T("ladder.target", ladder.targetBpm), 13, weight: .regular)
        // Unter der Grundlinie braucht das Wort noch etwas Platz.
        let number = CGSize(width: digits + 8 + unit, height: figure * Self.digits + 4)
        return StairsPlan(count: ladder.steps.count, current: ladder.stepIndex(state.currentBpm), size: size, number: number,
                          note: Stil.isSmall ? 40 : 48, targetWidth: target)
    }

    private var number: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: "\(state.currentBpm)")
                .font(Stil.figure(Self.figure))
                .tracking(-0.02 * Self.figure)
                .foregroundStyle(Stil.ink)
                .padding(.leading, -3)
            Text(T("metronome.unit"))
                .font(.custom(NotenpultStyle.face(.regular), fixedSize: 15))
                .foregroundStyle(Stil.muted)
        }
        .lineLimit(1)
        .fixedSize()
        .frame(height: Self.figure * Self.digits)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.bpm", state.currentBpm) + ", " + T("ladder.target", ladder.targetBpm))
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.custom(NotenpultStyle.face(.regular), fixedSize: 13))
            .foregroundStyle(Stil.muted)
            .lineLimit(1)
            .frame(height: StairsPlan.label)
            .accessibilityHidden(true)
    }
}
