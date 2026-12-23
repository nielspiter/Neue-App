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

        /// Tage, an denen das eigene Minutenziel erreicht war.
        func reached(_ goal: Int) -> Int { perDay.filter { $0 > 0 && $0 >= goal }.count }
    }

    static func week(_ sessions: [PracticeSession], now: Date, calendar: Calendar = .current) -> Week {
        let today = calendar.startOfDay(for: now)
        var perDay: [Int] = []
        var labels: [String] = []
        for offset in stride(from: -6, through: 0, by: 1) {
            let day = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            perDay.append(minutes(sessions, on: day, calendar: calendar))
            labels.append(day.local(.dateTime.weekday(.narrow)))
        }
        return Week(perDay: perDay, labels: labels)
    }

    static func minutes(_ sessions: [PracticeSession], on day: Date, calendar: Calendar = .current) -> Int {
        sessions.filter { !$0.isTeacherNote && calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.minutes }
    }

    /// Übetage in Folge (Kern `Streaks`).
    static func streak(_ sessions: [PracticeSession], now: Date) -> Int {
        Streaks.compute(dates: sessions.filter { !$0.isTeacherNote && $0.minutes > 0 }.map(\.date), now: now).current
    }

    struct Day: Identifiable, Equatable {
        let day: Date
        let items: [PracticeSession]
        var id: Date { day }
    }

    /// Einträge nach Tagen, der neueste zuerst.
    static func days(_ sessions: [PracticeSession], calendar: Calendar = .current) -> [Day] {
        let grouped = Dictionary(grouping: sessions) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { day in Day(day: day, items: (grouped[day] ?? []).sorted { $0.date > $1.date }) }
    }
}

/// Minuten der letzten sieben Tage; heute blau.
struct WeekBars: View {
    let week: DiaryMath.Week

    var body: some View {
        let peak = max(week.perDay.max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(week.perDay.enumerated()), id: \.offset) { index, value in
                let today = index == week.perDay.count - 1
                VStack(spacing: 8) {
                    Capsule().fill(value == 0 ? Stil.staff : today ? Stil.accent : Stil.ink)
                        .frame(width: 12, height: value == 0 ? 12 : 12 + 68 * CGFloat(value) / CGFloat(peak))
                    Text(index < week.labels.count ? week.labels[index] : "").font(Stil.text(.caption)).foregroundStyle(today ? Stil.accent : Stil.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 108, alignment: .bottom)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.week", week.minutes))
    }
}

/// Tagebuch: die Woche als große Zahl, darunter jeder Tag mit seinen Einträgen. Antippen ändert einen Eintrag.
struct DiaryView: View {
    @Environment(PieceStore.self) private var store
    @AppStorage(AppRecipe.minutesKey) private var goal = 20
    @State private var sheet: Entry?

    private enum Entry: Identifiable {
        case new
        case edit(PracticeSession)
        var id: String {
            switch self {
            case .new: return "new"
            case .edit(let session): return session.id.uuidString
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    PultTitle(T("diary.title"))
                    Spacer(minLength: 8)
                    RoundButton(symbol: "plus", label: T("diary.add")) { sheet = .new }.accessibilityIdentifier("addEntry")
                }
                week.padding(.top, 14)
                entries.padding(.top, 20)
            }
            .pultMargins()
            .padding(.top, 16)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .pultBackground()
        .sheet(item: $sheet) { entry in
            switch entry {
            case .new: EntrySheet(session: nil)
            case .edit(let session): EntrySheet(session: session)
            }
        }
        .onAppear { if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { sheet = .new } }
    }

    private var week: some View {
        let week = DiaryMath.week(store.sessions, now: store.today)
        let streak = DiaryMath.streak(store.sessions, now: store.today)
        return VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(week.minutes)").font(Stil.figure(size: 72)).foregroundStyle(Stil.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.vertical, -6)
            Text(T("diary.week")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
            WeekBars(week: week).padding(.top, 22)
            if week.minutes > 0 {
                Text([T("diary.goal", week.reached(goal), goal), streak > 1 ? T("progress.streak", streak) : ""].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
        }
    }

    @ViewBuilder
    private var entries: some View {
        if store.sessions.isEmpty {
            Text(T("diary.empty")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(DiaryMath.days(store.sessions)) { group in
                PultLabel(group.day.local(.dateTime.weekday(.wide).day().month(.wide)))
                    .padding(.top, 20)
                    .padding(.bottom, 2)
                ForEach(group.items) { session in
                    Button { sheet = .edit(session) } label: { SessionRow(session: session) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("entry")
                    Hairline()
                }
            }
        }
    }
}

private struct SessionRow: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).font(Stil.text(.body)).foregroundStyle(session.isTeacherNote ? Stil.accent : Stil.ink)
                Spacer(minLength: 8)
                if !session.isTeacherNote {
                    Text(T("diary.minutes", session.minutes)).font(Stil.text(.body)).monospacedDigit().foregroundStyle(Stil.ink).fixedSize()
                }
            }
            if !detail.isEmpty { Text(detail).font(Stil.text(.footnote)).foregroundStyle(Stil.muted) }
            if !session.note.isEmpty { Text(session.note).font(Stil.text(.subheadline)).foregroundStyle(Stil.ink).padding(.top, 2) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        if session.isTeacherNote { return T("diary.teacher") }
        return session.pieceTitle.isEmpty ? T("entry.practice") : session.pieceTitle
    }

    private var detail: String {
        var parts = [session.sectionLabel]
        if session.isTeacherNote { parts.insert(session.pieceTitle, at: 0) }
        if session.bpm > 0 { parts.append(T("diary.bpm", session.bpm)) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Eintrag anlegen, ändern oder löschen: Übe-Einheit oder Notiz aus dem Unterricht.
struct EntrySheet: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let session: PracticeSession?
    @State private var isTeacher: Bool
    @State private var pieceID: UUID?
    @State private var minutes: Int
    @State private var bpm: Int
    @State private var note: String
    @State private var date: Date
    @State private var loaded = false

    init(session: PracticeSession?) {
        self.session = session
        _isTeacher = State(initialValue: session?.isTeacherNote ?? false)
        _pieceID = State(initialValue: session?.pieceID)
        _minutes = State(initialValue: max(session?.minutes ?? 20, 1))
        _bpm = State(initialValue: session?.bpm ?? 0)
        _note = State(initialValue: session?.note ?? "")
        _date = State(initialValue: session?.date ?? CoreClock.now)
    }

    private var canSave: Bool { !isTeacher || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: T("common.save"), enabled: canSave, onClose: { dismiss() }, onAction: save)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PultTitle(T(session == nil ? "entry.title" : "entry.edit"), style: .title2).padding(.bottom, 16)
                    WordChoice(options: [(value: false, title: T("entry.practice")), (value: true, title: T("entry.teacher"))], selection: $isTeacher)
                        .padding(.bottom, 10)
                    Menu {
                        Button(T("entry.piece.none")) { pieceID = nil }
                        ForEach(store.pieces) { piece in Button(piece.displayTitle) { pieceID = piece.id } }
                    } label: { ChoiceRow(title: T("entry.piece"), value: store.piece(pieceID)?.displayTitle ?? oldTitle ?? T("entry.piece.none")) }
                    Hairline()
                    DatePicker(selection: $date, in: ...max(CoreClock.now, date)) { Text(T("entry.date")).font(Stil.text(.body)).foregroundStyle(Stil.ink) }
                        .tint(Stil.accentFill)
                        .frame(minHeight: 58)
                    if !isTeacher {
                        Hairline()
                        StepRow(title: T("progress.minutes"), value: "\(minutes)") { minutes = min(max((minutes / 5 + $0) * 5, 5), 600) }
                        Hairline()
                        StepRow(title: T("result.tempo"), value: bpm == 0 ? "–" : "\(bpm)") { step in
                            bpm = bpm == 0 ? (step > 0 ? 60 : 0) : (bpm + step * 2 < 30 ? 0 : min(bpm + step * 2, 240))
                        }
                    }
                    PultField(title: T(isTeacher ? "entry.note.teacher" : "entry.note"), text: $note, lines: 3...8).padding(.top, 16)
                    if let session {
                        Button(T("diary.delete")) {
                            store.deleteSession(session.id)
                            dismiss()
                        }
                        .buttonStyle(PultLinkStyle(color: Stil.muted))
                        .padding(.top, 18)
                        .accessibilityIdentifier("deleteEntry")
                    }
                }
                .pultMargins()
                .padding(.top, 6)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .pultBackground()
        .onAppear {
            guard !loaded else { return }
            loaded = true
            if session == nil { pieceID = store.todayPiece?.id }
        }
    }

    /// Titel eines inzwischen gelöschten Stücks: bleibt im Eintrag stehen, solange kein anderes gewählt wird.
    private var oldTitle: String? {
        guard let session, session.pieceID != nil, session.pieceID == pieceID, !session.pieceTitle.isEmpty else { return nil }
        return session.pieceTitle
    }

    private func save() {
        let piece = store.piece(pieceID)
        let samePiece = session?.pieceID == pieceID
        let result = PracticeSession(
            id: session?.id ?? UUID(), date: date, minutes: isTeacher ? 0 : minutes, pieceID: pieceID,
            pieceTitle: piece?.displayTitle ?? oldTitle ?? "", sectionID: samePiece ? session?.sectionID : nil,
            sectionLabel: samePiece ? session?.sectionLabel ?? "" : "", bpm: isTeacher ? 0 : bpm,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines), isTeacherNote: isTeacher
        )
        if session == nil { store.addSession(result) } else { store.updateSession(result) }
        dismiss()
    }
}
