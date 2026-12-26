import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct PlanLine: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis je Monat beim Jahresabo.
    let perMonth: String?
    let trialDays: Int

    var priceText: String { isYearly ? T("paywall.perYear", price) : T("paywall.perMonth", price) }
    var trialText: String { trialDays > 0 ? T("paywall.trial", trialDays) : T("paywall.noTrial") }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date, calendar: Calendar = .current) -> String {
        let renewal = isYearly ? T("paywall.renew.year") : T("paywall.renew.month")
        guard trialDays > 0 else { return T("paywall.terms.today", price) + " " + renewal }
        let day = calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", day.formatted(date: .long, time: .omitted), price) + " " + renewal
    }
}

/// Bezahlseite: Dasselbe Müsli, zweimal fotografiert, zeigt, wofür unbegrenztes Prüfen gut ist. Darunter beide Abos mit vollem
/// Preis, die erste Abbuchung mit Tag und Betrag und ein Knopf. Ohne Antwort von Apple steht kein Preis da.
struct PaywallPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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
                         perMonth: nil, trialDays: config.trialDays)
            ]
        }
        var list: [PlanLine] = []
        if let yearly = purchases.yearly {
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                 perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                 trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                 trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge { largePage } else { page }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, sideMargin)
            .padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Gerollter Text läuft nicht hinter der Uhr weiter.
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(Palette.page, ignoresSafeAreaEdges: .top) }
        .background(Palette.page.ignoresSafeArea())
        .foregroundStyle(Palette.ink)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    // MARK: Aufbau

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            Big(T("paywall.headline"), 34).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            closeButton
        }
        PaywallExample().padding(.top, 8)
        benefit.padding(.top, 16)
        plans.padding(.top, 12)
        finePrint.padding(.top, 12)
        buyButton.padding(.top, 12)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 6)
    }

    /// Größte Schrift: Titel, Preise, Knopf und Abbuchung zusammen im ersten Bild, das Beispiel darunter. Darum wachsen diese Teile
    /// nur bis zur ersten großen Stufe, der Titel bleibt so größer als die Preise.
    @ViewBuilder
    private var largePage: some View {
        HStack(alignment: .top, spacing: 12) {
            Big(T("paywall.headline"), 28).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            closeButton
        }
        plans.padding(.top, 8).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        buyButton.padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        finePrint.padding(.top, 8).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        benefit.padding(.top, 24)
        PaywallExample().padding(.top, 24)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 16)
    }

    private var benefit: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("paywall.benefit")).font(.body.weight(.semibold))
            Text(T("paywall.free")).font(.subheadline).foregroundStyle(Palette.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 44, height: 44)
                .background(Palette.quiet, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("paywall.close")
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 132)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.textLink)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.textLink)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    HairLine()
                    row(offer)
                }
                HairLine()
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
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                ring(isOn).padding(.top, isLarge ? 5 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(offer.priceText).font(.body.weight(.semibold))
                        if let perMonth = offer.perMonth { small(T("paywall.monthly", perMonth)) }
                        small(offer.trialText)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        small(offer.trialText)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(offer.priceText).font(.body.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        if let perMonth = offer.perMonth { small(T("paywall.monthly", perMonth)) }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(offer.isYearly ? T("paywall.year") : T("paywall.month")).font(.body.weight(.semibold))
    }

    private func small(_ text: String) -> some View { Text(text).font(.subheadline).foregroundStyle(Palette.soft) }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Palette.ink : Palette.soft, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Palette.onInk)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.ink)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(.footnote)
                .foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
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
    private var termsLink: some View { link(T("paywall.link.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .lineLimit(isLarge ? 2 : 1)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.leading)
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

/// Dasselbe Müsli vor vier Monaten und heute, als Beispiel beschriftet.
private struct PaywallExample: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("paywall.example")).font(.subheadline).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
                : AnyLayout(HStackLayout(alignment: .top, spacing: 11))
            layout {
                pack(date: Calendar.current.date(byAdding: .day, value: -120, to: .now) ?? .now, contains: [T("sample.hazelnuts")],
                     traces: [Allergen.peanuts.short], seed: 17)
                pack(date: .now, contains: [T("sample.hazelnuts"), T("paywall.new", T("sample.kiwi"))],
                     traces: [Allergen.peanuts.short, T("paywall.new", Allergen.sesame.short)], seed: 23)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func pack(date: Date, contains: [String], traces: [String], seed: UInt32) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(date.dayMonth).font(.subheadline.weight(.semibold)).padding(.bottom, 6)
            VStack(alignment: .leading, spacing: 2) {
                ForEach(contains, id: \.self) { Big($0, 22) }
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .topLeading)
            .background(Palette.berry, in: UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 3))
            CrumbleEdge(recipe: Crumbs.Recipe(fall: 50, seed: seed, cell: 9, keep: 0.9, drop: 6, clampsSides: true))
            Text(T("verdict.traces")).font(.footnote).foregroundStyle(Palette.soft)
            ForEach(traces, id: \.self) { Text($0).font(.subheadline.weight(.semibold)) }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
