import SwiftUI
import PhotoCore

/// Stücke: je Stück Name, Stand, die erste Notenzeile des eigenen Blatts und das Band; ohne Noten steht an ihrer Stelle, dass man ein Foto davon hinzufügen kann.
struct PiecesView: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.nav) private var nav
    /// Stück ohne Noten, zu dem ein Foto kommen soll.
    @State private var adding: PhotoTarget?
    @Environment(\.dynamicTypeSize) private var typeSize

    private struct PhotoTarget: Identifiable { let id: UUID }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(T("pieces.title")).padding(.top, 5).padding(.bottom, 4)
                    if store.pieces.isEmpty { Text(T("pieces.empty")).stil(.body, .regular, Stil.muted) }
                    ForEach(store.pieces) { piece in
                        if (piece.photoFiles ?? []).isEmpty {
                            withoutNotes(piece)
                        } else {
                            Button { nav.open(piece) } label: { PieceRow(piece: piece) }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("piece")
                        }
                        if piece.id != store.pieces.last?.id { Hairline() }
                    }
                }
                .pultMargins()
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(T("pieces.add")) { nav.add() }
                .buttonStyle(.pult)
                .pultLargeLabel()
                .accessibilityIdentifier("addPiece")
                .pultMargins()
                .padding(.top, 10)
                .padding(.bottom, 14)
        }
        .pultBackground()
        .fullScreenCover(item: $adding) { SheetViewer(pieceID: $0.id, sectionID: nil) }
    }

    /// Derselbe Aufbau wie mit Noten: Name, Zeile, an der Stelle der Noten der Weg zum Foto, Band. Darüber und darunter öffnet ein Tipp
    /// das Stück.
    private func withoutNotes(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { nav.open(piece) } label: { PieceRow(piece: piece, part: .head) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("piece")
            Button { adding = PhotoTarget(id: piece.id) } label: {
                HStack(spacing: 8) {
                    Image(systemName: "photo").accessibilityHidden(true)
                    Text(T("pieces.addPhoto")).fixedSize(horizontal: false, vertical: true)
                }
            }
            .buttonStyle(PultLinkStyle(style: .subheadline))
            .accessibilityHint(piece.displayTitle)
            .accessibilityIdentifier("addPhoto")
            // Mehrzeilig braucht der Text Luft zum Band darunter.
            .padding(.top, 2)
            .padding(.bottom, typeSize >= .xxLarge ? 14 : 2)
            Button { nav.open(piece) } label: { PieceRow(piece: piece, part: .band) }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
        }
    }
}

private struct PieceRow: View {
    enum Part { case all, head, band }
    @Environment(\.dynamicTypeSize) private var typeSize
    let piece: Piece
    var part = Part.all
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if part != .band {
                HStack(spacing: 8) {
                    Text(piece.headline).stil(.title3, .medium).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Spacer(minLength: 0)
                    Pfeil(art: .next)
                }
                Text(line).stil(.subheadline, .regular, Stil.muted).padding(.top, 2)
            }
            if part == .all { if large { Color.clear.frame(height: 12) } else { FirstStaff(piece: piece).padding(.top, 17).padding(.bottom, 14) } }
            if part != .head { SectionBand(piece: piece, selected: piece.nextSection?.id, showsBars: false) }
        }
        .multilineTextAlignment(.leading)
        .padding(.top, part == .band ? 0 : 16)
        .padding(.bottom, part == .head ? 0 : 20)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „Beispiel · 1 von 4 Abschnitten sauber“.
    private var line: String {
        let parts = [piece.isExample ? T("pult.example") : piece.composer, T("counts.clean", piece.count(.clean), piece.sections.count)]
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Die erste Notenzeile des eigenen Blatts über die volle Breite; bis sie gelesen ist, fünf leere Notenlinien.
struct FirstStaff: View {
    @Environment(PieceStore.self) private var store
    let piece: Piece
    @State private var picture: SheetPicture?

    var body: some View {
        GeometryReader { geo in
            if let picture, let first = picture.staves.systems.first {
                SheetStrip(picture: picture, range: first, width: geo.size.width + 2 * Stil.margin, limit: geo.size.height).offset(x: -Stil.margin)
            } else {
                VStack(spacing: 5.8) {
                    ForEach(0..<5, id: \.self) { _ in Rectangle().fill(Stil.staff).frame(height: 1.2) }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
        .task(id: piece.photoFiles) { picture = first().map { SheetPicture($0) } }
    }

    private var height: CGFloat {
        guard let picture, let first = picture.staves.systems.first else { return 46 }
        let width = UIScreen.main.bounds.width
        return min(90, StripLayout(image: picture.size, staves: picture.staves, range: first, width: width, margin: Stil.margin).height)
    }

    /// Nur der obere Teil der ersten Seite: Das ganze Blatt braucht die Liste nicht.
    private func first() -> UIImage? {
        guard let page = store.storedPages(of: piece).first else { return nil }
        let area = piece.sections.first { $0.area?.pageIndex == page.number }?.area ?? PhotoArea(pageIndex: page.number, top: 0, bottom: 0.5)
        return SectionCrop.crop(page.photo, area) ?? page.photo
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
    @State private var numbers: [Int] = []
    /// Von keiner Seite ist das Foto noch da.
    @State private var hasNoPages = false

    var body: some View {
        VStack(spacing: 0) {
            PultPage(showsEnd: UserDefaults.standard.bool(forKey: "shotScroll")) {
                SheetHead(action: T("piece.edit"), onClose: { dismiss() }) {
                    if let piece = store.piece(pieceID) { nav.edit(piece) }
                }
            } content: {
                if let piece = store.piece(pieceID) { content(piece) }
            }
            if let piece = store.piece(pieceID), let section = piece.nextSection ?? piece.sections.first { mainButton(piece, section) }
        }
        .pultBackground()
        .task(id: store.piece(pieceID)?.photoFiles) { await loadPages() }
        .task {
            // Nur für Bildschirmfotos: das Datum des Auftritts.
            guard UserDefaults.standard.string(forKey: "shotOpen") == "date" else { return }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            showDate = true
        }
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

    /// Was als Nächstes dran ist, wie auf dem Pult: der heutige Abschnitt oder, ist alles sauber, das ganze Stück. Die anderen Abschnitte
    /// öffnet ein Tipp auf ihre Klammer am Blatt oder ihre Zeile.
    private func mainButton(_ piece: Piece, _ section: PieceSection) -> some View {
        Button { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: section.id, isWhole: piece.isDone)) } label: {
            Text(piece.isDone ? T("pult.playAll") : PultView.practiceTitle(section)).lineLimit(1)
        }
        .buttonStyle(.pult)
        .pultLargeLabel()
        .accessibilityIdentifier("practice")
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, Stil.isSmall ? 12 : 4)
        .pultFooter()
    }

    private func loadPages() async {
        guard let piece = store.piece(pieceID) else { return }
        let stored = store.storedPages(of: piece), photos = stored.map(\.photo)
        hasNoPages = stored.isEmpty
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        let ready = UserDefaults.standard.object(forKey: "shotStage") == nil ? await SheetPicture.all(photos) : photos.map { SheetPicture($0) }
        numbers = stored.map(\.number)
        pages = ready
    }

    /// Das Blatt trägt den Fortschritt, sobald mindestens ein Abschnitt darauf verortet ist.
    private func showsCard(_ piece: Piece) -> Bool { !(piece.photoFiles ?? []).isEmpty && !hasNoPages && SheetMarks.canMark(piece.sections) }

    private func content(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: piece.headline, sub: PieceFacts.line(piece))
            if showsCard(piece) {
                Group {
                    if pages.isEmpty {
                        // Einen Augenblick, bis das Blatt gelesen ist; der Platz ist schon da, nichts springt.
                        Color.clear.frame(height: 342)
                    } else {
                        SheetCard(images: pages, piece: piece, numbers: numbers, mode: .progress(today: piece.nextSection?.id), limit: 360) {
                            nav.practice(PracticeTarget(pieceID: piece.id, sectionID: $0.id))
                        }
                    }
                }
                .padding(.horizontal, -Stil.margin)
                .padding(.top, 16)
                Button(T("sheet.open")) { showSheet = true }.buttonStyle(.pultLink).padding(.top, 4).padding(.bottom, 8)
            } else {
                SectionBand(piece: piece, selected: piece.nextSection?.id) { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: $0.id)) }
                    .padding(.top, 20)
                    .padding(.bottom, 16)
            }
            PultTitle(T("piece.sections"), style: .title2)
            ForEach(piece.sections) { section in
                Button { nav.practice(PracticeTarget(pieceID: piece.id, sectionID: section.id)) } label: { sectionRow(piece, section) }
                    .buttonStyle(.plain)
                if section.id != piece.sections.last?.id { Hairline() }
            }
            settings(piece).padding(.top, 24)
            if piece.performanceDate != nil { PlanBlock(piece: piece).padding(.top, 24) }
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
            .padding(.top, 16)
        }
        .pultMargins()
        .padding(.top, Stil.underHead)
        .padding(.bottom, 14)
    }

    private func sectionRow(_ piece: Piece, _ section: PieceSection) -> some View {
        PultRow {
            SectionName(section.title)
        } value: {
            HStack(spacing: 8) {
                switch section.state.status {
                case .clean:
                    HStack(spacing: 6) {
                        Text(T("status.clean")).stil()
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .medium)).foregroundStyle(Stil.accent)
                    }
                case .shaky: Text(T("tempo.value", section.state.currentBpm)).stil()
                case .open: Text(T("ladder.start", section.state.currentBpm)).stil(.body, .regular, Stil.muted)
                }
                Pfeil(art: .next)
            }
            .lineLimit(1)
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
                          value: piece.performanceDate.map { $0.local(.dateTime.day().month(.abbreviated)) } ?? T("piece.performance.none"))
            }
            .buttonStyle(.plain)
            if !showsCard(piece) {
                Hairline()
                Button { showSheet = true } label: {
                    PultRow {
                        Text(T("sheet.open")).stil()
                    } value: {
                        HStack(spacing: 4) {
                            Text((piece.photoFiles ?? []).isEmpty ? T("sheet.none") : T("sheet.pages", piece.photoFiles?.count ?? 0)).stil(.body, .regular, Stil.accent)
                            Pfeil(art: .next, color: Stil.accent)
                        }
                    }
                    .multilineTextAlignment(.leading)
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
        VStack(alignment: .leading, spacing: 0) {
            if core.purchases.hasAccess {
                if !typeSize.isAccessibilitySize, let table = PlanTable(piece, now: store.today) {
                    TitleBlock(title: T("plan.title"), sub: T("plan.sub"), style: .title2)
                    PlanTableView(table: table)
                } else {
                    PultTitle(T("plan.title"), style: .title2)
                    PlanList(lines: PlanText.lines(piece, now: store.today)).padding(.top, 8)
                }
            } else {
                TitleBlock(title: T("plan.title"), sub: T("plan.locked"), style: .title2, subStyle: .body)
                Button { showPaywall = true } label: { Text(T("plan.unlock")).lineLimit(1) }.buttonStyle(.pultSecondary).pultLargeLabel().padding(.top, 16)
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
                out.append(PlanLine(id: "d\(index)", title: index == 0 ? T("plan.today") : day.date.local(.dateTime.weekday(.abbreviated).day().month(.abbreviated)),
                                    detail: day.isRunThrough ? T("plan.runThrough") : names, isNow: index == 0))
            }
        } else {
            for (index, week) in weeks.enumerated() {
                let range = week.start.local(.dateTime.day().month(.abbreviated)) + " – " + week.end.local(.dateTime.day().month(.abbreviated))
                let detail = week.isBuffer ? T("plan.buffer") : week.goals.isEmpty ? T("plan.runThrough") : goals(week, piece)
                out.append(PlanLine(id: "w\(index)", title: week.isCurrent ? T("plan.week.current") : range, detail: detail, isNow: week.isCurrent))
            }
        }
        out.append(PlanLine(id: "goal", title: date.local(.dateTime.weekday(.abbreviated).day().month(.abbreviated)), detail: T("plan.performance"), isGoal: true))
        return out
    }

    /// „Takte 9–16 bis 84“, je Abschnitt eine Zeile.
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
        /// „bis 30. Dez.“: Ende der Woche, damit Zahl und Datum dasselbe meinen.
        let date: String
        let isCurrent: Bool
        /// Je Spalte das Tempo am Ende dieser Woche.
        let bpms: [Int]
    }

    let columns: [Column]
    let rows: [Row]
    /// Letzte Woche vor dem Auftritt und der Auftritt selbst.
    let bufferDate: String
    let performanceDate: String

    /// `nil`, wenn der Plan nicht in Wochen geht oder schon alles sauber ist.
    init?(_ piece: Piece, now: Date, calendar: Calendar = TextLanguage.calendar) {
        let weeks = WeekPlan.weeks(piece, from: now, calendar: calendar)
        guard let performance = piece.performanceDate, let first = weeks.first, !first.goals.isEmpty else { return nil }
        func short(_ date: Date) -> String { date.local(.dateTime.day().month(.abbreviated)) }
        let sections = first.goals.compactMap { piece.section($0.sectionID) }
        columns = sections.map {
            Column(id: $0.id, bars: $0.fromBar == $0.toBar ? "\($0.fromBar)" : "\($0.fromBar)–\($0.toBar)", spoken: $0.barsText)
        }
        let target = piece.targetBpm
        rows = weeks.filter { !$0.isBuffer }.enumerated().map { index, week in
            let bpms = sections.map { section in week.goals.first { $0.sectionID == section.id }?.bpm ?? target }
            return Row(id: index, date: T("plan.until", short(week.end)), isCurrent: week.isCurrent, bpms: bpms)
        }
        bufferDate = T("plan.until", short(weeks.last { $0.isBuffer }?.end ?? performance))
        performanceDate = short(performance)
    }
}

struct PlanTableView: View {
    let table: PlanTable
    @State private var width: CGFloat = UIScreen.main.bounds.width - 2 * Stil.margin
    @ScaledMetric(relativeTo: .body) private var dateWidth: CGFloat = 104
    /// Ab fünf offenen Abschnitten rollt die Tabelle waagerecht.
    @ScaledMetric(relativeTo: .body) private var least: CGFloat = 54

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
                end(table.bufferDate, T("plan.buffer.short"))
                Hairline()
                end(table.performanceDate, T("plan.performance"), weight: .medium)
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
            Text(T("result.bars")).stil(.subheadline, .regular, Stil.muted).lineLimit(1).frame(width: dateWidth, alignment: .leading)
            ForEach(table.columns) { Text(verbatim: $0.bars).stil(.subheadline, .regular, Stil.muted).lineLimit(1).frame(width: cell, alignment: .trailing) }
        }
        .frame(minHeight: 44)
        .accessibilityHidden(true)
    }

    private func line(_ row: PlanTable.Row, _ cell: CGFloat) -> some View {
        let weight: Font.Weight = row.isCurrent ? .medium : .regular, color = row.isCurrent ? Stil.accent : Stil.ink
        return HStack(spacing: 0) {
            Text(row.date).stil(.body, weight, color).lineLimit(1).frame(width: dateWidth, alignment: .leading)
            ForEach(Array(row.bpms.enumerated()), id: \.offset) { _, bpm in
                Text(verbatim: "\(bpm)").stil(.body, weight, color).lineLimit(1).frame(width: cell, alignment: .trailing)
            }
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(row))
    }

    private func spoken(_ row: PlanTable.Row) -> String {
        let goals = zip(table.columns, row.bpms).map { T("plan.goal", $0.spoken, $1) }
        return ((row.isCurrent ? [T("plan.week.current")] : [row.date]) + goals).joined(separator: ", ")
    }

    private func end(_ date: String, _ title: String, weight: Font.Weight = .regular) -> some View {
        HStack(spacing: 0) {
            Text(date).stil(.body, weight).lineLimit(1).frame(width: dateWidth, alignment: .leading)
            Text(title).stil(.body, weight).lineLimit(1).padding(.leading, 24)
        }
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
                        Circle().fill(line.isNow ? Stil.accent : line.isGoal ? Stil.ink : Stil.staff).frame(width: 10, height: 10).frame(width: 14, height: 22)
                        if !line.isGoal { Rectangle().fill(Stil.staff).frame(width: 1.5).frame(maxHeight: .infinity) }
                    }
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line.title).stil(.body, line.isNow || line.isGoal ? .medium : .regular)
                        Text(line.detail).stil(.subheadline, .regular, Stil.muted)
                    }
                    .padding(.bottom, 18)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
