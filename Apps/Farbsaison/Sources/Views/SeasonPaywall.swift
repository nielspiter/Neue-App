import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// Bezahlseite: Überschrift, ein Satz und die Preise auf zwei Stoffmustern an einer Stange, ein Knopf. Preise kommen immer von Apple;
/// ohne Antwort stehen keine da. Gratis-Tage werden nur genannt, wenn Apple sie diesem Nutzer wirklich gibt.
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
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("paywall.headline")).heroText(44).padding(.trailing, 40)
                    Text(T("paywall.sub")).bodyText(Ink.quiet)
                }
                .padding(.top, 48)
                .padding(.bottom, 6)
                plans
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clockGuard()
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
        .alert(restoreNotice?.title ?? "", isPresented: Binding(get: { restoreNotice != nil }, set: { if !$0 { restoreNotice = nil } }),
               presenting: restoreNotice) { _ in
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
            VStack(spacing: 0) {
                // Die Stange, an der die Muster hängen.
                Rectangle().fill(Ink.text).frame(height: 2)
                if typeSize >= .xxxLarge {
                    VStack(spacing: 10) { ForEach(offers) { swatch($0, hangs: false) } }.padding(.top, 10)
                } else {
                    HStack(alignment: .top, spacing: 10) { ForEach(offers) { swatch($0, hangs: true) } }
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: selected?.id)
            if isSample { Text(coreText("paywall.fine.sample")).quietText(13) }
        }
    }

    /// Zwei Farben aus der eigenen Palette: die dunkelste für das Jahr, eine helle für den Monat.
    private var cloths: (yearly: UInt32, monthly: UInt32) {
        let palette = (readings.first?.type ?? .softSummer).palette.map(\.hex)
        let byLight = palette.sorted { ColorMath.lab($0).l < ColorMath.lab($1).l }
        let dark = byLight.first { ColorMath.lab($0).l > 22 } ?? byLight[0]
        // Nicht die allerhellste: Ein fast weißes Muster verschwindet auf Weiß.
        let light = byLight.last { ColorMath.lab($0).l < 88 } ?? byLight[byLight.count - 1]
        return (dark, light)
    }

    /// Ein Preis als Stoffmuster mit Öse. Das gewählte hängt tiefer und trägt den Haken.
    private func swatch(_ offer: Offer, hangs: Bool) -> some View {
        let isOn = offer.id == selected?.id
        let cloth = offer.isYearly ? cloths.yearly : cloths.monthly
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                if hangs {
                    Circle().fill(Ink.ground).frame(width: 13, height: 13)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 18)
                }
                Text(offer.title).font(Face.font(17, .medium))
                Text(offer.price)
                    .font(Face.font(34, .semibold, relativeTo: .title))
                    .tracking(-0.8)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                Text(offer.perMonth.map { T("paywall.permonth", $0) } ?? T("paywall.everymonth"))
                    .font(Face.font(15, relativeTo: .subheadline))
                if offer.trialDays > 0 {
                    Text(T("paywall.trial", offer.trialDays)).font(Face.font(15, relativeTo: .subheadline))
                }
                Label(T("paywall.selected"), systemImage: "checkmark")
                    .font(Face.font(15, .semibold, relativeTo: .subheadline))
                    .padding(.top, 12)
                    .opacity(isOn ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Ink.on(cloth))
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, minHeight: hangs ? (isOn ? 268 : 240) : 120, alignment: .topLeading)
            // Der Zickzackrand hängt unten.
            .background { SwatchFace(color: cloth, teeth: hangs ? 17 : 34).scaleEffect(y: -1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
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
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
            HStack(spacing: 18) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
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
