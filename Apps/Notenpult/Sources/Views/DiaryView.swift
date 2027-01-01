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

    static func week(_ sessions: [PracticeSession], now: Date, calendar: Calendar = TextLanguage.calendar) -> Week {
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

    static func minutes(_ sessions: [PracticeSession], on day: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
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
    static func days(_ sessions: [PracticeSession], calendar: Calendar = TextLanguage.calendar) -> [Day] {
        let grouped = Dictionary(grouping: sessions) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { day in Day(day: day, items: (grouped[day] ?? []).sorted { $0.date > $1.date }) }
    }
}

/// Minuten der letzten sieben Tage; der Buchstabe von heute ist blau.
struct WeekBars: View {
    let week: DiaryMath.Week

    var body: some View {
        let peak = max(week.perDay.max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(week.perDay.enumerated()), id: \.offset) { index, value in
                let today = index == week.perDay.count - 1
                VStack(spacing: 5) {
                    Capsule().fill(value == 0 ? Stil.staff : Stil.ink)
                        .frame(width: 12, height: value == 0 ? 12 : 12 + 72 * CGFloat(value) / CGFloat(peak))
                    Text(index < week.labels.count ? week.labels[index] : "").stil(.footnote, today ? .medium : .regular, today ? Stil.accent : Stil.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 107, alignment: .bottom)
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
    @Environment(\.dynamicTypeSize) private var typeSize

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
                HStack(spacing: 8) {
                    PultTitle(T("diary.title")).padding(.top, 5)
                    Spacer(minLength: 0)
                    if !typeSize.isAccessibilitySize { newEntry }
                }
                .frame(minHeight: 44)
                if typeSize.isAccessibilitySize { newEntry }
                week.padding(.top, 16)
                entries
            }
            .pultMargins()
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
        .onAppear {
            // Nur für Bildschirmfotos.
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "entry": sheet = .new
            case "teacher": sheet = store.sessions.first { $0.isTeacherNote }.map { Entry.edit($0) }
            #if DEBUG
            case "undo":
                // Erst nach dem Wechsel des Reiters: Der beendet das Angebot.
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { if let id = store.sessions.first?.id { store.deleteSession(id) } }
            #endif
            default: break
            }
        }
    }

    private var newEntry: some View {
        Button(T("entry.title")) { sheet = .new }
            .buttonStyle(PultLinkStyle(weight: .medium))
            .lineLimit(1)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityIdentifier("addEntry")
    }

    private var week: some View {
        let week = DiaryMath.week(store.sessions, now: store.today)
        let streak = DiaryMath.streak(store.sessions, now: store.today)
        return VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(week.minutes)").font(Stil.figure(72)).tracking(-1.4).foregroundStyle(Stil.ink)
                .lineLimit(1)
                .fixedSize()
                .padding(.leading, -3)
                .frame(height: 68)
            Text(T("diary.week")).stil(.body, .regular, Stil.muted)
            WeekBars(week: week).padding(.top, 20)
            if week.minutes > 0 {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("diary.goal", week.reached(goal), goal)).stil(.subheadline, .regular, Stil.muted)
                    if streak > 1 { Text(T("progress.streak", streak)).stil(.subheadline, .regular, Stil.muted) }
                }
                .padding(.top, 12)
            }
        }
    }

    @ViewBuilder
    private var entries: some View {
        if store.sessions.isEmpty {
            Text(T("diary.empty")).stil(.body, .regular, Stil.muted).padding(.top, 28)
        }
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(DiaryMath.days(store.sessions)) { group in
                Text(Self.dayTitle(group.day)).stil(.subheadline, .medium)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 26)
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

extension DiaryView {
    /// „Mi. 23. Dez.“, ohne das Komma der Apple-Schreibweise.
    static func dayTitle(_ day: Date) -> String {
        day.local(.dateTime.weekday(.abbreviated).day().month(.abbreviated)).replacingOccurrences(of: ",", with: "")
    }
}

/// Oben, was geübt wurde, darunter Stück und Tempo.
private struct SessionRow: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                SectionName(title)
                Spacer(minLength: 0)
                if !session.isTeacherNote {
                    Text(T("diary.minutes", session.minutes)).stil().lineLimit(1).fixedSize()
                }
            }
            if !detail.isEmpty { Text(detail).stil(.subheadline, .regular, Stil.muted).padding(.top, 2) }
            if !session.note.isEmpty { Text(session.note).stil(.subheadline).padding(.top, 6) }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        if session.isTeacherNote { return T("diary.teacher") }
        if !session.sectionLabel.isEmpty { return session.sectionLabel }
        return session.pieceTitle.isEmpty ? T("entry.practice") : session.pieceTitle
    }

    private var detail: String {
        var parts = [session.isTeacherNote || !session.sectionLabel.isEmpty ? session.pieceTitle : ""]
        if session.isTeacherNote { parts.append(session.sectionLabel) }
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
    @State private var isSaved = false
    /// So stand es beim Öffnen: Daran misst sich, ob etwas zu verlieren ist.
    @State private var startPiece: UUID?
    @State private var startedAt: Date

    init(session: PracticeSession?) {
        self.session = session
        let start = session?.date ?? CoreClock.now
        _startedAt = State(initialValue: start)
        _isTeacher = State(initialValue: session?.isTeacherNote ?? false)
        _pieceID = State(initialValue: session?.pieceID)
        _startPiece = State(initialValue: session?.pieceID)
        _minutes = State(initialValue: max(session?.minutes ?? 20, 1))
        _bpm = State(initialValue: session?.bpm ?? 0)
        _note = State(initialValue: session?.note ?? "")
        _date = State(initialValue: start)
    }

    private var canSave: Bool { !isTeacher || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private var hasChanges: Bool {
        let isSame = note == (session?.note ?? "") && isTeacher == (session?.isTeacherNote ?? false) && pieceID == startPiece
        return !isSame || minutes != max(session?.minutes ?? 20, 1) || bpm != (session?.bpm ?? 0) || date != startedAt
    }

    var body: some View {
        PultSheet(action: T("common.save"), enabled: canSave, hasChanges: hasChanges, onClose: { dismiss() }, onAction: save) {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(T(session == nil ? "entry.title" : "entry.edit")).padding(.bottom, 16)
                WordChoice(options: [(value: false, title: T("entry.practice")), (value: true, title: T("entry.teacher"))], selection: $isTeacher)
                    .padding(.bottom, 8)
                Menu {
                    Button(T("entry.piece.none")) { pieceID = nil }
                    ForEach(store.pieces) { piece in Button(piece.displayTitle) { pieceID = piece.id } }
                } label: { ChoiceRow(title: T("entry.piece"), value: store.piece(pieceID)?.headline ?? oldTitle ?? T("entry.piece.none")) }
                Hairline()
                DateRow(title: T("entry.date"), value: dateText) { DatePicker(T("entry.date"), selection: $date, in: ...max(CoreClock.now, date)) }
                if !isTeacher {
                    Hairline()
                    StepRow(title: T("progress.minutes"), value: "\(minutes)") { minutes = Self.minutes(minutes, step: $0) }
                    Hairline()
                    StepRow(title: T("result.tempo"), value: bpm == 0 ? "–" : "\(bpm)") { step in
                        bpm = bpm == 0 ? (step > 0 ? 60 : 0) : (bpm + step * 2 < 30 ? 0 : min(bpm + step * 2, 240))
                    }
                }
                PultField(title: T(isTeacher ? "entry.note.teacher" : "entry.note"), text: $note, lines: 1...8, height: isTeacher ? 120 : 96).padding(.top, 16)
                if let session {
                    Button(T("diary.delete")) {
                        store.deleteSession(session.id)
                        dismiss()
                    }
                    .buttonStyle(PultLinkStyle(color: Stil.muted))
                    .padding(.top, 12)
                    .accessibilityIdentifier("deleteEntry")
                }
            }
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            guard session == nil else { return }
            pieceID = store.todayPiece?.id
            startPiece = pieceID
        }
    }

    /// Nächste volle fünf Minuten in dieser Richtung: von 23 auf 20 oder 25.
    nonisolated static func minutes(_ value: Int, step: Int) -> Int {
        let base = step < 0 ? (value + 4) / 5 : value / 5
        return min(max((base + step) * 5, 5), 600)
    }

    /// „24. Dez., 19:24“; das Jahr steht nur dabei, wenn es ein anderes ist.
    private var dateText: String {
        let style = Date.FormatStyle.dateTime.day().month(.abbreviated).hour().minute()
        return date.local(TextLanguage.calendar.isDate(date, equalTo: CoreClock.now, toGranularity: .year) ? style : style.year())
    }

    /// Titel eines inzwischen gelöschten Stücks: bleibt im Eintrag stehen, solange kein anderes gewählt wird.
    private var oldTitle: String? {
        guard let session, session.pieceID != nil, session.pieceID == pieceID, !session.pieceTitle.isEmpty else { return nil }
        return session.pieceTitle
    }

    private func save() {
        // Zweimal schnell getippt: Es bleibt ein Eintrag.
        guard !isSaved else { return }
        isSaved = true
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
