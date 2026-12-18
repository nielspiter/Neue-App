import SwiftUI
import PhotoCore

/// Stücke: Liste der fotografierten Noten mit Takt-Streifen und Stand.
struct PiecesView: View {
    @Environment(PieceStore.self) private var store
    let onScan: () -> Void
    let onPractice: (PracticeTarget) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(T("pieces.title"))
                    DeskEdge().padding(.top, 10)
                    if store.pieces.isEmpty {
                        Text(T("pieces.empty"))
                            .font(Stil.text(.body))
                            .foregroundStyle(Stil.muted)
                            .padding(.top, 16)
                    }
                    ForEach(store.pieces) { piece in
                        NavigationLink(value: piece.id) {
                            row(piece)
                        }
                        .buttonStyle(.plain)
                        Hairline()
                    }
                    Button(T("pieces.add"), action: onScan)
                        .buttonStyle(.pultSecondary)
                        .padding(.top, 20)
                }
                .pultMargins()
                .padding(.vertical, 12)
            }
            .pultBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                PieceDetailView(pieceID: id, onPractice: onPractice)
            }
        }
    }

    private func row(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(piece.displayTitle)
                    .font(Stil.title(.title3))
                    .foregroundStyle(Stil.ink)
                    .multilineTextAlignment(.leading)
                if piece.isExample {
                    Text(T("pult.example")).font(Stil.label).foregroundStyle(Stil.accent)
                }
                Spacer()
                Text("\(Int((piece.progress * 100).rounded())) %")
                    .font(Stil.figure(.body))
                    .foregroundStyle(Stil.ink)
            }
            Text(PieceFacts.line(piece))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
                .multilineTextAlignment(.leading)
            StaffStrip(sections: piece.sections, selected: nil, height: 30, showsBarNumbers: false)
            Text(SectionCounts.text(piece))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

enum SectionCounts {
    /// „2 sauber · 1 wackelig · 2 offen“
    static func text(_ piece: Piece) -> String {
        T("counts.line", piece.count(.clean), piece.count(.shaky), piece.count(.open))
    }
}

/// Ein Stück: Angaben, Zieltempo, Auftritt, Abschnitte mit Stand, schwierige Stellen, Fahrplan.
struct PieceDetailView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID
    let onPractice: (PracticeTarget) -> Void

    @State private var showDate = false
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            if let piece = store.piece(pieceID) {
                content(piece)
            }
        }
        .pultBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showDate) {
            PerformanceDateSheet(pieceID: pieceID)
                .presentationDetents([.medium])
        }
        .confirmationDialog(T("piece.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("piece.delete"), role: .destructive) {
                store.delete(pieceID)
                dismiss()
            }
        } message: {
            Text(T("piece.delete.message"))
        }
    }

    @ViewBuilder
    private func content(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if piece.isExample {
                Text(T("pult.example")).font(Stil.label).foregroundStyle(Stil.accent)
            }
            PultTitle(piece.displayTitle)
            Text(PieceFacts.line(piece))
                .font(Stil.text(.subheadline))
                .foregroundStyle(Stil.muted)
                .padding(.top, 4)
            DeskEdge().padding(.top, 12)

            StaffStrip(sections: piece.sections, selected: nil) { section in
                onPractice(PracticeTarget(pieceID: piece.id, sectionID: section.id))
            }
            .padding(.top, 16)
            Text(SectionCounts.text(piece))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)

            settings(piece)
                .padding(.top, Stil.gap)

            VStack(alignment: .leading, spacing: 0) {
                PultLabel(T("piece.sections"))
                ForEach(piece.sections) { section in
                    sectionRow(piece, section)
                }
            }
            .padding(.top, Stil.gap)

            if !piece.hardSpots.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    PultLabel(T("result.spots"))
                    ForEach(piece.hardSpots) { spot in HardSpotRow(spot: spot) }
                }
                .padding(.top, Stil.gap)
            }

            if piece.performanceDate != nil {
                PlanBlock(piece: piece)
                    .padding(.top, Stil.gap)
            }

            HStack(spacing: 16) {
                if store.selectedPieceID != piece.id {
                    Button(T("piece.makeToday")) { store.select(piece.id) }
                        .buttonStyle(.pultLink)
                }
                Spacer()
                Button(T("piece.delete")) { confirmDelete = true }
                    .buttonStyle(.pultLink)
            }
            .padding(.top, Stil.gap)
        }
        .pultMargins()
        .padding(.vertical, 12)
    }

    private func settings(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PultLabel(T("piece.settings"))
            Stepper(value: Binding(get: { piece.targetBpm }, set: { store.setTarget($0, for: piece.id) }),
                    in: TempoLadder.bpmRange, step: TempoLadder.step) {
                HStack {
                    Text(T("piece.target")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                    Spacer()
                    Text("♩ = \(piece.targetBpm)").font(Stil.figure(.body)).foregroundStyle(Stil.ink)
                }
            }
            .padding(.vertical, 8)
            Hairline()
            Button { showDate = true } label: {
                HStack {
                    Text(T("piece.performance")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                    Spacer()
                    Text(piece.performanceDate.map { $0.local(date: .abbreviated, time: .omitted) } ?? T("piece.performance.none"))
                        .font(Stil.text(.body))
                        .foregroundStyle(piece.performanceDate == nil ? Stil.accent : Stil.ink)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Hairline()
        }
    }

    private func sectionRow(_ piece: Piece, _ section: PieceSection) -> some View {
        let ladder = piece.ladder(for: section)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(section.title)
                    .font(Stil.text(.body, weight: .semibold))
                    .foregroundStyle(Stil.ink)
                Spacer()
                // Zustand mit Zeichen und Wort, nicht nur mit Farbe (Verbesserung Zweitprüfer).
                Label(StaffStrip.statusText(section.state.status), systemImage: StaffStrip.statusSymbol(section.state.status))
                    .font(Stil.label)
                    .foregroundStyle(Stil.color(section.state.status))
            }
            HStack(spacing: 10) {
                DifficultyMarks(value: section.difficulty)
                Text(T("piece.section.tempo", section.state.currentBpm, ladder.targetBpm))
                    .font(Stil.text(.footnote))
                    .monospacedDigit()
                    .foregroundStyle(Stil.muted)
            }
            ThinBar(value: ladder.progress(section.state))
            if !section.tip.isEmpty {
                Text(section.tip)
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("piece.section.practice")) {
                onPractice(PracticeTarget(pieceID: piece.id, sectionID: section.id))
            }
            .buttonStyle(.pultLink)
            Hairline()
        }
        .padding(.top, 10)
    }
}

/// Fahrplan bis zum Auftritt (Kern-Baustein `RoadmapView`), mit Plus.
struct PlanBlock: View {
    @Environment(CoreServices.self) private var core
    let piece: Piece
    @State private var showPaywall = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PultLabel(T("plan.title"))
            if core.purchases.hasAccess {
                let weeks = WeekPlan.weeks(piece, from: CoreClock.now)
                // Platz 1 (v2 6-3): Wochen-Zeitachse ab zwei Wochen; vorbereitete Alternative Tag für Tag mit `-plan days`.
                if !weeks.isEmpty && UserDefaults.standard.string(forKey: "plan") != "days" {
                    PlanWeeksView(piece: piece, weeks: weeks)
                } else {
                    RoadmapView(steps: PlanSteps.steps(piece, now: CoreClock.now), style: .timeline)
                }
            } else {
                Text(T("plan.locked"))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plan.unlock")) { showPaywall = true }
                    .buttonStyle(.pultLink)
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
        }
    }
}

/// Fahrplan in Wochen (v2 Bildschirm 6, Variante 3 „Fahrplan-Zeitachse“, Einigung Claude + Astra):
/// erledigte Abschnitte oben (nur „sauber“ im Zieltempo), dann je Woche die Ziel-Tempi, zuletzt Puffer und der Auftritt.
struct PlanWeeksView: View {
    let piece: Piece
    let weeks: [PlanWeek]

    var body: some View {
        let done = piece.sections.filter { $0.state.status == .clean }
        VStack(alignment: .leading, spacing: 0) {
            if let date = piece.performanceDate {
                let left = PracticePlan.daysLeft(until: date, from: CoreClock.now)
                Text(T("plan.daysLeft", left))
                    .font(Stil.text(.subheadline, weight: .medium))
                    .foregroundStyle(Stil.accent)
                    .padding(.bottom, 12)
            }
            if !done.isEmpty {
                row(dot: .done, label: T("plan.done"),
                    text: done.map { T("plan.done.line", $0.barsText, piece.targetBpm) }.joined(separator: " · "))
            }
            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                row(dot: week.isCurrent ? .current : .upcoming, label: label(week), text: text(week), highlighted: week.isCurrent)
            }
            if let date = piece.performanceDate {
                Hairline().padding(.vertical, 12)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(date.local(.dateTime.day()))
                        .font(Stil.figure(.largeTitle, weight: .light))
                        .foregroundStyle(Stil.ink)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(date.local(.dateTime.month(.wide))) · \(T("plan.performance"))")
                            .font(Stil.text(.body, weight: .medium))
                            .foregroundStyle(Stil.ink)
                        Text(T("plan.goal.final", piece.displayTitle, piece.targetBpm))
                            .font(Stil.text(.footnote))
                            .foregroundStyle(Stil.muted)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private enum Dot { case done, current, upcoming }

    private func label(_ week: PlanWeek) -> String {
        let range = "\(week.start.local(.dateTime.day().month(.abbreviated)))–\(week.end.local(.dateTime.day().month(.abbreviated)))"
        return week.isCurrent ? "\(T("plan.week.current")) · \(range)" : range
    }

    private func text(_ week: PlanWeek) -> String {
        if week.isBuffer { return T("plan.buffer") }
        if week.goals.isEmpty { return T("plan.runThrough") }
        return week.goals.compactMap { goal in
            piece.section(goal.sectionID).map { T("plan.goal", $0.barsText, goal.bpm) }
        }.joined(separator: " · ")
    }

    private func row(dot: Dot, label: String, text: String, highlighted: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Rectangle().fill(Stil.hairline).frame(width: 1).frame(maxHeight: .infinity)
                Circle()
                    .fill(dot == .current ? Stil.accent : (dot == .done ? Stil.hairline : Stil.paper))
                    .overlay(Circle().stroke(dot == .current ? Stil.accent.opacity(0.25) : Stil.hairline, lineWidth: dot == .current ? 4 : 1))
                    .frame(width: 11, height: 11)
                    .padding(.top, highlighted ? 18 : 6)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(width: 14)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(Stil.text(.footnote))
                    .foregroundStyle(Stil.muted)
                Text(text)
                    .font(Stil.text(.body, weight: highlighted ? .medium : .regular))
                    .foregroundStyle(dot == .done ? Stil.muted : Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, highlighted ? 12 : 0)
            .padding(.horizontal, highlighted ? 14 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(highlighted ? Stil.paperShade : Color.clear, in: RoundedRectangle(cornerRadius: Stil.corner, style: .continuous))
            .padding(.bottom, 14)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Fahrplan-Tage als Schritte des Kerns (höchstens 14 Tage, danach ein Sammelschritt).
enum PlanSteps {
    static func steps(_ piece: Piece, now: Date, limit: Int = 14) -> [RoadmapStep] {
        let days = PracticePlan.schedule(piece, from: now)
        var steps = days.prefix(limit).enumerated().map { (index, day) -> RoadmapStep in
            let names = day.sectionIDs.compactMap { piece.section($0)?.barsText }
            let title = index == 0 ? T("plan.today") : day.date.local(.dateTime.weekday(.wide).day().month(.abbreviated))
            let detail = day.isRunThrough ? T("plan.runThrough") : names.joined(separator: ", ")
            return RoadmapStep(id: "\(index)", title: title, detail: detail, state: index == 0 ? .current : .upcoming,
                               systemImage: day.isRunThrough ? "music.note.list" : nil)
        }
        if days.count > limit {
            steps.append(RoadmapStep(id: "more", title: T("plan.more", days.count - limit), detail: "", state: .upcoming))
        }
        if let date = piece.performanceDate {
            steps.append(RoadmapStep(id: "performance", title: T("plan.performance"),
                                     detail: date.local(date: .complete, time: .omitted), state: .upcoming,
                                     systemImage: "music.mic"))
        }
        return steps
    }
}
