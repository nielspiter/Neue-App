import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, wie es auf der Plus-Seite steht. Der große Preis ist immer der Betrag, den Apple abbucht.
struct PlusOffer: Identifiable {
    let id: String
    let title: String
    let price: String
    /// „Jahr“ oder „Monat“.
    let period: String
    /// Nur beim Jahr: „umgerechnet 5,00 € im Monat“, damit beide Preise vergleichbar sind.
    var perMonth: String?
    var trialDays = 0
    /// `nil` nur bei den Beispielpreisen der Bildschirmfotos.
    var product: Product?

    @MainActor
    static func list(_ purchases: Purchases) -> [PlusOffer] {
        #if DEBUG
        if usesSamples(purchases) { return samples(purchases.config) }
        #endif
        var out: [PlusOffer] = []
        if let product = purchases.yearly {
            let month = (product.price / 12).formatted(product.priceFormatStyle)
            out.append(PlusOffer(id: product.id, title: T("plus.year"), price: product.displayPrice, period: C("period.year"),
                                 perMonth: T("plus.perMonth", month), trialDays: purchases.trialDays(for: product), product: product))
        }
        if let product = purchases.monthly {
            out.append(PlusOffer(id: product.id, title: T("plus.month"), price: product.displayPrice, period: C("period.month"),
                                 trialDays: purchases.trialDays(for: product), product: product))
        }
        return out
    }

    #if DEBUG
    /// Bildschirmfotos (`-showPaywall YES`): Im Simulator liefert Apple keine oder fremde Preise.
    @MainActor
    private static func usesSamples(_ purchases: Purchases) -> Bool {
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        guard let local = Locale.current.currency?.identifier else { return purchases.products.isEmpty }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
    }

    private static func samples(_ config: SubscriptionConfig) -> [PlusOffer] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
        return [
            PlusOffer(id: "sample.year", title: T("plus.year"), price: money(config.sampleYearlyPrice), period: C("period.year"),
                      perMonth: T("plus.perMonth", money(config.sampleYearlyPrice / 12))),
            PlusOffer(id: "sample.month", title: T("plus.month"), price: money(config.sampleMonthlyPrice), period: C("period.month"))
        ]
    }
    #endif
}

/// Plus: links die Zahl groß und leicht wie die Uhrzeiten im Wochenblatt, daneben, was sie bedeutet und was gratis ist. Preis,
/// Laufzeit, Verlängerung und Kündigung stehen beim Knopf. Kein Vorrang gegen Geld, kein zweites Angebot beim Schließen.
struct PlusView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    @State private var chosen: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    /// Ab großer Schrift bleibt unten nur der Knopf fest, der Rest läuft mit.
    private var scrollsAll: Bool { typeSize >= .xxLarge }

    var body: some View {
        let offers = PlusOffer.list(core.purchases)
        let selected = offers.first { $0.id == chosen } ?? offers.first
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptics.tap()
                onClose()
            } label: {
                Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(C("common.close"))
            .padding(.leading, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !typeSize.isAccessibilitySize {
                        MoodPicture(motif: .dinner, light: .night, state: .agreed, ratio: 2.1).padding(.bottom, 16)
                    }
                    Text(T("plus.headline")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    NoteLine(text: T("paywall.preview")).padding(.top, 5).padding(.bottom, 6)
                    gain("\(Quota.plusApplications)", T("plus.b.applications"), T("plus.free", Quota.freeApplications))
                    gain("\(Quota.plusPlans)", T("plus.b.plans"), T("plus.free", Quota.freePlans))
                    gain("∞", T("plus.b.advice"), T("plus.free.month"))
                    NoteLine(text: T("paywall.b.noboost")).padding(.top, 10)
                    if scrollsAll {
                        VStack(alignment: .leading, spacing: 12) {
                            choices(offers, selected: selected)
                            if let selected { fine(selected) }
                            links
                        }
                        .padding(.top, 16)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            VStack(spacing: 8) {
                if !scrollsAll { choices(offers, selected: selected) }
                if let selected {
                    Button { buy(selected) } label: {
                        if isBuying { ProgressView().tint(Palette.onAccent) } else { Text(title(selected)) }
                    }
                    .buttonStyle(.block)
                    .disabled(isBuying)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityIdentifier("buyPlus")
                    if !scrollsAll { fine(selected) }
                }
                if !scrollsAll { links }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 4)
            .background(Palette.paper)
            .overlay(alignment: .top) { Hair() }
        }
        .paperBackground()
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(item: $notice) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(C("common.ok"))))
        }
    }

    private func gain(_ number: String, _ text: String, _ free: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 4) {
                Text(number).font(Typo.mono(34, .largeTitle)).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .frame(width: 52, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(text).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                    Text(free).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            Hair()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func choices(_ offers: [PlusOffer], selected: PlusOffer?) -> some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 60)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(C("paywall.unavailable")).font(Typo.body).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(C("common.retry")) {
                        Task { await core.purchases.reloadProducts() }
                    }
                    .buttonStyle(.blockOutline)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(C("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .buttonStyle(.plain)
                            .font(Typo.small).foregroundStyle(Palette.sub)
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    choice(offer, isOn: offer.id == selected?.id)
                }
            }
        }
    }

    private func choice(_ offer: PlusOffer, isOn: Bool) -> some View {
        Button {
            Haptics.tick()
            chosen = offer.id
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.system(size: 22))
                    .foregroundStyle(isOn ? Palette.accent : Palette.sub)
                    .accessibilityHidden(true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        name(offer, isOn: isOn).fixedSize()
                        Spacer(minLength: 0)
                        price(offer, isOn: isOn).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        name(offer, isOn: isOn)
                        price(offer, isOn: isOn)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlusOffer, isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(offer.title).font(Typo.text(17, isOn ? .semibold : .regular, .body)).foregroundStyle(Palette.ink)
            if let perMonth = offer.perMonth {
                Text(perMonth).font(Typo.small).foregroundStyle(Palette.sub)
            }
        }
    }

    private func price(_ offer: PlusOffer, isOn: Bool) -> some View {
        Text(offer.price).font(Typo.text(17, isOn ? .semibold : .regular, .body)).monospacedDigit().foregroundStyle(Palette.ink)
    }

    /// Der Knopf nennt den Betrag; mit Gratis-Tagen steht der Betrag direkt darunter im Kleingedruckten.
    private func title(_ offer: PlusOffer) -> String {
        offer.trialDays > 0 ? C("paywall.cta.trial", offer.trialDays)
            : C("paywall.cta.start") + " · " + C("paywall.cta.price", offer.price, offer.period)
    }

    private func fine(_ offer: PlusOffer) -> some View {
        Text(fineText(offer)).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private func fineText(_ offer: PlusOffer) -> String {
        var text = C("paywall.fine.plain", offer.price, offer.period)
        if offer.trialDays > 0 {
            let first = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: .now) ?? .now
            text = C("paywall.fine.trialDate", offer.trialDays, first.longDay, offer.price, offer.period)
        }
        return offer.product == nil ? C("paywall.fine.sample") + " " + text : text
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 22) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
        .font(Typo.text(12, .medium, .caption))
        .foregroundStyle(Palette.sub)
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var linkButtons: some View {
        Button { restore() } label: { linkLabel(C("paywall.restore")) }.disabled(isRestoring)
        Button { openURL(core.config.legal.terms) } label: { linkLabel(C("paywall.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(C("paywall.privacy")) }
    }

    private func linkLabel(_ text: String) -> some View {
        Text(text).lineLimit(1).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
    }

    private func buy(_ offer: PlusOffer) {
        guard let product = offer.product, !isBuying else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    onClose()
                case .pending:
                    notice = Notice(title: C("paywall.pending.title"), message: C("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: C("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            if outcome == .restored { Haptics.success() }
            notice = RestoreText.of(outcome).map { Notice(title: $0.title, message: $0.message) }
        }
    }
}

/// Rückmeldung nach „Käufe laden“, gleich auf der Plus-Seite und in den Einstellungen. Gefundene Käufe sieht man, Abbrechen
/// war Absicht: dann kein Hinweis.
enum RestoreText {
    static func of(_ outcome: Purchases.RestoreOutcome) -> (title: String, message: String)? {
        switch outcome {
        case .restored, .cancelled: return nil
        case .notFound: return (C("paywall.restore.none.title"), C("paywall.restore.none.message"))
        case .unreachable: return (C("paywall.error.title"), C("paywall.restore.unreachable"))
        }
    }
}
