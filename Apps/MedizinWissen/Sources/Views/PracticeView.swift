import SwiftUI
import SwiftData
import PhotoCore

/// „Üben“: Prüfung auf Zeit und selbst zusammengestellte Runden.
struct PracticeView: View {
    let onScan: () -> Void
    @Environment(CoreServices.self) private var core
    @Query private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query(sort: \ExamRecord.date, order: .reverse) private var exams: [ExamRecord]
    @AppStorage(StudyPlan.minutesKey) private var goal = 20
    @AppStorage(ExamMode.freeUsedKey) private var freeUsed = false
    @State private var filter = PracticeFilter()
    @State private var examSubject = ""
    @State private var examSize = 10
    @State private var session: LearnSession?
    @State private var exam: LearnSession?

    private var subjects: [String] { Array(Set(decks.map(\.subject))).sorted { Subjects.title($0) < Subjects.title($1) } }
    private var examPool: [StudyCard] { ExamMode.questions(cards, subject: examSubject) }
    private var sizes: [Int] { ExamMode.availableSizes(examPool.count) }
    /// Gewählte Größe, sonst die größte, für die genug Fragen da sind.
    private var size: Int? { sizes.contains(examSize) ? examSize : sizes.last }
    private var picked: [StudyCard] { filter.pick(from: cards) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    examPanel
                    if cards.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("practice.empty")).foregroundStyle(Palette.muted)
                            Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                            SampleButton()
                        }
                        .bogenFeld()
                    } else {
                        builder
                    }
                    if !exams.isEmpty { history }
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            .bogenHintergrund()
            .navigationTitle(T("tab.practice"))
        }
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
        .fullScreenCover(item: $exam) { session in
            ExamView(cards: session.cards, subject: examSubject, onClose: { exam = nil })
        }
        .task {
            // Nur für Bildschirmfotos (`-shotExam run|result`).
            guard UserDefaults.standard.string(forKey: "shotExam") != nil else { return }
            try? await Task.sleep(for: .seconds(1))
            if exam == nil { exam = LearnSession(cards: Array(examPool.prefix(5))) }
        }
        // Ein gelöschter Stapel oder ein leeres Fach darf nicht ausgewählt bleiben.
        .onChange(of: decks.map(\.id)) { _, ids in
            if let id = filter.deckID, !ids.contains(id) { filter.deckID = nil }
            if !subjects.contains(filter.subject) { filter.subject = "" }
            if !subjects.contains(examSubject) { examSubject = "" }
        }
    }

    // MARK: Prüfung auf Zeit

    private var examPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("exam.title")).font(.title2.weight(.semibold))
            Text(T("exam.body")).font(.subheadline).opacity(0.85)
            if let size {
                VStack(alignment: .leading, spacing: 4) {
                    if subjects.count > 1 {
                        panelRow(T("practice.subject")) {
                            Picker(T("practice.subject"), selection: $examSubject) { subjectOptions }
                        }
                    }
                    panelRow(T("exam.count")) {
                        Picker(T("exam.count"), selection: Binding(get: { size }, set: { examSize = $0 })) {
                            ForEach(sizes, id: \.self) { Text("\($0)").tag($0) }
                        }
                    }
                    panelRow(T("exam.time")) {
                        Text(T("minutes.value", (ExamMode.seconds(for: size) + 59) / 60)).font(.body.weight(.semibold))
                    }
                }
                Button { start(size) } label: {
                    Text(T("exam.start"))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 20)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Palette.onInk, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                if !core.purchases.hasAccess {
                    Text(freeUsed ? T("exam.premium") : T("exam.free")).font(.footnote).opacity(0.85)
                }
            } else {
                Text(T("exam.tooFew", ExamMode.minimumQuestions, examPool.count)).font(.subheadline.weight(.medium))
            }
        }
        .foregroundStyle(Palette.onInk)
        .tint(Palette.onInk)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.ink, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }

    private func panelRow<Value: View>(_ title: String, @ViewBuilder value: () -> Value) -> some View {
        let content = value()
        return PairRow { Text(title) } trailing: { content }
            .frame(minHeight: 44)
    }

    @ViewBuilder private var subjectOptions: some View {
        Text(T("practice.subject.all")).tag("")
        ForEach(subjects, id: \.self) { Text(Subjects.title($0)).tag($0) }
    }

    private func start(_ size: Int) {
        guard core.purchases.hasAccess || !freeUsed else {
            core.isPaywallPresented = true
            return
        }
        exam = LearnSession(cards: Array(examPool.shuffled().prefix(size)))
    }

    // MARK: Eigene Runde

    private var builder: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("practice.title")).font(.headline).foregroundStyle(Palette.ink)
            VStack(spacing: 0) {
                row(T("practice.subject")) {
                    Picker(T("practice.subject"), selection: Binding(
                        get: { filter.subject },
                        set: { filter.subject = $0; filter.deckID = nil }
                    )) { subjectOptions }
                }
                line
                row(T("practice.deck")) {
                    Picker(T("practice.deck"), selection: $filter.deckID) {
                        Text(T("practice.deck.all")).tag(UUID?.none)
                        ForEach(decks.filter { filter.subject.isEmpty || $0.subject == filter.subject }) { deck in
                            Text(deck.title).tag(UUID?.some(deck.id))
                        }
                    }
                }
                line
                row(T("practice.state")) {
                    Picker(T("practice.state"), selection: $filter.state) {
                        ForEach(PracticeFilter.State.allCases) { Text(name($0)).tag($0) }
                    }
                }
                line
                row(T("practice.kind")) {
                    Picker(T("practice.kind"), selection: $filter.kind) {
                        ForEach(PracticeFilter.Kind.allCases) { Text(name($0)).tag($0) }
                    }
                }
            }
            .bogenFeld(padding: 0)
            Button(picked.isEmpty ? T("practice.none") : TN("practice.start", sessionCards.count)) {
                session = LearnSession(cards: sessionCards.shuffled())
            }
            .buttonStyle(.ink)
            .disabled(picked.isEmpty)
            if picked.count > sessionCards.count {
                Text(T("practice.capped", picked.count, goal)).font(.footnote).foregroundStyle(Palette.muted)
            }
            Text(T("practice.footer")).font(.footnote).foregroundStyle(Palette.muted)
        }
    }

    /// Zuerst Fälliges, dann der Rest; nicht mehr, als ins Tagesziel passt.
    private var sessionCards: [StudyCard] {
        Repetition.session(picked.sorted { $0.due < $1.due }, minutes: goal)
    }

    private var line: some View { Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 16) }

    private func row<Value: View>(_ title: String, @ViewBuilder value: () -> Value) -> some View {
        let content = value()
        return PairRow { Text(title).foregroundStyle(Palette.ink) } trailing: { content }
            .padding(.leading, 16)
            .padding(.trailing, 6)
            .padding(.vertical, 4)
            .frame(minHeight: 48)
    }

    private func name(_ state: PracticeFilter.State) -> String {
        switch state {
        case .all: return T("practice.state.all")
        case .due: return T("practice.state.due")
        case .fresh: return T("practice.state.fresh")
        case .wrong: return T("practice.state.wrong")
        case .check: return T("practice.state.check")
        }
    }

    private func name(_ kind: PracticeFilter.Kind) -> String {
        switch kind {
        case .all: return T("practice.kind.all")
        case .cards: return T("result.cards")
        case .questions: return T("result.questions")
        }
    }

    // MARK: Verlauf

    private var history: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("exam.history")).font(.headline).foregroundStyle(Palette.ink)
            VStack(spacing: 0) {
                ForEach(exams.prefix(10)) { record in
                    PairRow {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(record.date.local(date: .abbreviated, time: .omitted)).foregroundStyle(Palette.ink)
                            Text(record.subject.isEmpty ? T("practice.subject.all") : Subjects.title(record.subject))
                                .font(.footnote).foregroundStyle(Palette.muted)
                        }
                    } trailing: {
                        Text(T("exam.score", record.correct, record.total))
                            .font(.body.weight(.semibold).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                    }
                    .padding(14)
                    if record.id != exams.prefix(10).last?.id { line }
                }
            }
            .bogenFeld(padding: 0)
        }
    }
}
