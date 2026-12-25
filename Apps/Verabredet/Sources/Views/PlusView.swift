import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, wie es auf der Plus-Seite steht. Der große Preis ist immer der Betrag, den Apple abbucht.
struct PlusOffer: Identifiable {
    let id: String
    let title: String
    let price: String
    let isYear: Bool
    /// „Jahr“ oder „Monat“.
    let period: String
    /// Nur beim Jahr: „5,00 € im Monat“, damit beide Preise vergleichbar sind.
    var perMonth: String?
    var trialDays = 0
    /// `nil` bei den geplanten Preisen (Verkauf noch gesperrt) und den Beispielpreisen der Bildschirmfotos.
    var product: Product?

    @MainActor
    static func list(_ purchases: Purchases) -> [PlusOffer] {
        guard AppRecipe.sellsPlus else { return planned(purchases.config) }
        #if DEBUG
        if usesSamples(purchases) { return planned(purchases.config) }
        #endif
        var out: [PlusOffer] = []
        if let product = purchases.yearly {
            let month = (product.price / 12).formatted(product.priceFormatStyle)
            out.append(PlusOffer(id: product.id, title: T("plus.year"), price: product.displayPrice, isYear: true, period: C("period.year"),
                                 perMonth: T("plus.perMonth", month), trialDays: purchases.trialDays(for: product), product: product))
        }
        if let product = purchases.monthly {
            out.append(PlusOffer(id: product.id, title: T("plus.month"), price: product.displayPrice, isYear: false,
                                 period: C("period.month"), trialDays: purchases.trialDays(for: product), product: product))
        }
        return out
    }

    /// Preise aus dem Rezept. Solange Plus nicht verkauft wird, steht „Geplante Preise“ darüber.
    static func planned(_ config: SubscriptionConfig) -> [PlusOffer] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
        return [
            PlusOffer(id: "planned.year", title: T("plus.year"), price: money(config.sampleYearlyPrice), isYear: true,
                      period: C("period.year"), perMonth: T("plus.perMonth", money(config.sampleYearlyPrice / 12))),
            PlusOffer(id: "planned.month", title: T("plus.month"), price: money(config.sampleMonthlyPrice), isYear: false,
                      period: C("period.month"))
        ]
    }

    #if DEBUG
    /// Bildschirmfotos (`-showPaywall YES`): Im Simulator liefert Apple keine oder fremde Preise.
    @MainActor
    private static func usesSamples(_ purchases: Purchases) -> Bool {
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        guard let local = Locale.current.currency?.identifier else { return purchases.products.isEmpty }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
    }
    #endif
}

/// Plus: links die Zahl groß und leicht, daneben, was sie bedeutet, rechts Punkte für „gratis“ und „mit Plus“. Preis, Laufzeit,
/// Verlängerung und Kündigung stehen beim Knopf. Kein Vorrang gegen Geld, kein zweites Angebot beim Schließen.
/// Solange es keine echten Mitglieder gibt (`AppRecipe.plusIsForSale`), ist der Kauf gesperrt und die Seite sagt das offen.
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

    private var sells: Bool { AppRecipe.sellsPlus }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let offers = PlusOffer.list(core.purchases)
        let selected = offers.first { $0.id == chosen } ?? offers.first
        VStack(spacing: 0) {
            SheetTop(title: T("paywall.headline", T("app.name")), onClose: onClose)
            if big {
                // Erst Preis und Knopf, dann der Rest: So steht der Preis ohne Blättern da.
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        headline
                        purchase(offers, selected: selected).padding(.top, 18)
                        gains.padding(.top, 30)
                        links.padding(.top, 20)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Palette.margin)
                    .padding(.bottom, 24)
                }
                .scrollForScreenshots()
            } else {
                // Vorteile, Preise, Bedingungen: ein Stück ohne festen Fuß, damit nie eine Zeile halb verdeckt ist. Wird es in einer
                // Sprache zu lang, macht erst das Bild Platz; reicht auch das nicht, rollt alles gemeinsam.
                ViewThatFits(in: .vertical) {
                    page(offers, selected: selected, picture: 124)
                    page(offers, selected: selected, picture: 92)
                    page(offers, selected: selected, picture: 0)
                    ScrollView { page(offers, selected: selected, picture: 0) }.scrollForScreenshots()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .paperBackground()
        .task {
            if sells { await core.purchases.loadProducts() }
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(item: $notice) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(C("common.ok"))))
        }
    }

    private func page(_ offers: [PlusOffer], selected: PlusOffer?, picture: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if picture > 0 {
                MoodPicture(motif: .dinner, light: .night, height: picture).padding(.top, 8).padding(.bottom, 18)
            }
            headline.padding(.top, picture > 0 ? 0 : 8)
            gains.padding(.top, 12)
            purchase(offers, selected: selected).padding(.top, 18)
            links.padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Palette.margin)
        .padding(.bottom, 8)
    }

    // MARK: Was Plus bringt

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            Txt(T("plus.headline"), .title).accessibilityAddTraits(.isHeader)
            Txt(T("paywall.preview"), .note, Palette.sub)
        }
    }

    private var gains: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Genau über den Punkten, die er erklärt.
            if !big { legend.frame(maxWidth: .infinity, alignment: .trailing) }
            gain("\(Quota.plusApplications)", T("plus.b.applications"), T("plus.free", Quota.freeApplications),
                 dots: (Quota.freeApplications, Quota.plusApplications))
            gain("\(Quota.plusPlans)", T("plus.b.plans"), T("plus.free", Quota.freePlans), dots: (Quota.freePlans, Quota.plusPlans))
            gain("∞", T("advice.title"), T("plus.free.month"), dots: nil)
            FootLine(text: T("paywall.b.noboost")).padding(.top, big ? 18 : 8)
        }
    }

    private func gain(_ number: String, _ text: String, _ free: String, dots: (free: Int, all: Int)?) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .center, spacing: 0))
        return layout {
            Txt(number, .number).frame(width: big ? nil : 54, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Txt(text, .body, weight: .semibold)
                Txt(free, .note, Palette.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let dots, !big {
                HStack(spacing: 5) {
                    ForEach(0..<dots.all, id: \.self) { index in dot(plus: index >= dots.free) }
                }
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: 58)
        .accessibilityElement(children: .combine)
    }

    private func dot(plus: Bool) -> some View {
        Circle().fill(plus ? Palette.accent : Palette.ink2).frame(width: 15, height: 15)
    }

    /// Beschriftet die Punkte.
    private var legend: some View {
        HStack(spacing: 6) {
            dot(plus: false)
            Txt(T("plus.legend.free"), .foot, Palette.sub).padding(.trailing, 10)
            dot(plus: true)
            Txt(T("plus.legend.plus"), .foot, Palette.sub)
        }
        .accessibilityHidden(true)
    }

    // MARK: Preis und Knopf

    @ViewBuilder
    private func purchase(_ offers: [PlusOffer], selected: PlusOffer?) -> some View {
        if !sells {
            // Nichts zu kaufen: eine schlichte Zeile statt eines Knopfs, der nichts tut.
            VStack(alignment: .leading, spacing: 0) {
                prices(offers)
                Txt(T("plus.locked"), .body, weight: .semibold).padding(.top, 14)
                Txt(T("plus.locked.note"), .note, Palette.sub).padding(.top, 2)
            }
        } else if let selected {
            VStack(spacing: big ? 14 : 9) {
                VStack(spacing: 8) {
                    ForEach(offers) { offer in choice(offer, isOn: offer.id == selected.id) }
                }
                .padding(.bottom, 3)
                Button { buy(selected) } label: {
                    if isBuying {
                        ProgressView().tint(Palette.onAccent)
                    } else {
                        Txt(title(selected), .button, nil, inset: 68)
                    }
                }
                .buttonStyle(PillButtonStyle())
                .disabled(isBuying)
                .accessibilityIdentifier("buyPlus")
                FootLine(text: fine(selected), centered: !big)
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 80)
        } else {
            VStack(alignment: .leading, spacing: 9) {
                Txt(C("paywall.unavailable"), .note, Palette.sub)
                Pill(C("common.retry"), .second) {
                    Task { await core.purchases.reloadProducts() }
                }
                if core.purchases.canUseDeveloperUnlock {
                    LinkButton(C("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                }
            }
        }
    }

    /// Verkauf gesperrt: die geplanten Preise als Auskunft, nichts zum Auswählen.
    private func prices(_ offers: [PlusOffer]) -> some View {
        VStack(alignment: .leading, spacing: big ? 10 : 6) {
            FootLine(text: T("plus.planned"))
            ForEach(offers) { offer in priceLine(offer) }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func priceLine(_ offer: PlusOffer) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Txt(offer.title, .body, weight: .semibold, inset: big ? 130 : 40)
                if let perMonth = offer.perMonth, !big { Txt(perMonth, .note, Palette.sub) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Txt(offer.price, .body, weight: .semibold, inset: big ? 130 : 40).monospacedDigit()
            if let perMonth = offer.perMonth, big { Txt(perMonth, .note, Palette.sub, inset: 130) }
        }
    }

    private func choice(_ offer: PlusOffer, isOn: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous)
        return Button {
            Haptics.tick()
            chosen = offer.id
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.system(size: big ? 30 : 22))
                    .foregroundStyle(isOn ? Palette.accent : Palette.ring)
                    .accessibilityHidden(true)
                priceLine(offer)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: offer.isYear ? 64 : 52)
            .overlay { shape.strokeBorder(isOn ? Palette.accent : Palette.hair, lineWidth: 1.5) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Der Knopf nennt den Betrag; mit Gratis-Tagen steht der Betrag direkt darunter im Kleingedruckten.
    private func title(_ offer: PlusOffer) -> String {
        if offer.trialDays > 0 { return C("paywall.cta.trial", offer.trialDays) }
        return T(offer.isYear ? "plus.buy.year" : "plus.buy.month", offer.price)
    }

    private func fine(_ offer: PlusOffer) -> String {
        var text = T(offer.isYear ? "plus.fine.year" : "plus.fine.month")
        if offer.trialDays > 0 {
            let first = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: .now) ?? .now
            text = C("paywall.fine.trialDate", offer.trialDays, first.longDay, offer.price, offer.period)
        }
        return offer.product == nil ? C("paywall.fine.sample") + " " + text : text
    }

    /// Wiederherstellen, Bedingungen und Datenschutz gibt es immer, auch solange nichts zu kaufen ist.
    @ViewBuilder
    private var links: some View {
        if big {
            VStack(alignment: .leading, spacing: 0) { linkButtons }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) { linkButtons }.fixedSize()
                VStack(spacing: 0) { linkButtons }
            }
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        Button { restore() } label: { linkLabel(C("paywall.restore")) }.buttonStyle(.plain).disabled(isRestoring)
        Button { openURL(core.config.legal.terms) } label: { linkLabel(C("paywall.terms")) }.buttonStyle(.plain)
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(C("paywall.privacy")) }.buttonStyle(.plain)
    }

    private func linkLabel(_ text: String) -> some View {
        Txt(text, big ? .note : .foot, Palette.sub, weight: .medium)
            .multilineTextAlignment(.leading)
            .frame(minWidth: 44, minHeight: big ? 70 : 44, alignment: big ? .leading : .center)
            .contentShape(Rectangle())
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

/// Rückmeldung nach „Käufe wiederherstellen“, gleich auf der Plus-Seite und in den Einstellungen. Gefundene Käufe sieht man, Abbrechen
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
