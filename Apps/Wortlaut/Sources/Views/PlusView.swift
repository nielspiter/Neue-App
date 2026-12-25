import SwiftUI
import StoreKit
import PhotoCore

/// Öffnet die Bezahlseite von überall in der App.
private struct OpenPlusKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var openPlus: () -> Void {
        get { self[OpenPlusKey.self] }
        set { self[OpenPlusKey.self] = newValue }
    }
}

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { isYearly ? T("plus.yearly") : T("plus.monthly") }
    /// „29,99 € pro Jahr“.
    var priceLine: String { isYearly ? T("plus.perYear", price) : T("plus.perMonth", price) }

    /// An diesem Tag der Gratis-Zeit kommt die Erinnerung, zwei Tage vor dem Ende. Kündigen kann man nur bis einen Tag vorher.
    static func reminderDay(trialDays: Int) -> Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    /// Zeitpunkt der Mitteilung. Gerechnet wie der Tag, der auf der Seite steht.
    static func reminderDate(trialDays: Int, from now: Date = .now) -> Date? {
        reminderDay(trialDays: trialDays).map { now.addingTimeInterval(Double($0) * 86_400) }
    }

    /// Der Satz zur Erinnerung; `nil`, wenn keine zugesagt werden kann.
    static func reminderText(trialDays: Int, promise: Reminders.Promise) -> String? {
        guard let day = reminderDay(trialDays: trialDays) else { return nil }
        switch promise {
        case .sure: return T("plus.reminder", day)
        case .ifAllowed: return T("plus.reminder.ask", day)
        case .none: return nil
        }
    }

    /// Was nach „Käufe wiederherstellen“ zu sagen ist. Wer selbst abbricht, bekommt keine Meldung; ohne Verbindung steht
    /// nie „kein Abo gefunden“, denn das wüsste niemand.
    static func restoreMessage(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.unreachable")
        case .cancelled: return nil
        }
    }

    static func chargeDay(after days: Int, from today: Date = CoreClock.now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: days, to: today) ?? today
    }

    /// Tag und Monat für den Zeitstrahl („31. Dez.“); das Jahr steht im Satz unter dem Knopf.
    static func shortDay(after days: Int, from today: Date = CoreClock.now) -> String {
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale).day().month(.abbreviated)
        return chargeDay(after: days, from: today).formatted(style)
    }

    /// Der Satz unter dem Kaufknopf, ganz in der Sprache der App (auch das Datum).
    static func finePrint(priceLine: String, trialDays: Int, today: Date = CoreClock.now) -> String {
        guard trialDays > 0 else { return T("plus.fine", priceLine) }
        let day = chargeDay(after: trialDays, from: today).formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguageChoice.locale))
        return T("plus.fine.trial", trialDays, day, priceLine)
    }
}

/// Bezahlseite von Fonotinta. Eigene Seite statt der des Kerns: Deren Texte und Datumsangaben folgen immer dem iPhone,
/// hier gilt die in der App gewählte Sprache. Käufe laufen weiter über `core.purchases`.
///
/// Statt einer Liste mit Häkchen zeigt sie das Band der Gratis-Tage: Es läuft in Kopiertinte bis zum Tag der ersten
/// Abbuchung und danach dunkel aus dem Bild. Das Fähnchen steht am Tag der Erinnerung.
///
/// Es gelten dieselben Regeln wie im Kern: Groß steht nur der Betrag, den Apple abbucht. Das Jahr ist vorausgewählt.
/// Der Tag der ersten Abbuchung steht unter dem Knopf. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct PlusView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var message: String?
    @State private var reminder: Reminders.Promise = .none

    private typealias P = AppRecipe.Palette
    private var purchases: Purchases { core.purchases }
    /// Bei großer Schrift bleibt unten nur der Knopf fest, der Rest scrollt mit.
    private var scrollsAll: Bool { typeSize >= .xxLarge }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                closeButton
                Text(T("plus.title"))
                    .font(AppRecipe.Typo.gantari(36, .semibold, relativeTo: .largeTitle))
                    .foregroundStyle(P.ink)
                    .bigTitle()
                    .padding(.top, 6)
                hero.padding(.top, 22)
                benefits.padding(.top, 24)
                // Nur wenn die Mitteilung noch eine Erlaubnis braucht; sonst genügt das Fähnchen.
                if reminder == .ifAllowed, let reminderText {
                    Text(reminderText)
                        .font(.footnote)
                        .foregroundStyle(P.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
                if scrollsAll {
                    planList.padding(.top, 22)
                    VStack(spacing: 8) { finePrint; links }.padding(.top, 16)
                }
            }
            .padding(.horizontal, AppRecipe.margin)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { buyBar }
        .background(P.paper.ignoresSafeArea())
        .coversStatusBar()
        .task { await purchases.loadProducts() }
        .task { reminder = await Self.reminderPromise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok")) {}
        }
    }

    // MARK: Teile

    private var closeButton: some View {
        Button { Haptics.tap(); onClose() } label: {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(P.ink)
                .iconSize()
                .frame(width: 44, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rec.close"))
        .accessibilityIdentifier("plus.close")
    }

    /// Die Gratis-Tage als Band; ohne Preise ein Gespräch, das kein Ende hat.
    @ViewBuilder
    private var hero: some View {
        if let selected {
            TrialBand(days: selected.trialDays,
                      reminderDay: reminder == .none ? nil : PlusPlan.reminderDay(trialDays: selected.trialDays),
                      price: selected.price)
                .padding(.trailing, -AppRecipe.margin)
        } else {
            ConversationBand(band: ConversationBand.sample, lane: 16)
                .padding(.trailing, -AppRecipe.margin)
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            benefit(T("plus.b1"), T("plus.b1.sub"))
            benefit(T("plus.b3"), T("plus.b3.sub"))
            benefit(T("plus.b2"), nil)
        }
    }

    private func benefit(_ title: String, _ detail: String?) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(AppRecipe.Typo.gantari(19, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                .keepsWordsWhole()
            if let detail { Text(detail).font(.subheadline).foregroundStyle(P.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var planList: some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(T("plus.noPrices")).font(.subheadline).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("common.retry")) { Task { await purchases.reloadProducts() } }
                        .font(.body.weight(.semibold)).foregroundStyle(P.brick).frame(minHeight: 44)
                    if purchases.canUseDeveloperUnlock {
                        Button(T("plus.testUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(.footnote).foregroundStyle(P.muted).frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 2) { ForEach(plans) { planRow($0) } }
                // Die Hinterlegung ragt etwas hinaus, der Text bleibt an der gemeinsamen Kante.
                .padding(.horizontal, -8)
        }
    }

    /// Der gewählte Tarif ist hinterlegt wie der Absatz, der gerade abgespielt wird, und trägt einen Haken.
    private func planRow(_ plan: PlusPlan) -> some View {
        let isSelected = plan.id == selected?.id
        let stacks = typeSize.isAccessibilitySize
        let layout = stacks ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Image(systemName: "checkmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(P.brick)
                    .iconSize()
                    .opacity(isSelected ? 1 : 0)
                    .frame(width: 28, alignment: .leading)
                    .accessibilityHidden(true)
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(plan.title).font(AppRecipe.Typo.gantari(19, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                        if plan.trialDays > 0 {
                            Text(T("plus.trialDays", plan.trialDays)).font(.footnote).foregroundStyle(P.muted)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: stacks ? .leading : .trailing, spacing: 1) {
                        Text(plan.priceLine).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(P.ink)
                        if let perMonth = plan.perMonth {
                            Text(T("plus.equals", perMonth)).font(.footnote).monospacedDigit().foregroundStyle(P.muted)
                        }
                    }
                    .multilineTextAlignment(stacks ? .leading : .trailing)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .keepsWordsWhole()
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .background(isSelected ? P.marker : Color.clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var buyBar: some View {
        VStack(spacing: 8) {
            if !scrollsAll { planList.padding(.bottom, 6) }
            Button { Task { await buy() } } label: {
                Group {
                    if isBuying {
                        ProgressView().tint(P.onBrick)
                    } else {
                        Text((selected?.trialDays ?? 0) > 0 ? T("plus.cta.trial", selected?.trialDays ?? 0) : T("plus.cta"))
                            .font(AppRecipe.Typo.gantari(19, .semibold, relativeTo: .headline))
                            .multilineTextAlignment(.center)
                    }
                }
                .foregroundStyle(P.onBrick)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(P.brick.opacity(selected == nil ? 0.4 : 1), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(selected == nil || isBuying)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            if !scrollsAll { finePrint; links }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 12)
        .padding(.bottom, scrollsAll ? 8 : 0)
        .background(P.paper)
        // Weiche Kante statt Linie: Auf kleinen iPhones läuft der Inhalt darunter weiter.
        .overlay(alignment: .top) {
            LinearGradient(colors: [P.paper.opacity(0), P.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 20).offset(y: -20).allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var finePrint: some View {
        if let selected {
            Text((showsSamples ? T("plus.sample") + " " : "") + PlusPlan.finePrint(priceLine: selected.priceLine, trialDays: selected.trialDays))
                .font(.caption)
                .foregroundStyle(P.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(P.muted)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("plus.restore")) { Task { await restore() } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
            .buttonStyle(.plain)
    }

    // MARK: Tarife

    /// Nur für automatische Bildschirmfotos (`-showPaywall YES`): Der Simulator bekommt von Apple keine Preise.
    private var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var plans: [PlusPlan] {
        let config = purchases.config
        if showsSamples {
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale)) }
            return [
                PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12),
                         trialDays: config.trialDays, product: nil),
                PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
            ]
        }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                   perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    // MARK: Erinnerung vor Ende der Gratis-Tage

    /// Zugesagt wird nur, was kommen kann. Leise Mitteilungen (ohne ausdrückliche Erlaubnis) zählen nicht als zugesagt.
    private static func reminderPromise() async -> Reminders.Promise {
        switch await AlertPermission.status() {
        case .allowed: return .sure
        case .open: return .ifAllowed
        case .denied: return .none
        }
    }

    private var reminderText: String? {
        PlusPlan.reminderText(trialDays: selected?.trialDays ?? 0, promise: reminder)
    }

    private func buy() async {
        guard let plan = selected, let product = plan.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if let date = PlusPlan.reminderDate(trialDays: plan.trialDays), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "wortlaut.trial", at: date,
                                                 title: core.config.displayName, body: T("plus.reminder.body"))
                }
                onClose()
            case .pending: message = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            message = T("plus.error")
        }
    }

    private func restore() async {
        let outcome = await purchases.restorePurchases()
        // Bei Erfolg schließt sich die Seite von selbst.
        if outcome == .restored { Haptics.success() } else { message = PlusPlan.restoreMessage(outcome) }
    }
}

/// Die Gratis-Tage als Gesprächsband: je Tag ein Stück in Kopiertinte, das Fähnchen am Tag der Erinnerung, ab der ersten
/// Abbuchung dunkel und ohne Ende. Ohne Gratis-Tage beginnt das dunkle Band sofort.
struct TrialBand: View {
    let days: Int
    let reminderDay: Int?
    let price: String
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette
    private static let barHeight: CGFloat = 30
    /// Anteil der Breite, den die Gratis-Tage einnehmen; der Rest läuft aus dem Bild.
    private static let freeShare: CGFloat = 0.74

    private var chargeShare: CGFloat { days > 0 ? Self.freeShare : 0 }
    private var reminderShare: CGFloat? {
        guard let reminderDay, days > 0 else { return nil }
        return Self.freeShare * CGFloat(reminderDay) / CGFloat(days)
    }

    private var chargeDay: String { days > 0 ? PlusPlan.shortDay(after: days) : T("day.today") }
    private var reminderText: String? { reminderDay.map { T("plus.line.reminder", PlusPlan.shortDay(after: $0)) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                // Bei sehr großer Schrift stehen alle Angaben als Zeilen unter dem Band.
                if !typeSize.isAccessibilitySize, let reminderText, let reminderShare {
                    AtShare {
                        Text(reminderText)
                            .font(.footnote).foregroundStyle(P.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.leading, 16)
                            .share(reminderShare)
                    }
                    .padding(.bottom, 6)
                } else {
                    Color.clear.frame(height: 22)
                }
                Color.clear.frame(height: Self.barHeight)
            }
            .background { Canvas { context, size in draw(in: context, size: size) } }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    if days > 0 { Text(T("day.today") + ": " + T("plus.line.free")) }
                    if let reminderText { Text(reminderText) }
                    Text(chargeDay + ": " + price)
                }
                .font(.subheadline).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.trailing, AppRecipe.margin)
            } else {
                AtShare {
                    if days > 0 { label(T("day.today"), T("plus.line.free")).share(0) }
                    label(chargeDay, price).share(chargeShare)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func label(_ day: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(day).fontWeight(.semibold).foregroundStyle(P.ink)
            Text(text).monospacedDigit().foregroundStyle(P.muted)
        }
        .font(.subheadline)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.trailing, 8)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let top = size.height - Self.barHeight
        let charge = size.width * chargeShare
        // Sehr lange Gratis-Zeiten als ein Stück; einzelne Tage wären dann nur noch Striche.
        let pieces = days > 14 ? 1 : max(days, 0)
        for index in 0..<pieces {
            let step = charge / CGFloat(pieces)
            let rect = CGRect(x: CGFloat(index) * step, y: top, width: step - 3, height: Self.barHeight)
            context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(P.brick))
        }
        // Rechts über den Rand hinaus gezeichnet, damit dort keine Ecke zu sehen ist.
        let rest = CGRect(x: charge, y: top, width: size.width - charge + 8, height: Self.barHeight)
        context.fill(Path(roundedRect: rest, cornerRadius: 4), with: .color(P.ink))
        if let reminderShare {
            context.fill(ConversationBand.flag(x: size.width * reminderShare - 2.25, foot: size.height), with: .color(P.ink))
        }
    }
}

/// Setzt jede Unteransicht an ihren Anteil der Breite (`share`); für Beschriftungen genau unter einer Stelle im Band.
private struct AtShare: Layout {
    struct Key: LayoutValueKey { static let defaultValue: CGFloat = 0 }

    private func proposal(for subview: LayoutSubview, width: CGFloat) -> ProposedViewSize {
        ProposedViewSize(width: max(0, width * (1 - subview[Key.self])), height: nil)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 0)).width
        let height = subviews.map { $0.sizeThatFits(self.proposal(for: $0, width: width)).height }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: CGPoint(x: bounds.minX + bounds.width * subview[Key.self], y: bounds.minY), anchor: .topLeading,
                          proposal: self.proposal(for: subview, width: bounds.width))
        }
    }
}

private extension View {
    func share(_ value: CGFloat) -> some View { layoutValue(key: AtShare.Key.self, value: value) }
}
