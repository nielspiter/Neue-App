import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: oben randlos ein Baustellenfoto, darauf das Maßband an der gemessenen Wand und die Position daraus, dann was mit und was ohne Abo gilt, zwei Preiszeilen, ein Knopf.
/// Preise und Testzeit kommen immer von Apple; ohne Antwort steht keiner da.
/// Bei sehr großer Schrift stehen kurzer Titel und beide Preise zuerst, darunter Monatswert und Ersparnis, und über dem festen Knopf steht, was er kostet.
struct MetrivaPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    let onClose: () -> Void

    /// Die geflieste Wand auf dem Beispielfoto in Millimetern und die Position, die aus diesen Maßen wird.
    static let sampleWall = (length: 1_600, height: 1_250)
    static let sampleItem = LineItem(title: "", quantityMilli: sampleWall.length * sampleWall.height / 1000, unit: .squareMetre, unitPriceCents: 7_800)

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

        /// Betrag, Zeitraum und Verlängerung, fest am Knopf: „danach 134,99 € pro Jahr, verlängert sich“.
        var renewalLine: String {
            T("paywall.renewsLine", coreText(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", price.unbroken, period))
        }

        /// Dasselbe in der größten Schrift, dort nennt der kurze Knopf die Gratis-Tage nicht: „7 Tage gratis, dann …, verlängert sich“.
        var largeRenewalLine: String {
            T("paywall.renewsLine", trialDays > 0 ? T("paywall.short.trial", trialDays, price.unbroken, period)
              : T("paywall.short.plain", price.unbroken, period))
        }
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
    /// Höhe von Titel bis Preise und Höhe des Fußes; was übrig bleibt, gehört dem Foto.
    @State private var textHeight: CGFloat = 0
    @State private var footerHeight: CGFloat = 0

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
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice.plainSpaces,
                              perMonth: PhotoCore.Money.store(yearly.price / 12, style: yearly.priceFormatStyle).plainSpaces,
                              saving: saving.map { PhotoCore.Money.store($0, style: yearly.priceFormatStyle).plainSpaces }, trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice.plainSpaces, perMonth: nil, saving: nil,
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
    /// In den beiden Preiszeilen etwas kleiner: So stehen auch auf dem kleinsten iPhone beide ganz da.
    private var rowFont: CGFloat { min(bodySize, 34) }

    /// Ab dieser freien Höhe passt alles samt Bedingungen auf einen Blick; darunter rollen die Bedingungen mit.
    private static let roomyHeight: CGFloat = 755

    /// Das Foto füllt bis 280 Punkte, was Text und Fuß übrig lassen, damit in keiner Sprache eine Preiszeile angeschnitten ist. `below`: beide zusammen;
    /// 0, solange sie noch nicht gemessen sind.
    static func photoHeight(page height: CGFloat, below: CGFloat) -> CGFloat {
        below > 0 ? min(280, max(200, height - below - 8)) : 272
    }

    var body: some View {
        GeometryReader { proxy in
            page(pinsTerms: typeSize < .xLarge && proxy.size.height >= Self.roomyHeight, top: proxy.safeAreaInsets.top,
                 photoHeight: Self.photoHeight(page: proxy.size.height, below: textHeight > 0 && footerHeight > 0 ? textHeight + footerHeight : 0))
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

    private func page(pinsTerms: Bool, top: CGFloat, photoHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            if isLarge { SheetHeader(title: T("more.plus"), onClose: onClose) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largeContent } else { content(pinsTerms: pinsTerms, top: top, photoHeight: photoHeight) }
                }
                .endsAboveFooter($edge)
                .padding(.bottom, isLarge ? 20 : 8)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .overlay(alignment: .top) { if !isLarge { closeBar } }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer(pinsTerms: pinsTerms) }
    }

    /// Name und Kreuz liegen fest über dem Foto, an derselben Stelle wie auf den anderen Seiten.
    private var closeBar: some View {
        HStack {
            Text(T("more.plus"))
                .font(.app(.headline))
                .foregroundStyle(Palette.ink)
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
    private func content(pinsTerms: Bool, top: CGFloat, photoHeight: CGFloat) -> some View {
        BilledSample(statusBar: top, height: photoHeight)
        VStack(alignment: .leading, spacing: 0) {
            headline(.appSize(34, .light, relativeTo: .largeTitle)).tracking(-0.8).lineLimit(2).minimumScaleFactor(0.7)
            benefits.padding(.top, 6)
            plans.padding(.top, 18)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.height, initial: true) { _, new in textHeight = new }
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.frame(in: .global).minY < top + 52, initial: true) { _, new in coversTop = new }
            }
        }
        if !pinsTerms { smallPrint.padding(.horizontal, 20).padding(.top, 16) }
    }

    /// Zuerst Titel und beide Preise, darunter Monatswert und Ersparnis, dann die zwei Sätze, das Bild, die Bedingungen und die Verweise als Zeilen.
    @ViewBuilder
    private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline(.appFixed(34, .semibold), key: "paywall.headline")
            plans.padding(.top, 14)
            yearlyNotes.padding(.top, 16)
        }
        .padding(.horizontal, 20)
        // Das Bild steht nach dem Text: Über dem festen Knopf bliebe sonst nur ein Streifen davon stehen.
        benefits.padding(.horizontal, 20).padding(.top, 36)
        BilledSample(height: 300).padding(.top, 28)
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

    /// Monatswert und Ersparnis des Jahresabos: bei sehr großer Schrift unter beiden Tarifen statt in der Zeile.
    @ViewBuilder
    private var yearlyNotes: some View {
        if let yearly = offers.first(where: \.isYearly) {
            VStack(alignment: .leading, spacing: 4) {
                if let perMonth = yearly.perMonth { Text(T("paywall.perMonth", perMonth.unbroken)) }
                if let saving = yearly.saving { Text(T("paywall.saves", saving.unbroken)) }
            }
            .font(.appFixed(max(17, rowFont * 0.7)))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func headline(_ font: Font, key: String = "paywall.title") -> some View {
        Text(T(key))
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
                        // Der größere Preis schiebt die erste Zeile um 5 Punkte nach unten; der Kreis geht mit.
                        .padding(.top, isLarge ? rowFont * 0.4 : 5)
                        .accessibilityHidden(true)
                    if isLarge { largePlan(offer) } else { plan(offer, isOn: isOn) }
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, isLarge ? 11 : 10)
                .frame(minHeight: isLarge ? 58 : 66, alignment: .top)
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
                Text(offer.price).font(.app(.title2, isOn ? .semibold : .regular)).monospacedDigit().lineLimit(1)
                Text(T("paywall.per", offer.period)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func largePlan(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly")).font(.appFixed(rowFont, .semibold))
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(offer.price).font(.appFixed(rowFont)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(T("paywall.per", offer.period)).font(.appFixed(max(17, rowFont * 0.7))).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Kauf

    /// Fest unten: der Knopf und, solange Platz und Schrift es zulassen, das Kleingedruckte. Sonst rollt es ganz mit.
    private func footer(pinsTerms: Bool) -> some View {
        VStack(spacing: pinsTerms ? 16 : 8) {
            if let offer = selected {
                if isLarge {
                    Text(offer.largeRenewalLine)
                        .font(.appFixed(min(bodySize, 24)))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(4)
                        .minimumScaleFactor(0.75)
                }
                Button { buy(offer) } label: {
                    if isBuying { ProgressView().tint(Palette.onButton) } else { Text(buttonTitle(offer)) }
                }
                .buttonStyle(InkPillStyle(minHeight: isLarge ? 76 : 56))
                .disabled(isBuying)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                // Kleines iPhone: Die Bedingungen rollen mit, was es kostet bleibt am Knopf.
                if !isLarge, !pinsTerms {
                    Text(offer.renewalLine)
                        .font(.app(.footnote))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("paywall.renewal")
                }
            }
            if pinsTerms { smallPrint }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, pinsTerms ? 0 : 8)
        .frame(maxWidth: .infinity)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.height, initial: true) { _, new in footerHeight = new }
            }
        }
        .footerGround($edge)
    }

    /// „Kostenlos testen“ steht nur da, wenn Apple für dieses Abo die Testzeit meldet.
    private func buttonTitle(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return T("paywall.buy") }
        return isLarge ? T("paywall.cta.short") : coreText("paywall.cta.trial", offer.trialDays)
    }

    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let offer = selected {
                // Erster Abbuchungstag und Betrag kräftig, darunter leiser Verlängerung und Erinnerung, je in eigener Zeile.
                let lines: [String] = terms(offer).components(separatedBy: "\n")
                VStack(alignment: .leading, spacing: 3) {
                    Text(lines[0]).font(.app(.footnote, .semibold)).foregroundStyle(Palette.ink)
                    ForEach(Array(lines.dropFirst().enumerated()), id: \.offset) { _, line in Text(line) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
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
                VStack(alignment: .leading, spacing: 0) {
                    restoreLink
                    termsLink
                    privacyLink
                }
            }
        }
        .font(.app(.footnote))
        .foregroundStyle(Palette.muted)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung und Kündigung, genau einmal.
    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price.unbroken, offer.period) }
        let charge = Calendar.inApp.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        let day = charge.formatted(.inApp.day().month(.wide).year().locale(LanguageSettings.shared.locale))
        // Große Schrift: Das Datum darf umbrechen, sonst stünde „am“ allein in seiner Zeile.
        var text = T("paywall.terms", isLarge ? day : day.unbroken, offer.price.unbroken, offer.period)
        let reminderDay = Reminders.trialReminderDay(trialDays: offer.trialDays)
        guard offer.trialDays > 1 else { return text }
        switch promise {
        case .sure: text += "\n" + coreText("paywall.trialNote", reminderDay)
        case .ifAllowed: text += "\n" + coreText("paywall.trialNote.ask", reminderDay)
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

/// Das Bild der Bezahlseite: randlos das Foto der Baustelle, an der gefliesten Wand das Maßband mit Breite und Höhe, unten auf einem weißen
/// Streifen die Position aus genau diesen Maßen. Ein Beispiel und so gekennzeichnet.
private struct BilledSample: View {
    /// So weit reicht das Foto unter die Statusleiste; bei 0 steht es mitten auf der Seite und braucht oben keinen hellen Grund.
    var statusBar: CGFloat = 0
    /// Höhe unterhalb der Statusleiste.
    let height: CGFloat
    @Environment(\.colorScheme) private var scheme

    /// Grund hinter Uhr und „Metriva Plus“. Dunkel fast deckend bis unter den Namen, denn die helle Schrift steht dort auf dem hellen
    /// Fenster; darunter läuft er lang und weich aus, ohne sichtbare Kante. Er liegt unter dem Maßband, damit dessen Limette kräftig bleibt.
    private var shade: Gradient {
        let dark: [(opacity: Double, location: CGFloat)] = [(0.94, 0), (0.88, 0.42), (0.8, 0.52), (0.58, 0.64), (0.3, 0.77), (0.1, 0.9), (0, 1)]
        let light: [(opacity: Double, location: CGFloat)] = [(0.88, 0), (0.8, 0.35), (0.62, 0.55), (0.38, 0.72), (0.16, 0.86), (0.04, 0.95), (0, 1)]
        let steps = scheme == .dark ? dark : light
        let stops: [Gradient.Stop] = steps.map { Gradient.Stop(color: Palette.canvas.opacity($0.opacity), location: $0.location) }
        return Gradient(stops: stops)
    }

    /// So weit reicht der Grund unter die Statusleiste.
    private var shadeReach: CGFloat { scheme == .dark ? 140 : 72 }

    var body: some View {
        MeasuredPhoto(shade: shade, shadeHeight: statusBar > 0 ? statusBar + shadeReach : 0)
            .frame(maxWidth: .infinity)
            .frame(height: height + statusBar)
            .overlay(alignment: .bottom) { position.padding(.horizontal, 20).padding(.bottom, 10) }
            .clipped()
            .padding(.top, -statusBar)
            .accessibilityHidden(true)
    }

    private var position: some View {
        let item = MetrivaPaywall.sampleItem
        let quantity = MeasuredPhoto.metres(item.quantityMilli) + " " + DocumentPDF.unitText(item.unit)
        return VStack(spacing: 0) {
            row(T("sample.tiles"), item.netCents.euro, font: .appFixed(17, .medium))
            row(quantity + " × " + item.unitPriceCents.euro, T("paper.example"), font: .appFixed(15)).opacity(0.66)
        }
        .foregroundStyle(Palette.onLime)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private func row(_ title: String, _ value: String, font: Font) -> some View {
        HStack(spacing: 12) {
            Text(title).lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            Text(value).monospacedDigit().fixedSize()
        }
        .font(font)
    }
}

/// Das Beispielfoto mit dem Maßband genau an den Kanten der gefliesten Wand. Alle Punkte sind Bildpunkte des Fotos `demo-bad.jpg`.
private struct MeasuredPhoto: View {
    /// Grund hinter Uhr und Namen, von oben; er liegt zwischen Foto und Maßband.
    let shade: Gradient
    let shadeHeight: CGFloat

    private static let photo = Bundle.main.url(forResource: "demo-bad", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    private static let pixels = CGSize(width: 1396, height: 930)
    /// Raumecke oben, Außenecke oben, Raumecke unten.
    private static let corner = CGPoint(x: 737, y: 308)
    private static let outer = CGPoint(x: 1172, y: 437)
    private static let foot = CGPoint(x: 727, y: 738)

    /// „1,60“ in der Schreibweise der Sprache.
    static func metres(_ milli: Int) -> String {
        (Decimal(milli) / 1000).formatted(.number.precision(.fractionLength(2)).locale(LanguageSettings.shared.locale))
    }

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(white: 0.93)))
            guard let photo = Self.photo else { return }
            let scale = max(size.width / Self.pixels.width, size.height / Self.pixels.height)
            let full = CGSize(width: Self.pixels.width * scale, height: Self.pixels.height * scale)
            // Der Ausschnitt hält die gemessene Wand im Bild.
            let origin = CGPoint(x: -(full.width - size.width) * 0.69, y: -(full.height - size.height) * 0.5)
            context.draw(Image(uiImage: photo), in: CGRect(origin: origin, size: full))
            if shadeHeight > 0 {
                let top = CGRect(x: 0, y: 0, width: size.width, height: shadeHeight)
                context.fill(Path(top), with: .linearGradient(shade, startPoint: .zero, endPoint: CGPoint(x: 0, y: shadeHeight)))
            }
            func place(_ point: CGPoint) -> CGPoint { CGPoint(x: origin.x + point.x * scale, y: origin.y + point.y * scale) }
            let wall = MetrivaPaywall.sampleWall
            // Die Raumecke liegt 1,8-mal so weit weg wie die Außenecke: Die Striche rücken nach hinten zusammen.
            Self.tape(context, from: place(Self.corner), to: place(Self.outer), millimetres: wall.length, depth: 1.8, across: CGSize(width: 2.5, height: -9))
            Self.tape(context, from: place(Self.corner), to: place(Self.foot), millimetres: wall.height, depth: 1, across: CGSize(width: -9, height: 0))
            Self.label(context, wall.length, at: place(CGPoint(x: 950, y: 418)), angle: .degrees(16.5))
            Self.label(context, wall.height, at: place(CGPoint(x: 645, y: 515)), angle: .zero)
        }
    }

    /// Ein Strich je 10 cm. `depth`: Abstand des Anfangs zur Kamera, gemessen am Ende; `across`: Breite des Bands.
    private static func tape(_ context: GraphicsContext, from start: CGPoint, to end: CGPoint, millimetres: Int, depth: CGFloat, across: CGSize) {
        func along(_ part: CGFloat) -> CGPoint {
            let seen = part / (depth * (1 - part) + part)
            return CGPoint(x: start.x + (end.x - start.x) * seen, y: start.y + (end.y - start.y) * seen)
        }
        func aside(_ point: CGPoint, _ share: CGFloat) -> CGPoint { CGPoint(x: point.x + across.width * share, y: point.y + across.height * share) }
        var band = Path()
        band.addLines([start, end, aside(end, 1), aside(start, 1)])
        band.closeSubpath()
        context.fill(band, with: .color(Palette.lime))
        func tick(_ part: CGFloat, share: CGFloat, width: CGFloat) {
            var line = Path()
            line.move(to: along(part))
            line.addLine(to: aside(along(part), share))
            context.stroke(line, with: .color(Palette.onLime), lineWidth: width)
        }
        for index in 1...max(1, (millimetres - 1) / 100) {
            tick(CGFloat(index * 100) / CGFloat(millimetres), share: index % 5 == 0 ? 1 : 0.5, width: 0.9)
        }
        tick(0, share: 1, width: 1.6)
        tick(1, share: 1, width: 1.6)
    }

    private static func label(_ context: GraphicsContext, _ milli: Int, at point: CGPoint, angle: Angle) {
        var turned = context
        turned.translateBy(x: point.x, y: point.y)
        turned.rotate(by: angle)
        turned.draw(Text(verbatim: metres(milli) + " m").font(.appFixed(15, .semibold)).foregroundColor(Palette.onLime), at: .zero, anchor: .center)
    }
}
