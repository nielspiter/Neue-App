import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: der Fächer auf Weiß, was Premium bringt, zwei Preise, ein Knopf. Preise kommen immer von Apple;
/// ohne Antwort stehen keine da. Gratis-Tage werden nur genannt, wenn Apple sie diesem Nutzer wirklich gibt.
struct SeasonPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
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
    }

    private enum Notice: Identifiable {
        case failed, pending, nothingToRestore
        var id: Self { self }
        var title: String {
            switch self {
            case .failed: return coreText("paywall.error.title")
            case .pending: return coreText("paywall.pending.title")
            case .nothingToRestore: return coreText("paywall.restore.none.title")
            }
        }
        var message: String {
            switch self {
            case .failed: return T("paywall.error.text")
            case .pending: return coreText("paywall.pending.message")
            case .nothingToRestore: return coreText("paywall.restore.none.message")
            }
        }
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var notice: Notice?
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
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ColorFan(colors: SeasonType.overview)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("paywall.headline")).heroText(34)
                    Text(T("paywall.sub")).bodyText(Ink.quiet)
                }
                plans
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .inkGround()
        .overlay(alignment: .topTrailing) { CloseButton(action: onClose) }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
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

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coreText("paywall.unavailable")).bodyText()
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.linkText()
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(spacing: 10) {
                ForEach(offers) { row($0) }
            }
            if isSample { Text(coreText("paywall.fine.sample")).quietText(13) }
        }
    }

    private func row(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    names(offer)
                    Spacer(minLength: 12)
                    price(offer, alignment: .trailing)
                }
                VStack(alignment: .leading, spacing: 6) {
                    names(offer)
                    price(offer, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(Rectangle())
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isOn ? Ink.text : Ink.line, lineWidth: isOn ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func names(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(offer.title).bodyText(weight: .semibold)
            if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)).quietText(14) }
        }
    }

    private func price(_ offer: Offer, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(offer.price).bodyText(weight: .semibold).monospacedDigit()
            if let perMonth = offer.perMonth { Text(T("paywall.permonth", perMonth)).quietText(14).monospacedDigit() }
        }
    }

    private var footer: some View {
        BottomBar {
            if let offer = selected {
                Button { buy(offer) } label: {
                    if isBuying {
                        ProgressView().tint(Ink.onText)
                    } else {
                        Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
                    }
                }
                .buttonStyle(InkButtonStyle())
                .disabled(isBuying)
                Text(terms(offer))
                    .quietText(13)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            links
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        var text = T("paywall.fine", charge.dayMonth, offer.price, offer.period)
        if offer.trialDays > 1 {
            switch promise {
            case .sure: text += " " + coreText("paywall.trialNote", offer.trialDays - 1)
            case .ifAllowed: text += " " + coreText("paywall.trialNote.ask", offer.trialDays - 1)
            case .none: break
            }
        }
        return text
    }

    /// Drei Verweise in einer Zeile; bei großer Schrift untereinander.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("paywall.link.restore")) {
            Task {
                let active = await core.purchases.restore()
                if !active { notice = .nothingToRestore }
            }
        }
        link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
        link(T("paywall.link.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).quietText(13).lineLimit(1).fixedSize().frame(minHeight: 36).contentShape(Rectangle())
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
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: offer.trialDays - 1, hour: 10,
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
