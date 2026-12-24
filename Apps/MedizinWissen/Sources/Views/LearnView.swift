import SwiftUI
import SwiftData
import PhotoCore

/// Lernen: Karte mit Quellen-Kante. Karteikarte → umdrehen → nochmal / unsicher / sicher.
/// Fallfrage → Antwort ankreuzen (Kästchen ohne Kastenrahmen) → Begründung. Quelle antippbar mit Foto.
struct LearnView: View {
    let cards: [StudyCard]
    let onClose: () -> Void

    @Environment(\.modelContext) private var context
    @State private var index = 0
    @State private var revealed = false
    /// Fallfrage: erste und (nach einem Fehler) zweite Wahl; ausgeschlossene Antworten.
    @State private var choice: Int?
    @State private var second: Int?
    @State private var struck: Set<Int> = []
    /// Karten der Runde, danach alles, was mit „Nochmal“ beantwortet wurde (je Karte höchstens zweimal zusätzlich).
    @State private var queue: [StudyCard]
    @State private var known: Set<UUID> = []
    @State private var seen: Set<UUID> = []

    init(cards: [StudyCard], onClose: @escaping () -> Void) {
        self.cards = cards
        self.onClose = onClose
        _queue = State(initialValue: cards)
    }

    private var card: StudyCard? { index < queue.count ? queue[index] : nil }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progress
                if let card {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            if card.isQuestion { questionBody(card) } else { cardBody(card) }
                            if revealed { SourceEdge(card: card) }
                        }
                        .padding(20)
                    }
                    // Neue Karte: wieder von oben lesen.
                    .id(index)
                    controls(card)
                } else {
                    finished
                }
            }
            .bogenHintergrund()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("learn.close"), action: onClose)
                }
            }
        }
    }

    /// Ein Balken und die Zahl. Kommen Karten mit „Nochmal“ zurück, wird die Runde länger.
    private var progress: some View {
        HStack(spacing: 12) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.line)
                    Capsule().fill(Palette.blue)
                        .frame(width: geo.size.width * CGFloat(min(index, queue.count)) / CGFloat(max(queue.count, 1)))
                }
            }
            .frame(height: 6)
            Text("\(min(index + 1, queue.count)) / \(queue.count)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(Palette.muted)
                .fixedSize()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("learn.progress", min(index + 1, queue.count), queue.count))
    }

    private func cardBody(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("learn.card")).font(.footnote.weight(.medium)).foregroundStyle(Palette.muted)
            Text(card.front).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
            if revealed {
                Rectangle().fill(Palette.line).frame(height: 1)
                Text(card.back).font(.title3).foregroundStyle(Palette.ink)
            }
        }
        .bogenFeld(padding: 20)
    }

    private func questionBody(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("learn.question")).font(.footnote.weight(.medium)).foregroundStyle(Palette.muted)
            if !card.vignette.isEmpty {
                Text(card.vignette)
                    .font(.subheadline)
                    .foregroundStyle(Palette.ink)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            Text(card.front).font(.title3.weight(.bold)).foregroundStyle(Palette.ink)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(card.options.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 8) {
                        Button { pick(i, card) } label: {
                            HStack(alignment: .top, spacing: 12) {
                                LetterDot(letter: LetterDot.name(i), state: mark(i, card))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.options[i])
                                        .strikethrough(struck.contains(i) && !revealed, color: Palette.muted)
                                        .foregroundStyle(struck.contains(i) && !revealed ? Palette.muted : Palette.ink)
                                    if isWrongPick(i, card), i < card.wrongExplanations.count {
                                        Text(card.wrongExplanations[i]).font(.footnote).foregroundStyle(Palette.redText)
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 12)
                            .padding(.leading, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        // Nicht `.disabled`: das würde die Antworten nach dem Auflösen blass machen.
                        .allowsHitTesting(!isLocked(i, card))
                        .accessibilityLabel("\(LetterDot.name(i)): \(card.options[i])")
                        .accessibilityAddTraits(choice == i || second == i ? .isSelected : [])
                        if !revealed && !isWrongPick(i, card) {
                            Button { toggleStrike(i) } label: {
                                Image(systemName: struck.contains(i) ? "arrow.uturn.backward" : "strikethrough")
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(Palette.muted)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(struck.contains(i) ? T("learn.unstrike", LetterDot.name(i)) : T("learn.strike", LetterDot.name(i)))
                        }
                    }
                    .background(rowColor(i, card), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
                }
            }
            if !revealed, choice != nil {
                Text(T("learn.secondChance")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.redText)
            }
            if revealed {
                Text(card.back).font(.body).foregroundStyle(Palette.ink).padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private func controls(_ card: StudyCard) -> some View {
        VStack(spacing: 10) {
            if !revealed && !card.isQuestion {
                Button(T("learn.reveal")) { revealed = true }.buttonStyle(.ink)
            } else if card.isQuestion {
                if revealed {
                    Button(T("learn.next")) { answer(Repetition.answer(first: choice ?? -1, second: second, of: card), card) }
                        .buttonStyle(.ink)
                } else {
                    Text(T(choice == nil ? "learn.pick" : "learn.pick2")).font(.footnote).foregroundStyle(Palette.muted)
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { answerButtons(card) }
                    VStack(spacing: 8) { answerButtons(card) }
                }
            }
        }
        .padding(20)
        .background(Palette.paper)
    }

    @ViewBuilder
    private func answerButtons(_ card: StudyCard) -> some View {
        Button(T("learn.again")) { answer(.again, card) }.buttonStyle(.secondary)
        Button(T("learn.unsure")) { answer(.unsure, card) }.buttonStyle(.secondary)
        Button(T("learn.sure")) { answer(.sure, card) }.buttonStyle(.ink)
    }

    private var finished: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Kaestchen(state: .crossed, size: 44)
            Text(T("learn.done.title")).font(.title.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(T("learn.done.body", known.count, seen.count)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            Button(T("learn.done.button"), action: onClose).buttonStyle(.ink)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }

    /// Falsch angekreuzt (erste oder zweite Wahl).
    private func isWrongPick(_ i: Int, _ card: StudyCard) -> Bool {
        i != card.correctIndex && (i == choice || i == second)
    }

    private func isLocked(_ i: Int, _ card: StudyCard) -> Bool {
        revealed || isWrongPick(i, card) || struck.contains(i)
    }

    private func rowColor(_ i: Int, _ card: StudyCard) -> Color {
        switch mark(i, card) {
        case .wrong: return Palette.red.opacity(0.1)
        case .crossed: return Palette.blueSoft
        case .empty: return Palette.card
        }
    }

    private func mark(_ i: Int, _ card: StudyCard) -> Kaestchen.Mark {
        if isWrongPick(i, card) { return .wrong }
        return revealed && i == card.correctIndex ? .crossed : .empty
    }

    /// Zweistufig: Ist die erste Wahl falsch, bleibt die Lösung verdeckt und es gibt eine zweite Chance.
    private func pick(_ i: Int, _ card: StudyCard) {
        guard !isLocked(i, card) else { return }
        Haptics.tick()
        if choice == nil {
            choice = i
            if i == card.correctIndex { withAnimation(.easeOut(duration: 0.2)) { revealed = true } }
        } else {
            second = i
            withAnimation(.easeOut(duration: 0.2)) { revealed = true }
        }
    }

    private func toggleStrike(_ i: Int) {
        if struck.contains(i) { struck.remove(i) } else { struck.insert(i) }
    }

    private func answer(_ answer: Repetition.Answer, _ card: StudyCard) {
        StudyStore.record(answer, for: card, in: context)
        try? context.save()
        // Gezählt wird der erste Versuch in dieser Runde.
        if !seen.contains(card.id), answer != .again { known.insert(card.id) }
        seen.insert(card.id)
        if answer == .again, queue.filter({ $0.id == card.id }).count < 3 { queue.append(card) }
        revealed = false
        choice = nil
        second = nil
        struck = []
        index += 1
    }
}
