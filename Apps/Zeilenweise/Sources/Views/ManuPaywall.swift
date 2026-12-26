import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: ein Beispiel für das, was man bekommt, drei Preiszeilen, ein Knopf. Preise und Testzeit kommen immer von Apple; ohne
/// Antwort steht keiner da. Bei sehr großer Schrift stehen die Preise zuerst und der Knopf rollt mit.
struct ManuPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    enum Kind { case yearly, monthly, pack }

    struct Offer: Identifiable, Equatable {
        let id: String
        let kind: Kind
        let price: String
        /// Preis je Monat beim Jahresabo.
        var perMonth: String? = nil
        var trialDays = 0

        var title: String {
            switch kind {
            case .yearly: return coreText("plan.yearly")
            case .monthly: return coreText("plan.monthly")
            case .pack: return T("paywall.pack", AppRecipe.packPages)
            }
        }

        /// Was man für diesen Preis bekommt.
        var amount: String { kind == .pack ? T("paywall.pack.sub") : T("paywall.amount", MonthlyPages.limit) }

        var period: String { T(kind == .yearly ? "paywall.per.year" : kind == .monthly ? "paywall.per.month" : "paywall.once") }

        /// Testzeit dieses Abos. Sie kommt von Apple und kann für Jahr und Monat gelten.
        var trial: String? { trialDays > 0 ? T("paywall.trial", trialDays) : nil }

        /// „3,33 € im Monat“.
        var extra: String? { perMonth.map { T("paywall.inMonth", $0) } }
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
    private let sample = Samples.sources().first { $0.sampleID == "aarau" }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    // MARK: Angebote

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var showsSamplePrices: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        let purchases = core.purchases
        if showsSamplePrices {
            let config = purchases.config
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
            return [
                Offer(id: config.yearlyID, kind: .yearly, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", kind: .monthly, price: money(config.sampleMonthlyPrice), trialDays: config.trialDays),
                Offer(id: config.oneTime.packID ?? "pack", kind: .pack, price: money(AppRecipe.samplePackPrice))
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, kind: .yearly, price: yearly.displayPrice, perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                              trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, kind: .monthly, price: monthly.displayPrice, trialDays: purchases.trialDays(for: monthly)))
        }
        if let pack = purchases.pack { list.append(Offer(id: pack.id, kind: .pack, price: pack.displayPrice)) }
        // Mit laufendem Abo gibt es nur noch das Paket zu kaufen.
        return purchases.hasAccess ? list.filter { $0.kind == .pack } : list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    // MARK: Aufbau

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    if !isLarge { example.padding(.top, 14) }
                    plans.padding(.horizontal, StyleMetrics.margin).padding(.top, isLarge ? 10 : 18)
                    buyArea.padding(.horizontal, StyleMetrics.margin).padding(.top, 20)
                    if isLarge { example.padding(.top, 32) }
                    links.padding(.horizontal, StyleMetrics.margin).padding(.top, isLarge ? 28 : 16).id("end")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .task {
                guard ScreenshotSupport.scrollsToEnd else { return }
                try? await Task.sleep(for: .milliseconds(900))
                reader.scrollTo("end", anchor: .bottom)
            }
        }
        .deskBackground()
        .keepsClockClear()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline")).font(Typo.screenTitle).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button(action: onClose) { RoundSymbol(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.top, 8)
    }

    /// Eine Zeile aus dem Beispielbrief und was sie heißt, mit einem alten Wort erklärt.
    @ViewBuilder private var example: some View {
        if let sample, let line = sample.page.reading.lines.first(where: { $0.line == 3 }) {
            VStack(alignment: .leading, spacing: 0) {
                SourceBand(source: sample, lines: [line])
                Text(T("paywall.sample")).font(Typo.medium(22, .title2)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, StyleMetrics.margin).padding(.top, 14)
                Text(T("paywall.sample.word")).font(Typo.small).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, StyleMetrics.margin).padding(.top, 6)
            }
        }
    }

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 160)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(coreText("common.retry")).frame(maxWidth: .infinity) }
                        .buttonStyle(BlockButtonStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(Typo.small).foregroundStyle(Ink.muted).frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    plan(offer)
                    if offer.id != offers.last?.id { Hairline() }
                }
            }
        }
    }

    private func plan(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                Circle().strokeBorder(isOn ? Ink.accent : Ink.muted, lineWidth: isOn ? 7 : 1)
                    .frame(width: isLarge ? 34 : 24, height: isLarge ? 34 : 24).accessibilityHidden(true)
                if isLarge {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(offer.title).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
                        Text("\(Text(offer.price).foregroundStyle(Ink.text)) \(Text(offer.period).foregroundStyle(Ink.muted))").font(Typo.sans(17))
                        Text(offer.amount).font(Typo.small).foregroundStyle(Ink.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(offer.title).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
                        Text(offer.amount).font(Typo.small).foregroundStyle(Ink.muted)
                        if let trial = offer.trial { Text(trial).font(Typo.small).foregroundStyle(Ink.text) }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(offer.price).font(isOn ? Typo.bold(20, .title3) : Typo.sans(20, .title3)).foregroundStyle(Ink.text).monospacedDigit()
                        Text(offer.period).font(Typo.small).foregroundStyle(Ink.muted)
                        if let extra = offer.extra { Text(extra).font(Typo.small).foregroundStyle(Ink.muted) }
                    }
                    .lineLimit(1).fixedSize()
                }
            }
            .padding(.vertical, isLarge ? 12 : 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Kauf

    @ViewBuilder private var buyArea: some View {
        if let offer = selected {
            VStack(alignment: .leading, spacing: 14) {
                Button { buy(offer) } label: {
                    Group { if isBuying { ProgressView().tint(.white) } else { Text(buttonTitle(offer)) } }.frame(maxWidth: .infinity)
                }
                .buttonStyle(BlockButtonStyle(filled: true))
                .disabled(isBuying)
                Text(terms(offer)).font(isLarge ? Typo.small : Typo.sans(14, .footnote)).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if showsSamplePrices { Text(coreText("paywall.fine.sample")).font(Typo.tiny).foregroundStyle(Ink.muted) }
            }
        }
    }

    /// „Gratis“ steht nur da, wenn Apple für dieses Abo die Testzeit meldet.
    private func buttonTitle(_ offer: Offer) -> String {
        if offer.kind == .pack { return T("paywall.buy.pack", AppRecipe.packPages) }
        guard offer.trialDays > 0 else { return T("paywall.buy") }
        return isLarge ? T("paywall.try.short") : T("paywall.try", offer.trialDays)
    }

    /// Betrag, erste Abbuchung, Verlängerung und Kündigung, genau einmal.
    private func terms(_ offer: Offer) -> String {
        if offer.kind == .pack { return coreText("paywall.fine.pack", offer.price, AppRecipe.packPages) }
        let price = "\(offer.price) \(offer.period)"
        guard offer.trialDays > 0 else { return T("paywall.terms.plain", price) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        // In sehr großer Schrift steht am Knopf nur „Gratis testen“, dann nennt dieser Satz die Tage.
        let text = (isLarge ? T("paywall.trial", offer.trialDays) + ". " : "") + T("paywall.terms.trial", price, charge.longDay)
        guard offer.trialDays > 1 else { return text }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return text + " " + coreText("paywall.trialNote", day)
        case .ifAllowed: return text + " " + coreText("paywall.trialNote.ask", day)
        case .none: return text
        }
    }

    @ViewBuilder private var links: some View {
        if isLarge {
            VStack(spacing: 0) {
                Hairline()
                Button { restore() } label: { ListRow(title: coreText("paywall.restore")) { EmptyView() } }.disabled(isRestoring)
                Button { openURL(core.config.legal.terms) } label: { ListRow(title: coreText("paywall.terms")) { EmptyView() } }
                Button { openURL(core.config.legal.privacy) } label: { ListRow(title: coreText("paywall.privacy")) { EmptyView() } }
            }
            .buttonStyle(.plain)
        } else {
            // Über die ganze Breite verteilt; passt das nicht, umbrechen.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    restoreLink
                    Spacer(minLength: 12)
                    termsLink
                    Spacer(minLength: 12)
                    privacyLink
                }
                FlowTabs(spacing: 24) { restoreLink; termsLink; privacyLink }
            }
        }
    }

    private var restoreLink: some View { link(coreText("paywall.restore")) { restore() }.disabled(isRestoring) }
    private var termsLink: some View { link(coreText("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.medium(14, .footnote)).foregroundStyle(Ink.text).lineLimit(1).fixedSize()
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound: notice = Notice(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
            case .unreachable: notice = Notice(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
            }
        }
    }

    private func buy(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !showsSamplePrices, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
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
