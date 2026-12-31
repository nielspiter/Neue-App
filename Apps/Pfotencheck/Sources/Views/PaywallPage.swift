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

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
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
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                 perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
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
    @ScaledMetric(relativeTo: .footnote) private var linkSize: CGFloat = 13
    @State private var notice: PurchaseNotice?
    @State private var promise: Reminders.Promise = .none

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private var isSample: Bool { PlanLine.isSample(core.purchases) }
    private var offers: [PlanLine] { PlanLine.offers(core.purchases) }
    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if isLarge || geo.size.height < 700 { compactPage } else { page }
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

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    headline(AppFont.title)
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.top, 4)
                PaywallExamples().padding(.top, 24)
                sub.padding(.top, 18)
                plans.padding(.top, 12)
                free.padding(.top, 10)
                buyButton.padding(.top, 14)
                finePrint.padding(.top, 10)
                links.padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    /// Beide Abos und der Kaufknopf stehen fest, darüber rollt der Rest. In größter Schrift stehen die Bedingungen vor den Beispielen.
    private var compactPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                HStack(alignment: .top, spacing: 12) {
                    headline(AppFont.text(.title2, .semibold)).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                // Ohne Preise von Apple gibt es nichts festzuhalten: Meldung und „Erneut versuchen“ rollen mit.
                if offers.isEmpty { plans.padding(.horizontal, 24).padding(.top, 14) }
                if isLarge {
                    finePrint.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.horizontal, 24).padding(.top, 12)
                    sub.padding(.horizontal, 24).padding(.top, 20)
                    free.padding(.horizontal, 24).padding(.top, 14)
                    PaywallExamples().padding(.horizontal, 24).padding(.top, 24)
                    VStack(alignment: .leading, spacing: 0) {
                        restoreLink
                        termsLink
                        privacyLink
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                } else {
                    PaywallExamples(diameter: 88).padding(.horizontal, 24).padding(.top, 12)
                    sub.padding(.horizontal, 24).padding(.top, 10)
                    free.padding(.horizontal, 24).padding(.top, 6)
                    links.padding(.horizontal, 24)
                }
            }
            if !offers.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Hairline()
                    plans
                    if !isLarge { finePrint.padding(.top, 2) }
                    buyButton.padding(.top, 10)
                    if isLarge { renewalLine.padding(.top, 6) }
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, 24)
                .padding(.bottom, 10)
            }
        }
    }

    /// Alle drei Verweise gleich groß: so groß, wie sie zusammen in die Zeile passen.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            linkRow(1)
            linkRow(0.92)
            linkRow(0.84)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
            .font(.system(size: linkSize))
        }
    }

    private func linkRow(_ share: CGFloat) -> some View {
        HStack(spacing: 8) {
            restoreLink.fixedSize()
            Spacer(minLength: 0)
            termsLink.fixedSize()
            Spacer(minLength: 0)
            privacyLink.fixedSize()
        }
        .font(.system(size: linkSize * share))
    }

    private func headline(_ font: Font) -> some View {
        Text(T("paywall.headline")).font(font).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var sub: some View {
        Text(T("paywall.sub")).font(isLarge ? AppFont.body : AppFont.small).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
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

    /// Ein Abo als Zeile: Ring, Name, rechts der volle Preis; bei großer Schrift Preis und Name untereinander.
    private func row(_ offer: PlanLine) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 12) {
                ChoiceRing(isOn: isOn)
                if isLarge {
                    // Der volle Preis, darunter Name und Gratis-Tage: So passen beide Abos und der Knopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(priceLine(offer)).font(AppFont.body)
                        Text(largeDetail(offer)).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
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
            .padding(.vertical, isLarge ? 8 : 12)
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

    /// Größte Schrift: Name und Gratis-Tage in einer Zeile.
    private func largeDetail(_ offer: PlanLine) -> String {
        let trial: String = offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.noTrial")
        return T(offer.isYearly ? "paywall.year" : "paywall.month") + ", " + trial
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
                if isBuying {
                    ProgressView()
                } else if isLarge {
                    Text(offer.action).lineLimit(1).minimumScaleFactor(0.6)
                } else {
                    Text(offer.action)
                }
            }
            .buttonStyle(.primary)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(AppFont.text(.footnote))
                .foregroundStyle(Palette.ink)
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
                .font(AppFont.text(.footnote))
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
                // Sonst gilt die Schrift der Zeile, siehe `linkRow`.
                .transformEnvironment(\.font) { if isLarge { $0 = AppFont.body } }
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

/// Zwei Stellen, zwei Dringlichkeiten. Immer als Beispiel beschriftet.
private struct PaywallExamples: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var diameter: CGFloat = 154
    @State private var paw = DemoPet.image("demo-pfote")
    @State private var eye = DemoPet.image("demo-auge")

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 24)) : AnyLayout(HStackLayout(alignment: .top, spacing: 17))
        layout {
            example(paw, .soon, T("paywall.example.dog"))
            example(eye, .watch, T("paywall.example.eye"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func example(_ image: UIImage?, _ level: Urgency, _ title: String) -> some View {
        VStack(spacing: 3) {
            SpotPhoto(image: image, color: level.color, diameter: diameter, width: diameter < 120 ? 4 : 5).padding(.bottom, diameter < 120 ? 6 : 10)
            Text(title).font(AppFont.small).foregroundStyle(Palette.muted)
            Text(level.title).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: typeSize.isAccessibilitySize ? nil : .infinity)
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
