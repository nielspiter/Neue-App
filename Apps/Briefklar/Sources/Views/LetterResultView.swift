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
    /// Rückfrage, die in diesem Ergebnis beantwortet ist.
    var question: String? = nil
    var asksLeft: Int = 0
    var onAsk: (String) -> Void = { _ in }
    /// Schließen; `true`, wenn der Brief gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var savedCase: LetterCase?
    @State private var showCase = false
    @State private var receivedAt = Date.now
    @State private var receiptConfirmed = false
    @State private var showCalendar = false

    private var plan: DeadlineRules.Plan {
        DeadlineRules.plan(for: analysis, receivedAt: receiptConfirmed ? receivedAt : nil)
    }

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
            .sheet(isPresented: $showCalendar) {
                if let date = plan.date {
                    CalendarSheet(title: T("calendar.title", analysis.subject), date: date,
                                  notes: analysis.deadline.description) { showCalendar = false }
                        .ignoresSafeArea()
                }
            }
            .onAppear {
                receivedAt = DeadlineRules.suggestedReceipt(letterDate: analysis.dateOfLetter, country: Letters.country)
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
                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer)
                }
                ScamCard(signs: ScamCheck.signs(for: analysis))
                if plan.asksForReceipt {
                    ReceiptCard(receivedAt: $receivedAt, confirmed: $receiptConfirmed, letterDate: analysis.dateOfLetter)
                }
                DeadlineBanner(
                    deadline: plan.date,
                    description: analysis.deadline.description,
                    urgency: analysis.urgencyLevel,
                    isEstimated: plan.isEstimated,
                    calculation: plan.calculation,
                    quote: analysis.deadline.quote,
                    onCalendar: { showCalendar = true }
                )
                PlainWordsCard(analysis: analysis)
                if !analysis.steps.isEmpty {
                    SectionHeader(T("result.steps"), trailing: T("result.steps.count", analysis.steps.count))
                    RoadmapView(steps: previewSteps)
                }
                Group {
                    FactsCard(amounts: analysis.amounts, references: analysis.references)
                    ReplyCard(analysis: analysis, onUsed: { badges.evaluate("replied", when: true) })
                    TermsCard(terms: analysis.terms)
                    HelpCard(help: analysis.help)
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "exclamationmark.bubble")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if !isDemo {
                    AskCard(asksLeft: asksLeft, suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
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
            let item = LetterCase(analysis: analysis, pages: pages, receivedAt: receiptConfirmed ? receivedAt : nil)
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
