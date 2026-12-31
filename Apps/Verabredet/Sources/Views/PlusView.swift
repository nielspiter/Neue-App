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

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = period
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    @MainActor
    static func list(_ purchases: Purchases) -> [PlusOffer] {
        guard AppRecipe.sellsPlus else { return planned(purchases.config) }
        #if DEBUG
        if usesSamples(purchases) { return planned(purchases.config) }
        #endif
        var out: [PlusOffer] = []
        if let product = purchases.yearly {
            let month = Money.store(product.price / 12, style: product.priceFormatStyle)
            out.append(PlusOffer(id: product.id, title: T("plus.year"), price: product.textPrice, isYear: true, period: C("period.year"),
                                 perMonth: T("plus.perMonth", month), trialDays: purchases.trialDays(for: product), product: product))
        }
        if let product = purchases.monthly {
            out.append(PlusOffer(id: product.id, title: T("plus.month"), price: product.textPrice, isYear: false,
                                 period: C("period.month"), trialDays: purchases.trialDays(for: product), product: product))
        }
        return out
    }

    /// Preise aus dem Rezept. Solange Plus nicht verkauft wird, steht „Geplant sind“ darüber.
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

/// Plus. Solange es keine echten Mitglieder gibt (`AppRecipe.plusIsForSale`), ist nichts zu kaufen: Die Seite zeigt, was Plus bringen
/// wird, nennt die geplanten Preise und führt gratis weiter (`PlusPreview`). Mit dem Verkauf: Bild, drei Vorteile, Preise; Laufzeit,
/// Verlängerung und Kündigung stehen beim Knopf. Kein Vorrang gegen Geld, kein zweites Angebot beim Schließen.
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
            if !sells {
                PlusPreview(offers: offers, links: { links }, onClose: onClose)
            } else if big {
                largePage(offers, selected: selected)
            } else {
                // Vorteile, Preise, Bedingungen: ein Stück ohne festen Fuß, damit nie eine Zeile halb verdeckt ist. Wird es in einer
                // Sprache zu lang, macht erst das Bild Platz; reicht auch das nicht, rollt alles gemeinsam.
                ViewThatFits(in: .vertical) {
                    page(offers, selected: selected, picture: 188)
                    page(offers, selected: selected, picture: 150)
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
                PlaceScene(motif: .dinner, light: .night)
                    .frame(height: picture)
                    .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
                    .padding(.top, 8)
                    .padding(.bottom, 18)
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

    /// Sehr große Schrift: Beide Preise und der Knopf stehen fest, darüber rollt der Rest, die Bedingungen zuerst.
    private func largePage(_ offers: [PlusOffer], selected: PlusOffer?) -> some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                Group {
                    Txt(T("plus.headline"), .title).accessibilityAddTraits(.isHeader).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    if let selected {
                        FootLine(text: fine(selected)).padding(.top, 8).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    } else {
                        purchase(offers, selected: nil).padding(.top, 18)
                    }
                    Txt(T("paywall.preview"), .note, Palette.sub).padding(.top, 18)
                    gains.padding(.top, 18)
                    links.padding(.top, 20).padding(.bottom, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
            }
            .scrollForScreenshots()
            if let selected {
                BottomArea {
                    VStack(spacing: 8) {
                        ForEach(offers) { offer in choice(offer, isOn: offer.id == selected.id) }
                    }
                    buyButton(selected)
                    // Betrag und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                    FootLine(text: selected.renewalLine, centered: true).accessibilityIdentifier("paywall.renewal")
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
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
            gain("\(Quota.plusApplications)", T("plus.b.applications"), T("plus.free", Quota.freeApplications))
            gain("\(Quota.plusPlans)", T("plus.b.plans"), T("plus.free", Quota.freePlans))
            gain("∞", T("advice.title"), T("plus.free.month"))
        }
    }

    private func gain(_ number: String, _ text: String, _ free: String) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .center, spacing: 0))
        return layout {
            Txt(number, .number).frame(width: big ? nil : 54, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Txt(text, .body, weight: .semibold)
                Txt(free, .note, Palette.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 58)
        .accessibilityElement(children: .combine)
    }

    // MARK: Preis und Knopf

    @ViewBuilder
    private func purchase(_ offers: [PlusOffer], selected: PlusOffer?) -> some View {
        if let selected {
            VStack(spacing: 9) {
                VStack(spacing: 8) {
                    ForEach(offers) { offer in choice(offer, isOn: offer.id == selected.id) }
                }
                .padding(.bottom, 3)
                buyButton(selected)
                FootLine(text: fine(selected))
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

    private func buyButton(_ offer: PlusOffer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(Palette.onAccent)
            } else {
                Txt(title(offer), .button, nil, inset: 68)
            }
        }
        .buttonStyle(PillButtonStyle())
        .disabled(isBuying)
        .accessibilityIdentifier("buyPlus")
    }

    @ViewBuilder
    private func priceLine(_ offer: PlusOffer) -> some View {
        if big {
            // Nur der Betrag, den Apple abbucht, und wofür: So passen beide Preise und der Knopf auf jedes iPhone.
            VStack(alignment: .leading, spacing: 0) {
                Txt(offer.price, .body, weight: .semibold, inset: 130).monospacedDigit()
                Txt(offer.title, .note, Palette.sub, inset: 130)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Txt(offer.title, .body, weight: .semibold)
                    if let perMonth = offer.perMonth { Txt(perMonth, .note, Palette.sub) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Txt(offer.price, .body, weight: .semibold).monospacedDigit()
            }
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
        var text = T(offer.isYear ? "plus.fine.year" : "plus.fine.month") + " " + T("plus.samePrice")
        if offer.trialDays > 0 {
            let first = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: .now) ?? .now
            text = C("paywall.fine.trialDate", offer.trialDays, first.longDay, offer.price, offer.period)
        }
        return offer.product == nil ? C("paywall.fine.sample") + " " + text : text
    }

    /// Bedingungen und Datenschutz gibt es immer. „Käufe wiederherstellen“ erst, wenn Plus verkauft wird: Vorher hat niemand etwas gekauft.
    @ViewBuilder
    private var links: some View {
        if big {
            VStack(alignment: .leading, spacing: 0) { linkButtons }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: sells ? 16 : 28) { linkButtons }.fixedSize()
                VStack(alignment: .leading, spacing: 0) { linkButtons }
            }
            .frame(maxWidth: .infinity, alignment: sells ? .leading : .center)
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        if sells { Button { restore() } label: { linkLabel(C("paywall.restore")) }.buttonStyle(.plain).disabled(isRestoring) }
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

/// Maße der Plus-Seite je Bildschirm. Auf dem iPhone SE lag der Kasten mit den geplanten Preisen halb unter dem Knopf.
enum PlusFit {
    static func isShort(screen: CGFloat) -> Bool { screen < 700 }
    /// Höhe der Ortsbilder: Auf dem kleinen iPhone geben sie nach, nicht der Text.
    static func stripHeight(screen: CGFloat) -> CGFloat { isShort(screen: screen) ? 72 : 120 }
}

/// Plus, solange nichts verkauft wird: fünf Orte mit einem Platz zeigen, worum es geht. Zwei davon sind gratis, drei kämen
/// dazu (gestrichelt). Darunter die zwei anderen Vorteile, dann offen: noch nicht zu kaufen, und was geplant ist. Der eine Knopf führt zurück.
struct PlusPreview<Links: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let offers: [PlusOffer]
    @ViewBuilder let links: Links
    let onClose: () -> Void

    private static var gap: CGFloat { 6 }
    /// Ein Ort je Anfrage, die Plus in der Woche erlaubt.
    private static var places: [(motif: PlaceMotif, light: DayLight)] {
        [(.reading, .night), (.ice, .dusk), (.market, .day), (.museum, .dusk), (.park, .day)]
    }

    private var big: Bool { typeSize.isAccessibilitySize }
    private var shown: Int { min(Quota.plusApplications, Self.places.count) }

    var body: some View {
        if big {
            largePage
        } else if PlusFit.isShort(screen: Typo.screenHeight) {
            shortPage
        } else {
            FootPage {
                Txt(T("plus.preview.title"), .first).accessibilityAddTraits(.isHeader).padding(.top, 2)
                strips.padding(.top, 14)
                gain(T("plus.plans.title"), T("plus.plans.free")).padding(.top, 16)
                gain(T("plus.advice.title"), T("plus.advice.free")).padding(.top, 11)
                planned.padding(.top, 16)
            } foot: {
                goOn
                links
            }
        }
    }

    /// Kleines iPhone: flachere Bilder, der Kasten mit den Preisen gleich danach und immer ganz zu sehen; bei größerer Schrift steht er
    /// noch vor den Bildern.
    private var shortPage: some View {
        let pricesFirst = typeSize > .large
        return VStack(spacing: 0) {
            WholeBlocksScroll {
                Group {
                    Txt(T("plus.preview.title"), .first).accessibilityAddTraits(.isHeader).padding(.top, 2)
                    if pricesFirst { planned.padding(.top, 12) }
                    strips.padding(.top, 12)
                    if !pricesFirst { planned.padding(.top, 14) }
                    gain(T("plus.plans.title"), T("plus.plans.free")).padding(.top, 16)
                    gain(T("plus.advice.title"), T("plus.advice.free")).padding(.top, 11).padding(.bottom, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
            }
            .scrollForScreenshots()
            BottomArea {
                goOn
                links
            }
        }
    }

    /// Sehr große Schrift: „Noch nicht zu kaufen“, die geplanten Preise und „Gratis weitermachen“ stehen fest, darüber rollt der Rest.
    /// Zuerst kommen kurze Zeilen: Ein hoher Block rutscht sonst ganz nach unten und lässt den Ausschnitt halb leer.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                Group {
                    Txt(T("plus.preview.title"), .first).accessibilityAddTraits(.isHeader).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Txt(T("plus.strip.free", Quota.freeApplications), .body, weight: .semibold).padding(.top, 14)
                    Txt(T("plus.strip.more", Quota.plusApplications - Quota.freeApplications), .body, Palette.accent, weight: .semibold)
                        .padding(.top, 4)
                    gain(T("plus.plans.title"), T("plus.plans.free")).padding(.top, 26)
                    gain(T("plus.advice.title"), T("plus.advice.free")).padding(.top, 22)
                    Txt(T("plus.locked")).padding(.top, 30)
                    ForEach(offers) { offer in price(offer, inset: 40).padding(.top, 10) }
                    Txt(T("plus.samePrice"), .note, Palette.sub).padding(.top, 10)
                    links.padding(.top, 24).padding(.bottom, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
            }
            .scrollForScreenshots()
            BottomArea {
                VStack(alignment: .leading, spacing: 0) {
                    Txt(T("plus.locked.title"), .foot, Palette.sub)
                    ForEach(offers) { offer in
                        Txt(T(offer.isYear ? "plus.perYear" : "plus.perMonth", offer.price), .body, weight: .semibold)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                goOn
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func price(_ offer: PlusOffer, inset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(T(offer.isYear ? "plus.perYear" : "plus.perMonth", offer.price), .body, weight: .semibold, inset: inset)
            if let perMonth = offer.perMonth { Txt(perMonth, .note, Palette.sub, inset: inset) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var goOn: some View {
        Pill(T("plus.goOn"), action: onClose).accessibilityIdentifier("plusGoOn")
    }

    private var strips: some View {
        let free = min(Quota.freeApplications, shown)
        let width = (Typo.screenWidth - 2 * Palette.margin - Self.gap * CGFloat(shown - 1)) / CGFloat(shown)
        func across(_ count: Int) -> CGFloat { width * CGFloat(count) + Self.gap * CGFloat(max(0, count - 1)) }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: Self.gap) {
                ForEach(0..<shown, id: \.self) { strip(Self.places[$0], width: width, isFree: $0 < free) }
            }
            .accessibilityHidden(true)
            HStack(alignment: .top, spacing: Self.gap) {
                bracket(T("plus.strip.free", free), Palette.ink, width: across(free))
                bracket(T("plus.strip.more", shown - free), Palette.accent, width: across(shown - free))
            }
        }
    }

    /// Gratis ist der Platz angefragt, mit Plus käme er dazu: noch gestrichelt.
    private func strip(_ place: (motif: PlaceMotif, light: DayLight), width: CGFloat, isFree: Bool) -> some View {
        PlaceScene(motif: place.motif, light: place.light, crop: .strip)
            .frame(width: width, height: PlusFit.stripHeight(screen: Typo.screenHeight))
            .clipShape(RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous))
            .padding(.bottom, 22)
            .overlay(alignment: .bottom) {
                SeatCircle(seat: .me, state: isFree ? .applied : .free, size: 44, wordy: false)
                    .background { Circle().fill(Palette.paper).padding(-3) }
            }
    }

    private func bracket(_ text: String, _ color: Color, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Rectangle().fill(color).frame(height: 2).accessibilityHidden(true)
            Txt(text, .body, color, weight: .semibold, inset: Typo.screenWidth - width)
        }
        .frame(width: width, alignment: .leading)
    }

    private func gain(_ title: String, _ free: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(title, .body, weight: .semibold)
            Txt(free, .note, Palette.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Die geplanten Preise als Auskunft, nichts zum Auswählen.
    private var planned: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(T("plus.locked.title"), .heading, inset: 72)
            Txt(T("plus.locked"), inset: 72).padding(.top, 4)
            Txt(T("plus.samePrice"), .note, Palette.sub, inset: 72).padding(.top, 4)
            HStack(alignment: .top, spacing: 12) {
                ForEach(offers) { offer in price(offer, inset: 230) }
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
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
