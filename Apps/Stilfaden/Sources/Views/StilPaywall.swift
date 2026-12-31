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

    var name: String { isYearly ? T("paywall.year") : T("paywall.month") }
    var priceText: String { isYearly ? T("paywall.perYear", price) : T("paywall.perMonth", price) }

    /// Aufschrift des Knopfs: genau das, was beim Antippen beginnt.
    var action: String {
        if trialDays > 0 { return T("paywall.cta.trial", trialDays) }
        return isYearly ? T("paywall.cta.year") : T("paywall.cta.month")
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String { charge(now: now) + " " + T("paywall.renew") }

    /// Fest am Kaufknopf: „Ab 7. Januar 2027: 29,99 € pro Jahr, verlängert sich“.
    func renewalLine(now: Date) -> String {
        let first: String = charge(now: now)
        let bare: String = first.hasSuffix(".") ? String(first.dropLast()) : first
        return T("paywall.renewsLine", bare)
    }
    /// Nur Tag und Betrag der ersten Abbuchung.
    func charge(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let first = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        let day = first.formatted(.appDateTime.day().month(.wide).year().locale(AppLang.locale))
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite der App: das Teil aus dem Laden am Faden mit einem Kleid von zu Hause, beide Abos mit vollem Preis, ein Knopf
/// und die erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct StilPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var promise: Reminders.Promise = .none

    private var big: Bool { typeSize.isAccessibilitySize }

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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }

    private var offers: [PlanLine] {
        let purchases = core.purchases
        // Ohne eingerichteten KI-Dienst gibt es nichts, was das Abo leisten könnte: dann auch keinen Kauf anbieten.
        guard isSample || canCheck else { return [] }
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

    private var canCheck: Bool { AppRecipe.canCheck(core.analysis) }

    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if big { bigPage } else { standardPage }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 3)
            // Bei großer Schrift läuft die Seite über dem festen Knopf weich aus: Das letzte Stück soll ganz darüber stehen können.
            .padding(.bottom, big ? 36 : 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if big, let offer = selected {
                // Tag und Betrag der ersten Abbuchung und die Verlängerung stehen mit fest unten, nie unter dem Knopf versteckt.
                // Etwas kleiner als die Seite, damit Satz und Preis darüber stehen bleiben.
                VStack(alignment: .leading, spacing: 8) {
                    Text(offer.renewalLine(now: CoreClock.now)).font(.subheadline).foregroundStyle(Tone.ink)
                        .fixedSize(horizontal: false, vertical: true).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    buyButton.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 8)
                    .background(Tone.page).softEdge()
            }
        }
        .pageGround()
        .underClock()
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
    private var standardPage: some View {
        HStack(alignment: .top, spacing: 12) {
            headline
            Spacer(minLength: 0)
            closeButton
        }
        ShopAndHome().padding(.top, 12)
        example.padding(.top, 14)
        plans.padding(.top, 14)
        buyButton.padding(.top, 10)
        finePrint.padding(.top, 10)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 2)
    }

    /// Größte Schrift: ein Satz, dann die Preise; der Knopf steht fest unten, das Bild folgt beim Rollen.
    @ViewBuilder
    private var bigPage: some View {
        HStack(alignment: .top, spacing: 12) {
            headline
            Spacer(minLength: 0)
            closeButton
        }
        // Beide Abos stehen ohne Rollen im ersten Bild, darum wachsen sie nicht bis zur allergrößten Schrift.
        plans.padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility2)
        // Der Hinweis zur Verlängerung ist nie größer als die Preise.
        finePrint.padding(.top, 14).dynamicTypeSize(...DynamicTypeSize.accessibility2)
        ShopAndHome().padding(.top, 24)
        example.padding(.top, 14)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    private var headline: some View {
        Text(T("paywall.headline")).font(.system(big ? .title2 : .title, weight: .semibold)).tracking(-0.6).foregroundStyle(Tone.ink)
            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var closeButton: some View {
        Button(action: onClose) { RoundSymbol(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier("paywall.close")
    }

    private var example: some View {
        Text(T("paywall.example", 5)).font(big ? .body : .subheadline).foregroundStyle(Tone.ink)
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
                    Text(canCheck ? CoreText.current("paywall.unavailable") : T("service.none.body")).font(Face.body).foregroundStyle(Tone.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if canCheck {
                        Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                            .buttonStyle(.quietInk)
                    }
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(TextButtonStyle(ink: Tone.muted))
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Hairline()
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
            HStack(alignment: .top, spacing: 14) {
                Circle().strokeBorder(isOn ? Tone.ink : Tone.muted, lineWidth: isOn ? 7 : 1.5)
                    .frame(width: 22, height: 22).padding(.top, big ? 10 : 0).accessibilityHidden(true)
                if big {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.name).fontWeight(.semibold)
                        Text(offer.priceText)
                        notes(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.name).fontWeight(isOn ? .semibold : .regular)
                        if offer.trialDays > 0 { note(T("paywall.trial", offer.trialDays)) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(offer.priceText).fontWeight(isOn ? .semibold : .regular)
                        if let perMonth = offer.perMonth { note(T("paywall.perMonth", perMonth)) }
                    }
                    .multilineTextAlignment(.trailing)
                }
            }
            .font(Face.body)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Tone.ink)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func note(_ text: String) -> some View { Text(text).font(big ? .body : .subheadline).foregroundStyle(Tone.muted) }

    @ViewBuilder
    private func notes(_ offer: PlanLine) -> some View {
        if let perMonth = offer.perMonth { note(T("paywall.perMonth", perMonth)) }
        if offer.trialDays > 0 { note(T("paywall.trial", offer.trialDays)) }
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying { ProgressView().tint(Tone.ink) } else { Text(offer.action) }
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
            Text([big ? T("paywall.renew") : offer.terms(now: CoreClock.now), reminderNote(offer), T("paywall.free")].compactMap { $0 }.joined(separator: " "))
                .font(big ? .subheadline : .footnote).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Eine Erinnerung wird nur versprochen, wenn sie sicher kommt; der Tag ist der, an dem sie geplant wird.
    private func reminderNote(_ offer: PlanLine) -> String? {
        guard offer.trialDays > 1, case .sure = promise else { return nil }
        return T("paywall.reminder", Reminders.trialReminderDay(trialDays: offer.trialDays))
    }

    private var restoreLink: some View { link(T("paywall.restore")) { restore() } }
    private var termsLink: some View { link(T("paywall.legal")) { openURL(core.config.legal.terms) } }
    private var privacyLink: some View { link(T("me.section.privacy")) { openURL(core.config.legal.privacy) } }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(big ? .body : .footnote.weight(.semibold)).foregroundStyle(Tone.ink)
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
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
            Button(T("common.close"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}

/// Beispiel: links die Tasche aus dem Laden, rechts das Kleid von zu Hause, dazwischen der Faden.
private struct ShopAndHome: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .topLeading) {
                    picture("teil-tasche").rimmedInDark().frame(width: 114, height: 156).offset(x: 0, y: 16)
                    picture("teil-kleid").frame(width: 85, height: 172).offset(x: Self.dressLeft(in: w), y: 0)
                    Twine(line: ThreadPath(line: Self.thread(in: w)), width: 3.4, ends: .both)
                }
            }
            // So klein, dass Preis, Knopf und Bedingungen ohne Rollen darunter passen.
            .frame(height: 184)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) { shop; home }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    shop.frame(maxWidth: .infinity, alignment: .leading)
                    home.frame(width: Self.homeWidth)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Spalte ganz rechts; Kleid und Beschriftung stehen beide in ihrer Mitte.
    private static let homeWidth: CGFloat = 133
    private static func dressLeft(in width: CGFloat) -> CGFloat { width - homeWidth / 2 - 42.5 }

    private var shop: some View { caption(T("paywall.shop"), T("paywall.shop.sub"), .leading) }
    private var home: some View { caption(T("paywall.home"), T("paywall.home.sub"), typeSize.isAccessibilitySize ? .leading : .center) }

    private func caption(_ title: String, _ sub: String, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 0) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
            Text(sub).font(.subheadline).foregroundStyle(Tone.muted)
        }
        .multilineTextAlignment(side == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func picture(_ name: String) -> some View {
        if let image = UIImage(named: name) { Image(uiImage: image).resizable().scaledToFit().accessibilityHidden(true) }
    }

    /// Aus der Tasche heraus, unten herum und in den Rock des Kleids hinein.
    private static func thread(in width: CGFloat) -> Path {
        var path = Path()
        let end = CGPoint(x: dressLeft(in: width) + 24, y: 120)
        path.move(to: CGPoint(x: 98, y: 146))
        path.addCurve(to: end, control1: CGPoint(x: 142, y: 192), control2: CGPoint(x: end.x - 60, y: 156))
        return path
    }
}
