import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der Sprache der App.
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLang.locale, arguments: args)
}

/// Bezahlseite: die eigenen Stücke als Fächer, zwei Preiszeilen mit dem abgebuchten Betrag groß, ein Knopf, darunter Tag und
/// Betrag der ersten Abbuchung. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct CardPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int
        var title: String { T(isYearly ? "paywall.year" : "paywall.month") }
        var period: String { T(isYearly ? "paywall.inYear" : "paywall.inMonth") }

        /// Erster Abbuchungstag, Betrag und Zeitraum. Ohne Gratis-Tage gilt der Betrag ab sofort.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return T(isYearly ? "paywall.plain.year" : "paywall.plain.month", price) }
            let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
            return T(isYearly ? "paywall.terms.year" : "paywall.terms.month", longDateText(charge), price)
        }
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
            return [
                Offer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice, cents: true),
                      perMonth: money(config.sampleYearlyPrice / 12, cents: true), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice, cents: true),
                      perMonth: nil, trialDays: config.trialDays)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        NavigationStack {
            KWPage(top: 0) {
                if isLarge {
                    offer(fan: 0)
                    small(promiseLine).padding(.top, 18)
                    finePrint.padding(.top, 14)
                } else {
                    // Der Fächer wird kleiner oder entfällt, bevor Preise oder Bedingungen abgeschnitten würden.
                    KWFirstScreen(sizes: [94, 82, 70, 58, 0]) { width in offer(fan: width) }
                }
            } dock: {
                VStack(spacing: 0) {
                    if let offer = selected { buyButton(offer) }
                    if !isLarge { finePrint.padding(.top, 8) }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // In der Kopfleiste wie überall: So rollt nie Text unter das Kreuz.
                ToolbarItem(placement: .cancellationAction) {
                    KWBarButton(symbol: "xmark", label: T("common.close")) {
                        Haptics.tap()
                        onClose()
                    }
                }
            }
        }
        .tint(KWStyle.fg)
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

    /// Fächer, Titel, beide Preise und der Hinweis auf die Erinnerung.
    @ViewBuilder
    private func offer(fan width: CGFloat) -> some View {
        if width > 0 {
            PieceFan(photos: Array(cards.suffix(4)).compactMap(\.photo), coin: coins.first?.photo, width: width).padding(.bottom, 14)
        }
        VStack(spacing: 6) {
            Text(T("paywall.headline")).font(KWStyle.head(30)).tracking(-0.6).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
            if !isLarge {
                Text(keepTogether(promiseLine)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(isLarge ? .leading : .center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
        plans.padding(.top, isLarge ? 18 : 24)
        if let note = reminderNote {
            small(note).frame(maxWidth: .infinity).multilineTextAlignment(isLarge ? .leading : .center).padding(.top, 16)
        }
    }

    /// Was Premium bringt; wer alle Gratis-Bestimmungen verbraucht hat, liest das zuerst.
    private var promiseLine: String {
        core.gate.freeScansLeft == 0 || ScreenshotSupport.showsFreeUsed ? T("paywall.used", core.gate.freeScans) : T("paywall.sub")
    }

    private var reminderNote: String? {
        guard let offer = selected, offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 150)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(KWStyle.body(17)).fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.kwSoft)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.kwCenteredLink)
                    }
                }
            }
        } else {
            // Platz für die Striche der Auswahl.
            VStack(spacing: 18) {
                ForEach(offers) { planRow($0) }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            Group {
                if isLarge { largePlan(offer, isOn: isOn) } else { plan(offer, isOn: isOn) }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 18)
            .padding(.vertical, isLarge ? 14 : 8)
            .frame(maxWidth: .infinity, minHeight: offer.isYearly ? 70 : 62)
            .background(isOn ? KWStyle.soft : KWStyle.bg, in: shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline).opacity(isOn ? 0 : 1) }
            .kwPicked(isOn)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Links der Zeitraum, rechts groß der Betrag, der wirklich abgebucht wird.
    private func plan(_ offer: Offer, isOn: Bool) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                Text(offer.title).font(KWStyle.body(17, weight: isOn ? .semibold : .medium, relativeTo: .headline))
                if let perMonth = offer.perMonth {
                    Text(T("paywall.perMonth", perMonth)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                Text(offer.price).font(KWStyle.figure(24, relativeTo: .title2)).foregroundStyle(isOn ? KWStyle.ac : KWStyle.fg).lineLimit(1).minimumScaleFactor(0.7)
                Text(offer.period).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .layoutPriority(1)
        }
    }

    private func largePlan(_ offer: Offer, isOn: Bool) -> some View {
        let tint = isOn ? KWStyle.ac : KWStyle.fg
        return VStack(alignment: .leading, spacing: 2) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(offer.title).fontWeight(.semibold).fixedSize()
                    Spacer(minLength: 0)
                    Text(offer.price).monospacedDigit().foregroundStyle(tint).fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.title).fontWeight(.semibold)
                    Text(offer.price).monospacedDigit().foregroundStyle(tint).lineLimit(1).minimumScaleFactor(0.6)
                }
            }
            .font(KWStyle.body(17))
            Text(offer.perMonth.map { offer.period + ", " + T("paywall.perMonth", $0) } ?? offer.period)
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Kauf

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(KWStyle.onFg)
            } else {
                Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
            }
        }
        .buttonStyle(.kwFilled)
        .disabled(isBuying)
    }

    private var finePrint: some View {
        VStack(alignment: isLarge ? .leading : .center, spacing: isLarge ? 14 : 0) {
            if let offer = selected { small(offer.terms(now: CoreClock.now)) }
            small(T("paywall.free"))
            if isSample { small(coreText("paywall.fine.sample")) }
            if isLarge {
                VStack(spacing: 0) {
                    KWHairline()
                    ForEach(links) { link in
                        KWListRow(title: link.title, action: link.action)
                        KWHairline()
                    }
                }
                .padding(.top, 6)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 20) { linkButtons }
                    VStack(spacing: 0) { linkButtons }
                }
                .font(KWStyle.body(13, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(isLarge ? .leading : .center)
        .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
    }

    private func small(_ text: String) -> some View {
        // In sehr großer Schrift passt oft nur ein Wort in die Zeile; dort bricht der Text frei um.
        // Sonst bekommt die letzte Zeile gut ein Drittel des Satzes, damit kein Wort allein steht.
        Text(isLarge ? text : keepTogether(text, tail: max(14, text.count * 2 / 5)))
            .font(isLarge ? KWStyle.body(15, relativeTo: .subheadline) : KWStyle.body(13, relativeTo: .footnote))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private struct PageLink: Identifiable {
        let title: String
        let action: () -> Void
        var id: String { title }
    }

    private var links: [PageLink] {
        [
            PageLink(title: T("paywall.link.restore")) { restore() },
            PageLink(title: T("paywall.link.terms")) { openURL(core.config.legal.terms) },
            PageLink(title: T("profile.privacy")) { openURL(core.config.legal.privacy) }
        ]
    }

    private var linkButtons: some View {
        ForEach(links) { link in
            Button(action: link.action) {
                Text(link.title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = RestoreAnswer.of(outcome).map { Notice(title: $0.title, message: $0.message) }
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

/// Antwort nach „Käufe wiederherstellen“; `nil` = nichts zu sagen (gefunden oder abgebrochen).
struct RestoreAnswer {
    let title: String
    let message: String

    static func of(_ outcome: Purchases.RestoreOutcome) -> RestoreAnswer? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return RestoreAnswer(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
        case .unreachable:
            return RestoreAnswer(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
        }
    }
}
