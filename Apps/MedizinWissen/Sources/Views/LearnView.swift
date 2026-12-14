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
    @State private var choice: Int?
    @State private var right = 0
    @State private var showSource = false

    private var card: StudyCard? { index < cards.count ? cards[index] : nil }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progress
                if let card {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            if card.isQuestion { questionBody(card) } else { cardBody(card) }
                            if revealed { sourceEdge(card) }
                        }
                        .padding(20)
                    }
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
            .sheet(isPresented: $showSource) {
                if let card { SourceSheet(card: card) }
            }
        }
    }

    /// Fortschritt als Striche (einer je Karte).
    private var progress: some View {
        HStack(spacing: 2) {
            ForEach(cards.indices, id: \.self) { i in
                Rectangle()
                    .fill(i < index ? Palette.blue : Palette.line)
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .accessibilityElement()
        .accessibilityLabel(T("learn.progress", min(index + 1, cards.count), cards.count))
    }

    private func cardBody(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("learn.card")).font(.caption.weight(.bold)).foregroundStyle(Palette.muted)
            Text(card.front).font(.title2.weight(.bold)).foregroundStyle(Palette.ink)
            if revealed {
                Rectangle().fill(Palette.line).frame(height: 1)
                Text(card.back).font(.title3).foregroundStyle(Palette.ink)
            }
        }
        .bogenFeld(padding: 20)
    }

    private func questionBody(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("learn.question")).font(.caption.weight(.bold)).foregroundStyle(Palette.muted)
            if !card.vignette.isEmpty {
                Text(card.vignette).foregroundStyle(Palette.ink)
            }
            Text(card.front).font(.title3.weight(.bold)).foregroundStyle(Palette.ink)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(card.options.indices, id: \.self) { i in
                    Button { pick(i, card) } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Kaestchen(state: mark(i, card), size: 24)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(letter(i))  \(card.options[i])").foregroundStyle(Palette.ink)
                                if revealed, i != card.correctIndex, i == choice, i < card.wrongExplanations.count {
                                    Text(card.wrongExplanations[i]).font(.footnote).foregroundStyle(Palette.red)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(revealed)
                    .accessibilityLabel("\(letter(i)): \(card.options[i])")
                    .accessibilityAddTraits(choice == i ? .isSelected : [])
                    if i < card.options.count - 1 {
                        Rectangle().fill(Palette.line).frame(height: 1)
                    }
                }
            }
            if revealed {
                Text(card.back).font(.body).foregroundStyle(Palette.ink).padding(.top, 4)
            }
        }
    }

    /// Quellen-Kante: blaue Kante links, Zitat und Fundstelle; antippen zeigt das Foto.
    private func sourceEdge(_ card: StudyCard) -> some View {
        Button { showSource = true } label: {
            HStack(spacing: 0) {
                Rectangle().fill(card.needsCheck ? Palette.red : Palette.blue).frame(width: 4)
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.fromMaterial ? T("learn.source", card.sourcePhoto, card.sourceHint) : T("learn.source.general"))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(card.needsCheck ? Palette.red : Palette.blue)
                    if !card.sourceQuote.isEmpty {
                        Text("„\(card.sourceQuote)“").font(.footnote).foregroundStyle(Palette.ink)
                    }
                    if card.needsCheck {
                        Text(T("learn.check")).font(.footnote).foregroundStyle(Palette.red)
                    }
                }
                .padding(12)
                Spacer(minLength: 0)
                Image(systemName: "photo").foregroundStyle(Palette.muted).padding(12)
            }
            .background(Palette.card)
            .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("learn.source.hint"))
    }

    @ViewBuilder
    private func controls(_ card: StudyCard) -> some View {
        VStack(spacing: 10) {
            if !revealed && !card.isQuestion {
                Button(T("learn.reveal")) { revealed = true }.buttonStyle(.primary)
            } else if card.isQuestion {
                if revealed {
                    Button(T("learn.next")) { answer(Repetition.answer(forChoice: choice ?? -1, of: card), card) }
                        .buttonStyle(.primary)
                } else {
                    Text(T("learn.pick")).font(.footnote).foregroundStyle(Palette.muted)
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
        Button(T("learn.sure")) { answer(.sure, card) }.buttonStyle(.primary)
    }

    private var finished: some View {
        VStack(spacing: 16) {
            Spacer()
            Kaestchen(state: .crossed, size: 56)
            Text(T("learn.done.title")).font(.title.weight(.heavy)).foregroundStyle(Palette.ink)
            Text(T("learn.done.body", right, cards.count)).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            Button(T("learn.done.button"), action: onClose).buttonStyle(.primary)
            Spacer()
        }
        .padding(20)
    }

    private func letter(_ i: Int) -> String { ["A", "B", "C", "D", "E"][min(i, 4)] }

    private func mark(_ i: Int, _ card: StudyCard) -> Kaestchen.Mark {
        guard revealed else { return choice == i ? .crossed : .empty }
        if i == card.correctIndex { return .crossed }
        return i == choice ? .wrong : .empty
    }

    private func pick(_ i: Int, _ card: StudyCard) {
        choice = i
        withAnimation(.easeOut(duration: 0.2)) { revealed = true }
        Haptics.tick()
    }

    private func answer(_ answer: Repetition.Answer, _ card: StudyCard) {
        Repetition.apply(answer, to: card, exam: StudyPlan.exam())
        if answer != .again { right += 1 }
        try? context.save()
        revealed = false
        choice = nil
        index += 1
    }
}

/// Foto der Quelle (nur auf dem Gerät gespeichert).
struct SourceSheet: View {
    let card: StudyCard
    @Environment(\.dismiss) private var dismiss

    private var image: UIImage? {
        guard let photos = card.deck?.photos, card.sourcePhoto >= 1, card.sourcePhoto <= photos.count else { return nil }
        return UIImage(data: photos[card.sourcePhoto - 1])
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFit()
                            .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
                            .accessibilityLabel(T("source.photo.a11y", card.sourcePhoto))
                    } else {
                        Text(T("source.nophoto")).foregroundStyle(Palette.muted)
                    }
                    if !card.sourceHint.isEmpty {
                        Text(T("source.where", card.sourceHint)).font(.headline).foregroundStyle(Palette.ink)
                    }
                    if !card.sourceQuote.isEmpty {
                        Text("„\(card.sourceQuote)“").foregroundStyle(Palette.ink)
                    }
                }
                .padding(20)
            }
            .bogenHintergrund()
            .navigationTitle(T("source.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}
