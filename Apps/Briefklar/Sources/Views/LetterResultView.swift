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
                    CalendarSheet(title: T(plan.isEstimated ? "calendar.title.open" : "calendar.title", analysis.subject), date: date,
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
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LetterHeader(analysis: analysis)
                    .padding(.top, 4)
                // Das Wichtigste in einem Satz ganz oben, die Frage nach dem Ankunftstag klein darunter.
                OneSentenceCard(sentence: analysis.inOneSentence)
                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer)
                }
                ScamCard(signs: ScamCheck.signs(for: analysis))
                if plan.asksForReceipt || otherPlans.contains(where: \.asksForReceipt) {
                    ReceiptCard(receivedAt: $receivedAt, confirmed: $receiptConfirmed, letterDate: analysis.dateOfLetter)
                }
                DeadlineBanner(
                    deadline: plan.date,
                    description: analysis.deadline.description,
                    urgency: analysis.urgencyLevel,
                    isEstimated: plan.isEstimated,
                    calculation: plan.calculation,
                    quote: analysis.deadline.quote,
                    onCalendar: { showCalendar = true },
                    kindLabel: analysis.otherDeadlines.isEmpty ? nil : Letters.deadlineKindLabel(analysis.deadline.kind),
                    missingQuote: plan.missingQuote,
                    onReply: analysis.reply.needed ? { withAnimation { reader.scrollTo("reply", anchor: .top) } } : nil
                )
                // Weitere Fristen getrennt, je mit eigener Stelle und Rechnung.
                ForEach(Array(zip(analysis.otherDeadlines, otherPlans).enumerated()), id: \.offset) { _, pair in
                    DeadlineBanner(deadline: pair.1.date, description: pair.0.description, urgency: analysis.urgencyLevel,
                                   isEstimated: pair.1.isEstimated, calculation: pair.1.calculation, quote: pair.0.quote,
                                   kindLabel: Letters.deadlineKindLabel(pair.0.kind), missingQuote: pair.1.missingQuote)
                }
                PlainWordsCard(analysis: analysis, showsSentence: false)
                if !analysis.steps.isEmpty {
                    SectionHeader(T("result.steps"), trailing: T("result.steps.count", analysis.steps.count))
                    RoadmapView(steps: previewSteps)
                }
                Group {
                    FactsCard(amounts: analysis.amounts, references: analysis.references)
                        .id("facts")
                    ReplyCard(analysis: analysis, onUsed: { badges.evaluate("replied", when: true) })
                        .id("reply")
                    TermsCard(terms: analysis.terms)
                    HelpCard(help: analysis.help)
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "exclamationmark.bubble")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if !isDemo || ScreenshotSupport.showsAsk {
                    AskCard(asksLeft: max(asksLeft, ScreenshotSupport.showsAsk ? 2 : 0),
                            suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
                        .id("ask")
                }
                if isDemo { DemoPill() }
                LegalNote()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .task {
            // Nur für Bildschirmfotos (`-shotFocus ask|facts|deadlines`).
            guard let focus = ScreenshotSupport.focus else { return }
            try? await Task.sleep(for: .milliseconds(500))
            reader.scrollTo(focus, anchor: .top)
        }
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

    private var otherPlans: [DeadlineRules.Plan] {
        analysis.otherDeadlines.map {
            DeadlineRules.plan(for: $0, letterDate: analysis.dateOfLetter, receivedAt: receiptConfirmed ? receivedAt : nil)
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
