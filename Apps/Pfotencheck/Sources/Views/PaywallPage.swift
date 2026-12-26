import StoreKit
import SwiftUI
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct PlanLine: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Beim Jahresabo der Preis, umgerechnet auf einen Monat.
    let perMonth: String?
    let trialDays: Int

    var priceText: String { T(isYearly ? "paywall.perYear" : "paywall.perMonth", price) }

    var action: String {
        if trialDays > 0 { return T("paywall.cta.trial", trialDays) }
        return T(isYearly ? "paywall.cta.year" : "paywall.cta.month")
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", Dates.day(charge), priceText)
    }
}

/// Einzige Quelle der Preise in der App: Fragebogen und Bezahlseite zeigen dieselben Beträge.
@MainActor
extension PlanLine {
    /// Nur für Bildschirmfotos (Testfassung), wenn Apple keine oder fremde Preise liefert.
    static func isSample(_ purchases: Purchases) -> Bool {
        #if DEBUG
        guard ScreenshotSupport.isRunning || UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    /// Jahresabo zuerst. Ohne Antwort von Apple leer.
    static func offers(_ purchases: Purchases) -> [PlanLine] {
        if isSample(purchases) {
            let config = purchases.config
            func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
            return [
                PlanLine(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice),
                         perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlanLine(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
            ]
        }
        var list: [PlanLine] = []
        if let yearly = purchases.yearly {
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                 perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                 trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }
}

/// Bezahlseite: zwei Beispiele, was ein Foto-Check bringt, beide Abos mit vollem Preis, was ohne Abo frei bleibt, ein Knopf und die
/// erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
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

    private var isSample: Bool { PlanLine.isSample(core.purchases) }
    private var offers: [PlanLine] { PlanLine.offers(core.purchases) }
    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge { largePage } else { page }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Bei großer Schrift bleibt nur der Knopf unten stehen; Preise und Bedingungen rollen darüber.
        .bottomAction(when: isLarge && selected != nil) {
            buyButton.dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
        .paper()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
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
            headline
            Spacer(minLength: 0)
            closeButton
        }
        .padding(.top, 4)
        PaywallExamples().padding(.top, 24)
        Text(T("paywall.sub")).font(AppFont.small).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 18)
        plans.padding(.top, 12)
        free.padding(.top, 10)
        buyButton.padding(.top, 14)
        finePrint.padding(.top, 10)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 4)
    }

    /// Größte Schrift: Preise und erste Abbuchung zuerst, die Beispiele darunter. Der Kaufknopf steht unten fest.
    @ViewBuilder
    private var largePage: some View {
        closeButton
        headline.padding(.top, 8)
        plans.padding(.top, 10)
        finePrint.padding(.top, 14)
        Text(T("paywall.sub")).font(AppFont.body).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 20)
        free.padding(.top, 14)
        PaywallExamples().padding(.top, 24)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    private var headline: some View {
        Text(T("paywall.headline")).font(AppFont.title).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    private var free: some View {
        Text(T("paywall.free")).font(isLarge ? AppFont.body : AppFont.small).foregroundStyle(Palette.ink)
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
                    Text(CoreText.current("paywall.unavailable")).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(SoftButtonStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .buttonStyle(QuietButtonStyle())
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
                ChoiceRing(isOn: isOn).padding(.top, isLarge ? 10 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(priceLine(offer)).font(AppFont.body)
                        details(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        trial(offer)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(AppFont.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.rateMonth", perMonth)).font(AppFont.small).foregroundStyle(Palette.muted)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(AppFont.strong)
    }

    private func trial(_ offer: PlanLine) -> some View {
        Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.noTrial")).font(AppFont.small).foregroundStyle(Palette.muted)
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        if let perMonth = offer.perMonth {
            Text(T("paywall.rateMonth", perMonth)).font(AppFont.small).foregroundStyle(Palette.muted)
        }
        trial(offer)
    }

    /// „35,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(offer.priceText)
        let bold: Font = AppFont.strong.monospacedDigit()
        if let range = line.range(of: offer.price) { line[range].font = bold }
        return line
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying { ProgressView() } else { Text(offer.action) }
            }
            .buttonStyle(.primary)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? AppFont.small : AppFont.text(.footnote))
                .foregroundStyle(Palette.muted)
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
    private var termsLink: some View { link(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? AppFont.body : AppFont.text(.caption))
                .foregroundStyle(Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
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

/// Zwei Tiere, zwei Dringlichkeiten, auf gewöhnlichen Handyfotos. Immer als Beispiel beschriftet.
private struct PaywallExamples: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var dog = DemoPet.image("demo-garten")
    @State private var cat = DemoPet.image("demo-katze-fenster")

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 24)) : AnyLayout(HStackLayout(alignment: .top, spacing: 17))
        layout {
            example(dog, .soon, T("paywall.example.dog"))
            example(cat, .watch, T("paywall.example.cat"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func example(_ image: UIImage?, _ level: Urgency, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Palette.field.frame(height: typeSize.isAccessibilitySize ? 240 : 150)
                .overlay {
                    if let image { Image(uiImage: image).resizable().scaledToFill() }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .accessibilityHidden(true)
                .padding(.bottom, 8)
            Text(title).font(AppFont.small).foregroundStyle(Palette.muted)
            DotLine(level: level, text: level.title, font: AppFont.text(.subheadline, .semibold))
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

private extension View {
    func purchaseNotice(_ notice: Binding<PurchaseNotice?>) -> some View {
        alert(notice.wrappedValue?.title ?? "", isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
              presenting: notice.wrappedValue) { _ in
            Button(T("common.close"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}
