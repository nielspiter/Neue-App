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

    var priceText: String { T(isYearly ? "paywall.perYear" : "paywall.perMonth", price) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        let charge = trialDays > 0
            ? T("paywall.first", DayText.long(TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now), price)
            : T("paywall.first.today", price)
        return charge + " " + T(isYearly ? "paywall.renews.year" : "paywall.renews.month")
    }
}

/// Bezahlseite: Vorher und Nachher, beide Abos mit vollem Preis, was gratis bleibt, ein Knopf und die erste Abbuchung mit Tag
/// und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct LeichtPaywall: View {
    let onClose: () -> Void
    /// Das eine Angebot nach dem ersten Plan: mit sichtbarem „Jetzt nicht“.
    var isEarly = false
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Space.finishedAt, order: .reverse) private var spaces: [Space]
    @Query private var sessions: [FocusSession]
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
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if isLarge || geo.size.height < 700 { compactPage } else { page }
        }
        .leichtPage()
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

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(size: 36, tallest: 40)
                photos().padding(.top, 14)
                promiseText.padding(.top, 12).padding(.horizontal, Style.gutter)
                plans.padding(.top, 8).padding(.horizontal, Style.gutter)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
    }

    /// Beide Abos und der Kaufknopf stehen fest, darüber rollt der Rest. In größter Schrift stehen die Bedingungen vor dem Bild.
    private var compactPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                header(size: 26, tallest: 34)
                // Ohne Preise von Apple gibt es nichts festzuhalten: Meldung und „Erneut versuchen“ rollen mit.
                if offers.isEmpty { plans.padding(.top, 14).padding(.horizontal, Style.gutter) }
                if isLarge {
                    chargeText.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 12).padding(.horizontal, Style.gutter)
                    reminderText.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 8).padding(.horizontal, Style.gutter)
                    promiseText.padding(.top, 20).padding(.horizontal, Style.gutter)
                    photos().padding(.top, 24)
                    VStack(alignment: .leading, spacing: 0) {
                        restoreLink
                        termsLink
                        privacyLink
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 12)
                } else {
                    photos(height: isEarly ? 100 : 128).padding(.top, 12)
                    promiseText.padding(.top, 10).padding(.horizontal, Style.gutter)
                    reminderText.padding(.top, 6).padding(.horizontal, Style.gutter)
                    links.padding(.horizontal, Style.gutter)
                }
            }
            if !offers.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Hairline()
                    plans
                    if !isLarge { chargeText.padding(.top, 4) }
                    buyButton.padding(.top, 10)
                    if isLarge { renewalLine.padding(.top, 6) }
                    notNowButton
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, isEarly ? 2 : 10)
            }
        }
    }

    private func header(size: CGFloat, tallest: CGFloat) -> some View {
        PageHeader(title: T("paywall.headline"), size: size, tallest: tallest) {
            RoundButton(symbol: "xmark", label: T("common.close"), action: onClose).accessibilityIdentifier("paywall.close")
        }
    }

    // MARK: Vorher und Nachher

    /// Der letzte fertige Raum mit beiden Fotos; ohne ihn zeigt die Seite das mitgelieferte Beispiel.
    private var ownRoom: Space? { spaces.first { $0.isFinished && $0.beforePhoto != nil && $0.afterPhoto != nil } }

    /// Ohne `height` fast quadratische Hälften, sonst flachere.
    private func photos(height: CGFloat? = nil) -> some View {
        let room = ownRoom
        let before = room.flatMap { PhotoStore.image($0.beforePhoto) } ?? Demo.image(.drawerBefore)
        let after = room.flatMap { PhotoStore.image($0.afterPhoto) } ?? Demo.image(.drawerAfter)
        let isExample = room == nil || Demo.isDrawer(room?.beforePhoto)
        return HStack(spacing: 2) {
            half(before, height: height).overlay(alignment: .bottomLeading) { PhotoTag(text: T("compare.before")).padding(12) }
            half(after, height: height).overlay(alignment: .bottomTrailing) { PhotoTag(text: T("compare.after")).padding(12) }
        }
        .exampleTag(isExample)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isExample ? T("example") + ": " + caption : caption)
    }

    @ViewBuilder
    private func half(_ image: UIImage?, height: CGFloat?) -> some View {
        if let height {
            filled(Color.clear.frame(height: height), image)
        } else {
            filled(Color.clear.aspectRatio(195.0 / 200.0, contentMode: .fit), image)
        }
    }

    private func filled<Frame: View>(_ frame: Frame, _ image: UIImage?) -> some View {
        frame
            .frame(maxWidth: .infinity)
            .overlay { if let image { Image(uiImage: image).resizable().scaledToFill() } }
            .clipped()
    }

    private var caption: String {
        guard let room = ownRoom else { return T("paywall.example") }
        let minutes = sessions.filter { $0.spaceName == room.name }.reduce(0) { $0 + $1.minutes }
        return minutes > 0 ? "\(room.name), \(minutes == 1 ? T("minutes.one") : T("minutes.many", minutes))" : room.name
    }

    private var promiseText: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Beim Beispiel sagen es die Schilder im Bild; der eigene Raum wird genannt.
            if ownRoom != nil { Text(caption).font(.body.weight(.semibold)).foregroundStyle(Style.ink) }
            Text(T("paywall.sub") + " " + freeLeft + " " + T("paywall.stays")).font(isLarge ? .body : .subheadline).foregroundStyle(Style.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var freeLeft: String {
        switch core.gate.freeScansLeft {
        case 0: return T("paywall.free.none")
        case 1: return T("paywall.free.one")
        default: return T("paywall.free.many", core.gate.freeScansLeft)
        }
    }

    /// Der Knopf steht fest im Bild, mit Abbuchung darüber und den drei Links darunter.
    private var bottom: some View {
        VStack(alignment: .leading, spacing: 0) {
            finePrint.padding(.bottom, 12)
            buyButton
            notNowButton
            links.padding(.top, 4)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 10)
        .background(Style.page)
    }

    private var links: some View {
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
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
                        .buttonStyle(.soft)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { Text(CoreText.current("paywall.devUnlock")) }
                            .buttonStyle(.soft)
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

    /// Ein Abo als Zeile: Ring, Name, rechts der volle Preis; bei großer Schrift Preis und Name untereinander.
    private func row(_ offer: PlanLine) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 12) {
                ring(isOn)
                if isLarge {
                    // Der volle Preis, darunter Name und Gratis-Tage: So passen beide Abos und der Knopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(priceLine(offer)).font(.body)
                        Text(largeDetail(offer)).font(.footnote).foregroundStyle(Style.mute)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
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
                            Text(T("paywall.inMonth", perMonth)).font(.subheadline).foregroundStyle(Style.mute)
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

    /// Größte Schrift: Name und Gratis-Tage in einer Zeile.
    private func largeDetail(_ offer: PlanLine) -> String {
        let name: String = T(offer.isYearly ? "paywall.year" : "paywall.month")
        guard let trial = trialText(offer) else { return name }
        return name + ", " + trial
    }

    /// „26,99 € pro Jahr“, der Betrag halbfett.
    private func priceLine(_ offer: PlanLine) -> AttributedString {
        var line = AttributedString(offer.priceText)
        let bold: Font = .body.weight(.semibold).monospacedDigit()
        if let range = line.range(of: offer.price) { line[range].font = bold }
        return line
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Style.ink : Style.ring, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Style.onYellow)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.yellow)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    @ViewBuilder
    private var notNowButton: some View {
        if isEarly {
            Button(action: onClose) {
                Text(T("paywall.notNow"))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("paywall.notNow")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Style.ink)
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
            small([offer.terms(now: CoreClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
        }
    }

    /// Nur Abbuchung, Verlängerung und Kündigung; die Erinnerung steht dann für sich.
    @ViewBuilder
    private var chargeText: some View {
        if let offer = selected { small(offer.terms(now: CoreClock.now)) }
    }

    @ViewBuilder
    private var reminderText: some View {
        if let offer = selected, let note = reminderNote(offer) { small(note) }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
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
    private var termsLink: some View { link(T("paywall.terms.short")) { openURL(core.config.legal.terms) } }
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

/// Das Angebot nach dem ersten Plan kommt genau einmal. Ohne Preise von Apple oder mit Zugang kommt es nicht.
enum FirstOffer {
    static let key = "leichtraum.firstOfferShown"

    /// `true` = jetzt zeigen; der Aufruf merkt sich das sofort.
    static func claim(hasAccess: Bool, hasProducts: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard !hasAccess, hasProducts, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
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

