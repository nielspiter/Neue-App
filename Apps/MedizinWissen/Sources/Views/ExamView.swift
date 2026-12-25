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
    @State private var index = 0
    @State private var answers: [Int: Int] = [:]
    @State private var startedAt = Date.now
    @State private var isFinished = false
    @State private var usedSeconds = 0
    @State private var confirmQuit = false
    @State private var confirmSubmit = false

    private var limit: Int { ExamMode.seconds(for: cards.count) }
    private var endsAt: Date { startedAt.addingTimeInterval(TimeInterval(limit)) }
    private var openCount: Int { cards.count - answers.count }

    var body: some View {
        Group {
            if isFinished { ExamResultView(cards: cards, answers: answers, seconds: usedSeconds, onClose: onClose) } else { running }
        }
        .bogenHintergrund()
        .task {
            if UserDefaults.standard.string(forKey: "shotExam") == "result" { answerForShot() }
            while !Task.isCancelled, !isFinished {
                if Date.now >= endsAt { submit() } else { try? await Task.sleep(for: .milliseconds(500)) }
            }
        }
        .confirmationDialog(T("exam.quit.confirm"), isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(T("exam.quit"), role: .destructive, action: onClose)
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
            if !card.vignette.isEmpty { Text(card.vignette).foregroundStyle(Palette.ink) }
            Text(card.front).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            VStack(spacing: 2) {
                ForEach(card.options.indices, id: \.self) { i in
                    let isChosen = answers[index] == i
                    Button {
                        Haptics.tick()
                        answers[index] = isChosen ? nil : i
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            LetterDot(letter: LetterDot.name(i), isSelected: isChosen)
                            Text(card.options[i])
                                .fontWeight(isChosen ? .semibold : .regular)
                                .foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.leading)
                                .padding(.top, 3)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 9)
                        .frame(minHeight: 46)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(LetterDot.name(i)): \(card.options[i])")
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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

    /// Auswerten: Ergebnis merken und beantwortete Fragen in die Wiederholung übernehmen. Offene Fragen zählen als
    /// nicht richtig, ändern aber den Lernstand nicht.
    private func submit() {
        guard !isFinished else { return }
        usedSeconds = min(limit, max(0, Int(Date.now.timeIntervalSince(startedAt))))
        for (i, choice) in answers where cards.indices.contains(i) {
            StudyStore.record(Repetition.answer(forChoice: choice, of: cards[i]), for: cards[i], in: context)
        }
        context.insert(ExamRecord(date: .now, subject: subject, correct: ExamMode.correct(cards, answers: answers),
                                  total: cards.count, seconds: usedSeconds))
        try? context.save()
        UserDefaults.standard.set(true, forKey: ExamMode.freeUsedKey)
        Haptics.success()
        isFinished = true
    }

    private func answerForShot() {
        for i in cards.indices { answers[i] = i == 1 ? (cards[i].correctIndex + 1) % 5 : cards[i].correctIndex }
        submit()
    }
}

/// Auswertung einer Prüfung: Zahl, Stand je Fach, danach jede nicht richtige Frage mit Begründung und der Zeile im Skript.
struct ExamResultView: View {
    let cards: [StudyCard]
    let answers: [Int: Int]
    let seconds: Int
    let onClose: () -> Void
    @State private var source: StudyCard?

    private var missed: [Int] { cards.indices.filter { answers[$0] != cards[$0].correctIndex } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                VStack(alignment: .leading, spacing: 6) {
                    PageTitle(T("exam.score.title", ExamMode.correct(cards, answers: answers), cards.count))
                    Text(T("exam.used", ExamMode.clock(seconds), ExamMode.clock(ExamMode.seconds(for: cards.count))))
                        .foregroundStyle(Palette.muted)
                }
                .padding(.top, 20)
                let rows = ExamMode.bySubject(cards, answers: answers)
                if rows.count > 1 {
                    VStack(spacing: 0) {
                        ForEach(rows, id: \.subject) { row in
                            ValueRow(title: Subjects.title(row.subject)) {
                                Text(T("exam.score", row.correct, row.total)).monospacedDigit().foregroundStyle(Palette.muted)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                if missed.isEmpty {
                    Text(T("exam.allright")).foregroundStyle(Palette.ink)
                } else {
                    Text(T("exam.missed")).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
                    ForEach(missed, id: \.self) { i in review(cards[i], choice: answers[i]) }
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
            if !card.vignette.isEmpty { Text(card.vignette).foregroundStyle(Palette.ink) }
            Text(card.front).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            if let choice, card.options.indices.contains(choice) {
                line(card.options[choice], LetterDot.name(choice), .wrong)
                if choice < card.wrongExplanations.count, !card.wrongExplanations[choice].isEmpty {
                    Text(card.wrongExplanations[choice]).font(.subheadline).foregroundStyle(Palette.redText).padding(.leading, 28)
                }
            } else {
                Text(T("exam.unanswered")).foregroundStyle(Palette.redText)
            }
            if card.options.indices.contains(card.correctIndex) {
                line(card.options[card.correctIndex], LetterDot.name(card.correctIndex), .known)
            }
            Text(card.back).foregroundStyle(Palette.ink)
            if let page = card.page, let place = card.place {
                PageWindow(page: page, marks: [PageMark(id: "answer", rects: place.answer, look: .known)], focus: place.line, lineY: 74)
                    .frame(height: 148)
                    .padding(.horizontal, -Palette.margin)
                    .contentShape(Rectangle())
                    .onTapGesture { source = card }
                    .accessibilityHidden(true)
            }
            SourceNote(card: card, showsQuote: card.place == nil) { source = card }
        }
    }

    private func line(_ text: String, _ letter: String, _ mark: MiniStrip.Mark) -> some View {
        AnswerLine(letter: letter, text: text, mark: mark)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel((mark == .wrong ? T("exam.yours") : T("exam.right")) + ": " + text)
    }
}
