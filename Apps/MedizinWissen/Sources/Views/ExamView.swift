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
        NavigationStack {
            Group {
                if isFinished { ExamResultView(cards: cards, answers: answers, seconds: usedSeconds, onClose: onClose) } else { running }
            }
            .bogenHintergrund()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(isFinished ? T("common.close") : T("exam.quit")) {
                        if isFinished { onClose() } else { confirmQuit = true }
                    }
                }
            }
        }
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
        VStack(spacing: 0) {
            PairRow {
                Text(T("exam.position", index + 1, cards.count)).font(.subheadline).foregroundStyle(Palette.muted)
            } trailing: {
                TimelineView(.periodic(from: startedAt, by: 1)) { timeline in
                    let left = Int(endsAt.timeIntervalSince(timeline.date).rounded(.up))
                    Label(ExamMode.clock(left), systemImage: "timer")
                        .font(.body.weight(.semibold).monospacedDigit())
                        .foregroundStyle(left <= 60 ? Palette.redText : Palette.ink)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            if cards.indices.contains(index) {
                ScrollView {
                    question(cards[index]).padding(20)
                }
                .id(index)
            }
            controls
        }
    }

    private func question(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if !card.vignette.isEmpty { Text(card.vignette).foregroundStyle(Palette.ink) }
            Text(card.front).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            VStack(spacing: 10) {
                ForEach(card.options.indices, id: \.self) { i in
                    let isChosen = answers[index] == i
                    Button {
                        Haptics.tick()
                        answers[index] = isChosen ? nil : i
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            LetterDot(letter: LetterDot.name(i), isSelected: isChosen)
                            Text(card.options[i]).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isChosen ? Palette.ink : Palette.line, lineWidth: isChosen ? 2 : 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(LetterDot.name(i)): \(card.options[i])")
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
        }
    }

    private var controls: some View {
        let isLast = index == cards.count - 1
        return HStack(spacing: 10) {
            Button { index = max(0, index - 1) } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(index == 0 ? Palette.muted.opacity(0.5) : Palette.ink)
                    .frame(width: 52, height: 52)
                    .background(Palette.card, in: Circle())
                    .overlay(Circle().stroke(Palette.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(index == 0)
            .accessibilityLabel(T("exam.previous"))
            Button(isLast ? T("exam.submit") : T("learn.next")) {
                if !isLast { index += 1 } else if openCount > 0 { confirmSubmit = true } else { submit() }
            }
            .buttonStyle(.ink)
        }
        .padding(20)
        .background(Palette.paper)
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

/// Auswertung einer Prüfung: Zahl, Stand je Fach, danach jede nicht richtige Frage mit Begründung und Quelle.
struct ExamResultView: View {
    let cards: [StudyCard]
    let answers: [Int: Int]
    let seconds: Int
    let onClose: () -> Void

    private var missed: [Int] { cards.indices.filter { answers[$0] != cards[$0].correctIndex } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("exam.result")).font(.subheadline.weight(.medium)).foregroundStyle(Palette.muted)
                    Text(T("exam.score", ExamMode.correct(cards, answers: answers), cards.count))
                        .font(Palette.number(.largeTitle))
                        .foregroundStyle(Palette.ink)
                    Text(T("exam.used", ExamMode.clock(seconds), ExamMode.clock(ExamMode.seconds(for: cards.count))))
                        .font(.subheadline).foregroundStyle(Palette.muted)
                }
                let rows = ExamMode.bySubject(cards, answers: answers)
                if rows.count > 1 {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(rows, id: \.subject) { row in
                            PairRow {
                                Text(Subjects.title(row.subject)).foregroundStyle(Palette.ink)
                            } trailing: {
                                Text(T("exam.score", row.correct, row.total)).monospacedDigit().foregroundStyle(Palette.muted)
                            }
                        }
                    }
                    .bogenFeld()
                }
                if missed.isEmpty {
                    Text(T("exam.allright")).foregroundStyle(Palette.ink)
                } else {
                    Text(T("exam.missed")).font(.headline).foregroundStyle(Palette.ink)
                    ForEach(missed, id: \.self) { i in review(cards[i], choice: answers[i]) }
                }
                Text(T("exam.note")).font(.footnote).foregroundStyle(Palette.muted)
                Button(T("common.done"), action: onClose).buttonStyle(.ink)
            }
            .padding(20)
        }
    }

    private func review(_ card: StudyCard, choice: Int?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                if !card.vignette.isEmpty { Text(card.vignette).font(.subheadline).foregroundStyle(Palette.muted) }
                Text(card.front).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                if let choice, card.options.indices.contains(choice) {
                    line(card.options[choice], LetterDot.name(choice), .wrong)
                    if choice < card.wrongExplanations.count, !card.wrongExplanations[choice].isEmpty {
                        Text(card.wrongExplanations[choice]).font(.footnote).foregroundStyle(Palette.redText)
                    }
                } else {
                    Text(T("exam.unanswered")).font(.footnote).foregroundStyle(Palette.redText)
                }
                if card.options.indices.contains(card.correctIndex) {
                    line(card.options[card.correctIndex], LetterDot.name(card.correctIndex), .crossed)
                }
                Text(card.back).font(.subheadline).foregroundStyle(Palette.ink)
            }
            .bogenFeld()
            SourceEdge(card: card)
        }
    }

    private func line(_ text: String, _ letter: String, _ state: Kaestchen.Mark) -> some View {
        HStack(alignment: .top, spacing: 10) {
            LetterDot(letter: letter, state: state)
            Text(text).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((state == .wrong ? T("exam.yours") : T("exam.right")) + ": " + text)
    }
}
