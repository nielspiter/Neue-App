import SwiftUI
import SwiftData
import PhotoCore

/// Ein Schaden: Fahrplan bis zur fertigen Reparatur, Angebots-Check oder Anleitung zum Selbermachen.
struct CaseDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: RepairCase

    @State private var showAddQuote = false
    @State private var showFinish = false

    private var analysis: RepairAnalysis? { item.analysis }
    private var isTenant: Bool { AppRecipe.isTenant }

    private var steps: [Planner.Step] {
        guard let analysis else { return [] }
        return Planner.steps(path: item.path, analysis: analysis, isTenant: isTenant)
    }

    private var completed: Set<String> {
        Planner.completed(steps, done: item.doneSteps, quotes: item.quotes, checkedDIY: item.checkedDIY,
                          diyStepCount: analysis?.diy.steps.count ?? 0, isFinished: item.isDone)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                if let analysis {
                    if item.isDone { doneCard(analysis) }
                    if analysis.diyAllowed && !item.isDone { pathPicker }
                    SectionHeader(T("case.plan"), trailing: "\(completed.count)/\(steps.count)")
                    RoadmapView(steps: roadmapSteps)
                    if !analysis.safety.immediateActions.isEmpty && !completed.contains("secure") {
                        ImmediateActionsCard(safety: analysis.safety)
                    }
                    if isTenant && !item.isDone { LandlordCard(item: item, analysis: analysis) }
                    switch item.path {
                    case .pro:
                        QuotesCard(item: item, estimate: analysis.proCost, expected: QuoteCheck.expectedItems(analysis),
                                   onAdd: { showAddQuote = true })
                        questionsCard(analysis)
                    case .diy:
                        shoppingCard(analysis)
                        guideCard(analysis)
                    case .open:
                        DIYComparison(analysis: analysis)
                    }
                    ReportCard(item: item, analysis: analysis)
                    Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .contentMargins(.bottom, 72, for: .scrollContent)
        .screenBackground()
        .navigationTitle(T("case.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddQuote) {
            AddQuoteSheet(expected: analysis.map(QuoteCheck.expectedItems) ?? []) { quote in
                item.quotes.append(quote)
                persist()
            }
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showFinish) {
            FinishSheet(item: item) { cost in
                item.finalCost = cost
                item.doneAt = .now
                persist()
                Haptics.success()
            }
            .presentationDetents([.large])
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            CaseThumb(photo: item.photo, category: item.category, size: 76)
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    SeverityPill(severity: item.severity)
                    if let analysis {
                        Text(Money.range(analysis.proCost)).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    private var pathPicker: some View {
        Picker(T("case.path"), selection: Binding(
            get: { item.path == .open ? RepairPath.open.rawValue : item.path.rawValue },
            set: { item.path = RepairPath(rawValue: $0) ?? .open; persist() }
        )) {
            Text(T("case.path.open")).tag(RepairPath.open.rawValue)
            Text(T("case.path.diy")).tag(RepairPath.diy.rawValue)
            Text(T("case.path.pro")).tag(RepairPath.pro.rawValue)
        }
        .pickerStyle(.segmented)
    }

    private func doneCard(_ analysis: RepairAnalysis) -> some View {
        let saved = Ledger.savings(path: item.path, isDone: true, finalCost: item.finalCost, analysis: analysis)
        return Card(padding: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("case.done"), systemImage: "checkmark.seal.fill")
                    .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.accent)
                KeyValueRow(T("case.done.cost"), value: Euro.amount(item.finalCost, currency: analysis.proCost.currency))
                if saved > 0 {
                    KeyValueRow(T("case.done.saved"), value: Euro.approx(saved, currency: analysis.proCost.currency))
                }
                Button(T("case.reopen")) {
                    item.doneAt = nil
                    persist()
                }
                .font(theme.font(.footnote))
            }
        }
    }

    // MARK: Fahrplan

    private var roadmapSteps: [RoadmapStep] {
        let current = Planner.current(steps, completed: completed)
        return steps.map { step in
            let state: RoadmapStep.Status = completed.contains(step.id) ? .done : step.id == current?.id ? .current : .upcoming
            let handler = state == .current ? stepAction(step) : nil
            return RoadmapStep(id: step.id, title: step.title, detail: step.detail, state: state,
                               actionTitle: handler?.0, action: handler?.1)
        }
    }

    private func stepAction(_ step: Planner.Step) -> (String, () -> Void)? {
        switch step.id {
        case "decide":
            return (T("case.path.diy"), { item.path = .diy; persist() })
        case "quotes":
            return (T("quote.add"), { showAddQuote = true })
        case "guide":
            return nil
        case "finish":
            return (T("case.finish"), { showFinish = true })
        default:
            return (T("case.markDone"), { markDone(step.id) })
        }
    }

    private func markDone(_ id: String) {
        Haptics.tick()
        item.doneSteps.insert(id)
        persist()
    }

    // MARK: Profi

    private func questionsCard(_ analysis: RepairAnalysis) -> some View {
        TitledCard(title: T("case.questions"), systemImage: "questionmark.bubble.fill") {
            Text(T("case.questions.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            BulletList(items: analysis.questionsForPro, symbol: "questionmark.circle.fill")
            ShareLink(item: questionsText(analysis)) {
                Label(T("case.questions.share"), systemImage: "square.and.arrow.up")
            }
            .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    private func questionsText(_ analysis: RepairAnalysis) -> String {
        ([T("case.questions.header", item.title)] + analysis.questionsForPro.map { "• " + $0 }).joined(separator: "\n")
    }

    // MARK: Selbermachen

    private func shoppingCard(_ analysis: RepairAnalysis) -> some View {
        TitledCard(title: T("case.shop"), systemImage: "cart.fill") {
            if !analysis.diy.tools.isEmpty {
                Text(T("case.tools")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                BulletList(items: analysis.diy.tools, symbol: "wrench.adjustable.fill")
            }
            if !analysis.diy.materials.isEmpty {
                Text(T("case.materials")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                BulletList(items: analysis.diy.materials, symbol: "shippingbox.fill")
            }
            KeyValueRow(T("case.shop.budget"), value: Euro.range(analysis.diy.costLow, analysis.diy.costHigh, currency: analysis.proCost.currency))
            ShareLink(item: (analysis.diy.tools + analysis.diy.materials).map { "☐ " + $0 }.joined(separator: "\n")) {
                Label(T("case.shop.share"), systemImage: "square.and.arrow.up")
            }
            .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    private func guideCard(_ analysis: RepairAnalysis) -> some View {
        TitledCard(title: T("case.guide"), systemImage: "list.number") {
            Text(T("case.guide.sub", Euro.duration(minutes: analysis.diy.minutes))).font(theme.font(.footnote)).foregroundStyle(.secondary)
            ForEach(Array(analysis.diy.steps.enumerated()), id: \.offset) { index, text in
                Button {
                    Haptics.tick()
                    if item.checkedDIY.contains(index) { item.checkedDIY.remove(index) } else { item.checkedDIY.insert(index) }
                    persist()
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: item.checkedDIY.contains(index) ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(item.checkedDIY.contains(index) ? theme.accent : .secondary)
                        Text(T("case.guide.step", index + 1, text))
                            .font(theme.font(.subheadline))
                            .foregroundStyle(item.checkedDIY.contains(index) ? .secondary : .primary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item.checkedDIY.contains(index) ? .isSelected : [])
            }
            if !analysis.diy.stopIf.isEmpty {
                Divider()
                Text(T("result.stopIf")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                BulletList(items: analysis.diy.stopIf, symbol: "hand.raised.fill", tint: .red)
                Button(T("case.switchPro")) { item.path = .pro; persist() }
                    .font(theme.font(.footnote, weight: .semibold))
            }
        }
    }

    private func persist() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<RepairCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
    }
}

/// Angebots-Check: eingetragene Angebote im Vergleich zur geschätzten Spanne.
struct QuotesCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var item: RepairCase
    let estimate: PriceEstimate
    var expected: [String] = []
    let onAdd: () -> Void

    var body: some View {
        TitledCard(title: T("quote.title"), systemImage: "doc.text.magnifyingglass") {
            Text(T("quote.sub", Money.range(estimate))).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if item.quotes.isEmpty {
                Text(T("quote.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            } else {
                let best = QuoteCheck.best(item.quotes, estimate: estimate)
                ForEach(item.quotes) { quote in
                    row(quote, isBest: item.quotes.count > 1 && quote.id == best?.id)
                }
            }
            Button(action: onAdd) { Label(T("quote.add"), systemImage: "plus") }
                .buttonStyle(.secondary)
            Label(T("quote.neutral"), systemImage: "hand.raised.square")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func row(_ quote: Quote, isBest: Bool) -> some View {
        let verdict = QuoteCheck.verdict(amount: quote.amount, estimate: estimate)
        let tint: Color = verdict == .fair ? .green : verdict == .high ? .orange : .red
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(quote.company.isEmpty ? T("quote.unnamed") : quote.company).font(theme.font(.subheadline, weight: .semibold))
                if isBest { InfoPill(T("quote.best"), systemImage: "star.fill", tint: theme.accent) }
                Spacer()
                Text(Euro.amount(quote.amount, currency: estimate.currency)).font(theme.font(.headline, weight: .bold)).monospacedDigit()
            }
            Label(verdict.title, systemImage: verdict == .fair ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(theme.font(.caption, weight: .semibold)).foregroundStyle(tint)
            Text(verdict.detail).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            let missing = QuoteCheck.missing(in: quote, expected: expected)
            if !missing.isEmpty {
                Label(T("quote.missing", missing.joined(separator: ", ")), systemImage: "questionmark.square.dashed")
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button(T("quote.delete"), role: .destructive) {
                item.quotes.removeAll { $0.id == quote.id }
                try? context.save()
            }
        }
    }
}

/// Schadensmeldung an den Vermieter, fertig zum Teilen.
struct LandlordCard: View {
    @Environment(\.theme) private var theme
    let item: RepairCase
    let analysis: RepairAnalysis

    var body: some View {
        TitledCard(title: T("landlord.title"), systemImage: "envelope.fill") {
            Text(T("landlord.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ShareLink(item: message) {
                Label(T("landlord.share"), systemImage: "square.and.arrow.up")
            }
            .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    private var message: String {
        T("landlord.msg", item.title, analysis.issue.summary,
          item.createdAt.formatted(date: .long, time: .omitted))
    }
}

/// Angebot eintragen.
struct AddQuoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Posten, die in einem Angebot stehen sollten; der Nutzer hakt ab, was drinsteht.
    var expected: [String] = []
    let onSave: (Quote) -> Void
    @State private var company = ""
    @State private var amount: Double?
    @State private var included: Set<String> = []

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("quote.company"), text: $company)
                    .textContentType(.organizationName)
                TextField(T("quote.amount"), value: $amount, format: .number)
                    .keyboardType(.decimalPad)
                Section {
                    Text(T("quote.hint")).font(.footnote).foregroundStyle(.secondary)
                }
                if !expected.isEmpty {
                    Section {
                        ForEach(expected, id: \.self) { name in
                            Toggle(name, isOn: Binding(
                                get: { included.contains(name) },
                                set: { on in if on { included.insert(name) } else { included.remove(name) } }
                            ))
                        }
                    } header: {
                        Text(T("quote.items.title"))
                    } footer: {
                        Text(T("quote.items.footer"))
                    }
                }
            }
            .navigationTitle(T("quote.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(Quote(company: company.trimmingCharacters(in: .whitespaces), amount: amount ?? 0,
                                     included: expected.isEmpty ? nil : expected.filter { included.contains($0) }))
                        dismiss()
                    }
                    .disabled((amount ?? 0) <= 0)
                }
            }
        }
    }
}

/// Reparatur abschließen und tatsächliche Kosten eintragen.
struct FinishSheet: View {
    @Environment(\.dismiss) private var dismiss
    let item: RepairCase
    let onSave: (Double) -> Void
    @State private var cost: Double?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("finish.cost"), value: $cost, format: .number)
                        .keyboardType(.decimalPad)
                } footer: {
                    Text(item.path == .diy ? T("finish.hint.diy") : T("finish.hint.pro"))
                }
                if item.path == .pro, !item.quotes.isEmpty {
                    Section(T("finish.fromQuote")) {
                        ForEach(item.quotes) { quote in
                            Button("\(quote.company.isEmpty ? T("quote.unnamed") : quote.company): \(Euro.amount(quote.amount))") {
                                cost = quote.amount
                            }
                        }
                    }
                }
            }
            .navigationTitle(T("case.finish"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(max(0, cost ?? 0))
                        dismiss()
                    }
                }
            }
        }
    }
}
