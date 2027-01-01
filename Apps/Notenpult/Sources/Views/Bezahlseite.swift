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
            list.append(Tarif(id: p.id, title: T("pay.year"), price: p.textPrice, period: T("pay.period.year"), trialDays: purchases.trialDays(for: p),
                              perMonth: cheaper ? Money.store(p.price / 12, style: p.priceFormatStyle) : nil, product: p))
        }
        if let p = purchases.monthly {
            list.append(Tarif(id: p.id, title: T("pay.month"), price: p.textPrice, period: T("pay.period.month"),
                              trialDays: purchases.trialDays(for: p), product: p))
        }
        return list
    }

    static func samples(_ config: SubscriptionConfig) -> [Tarif] {
        func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppSprache.numbers)) }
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
        TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: today) ?? today
    }

    /// Tag des Gratis-Tests, an dem die Erinnerung kommt: früh genug, um noch zu kündigen. Ohne Test keiner.
    /// Der Satz auf der Seite und die geplante Mitteilung nehmen beide diesen Wert.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    func reminder(from today: Date = .now) -> Date? {
        reminderDay.flatMap { TextLanguage.calendar.date(byAdding: .day, value: $0, to: today) }
    }

    /// Steht direkt am Knopf: erste Abbuchung, Preis, Zeitraum, Verlängerung und Kündigung.
    func terms(from today: Date = .now) -> String {
        let first = trialDays > 0 ? T("pay.line.trial", firstCharge(from: today).local(.dateTime.day().month(.abbreviated).year()).replacingOccurrences(of: " ", with: "\u{00A0}"), price, period)
            : T("pay.line", price, period)
        return first + " " + T("pay.renews")
    }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, period)
        return T("paywall.renewsLine", amount)
    }

    var button: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T("pay.cta.start") }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func notification(from today: Date = .now) -> String {
        T("pay.notification", firstCharge(from: today).local(.dateTime.day().month(.abbreviated)), T("tab.profile"), T("premium.manage"))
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
    /// Zwischen Titel und Treppe: So viel bleibt über der Note immer frei, auch im Sprung.
    static let air: CGFloat = 12
    /// Kleines iPhone: Beide Preise gehören ganz ins Bild, die Treppe tritt zurück.
    private var isSmall: Bool { Stil.isSmall }

    var body: some View {
        let list = Tarif.all(core.purchases)
        let choice = list.first { $0.id == selected } ?? list.first
        VStack(spacing: 0) {
            PultPage {
                SheetHead(onClose: onClose).overlay(alignment: .trailing) {
                    if Tarif.showsSamples(core.purchases) { small(T("pay.sample")).pultMargins().dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
                }
            } content: {
                Group { if large { largeContent(list, choice) } else { content(list, choice) } }
                    .pultMargins()
                    .padding(.top, Stil.underHead)
                    .padding(.bottom, 12)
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
            PultTitle(core.paywall.headline)
            LadderSketch(noteHeight: isSmall ? 34 : 46).frame(height: isSmall ? 58 : 104).padding(.top, Self.air)
            benefits.padding(.top, isSmall ? 8 : 20)
            free.padding(.top, isSmall ? 8 : 12)
            tariffs(list, choice: choice).padding(.top, isSmall ? 16 : 24)
            reminder(choice).padding(.top, isSmall ? 12 : 16)
            links
        }
    }

    /// Größte Schrift: erst was Plus bringt, dann die Preise und gleich darunter der Abbuchungssatz; fest bleibt nur der Knopf.
    private func largeContent(_ list: [Tarif], _ choice: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(core.paywall.headline)
            benefits.padding(.top, 8)
            tariffs(list, choice: choice).padding(.top, 16)
            if let choice { Text(choice.terms()).stil(.footnote).padding(.top, 16) }
            reminder(choice).padding(.top, 14)
            free.padding(.top, 14)
            links
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: isSmall ? 1 : 8) {
            ForEach(core.paywall.benefits) { benefit in
                Text(benefit.text).font(Stil.text(.body)).foregroundStyle(Stil.ink).lineSpacing(0.75).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Was ohne Plus bleibt, gleich unter den Vorteilen und so gut zu lesen wie sie; es nennt auch das eine eigene Stück.
    @ViewBuilder
    private var free: some View {
        if let note = core.paywall.freeNote { Text(note).stil(.subheadline) }
    }

    @ViewBuilder
    private func reminder(_ choice: Tarif?) -> some View {
        if let day = choice?.reminderDay, promise != .none {
            // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
            small(T(promise == .sure ? "pay.reminder" : "pay.reminder.ask", day))
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).stil(.footnote, .regular, Stil.muted)
    }

    // MARK: Tarife

    @ViewBuilder
    private func tariffs(_ list: [Tarif], choice: Tarif?) -> some View {
        if list.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).stil(.body, .regular, Stil.muted)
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
        .buttonStyle(PultLinkStyle(style: .footnote))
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
            if let tarif, !large { Text(tarif.terms()).stil(.footnote).multilineTextAlignment(.center) }
            // Größte Schrift: Die Bedingungen rollen, Betrag und Verlängerung bleiben am Knopf.
            if let tarif, large {
                Text(tarif.renewalLine)
                    .stil(.footnote)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityIdentifier("paywall.renewal")
            }
        }
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, isSmall ? 12 : 4)
        .frame(maxWidth: .infinity)
        .pultFooter()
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
        case .unreachable: return (title: T("premium.restore"), text: CoreText.current("paywall.restore.unreachable"))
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
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    // Der Preis steht neben dem Namen, wo beides in eine Zeile passt.
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(tarif.title).stil(.body, .medium).lineLimit(1)
                            Spacer(minLength: 0)
                            Text(tarif.price).stil(.body).lineLimit(1)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tarif.title).stil(.body, .medium)
                            Text(tarif.price).stil(.title3).lineLimit(1)
                        }
                    }
                    if tarif.trialDays > 0 { trial }
                    per
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14)
            } else {
                PultRow(padding: 9) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(tarif.title).stil(.body, .medium)
                        if tarif.trialDays > 0 { trial }
                    }
                } value: {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(tarif.price).stil(.title3).lineLimit(1)
                        per
                    }
                }
            }
        }
        .frame(minHeight: 64)
        .padding(.horizontal, 18)
        .background(isOn ? Stil.tint : Stil.paper, in: shape)
        .overlay(shape.strokeBorder(isOn ? Stil.accent : Stil.staff, lineWidth: isOn ? 1.5 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var trial: some View { Text(T("pay.trial", tarif.trialDays)).stil(.footnote, .regular, Stil.accent) }
    private var per: some View { Text(tarif.perMonth.map { T("pay.perMonthValue", $0) } ?? T("pay.per", tarif.period)).stil(.footnote, .regular, Stil.muted) }
}
