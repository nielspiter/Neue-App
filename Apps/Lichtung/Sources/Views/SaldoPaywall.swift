import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, wie es auf der Bezahlseite steht. Beträge kommen fertig von Apple; nur im Testbau für Bildschirmfotos gibt es Beispielpreise.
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

/// Bezahlseite: das eigene Feld, wie viel davon jetzt gratis geht, die zwei Abos und ein Satz mit heutigem Betrag, Abbuchungstag und Preis.
/// Ersetzt die Seite des Kerns, der Kauf selbst läuft über dessen `Purchases`.
struct SaldoPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    @State private var chosenID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var isLoading = true
    @State private var promise: Reminders.Promise = .ifAllowed
    @State private var note: RestoreNote?

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let offers = PaywallOffer.all(core)
        let offer = offers.first { $0.id == chosenID } ?? offers.first
        let close = RoundButton(symbol: "xmark", label: T("action.close"), action: onClose).accessibilityIdentifier("paywall.close")
        // Bei Bedienhilfen-Schrift stehen die Preise zuerst; Knopf, Kleintext und Verweise folgen und rollen mit.
        LPage(title: large ? T("paywall.headline") : "", head: large ? .main : .bare, trailing: AnyView(close),
              foot: large ? nil : AnyView(foot(offer))) {
            if large {
                Text(T("paywall.sub")).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.vertical, 10)
            } else {
                own
                Text(T("me.plus")).lFont(.title).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("pay.sub")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.bottom, 16)
            }
            if let offer {
                VStack(spacing: 8) { ForEach(offers) { plan($0, on: $0.id == offer.id) } }
                terms(offer).padding(.top, 14)
            } else if isLoading {
                ProgressView().frame(maxWidth: .infinity).padding(.vertical, 40)
            } else {
                Text(CoreText.current("paywall.unavailable")).lFont(.body).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            }
            if large {
                buyButton(offer).padding(.vertical, 20)
                if let offer { small(offer) }
                VStack(alignment: .leading, spacing: 0) { links }.padding(.top, 12)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .task { await load() }
        .task { promise = await Reminders.promise() }
        #if DEBUG
        .task { await UITestSupport.scrollDownIfAsked() }
        #endif
        .onChange(of: core.purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .saldoDialog(Binding(get: { note != nil }, set: { if !$0 { note = nil } }), title: note?.title ?? "", message: note?.message ?? "")
    }

    // MARK: Teile

    /// Bilder, die weg können. Ohne Durchsicht oder ohne Fund steht das Feld nicht da.
    private var proposed: Int { store.report?.proposedCount ?? 0 }

    @ViewBuilder private var own: some View {
        if let report = store.report, proposed > 0 {
            let free = min(proposed, store.freeLeft)
            SpaceField(areas: FieldArea.all(report), height: LStyle.fitted(120, least: 84)).padding(.top, 2)
            LineRow(title: T("pay.now"), value: T("pay.now.count", free, proposed), strongValue: true, minHeight: 40).padding(.top, 4)
            ShareBar(fraction: Double(free) / Double(proposed)).padding(.bottom, 20)
        }
    }

    private func plan(_ offer: PaywallOffer, on: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: LStyle.photoRadius, style: .continuous)
        return Button { chosenID = offer.id } label: {
            HStack(spacing: 14) {
                if !large { dot(on) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(T(offer.isYearly ? "pay.yearly" : "pay.monthly")).lFont(.strong)
                    if large { Text(offer.price).lFont(.body) }
                    if let month = offer.perMonth { Text(T("pay.perMonth", month)).lFont(.small) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if large { dot(on) } else { Text(offer.price).lFont(.strong).lineLimit(1) }
            }
            .foregroundStyle(LStyle.fg)
            .padding(.horizontal, 16)
            .padding(.vertical, large ? 12 : 8)
            .frame(minHeight: 66)
            .background(shape.fill(on ? LStyle.tint : LStyle.bg))
            .overlay(shape.strokeBorder(on ? LStyle.acFill : LStyle.line, lineWidth: on ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(offer.isYearly ? "paywall.yearly" : "paywall.monthly")
    }

    private func dot(_ on: Bool) -> some View {
        Circle().strokeBorder(on ? LStyle.acFill : LStyle.ring, lineWidth: on ? 8 : 1.5).frame(width: 24, height: 24).accessibilityHidden(true)
    }

    /// „Heute 0,00 €. Ab 21. Dezember 19,99 € im Jahr.“ Darunter Erinnerung, Verlängerung und Kündigung.
    private func terms(_ offer: PaywallOffer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(priceLine(offer)).lFont(large ? .body : .small).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            if !large { small(offer) }
        }
    }

    private func priceLine(_ offer: PaywallOffer) -> String {
        guard offer.trialDays > 0 else { return T(offer.isYearly ? "pay.line.year" : "pay.line.month", offer.price) }
        let day = Fmt.dayMonthLong(offer.chargeDay(from: LichtClock.now))
        return T(offer.isYearly ? "pay.line.trial.year" : "pay.line.trial.month", offer.zero, day, offer.price)
    }

    @ViewBuilder private func small(_ offer: PaywallOffer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if offer.trialDays > 1, promise != .none {
                Hint(T(promise == .sure ? "pay.remind" : "pay.remind.ask", Fmt.dayMonthLong(offer.reminderDay(from: LichtClock.now))))
            }
            Hint(T("pay.fine"))
            // Steht das Feld nicht da, sagt es dieser Satz: Was ohne Abo gratis bleibt, gehört auf jede Bezahlseite.
            if large || proposed == 0 { Hint(T("kern.paywall.free")) }
            #if DEBUG
            if PaywallOffer.usesSamples(core) { Hint(CoreText.current("paywall.fine.sample")) }
            #endif
        }
    }

    private func buyButton(_ offer: PaywallOffer?) -> some View {
        Button { Task { if offer == nil { await load() } else { await buy(offer) } } } label: {
            Group {
                if isBuying { ProgressView().tint(LStyle.onFill) } else { Text(buttonTitle(offer)) }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .disabled(isBuying || (offer == nil && isLoading))
        .accessibilityIdentifier("paywall.buy")
    }

    private func foot(_ offer: PaywallOffer?) -> some View {
        VStack(spacing: 2) {
            buyButton(offer)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    restoreLink
                    Spacer(minLength: 12)
                    termsLink
                    Spacer(minLength: 12)
                    privacyLink
                }
                VStack(spacing: 0) { links }
            }
        }
    }

    private func buttonTitle(_ offer: PaywallOffer?) -> String {
        guard let offer else { return T("pay.retry") }
        return offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : CoreText.current("paywall.cta.start")
    }

    private var restoreLink: some View { footLink(CoreText.current("paywall.restore")) { Task { await restore() } }.disabled(isRestoring) }
    private var termsLink: some View { footLink(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { footLink(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    @ViewBuilder private var links: some View {
        restoreLink
        termsLink
        privacyLink
    }

    private func footLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lFont(large ? .body : .small).foregroundStyle(large ? LStyle.link : LStyle.mute).lineLimit(1).fixedSize()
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
