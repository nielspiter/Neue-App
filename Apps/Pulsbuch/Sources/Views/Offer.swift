import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der gewählten Sprache, mit eigenem Wortlaut der App, wo es einen gibt.
func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageChoice.locale, arguments: args)
}

extension View {
    /// Öffnet die Premium-Seite von `TensiNote` über der Seite, auf der man gerade ist.
    func offerCover(_ isPresented: Binding<Bool>) -> some View {
        fullScreenCover(isPresented: isPresented) { OfferView { isPresented.wrappedValue = false } }
    }
}

/// Premium: das Bild ist das Angebot. Neunzig Tage als Striche, die letzten dreißig dunkel (gratis), die davor farbig (Premium),
/// mit eigenen Werten, sobald sie so weit zurückreichen. Darunter zwei Preise und ein Knopf. Preise kommen immer von Apple.
struct OfferView: View {
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query private var everyone: [Reading]
    let onClose: () -> Void

    init(onClose: @escaping () -> Void) { self.onClose = onClose }

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        /// Betrag, den Apple abbucht.
        let price: String
        let perMonth: String?
        let trialDays: Int
        var title: String { coreText(isYearly ? "plan.yearly" : "plan.monthly") }
        var period: String { coreText(isYearly ? "period.year" : "period.month") }
    }

    private struct Notice {
        let title: String
        let message: String
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    /// Nur im Testbau mit `-showPaywall YES`: Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        let config = core.purchases.config
        if isSample {
            let euro = Decimal.FormatStyle.Currency(code: "EUR", locale: LanguageChoice.locale)
            return [
                Offer(id: config.yearlyID, isYearly: true, price: euro.format(Decimal(config.sampleYearlyPrice)),
                      perMonth: euro.format(Decimal(config.sampleYearlyPrice / 12)), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: euro.format(Decimal(config.sampleMonthlyPrice)),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var result: [Offer] = []
        if let yearly = core.purchases.yearly {
            result.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            result.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                trialDays: core.purchases.trialDays(for: monthly)))
        }
        return result
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }
    private var isLarge: Bool { dynamicTypeSize >= .xxLarge }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                Button(action: onClose) {
                    Text(T("common.close")).font(Praxis.text(17, max: 28)).foregroundStyle(Praxis.accent)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityIdentifier("offer.close")
            }
            .padding(.horizontal, Praxis.gutter)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("paywall.headline")).font(Praxis.title(34)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    picture
                    benefits
                    plans
                    // Bei großer Schrift bleibt unten nur der Knopf fest.
                    if isLarge { terms; links }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 4)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softEdges()
            footer
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text(notice?.message ?? "") }
    }

    // MARK: Das Bild

    private var picture: some View {
        let own = LongView.own(everyone.filter { $0.person == people.activeID }.map(\.value))
        return VStack(alignment: .leading, spacing: 8) {
            Text(own == nil ? T("paywall.example") : T("paywall.own"))
                .font(Praxis.text(15, relativeTo: .footnote, max: 26)).foregroundStyle(Praxis.mute)
            LongView(days: own ?? LongView.example)
                .frame(height: isLarge ? 110 : 160)
            if isLarge {
                VStack(alignment: .leading, spacing: 4) {
                    span(T("paywall.span.premium"), Praxis.accent)
                    span(T("paywall.span.free"), Praxis.data)
                }
            } else {
                GeometryReader { geo in
                    let share = CGFloat(LongView.total - LongView.free) / CGFloat(LongView.total)
                    HStack(alignment: .top, spacing: 4) {
                        span(T("paywall.span.premium"), Praxis.accent).frame(width: geo.size.width * share - 4)
                        span(T("paywall.span.free"), Praxis.data)
                    }
                }
                .frame(height: 30)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.b.long"))
    }

    private func span(_ title: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Rectangle().fill(color).frame(height: 2)
            Text(title).font(Praxis.text(15, .semibold, relativeTo: .footnote, max: 30)).foregroundStyle(color)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.b.compare")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
            Text(T("paywall.b.people")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
            Text(T("paywall.free")).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coreText("paywall.unavailable")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("paywall.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(QuietButtonStyle())
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(offers) { plan($0) }
                if isSample {
                    Text(coreText("paywall.fine.sample")).font(Praxis.text(12, relativeTo: .caption, max: 18)).foregroundStyle(Praxis.mute)
                }
            }
        }
    }

    /// Eine Preiszeile. Die gewählte trägt den Strich der App, einen Haken und eine weiße Fläche.
    private func plan(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                Capsule().fill(isOn ? Praxis.accent : Praxis.faint).frame(width: 7).padding(.vertical, 2)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline) { planName(offer, isOn); Spacer(minLength: 12); planPrice(offer) }
                    VStack(alignment: .leading, spacing: 4) { planName(offer, isOn); planPrice(offer) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Image(systemName: "checkmark").font(Praxis.text(17, .semibold, max: 28)).foregroundStyle(Praxis.accent)
                    .opacity(isOn ? 1 : 0)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minHeight: 56)
            .background(isOn ? Praxis.card : Color.clear, in: RoundedRectangle(cornerRadius: 16))
            .overlay { if isOn { RoundedRectangle(cornerRadius: 16).strokeBorder(Praxis.line, lineWidth: 1) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func planName(_ offer: Offer, _ isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(offer.title).font(Praxis.text(18, isOn ? .semibold : .regular, max: 34)).foregroundStyle(Praxis.ink)
            if let perMonth = offer.perMonth {
                Text(T("paywall.permonth", perMonth)).font(Praxis.text(15, relativeTo: .subheadline, max: 26)).foregroundStyle(Praxis.mute)
            }
        }
        .lineLimit(1)
    }

    private func planPrice(_ offer: Offer) -> some View {
        Text(offer.price).font(Praxis.number(27, .regular, relativeTo: .title2, max: 44)).foregroundStyle(Praxis.ink)
            .lineLimit(1)
    }

    // MARK: Kaufen

    private var footer: some View {
        VStack(spacing: 8) {
            if let selected {
                Button { buy(selected) } label: {
                    if isBuying {
                        ProgressView().tint(Praxis.onAction)
                    } else {
                        Text(selected.trialDays > 0 ? coreText("paywall.cta.trial", selected.trialDays) : coreText("paywall.cta.start"))
                    }
                }
                .buttonStyle(ActionButtonStyle())
                .disabled(isBuying)
                .accessibilityIdentifier("offer.buy")
            }
            if !isLarge { terms; links }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private var terms: some View {
        if let selected {
            Text(Self.terms(selected, promise: promise)).font(Praxis.text(13, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .multilineTextAlignment(isLarge ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Probezeit, erster Abbuchungstag, Preis und Kündigung in einem Absatz. Die Erinnerung steht nur da, wenn sie kommen kann.
    static func terms(_ offer: Offer, promise: Reminders.Promise, today: Date = CoreClock.now) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: today) ?? today
        let text = coreText("paywall.fine.trialDate", offer.trialDays, charge.shown(date: .long, time: .omitted), offer.price, offer.period)
        guard offer.trialDays > 1 else { return text }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return text + " " + coreText("paywall.trialNote", day)
        case .ifAllowed: return text + " " + coreText("paywall.trialNote.ask", day)
        case .none: return text
        }
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 22) { linkButtons }
            VStack(alignment: .leading, spacing: 0) { linkButtons }
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("paywall.restore"), action: restore).disabled(isRestoring)
        link(T("paywall.terms")) { openURL(core.config.legal.terms) }
        link(T("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .lineLimit(1).fixedSize()
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func buy(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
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

    private func restore() {
        isRestoring = true
        Task {
            defer { isRestoring = false }
            switch await core.purchases.restorePurchases() {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound: notice = Notice(title: T("me.restore.none"), message: "")
            case .unreachable: notice = Notice(title: T("me.restore.unreachable"), message: "")
            }
        }
    }
}
