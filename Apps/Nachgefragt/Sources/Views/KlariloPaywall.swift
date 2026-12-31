import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: jede Perle eine Frage am Tag, die hellen gibt es ohne Abo. Zwei Abos mit dem Betrag, der wirklich abgebucht wird,
/// darunter Tag, Betrag und Kündigung in einem Satz. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct KlariloPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Die Seite kam statt einer Antwort: Dann stehen der feste Rat und der Notruf vor allem Kaufen.
    let after: AskMode?
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        let trialDays: Int

        var title: String { T(isYearly ? "pw.year" : "pw.month") }
        var period: String { T(isYearly ? "pw.per.year" : "pw.per.month") }
        var trial: String { trialDays > 0 ? KlariloPaywall.freeDays(trialDays) : T("pw.trial.none") }
        var button: String { trialDays > 0 ? KlariloPaywall.tryDays(trialDays) : T("pw.start") }

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
            let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
            return T("paywall.renewsLine", amount)
        }

        /// Wann was abgebucht wird und bis wann man kündigen kann. Ohne Gratis-Tage gilt der Betrag ab sofort.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return T(isYearly ? "pw.now.year" : "pw.now.month", price) }
            let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
            let day = charge.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguageChoice.locale, calendar: TextLanguage.calendar))
            return T(isYearly ? "pw.charge.year" : "pw.charge.month", day, price)
        }
    }

    nonisolated static func freeDays(_ days: Int) -> String { days == 1 ? T("pw.trial.one") : T("pw.trial", days) }
    nonisolated static func tryDays(_ days: Int) -> String { days == 1 ? T("pw.try.one") : T("pw.try", days) }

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

    init(after: AskMode? = nil, onClose: @escaping () -> Void) {
        self.after = after
        self.onClose = onClose
    }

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
                Offer(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice, trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private static func sample(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").locale(TextLanguage.numbers))
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        GeometryReader { geo in
            // Beide Abos und der Kaufknopf sind immer ohne Rollen zu sehen: Auf dem kleinen iPhone (SE: 647 Punkte ohne Statuszeile),
            // in größter Schrift und nach einer Betrugsfrage, wo oben zuerst der feste Rat steht, bleiben sie unten stehen.
            if isLarge || after != nil || geo.size.height < 700 { compactPage } else { page }
        }
        .tint(Look.accent)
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

    private var page: some View {
        PageScroll { _ in
            VStack(alignment: .leading, spacing: 0) {
                head
                beads.padding(.top, 16)
                freeLine.padding(.top, 14)
                plans(isCompact: false).padding(.top, 16)
                if let offer = selected { terms(offer).padding(.top, 14) }
                notes.padding(.top, 10)
                links.padding(.top, 6)
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 10)
            .padding(.bottom, 16)
        }
        .fixedFoot {
            if let offer = selected {
                VStack(spacing: 6) {
                    buyButton(offer)
                    renewalLine
                }
                .padding(.horizontal, Look.gutter)
                .padding(.vertical, 10)
            }
        }
    }

    /// Rat und Notruf in voller Größe oben, dann der Rest; darunter fest beide Abos und der Kaufknopf.
    private var compactPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                if let after { safety(after) }
                if after == nil {
                    head.padding(.horizontal, Look.gutter).padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                if after != nil || isLarge, let offer = selected {
                    terms(offer).padding(.horizontal, Look.gutter).padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                if after != nil {
                    headline.padding(.horizontal, Look.gutter).padding(.top, 20).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                beads.padding(.horizontal, Look.gutter).padding(.top, 16)
                freeLine.padding(.horizontal, Look.gutter).padding(.top, 14)
                notes.padding(.horizontal, Look.gutter).padding(.top, 10)
                links.padding(.horizontal, Look.gutter).padding(.top, 6).padding(.bottom, 16)
            }
            VStack(spacing: 8) {
                plans(isCompact: true)
                if let offer = selected {
                    if after == nil, !isLarge { terms(offer).frame(maxWidth: .infinity, alignment: .leading) }
                    buyButton(offer)
                    if after != nil || isLarge { renewalLine }
                }
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, Look.gutter)
            .padding(.vertical, 8)
            .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.hairline).accessibilityHidden(true) }
        }
        .background(Look.paper.ignoresSafeArea())
        // Beim Rollen läuft nichts unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Look.paper, ignoresSafeAreaEdges: .top) }
    }

    /// Notruf, fester Rat und Krisentelefon stehen vor allem Kaufen. In größter Schrift ist jeder Satz ein eigener Block.
    @ViewBuilder
    private func safety(_ mode: AskMode) -> some View {
        HStack(alignment: .top, spacing: 12) {
            NeedLine(isStrong: true, part: .emergency)
            closeButton
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, 8)
        if isLarge {
            ForEach(Self.advice(mode), id: \.self) { line in
                Text(line)
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Look.gutter)
                    .padding(.top, 12)
            }
        } else {
            FixedAdvice(after: mode).padding(.horizontal, Look.gutter).padding(.top, 12)
        }
        NeedLine(isStrong: true, part: .crisis).padding(.horizontal, Look.gutter).padding(.top, 8)
    }

    /// Der feste Rat in einzelnen Sätzen, derselbe Wortlaut wie in `FixedAdvice`.
    nonisolated static func advice(_ mode: AskMode) -> [String] {
        let fixed = PlainText.sentencesWithMarks(T("scam.fixed"))
        return mode == .question ? [T("ask.fraudHint")] + fixed : fixed
    }

    // MARK: Oben

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            headline
            closeButton
        }
    }

    private var headline: some View {
        Text(T("paywall.headline", DailyAllowance.premiumPerDay))
            .font(Look.screenTitle)
            .tracking(-0.8)
            .foregroundStyle(Look.ink)
            .minimumScaleFactor(0.8)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Look.ink)
                .frame(width: 48, height: 48)
                .background(Look.card, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }

    private var beads: some View {
        BeadString(total: DailyAllowance.premiumPerDay, free: DailyAllowance.freePerDay)
            .padding(.horizontal, -Look.gutter)
    }

    private var freeLine: some View {
        Text(T("paywall.free", DailyAllowance.freePerDay))
            .smallText()
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private func plans(isCompact: Bool) -> some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: isCompact ? 118 : 160)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable"))
                        .font(Look.body)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(.wordOutlined)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .buttonStyle(.wordOutlined)
                    }
                }
            }
        } else {
            VStack(spacing: isCompact ? 6 : 10) {
                ForEach(offers) { offer in card(offer, isCompact: isCompact) }
            }
        }
    }

    private func card(_ offer: Offer, isCompact: Bool) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Look.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: isCompact ? 10 : 14) {
                ChoiceMark(isOn: isOn)
                name(offer).lineLimit(isCompact ? 1 : nil).minimumScaleFactor(isCompact ? 0.7 : 0.8)
                Spacer(minLength: 4)
                price(offer, alignment: .trailing).layoutPriority(1)
            }
            .padding(.horizontal, isCompact ? 12 : 16)
            .padding(.vertical, isCompact ? 4 : 10)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 56 : 76)
            .overlay(shape.strokeBorder(isOn ? Look.accent : Look.rule, lineWidth: isOn ? 2.5 : 1.5))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(offer.title).font(Look.bodyStrong).foregroundStyle(Look.ink)
            Text(offer.trial)
                .font(.system(.footnote, design: .default, weight: offer.trialDays > 0 ? .semibold : .regular))
                .foregroundStyle(offer.trialDays > 0 ? Look.accentText : Look.mute)
        }
        .multilineTextAlignment(.leading)
    }

    private func price(_ offer: Offer, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(offer.price).font(Look.sectionTitle).foregroundStyle(Look.ink).monospacedDigit()
            Text(offer.period).font(.system(.footnote)).foregroundStyle(Look.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Look.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    private func terms(_ offer: Offer) -> some View {
        Text(offer.terms(now: CoreClock.now))
            .smallText()
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let line = reminderLine { Text(line) }
            if isSample { Text(coreText("paywall.fine.sample")) }
        }
        .smallText()
        .foregroundStyle(Look.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Nur, wenn die Erinnerung vor dem Ende der Gratis-Tage wirklich möglich ist.
    private var reminderLine: String? {
        guard let offer = selected, offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    restoreLink
                    Spacer(minLength: 12)
                    privacyLink
                }
                .lineLimit(1)
                VStack(alignment: .leading, spacing: 0) {
                    restoreLink
                    privacyLink
                }
            }
            link(T("pw.terms")) { openURL(core.config.legal.terms) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var restoreLink: some View { link(coreText("paywall.restore"), action: restore).disabled(isRestoring) }
    private var privacyLink: some View { link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .smallText()
                .foregroundStyle(Look.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(Look.mute)
            } else {
                Text(offer.button)
            }
        }
        .buttonStyle(.word)
        .disabled(isBuying)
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
                        await Reminders.scheduleOnce(
                            id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                            title: core.config.displayName, body: coreText("trial.notification")
                        )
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
