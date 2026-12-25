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

    static func chargeDay(after days: Int, from today: Date = AppClock.now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: days, to: today) ?? today
    }

    /// Tag und Monat für den Zeitstrahl („31. Dez.“); das Jahr steht im Satz unter dem Knopf.
    static func shortDay(after days: Int, from today: Date = AppClock.now) -> String {
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale).day().month(.abbreviated)
        return chargeDay(after: days, from: today).formatted(style)
    }

    /// Der Satz unter dem Kaufknopf, ganz in der Sprache der App (auch das Datum).
    static func finePrint(isYearly: Bool, price: String, trialDays: Int, today: Date = AppClock.now) -> String {
        guard trialDays > 0 else { return T("plus.fine", isYearly ? T("plus.perYear", price) : T("plus.perMonth", price)) }
        let day = chargeDay(after: trialDays, from: today).formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguageChoice.locale))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
        return T(isYearly ? "plus.fine.trial" : "plus.fine.trial.monthly", day, price)
    }
}

/// Bezahlseite von Fonotinta. Eigene Seite statt der des Kerns: Deren Texte und Datumsangaben folgen immer dem iPhone,
/// hier gilt die in der App gewählte Sprache. Käufe laufen weiter über `core.purchases`.
///
/// Oben das Band der Gratis-Tage: Kopiertinte bis zum Tag der ersten Abbuchung, danach dunkel. Darunter drei kurze Zeilen: was
/// sich gegenüber gratis ändert, mit einem Ausschnitt der Zusammenfassung. Bei gewähltem Monatstarif ohne Gratis-Tage gibt es
/// weder Band noch Erinnerung.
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
        VStack(spacing: 0) {
            closeButton
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                // Klare Kante: Beim Blättern endet der Text an dieser Linie, nicht unter dem Kreuz.
                .overlay(alignment: .bottom) { if scrollsAll { edge } }
            if scrollsAll {
                ScrollView { largePage }
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(startsAtEnd ? .bottom : nil)
            } else {
                // Der Ausschnitt der Zusammenfassung richtet sich nach dem Platz: Die Seite steht ganz da, nichts ist angeschnitten.
                ViewThatFits(in: .vertical) {
                    page(sampleRows: 2)
                    page(sampleRows: 1)
                    page(sampleRows: 0)
                    ScrollView { page(sampleRows: 0) }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            buyBar
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .task { await purchases.loadProducts() }
        .task { if showsSamples { reminder = .sure } else { reminder = await Self.reminderPromise() } }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok")) {}
        }
    }

    // MARK: Teile

    private func page(sampleRows: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("plus.title")).padding(.top, 8)
            hero.padding(.top, 20)
            benefits(sampleRows: sampleRows).padding(.top, 18)
            // Nur wenn die Mitteilung noch eine Erlaubnis braucht; sonst genügt die Angabe am Band.
            if reminder == .ifAllowed { reminderNote.padding(.top, 12) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, 12)
    }

    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("plus.title")).padding(.top, 8)
            if !typeSize.isAccessibilitySize { hero.padding(.top, 20) }
            planList.padding(.top, 20)
            finePrint.padding(.top, 18)
            // Ohne Band steht die Erinnerung als Satz.
            if typeSize.isAccessibilitySize || reminder == .ifAllowed { reminderNote.padding(.top, 10) }
            benefits(sampleRows: typeSize.isAccessibilitySize ? 0 : 2).padding(.top, 24)
            Rectangle().fill(P.line).frame(height: 1).padding(.top, 20)
            links
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, 20)
    }

    private var closeButton: some View {
        Button { Haptics.tap(); onClose() } label: {
            HeadIcon(symbol: "xmark")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rec.close"))
        .accessibilityIdentifier("plus.close")
    }

    /// Die Gratis-Tage als Band; ohne Preise der Beispielstreifen.
    @ViewBuilder
    private var hero: some View {
        if let selected {
            if selected.trialDays > 0 {
                TrialBand(days: selected.trialDays,
                          reminderDay: reminder == .none ? nil : PlusPlan.reminderDay(trialDays: selected.trialDays),
                          price: selected.price)
            }
        } else {
            ConversationBand(band: ConversationBand.sample, lane: 16)
        }
    }

    @ViewBuilder private var reminderNote: some View {
        if let reminderText {
            Text(reminderText)
                .font(typeSize.isAccessibilitySize ? .body : .footnote)
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Drei kurze Zeilen: was sich gegenüber gratis ändert. Darunter, wie eine Zusammenfassung aussieht.
    private func benefits(sampleRows: Int) -> some View {
        VStack(alignment: .leading, spacing: scrollsAll ? 16 : 8) {
            benefit(T("plus.s.talks", Allowance.freePerWeek))
            benefit(T("plus.s.folders"))
            VStack(alignment: .leading, spacing: 2) {
                benefit(T("plus.s.summary"))
                Text(T("plus.s.summary.needs") + (sampleRows > 0 ? " ·\u{00A0}" + T("plus.sample") : ""))
                    .font(.footnote).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if sampleRows > 0 { SummarySample(rows: sampleRows).padding(.top, 6) }
            }
        }
    }

    private func benefit(_ text: String) -> some View {
        Text(text).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var edge: some View { Rectangle().fill(P.line).frame(height: 1) }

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
            VStack(spacing: 8) { ForEach(plans) { planRow($0) } }
        }
    }

    /// Der gewählte Tarif ist getönt und trägt den Haken. Groß steht nur der Betrag, den Apple abbucht.
    private func planRow(_ plan: PlusPlan) -> some View {
        let isSelected = plan.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            Group {
                if typeSize.isAccessibilitySize { stackedPlan(plan, isSelected) } else { widePlan(plan, isSelected) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .keepsWordsWhole()
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(isSelected ? P.marker : P.card, in: shape)
            .overlay { if !isSelected { shape.stroke(P.line, lineWidth: 1) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func widePlan(_ plan: PlusPlan, _ isSelected: Bool) -> some View {
        HStack(spacing: 12) {
            mark(isSelected, size: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(plan.title).font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                Text(trialText(plan)).font(.footnote).foregroundStyle(P.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 1) {
                Text(plan.priceLine).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(P.ink)
                if let perMonth = plan.perMonth {
                    Text(T("plus.equals", perMonth)).font(.footnote).monospacedDigit().foregroundStyle(P.muted)
                }
            }
            .multilineTextAlignment(.trailing)
            .layoutPriority(1)
        }
        .padding(.leading, 14).padding(.trailing, 16).padding(.vertical, 9)
    }

    private func stackedPlan(_ plan: PlusPlan, _ isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 12) {
                Text(plan.title).font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                mark(isSelected, size: 32)
            }
            Text(plan.priceLine).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(P.ink)
            if let perMonth = plan.perMonth { Text(T("plus.equals", perMonth)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted) }
            Text(trialText(plan)).font(.subheadline).foregroundStyle(P.muted)
        }
        .multilineTextAlignment(.leading)
        .padding(18)
    }

    private func trialText(_ plan: PlusPlan) -> String { plan.trialDays > 0 ? T("plus.trialDays", plan.trialDays) : T("plus.noTrial") }

    private func mark(_ isSelected: Bool, size: CGFloat) -> some View {
        ZStack {
            if isSelected {
                Circle().fill(P.brick)
                Image(systemName: "checkmark").font(.system(size: size * 0.5, weight: .bold)).foregroundStyle(P.onBrick)
            } else {
                Circle().stroke(P.voice3, lineWidth: 1.8)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var buyBar: some View {
        VStack(spacing: 0) {
            if !scrollsAll { planList.padding(.bottom, 16) }
            Button { Task { await buy() } } label: {
                if isBuying {
                    ProgressView().tint(P.onBrick)
                } else {
                    Text((selected?.trialDays ?? 0) > 0 ? T("plus.cta.trial", selected?.trialDays ?? 0) : T("plus.cta"))
                }
            }
            .buttonStyle(PillButtonStyle())
            .disabled(selected == nil || isBuying)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if !scrollsAll {
                finePrint.padding(.top, 12)
                links
            }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 12)
        .padding(.bottom, scrollsAll ? ScreenEdge.gap(38) : 0)
        // Deckende Fläche mit klarer Oberkante, kein Verlauf über dem Text.
        .background(P.paper)
        .overlay(alignment: .top) { edge }
    }

    @ViewBuilder
    private var finePrint: some View {
        if let selected {
            Text(PlusPlan.finePrint(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays))
                .font(typeSize.isAccessibilitySize ? .body : .caption)
                .foregroundStyle(typeSize.isAccessibilitySize ? P.ink : P.muted)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        }
    }

    @ViewBuilder
    private var links: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) { linkButtons }.font(.body).foregroundStyle(P.ink)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { linkButtons }
                HStack(spacing: 8) { linkButtons }.minimumScaleFactor(0.75)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(P.muted)
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("plus.restore")) { Task { await restore() } }
        if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        return Button(action: action) {
            Text(title)
                .lineLimit(isLarge ? nil : 1)
                .multilineTextAlignment(.leading)
                .frame(minWidth: 44, minHeight: isLarge ? 56 : 44)
                .contentShape(Rectangle())
        }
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

    /// Nur für automatische Bildschirmfotos (`-shotEnd YES`): die Seite unten.
    private var startsAtEnd: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotEnd")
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

/// Ausschnitt einer Zusammenfassung, wie sie in der Abschrift steht: Aufgaben zum Abhaken mit ihrer Stelle im Gespräch.
struct SummarySample: View {
    let rows: Int
    private typealias P = AppRecipe.Palette

    var body: some View {
        let segments = DemoData.appointment()
        let tasks = SummaryLine.parse(T("demo.1.summary")).filter { !$0.isBullet }.prefix(rows)
        VStack(alignment: .leading, spacing: 5) {
            ForEach(Array(tasks.enumerated()), id: \.offset) { index, task in
                row(task.text, time: SummaryLine.time(of: task.text, in: segments), isDone: index == 1)
            }
        }
        .padding(.leading, 13)
        .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1.5).fill(P.brick).frame(width: 3) }
        .accessibilityElement(children: .combine)
    }

    private func row(_ text: String, time: Double?, isDone: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isDone ? P.brick : P.muted)
                .accessibilityHidden(true)
            Text(text).strikethrough(isDone).foregroundStyle(isDone ? P.muted : P.ink)
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let time {
                Text(TimeText.clock(time)).fontWeight(.semibold).monospacedDigit().foregroundStyle(P.brick)
            }
        }
        .font(.subheadline)
    }
}

/// Die Gratis-Tage: je Tag ein Stück in Kopiertinte, über dem Tag der Erinnerung ein Wort mit Strich, ab der ersten Abbuchung
/// dunkel. (Bei sehr großer Schrift steht all das im Kaufhinweis.)
struct TrialBand: View {
    let days: Int
    let reminderDay: Int?
    let price: String

    private typealias P = AppRecipe.Palette
    private static let barHeight: CGFloat = 20
    /// Anteil der Breite, den die Gratis-Tage einnehmen.
    private static let freeShare: CGFloat = 0.72

    /// Mitte des Tages, an dem die Erinnerung kommt.
    private var reminderShare: CGFloat? {
        reminderDay.map { Self.freeShare * (CGFloat($0) + 0.5) / CGFloat(max(1, days)) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let reminderDay, let reminderShare {
                GeometryReader { geo in
                    Text(T("plus.line.reminder", PlusPlan.shortDay(after: reminderDay)))
                        .font(.footnote).foregroundStyle(P.ink)
                        .lineLimit(1).fixedSize()
                        .position(x: geo.size.width * reminderShare, y: 9)
                    Rectangle().fill(P.muted).frame(width: 1, height: 8)
                        .position(x: geo.size.width * reminderShare, y: 24)
                }
                .frame(height: 30)
            }
            Canvas { context, size in draw(in: context, size: size) }.frame(height: Self.barHeight)
            AtShare {
                label(T("day.today"), T("plus.line.free")).share(0)
                label(PlusPlan.shortDay(after: days), price).share(Self.freeShare)
            }
            .padding(.top, 7)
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
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let charge = size.width * Self.freeShare
        // Sehr lange Gratis-Zeiten als ein Stück; einzelne Tage wären dann nur noch Striche.
        let pieces = days > 14 ? 1 : max(days, 1)
        let step = charge / CGFloat(pieces)
        for index in 0..<pieces {
            let rect = CGRect(x: CGFloat(index) * step, y: 0, width: step - 3, height: size.height)
            context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(P.brick))
        }
        let rest = CGRect(x: charge, y: 0, width: size.width - charge, height: size.height)
        context.fill(Path(roundedRect: rest, cornerRadius: 4), with: .color(P.ink))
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
