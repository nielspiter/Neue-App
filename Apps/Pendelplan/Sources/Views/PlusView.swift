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

    /// Beispielpreise für Bildschirmfotos.
    @MainActor
    static func samples(_ config: SubscriptionConfig) -> [PlusPlan] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(LanguageSettings.locale)) }
        return [
            PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                     perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
        ]
    }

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

/// Bezahlseite von Alternio: ein festes, klar bezeichnetes Beispiel (Klassenfahrt 180 €, 60 zu 40), drei Sätze zum Nutzen, zwei
/// Tarife, ein Knopf, ein Satz zu Abbuchung und Kündigung. Bei großer Schrift stehen Preise, Knopf und dieser Satz oben.
/// Käufe laufen über `core.purchases`; ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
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
    /// Kein fester Fuß: alles rollt, das Angebot steht zuerst.
    private var large: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(spacing: 0) {
            FlowBar(leading: .close, onLeading: {
                Haptics.tap()
                onClose()
            })
            if large { scrolling } else { fixed }
        }
        .pageBackground()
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

    private var fixed: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(T("plus.title"))
                    example.padding(.top, 8)
                    houses.padding(.top, 18)
                    benefits.padding(.top, 8)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            BottomBar {
                offer
                buyButton
                fine
                links
            }
        }
    }

    private var scrolling: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(T("plus.title"))
                offer
                buyButton
                fine
                example.padding(.top, 14)
                houses
                benefits
                links
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 32)
        }
    }

    // MARK: Beispiel

    private var sample: Expense { ExpenseSample.items(today: store.today)[0] }

    private var example: some View {
        let give = T("plus.example.give", store.name(.other), Money2.short(sample.balanceCents))
        var text = AttributedString(T("plus.example", Money2.short(sample.amountCents)) + " ")
        var strong = AttributedString(give)
        strong.foregroundColor = Style.homeBText
        strong.font = Style.text(.body, weight: .semibold)
        text.append(strong)
        return Text(text)
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var houses: some View {
        let mine = ExpenseBalance.share([sample], of: .me)
        let theirs = ExpenseBalance.share([sample], of: .other)
        return ShareHouses(me: .init(weight: mine, label: T("expenses.share.mine"), value: Money2.short(mine)),
                           other: .init(weight: theirs, label: T("expenses.share.other", store.name(.other)), value: Money2.short(theirs)),
                           height: 128)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(["plus.b1", "plus.b2", "plus.b3"], id: \.self) { key in
                Text(T(key))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: Style.tap, alignment: .leading)
                    .rowRule()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("plus.free"))
                if let selected, let reminder = PlusPlan.reminderText(trialDays: selected.trialDays, promise: promise) { Text(reminder) }
            }
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
        }
    }

    // MARK: Tarife

    @ViewBuilder
    private var offer: some View {
        if !plans.isEmpty {
            let layout = large ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                ForEach(plans) { plan in card(plan) }
            }
            .fixedSize(horizontal: false, vertical: true)
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 80)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("plus.noprices"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                TextButton(CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                if purchases.canUseDeveloperUnlock {
                    TextButton(CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func card(_ plan: PlusPlan) -> some View {
        let isOn = plan.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Style.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(plan.title).font(Style.text(.body, weight: .semibold)).keepsWords(plan.title, width: 230)
                    Spacer(minLength: 4)
                    RadioMark(isOn: isOn)
                }
                Text(plan.price).font(Style.number(.title, weight: .medium)).lineLimit(1).minimumScaleFactor(0.6)
                Text(plan.isYearly ? T("plus.inYear") : T("plus.inMonth")).foregroundStyle(Style.mute)
                Text(plan.perMonth.map { T("plus.equals", $0) } ?? T("plus.monthly.cancel")).foregroundStyle(Style.mute)
                if plan.trialDays > 0 {
                    Text(TN("plus.trial", plan.trialDays)).fontWeight(.semibold).padding(.top, 4)
                } else if plans.contains(where: { $0.trialDays > 0 }) {
                    Text(T("plus.notrial")).fontWeight(.semibold).padding(.top, 4)
                }
            }
            .font(Style.number(.subheadline))
            .foregroundStyle(Style.ink)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay(shape.strokeBorder(isOn ? Style.ink : Style.quiet, lineWidth: isOn ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Knopf, Satz und Links

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying { ProgressView().tint(Style.onInk) } else { Text(buyTitle) }
        }
        .buttonStyle(.ink)
        .disabled(selected == nil || isBuying)
    }

    /// „7 Tage gratis testen“ bzw. „Für 3,99 € pro Monat starten“.
    private var buyTitle: String {
        guard let selected else { return CoreText.current("paywall.cta.start") }
        return selected.trialDays > 0 ? TN("plus.cta.trial", selected.trialDays) : T("plus.cta.price", selected.priceLine)
    }

    @ViewBuilder
    private var fine: some View {
        if let selected {
            VStack(alignment: large ? .leading : .center, spacing: 2) {
                Text(PlusPlan.finePrint(priceLine: selected.priceLine, trialDays: selected.trialDays, today: store.today))
                if showsSamples { Text(CoreText.current("paywall.fine.sample")) }
            }
            .font(Style.text(large ? .subheadline : .footnote))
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
                .frame(minHeight: Style.tap)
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
        if showsSamples { return PlusPlan.samples(purchases.config) }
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
