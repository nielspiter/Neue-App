import SwiftUI
import PhotoCore

// Neue Gestaltung des Pults (`LookVariant.bold`): das ganze Stück als Säulen. Eine blasse Bahn reicht bis zur Linie des Zieltempos,
// darin steht kräftig das erreichte Tempo: Die Lücke ist, was noch fehlt.

/// Haken im Kreis: Dieser Abschnitt ist sauber.
private struct DoneMark: View {
    var circle: Color = Stil.ink
    var tick: Color = Stil.paper
    var size: CGFloat = 22

    var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .symbolRenderingMode(.palette)
            .font(.system(size: size, weight: .medium))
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

/// Reihe aus gleich breiten Feldern. Mehr als fünf rollen seitlich, immer um ganze Felder; rechts daneben stehen dann, wie viele noch
/// kommen, und ein Pfeil. Das gewählte ist immer zu sehen.
private struct ColumnRow<Cell: View>: View {
    let sections: [PieceSection]
    let columns: PultColumns
    let gap: CGFloat
    var selected: UUID?
    @ViewBuilder let cell: (Int, PieceSection) -> Cell
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Das erste ganz sichtbare Feld.
    @State private var first: UUID?

    private var start: Int { sections.firstIndex { $0.id == first } ?? 0 }

    var body: some View {
        if columns.scrolls {
            ScrollView(.horizontal, showsIndicators: false) {
                row.scrollTargetLayout()
            }
            .frame(width: columns.visible(gap: gap))
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $first, anchor: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .trailing) {
                // Bis an den Rand des Bildschirms, neben den Säulen: Keine wird verdeckt.
                VStack(spacing: 0) {
                    arrow(before: false)
                    arrow(before: true)
                }
                .frame(width: PultColumns.rail + Stil.margin)
                .offset(x: Stil.margin)
            }
            .onAppear { show(selected, animated: false) }
            .onChange(of: selected) { _, id in show(id, animated: true) }
        } else {
            row
        }
    }

    private func show(_ id: UUID?, animated: Bool) {
        guard let index = sections.firstIndex(where: { $0.id == id }) else { return }
        move(to: PultPages.start(showing: index, from: start, count: sections.count), animated: animated)
    }

    private func move(to index: Int, animated: Bool) {
        guard sections.indices.contains(index) else { return }
        withAnimation(reduceMotion || !animated ? nil : .easeInOut(duration: 0.3)) { first = sections[index].id }
    }

    /// „+2 ›“, so groß wie die Namen unter den Säulen. Ein Tipp zeigt die nächsten; „‹ +4“ darunter führt zurück.
    @ViewBuilder
    private func arrow(before: Bool) -> some View {
        let count: Int = before ? start : PultPages.after(start, count: sections.count)
        if count > 0 {
            Button {
                move(to: before ? PultPages.previous(start) : PultPages.next(start, count: sections.count), animated: true)
            } label: {
                HStack(spacing: 3) {
                    if before { chevron("chevron.left") }
                    Text(verbatim: "+\(count)")
                        .font(.custom(NotenpultStyle.face(.medium), fixedSize: 15))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    if !before { chevron("chevron.right") }
                }
                .foregroundStyle(Stil.accent)
                .padding(.horizontal, 3)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pult.more", count))
            .accessibilityIdentifier(before ? "columns-before" : "columns-after")
        }
    }

    private func chevron(_ name: String) -> some View { Image(systemName: name).font(.system(size: 14, weight: .semibold)) }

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

    var body: some View {
        let count: Int = piece.sections.count
        let gap: CGFloat = PultColumns.gap(count, wanted: 10)
        let columns = PultColumns(count: count, screen: width, margin: Stil.margin, gap: gap)
        let names = ColumnNames(piece.sections, width: columns.width)
        let figure: CGFloat = PultColumns.figure(piece.sections.map(\.state.currentBpm), width: columns.width, wanted: Stil.isSmall ? 34 : 38)
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    goal
                    Spacer(minLength: 0)
                    Text(T("pult.clean.short", piece.count(.clean), count)).stil(.subheadline, .regular, Stil.muted).lineLimit(1)
                        .accessibilityLabel(T("counts.clean", piece.count(.clean), count))
                }
                goal
            }
            .padding(.bottom, 4)
            Group {
                Rectangle().fill(Stil.ink).frame(height: 2).accessibilityHidden(true)
                GeometryReader { geo in
                    let bar: CGFloat = max(1, geo.size.height - names.height)
                    ColumnRow(sections: piece.sections, columns: columns, gap: gap, selected: selected) { index, section in
                        cell(index, section, CGSize(width: columns.width, height: bar), names, figure)
                    }
                }
                .frame(minHeight: (Stil.isSmall ? 180 : 230) + names.height, maxHeight: .infinity)
            }
        }
    }

    /// Zahl und Einheit in einem Stück: „Ziel 120 Schläge/Min.“ Nur hier steht das Ziel.
    private var goal: some View {
        Text(T("ladder.target", piece.targetBpm) + " " + T("metronome.unit")).stil(.subheadline, .medium).lineLimit(1)
            .accessibilityLabel(T("a11y.goal", piece.targetBpm))
    }

    private func cell(_ index: Int, _ section: PieceSection, _ size: CGSize, _ names: ColumnNames, _ figure: CGFloat) -> some View {
        let on = section.id == selected
        return Button { onSelect(section.id) } label: {
            VStack(spacing: 0) {
                PultSaeule(state: section.state, ladder: piece.ladder(for: section), size: size, figure: figure, isSelected: on)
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
    /// Größe der Tempozahl.
    let figure: CGFloat
    let isSelected: Bool

    var body: some View {
        let isClean = state.status == .clean
        let plan = ColumnPlan(bpm: state.currentBpm, ladder: ladder, size: size, figure: figure, note: Stil.isSmall ? 52 : 64,
                              isSelected: isSelected, isClean: isClean)
        let isFigureInside = plan.figureY >= plan.top
        // An der Ziellinie schließt die Säule gerade ab.
        let round: CGFloat = plan.top < 1 ? 0 : 8
        // Auf Blau steht die Zahl hell. Geschafft ist klar gefüllt, am stärksten bleibt, was dran ist.
        let onFill: Color = isSelected || isClean ? Stil.onAccent : Stil.ink
        let fill: Color = isSelected ? Stil.accentFill : isClean ? Stil.columnReached : Stil.columnFill
        let figureColor: Color = isFigureInside ? onFill : Stil.ink
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Stil.column).frame(width: size.width, height: size.height)
            UnevenRoundedRectangle(topLeadingRadius: round, topTrailingRadius: round, style: .continuous)
                .fill(fill)
                .frame(width: size.width, height: size.height - plan.top)
                .offset(y: plan.top)
            if let note = plan.note {
                NoteHead(height: note.height, color: plan.isNoteInside ? Stil.onAccent : Stil.accentFill)
                    .offset(x: note.minX, y: note.minY)
            }
            Text(verbatim: "\(state.currentBpm)")
                .font(.custom(NotenpultStyle.face(isSelected || isClean ? .regular : .light), fixedSize: figure))
                .foregroundStyle(figureColor)
                .lineLimit(1)
                .fixedSize()
                .frame(width: size.width, height: plan.figureHeight)
                .offset(y: plan.figureY)
            if let markY = plan.markY {
                DoneMark(circle: figureColor, tick: isFigureInside ? fill : Stil.column, size: 18)
                    .frame(width: size.width, height: ColumnPlan.mark)
                    .offset(y: markY)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}

/// Alles sauber: Die Säulen sind zu einer Fläche geworden, so hoch wie sonst die Säulen; die Note steht oben darauf. Unten jeder Abschnitt mit Haken; ein Tipp legt
/// ihn wieder aufs Pult.
struct PultFertig: View {
    let piece: Piece
    let width: CGFloat
    let onSelect: (UUID) -> Void

    /// Das langsamste Tempo: Nur dann stimmt „erreicht“ für alle Abschnitte. Nach einem höheren Ziel fehlt wieder etwas.
    static func bpm(_ piece: Piece) -> Int { piece.sections.map(\.state.currentBpm).min() ?? piece.targetBpm }

    static func text(_ piece: Piece) -> String {
        let least = bpm(piece)
        return least >= piece.targetBpm ? T("pult.goal.reached") : TempoGap.text(SectionState(status: .clean, currentBpm: least), target: piece.targetBpm)
    }

    var body: some View {
        let isSmall = Stil.isSmall
        let gap: CGFloat = PultColumns.gap(piece.sections.count, wanted: 3)
        let columns = PultColumns(count: piece.sections.count, screen: width, margin: Stil.margin, gap: gap)
        let names = ColumnNames(piece.sections, width: columns.width - 4)
        let note: CGFloat = isSmall ? 52 : 72
        let noteWidth: CGFloat = note * 20 / 42
        // Die Note steht über der Mitte des letzten sichtbaren Abschnitts.
        let inset: CGFloat = (columns.width - noteWidth) / 2 + (columns.scrolls ? PultColumns.rail : 0)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: 8) {
                Text(Self.text(piece)).stil(.subheadline, .medium).multilineTextAlignment(.leading).padding(.bottom, 6)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                // Einen Punkt tiefer: Der Kopf berührt die Fläche.
                NoteHead(height: note, color: Stil.accentFill).offset(y: 1)
            }
            .padding(.trailing, piece.sections.count > 2 ? inset : 40)
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    Text(verbatim: "\(Self.bpm(piece))")
                        .font(Stil.figure(isSmall ? 96 : 140))
                        .tracking(isSmall ? -2 : -4)
                        .foregroundStyle(Stil.ink)
                        .lineLimit(1)
                        .fixedSize()
                        .frame(height: isSmall ? 90 : 132)
                    Text(T("metronome.unit")).stil(.body)
                }
                .frame(maxWidth: .infinity, minHeight: isSmall ? 128 : 186, maxHeight: .infinity)
                .background(Stil.columnDone)
                .overlay(alignment: .top) { Rectangle().fill(Stil.accentFill).frame(height: 4) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Self.text(piece) + ", " + T("a11y.bpm", Self.bpm(piece)))
                .frame(width: columns.scrolls ? columns.visible(gap: gap) : nil)
                ColumnRow(sections: piece.sections, columns: columns, gap: gap) { index, section in
                    cell(index, section, names)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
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
                    Capsule().fill(on ? Stil.accentFill : isClean ? Stil.columnReached : Stil.columnFill).frame(width: geo.size.width * share)
                }
            }
            .frame(height: 12)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
