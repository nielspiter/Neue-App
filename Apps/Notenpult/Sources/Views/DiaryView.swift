import SwiftUI
import PhotoCore

/// Rechnungen fürs Tagebuch (ohne Ansicht, testbar).
enum DiaryMath {
    struct Week: Equatable {
        /// Minuten der letzten sieben Tage, ältester zuerst, heute zuletzt.
        var perDay: [Int]
        var labels: [String]
        var minutes: Int { perDay.reduce(0, +) }
        var days: Int { perDay.filter { $0 > 0 }.count }
    }

    static func week(_ sessions: [PracticeSession], now: Date, calendar: Calendar = .current) -> Week {
        let today = calendar.startOfDay(for: now)
        var perDay: [Int] = []
        var labels: [String] = []
        for offset in stride(from: -6, through: 0, by: 1) {
            let day = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            let minutes = sessions.filter { !$0.isTeacherNote && calendar.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.minutes }
            perDay.append(minutes)
            labels.append(day.local(.dateTime.weekday(.narrow)))
        }
        return Week(perDay: perDay, labels: labels)
    }

    /// Übetage in Folge (Kern `Streaks`).
    static func streak(_ sessions: [PracticeSession], now: Date) -> Int {
        Streaks.compute(dates: sessions.filter { !$0.isTeacherNote && $0.minutes > 0 }.map(\.date), now: now).current
    }
}

/// Minuten der Woche als dünne senkrechte Striche (keine Balken-Kacheln).
struct WeekBars: View {
    let minutes: [Int]
    let labels: [String]

    var body: some View {
        let peak = max(minutes.max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(minutes.enumerated()), id: \.offset) { index, value in
                VStack(spacing: 4) {
                    Text(value > 0 ? "\(value)" : "")
                        .font(Stil.text(.caption2))
                        .monospacedDigit()
                        .foregroundStyle(Stil.muted)
                    Rectangle()
                        .fill(index == minutes.count - 1 ? Stil.accent : Stil.ink)
                        .frame(width: 3, height: max(value > 0 ? 4 : 1, 48 * CGFloat(value) / CGFloat(peak)))
                        .opacity(value > 0 ? 1 : 0.3)
                    Text(index < labels.count ? labels[index] : "")
                        .font(Stil.text(.caption2))
                        .foregroundStyle(Stil.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 84, alignment: .bottom)
        .accessibilityElement()
        .accessibilityLabel(T("a11y.week", minutes.reduce(0, +)))
    }
}

/// Tagebuch: Einheiten (mit Lehrer-Notizen) und Fortschritt.
struct DiaryView: View {
    @Environment(PieceStore.self) private var store
    @State private var page = "entries"
    @State private var showEntry = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(T("diary.title"))
                    Picker(T("diary.title"), selection: $page) {
                        Text(T("diary.entries")).tag("entries")
                        Text(T("diary.progress")).tag("progress")
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 12)
                    DeskEdge().padding(.top, 12)
                    if page == "entries" {
                        entries
                    } else {
                        ProgressScreen()
                    }
                }
                .pultMargins()
                .padding(.vertical, 12)
            }
            .pultBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showEntry) { EntrySheet() }
            .onAppear {
                if UserDefaults.standard.string(forKey: "shotDiary") == "progress" { page = "progress" }
            }
        }
    }

    private struct DayGroup: Identifiable {
        let day: Date
        let items: [PracticeSession]
        var id: Date { day }
    }

    private var groups: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.sessions) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { day in
            DayGroup(day: day, items: (grouped[day] ?? []).sorted { $0.date > $1.date })
        }
    }

    private var entries: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                showEntry = true
            } label: {
                Label(T("diary.add"), systemImage: "plus")
            }
            .buttonStyle(.pultSecondary)
            .padding(.top, 16)

            if store.sessions.isEmpty {
                Text(T("diary.empty"))
                    .font(Stil.text(.body))
                    .foregroundStyle(Stil.muted)
                    .padding(.top, 20)
            }
            ForEach(groups) { group in
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        PultLabel(group.day.local(.dateTime.weekday(.wide).day().month(.wide)))
                        let minutes = group.items.filter { !$0.isTeacherNote }.reduce(0) { $0 + $1.minutes }
                        if minutes > 0 {
                            Text(T("diary.minutes", minutes))
                                .font(Stil.label)
                                .foregroundStyle(Stil.muted)
                                .fixedSize()
                        }
                    }
                    .padding(.top, 22)
                    .padding(.bottom, 4)
                    ForEach(group.items) { session in
                        SessionRow(session: session)
                            .contextMenu {
                                Button(T("diary.delete"), role: .destructive) { store.deleteSession(session.id) }
                            }
                        Hairline()
                    }
                }
            }
        }
    }
}

private struct SessionRow: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if session.isTeacherNote {
                Text(T("diary.teacher"))
                    .font(Stil.label)
                    .textCase(.uppercase)
                    .foregroundStyle(Stil.accent)
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("diary.row.minutes", session.minutes))
                        .font(Stil.figure(.body))
                        .foregroundStyle(Stil.ink)
                    if session.bpm > 0 {
                        Text("♩ \(session.bpm)")
                            .font(Stil.figure(.body))
                            .foregroundStyle(Stil.muted)
                    }
                    Spacer()
                    Text(session.date.local(date: .omitted, time: .shortened))
                        .font(Stil.text(.footnote))
                        .foregroundStyle(Stil.muted)
                }
            }
            Text(session.sectionLabel.isEmpty ? session.pieceTitle : "\(session.pieceTitle) – \(session.sectionLabel)")
                .font(Stil.text(.subheadline))
                .foregroundStyle(Stil.muted)
            if !session.note.isEmpty {
                Text(session.note)
                    .font(session.isTeacherNote ? Stil.title(.body) : Stil.text(.body))
                    .italic(session.isTeacherNote)
                    .foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

/// Eintrag von Hand: Übe-Einheit (Minuten, Tempo) oder Notiz vom Lehrer.
struct EntrySheet: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var isTeacher = true
    @State private var pieceID: UUID?
    @State private var minutes = 20
    @State private var bpm = 0
    @State private var note = ""
    @State private var date = CoreClock.now

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("entry.kind"), selection: $isTeacher) {
                    Text(T("entry.teacher")).tag(true)
                    Text(T("entry.practice")).tag(false)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Stil.paper)

                Picker(T("entry.piece"), selection: $pieceID) {
                    Text(T("entry.piece.none")).tag(UUID?.none)
                    ForEach(store.pieces) { piece in
                        Text(piece.displayTitle).tag(UUID?.some(piece.id))
                    }
                }
                DatePicker(T("entry.date"), selection: $date, in: ...CoreClock.now)
                if !isTeacher {
                    Stepper(T("entry.minutes", minutes), value: $minutes, in: 1...240, step: 5)
                    Stepper(bpm == 0 ? T("entry.bpm.none") : T("entry.bpm", bpm), value: $bpm, in: 0...240, step: 2)
                }
                Section {
                    TextField(isTeacher ? T("entry.note.teacher") : T("entry.note"), text: $note, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Stil.paper)
            .navigationTitle(T("entry.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(isTeacher && note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { pieceID = pieceID ?? store.todayPiece?.id }
        }
    }

    private func save() {
        let piece = store.piece(pieceID)
        store.addSession(PracticeSession(
            date: date, minutes: isTeacher ? 0 : minutes, pieceID: piece?.id, pieceTitle: piece?.displayTitle ?? "",
            sectionID: nil, sectionLabel: "", bpm: isTeacher ? 0 : bpm,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines), isTeacherNote: isTeacher
        ))
        dismiss()
    }
}

/// Fortschritt: Woche, Serie, je Stück der Stand, Fahrplan bis zum Auftritt.
struct ProgressScreen: View {
    @Environment(PieceStore.self) private var store

    var body: some View {
        let week = DiaryMath.week(store.sessions, now: CoreClock.now)
        let streak = DiaryMath.streak(store.sessions, now: CoreClock.now)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                PultLabel(T("progress.week"))
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(week.minutes)")
                        .font(Stil.figure(.largeTitle))
                        .foregroundStyle(Stil.ink)
                    Text(T("progress.minutes"))
                        .font(Stil.text(.subheadline))
                        .foregroundStyle(Stil.muted)
                    Spacer()
                    if streak > 1 {
                        Text(T("progress.streak", streak))
                            .font(Stil.text(.subheadline, weight: .semibold))
                            .foregroundStyle(Stil.accent)
                    }
                }
                WeekBars(minutes: week.perDay, labels: week.labels)
            }
            .padding(.top, 20)

            ForEach(store.pieces) { piece in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(piece.displayTitle)
                            .font(Stil.title(.title3))
                            .foregroundStyle(Stil.ink)
                        Spacer()
                        Text("\(Int((piece.progress * 100).rounded())) %")
                            .font(Stil.figure(.title3))
                            .foregroundStyle(Stil.ink)
                    }
                    ThinBar(value: piece.progress)
                    StaffStrip(sections: piece.sections, selected: nil, height: 30, showsBarNumbers: false)
                    Text(SectionCounts.text(piece))
                        .font(Stil.text(.footnote))
                        .foregroundStyle(Stil.muted)
                    if piece.performanceDate != nil {
                        PlanBlock(piece: piece)
                            .padding(.top, 8)
                    }
                    Hairline().padding(.top, 8)
                }
                .padding(.top, Stil.gap)
            }
        }
    }
}
