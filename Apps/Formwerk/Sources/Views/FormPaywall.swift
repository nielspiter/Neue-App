import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct PlanLine: Identifiable, Equatable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Preis je Monat beim Jahresabo.
    let perMonth: String?
    let trialDays: Int

    var priceText: String { isYearly ? T("pay.perYear", price) : T("pay.perMonth", price) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("pay.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("pay.terms.trial", charge.fullDay, priceText)
    }
}

/// Bezahlseite: das eigene letzte Ergebnis an der Figur, beide Abos mit vollem Preis, ein Knopf und die erste Abbuchung
/// mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct FormPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var promise: Reminders.Promise = .none

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(FormLanguage.locale)) }

    /// Ohne Auswertung (Schwangerschaft, niedriges Gewicht, fehlende Angaben) steht hier kein Preis und kein Kaufknopf.
    private var isForSale: Bool { Care.allowsAssessment(plan: planStore.plan) }

    private var offers: [PlanLine] {
        guard isForSale else { return [] }
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                PlanLine(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                         perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlanLine(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil,
                         trialDays: 0)
            ]
        }
        var list: [PlanLine] = []
        if let yearly = purchases.yearly {
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                 perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                 trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        Group {
            if isForSale { salesPage } else { pausedPage }
        }
        .background(Ink.ground.ignoresSafeArea())
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .purchaseNotice($notice)
    }

    /// Wer zurzeit keine Auswertung bekommt: der Grund, was ohne Abo geht, und der Weg zu einem früheren Kauf.
    private var pausedPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top, spacing: 8) {
                    PageTitle(T("pay.paused.title"))
                    Spacer(minLength: 0)
                    closeButton
                }
                Text(T("pay.paused.d")).font(.body).foregroundStyle(Ink.text)
                if let care = Care.needed(plan: planStore.plan, analysis: nil) { CareNote(text: care.text) }
                Text(T("pay.paused.free")).font(.body).foregroundStyle(Ink.text)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("pay.paused.restore")).font(.footnote).foregroundStyle(Ink.sub)
                    restoreLink
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity)
        }
        .coversStatusBar()
    }

    private var salesPage: some View {
        let example = PaywallExample.make(checkIns: checkIns, hidesNumbers: planStore.plan?.hidesNumbers ?? true,
                                         care: Care.needed(plan: planStore.plan, checkIns: checkIns))
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largePage(example) } else { page(example, height: geo.size.height) }
                }
                .frame(maxWidth: 640, alignment: .leading)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            // Größte Schrift: Preis und Knopf bleiben immer im Bild, ganz gleich, wie lang der Rest wird.
            .safeAreaInset(edge: .bottom, spacing: 0) { if isLarge { pinnedButton } }
        }
        // Auch unter dem festen Knopf deckend: Sonst läuft der Text darunter wieder hervor.
        .overlay(alignment: .bottom) {
            if isLarge { Ink.ground.frame(height: 6).background(Ink.ground, ignoresSafeAreaEdges: .bottom).allowsHitTesting(false) }
        }
        .coversStatusBar()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
    }

    // MARK: Aufbau

    private func page(_ example: PaywallExample, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                titleRow
                Text(T("pay.all")).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, FormLayout.margin)
            ExampleFigure(example: example, height: min(max(height - 500, 200), 290)).padding(.top, 8)
            VStack(alignment: .leading, spacing: 0) {
                Text(example.title).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                plans.padding(.top, 8)
                buyButton.padding(.top, 12)
                finePrint.padding(.top, 12)
                Text(T("pay.free")).font(.subheadline).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                // Wie genau es ist, steht vor dem Kauf da, nicht erst im Ergebnis.
                Text(T("pay.accuracy")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                HStack(spacing: 8) {
                    restoreLink
                    Spacer(minLength: 0)
                    termsLink
                    Spacer(minLength: 0)
                    privacyLink
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, FormLayout.margin)
        }
    }

    /// Größte Schrift: ein Satz Nutzen, die Preise, der Knopf steht fest darunter. Das Beispiel folgt als Text.
    private func largePage(_ example: PaywallExample) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            titleRow
            // Doppelt so groß wie normal: So brechen die Preise nicht mitten im Betrag um.
            plans.padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            // Wie die Preise begrenzt: Kleingedrucktes steht nie größer da als der Betrag.
            finePrint.padding(.top, 14).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            promises.padding(.top, 20)
            Text(T("pay.accuracy")).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 12)
            Text(example.title).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 24)
            ForEach(example.labels) { label in
                VStack(alignment: .leading, spacing: 2) {
                    label.heading.font(.body)
                    ForEach(label.lines, id: \.self) { Text($0).font(.subheadline).foregroundStyle(Ink.sub) }
                }
                .padding(.top, 12)
            }
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
            .padding(.top, 20)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, FormLayout.margin)
    }

    /// Eine Stufe kleiner als andere Überschriften, damit der Satz neben dem Schließen-Knopf in zwei Zeilen passt.
    private var titleRow: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(T("pay.title"))
                .font(.title.weight(.semibold))
                .tracking(-0.4)
                .foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            closeButton
        }
    }

    @ViewBuilder
    private var pinnedButton: some View {
        if let offer = selected {
            VStack(spacing: 6) {
                buyButton
                // Betrag und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                Text(offer.renewalLine).font(.footnote).monospacedDigit().foregroundStyle(Ink.text)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityIdentifier("paywall.renewal")
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Ink.ground, ignoresSafeAreaEdges: .bottom)
            .softEdge()
        }
    }

    private var closeButton: some View {
        CloseButton(action: onClose).accessibilityIdentifier("paywall.close")
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt.
    private var promises: some View {
        VStack(alignment: .leading, spacing: 4) {
            checkLine(T("pay.all"))
            checkLine(T("pay.free"))
        }
    }

    private func checkLine(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(isLarge ? .body : .subheadline)
        .foregroundStyle(Ink.text)
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 116)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.formSoft)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.formQuiet)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Hairline() }
                    row(offer)
                }
            }
        }
    }

    /// Ein Abo als Zeile: Ring, Name, rechts der volle Preis; bei großer Schrift alles untereinander.
    private func row(_ offer: PlanLine) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                ring(isOn).padding(.top, isLarge ? 10 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        price(offer, isOn: isOn)
                        details(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if offer.trialDays > 0 { Text(T("pay.trial", offer.trialDays)).font(.footnote).foregroundStyle(Ink.sub) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        price(offer, isOn: isOn)
                        if let perMonth = offer.perMonth {
                            Text(T("pay.perMonth.small", perMonth)).font(.footnote).foregroundStyle(Ink.sub)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Ink.text)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(offer.isYearly ? T("pay.year") : T("pay.month")).font(.body.weight(.semibold))
    }

    private func price(_ offer: PlanLine, isOn: Bool) -> some View {
        Text(offer.priceText).font(.body.weight(isOn ? .semibold : .regular)).monospacedDigit()
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        Group {
            if let perMonth = offer.perMonth { Text(T("pay.perMonth.small", perMonth)) }
            if offer.trialDays > 0 { Text(T("pay.trial", offer.trialDays)) }
        }
        .font(.subheadline)
        .foregroundStyle(Ink.sub)
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Ink.text : Ink.lineOld, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Ink.sub)
                } else {
                    Text(offer.trialDays > 0 ? T("pay.cta.trial", offer.trialDays) : T("pay.cta"))
                }
            }
            .buttonStyle(.formMain)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Ink.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem sie wirklich geplant wird.
    private func reminderNote(_ offer: PlanLine) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return T("pay.remind", day)
        case .ifAllowed: return T("pay.remind.ask", day)
        case .none: return nil
        }
    }

    private var restoreLink: some View { link(CoreText.current("paywall.restore")) { restore() } }
    private var termsLink: some View { link(T("pay.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : .footnote)
                .foregroundStyle(Ink.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isRestoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = PurchaseNotice.restored(outcome)
        }
    }

    private func buy(_ offer: PlanLine) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard isForSale, !isSample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if offer.trialDays > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                                                     title: core.config.displayName, body: CoreText.current("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = PurchaseNotice(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = PurchaseNotice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}

/// Rückmeldung zu Kauf und Wiederherstellen.
struct PurchaseNotice: Equatable {
    let title: String
    let message: String

    /// `nil` = nichts zu sagen: gefunden oder mit Absicht abgebrochen.
    static func restored(_ outcome: Purchases.RestoreOutcome) -> PurchaseNotice? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return PurchaseNotice(title: CoreText.current("paywall.restore.none.title"), message: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return PurchaseNotice(title: CoreText.current("paywall.error.title"), message: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

extension View {
    func purchaseNotice(_ notice: Binding<PurchaseNotice?>) -> some View {
        alert(notice.wrappedValue?.title ?? "", isPresented: Binding(get: { notice.wrappedValue != nil }, set: { if !$0 { notice.wrappedValue = nil } }),
              presenting: notice.wrappedValue) { _ in
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}

// MARK: Beispiel an der Figur

/// Was Premium nach jedem Foto liefert, gezeigt an der eigenen letzten Auswertung. Ohne eigene ein gezeichnetes Beispiel.
struct PaywallExample {
    struct Label: Identifiable {
        let region: String
        /// Gemessene Veränderung, nur bei den Schultern.
        var change: OutlineComparison.Change?
        /// Ein Schwerpunkt fürs Training; sonst ein Bereich, der schon weit ist.
        var isNext = true
        let lines: [String]
        var id: String { region }

        var heading: Text {
            let name = Text(BodyRegion.title(for: region)).fontWeight(.semibold).foregroundColor(Ink.text)
            guard let change else { return name }
            let value = Text(" " + change.amount).fontWeight(.semibold).foregroundColor(change.percent > 0 ? Ink.gapText : Ink.text)
            return name + value + Text(" " + change.word(.shoulders)).foregroundColor(Ink.sub)
        }
    }

    let title: String
    let first: [CGPoint]
    let newest: [CGPoint]
    let sides: LineGap.Sides
    /// Höchstens drei, von oben nach unten.
    let labels: [Label]

    /// Höhe am Körper, auf die der Strich zeigt.
    static func height(of region: String) -> CGFloat {
        switch BodyRegion(rawValue: region) {
        case .shoulders: return 0.222
        case .chest: return 0.27
        case .back: return 0.3
        case .arms: return 0.33
        case .core: return 0.381
        case .legs, .glutes, .none: return 0.587
        }
    }

    /// Zwei Schwerpunkte mit erster Übung, dazu ein Bereich, der schon weit ist.
    static func makeLabels(_ analysis: PhysiqueAnalysis, shoulders: OutlineComparison.Change?) -> [Label] {
        var result = analysis.focus.prefix(2).map { focus in
            Label(region: focus.region, lines: [T("pay.next")] + focus.exercises.prefix(1))
        }
        let ahead = analysis.visibleRegions.filter { RegionLevel(score: $0.score) == .ahead }.map(\.region)
        if let strong = ahead.last(where: { region in !result.contains { $0.region == region } }) {
            result.append(Label(region: strong, isNext: false, lines: [RegionLevel.ahead.title]))
        }
        if let shoulders, !shoulders.isSame, let index = result.firstIndex(where: { $0.region == BodyRegion.shoulders.rawValue }) {
            result[index].change = shoulders
        }
        return result.sorted { height(of: $0.region) < height(of: $1.region) }
    }

    @MainActor
    static func make(checkIns: [CheckIn], hidesNumbers: Bool, care: Care? = nil) -> PaywallExample {
        if care == nil, let last = checkIns.last(where: { $0.analysisData != nil }), let analysis = last.analysis,
           let story = LineStory(checkIns.filter { $0.date <= last.date }) {
            return PaywallExample(title: T("pay.example", last.date.dayWithYearIfOld()), first: story.first, newest: story.newest, sides: story.sides,
                                  labels: makeLabels(analysis, shoulders: hidesNumbers ? nil : story.comparison?.shoulders))
        }
        let analysis = AppRecipe.demoResult.flatMap { try? JSONDecoder().decode(PhysiqueAnalysis.self, from: $0) }
        return PaywallExample(title: T("pay.drawn"), first: ExampleBody.curve(ScreenshotSupport.beginning), newest: ExampleBody.curve(ScreenshotSupport.today),
                              sides: LineGap.Sides(shoulders: .wider, waist: .narrower),
                              labels: analysis.map { makeLabels($0, shoulders: nil) } ?? [])
    }

    /// Lage der Beschriftungen: auf Höhe ihrer Stelle, aber nie übereinander und nie unter dem Rand.
    static func rows(_ wanted: [CGFloat], gap: CGFloat, bottom: CGFloat) -> [CGFloat] {
        var rows = wanted
        for index in rows.indices.dropFirst() { rows[index] = max(rows[index], rows[index - 1] + gap) }
        guard let last = rows.indices.last else { return rows }
        rows[last] = min(rows[last], bottom)
        for index in rows.indices.dropLast().reversed() { rows[index] = min(rows[index], rows[index + 1] - gap) }
        return rows
    }
}

/// Figur angeschnitten links, die zwei Schwerpunkte mit Übung: rechts am Strich, am Rumpf im Körper selbst.
private struct ExampleFigure: View {
    let example: PaywallExample
    let height: CGFloat

    private static let labelX: CGFloat = 248
    private static let lineEnd: CGFloat = 240

    private var labels: [PaywallExample.Label] { example.labels.filter(\.isNext) }

    /// Nah am Oberkörper; geht es um Beine oder Gesäß, steht die Figur kleiner bis zum Knie da.
    private var place: FigurePlace {
        let isUpper = labels.allSatisfy { PaywallExample.height(of: $0.region) < 0.45 }
        let scale = height / 292
        guard isUpper else { return FigurePlace(height: 504 * scale, axisX: 124, crownY: -52 * scale) }
        let tall: CGFloat = 860 * scale
        // Bei breiter Figur rückt sie nach links, damit der Arm nicht unter die Beschriftung gerät.
        let axis: CGFloat = min(92, Self.lineEnd - 8 - reach * tall)
        return FigurePlace(height: tall, axisX: axis, crownY: -122 * scale)
    }

    /// Wie weit die Figur auf Höhe der Beschriftungen nach rechts reicht, in Körperhöhen.
    private var reach: CGFloat {
        let rows = LineGap.crossings(example.newest, from: 0.2, count: 45)
        return rows.compactMap { $0.max() }.max() ?? 0
    }

    var body: some View {
        let place = self.place
        let shown = labels
        let anchors = shown.map { place.crownY + PaywallExample.height(of: $0.region) * place.height }
        let rows = PaywallExample.rows(anchors, gap: 78, bottom: height - 46)
        let insides = shown.indices.map { trunkSpan(shown[$0].region, at: rows[$0], place: place) }
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                GapFigure(first: example.first, newest: example.newest, sides: example.sides, place: place, lineWidth: 2.2, oldWidth: 1.2)
                    .fadesOut(top: 20, bottom: 56)
                Path { path in
                    for index in anchors.indices { addLine(to: &path, region: shown[index].region, from: anchors[index], row: rows[index], place: place) }
                }
                .stroke(Ink.text, lineWidth: 1)
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, label in
                    if let inside = insides[index] {
                        text(label, alignment: .center)
                            .multilineTextAlignment(.center)
                            .frame(width: inside.upperBound - inside.lowerBound)
                            .offset(x: inside.lowerBound, y: rows[index] - 11)
                    } else {
                        text(label, alignment: .leading)
                            // Rechts bleibt derselbe Rand wie auf der ganzen Seite.
                            .frame(width: max(geo.size.width - Self.labelX - FormLayout.margin, 80), alignment: .leading)
                            .offset(x: Self.labelX, y: rows[index] - 11)
                    }
                }
            }
        }
        .frame(height: height)
        // Die Beschriftungen gehören zur Zeichnung; Preise und Bedingungen wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func text(_ label: PaywallExample.Label, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(BodyRegion.title(for: label.region)).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                .lineLimit(1).minimumScaleFactor(0.7)
            if let exercise = label.lines.last {
                Text(exercise).font(.subheadline).foregroundStyle(Ink.sub).lineLimit(2).minimumScaleFactor(0.7)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private static func isTrunk(_ region: String) -> Bool {
        [BodyRegion.chest, .back, .core].map(\.rawValue).contains(region)
    }

    /// Platz zwischen den beiden Rumpfseiten. `nil` = nicht am Rumpf oder zu schmal für Text.
    private func trunkSpan(_ region: String, at y: CGFloat, place: FigurePlace) -> ClosedRange<CGFloat>? {
        guard Self.isTrunk(region) else { return nil }
        let body = Double((y - place.crownY) / place.height)
        let found = LineGap.crossings(example.newest, from: body, count: 1).first ?? []
        guard let right = found.filter({ $0 > 0 }).min(), let left = found.filter({ $0 < 0 }).max() else { return nil }
        let start: CGFloat = max(place.axisX + left * place.height, 0) + 8
        let end: CGFloat = place.axisX + right * place.height - 8
        return end - start >= 76 ? start...end : nil
    }

    /// Waagerecht vom Körper bis zum Text. Zum Rumpf führt kein Strich: Er liefe quer über den Arm.
    private func addLine(to path: inout Path, region: String, from y: CGFloat, row: CGFloat, place: FigurePlace) {
        guard !Self.isTrunk(region) else { return }
        let body = Double((y - place.crownY) / place.height)
        let edges = (LineGap.crossings(example.newest, from: body, count: 1).first ?? []).filter { $0 > 0 }.sorted().map { place.axisX + $0 * place.height }
        guard let start = edges.last else { return }
        guard start < Self.lineEnd - 2 else { return }
        path.move(to: CGPoint(x: start, y: y))
        if abs(row - y) > 1 { path.addLine(to: CGPoint(x: max(start, Self.lineEnd - 16), y: y)) }
        path.addLine(to: CGPoint(x: Self.lineEnd, y: row))
    }
}
