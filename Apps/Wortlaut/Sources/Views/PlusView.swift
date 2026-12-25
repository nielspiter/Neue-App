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

    /// „22. Dez.“ für den Zeitstrahl.
    static func shortDay(after days: Int, from today: Date = AppClock.now) -> String {
        chargeDay(after: days, from: today).formatted(Date.FormatStyle(locale: AppLanguageChoice.locale).day().month(.abbreviated))
    }

    /// Zeitpunkt der Mitteilung. Dieselbe Rechnung wie im Satz unter dem Knopf und bei der Abbuchung (`chargeDay`).
    static func reminderDate(trialDays: Int, from now: Date = .now) -> Date? {
        reminderDay(trialDays: trialDays).map { chargeDay(after: $0, from: now) }
    }

    /// Der Satz zur Erinnerung mit ihrem Datum („Tag 5“ ließ offen, ob heute mitzählt); `nil`, wenn keine zugesagt
    /// werden kann.
    static func reminderText(trialDays: Int, promise: Reminders.Promise, today: Date = AppClock.now) -> String? {
        guard let date = reminderDate(trialDays: trialDays, from: today) else { return nil }
        let day = date.formatted(Date.FormatStyle(locale: AppLanguageChoice.locale).day().month(.wide)).replacingOccurrences(of: " ", with: "\u{00A0}")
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
/// Zwei Fassungen: Kann dieses iPhone zusammenfassen, führt der Faden im Beispiel zu einer Aufgabe; die Voraussetzung steht
/// gleich darunter. Kann es das nicht, wirbt die Seite nicht damit und sagt es vor dem Kauf.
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
    /// Das Beispielgespräch, als Beispiel beschriftet.
    @State private var sample = DemoData.appointment()

    private typealias P = AppRecipe.Palette
    private var purchases: Purchases { core.purchases }
    /// Bei großer Schrift bleibt unten nur der Knopf fest, der Rest scrollt mit.
    private var scrollsAll: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(spacing: 0) {
            closeButton
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                // Klare Kante mit Abstand zum Kreuz: Beim Blättern endet der Text an dieser Linie.
                .padding(.bottom, scrollsAll ? 10 : 0)
                .overlay(alignment: .bottom) { if scrollsAll { edge } }
            if scrollsAll {
                ScrollView { largePage }
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(startsAtEnd ? .bottom : nil)
            } else {
                // Passt nicht alles, lässt sich der obere Teil blättern.
                ViewThatFits(in: .vertical) {
                    page(showsSample: true)
                    page(showsSample: true, isTight: true)
                    // Auf kleinen Geräten zuerst ohne Beispiel: Was enthalten ist und was nicht, muss ohne Blättern zu sehen sein.
                    page(showsSample: false)
                    ScrollView { page(showsSample: true) }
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

    /// Fasst dieses iPhone selbst zusammen? `-shotAI YES` nur für Bildschirmfotos (der Simulator kann es nie).
    private var canSummarize: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotAI") { return true }
        #endif
        return OnDeviceSummary.isAvailable
    }

    private var title: some View { PageTitle(text: canSummarize ? T("plus.title.todo") : T("plus.title")).padding(.top, 8) }

    /// `isTight`: Das Beispiel steht in einer Zeile, damit es neben dem Zeitstrahl Platz behält.
    private func page(showsSample: Bool, isTight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            if showsSample { example(isTight: isTight).padding(.top, isTight ? 10 : 16) }
            features.padding(.top, isTight ? 14 : 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, isTight ? 4 : 16)
    }

    /// Bei großer Schrift stehen Voraussetzung und Preise oben, das Übrige darunter.
    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            summaryNeeds.padding(.top, 12)
            planList.padding(.top, 20)
            if !typeSize.isAccessibilitySize { trialLine.padding(.top, 18) }
            finePrint.padding(.top, 18)
            featureRows.padding(.top, 24)
            if !typeSize.isAccessibilitySize { example().padding(.top, 24) }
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

    /// Vom Streifen zum Ergebnis: eine Aufgabe aus der Zusammenfassung oder, wo es die nicht gibt, ein markierter Satz.
    @ViewBuilder
    private func example(isTight: Bool = false) -> some View {
        let band = Band.make(segments: sample, duration: DemoData.appointmentLength)
        if canSummarize {
            if let task = SummaryLine.parse(T("demo.1.summary")).first(where: { !$0.isBullet })?.text {
                SoundThread(band: band, ring: SummaryLine.time(of: task, in: sample).map { band.middle(at: $0) }) {
                    VStack(alignment: .leading, spacing: 5) {
                        ThreadCaption(name: T("summary.todo"), detail: T("plus.sample"))
                        Text(task).threadSentence(isTight ? 20 : 27)
                            .lineLimit(isTight ? 1 : nil).minimumScaleFactor(isTight ? 0.8 : 1)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        } else if let highlight = Highlight.make(from: sample) {
            SoundThread(band: band, ring: highlight.time) {
                VStack(alignment: .leading, spacing: 5) {
                    ThreadCaption(name: highlight.speaker.map { Speaker.display($0) } ?? "", detail: T("plus.sample"))
                    Text(highlight.text).threadSentence(isTight ? 19 : 22)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 8) {
            if canSummarize {
                VStack(alignment: .leading, spacing: 0) {
                    feature(T("transcript.tab.summary"), T("plus.f.summary"))
                    Text(T("plus.f.needs")).font(.subheadline).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            featureRows
            if !canSummarize {
                Text(T("plus.f.noSummary")).font(.subheadline).foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
    }

    /// Was sich gegenüber gratis ändert.
    private var featureRows: some View {
        VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 16 : 8) {
            feature(T("tab.home"), T("plus.f.week", Allowance.freePerWeek))
            feature(T("tab.folders"), T("plus.f.count", FoldersView.freeFolders))
            feature(T("export.title"), T("plus.f.files"))
        }
    }

    /// Die Voraussetzung der Zusammenfassung, bei großer Schrift direkt unter der Überschrift.
    @ViewBuilder
    private var summaryNeeds: some View {
        if canSummarize {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("transcript.tab.summary")).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).keepsWordsWhole()
                Text(T("plus.f.needs")).font(.subheadline)
            }
            .foregroundStyle(P.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        } else {
            Text(T("plus.f.noSummary")).font(.subheadline).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func feature(_ name: String, _ value: String) -> some View {
        let label = Text(name).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
        let detail = Text(value).font(.subheadline).foregroundStyle(P.muted)
        return ViewThatFits(in: .horizontal) {
            // Bei großer Schrift alle Zeilen gleich gebaut: der Wert immer darunter.
            if !typeSize.isAccessibilitySize {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    label.lineLimit(1)
                    Spacer(minLength: 0)
                    detail.lineLimit(1)
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                label.keepsWordsWhole()
                detail
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    /// Heute gratis, Erinnerung, erste Abbuchung. Beim Monatstarif bleibt der Platz frei, damit nichts springt.
    @ViewBuilder
    private var trialLine: some View {
        if let trial = plans.first(where: { $0.trialDays > 0 }) {
            let isShown = (selected?.trialDays ?? 0) > 0
            TrialLine(days: trial.trialDays, reminderDay: reminder == .sure ? PlusPlan.reminderDay(trialDays: trial.trialDays) : nil, price: trial.price)
                .opacity(isShown ? 1 : 0)
                .accessibilityHidden(!isShown)
        }
    }

    /// Steht die Erinnerung schon im Zeitstrahl, sagt der Satz unter dem Knopf nur noch die Abbuchung.
    private var spokenReminder: String? { reminder == .sure && !typeSize.isAccessibilitySize ? nil : reminderText }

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
                        .font(.body.weight(.semibold)).foregroundStyle(P.ink).underline().frame(minHeight: 44)
                    if purchases.canUseDeveloperUnlock {
                        Button(T("plus.testUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(.footnote).foregroundStyle(P.muted).frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            // Nebeneinander, solange jeder Preis in eine Zeile passt.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { ForEach(plans) { planCard($0, isWide: false) } }.fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 10) { ForEach(plans) { planCard($0, isWide: true) } }
            }
        }
    }

    /// Der gewählte Tarif hat einen kräftigen Rand und den Haken. Groß steht nur der Betrag, den Apple abbucht.
    private func planCard(_ plan: PlusPlan, isWide: Bool) -> some View {
        let isSelected = plan.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(plan.title).font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                    Spacer(minLength: 0)
                    mark.opacity(isSelected ? 1 : 0)
                }
                Text(plan.priceLine).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(P.ink)
                    .lineLimit(isWide ? nil : 1)
                    .minimumScaleFactor(isWide ? 1 : 0.9)
                Text(plan.perMonth.map { T("plus.equals", $0) } ?? trialText(plan))
                    .font(isWide ? .subheadline : .footnote).monospacedDigit().foregroundStyle(P.muted)
            }
            .multilineTextAlignment(.leading)
            .keepsWordsWhole()
            .padding(.horizontal, 14).padding(.vertical, 13)
            .frame(maxWidth: .infinity, maxHeight: isWide ? nil : .infinity, alignment: .topLeading)
            .background(P.card, in: shape)
            .overlay { shape.strokeBorder(isSelected ? P.ink : P.voice3, lineWidth: isSelected ? 2 : 1) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func trialText(_ plan: PlusPlan) -> String { plan.trialDays > 0 ? T("plus.trialDays", plan.trialDays) : T("plus.noTrial") }

    private var mark: some View {
        ZStack {
            Circle().fill(P.ink)
            Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(P.paper)
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }

    private var buyBar: some View {
        VStack(spacing: 0) {
            if !scrollsAll {
                trialLine.padding(.bottom, 14)
                planList.padding(.bottom, 14)
            }
            Button { Task { await buy() } } label: {
                if isBuying {
                    ProgressView().tint(P.paper)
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
        .overlay(alignment: .top) { if scrollsAll { edge } }
    }

    @ViewBuilder
    private var finePrint: some View {
        if let selected {
            // Die Erinnerung zuerst, wenn sie zugesagt werden kann, dann Tag und Betrag der Abbuchung.
            Text([spokenReminder, PlusPlan.finePrint(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays)]
                .compactMap { $0 }.joined(separator: " "))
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

/// Die Wörter unter dem Zeitstrahl: außen bündig, das mittlere unter seinem Tag.
private struct TrialLabels: Layout {
    /// Mitte des mittleren Worts als Anteil der Breite.
    let middle: CGFloat
    /// Anfang des letzten Worts als Anteil der Breite: Dort beginnt das dunkle Stück, der Tag der Abbuchung.
    let last: CGFloat
    private static let gap: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = sizes(proposal.width, subviews)
        return CGSize(width: proposal.width ?? sizes.map(\.width).reduce(0, +) + Self.gap * 2, height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = sizes(bounds.width, subviews)
        var left: CGFloat = 0
        for (index, view) in subviews.enumerated() {
            var x: CGFloat = 0
            if index == subviews.count - 1 {
                // Reicht der Platz davor nicht, rückt der letzte Tag nach rechts, höchstens bis an den Rand.
                x = min(bounds.width - sizes[index].width, max(bounds.width * last, left))
            } else if index > 0 {
                let most = bounds.width - sizes[subviews.count - 1].width - Self.gap - sizes[index].width
                x = max(left, min(most, bounds.width * middle - sizes[index].width / 2))
            }
            left = x + sizes[index].width + Self.gap
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), proposal: ProposedViewSize(sizes[index]))
        }
    }

    /// Eigene Breite, solange alles nebeneinander passt; sonst gleiche Teile, in denen die Schrift kleiner wird.
    private func sizes(_ width: CGFloat?, _ subviews: Subviews) -> [CGSize] {
        let own = subviews.map { $0.sizeThatFits(.unspecified) }
        guard let width, own.map(\.width).reduce(0, +) + Self.gap * CGFloat(max(0, subviews.count - 1)) > width else { return own }
        let part = (width - Self.gap * CGFloat(max(0, subviews.count - 1))) / CGFloat(max(1, subviews.count))
        return subviews.map { $0.sizeThatFits(ProposedViewSize(width: part, height: nil)) }
    }
}

/// Die Gratis-Zeit auf einen Blick: je Tag ein Stück in Kopiertinte, ab der ersten Abbuchung dunkel. Darunter stehen genau an ihrer
/// Stelle heute, die Erinnerung und der Tag der ersten Abbuchung mit dem Betrag.
struct TrialLine: View {
    let days: Int
    /// `nil`, wenn keine Erinnerung zugesagt werden kann.
    let reminderDay: Int?
    let price: String

    private typealias P = AppRecipe.Palette
    private static let bar: CGFloat = 12
    /// Anteil der Breite, den die Gratis-Tage einnehmen.
    private static let free: CGFloat = 0.74

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Canvas { context, size in draw(in: context, size: size) }.frame(height: Self.bar)
            TrialLabels(middle: Self.free * (CGFloat(reminderDay ?? 0) + 0.5) / CGFloat(max(days, 1)), last: Self.free) {
                label(T("day.today"), T("plus.line.free"), .leading)
                if let reminderDay { label(PlusPlan.shortDay(after: reminderDay), T("plus.line.reminder"), .center) }
                label(PlusPlan.shortDay(after: days), price, .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func label(_ day: String, _ text: String, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 0) {
            Text(day).fontWeight(.semibold).foregroundStyle(P.ink)
            Text(text).monospacedDigit().foregroundStyle(P.muted)
        }
        .font(.footnote)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        // Sehr lange Gratis-Zeiten als ein Stück; einzelne Tage wären dann nur noch Striche.
        let pieces = days > 14 ? 1 : max(days, 1)
        let charge = size.width * Self.free
        let step = charge / CGFloat(pieces)
        for index in 0..<pieces {
            let rect = CGRect(x: CGFloat(index) * step, y: 0, width: step - 1.8, height: size.height)
            context.fill(Path(roundedRect: rect, cornerRadius: 3.5), with: .color(P.brick))
        }
        context.fill(Path(roundedRect: CGRect(x: charge, y: 0, width: size.width - charge, height: size.height), cornerRadius: 3.5), with: .color(P.ink))
    }
}
