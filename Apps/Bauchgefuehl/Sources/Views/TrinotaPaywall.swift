import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: ein Beispiel mit Urteil an der Bauchlinie, zwei Preiszeilen mit dem abgebuchten Betrag, Tag der ersten Abbuchung.
/// Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct TrinotaPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        var title: String { T(isYearly ? "paywall.year" : "paywall.month") }
        var priceLine: String { T(isYearly ? "paywall.price.year" : "paywall.price.month", price) }

        /// Erster Abbuchungstag, Betrag und Zeitraum. Ohne Gratis-Tage gilt der Betrag ab sofort.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return priceLine + ". " + T("paywall.renews") }
            let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
            let date = charge.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguage.locale))
            return T("paywall.terms", TrinotaPaywall.freeDays(trialDays), date, priceLine) + " " + T("paywall.renews")
        }
    }

    nonisolated static func freeDays(_ days: Int) -> String { days == 1 ? T("paywall.trial.one") : T("paywall.trial", days) }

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
            return [
                Offer(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                      perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil, trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private static func sample(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").locale(AppLanguage.locale))
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        largePage.padding(.top, proxy.safeAreaInsets.top + 60)
                    } else {
                        picture(size: proxy.size, top: proxy.safeAreaInsets.top)
                        page
                    }
                }
                .padding(.bottom, 16)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .clearTop()
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                Button(action: onClose) { PassRound(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                    .padding(.trailing, Pass.side).padding(.top, 2)
            }
            .safeAreaInset(edge: .bottom) {
                if !isLarge, let offer = selected {
                    VStack(spacing: 0) {
                        terms(offer).padding(.bottom, 10)
                        buyButton(offer)
                        links
                    }
                    .padding(.horizontal, Pass.side).padding(.top, 8)
                    .background(Pass.background)
                }
            }
        }
        .background(Pass.background.ignoresSafeArea())
        .tint(Pass.ink)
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

    // MARK: Übliche Schrift

    /// Der Bauch, an seiner Rundung ein Beispiel mit Urteil. Auf kleinen iPhones niedriger, damit beide Preise im ersten Bild stehen.
    private func picture(size: CGSize, top: CGFloat) -> some View {
        let height: CGFloat = top + min(299, max(210, size.height * 0.385))
        let plate: CGFloat = min(140, (height - top) * 0.47)
        let line = BellyLine(girth: Growing.share(week: 23), apexY: height - 100 * plate / 140, unit: 2.8 * (height - top) / 299, unitX: 2.8 * size.width / 393)
        return ZStack(alignment: .topLeading) {
            line.fill(Pass.belly).accessibilityHidden(true)
            Text(T("paywall.headline")).font(Pass.head(31, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.leading, 130 * size.width / 393).padding(.trailing, 62)
                .padding(.top, top + 5)
            PlatePhoto(image: UIImage(named: "ExamplePasta"), size: plate, ring: 0)
                .position(x: line.apex.x + plate * 0.31, y: line.apexY - 6)
            example
                .frame(width: max(size.width - line.apex.x - plate * 0.81 - 18, 60), alignment: .leading)
                .position(x: (line.apex.x + plate * 0.81 + 10 + size.width - 8) / 2, y: line.apexY - 10)
        }
        .frame(width: size.width, height: height)
        .clipped()
    }

    private var example: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("paywall.example")).font(Pass.caption).foregroundStyle(Pass.mute)
            Image(systemName: Verdict.caution.symbol).font(.system(size: 20)).foregroundStyle(Verdict.caution.color).accessibilityHidden(true)
            Text(Verdict.caution.title).font(Pass.body(16, bold: true)).foregroundStyle(Verdict.caution.color)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(promiseLine).font(Pass.body(17)).foregroundStyle(Pass.ink).padding(.bottom, 14)
            plans
            footnotes.padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side).padding(.top, 18)
    }

    // MARK: Größte Schriften: Nutzen, Preis und Knopf im ersten Bild, alles rollt mit

    private var largePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("paywall.headline")).font(Pass.head(31, relativeTo: .largeTitle)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
            if let offer = selected {
                Text(offer.priceLine).font(Pass.head(24, relativeTo: .title2)).foregroundStyle(Pass.ink)
                buyButton(offer)
                terms(offer)
            }
            plans
            Text(promiseLine).font(Pass.body(17)).foregroundStyle(Pass.ink)
            footnotes
            links
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side)
    }

    // MARK: Texte

    /// Wer alle Gratis-Prüfungen verbraucht hat, liest das zuerst.
    private var promiseLine: String {
        (core.gate.freeScans > 0 && core.gate.freeScansLeft == 0 ? T("paywall.used") + " " : "") + T("paywall.sub")
    }

    private var footnotes: some View {
        // Ein Absatz statt drei: In langen Sprachen wurde sonst die letzte Zeile vom Knopfbereich durchgeschnitten.
        var parts: [String] = [T("paywall.free", core.gate.freeScans)]
        if let line = reminderLine { parts.append(line) }
        if isSample { parts.append(coreText("paywall.fine.sample")) }
        return Text(parts.joined(separator: " "))
        .font(Pass.body(14, relativeTo: .footnote))
        .foregroundStyle(Pass.mute)
    }

    /// Nur, wenn die Erinnerung vor dem Ende der Gratis-Tage wirklich möglich ist.
    private var reminderLine: String? {
        guard let offer = selected, offer.trialDays > 1, promise != .none else { return nil }
        return T("paywall.remind", Reminders.trialReminderDay(trialDays: offer.trialDays))
    }

    private func terms(_ offer: Offer) -> some View {
        Text(offer.terms(now: CoreClock.now)).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 140)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(PassOutlineStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(PassLinkStyle())
                    }
                    if !isLarge { links }
                }
            }
        } else {
            VStack(spacing: 0) {
                PassRule()
                ForEach(offers) { offer in
                    planRow(offer)
                    PassRule()
                }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                mark(isOn)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        planName(offer)
                        planPrice(offer, alignment: .leading)
                    }
                    Spacer(minLength: 0)
                } else {
                    planName(offer)
                    Spacer(minLength: 8)
                    planPrice(offer, alignment: .trailing).layoutPriority(1)
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 68)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func planName(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(offer.title).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
            if let line = trialLine(offer) { Text(line).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute) }
        }
        .multilineTextAlignment(.leading)
    }

    /// Groß steht der Betrag, der wirklich abgebucht wird; der Monatspreis bleibt klein.
    private func planPrice(_ offer: Offer, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(offer.priceLine).font(Pass.body(21, relativeTo: .title3)).foregroundStyle(Pass.ink)
                .lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.75)
            if let perMonth = offer.perMonth {
                Text(T("paywall.permonth", perMonth)).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
            }
        }
        .monospacedDigit()
    }

    /// „7 Tage gratis“; hat nur das andere Abo Gratis-Tage, steht hier das Gegenteil.
    private func trialLine(_ offer: Offer) -> String? {
        if offer.trialDays > 0 { return Self.freeDays(offer.trialDays) }
        return offers.contains { $0.trialDays > 0 } ? T("paywall.trial.none") : nil
    }

    private func mark(_ isOn: Bool) -> some View {
        Circle().strokeBorder(isOn ? Pass.ink : Pass.mute, lineWidth: isOn ? 8 : 1.5)
            .frame(width: 26, height: 26)
            .accessibilityHidden(true)
    }

    // MARK: Kauf

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(Pass.mute)
            } else {
                Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
            }
        }
        .buttonStyle(PassButtonStyle())
        .disabled(isBuying)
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
            .lineLimit(1)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(Pass.body(13, relativeTo: .footnote))
        .foregroundStyle(Pass.mute)
        .buttonStyle(.plain)
    }

    private var restoreLink: some View { link(coreText("paywall.restore"), action: restore).disabled(isRestoring) }
    private var termsLink: some View { link(T("paywall.link.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored, .cancelled: break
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
