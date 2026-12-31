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
        guard trialDays > 0 else { return T("paywall.terms.today", priceText) }
        let charge = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("paywall.terms.trial", charge.formatted(Date.FormatStyle.dateTime.day().month(.wide).gregorian), priceText)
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
                         amounts: plate.amounts, seaweed: plate.seaweed, motifs: plate.motifs(covered: covered), targets: targets, nutrient: nutrient, idea: swap.to, gain: swap.gain)
        }
        return build(caption: T("paywall.plate.example"), id: UUID(), photo: PlatePhotos.sample("demo-curry"),
                     amounts: NutrientAmounts(kcal: 720, protein: 24, iron: 6.5, calcium: 160, iodine: 5, b12: 0, omega3: 0.2),
                     motifs: Dictionary(uniqueKeysWithValues: covered.map { ($0, FieldMotif.supplement(for: $0)) }),
                     targets: targets, nutrient: .calcium, idea: T("paywall.idea"), gain: T("paywall.idea.gain"))
    }

    private static func build(caption: String, id: UUID, photo: UIImage?, amounts: NutrientAmounts, seaweed: Bool = false,
                              motifs: [Nutrient: FieldMotif], targets: NutrientTargets, nutrient: Nutrient, idea: String, gain: String) -> PaywallExample {
        let covered = Set(targets.supplements.map(\.covers))
        let day = DayCover(covered: covered, iodine: covered.contains(.iodine) ? targets.daily.iodine : 0)
        let insights = day.applied(to: NutrientInsight.make(total: amounts, items: [], portion: 1, extras: [], confidence: "high",
                                                            targets: targets, seaweed: seaweed))
        let fields = PlateFill.plate(id, insights: insights, covered: covered)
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
        let example = PaywallExample.make(plates: plates, targets: targetsStore.current, freeLeft: freeLeft)
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if isLarge || geo.size.height < 700 {
                compactPage(example)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) { page(example) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Gruen.margin)
                        .padding(.top, 2)
                        .padding(.bottom, 12)
                }
                .scrollBounceBehavior(.basedOnSize)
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
        picture(example, radius: 112).padding(.top, 12)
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

    /// Kleines iPhone (SE) und größte Schrift: Beide Abos und der Kaufknopf stehen fest, darüber rollt der Rest.
    private func compactPage(_ example: PaywallExample) -> some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                if isLarge { largeBlocks(example) } else { smallBlocks(example) }
            }
            VStack(alignment: .leading, spacing: 0) {
                plans
                if !offers.isEmpty { Rule() }
                if !isLarge { finePrint.padding(.top, 8) }
                buyButton.padding(.top, 8)
                if isLarge { renewalLine.padding(.top, 6) }
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, Gruen.margin)
            .padding(.bottom, 10)
        }
        // Beim Rollen läuft nichts unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Gruen.page, ignoresSafeAreaEdges: .top) }
    }

    /// Kleines iPhone: Der Teller ist kleiner, damit Titel, Nutzen und Bild ganz über den Preisen stehen.
    @ViewBuilder
    private func smallBlocks(_ example: PaywallExample) -> some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(T("paywall.headline"))
            closeButton
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.top, 2)
        promises.padding(.horizontal, Gruen.margin).padding(.top, 8)
        VStack(alignment: .leading, spacing: 10) {
            Text(example.caption).font(.subheadline).foregroundStyle(Gruen.mute).lineLimit(2)
            picture(example, radius: 78)
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.top, 8)
        HStack(spacing: 8) {
            restoreLink
            Spacer(minLength: 0)
            termsLink
            Spacer(minLength: 0)
            privacyLink
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.vertical, 8)
    }

    /// Größte Schrift: Titel und Bedingungen zuerst, das Bild darunter.
    @ViewBuilder
    private func largeBlocks(_ example: PaywallExample) -> some View {
        Group {
            HStack(alignment: .top, spacing: 12) {
                Text(T("paywall.headline")).font(.title2.weight(.semibold)).foregroundStyle(Gruen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                closeButton
            }
            .padding(.top, 2)
            if let offer = selected {
                fineText(offer.terms(now: AppClock.now)).padding(.top, 14)
                if let note = reminderNote(offer) { fineText(note).padding(.top, 6) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Gruen.margin)
        promises.padding(.horizontal, Gruen.margin).padding(.top, 20)
        SmallPrint(example.caption).padding(.horizontal, Gruen.margin).padding(.top, 24)
        plate(example, radius: 116).frame(maxWidth: .infinity).padding(.vertical, 18)
        idea(example).padding(.horizontal, Gruen.margin)
        VStack(alignment: .leading, spacing: 0) {
            restoreLink
            termsLink
            privacyLink
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    private var closeButton: some View {
        Button(action: onClose) { RoundSymbol(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier("paywall.close")
    }

    private func plate(_ example: PaywallExample, radius: CGFloat) -> PlateView {
        PlateView(radius: radius, fields: example.fields, motifs: example.motifs, whole: example.photo, plus: [example.nutrient],
                  plusRadius: 15, plusAt: 0.8, words: example.words)
    }

    /// Teller links, rechts die Idee; eine Linie verbindet sie mit dem Platz, den sie füllt.
    private func picture(_ example: PaywallExample, radius: CGFloat) -> some View {
        let drop: CGFloat = (radius * 0.518).rounded()
        let index = Nutrient.plateOrder.firstIndex(of: example.nutrient) ?? 0
        let plus = PlateWedge.place(PlateWedge.angle(index), radius * 0.84 * 0.8)
        return HStack(alignment: .top, spacing: 14) {
            plate(example, radius: radius)
            idea(example)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { ideaHeight = $0 }
                .padding(.top, drop)
            Spacer(minLength: 0)
        }
        .overlay(alignment: .topLeading) {
            // Nur bei den beiden Feldern unten rechts und unten läuft die Linie frei unter dem Text entlang.
            if example.nutrient == .calcium || example.nutrient == .iodine {
                IdeaLine(start: CGPoint(x: radius + plus.width + 17, y: radius + plus.height), endX: radius * 2 + 20, endY: drop + ideaHeight + 8)
                    .stroke(Gruen.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .accessibilityHidden(true)
            }
        }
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

    /// Größte Schrift: der volle Preis, darunter Name und Gratis-Tage in einer Zeile. So passen beide Abos und der Knopf auf jedes iPhone.
    private func largeRow(_ offer: PlanLine, isOn: Bool) -> some View {
        HStack(spacing: 12) {
            ring(isOn)
            VStack(alignment: .leading, spacing: 0) {
                Text(offer.priceText).font(.body.weight(.semibold))
                Text(largeDetail(offer)).font(.footnote).foregroundStyle(Gruen.mute)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
    }

    private func largeDetail(_ offer: PlanLine) -> String {
        let name = T(offer.isYearly ? "paywall.year" : "paywall.month")
        return offer.trialDays > 0 ? name + ", " + T("paywall.trial", offer.trialDays) : name
    }

    private func name(_ offer: PlanLine) -> some View {
        Text(T(offer.isYearly ? "paywall.year" : "paywall.month")).font(.body.weight(.semibold))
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

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(Gruen.ink)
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
            fineText([offer.terms(now: AppClock.now), reminderNote(offer)].compactMap { $0 }.joined(separator: " "))
        }
    }

    private func fineText(_ text: String) -> some View {
        Text(text)
            .font(isLarge ? .subheadline : .footnote)
            .foregroundStyle(Gruen.mute)
            .fixedSize(horizontal: false, vertical: true)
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

/// Linie vom Pluszeichen waagerecht nach rechts und hinauf zum Text.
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
