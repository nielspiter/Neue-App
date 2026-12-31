import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct HairOffer: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis je Monat beim Jahresabo.
    let perMonth: String?
    let trialDays: Int

    var priceText: String { isYearly ? T("paywall.perYear", price) : T("paywall.perMonth", price) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung und Kündigung im Wortlaut des Kerns.
    func terms(now: Date) -> String {
        let period = CoreText.current(isYearly ? "period.year" : "period.month")
        guard trialDays > 0 else { return String(format: CoreText.current("paywall.fine.plain"), price, period) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return String(format: CoreText.current("paywall.fine.trialDate"), trialDays, charge.fullDay, price, period)
    }
}

/// Bezahlseite: das eigene Halbjahr mit den Plätzen, die noch leer sind, beide Abos mit vollem Preis, ein Knopf und die
/// erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct HairPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @State private var selectedID: String?
    @State private var isBuying = false
    @ScaledMetric(relativeTo: .footnote) private var linkSize: CGFloat = 13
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }

    private var offers: [HairOffer] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                HairOffer(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                          perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                HairOffer(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil,
                          trialDays: 0)
            ]
        }
        var list: [HairOffer] = []
        if let yearly = purchases.yearly {
            list.append(HairOffer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                  perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(HairOffer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                  trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: HairOffer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var half: HalfYear? { planStore.plan.map { HalfYear(plan: $0, checks: checks, now: CoreClock.now) } }

    /// Der nächste Prüftermin, erst wenn es schon einen Check gibt und der Tag noch kommt.
    static func nextDate(plan: HairPlan?, last: Date?, now: Date) -> Date? {
        guard let plan, let last else { return nil }
        let next = plan.nextCheck(after: last)
        return next > now ? next : nil
    }

    private var next: Date? { Self.nextDate(plan: planStore.plan, last: HairMath.scheduleDate(checks), now: CoreClock.now) }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone: Beide Preise und der Knopf sind ohne Rollen zu sehen.
            let isShort = geo.size.height < Self.shortHeight
            if isLarge {
                VStack(spacing: 0) {
                    if isShort {
                        // Knapp gehalten: Sonst bliebe zwischen Preisen und Knopf eine leere Fläche. Der Text läuft über dem Knopf weich aus.
                        wholeRows(maxGap: 40) { shortLargePage }
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 0) { largePage }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 8)
                                .padding(.bottom, 28)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                    buyBar(limit: isShort ? .accessibility2 : .accessibility3)
                }
            } else {
                ViewThatFits(in: .vertical) {
                    VStack(alignment: .leading, spacing: 0) { page }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                        .padding(.bottom, 12)
                    shortPage
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .inkPage()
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

    /// Darunter gilt ein iPhone als klein (iPhone SE: 647 Punkte ohne Statuszeile).
    private static let shortHeight: CGFloat = 700

    /// Rollt; im ersten Ausschnitt stehen nur ganze Teile. Mehr Luft als `maxGap` entsteht dabei nie.
    private func wholeRows<Content: View>(maxGap: CGFloat = 96, @ViewBuilder _ content: @escaping () -> Content) -> some View {
        GeometryReader { geo in
            ScrollView {
                PageStack(fold: geo.size.height, maxGap: maxGap) { content() }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }

    /// Kleines iPhone: Beide Preise und der Knopf stehen fest, darüber rollt der Rest.
    private var shortPage: some View {
        VStack(spacing: 0) {
            wholeRows {
                HStack(alignment: .top, spacing: 12) {
                    Text(title).headline(30)
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 8)
                // Die Abbuchung steht vor dem Bild, damit sie ohne Rollen zu lesen ist.
                finePrint.padding(.horizontal, Ink.margin).padding(.top, 8)
                strips(height: 84).padding(.top, 14)
                Text(offerText).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 14)
                honestNote.padding(.horizontal, Ink.margin).padding(.top, 8).padding(.bottom, 16)
            }
            VStack(spacing: 0) {
                Hairline()
                VStack(alignment: .leading, spacing: 0) {
                    plans
                    buyButton.padding(.top, 6)
                    renewalLine.padding(.top, 6)
                    linkLine
                }
                .padding(.horizontal, Ink.margin)
            }
        }
    }

    /// Größte Schrift auf dem kleinen iPhone: Titel und beide Preise passen über den festen Knopf, der Rest rollt.
    @ViewBuilder private var shortLargePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Text(title).headline(28, limit: 38)
                Spacer(minLength: 0)
                closeButton
            }
            plans.padding(.top, 6)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, Ink.margin)
        .padding(.top, 8)
        finePrint.padding(.horizontal, Ink.margin).padding(.top, 14)
        honestNote.padding(.horizontal, Ink.margin).padding(.top, 14)
        Text(offerText).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 20)
        strips().padding(.top, 20)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 12)
        .padding(.bottom, 28)
    }

    /// Alle drei Verweise gleich groß: so groß, wie sie zusammen in die Zeile passen.
    private var linkLine: some View {
        ViewThatFits(in: .horizontal) {
            linkRow(1)
            linkRow(0.92)
            linkRow(0.85)
            linkRow(0.77)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
            .font(.footnote)
        }
    }

    @ViewBuilder private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).headline()
            Spacer(minLength: 0)
            closeButton
        }
        .padding(.horizontal, Ink.margin)
        strips().padding(.top, 18)
        VStack(alignment: .leading, spacing: 0) {
            Text(offerText).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            honestNote.padding(.top, 8)
            plans.padding(.top, 8)
            finePrint.padding(.top, 8)
            buyButton.padding(.top, 14)
            linkLine.padding(.top, 2)
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 16)
    }

    /// Größte Schrift: Der Knopf mit Betrag und Verlängerung steht fest über dem Home-Balken, immer ganz zu sehen. Er wächst nur so weit, dass Platz für die Preise bleibt.
    private func buyBar(limit: DynamicTypeSize) -> some View {
        VStack(spacing: 6) {
            buyButton.dynamicTypeSize(...limit)
            renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .frame(maxWidth: .infinity)
            .background(Ink.page.ignoresSafeArea(edges: .bottom))
            .softEdge()
    }

    /// Größte Schrift: Preise und Abbuchung zuerst, das Halbjahr darunter.
    @ViewBuilder private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                closeButton
            }
            // Nie kleiner als die Namen der Abos darunter.
            Text(title).headline(32, limit: 56)
            plans.padding(.top, 8)
            honestNote.padding(.top, 14)
            finePrint.padding(.top, 14)
            Text(offerText).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
        }
        .padding(.horizontal, Ink.margin)
        strips().padding(.top, 20)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 12)
    }

    /// Vor dem Kauf gesagt, nicht danach: ab wann ein Vergleich etwas taugt und wie lange ein Rückgang verborgen bleiben kann.
    private var honestNote: some View {
        Text(T("paywall.honest")).font(isLarge ? .body : .subheadline).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("paywall.honest")
    }

    private var closeButton: some View {
        CloseButton(action: onClose).accessibilityIdentifier("paywall.close")
    }

    /// „Noch vier Checks bis April“, gezählt an den eigenen Terminen.
    private var title: String {
        guard let half, half.open > 0, let end = half.dates.last else { return T("paywall.headline") }
        // Polnisch braucht den Monat im zweiten Fall, den liefert iOS nur zusammen mit dem Tag.
        let until = AppLang.current == "pl" ? end.dayMonth : end.formatted(AppLang.dates(.dateTime.month(.wide)))
        return half.open == 1 ? T("paywall.title.last", until) : T("paywall.title", "\(half.open)", until)
    }

    private var offerText: String {
        let left = core.gate.freeScans - AppRecipe.freeUsed(core)
        return left > 0 ? T("paywall.left", left) : T("paywall.used", "\(core.gate.freeScans)")
    }

    /// Alle Termine des Halbjahres. Ohne eigenen Check stehen erzeugte Bilder da, als Beispiel gekennzeichnet.
    @ViewBuilder private func strips(height: CGFloat = 140) -> some View {
        if let half {
            let zone = half.zone(preferring: planStore.plan?.focusZone ?? .hairline)
            let isExample = half.done == 0
            VStack(spacing: 7) {
                StripBand(images: isExample ? examples(half.dates.count, zone) : half.images(zone), zone: zone, height: height)
                StripDates(dates: half.dates, newest: isExample ? nil : half.checks.lastIndex { $0 != nil })
                if isExample { ExampleNote() } else { SampleNote() }
                if let next {
                    Text(T("paywall.next", next.dayMonth)).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Ink.margin)
                        .accessibilityIdentifier("paywall.next")
                }
            }
        }
    }

    private func examples(_ count: Int, _ zone: HairZone) -> [UIImage?] {
        (0..<count).map { $0 < 3 ? DemoArt.hair(zone: zone, step: $0) : nil }
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 114)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(InkButton())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .buttonStyle(InkTextButton())
                    }
                }
                .padding(.top, 8)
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
    private func row(_ offer: HairOffer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                ring(isOn).padding(.top, isLarge ? 15 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(offer.priceText).font(.body.weight(.semibold))
                        if let perMonth = offer.perMonth { Text(T("paywall.inMonth", perMonth)).foregroundStyle(Ink.muted) }
                        if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)).foregroundStyle(Ink.muted) }
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if offer.trialDays > 0 {
                            Text(T("paywall.trial", offer.trialDays)).font(.subheadline).foregroundStyle(Ink.muted)
                        }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(offer.priceText).font(.body.weight(.semibold))
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.inMonth", perMonth)).font(.subheadline).foregroundStyle(Ink.muted)
                        }
                    }
                    .multilineTextAlignment(.trailing)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Ink.text)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: offer.isYearly ? 62 : 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(offer.isYearly ? "paywall.yearly" : "paywall.monthly")
    }

    private func name(_ offer: HairOffer) -> some View {
        Text(offer.isYearly ? T("paywall.year") : T("paywall.month")).font(.body.weight(.semibold))
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Ink.button : Ink.quiet, lineWidth: isOn ? 7.5 : 1.8)
            // Größte Schrift: Der Kreis wächst mit und steht auf Höhe des Namens.
            .frame(width: isLarge ? 32 : 24, height: isLarge ? 32 : 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView()
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays)
                         : CoreText.current("paywall.cta.start"))
                }
            }
            .buttonStyle(InkButton())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Ink.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer), T("paywall.keeps")].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(T("paywall.keeps")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem der Kern sie wirklich plant.
    private func reminderNote(_ offer: HairOffer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return String(format: CoreText.current("paywall.trialNote"), day)
        case .ifAllowed: return String(format: CoreText.current("paywall.trialNote.ask"), day)
        case .none: return nil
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

    private var restoreLink: some View { link(CoreText.current("paywall.restore")) { restore() } }
    private var termsLink: some View { link(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                // Sonst gilt die Schrift der Zeile, siehe `linkRow`. `.font(nil)` würde sie auf Normalgröße zurücksetzen.
                .transformEnvironment(\.font) { if isLarge { $0 = .body } }
                .foregroundStyle(Ink.text)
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

    private func buy(_ offer: HairOffer) {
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

private extension View {
    func purchaseNotice(_ notice: Binding<PurchaseNotice?>) -> some View {
        alert(notice.wrappedValue?.title ?? "", isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
              presenting: notice.wrappedValue) { _ in
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}
