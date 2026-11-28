import SwiftUI
import PhotoCore

/// Ursachen-Check: neun kurze Fragen, das Ergebnis ändert sich live mit.
struct CauseCheckView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Bindable var spot: Spot
    let onSave: () -> Void

    @State private var answers: [String: CauseCheck.Answer] = [:]

    private var ranked: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: spot.latestAnalysis?.causes ?? [], answers: answers)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("cc.intro")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(CauseCheck.questions.enumerated()), id: \.element.id) { index, question in
                        questionCard(index: index, question: question)
                    }
                    if !ranked.isEmpty {
                        ReportCard(title: T("cc.result")) {
                            CauseBars(ranked: ranked)
                            if let top = ranked.first {
                                Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("cc.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        spot.causeAnswers = answers
                        Haptics.success()
                        onSave()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
            .onAppear { answers = spot.causeAnswers }
        }
    }

    private func questionCard(index: Int, question: CauseCheck.Question) -> some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: question.systemImage)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(index + 1). \(question.title)").font(theme.font(.subheadline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(question.hint).font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                HStack(spacing: 6) {
                    option(.yes, question: question)
                    option(.no, question: question)
                    option(.unknown, question: question)
                }
            }
        }
    }

    private func option(_ answer: CauseCheck.Answer, question: CauseCheck.Question) -> some View {
        let selected = answers[question.id] == answer
        return Button {
            answers[question.id] = selected ? nil : answer
            Haptics.tick()
        } label: {
            Text(T("cc.answer.\(answer.rawValue)"))
                .font(theme.font(.subheadline, weight: selected ? .bold : .regular))
                .frame(maxWidth: .infinity, minHeight: 40)
                .foregroundStyle(selected ? theme.onAccent : Color.primary)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(selected ? theme.accent : Color.secondary.opacity(0.1)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Mängelanzeige an den Vermieter: fertiger Text zum Anpassen und Teilen.
struct LetterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let spot: Spot
    let onSent: () -> Void

    @State private var text = ""
    @State private var deadlineDays = 14

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("letter.intro.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Picker(T("letter.deadline"), selection: $deadlineDays) {
                        Text(T("letter.days", "7")).tag(7)
                        Text(T("letter.days", "14")).tag(14)
                        Text(T("letter.days", "21")).tag(21)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: deadlineDays) { _, _ in text = build() }
                    TextEditor(text: $text)
                        .font(.system(.callout, design: .serif))
                        .frame(minHeight: 380)
                        .padding(8)
                        .cardSurface()
                    ShareLink(item: text) {
                        Label(T("letter.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.primary)
                    if let photo = spot.latest?.photo, let image = UIImage(data: photo) {
                        ShareLink(item: Image(uiImage: image), preview: SharePreview(spot.title, image: Image(uiImage: image))) {
                            Label(T("letter.photo"), systemImage: "photo")
                        }
                        .buttonStyle(.secondary)
                    }
                    Button(T("letter.markSent")) {
                        onSent()
                        Haptics.success()
                        dismiss()
                    }
                    .buttonStyle(.secondary)
                    Text(T("letter.legal")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("letter.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
            .onAppear { if text.isEmpty { text = build() } }
        }
    }

    private func build() -> String {
        let analysis = spot.latestAnalysis
        let description = (analysis?.defectDescription.isEmpty == false ? analysis?.defectDescription : analysis?.finding.summary) ?? ""
        return DefectLetter.text(DefectLetter.Input(
            roomTitle: spot.room.title,
            label: spot.label,
            description: description,
            firstSeen: spot.first?.date ?? spot.createdAt,
            photoCount: spot.checks.count,
            trend: spot.trend,
            areaCm2: spot.latest?.areaCm2 ?? 0,
            deadlineDays: deadlineDays
        ))
    }
}
