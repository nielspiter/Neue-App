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
        func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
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
        let first = trialDays > 0 ? T("pay.line.trial", firstCharge(from: today).local(.dateTime.day().month(.wide).year()).replacingOccurrences(of: " ", with: "\u{00A0}"), price, period)
            : T("pay.line", price, period)
        return first + " " + T("pay.renews")
    }

    var button: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T("pay.cta.start") }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func notification(from today: Date = .now) -> String {
        T("pay.notification", firstCharge(from: today).local(.dateTime.day().month(.wide)), T("tab.profile"), T("premium.manage"))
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

    init(onClose: @escaping () -> Void) { self.onClose = onClose }

    private var large: Bool { typeSize.isAccessibilitySize }
    /// Kleines iPhone: Beide Preise gehören ganz ins Bild, die Leiter tritt zurück.
    private var isSmall: Bool { UIScreen.main.bounds.height < 700 }

    var body: some View {
        let list = Tarif.all(core.purchases)
        let choice = list.first { $0.id == selected } ?? list.first
        VStack(spacing: 0) {
            HStack {
                SheetHead(action: nil, onClose: onClose)
                if Tarif.showsSamples(core.purchases) { small(T("pay.sample")).padding(.trailing, Stil.margin).padding(.top, 8).dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
            }
            ScrollView {
                Group { if large { largeContent(list, choice) } else { content(list, choice) } }
                    .pultMargins()
                    .padding(.bottom, 20)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
            footer(choice)
        }
        .pultBackground()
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
            LadderSketch(height: isSmall ? 48 : 72)
            PultTitle(core.paywall.headline).padding(.top, 16)
            benefits.padding(.top, 12)
            tariffs(list, choice: choice).padding(.top, 18)
            reminder(choice).padding(.top, 12)
            if let free = core.paywall.freeNote { small(free).padding(.top, 8) }
            links.padding(.top, 6)
        }
    }

    /// Größte Schrift: Preise zuerst, der Abbuchungssatz gleich darunter; fest bleibt nur der Knopf.
    private func largeContent(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(core.paywall.headline)
            tariffs(list, choice: choice).padding(.top, 14)
            if let choice { small(choice.terms()).padding(.top, 14) }
            reminder(choice).padding(.top, 14)
            benefits.padding(.top, 24)
            if let free = core.paywall.freeNote { small(free).padding(.top, 14) }
            links.padding(.top, 6)
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(core.paywall.benefits) { benefit in
                VStack(alignment: .leading, spacing: 1) {
                    Text(benefit.text).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                    if let free = benefit.freeValue { small(T("pay.freeValue", free)) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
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
        Text(text).font(Stil.text(.footnote)).foregroundStyle(Stil.muted).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Tarife

    @ViewBuilder
    private func tariffs(_ list: [Tarif], choice: Tarif?) -> some View {
        if list.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).font(Stil.text(.body)).foregroundStyle(Stil.muted).fixedSize(horizontal: false, vertical: true)
                    Button(T("pay.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.pultLink)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("pay.dev")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(PultLinkStyle(color: Stil.muted))
                    }
                } else {
                    ProgressView().tint(Stil.accent)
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
        ChipFlow(spacing: 20) {
            Button(T("pay.restore")) { Task { await restore() } }.disabled(isRestoring)
            Button(T("pay.terms")) { openURL(core.config.legal.terms) }
            Button(T("legal.privacy")) { openURL(core.config.legal.privacy) }
        }
        .buttonStyle(PultLinkStyle(color: Stil.muted, small: true))
    }

    // MARK: Knopf und was beim Kauf gilt

    private func footer(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            Button { Task { await buy(tarif) } } label: {
                if isBuying { ProgressView().tint(Stil.onAccent) } else { Text(tarif?.button ?? T("pay.cta.start")) }
            }
            .buttonStyle(.pult)
            .disabled(tarif == nil || isBuying)
            .accessibilityIdentifier("buy")
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if let tarif, !large { small(tarif.terms()).multilineTextAlignment(.center) }
        }
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(Stil.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hairline() }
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

/// Ein Tarif zum Antippen: gewählt mit zarter Fläche und blauem Rand.
private struct TarifRow: View {
    let tarif: Tarif
    let isOn: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Stil.corner, style: .continuous)
        PultRow(minHeight: 60, padding: typeSize.isAccessibilitySize ? 10 : 6) {
            VStack(alignment: .leading, spacing: 1) {
                Text(tarif.title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                if tarif.trialDays > 0 { Text(T("pay.trial", tarif.trialDays)).font(Stil.text(.footnote)).foregroundStyle(Stil.accent) }
            }
        } value: {
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 1) {
                Text(tarif.price).font(Stil.figure(.title3, weight: .regular)).foregroundStyle(Stil.ink)
                Text(tarif.perMonth.map { T("pay.perMonthValue", $0) } ?? T("pay.per", tarif.period)).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18)
        .background(isOn ? Stil.tint : Stil.paper, in: shape)
        .overlay(shape.strokeBorder(isOn ? Stil.accent : Stil.hairline, lineWidth: isOn ? 1.5 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
