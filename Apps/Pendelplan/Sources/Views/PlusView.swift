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

    /// Erste Zeile unter dem Knopf: wann abgebucht wird und wie viel. Erinnerung und Kündigung folgen im selben Block.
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

/// Bezahlseite von Alternio: ein festes, klar bezeichnetes Beispiel (Klassenfahrt 180 €, 60 zu 40), drei Sätze zum Nutzen, was
/// gratis bleibt, zwei Tarife, ein Knopf, ein Block zu Abbuchung, Erinnerung und Kündigung, alles an einer linken Kante.
/// Alles rollt in einem Stück, ohne festen Fuß: So verdeckt nichts
/// Preis oder Bedingungen, in keiner Sprache. Bei großer Schrift stehen Preise und Knopf direkt unter dem Titel.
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
    /// Das Angebot steht zuerst, die Tarife untereinander.
    private var large: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(spacing: 0) {
            FlowBar(leading: .close, onLeading: {
                Haptics.tap()
                onClose()
            })
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if large { offerFirst } else { exampleFirst }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, large ? 32 : 8)
            }
            .scrollBounceBehavior(.basedOnSize)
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

    /// Standardschrift: Bis zum Kaufknopf passt alles auf das erste Bild, auch auf Französisch und Polnisch.
    @ViewBuilder
    private var exampleFirst: some View {
        ScreenTitle(T("plus.title"))
        example.padding(.top, 6)
        houses.padding(.top, 14)
        benefits(["plus.b1", "plus.b2", "plus.b3"]).padding(.top, 14)
        freeNote.padding(.top, 16)
        offer.padding(.top, 10)
        buyButton.padding(.top, 12)
        terms.padding(.top, 12)
        links.padding(.top, 4)
    }

    /// Große Schrift: Titel, ein Nutzen, beide Preise und der Knopf auf dem ersten Bild. Titel und Tarife wachsen dafür nur
    /// bis `accessibility1`, der übrige Text eine Stufe weiter.
    @ViewBuilder
    private var offerFirst: some View {
        Group {
            ScreenTitle(T("plus.title"))
            benefits(["plus.b1"]).padding(.top, 8)
            offer.padding(.top, 14)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        buyButton.padding(.top, 12)
        Group {
            terms.padding(.top, 14)
            benefits(["plus.b2", "plus.b3"]).padding(.top, 20)
            example.padding(.top, 24)
            houses.padding(.top, 14)
            freeNote.padding(.top, 20)
            links.padding(.top, 8)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
                           height: large ? 128 : 100, roof: large ? 46 : 32)
    }

    private func benefits(_ keys: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(keys, id: \.self) { key in
                Text(T(key))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was gratis bleibt, vor den Preisen.
    private var freeNote: some View {
        Text(T("plus.free"))
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
                // Bei großer Schrift in einer Zeile, damit beide Tarife und der Knopf auf das erste Bild passen.
                let priceRow = large ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
                    : AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                priceRow {
                    Text(plan.price).font(Style.number(.title, weight: .medium)).layoutPriority(1)
                    Text(plan.isYearly ? T("plus.inYear") : T("plus.inMonth")).foregroundStyle(Style.mute)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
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

    /// Zwei Absätze: zuerst die Abbuchung und die Erinnerung davor (wenn sie zugesagt werden kann), dann Verlängerung und
    /// Kündigung.
    @ViewBuilder
    private var terms: some View {
        if let selected {
            let charge = PlusPlan.finePrint(priceLine: selected.priceLine, trialDays: selected.trialDays, today: store.today)
            let reminder = PlusPlan.reminderText(trialDays: selected.trialDays, promise: promise)
            let sample = showsSamples ? CoreText.current("paywall.fine.sample") : nil
            VStack(alignment: .leading, spacing: 6) {
                Text([charge, reminder].compactMap { $0 }.joined(separator: " ")).foregroundStyle(Style.ink)
                Text([T("plus.renews"), sample].compactMap { $0 }.joined(separator: " "))
            }
            .font(Style.text(large ? .subheadline : .footnote))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// In einer Reihe, wenn alle drei in voller Größe hineinpassen, sonst untereinander. Nie einzeln verkleinert.
    private var links: some View {
        Group {
            if large {
                VStack(alignment: .leading, spacing: 0) { linkButtons(isFixed: false) }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 14) { linkButtons(isFixed: true) }
                    VStack(alignment: .leading, spacing: 0) { linkButtons(isFixed: false) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func linkButtons(isFixed: Bool) -> some View {
        link("paywall.restore", isFixed: isFixed) { Task { await restore() } }
        link("paywall.terms", isFixed: isFixed) { openURL(core.config.legal.terms) }
        link("paywall.privacy", isFixed: isFixed) { openURL(core.config.legal.privacy) }
    }

    private func link(_ key: String, isFixed: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(CoreText.current(key))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: isFixed, vertical: true)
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
