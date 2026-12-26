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

    /// „7 Tage gratis, danach 29,99 € pro Jahr“; ohne Gratis-Tage nur der Preis.
    var offerText: String { trialDays > 0 ? T("paywall.trialThen", trialDays, priceText) : priceText }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(.dateTime.day().month(.wide)), priceText)
    }
}

/// Der Teller auf der Bezahlseite: der letzte eigene mit einer Idee, sonst ein gekennzeichnetes Beispiel.
struct PaywallExample {
    let caption: String
    let photo: UIImage?
    let fields: [Nutrient: PlateField]
    let motifs: [Nutrient: FieldMotif]
    let words: [Nutrient: String]
    let nutrient: Nutrient
    let idea: String
    let gain: String

    @MainActor
    static func make(plates: [Plate], targets: NutrientTargets, freeLeft: Int) -> PaywallExample {
        let covered = Set(targets.supplements.map(\.covers))
        for plate in plates.sorted(by: { $0.date > $1.date }) where plate.source == "photo" {
            guard let photo = PlatePhotos.image(plate),
                  let swap = plate.swaps.first(where: { $0.nutrientValue != nil }), let nutrient = swap.nutrientValue else { continue }
            return build(caption: T(freeLeft == 0 ? "paywall.plate.lastFree" : "paywall.plate.last", plate.name), id: plate.id, photo: photo,
                         amounts: plate.amounts, motifs: plate.motifs(covered: covered), targets: targets, nutrient: nutrient, idea: swap.to, gain: swap.gain)
        }
        return build(caption: T("paywall.plate.example"), id: UUID(), photo: PlatePhotos.sample("demo-curry"),
                     amounts: NutrientAmounts(kcal: 720, protein: 24, iron: 6.5, calcium: 160, iodine: 5, b12: 0, omega3: 0.2),
                     motifs: Dictionary(uniqueKeysWithValues: covered.map { ($0, FieldMotif.picture(.supplement)) }),
                     targets: targets, nutrient: .calcium, idea: T("paywall.idea"), gain: T("paywall.idea.gain"))
    }

    private static func build(caption: String, id: UUID, photo: UIImage?, amounts: NutrientAmounts,
                              motifs: [Nutrient: FieldMotif], targets: NutrientTargets, nutrient: Nutrient, idea: String, gain: String) -> PaywallExample {
        let insights = NutrientInsight.make(total: amounts, items: [], portion: 1, extras: [], confidence: "high", targets: targets)
        let fields = PlateFill.plate(id, insights: insights, covered: Set(targets.supplements.map(\.covers)))
        return PaywallExample(
            caption: caption, photo: photo,
            fields: fields,
            motifs: motifs,
            words: fields.mapValues(\.word),
            nutrient: nutrient, idea: idea, gain: gain
        )
    }
}

/// Bezahlseite: der Teller, eine Idee, die genau auf den leeren Platz zeigt, was gratis bleibt, beide Abos mit vollem Preis, ein
/// Knopf und die erste Abbuchung mit Tag und Betrag. Ohne Antwort von Apple steht kein Preis da.
struct PlatePaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?
    @State private var ideaHeight: CGFloat = 98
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

    private var freeLeft: Int {
        #if DEBUG
        if isSample, UserDefaults.standard.string(forKey: "seedStand") == "frei" { return 0 }
        #endif
        return core.gate.freeScansLeft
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
        let example = PaywallExample.make(plates: plates, targets: targetsStore.current, freeLeft: freeLeft)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge { largePage(example) } else { page(example) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 2)
            .padding(.bottom, isLarge ? Gruen.tail : 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Größte Schrift: Der Kaufknopf bleibt unten stehen, statt unter den Preisen aus dem Bild zu rollen.
            if isLarge, let offer = selected {
                BottomBar {
                    VStack(spacing: 10) {
                        offerLine(offer)
                        buyButton
                    }
                }
            }
        }
        .background(Gruen.page.ignoresSafeArea())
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
    private func page(_ example: PaywallExample) -> some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(T("paywall.headline"))
            closeButton
        }
        Text(example.caption).font(.subheadline).foregroundStyle(Gruen.mute).lineLimit(2).padding(.top, 8)
        picture(example).padding(.top, 12)
        promises.padding(.top, 16)
        plans.padding(.top, 8)
        finePrint.padding(.top, 8)
        buyButton.padding(.top, 12)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.top, 4)
    }

    /// Größte Schrift: Preise und Bedingungen zuerst, das Bild darunter; der Kaufknopf steht fest am unteren Rand.
    @ViewBuilder
    private func largePage(_ example: PaywallExample) -> some View {
        closeButton.frame(maxWidth: .infinity, alignment: .trailing)
        Text(T("paywall.headline")).font(.title2.weight(.semibold)).foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 8)
        plans.padding(.top, 6)
        finePrint.padding(.top, 14)
        promises.padding(.top, 20)
        SmallPrint(example.caption).padding(.top, 24)
        plate(example, radius: 116).frame(maxWidth: .infinity).padding(.vertical, 18)
        idea(example)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.top, 12)
    }

    /// Gratis-Tage und Preis stehen immer beim Kaufknopf. Etwas kleiner als der Text der Seite, der dasselbe in voller Größe nennt.
    private func offerLine(_ offer: PlanLine) -> some View {
        Text(offer.offerText)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Gruen.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityIdentifier("paywall.offer")
    }

    private var closeButton: some View {
        Button(action: onClose) { RoundSymbol(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier("paywall.close")
    }

    private func plate(_ example: PaywallExample, radius: CGFloat) -> PlateView {
        PlateView(radius: radius, fields: example.fields, motifs: example.motifs, whole: example.photo, outlined: [example.nutrient],
                  words: example.words)
    }

    /// Teller links, rechts die Idee; eine Linie verbindet sie mit dem Platz, den sie füllt.
    private func picture(_ example: PaywallExample) -> some View {
        let radius: CGFloat = 112
        let start = Self.lineStart(example.nutrient, radius: radius)
        return HStack(alignment: .top, spacing: 14) {
            plate(example, radius: radius)
            idea(example)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { ideaHeight = $0 }
                .padding(.top, 58)
            Spacer(minLength: 0)
        }
        .overlay(alignment: .topLeading) {
            // Nur bei den beiden Feldern unten rechts und unten läuft die Linie frei unter dem Text entlang.
            if example.nutrient == .calcium || example.nutrient == .iodine {
                IdeaLine(start: start, endX: radius * 2 + 20, endY: 58 + ideaHeight + 8)
                    .stroke(Gruen.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .accessibilityHidden(true)
            }
        }
    }

    /// Die Linie beginnt am Rand des umrandeten Felds. Bei Calcium verlässt sie es ganz unten, unter dem Jod-Feld hindurch.
    private static func lineStart(_ nutrient: Nutrient, radius: CGFloat) -> CGPoint {
        let well = radius * 0.84
        if nutrient == .calcium {
            let down = well * 0.94
            let side = (well * well - down * down).squareRoot()
            return CGPoint(x: radius + side, y: radius + down)
        }
        let index = Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0
        let edge = PlateWedge.place(PlateWedge.angle(index), well)
        return CGPoint(x: radius + edge.width, y: radius + edge.height)
    }

    private func idea(_ example: PaywallExample) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(example.idea).font(.body.weight(.semibold)).foregroundStyle(Gruen.ink).lineLimit(isLarge ? nil : 4)
            Text(example.gain).font(.footnote).foregroundStyle(Gruen.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Was das Abo bringt und was ohne Abo gratis bleibt.
    private var promises: some View {
        Text(T("paywall.sub"))
            .font(isLarge ? .body : .subheadline)
            .foregroundStyle(Gruen.ink)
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
                    Text(CoreText.current("paywall.unavailable")).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true)
                    Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(PillButtonStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .buttonStyle(PillButtonStyle())
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Rule()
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
            HStack(spacing: 12) {
                if isLarge {
                    largeRow(offer, isOn: isOn)
                    Spacer(minLength: 0)
                } else {
                    ring(isOn)
                    VStack(alignment: .leading, spacing: 1) {
                        name(offer)
                        if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)).font(.footnote).foregroundStyle(Gruen.mute) }
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(offer.priceText).font(.body.weight(.semibold))
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.monthly", perMonth)).font(.footnote).foregroundStyle(Gruen.mute)
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Gruen.ink)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Größte Schrift: Der Ring steht mittig neben dem Namen, Preis und Gratis-Tage darunter auf derselben Kante.
    private func largeRow(_ offer: PlanLine, isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 12) {
                ring(isOn)
                name(offer)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(offer.priceText).font(.body.weight(.semibold))
                details(offer)
            }
            .padding(.leading, 36)
        }
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
    }

    @ViewBuilder
    private func details(_ offer: PlanLine) -> some View {
        Group {
            if let perMonth = offer.perMonth { Text(T("paywall.monthly", perMonth)) }
            if offer.trialDays > 0 { Text(T("paywall.trial", offer.trialDays)) }
        }
        .font(.subheadline)
        .foregroundStyle(Gruen.mute)
    }

    private func ring(_ isOn: Bool) -> some View {
        Circle()
            .strokeBorder(isOn ? Gruen.ink : Gruen.quiet, lineWidth: isOn ? 7.5 : 1.8)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Gruen.onInk)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                }
            }
            .buttonStyle(PlateButtonStyle())
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder
    private var finePrint: some View {
        if let offer = selected {
            Text([offer.terms(now: AppClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
                .font(isLarge ? .subheadline : .footnote)
                .foregroundStyle(Gruen.mute)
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
                .font(isLarge ? .body : .caption)
                .foregroundStyle(Gruen.ink)
                .lineLimit(isLarge ? nil : 1)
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

/// Linie vom Rand des Felds waagerecht nach rechts und hinauf zum Text.
private struct IdeaLine: Shape {
    let start: CGPoint
    let endX: CGFloat
    let endY: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: start)
        path.addLine(to: CGPoint(x: endX, y: start.y))
        if start.y > endY { path.addLine(to: CGPoint(x: endX, y: endY)) }
        return path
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
