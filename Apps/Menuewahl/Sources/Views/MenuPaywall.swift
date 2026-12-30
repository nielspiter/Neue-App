import StoreKit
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

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        let price = T(isYearly ? "paywall.perYear" : "paywall.perMonth", self.price)
        guard trialDays > 0 else { return T("paywall.terms.today", price) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(Date.FormatStyle.dateTime.day().month(.wide).year().locale(AppLanguageChoice.locale)), price)
    }
}

/// Bezahlseite: Beispielkarte, Teller und Satz, zwei Abos mit vollem Preis, erste Abbuchung mit Tag und Betrag, ein Knopf.
/// Ohne Antwort von Apple steht kein Preis da.
struct MenuPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var promise: Reminders.Promise = .none

    private var isLarge: Bool { schriftgrad.isAccessibilitySize }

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

    private var offers: [PlanLine] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale)) }
            return [
                PlanLine(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice),
                         perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlanLine(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if isLarge {
                    // Größte Schrift: Preise zuerst, das Bild darunter; der Knopf steht fest unten.
                    texts(plans)
                    texts(finePrint)
                    texts(freeText)
                    example
                } else {
                    example
                    texts(freeText)
                    texts(plans)
                    texts(finePrint)
                    texts(buyButton)
                }
                links
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isLarge, selected != nil {
                buyButton
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
                    .overlay(alignment: .top) { Haarlinie() }
            }
        }
        .seitengrund()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: noticeShown, presenting: notice) { _ in
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private var noticeShown: Binding<Bool> {
        Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })
    }

    private func texts<Inhalt: View>(_ inhalt: Inhalt) -> some View {
        inhalt.padding(.horizontal, 24).padding(.top, 16)
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline"))
                .schrift(30, .semibold, .title)
                .foregroundStyle(Farbe.tinte)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                // Darüber bräche „Speisekarte“ neben dem Knopf mitten im Wort.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Spacer(minLength: 0)
            SchliessenKnopf(action: onClose).accessibilityIdentifier("paywall.close")
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, isLarge ? 0 : 16)
    }

    private var example: some View {
        Tischtuch()
            .frame(height: 232)
            .overlay { Beispieltisch(seite: .bezahlen) }
            .clipped()
            .padding(.top, isLarge ? 20 : 0)
    }

    private var freeText: some View {
        Text(T(core.gate.freeScansLeft == 0 ? "paywall.sub" : "paywall.sub.open"))
            .font(.body)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if !offers.isEmpty {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Haarlinie() }
                    row(offer)
                }
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 116)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Farbe.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                    .buttonStyle(.secondary)
                if core.purchases.canUseDeveloperUnlock {
                    Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                        .font(.footnote)
                }
            }
        }
    }

    private func row(_ offer: PlanLine) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                // Größte Schrift: Der Kreis steht auf Höhe des Namens, nicht darüber.
                Wahlkreis(an: isOn).padding(.top, isLarge ? 16 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        price(offer)
                        perMonth(offer)
                        trial(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) { name(offer); trial(offer) }
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) { price(offer); perMonth(offer) }
                }
            }
            .multilineTextAlignment(isLarge ? .leading : .trailing)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Farbe.tinte)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    private func trial(_ offer: PlanLine) -> some View {
        Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none"))
            .font(.subheadline)
            .foregroundStyle(Farbe.neben)
    }

    @ViewBuilder private func perMonth(_ offer: PlanLine) -> some View {
        if let perMonth = offer.perMonth {
            Text(T("paywall.inMonth", perMonth)).font(.subheadline).foregroundStyle(Farbe.neben)
        }
    }

    /// „29,99 € pro Jahr“, der Betrag halbfett und größer.
    private func price(_ offer: PlanLine) -> some View {
        var line = AttributedString(T(offer.isYearly ? "paywall.perYear" : "paywall.perMonth", offer.price))
        if let range = line.range(of: offer.price) { line[range].font = Font.title3.weight(.semibold).monospacedDigit() }
        return Text(line).font(.body)
    }

    // MARK: Knopf und Kleingedrucktes

    @ViewBuilder private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Farbe.aufTinte)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.5)
                        .multilineTextAlignment(.center)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                }
            }
            .buttonStyle(.primary)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    @ViewBuilder private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(.footnote)
                .foregroundStyle(Farbe.neben)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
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

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                restoreLink
                Spacer(minLength: 10)
                termsLink
                Spacer(minLength: 10)
                privacyLink
            }
            VStack(alignment: .leading, spacing: 0) { restoreLink; termsLink; privacyLink }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
    }

    private var restoreLink: some View { link(CoreText.current("paywall.restore"), action: restore) }
    private var termsLink: some View { link(T("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Farbe.tinte)
                .lineLimit(isLarge ? 2 : 1)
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
