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

    /// Erste Abbuchung mit Tag und Betrag, Verlängerung und Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        let renewal = T(isYearly ? "paywall.renews.year" : "paywall.renews.month")
        guard trialDays > 0 else { return T("paywall.terms.today", price) + " " + renewal }
        let charge = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(Date.FormatStyle.dateTime.day().month(.wide).year().gregorian), price) + " " + renewal
    }
}

/// Bezahlseite: ein Beispiel vor und nach dem Tausch, was das Abo bringt, beide Abos mit vollem Preis, ein Knopf und die erste
/// Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct KetoPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: KetoPlan?
    let onClose: () -> Void

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var promise = Reminders.Promise.none

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var text: PaywallText { PaywallText(plan: plan) }

    // MARK: Angebote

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

    // MARK: Aufbau

    var body: some View {
        Group {
            if isLarge {
                largePage
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) { page }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Metric.margin)
                        .padding(.vertical, 8)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .pageGround()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(T(text.title))
            closeButton
        }
        // Vier Gruppen, dazwischen mehr Luft als in ihnen: Beispiel, was das Abo bringt, Preise mit Knopf, Kleingedrucktes.
        example.padding(.top, 16)
        promises.padding(.top, 24)
        plans.padding(.top, 20)
        buyButton.padding(.top, 14)
        finePrint.padding(.top, 20)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 8)
    }

    /// Größte Schrift: Beide Abos und der Knopf stehen fest, darüber rollt der Rest, Titel und Bedingungen zuerst.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                largeTerms
                largePromises
                example.padding(.horizontal, Metric.margin).padding(.top, 24)
                VStack(alignment: .leading, spacing: 0) {
                    restoreLink
                    termsLink
                    privacyLink
                }
                .padding(.horizontal, Metric.margin)
                .padding(.vertical, 16)
            }
            VStack(spacing: 0) {
                Hairline()
                VStack(spacing: 0) {
                    plans
                    buyButton.padding(.top, 8)
                    renewalLine.padding(.top, 6)
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Metric.margin)
                .padding(.bottom, 10)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    /// Titel, erste Abbuchung und Erinnerung, jeder Satz ein eigener Block.
    private var largeTerms: some View {
        Group {
            HStack(alignment: .top, spacing: 12) {
                Text(T(text.title)).font(.title2.weight(.semibold)).foregroundStyle(Tone.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                closeButton
            }
            .padding(.top, 8)
            if let offer = selected {
                fineText(offer.terms(now: CoreClock.now)).padding(.top, 14)
                if let note = reminderNote(offer) { fineText(note).padding(.top, 6) }
            }
        }
        .padding(.horizontal, Metric.margin)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Was das Abo bringt und was gratis bleibt, je ein eigener Block: Ein Block, der höher ist als der Ausschnitt über den Preisen, stünde
    /// dort halb abgeschnitten.
    private var largePromises: some View {
        Group {
            Text(T(text.what)).font(.body).foregroundStyle(Tone.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
            Text(T("paywall.free")).font(.body).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        .padding(.horizontal, Metric.margin)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var closeButton: some View {
        Button(action: onClose) { RoundGlyph(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier("paywall.close")
    }

    @ViewBuilder
    private var example: some View {
        if text.showsSwapExample { BeforeAfter() } else { DishExample() }
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt (große Schrift: `largePromises`).
    private var promises: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(text.what)).font(.body).foregroundStyle(Tone.text)
            Text(T("paywall.free")).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if !offers.isEmpty {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Hairline() }
                    row(offer)
                }
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 124)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Tone.text)
                    .fixedSize(horizontal: false, vertical: true)
                Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                    .buttonStyle(SoftButtonStyle())
                if core.purchases.canUseDeveloperUnlock {
                    Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                        .buttonStyle(TextButtonStyle())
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
                        price(offer, isOn: isOn)
                        Text(largeDetail(offer)).font(.footnote).foregroundStyle(Tone.mute)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        note(offer)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        price(offer, isOn: isOn)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.inMonth", perMonth)).font(.footnote).foregroundStyle(Tone.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Tone.text)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    private func largeDetail(_ offer: PlanLine) -> String {
        let name = T(offer.isYearly ? "paywall.year" : "paywall.month")
        return offer.trialDays > 0 ? name + ", " + T("paywall.trial", offer.trialDays) : name
    }

    private func price(_ offer: PlanLine, isOn: Bool) -> some View {
        Text(offer.priceText).font(.body.weight(isOn ? .semibold : .regular)).monospacedDigit()
    }

    private func note(_ offer: PlanLine) -> some View {
        Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.noTrial"))
            .font(.footnote)
            .foregroundStyle(Tone.mute)
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Tone.accent : Tone.ring, lineWidth: isOn ? 7.5 : 1.8)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView()
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(MainButtonStyle())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            fineText([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Tone.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    private func fineText(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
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
    private var termsLink: some View { link(T("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : .footnote)
                .foregroundStyle(Tone.text)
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

/// Beispiel: Die Spaghetti ragen aus der Dose; mit Grünkohlsalat statt Spaghetti passt es. Zahlen aus dem Beispiel-Ergebnis.
private struct BeforeAfter: View {
    private static let budget: Double = 30
    private static let dish: Double = 46
    private static let swapped: Double = 9
    private static let eaten: Double = 7
    private static let height: CGFloat = 80
    private static let gap: CGFloat = 16

    private static var morning: [BoxTile] {
        [
            BoxTile(id: "egg", name: "", net: 3, image: MealPhotos.sample("demo-ei")),
            BoxTile(id: "chicken", name: "", net: 4, image: MealPhotos.sample("demo-chicken"))
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GeometryReader { geo in
                let inner = BoxLayout.innerWidth(total: Self.eaten + Self.dish, budget: Self.budget, available: geo.size.width, rim: 7, minimum: 100)
                VStack(alignment: .leading, spacing: Self.gap) {
                    box(net: Self.dish, isSwapped: false, inner: inner)
                    HStack(spacing: 18) {
                        box(net: Self.swapped, isSwapped: true, inner: inner).frame(width: inner + 14)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("paywall.example.fits")).font(.body.weight(.semibold)).foregroundStyle(Tone.text)
                            Text(T("paywall.example.less")).font(.subheadline).foregroundStyle(Tone.mute)
                        }
                        .minimumScaleFactor(0.7)
                    }
                    .frame(height: Self.height)
                }
            }
            .frame(height: 2 * Self.height + Self.gap)
        }
        // Beispielbild: bleibt klein; Preise und Bedingungen wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.example.a11y"))
    }

    private func box(net: Double, isSwapped: Bool, inner: CGFloat) -> some View {
        let dish = BoxTile(id: "dish", name: "", net: net, image: MealPhotos.sample(isSwapped ? "demo-salat" : "demo-scan"))
        return LunchBox(tiles: Self.morning + [dish], budget: Self.budget,
                        style: BoxStyle(rim: 7, radius: 24, gap: 2, tileRadius: 11, inner: inner)) { tile, _ in
            if tile.id == "dish", !isSwapped {
                TileCaption(padding: 12, rise: 16) {
                    Text(T("paywall.example.dish"))
                        .font(.body.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
        } free: { _ in
            EmptyView()
        }
        .frame(height: Self.height)
    }
}

/// Beispiel für das reine Tagebuch: ein Gericht mit seinem geschätzten Wert, ohne Grenze und ohne Tausch.
private struct DishExample: View {
    private static let dish: Double = 46

    var body: some View {
        LunchBox(tiles: [BoxTile(id: "dish", name: "", net: Self.dish, image: MealPhotos.sample("demo-scan"))], budget: BoxScale.open(Self.dish),
                 style: BoxStyle(rim: 7, radius: 24, gap: 2, tileRadius: 11)) { _, _ in
            TileCaption(padding: 12, rise: 16) {
                Text(T("paywall.example.dish"))
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        } free: { _ in
            EmptyView()
        }
        .frame(height: 120)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.example.dish"))
    }
}
