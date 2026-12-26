import SwiftUI
import SwiftData
import PhotoCore

/// „Üben“: oben „Frei“ (Lösung sofort) oder „Auf Zeit“ (Lösungen erst am Ende), darunter ein fertiger Vorschlag oder die Auswahl für die Prüfung, unten ein Knopf.
struct PracticeView: View {
    let onScan: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query(sort: \ExamRecord.date, order: .reverse) private var exams: [ExamRecord]
    @AppStorage(StudyPlan.minutesKey) private var goal = 20
    @AppStorage(ExamMode.freeUsedKey) private var freeUsed = false
    /// Für Bildschirmfotos: `-shotPractice timed` beginnt mit „Auf Zeit“.
    @State private var isTimed = UserDefaults.standard.string(forKey: "shotPractice") == "timed"
    @State private var filter = PracticeFilter()
    /// Auswahl offen; für Bildschirmfotos: `-shotPractice filter`.
    @State private var isChoosing = false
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
        Group {
            // Zu wenige Fallfragen für eine Prüfung: Hinweis statt Knopf.
            if cards.isEmpty || (isTimed && size == nil) { page } else { page.bottomArea { startButton } }
        }
        .topCover()
        .bogenHintergrund()
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
        .fullScreenCover(item: $exam) { session in
            ExamView(cards: session.cards, subject: examSubject, onClose: { exam = nil })
        }
        .sheet(isPresented: $isChoosing) { choices }
        .task {
            // Nur für Bildschirmfotos (`-shotPractice filter`, `-shotExam run|result`).
            if UserDefaults.standard.string(forKey: "shotPractice") == "filter" { isChoosing = true }
            guard UserDefaults.standard.string(forKey: "shotExam") != nil else { return }
            try? await Task.sleep(for: .seconds(1))
            if exam == nil, examPool.count >= ExamMode.minimumQuestions { exam = LearnSession(cards: Array(examPool.prefix(5))) }
        }
        // Ein gelöschtes Skript oder ein leeres Fach darf nicht ausgewählt bleiben.
        .onChange(of: decks.map(\.id)) { _, ids in
            if let id = filter.deckID, !ids.contains(id) { filter.deckID = nil }
            if !subjects.contains(filter.subject) { filter.subject = "" }
            if !subjects.contains(examSubject) { examSubject = "" }
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("tab.practice")).padding(.top, 12)
                if cards.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(T("practice.empty")).foregroundStyle(Palette.muted)
                        Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                        SampleButton()
                    }
                    .padding(.top, 10)
                } else {
                    Picker(T("tab.practice"), selection: $isTimed) {
                        Text(T("practice.mode.free")).tag(false)
                        Text(T("exam.title")).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(minHeight: 44)
                    .padding(.top, 8)
                    if isTimed { timed.padding(.top, 14) } else { free.padding(.top, 14) }
                }
                if !exams.isEmpty, isTimed || cards.isEmpty { history.padding(.top, 36) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 28)
        }
    }

    @ViewBuilder private var startButton: some View {
        if isTimed {
            Button(T("exam.start")) { if let size { start(size) } }.buttonStyle(.ink)
        } else {
            Button(picked.isEmpty ? T("practice.none") : TN("practice.start", sessionCards.count)) {
                session = LearnSession(cards: sessionCards.shuffled())
            }
            .buttonStyle(.ink)
            .disabled(picked.isEmpty)
        }
    }

    // MARK: Auf Zeit

    private var timed: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("exam.body")).foregroundStyle(Palette.muted)
            if let size {
                if subjects.count > 1 {
                    ValueRow(title: T("practice.subject")) {
                        Picker(T("practice.subject"), selection: $examSubject) { subjectOptions }.tint(Palette.muted)
                    }
                }
                ValueRow(title: T("exam.count")) {
                    Picker(T("exam.count"), selection: Binding(get: { size }, set: { examSize = $0 })) {
                        ForEach(sizes, id: \.self) { Text(T("exam.count.value", $0, (ExamMode.seconds(for: $0) + 59) / 60)).tag($0) }
                    }
                    .tint(Palette.muted)
                }
                if !core.purchases.hasAccess {
                    Text(freeUsed ? T("exam.premium") : T("exam.free")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 8)
                }
            } else {
                Text(T("exam.tooFew", ExamMode.minimumQuestions, examPool.count)).foregroundStyle(Palette.ink).padding(.top, 6)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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

    /// Ein fertiger Vorschlag: die Seiten, die drankommen, und was sie sind. Wer etwas anderes will, ändert die Auswahl.
    private var free: some View {
        let round = sessionCards
        let pages = Array(RoundPage.of(round).prefix(8))
        return VStack(alignment: .leading, spacing: 0) {
            if !typeSize.isAccessibilitySize, !pages.isEmpty { PageRow(pages: pages, height: 270).padding(.bottom, 20) }
            Text(choiceName).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(picked.count > round.count ? T("practice.capped", picked.count, goal) : T("practice.footer"))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            Button { isChoosing = true } label: {
                Text(T("practice.change")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 6)
        }
    }

    /// Die Auswahl in Worten, ohne Unnötiges: „Quer durch alle Skripte“ oder „Pharmakologie, Zuletzt falsch“.
    private var choiceName: String {
        var parts: [String] = []
        if let deck = decks.first(where: { $0.id == filter.deckID }) {
            parts.append(deck.title)
        } else if !filter.subject.isEmpty {
            parts.append(Subjects.title(filter.subject))
        }
        if filter.state != .all { parts.append(name(filter.state)) }
        if filter.kind != .all { parts.append(name(filter.kind)) }
        if parts.isEmpty { return decks.count == 1 ? decks[0].title : T("practice.mixed") }
        return parts.joined(separator: ", ")
    }

    private var choices: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ValueRow(title: T("practice.subject")) { subjectPicker.tint(Palette.muted) }
                    ValueRow(title: T("practice.deck")) { deckPicker.tint(Palette.muted) }
                    ValueRow(title: T("practice.state")) { statePicker.tint(Palette.muted) }
                    ValueRow(title: T("practice.kind")) { kindPicker.tint(Palette.muted) }
                    if picked.isEmpty { Text(T("practice.none")).foregroundStyle(Palette.muted).padding(.top, 14) }
                }
                .padding(.horizontal, Palette.margin)
            }
            .bogenHintergrund()
            .navigationTitle(T("practice.change"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { isChoosing = false } } }
        }
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium])
    }

    private var subjectPicker: some View {
        Picker(T("practice.subject"), selection: Binding(
            get: { filter.subject },
            set: { filter.subject = $0; filter.deckID = nil }
        )) { subjectOptions }
    }

    private var deckPicker: some View {
        Picker(T("practice.deck"), selection: $filter.deckID) {
            Text(T("practice.deck.all")).tag(UUID?.none)
            ForEach(decks.filter { filter.subject.isEmpty || $0.subject == filter.subject }) { deck in
                Text(deck.title).tag(UUID?.some(deck.id))
            }
        }
    }

    private var statePicker: some View {
        Picker(T("practice.state"), selection: $filter.state) {
            ForEach(PracticeFilter.State.allCases) { Text(name($0)).tag($0) }
        }
    }

    private var kindPicker: some View {
        Picker(T("practice.kind"), selection: $filter.kind) {
            ForEach(PracticeFilter.Kind.allCases) { Text(name($0)).tag($0) }
        }
    }

    /// Zuerst Fälliges, dann der Rest; nicht mehr, als ins Tagesziel passt.
    private var sessionCards: [StudyCard] {
        Repetition.session(picked.sorted { $0.due < $1.due }, minutes: goal)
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
        VStack(alignment: .leading, spacing: 4) {
            Text(T("exam.history")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            ForEach(exams.prefix(10)) { record in
                PairRow {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.date.local(date: .abbreviated, time: .omitted)).foregroundStyle(Palette.ink)
                        Text(record.subject.isEmpty ? T("practice.subject.all") : Subjects.title(record.subject))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                } trailing: {
                    Text(T("exam.score", record.correct, record.total))
                        .font(.body.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Palette.ink)
                }
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
