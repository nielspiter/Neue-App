import SwiftUI
import StoreKit
import PhotoCore

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis auf den Monat umgerechnet, zum Vergleichen; nil beim Monatsabo.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { CoreText.current(isYearly ? "plan.yearly" : "plan.monthly") }
    /// „29,99 € pro Jahr“
    var priceLine: String { isYearly ? T("plus.perYear", price) : T("plus.perMonth", price) }

    /// Tag der ersten Abbuchung.
    static func chargeDay(after days: Int, from today: CivilDay) -> CivilDay { today.adding(days: max(days, 0)) }

    /// Der eine Satz unter dem Knopf: wann abgebucht wird, wie viel und wie man kündigt.
    static func finePrint(priceLine: String, trialDays: Int, today: CivilDay) -> String {
        guard trialDays > 0 else { return T("plus.fine", priceLine) }
        return T("plus.fine.trial", Fmt.day(chargeDay(after: trialDays, from: today)), priceLine)
    }

    /// Der Satz zur Erinnerung; nil, wenn keine zugesagt werden kann.
    static func reminderText(trialDays: Int, promise: Reminders.Promise) -> String? {
        guard trialDays > 1 else { return nil }
        switch promise {
        case .sure: return T("plus.reminder")
        case .ifAllowed: return T("plus.reminder.ask")
        case .none: return nil
        }
    }
}

/// Bezahlseite von Alternio. Oben die zwei Häuser mit dem eigenen offenen Betrag (oder einem deutlich bezeichneten
/// Beispiel): So sieht aus, was Plus klärt. Darunter drei Sätze, zwei Tarife, ein Knopf, ein Satz zu Abbuchung und
/// Kündigung. Käufe laufen über `core.purchases`; ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct PlusView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        var text = ""
    }

    private var purchases: Purchases { core.purchases }
    /// Bei großer Schrift bleibt unten nur der Knopf stehen, der Satz und die Links laufen mit.
    private var large: Bool { typeSize >= .xxxLarge }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    VStack(alignment: .leading, spacing: 0) {
                        benefits
                            .padding(.top, 22)
                        planList
                            .padding(.top, 20)
                        if large {
                            fine
                                .padding(.top, 16)
                            links
                                .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, Style.gutter)
                }
                .padding(.bottom, 26)
            }
            .scrollBounceBehavior(.basedOnSize)
            BottomBar {
                buyButton
                if !large {
                    fine
                    links
                }
            }
        }
        .timecardBackground()
        .statusBarCover(sky)
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: notice.text.isEmpty ? nil : Text(notice.text),
                  dismissButton: .cancel(Text(T("common.ok"))))
        }
    }

    // MARK: Kopf mit den zwei Häusern

    private var isExample: Bool { ExpenseBalance(store.data.expenses).debtor == nil }
    private var expenses: [Expense] { isExample ? ExpenseSample.items(today: store.today) : store.data.expenses }
    private var debtor: ParentRole { ExpenseBalance(expenses).debtor ?? .other }
    private var sky: Color { Style.homeTint(debtor) }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptics.tap()
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .frame(width: Style.tap, height: Style.tap, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(CoreText.current("common.close"))
            .padding(.horizontal, Style.gutter)
            VStack(alignment: .leading, spacing: 8) {
                ScreenTitle(T("plus.title"))
                Text(example)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 2)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            TwoHomes(me: .init(name: T("bar.me"), amount: Money2.format(ExpenseBalance.advanced(expenses, by: .me))),
                     other: .init(name: store.name(.other), amount: Money2.format(ExpenseBalance.advanced(expenses, by: .other))),
                     debtor: debtor, caption: T("expenses.laidout"))
        }
        .sky(sky)
    }

    /// „Beispiel: 24,50 € von Jana an dich“ bzw. der eigene Stand ohne „Beispiel“.
    private var example: String {
        let line = Money2.format(abs(ExpenseBalance(expenses).cents)) + " " + ExpenseText.flow(debtor, other: store.name(.other))
        return isExample ? T("sample.tag") + ": " + line : line
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            benefit(T("plus.b1"), T("plus.b1.sub"))
            benefit(T("plus.b2"), T("plus.b2.sub"))
            benefit(T("plus.b3"), T("plus.b3.sub"))
        }
    }

    private func benefit(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
            Text(detail).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Tarife

    @ViewBuilder
    private var planList: some View {
        if !plans.isEmpty {
            VStack(spacing: 8) {
                ForEach(plans) { plan in planRow(plan) }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 80)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("plus.noprices"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
                if purchases.canUseDeveloperUnlock {
                    Button(CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .frame(minHeight: Style.tap)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func planRow(_ plan: PlusPlan) -> some View {
        let isOn = plan.id == selected?.id
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        let shape = RoundedRectangle(cornerRadius: Style.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(plan.title).font(Style.text(.body, weight: .semibold))
                    if plan.trialDays > 0 {
                        Text(TN("plus.trial", plan.trialDays)).font(Style.text(.subheadline))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: large ? .leading : .trailing, spacing: 1) {
                    Text(plan.priceLine).font(Style.number(.body))
                    if let perMonth = plan.perMonth {
                        Text(T("plus.equals", perMonth)).font(Style.number(.subheadline, weight: .regular)).foregroundStyle(Style.mute)
                    }
                }
            }
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 60)
            .overlay(shape.stroke(isOn ? Style.ink : Style.line, lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Knopf, Satz und Links

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Style.onInk)
            } else {
                Text(buyTitle)
            }
        }
        .buttonStyle(BlockButtonStyle.ink)
        .disabled(selected == nil || isBuying)
    }

    private var buyTitle: String {
        guard let selected, selected.trialDays > 0 else { return CoreText.current("paywall.cta.start") }
        return TN("plus.cta.trial", selected.trialDays)
    }

    @ViewBuilder
    private var fine: some View {
        if let selected {
            VStack(alignment: large ? .leading : .center, spacing: 2) {
                Text([PlusPlan.finePrint(priceLine: selected.priceLine, trialDays: selected.trialDays, today: store.today),
                      PlusPlan.reminderText(trialDays: selected.trialDays, promise: promise)].compactMap { $0 }.joined(separator: " "))
                if showsSamples { Text(CoreText.current("paywall.fine.sample")) }
            }
            .font(Style.text(.footnote))
            .foregroundStyle(Style.mute)
            .multilineTextAlignment(large ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var links: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 14))
        return layout {
            link("paywall.restore") { Task { await restore() } }
            link("paywall.terms") { openURL(core.config.legal.terms) }
            link("paywall.privacy") { openURL(core.config.legal.privacy) }
        }
    }

    private func link(_ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(CoreText.current(key))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink)
                .lineLimit(large ? nil : 1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: large ? Style.tap : 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Preise und Kauf

    /// Nur im Testbau und nur für das Bildschirmfoto der Bezahlseite (`-showPaywall YES`).
    private var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var plans: [PlusPlan] {
        if showsSamples { return samplePlans }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                   perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var samplePlans: [PlusPlan] {
        let config = purchases.config
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(LanguageSettings.locale)) }
        return [
            PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                     perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
        ]
    }

    private var selected: PlusPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    private func buy() async {
        guard let plan = selected, let product = plan.product, !isBuying else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    // Kennung wie im Kern: Es gibt nie zwei Erinnerungen an denselben Gratis-Test.
                    await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: plan.trialDays),
                                                 title: core.config.displayName, body: CoreText.current("trial.notification"))
                }
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), text: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), text: error.localizedDescription)
        }
    }

    private func restore() async {
        switch await purchases.restorePurchases() {
        case .restored:
            Haptics.success()
        case .notFound:
            notice = Notice(title: CoreText.current("paywall.restore.none.title"), text: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            notice = Notice(title: CoreText.current("paywall.restore.unreachable"))
        case .cancelled:
            break
        }
    }
}
