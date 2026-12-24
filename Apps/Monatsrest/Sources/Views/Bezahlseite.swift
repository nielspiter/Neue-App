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
    func firstCharge(from today: Date = .now) -> Date {
        Calendar.current.date(byAdding: .day, value: trialDays, to: today) ?? today
    }

    /// Tag des Gratis-Tests, an dem die Erinnerung kommt: früh genug, um noch zu kündigen. Ohne Test keiner.
    /// Der Satz auf der Seite und die geplante Mitteilung nehmen beide diesen Wert.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    func reminder(from today: Date = .now) -> Date? {
        reminderDay.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
    }

    /// Steht direkt am Knopf: erste Abbuchung, Preis, Zeitraum, Verlängerung und Kündigung.
    func terms(from today: Date = .now) -> String {
        let first = trialDays > 0 ? T("pay.line.trial", firstCharge(from: today).dayMonthYear, price, period) : T("pay.line", price, period)
        return first + " " + T("pay.renews")
    }

    var button: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T("pay.cta.start") }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func notification(from today: Date = .now) -> String {
        T("pay.notification", firstCharge(from: today).dayAndMonthName, T("profile.title"), T("premium.manage"))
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

    var body: some View {
        let list = Tarif.all(core.purchases)
        let choice = list.first { $0.id == selected } ?? list.first
        VStack(spacing: 0) {
            HStack {
                Button(action: onClose) {
                    MRIcon(glyph: .close, size: 26).foregroundStyle(MR.ink)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("closePaywall")
                Spacer(minLength: 8)
                if Tarif.showsSamples(core.purchases) { small(T("pay.sample")).dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !large { RampSketch().frame(height: UIScreen.main.bounds.height < 700 ? 84 : 120).padding(.top, 4) }
                    Group { if large { largeContent(list, choice) } else { content(list, choice) } }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 20)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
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

    private func content(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(core.paywall.headline).padding(.top, 20)
            comparison.padding(.top, 14)
            tariffs(list, choice: choice).padding(.top, 18)
            reminder(choice).padding(.top, 14)
            if let free = core.paywall.freeNote { small(free).padding(.top, 8) }
            links.padding(.top, 6)
        }
    }

    /// Größte Schrift: Preise zuerst, der Abbuchungssatz gleich darunter; fest bleibt nur der Knopf.
    private func largeContent(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(core.paywall.headline).padding(.top, 2)
            tariffs(list, choice: choice).padding(.top, 12)
            if let choice { small(choice.terms()).padding(.top, 14) }
            reminder(choice).padding(.top, 14)
            comparison.padding(.top, 24)
            if let free = core.paywall.freeNote { small(free).padding(.top, 14) }
            links.padding(.top, 6)
        }
    }

    @ViewBuilder
    private func reminder(_ choice: Tarif?) -> some View {
        if let day = choice?.reminderDay, promise != .none {
            // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
            small(T(promise == .sure ? "pay.reminder" : "pay.reminder.ask", day))
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).mr(.note).foregroundStyle(MR.sub).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Gratis gegen Premium

    private var comparison: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(core.paywall.benefits) { benefit in
                VStack(alignment: .leading, spacing: 1) {
                    Text(benefit.text).mr(.bodyLarge).foregroundStyle(MR.ink)
                    if let free = benefit.freeValue { small(T("pay.freeValue", free)) }
                }
                .fixedSize(horizontal: false, vertical: true)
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
                    Text(T("pay.unavailable")).mr(.bodyLarge).foregroundStyle(MR.sub).fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: { MRLink(T("pay.retry")) }.buttonStyle(.plain)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { MRLink(T("pay.dev"), color: MR.sub) }.buttonStyle(.plain)
                    }
                } else {
                    ProgressView().tint(MR.ac)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        } else {
            VStack(spacing: 10) {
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
            Button { Task { await restore() } } label: { MRLink(T("pay.restore"), type: .note, color: MR.sub) }.disabled(isRestoring)
            Button { openURL(core.config.legal.terms) } label: { MRLink(T("pay.terms"), type: .note, color: MR.sub) }
            Button { openURL(core.config.legal.privacy) } label: { MRLink(T("legal.privacy"), type: .note, color: MR.sub) }
        }
        .buttonStyle(.plain)
    }

    // MARK: Knopf und was beim Kauf gilt

    private func footer(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            Button { Task { await buy(tarif) } } label: {
                if isBuying { ProgressView().tint(MR.onBtn) } else { Text(tarif?.button ?? T("pay.cta.start")) }
            }
            .buttonStyle(MRButtonStyle(kind: .primary))
            .disabled(tarif == nil || isBuying)
            .opacity(tarif == nil ? 0.45 : 1)
            .accessibilityIdentifier("buy")
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            if let tarif, !large {
                small(tarif.terms()).multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(MR.bg.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { MRRule() }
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
        if await !core.purchases.restore() {
            message = Message(title: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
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
        HStack(alignment: large ? .top : .center, spacing: 12) {
            // Bei großer Schrift neben der ersten Zeile, nicht in der Mitte der hohen Karte.
            PaidCircle(isOn: isOn).padding(.top, large ? 18 : 0)
            MRRow(minHeight: 48) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(tarif.title).mr(.bodyLarge).foregroundStyle(MR.ink)
                    if tarif.trialDays > 0 { Text(T("pay.trial", tarif.trialDays)).mr(.note).foregroundStyle(MR.ac) }
                }
            } value: {
                VStack(alignment: large ? .leading : .trailing, spacing: 1) {
                    Text(tarif.price).mr(.potAmount).foregroundStyle(MR.ink)
                    Text(tarif.perMonth.map { T("pay.perMonthValue", $0) } ?? T("pay.per", tarif.period)).mr(.note).foregroundStyle(MR.sub)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 16)
        .padding(.vertical, 5)
        .background(isOn ? MR.tint : MR.bg, in: RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
        .mrOutline(color: isOn ? MR.ac : MR.line, width: isOn ? 1.5 : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
