import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fund mit Fahrplan: verhandeln, kaufen, behalten oder weiterverkaufen.
struct FindDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var find: Find

    @State private var tone: Tone = .friendly
    @State private var sheet: PriceSheet?
    @State private var confirmDelete = false
    @State private var toast: String?

    private let purpose = AppRecipe.purpose(OnboardingStore.load())

    enum PriceSheet: String, Identifiable {
        case asking, bought, sold
        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            if let analysis = find.analysis {
                VStack(alignment: .leading, spacing: 16) {
                    header(analysis)
                    if find.status == .passed {
                        passedCard
                    } else {
                        RoadmapView(steps: steps(analysis))
                    }
                    if find.status.isOpen { messageCard(analysis) }
                    if find.status.isBought { resultCard(analysis) }
                    if find.status.isOpen && !analysis.checks.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                Label(T("checks.title"), systemImage: "checklist")
                                    .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.accent)
                                CheckList(items: analysis.checks)
                            }
                        }
                    }
                    Text(T("detail.estimate")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .screenBackground()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { sheet = .asking } label: { Label(T("detail.edit.asking"), systemImage: "pencil") }
                    if find.status.isOpen {
                        Button(action: remindLater) { Label(T("detail.remind"), systemImage: "bell") }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(find)
                try? context.save()
                dismiss()
            }
        }
        .sheet(item: $sheet) { kind in
            PriceEntrySheet(
                title: T("sheet.\(kind.rawValue).title"),
                hint: T("sheet.\(kind.rawValue).hint"),
                confirm: T("sheet.\(kind.rawValue).confirm"),
                currency: find.currency,
                initial: initialValue(kind)
            ) { value in apply(kind, value: value) }
        }
        .overlay(alignment: .top) { ToastView(text: toast) }
    }

    // MARK: Teile

    private func header(_ analysis: BargainAnalysis) -> some View {
        HStack(alignment: .top, spacing: 14) {
            FindThumb(data: find.photo, size: 96)
            VStack(alignment: .leading, spacing: 8) {
                Text(find.title).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                VerdictStamp(verdict: find.verdict, compact: true)
                KeyValueRow(T("detail.asking"), value: Money.format(find.askingPrice, currency: find.currency))
                KeyValueRow(T("detail.market"), value: Money.range(analysis.market))
            }
        }
        .padding(.top, 8)
    }

    private func steps(_ analysis: BargainAnalysis) -> [RoadmapStep] {
        let status = find.status
        func state(done: Bool, current: Bool) -> RoadmapStep.Status { done ? .done : current ? .current : .upcoming }
        let offer = Money.format(find.offerPrice, currency: find.currency)
        var list = [
            RoadmapStep(id: "check", title: T("plan.check.title"), detail: T("plan.check.detail", find.verdict.title), state: .done),
            RoadmapStep(
                id: "haggle", title: T("plan.haggle.title"), detail: T("plan.haggle.detail", offer),
                state: state(done: status != .watching, current: status == .watching),
                actionTitle: T("plan.haggle.action"), action: { copyMessage(analysis) },
                secondaryTitle: T("plan.pass"), secondaryAction: { setStatus(.passed) }
            ),
            RoadmapStep(
                id: "buy", title: T("plan.buy.title"), detail: T("plan.buy.detail"),
                state: state(done: status.isBought, current: status == .negotiating),
                actionTitle: T("plan.buy.action"), action: { sheet = .bought },
                secondaryTitle: T("plan.pass"), secondaryAction: { setStatus(.passed) }
            )
        ]
        let resaleText = T("plan.after.detail", Money.format(Money.roundedToFriendly(Deal.bestPayout(analysis)), currency: find.currency))
        list.append(RoadmapStep(
            id: "after", title: T("plan.after.title"), detail: status == .kept ? T("plan.after.kept") : resaleText,
            state: state(done: status == .kept || status == .resold, current: status == .bought),
            actionTitle: purpose == .own ? T("plan.after.keep") : T("plan.after.sold"),
            action: { if purpose == .own { setStatus(.kept) } else { sheet = .sold } },
            secondaryTitle: purpose == .own ? T("plan.after.sold") : T("plan.after.keep"),
            secondaryAction: { if purpose == .own { sheet = .sold } else { setStatus(.kept) } }
        ))
        return list
    }

    private var passedCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("detail.passed.title"), systemImage: "xmark.circle.fill")
                    .font(theme.font(.headline, weight: .bold)).foregroundStyle(.secondary)
                Text(T("detail.passed.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(T("detail.passed.again")) { setStatus(.watching) }.buttonStyle(.secondary)
            }
        }
    }

    private func messageCard(_ analysis: BargainAnalysis) -> some View {
        let text = message(analysis)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("nego.title"), systemImage: "bubble.left.and.text.bubble.right.fill")
                    .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.accent)
                if find.verdict != .good {
                    Picker(T("nego.tone"), selection: $tone) {
                        ForEach(Tone.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Text(text)
                    .font(theme.font(.body))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .textSelection(.enabled)
                KeyValueRow(T("nego.max"), value: Money.format(Deal.walkAway(asking: find.askingPrice, analysis: analysis, purpose: purpose), currency: find.currency),
                            systemImage: "hand.raised.fill")
            }
        }
    }

    private func resultCard(_ analysis: BargainAnalysis) -> some View {
        let saved = Deal.savings(price: find.paidPrice, market: analysis.market)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("detail.bought.for", Money.format(find.paidPrice, currency: find.currency)))
                    .font(theme.font(.headline, weight: .bold))
                Label(saved >= 0 ? T("detail.saved", Money.format(saved, currency: find.currency))
                                 : T("detail.overpaid", Money.format(-saved, currency: find.currency)),
                      systemImage: saved >= 0 ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(saved >= 0 ? Verdict.cheaper : Verdict.dearer)
                if find.status == .resold {
                    let profit = find.soldPrice - find.paidPrice
                    KeyValueRow(T("detail.sold.for"), value: Money.format(find.soldPrice, currency: find.currency), systemImage: "banknote")
                    KeyValueRow(T("detail.difference"), value: Money.format(profit, currency: find.currency), systemImage: "arrow.left.arrow.right")
                }
            }
        }
    }

    // MARK: Aktionen

    private func message(_ analysis: BargainAnalysis) -> String {
        Deal.message(tone: tone, verdict: find.verdict, title: find.title,
                     offer: find.offerPrice > 0 ? find.offerPrice : Deal.openingOffer(asking: find.askingPrice, market: analysis.market),
                     currency: find.currency, points: analysis.hagglePoints)
    }

    private func copyMessage(_ analysis: BargainAnalysis) {
        UIPasteboard.general.string = message(analysis)
        Haptics.success()
        withAnimation { toast = T("nego.copied") }
        setStatus(.negotiating)
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation { toast = nil }
        }
    }

    /// "Später entscheiden": einmalige Erinnerung morgen um 18 Uhr.
    private func remindLater() {
        let id = "find-\(find.id.uuidString)"
        let title = find.title
        Task {
            guard await Reminders.requestPermission() else { return }
            await Reminders.scheduleOnce(id: id, afterDays: 1, hour: 18, title: T("remind.title"), body: T("remind.body", title))
            Haptics.success()
            withAnimation { toast = T("remind.set") }
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation { toast = nil }
        }
    }

    private func setStatus(_ status: FindStatus) {
        Haptics.tap()
        withAnimation(.spring) { find.status = status }
        try? context.save()
        evaluate()
    }

    private func initialValue(_ kind: PriceSheet) -> Double {
        switch kind {
        case .asking: return find.askingPrice
        case .bought: return find.offerPrice > 0 ? find.offerPrice : find.askingPrice
        case .sold: return find.analysis.map { Money.roundedToFriendly(Deal.bestPayout($0)) } ?? 0
        }
    }

    private func apply(_ kind: PriceSheet, value: Double) {
        Haptics.success()
        withAnimation(.spring) {
            switch kind {
            case .asking:
                find.askingPrice = value
                if let analysis = find.analysis { find.offerPrice = Deal.openingOffer(asking: value, market: analysis.market) }
            case .bought:
                find.paidPrice = value
                find.boughtAt = .now
                find.status = .bought
            case .sold:
                find.soldPrice = value
                find.soldAt = .now
                find.status = .resold
            }
        }
        try? context.save()
        evaluate()
    }

    private func evaluate() {
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
    }
}

/// Eingabe eines Betrags (verlangt, bezahlt, verkauft).
struct PriceEntrySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let title: String
    let hint: String
    let confirm: String
    let currency: String
    let initial: Double
    let onSave: (Double) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text(title).font(theme.heading(.title2))
                HStack(alignment: .firstTextBaseline) {
                    TextField("0", text: $text)
                        .keyboardType(.decimalPad)
                        .focused($focused)
                        .font(.system(size: 52, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                    Text(currency == "EUR" ? "€" : currency)
                        .font(.system(size: 34, weight: .bold, design: theme.fontDesign)).foregroundStyle(.secondary)
                }
                Text(hint).font(theme.font(.footnote)).foregroundStyle(.secondary)
                Spacer()
                Button(confirm) {
                    guard let value = Deal.parsePrice(text) else { return }
                    onSave(value)
                    dismiss()
                }
                .buttonStyle(.primary)
                .disabled(Deal.parsePrice(text) == nil)
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .onAppear {
                text = Deal.fieldText(initial)
                focused = true
            }
        }
        .presentationDetents([.medium])
        .environment(\.theme, theme)
    }
}
