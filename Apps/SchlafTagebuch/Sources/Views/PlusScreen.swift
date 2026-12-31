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

    /// „danach 35,99 € im Jahr“; ohne Gratis-Tage nur Betrag und Zeitraum.
    var costLine: String { trialDays > 0 ? T("plus.cta.then", price) : price }

    /// Dasselbe mit der Verlängerung, wo die Bedingungen nicht fest am Knopf stehen.
    var renewalLine: String { T("paywall.renewsLine", costLine) }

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

/// Bezahlseite von Tintono Plus: ein Ergebnis groß (Vergleich der Abende, als Beispiel benannt), drei kurze Zeilen zum Rest, zwei Abos. Passt alles auf den Bildschirm, steht es fest; sonst rollt alles bis auf den Knopf.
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
    @AppStorage(LookVariant.key) private var look = ""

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
            result.append(PlusOffer(id: yearly.id, titleKey: "plan.yearly", price: T("profile.sub.price", yearly.textPrice),
                                    perMonth: Money.store(PlusOffer.monthly(yearly.price), style: yearly.priceFormatStyle),
                                    trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusOffer(id: monthly.id, titleKey: "plan.monthly", price: T("plus.price.month", monthly.textPrice),
                                    trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusOffer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if isBold { boldPage } else { classicPage }
        }
        .nachtBackground()
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $message) { info in
            Alert(title: Text(info.title), message: Text(info.text), dismissButton: .cancel(Text(T("common.done"))))
        }
    }

    private var classicPage: some View {
        Group {
            if isBig {
                scrolling
            } else {
                ViewThatFits(in: .vertical) {
                    still(sun: 92)
                    still(sun: 80)
                    still(sun: 70)
                    still(sun: 60)
                    still(sun: 50)
                    still(sun: 50, row: 32)
                    still(sun: 42, row: 30)
                    scrolling
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .coversStatusBar()
    }

    // MARK: Aufbau

    /// Alles auf einen Blick, nichts ist angeschnitten.
    private func still(sun: CGFloat, row: CGFloat = 44) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            offerHead
            Spacer(minLength: 14)
            picture(radius: sun, row: row)
            Spacer(minLength: 14)
            plans
            buyButton(showsPrice: false).padding(.top, 14)
            finePrint.padding(.top, 10)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 4)
    }

    /// Rollend (kleines iPhone oder sehr große Schrift): ein Satz Nutzen, gleich darunter beide Abos, damit keines unter dem festen Knopf
    /// verschwindet, gleich dabei die Bedingungen des Abos, dann das Bild.
    private var scrolling: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                offerHead
                plans.padding(.top, 8)
                fineText.padding(.top, isBig ? 20 : 8)
                picture(radius: isBig ? 78 : 60).padding(.top, isBig ? 32 : 24)
                fineLinks.frame(maxWidth: .infinity).padding(.top, isBig ? 24 : 16)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, Metrics.softEdge(isBig: isBig))
        }
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .softBottom()
        .bottomAction(staysFixed: true) { buyButton(showsPrice: true, namesRenewal: true) }
    }

    private var offerHead: some View {
        VStack(alignment: .leading, spacing: 6) {
            PageTitle(T("plus.title"), size: 34)
        }
        .padding(.top, 14)
    }

    // MARK: Teile

    private var topBar: some View {
        ZStack {
            Text(T("paywall.headline")).font(Typo.scaled(17, weight: .regular, limit: 24)).foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal, 52)
            HStack {
                RoundHeadButton(label: kern("common.close"), action: onClose)
                Spacer()
            }
        }
        .padding(.horizontal, Metrics.side)
        // Oben etwas Luft: Sonst schneidet der Streifen unter der Statusleiste (`coversStatusBar`) den Kreis oben an.
        .padding(.top, isBig ? 6 : 4)
        .padding(.bottom, isBig ? 6 : 0)
        .background(Palette.ground)
        // Klare Kante, an der gerollter Text endet.
        .overlay(alignment: .bottom) { if isBig { Hairline() } }
    }

    /// Das eine Bild der Seite: ein Vergleich, wie ihn der Verlauf mit Plus aus den eigenen Einträgen rechnet und zeichnet.
    /// Immer erfunden und direkt darunter so benannt.
    private func picture(radius: CGFloat, row: CGFloat = 44) -> some View {
        // Zwei Sonnen nebeneinander müssen auf schmale iPhones passen, mit mindestens 12 Punkt dazwischen.
        let fitting = min(radius, (UIScreen.main.bounds.width - 2 * Metrics.side) / 4 - 6)
        return VStack(alignment: .leading, spacing: 0) {
            if let item = PlusPreview.paywallExample() {
                PaywallSuns(item: item, radius: fitting, glow: true)
                Text(T("preview.example")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
            }
            VStack(spacing: 0) {
                benefit(T("paywall.b.history"), height: row)
                benefit(T("paywall.b.pdf"), height: row)
                benefit(T("plus.free"), height: row, color: Palette.muted)
            }
            .padding(.top, 20)
        }
    }

    /// `air` = so viel darf die Zeile oben und unten wachsen, wenn auf der Seite Platz frei ist. Zur nötigen Höhe zählt es nicht.
    private func benefit(_ text: String, height: CGFloat, air: CGFloat = 0, size: CGFloat = 16, inset: CGFloat = 4,
                         color: Color = Palette.ink) -> some View {
        VStack(spacing: 0) {
            if air > 0 { Color.clear.frame(minHeight: 0, idealHeight: 0, maxHeight: air) }
            Text(text).font(Typo.text(size)).foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, inset)
                .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
            if air > 0 { Color.clear.frame(minHeight: 0, idealHeight: 0, maxHeight: air) }
        }
        .overlay(alignment: .top) { Hairline() }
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
            VStack(spacing: 0) {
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
        let title = Text(kern(offer.titleKey)).font(Typo.text(17, bold: on))
        let price = Text(offer.price).font(Typo.text(17, bold: on))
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
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            // Ruhige Zeilen mit Trennlinie; gewählt heißt Haken und fett.
            .overlay(alignment: .top) { if offer.id != offers.first?.id { Hairline() } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder private func detailText(_ offer: PlusOffer) -> some View {
        if let text = detail(offer) {
            Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Steht die Preiszeile direkt darüber, genügt ein Satz; rollt die Seite, steht der Preis auch auf dem Knopf.
    /// `namesRenewal`: Die Bedingungen rollen mit, darum nennt der feste Knopf auch die Verlängerung.
    private func buyButton(showsPrice: Bool, namesRenewal: Bool = false) -> some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Palette.onPick)
            } else if let selected {
                let isTrial = selected.trialDays > 0
                let title = isTrial ? T("plus.cta.trial", selected.trialDays) : T("plus.cta.start")
                if showsPrice {
                    TwoLineLabel(title: title, detail: namesRenewal ? selected.renewalLine : selected.costLine)
                } else {
                    Text(title)
                }
            } else {
                Text(T("plus.cta.start"))
            }
        }
        // Fest unten: in sehr großer Schrift höchstens 26 groß, damit darüber Platz für beide Abos bleibt.
        .buttonStyle(MainButtonStyle(height: isBig ? 72 : 58, size: isBig ? 13 : 17))
        .disabled(selected == nil || isBuying)
    }

    private var finePrint: some View {
        VStack(spacing: 0) {
            fineText
            fineLinks
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var fineText: some View {
        if let text = finePrintText {
            Text(text).font(Typo.text(13)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(isBig ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: isBig ? .leading : .center)
        }
    }

    @ViewBuilder private var fineLinks: some View {
        if isBig {
            VStack(spacing: 0) {
                Button { Task { await restore() } } label: { ListRow(kern("paywall.restore")) }.disabled(isRestoring)
                Button { openURL(core.config.legal.terms) } label: { ListRow(kern("paywall.terms")) }
                Button { openURL(core.config.legal.privacy) } label: { ListRow(kern("paywall.privacy")) }
            }
            .buttonStyle(.plain)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 26) { links }
                VStack(spacing: 0) { links }
            }
        }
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

// MARK: Neue Gestaltung

/// Der Vergleich als randloses Bild, darunter die Leistungen als Liste mit Trennlinien, unten fest beide Abos, Preis am Knopf und Bedingungen. Passt es nirgends
/// ganz auf den Bildschirm (sehr große Schrift), erscheint die bisherige Seite.
extension PlusScreen {
    private var isBold: Bool { LookVariant.make(look) == .bold && !isBig }

    @ViewBuilder private var boldPage: some View {
        if let item = PlusPreview.paywallExample() {
            let pair = PaywallSuns(item: item, radius: 0)
            GeometryReader { proxy in
                let width = proxy.size.width, top = proxy.safeAreaInsets.top
                ViewThatFits(in: .vertical) {
                    boldStill(.huge, pair: pair, width: width, top: top)
                    boldStill(.large, pair: pair, width: width, top: top)
                    boldStill(.medium, pair: pair, width: width, top: top)
                    boldStill(.small, pair: pair, width: width, top: top)
                    boldStill(.slim, pair: pair, width: width, top: top)
                    boldStill(.compact, pair: pair, width: width, top: top)
                    boldStill(.tiny, pair: pair, width: width, top: top)
                    classicPage
                }
            }
        } else {
            classicPage
        }
    }

    private func boldStill(_ plan: DawnPlus, pair: PaywallSuns, width: CGFloat, top: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            boldHead(plan).frame(height: plan.horizon, alignment: .top)
            boldCaptions(pair, width: width).padding(.top, plan.caption)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("preview.example")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 3)
                boldBenefits(plan).padding(.top, plan.isCompact ? 6 : 14)
                Spacer(minLength: plan.isCompact ? 4 : 10)
                plans
                buyButton(showsPrice: true).padding(.top, plan.isCompact ? 6 : 12)
                finePrint.padding(.top, plan.isCompact ? 6 : 10)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 4)
        }
        .background(alignment: .top) { boldPicture(plan, pair: pair, width: width, top: top).offset(y: -top) }
    }

    /// Was dazukommt und was gratis bleibt: dieselben drei Zeilen wie auf der bisherigen Seite.
    private func boldBenefits(_ plan: DawnPlus) -> some View {
        let size: CGFloat = plan.isCompact ? 16 : 17, inset: CGFloat = plan.isCompact ? 2 : 4
        // Bleibt Platz, werden die Zeilen höher statt der Lücke darunter.
        let air: CGFloat = plan.isCompact ? 3 : 7
        return VStack(spacing: 0) {
            benefit(T("paywall.b.history"), height: plan.row, air: air, size: size, inset: inset)
            benefit(T("paywall.b.pdf"), height: plan.row, air: air, size: size, inset: inset)
            benefit(T("plus.free"), height: plan.row, air: air, size: size, inset: inset, color: Palette.muted)
        }
    }

    /// Der Name dessen, was hier verkauft wird.
    private func boldName(_ size: CGFloat) -> some View {
        Text(T("paywall.headline")).font(Typo.scaled(size, weight: .semibold, limit: 22)).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Schließen, „Tintono Plus“ und Titel am Himmel; auf dem kleinen iPhone nebeneinander.
    @ViewBuilder private func boldHead(_ plan: DawnPlus) -> some View {
        let close = RoundHeadButton(fill: Palette.skyButton, label: kern("common.close"), action: onClose)
        Group {
            if plan.isCompact {
                HStack(alignment: .top, spacing: 12) {
                    close
                    VStack(alignment: .leading, spacing: 0) {
                        boldName(15)
                        PageTitle(T("plus.title"), size: 22).lineLimit(2).minimumScaleFactor(0.8)
                    }
                    Spacer(minLength: 0)
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ZStack(alignment: .leading) {
                        boldName(17).padding(.horizontal, 52).frame(maxWidth: .infinity)
                        close
                    }
                    PageTitle(T("plus.title"), size: 34).lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 4)
    }

    private func boldPicture(_ plan: DawnPlus, pair: PaywallSuns, width: CGFloat, top: CGFloat) -> some View {
        let horizon = top + plan.horizon
        let radius = plan.fitting(width: width)
        let lifts = pair.heights.map { DawnPlus.lift($0) }
        let words = pair.words
        return DawnPicture(width: width, horizon: horizon, fadeStart: plan.fade.start, fadeLength: plan.fade.length) {
            ForEach(lifts.indices, id: \.self) { index in
                let x = width * DawnPlus.centers[index]
                DawnSun(center: CGPoint(x: x, y: horizon - lifts[index] * radius), radius: radius)
                Text(words[index]).font(.system(size: radius > 70 ? 26 : 21, weight: .semibold)).foregroundStyle(Palette.onAccent)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: radius * 1.5)
                    .position(x: x, y: horizon - DawnPlus.wordLift(lifts[index]) * radius)
            }
        }
    }

    /// Jede Unterschrift mittig unter ihrer Sonne.
    private func boldCaptions(_ pair: PaywallSuns, width: CGFloat) -> some View {
        let share: CGFloat = 0.42
        return HStack(alignment: .top, spacing: 0) {
            Color.clear.frame(width: width * (DawnPlus.centers[0] - share / 2), height: 1)
            boldCaption(pair.sides[0].caption).frame(width: width * share)
            Color.clear.frame(width: width * (DawnPlus.centers[1] - DawnPlus.centers[0] - share), height: 1)
            boldCaption(pair.sides[1].caption).frame(width: width * share)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pair.spoken(pair.words))
    }

    private func boldCaption(_ text: String) -> some View {
        Text(text).font(Typo.scaled(16, weight: .semibold, limit: 20)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .lineLimit(2).minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 2)
    }
}

/// Große Durchschnittssonnen auf einem Horizont von Rand zu Rand, das Wort steht darin, darunter, wofür sie stehen: der Vergleich der
/// Bezahlseite und im Verlauf mit Plus dieselbe Zeichnung aus den eigenen Nächten.
struct PaywallSuns: View {
    struct Side {
        let average: Double
        let caption: String
    }

    /// Eine oder zwei.
    let sides: [Side]
    let radius: CGFloat
    /// Wörter immer über den Sonnen: Stehen mehrere Paare auf einer Seite, sehen alle gleich aus.
    let isAlwaysAbove: Bool
    /// Morgenlicht über dem Horizont (Bezahlseite).
    var glow = false

    init(sides: [Side], radius: CGFloat, isAlwaysAbove: Bool = false) {
        self.sides = sides
        self.radius = radius
        self.isAlwaysAbove = isAlwaysAbove
    }

    /// Unterschriften ohne Angabe: die des Beispiels der Bezahlseite.
    init(item: SleepMath.NoteComparison, radius: CGFloat, with: String = T("plus.with"), without: String = T("plus.without"),
         isAlwaysAbove: Bool = false, glow: Bool = false) {
        self.init(sides: [Side(average: item.withNote, caption: with), Side(average: item.withoutNote, caption: without)], radius: radius,
                  isAlwaysAbove: isAlwaysAbove)
        self.glow = glow
    }

    var words: [String] {
        guard sides.count == 2 else { return sides.map { Feeling.title(Int($0.average.rounded())) } }
        let pair = Feeling.contrast(sides[0].average, sides[1].average)
        return [pair.0, pair.1]
    }

    /// Dasselbe Wort steht überall gleich hoch.
    var heights: [Double] {
        guard sides.count == 2 else { return sides.map { $0.average.rounded() } }
        let pair = Feeling.heights(sides[0].average, sides[1].average)
        return [pair.0, pair.1]
    }

    var body: some View {
        let words = self.words, heights = self.heights
        // In einer flachen Sonne stieße das Wort an den Rand: Dann steht es bei beiden darüber, nie einmal drin und einmal draußen.
        let isAbove = isAlwaysAbove || Self.wordsStandAbove(heights)
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(sides.indices, id: \.self) { index in sun(heights[index], words[index], isAbove: isAbove) }
            }
            .background {
                if glow { HorizonGlow().padding(.horizontal, -Metrics.side).padding(.top, -16) }
            }
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.skyline).frame(height: 2).padding(.horizontal, -Metrics.side) }
            HStack(alignment: .top, spacing: 0) {
                ForEach(sides.indices, id: \.self) { index in caption(sides[index].caption) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(words))
    }

    /// Für VoiceOver: jede Unterschrift mit ihrem Wort.
    func spoken(_ words: [String]) -> String {
        sides.indices.map { sides[$0].caption + ": " + words[$0] }.joined(separator: ". ")
    }

    static func wordsStandAbove(_ heights: [Double]) -> Bool { heights.contains { SunShape.visible($0) < 0.4 } }

    @ViewBuilder private func sun(_ height: Double, _ word: String, isAbove: Bool) -> some View {
        let visible = SunShape.visible(height)
        let size: CGFloat = radius > 54 ? 30 : 22
        Group {
            if isAbove {
                // Die ganz aufgegangene Sonne schwebt leicht: Das Wort rückt mit.
                VStack(spacing: visible > 0.995 ? 4 + radius * 0.16 : 4) {
                    Text(word).font(.system(size: size, weight: .semibold)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .padding(.horizontal, 4)
                    disc(visible)
                }
            } else {
                disc(visible)
                    .overlay(alignment: .bottom) {
                        SunWord(text: word, visible: visible, radius: radius, size: size)
                            .offset(y: visible > 0.995 ? -radius * 0.16 : 0)
                    }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func disc(_ visible: Double) -> some View {
        SunDisc(visible: visible, radius: radius).frame(height: radius * 2 * CGFloat(visible), alignment: .bottom)
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            // Abstand auf beiden Seiten gleich, damit die Worte mittig unter ihrer Sonne stehen.
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
    }
}
