import SwiftUI
import StoreKit
import PhotoCore

/// Ein Abo, so wie es auf der Bezahlseite steht: Preis von Apple, nur bei automatischen Bildschirmfotos ein Beispielpreis.
struct Tarif: Identifiable {
    let id: String
    let title: String
    /// Betrag, den Apple abbucht.
    let price: String
    let period: String
    let trialDays: Int
    /// Jahrespreis durch zwölf in der Schreibweise des Shops; nur gesetzt, wenn er unter dem Monatspreis liegt.
    var perMonth: String?
    let product: Product?

    /// Jahresabo zuerst (vorausgewählt), dann Monatsabo. Leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [Tarif] {
        if showsSamples(purchases) { return samples(purchases.config) }
        var list: [Tarif] = []
        if let p = purchases.yearly {
            let cheaper = purchases.monthly.map { p.price / 12 < $0.price } ?? false
            list.append(Tarif(id: p.id, title: T("pay.year"), price: p.displayPrice, period: T("pay.period.year"), trialDays: purchases.trialDays(for: p),
                              perMonth: cheaper ? (p.price / 12).formatted(p.priceFormatStyle) : nil, product: p))
        }
        if let p = purchases.monthly {
            list.append(Tarif(id: p.id, title: T("pay.month"), price: p.displayPrice, period: T("pay.period.month"),
                              trialDays: purchases.trialDays(for: p), product: p))
        }
        return list
    }

    static func samples(_ config: SubscriptionConfig) -> [Tarif] {
        func money(_ value: Double) -> String { Decimal(value).cents.money("EUR") }
        return [
            Tarif(id: config.yearlyID, title: T("pay.year"), price: money(config.sampleYearlyPrice), period: T("pay.period.year"),
                  trialDays: config.trialDays, perMonth: money(config.sampleYearlyPrice / 12), product: nil),
            Tarif(id: config.monthlyID ?? "month", title: T("pay.month"), price: money(config.sampleMonthlyPrice), period: T("pay.period.month"),
                  trialDays: 0, product: nil)
        ]
    }

    /// Beispielpreise nur im Debug-Bau und nur für Bildschirmfotos, nie in der App aus dem App Store.
    @MainActor
    static func showsSamples(_ purchases: Purchases) -> Bool {
        #if DEBUG
        guard UserDefaults.standard.object(forKey: "shotStage") != nil else { return false }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    /// Tag der ersten Abbuchung.
    func firstCharge(from today: Date = MRClock.now) -> Date {
        Calendar.app.date(byAdding: .day, value: trialDays, to: today) ?? today
    }

    /// Tag des Gratis-Tests, an dem die Erinnerung kommt: früh genug, um noch zu kündigen. Ohne Test keiner.
    /// Der Satz auf der Seite und die geplante Mitteilung nehmen beide diesen Wert.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    func reminder(from today: Date = MRClock.now) -> Date? {
        reminderDay.flatMap { Calendar.app.date(byAdding: .day, value: $0, to: today) }
    }

    /// Tag der ersten Abbuchung, Preis und Zeitraum; ohne Gratis-Test nur Preis und Zeitraum.
    func charge(from today: Date = MRClock.now) -> String {
        trialDays > 0 ? T("pay.line.trial", firstCharge(from: today).dayShortYear, price, period) : T("pay.line", price, period)
    }

    /// Steht direkt am Knopf: erste Abbuchung, Preis, Zeitraum, Verlängerung und Kündigung.
    func terms(from today: Date = MRClock.now) -> String { charge(from: today) + " " + T("pay.renews") }

    /// Größte Schrift, fest am Knopf: Tag, Preis, Zeitraum und Verlängerung; die Kündigungsfrist rollt darüber.
    func chargeRenewing(from today: Date = MRClock.now) -> String { charge(from: today) + " " + T("pay.renews.short") }

    var button: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T("pay.cta.start") }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func notification(from today: Date = MRClock.now) -> String {
        T("pay.notification", firstCharge(from: today).dayShort, T("profile.title"), T("premium.manage"))
    }
}

/// Eigene Bezahlseite: Preis, erste Abbuchung und Verlängerung am Knopf, alles Weitere rollt mit. Der große Preis ist
/// der Abbuchungsbetrag, Schließen ist immer da, kein Wochenabo, kein zweites Angebot.
struct Bezahlseite: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var message: Message?
    @State private var promise: Reminders.Promise = .ifAllowed

    private struct Message {
        let title: String
        let text: String
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    init(onClose: @escaping () -> Void) {
        self.onClose = onClose
        #if DEBUG
        // Bildschirmfotos: Monatsabo gewählt.
        if UserDefaults.standard.bool(forKey: "shotMonthly") { _selected = State(initialValue: AppRecipe.config.subscriptions.monthlyID) }
        #endif
    }

    var body: some View {
        let list = Tarif.all(core.purchases)
        let choice = list.first { $0.id == selected } ?? list.first
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head.padding(.horizontal, MRGrid.margin)
                    if !large { RampSketch().frame(height: MRGrid.isSmall ? 84 : 140).padding(.top, 16) }
                    Group { if large { largeContent(list, choice) } else { content(list, choice) } }
                        .padding(.horizontal, MRGrid.margin)
                }
                .padding(.top, MRGrid.top)
                .padding(.bottom, 16)
            }
            footer(choice)
        }
        .mrScreen()
        .task { await core.purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(message?.title ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(message?.text ?? "")
        }
    }

    private var head: some View {
        MRHead {
            MRTitle(core.paywall.headline, icons: 1)
        } icons: {
            MRHeadButton(glyph: .close, label: T("common.close"), id: "closePaywall", action: onClose)
        }
    }

    private func content(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            comparison.padding(.top, 16)
            tariffs(list, choice: choice).padding(.top, 8)
            reminder(choice).padding(.top, 12)
            free
            links
        }
    }

    /// Größte Schrift: zuerst beide Preise, dann in zwei kurzen Zeilen, was man kauft, darunter Verlängerung und Kündigung; Tag und Betrag der ersten Abbuchung
    /// und die Verlängerung stehen fest am Knopf.
    private func largeContent(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            tariffs(list, choice: choice).padding(.top, 12)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("paywall.b.pots")).mr(.link).mrWrap()
                Text(T("paywall.b.receipts.short", AppRecipe.premiumReceiptsPerMonth)).mr(.link).mrWrap()
            }
            .foregroundStyle(MR.ink)
            .padding(.top, 16)
            if choice != nil { small(T("pay.renews")).padding(.top, 12) }
            reminder(choice).padding(.top, 12)
            small(T("pay.freeLimits", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth)).padding(.top, 24)
            free
            links
        }
    }

    @ViewBuilder
    private var free: some View {
        if let free = core.paywall.freeNote { small(free).padding(.top, 8) }
    }

    @ViewBuilder
    private func reminder(_ choice: Tarif?) -> some View {
        if let day = choice?.reminderDay, promise != .none {
            // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
            small(T(promise == .sure ? "pay.reminder" : "pay.reminder.ask", day))
        }
    }

    private func small(_ text: String) -> some View {
        Text(text.mrTied).mr(.note).foregroundStyle(MR.sub).mrWrap()
    }

    // MARK: Gratis gegen Premium

    private var comparison: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(core.paywall.benefits) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(benefit.text).mr(.text).foregroundStyle(MR.ink).mrWrap().frame(maxWidth: .infinity, alignment: .leading)
                    if let free = benefit.freeValue { Text(T("pay.freeValue", free)).mr(.note).foregroundStyle(MR.sub).lineLimit(1).fixedSize() }
                }
                .padding(.vertical, 5)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Tarife

    @ViewBuilder
    private func tariffs(_ list: [Tarif], choice: Tarif?) -> some View {
        if list.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).mr(.text).foregroundStyle(MR.sub).mrWrap()
                    Button { Task { await core.purchases.reloadProducts() } } label: { MRLink(T("pay.retry")) }.buttonStyle(.plain)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { MRLink(T("pay.dev")) }.buttonStyle(.plain)
                    }
                } else {
                    ProgressView().tint(MR.ac)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 144, alignment: .leading)
        } else {
            VStack(spacing: 8) {
                ForEach(list) { tarif in
                    let on = tarif.id == choice?.id
                    Button { selected = tarif.id } label: { TarifRow(tarif: tarif, isOn: on) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    private var links: some View {
        FlowLayout(spacing: 20) {
            Button { Task { await restore() } } label: { MRLink(T("pay.restore"), type: .note) }.disabled(isRestoring)
            Button { openURL(core.config.legal.terms) } label: { MRLink(T("pay.terms"), type: .note) }
            Button { openURL(core.config.legal.privacy) } label: { MRLink(T("legal.privacy"), type: .note) }
        }
        .buttonStyle(.plain)
    }

    // MARK: Knopf und was beim Kauf gilt

    private func footer(_ tarif: Tarif?) -> some View {
        MRFoot {
            Button { Task { await buy(tarif) } } label: {
                if isBuying { ProgressView().tint(MR.onBtn) } else { Text(buttonTitle(tarif)) }
            }
            .buttonStyle(MRButtonStyle())
            .disabled(tarif == nil || isBuying)
            .accessibilityIdentifier("buy")
            if let tarif {
                // Größte Schrift: nur Tag, Betrag und Verlängerung, etwas kleiner, damit beide Tarife darüber Platz haben.
                MRCenteredNote(text: large ? tarif.chargeRenewing() : tarif.terms())
                    .dynamicTypeSize(...(large ? DynamicTypeSize.accessibility1 : .accessibility5))
                    .padding(.top, 8)
            }
        }
    }

    /// Größte Schrift: „7 Tage gratis“ passt in eine Zeile.
    private func buttonTitle(_ tarif: Tarif?) -> String {
        guard let tarif else { return T("pay.cta.start") }
        return large && tarif.trialDays > 0 ? T("pay.trial", tarif.trialDays) : tarif.button
    }

    // MARK: Kauf

    private func buy(_ tarif: Tarif?) async {
        guard let tarif, let product = tarif.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                let now = Date.now
                if let when = tarif.reminder(from: now), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "core.trial", at: when, title: core.config.displayName, body: tarif.notification(from: now))
                }
                onClose()
            case .pending:
                message = Message(title: T("pay.pending.title"), text: T("pay.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            message = Message(title: T("pay.error.title"), text: error.localizedDescription)
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        if let note = RestoreNote.failed(await core.purchases.restorePurchases()) { message = Message(title: note.title, text: note.text) }
    }
}

/// Was nach „Käufe wiederherstellen“ dasteht. „Kein Abo“ nur, wenn der App Store geantwortet hat: Ohne Netz ist das offen.
enum RestoreNote {
    /// `nil`: wieder aktiv oder selbst abgebrochen.
    static func failed(_ outcome: Purchases.RestoreOutcome) -> (title: String, text: String)? {
        switch outcome {
        case .restored, .cancelled: return nil
        case .notFound: return (title: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        case .unreachable: return (title: T("pay.error.title"), text: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

/// Ein Tarif zum Antippen: gewählt mit Fläche und Kreis, sonst nur ein feiner Rand.
private struct TarifRow: View {
    let tarif: Tarif
    let isOn: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let shape = RoundedRectangle(cornerRadius: 18, style: .circular)
        // Bei großer Schrift steht der Kreis neben der ersten Zeile, nicht in der Mitte der hohen Karte.
        HStack(alignment: large ? .top : .center, spacing: 12) {
            MRCircle(isOn: isOn)
            VStack(alignment: .leading, spacing: 0) {
                Text(tarif.title).mr(.text).foregroundStyle(MR.ink)
                if tarif.trialDays > 0 { Text(T("pay.trial", tarif.trialDays)).mr(.note).foregroundStyle(MR.ac) }
                if large { price }
            }
            .mrWrap()
            Spacer(minLength: 0)
            if !large { price }
        }
        .padding(16)
        .padding(.vertical, large ? 0 : -16)
        .frame(minHeight: 68)
        .background(isOn ? MR.tint : MR.bg, in: shape)
        .overlay { shape.strokeBorder(isOn ? MR.ac : MR.line, lineWidth: isOn ? 1.5 : 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var price: some View {
        if typeSize.isAccessibilitySize {
            // „29,99 € pro Jahr“ in einer Zeile; der Preis je Monat steht nur als Zusatz darunter.
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(tarif.price).mr(.amountLarge).foregroundStyle(MR.ink).layoutPriority(1)
                    Text(T("pay.per", tarif.period)).mr(.note).foregroundStyle(MR.sub)
                }
                if let month = tarif.perMonth { Text(T("pay.perMonthValue", month)).mr(.note).foregroundStyle(MR.sub) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                Text(tarif.price).mr(.amountLarge).foregroundStyle(MR.ink)
                Text(tarif.perMonth.map { T("pay.perMonthValue", $0) } ?? T("pay.per", tarif.period)).mr(.note).foregroundStyle(MR.sub)
            }
            .lineLimit(1)
            .fixedSize()
        }
    }
}
