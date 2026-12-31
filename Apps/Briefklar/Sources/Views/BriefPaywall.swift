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
    var trialText: String { trialDays > 0 ? T("paywall.trial", trialDays) : T("paywall.noTrial") }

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
        let day = charge.formatted(AppLang.dateStyle().day().month(.wide).year())
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: Aus einem Satz im Beispielbrief wird „bis wann“, darunter beide Abos mit vollem Preis, ein Knopf und die erste
/// Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct BriefPaywall: View {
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.numbers)) }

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
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): Beide Preise und der Knopf sind ohne Rollen zu sehen.
            if geo.size.height < 700 {
                if isLarge { shortLargePage } else { shortPage }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if isLarge { largePage } else { page }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Post.margin)
                    .padding(.vertical, 8)
                }
                .scrollBounceBehavior(.basedOnSize)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if isLarge, selected != nil { FootBar { fixedBuy } }
                }
            }
        }
        .coversStatusBar()
        .background(Palette.surface.ignoresSafeArea())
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

    /// Rollt; im ersten Ausschnitt stehen nur ganze Teile.
    private func wholeParts<Content: View>(@ViewBuilder _ content: @escaping () -> Content) -> some View {
        GeometryReader { geo in
            ScrollView {
                FoldStack(fold: PostFold(limit: geo.size.height, next: geo.size.height), gap: .greatestFiniteMagnitude) { content() }
                    .padding(.horizontal, Post.margin)
                    .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }

    /// Kleines iPhone: Beide Preise und der Knopf stehen fest, darüber rollt der Rest.
    private var shortPage: some View {
        VStack(spacing: 0) {
            wholeParts {
                HStack(alignment: .top, spacing: 20) {
                    title(27)
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.top, 8)
                // Die Abbuchung steht vor dem Beispiel, damit sie ohne Rollen zu lesen ist.
                finePrint.padding(.top, 8)
                PaywallExample().padding(.top, 10)
                sentence(T("paywall.sub")).foregroundStyle(Palette.ink).padding(.top, 14)
                sentence(T("paywall.free")).foregroundStyle(Palette.soft).padding(.top, 12)
            }
            VStack(alignment: .leading, spacing: 0) {
                plans
                buyButton.padding(.top, 8)
                renewalLine.padding(.top, 6)
                links
            }
            .padding(.horizontal, Post.margin)
        }
    }

    /// Größte Schrift auf dem kleinen iPhone: Titel und beide Preise passen über den festen Knopf, der Rest rollt.
    private var shortLargePage: some View {
        VStack(spacing: 0) {
            wholeParts {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        title(20)
                        Spacer(minLength: 0)
                        closeButton
                    }
                    plans
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 8)
                finePrint.padding(.top, 14)
                sentence(T("paywall.sub")).foregroundStyle(Palette.ink).padding(.top, 24)
                sentence(T("paywall.free")).foregroundStyle(Palette.soft).padding(.top, 12)
                PaywallExample().padding(.top, 24)
                VStack(alignment: .leading, spacing: 0) {
                    restoreLink()
                    termsLink()
                    privacyLink()
                }
                .padding(.top, 16)
            }
            if selected != nil {
                Rule()
                fixedBuy
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, Post.margin).padding(.vertical, 10)
            }
        }
    }

    @ViewBuilder
    private var page: some View {
        HStack(alignment: .top, spacing: 20) {
            title(27)
            Spacer(minLength: 0)
            closeButton
        }
        PaywallExample().padding(.top, 10)
        sentence(T("paywall.sub")).foregroundStyle(Palette.ink).padding(.top, 14)
        plans.padding(.top, 18)
        sentence(T("paywall.free")).foregroundStyle(Palette.soft).padding(.top, 16)
        buyButton.padding(.top, 18)
        finePrint.padding(.top, 14)
        links.padding(.top, 10)
    }

    /// Alle drei Links immer gleich groß: die größte Schrift, mit der sie nebeneinander passen.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            linkRow(14)
            linkRow(13)
            linkRow(12)
            VStack(alignment: .leading, spacing: 0) {
                restoreLink()
                termsLink()
                privacyLink()
            }
        }
    }

    private func linkRow(_ size: CGFloat) -> some View {
        HStack(spacing: 8) {
            restoreLink(size)
            Spacer(minLength: 0)
            termsLink(size)
            Spacer(minLength: 0)
            privacyLink(size)
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.post(size: 14))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    /// Größte Schrift: Kaufknopf fest unten, Betrag und Verlängerung immer direkt darunter. Er wächst etwas weniger mit, damit darüber
    /// Platz für die Abos bleibt.
    private var fixedBuy: some View {
        VStack(spacing: 8) {
            buyButton
            renewalLine
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Größte Schrift: Nutzen, Preise und Abbuchung zuerst; der Knopf liegt fest unten.
    @ViewBuilder
    private var largePage: some View {
        closeButton
        title(20).padding(.top, 8).padding(.bottom, 10)
        if offers.isEmpty {
            plans
        } else {
            // Etwas weniger groß, damit beide Abos mit Preis zu sehen sind.
            ForEach(offers) { offer in
                VStack(spacing: 0) {
                    Rule()
                    row(offer)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            Rule()
        }
        finePrint.padding(.top, 14)
        sentence(T("paywall.sub")).foregroundStyle(Palette.ink).padding(.top, 24)
        sentence(T("paywall.free")).foregroundStyle(Palette.soft).padding(.top, 12)
        PaywallExample().padding(.top, 24)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink()
            termsLink()
            privacyLink()
        }
        .padding(.top, 16)
    }

    private func title(_ size: CGFloat) -> some View {
        Text(T("paywall.headline")).font(.post(size: size, strong: true, like: .title)).foregroundStyle(Palette.ink).lineSpacing(3)
            // Zwei Zeilen in jeder Sprache, längere Sätze etwas kleiner.
            .lineLimit(isLarge ? nil : 2)
            .minimumScaleFactor(isLarge ? 1 : 0.7)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, isLarge ? 0 : 6)
            .accessibilityAddTraits(.isHeader)
    }

    private func sentence(_ text: String) -> some View {
        Text(text).font(.post(size: 17)).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close"), action: onClose).accessibilityIdentifier("paywall.close")
    }

    // MARK: Abos

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 132)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    sentence(CoreText.current("paywall.unavailable")).foregroundStyle(Palette.ink)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.textLink)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.textLink)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Rule()
                    row(offer)
                }
                Rule()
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
            HStack(alignment: isLarge ? .top : .center, spacing: isLarge ? 12 : 16) {
                ring(isOn).padding(.top, isLarge ? 8 : 0)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        price(offer)
                        Group {
                            if let perMonth = offer.perMonth { Text(T("paywall.monthly", perMonth)) }
                            Text(offer.trialText)
                        }
                        .font(.post(.subheadline))
                        .foregroundStyle(Palette.soft)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(offer.trialText).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 2) {
                        price(offer).lineLimit(1).minimumScaleFactor(0.7)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.monthly", perMonth)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.post(size: 18, strong: true))
    }

    private func price(_ offer: PlanLine) -> some View {
        Text(offer.priceText).font(.post(size: isLarge ? 18 : 20, strong: true))
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Palette.button : Palette.ring, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Palette.soft)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.ink)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(.post(size: 14, like: .footnote))
                .foregroundStyle(Palette.soft)
                .lineSpacing(3)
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

    private func restoreLink(_ size: CGFloat = 14) -> some View { link(CoreText.current("paywall.restore"), size) { restore() } }
    private func termsLink(_ size: CGFloat = 14) -> some View { link(CoreText.current("paywall.terms"), size) { openURL(core.config.legal.terms) } }
    private func privacyLink(_ size: CGFloat = 14) -> some View { link(CoreText.current("paywall.privacy"), size) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, _ size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.post(size: size, like: .footnote))
                .underline()
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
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

/// Beispiel über den Preisen: der Satz aus dem Beispielbrief und der Strich zum Datum. Immer als geschätztes Beispiel beschriftet.
private struct PaywallExample: View {
    private static let quote = SampleSentence.lines
    @State private var width: CGFloat = 393
    @State private var dateText = PaywallExample.sampleDate()

    private static func sampleDate() -> String { SampleSentence.day().map { T("hero.by", $0.dayMonth) } ?? "" }

    private var turn: MarkerPath.Turn {
        MarkerPath.Turn(startX: 15, y1: 42, turnX: width - 73, y2: 126, endX: -Post.margin, width1: 25, width2: 56)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.sample")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
            if !dateText.isEmpty { drawing.padding(.horizontal, -Post.margin) }
        }
        .accessibilityElement(children: .combine)
    }

    private var drawing: some View {
        ZStack(alignment: .topLeading) {
            MarkerPath.line(from: 12, to: Post.margin + SampleSentence.width(Self.quote[0]) + 17, midY: 14, width: 25, seed: 2).fill(Palette.marker)
            turn.path().fill(Palette.marker)
            ForEach(Self.quote.indices, id: \.self) { index in
                Text(verbatim: Self.quote[index])
                    .font(.custom("Helvetica", fixedSize: 18))
                    .foregroundStyle(Palette.markerInk)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: 28)
                    .offset(x: Post.margin, y: CGFloat(index) * 28)
                    .accessibilityHidden(true)
            }
            Text(dateText)
                .font(.post(fixed: 34))
                .foregroundStyle(Palette.markerInk)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: max(width - Post.margin - 80, 1), height: 56, alignment: .leading)
                .offset(x: Post.margin, y: 98)
        }
        .frame(maxWidth: .infinity, minHeight: 156, maxHeight: 156, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
    }
}
