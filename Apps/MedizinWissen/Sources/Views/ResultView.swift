import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: „Vom Foto zum Stapel“. Umschalter Karten/Fallfragen, je Eintrag die Fundklammer (Skript-Ausschnitt)
/// und Bearbeiten/Verwerfen (Astra-Runde 1, entwuerfe/v2/ABSTIMMUNG.md); gespeichert wird nur, was nicht verworfen ist.
struct ResultView: View {
    let images: [UIImage]
    let analysis: StudyAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @State private var saved = false
    @State private var draft: StudyAnalysis
    @State private var showQuestions = false
    @State private var dropped: Set<String> = []
    @State private var editing: Int?

    init(images: [UIImage], analysis: StudyAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.images = images
        self.analysis = analysis
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _draft = State(initialValue: analysis)
    }

    private var validQuestions: [Int] { draft.questions.indices.filter { draft.questions[$0].options.count == 5 } }
    private var keptCards: Int { draft.cards.indices.filter { !dropped.contains("c\($0)") }.count }
    private var keptQuestions: Int { validQuestions.filter { !dropped.contains("q\($0)") }.count }
    private var checkCount: Int {
        draft.cards.indices.filter { !dropped.contains("c\($0)") && (draft.cards[$0].certainty != "sure" || !draft.cards[$0].fromMaterial) }.count
            + validQuestions.filter { !dropped.contains("q\($0)") && (draft.questions[$0].certainty != "sure" || !draft.questions[$0].fromMaterial) }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if isDemo {
                        Label(T("result.demo"), systemImage: "info.square")
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                    }
                    header
                    if checkCount > 0 {
                        HStack(alignment: .top, spacing: 10) {
                            Kaestchen(state: .wrong, size: 18)
                            Text(T("result.check", checkCount)).font(.subheadline).foregroundStyle(Palette.ink)
                        }
                    }
                    Picker(T("result.preview"), selection: $showQuestions) {
                        Text(T("result.tab.cards", keptCards)).tag(false)
                        Text(T("result.tab.questions", keptQuestions)).tag(true)
                    }
                    .pickerStyle(.segmented)
                    if showQuestions {
                        ForEach(validQuestions, id: \.self) { i in questionItem(i) }
                    } else {
                        ForEach(draft.cards.indices, id: \.self) { i in cardItem(i) }
                    }
                    if !draft.keyTerms.isEmpty {
                        Text(T("result.terms")).font(.headline).foregroundStyle(Palette.ink)
                        ForEach(draft.keyTerms, id: \.term) { term in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(term.term).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                                Text(term.short).font(.subheadline).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                    if !draft.note.isEmpty {
                        Text(draft.note).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    Text(T("disclaimer.short")).font(.footnote).foregroundStyle(Palette.muted)
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(saved ? T("result.saved") : T("result.save.n", keptCards + keptQuestions), action: save)
                        .buttonStyle(.primary)
                        .disabled(saved || keptCards + keptQuestions == 0)
                    Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
                }
                .padding(20)
                .background(Palette.paper)
            }
            .bogenHintergrund()
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved) }
                }
            }
            .sheet(item: Binding(get: { editing.map(EditIndex.init) }, set: { editing = $0?.id })) { item in
                CardEditSheet(card: $draft.cards[item.id])
            }
        }
    }

    private struct EditIndex: Identifiable { let id: Int }

    private func source(_ fromMaterial: Bool, _ photo: Int, _ hint: String) -> String {
        fromMaterial ? T("learn.source", photo, hint) : T("learn.source.general")
    }

    private func cardItem(_ i: Int) -> some View {
        let card = draft.cards[i]
        let key = "c\(i)"
        return item(key: key, needsCheck: card.certainty != "sure" || !card.fromMaterial, onEdit: { editing = i }) {
            Text(card.front).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(card.back).font(.subheadline).foregroundStyle(Palette.muted)
            Fundklammer(quote: card.sourceQuote, caption: source(card.fromMaterial, card.sourcePhoto, card.sourceHint))
        }
    }

    private func questionItem(_ i: Int) -> some View {
        let q = draft.questions[i]
        return item(key: "q\(i)", needsCheck: q.certainty != "sure" || !q.fromMaterial, onEdit: nil) {
            if !q.vignette.isEmpty { Text(q.vignette).font(.subheadline).foregroundStyle(Palette.muted).lineLimit(3) }
            Text(q.question).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            HStack(alignment: .top, spacing: 8) {
                Kaestchen(state: .crossed, size: 16)
                Text(q.options[min(max(q.correctIndex, 0), 4)]).font(.subheadline).foregroundStyle(Palette.ink)
            }
            Fundklammer(quote: "", caption: source(q.fromMaterial, q.sourcePhoto, q.sourceHint))
        }
    }

    private func item<Content: View>(key: String, needsCheck: Bool, onEdit: (() -> Void)?, @ViewBuilder content: () -> Content) -> some View {
        let isDropped = dropped.contains(key)
        let inner = content()
        return VStack(alignment: .leading, spacing: 8) {
            inner
            if needsCheck && !isDropped {
                Label(T("learn.check"), systemImage: "exclamationmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.red)
            }
            HStack(spacing: 18) {
                if let onEdit, !isDropped {
                    Button(T("result.edit"), action: onEdit)
                }
                Button(isDropped ? T("result.restore") : T("result.discard")) {
                    if isDropped { dropped.remove(key) } else { dropped.insert(key) }
                    Haptics.tap()
                }
                .foregroundStyle(isDropped ? Palette.accentText : Palette.muted)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.accentText)
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
        .bogenFeld(padding: 14)
        .opacity(isDropped ? 0.45 : 1)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Subjects.title(draft.subject))
                .font(.caption.weight(.bold))
                .foregroundStyle(Palette.blue)
            Text(draft.sourceTitle.isEmpty ? draft.topic : draft.sourceTitle)
                .font(.title.weight(.semibold))
                .foregroundStyle(Palette.ink)
            if !draft.sourceTitle.isEmpty && draft.topic != draft.sourceTitle {
                Text(draft.topic).foregroundStyle(Palette.muted)
            }
        }
    }

    private func save() {
        guard !saved else { return }
        let photos = isDemo ? [] : images.compactMap { PhotoStore.jpeg($0) }
        var kept = draft
        kept.cards = draft.cards.indices.filter { !dropped.contains("c\($0)") }.map { draft.cards[$0] }
        kept.questions = draft.questions.indices.filter { !dropped.contains("q\($0)") }.map { draft.questions[$0] }
        context.insert(kept.makeDeck(photos: photos))
        try? context.save()
        saved = true
        Haptics.success()
        onDone(true)
    }
}

/// Fundklammer (Markenzeichen aus Astra-Runde 1): zwei abgerundete Aufnahme-Ecken um die Textstelle aus dem Skript,
/// dazwischen eine helle Markierung; darunter Foto und Abschnitt.
struct Fundklammer: View {
    let quote: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !quote.isEmpty {
                Text("„\(quote)“")
                    .font(.subheadline)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 6).padding(.vertical, 3)
                    .background(Palette.blueSoft, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .padding(10)
                    .overlay(ClampCorners().stroke(Palette.blue, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)))
            }
            Label(caption, systemImage: "doc.text.viewfinder")
                .font(.caption)
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ecke oben links und unten rechts, wie die Ecken eines Suchers.
struct ClampCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let l: CGFloat = 12, r: CGFloat = 5
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + l))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + l, y: rect.minY))
        p.move(to: CGPoint(x: rect.maxX, y: rect.maxY - l))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - l, y: rect.maxY))
        return p
    }
}

/// Karte vor dem Speichern bearbeiten (Vorder- und Rückseite).
struct CardEditSheet: View {
    @Binding var card: StudyAnalysis.CardDraft
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section(T("result.edit.front")) { TextField(T("result.edit.front"), text: $card.front, axis: .vertical) }
                Section(T("result.edit.back")) { TextField(T("result.edit.back"), text: $card.back, axis: .vertical) }
            }
            .navigationTitle(T("result.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}
