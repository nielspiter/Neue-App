import SwiftUI
import PhotoCore

// Neue Gestaltung des Pults (`LookVariant.bold`): das ganze Stück als Säulen, jede so hoch wie ihr Tempo, oben die Linie des Zieltempos,
// unten der Anfang der Noten zum gewählten Abschnitt.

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

/// Name und Takte unten in einer Säule.
private struct ColumnLabel: View {
    let names: ColumnNames
    let index: Int
    var isSelected = false

    var body: some View {
        let entry = names.entries[index]
        VStack(spacing: 0) {
            Text(entry.name)
                .font(.custom(NotenpultStyle.face(.medium), fixedSize: names.size))
                .foregroundStyle(isSelected ? Stil.onAccent : Stil.ink)
                .lineLimit(names.lines)
                .multilineTextAlignment(.center)
            if !entry.bars.isEmpty {
                Text(verbatim: entry.bars)
                    .font(.custom(NotenpultStyle.face(.regular), fixedSize: ColumnNames.barsSize))
                    .foregroundStyle(isSelected ? Stil.onAccent : Stil.muted)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 8)
        .frame(height: names.height, alignment: .bottom)
    }
}

/// Reihe der Felder. Passen sie nicht nebeneinander, rollen sie seitlich bis an den Rand des Bildschirms; das gewählte ist immer zu sehen.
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
                cell(index, section).frame(width: columns.widths[index])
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
    /// Bis zum ersten Tipp auf eine andere Säule steht dort „Tippen“.
    @AppStorage(PultHint.tappedKey) private var hasTapped = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let gap: CGFloat = 8

    /// Zahl in der gewählten und in den übrigen Säulen.
    private static func figure(_ isSelected: Bool) -> CGFloat {
        if isSelected { return Stil.isSmall ? 44 : 60 }
        return Stil.isSmall ? 26 : 30
    }

    private func need(_ section: PieceSection) -> CGFloat {
        let number: CGFloat = TextFit.width("\(section.state.currentBpm)", Self.figure(false), weight: .light)
        return max(ColumnNames.need(section), number + 10)
    }

    /// Ein dreistelliges Tempo wird in einer schmalen Säule kleiner.
    private func fitted(_ section: PieceSection, _ width: CGFloat) -> CGFloat {
        let isOn = section.id == selected
        let wanted: CGFloat = Self.figure(isOn)
        let wide: CGFloat = TextFit.width("\(section.state.currentBpm)", wanted, weight: isOn ? .regular : .light)
        let room: CGFloat = width - 10
        return wide > room ? (wanted * room / wide).rounded(.down) : wanted
    }

    private func base(_ height: CGFloat, _ columns: PultColumns, _ names: ColumnNames) -> CGFloat {
        var all: [(share: CGFloat, need: CGFloat)] = []
        for (section, width) in zip(piece.sections, columns.widths) {
            let need: CGFloat = ColumnPlan.need(figure: fitted(section, width), names: names.height, isClean: section.state.status == .clean)
            all.append((share: ColumnPlan.share(section.state.currentBpm, of: piece.targetBpm), need: need))
        }
        return ColumnPlan.base(height: height, columns: all)
    }

    var body: some View {
        let index: Int? = piece.sections.firstIndex { $0.id == selected }
        let columns = PultColumns(needs: piece.sections.map { need($0) }, selected: index, screen: width, margin: Stil.margin, gap: Self.gap)
        let names = ColumnNames(piece.sections, widths: columns.widths)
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
                    let high: CGFloat = max(1, geo.size.height)
                    let foot: CGFloat = base(high, columns, names)
                    ColumnRow(sections: piece.sections, columns: columns, gap: Self.gap, selected: selected) { index, section in
                        cell(index, section, CGSize(width: columns.widths[index], height: high), foot, names)
                    }
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: selected)
                }
                .frame(minHeight: Stil.isSmall ? 230 : 250, maxHeight: .infinity)
            }
            // Rollt es seitlich, reicht alles bis an den Rand.
            .padding(.trailing, columns.scrolls ? -Stil.margin : 0)
        }
    }

    private func cell(_ index: Int, _ section: PieceSection, _ size: CGSize, _ base: CGFloat, _ names: ColumnNames) -> some View {
        let on = section.id == selected
        let figure: CGFloat = fitted(section, size.width)
        let plan = ColumnPlan(share: ColumnPlan.share(section.state.currentBpm, of: piece.targetBpm), base: base, size: size, figure: figure,
                              names: names.height, note: Stil.isSmall ? 44 : 72, isSelected: on, isClean: section.state.status == .clean)
        return Button { select(section.id) } label: {
            PultSaeule(state: section.state, plan: plan, size: size, figure: figure, isSelected: on, showsHint: !on && !hasTapped)
                .overlay(alignment: .bottom) { ColumnLabel(names: names, index: index, isSelected: on) }
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: section.state.currentBpm)
                .contentShape(Rectangle())
        }
        .buttonStyle(ColumnPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TempoGap.spoken(section, target: piece.targetBpm))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { select(section.id) }
        .accessibilityIdentifier("column-\(index)")
    }

    private func select(_ id: UUID) {
        if id != selected { hasTapped = true }
        onSelect(id)
    }
}

/// Unter dem Finger wird die Säule blasser.
private struct ColumnPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}

private struct PultSaeule: View {
    let state: SectionState
    let plan: ColumnPlan
    let size: CGSize
    let figure: CGFloat
    let isSelected: Bool
    let showsHint: Bool

    private var isClean: Bool { state.status == .clean }

    private var ground: Color {
        if isSelected { return Stil.accentFill }
        return isClean ? Stil.columnDone : Stil.column
    }

    var body: some View {
        // An der Ziellinie schließt die Säule gerade ab.
        let round: CGFloat = plan.top < 1 ? 0 : 8
        ZStack(alignment: .topLeading) {
            UnevenRoundedRectangle(topLeadingRadius: round, topTrailingRadius: round, style: .continuous)
                .fill(ground)
                .frame(width: size.width, height: max(0, size.height - plan.top))
                .offset(y: plan.top)
            if let note = plan.note {
                // Auf der Säule einen Punkt tiefer: Der Kopf berührt sie.
                NoteHead(height: note.height, color: plan.isNoteInside ? Stil.onAccent : Stil.accentFill)
                    .offset(x: note.minX, y: note.minY + (plan.isNoteInside ? 0 : 1))
            }
            Text(verbatim: "\(state.currentBpm)")
                .font(.custom(NotenpultStyle.face(isSelected ? .regular : .light), fixedSize: figure))
                .foregroundStyle(isSelected ? Stil.onAccent : Stil.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(width: size.width, height: plan.figureHeight)
                .offset(y: plan.figureY)
            if isClean {
                DoneMark(circle: isSelected ? Stil.onAccent : Stil.ink, tick: isSelected ? Stil.accentFill : Stil.columnDone)
                    .frame(width: size.width, height: ColumnPlan.markHeight)
                    .offset(y: plan.markY)
            } else if showsHint, plan.hasHintRoom {
                hint.frame(width: size.width, height: ColumnPlan.hintHeight).offset(y: plan.markY)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private var hint: some View {
        VStack(spacing: 1) {
            Image(systemName: "hand.tap").font(.system(size: 17, weight: .regular))
            Text(T("pult.column.tap")).font(.custom(NotenpultStyle.face(.regular), fixedSize: 13)).lineLimit(1)
        }
        .foregroundStyle(Stil.muted)
    }
}

/// Unter den Säulen: der Anfang der Noten zum gewählten Abschnitt, groß genug zum Lesen. Ein Tipp beginnt das Üben. Gibt es kein Foto
/// oder sind die Zeilen nicht sicher erkannt, ist hier nichts.
struct PultNoten: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let piece: Piece
    let section: PieceSection
    /// Breite des Bildschirms.
    let width: CGFloat
    let action: () -> Void

    private struct Loaded {
        let key: String
        let picture: SheetPicture?
    }

    @State private var loaded: Loaded?

    /// Die Reihe bringt selbst 16 Rand mit; mit diesen 8 beginnt sie an der Textkante.
    private static let inset: CGFloat = Stil.margin - NoteRows.margin
    private var rowWidth: CGFloat { max(1, width - 2 * Self.inset) }

    private func noteStart(_ picture: SheetPicture?) -> NoteStart? {
        guard let picture else { return nil }
        return NoteStart(section, staves: picture.staves, size: picture.size, hasPage: picture.page != nil, width: rowWidth)
    }

    var body: some View {
        let key: String? = section.showsItsBars ? store.cropKey(piece, section) : nil
        let isReady = loaded != nil && loaded?.key == key
        let picture: SheetPicture? = isReady ? loaded?.picture : key.flatMap { store.crops[$0] }
        VStack(spacing: 0) {
            // Hält die Aufgabe am Leben, auch wenn nichts zu sehen ist.
            Color.clear.frame(height: 0)
            if let picture, let start = noteStart(picture) {
                strip(start, picture)
            } else if key != nil, picture == nil, !isReady, loaded == nil || loaded?.picture?.staves.isSure == true {
                // Wird gerade gelesen: Der Platz steht schon fest, damit nichts springt.
                Stil.tint.frame(height: 116).overlay(alignment: .top) { edge }.accessibilityHidden(true)
            }
        }
        .frame(width: width)
        .task(id: key) { await load(key) }
    }

    private func load(_ key: String?) async {
        guard let key else {
            loaded = nil
            return
        }
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        let isShot = UserDefaults.standard.object(forKey: "shotStage") != nil
        let picture: SheetPicture? = isShot ? store.cropPicture(piece, section) : await store.loadCrop(piece, section)
        guard !Task.isCancelled else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { loaded = Loaded(key: key, picture: picture) }
    }

    /// Verbindet die gewählte Säule mit ihren Noten.
    private var edge: some View { Rectangle().fill(Stil.accentFill).frame(height: 4) }

    private func strip(_ start: NoteStart, _ picture: SheetPicture) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(start.caption).stil(.subheadline, .medium, Stil.accent).lineLimit(1)
                    Spacer(minLength: 0)
                    Pfeil(art: .next, color: Stil.accent)
                }
                .pultMargins()
                // Nur der Druck bleibt, das Papier nimmt die Farbe der Fläche an.
                NoteRowView(picture: picture, row: start.row, width: rowWidth, position: nil)
                    .padding(.horizontal, Self.inset)
                    .blendMode(scheme == .dark ? .lighten : .darken)
            }
            .padding(.top, Stil.isSmall ? 9 : 12)
            .padding(.bottom, Stil.isSmall ? 5 : 10)
            .frame(width: width)
            .background(Stil.tint)
            .compositingGroup()
            .overlay(alignment: .top) { edge }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.photo") + ", " + start.caption)
        .accessibilityHint(T("piece.section.practice"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { action() }
        .accessibilityIdentifier("noteStart")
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
        let needs: [CGFloat] = piece.sections.map { ColumnNames.need($0) }
        let columns = PultColumns(needs: needs, selected: nil, screen: width, margin: Stil.margin, gap: Self.gap)
        let names = ColumnNames(piece.sections, widths: columns.widths)
        let note: CGFloat = isSmall ? 52 : 72
        let noteWidth: CGFloat = note * 20 / 42
        // Die Note steht über der Mitte des letzten Abschnitts.
        let last: CGFloat = columns.widths.last ?? noteWidth
        let inset: CGFloat = columns.scrolls ? Stil.margin : (last - noteWidth) / 2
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
                .frame(maxWidth: .infinity, minHeight: isSmall ? 116 : 156, maxHeight: .infinity)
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
                DoneMark(tick: Stil.columnDone).frame(maxWidth: .infinity, minHeight: 40)
                ColumnLabel(names: names, index: index)
            }
            .background(Stil.columnDone)
            .contentShape(Rectangle())
        }
        .buttonStyle(ColumnPress())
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
