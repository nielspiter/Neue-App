import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: was Premium zeigt, als Bild mit erfundenen Zyklen (so benannt), zwei Tarife, ein Knopf und ein Satz zu
/// Preis, erster Abbuchung und Kündigung. Preise kommen immer von Apple; ohne Antwort stehen keine da. Gratis-Tage
/// werden nur genannt, wenn Apple sie dieser Nutzerin wirklich gibt.
struct CyclePaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    /// Was in einer Preiszeile steht.
    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        var title: String { isYearly ? T("core.plan.yearly") : T("core.plan.monthly") }
        var period: String { isYearly ? T("core.period.year") : T("core.period.month") }
        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let amount: String = T(trialDays > 0 ? "core.paywall.cta.then" : "core.paywall.cta.price", NoBreak.all(price), period)
            return T("paywall.renewsLine", amount)
        }
        var detail: String { perMonth.map { NoBreak.all(T("pay.perMonth", $0)) } ?? T("pay.monthly") }
    }

    private struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    @State private var selectedID: String?
    @State private var isBusy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none
    @State private var contentHeight: CGFloat = 0
    @State private var pageHeight: CGFloat = 0

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`): Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall") && core.purchases.products.isEmpty
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        if isSample { return sampleOffers }
        var list: [Offer] = []
        if let yearly = core.purchases.yearly {
            let perMonth = Money.store(yearly.price / 12, style: yearly.priceFormatStyle)
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice, perMonth: perMonth,
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var sampleOffers: [Offer] {
        let config = core.purchases.config
        let style = Decimal.FormatStyle.Currency(code: "EUR", locale: AppLanguageChoice.locale)
        let yearly = style.format(Decimal(AppRecipe.sampleYearly))
        let perMonth = style.format(Decimal(AppRecipe.sampleYearly / 12))
        let monthly = style.format(Decimal(AppRecipe.sampleMonthly))
        return [
            Offer(id: "sample.year", isYearly: true, price: yearly, perMonth: perMonth, trialDays: config.trialDays),
            Offer(id: "sample.month", isYearly: false, price: monthly, perMonth: nil, trialDays: 0)
        ]
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    /// Erfundenes Beispiel: Tage vor der Periode, an denen die Beschwerde notiert war (nil = nicht notiert).
    static let exampleDays: [Int?] = [3, 2, nil, 4, 3]
    private static var exampleHits: Int { exampleDays.compactMap { $0 }.count }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack {
            page
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: onClose) { Image(systemName: "xmark") }
                            .tint(Palette.ink)
                            .accessibilityLabel(T("core.common.close"))
                    }
                }
                .toolbarBackground(Palette.bg, for: .navigationBar)
        }
        .limitsLargestType()
        .tint(Palette.coralText)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
               presenting: notice) { _ in
            Button(T("core.common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private var page: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 603 Punkte unter der Kopfleiste) und größte Schrift: Beide Abos und der Knopf sind ohne
            // Rollen zu sehen.
            if isLarge || geo.size.height < 650 { compactPage } else { tallPage }
        }
        .appBackground()
    }

    private var tallPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                intro
                plans()
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, 12)
            .readsHeight { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .shotScroll()
        .readsHeight { pageHeight = $0 }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FootBar(isCut: contentHeight > pageHeight + 1) {
                purchase
                linkLine
                sampleNote
            }
        }
    }

    /// Beide Abos und der Knopf stehen fest, darüber rollt der Rest. In größter Schrift stehen die Bedingungen vor dem Beispiel.
    private var compactPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                if isLarge {
                    Group {
                        SectionTitle(T("pay.headline")).padding(.top, 4)
                        if let offer = selected {
                            termsText(terms(offer)).padding(.top, 12)
                            if let note = reminder(offer) { termsText(note).padding(.top, 6) }
                        }
                    }
                    .padding(.horizontal, Metrics.gutter)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    largeScope.padding(.horizontal, Metrics.gutter).padding(.top, 16)
                    VStack(alignment: .leading, spacing: 0) {
                        links(Palette.coralText)
                        sampleNote
                    }
                    .padding(.horizontal, Metrics.gutter)
                    .padding(.vertical, 12)
                } else {
                    AppTitle(T("pay.headline"), size: 24).padding(.horizontal, Metrics.gutter)
                    example(pitch: 8, radius: 18).padding(.horizontal, Metrics.gutter).padding(.top, 8)
                    scope.padding(.horizontal, Metrics.gutter).padding(.vertical, 8)
                }
            }
            FootBar(isCut: true) {
                plans(compact: true)
                purchase
                if !isLarge {
                    linkLine
                    sampleNote
                }
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        // Rollender Text bleibt vom Schließen-Knopf fern.
        .overlay(alignment: .top) { if isLarge { Hairline() } }
    }

    private var linkLine: some View {
        ViewThatFits(in: .horizontal) {
            // Gleiche Lücken zwischen den drei Wörtern, außen bündig mit dem Rand.
            HStack(spacing: 0) { links(Palette.ink, spread: true) }
            VStack(spacing: 0) { links(Palette.ink) }
        }
    }

    // MARK: Kopf

    private var intro: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppTitle(T("pay.headline"))
            example(pitch: 14, radius: 24).padding(.top, 14)
            scope.padding(.top, 8)
        }
        .padding(.bottom, 16)
    }

    /// Das Beispiel als Bild und in Worten.
    private func example(pitch: CGFloat, radius: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            PatternPicture(days: Self.exampleDays, pitch: pitch, radius: radius)
                .padding(.horizontal, -Metrics.gutter)
            found
        }
    }

    /// „Heißhunger in 4 von 5 Zyklen“ mit dem Wort „Beispiel“: Die Zyklen im Bild sind erfunden.
    private var found: some View {
        let text = Text(T("pay.found", Symptom.cravings.standaloneTitle.sentenceStart, Self.exampleHits, Self.exampleDays.count))
            .fontWeight(.semibold).foregroundColor(Palette.ink)
        let example = Text(T("pay.example")).foregroundColor(Palette.mute)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                LeafView(length: 28)
                text.lineLimit(1)
                Spacer(minLength: 0)
                example.lineLimit(1)
            }
            (text + Text(verbatim: " ") + example)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(Typo.body)
        .accessibilityElement(children: .combine)
    }

    /// Was noch dazukommt und, durch eine Linie getrennt, was ohne Abo bleibt.
    private var scope: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "doc.text")
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                Text(T("pay.report"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            NoteText(T("pay.free"), font: Typo.label)
                .padding(.top, 10)
                .ruled()
        }
    }

    /// Bei sehr großer Schrift steht der Umfang unter Preis und Knopf: mit eigener Überschrift und für sich verständlich.
    private var largeScope: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("me.premium"))
            example(pitch: 13, radius: 22)
            Text(T("paywall.b.reportAll"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            NoteText(T("pay.free"), font: Typo.body)
                .padding(.top, 10)
                .ruled()
        }
        .padding(.top, 14)
        .ruled()
    }

    // MARK: Preise

    @ViewBuilder private func plans(compact: Bool = false) -> some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("core.paywall.unavailable"))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    LinkButton(title: T("core.common.retry")) { Task { await core.purchases.reloadProducts() } }
                    if core.purchases.canUseDeveloperUnlock {
                        LinkButton(title: T("core.paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                    }
                }
                .padding(.vertical, 8)
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(spacing: 8) {
                ForEach(offers) { planRow($0, compact: compact) }
            }
        }
    }

    /// Ein Tarif: gewählt mit dickem Rand und Haken.
    private func planRow(_ offer: Offer, compact: Bool) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Metrics.plan, style: .continuous)
        return Button {
            guard !isOn else { return }
            selectedID = offer.id
            Haptics.tick()
        } label: {
            HStack(spacing: 14) {
                RadioMark(isOn: isOn)
                if isLarge {
                    // Der volle Preis, darunter Name und Gratis-Tage in einer Zeile: So passen beide Abos und der Knopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(offer.price + " " + T("core.plan.per", offer.period)).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
                        Text(largeDetail(offer)).font(Typo.note).foregroundStyle(Palette.mute)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                } else {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) {
                            planTitle(offer)
                            Spacer(minLength: 0)
                            planPrice(offer, isOn, alignment: .trailing)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            planTitle(offer)
                            planPrice(offer, isOn, alignment: .leading)
                        }
                    }
                }
                if isLarge { Spacer(minLength: 0) }
            }
            .padding(.horizontal, isLarge ? 16 : 18)
            .padding(.vertical, compact ? 5 : 9)
            .frame(maxWidth: .infinity, minHeight: compact ? 54 : 62, alignment: .leading)
            .overlay { shape.strokeBorder(isOn ? Palette.action : Palette.line, lineWidth: isOn ? 2 : 1) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func largeDetail(_ offer: Offer) -> String {
        offer.trialDays > 0 ? offer.title + ", " + T("core.plan.trialNote", offer.trialDays) : offer.title
    }

    private func planTitle(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(offer.title).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
            Text(offer.detail).font(Typo.label).foregroundStyle(Palette.mute)
        }
        .multilineTextAlignment(.leading)
    }

    private func planPrice(_ offer: Offer, _ isOn: Bool, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(NoBreak.all(offer.price))
                .font(.system(.title3, design: .default, weight: isOn ? .semibold : .regular))
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
            Text(T("core.plan.per", offer.period))
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
        }
    }

    // MARK: Knopf und Bedingungen

    /// Der Knopf und direkt darunter, was er kostet; in größter Schrift steht der Satz oben auf der Seite.
    @ViewBuilder private var purchase: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBusy {
                    ProgressView().tint(Palette.onAction)
                } else {
                    Text(cta(offer))
                }
            }
            .buttonStyle(PillStyle())
            .disabled(isBusy)
            // Größte Schrift: Betrag und Verlängerung bleiben fest am Knopf, der ganze Satz rollt oben.
            if isLarge {
                Text(offer.renewalLine)
                    .font(Typo.note)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("paywall.renewal")
            }
            if !isLarge { termsText([terms(offer), reminder(offer)].compactMap { $0 }.joined(separator: " ")) }
        }
    }

    private func cta(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return T("core.paywall.cta.start") }
        // Bei sehr großer Schrift steht die Zahl der Tage beim Abo darüber.
        return isLarge ? T("paywall.ctaTrial") : T("pay.cta.trial", offer.trialDays)
    }

    private func termsText(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(isLarge ? Palette.ink : Palette.mute)
            .font(isLarge ? Typo.label : Typo.note)
            .multilineTextAlignment(isLarge ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
    }

    /// Nur in der Testfassung mit Beispielpreisen.
    @ViewBuilder private var sampleNote: some View {
        if isSample { NoteText(T("core.paywall.fine.sample"), font: .system(size: 11)) }
    }

    private func terms(_ offer: Offer) -> String {
        let price = NoBreak.all(offer.price)
        guard offer.trialDays > 0 else { return T("core.paywall.fine.plain", price, offer.period) }
        let charge = CycleMath.add(offer.trialDays, to: .now)
        return NoBreak.numbers(T("pay.terms.trial", NoBreak.all(charge.dayMonthLong), price, offer.period))
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann.
    private func reminder(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return NoBreak.numbers(T("paywall.trialNote", day))
        case .ifAllowed: return NoBreak.numbers(T("paywall.trialNote.ask", day))
        case .none: return nil
        }
    }

    @ViewBuilder private func links(_ color: Color, spread: Bool = false) -> some View {
        link(T("pay.link.restore"), color) { restore() }
        if spread { Spacer(minLength: 12) }
        link(T("pay.link.terms"), color) { openURL(core.config.legal.terms) }
        if spread { Spacer(minLength: 12) }
        link(T("core.paywall.privacy"), color) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? Typo.body : Typo.label)
                .foregroundStyle(color)
                .lineLimit(1)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kaufen

    private func buy(_ offer: Offer) {
        guard !isBusy, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBusy = true
        Task {
            defer { isBusy = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    await planTrialReminder(offer)
                    onClose()
                case .pending:
                    notice = Notice(title: T("core.paywall.pending.title"), message: T("core.paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: T("core.paywall.error.title"), message: T("pay.failed"))
            }
        }
    }

    /// Die zugesagte Erinnerung vor dem Ende der Gratis-Tage.
    private func planTrialReminder(_ offer: Offer) async {
        guard offer.trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays),
                                     hour: 10, title: core.config.displayName, body: T("core.trial.notification"))
    }

    private func restore() {
        guard !isBusy else { return }
        isBusy = true
        Task {
            let outcome = await core.purchases.restorePurchases()
            isBusy = false
            switch outcome {
            case .restored, .cancelled: break
            case .notFound:
                notice = Notice(title: T("core.paywall.restore.none.title"), message: T("core.paywall.restore.none.message"))
            case .unreachable:
                notice = Notice(title: T("pay.link.restore"), message: T("me.restore.unreachable"))
            }
        }
    }
}
