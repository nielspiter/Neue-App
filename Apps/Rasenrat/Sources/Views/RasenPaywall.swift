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

    var priceText: String { T(isYearly ? "paywall.perYear" : "paywall.perMonth", price) }

    /// Kurz am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        let day = charge.formatted(.appDateTime.day().month(.wide).year().locale(AppLocale.current))
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: ein Beispiel-Befund, beide Abos mit vollem Preis, ein Knopf, die erste Abbuchung mit Tag und Betrag und was gratis bleibt.
/// Ohne Antwort von Apple steht kein Preis da.
struct RasenPaywall: View {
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLocale.current)) }

    private var offers: [PlanLine] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                PlanLine(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                         perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlanLine(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil,
                         trialDays: 0)
            ]
        }
        // Betrag und Währung von Apple, geschrieben wie in der Sprache der App.
        func text(_ amount: Decimal, _ product: Product) -> String { amount.formatted(product.priceFormatStyle.locale(AppLocale.current)) }
        var list: [PlanLine] = []
        if let yearly = purchases.yearly {
            list.append(PlanLine(id: yearly.id, isYearly: true, price: text(yearly.price, yearly),
                                 perMonth: text(yearly.price / 12, yearly), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: text(monthly.price, monthly), perMonth: nil,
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
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .rasenPage()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "shotMonthly") { selectedID = offers.last?.id }
            #endif
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .purchaseNotice($notice)
    }

    // MARK: Aufbau

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText(T("paywall.headline"))
            Spacer(minLength: 0)
            closeButton
        }
        .padding(.top, 4)
        example.padding(.top, 14)
        plans.padding(.top, 10)
        buyButton.padding(.top, 14)
        finePrint.padding(.top, 10)
        freeNote.padding(.top, 10)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 8)
    }

    /// Größte Schrift: ein Satz Nutzen, beide Abos mit Preis und der Knopf im ersten Bild; das Beispiel darunter.
    @ViewBuilder
    private var largePage: some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText(T("paywall.headline"), size: 22)
            Spacer(minLength: 0)
            closeButton
        }
        plans.padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility2)
        buyButton.padding(.top, 14)
        renewalLine.padding(.top, 8)
        finePrint.padding(.top, 14).dynamicTypeSize(...DynamicTypeSize.accessibility3)
        freeNote.padding(.top, 14)
        example.padding(.top, 20)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    /// Befund, Ursache, Maßnahme: was jede Prüfung bringt, am Beispielfoto. Kein Vorher und Nachher, solange es keine echten Bilder derselben Stelle gibt. Foto und Zahlen sind als Beispiel gekennzeichnet.
    private var example: some View {
        let text = T("paywall.example.text", Calculator.format(.seedRepair, total: 200).replacingOccurrences(of: " ", with: "\u{00A0}"))
        return VStack(alignment: .leading, spacing: 0) {
            WidePhoto(data: DemoPhoto.data("demo-scan"), height: 128, showsExample: true).padding(.bottom, 10)
            Text(T("paywall.example.title")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
            Text(text).font(.subheadline).foregroundStyle(Rasen.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(T("example")): \(T("paywall.example.title")). \(text)")
    }

    /// Was ohne Abo gratis bleibt.
    private var freeNote: some View {
        Text(T("paywall.free")).font(isLarge ? .body : .footnote).foregroundStyle(Rasen.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 116)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                        .buttonStyle(PillStyle(kind: .soft, height: 48))
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(PillStyle(kind: .soft, height: 48))
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Hairline() }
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
                ring(isOn).padding(.top, isLarge ? 8 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(priceLine(offer)).font(.body)
                        details(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        Text(trialText(offer)).font(.subheadline).foregroundStyle(Rasen.mute)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.inMonth", perMonth)).font(.subheadline).foregroundStyle(Rasen.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Rasen.ink)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func trialText(_ offer: PlanLine) -> String {
        offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none")
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        Group {
            if let perMonth = offer.perMonth { Text(T("paywall.inMonth", perMonth)) }
            Text(trialText(offer))
        }
        .font(.subheadline)
        .foregroundStyle(Rasen.mute)
    }

    /// „29,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(offer.priceText)
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: offer.price) { line[range].font = bold }
        return line
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Rasen.ink : Rasen.quiet, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Rasen.mute)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(PillStyle())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Größte Schrift: Betrag und Verlängerung direkt am Knopf, vor den längeren Bedingungen.
    @ViewBuilder
    private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Rasen.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: Heute.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Rasen.mute)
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
    private var termsLink: some View { link(T("paywall.termsLink")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : .footnote)
                .foregroundStyle(Rasen.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .multilineTextAlignment(.center)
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
        alert(notice.wrappedValue?.title ?? "", isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
              presenting: notice.wrappedValue) { _ in
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}

