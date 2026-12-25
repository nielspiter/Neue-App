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
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        let day = charge.longDay
        return T("paywall.terms.trial", day, priceText)
    }
}

/// Bezahlseite: ein Beispiel-Fleck mit dem, was die App dazu sagt, beide Abos mit vollem Preis, was gratis bleibt, ein Knopf und die
/// erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct MurentoPaywall: View {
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

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }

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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge { largePage } else { page }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                RoundButton(symbol: "xmark", label: T("common.close"), action: onClose).accessibilityIdentifier("paywall.close")
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 6)
            .background(Style.paper)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .wandBackground()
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
        PageTitle(text: T("paywall.headline"))
        ExampleFinding().padding(.top, 6)
        plans.padding(.top, 16)
        free.padding(.top, 14)
    }

    /// Größte Schrift: Preise zuerst, das Bild darunter.
    @ViewBuilder
    private var largePage: some View {
        PageTitle(text: T("paywall.headline"))
        plans.padding(.top, 10)
        finePrint.padding(.top, 14)
        free.padding(.top, 20)
        ExampleFinding().padding(.top, 20)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    /// Der Knopf steht immer im Bild; bei normaler Schrift mit Abbuchung darüber und den drei Links darunter.
    @ViewBuilder
    private var bottom: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge { finePrint.padding(.bottom, 12) }
            buyButton
            if !isLarge {
                HStack(spacing: 8) {
                    restoreLink
                    Spacer(minLength: 0)
                    termsLink
                    Spacer(minLength: 0)
                    privacyLink
                }
                .padding(.top, 4)
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 10)
        .padding(.bottom, isLarge ? 10 : 0)
        .background(Style.paper)
    }

    /// Was ohne Abo gratis bleibt.
    private var free: some View {
        Text(T("paywall.freeNote"))
            .font(isLarge ? .body : .subheadline).foregroundStyle(Style.ink)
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
                    Text(CoreText.current("paywall.unavailable")).font(.body).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { Text(CoreText.current("common.retry")) }
                        .buttonStyle(.chalkOutline)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(.chalkOutline)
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
                        Text(priceLine(offer)).font(.body)
                        details(offer)
                    }
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if let trial = trialText(offer) { Text(trial).font(.subheadline).foregroundStyle(Style.mute) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(priceLine(offer)).font(.body)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.perMonth", perMonth)).font(.subheadline).foregroundStyle(Style.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Style.ink)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// „7 Tage gratis“ oder, wenn nur das andere Abo Gratis-Tage hat, „ohne Gratis-Tage“.
    private func trialText(_ offer: PlanLine) -> String? {
        if offer.trialDays > 0 { return T("paywall.trial", offer.trialDays) }
        return offers.contains { $0.trialDays > 0 } ? T("paywall.noTrial") : nil
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        Group {
            if let perMonth = offer.perMonth { Text(T("paywall.perMonth", perMonth)) }
            if let trial = trialText(offer) { Text(trial) }
        }
        .font(.subheadline)
        .foregroundStyle(Style.mute)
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
            .strokeBorder(isOn ? Style.ink : Style.mute, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Style.mute)
                } else {
                    Text(offer.trialDays > 0 ? String(format: CoreText.current("paywall.cta.trial"), offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.chalkPrimary)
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
                .foregroundStyle(Style.mute)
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
                .foregroundStyle(Style.ink)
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

/// Der Beispiel-Fleck mit dem, was ein Befund sagt: was es sein könnte, wie groß, wie dringend. Deutlich als Beispiel beschriftet.
private struct ExampleFinding: View {
    private static let width: CGFloat = 262
    private static let inset: CGFloat = 76

    /// Ort eines Punkts des Fotos (0 bis 1) im Ausschnitt.
    private func place(_ x: CGFloat, _ y: CGFloat, _ outline: Outline, _ scale: CGFloat) -> CGPoint {
        CGPoint(x: Self.inset + KringelCutout.pad + (x - outline.bounds.minX) * CGFloat(outline.aspect) * scale,
                y: KringelCutout.pad + (y - outline.bounds.minY) * scale)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("paywall.sample")).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            if let outline = DemoOutline.corner.last {
                let scale = KringelCutout.scale(for: [outline], maxWidth: Self.width, maxHeight: 150)
                let size = KringelCutout.size(outline, scale: scale)
                let head = place(0.462, 0.346, outline, scale), left = place(0.423, 0.663, outline, scale), right = place(0.631, 0.556, outline, scale)
                VStack(alignment: .leading, spacing: 0) {
                    label(T("result.head.mold"), bold: true)
                    KringelCutout(image: DemoPhoto.image("demo-ecke-3"), outline: outline, scale: scale, lineWidth: 3.4)
                        .padding(.leading, Self.inset)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(alignment: .topLeading) {
                            Path { path in
                                path.move(to: head); path.addLine(to: CGPoint(x: head.x, y: 0))
                                path.move(to: left); path.addLine(to: CGPoint(x: left.x, y: size.height + 14))
                                path.move(to: right); path.addLine(to: CGPoint(x: right.x, y: size.height + 14))
                            }
                            .stroke(Style.ink, lineWidth: 1.2)
                            Path { path in
                                for point in [head, left, right] {
                                    path.addEllipse(in: CGRect(x: point.x - 2.6, y: point.y - 2.6, width: 5.2, height: 5.2))
                                }
                            }
                            .fill(Style.ink)
                        }
                    HStack(alignment: .top, spacing: 10) {
                        label(AreaText.sizeWord(ScreenshotSupport.cornerAreas[2]), bold: false).frame(width: 156, alignment: .leading)
                        label(Urgency.actSoon.title, bold: false).frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.top, 16)
                }
                .frame(maxWidth: 320)
            }
        }
        // Die Wörter am Bild sind nur Beispiele und bleiben klein; Preise und Bedingungen wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
    }

    private func label(_ text: String, bold: Bool) -> some View {
        Text(text).font(.subheadline.weight(bold ? .semibold : .regular)).foregroundStyle(Style.ink)
            .lineLimit(1).minimumScaleFactor(0.75)
    }
}
