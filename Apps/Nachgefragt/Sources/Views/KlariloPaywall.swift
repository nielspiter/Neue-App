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
        PageScroll { _ in
            VStack(alignment: .leading, spacing: 0) {
                head
                if let after {
                    VStack(alignment: .leading, spacing: 12) {
                        FixedAdvice(after: after)
                        NeedLine(isStrong: true)
                    }
                    .padding(.top, 14)
                }
                if isLarge {
                    // Größte Schriften: Preise zuerst; Preis und Kaufknopf stehen fest unten.
                    plans.padding(.top, 14)
                    if let offer = selected { terms(offer).padding(.top, 14) }
                    freeLine.padding(.top, 20)
                    beads.padding(.top, 18)
                } else {
                    beads.padding(.top, 16)
                    freeLine.padding(.top, 14)
                    plans.padding(.top, 16)
                    if let offer = selected { terms(offer).padding(.top, 14) }
                }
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
                    if isLarge { footPrice(offer) }
                    buyButton(offer)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, Look.gutter)
                .padding(.vertical, 10)
            }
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

    // MARK: Oben

    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline", DailyAllowance.premiumPerDay))
                .font(Look.screenTitle)
                .tracking(-0.8)
                .foregroundStyle(Look.ink)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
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
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 160)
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
            VStack(spacing: 10) {
                ForEach(offers) { offer in card(offer) }
            }
        }
    }

    private func card(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Look.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                ChoiceMark(isOn: isOn)
                if isLarge {
                    VStack(alignment: .leading, spacing: 6) {
                        name(offer, isOn: isOn)
                        price(offer, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    name(offer, isOn: isOn)
                    Spacer(minLength: 4)
                    price(offer, alignment: .trailing).layoutPriority(1)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 76)
            .overlay(shape.strokeBorder(isOn ? Look.accent : Look.rule, lineWidth: isOn ? 2.5 : 1.5))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: Offer, isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(offer.title).font(Look.bodyStrong).foregroundStyle(Look.ink)
            Text(offer.trial)
                .font(.system(.footnote, design: .default, weight: offer.trialDays > 0 ? .semibold : .regular))
                .foregroundStyle(offer.trialDays > 0 ? Look.accentText : Look.mute)
        }
        .multilineTextAlignment(.leading)
        .minimumScaleFactor(0.8)
    }

    private func price(_ offer: Offer, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(offer.price).font(Look.sectionTitle).foregroundStyle(Look.ink).monospacedDigit()
            Text(offer.period).font(.system(.footnote)).foregroundStyle(Look.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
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

    /// Bei sehr großer Schrift passen die Abos nicht ins erste Bild: Darum steht der Betrag direkt über dem Kaufknopf.
    private func footPrice(_ offer: Offer) -> some View {
        Text(verbatim: "\(offer.price) \(offer.period)")
            .font(Look.bodyStrong)
            .foregroundStyle(Look.ink)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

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
