import StoreKit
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

    var priceText: String { T(isYearly ? "paywall.perYear" : "paywall.perMonth", price) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        let day = Fmt.text(charge, Date.FormatStyle.dateTime.day().month(.wide).year())
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: die drei Beispiel-Autos auf ihren Stellplätzen, was das Abo bringt, beide Abos mit vollem Preis, ein Knopf und die
/// erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct LupePaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(GarageStore.self) private var store: GarageStore?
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(LupeLanguage.numbers)) }

    private var offers: [PlanLine] {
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
        GeometryReader { geo in
            // Größte Schrift auf dem kleinen iPhone (SE: 647 Punkte ohne Statuszeile): Beide Preise und der Knopf sind ohne Rollen zu sehen.
            if isLarge, geo.size.height < 700 {
                shortLargePage
            } else if geo.size.height < 700 {
                shortPage
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if isLarge { largePage } else { page }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Lupe.margin)
                    .padding(.vertical, 8)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .lupeTopBar()
        .lupeScreen()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .purchaseNotice($notice)
    }

    // MARK: Aufbau

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText(text: T("paywall.headline"))
            Spacer(minLength: 0)
            closeButton
        }
        .padding(.top, 4)
        parking.padding(.top, 14)
        promises.padding(.top, 10)
        notIncluded.padding(.top, 6)
        plans.padding(.top, 14)
        buyButton.padding(.top, 14)
        finePrint.padding(.top, 10)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 10)
    }

    /// Kleines iPhone: Knopf, Betrag und Verlängerung stehen fest, beide Preise darüber. Was die App nicht liefert, folgt gleich danach.
    private var shortPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top, spacing: 12) {
                        TitleText(text: T("paywall.headline"))
                        Spacer(minLength: 0)
                        closeButton
                    }
                    parking.padding(.top, 8)
                    promises.padding(.top, 6)
                    plans.padding(.top, 6)
                }
                .padding(.horizontal, Lupe.margin).padding(.top, 8)
                notIncluded.padding(.horizontal, Lupe.margin).padding(.top, 10)
                finePrint.padding(.horizontal, Lupe.margin).padding(.top, 10)
                HStack(spacing: 8) {
                    restoreLink
                    Spacer(minLength: 0)
                    termsLink
                    Spacer(minLength: 0)
                    privacyLink
                }
                .padding(.horizontal, Lupe.margin).padding(.top, 10).padding(.bottom, 16)
            }
            if selected != nil {
                LupeRule()
                VStack(spacing: 6) {
                    buyButton
                    renewalLine
                }
                .padding(.horizontal, Lupe.margin).padding(.vertical, 8)
            }
        }
    }

    /// Größte Schrift: Preise und Knopf zuerst, das Bild darunter.
    @ViewBuilder
    private var largePage: some View {
        closeButton
        TitleText(text: T("paywall.headline"), size: 26).padding(.top, 8)
        plans.padding(.top, 10)
        buyButton.padding(.top, 16)
        finePrint.padding(.top, 14)
        notIncluded.padding(.top, 20)
        promises.padding(.top, 10)
        parking.padding(.top, 20)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    /// Wie `largePage`, aber Titel und beide Preise passen über den festen Knopf; der Rest rollt.
    private var shortLargePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top, spacing: 12) {
                        TitleText(text: T("paywall.headline"), size: 26)
                        Spacer(minLength: 0)
                        closeButton
                    }
                    plans.padding(.top, 8)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, Lupe.margin).padding(.top, 8)
                finePrint.padding(.horizontal, Lupe.margin).padding(.top, 14)
                notIncluded.padding(.horizontal, Lupe.margin).padding(.top, 20)
                promises.padding(.horizontal, Lupe.margin).padding(.top, 10)
                parking.padding(.horizontal, Lupe.margin).padding(.top, 20)
                VStack(alignment: .leading, spacing: 0) {
                    restoreLink
                    termsLink
                    privacyLink
                }
                .padding(.horizontal, Lupe.margin).padding(.top, 12).padding(.bottom, 16)
            }
            if selected != nil {
                LupeRule()
                VStack(spacing: 6) {
                    buyButton.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                .padding(.horizontal, Lupe.margin).padding(.vertical, 10)
            }
        }
    }

    /// Der eigene Befund, sobald es einen echten gibt; sonst die Beispiel-Autos.
    @ViewBuilder
    private var parking: some View {
        if let store, let own = Self.ownResult(store.reports, car: store.car) {
            OwnResult(inspection: own.inspection, car: own.car)
        } else {
            ExampleParking()
        }
    }

    /// Der neueste echte Bericht eines Autos, das noch im Rennen ist. Beispiele zählen nie als eigenes Ergebnis.
    @MainActor
    static func ownResult(_ reports: [Inspection], car: (UUID) -> Car?) -> (inspection: Inspection, car: Car)? {
        for inspection in reports where !inspection.hasSample {
            if let found = car(inspection.carID), !found.discarded { return (inspection, found) }
        }
        return nil
    }

    /// Steht vor dem Kauf da: Diese Angaben liefert die App nicht.
    private var notIncluded: some View {
        Text(T("paywall.notIncluded"))
            .font(isLarge ? .body : .subheadline)
            .foregroundStyle(Lupe.fg)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        RoundIconButton(glyph: .close, label: T("common.close"), action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt.
    private var promises: some View {
        let walks = Text(T("paywall.b.walks", Rules.carsPerDay, Rules.dailyAnalysisCap) + ". ")
        let label = Text(T("paywall.free.label")).fontWeight(.semibold)
        let free = Text(" " + T("paywall.free") + ".")
        let line: Text = walks + label + free
        return line
            .foregroundStyle(Lupe.fg)
            .font(isLarge ? .body : .subheadline)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 116)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(QuietButtonStyle())
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { LupeRule() }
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
                        Text(priceLine(offer)).font(.body)
                        details(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)).font(.subheadline).foregroundStyle(Lupe.mute) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.perMonth", perMonth)).font(.subheadline).foregroundStyle(Lupe.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Lupe.fg)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        Group {
            if let perMonth = offer.perMonth { Text(T("paywall.perMonth", perMonth)) }
            if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)) }
        }
        .font(.subheadline)
        .foregroundStyle(Lupe.mute)
    }

    /// Preis und Zeitraum bleiben in einer Zeile („24,99 € par an“). In sehr großer Schrift wäre das breiter als die Seite.
    private static func glued(_ text: String) -> String { text.replacingOccurrences(of: " ", with: "\u{00A0}") }

    /// „24,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(isLarge ? offer.priceText : Self.glued(offer.priceText))
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: isLarge ? offer.price : Self.glued(offer.price)) { line[range].font = bold }
        return line
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Lupe.btn : Lupe.dot, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Lupe.mute)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(LupeButtonStyle())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Lupe.fg)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            let terms = offer.terms(now: CoreClock.now)
            Text([isLarge ? terms : terms.replacingOccurrences(of: offer.priceText, with: Self.glued(offer.priceText)), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem der Kern sie wirklich plant.
    private func reminderNote(_ offer: PlanLine) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return T("paywall.reminder", day)
        case .ifAllowed: return T("paywall.reminder.ask", day)
        case .none: return nil
        }
    }

    private var restoreLink: some View { link(CoreText.current("paywall.restore")) { restore() } }
    private var termsLink: some View { link(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : .footnote)
                .foregroundStyle(Lupe.fg)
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

/// Die drei Beispiel-Autos nebeneinander, jedes mit seinem Spielraum. Immer als Beispiel beschriftet.
private struct ExampleParking: View {
    private struct Bay: Identifiable {
        let id: String
        let name: String
        let paint: CarPaint?
        let form: CarForm
        let items: [LensItem]
        let sums: CarSums
    }

    @State private var bays: [Bay] = ExampleParking.load()
    @Environment(\.dynamicTypeSize) private var typeSize

    private static func load() -> [Bay] {
        DemoData.examples(now: CoreClock.now).map { example in
            let inspection = example.inspection(started: CoreClock.now)
            let images = Dictionary(zip(inspection.findings.map(\.id), example.samples.map { SamplePhoto.named($0.photo) }), uniquingKeysWith: { a, _ in a })
            return Bay(id: example.car.name, name: example.car.shortName, paint: example.car.paint, form: example.car.form,
                       items: LensItem.items(inspection, form: example.car.form) { images[$0.id] ?? nil }, sums: CarSums(inspection, example.car))
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(bays) { bay in
                    VStack(spacing: 1) {
                        ParkedCar(paint: bay.paint, form: bay.form, items: bay.items, height: 120, lens: 36).padding(.bottom, 4)
                        Text(bay.name).font(.subheadline)
                        Text(bay.sums.rangeText).font(.callout.weight(.semibold).monospacedDigit())
                    }
                    .foregroundStyle(Lupe.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .leading) {
                        if bay.id != bays.first?.id { Rectangle().fill(Lupe.bay).frame(width: 2) }
                    }
                }
            }
            Text(T("paywall.sample")).font(.footnote).foregroundStyle(Lupe.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        // Die Zahlen am Bild sind nur Beispiele und bleiben klein; Preise und Bedingungen wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .combine)
    }
}

/// Das geprüfte Auto mit seinen Punkten, dem Urteil und dem Spielraum, wie im Bericht.
private struct OwnResult: View {
    let inspection: Inspection
    let car: Car

    var body: some View {
        let sums = CarSums(inspection, car)
        let count = inspection.counted.count
        let findings = count == 1 ? T("findings.one") : T("findings.many", count)
        let amount = sums.hasRange ? findings + " · " + sums.rangeText : findings
        let items = LensItem.items(inspection, form: car.form) { _ in nil }
        return VStack(spacing: 4) {
            ParkedCar(paint: car.paint, form: car.form, items: items, height: 110)
            Text(car.displayName).font(.subheadline)
            Text(T(Rules.verdict(inspection, listedKm: car.mileageKm).key)).font(.body.weight(.semibold))
            if count > 0 { Text(amount).font(.callout.monospacedDigit()) }
        }
        .foregroundStyle(Lupe.fg)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
