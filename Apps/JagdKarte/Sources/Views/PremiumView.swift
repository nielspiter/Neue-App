import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der Sprache der App (acht Sprachen, dort gepflegt).
private func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageChoice.locale, arguments: args)
}

/// Ein Tarif. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PremiumPlan: Identifiable {
    let id: String
    let isYearly: Bool
    /// Betrag, den Apple abbucht.
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { T(isYearly ? "pay.yearly" : "pay.monthly") }
    /// „Jahr“ oder „Monat“ für „22,99 € pro Jahr“.
    private var period: String { coreText(isYearly ? "period.year" : "period.month") }
    /// „pro Jahr“
    var perPeriod: String { T(isYearly ? "pay.perYear" : "pay.perMonth.short") }

    /// Beschriftung des Kaufknopfs: Ohne Gratis-Test steht der Betrag gleich darauf.
    func button(short: Bool = false) -> String {
        if trialDays > 0 { return short ? T("pay.cta.short") : coreText("paywall.cta.trial", trialDays) }
        return T(isYearly ? "pay.cta.year" : "pay.cta.month", price)
    }

    /// Eine Zeile über dem Knopf bei sehr großer Schrift: „7 Tage gratis, dann 22,99 € pro Jahr, verlängert sich“.
    var foot: String {
        let cost: String = trialDays > 0 ? T("pay.foot.trial", trialDays, price, perPeriod) : price + " " + perPeriod
        return T("paywall.renewsLine", cost)
    }

    /// Satz auf der Einstiegsseite: was gratis ist und was Premium kostet.
    static func intro(_ plan: PremiumPlan?) -> String {
        guard let plan else { return T("core.price.unknown") }
        return plan.trialDays > 0 ? T("core.price.trial", plan.price, plan.period, plan.trialDays) : T("core.price", plan.price, plan.period)
    }

    /// Der eine Satz unter dem Knopf: erster Abbuchungstag, Betrag, Verlängerung, Kündigung.
    func finePrint(today: Date = ScreenshotSupport.isShot ? ScreenshotSupport.now : CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        guard trialDays > 0 else { return coreText("paywall.fine.plain", price, period) }
        let charge = calendar.date(byAdding: .day, value: trialDays, to: today) ?? today
        let day = charge.text(.dateTime.day().month(.wide), device: calendar)
        return T("pay.fine.trial", day, price, period)
    }

    /// Was wann geschieht, für die kleine Tabelle über dem Knopf. Leer ohne Gratis-Test.
    func steps(_ reminder: Reminders.Promise, today: Date = ScreenshotSupport.isShot ? ScreenshotSupport.now : CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> [(day: String, text: String)] {
        guard trialDays > 0 else { return [] }
        func day(_ offset: Int) -> String {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return date.text(.dateTime.day().month(.wide), device: calendar)
        }
        var result = [(day: T("sit.day.today"), text: T("pay.step.today", trialDays))]
        // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
        if trialDays > 1 {
            switch reminder {
            case .sure: result.append((day: day(Reminders.trialReminderDay(trialDays: trialDays)), text: T("pay.step.remind")))
            case .ifAllowed: result.append((day: day(Reminders.trialReminderDay(trialDays: trialDays)), text: T("pay.step.remind.ask")))
            case .none: break
            }
        }
        result.append((day: day(trialDays), text: T(isYearly ? "pay.step.year" : "pay.step.month", price)))
        return result
    }

    /// Ein Punkt auf dem Strich der Probezeit; `share`: Stelle von heute (0) bis zur Abbuchung (1).
    struct TrialPoint: Equatable {
        let share: Double
        let day: String
        let text: String
    }

    /// Dieselben Tage wie `steps`, kurz genug für einen maßstäblichen Strich. Leer ohne Gratis-Test.
    func line(_ reminder: Reminders.Promise, today: Date = ScreenshotSupport.isShot ? ScreenshotSupport.now : CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> [TrialPoint] {
        guard trialDays > 0 else { return [] }
        func day(_ offset: Int) -> String {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return date.text(.dateTime.day().month(.abbreviated), device: calendar)
        }
        var result = [TrialPoint(share: 0, day: T("sit.day.today"), text: T("pay.line.today"))]
        let note: String?
        switch reminder {
        case .sure: note = T("pay.line.remind")
        case .ifAllowed: note = T("pay.line.remind.ask")
        case .none: note = nil
        }
        if trialDays > 1, let note {
            let offset = Reminders.trialReminderDay(trialDays: trialDays)
            result.append(TrialPoint(share: Double(offset) / Double(trialDays), day: day(offset), text: note))
        }
        result.append(TrialPoint(share: 1, day: day(trialDays), text: price))
        return result
    }

    /// Nur für automatische Bildschirmfotos: Der Simulator bekommt von Apple keine Preise. Nie in der App aus dem App Store.
    static var showsSamples: Bool {
        #if DEBUG
        return ScreenshotSupport.isShot
        #else
        return false
        #endif
    }

    /// Jahr zuerst. Leer, solange Apple nicht geantwortet hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [PremiumPlan] {
        if showsSamples {
            let config = purchases.config
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(LanguageChoice.locale)) }
            return [
                PremiumPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12),
                            trialDays: config.trialDays, product: nil),
                PremiumPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
            ]
        }
        var result: [PremiumPlan] = []
        if let yearly = purchases.yearly {
            result.append(PremiumPlan(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                      perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle),
                                      trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PremiumPlan(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                      trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }
}

extension Purchases.RestoreOutcome {
    /// Was nach „Käufe wiederherstellen“ dasteht; nach einem Abbruch nichts.
    var text: String? {
        switch self {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.offline")
        case .cancelled: return nil
        }
    }
}

/// Bezahlseite. Links das eigene Revier, rechts ein zweites als Beispiel: genau das ist es, was Premium öffnet.
/// Regeln wie im Kern: Groß steht nur der Betrag, den Apple abbucht. Das Jahr ist vorausgewählt. Der Tag der ersten Abbuchung steht
/// unter dem Knopf. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Wer schließt, bekommt kein zweites Angebot.
struct PremiumView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("map.revier") private var revierRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var message: String?
    @State private var reminder: Reminders.Promise = .none
    @State private var edge = FooterEdge()

    private var purchases: Purchases { core.purchases }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var plans: [PremiumPlan] { PremiumPlan.all(purchases) }
    private var selected: PremiumPlan? { plans.first { $0.id == selectedID } ?? plans.first }
    private var revier: Revier? {
        (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first).flatMap { $0.boundary.count >= 3 ? $0 : nil }
    }

    var body: some View {
        VStack(spacing: 0) {
            if big {
                HStack {
                    Spacer(minLength: 0)
                    closeButton
                }
                .padding(.top, 2)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                // Hier endet der rollende Teil: eine klare Kante statt einer halben Zeile mitten im Weiß.
                JKLine()
            }
            Group {
                if big {
                    scrolling { largeContent }
                } else if isBold {
                    ViewThatFits(in: .vertical) {
                        page { boldContent(310) }
                        page { boldContent(290) }
                        page { boldContent(270) }
                        page { boldContent(250) }
                        page { boldContent(232) }
                        page { boldContent(214) }
                        page { boldContent(196) }
                        page { boldContent(178) }
                        page { boldContent(150) }
                        // Kleines iPhone: lieber engere Abstände als eine Seite, die rollt.
                        page { boldContent(150, isTight: true) }
                        scrolling { boldCompact }
                    }
                } else {
                    // Die Karte gibt nach, damit Preise und Bedingungen in jeder Sprache ganz zu sehen sind. Reicht auch das nicht, rollt alles.
                    ViewThatFits(in: .vertical) {
                        // Enge Stufen: Die Karte bekommt so viel Höhe, wie Preise und Bedingungen übrig lassen.
                        page { content(332) }
                        page { content(316) }
                        page { content(300) }
                        page { content(284) }
                        page { content(268) }
                        page { content(252) }
                        page { content(236) }
                        page { content(200) }
                        page { content(164) }
                        page { compactContent(164) }
                        page { compactContent(140) }
                        scrolling { compactContent(164) }
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .safeAreaInset(edge: .bottom, spacing: 0) { if big { largeFoot } else { foot } }
        }
        .overlay(alignment: .topTrailing) {
            if !big { closeButton.padding(.top, 2).padding(.trailing, 20) }
        }
        .background(AppRecipe.page.ignoresSafeArea())
        .tint(AppRecipe.ink)
        .task { await purchases.loadProducts() }
        .task { reminder = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(coreText("common.ok"), role: .cancel) {}
        }
    }

    private var closeButton: some View {
        Button { Haptics.tap(); onClose() } label: { RoundIcon(symbol: "xmark", floats: !big) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
    }

    private func page(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0, content: content)
            .jkEnds(edge)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, big ? 14 : 0)
            .padding(.bottom, 12)
    }

    private func scrolling(@ViewBuilder _ content: () -> some View) -> some View {
        ScrollView { page(content) }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(ScreenshotSupport.scrolled ? .bottom : .top)
    }

    // MARK: Übliche Schrift

    /// Kleines iPhone: Beide Tarife stehen gleich unter der Überschrift, damit keiner unter dem Fuß verschwindet. Darunter zuerst, was gratis
    /// bleibt, damit dieser Satz ganz zu sehen ist; rollen muss man höchstens für den Rest. Mit größerer Schrift entfällt das Bild.
    @ViewBuilder private func compactContent(_ height: CGFloat) -> some View {
        let hasPicture = typeSize <= .xLarge
        if hasPicture { picture(height).padding(.horizontal, -20) }
        Text(T("paywall.headline")).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, hasPicture ? 12 : 4)
            // Ohne Bild steht das Kreuz neben der Überschrift.
            .padding(.trailing, hasPicture ? 0 : 56)
            .accessibilityAddTraits(.isHeader)
        planList(56).padding(.top, 8)
        Text(T("pay.free")).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
        Text(T("paywall.sub")).jk(17).lineSpacing(3).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        guestLine.padding(.top, 6)
    }

    @ViewBuilder private func content(_ height: CGFloat) -> some View {
        picture(height).padding(.horizontal, -20)
        Text(T("paywall.headline")).jk(34, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 12).accessibilityAddTraits(.isHeader)
        Text(T("paywall.sub")).jk(17).lineSpacing(3).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
        guestLine.padding(.top, 6)
        Text(T("pay.free")).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        planList(64).padding(.top, 16)
    }

    // MARK: Neue Gestaltung (nur in Testversionen)

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Die Geländestücke zeigen „Mehr als ein Revier“, darunter beide Preise nebeneinander auf einer Linie.
    /// Zwischen Bild, Text, Preisen und Fuß überall 20 bis 24 Punkte (unter dem Gelände sind schon 6 frei), innerhalb des Texts 8.
    @ViewBuilder private func boldContent(_ height: CGFloat, isTight: Bool = false) -> some View {
        let within: CGFloat = isTight ? 4 : 8
        boldPicture(height).padding(.horizontal, -20)
        boldHeadline.padding(.top, isTight ? 4 : 16)
        Text(T("paywall.sub")).jk(17).lineSpacing(3).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, within)
        guestLine.padding(.top, within)
        Text(T("pay.free")).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, within)
        boldPlans.padding(.top, isTight ? 14 : 20)
    }

    /// Kleines iPhone in langen Sprachen: Beide Preise stehen gleich unter der Überschrift, der Rest rollt. Mit größerer Schrift entfällt das Bild.
    @ViewBuilder private var boldCompact: some View {
        let hasPicture = typeSize <= .xLarge
        if hasPicture { boldPicture(150).padding(.horizontal, -20) }
        boldHeadline.padding(.top, 4)
            // Ohne Bild steht das Kreuz neben der Überschrift.
            .padding(.trailing, hasPicture ? 0 : 56)
        boldPlans.padding(.top, 10)
        Text(T("pay.free")).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        Text(T("paywall.sub")).jk(17).lineSpacing(3).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        guestLine.padding(.top, 6)
    }

    private var boldHeadline: some View {
        Text(T("paywall.headline")).jk(34, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
    }

    /// Fahne in Windrichtung und in der Farbe des besten eigenen Sitzes, dazu, wie viele passen. Ohne eigenes Revier das Beispiel.
    private func boldPicture(_ height: CGFloat) -> some View {
        let now = wind.current()?.direction
        let exampleWind: WindDir = now ?? .sw
        let ownWind: WindDir? = revier == nil ? exampleWind : now
        let own: [SeatMark] = revier.map { r in
            facilities.filter { $0.kind.isSeat && $0.sharedAt == nil && $0.belongs(to: r, known: reviere) }.map { SeatMark($0) }
        } ?? SampleGround.seats
        let next: [SeatMark] = SampleGround.neighbour(around: SampleGround.boundary[0], scale: 1).seats
        let ratings: [WindFit] = own.map { WindFit.rate(wind: ownWind, good: $0.goodWinds) }
        let nextRatings: [WindFit] = next.map { WindFit.rate(wind: exampleWind, good: $0.goodWinds) }
        return BoldGrounds(name: revier?.name ?? T("demo.revier"), isExample: revier == nil,
                           wind: ownWind, fit: ratings.min() ?? .unknown, count: ratings.filter { $0 == .good }.count,
                           other: (wind: exampleWind, fit: nextRatings.min() ?? .unknown, count: nextRatings.filter { $0 == .good }.count))
            .frame(height: height)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var boldPlans: some View {
        if plans.isEmpty {
            planList(64)
        } else {
            HStack(alignment: .top, spacing: 10) {
                ForEach(plans) { boldPlan($0) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func boldPlan(_ plan: PremiumPlan) -> some View {
        let isSelected = plan.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(plan.title).jk(16, .semibold).minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle").jk(18)
                        .foregroundStyle(isSelected ? AppRecipe.ink : AppRecipe.other)
                        .accessibilityHidden(true)
                }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(plan.price).jk(21, .semibold).monospacedDigit().layoutPriority(1)
                    Text(plan.perPeriod).jk(13).foregroundStyle(AppRecipe.muted)
                }
                .minimumScaleFactor(0.7)
                Text(plan.perMonth.map { T("pay.perMonth", $0) } ?? T("pay.cancel")).jk(13).foregroundStyle(AppRecipe.muted)
                    .minimumScaleFactor(0.85)
            }
            .lineLimit(1)
            .foregroundStyle(AppRecipe.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay { shape.strokeBorder(isSelected ? AppRecipe.ink : AppRecipe.hairline, lineWidth: isSelected ? 2.5 : 1.5) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    /// Nur für Eingeladene: Das Abo bringt ihnen auch das Windurteil für die Sitze des Mitjägers.
    @ViewBuilder private var guestLine: some View {
        if facilities.contains(where: { $0.sharedAt != nil }) {
            Text(T("paywall.guest")).jk(15, .semibold).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func picture(_ height: CGFloat) -> some View {
        let own = revier.map { r in facilities.filter { $0.kind.isSeat && $0.sharedAt == nil && $0.belongs(to: r, known: reviere) }.map { SeatMark($0) } }
        let current = wind.current()
        return TwoGrounds(boundary: revier?.boundary ?? SampleGround.boundary, seats: own ?? SampleGround.seats, name: revier?.name ?? T("demo.revier"),
                          isExample: revier == nil, wind: revier == nil ? current?.direction ?? .sw : current?.direction, strength: current?.strength)
            .frame(height: height)
            .accessibilityHidden(true)
    }

    private var foot: some View {
        VStack(spacing: 0) {
            terms.padding(.bottom, isBold ? 20 : 16)
            buyButton
            renewal
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) { linkButtons(spread: true) }
                VStack(spacing: 0) { linkButtons(spread: false) }
            }
            .jk(13)
            .foregroundStyle(AppRecipe.muted)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .jkFooter(edge)
    }

    /// Was heute, zur Erinnerung und bei der ersten Abbuchung geschieht: als maßstäblicher Strich, in langen Sprachen als Tabelle.
    @ViewBuilder private var terms: some View {
        if let selected {
            let steps = selected.steps(reminder)
            if steps.isEmpty {
                finePrint(center: false)
            } else {
                ViewThatFits(in: .horizontal) {
                    TrialLine(points: selected.line(reminder))
                    Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 14, verticalSpacing: 4) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { item in
                            GridRow {
                                Text(item.element.day).fontWeight(.semibold).lineLimit(1).fixedSize()
                                Text(item.element.text).fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .jk(15).foregroundStyle(AppRecipe.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// Verlängerung und Kündigung unter dem Knopf. Ohne Gratis-Test steht beides schon darüber.
    @ViewBuilder private var renewal: some View {
        if let selected, selected.trialDays > 0 {
            VStack(spacing: 2) {
                Text(T(selected.isYearly ? "pay.renews.year" : "pay.renews.month"))
                if PremiumPlan.showsSamples { Text(coreText("paywall.fine.sample")) }
            }
            .jk(13).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
        }
    }

    // MARK: Sehr große Schrift

    /// Zuerst Überschrift und beide Tarife, so bemessen, dass beide Preise ohne Rollen zu lesen sind; dann der Nutzen, ohne Bild.
    @ViewBuilder private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("paywall.headline")).jk(24, .semibold).foregroundStyle(AppRecipe.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            planList().padding(.top, 12)
        }
        // Wie der Fuß: Darüber hinaus verschwände das zweite Abo unter dem Knopf.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        // Kein Bild zwischen den Tarifen und dem Nutzen: Es reicht nach oben über seinen Platz hinaus und läge über dem zweiten Tarif.
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.b.unlimited"))
            Text(T("paywall.b.wind"))
            Text(T("paywall.b.export"))
            guestLine
        }
        .jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true).padding(.vertical, 20)
        JKLine()
        VStack(alignment: .leading, spacing: 14) {
            Text(T("pay.free"))
            finePrint(center: false)
            if let reminderText { Text(reminderText) }
        }
        .jk(16).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.vertical, 18)
        JKLine()
        VStack(alignment: .leading, spacing: 4) { linkButtons(spread: false) }
            .jk(16, .medium).foregroundStyle(AppRecipe.ink).padding(.top, 8)
    }

    private var largeFoot: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                if let selected {
                    Text(selected.foot).jk(15).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                }
                buyButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .jkFooter(edge)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Teile

    @ViewBuilder private func planList(_ rowHeight: CGFloat = 60) -> some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(coreText("paywall.unavailable")).jk(15).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(.jkQuiet)
                    if purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                            .jk(13).foregroundStyle(AppRecipe.muted).frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: big ? 10 : 0) {
                ForEach(plans) { plan in
                    if !big, plan.id != plans.first?.id { JKLine().padding(.leading, 38) }
                    planRow(plan, rowHeight)
                }
            }
        }
    }

    private func planRow(_ plan: PremiumPlan, _ rowHeight: CGFloat) -> some View {
        let isSelected = plan.id == selected?.id
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            Group {
                if big { largePlan(plan, isSelected) } else { smallPlan(plan, isSelected) }
            }
            .foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, big ? 16 : 0)
            .padding(.vertical, big ? 10 : 6)
            .frame(maxWidth: .infinity, minHeight: big ? 72 : rowHeight, alignment: .leading)
            .overlay {
                if big {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(isSelected ? AppRecipe.ink : AppRecipe.hairline, lineWidth: isSelected ? 2 : 1.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func smallPlan(_ plan: PremiumPlan, _ isSelected: Bool) -> some View {
        HStack(spacing: 14) {
            radio(isSelected, 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(plan.title).jk(17, isSelected ? .semibold : .regular)
                Text(plan.perMonth.map { T("pay.perMonth", $0) } ?? T("pay.cancel")).jk(15).foregroundStyle(AppRecipe.muted)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 1) {
                Text(plan.price).jk(22)
                Text(plan.perPeriod).jk(15).foregroundStyle(AppRecipe.muted)
            }
            .fixedSize()
        }
    }

    private func largePlan(_ plan: PremiumPlan, _ isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(plan.title).jk(17, .semibold)
                Spacer(minLength: 0)
                radio(isSelected, 28)
            }
            Text(plan.price).jk(22)
            Text(plan.perMonth.map { plan.perPeriod + ", " + T("pay.perMonth", $0) } ?? plan.perPeriod).jk(15).foregroundStyle(AppRecipe.muted)
        }
    }

    private func radio(_ isOn: Bool, _ size: CGFloat) -> some View {
        Circle().strokeBorder(isOn ? AppRecipe.ink : AppRecipe.other, lineWidth: isOn ? size * 0.31 : 2)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(AppRecipe.onAction)
            } else {
                Text(selected?.button(short: big) ?? coreText("paywall.cta.start"))
            }
        }
        .buttonStyle(.jkPrimary)
        .disabled(selected == nil || isBuying)
    }

    @ViewBuilder private func finePrint(center: Bool) -> some View {
        if let selected {
            VStack(alignment: center ? .center : .leading, spacing: 4) {
                Text(selected.finePrint())
                if PremiumPlan.showsSamples { Text(coreText("paywall.fine.sample")) }
            }
            .jk(center ? 13 : 16)
            .foregroundStyle(AppRecipe.muted)
            .multilineTextAlignment(center ? .center : .leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: center ? .center : .leading)
        }
    }

    @ViewBuilder private func linkButtons(spread: Bool) -> some View {
        link(T("me.restore")) { Task { await restore() } }.disabled(isRestoring)
        if spread { Spacer(minLength: 12) }
        link(T("pay.terms")) { openURL(core.config.legal.terms) }
        if spread { Spacer(minLength: 12) }
        link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    /// Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
    private var reminderText: String? {
        guard let days = selected?.trialDays, days > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: days)
        switch reminder {
        case .sure: return T("pay.remind", day)
        case .ifAllowed: return T("pay.remind.ask", day)
        case .none: return nil
        }
    }

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard let plan = selected, let product = plan.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    let day = Reminders.trialReminderDay(trialDays: plan.trialDays)
                    await Reminders.scheduleOnce(id: "core.trial", at: Date().addingTimeInterval(TimeInterval(day) * 86_400),
                                                 title: core.config.displayName, body: coreText("trial.notification"))
                }
                onClose()
            case .pending: message = coreText("paywall.pending.message")
            case .cancelled: break
            }
        } catch {
            message = coreText("paywall.error.title")
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        message = await purchases.restorePurchases().text
    }
}

/// Die Probezeit als Strich: heute, Erinnerung und erste Abbuchung an ihrer wahren Stelle, darunter Tag und Folge.
private struct TrialLine: View {
    let points: [PremiumPlan.TrialPoint]

    var body: some View {
        VStack(spacing: 7) {
            Canvas { ctx, size in
                let y = size.height / 2, from: CGFloat = 6, whole = size.width - 12
                ctx.stroke(Path { $0.move(to: CGPoint(x: from, y: y)); $0.addLine(to: CGPoint(x: from + whole, y: y)) }, with: .color(AppRecipe.ink), lineWidth: 2)
                for p in points {
                    let isLast = p.share == 1, r: CGFloat = isLast ? 5 : 4
                    let dot = Path(ellipseIn: CGRect(x: from + whole * p.share - r, y: y - r, width: 2 * r, height: 2 * r))
                    ctx.fill(dot, with: .color(isLast ? AppRecipe.ink : AppRecipe.page))
                    ctx.stroke(dot, with: .color(AppRecipe.ink), lineWidth: 2)
                }
            }
            .frame(height: 12)
            .accessibilityHidden(true)
            // Die Punkte stehen maßstäblich. Tage und Folgen sind zwei eigene Reihen: So steht jeder Tag unter seinem Punkt, auch wenn das längere
            // „Erinnerung auf Wunsch“ darunter etwas nach links rücken muss.
            VStack(spacing: 2) {
                TrialLabels(shares: points.map(\.share)) {
                    ForEach(points, id: \.share) { Text($0.day).jk(15, .semibold).foregroundStyle(AppRecipe.ink).fixedSize() }
                }
                .accessibilityHidden(true)
                TrialLabels(shares: points.map(\.share)) {
                    ForEach(points, id: \.share) { p in
                        Text(p.text).jk(13).foregroundStyle(AppRecipe.muted).fixedSize().accessibilityLabel(p.day + ", " + p.text)
                    }
                }
            }
        }
    }
}

/// Setzt jede Beschriftung mittig unter ihren Punkt, die erste und letzte bündig an den Rand, ohne dass sich zwei berühren.
/// Ist zu wenig Platz für alle nebeneinander, meldet sie ihre volle Breite, und die Tabelle übernimmt.
struct TrialLabels: Layout {
    let shares: [Double]
    /// Mindestens so weit stehen zwei Beschriftungen auseinander.
    static let least: CGFloat = 8

    /// Der Abstand in einer Reihe: 20, wenn der Platz reicht, sonst so viel, wie übrig ist.
    static func gap(_ widths: [CGFloat], in room: CGFloat) -> CGFloat {
        guard widths.count > 1 else { return least }
        let free: CGFloat = room - widths.reduce(0, +)
        return min(max(free / CGFloat(widths.count - 1), least), 20)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let needed = sizes.map(\.width).reduce(0, +) + Self.least * CGFloat(max(sizes.count - 1, 0))
        let height = sizes.map(\.height).max() ?? 0
        let offered = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? needed
        return CGSize(width: max(offered, needed), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = subviews.map { $0.sizeThatFits(.unspecified).width }
        let gap = Self.gap(widths, in: bounds.width)
        var left = bounds.minX
        for (index, view) in subviews.enumerated() {
            let width = widths[index]
            let share = shares.indices.contains(index) ? shares[index] : 0
            // Rechts bleibt Platz für alle, die noch kommen.
            let after = widths.dropFirst(index + 1).reduce(0, +) + gap * CGFloat(widths.count - index - 1)
            let wanted = share >= 1 ? bounds.maxX - width : bounds.minX + 6 + (bounds.width - 12) * CGFloat(share) - width / 2
            let x = share <= 0 ? bounds.minX : max(min(wanted, bounds.maxX - after - width), left)
            view.place(at: CGPoint(x: x, y: bounds.minY), proposal: .unspecified)
            left = x + width + gap
        }
    }
}

/// Zwei Reviere auf einer Karte: links das eigene, rechts daneben ein zweites als Beispiel, beide im selben Maßstab. Genau das öffnet Premium.
private struct TwoGrounds: View {
    let boundary: [Coord]
    let seats: [SeatMark]
    let name: String
    /// Noch kein eigenes Revier: Auch das linke ist ein Beispiel.
    let isExample: Bool
    let wind: WindDir?
    let strength: Int?

    /// So weit reicht die Karte unter die Statusleiste.
    private static let above: CGFloat = 64
    /// Platz für Namen, Zahl der passenden Sitze und Herkunft.
    private static let below: CGFloat = 66

    var body: some View {
        GeometryReader { g in
            if let plan = Placement(boundary, size: CGSize(width: g.size.width, height: g.size.height + Self.above)) {
                let size = plan.size
                ZStack(alignment: .topLeading) {
                    MapImage(fit: plan.fit, size: size, isCalm: true, hasFineNames: true)
                    // Randlos bis an die Seiten; ausgeblendet wird nach unten, oben nur ein schmaler Streifen für Uhr und Akku.
                    LinearGradient(stops: [.init(color: AppRecipe.page.opacity(0.85), location: 0), .init(color: AppRecipe.page.opacity(0), location: 0.16),
                                           .init(color: AppRecipe.page.opacity(0), location: 0.72), .init(color: AppRecipe.page, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                    Canvas { ctx, _ in
                        draw(ctx, plan.fit, boundary, seats, wind)
                        draw(ctx, plan.fit, plan.neighbour.boundary, plan.neighbour.seats, wind ?? .sw)
                    }
                    // Stehen die Reviere eng beieinander, rücken die Namen auseinander, statt sich zu überdecken.
                    let push = max(size.width * 0.47 - (plan.neighbourX - plan.ownX), 0) / 2
                    label(name, seats, wind, at: plan.ownX - push, size)
                    label(T("demo.revier2"), plan.neighbour.seats, wind ?? .sw, at: plan.neighbourX + push, size)
                    HStack(spacing: 8) {
                        MapCredit()
                        Spacer(minLength: 0)
                        Text(isExample ? T("map.example") : T("pay.example", T("demo.revier2"))).jk(11).foregroundStyle(AppRecipe.muted).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .padding(.horizontal, 20)
                    .frame(width: size.width, height: size.height, alignment: .bottom)
                }
                .frame(width: size.width, height: size.height)
                .offset(y: -Self.above)
            }
        }
    }

    private func draw(_ ctx: GraphicsContext, _ fit: RevierFit, _ boundary: [Coord], _ seats: [SeatMark], _ wind: WindDir?) {
        let border = fit.path(boundary)
        if let wind {
            // Jede Fahne endet an der Grenze ihres Reviers: Hier geht es um zwei Reviere, nicht um den Geruch beim Nachbarn.
            var inside = ctx
            inside.clip(to: border)
            for s in seats {
                WindArt.plume(inside, at: fit.point(s.coord), length: fit.length(meters: ScentFlag.length(strength)), bearing: wind.scentDegrees,
                              color: AppRecipe.flagColor(WindFit.rate(wind: wind, good: s.goodWinds)))
            }
        }
        ctx.stroke(border, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
        for s in seats { WindArt.seat(ctx, at: fit.point(s.coord), radius: 9, fit: WindFit.rate(wind: wind, good: s.goodWinds)) }
    }

    private func label(_ name: String, _ seats: [SeatMark], _ wind: WindDir?, at x: CGFloat, _ size: CGSize) -> some View {
        let count = seats.filter { WindFit.rate(wind: wind, good: $0.goodWinds) == .good }.count
        return VStack(spacing: 1) {
            Text(name).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
            if count > 0 { FitLabel(fit: .good, text: count == 1 ? T("map.fit.now.one") : T("map.fit.now", count), size: 15) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .modifier(Halo())
        .frame(width: size.width * 0.46, height: 44, alignment: .top)
        .position(x: x, y: size.height - 40)
    }

    /// Maßstab und Lage: Beide Reviere füllen zusammen die Breite, soweit die Höhe es zulässt.
    struct Placement {
        let size: CGSize
        let fit: RevierFit
        let neighbour: (boundary: [Coord], seats: [SeatMark])
        let ownX: CGFloat
        let neighbourX: CGFloat

        init?(_ boundary: [Coord], size: CGSize) {
            guard boundary.count >= 3, let south = boundary.map(\.lat).min(), let north = boundary.map(\.lat).max(),
                  let west = boundary.map(\.lon).min(), let east = boundary.map(\.lon).max() else { return nil }
            self.size = size
            let middle = Coord(lat: (south + north) / 2, lon: (west + east) / 2)
            let narrow = cos(middle.lat * .pi / 180)
            let tall = max((north - south) * 111_320, 50), wide = max((east - west) * 111_320 * narrow, 50)
            let next = SampleGround.neighbourSize
            // Etwas kleiner als das eigene und nie breiter: Das eigene Revier bleibt die Hauptsache.
            let scale = min(tall * 0.74 / Double(next.height), wide * 0.9 / Double(next.width))
            let nextWide = Double(next.width) * scale, gap = wide * 0.1
            let whole = wide + gap + nextWide
            let top = TwoGrounds.above + 8, room = max(size.height - top - TwoGrounds.below, 40)
            let perMeter = min(Double(size.width - 40) / whole, Double(room) / tall)
            let left = (Double(size.width) - whole * perMeter) / 2
            let x = left + wide / 2 * perMeter
            ownX = CGFloat(x)
            neighbourX = CGFloat(left + (wide + gap + nextWide / 2) * perMeter)
            fit = RevierFit(around: middle, meters: 1000, radius: CGFloat(1000 * perMeter), mid: CGPoint(x: CGFloat(x), y: top + room / 2))
            // Etwas tiefer als das eigene: Oben rechts steht der Schließen-Knopf.
            let low = max((tall - Double(next.height) * scale) / 2, 0)
            neighbour = SampleGround.neighbour(around: middle.offset(meters: wide / 2 + gap + nextWide / 2, bearing: 90)
                .offset(meters: low * 0.8, bearing: 180), scale: scale)
        }
    }
}
