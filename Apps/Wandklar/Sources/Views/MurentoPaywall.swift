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
        let day = charge.longDay
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: ein Beispielfoto in voller Breite mit dem, was die App dazu sagt, beide Abos mit vollem Preis, was gratis bleibt, ein Knopf und die
/// erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct MurentoPaywall: View {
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }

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
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if isLarge || geo.size.height < 700 { compactPage } else { page }
        }
        .wandBackground()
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

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose).accessibilityIdentifier("paywall.close")
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("paywall.headline"))
                ExampleFinding().padding(.top, 13)
                plans.padding(.top, 5)
                free.padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 16)
        }
        .softBottomEdge(16)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                closeButton
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 6)
            .background(Style.paper)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Der Knopf steht immer im Bild, mit der Abbuchung darüber und den drei Links darunter.
            VStack(alignment: .leading, spacing: 0) {
                finePrint.padding(.bottom, 12)
                buyButton
                links.padding(.top, 4)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
            .background(Style.paper)
        }
    }

    /// Titel, Schließen, beide Abos und der Knopf stehen fest, dazwischen rollt der Rest. In größter Schrift stehen die Bedingungen vor dem Bild.
    private var compactPage: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(text: T("paywall.headline"), style: .title2)
                closeButton
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 8)
            WholeBlocksScroll {
                if isLarge {
                    finePrint.padding(.horizontal, Style.gutter).padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    free.padding(.horizontal, Style.gutter).padding(.top, 16)
                    ExampleFinding().padding(.horizontal, Style.gutter).padding(.top, 20)
                    VStack(alignment: .leading, spacing: 0) {
                        restoreLink
                        termsLink
                        privacyLink
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 12)
                } else {
                    ExampleFinding(height: 108).padding(.horizontal, Style.gutter).padding(.top, 10)
                    free.padding(.horizontal, Style.gutter).padding(.top, 8).padding(.bottom, 6)
                }
            }
            VStack(spacing: 0) {
                Hairline()
                VStack(alignment: .leading, spacing: 0) {
                    plans
                    if !isLarge { finePrint.padding(.top, 4) }
                    buyButton.padding(.top, 8)
                    if isLarge { renewalLine.padding(.top, 6) }
                    if !isLarge { links }
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, isLarge ? 10 : 0)
            }
        }
    }

    /// Alle drei Links nebeneinander; passen sie nicht, bricht die Zeile um, statt die Schrift zu verkleinern.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                restoreLink
                Spacer(minLength: 0)
                termsLink
                Spacer(minLength: 0)
                privacyLink
            }
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                HStack(spacing: 8) {
                    termsLink
                    Spacer(minLength: 0)
                    privacyLink
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
        }
    }

    /// Was ohne Abo gratis bleibt.
    private var free: some View {
        Text(T("paywall.freeNote"))
            .font(isLarge ? .body : .subheadline).foregroundStyle(Style.ink)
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
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                        .buttonStyle(.chalkOutline)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(.chalkOutline)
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
            HStack(spacing: 12) {
                ring(isOn)
                if isLarge {
                    // Der volle Preis, darunter Name und Gratis-Tage in einer Zeile: So passen beide Abos und der Knopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(priceLine(offer)).font(.body)
                        Text(largeDetail(offer)).font(.footnote).foregroundStyle(Style.mute)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if let trial = trialText(offer) { Text(trial).font(.subheadline).foregroundStyle(Style.mute) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.perMonth", perMonth)).font(.subheadline).foregroundStyle(Style.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Style.ink)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// „7 Tage gratis“ oder, wenn nur das andere Abo Gratis-Tage hat, „ohne Gratis-Tage“.
    private func trialText(_ offer: PlanLine) -> String? {
        if offer.trialDays > 0 { return T("paywall.trial", offer.trialDays) }
        return offers.contains { $0.trialDays > 0 } ? T("paywall.noTrial") : nil
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    private func largeDetail(_ offer: PlanLine) -> String {
        let name = T(offer.isYearly ? "paywall.year" : "paywall.month")
        return trialText(offer).map { name + ", " + $0 } ?? name
    }

    /// „24,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(offer.priceText)
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: offer.price) { line[range].font = bold }
        return line
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Style.ink : Style.mute, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Style.mute)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.chalkPrimary)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Style.ink)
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
                .foregroundStyle(Style.mute)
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
                .font(isLarge ? .body : .caption)
                .foregroundStyle(Style.ink)
                .lineLimit(1)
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
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}

/// Das Beispiel: die Wand in voller Breite, darunter, was ein Befund sagt: was es sein könnte und wie dringend es ist.
/// Nichts liegt über dem Fleck; deutlich als Beispiel beschriftet.
private struct ExampleFinding: View {
    var height: CGFloat = 124

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Das mittlere Foto: Sein Kringel ist niedrig genug, dass die Wand im flachen Bild bis an beide Ränder reicht.
            WallPicture(image: DemoPhoto.image("murento-ecke-2"), outline: DemoOutline.cornerSecond, margin: 14)
                .frame(height: height)
                .padding(.horizontal, -Style.gutter)
            Text(T("paywall.sample")).font(.footnote).foregroundStyle(Style.mute).padding(.top, 8)
            Text(T("result.head.mold")).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
            Text(Urgency.actSoon.title)
                .font(.subheadline).foregroundStyle(Style.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        // Die Wörter am Bild sind nur Beispiele und bleiben klein; Preise und Bedingungen wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
    }
}
