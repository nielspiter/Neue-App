import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, wie es auf dem Auszug steht. Beträge kommen fertig von Apple; nur im Testbau für Bildschirmfotos gibt es Beispielpreise.
struct PaywallOffer: Identifiable {
    let id: String
    let isYearly: Bool
    /// Betrag, den Apple abbucht.
    let price: String
    /// Jahrespreis geteilt durch zwölf, zum Vergleichen.
    let perMonth: String?
    /// „0,00 €“ in der Währung des Abos.
    let zero: String
    let trialDays: Int
    var product: Product? = nil

    /// Tag der ersten Abbuchung nach dem Gratis-Test und Tag der Erinnerung davor, nach derselben Regel wie die Mitteilung.
    func chargeDay(from now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
    }

    func reminderDay(from now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: now) ?? now
    }

    @MainActor static func all(_ core: CoreServices) -> [PaywallOffer] {
        #if DEBUG
        if usesSamples(core) { return samples(core.config.subscriptions) }
        #endif
        let purchases = core.purchases
        return [purchases.yearly, purchases.monthly].compactMap { $0 }.map { product in
            let isYearly = product.id == core.config.subscriptions.yearlyID
            let style = product.priceFormatStyle
            return PaywallOffer(id: product.id, isYearly: isYearly, price: product.displayPrice,
                                perMonth: isYearly ? (product.price / 12).formatted(style) : nil,
                                zero: Decimal(0).formatted(style), trialDays: purchases.trialDays(for: product), product: product)
        }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-showPaywall YES`), wenn der Simulator keine oder fremde Preise liefert.
    @MainActor static func usesSamples(_ core: CoreServices) -> Bool {
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        if core.purchases.products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return core.purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
    }

    static func samples(_ config: SubscriptionConfig) -> [PaywallOffer] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(LichtLanguage.locale)) }
        return [
            PaywallOffer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice),
                         perMonth: money(config.sampleYearlyPrice / 12), zero: money(0), trialDays: config.trialDays),
            PaywallOffer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice),
                         perMonth: nil, zero: money(0), trialDays: 0)
        ]
    }
    #endif
}

/// Bezahlseite als Auszug: was bei dir weg kann, die zwei Abos, dann die Posten mit Datum und die Summe, die heute fällig ist.
/// Preis, Abbuchungstag und Kündigung stehen je einmal da. Ersetzt die Seite des Kerns, der Kauf selbst läuft über dessen `Purchases`.
struct StatementPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    let onClose: () -> Void

    @State private var chosenID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var isLoading = true
    @State private var promise: Reminders.Promise = .ifAllowed
    @State private var note: RestoreNote?

    var body: some View {
        let offers = PaywallOffer.all(core)
        let offer = offers.first { $0.id == chosenID } ?? offers.first
        StatementPage(title: T("paywall.headline"), trailing: AnyView(CloseCross(action: onClose)), allowsBack: false,
                      foot: AnyView(foot(offer))) {
            Text(T("paywall.sub")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true)
            DashRule().padding(.top, 14).padding(.bottom, 4)
            own
            if let offer {
                ForEach(offers) { plan($0, on: $0.id == offer.id) }
                DashRule().padding(.vertical, 4)
                postings(offer)
                small
            } else if isLoading {
                ProgressView().frame(maxWidth: .infinity).padding(.vertical, 40)
            } else {
                Text(CoreText.current("paywall.unavailable")).textRole(.body).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            }
        }
        .task { await load() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .saldoDialog(Binding(get: { note != nil }, set: { if !$0 { note = nil } }), title: note?.title ?? "", message: note?.message ?? "")
    }

    // MARK: Teile

    /// Echte Zahlen aus der eigenen Mediathek. Ohne Durchsicht oder ohne Fund steht hier nichts.
    @ViewBuilder private var own: some View {
        let count = store.report?.proposedCount ?? 0
        if count > 0 {
            LedgerRow(title: T("pay.own"), value: Fmt.number(count), minHeight: 42)
            LedgerRow(title: T("pay.own.free"), value: Fmt.number(min(count, store.freeLeft)), minHeight: 42)
            DashRule().padding(.vertical, 4)
        }
    }

    private func plan(_ offer: PaywallOffer, on: Bool) -> some View {
        Button { chosenID = offer.id } label: {
            HStack(spacing: 12) {
                Circle().strokeBorder(on ? LStyle.ac : LStyle.leader, lineWidth: on ? 7 : 1.5).frame(width: 22, height: 22)
                    .accessibilityHidden(true)
                LedgerRow(title: T(offer.isYearly ? "pay.yearly" : "pay.monthly"), value: offer.price,
                          note: offer.perMonth.map { T("pay.perMonth", $0) }, strong: on, minHeight: 50)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier(offer.isYearly ? "paywall.yearly" : "paywall.monthly")
    }

    /// „Heute … 0,00 €“, Erinnerung und erste Abbuchung mit Datum, darunter die Summe.
    @ViewBuilder private func postings(_ offer: PaywallOffer) -> some View {
        let now = CoreClock.now
        let renewal = T(offer.isYearly ? "pay.everyYear" : "pay.everyMonth")
        if offer.trialDays > 0 {
            LedgerRow(title: T("pay.today.trial", offer.trialDays), value: offer.zero, minHeight: 42)
            if offer.trialDays > 1, promise != .none {
                LedgerRow(title: Fmt.dayMonthLong(offer.reminderDay(from: now)), value: T("pay.reminder"),
                          note: promise == .ifAllowed ? T("pay.reminder.ask") : nil, minHeight: 42)
            }
            LedgerRow(title: T("pay.from", Fmt.dayMonthLong(offer.chargeDay(from: now))), value: offer.price, note: renewal, strong: true, minHeight: 42)
        } else {
            let next = Calendar.current.date(byAdding: offer.isYearly ? .year : .month, value: 1, to: now) ?? now
            LedgerRow(title: T("pay.today"), value: offer.price, minHeight: 42)
            LedgerRow(title: T("pay.from", Fmt.dayMonthLong(next)), value: offer.price, note: renewal, strong: true, minHeight: 42)
        }
        DashRule().padding(.vertical, 6)
        TotalRow(title: T("pay.due"), value: offer.trialDays > 0 ? offer.zero : offer.price).padding(.top, 6)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("pay.fine"))
            Text(T("kern.paywall.free"))
            #if DEBUG
            if PaywallOffer.usesSamples(core) { Text(CoreText.current("paywall.fine.sample")) }
            #endif
        }
        .textRole(.note).foregroundStyle(LStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }

    private func foot(_ offer: PaywallOffer?) -> some View {
        VStack(spacing: 4) {
            Button { Task { if offer == nil { await load() } else { await buy(offer) } } } label: {
                Group {
                    if isBuying { ProgressView().tint(LStyle.onFill) } else { Text(buttonTitle(offer)) }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle())
            .disabled(isBuying || (offer == nil && isLoading))
            .accessibilityIdentifier("paywall.buy")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 22) { links }
                VStack(spacing: 0) { links }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func buttonTitle(_ offer: PaywallOffer?) -> String {
        guard let offer else { return T("pay.retry") }
        return offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : CoreText.current("paywall.cta.start")
    }

    @ViewBuilder private var links: some View {
        footLink(CoreText.current("paywall.restore")) { Task { await restore() } }.disabled(isRestoring)
        footLink(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }
        footLink(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func footLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).textRole(.note).foregroundStyle(LStyle.sub).lineLimit(1).fixedSize()
                .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func load() async {
        isLoading = true
        await core.purchases.loadProducts()
        isLoading = false
    }

    private func buy(_ offer: PaywallOffer?) async {
        // Beispielpreise lassen sich nicht kaufen.
        guard let offer, let product = offer.product, !isBuying else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                await remind(offer)
                onClose()
            case .pending:
                note = RestoreNote(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            note = RestoreNote(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
        }
    }

    /// Erinnerung vor dem Ende des Gratis-Tests, an genau dem Tag, der auf der Seite steht.
    private func remind(_ offer: PaywallOffer) async {
        guard offer.trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: "core.trial", at: offer.reminderDay(from: .now), title: "FotoSaldo", body: CoreText.current("trial.notification"))
    }

    private func restore() async {
        guard !isRestoring else { return }
        isRestoring = true
        note = RestoreNote(await core.purchases.restorePurchases())
        isRestoring = false
    }
}
