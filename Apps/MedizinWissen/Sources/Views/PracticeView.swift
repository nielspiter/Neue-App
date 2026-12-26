import SwiftUI
import SwiftData
import PhotoCore

/// „Üben“: oben „Frei“ (Lösung sofort) oder „Auf Zeit“ (Lösungen erst am Ende), darunter nur die passende Auswahl, unten ein Knopf.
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
    @State private var examSubject = ""
    @State private var examSize = 10
    @State private var session: LearnSession?
    @State private var exam: LearnSession?

    private var subjects: [String] { Array(Set(decks.map(\.subject))).sorted { Subjects.title($0) < Subjects.title($1) } }
    private var examPool: [StudyCard] { ExamMode.questions(cards, subject: examSubject) }
    private var sizes: [Int] { ExamMode.availableSizes(examPool.count) }
    /// Gewählte Größe, sonst die größte, für die genug Fragen da sind.
    private var size: Int? { sizes.contains(examSize) ? examSize : sizes.last }
    /// Schon eine Prüfung abgelegt: Dann ist die kostenlose verbraucht.
    private var isFreeTaken: Bool { freeUsed || !exams.isEmpty }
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
                        ValueMenu(title: T("practice.subject"), value: subjectName(examSubject), selection: $examSubject) { subjectOptions }
                    }
                }
                ValueRow(title: T("exam.count")) {
                    let choice = Binding<Int>(get: { size }, set: { examSize = $0 })
                    ValueMenu(title: T("exam.count"), value: sizeName(size), selection: choice) {
                        ForEach(sizes, id: \.self) { Text(sizeName($0)).tag($0) }
                    }
                }
                if !core.purchases.hasAccess {
                    Text(isFreeTaken ? T("exam.premium") : T("exam.free")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 8)
                }
            } else {
                Text(T("exam.tooFew", ExamMode.minimumQuestions, examPool.count)).foregroundStyle(Palette.ink).padding(.top, 6)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func subjectName(_ subject: String) -> String { subject.isEmpty ? T("practice.subject.all") : Subjects.title(subject) }

    private func sizeName(_ count: Int) -> String { T("exam.count.value", count, ExamMode.clock(ExamMode.seconds(for: count))) }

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

    /// Zuerst die Skripte als Fotos, antippen wählt eines aus; alles andere steckt in einer Zeile.
    private var free: some View {
        let round = sessionCards
        let shown = typeSize.isAccessibilitySize ? [] : choices
        return VStack(alignment: .leading, spacing: 0) {
            if !shown.isEmpty { deckRow(shown).padding(.bottom, 6) }
            ValueRow(title: T("practice.filter")) { filterMenu }
            Text(picked.count > round.count ? T("practice.capped", picked.count, goal) : T("practice.footer"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    /// Ein Skript zum Antippen: Foto mit den Stellen, die zur Auswahl passen.
    private struct Choice: Identifiable {
        let deck: Deck
        let item: RoundPage?
        var id: UUID { deck.id }
    }

    /// Skripte mit passenden Karten, das früheste zuerst; das gewählte bleibt immer dabei.
    private var choices: [Choice] {
        var wide = filter
        wide.deckID = nil
        var order: [UUID] = []
        var groups: [UUID: [StudyCard]] = [:]
        for card in wide.pick(from: cards).sorted(by: { $0.due < $1.due }) {
            guard let id = card.deck?.id else { continue }
            if groups[id] == nil { order.append(id) }
            groups[id, default: []].append(card)
        }
        if let id = filter.deckID, groups[id] == nil { order.append(id) }
        return order.compactMap { id -> Choice? in
            guard let deck = decks.first(where: { $0.id == id }) else { return nil }
            return Choice(deck: deck, item: RoundPage.of(groups[id] ?? []).first)
        }
    }

    private func deckRow(_ shown: [Choice]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(shown) { choice in deckTile(choice) }
            }
            .padding(.horizontal, Palette.margin)
        }
        .frame(height: 246)
        .padding(.horizontal, -Palette.margin)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Antippen wählt das Skript, noch einmal antippen nimmt wieder alle.
    private func deckTile(_ choice: Choice) -> some View {
        let isOn = filter.deckID == choice.deck.id
        return Button {
            Haptics.tick()
            filter.deckID = isOn ? nil : choice.deck.id
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                preview(choice)
                    .frame(width: 140, height: 200)
                    .overlay { RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Palette.ink, lineWidth: isOn ? 2.5 : 0) }
                    .overlay(alignment: .bottomTrailing) { check(isOn).padding(8) }
                Text(choice.deck.title)
                    .font(.caption.weight(isOn ? .semibold : .regular))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(width: 140, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("practice.deck") + ": " + choice.deck.title)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { filter.deckID = isOn ? nil : choice.deck.id }
    }

    @ViewBuilder
    private func preview(_ choice: Choice) -> some View {
        if let item = choice.item {
            PageTile(page: item.page, marks: item.marks)
        } else {
            DeckPreview(deck: choice.deck)
        }
    }

    private func check(_ isOn: Bool) -> some View {
        ZStack {
            Circle().fill(isOn ? Palette.ink : Palette.card)
            Circle().stroke(isOn ? Palette.ink : Palette.muted, lineWidth: 1.5)
            if isOn { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.onInk) }
        }
        .frame(width: 24, height: 24)
    }

    /// Fach, Skript, Lernstand und Art in einem Menü; die Zeile nennt nur, was eingeschränkt ist.
    private var filterMenu: some View {
        Menu {
            subjectPicker.pickerStyle(.menu)
            deckPicker.pickerStyle(.menu)
            statePicker.pickerStyle(.menu)
            kindPicker.pickerStyle(.menu)
        } label: {
            HStack(spacing: 8) {
                Text(filterText).multilineTextAlignment(.trailing)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(Palette.muted)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("practice.filter"))
        .accessibilityValue(filterText)
    }

    private var filterText: String {
        var parts: [String] = []
        if !filter.subject.isEmpty { parts.append(Subjects.title(filter.subject)) }
        if let deck = decks.first(where: { $0.id == filter.deckID }) { parts.append(deck.title) }
        if filter.state != .all { parts.append(name(filter.state)) }
        if filter.kind != .all { parts.append(name(filter.kind)) }
        return parts.isEmpty ? T("practice.state.all") : parts.joined(separator: " · ")
    }

    private var subjectPicker: some View {
        let choice = Binding<String>(get: { filter.subject }, set: { filter.subject = $0; filter.deckID = nil })
        return Picker(T("practice.subject"), selection: choice) { subjectOptions }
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
                VStack(alignment: .leading, spacing: 8) {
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
                    ResultStrips(shares: ResultStrips.shares(correct: record.correct, total: record.total))
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
