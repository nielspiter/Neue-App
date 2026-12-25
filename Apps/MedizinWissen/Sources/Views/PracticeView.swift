import SwiftUI
import SwiftData
import PhotoCore

/// „Üben“: ohne Uhr mit selbst gewählter Auswahl (Lösung sofort) oder auf Zeit (Lösungen erst am Ende).
struct PracticeView: View {
    let onScan: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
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
                    Text(T("practice.sub")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    preview
                    builder.padding(.top, 18)
                    timed.padding(.top, 36)
                }
                if !exams.isEmpty { history.padding(.top, 36) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 28)
        }
        .topCover()
        .bogenHintergrund()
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
            if exam == nil, examPool.count >= ExamMode.minimumQuestions { exam = LearnSession(cards: Array(examPool.prefix(5))) }
        }
        // Ein gelöschtes Skript oder ein leeres Fach darf nicht ausgewählt bleiben.
        .onChange(of: decks.map(\.id)) { _, ids in
            if let id = filter.deckID, !ids.contains(id) { filter.deckID = nil }
            if !subjects.contains(filter.subject) { filter.subject = "" }
            if !subjects.contains(examSubject) { examSubject = "" }
        }
    }

    /// Die Seite, mit der die Runde beginnt.
    @ViewBuilder private var preview: some View {
        if !typeSize.isAccessibilitySize, let card = sessionCards.first(where: { $0.page != nil && $0.place != nil }),
           let page = card.page, let place = card.place, let deck = card.deck {
            PageWindow(page: page, marks: practiceMarks(deck, card.sourcePhoto), place: place, target: 180)
                .pageEdges()
                .padding(.horizontal, -Palette.margin)
                .padding(.top, 14)
                .accessibilityHidden(true)
        }
    }

    /// Verdeckt ist, was in dieser Runde drankommt.
    private func practiceMarks(_ deck: Deck, _ page: Int) -> [PageMark] {
        let ids = Set(sessionCards.map(\.id))
        return Spot.group(deck.cards.filter { $0.sourcePhoto == page && $0.fromMaterial && !$0.isOwn }).map { spot in
            let isIn = spot.cards.contains { ids.contains($0.id) }
            return PageMark(id: spot.id, rects: spot.place.answer, look: isIn ? .covered(lifted: false) : .known)
        }
    }

    // MARK: Auf Zeit

    private var timed: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("exam.title")).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(T("exam.body")).font(.subheadline).foregroundStyle(Palette.muted)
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
                Button(T("exam.start")) { start(size) }
                    .buttonStyle(.pill)
                    .padding(.top, 14)
                if !core.purchases.hasAccess {
                    Text(freeUsed ? T("exam.premium") : T("exam.free")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 6)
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

    /// Erst der Knopf, darunter die Auswahl in einer Zeile.
    private var builder: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(picked.isEmpty ? T("practice.none") : TN("practice.start", sessionCards.count)) {
                session = LearnSession(cards: sessionCards.shuffled())
            }
            .buttonStyle(.ink)
            .disabled(picked.isEmpty)
            if typeSize.isAccessibilitySize { filterList } else { filterLine }
            Text(picked.count > sessionCards.count ? T("practice.capped", picked.count, goal) : T("practice.footer"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Rollt zur Seite, wenn eine lange Auswahl nicht in die Zeile passt.
    private var filterLine: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                FilterChip(title: T("practice.subject"), value: filter.subject.isEmpty ? nil : Subjects.title(filter.subject)) { subjectPicker }
                FilterChip(title: T("practice.deck"), value: decks.first { $0.id == filter.deckID }?.title) { deckPicker }
                FilterChip(title: T("practice.state"), value: filter.state == .all ? nil : name(filter.state)) { statePicker }
                FilterChip(title: T("practice.kind"), value: filter.kind == .all ? nil : name(filter.kind)) { kindPicker }
            }
            .padding(.horizontal, Palette.margin)
        }
        .padding(.horizontal, -Palette.margin)
    }

    /// Größte Schrift: untereinander, damit jede Auswahl ganz lesbar ist.
    private var filterList: some View {
        VStack(alignment: .leading, spacing: 4) {
            ValueRow(title: T("practice.subject")) { subjectPicker.tint(Palette.muted) }
            ValueRow(title: T("practice.deck")) { deckPicker.tint(Palette.muted) }
            ValueRow(title: T("practice.state")) { statePicker.tint(Palette.muted) }
            ValueRow(title: T("practice.kind")) { kindPicker.tint(Palette.muted) }
        }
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

/// Eine Auswahl der Runde als kleiner Knopf: nennt den Filter, nach der Wahl den gewählten Wert mit kräftiger Linie.
private struct FilterChip<Options: View>: View {
    let title: String
    let value: String?
    @ViewBuilder let options: () -> Options

    /// Lange Skriptnamen kürzen, damit die anderen Filter in Reichweite bleiben.
    private var short: String {
        let text = value ?? title
        return text.count > 24 ? String(text.prefix(23)) + "…" : text
    }

    var body: some View {
        Menu {
            options().pickerStyle(.inline)
        } label: {
            HStack(spacing: 5) {
                Text(short)
                Image(systemName: "chevron.down").font(.caption2.weight(.semibold))
            }
            .font(.subheadline.weight(value == nil ? .regular : .semibold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Palette.card, in: Capsule())
            .overlay(Capsule().stroke(value == nil ? Palette.line : Palette.ink, lineWidth: value == nil ? 1 : 1.5))
            .contentShape(Capsule())
        }
        .accessibilityLabel(title)
        .accessibilityValue(value ?? "")
    }
}
