import SwiftUI
import PhotoCore

/// Stücke: je Stück eine Zeile mit den ersten Noten, Titel und Band. Unten der Knopf für ein neues.
struct PiecesView: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.nav) private var nav

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(T("pieces.title")).padding(.bottom, 8)
                if store.pieces.isEmpty {
                    Text(T("pieces.empty")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                ForEach(store.pieces) { piece in
                    Button { nav.open(piece) } label: { PieceRow(piece: piece) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("piece")
                    if piece.id != store.pieces.last?.id { Hairline() }
                }
            }
            .pultMargins()
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("pieces.add")) { nav.add() }
                .buttonStyle(.pult)
                .accessibilityIdentifier("addPiece")
                .pultMargins()
                .padding(.top, 10)
                .padding(.bottom, 14)
                .background(Stil.paper)
        }
        .pultBackground()
    }
}

private struct PieceRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let piece: Piece

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            if !typeSize.isAccessibilitySize { PieceThumb(piece: piece) }
            VStack(alignment: .leading, spacing: 4) {
                Text(piece.headline).font(Stil.text(.body)).foregroundStyle(Stil.ink).lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                Text(line).font(Stil.text(.footnote)).foregroundStyle(Stil.muted).lineLimit(typeSize.isAccessibilitySize ? 3 : 2)
                SectionBand(piece: piece, showsBars: false).padding(.top, 3)
            }
            .multilineTextAlignment(.leading)
        }
        .frame(minHeight: 88)
        .padding(.vertical, typeSize.isAccessibilitySize ? 16 : 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „Beispiel · 1 von 5 Abschnitten sauber“
    private var line: String {
        let state = T("counts.clean", piece.count(.clean), piece.sections.count)
        if piece.isExample { return T("pult.example") + " · " + state }
        return piece.composer.isEmpty ? state : piece.composer + " · " + state
    }
}

/// Die ersten Noten des eigenen Blatts; ohne Foto ein gezeichnetes System.
struct PieceThumb: View {
    @Environment(PieceStore.self) private var store
    let piece: Piece
    @State private var picture: SheetPicture?

    var body: some View {
        Group {
            if let picture {
                SheetImage(picture: picture)
                    .aspectRatio(picture.size.width / max(picture.size.height, 1), contentMode: .fill)
            } else {
                Canvas { context, size in
                    for line in 0..<5 {
                        let y = size.height * (0.3 + 0.1 * CGFloat(line))
                        context.fill(Path(CGRect(x: 8, y: y, width: size.width - 16, height: 1.5)), with: .color(Stil.staff))
                    }
                }
                .background(Stil.paperShade)
                .overlay { NoteHead(color: Stil.muted).offset(y: 4) }
            }
        }
        .frame(width: 72, height: 58)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Stil.hairline, lineWidth: 1))
        .accessibilityHidden(true)
        .task(id: piece.photoFiles) { picture = first().map { SheetPicture($0) } }
    }

    private func first() -> UIImage? {
        guard let page = store.photo(of: piece, page: 0) else { return nil }
        let area = piece.sections.first { $0.area?.pageIndex == 0 }?.area ?? PhotoArea(pageIndex: 0, top: 0.08, bottom: 0.4)
        guard let cut = SectionCrop.crop(page, area), let cg = cut.cgImage else { return PieceStore.scaled(page, maxSide: 400) }
        // Linkes Drittel des ersten Systems: Schlüssel und erste Noten sind klein noch erkennbar.
        let part = CGRect(x: 0, y: 0, width: CGFloat(cg.width) * 0.24, height: min(CGFloat(cg.height), CGFloat(cg.width) * 0.194)).integral
        return cg.cropping(to: part).map { UIImage(cgImage: $0) } ?? cut
    }
}

/// Ein Stück: oben das eigene Blatt als Fortschrittskarte, darunter die Abschnitte mit Stand, Zieltempo, Auftritt mit Fahrplan.
/// Ohne verortetes Foto steht statt des Blatts die Balkenreihe.
struct PieceDetailView: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.nav) private var nav
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID

    @State private var showDate = false
    @State private var showSheet = false
    @State private var confirmDelete = false
    @State private var pages: [SheetPicture] = []

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: T("piece.edit"), onClose: { dismiss() }) {
                if let piece = store.piece(pieceID) { nav.edit(piece) }
            }
            ScrollView {
                if let piece = store.piece(pieceID) { content(piece) }
            }
            .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotScroll") ? .bottom : nil)
        }
        .pultBackground()
        .task(id: store.piece(pieceID)?.photoFiles) { await loadPages() }
        .sheet(isPresented: $showDate) { PerformanceDateSheet(pieceID: pieceID) }
        .fullScreenCover(isPresented: $showSheet) { SheetViewer(pieceID: pieceID, sectionID: nil) }
        .confirmationDialog(T("piece.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("piece.delete"), role: .destructive) {
                store.delete(pieceID)
                dismiss()
            }
        } message: {
            Text(T("piece.delete.message"))
        }
    }

    private func loadPages() async {
        guard let piece = store.piece(pieceID) else { return }
        let photos = (0..<(piece.photoFiles?.count ?? 0)).compactMap { store.photo(of: piece, page: $0) }
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        pages = UserDefaults.standard.object(forKey: "shotStage") == nil ? await SheetPicture.all(photos) : photos.map { SheetPicture($0) }
    }

    /// Das Blatt trägt den Fortschritt, sobald mindestens ein Abschnitt darauf verortet ist.
    private func showsCard(_ piece: Piece) -> Bool { !(piece.photoFiles ?? []).isEmpty && SheetMarks.canMark(piece.sections) }

    @ViewBuilder
    private func head(_ piece: Piece) -> some View {
        PultTitle(piece.headline)
        HStack(alignment: .center, spacing: 8) {
            Text(PieceFacts.line(piece)).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
            if showsCard(piece) {
                Spacer(minLength: 4)
                Button { showSheet = true } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 17)).foregroundStyle(Stil.accent)
                        .frame(width: 44, height: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("sheet.open"))
            }
        }
        .frame(minHeight: showsCard(piece) ? 44 : 0)
        .padding(.top, showsCard(piece) ? 0 : 4)
    }

    @ViewBuilder
    private func content(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head(piece)
            if showsCard(piece) {
                Group {
                    if pages.isEmpty {
                        // Einen Augenblick, bis das Blatt gelesen ist; der Platz ist schon da, nichts springt.
                        Color.clear.frame(height: 300)
                    } else {
                        SheetCard(images: pages, piece: piece, mode: .progress(today: piece.nextSection?.id), limit: 300) {
                            nav.practice(PracticeTarget(pieceID: piece.id, sectionID: $0.id))
                        }
                    }
                }
                .padding(.horizontal, -Stil.margin)
                .padding(.top, 8)
                .padding(.bottom, 10)
            } else {
                SectionBand(piece: piece) { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: $0.id)) }
                    .padding(.top, 22)
            }
            ForEach(piece.sections) { section in
                Button { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: section.id)) } label: { sectionRow(piece, section) }
                    .buttonStyle(.plain)
                Hairline()
            }
            settings(piece).padding(.top, 26)
            if piece.performanceDate != nil {
                PlanBlock(piece: piece).padding(.top, 30)
            }
            VStack(alignment: .leading, spacing: 0) {
                if store.selectedPieceID != piece.id, store.pieces.count > 1 {
                    Button(T("piece.makeToday")) {
                        store.select(piece.id)
                        nav.show(.pult)
                        dismiss()
                    }
                    .buttonStyle(.pultLink)
                }
                Button(T("piece.delete")) { confirmDelete = true }.buttonStyle(PultLinkStyle(color: Stil.muted))
            }
            .padding(.top, 22)
        }
        .pultMargins()
        .padding(.top, 6)
        .padding(.bottom, 32)
    }

    private func sectionRow(_ piece: Piece, _ section: PieceSection) -> some View {
        PultRow(minHeight: 64) {
            VStack(alignment: .leading, spacing: 2) {
                Text(section.title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                Text(SectionText.status(section, piece)).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        } value: {
            if section.state.status == .clean {
                Image(systemName: "checkmark").font(.system(size: 16, weight: .medium)).foregroundStyle(Stil.accent)
            } else {
                Text(verbatim: "\(section.state.currentBpm)").font(Stil.figure(.title2)).foregroundStyle(section.state.status == .open ? Stil.muted : Stil.ink)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(SectionBand.accessibility(section, piece))
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("piece.section.practice"))
    }

    private func settings(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            StepRow(title: T("piece.target"), value: "\(piece.targetBpm)") { store.setTarget(piece.targetBpm + $0 * TempoLadder.step, for: piece.id) }
            Hairline()
            Button { showDate = true } label: {
                ChoiceRow(title: T("piece.performance"),
                          value: piece.performanceDate.map { $0.local(.dateTime.day().month(.wide)) } ?? T("piece.performance.none"))
            }
            .buttonStyle(.plain)
            if !showsCard(piece) {
                Hairline()
                Button { showSheet = true } label: {
                    ChoiceRow(title: T("sheet.open"), value: (piece.photoFiles ?? []).isEmpty ? T("sheet.none") : T("sheet.pages", piece.photoFiles?.count ?? 0))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Fahrplan bis zum Auftritt, mit Plus.
struct PlanBlock: View {
    @Environment(CoreServices.self) private var core
    @Environment(PieceStore.self) private var store
    let piece: Piece
    @State private var showPaywall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PultTitle(T("plan.title"), style: .title2)
            if core.purchases.hasAccess {
                if !typeSize.isAccessibilitySize, let table = PlanTable(piece, now: store.today) {
                    PlanTableView(table: table)
                } else {
                    PlanList(lines: PlanText.lines(piece, now: store.today))
                }
            } else {
                Text(T("plan.locked")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plan.unlock")) { showPaywall = true }.buttonStyle(.pultSecondary).padding(.top, 6)
            }
        }
        .fullScreenCover(isPresented: $showPaywall) { Bezahlseite { showPaywall = false } }
    }
}

/// Eine Zeile des Fahrplans.
struct PlanLine: Identifiable, Equatable {
    let id: String
    let title: String
    let detail: String
    var isNow = false
    var isGoal = false
}

/// Fahrplan als Text: ab zwei Wochen je Woche ein Ziel, darunter Tag für Tag, am Ende der Auftritt.
enum PlanText {
    static func lines(_ piece: Piece, now: Date, dayLimit: Int = 14) -> [PlanLine] {
        guard let date = piece.performanceDate else { return [] }
        var out: [PlanLine] = []
        let weeks = WeekPlan.weeks(piece, from: now)
        if weeks.isEmpty {
            for (index, day) in PracticePlan.schedule(piece, from: now).prefix(dayLimit).enumerated() {
                let names = day.sectionIDs.compactMap { piece.section($0)?.barsText }.joined(separator: ", ")
                out.append(PlanLine(id: "d\(index)", title: index == 0 ? T("plan.today") : day.date.local(.dateTime.weekday(.wide).day().month(.wide)),
                                    detail: day.isRunThrough ? T("plan.runThrough") : names, isNow: index == 0))
            }
        } else {
            for (index, week) in weeks.enumerated() {
                let range = week.start.local(.dateTime.day().month(.abbreviated)) + " – " + week.end.local(.dateTime.day().month(.abbreviated))
                let detail = week.isBuffer ? T("plan.buffer") : week.goals.isEmpty ? T("plan.runThrough") : goals(week, piece)
                out.append(PlanLine(id: "w\(index)", title: week.isCurrent ? T("plan.week.current") : range, detail: detail, isNow: week.isCurrent))
            }
        }
        out.append(PlanLine(id: "goal", title: date.local(.dateTime.weekday(.wide).day().month(.wide)), detail: T("plan.performance"), isGoal: true))
        return out
    }

    /// „Takte 9–15 bis 84“, je Abschnitt eine Zeile.
    private static func goals(_ week: PlanWeek, _ piece: Piece) -> String {
        week.goals.compactMap { goal in piece.section(goal.sectionID).map { T("plan.goal", $0.barsText, goal.bpm) } }.joined(separator: "\n")
    }
}

/// Fahrplan in Wochen als Tabelle: Spalten = Abschnitte, Zeilen = Wochen, Zellen = Tempo am Ende der Woche.
struct PlanTable: Equatable {
    struct Column: Equatable, Identifiable {
        let id: UUID
        let bars: String
        let spoken: String
    }

    struct Row: Equatable, Identifiable {
        let id: Int
        let date: String
        let isCurrent: Bool
        /// Je Spalte das Tempo; `nil` = Zieltempo erreicht.
        let bpms: [Int?]
    }

    let columns: [Column]
    let rows: [Row]
    /// Letzte Woche vor dem Auftritt und der Auftritt selbst.
    let bufferDate: String
    let performanceDate: String
    let target: Int

    /// `nil`, wenn der Plan nicht in Wochen geht oder schon alles sauber ist.
    init?(_ piece: Piece, now: Date, calendar: Calendar = .current) {
        let weeks = WeekPlan.weeks(piece, from: now, calendar: calendar)
        guard let performance = piece.performanceDate, let first = weeks.first, !first.goals.isEmpty else { return nil }
        func short(_ date: Date) -> String { date.local(.dateTime.day().month(.abbreviated)) }
        let sections = first.goals.compactMap { piece.section($0.sectionID) }
        columns = sections.map {
            Column(id: $0.id, bars: $0.fromBar == $0.toBar ? "\($0.fromBar)" : "\($0.fromBar)–\($0.toBar)", spoken: $0.barsText)
        }
        let target = piece.targetBpm
        rows = weeks.filter { !$0.isBuffer }.enumerated().map { index, week in
            let bpms = sections.map { section -> Int? in
                let bpm = week.goals.first { $0.sectionID == section.id }?.bpm ?? target
                return bpm >= target ? nil : bpm
            }
            return Row(id: index, date: short(week.start), isCurrent: week.isCurrent, bpms: bpms)
        }
        bufferDate = short(weeks.last { $0.isBuffer }?.start ?? performance)
        performanceDate = short(performance)
        self.target = target
    }
}

struct PlanTableView: View {
    let table: PlanTable
    @State private var width: CGFloat = UIScreen.main.bounds.width - 2 * Stil.margin
    @ScaledMetric(relativeTo: .body) private var dateWidth: CGFloat = 76
    @ScaledMetric(relativeTo: .body) private var least: CGFloat = 46

    var body: some View {
        let cell = max(least, (width - dateWidth) / CGFloat(max(1, table.columns.count)))
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                heads(cell)
                ForEach(table.rows) { row in
                    Hairline()
                    line(row, cell)
                }
                Hairline()
                end(table.bufferDate, T("plan.buffer.short"), star: false)
                Hairline()
                end(table.performanceDate, T("plan.performance"), star: true)
            }
            .frame(width: max(width, dateWidth + cell * CGFloat(table.columns.count)), alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .background(GeometryReader { geo in
            Color.clear.onAppear { width = geo.size.width }.onChange(of: geo.size.width) { _, new in width = new }
        })
    }

    private func heads(_ cell: CGFloat) -> some View {
        HStack(spacing: 0) {
            Text(T("result.bars")).frame(width: dateWidth, alignment: .leading)
            ForEach(table.columns) { Text(verbatim: $0.bars).monospacedDigit().lineLimit(1).fixedSize().frame(width: cell) }
        }
        .font(Stil.text(.footnote))
        .foregroundStyle(Stil.muted)
        .frame(minHeight: 34)
        .accessibilityHidden(true)
    }

    private func line(_ row: PlanTable.Row, _ cell: CGFloat) -> some View {
        HStack(spacing: 0) {
            Text(row.date).font(Stil.text(.subheadline, weight: row.isCurrent ? .medium : .regular)).lineLimit(1).fixedSize()
                .frame(width: dateWidth, alignment: .leading)
            ForEach(Array(row.bpms.enumerated()), id: \.offset) { _, bpm in
                Group {
                    if let bpm {
                        Text(verbatim: "\(bpm)").font(Stil.text(.body, weight: row.isCurrent ? .medium : .regular)).monospacedDigit()
                    } else {
                        Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold))
                    }
                }
                .frame(width: cell)
            }
        }
        .foregroundStyle(row.isCurrent ? Stil.accent : Stil.ink)
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(row))
    }

    private func spoken(_ row: PlanTable.Row) -> String {
        let goals = zip(table.columns, row.bpms).map { T("plan.goal", $0.spoken, $1 ?? table.target) }
        return ((row.isCurrent ? [T("plan.week.current")] : [row.date]) + goals).joined(separator: ", ")
    }

    private func end(_ date: String, _ title: String, star: Bool) -> some View {
        HStack(spacing: 0) {
            Text(date).font(Stil.text(.subheadline)).lineLimit(1).fixedSize().frame(width: dateWidth, alignment: .leading)
            Text(title).font(Stil.text(.body, weight: star ? .medium : .regular))
            if star { Image(systemName: "star.fill").font(.system(size: 13)).foregroundStyle(Stil.accent).padding(.leading, 8) }
        }
        .foregroundStyle(Stil.ink)
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
}

private struct PlanList: View {
    let lines: [PlanLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines) { line in
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 0) {
                        if line.isGoal {
                            Image(systemName: "star.fill").font(.system(size: 13)).foregroundStyle(Stil.accent).frame(width: 14, height: 22)
                        } else {
                            Circle().fill(line.isNow ? Stil.accent : Stil.staff).frame(width: 10, height: 10).frame(width: 14, height: 22)
                            Rectangle().fill(Stil.staff).frame(width: 1.5).frame(maxHeight: .infinity)
                        }
                    }
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(line.title).font(Stil.text(.body, weight: line.isNow || line.isGoal ? .medium : .regular)).foregroundStyle(Stil.ink)
                        Text(line.detail).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 18)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, 6)
    }
}
