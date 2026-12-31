import StoreKit
import SwiftUI
import PhotoCore

/// Text aus dem Kern in der gewählten Sprache (Kauf-Meldungen, „Erneut versuchen“).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLang.locale, arguments: args)
}

/// Bezahlseite: zwei eingerichtete Räume, was das Abo bringt, was frei bleibt, beide Abos, die erste Abbuchung mit Tag
/// und Betrag, ein Knopf. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct HabgutPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var chosen: String?
    @State private var buying = false
    @State private var restoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private struct Notice { let title: String; let text: String }

    struct Offer: Identifiable, Equatable {
        let id: String
        let yearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo; wird nur vorgelesen, damit je Abo ein einziger Preis zu sehen ist.
        let perMonth: String?
        let trialDays: Int

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let span: String = CoreText.current(yearly ? "period.year" : "period.month")
            let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
            return T("paywall.renewsLine", amount)
        }

        /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return yearly ? T("paywall.plain.year", price) : T("paywall.plain.month", price) }
            let day = (Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now).longText.replacingOccurrences(of: " ", with: "\u{00A0}")
            return yearly ? T("paywall.terms.year", day, price) : T("paywall.terms.month", day, price)
        }
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var sample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func samplePrice(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }

    private var offers: [Offer] {
        let purchases = core.purchases
        if sample {
            let config = purchases.config
            return [
                Offer(id: config.yearlyID, yearly: true, price: Self.samplePrice(config.sampleYearlyPrice),
                      perMonth: Self.samplePrice(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", yearly: false, price: Self.samplePrice(config.sampleMonthlyPrice),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let year = purchases.yearly {
            list.append(Offer(id: year.id, yearly: true, price: year.textPrice,
                              perMonth: Money.store(year.price / 12, style: year.priceFormatStyle), trialDays: purchases.trialDays(for: year)))
        }
        if let month = purchases.monthly {
            list.append(Offer(id: month.id, yearly: false, price: month.textPrice, perMonth: nil, trialDays: purchases.trialDays(for: month)))
        }
        return list
    }

    private var choice: Offer? { offers.first { $0.id == chosen } ?? offers.first }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): Beide Preise und der Knopf sind ohne Rollen zu sehen.
            let isShort = geo.size.height < 700
            if big {
                bigScroll(isShort: isShort)
                    // Größte Schrift: Der Kaufknopf bleibt sichtbar, Preise und Bedingungen rollen darüber.
                    .bottomAction(isShown: choice != nil) {
                        VStack(spacing: 6) {
                            buy.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        }
                    }
            } else {
                ViewThatFits(in: .vertical) {
                    VStack(alignment: .leading, spacing: 0) {
                        head
                        page
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.horizontal, PageGrid.side)
                    .padding(.top, PageGrid.top)
                    .padding(.bottom, 4)
                    shortPage
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .background(Tone.page.ignoresSafeArea())
        .tint(Tone.line)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(notice?.text ?? "")
        }
    }

    /// Größte Schrift. Auf dem kleinen iPhone wachsen Titel und Preise nur so weit, dass beide Preise über dem Knopf stehen.
    private func bigScroll(isShort: Bool) -> some View {
        GeometryReader { geo in
            ScrollView {
                // Kleine Lücke: Sonst bliebe unter den Preisen eine leere Fläche. Der Text läuft über dem Knopf weich aus.
                FoldStack(fold: isShort ? geo.size.height - PageGrid.top - 20 : nil, maxGap: 40) {
                    VStack(alignment: .leading, spacing: 0) {
                        head
                        plans.padding(.top, 12)
                    }
                    .dynamicTypeSize(...(isShort ? DynamicTypeSize.accessibility2 : .accessibility5))
                    fineprint.padding(.top, 16)
                    benefit.padding(.top, 24)
                    links.padding(.top, 12)
                    PlanPicture().padding(.top, 16)
                }
                .padding(.horizontal, PageGrid.side)
                .padding(.top, PageGrid.top)
                .padding(.bottom, 4)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Kleines iPhone: Beide Preise und der Knopf stehen fest, darüber rollt der Rest. Im ersten Ausschnitt stehen nur ganze Teile, außer dem Bild am Ende.
    private var shortPage: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollView {
                    FoldStack(fold: geo.size.height - PageGrid.top) {
                        head
                        // Die Abbuchung steht vor Nutzen und Bild, damit sie ohne Rollen zu lesen ist.
                        fineprint.padding(.top, 10)
                        benefit.padding(.top, 12)
                        PlanPicture().frame(maxWidth: 250).frame(maxWidth: .infinity).padding(.top, 12)
                    }
                    .padding(.horizontal, PageGrid.side)
                    .padding(.top, PageGrid.top)
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicatorsFlash(onAppear: true)
            }
            VStack(spacing: 0) {
                plans
                buy.padding(.top, 8)
                renewalLine.padding(.top, 6)
                links
            }
            .padding(.horizontal, PageGrid.side)
        }
    }

    @ViewBuilder private var page: some View {
        PlanPicture().padding(.top, 18)
        benefit.padding(.top, 20)
        plans.padding(.top, 20)
        Spacer(minLength: 16)
        fineprint
        buy.padding(.top, 14)
        links.padding(.top, 2)
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline"))
                .font(big ? .title2.weight(.semibold) : .largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                .accessibilityIdentifier("paywall.close")
        }
    }

    private var benefit: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("paywall.sub")).font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
            Text("\(freePhotos) \(T("paywall.free"))").font(.body).foregroundStyle(Tone.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var freePhotos: String {
        let left = core.gate.freeScansLeft
        return left > 0 ? T("paywall.left", left) : T("paywall.left.none")
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if !offers.isEmpty {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Rule()
                    row(offer)
                }
                Rule()
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 132)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(coreText("paywall.unavailable")).font(.body).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                    .font(.body.weight(.semibold)).frame(minHeight: 44)
                if core.purchases.canUseDeveloperUnlock {
                    Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                        .font(.footnote).frame(minHeight: 44)
                }
            }
        }
    }

    private func row(_ offer: Offer) -> some View {
        let isOn = offer.id == choice?.id
        let ring: CGFloat = big ? 40 : 24
        let chosenLine: CGFloat = big ? 12 : 7.5
        let openLine: CGFloat = big ? 2.5 : 1.5
        return Button {
            Haptics.tick()
            chosen = offer.id
        } label: {
            HStack(alignment: big ? .top : .center, spacing: 12) {
                Circle()
                    .strokeBorder(isOn ? Tone.line : Tone.quiet, lineWidth: isOn ? chosenLine : openLine)
                    .frame(width: ring, height: ring)
                    .padding(.top, big ? 8 : 0)
                if big { bigPrice(offer) } else { price(offer, isOn) }
            }
            .foregroundStyle(Tone.ink)
            .multilineTextAlignment(.leading)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityElement(children: .combine)
        .accessibilityHint(offer.perMonth.map { T("paywall.perMonth", $0) } ?? "")
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(offer.yearly ? "paywall.year" : "paywall.month")
    }

    private func name(_ offer: Offer) -> String { offer.yearly ? T("paywall.year") : T("paywall.month") }
    private func period(_ offer: Offer) -> String { offer.yearly ? T("paywall.yearly") : T("paywall.monthly") }
    private func trial(_ offer: Offer) -> String {
        offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none")
    }

    private func price(_ offer: Offer, _ isOn: Bool) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(name(offer)).font(.body.weight(isOn ? .semibold : .regular))
                Text(trial(offer)).font(.subheadline).foregroundStyle(Tone.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(offer.price).font(.title2).monospacedDigit()
                Text(period(offer)).font(.subheadline).foregroundStyle(Tone.mute)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .layoutPriority(1)
        }
    }

    private func bigPrice(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name(offer)).font(.body.weight(.semibold))
            Text("\(offer.price) \(period(offer))").font(.body)
            Text(trial(offer)).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var buy: some View {
        if let offer = choice {
            Button { purchase(offer) } label: {
                if buying {
                    ProgressView().tint(Tone.onLine)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(MainButton())
            .disabled(buying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = choice {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Tone.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder private var fineprint: some View {
        if let offer = choice {
            Text([offer.terms(now: CoreClock.now), reminder(offer)].compactMap { $0 }.joined(separator: " "))
            .font(.footnote)
            .foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Nur versprechen, was die Mitteilungen hergeben.
    private func reminder(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    private var links: some View {
        let legal = core.config.legal
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            link(T("paywall.link.restore")) { restore() }
            if !big { Spacer(minLength: 0) }
            link(T("paywall.link.terms")) { openURL(legal.terms) }
            if !big { Spacer(minLength: 0) }
            link(T("paywall.link.privacy")) { openURL(legal.privacy) }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Tone.ink)
                .lineLimit(big ? nil : 1)
                .minimumScaleFactor(0.75)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .disabled(restoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !restoring else { return }
        restoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            restoring = false
            switch outcome {
            case .restored, .cancelled: break
            case .notFound: notice = Notice(title: coreText("paywall.restore.none.title"), text: coreText("paywall.restore.none.message"))
            case .unreachable: notice = Notice(title: coreText("paywall.restore"), text: coreText("paywall.restore.unreachable"))
            }
        }
    }

    private func purchase(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !sample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        buying = true
        Task { @MainActor in
            defer { buying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if offer.trialDays > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                                                     title: core.config.displayName, body: coreText("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = Notice(title: coreText("paywall.pending.title"), text: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: coreText("paywall.error.title"), text: error.localizedDescription)
            }
        }
    }
}
