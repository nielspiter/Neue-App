import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct PlanLine: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis je Monat beim Jahresabo.
    let perMonth: String?
    let trialDays: Int

    var priceText: String { T(isYearly ? "paywall.perYear" : "paywall.perMonth", price) }

    /// „pro Jahr, 1,67 € im Monat“
    var unitText: String {
        guard isYearly else { return T("paywall.unit.month") }
        return perMonth.map { T("paywall.unit.year.monthly", $0) } ?? T("paywall.unit.year")
    }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(Day.style(.dateTime.day().month(.wide).year())), priceText)
    }
}

/// Bezahlseite: zwei Beispielstreifen, was das Abo bringt, beide Abos mit vollem Preis, ein Knopf und die erste Abbuchung
/// mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct PaywallPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SmileCheck.date) private var checks: [SmileCheck]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var promise: Reminders.Promise = .none

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR")) }

    private var offers: [PlanLine] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                PlanLine(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                         perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlanLine(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice),
                         perMonth: nil, trialDays: 0)
            ]
        }
        var list: [PlanLine] = []
        if let yearly = purchases.yearly {
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                 perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                 trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geo in
                // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): Beide Preise und der Knopf sind ohne Rollen zu sehen.
                let isShort = geo.size.height < 700
                if isLarge {
                    if isShort { shortLargePage } else { largeScroll }
                } else {
                    ViewThatFits(in: .vertical) {
                        VStack(alignment: .leading, spacing: 0) { page }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 8)
                        shortPage
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
            StatusCover()
            if isLarge { HomeCover() }
        }
        .background(Smile.page.ignoresSafeArea())
        .foregroundStyle(Smile.ink)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, isActive in
            if isActive { onClose() }
        }
        .purchaseNotice($notice)
    }

    // MARK: Aufbau

    private var largeScroll: some View {
        ScreenReader {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { largePage }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Kleines iPhone: Beide Preise und der Knopf stehen fest, darüber rollt der Rest.
    private var shortPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                HStack(alignment: .top, spacing: 12) {
                    TitleText(T("paywall.headline"))
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.horizontal, Smile.margin)
                .padding(.top, 8)
                // Die Abbuchung steht vor dem Bild, damit sie ohne Rollen zu lesen ist.
                finePrint.padding(.horizontal, Smile.margin).padding(.top, 8)
                example(height: 128).padding(.top, 12)
                claim(isLarge: false).padding(.horizontal, Smile.margin).padding(.top, 10)
                limits.padding(.horizontal, Smile.margin).padding(.top, 4).padding(.bottom, 16)
            }
            VStack(spacing: 0) {
                Rule()
                VStack(alignment: .leading, spacing: 0) {
                    plans
                    buyButton.padding(.top, 6)
                    renewalLine.padding(.top, 6)
                    linkLine
                }
                .padding(.horizontal, Smile.margin)
            }
        }
    }

    /// Größte Schrift auf dem kleinen iPhone: Titel und beide Preise passen über den festen Knopf, der Rest rollt.
    private var shortLargePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                VStack(alignment: .leading, spacing: 0) {
                    largeHead
                    plans.padding(.top, 6)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Smile.margin)
                .padding(.top, 8)
                finePrint.padding(.horizontal, Smile.margin).padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                limits.padding(.horizontal, Smile.margin).padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                claim(isLarge: true).padding(.horizontal, Smile.margin).padding(.top, 16)
                example().padding(.top, 20)
                largeLinks
            }
            VStack(spacing: 0) {
                Rule()
                buyButton.padding(.horizontal, Smile.margin).padding(.top, 10)
                renewalLine.padding(.horizontal, Smile.margin).padding(.top, 6).padding(.bottom, 12)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText(T("paywall.headline"))
            Spacer(minLength: 0)
            closeButton
        }
        .padding(.horizontal, Smile.margin)
        .padding(.top, 4)
        example().padding(.top, 14)
        VStack(alignment: .leading, spacing: 0) {
            offerText(isLarge: false).padding(.top, 12)
            plans.padding(.top, 8)
            buyButton.padding(.top, 14)
            finePrint.padding(.top, 10)
            linkLine.padding(.top, 2)
        }
        .padding(.horizontal, Smile.margin)
    }

    /// Größte Schrift: ein Satz Nutzen, Preise und Knopf im ersten Bild, der Rest darunter.
    @ViewBuilder
    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            largeHead
            limits.padding(.top, 6).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            // Zwei Abos mit vollem Preis und der Knopf müssen zusammen auf eine Seite passen.
            plans.padding(.top, 6).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            // Der Titel bleibt das Größte: Knopf und Abbuchung wachsen nur bis zur Größe der Preise.
            buyButton.padding(.top, 14).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            finePrint.padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.bottom, 16)
        .padding(.horizontal, Smile.margin)
        // Preise, Knopf und die ganze Abbuchung stehen allein im ersten Bild, frei vom Home-Balken.
        .firstScreen()
        offerText(isLarge: true).padding(.top, 16).padding(.horizontal, Smile.margin)
        example().padding(.top, 20)
        largeLinks
    }

    private var largeLinks: some View {
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.horizontal, Smile.margin)
        .padding(.top, 12)
    }

    private var linkLine: some View {
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
    }

    private var largeHead: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline")).font(.system(size: 44, weight: .semibold)).tracking(-0.8)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            closeButton
        }
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), isBar: true, action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    /// Das erste eigene Foto, das für den Vergleich zählt; ohne eines stehen die Beispiele da.
    private var own: SmileCheck? { checks.first(where: \.countsInTrend) }

    @ViewBuilder
    private func example(height: CGFloat = 208) -> some View {
        if let own {
            CheckStrip(check: own, height: height)
        } else {
            SamplePair(top: .first, bottom: .today, topLabel: T("paywall.sample.first"), bottomLabel: T("paywall.sample.last"),
                       topHeight: height / 2, bottomHeight: height / 2, isSmall: true)
        }
    }

    private var exampleCaption: String {
        // Was die App aus den zwei Beispielfotos wirklich macht (`DemoSeries`, mit Test).
        own == nil ? [T("paywall.sample"), T("trend.unclear")].joined(separator: ": ") : T("paywall.own")
    }

    private func offerText(isLarge: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            claim(isLarge: isLarge)
            if !isLarge { limits }
        }
    }

    private func claim(isLarge: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exampleCaption).font(.footnote).foregroundStyle(Smile.mute)
            SubTitle(T("paywall.claim"))
            Text(T("paywall.sub", core.gate.freeScans)).font(isLarge ? .body : .subheadline)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Vor dem Kauf: Wie grob der Vergleich ist. Bei größter Schrift über den Preisen, damit er im ersten Bild steht.
    private var limits: some View {
        Text(T("paywall.limits")).font(.subheadline.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 116)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(PillStyle(.soft))
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(PillStyle(.soft))
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Rule() }
                    row(offer)
                }
            }
        }
    }

    /// Ein Abo als Zeile: Ring, Name, rechts der volle Preis; bei großer Schrift alles untereinander.
    private func row(_ offer: PlanLine) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                ring(isOn).padding(.top, isLarge ? 10 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        price(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) { name(offer) }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) { price(offer) }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Smile.ink)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder
    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
        Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.noTrial")).font(.subheadline).foregroundStyle(Smile.mute)
    }

    @ViewBuilder
    private func price(_ offer: PlanLine) -> some View {
        Text(offer.price).font(.body.weight(.semibold)).monospacedDigit()
        Text(offer.unitText).font(.subheadline).foregroundStyle(Smile.mute)
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Smile.accent : Smile.quiet, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Smile.onAccent)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(PillStyle())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Smile.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Smile.mute)
                .multilineTextAlignment(isLarge ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem der Kern sie wirklich plant.
    private func reminderNote(_ offer: PlanLine) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return T("paywall.reminder", day)
        case .ifAllowed: return T("paywall.reminder.ask", day)
        case .none: return nil
        }
    }

    private var restoreLink: some View { link(CoreText.current("paywall.restore")) { restore() } }
    private var termsLink: some View { link(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : .footnote)
                .foregroundStyle(Smile.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isRestoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = PurchaseNotice.restored(outcome)
        }
    }

    private func buy(_ offer: PlanLine) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isSample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if offer.trialDays > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                                                     title: core.config.displayName, body: CoreText.current("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = PurchaseNotice(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = PurchaseNotice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}

/// Rückmeldung zu Kauf und Wiederherstellen.
struct PurchaseNotice: Equatable {
    let title: String
    let message: String

    /// `nil` = nichts zu sagen: gefunden oder mit Absicht abgebrochen.
    static func restored(_ outcome: Purchases.RestoreOutcome) -> PurchaseNotice? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return PurchaseNotice(title: CoreText.current("paywall.restore.none.title"), message: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return PurchaseNotice(title: CoreText.current("paywall.error.title"), message: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

extension View {
    func purchaseNotice(_ notice: Binding<PurchaseNotice?>) -> some View {
        alert(notice.wrappedValue?.title ?? "",
              isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
              presenting: notice.wrappedValue) { _ in
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}
