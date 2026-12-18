import SwiftUI
import PhotoCore

/// Werkzeuge, die vom Pult mit einem Tipp aufgehen.
enum PultTool: String, Identifiable {
    case metronome, tuner
    var id: String { rawValue }
}

/// Ziel einer Übe-Einheit.
struct PracticeTarget: Identifiable, Equatable {
    let id = UUID()
    let pieceID: UUID
    let sectionID: UUID?
}

/// Start: das heutige Stück auf dem Pult. Takt-Streifen, Tempo-Leiter, Werkzeuge, „Abschnitt üben“.
struct PultView: View {
    @Environment(PieceStore.self) private var store
    @Environment(CoreServices.self) private var core
    let onScan: () -> Void
    let onPractice: (PracticeTarget) -> Void
    let onTool: (PultTool) -> Void

    @State private var focusID: UUID?
    @State private var showDate = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if let piece = store.todayPiece {
                    content(piece)
                } else {
                    empty
                }
            }
            .pultBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                PieceDetailView(pieceID: id, onPractice: onPractice)
            }
        }
    }

    private func focus(_ piece: Piece) -> PieceSection? {
        piece.section(focusID) ?? piece.nextSection ?? piece.sections.first
    }

    @ViewBuilder
    private func content(_ piece: Piece) -> some View {
        let section = focus(piece)
        VStack(alignment: .leading, spacing: 0) {
            header(piece)
            DeskEdge().padding(.top, 14)

            Text(coachLine(piece))
                .font(Stil.title(.title3))
                .foregroundStyle(Stil.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)

            StaffStrip(sections: piece.sections, selected: section?.id) { focusID = $0.id }
                .padding(.top, 18)

            if let section {
                if Stil.stripPills {
                    // Kammerton (Platz 1 v2 1-2): „Heute dran“ links, heutiges Tempo groß und leicht rechts, darunter die Treppe.
                    VStack(alignment: .leading, spacing: 12) {
                        Hairline()
                        HStack(alignment: .lastTextBaseline) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("pult.now"))
                                    .font(Stil.text(.subheadline))
                                    .foregroundStyle(Stil.muted)
                                Text(section.title)
                                    .font(Stil.title(.title2))
                                    .foregroundStyle(Stil.ink)
                                Text(T("pult.goal", piece.targetBpm))
                                    .font(Stil.text(.subheadline))
                                    .foregroundStyle(Stil.muted)
                            }
                            Spacer(minLength: 8)
                            Text("\(section.state.currentBpm)")
                                .font(Stil.figure(size: 72))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .foregroundStyle(Stil.ink)
                                .accessibilityLabel(T("ladder.now", section.state.currentBpm))
                        }
                        LadderView(ladder: piece.ladder(for: section), state: section.state, height: 72)
                    }
                    .padding(.top, Stil.gap)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        PultLabel(T("pult.ladder"))
                        Text(section.title)
                            .font(Stil.text(.subheadline, weight: .semibold))
                            .foregroundStyle(Stil.ink)
                        LadderView(ladder: piece.ladder(for: section), state: section.state)
                    }
                    .padding(.top, Stil.gap)
                }
            }

            toolRow
                .padding(.top, Stil.gap)

            Button {
                onPractice(PracticeTarget(pieceID: piece.id, sectionID: section?.id))
            } label: {
                Text(section.map { T("pult.practice.section", $0.barsText) } ?? T("pult.practice"))
            }
            .buttonStyle(.pult)
            .padding(.top, 16)

            performance(piece)
                .padding(.top, Stil.gap)

            week
                .padding(.top, Stil.gap)

            if store.pieces.count > 1 {
                switcher(piece)
                    .padding(.top, 12)
            }
        }
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, 32)
        .sheet(isPresented: $showDate) {
            PerformanceDateSheet(pieceID: piece.id)
                .presentationDetents([.medium])
        }
    }

    private func header(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                PultLabel(T("pult.today"))
                if piece.isExample {
                    Text(T("pult.example"))
                        .font(Stil.label)
                        .foregroundStyle(Stil.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .overlay(Capsule().stroke(Stil.accent, lineWidth: 1))
                }
            }
            NavigationLink(value: piece.id) {
                PultTitle(piece.displayTitle)
                    .multilineTextAlignment(.leading)
            }
            .buttonStyle(.plain)
            Text(PieceFacts.line(piece))
                .font(Stil.text(.subheadline))
                .foregroundStyle(Stil.muted)
        }
    }

    /// Satz im Ton des Unterrichts: „Takte 9–15 noch wackelig – heute bei 76.“
    private func coachLine(_ piece: Piece) -> String {
        guard let next = piece.nextSection else {
            return piece.sections.isEmpty ? T("pult.line.empty") : T("pult.line.done")
        }
        switch next.state.status {
        case .shaky: return T("pult.line.shaky", next.barsText, next.state.currentBpm)
        default: return T("pult.line.open", next.barsText, next.state.currentBpm)
        }
    }

    /// Werkzeugleiste: Metronom und Stimmgerät, je ein Tipp.
    private var toolRow: some View {
        HStack(spacing: 0) {
            toolButton(.metronome, title: T("tool.metronome"), symbol: "metronome")
            Rectangle().fill(Stil.hairline).frame(width: 1)
            toolButton(.tuner, title: T("tool.tuner"), symbol: "tuningfork")
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Stil.filledFrames ? Stil.paperShade : Color.clear, in: RoundedRectangle(cornerRadius: Stil.corner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Stil.corner, style: .continuous).stroke(Stil.filledFrames ? Color.clear : Stil.ink, lineWidth: Stil.staffLineWidth))
    }

    private func toolButton(_ tool: PultTool, title: String, symbol: String) -> some View {
        Button { onTool(tool) } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.body)
                Text(title).font(Stil.text(.body, weight: .medium))
            }
            .foregroundStyle(Stil.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func performance(_ piece: Piece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            PultLabel(T("pult.performance"))
            if let date = piece.performanceDate {
                let days = PracticePlan.daysLeft(until: date, from: CoreClock.now)
                let pending = PracticePlan.pendingSections(piece).count
                let practiceDays = max(days - (days >= 2 ? 1 : 0), 0)
                let perDay = PracticePlan.sectionsPerDay(pending: pending, practiceDays: practiceDays)
                // Countdown groß auf dem Pult (Verbesserung Zweitprüfer): die Zahl der Tage als Ziffer in der Titelschrift.
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    if days > 0 {
                        Text("\(days)")
                            .font(Stil.figure(.largeTitle))
                            .foregroundStyle(Stil.accent)
                            .accessibilityHidden(true)
                    }
                    Text(days == 0 ? T("pult.performance.today") : T("pult.performance.days", days, date.local(.dateTime.day().month(.wide))))
                        .font(Stil.text(.body))
                        .foregroundStyle(Stil.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let goals = Self.weekGoals(piece) {
                    // Wochen-Fahrplan (ab 14 Tagen): das Ziel dieser Woche statt „N Abschnitte pro Tag“.
                    Text(T("pult.performance.week", goals))
                        .font(Stil.text(.subheadline))
                        .foregroundStyle(Stil.muted)
                        .fixedSize(horizontal: false, vertical: true)
                } else if pending > 0 && days > 0 {
                    Text(T("pult.performance.perDay", perDay))
                        .font(Stil.text(.subheadline))
                        .foregroundStyle(Stil.muted)
                }
                NavigationLink(value: piece.id) {
                    Text(T("pult.plan.open"))
                }
                .buttonStyle(.pultLink)
            } else {
                Text(T("pult.performance.none"))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                Button(T("pult.performance.set")) { showDate = true }
                    .buttonStyle(.pultLink)
            }
        }
    }

    /// Ziel-Tempi der laufenden Woche als Text („Takte 9–16 auf ♩ 92 · …“), nil ohne Wochen-Fahrplan.
    static func weekGoals(_ piece: Piece, now: Date = CoreClock.now) -> String? {
        guard let first = WeekPlan.weeks(piece, from: now).first, !first.goals.isEmpty else { return nil }
        return first.goals.compactMap { goal in
            piece.section(goal.sectionID).map { T("plan.goal", $0.barsText, goal.bpm) }
        }.joined(separator: " · ")
    }

    private var week: some View {
        let summary = DiaryMath.week(store.sessions, now: CoreClock.now)
        return VStack(alignment: .leading, spacing: 8) {
            PultLabel(T("pult.week"))
            Text(summary.minutes == 0 ? T("pult.week.none") : T("pult.week.value", summary.minutes, summary.days))
                .font(Stil.text(.body))
                .foregroundStyle(Stil.ink)
            WeekBars(minutes: summary.perDay, labels: summary.labels)
        }
    }

    private func switcher(_ piece: Piece) -> some View {
        Menu {
            ForEach(store.pieces) { other in
                Button {
                    store.select(other.id)
                    focusID = nil
                } label: {
                    if other.id == piece.id {
                        Label(other.displayTitle, systemImage: "checkmark")
                    } else {
                        Text(other.displayTitle)
                    }
                }
            }
        } label: {
            Text(T("pult.switch"))
                .font(Stil.text(.subheadline, weight: .semibold))
                .foregroundStyle(Stil.accent)
                .underline(true, color: Stil.accent.opacity(0.5))
                .frame(minHeight: 44)
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            PultLabel(T("pult.today"))
            PultTitle(T("pult.empty.title"))
            DeskEdge()
            Text(T("pult.empty.text"))
                .font(Stil.text(.body))
                .foregroundStyle(Stil.muted)
            Button(T("pult.empty.scan"), action: onScan)
                .buttonStyle(.pult)
        }
        .pultMargins()
        .padding(.top, 24)
    }
}

/// Kopfzeile eines Stücks: „Muzio Clementi · C-Dur · 4/4 · ♩ = 120 · 38 Takte“.
enum PieceFacts {
    static func line(_ piece: Piece) -> String {
        var parts: [String] = []
        if !piece.composer.isEmpty { parts.append(piece.composer) }
        if !piece.key.isEmpty { parts.append(piece.key) }
        if !piece.timeSignature.isEmpty { parts.append(piece.timeSignature) }
        parts.append("♩ = \(piece.targetBpm)")
        if piece.totalBars > 0 { parts.append(T("piece.bars", piece.totalBars)) }
        return parts.joined(separator: " · ")
    }
}

/// Auftrittsdatum setzen oder entfernen.
struct PerformanceDateSheet: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID
    @State private var date = Calendar.current.date(byAdding: .day, value: 14, to: CoreClock.now) ?? CoreClock.now

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("date.sheet.text"))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                DatePicker(T("date.sheet.label"), selection: $date, in: CoreClock.now..., displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .environment(\.locale, AppSprache.locale)
                Button(T("common.save")) {
                    store.setPerformance(date, for: pieceID)
                    dismiss()
                }
                .buttonStyle(.pult)
                if store.piece(pieceID)?.performanceDate != nil {
                    Button(T("date.sheet.remove")) {
                        store.setPerformance(nil, for: pieceID)
                        dismiss()
                    }
                    .buttonStyle(.pultLink)
                }
                Spacer()
            }
            .pultMargins()
            .padding(.top, 8)
            .pultBackground()
            .navigationTitle(T("date.sheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .onAppear {
                if let existing = store.piece(pieceID)?.performanceDate { date = existing }
            }
        }
    }
}
