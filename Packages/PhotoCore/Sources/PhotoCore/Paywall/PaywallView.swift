import SwiftUI
import StoreKit

public struct PaywallBenefit: Identifiable, Sendable {
    public var id: String { text }
    public let systemImage: String
    public let text: String

    public init(systemImage: String, text: String) {
        self.systemImage = systemImage
        self.text = text
    }
}

/// Was auf der Bezahlseite einer App steht.
public struct PaywallContent: Sendable {
    public var headline: String
    public var subheadline: String?
    public var benefits: [PaywallBenefit]

    public init(headline: String, subheadline: String? = nil, benefits: [PaywallBenefit]) {
        self.headline = headline
        self.subheadline = subheadline
        self.benefits = benefits
    }
}

/// Ehrliche Bezahlseite: Preis und Laufzeit gut sichtbar, Schließen-Knopf immer da,
/// Zeitleiste für den Gratis-Test.
public struct PaywallView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    let content: PaywallContent
    let onClose: () -> Void

    @State private var selectedID: String?
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    public init(content: PaywallContent, onClose: @escaping () -> Void) {
        self.content = content
        self.onClose = onClose
    }

    private var purchases: Purchases { core.purchases }
    private var trialDays: Int { purchases.eligibleForTrial ? core.config.subscriptions.trialDays : 0 }
    private var selected: Product? {
        purchases.products.first { $0.id == (selectedID ?? purchases.config.yearlyID) }
    }
    private var selectedHasTrial: Bool { trialDays > 0 && selected?.id == purchases.config.yearlyID }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                VStack(spacing: 24) {
                    hero
                    benefits
                    if trialDays > 0 { TrialTimeline(days: trialDays) }
                    plans
                }
                .padding(.horizontal, 22)
                .padding(.top, 56)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) { bottomBar }

            Button {
                Haptics.tap()
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 40)
                    .background(.thinMaterial, in: Circle())
            }
            .padding(.leading, 16)
            .padding(.top, 8)
            .accessibilityLabel(L("common.close"))
        }
        .background(Color.screenBackground.ignoresSafeArea())
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(L("paywall.error.title"), isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button(L("common.ok"), role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var hero: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 76, height: 76)
                .background(theme.gradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: theme.accent.opacity(0.35), radius: 18, y: 8)
            Text(content.headline)
                .font(theme.font(.title, weight: .bold))
                .multilineTextAlignment(.center)
            if let subheadline = content.subheadline {
                Text(subheadline)
                    .font(theme.font(.body))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(content.benefits) { benefit in
                HStack(spacing: 14) {
                    Image(systemName: benefit.systemImage)
                        .font(.headline)
                        .foregroundStyle(theme.accent)
                        .frame(width: 34, height: 34)
                        .background(theme.accent.opacity(0.12), in: Circle())
                    Text(benefit.text).font(theme.font(.body))
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var plans: some View {
        if purchases.products.isEmpty {
            VStack(spacing: 12) {
                if purchases.isLoading {
                    ProgressView().padding()
                } else {
                    Text(L("paywall.unavailable"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button(L("common.retry")) { Task { await purchases.reloadProducts() } }
                        .buttonStyle(.secondary)
                    if purchases.canUseDeveloperUnlock {
                        Button(L("paywall.devUnlock")) {
                            purchases.setDeveloperUnlock(true)
                        }
                        .font(.footnote)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 10) {
                ForEach(orderedProducts, id: \.id) { product in
                    PlanRow(
                        product: product,
                        isYearly: product.id == purchases.config.yearlyID,
                        selected: product.id == (selectedID ?? purchases.config.yearlyID),
                        trialDays: product.id == purchases.config.yearlyID ? trialDays : 0
                    ) {
                        Haptics.tick()
                        selectedID = product.id
                    }
                }
            }
        }
    }

    private var orderedProducts: [Product] {
        [purchases.yearly, purchases.monthly, purchases.weekly].compactMap { $0 }
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            Button {
                Task { await buy() }
            } label: {
                if isPurchasing {
                    ProgressView().tint(theme.onAccent)
                } else {
                    Text(selectedHasTrial ? L("paywall.cta.trial", trialDays) : L("paywall.cta.start"))
                }
            }
            .buttonStyle(.primary)
            .disabled(selected == nil || isPurchasing)

            if let selected {
                Text(finePrint(for: selected))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 18) {
                Button(L("paywall.restore")) { Task { await purchases.restore() } }
                Button(L("paywall.terms")) { openURL(core.config.legal.terms) }
                Button(L("paywall.privacy")) { openURL(core.config.legal.privacy) }
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.bar)
    }

    private func finePrint(for product: Product) -> String {
        let period = PlanRow.periodName(product)
        if selectedHasTrial {
            return L("paywall.fine.trial", trialDays, product.displayPrice, period)
        }
        return L("paywall.fine.plain", product.displayPrice, period)
    }

    private func buy() async {
        guard let product = selected else { return }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let active = try await purchases.purchase(product)
            if active {
                Haptics.success()
                if selectedHasTrial {
                    await Reminders.scheduleTrialReminder(trialDays: trialDays, appName: core.config.displayName)
                }
                onClose()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct PlanRow: View {
    @Environment(\.theme) private var theme
    let product: Product
    let isYearly: Bool
    let selected: Bool
    let trialDays: Int
    let action: () -> Void

    static func periodName(_ product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else { return "" }
        switch period.unit {
        case .year: return L("period.year")
        case .month: return L("period.month")
        case .week: return L("period.week")
        case .day: return L("period.day")
        @unknown default: return ""
        }
    }

    private var title: String {
        guard let unit = product.subscription?.subscriptionPeriod.unit else { return product.displayName }
        switch unit {
        case .year: return L("plan.yearly")
        case .month: return L("plan.monthly")
        case .week: return L("plan.weekly")
        default: return product.displayName
        }
    }

    private var weeklyEquivalent: String? {
        guard isYearly else { return nil }
        return (product.price / 52).formatted(product.priceFormatStyle)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(selected ? theme.accent : .secondary)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(title).font(theme.font(.headline, weight: .semibold))
                        if isYearly {
                            Text(L("plan.popular"))
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(theme.onAccent)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(theme.gradient, in: Capsule())
                        }
                    }
                    if trialDays > 0 {
                        Text(L("plan.trialNote", trialDays)).font(.subheadline).foregroundStyle(theme.accent)
                    } else if let weeklyEquivalent {
                        Text(L("plan.perWeek", weeklyEquivalent)).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(product.displayPrice).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                    Text(Self.periodName(product)).font(.caption).foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .fill(Color.cardBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                            .strokeBorder(selected ? theme.accent : Color.clear, lineWidth: 2)
                    }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// "Heute: alles frei – Tag X: Erinnerung – Tag Y: Abo startet"
struct TrialTimeline: View {
    @Environment(\.theme) private var theme
    let days: Int

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 0) {
                row(icon: "lock.open.fill", title: L("trial.today.title"), detail: L("trial.today.detail"), isFirst: true)
                if days > 1 {
                    row(icon: "bell.fill", title: L("trial.reminder.title", days - 1), detail: L("trial.reminder.detail"))
                }
                row(icon: "star.fill", title: L("trial.start.title", days), detail: L("trial.start.detail"), isLast: true)
            }
        }
    }

    private func row(icon: String, title: String, detail: String, isFirst: Bool = false, isLast: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Image(systemName: icon)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 32, height: 32)
                    .background(theme.gradient, in: Circle())
                if !isLast {
                    Rectangle().fill(theme.accent.opacity(0.3)).frame(width: 3).frame(minHeight: 22)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .bold))
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(.bottom, isLast ? 0 : 12)
            Spacer(minLength: 0)
        }
    }
}
