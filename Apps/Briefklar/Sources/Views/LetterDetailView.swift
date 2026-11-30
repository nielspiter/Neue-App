import SwiftUI
import SwiftData
import PhotoCore

/// Ein gespeicherter Brief: Frist, Fahrplan zum Abhaken, Erklärung, Antwort, Notizen, Originalseiten.
struct LetterDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Bindable var item: LetterCase

    @State private var editDeadline = false
    @State private var showPages = false
    @State private var confirmDelete = false
    @State private var showCalendar = false

    private var analysis: LetterAnalysis? { item.analysis }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let analysis {
                    LetterHeader(analysis: analysis)
                    if item.isClosed { closedBanner }
                    DeadlineBanner(
                        deadline: item.deadline,
                        description: analysis.deadline.description,
                        urgency: item.urgency,
                        isEstimated: !item.deadlineConfirmed,
                        onEdit: { editDeadline = true },
                        calculation: calculation(analysis),
                        quote: analysis.deadline.quote,
                        onCalendar: item.isClosed ? nil : { showCalendar = true },
                        kindLabel: analysis.otherDeadlines.isEmpty ? nil : Letters.deadlineKindLabel(analysis.deadline.kind),
                        missingQuote: item.deadline == nil && DeadlineRules.plan(for: analysis, receivedAt: item.receivedAt).missingQuote
                    )
                    // Weitere Fristen im selben Brief, je mit eigener Stelle und Rechnung.
                    ForEach(Array(analysis.otherDeadlines.enumerated()), id: \.offset) { _, other in
                        let plan = DeadlineRules.plan(for: other, letterDate: analysis.dateOfLetter, receivedAt: item.receivedAt)
                        DeadlineBanner(deadline: plan.date, description: other.description, urgency: item.urgency,
                                       isEstimated: plan.isEstimated, calculation: plan.calculation, quote: other.quote,
                                       kindLabel: Letters.deadlineKindLabel(other.kind), missingQuote: plan.missingQuote)
                    }
                    if item.deadline != nil && !item.isClosed {
                        Toggle(isOn: $item.remindersOn) {
                            Label(T("detail.reminders"), systemImage: "bell.badge")
                                .font(theme.font(.subheadline))
                        }
                        .tint(theme.accent)
                        .onChange(of: item.remindersOn) { _, _ in
                            try? context.save()
                            Task { await Letters.scheduleReminders(for: item) }
                        }
                    }
                    if !item.steps.isEmpty {
                        SectionHeader(T("detail.plan"), trailing: Letters.stepsLeftText(item))
                        RoadmapView(steps: roadmap)
                        if item.completedSteps > 0 && !item.isClosed {
                            Button(T("detail.undo"), action: undoStep)
                                .font(theme.font(.footnote, weight: .semibold))
                                .tint(.secondary)
                        }
                    }
                    Group {
                        ScamCard(signs: ScamCheck.signs(for: analysis))
                        PlainWordsCard(analysis: analysis)
                        FactsCard(amounts: analysis.amounts, references: analysis.references)
                        ReplyCard(analysis: analysis, onUsed: { badges.evaluate("replied", when: true) })
                        TermsCard(terms: analysis.terms)
                        HelpCard(help: analysis.help)
                    }
                    Group {
                        notesCard
                        if !item.pages.isEmpty { pagesCard }
                        LegalNote()
                        closeButtons
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .screenBackground()
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editDeadline) {
            DeadlineEditor(item: item) {
                try? context.save()
                Task { await Letters.scheduleReminders(for: item) }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showCalendar) {
            if let date = item.deadline {
                CalendarSheet(title: T(item.deadlineIsOpen ? "calendar.title.open" : "calendar.title", item.title), date: date,
                              notes: item.analysis?.deadline.description ?? "") { showCalendar = false }
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(isPresented: $showPages) {
            PagesViewer(pages: item.pages) { showPages = false }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                Letters.cancelReminders(for: item)
                context.delete(item)
                try? context.save()
                dismiss()
            }
        }
    }

    /// Rechnung nur zeigen, solange die Frist nicht von Hand geändert wurde.
    private func calculation(_ analysis: LetterAnalysis) -> String {
        let plan = DeadlineRules.plan(for: analysis, receivedAt: item.receivedAt)
        guard let planned = plan.date, let deadline = item.deadline,
              Calendar.current.isDate(planned, inSameDayAs: deadline) else { return "" }
        return plan.calculation
    }

    private var closedBanner: some View {
        Label(T("detail.closed.banner", (item.closedAt ?? .now).formatted(date: .abbreviated, time: .omitted)),
              systemImage: "checkmark.seal.fill")
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(.green)
    }

    private var roadmap: [RoadmapStep] {
        let steps = item.steps
        let states = Letters.roadmapStates(stepCount: steps.count, completed: item.isClosed ? steps.count : item.completedSteps)
        return steps.enumerated().map { index, step in
            RoadmapStep(
                id: "\(index)", title: step.title, detail: step.detail, state: states[index],
                actionTitle: index == steps.count - 1 ? T("detail.step.finish") : T("detail.step.done"),
                action: { completeStep() }
            )
        }
    }

    private var notesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("detail.notes"), systemImage: "note.text")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(theme.accent)
                TextField(T("detail.notes.placeholder"), text: $item.notes, axis: .vertical)
                    .font(theme.font(.subheadline))
                    .lineLimit(2...8)
            }
        }
    }

    private var pagesCard: some View {
        Button { showPages = true } label: {
            Card {
                HStack(spacing: 10) {
                    ForEach(Array(item.pages.prefix(4).enumerated()), id: \.offset) { _, page in
                        PageThumb(data: page, width: 40)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("detail.pages")).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("detail.pages.count", item.pages.count)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var closeButtons: some View {
        VStack(spacing: 10) {
            if item.isClosed {
                Button(T("detail.reopen")) {
                    item.closedAt = nil
                    item.completedSteps = max(0, item.steps.count - 1)
                    try? context.save()
                    Task { await Letters.scheduleReminders(for: item) }
                }
                .buttonStyle(.secondary)
            } else {
                Button(T("detail.close")) { close() }
                    .buttonStyle(.secondary)
            }
            Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
                .font(theme.font(.footnote, weight: .semibold))
        }
        .padding(.top, 8)
    }

    private func completeStep() {
        Haptics.success()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            item.completedSteps = min(item.completedSteps + 1, item.steps.count)
        }
        if item.completedSteps >= item.steps.count {
            close()
        } else {
            try? context.save()
        }
    }

    private func undoStep() {
        withAnimation { item.completedSteps = max(0, item.completedSteps - 1) }
        try? context.save()
    }

    private func close() {
        item.completedSteps = item.steps.count
        item.closedAt = .now
        try? context.save()
        Letters.cancelReminders(for: item)
        core.notePositiveMoment()
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
    }
}

/// Frist ändern oder bestätigen (z. B. nach dem Datum auf dem Umschlag).
struct DeadlineEditor: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: LetterCase
    let onSave: () -> Void

    @State private var date = Date()
    @State private var hasDeadline = true
    @State private var received = Date()
    @State private var loaded = false

    private var usesReceipt: Bool {
        guard let analysis = item.analysis else { return false }
        return analysis.deadline.hasPeriod && analysis.deadline.basis == "after_receipt"
    }

    var body: some View {
        NavigationStack {
            Form {
                if usesReceipt, let analysis = item.analysis {
                    Section {
                        DatePicker(T("receipt.date"), selection: $received, in: min(analysis.dateOfLetter ?? .distantPast, .now)...Date.now,
                                   displayedComponents: .date)
                            .tint(theme.accent)
                            .onChange(of: received) { _, new in
                                guard loaded else { return }
                                if let end = DeadlineRules.plan(for: analysis, receivedAt: new).date { date = end }
                            }
                    } footer: {
                        Text(T("editor.receipt.footer", DeadlineRules.periodText(amount: Int(analysis.deadline.periodAmount.rounded()), unit: analysis.deadline.periodUnit)))
                    }
                }
                Section {
                    Toggle(T("editor.has"), isOn: $hasDeadline).tint(theme.accent)
                    if hasDeadline {
                        DatePicker(T("editor.date"), selection: $date, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(theme.accent)
                    }
                } footer: {
                    Text(T("editor.footer"))
                }
            }
            .navigationTitle(T("editor.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("editor.save")) {
                        item.deadline = hasDeadline ? date : nil
                        item.deadlineConfirmed = true
                        if usesReceipt { item.receivedAt = received }
                        onSave()
                        dismiss()
                    }
                }
            }
            .onAppear {
                hasDeadline = true
                date = item.deadline ?? Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
                received = item.receivedAt ?? DeadlineRules.suggestedReceipt(letterDate: item.analysis?.dateOfLetter, country: Letters.country)
                DispatchQueue.main.async { loaded = true }
            }
        }
    }
}

/// Originalseiten zum Durchblättern.
struct PagesViewer: View {
    let pages: [Data]
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            TabView {
                ForEach(Array(pages.enumerated()), id: \.offset) { _, data in
                    if let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .padding()
                    }
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .background(Color.black.opacity(0.92).ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close"), action: onClose)
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}
