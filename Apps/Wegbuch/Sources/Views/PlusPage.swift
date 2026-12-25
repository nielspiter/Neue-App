import SwiftUI
import StoreKit
import PhotoCore

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis auf den Monat umgerechnet; nil beim Monatsabo.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { CoreText.current(isYearly ? "plan.yearly" : "plan.monthly") }
    /// „44,99 € im Jahr“
    var priceLine: String { isYearly ? T("pay.year", price) : T("pay.month", price) }

    /// Der eine Satz unter dem Knopf: wann abgebucht wird, wie viel und wie man kündigt.
    static func finePrint(priceLine: String, trialDays: Int, now: Date = .now, calendar: Calendar = .current) -> String {
        guard trialDays > 0 else { return T("pay.fine", priceLine) }
        let day = calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("pay.fine.trial", day.dayMonthName, priceLine)
    }

    /// Beispielpreise nur im Testbau und nur für Bildschirmfotos.
    @MainActor
    static var showsSamples: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "showPaywall") || defaults.string(forKey: "shotStage") != nil
        #else
        return false
        #endif
    }

    /// Jahr zuerst; leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [PlusPlan] {
        if showsSamples { return samples(purchases.config) }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            let monthly: Decimal = yearly.price / 12
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice.keptTogether,
                                   perMonth: monthly.formatted(yearly.priceFormatStyle).keptTogether,
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice.keptTogether, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private static func samples(_ config: SubscriptionConfig) -> [PlusPlan] {
        func money(_ amount: Double) -> String {
            amount.formatted(.currency(code: "EUR").locale(WegLanguage.locale)).keptTogether
        }
        return [
            PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                     perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil,
                     trialDays: 0, product: nil)
        ]
    }
}

/// Bezahlseite: oben die eigenen Gratis-Fahrten dieses Monats als Felder, die sich füllen. Darunter drei Sätze, zwei Tarife,
/// ein Knopf, ein Satz zu Abbuchung und Kündigung. Käufe laufen über `core.purchases`; ohne Antwort von Apple gibt es
/// keinen Preis und keinen Kauf.
struct PlusPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(LogbookStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var notice: Notice?
    @State private var remindable = false

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        var text = ""
    }

    private var purchases: Purchases { core.purchases }
    /// Bei großer Schrift bleibt unten nur der Knopf stehen, der Satz und die Links laufen mit.
    private var large: Bool { typeSize >= .xxxLarge }
    private let tone = PanelTone.missing

    var body: some View {
        let plans = PlusPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    VStack(alignment: .leading, spacing: 0) {
                        benefit(T("pay.b1"))
                        benefit(T("pay.b2"))
                        benefit(T("pay.b3"))
                        planList(plans, selected: selected)
                            .padding(.top, 18)
                        if large {
                            fine(selected).padding(.top, 16)
                            links.padding(.top, 8)
                        }
                    }
                    .wegMargin()
                    .padding(.top, 14)
                }
                .padding(.bottom, 26)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 8) {
                buyButton(selected)
                if !large {
                    fine(selected)
                    links
                }
            }
            .wegMargin()
            .padding(.top, 6)
            .padding(.bottom, 6)
            .background(W.bg)
            .wegTopFade()
        }
        .background {
            // Beim Ziehen nach unten bleibt die Kopffläche geschlossen.
            VStack(spacing: 0) {
                tone.fill.frame(height: 260)
                W.bg
            }
            .ignoresSafeArea()
        }
        .wegStatusBar(tone.fill)
        .task { await purchases.loadProducts() }
        .task {
            let promise: Reminders.Promise = await Reminders.promise()
            if case .none = promise { remindable = false } else { remindable = true }
        }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: notice.text.isEmpty ? nil : Text(notice.text),
                  dismissButton: .cancel(Text(T("common.close"))))
        }
    }

    // MARK: Kopf

    private var header: some View {
        let limit = Rules.freeTripsPerMonth
        let used = min(store.tripsThisMonth(), limit)
        return VStack(alignment: .leading, spacing: 0) {
            WegCloseButton(color: tone.ink, action: onClose)
            Text(T("pay.title")).weg(.screenTitle).foregroundStyle(tone.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FreeTripCells(used: used, limit: limit, tone: tone)
                .padding(.top, 16)
            Text(T("pay.used", used, limit)).weg(.note).foregroundStyle(tone.note)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        .wegMargin()
        .padding(.top, 4)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.fill)
    }

    private func benefit(_ text: String) -> some View {
        Text(text).weg(.bodyStrong).foregroundStyle(W.fg)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { WegRule() }
    }

    // MARK: Tarife

    @ViewBuilder
    private func planList(_ plans: [PlusPlan], selected: PlusPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 8) {
                ForEach(plans) { plan in planRow(plan, isOn: plan.id == selected?.id) }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 80)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(CoreText.current("paywall.unavailable")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                WegTextButton(title: CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                if purchases.canUseDeveloperUnlock {
                    WegTextButton(title: CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func planRow(_ plan: PlusPlan, isOn: Bool) -> some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        // Beim Jahresabo steht der Monatspreis groß, der Jahrespreis gleich daneben; beim Monatsabo nur einer.
        let big: String = T("pay.month", plan.perMonth ?? plan.price)
        return Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(plan.title).weg(.rowTitle)
                    if plan.isYearly { Text(plan.priceLine).weg(.note).foregroundStyle(W.mute) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(big).weg(.figure)
            }
            .foregroundStyle(W.fg)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .frame(minHeight: 56)
            .overlay(shape.strokeBorder(isOn ? W.fg : W.stroke, lineWidth: isOn ? 2.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Knopf, Satz und Links

    private func buyButton(_ plan: PlusPlan?) -> some View {
        let days: Int = plan?.trialDays ?? 0
        let title: String = days > 0 ? T("pay.cta", days) : CoreText.current("paywall.cta.start")
        return Button { Task { await buy(plan) } } label: {
            if isBuying {
                ProgressView().tint(W.bg)
            } else {
                Text(title)
            }
        }
        .buttonStyle(WegButtonStyle())
        .disabled(plan == nil || isBuying)
    }

    @ViewBuilder
    private func fine(_ plan: PlusPlan?) -> some View {
        if let plan {
            let print: String = PlusPlan.finePrint(priceLine: plan.priceLine, trialDays: plan.trialDays)
            let reminder: String = plan.trialDays > 1 && remindable ? " " + T("pay.reminder") : ""
            let sample: String = PlusPlan.showsSamples ? " " + CoreText.current("paywall.fine.sample") : ""
            Text(print + reminder + sample).weg(.small).foregroundStyle(W.mute)
                .multilineTextAlignment(large ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var links: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            link("paywall.restore") { Task { await restore() } }
            link("paywall.terms") { openURL(core.config.legal.terms) }
            link("paywall.privacy") { openURL(core.config.legal.privacy) }
        }
    }

    private func link(_ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(CoreText.current(key)).weg(.small).underline().foregroundStyle(W.fg)
                .lineLimit(large ? nil : 1)
                .minimumScaleFactor(0.7)
                .frame(minHeight: large ? 44 : 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buy(_ plan: PlusPlan?) async {
        guard let plan, let product = plan.product, !isBuying else { return }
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

/// Die Gratis-Fahrten des Monats als Reihe von Feldern: gefüllt = eingetragen, leer = noch frei.
struct FreeTripCells: View {
    let used: Int
    let limit: Int
    let tone: PanelTone

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<limit, id: \.self) { index in
                let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
                shape.fill(index < used ? tone.ink : Color.clear)
                    .overlay(shape.strokeBorder(tone.ink, lineWidth: 1.5))
                    .frame(maxWidth: .infinity, minHeight: 34, maxHeight: 34)
            }
        }
        .accessibilityHidden(true)
    }
}
