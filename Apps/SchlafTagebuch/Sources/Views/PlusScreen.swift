import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Ein Abo auf der Bezahlseite: Betrag und Zeitraum genau so, wie Apple abbucht.
struct PlusOffer: Identifiable, Equatable {
    let id: String
    let titleKey: String
    /// Betrag mit Zeitraum, z. B. „35,99 € im Jahr“.
    let price: String
    /// Beim Jahresabo der Betrag je Monat, kaufmännisch gerundet.
    var perMonth: String?
    let trialDays: Int
    /// `nil` nur bei den Beispielpreisen der Bildschirmfotos.
    let product: Product?

    /// Ein Zwölftel, auf zwei Stellen kaufmännisch gerundet.
    static func monthly(_ yearly: Decimal) -> Decimal {
        var share = yearly / 12
        var result = Decimal()
        NSDecimalRound(&result, &share, 2, .plain)
        return result
    }

    var isYearly: Bool { perMonth != nil }

    static func samples(_ config: SubscriptionConfig) -> [PlusOffer] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
        return [
            PlusOffer(id: "sample.yearly", titleKey: "plan.yearly", price: T("profile.sub.price", money(config.sampleYearlyPrice)),
                      perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PlusOffer(id: "sample.monthly", titleKey: "plan.monthly", price: T("plus.price.month", money(config.sampleMonthlyPrice)),
                      trialDays: 0, product: nil)
        ]
    }
}

/// Bezahlseite von Tintono Plus: oben, was man bekommt (ein Vergleich der Abende, ein Ausschnitt des Protokolls, der Verlauf),
/// als Beispiel benannt, darunter zwei Abos. Passt alles auf den Bildschirm, steht es fest; sonst rollt alles bis auf den Knopf.
/// Preis, Laufzeit, erste Abbuchung, Kündigung, Wiederherstellen und Schließen sind immer da.
struct PlusScreen: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var message: Message?

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    private var purchases: Purchases { core.purchases }

    /// Text des Kerns in der Sprache der App (Knöpfe, Zeiträume, Fehlermeldungen).
    private func kern(_ key: String, _ args: CVarArg...) -> String {
        String(format: core.config.texts[key] ?? key, locale: AppSprache.locale, arguments: args)
    }

    /// Nur für Bildschirmfotos (`-showPaywall YES`): ohne Abos von Apple Beispielpreise, nie in der App aus dem App Store.
    private var showsSamples: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        if purchases.products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    private var offers: [PlusOffer] {
        if showsSamples { return PlusOffer.samples(purchases.config) }
        var result: [PlusOffer] = []
        if let yearly = purchases.yearly {
            result.append(PlusOffer(id: yearly.id, titleKey: "plan.yearly", price: T("profile.sub.price", yearly.displayPrice),
                                    perMonth: PlusOffer.monthly(yearly.price).formatted(yearly.priceFormatStyle),
                                    trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusOffer(id: monthly.id, titleKey: "plan.monthly", price: T("plus.price.month", monthly.displayPrice),
                                    trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusOffer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if isBig {
                scrolling
            } else {
                ViewThatFits(in: .vertical) {
                    still
                    scrolling
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .coversStatusBar()
        .nachtBackground()
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $message) { info in
            Alert(title: Text(info.title), message: Text(info.text), dismissButton: .cancel(Text(T("common.done"))))
        }
    }

    // MARK: Aufbau

    /// Alles auf einen Blick, nichts ist angeschnitten.
    private var still: some View {
        VStack(alignment: .leading, spacing: 0) {
            offerHead
            picture.padding(.top, 18)
            Spacer(minLength: 16)
            plans
            buyButton.padding(.top, 14)
            finePrint.padding(.top, 10)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 4)
    }

    private var scrolling: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                offerHead
                if isBig {
                    // Erst der Nutzen in einem Satz, dann Preis und Knopf, danach das Beispiel.
                    Text(T("paywall.b.history") + " · " + T("paywall.b.compare") + " · " + T("paywall.b.pdf"))
                        .font(Typo.text(17))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                    plans.padding(.top, 20)
                    buyButton.padding(.top, 16)
                    finePrint.padding(.top, 20)
                    picture.padding(.top, 34)
                } else {
                    picture.padding(.top, 18)
                    plans.padding(.top, 24)
                    finePrint.padding(.top, 16)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 20)
        }
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .bottomAction { buyButton }
    }

    private var offerHead: some View {
        VStack(alignment: .leading, spacing: 6) {
            PageTitle(T("plus.title"), size: 28)
            Text(T("plus.free")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    // MARK: Teile

    private var topBar: some View {
        ZStack {
            if !isBig { Text(T("paywall.headline")).font(Typo.text(15)).foregroundStyle(Palette.muted) }
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(kern("common.close"))
                Spacer()
            }
        }
        .padding(.horizontal, Metrics.side)
        .background(Palette.ground)
        // Klare Kante, an der gerollter Text endet.
        .overlay(alignment: .bottom) { if isBig { Hairline() } }
    }

    private var picture: some View {
        let example = PlusPreview.paywallExample()
        return VStack(alignment: .leading, spacing: 14) {
            if let comparison = example.comparison {
                if isBig {
                    statement(comparison)
                    CompareSuns(item: comparison, isSmall: true)
                } else {
                    HStack(alignment: .center, spacing: 12) {
                        statement(comparison)
                        Spacer(minLength: 0)
                        CompareSuns(item: comparison, isSmall: true).fixedSize()
                    }
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("profile.pdf.title")).font(Typo.text(17, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
                if !isBig { ProtocolExcerpt(facts: example.facts) }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("paywall.b.history")).font(Typo.text(17, bold: true))
                Text(T("preview.example")).font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func statement(_ item: SleepMath.NoteComparison) -> some View {
        Text(T("plus.example.better", item.note.title)).font(Typo.title(21))
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(kern("paywall.unavailable")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(kern("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(QuietButtonStyle())
                    if purchases.canUseDeveloperUnlock {
                        Button(kern("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(Typo.text(15, bold: true)).tint(Palette.ink)
                            .frame(minHeight: 44)
                    }
                }
            }
            .padding(.top, 8)
        } else {
            VStack(spacing: 10) {
                ForEach(offers) { offer in planRow(offer) }
            }
        }
    }

    /// Zweite Zeile eines Abos: Betrag je Monat, Gratis-Tage oder ihr Fehlen. Ohne Anspruch steht nichts von „gratis“ da.
    private func detail(_ offer: PlusOffer) -> String? {
        if let perMonth = offer.perMonth {
            let equal = T("plus.permonth", perMonth)
            return isBig && offer.trialDays > 0 ? T("plus.trial.days", offer.trialDays) + ", " + equal : equal
        }
        if offer.trialDays > 0 { return T("plus.trial.days", offer.trialDays) }
        return offers.contains { $0.trialDays > 0 } ? T("plus.trial.none") : nil
    }

    private func planRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let circle = StateCircle(on: on, size: isBig ? 32 : 24, fill: Palette.pick, mark: Palette.onPick, ring: Palette.horizon, ringWidth: 1.7)
        let title = Text(kern(offer.titleKey)).font(Typo.text(17, bold: true))
        let price = Text(offer.price).font(Typo.text(17, bold: true)).monospacedDigit()
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            Group {
                if isBig {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 14) {
                            circle
                            title
                        }
                        price
                        detailText(offer)
                    }
                    .padding(.vertical, 8)
                } else {
                    HStack(spacing: 14) {
                        circle
                        VStack(alignment: .leading, spacing: 1) {
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 8) {
                                    title.fixedSize()
                                    Spacer(minLength: 0)
                                    price.fixedSize()
                                }
                                VStack(alignment: .leading, spacing: 1) {
                                    title
                                    price
                                }
                            }
                            detailText(offer)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(on ? Palette.ink : Palette.line, lineWidth: on ? 2 : 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder private func detailText(_ offer: PlusOffer) -> some View {
        if let text = detail(offer) {
            Text(text).font(Typo.text(15)).monospacedDigit().foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Palette.onAccent)
            } else if let selected {
                // Der Preis steht bei jeder Schriftgröße auf dem Knopf.
                if selected.trialDays > 0 {
                    TwoLineLabel(title: T("plus.cta.trial", selected.trialDays), detail: T("plus.cta.then", selected.price))
                } else {
                    TwoLineLabel(title: T("plus.cta.start"), detail: selected.price)
                }
            } else {
                Text(T("plus.cta.start"))
            }
        }
        .buttonStyle(MainButtonStyle(height: isBig ? 96 : 60))
        .disabled(selected == nil || isBuying)
    }

    private var finePrint: some View {
        VStack(spacing: 0) {
            if let text = finePrintText {
                Text(text).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(isBig ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: isBig ? .leading : .center)
            }
            if isBig {
                VStack(spacing: 0) {
                    Button { Task { await restore() } } label: { ListRow(kern("paywall.restore")) }.disabled(isRestoring)
                    Button { openURL(core.config.legal.terms) } label: { ListRow(kern("paywall.terms")) }
                    Button { openURL(core.config.legal.privacy) } label: { ListRow(kern("paywall.privacy")) }
                }
                .buttonStyle(.plain)
                .padding(.top, 16)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 26) { links }
                    VStack(spacing: 0) { links }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Erste Abbuchung, Verlängerung und Kündigungsfrist des gewählten Abos.
    private var finePrintText: String? {
        guard let selected else { return nil }
        var parts: [String] = []
        if selected.trialDays > 0 {
            let charge = Calendar.current.date(byAdding: .day, value: selected.trialDays, to: CoreClock.now) ?? CoreClock.now
            parts.append(T("plus.fine.first", charge.local(date: .long, time: .omitted)))
        }
        parts.append(selected.isYearly ? T("plus.fine.yearly") : T("plus.fine.monthly"))
        return parts.joined(separator: " ")
    }

    @ViewBuilder private var links: some View {
        Button { Task { await restore() } } label: { linkLabel(kern("paywall.restore")) }.disabled(isRestoring)
        Button { openURL(core.config.legal.terms) } label: { linkLabel(kern("paywall.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(kern("paywall.privacy")) }
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title).font(Typo.text(13)).foregroundStyle(Palette.ink)
            .lineLimit(1)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }

    // MARK: Kauf

    private func buy() async {
        // Beispielpreise lassen sich nicht kaufen.
        guard let offer = selected, let product = offer.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                await Self.remindBeforeTrialEnds(days: offer.trialDays)
                onClose()
            case .pending:
                message = Message(title: kern("paywall.pending.title"), text: kern("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            message = Message(title: kern("paywall.error.title"), text: error.localizedDescription)
        }
    }

    /// Zwei Tage vor Ende des Gratis-Tests, mit dem Weg zum Kündigen (gleiche Kennung wie im Kern).
    static func remindBeforeTrialEnds(days: Int, now: Date = .now) async {
        guard days > 1, await Reminders.requestPermission() else { return }
        let date = now.addingTimeInterval(TimeInterval(Reminders.trialReminderDay(trialDays: days)) * 86_400)
        await Reminders.scheduleOnce(id: "core.trial", at: date, title: "Tintono", body: T("core.trial.notification"))
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        switch await purchases.restorePurchases() {
        case .restored: Haptics.success()
        case .cancelled: break
        case .unreachable: message = Message(title: kern("paywall.error.title"), text: T("profile.restore.unreachable"))
        case .notFound: message = Message(title: kern("paywall.restore.none.title"), text: kern("paywall.restore.none.message"))
        }
    }
}
