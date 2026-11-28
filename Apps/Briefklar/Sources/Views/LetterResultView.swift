import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Wer schreibt, bis wann, was steht drin, was ist zu tun.
struct LetterResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: LetterAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn der Brief gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var savedCase: LetterCase?
    @State private var showCase = false

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    notRecognised
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedCase != nil) }
                }
            }
            .navigationDestination(isPresented: $showCase) {
                if let savedCase { LetterDetailView(item: savedCase) }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            if let first = images.first {
                Image(uiImage: first).resizable().scaledToFill()
                    .frame(width: 140, height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            }
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LetterHeader(analysis: analysis)
                    .padding(.top, 4)
                DeadlineBanner(
                    deadline: analysis.deadlineDate,
                    description: analysis.deadline.description,
                    urgency: analysis.urgencyLevel,
                    isEstimated: analysis.deadline.isEstimated
                )
                PlainWordsCard(analysis: analysis)
                if !analysis.steps.isEmpty {
                    SectionHeader(T("result.steps"), trailing: T("result.steps.count", analysis.steps.count))
                    RoadmapView(steps: previewSteps)
                }
                Group {
                    FactsCard(amounts: analysis.amounts, references: analysis.references)
                    ReplyCard(reply: analysis.reply, onUsed: { badges.evaluate("replied", when: true) })
                    TermsCard(terms: analysis.terms)
                    HelpCard(help: analysis.help)
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "exclamationmark.bubble")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                LegalNote()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                save()
            } label: {
                Label(savedCase == nil ? T("result.save") : T("result.open"), systemImage: "tray.and.arrow.down.fill")
            }
            .buttonStyle(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private var previewSteps: [RoadmapStep] {
        let states = Letters.roadmapStates(stepCount: analysis.steps.count, completed: 0)
        return analysis.steps.enumerated().map { index, step in
            RoadmapStep(id: "\(index)", title: step.title, detail: step.detail, state: states[index])
        }
    }

    /// Legt den Brief in "Meine Briefe" ab, plant Erinnerungen und öffnet den Fahrplan.
    private func save() {
        Haptics.tap()
        if savedCase == nil {
            let pages = images.compactMap { ImagePrep.uploadJPEG(ImagePrep.resized($0, maxSide: 1400)) }
            let item = LetterCase(analysis: analysis, pages: pages)
            context.insert(item)
            try? context.save()
            savedCase = item
            let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
            Achievements.evaluate(cases: all, badges: badges)
            Task { await Letters.scheduleReminders(for: item) }
        }
        showCase = true
    }
}
