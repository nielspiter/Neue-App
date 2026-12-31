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

    /// „44,99 € im Jahr“
    var priceLine: String { isYearly ? T("pay.year", price) : T("pay.month", price) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Der eine Satz unter dem Knopf: wann abgebucht wird, wie viel und wie man kündigt.
    static func finePrint(priceLine: String, trialDays: Int, now: Date = WegClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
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
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.textPrice.keptTogether,
                                   perMonth: Money.store(monthly, style: yearly.priceFormatStyle).keptTogether,
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.textPrice.keptTogether, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private static func samples(_ config: SubscriptionConfig) -> [PlusPlan] {
        func money(_ amount: Double) -> String {
            amount.formatted(.currency(code: "EUR").locale(WegLanguage.numbers)).keptTogether
        }
        return [
            PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                     perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil,
                     trialDays: 0, product: nil)
        ]
    }
}

/// Bezahlseite: die Gratis-Fahrten dieses Monats als fünfzehn Stücke, darunter das Band ohne Ende, dann zwei Tarife, ein Knopf
/// und ein Satz zu Abbuchung und Kündigung. Käufe laufen über `core.purchases`; ohne Antwort von Apple gibt es keinen Preis
/// und keinen Kauf. Auf kleinen iPhones und bei großer Schrift stehen Preise und Knopf fest, der Rest rollt.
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
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let plans = PlusPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if large || geo.size.height < 700 { compactPage(plans, selected) } else { page(plans, selected) }
        }
        .background(W.bg.ignoresSafeArea())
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

    private func page(_ plans: [PlusPlan], _ selected: PlusPlan?) -> some View {
        WegPage(T("pay.title"), onLeave: onClose) {
            VStack(alignment: .leading, spacing: 0) {
                freePart().padding(.top, 20)
                plusPart().padding(.top, 18)
                Text(T("pay.text")).wegNote().padding(.top, 14)
                planList(plans, selected: selected).padding(.top, 26)
            }
            .wegMargin()
        } foot: {
            VStack(spacing: 8) {
                buyButton(selected)
                fine(selected)
                links
            }
            .padding(.bottom, -8)
        }
    }

    /// Schließen, Titel, beide Abos und der Knopf stehen fest, dazwischen rollt der Rest. In größter Schrift stehen die
    /// Bedingungen zuerst.
    private func compactPage(_ plans: [PlusPlan], _ selected: PlusPlan?) -> some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                WegRoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                Text(T("pay.title")).wegTitle()
            }
            .fixedSize(horizontal: false, vertical: true)
            .wegMargin()
            .padding(.top, large ? 8 : 14)
            WholeBlocksScroll {
                if large { fine(selected).wegMargin().padding(.top, 12) }
                freePart(band: 36).wegMargin().padding(.top, large ? 24 : 12)
                plusPart(band: 36).wegMargin().padding(.top, large ? 18 : 12)
                Text(T("pay.text")).wegNote().wegMargin().padding(.top, 10)
                if large { links.wegMargin().padding(.top, 12) }
                Color.clear.frame(height: 8)
            }
            VStack(spacing: 0) {
                WegRule()
                VStack(spacing: 0) {
                    planList(plans, selected: selected, compact: true)
                    buyButton(selected).padding(.top, 6)
                    // Größte Schrift: Betrag und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                    if large, let selected {
                        Text(selected.renewalLine).weg(.small).foregroundStyle(W.fg)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 6)
                            .accessibilityIdentifier("paywall.renewal")
                    }
                    if !large {
                        fine(selected).padding(.top, 6)
                        links
                    }
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .wegMargin()
                .padding(.bottom, large ? 10 : 0)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .wegScreen()
    }

    // MARK: Gratis und mit Abo

    private func freePart(band: CGFloat = 44) -> some View {
        let limit = Rules.freeTripsPerMonth
        let used = min(store.tripsThisMonth(), limit)
        return VStack(alignment: .leading, spacing: 8) {
            pair(T("pay.free"), T("pay.count", used, limit, WegClock.now.monthName))
            FreeTripCells(used: used, limit: limit, height: band)
        }
    }

    private func plusPart(band: CGFloat = 44) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            pair(T("pay.with"), T("pay.unlimited"))
            RoadBlock(kind: .booked(.business))
                .frame(height: band)
                .padding(.trailing, -40)
        }
    }

    private func pair(_ title: String, _ value: String) -> some View {
        let name = Text(title).weg(.bodyStrong).foregroundStyle(W.fg)
        let detail = Text(value).weg(.note).foregroundStyle(W.mute)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                name.fixedSize()
                Spacer(minLength: 8)
                detail.fixedSize()
            }
            VStack(alignment: .leading, spacing: 1) {
                name
                detail
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Tarife

    @ViewBuilder
    private func planList(_ plans: [PlusPlan], selected: PlusPlan?, compact: Bool = false) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 0) {
                ForEach(plans) { plan in
                    if plan.id != plans.first?.id { WegRule() }
                    planRow(plan, isOn: plan.id == selected?.id, compact: compact)
                }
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

    /// Der Jahrespreis groß, wie er abgebucht wird; der Monatswert steht klein dabei.
    private func planRow(_ plan: PlusPlan, isOn: Bool, compact: Bool) -> some View {
        Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            HStack(spacing: 12) {
                Group {
                    if compact { compactPrice(plan) } else if plan.isYearly { yearly(plan) } else { monthly(plan) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                radio(isOn)
            }
            .foregroundStyle(W.fg)
            .multilineTextAlignment(.leading)
            .padding(.vertical, compact ? 6 : 10)
            .frame(minHeight: compact ? 52 : 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Der volle Preis in einer Zeile, darunter klein der Monatswert: So passen beide Abos und der Knopf auf jedes iPhone.
    private func compactPrice(_ plan: PlusPlan) -> some View {
        let price = Text(plan.price).font(W.font(large ? .bodyStrong : .figure))
        let unit = Text(verbatim: " " + T(plan.isYearly ? "pay.unit.year" : "pay.unit.month")).font(W.font(.body))
        return VStack(alignment: .leading, spacing: 0) {
            (price + unit)
            if let perMonth = plan.perMonth { Text(verbatim: "(" + T("pay.month", perMonth) + ")").weg(.small).foregroundStyle(W.mute) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private func yearly(_ plan: PlusPlan) -> some View {
        let unit = Text(T("pay.unit.year")).foregroundColor(W.fg)
        let month = Text(plan.perMonth.map { " (" + T("pay.month", $0).keptTogether + ")" } ?? "").foregroundColor(W.mute)
        return VStack(alignment: .leading, spacing: 0) {
            Text(plan.price).weg(.price)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            (unit + month).weg(.body).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func monthly(_ plan: PlusPlan) -> some View {
        let price = Text(plan.price).font(W.font(.figure))
        let unit = Text(verbatim: " " + T("pay.unit.month")).font(W.font(.body))
        return (price + unit).fixedSize(horizontal: false, vertical: true)
    }

    private func radio(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? W.ac : W.hole, lineWidth: isOn ? 9 : 2)
            .frame(width: 28, height: 28)
            .accessibilityHidden(true)
    }

    // MARK: Knopf, Satz und Links

    private func buyButton(_ plan: PlusPlan?) -> some View {
        let days: Int = plan?.trialDays ?? 0
        let title: String = days > 0 ? T("pay.cta", days) : CoreText.current("paywall.cta.start")
        return Button { Task { await buy(plan) } } label: {
            if isBuying {
                ProgressView().tint(W.mute)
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

    /// Drei Links in genau einer Schriftgröße: kurze Wörter nebeneinander; passen sie nicht, umbrechend, nie verkleinert.
    @ViewBuilder
    private var links: some View {
        if large {
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    restoreLink.fixedSize()
                    Spacer(minLength: 0)
                    termsLink.fixedSize()
                    Spacer(minLength: 0)
                    privacyLink.fixedSize()
                }
                FlowLayout(spacing: 18) {
                    restoreLink
                    termsLink
                    privacyLink
                }
            }
        }
    }

    private var restoreLink: some View {
        link(T("pay.link.restore"), spoken: "paywall.restore") { Task { await restore() } }
    }

    private var termsLink: some View {
        link(T("pay.link.terms"), spoken: "paywall.terms") { openURL(core.config.legal.terms) }
    }

    private var privacyLink: some View {
        link(T("pay.link.privacy"), spoken: "paywall.privacy") { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, spoken: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).weg(large ? .body : .small).foregroundStyle(W.fg)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CoreText.current(spoken))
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

/// Die Gratis-Fahrten des Monats als Reihe von Stücken: gefüllt = eingetragen, blass = noch frei.
struct FreeTripCells: View {
    let used: Int
    let limit: Int
    var height: CGFloat = 44

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<limit, id: \.self) { index in
                RoadBlock(kind: index < used ? .booked(.business) : .ahead, corner: 5)
                    .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
            }
        }
        .accessibilityHidden(true)
    }
}
