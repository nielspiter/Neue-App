import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: oben mehrere Beispielpflanzen, die große von Grau zu Grün, Titel, das Angebot in einem Satz, zwei Preiszeilen, ein Knopf.
/// Preise und Testzeit kommen immer von Apple; ohne Antwort steht keiner da.
/// Bei sehr großer Schrift stehen die Preise mit Zeitraum zuerst; Verlängerung, Wiederherstellen, Bedingungen und Datenschutz
/// folgen als ganze Zeilen beim Rollen, und über dem festen Knopf steht, was er kostet.
struct SepalioPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        let trialDays: Int
        /// Für „24,99 € pro Jahr“.
        var period: String { coreText(isYearly ? "period.year" : "period.month") }
        /// Für „24,99 € im Jahr“.
        var each: String { T(isYearly ? "paywall.per.year" : "paywall.per.month") }
        var name: String { coreText(isYearly ? "plan.yearly" : "plan.monthly") }
    }

    private struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        if products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(PlantLanguage.locale)) }
            return [
                Offer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), trialDays: 0)
            ]
        }
        return [(purchases.yearly, true), (purchases.monthly, false)].compactMap { product, isYearly in
            product.map { Offer(id: $0.id, isYearly: isYearly, price: $0.textPrice, trialDays: purchases.trialDays(for: $0)) }
        }
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        header
                        largeContent
                    } else {
                        // Das Foto gibt nach, wenn es eng wird; Preise und Bedingungen nie.
                        photos(top: proxy.safeAreaInsets.top).frame(minHeight: 240, maxHeight: .infinity)
                        content
                    }
                }
                .frame(minHeight: isLarge ? 0 : proxy.size.height + proxy.safeAreaInsets.top, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: isLarge ? [] : .top)
            .overlay(alignment: .top) { if !isLarge { TopVeil(height: proxy.safeAreaInsets.top + 12) } }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .herbSheet()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(T("paywall.title"))
            CloseCircle(action: onClose)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    /// Mehrere Pflanzen (die Beispiele, als solche gekennzeichnet): eine groß, dasselbe Foto von Grau zu Grün, darunter drei weitere in Farbe.
    private func photos(top: CGFloat) -> some View {
        VStack(spacing: 2) {
            WaterPhoto(image: PhotoCache.demo("garden-0"), level: 0.6, shade: 0.4)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 6) {
                        ExamplePill()
                        Text(T("q.welcome.l1")).herbFont(28).lineLimit(1).minimumScaleFactor(0.5).foregroundStyle(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                }
                .frame(minHeight: 150, maxHeight: .infinity)
            HStack(spacing: 2) {
                ForEach(Self.more, id: \.photo) { item in
                    WaterPhoto(image: PhotoCache.demo(item.photo), level: nil, shade: 0.8)
                        .overlay(alignment: .bottomLeading) {
                            Text(item.name)
                                .font(HerbFont.scaled(15, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.bottom, 9)
                        }
                }
            }
            .frame(height: 88)
        }
        .accessibilityHidden(true)
        .overlay(alignment: .topTrailing) {
            CloseCircle(onPhoto: true, action: onClose)
                .padding(.trailing, 16)
                .padding(.top, top + 8)
        }
    }

    private static var more: [(photo: String, name: String)] {
        let garden = DemoGarden.names("demo.garden"), herbar = DemoGarden.names("demo.herbar")
        return [("garden-1", garden.count > 1 ? garden[1] : ""), ("garden-2", garden.count > 2 ? garden[2] : ""),
                ("herbar-1", herbar.count > 1 ? herbar[1] : "")]
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("paywall.title"))
            Text(T("paywall.free", core.config.freeScans) + ", " + T("paywall.then"))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .padding(.top, 4)
            plans.padding(.top, 8)
            Text(T("paywall.sub")).font(HerbFont.scaled(15)).foregroundStyle(Herb.ink).padding(.top, 12)
            smallPrint.font(HerbFont.scaled(13)).padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, 16)
        // Mehr als der weiche Rand über dem Knopf (24), sonst verblasst die letzte Zeile des Kleingedruckten.
        .padding(.bottom, 28)
    }

    /// Titel (der Nutzen), beide Preise und der feste Knopf stehen ohne Rollen da. Die Preise wachsen voll mit;
    /// das Kleingedruckte bleibt deutlich kleiner als die Tarife.
    @ViewBuilder private var largeContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            plans
            smallPrint.font(HerbFont.scaled(13))
            Text(T("paywall.free", core.config.freeScans) + ", " + T("paywall.then") + ". " + T("paywall.sub")).foregroundStyle(Herb.ink)
            VStack(spacing: 0) {
                HairLine()
                largeLink(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
                largeLink(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
                largeLink(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
            }
        }
        .font(HerbFont.scaled(17))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 20)
    }

    private func largeLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Text(title).foregroundStyle(Herb.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(Herb.mute).font(HerbFont.scaled(13, weight: .semibold)).accessibilityHidden(true)
                }
                .padding(.vertical, 12)
                HairLine()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Preise

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(coreText("paywall.unavailable")).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(OutlineButtonStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(HerbFont.scaled(13))
                            .foregroundStyle(Herb.mute)
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { planRow($0) }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                    Circle()
                        .strokeBorder(isOn ? Herb.jade : Herb.mute, lineWidth: isOn ? 7.5 : 1.5)
                        .frame(width: 24, height: 24)
                        .padding(.top, isLarge ? 8 : 0)
                        .accessibilityHidden(true)
                    if isLarge { largePlan(offer) } else { plan(offer) }
                }
                .foregroundStyle(Herb.ink)
                .padding(.vertical, isLarge ? 10 : 8)
                .frame(minHeight: 58)
                HairLine()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func trialText(_ offer: Offer) -> String {
        offer.trialDays > 0 ? coreText("plan.trialShort", offer.trialDays) : T("paywall.notrial")
    }

    private func plan(_ offer: Offer) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(offer.name).font(HerbFont.scaled(17, weight: .semibold))
                Text(trialText(offer)).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 1) {
                Text(offer.price).font(HerbFont.scaled(17, weight: .semibold)).monospacedDigit().lineLimit(1)
                Text(offer.each).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
            }
        }
    }

    private func largePlan(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(offer.name).fontWeight(.semibold)
            Text(offer.price + " " + offer.each).monospacedDigit()
            if offer.trialDays > 0 { Text(trialText(offer)).foregroundStyle(Herb.mute) }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Bedingungen

    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let offer = selected { Text(terms(offer)) }
            if isSample { Text(coreText("paywall.fine.sample")) }
        }
        .foregroundStyle(Herb.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung und Kündigung, genau einmal; dazu die Erinnerung, aber nur, wenn sie kommen kann.
    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        let day = charge.formatted(Date.FormatStyle.plant().day().month(.wide).year())
        let text = coreText("paywall.fine.trialDate", offer.trialDays, day, offer.price, offer.period)
        guard offer.trialDays > 1 else { return text }
        let reminderDay = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return text + " " + coreText("paywall.trialNote", reminderDay)
        case .ifAllowed: return text + " " + coreText("paywall.trialNote.ask", reminderDay)
        case .none: return text
        }
    }

    // MARK: Fuß

    private var footer: some View {
        VStack(spacing: 6) {
            if let offer = selected {
                // Betrag und Verlängerung stehen immer am Knopf, auch wenn die Bedingungen darüber noch zu rollen sind.
                let amount: String = offer.trialDays > 0 ? coreText("paywall.cta.then", offer.price, offer.period).sentenceStart
                    : coreText("paywall.cta.price", offer.price, offer.period)
                Text(T("paywall.renewsLine", amount))
                    .font(HerbFont.scaled(15))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(Herb.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("paywall.renewal")
                Button { buy(offer) } label: {
                    if isBuying { ProgressView().tint(Herb.onJade) } else { Text(buttonTitle(offer)) }
                }
                .buttonStyle(BlockButtonStyle())
                .disabled(isBuying)
            }
            if !isLarge { links }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, isLarge ? 8 : 0)
        .bottomBarBackground()
    }

    /// „gratis testen“ steht nur da, wenn Apple für dieses Abo die Testzeit meldet.
    private func buttonTitle(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.cta.start") }
        return isLarge ? T("paywall.cta.short") : coreText("plan.trialNote", offer.trialDays)
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                link(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
                Spacer(minLength: 12)
                link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
                Spacer(minLength: 12)
                link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
            }
            VStack(spacing: 0) {
                link(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
                HStack(spacing: 24) {
                    link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
                    link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
                }
            }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(HerbFont.scaled(13))
                .foregroundStyle(Herb.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound:
                notice = Notice(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
            case .unreachable:
                notice = Notice(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
            }
        }
    }

    private func buy(_ offer: Offer) {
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
                                                     title: core.config.displayName, body: coreText("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = Notice(title: coreText("paywall.pending.title"), message: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: coreText("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}
