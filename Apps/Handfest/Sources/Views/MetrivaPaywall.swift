import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: oben randlos die geflieste Wand der ersten Seite mit ihrer Rechnung davor und dem Maßband darunter, dann was mit und was ohne Abo gilt, zwei Preiszeilen, ein Knopf.
/// Preise und Testzeit kommen immer von Apple; ohne Antwort steht keiner da.
/// Bei sehr großer Schrift stehen die Preise zuerst, und über dem festen Knopf steht, was er kostet.
struct MetrivaPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        /// Was das Jahresabo gegenüber zwölf Monatspreisen spart.
        let saving: String?
        let trialDays: Int
        var period: String { coreText(isYearly ? "period.year" : "period.month") }
    }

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
    @State private var edge = FooterEdge()
    /// Der Text ist unter die Uhr gerollt; dann deckt ihn dort die Seitenfarbe ab.
    @State private var coversTop = false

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
            func money(_ amount: Double) -> String { Int((amount * 100).rounded()).euro }
            return [
                Offer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice),
                      perMonth: money(config.sampleYearlyPrice / 12),
                      saving: Self.saving(yearly: Decimal(config.sampleYearlyPrice), monthly: Decimal(config.sampleMonthlyPrice))
                          .map { money(NSDecimalNumber(decimal: $0).doubleValue) },
                      trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, saving: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            let saving = purchases.monthly.flatMap { Self.saving(yearly: yearly.price, monthly: $0.price) }
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice.plainSpaces,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle).plainSpaces,
                              saving: saving.map { $0.formatted(yearly.priceFormatStyle).plainSpaces }, trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice.plainSpaces, perMonth: nil, saving: nil,
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    /// Zwölf Monatspreise minus Jahrespreis; `nil`, wenn das Jahresabo nichts spart.
    static func saving(yearly: Decimal, monthly: Decimal) -> Decimal? {
        let difference = monthly * 12 - yearly
        return difference > 0 ? difference : nil
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Sehr große Schrift: groß, aber so, dass beide Preise ohne Rollen zu sehen sind.
    private var planFont: CGFloat { min(bodySize, 40) }

    /// Ab dieser freien Höhe passt alles samt Bedingungen auf einen Blick; darunter rollen die Bedingungen mit.
    private static let roomyHeight: CGFloat = 755

    var body: some View {
        GeometryReader { proxy in
            page(pinsTerms: typeSize < .xLarge && proxy.size.height >= Self.roomyHeight, top: proxy.safeAreaInsets.top)
        }
        .background(Palette.canvas.ignoresSafeArea())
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

    private func page(pinsTerms: Bool, top: CGFloat) -> some View {
        VStack(spacing: 0) {
            if isLarge { SheetHeader(title: T("more.plus"), onClose: onClose) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largeContent } else { content(pinsTerms: pinsTerms, top: top) }
                }
                .endsAboveFooter($edge)
                .padding(.bottom, isLarge ? 20 : 4)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .overlay(alignment: .top) { if !isLarge { closeBar } }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer(pinsTerms: pinsTerms) }
    }

    /// Name und Kreuz liegen fest über dem Bild, an derselben Stelle wie auf den anderen Seiten.
    private var closeBar: some View {
        HStack {
            Text(T("more.plus"))
                .font(.app(.headline))
                .foregroundStyle(coversTop ? Palette.ink : Palette.onLime)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 12)
            Button {
                Haptics.tap()
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.onLime)
                    .frame(width: 44, height: 44)
                    .background(Color.white, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .frame(height: 60)
        .padding(.horizontal, 20)
        .background { Palette.canvas.ignoresSafeArea(edges: .top).opacity(coversTop ? 1 : 0) }
    }

    @ViewBuilder
    private func content(pinsTerms: Bool, top: CGFloat) -> some View {
        BilledSample(statusBar: top, above: 56)
        VStack(alignment: .leading, spacing: 0) {
            headline(.appSize(36, .light, relativeTo: .largeTitle)).tracking(-0.8).lineLimit(2).minimumScaleFactor(0.7)
            benefits.padding(.top, 6)
            plans.padding(.top, 14)
            if !pinsTerms { smallPrint.padding(.top, 16) }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.frame(in: .global).minY < top + 52, initial: true) { _, new in coversTop = new }
            }
        }
    }

    /// Zuerst Titel und beide Preise, dann das Bild, die zwei Sätze, die Bedingungen und die Verweise als Zeilen.
    @ViewBuilder
    private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline(.appFixed(max(34, planFont + 4), .semibold))
            plans.padding(.top, 14)
        }
        .padding(.horizontal, 20)
        // Das Bild steht nach dem Text: Über dem festen Knopf bliebe sonst nur ein grüner Streifen davon stehen.
        benefits.padding(.horizontal, 20).padding(.top, 36)
        BilledSample(above: 20).padding(.top, 28)
        VStack(alignment: .leading, spacing: 20) {
            if let offer = selected {
                Text(terms(offer)).font(.appFixed(planFont)).foregroundStyle(Palette.muted)
            }
            if isSample { Text(coreText("paywall.fine.sample")).font(.app(.footnote)).foregroundStyle(Palette.muted) }
            VStack(alignment: .leading, spacing: 0) {
                largeLink(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
                largeLink(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
                largeLink(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }

    private func headline(_ font: Font) -> some View {
        Text(T("paywall.title"))
            .font(font)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Was es mit Plus noch gibt und was ohne Abo gilt (`freeScans` im Rezept).
    private var benefits: some View {
        VStack(alignment: .leading, spacing: isLarge ? 14 : 3) {
            Text(T("paywall.line.photos"))
                .font(isLarge ? .appFixed(planFont) : .app(.body))
                .foregroundStyle(Palette.ink)
            Text(T("paywall.line.free"))
                .font(isLarge ? .appFixed(planFont) : .app(.subheadline))
                .foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func largeLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.appFixed(planFont)).foregroundStyle(Palette.ink).padding(.vertical, 12).frame(minHeight: 44)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(coreText("paywall.unavailable")).font(.app(.body)).foregroundStyle(Palette.ink)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(OutlinePillStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(.app(.footnote))
                            .foregroundStyle(Palette.muted)
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                Hairline()
                ForEach(offers) { planRow($0) }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 14) {
                    Circle()
                        .strokeBorder(isOn ? Palette.button : Palette.faint, lineWidth: isOn ? 7 : 1.5)
                        .frame(width: 22, height: 22)
                        .padding(.top, isLarge ? planFont * 0.4 : 0)
                        .accessibilityHidden(true)
                    if isLarge { largePlan(offer) } else { plan(offer, isOn: isOn) }
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, isLarge ? 11 : 9)
                .frame(minHeight: 58, alignment: .top)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func plan(_ offer: Offer, isOn: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly")).font(.app(.body, isOn ? .semibold : .regular))
                if let perMonth = offer.perMonth {
                    Text(offer.saving.map { T("paywall.perMonth.saves", perMonth.unbroken, $0.unbroken) } ?? T("paywall.perMonth", perMonth.unbroken))
                        .font(.app(.subheadline))
                        .foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 1) {
                Text(offer.price).font(.app(.body, isOn ? .semibold : .regular)).monospacedDigit().lineLimit(1)
                Text(T("paywall.per", offer.period)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func largePlan(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly")).font(.appFixed(planFont, .semibold))
            Text(offer.price).font(.appFixed(planFont)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(T("paywall.per", offer.period)).font(.appFixed(max(17, planFont * 0.7))).foregroundStyle(Palette.muted)
            if let perMonth = offer.perMonth {
                Text(T("paywall.perMonth", perMonth.unbroken)).font(.appFixed(max(17, planFont * 0.7))).foregroundStyle(Palette.muted)
            }
            if let saving = offer.saving {
                Text(T("paywall.saves", saving.unbroken)).font(.appFixed(max(17, planFont * 0.7))).foregroundStyle(Palette.muted)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Kauf

    /// Fest unten: der Knopf und, solange Platz und Schrift es zulassen, das Kleingedruckte. Sonst rollt es ganz mit.
    private func footer(pinsTerms: Bool) -> some View {
        VStack(spacing: 8) {
            if let offer = selected {
                if isLarge {
                    Text(offer.trialDays > 0
                         ? T("paywall.short.trial", offer.trialDays, offer.price.unbroken, offer.period)
                         : T("paywall.short.plain", offer.price.unbroken, offer.period))
                        .font(.appFixed(min(bodySize, 24)))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                }
                Button { buy(offer) } label: {
                    if isBuying { ProgressView().tint(Palette.onButton) } else { Text(buttonTitle(offer)) }
                }
                .buttonStyle(InkPillStyle())
                .disabled(isBuying)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            if pinsTerms { smallPrint }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, pinsTerms ? 0 : 8)
        .frame(maxWidth: .infinity)
        .footerGround($edge)
    }

    /// „Kostenlos testen“ steht nur da, wenn Apple für dieses Abo die Testzeit meldet.
    private func buttonTitle(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return T("paywall.buy") }
        return isLarge ? T("paywall.cta.short") : coreText("paywall.cta.trial", offer.trialDays)
    }

    private var smallPrint: some View {
        VStack(spacing: 2) {
            if let offer = selected {
                Text(terms(offer))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isSample { Text(coreText("paywall.fine.sample")).font(.app(.caption2)) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    restoreLink
                    Spacer(minLength: 16)
                    termsLink
                    Spacer(minLength: 16)
                    privacyLink
                }
                VStack(spacing: 0) {
                    restoreLink
                    termsLink
                    privacyLink
                }
            }
        }
        .font(.app(.footnote))
        .foregroundStyle(Palette.muted)
        .frame(maxWidth: .infinity)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung und Kündigung, genau einmal.
    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price.unbroken, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        let day = charge.formatted(.dateTime.day().month(.wide).year().locale(LanguageSettings.shared.locale))
        // Große Schrift: Das Datum darf umbrechen, sonst stünde „am“ allein in seiner Zeile.
        var text = T("paywall.terms", isLarge ? day : day.unbroken, offer.price.unbroken, offer.period)
        let reminderDay = Reminders.trialReminderDay(trialDays: offer.trialDays)
        guard offer.trialDays > 1 else { return text }
        switch promise {
        case .sure: text += " " + coreText("paywall.trialNote", reminderDay)
        case .ifAllowed: text += " " + coreText("paywall.trialNote.ask", reminderDay)
        case .none: break
        }
        return text
    }

    private var restoreLink: some View { link(T("paywall.link.restore")) { restore() }.disabled(isRestoring) }
    private var termsLink: some View { link(T("paywall.link.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.app(.footnote, .medium))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored: Haptics.success()
            case .cancelled: break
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
}

/// Das Bild der Bezahlseite: vor der gefliesten Wand die Rechnung, die daraus wird. Dasselbe Beispiel wie auf der ersten Seite:
/// 10,11 m² mal 78 €, dazu Armatur, Anfahrt und 19 % MwSt.; gerechnet wie jede Rechnung der App. Fläche und Karte sind hell und
/// dunkel gleich.
private struct BilledSample: View {
    /// So weit reicht die Fläche unter die Statusleiste.
    var statusBar: CGFloat = 0
    /// Platz über der Karte (für Name und Kreuz).
    let above: CGFloat
    @Environment(\.colorScheme) private var scheme

    private static let area = LineItem(title: "", quantityMilli: 10_110, unit: .squareMetre, unitPriceCents: 7_800)
    private static let lines: [LineItem] = [
        area,
        LineItem(title: "", quantityMilli: 1000, unit: .piece, unitPriceCents: 18_900),
        LineItem(title: "", quantityMilli: 1000, unit: .lumpSum, unitPriceCents: 3_500)
    ]

    var body: some View {
        invoice
            .padding(.top, above)
            .padding(.leading, 20)
            .padding(.bottom, 6 + Self.tape)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .bottom) {
                Canvas { context, size in WallPen.tape(context, size: size) }.frame(height: Self.tape)
            }
            .background {
                Canvas { context, size in WallPen.tiles(context, size: size) }
                    .padding(.bottom, Self.tape)
                    .padding(.top, scheme == .dark ? 0 : -statusBar)
                    .overlay(alignment: .top) {
                        // Dunkel sind Uhr und Akku weiß: Dort läuft die Fläche nach oben weich ins Dunkel aus.
                        if scheme == .dark, statusBar > 0 {
                            LinearGradient(colors: [Palette.lime.opacity(0), Palette.lime], startPoint: .top, endPoint: .bottom)
                                .frame(height: 28)
                                .offset(y: -28)
                        }
                    }
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityHidden(true)
    }

    /// Höhe des Maßbands unter der Wand.
    private static let tape: CGFloat = 30

    private var invoice: some View {
        let totals = Totals(items: Self.lines, discountBasisPoints: 0, prepaidCents: 0)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(DocumentKind.invoice.title).font(.appFixed(17, .semibold))
                Spacer(minLength: 0)
                Text(T("paper.example")).font(.appFixed(13)).foregroundStyle(Self.quiet)
            }
            row(T("sample.tiles"), Self.lines[0].netCents)
            Text(Self.area.quantityText + " × " + Self.area.unitPriceCents.euro.unbroken)
                .font(.appFixed(13))
                .monospacedDigit()
                .foregroundStyle(Self.quiet)
            row(T("paywall.sample.tap"), Self.lines[1].netCents)
            row(T("sample.travel"), Self.lines[2].netCents)
            row(T("sum.vat", "19", totals.taxBasisCents.euro.unbroken), totals.taxCents, size: 13).foregroundStyle(Self.quiet)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("sum.gross")).font(.appFixed(15)).foregroundStyle(Self.quiet)
                Spacer(minLength: 0)
                Text(totals.grossCents.euro).font(.appFixed(36, .light)).tracking(-1).monospacedDigit().layoutPriority(1)
            }
            .padding(.top, 2)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(Palette.onLime)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(width: 272)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
    }

    private static let quiet = Palette.onLime.opacity(0.62)

    private func row(_ title: String, _ cents: Int, size: CGFloat = 14) -> some View {
        HStack(spacing: 8) {
            Text(title)
            Spacer(minLength: 0)
            Text(Self.plain(cents)).monospacedDigit().layoutPriority(1)
        }
        .font(.appFixed(size))
    }

    /// Ohne Währungszeichen, in der Schreibweise der gewählten Sprache wie die Summe darunter.
    private static func plain(_ cents: Int) -> String {
        (Decimal(cents) / 100).formatted(.number.precision(.fractionLength(2)).locale(LanguageSettings.shared.locale)).plainSpaces
    }
}
