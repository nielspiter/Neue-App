import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: ein Beispiel mit Urteil, zwei Preiszeilen mit dem abgebuchten Betrag, Tag der ersten Abbuchung.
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

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
            let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
            return T("paywall.renewsLine", amount)
        }

        /// Erster Abbuchungstag, Betrag und Zeitraum. Ohne Gratis-Tage gilt der Betrag ab sofort.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return priceLine + ". " + T("paywall.renews") }
            let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
            let date = charge.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguage.locale).gregorian)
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
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                              perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil, trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private static func sample(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").locale(AppLanguage.numbers))
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): Beide Preise und der Knopf sind ohne Rollen zu sehen.
            let isShort = proxy.size.height < 700
            GeometryReader { room in
                ScrollView {
                    WholeBlocks(viewport: isShort ? room.size.height + top : .infinity) {
                        if isLarge {
                            if isShort { shortLargePage(top: top) } else { largePage.padding(.top, top + 60) }
                        } else {
                            intro(plate: isShort ? 96 : min(150, max(100, proxy.size.height * 0.19)))
                                .padding(.top, top + 5)
                            page
                        }
                    }
                    .padding(.bottom, 16)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .clearTop()
                .ignoresSafeArea(edges: .top)
            }
            .overlay(alignment: .topTrailing) {
                Button(action: onClose) { PassRound(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                    .padding(.trailing, Pass.side).padding(.top, 2)
            }
            .safeAreaInset(edge: .bottom, spacing: isShort ? 0 : nil) {
                if let offer = selected, !isLarge || isShort {
                    VStack(spacing: 0) {
                        if !isLarge { terms(offer).padding(.bottom, 10) }
                        buyButton(offer)
                        if isLarge { renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 6).padding(.bottom, 12) }
                        if !isLarge { links }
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

    /// Überschrift in voller Breite, darunter ein Beispiel mit Urteil. Der Teller ist auf kleinen iPhones kleiner, damit beide Preise
    /// im ersten Bild stehen.
    private func intro(plate: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("paywall.headline")).font(Pass.head(31, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.trailing, 54)
            HStack(spacing: 18) {
                PlatePhoto(image: UIImage(named: "ExamplePasta"), size: plate, ring: 0)
                example
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side)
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

    /// Einzelne Teile: Auf dem kleinen iPhone beginnt unter dem ersten Ausschnitt, was nicht mehr ganz hineinpasst.
    @ViewBuilder
    private var page: some View {
        Text(promiseLine).font(Pass.body(17)).foregroundStyle(Pass.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side).padding(.top, 18).padding(.bottom, 14)
        plans().padding(.horizontal, Pass.side)
        ForEach(Array(footnoteParts.enumerated()), id: \.offset) { index, part in
            Text(part).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Pass.side).padding(.top, index == 0 ? 10 : 4)
        }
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
            plans()
            Text(promiseLine).font(Pass.body(17)).foregroundStyle(Pass.ink)
            footnotes
            links
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side)
    }

    /// Größte Schrift auf dem kleinen iPhone: Titel und beide Preise passen über den festen Knopf, der Rest rollt.
    @ViewBuilder
    private func shortLargePage(top: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("paywall.headline")).font(Pass.head(31, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.trailing, 54)
            plans(isCapped: true)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Pass.side).padding(.top, top + 5)
        if let offer = selected { terms(offer).padding(.horizontal, Pass.side).padding(.top, 14) }
        VStack(alignment: .leading, spacing: 16) {
            Text(promiseLine).font(Pass.body(17)).foregroundStyle(Pass.ink)
            footnotes
            links
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Pass.side).padding(.top, 16)
    }

    // MARK: Texte

    /// Wer alle Gratis-Prüfungen verbraucht hat, liest das zuerst.
    private var promiseLine: String {
        (core.gate.freeScans > 0 && core.gate.freeScansLeft == 0 ? T("paywall.used") + " " : "") + T("paywall.sub")
    }

    private var footnoteParts: [String] {
        var parts: [String] = [T("paywall.free", core.gate.freeScans)]
        if let line = reminderLine { parts.append(line) }
        if isSample { parts.append(coreText("paywall.fine.sample")) }
        return parts
    }

    private var footnotes: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(footnoteParts, id: \.self) { Text($0) }
        }
        .font(Pass.body(14, relativeTo: .footnote))
        .foregroundStyle(Pass.mute)
    }

    /// Nur, wenn die Erinnerung vor dem Ende der Gratis-Tage wirklich möglich ist.
    private var reminderLine: String? {
        guard let offer = selected, offer.trialDays > 1, promise != .none else { return nil }
        return T("paywall.remind", Reminders.trialReminderDay(trialDays: offer.trialDays))
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(Pass.body(14, relativeTo: .footnote))
                .foregroundStyle(Pass.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    private func terms(_ offer: Offer) -> some View {
        Text(offer.terms(now: CoreClock.now)).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Preise

    /// Schrift der Preise. `isCapped`: nur so groß, dass auf dem kleinen iPhone beide Abos ins erste Bild passen.
    private func planFont(_ size: CGFloat, bold: Bool = false, relativeTo style: Font.TextStyle = .body, isCapped: Bool) -> Font {
        isCapped ? Pass.capped(size, bold: bold, relativeTo: style, upTo: .accessibilityMedium) : Pass.body(size, bold: bold, relativeTo: style)
    }

    @ViewBuilder
    private func plans(isCapped: Bool = false) -> some View {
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
                    planRow(offer, isCapped: isCapped)
                    PassRule()
                }
            }
        }
    }

    private func planRow(_ offer: Offer, isCapped: Bool) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            // Große Schrift: Der Kreis steht neben dem Namen des Abos, nicht zwischen den Zeilen.
            HStack(alignment: isLarge ? .firstTextBaseline : .center, spacing: 14) {
                mark(isOn).alignmentGuide(.firstTextBaseline) { $0[.bottom] + 5 }
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        planName(offer, isCapped: isCapped)
                        planPrice(offer, alignment: .leading, isCapped: isCapped)
                    }
                    Spacer(minLength: 0)
                } else {
                    planName(offer, isCapped: isCapped)
                    Spacer(minLength: 8)
                    planPrice(offer, alignment: .trailing, isCapped: isCapped).layoutPriority(1)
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

    private func planName(_ offer: Offer, isCapped: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(offer.title).font(planFont(17, bold: true, isCapped: isCapped)).foregroundStyle(Pass.ink)
            if let line = trialLine(offer) { Text(line).font(planFont(14, relativeTo: .footnote, isCapped: isCapped)).foregroundStyle(Pass.mute) }
        }
        .multilineTextAlignment(.leading)
    }

    /// Groß steht der Betrag, der wirklich abgebucht wird; der Monatspreis bleibt klein.
    private func planPrice(_ offer: Offer, alignment: HorizontalAlignment, isCapped: Bool) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(offer.priceLine).font(planFont(21, relativeTo: .title3, isCapped: isCapped)).foregroundStyle(Pass.ink)
                .lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.75)
            if let perMonth = offer.perMonth {
                Text(T("paywall.permonth", perMonth)).font(planFont(14, relativeTo: .footnote, isCapped: isCapped)).foregroundStyle(Pass.mute)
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
