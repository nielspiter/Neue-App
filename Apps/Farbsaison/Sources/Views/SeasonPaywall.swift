import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// Bezahlseite: die eigenen Selfie-Tage und der noch offene, ein Satz, zwei Preiszeilen, ein Knopf, direkt darunter die Bedingungen.
/// Preise kommen immer von Apple; ohne Antwort stehen keine da. Gratis-Tage werden nur genannt, wenn Apple sie diesem Nutzer wirklich gibt.
struct SeasonPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    let onClose: () -> Void

    /// Was in einer Preiszeile steht.
    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int
        var title: String { isYearly ? T("paywall.year") : T("paywall.month") }
        var period: String { isYearly ? T("paywall.period.year") : T("paywall.period.month") }
        /// „pro Jahr“
        var per: String { isYearly ? T("paywall.per.year") : T("paywall.per.month") }
    }

    private enum Notice: Identifiable {
        case failed, pending
        var id: Self { self }
        var title: String {
            switch self {
            case .failed: return coreText("paywall.error.title")
            case .pending: return coreText("paywall.pending.title")
            }
        }
        var message: String {
            switch self {
            case .failed: return T("paywall.error.text")
            case .pending: return coreText("paywall.pending.message")
            }
        }
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var notice: Notice?
    @State private var restoreNotice: RestoreNotice?
    @State private var isRestoring = false
    @State private var promise: Reminders.Promise = .none

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`): Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall") && core.purchases.products.isEmpty
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        if isSample {
            let config = core.purchases.config
            let style = Decimal.FormatStyle.Currency(code: "EUR", locale: SeasonLanguage.locale)
            return [
                Offer(id: config.yearlyID, isYearly: true, price: style.format(Decimal(config.sampleYearlyPrice)),
                      perMonth: style.format(Decimal(config.sampleYearlyPrice / 12)), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "", isYearly: false, price: style.format(Decimal(config.sampleMonthlyPrice)), perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = core.purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                              perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle),
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var days: [DayStrips.Day] { DayStrips.days(from: readings) }
    /// Zwei Tage bestätigt: Genau ein weiterer macht die Sicherheit hoch.
    private var needsOneMoreDay: Bool { ColorInsights.needsOneMoreDay(readings) }
    /// Ein offener Platz nur, solange weitere Selfies die Sicherheit wirklich noch heben.
    private var showsOpenDay: Bool { (ColorInsights.currentCertainty(readings) ?? .low) < .high }

    var body: some View {
        GeometryReader { proxy in
            page(height: proxy.size.height)
        }
        .inkGround()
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
        .alert(restoreNotice?.title ?? "", isPresented: Binding(get: { restoreNotice != nil }, set: { if !$0 { restoreNotice = nil } }),
               presenting: restoreNotice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private func page(height: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if typeSize.isAccessibilitySize {
                    // Bei sehr großer Schrift zuerst Preis und Knopf. Sie füllen das erste Bild, damit die Farbstreifen nicht unten hervorschauen.
                    VStack(alignment: .leading, spacing: 0) {
                        header
                        purchase.padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                    .frame(minHeight: height, alignment: .top)
                    reasons(height: 150).padding(.top, 28)
                } else {
                    header
                    reasons(height: min(178, max(112, height - 580))).padding(.top, 20)
                    Rectangle().fill(Ink.line).frame(height: 0.5).padding(.top, 16)
                    purchase.padding(.top, 4)
                }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clockGuard()
        // Unter dem Home-Balken steht nichts, auch nicht beim Scrollen.
        .overlay(alignment: .bottom) {
            Color.clear.frame(height: 1).background(Ink.ground, ignoresSafeAreaEdges: .bottom)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline")).heroText().padding(.top, 3)
            Spacer(minLength: 0)
            CloseButton(disc: Ink.second, action: onClose)
        }
    }

    /// Wozu weitere Selfies gut sind, an den eigenen Tagen gezeigt.
    private func reasons(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            if days.isEmpty {
                StripRail(colors: SeasonType.overview, height: height, showsNames: false).edgeToEdge()
            } else {
                DayStrips(days: days, showsOpen: showsOpenDay, height: height)
            }
            Text(needsOneMoreDay ? T("paywall.example") : T("paywall.sub")).bodyText()
        }
    }

    private var purchase: some View {
        VStack(alignment: .leading, spacing: 0) {
            plans
            if let offer = selected {
                buyButton(offer).padding(.top, 14)
                Text(terms(offer))
                    .quietText(13)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
            }
            links.frame(maxWidth: .infinity).padding(.top, 8)
        }
    }

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coreText("paywall.unavailable")).bodyText()
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.linkText()
                }
                .padding(.top, 12)
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(spacing: 0) { ForEach(offers) { row($0) } }
            if isSample { Text(coreText("paywall.fine.sample")).quietText(13).padding(.top, 4) }
        }
    }

    /// Eine Preiszeile: Auswahlpunkt, Laufzeit, Preis. Bei sehr großer Schrift steht der Preis darunter.
    private func row(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Circle()
                    .strokeBorder(isOn ? Ink.text : Ink.quiet, lineWidth: isOn ? 8 : 1.3)
                    .frame(width: 26, height: 26)
                    .padding(.top, 6)
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 2) {
                        term(offer)
                        price(offer, alignment: .leading)
                    }
                    Spacer(minLength: 0)
                } else {
                    term(offer)
                    Spacer(minLength: 8)
                    price(offer, alignment: .trailing)
                }
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func term(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(offer.title).bodyText(weight: .semibold)
            if offer.trialDays > 0 {
                Text(T("paywall.trial", offer.trialDays)).quietText()
            } else if offers.contains(where: { $0.trialDays > 0 }) {
                Text(T("paywall.notrial")).quietText()
            }
        }
        .multilineTextAlignment(.leading)
    }

    private func price(_ offer: Offer, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(offer.price).font(Face.font(22, .semibold, relativeTo: .title3)).tracking(-0.3).foregroundStyle(Ink.text)
                Text(offer.per).bodyText()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            if let perMonth = offer.perMonth { Text(T("paywall.permonth", perMonth)).quietText() }
        }
    }

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(Ink.onText)
            } else {
                Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
            }
        }
        .buttonStyle(InkButtonStyle())
        .disabled(isBuying)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        var text = T("paywall.fine", charge.dayMonth, offer.price, offer.period)
        if offer.trialDays > 1 {
            switch promise {
            case .sure: text += " " + coreText("paywall.trialNote", Reminders.trialReminderDay(trialDays: offer.trialDays))
            case .ifAllowed: text += " " + coreText("paywall.trialNote.ask", Reminders.trialReminderDay(trialDays: offer.trialDays))
            case .none: break
            }
        }
        return text
    }

    /// Drei Verweise in einer Zeile; bei großer Schrift untereinander.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
        // Bei sehr großer Schrift stehen die drei Verweise so noch nebeneinander über dem Home-Balken.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("paywall.link.restore")) {
            guard !isRestoring else { return }
            isRestoring = true
            Task {
                restoreNotice = RestoreNotice(await core.purchases.restorePurchases())
                isRestoring = false
            }
        }
        link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
        link(T("paywall.link.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Face.font(13, .medium, relativeTo: .subheadline))
                .foregroundStyle(Ink.text)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
    }

    private func buy(_ offer: Offer) {
        guard let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task {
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
                case .pending: notice = .pending
                case .cancelled: break
                }
            } catch {
                notice = .failed
            }
        }
    }
}
