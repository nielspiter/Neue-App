import SwiftUI
import PhotoCore

// Neue Gestaltung des Pults (`LookVariant.bold`): das ganze Stück als Säulen, jede so hoch wie ihr Tempo, oben die Linie des Zieltempos.

/// Haken im Kreis: Dieser Abschnitt ist sauber.
private struct DoneMark: View {
    var circle: Color = Stil.ink
    var tick: Color = Stil.paper

    var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .symbolRenderingMode(.palette)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(tick, circle)
            .accessibilityHidden(true)
    }
}

/// Name und Takte unter einer Säule.
private struct ColumnLabel: View {
    let names: ColumnNames
    let index: Int
    var isSelected = false

    var body: some View {
        let entry = names.entries[index]
        VStack(spacing: 0) {
            Text(entry.name)
                .font(.custom(NotenpultStyle.face(.medium), fixedSize: names.size))
                .foregroundStyle(isSelected ? Stil.accent : Stil.ink)
                .lineLimit(names.lines)
                .multilineTextAlignment(.center)
            if !entry.bars.isEmpty {
                Text(verbatim: entry.bars)
                    .font(.custom(NotenpultStyle.face(.regular), fixedSize: 14))
                    .foregroundStyle(Stil.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.top, 5)
        .frame(height: names.height, alignment: .top)
    }
}

/// Reihe aus gleich breiten Feldern. Mehr als vier rollen seitlich bis an den Rand des Bildschirms; das gewählte ist immer zu sehen.
private struct ColumnRow<Cell: View>: View {
    let sections: [PieceSection]
    let columns: PultColumns
    let gap: CGFloat
    var selected: UUID?
    @ViewBuilder let cell: (Int, PieceSection) -> Cell
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if columns.scrolls {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    row.padding(.trailing, Stil.margin)
                }
                .onAppear {
                    if let selected { proxy.scrollTo(selected, anchor: .center) }
                }
                .onChange(of: selected) { _, id in
                    guard let id else { return }
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { proxy.scrollTo(id, anchor: .center) }
                }
            }
        } else {
            row
        }
    }

    private var row: some View {
        HStack(alignment: .top, spacing: gap) {
            ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                cell(index, section).frame(width: columns.width)
            }
        }
    }
}

/// Eine Säule je Abschnitt. Ein Tipp wählt ihn.
struct PultSaeulen: View {
    let piece: Piece
    let selected: UUID
    /// Breite des Bildschirms.
    let width: CGFloat
    let onSelect: (UUID) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let gap: CGFloat = 10

    var body: some View {
        let columns = PultColumns(count: piece.sections.count, screen: width, margin: Stil.margin, gap: Self.gap)
        let names = ColumnNames(piece.sections, width: columns.width + 4)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("ladder.target", piece.targetBpm)).stil(.subheadline, .medium).lineLimit(1)
                Spacer(minLength: 0)
                Text(T("metronome.unit")).stil(.subheadline, .regular, Stil.muted).lineLimit(1)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("a11y.goal", piece.targetBpm))
            .padding(.bottom, 4)
            Group {
                Rectangle().fill(Stil.ink).frame(height: 2).accessibilityHidden(true)
                GeometryReader { geo in
                    let bar: CGFloat = max(1, geo.size.height - names.height)
                    ColumnRow(sections: piece.sections, columns: columns, gap: Self.gap, selected: selected) { index, section in
                        cell(index, section, CGSize(width: columns.width, height: bar), names)
                    }
                }
                .frame(minHeight: (Stil.isSmall ? 180 : 230) + names.height, maxHeight: .infinity)
            }
            // Rollt es seitlich, reicht alles bis an den Rand.
            .padding(.trailing, columns.scrolls ? -Stil.margin : 0)
        }
    }

    private func cell(_ index: Int, _ section: PieceSection, _ size: CGSize, _ names: ColumnNames) -> some View {
        let on = section.id == selected
        return Button { onSelect(section.id) } label: {
            VStack(spacing: 0) {
                PultSaeule(state: section.state, ladder: piece.ladder(for: section), size: size, isSelected: on)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: on)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: section.state.currentBpm)
                ColumnLabel(names: names, index: index, isSelected: on)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TempoGap.spoken(section, target: piece.targetBpm))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { onSelect(section.id) }
        .accessibilityIdentifier("column-\(index)")
    }
}

private struct PultSaeule: View {
    let state: SectionState
    let ladder: TempoLadder
    let size: CGSize
    let isSelected: Bool

    var body: some View {
        let isClean = state.status == .clean
        let figure: CGFloat = Stil.isSmall ? 34 : 38
        let plan = ColumnPlan(bpm: state.currentBpm, ladder: ladder, size: size, figure: figure, note: Stil.isSmall ? 52 : 64, isSelected: isSelected)
        let isFigureInside = plan.figureY >= plan.top
        // An der Ziellinie schließt die Säule gerade ab.
        let round: CGFloat = plan.top < 1 ? 0 : 8
        ZStack(alignment: .topLeading) {
            ForEach(plan.lines, id: \.self) { line in
                ForEach(plan.parts(of: line, width: size.width), id: \.lowerBound) { part in
                    Capsule().fill(Stil.columnStep)
                        .frame(width: part.upperBound - part.lowerBound, height: 2)
                        .offset(x: part.lowerBound, y: line - 1)
                }
            }
            UnevenRoundedRectangle(topLeadingRadius: round, topTrailingRadius: round, style: .continuous)
                .fill(isSelected ? Stil.accentFill : isClean ? Stil.columnDone : Stil.column)
                .frame(width: size.width, height: size.height - plan.top)
                .offset(y: plan.top)
            if let note = plan.note {
                NoteHead(height: note.height, color: plan.isNoteInside ? Stil.onAccent : Stil.accentFill)
                    .offset(x: note.minX, y: note.minY)
            }
            Text(verbatim: "\(state.currentBpm)")
                .font(.custom(NotenpultStyle.face(isSelected ? .regular : .light), fixedSize: figure))
                .foregroundStyle(isSelected && isFigureInside ? Stil.onAccent : Stil.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(width: size.width, height: plan.figureHeight)
                .offset(y: plan.figureY)
            if isClean {
                DoneMark(circle: isSelected ? Stil.onAccent : Stil.ink, tick: isSelected ? Stil.accentFill : Stil.columnDone)
                    .frame(width: size.width, height: 24)
                    .offset(y: size.height - 34)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}

/// Alles sauber: Die Säulen sind zu einer Fläche geworden, die Note steht oben darauf. Unten jeder Abschnitt mit Haken; ein Tipp legt
/// ihn wieder aufs Pult.
struct PultFertig: View {
    let piece: Piece
    let width: CGFloat
    let onSelect: (UUID) -> Void

    private static let gap: CGFloat = 3

    /// Das langsamste Tempo: Nur dann stimmt „erreicht“ für alle Abschnitte. Nach einem höheren Ziel fehlt wieder etwas.
    static func bpm(_ piece: Piece) -> Int { piece.sections.map(\.state.currentBpm).min() ?? piece.targetBpm }

    static func text(_ piece: Piece) -> String {
        let least = bpm(piece)
        return least >= piece.targetBpm ? T("pult.goal.reached") : TempoGap.text(SectionState(status: .clean, currentBpm: least), target: piece.targetBpm)
    }

    var body: some View {
        let isSmall = Stil.isSmall
        let columns = PultColumns(count: piece.sections.count, screen: width, margin: Stil.margin, gap: Self.gap)
        let names = ColumnNames(piece.sections, width: columns.width - 4)
        let note: CGFloat = isSmall ? 52 : 72
        let noteWidth: CGFloat = note * 20 / 42
        // Die Note steht über der Mitte des letzten Abschnitts.
        let inset: CGFloat = columns.scrolls ? Stil.margin : (columns.width - noteWidth) / 2
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: 8) {
                Text(Self.text(piece)).stil(.subheadline, .medium).multilineTextAlignment(.leading).padding(.bottom, 6)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                // Einen Punkt tiefer: Der Kopf berührt die Fläche.
                NoteHead(height: note, color: Stil.accentFill).offset(y: 1)
            }
            .padding(.trailing, columns.scrolls || piece.sections.count > 2 ? inset : 40)
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    Text(verbatim: "\(Self.bpm(piece))")
                        .font(Stil.figure(isSmall ? 84 : 108))
                        .tracking(isSmall ? -2 : -3)
                        .foregroundStyle(Stil.ink)
                        .lineLimit(1)
                        .fixedSize()
                        .frame(height: isSmall ? 78 : 102)
                    Text(T("metronome.unit")).stil(.body)
                }
                .frame(maxWidth: .infinity, minHeight: isSmall ? 116 : 156)
                .background(Stil.columnDone)
                .overlay(alignment: .top) { Rectangle().fill(Stil.accentFill).frame(height: 4) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Self.text(piece) + ", " + T("a11y.bpm", Self.bpm(piece)))
                ColumnRow(sections: piece.sections, columns: columns, gap: Self.gap) { index, section in
                    cell(index, section, names)
                }
            }
            .padding(.trailing, columns.scrolls ? -Stil.margin : 0)
        }
    }

    private func cell(_ index: Int, _ section: PieceSection, _ names: ColumnNames) -> some View {
        Button { onSelect(section.id) } label: {
            VStack(spacing: 0) {
                DoneMark(tick: Stil.columnDone).frame(maxWidth: .infinity, minHeight: 44).background(Stil.columnDone)
                ColumnLabel(names: names, index: index)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TempoGap.spoken(section, target: piece.targetBpm))
        .accessibilityHint(T("piece.section.practice"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onSelect(section.id) }
        .accessibilityIdentifier("done-\(index)")
    }
}

/// Sehr große Schrift: dieselben Säulen liegend, je Abschnitt eine Zeile, damit Name und Zahl ganz zu lesen sind.
struct PultBalken: View {
    let piece: Piece
    /// `nil`, wenn alles sauber ist.
    var selected: UUID?
    let onSelect: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("ladder.target", piece.targetBpm)).stil(.subheadline, .medium)
                .accessibilityLabel(T("a11y.goal", piece.targetBpm))
                .padding(.bottom, 8)
            ForEach(piece.sections) { section in
                Hairline()
                let on = section.id == selected
                Button { onSelect(section.id) } label: { row(section, on) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(TempoGap.spoken(section, target: piece.targetBpm))
                    .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction { onSelect(section.id) }
            }
            Hairline()
        }
    }

    private func row(_ section: PieceSection, _ on: Bool) -> some View {
        let isClean = section.state.status == .clean
        let share: CGFloat = min(1, CGFloat(section.state.currentBpm) / CGFloat(max(1, piece.targetBpm)))
        return VStack(alignment: .leading, spacing: 6) {
            SectionName(section.title, style: .subheadline, weight: .medium, color: on ? Stil.accent : Stil.ink)
            HStack(spacing: 10) {
                Text(verbatim: "\(section.state.currentBpm)").font(Stil.text(.title3)).foregroundStyle(Stil.ink)
                if isClean { DoneMark() }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Stil.column)
                    Capsule().fill(on ? Stil.accentFill : Stil.ink).frame(width: geo.size.width * share)
                }
            }
            .frame(height: 12)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
