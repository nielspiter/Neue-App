import SwiftUI
import SwiftData
import PhotoCore

/// Prüfung auf Zeit: Fragen in beliebiger Reihenfolge, keine Lösung zwischendurch, Auswertung am Ende.
/// Die Uhr hängt an einem festen Endzeitpunkt und läuft deshalb auch im Hintergrund richtig weiter.
struct ExamView: View {
    let cards: [StudyCard]
    let subject: String
    let onClose: () -> Void

    @Environment(\.modelContext) private var context
    @State private var index: Int
    @State private var answers: [Int: Int]
    /// Ausgeschlossene Antworten je Frage; ohne Einfluss auf die Auswertung.
    @State private var struck: [Int: Set<Int>]
    /// „Antworten ausschließen“ ist an: Ein Tipp streicht durch, statt zu wählen.
    @State private var isStriking = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt: Date
    @State private var isFinished = false
    /// Abgebrochen: Beim Schließen bleibt die Frage stehen, die Lösungen erscheinen nicht.
    @State private var isDiscarded = false
    @State private var usedSeconds = 0
    @State private var confirmQuit = false
    @State private var confirmSubmit = false
    @State private var saveFailed = false
    /// Abgegeben, aber noch nicht gesichert: Der abgelegte Stand bleibt liegen, bis es klappt.
    @State private var unsavedSince: Date?

    /// `resumed` = Stand einer Prüfung, die iOS mit der App beendet hat; ihre Zeit ist weitergelaufen.
    init(cards: [StudyCard], subject: String, resumed: RunningExam? = nil, onClose: @escaping () -> Void) {
        self.cards = cards
        self.subject = subject
        self.onClose = onClose
        _index = State(initialValue: min(max(0, resumed?.index ?? 0), max(0, cards.count - 1)))
        _answers = State(initialValue: resumed?.answers ?? [:])
        _struck = State(initialValue: resumed?.struck ?? [:])
        _startedAt = State(initialValue: resumed?.startedAt ?? .now)
    }

    private var limit: Int { ExamMode.seconds(for: cards.count) }
    private var endsAt: Date { ExamMode.endsAt(startedAt, count: cards.count) }
    private var state: RunningExam {
        RunningExam(cards: cards.map(\.id), subject: subject, startedAt: startedAt, index: index, answers: answers, struck: struck)
    }
    private var openCount: Int { cards.count - answers.count }

    var body: some View {
        Group {
            if isFinished { ExamResultView(cards: cards, answers: answers, seconds: usedSeconds, onClose: close) } else { running }
        }
        .saveFailedAlert($saveFailed)
        .bogenHintergrund()
        .onChange(of: index) { _, _ in isStriking = false }
        .onChange(of: state, initial: true) { _, state in state.keep(isFinished: isFinished, isDiscarded: isDiscarded) }
        .task {
            if UserDefaults.standard.string(forKey: "shotExam") == "result" { answerForShot() }
            if UserDefaults.standard.bool(forKey: "shotStrike"), let card = cards.first {
                struck[0] = Set(card.options.indices.filter { $0 != card.correctIndex }.prefix(2))
            }
            while !Task.isCancelled, !isFinished, !isDiscarded {
                if Date.now >= endsAt { submit() } else { try? await Task.sleep(for: .milliseconds(500)) }
            }
        }
        .confirmationDialog(T("exam.quit.confirm"), isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(T("exam.quit"), role: .destructive) {
                // Zuerst als beendet merken, sonst legte die nächste Änderung den Stand wieder ab.
                isDiscarded = true
                RunningExam.remove()
                onClose()
            }
        }
        .confirmationDialog(T("exam.submit.open", openCount), isPresented: $confirmSubmit, titleVisibility: .visible) {
            Button(T("exam.submit"), action: submit)
        }
    }

    private var running: some View {
        ScrollView {
            if cards.indices.contains(index) {
                question(cards[index])
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Palette.margin)
                    .padding(.vertical, 14)
            }
        }
        .id(index)
        .topCover()
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .bottomArea { controls }
    }

    private var header: some View {
        HStack(spacing: 12) {
            RoundButton(symbol: "xmark", label: T("exam.quit")) { confirmQuit = true }
            Text(T("exam.position", index + 1, cards.count)).font(.subheadline).foregroundStyle(Palette.muted)
            Spacer(minLength: 8)
            TimelineView(.periodic(from: startedAt, by: 1)) { timeline in
                let left = Int(endsAt.timeIntervalSince(timeline.date).rounded(.up))
                Text(ExamMode.clock(left))
                    .font(.title3.weight(.semibold).monospacedDigit())
                    .foregroundStyle(left <= 60 ? Palette.redText : Palette.ink)
                    .accessibilityLabel(T("exam.time") + ": " + ExamMode.clock(left))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, Palette.margin)
        .padding(.vertical, 6)
        .background(Palette.paper)
    }

    private func question(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if !card.vignette.isEmpty { Text(card.vignette.glued).foregroundStyle(Palette.ink) }
            Text(card.front.glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            VStack(spacing: 2) {
                ForEach(card.options.indices, id: \.self) { i in option(i, card) }
            }
            StrikeButton(isOn: $isStriking)
            // Lösungen gibt es erst am Ende: Der Streifen bleibt liegen und lässt sich hier nicht abziehen.
            SolutionStrip(title: T("exam.covered"))
            // Nur bei der ersten Frage und bis zur ersten Antwort: wie man eine Antwort ausschließt.
            if index == 0, answers.isEmpty, struck.isEmpty {
                Text(T("learn.pick")).font(.footnote).foregroundStyle(Palette.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Eine Antwort: antippen wählt, zur Seite wischen streicht sie durch; antippen oder noch einmal wischen holt sie zurück.
    private func option(_ i: Int, _ card: StudyCard) -> some View {
        let isChosen = answers[index] == i
        let isStruck = struck[index]?.contains(i) ?? false
        let name = LetterDot.name(i)
        let spoken = "\(name): \(card.options[i])"
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            LetterDot(letter: name, isSelected: isChosen, isStruck: isStruck)
            Text(card.options[i].glued)
                .fontWeight(isChosen ? .semibold : .regular)
                .strikethrough(isStruck)
                .foregroundStyle(isStruck ? Palette.muted : Palette.ink)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 9)
        .frame(minHeight: 46)
        .contentShape(Rectangle())
        // Kein Button: Ein Wisch innerhalb der Zeile würde sonst beim Loslassen als Antwort zählen.
        .onTapGesture { press(i, isStruck: isStruck) }
        .onSideSwipe { toggleStrike(i) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isStruck ? spoken + ". " + T("learn.struck") : spoken)
        .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { press(i, isStruck: isStruck) }
        .accessibilityAction(named: Text(isStruck ? T("learn.unstrike", name) : T("learn.strike", name))) { toggleStrike(i) }
    }

    private func press(_ i: Int, isStruck: Bool) {
        switch AnswerTap.of(isStruck: isStruck, isStriking: isStriking) {
        case .pick: choose(i)
        case .strike, .unstrike: toggleStrike(i)
        }
    }

    private func choose(_ i: Int) {
        Haptics.tick()
        answers[index] = answers[index] == i ? nil : i
    }

    /// Eine ausgeschlossene Antwort ist nicht mehr gewählt.
    private func toggleStrike(_ i: Int) {
        Haptics.tick()
        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) {
            var set = struck[index] ?? []
            if set.contains(i) {
                set.remove(i)
            } else {
                set.insert(i)
                if answers[index] == i { answers[index] = nil }
            }
            struck[index] = set
        }
    }

    private var controls: some View {
        let isLast = index == cards.count - 1
        return HStack(spacing: 10) {
            if index > 0 {
                RoundButton(symbol: "chevron.left", label: T("exam.previous")) { index = max(0, index - 1) }
            }
            Button(isLast ? T("exam.submit") : T("learn.next")) {
                if !isLast { index += 1 } else if openCount > 0 { confirmSubmit = true } else { submit() }
            }
            .buttonStyle(.ink)
        }
    }

    private func submit() {
        guard !isFinished, !isDiscarded else { return }
        let now = Date.now
        usedSeconds = ExamMode.usedSeconds(startedAt, now: now, count: cards.count)
        isFinished = true
        if store(now) {
            Haptics.success()
        } else {
            unsavedSince = now
            saveFailed = true
        }
    }

    /// Erst wenn das Ergebnis sicher ist, verschwindet der abgelegte Stand.
    private func store(_ now: Date) -> Bool {
        guard ExamMode.submit(cards, answers: answers, subject: subject, startedAt: startedAt, now: now, in: context) != nil else { return false }
        RunningExam.remove()
        return true
    }

    /// Beim Schließen noch ein Versuch. Klappt auch der nicht, holt der nächste Start der App die Prüfung zurück.
    private func close() {
        if let unsavedSince, store(unsavedSince) { self.unsavedSince = nil }
        onClose()
    }

    private func answerForShot() {
        startedAt = Date.now.addingTimeInterval(-Double(limit) * 0.63)
        for i in cards.indices { answers[i] = i == 1 ? (cards[i].correctIndex + 1) % 5 : cards[i].correctIndex }
        submit()
    }
}

/// Auswertung einer Prüfung: Zahl und Ergebnisreihe, gleich darunter jede nicht richtige Frage mit Lösung und der Zeile im Skript, zuletzt der Stand je Fach.
struct ExamResultView: View {
    let cards: [StudyCard]
    let answers: [Int: Int]
    let seconds: Int
    let onClose: () -> Void
    @State private var source: StudyCard?

    /// Bis zehn Fragen je Frage ein Feld in ihrer Reihenfolge, darüber der Anteil.
    private var overview: [CGFloat] {
        guard cards.count > ResultStrips.most else { return cards.indices.map { answers[$0] == cards[$0].correctIndex ? 1 : 0 } }
        return ResultStrips.shares(correct: ExamMode.correct(cards, answers: answers), total: cards.count)
    }

    private var missed: [Int] { cards.indices.filter { answers[$0] != cards[$0].correctIndex } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                VStack(alignment: .leading, spacing: 6) {
                    PageTitle(T("exam.score.title", ExamMode.correct(cards, answers: answers), cards.count))
                    Text(T("exam.used", ExamMode.clock(seconds), ExamMode.clock(ExamMode.seconds(for: cards.count))))
                        .foregroundStyle(Palette.muted)
                    ResultStrips(shares: overview, height: 24).padding(.top, 14)
                }
                .padding(.top, 20)
                if missed.isEmpty {
                    Text(T("exam.allright")).foregroundStyle(Palette.ink)
                } else {
                    Text(T("exam.missed")).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
                    ForEach(missed, id: \.self) { i in review(cards[i], choice: answers[i]) }
                }
                let rows = ExamMode.bySubject(cards, answers: answers)
                if rows.count > 1 {
                    VStack(spacing: 20) {
                        ForEach(rows, id: \.subject) { row in
                            VStack(alignment: .leading, spacing: 8) {
                                PairRow {
                                    Text(Subjects.title(row.subject)).foregroundStyle(Palette.ink)
                                } trailing: {
                                    Text(T("exam.score", row.correct, row.total)).monospacedDigit().foregroundStyle(Palette.muted)
                                }
                                ResultStrips(shares: ResultStrips.shares(correct: row.correct, total: row.total))
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                Text(T("exam.note")).font(.footnote).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
        }
        .topCover()
        .bottomArea { Button(T("common.done"), action: onClose).buttonStyle(.ink) }
        .sheet(item: $source) { SourceSheet(card: $0) }
    }

    private func review(_ card: StudyCard, choice: Int?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !card.vignette.isEmpty { Text(card.vignette.glued).foregroundStyle(Palette.ink) }
            Text(card.front.glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            let shown = card.options.indices.filter { $0 == choice || $0 == card.correctIndex }
            if choice == nil { Text(T("exam.unanswered")).foregroundStyle(Palette.redText) }
            // Eigene und richtige Antwort in der Reihenfolge der Frage, A vor B.
            ForEach(shown, id: \.self) { i in answerLine(i, card) }
            SourceLine(card: card) { source = card }
            if !card.back.isEmpty { Text(card.back.glued).foregroundStyle(Palette.ink) }
            SourceNote(card: card) { source = card }
        }
    }

    @ViewBuilder
    private func answerLine(_ i: Int, _ card: StudyCard) -> some View {
        let isRight = i == card.correctIndex
        line(card.options[i], LetterDot.name(i), isRight ? .known : .wrong)
        if !isRight, i < card.wrongExplanations.count, !card.wrongExplanations[i].isEmpty {
            Text(card.wrongExplanations[i].glued).font(.subheadline).foregroundStyle(Palette.redText).padding(.leading, 40)
        }
    }

    private func line(_ text: String, _ letter: String, _ mark: MiniStrip.Mark) -> some View {
        AnswerLine(letter: letter, text: text, mark: mark)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel((mark == .wrong ? T("exam.yours") : T("exam.right")) + ": " + text)
    }
}
