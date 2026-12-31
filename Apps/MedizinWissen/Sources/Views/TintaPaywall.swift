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
        let day = charge.local(.dateTime.day().month(.wide).year())
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: eine Seite und eine Zeichnung aus Beispielskripten, was das Abo bringt und was gratis bleibt, beide Abos mit vollem Preis, ein Knopf und
/// die erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct TintaPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }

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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largePage(fold: geo.size.height - 8) } else { page(picture: Self.pictureHeight(geo.size.height)) }
                }
                // Füllt den Bildschirm: Freier Platz liegt über den Preisen statt unter den Verweisen.
                .frame(maxWidth: .infinity, minHeight: max(geo.size.height - 16, 0), alignment: .topLeading)
                .padding(.horizontal, Palette.margin)
                .padding(.vertical, 8)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isLarge, selected != nil {
                VStack(spacing: 6) {
                    buyButton.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                    .padding(.horizontal, Palette.margin)
                    .padding(.vertical, 10)
                    .background(Palette.paper, ignoresSafeAreaEdges: .bottom)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
        .topCover()
        .bogenHintergrund()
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

    /// Kleines iPhone: Das Bild gibt nach, damit Bedingungen und Verweise ohne Rollen zu sehen sind.
    static func pictureHeight(_ height: CGFloat) -> CGFloat {
        if height > 740 { return 250 }
        return height > 670 ? 226 : 140
    }

    @ViewBuilder
    private func page(picture: CGFloat) -> some View {
        ExamplePages()
            .frame(height: picture)
            .overlay(alignment: .topTrailing) { closeButton }
        Text(T("paywall.sample")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 10)
        PageTitle(T("paywall.headline"), size: 32).padding(.top, 12)
        promises.padding(.top, 8)
        Spacer(minLength: 10)
        plans
        buyButton.padding(.top, 12)
        finePrint.padding(.top, 10)
        // Alle drei Verweise gleich groß: Passt die Zeile nicht, werden alle kleiner oder stehen untereinander.
        ViewThatFits(in: .horizontal) {
            links(.footnote)
            links(.caption2)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink()
                termsLink()
                privacyLink()
            }
        }
        .padding(.top, 2)
    }

    /// Größte Schrift: Preise zuerst, das Bild darunter; der Knopf steht fest unten.
    private func largePage(fold: CGFloat) -> some View {
        // Was der feste Knopf durchschneiden würde, beginnt erst darunter.
        FoldStack(fold: fold) {
            VStack(alignment: .leading, spacing: 0) {
                closeButton
                PageTitle(T("paywall.headline"), size: 26).padding(.top, 4)
                // So groß wie der Hinweis zur Abbuchung: Beide Preise und der ganze Hinweis stehen über dem festen Knopf.
                plans.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 4)
                finePrint.padding(.top, 8).padding(.bottom, 8)
            }
            promises.dynamicTypeSize(...DynamicTypeSize.accessibility2).padding(.top, 12)
            VStack(alignment: .leading, spacing: 10) {
                ExamplePages().frame(height: 226)
                Text(T("paywall.sample")).font(.subheadline).foregroundStyle(Palette.muted)
            }
            .padding(.top, 20)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink()
                termsLink()
                privacyLink()
            }
            .padding(.top, 12)
        }
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt.
    private var promises: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("paywall.sub")).foregroundStyle(Palette.ink)
            Text(T("paywall.free", core.config.freeScans)).font(isLarge ? .body : .subheadline).foregroundStyle(Palette.muted)
        }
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
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                        .buttonStyle(.pill)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(.plain).frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    if offer.id != offers.first?.id { Rectangle().fill(Palette.line).frame(height: 1) }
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
                        Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none")).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.perMonth", perMonth)).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Palette.ink)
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
        .foregroundStyle(Palette.muted)
    }

    /// „24,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(offer.priceText)
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: offer.price) { line[range].font = bold }
        return line
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Palette.ink : Palette.muted, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Palette.muted)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.ink)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Palette.ink)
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
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .body : .footnote)
                // Größte Schrift: gut lesbar (28 pt), aber nicht größer als der Titel.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(isLarge ? Palette.ink : Palette.muted)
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

    private func links(_ font: Font) -> some View {
        HStack(spacing: 8) {
            restoreLink(font)
            Spacer(minLength: 0)
            termsLink(font)
            Spacer(minLength: 0)
            privacyLink(font)
        }
    }

    private func restoreLink(_ font: Font = .footnote) -> some View { link(CoreText.current("paywall.restore"), font) { restore() } }
    private func termsLink(_ font: Font = .footnote) -> some View { link(CoreText.current("paywall.terms"), font) { openURL(core.config.legal.terms) } }
    private func privacyLink(_ font: Font = .footnote) -> some View { link(CoreText.current("paywall.privacy"), font) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, _ font: Font, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? .body : font)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(isLarge ? 0.7 : 1)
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
            Button(T("common.done"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}

/// Zwei erfundene Seiten, nah genug zum Lesen und ohne Tisch: links ein Skript mit verdeckten Antworten, rechts eine Zeichnung ohne Text.
/// Immer als Beispiel beschriftet. Rechts oben bleibt Platz für das Schließen-Kreuz.
private struct ExamplePages: View {
    /// So viel breiter als ihr Rahmen ist die Seite; der Rand des Blatts fällt weg.
    private static let zoom: CGFloat = 1.18
    private static let ratio = SampleDeck.photoSize.height / SampleDeck.photoSize.width

    var body: some View {
        GeometryReader { geo in
            let right = max(1, min((geo.size.width - 12) * 0.44, (geo.size.height - 56) / SampleDeck.drawingRatio))
            HStack(alignment: .bottom, spacing: 12) {
                whole(width: max(geo.size.width - 12 - right, 1), room: geo.size.height)
                drawing(width: right)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.sample"))
        .accessibilityAddTraits(.isImage)
    }

    private func drawing(width: CGFloat) -> some View {
        let height = width * SampleDeck.drawingRatio
        return PageLoader(page: SampleDeck.drawing, height: height, isEvened: true) { image in
            Image(uiImage: image).resizable()
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    /// Ab der ersten Überschrift so viele ganze Zeilen, wie hineinpassen.
    private func whole(width: CGFloat, room: CGFloat) -> some View {
        let lines = SampleDeck.page("diabetes")?.lines ?? []
        let from = SampleDeck.cut(lines, from: 0.05)
        return sheet("diabetes", known: [], from: from, to: SampleDeck.cut(lines, upTo: from + room / (width * Self.zoom * Self.ratio)), width: width)
    }

    private func sheet(_ name: String, known: Set<Int>, from: CGFloat, to: CGFloat, width: CGFloat) -> some View {
        let page = width * Self.zoom
        let height = max(page * Self.ratio * (to - from), 1)
        return PageLoader(page: SampleDeck.ref(name), height: height, isEvened: true) { image in
            ScriptPage(image: image, marks: SampleDeck.marks(name, known: known), width: page)
                .offset(x: -width * 0.075, y: -page * Self.ratio * from)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}
