import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: „Vom Foto zum Stapel“ – Karten-Vorschau mit Quelle, Hinweis auf zu prüfende Karten, Speichern.
struct ResultView: View {
    let images: [UIImage]
    let analysis: StudyAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @State private var saved = false

    private var questionsCount: Int { analysis.questions.filter { $0.options.count == 5 }.count }
    private var checkCount: Int {
        analysis.cards.filter { $0.certainty != "sure" || !$0.fromMaterial }.count
            + analysis.questions.filter { $0.certainty != "sure" || !$0.fromMaterial }.count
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
                    counts
                    if checkCount > 0 {
                        HStack(alignment: .top, spacing: 10) {
                            Kaestchen(state: .wrong, size: 18)
                            Text(T("result.check", checkCount)).font(.subheadline).foregroundStyle(Palette.ink)
                        }
                    }
                    Text(T("result.preview")).font(.headline).foregroundStyle(Palette.ink)
                    ForEach(Array(analysis.cards.prefix(3).enumerated()), id: \.offset) { _, card in
                        preview(front: card.front, back: card.back, source: card.fromMaterial ? T("learn.source", card.sourcePhoto, card.sourceHint) : T("learn.source.general"),
                                needsCheck: card.certainty != "sure" || !card.fromMaterial)
                    }
                    if let q = analysis.questions.first(where: { $0.options.count == 5 }) {
                        preview(front: q.question, back: q.options[min(max(q.correctIndex, 0), 4)],
                                source: q.fromMaterial ? T("learn.source", q.sourcePhoto, q.sourceHint) : T("learn.source.general"),
                                needsCheck: q.certainty != "sure" || !q.fromMaterial)
                    }
                    if !analysis.keyTerms.isEmpty {
                        Text(T("result.terms")).font(.headline).foregroundStyle(Palette.ink)
                        ForEach(analysis.keyTerms, id: \.term) { term in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(term.term).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                                Text(term.short).font(.subheadline).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                    if !analysis.note.isEmpty {
                        Text(analysis.note).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    Text(T("disclaimer.short")).font(.footnote).foregroundStyle(Palette.muted)
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(saved ? T("result.saved") : T("result.save"), action: save)
                        .buttonStyle(.primary)
                        .disabled(saved)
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
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Subjects.title(analysis.subject))
                .font(.caption.weight(.bold))
                .foregroundStyle(Palette.blue)
            Text(analysis.sourceTitle.isEmpty ? analysis.topic : analysis.sourceTitle)
                .font(.title.weight(.semibold))
                .foregroundStyle(Palette.ink)
            if !analysis.sourceTitle.isEmpty && analysis.topic != analysis.sourceTitle {
                Text(analysis.topic).foregroundStyle(Palette.muted)
            }
        }
    }

    private var counts: some View {
        HStack(spacing: 0) {
            count(analysis.cards.count, T("result.cards"))
            Rectangle().fill(Palette.line).frame(width: 1)
            count(questionsCount, T("result.questions"))
            Rectangle().fill(Palette.line).frame(width: 1)
            count(images.count, T("result.photos"))
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    private func count(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(Palette.number(.title)).foregroundStyle(Palette.blue)
            Text(label).font(.caption).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private func preview(front: String, back: String, source: String, needsCheck: Bool) -> some View {
        HStack(spacing: 0) {
            Rectangle().fill(needsCheck ? Palette.red : Palette.blue).frame(width: 4)
            VStack(alignment: .leading, spacing: 6) {
                Text(front).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                Text(back).font(.subheadline).foregroundStyle(Palette.muted)
                Text(source).font(.caption.weight(.bold)).foregroundStyle(needsCheck ? Palette.red : Palette.blue)
            }
            .padding(12)
            Spacer(minLength: 0)
        }
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func save() {
        guard !saved else { return }
        let photos = isDemo ? [] : images.compactMap { PhotoStore.jpeg($0) }
        context.insert(analysis.makeDeck(photos: photos))
        try? context.save()
        saved = true
        Haptics.success()
        onDone(true)
    }
}
