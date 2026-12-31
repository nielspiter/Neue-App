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
    func chargeDay(from now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
    }

    func reminderDay(from now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: now) ?? now
    }

    /// „Ab 7. Januar: 19,99 € im Jahr. Verlängert sich automatisch.“ Ohne Gratis-Test wird heute abgebucht.
    func renewal(from now: Date) -> String {
        let day: String = trialDays > 0 ? T("pay.step.from", Fmt.dayMonthLong(chargeDay(from: now))) : T("pay.step.today")
        let amount: String = T(isYearly ? "offer.year" : "pay.perMonth", price)
        return T("pay.renewal", day, amount)
    }

    @MainActor static func all(_ core: CoreServices) -> [PaywallOffer] {
        #if DEBUG
        if usesSamples(core) { return samples(core.config.subscriptions) }
        #endif
        let purchases = core.purchases
        return [purchases.yearly, purchases.monthly].compactMap { $0 }.map { product in
            let isYearly = product.id == core.config.subscriptions.yearlyID
            let style = product.priceFormatStyle
            return PaywallOffer(id: product.id, isYearly: isYearly, price: product.textPrice,
                                perMonth: isYearly ? Money.store(product.price / 12, style: style) : nil,
                                zero: Money.store(0, style: style), trialDays: purchases.trialDays(for: product), product: product)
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

/// Bezahlseite: einige der eigenen Funde, wie viele davon jetzt gratis gehen und was ohne Abo gratis bleibt, die zwei Abos und der Ablauf in Zeilen:
/// heutiger Betrag, Erinnerung, Abbuchungstag mit Preis.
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
        // Bei Bedienhilfen-Schrift stehen die Preise zuerst; Kleintext und Verweise rollen, Abbuchungstag, Verlängerung und Knopf bleiben fest.
        LPage(title: T(large ? "paywall.headline" : "me.plus"), trailing: AnyView(close),
              foot: large ? AnyView(largeFoot(offer)) : AnyView(foot(offer)), footRolls: false, pinsHead: true) {
            if large {
                Text(T("paywall.sub")).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.vertical, 10)
            } else {
                Text(T("pay.sub")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                own.padding(.top, 12).padding(.bottom, 14)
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
                if offer != nil { small.padding(.top, 20) }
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

    /// Bilder, die weg können. Ohne Durchsicht oder ohne Fund steht nur der Satz darunter da.
    private var proposed: Int { store.report?.proposedCount ?? 0 }

    /// Was ohne Abo gratis bleibt, gehört auf jede Bezahlseite.
    private var own: some View {
        VStack(alignment: .leading, spacing: 0) {
            if proposed > 0, let report = store.report {
                let free = min(proposed, store.freeLeft)
                let pictures = Array(FieldArea.all(report).flatMap { $0.items.prefix(2) }.prefix(3))
                if Self.showsPictures(screen: UIScreen.main.bounds.height) {
                    HStack(spacing: SpaceLayout.gap) {
                        ForEach(pictures.indices, id: \.self) { Tile(item: pictures[$0]).frame(maxWidth: .infinity).frame(height: LStyle.fitted(64, least: 48)) }
                    }
                    .padding(.bottom, 6)
                }
                LineRow(title: T("pay.now"), value: T("pay.now.count", free, proposed), strongValue: true, minHeight: 34)
                // Ein Kontingent, darum ein Balken und kein Strichband.
                ShareBar(fraction: Double(free) / Double(proposed)).padding(.top, 2).padding(.bottom, 10)
            }
            Hint(T("kern.paywall.free"))
        }
    }

    /// Auf kleinen iPhones ohne Bilder und mit flacheren Karten: Preis, Laufzeit, Ablauf und Kündigung stehen dort ganz über dem Knopf (E5).
    static func showsPictures(screen: CGFloat) -> Bool { !LStyle.isShort(screen) }
    static func planHeight(screen: CGFloat) -> CGFloat { LStyle.isShort(screen) ? 60 : 66 }

    private func plan(_ offer: PaywallOffer, on: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: LStyle.photoRadius, style: .continuous)
        return Button { chosenID = offer.id } label: {
            HStack(spacing: 14) {
                dot(on)
                VStack(alignment: .leading, spacing: 0) {
                    Text(T(offer.isYearly ? "pay.yearly" : "pay.monthly")).lFont(.strong)
                    if large { Text(offer.price).lFont(.body) }
                    if let month = offer.perMonth { Text(T("pay.perMonth", month)).lFont(.small) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if !large { Text(offer.price).lFont(.strong).lineLimit(1) }
            }
            .foregroundStyle(LStyle.fg)
            .padding(.horizontal, 16)
            .padding(.vertical, large ? 12 : 8)
            .frame(minHeight: Self.planHeight(screen: UIScreen.main.bounds.height))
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

    /// Drei Zeilen: heute 0,00 €, Tag der Erinnerung, Tag der Abbuchung mit Preis. Ohne Gratis-Test ein Satz.
    private func terms(_ offer: PaywallOffer) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if offer.trialDays > 0 {
                VStack(spacing: 0) {
                    LineRow(title: T("pay.step.today"), value: offer.zero, strongValue: true, minHeight: 30)
                    if offer.trialDays > 1, promise != .none {
                        LineRow(title: Fmt.dayMonthLong(offer.reminderDay(from: LichtClock.now)),
                                value: T(promise == .sure ? "pay.step.remind" : "pay.step.remind.ask"), minHeight: 30)
                    }
                    LineRow(title: T("pay.step.from", Fmt.dayMonthLong(offer.chargeDay(from: LichtClock.now))),
                            value: T(offer.isYearly ? "offer.year" : "pay.perMonth", offer.price), strongValue: true, minHeight: 30)
                }
            } else {
                Text(T(offer.isYearly ? "pay.line.year" : "pay.line.month", offer.price)).lFont(.body).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !large { small }
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            Hint(T("pay.fine"))
            if large { Hint(T("kern.paywall.free")) }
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

    /// Bedienhilfen-Schrift: über dem Knopf, wann was abgebucht wird und dass es sich verlängert. Der Ablauf in Zeilen steht im Rollenden.
    private func largeFoot(_ offer: PaywallOffer?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let offer {
                Text(offer.renewal(from: LichtClock.now)).lFont(.small).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityIdentifier("paywall.renewal")
            }
            buyButton(offer)
        }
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
