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

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        let renews = T(isYearly ? "paywall.renews.year" : "paywall.renews.month")
        guard trialDays > 0 else { return T("paywall.terms.today", price) + " " + renews }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(.dateTime.day().month(.wide).year()), price) + " " + renews
    }
}

/// Bezahlseite: eine Zutat, die heute weg muss (nur dort ist es rot), über dem Rezept, das es rettet; beide Abos mit vollem Preis, ein Knopf und die erste
/// Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct RestlosPaywall: View {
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR")) }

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
            list.append(PlanLine(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                 perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanLine(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                 trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: PlanLine? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        Group {
            if isLarge {
                // Nur das Fenster wird gemessen, nie der Inhalt.
                GeometryReader { raum in page(fenster: raum.size.height) }
            } else {
                page(fenster: 0)
            }
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) { if isLarge { largeBar } }
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .purchaseNotice($notice)
    }

    /// Größte Stufe: Überschrift und Nutzen füllen das erste Bild ganz, damit über der festen Leiste keine halbe Zeile steht.
    private func firstScreen(_ fenster: CGFloat) -> CGFloat { typeSize >= .accessibility3 ? fenster : 0 }

    private func page(fenster: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge {
                    VStack(alignment: .leading, spacing: 0) {
                        scene
                        promises.padding(.horizontal, Kante.rand).padding(.top, 12)
                    }
                    .frame(minHeight: firstScreen(fenster), alignment: .top)
                } else {
                    scene
                }
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        plans.padding(.top, 20)
                        finePrint.padding(.top, 14)
                        VStack(alignment: .leading, spacing: 0) {
                            restoreLink
                            termsLink
                            privacyLink
                        }
                        .padding(.top, 12)
                    } else {
                        promises.padding(.top, 22)
                        plans.padding(.top, 14)
                        buyButton.padding(.top, 14)
                        finePrint.padding(.top, 12)
                        HStack(spacing: 8) {
                            restoreLink
                            Spacer(minLength: 0)
                            termsLink
                            Spacer(minLength: 0)
                            privacyLink
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal, Kante.rand)
            }
            .padding(.bottom, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: Bild

    private var closeButton: some View {
        RunderKnopf(symbol: "xmark", label: T("common.close"), action: onClose)
            .accessibilityIdentifier("paywall.close")
    }

    /// Größte Schrift: Preis und Knopf stehen fest unten, damit beides im ersten Bild ist.
    @ViewBuilder
    private var largeBar: some View {
        if let selected {
            VStack(alignment: .leading, spacing: 8) {
                Text(selected.priceText).font(.body.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.6)
                buyButton
            }
            .padding(.horizontal, Kante.rand)
            .padding(.vertical, 12)
            .background(Kante.grund)
            .weicherRand(true)
            .overlay(alignment: .top) { Linie() }
        }
    }

    @ViewBuilder
    private var scene: some View {
        if isLarge {
            // Ohne das Beispielbild: Nutzen, Preis und Knopf brauchen den Platz.
            HStack(alignment: .top, spacing: 0) {
                Titel(text: T("paywall.headline"), size: 28)
                Spacer(minLength: 8)
                closeButton
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 8)
        } else {
            exampleScene
        }
    }

    private var exampleScene: some View {
        let rot = Kante.rotBreite(gross: false)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                Titel(text: T("paywall.headline"), size: 30)
                Spacer(minLength: 8)
                closeButton
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 8)
            // Das Bild ist nur ein Beispiel und wächst nicht mit; Preise und Bedingungen wachsen voll mit.
            VStack(alignment: .leading, spacing: 0) {
                exampleItem(rot).padding(.top, 8)
                HStack(spacing: 12) {
                    Text(T("paywall.example.dish")).fontWeight(.semibold)
                    Spacer(minLength: 0)
                    Text(T("recipe.minutes", 20))
                }
                .font(.system(size: 18))
                .foregroundStyle(Kante.grund)
                .padding(.horizontal, Kante.rand)
                .frame(minHeight: 48)
                .background(Kante.tinte)
            }
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Die fällige Zutat, wie sie im Kühlschrank steht: Name, Brett, „heute“ im Rot.
    private func exampleItem(_ rot: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            KippWort(name: T("paywall.example.word"), groesse: 38, kante: rot, hoechsterUeberstand: 88)
                .padding(.top, 16)
            Brett().padding(.trailing, rot)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(T("demo.example")).foregroundStyle(Kante.grau).padding(.leading, Kante.rand)
                Spacer(minLength: 0)
                Text(T("days.today")).fontWeight(.semibold).foregroundStyle(Color.white).frame(width: rot)
            }
            .font(.system(size: 15))
            .padding(.top, 15)
            .padding(.bottom, 7)
        }
        .background(alignment: .trailing) { Kante.rot.frame(width: rot).accessibilityHidden(true) }
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt.
    private var promises: some View {
        let platz = Kante.breite - 2 * Kante.rand
        let gratis = T("paywall.free", core.gate.freeScans)
        return VStack(alignment: .leading, spacing: 8) {
            if isLarge {
                GanzeWoerter(text: T("paywall.b.scans"), stil: .body, schrift: .body, platz: platz)
                GanzeWoerter(text: gratis, stil: .footnote, schrift: .footnote, platz: platz).foregroundStyle(Kante.grau)
            } else {
                Text(T("paywall.b.scans")).font(.title3)
                Text(gratis).font(.subheadline).foregroundStyle(Kante.grau)
            }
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
                    Text(CoreText.current("paywall.unavailable")).fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(KantenKnopf(hell: true))
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Linie()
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
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                Circle()
                    .strokeBorder(isOn ? Kante.tinte : Kante.grau, lineWidth: isOn ? 8 : 1.8)
                    .frame(width: 26, height: 26)
                    .padding(.top, isLarge ? 10 : 0)
                    .accessibilityHidden(true)
                if isLarge {
                    VStack(alignment: .leading, spacing: 2) {
                        name(offer)
                        Text(offer.priceText).fontWeight(.semibold)
                        if let perMonth = offer.perMonth { small(T("paywall.inMonth", perMonth)) }
                        small(trialText(offer))
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        small(trialText(offer))
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(offer.priceText).font(.title3.weight(.semibold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                        if let perMonth = offer.perMonth { small(T("paywall.inMonth", perMonth)) }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).fontWeight(.semibold)
    }

    private func small(_ text: String) -> some View { Text(text).font(.subheadline).foregroundStyle(Kante.grau) }

    private func trialText(_ offer: PlanLine) -> String {
        offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.noTrial")
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView()
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(KantenKnopf())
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
                .foregroundStyle(Kante.grau)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem sie wirklich geplant wird.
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
                .font(isLarge ? .body : .caption)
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
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }
}
