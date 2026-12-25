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

    /// Eine Zeile über dem Knopf bei sehr großer Schrift: „7 Tage gratis, dann 22,99 € pro Jahr“.
    var foot: String { trialDays > 0 ? T("pay.foot.trial", trialDays, price, perPeriod) : price + " " + perPeriod }

    /// Satz auf der Einstiegsseite: was gratis ist und was Premium kostet.
    static func intro(_ plan: PremiumPlan?) -> String {
        guard let plan else { return T("core.price.unknown") }
        return plan.trialDays > 0 ? T("core.price.trial", plan.price, plan.period, plan.trialDays) : T("core.price", plan.price, plan.period)
    }

    /// Der eine Satz unter dem Knopf: erster Abbuchungstag, Betrag, Verlängerung, Kündigung.
    func finePrint(today: Date = ScreenshotSupport.isShot ? ScreenshotSupport.now : CoreClock.now, calendar: Calendar = .current) -> String {
        guard trialDays > 0 else { return coreText("paywall.fine.plain", price, period) }
        let charge = calendar.date(byAdding: .day, value: trialDays, to: today) ?? today
        let day = charge.formatted(.dateTime.day().month(.wide).locale(LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
        return T("pay.fine.trial", day, price, period)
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
            result.append(PremiumPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                      perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                      trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PremiumPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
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
            HStack {
                Spacer(minLength: 0)
                Button { Haptics.tap(); onClose() } label: { RoundIcon(symbol: "xmark") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
            }
            .padding(.top, 2)
            .padding(.horizontal, 20)
            .padding(.bottom, big ? 8 : 0)
            // Hier endet der rollende Teil: eine klare Kante statt einer halben Zeile mitten im Weiß.
            if big { JKLine() }
            Group {
                if big {
                    scrolling { largeContent }
                } else {
                    // Die Bilder geben nach, damit Preise und Bedingungen in jeder Sprache ganz zu sehen sind. Reicht auch das nicht, rollt alles.
                    ViewThatFits(in: .vertical) {
                        page { content(165, showsTally: true) }
                        page { content(120, showsTally: true) }
                        page { content(120, showsTally: false) }
                        page { content(84, showsTally: false) }
                        scrolling { content(120, showsTally: true) }
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .safeAreaInset(edge: .bottom, spacing: 0) { if big { largeFoot } else { foot } }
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

    private func page(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0, content: content)
            .jkEnds(edge)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 16)
    }

    private func scrolling(@ViewBuilder _ content: () -> some View) -> some View {
        ScrollView { page(content) }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(ScreenshotSupport.scrolled ? .bottom : .top)
    }

    // MARK: Übliche Schrift

    @ViewBuilder private func content(_ height: CGFloat, showsTally: Bool) -> some View {
        pictures(height)
        Text(T("paywall.headline")).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 18).accessibilityAddTraits(.isHeader)
        Text(T("paywall.sub")).jk(16).lineSpacing(3).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
        if showsTally { SeatTallySample().padding(.top, 12) }
        planList.padding(.top, 16)
        Text(T("pay.free")).jk(15).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
        if let reminderText { Text(reminderText).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 4) }
    }

    /// Zwei Reviere nebeneinander; Beispiele tragen das Wort „Beispiel“.
    private func pictures(_ height: CGFloat) -> some View {
        let own = revier.map { r in facilities.filter { $0.kind.isSeat && $0.belongs(to: r, known: reviere) }.map { SeatMark($0) } }
        let sampleWind = wind.direction ?? .sw
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .top, spacing: 33) {
                ground(revier?.boundary ?? SampleGround.boundary, own ?? SampleGround.seats, revier == nil ? sampleWind : wind.direction,
                       name: revier?.name ?? T("demo.revier"), isExample: revier == nil, height: height)
                ground(SampleGround.neighbour, SampleGround.neighbourSeats, sampleWind, name: T("demo.revier2"), isExample: true, height: height)
            }
            MapCredit()
        }
        .accessibilityHidden(true)
    }

    private func ground(_ boundary: [Coord], _ seats: [SeatMark], _ wind: WindDir?, name: String, isExample: Bool, height: CGFloat) -> some View {
        let label = Text(name).fontWeight(.semibold).foregroundColor(AppRecipe.ink)
            + Text(isExample ? " " + T("map.example") : "").foregroundColor(AppRecipe.muted)
        return VStack(spacing: 8) {
            RevierCutout(boundary: boundary, seats: seats, wind: wind, strength: self.wind.strength, markRadius: 8.5)
                .frame(height: height)
            label.jk(15).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private var foot: some View {
        VStack(spacing: 8) {
            buyButton
            finePrint(center: true)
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

    // MARK: Sehr große Schrift

    /// Kein Bild; beide Preise stehen im ersten Blick, danach rollt alles Übrige.
    @ViewBuilder private var largeContent: some View {
        Text(T("paywall.headline")).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
        planList.padding(.top, 12)
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.b.unlimited"))
            Text(T("paywall.b.wind"))
            Text(T("paywall.b.export"))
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

    @ViewBuilder private var planList: some View {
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
            VStack(spacing: 10) { ForEach(plans) { planRow($0) } }
        }
    }

    private func planRow(_ plan: PremiumPlan) -> some View {
        let isSelected = plan.id == selected?.id
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            Group {
                if big { largePlan(plan, isSelected) } else { smallPlan(plan, isSelected) }
            }
            .foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(isSelected ? AppRecipe.ink : AppRecipe.hairline, lineWidth: isSelected ? 2 : 1.5)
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
                Text(plan.title).jk(16, .semibold)
                Text(plan.perMonth.map { T("pay.perMonth", $0) } ?? T("pay.cancel")).jk(13).foregroundStyle(AppRecipe.muted)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                Text(plan.price).jk(22)
                Text(plan.perPeriod).jk(13).foregroundStyle(AppRecipe.muted)
            }
        }
    }

    private func largePlan(_ plan: PremiumPlan, _ isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(plan.title).jk(20, .semibold)
                Spacer(minLength: 0)
                radio(isSelected, 32)
            }
            Text(plan.price).jk(26, .light)
            Text(plan.perMonth.map { plan.perPeriod + ", " + T("pay.perMonth", $0) } ?? plan.perPeriod).jk(16).foregroundStyle(AppRecipe.muted)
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
                ProgressView().tint(AppRecipe.onInk)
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

/// „Strecke je Sitz“ als kleines Bild: ein Balken je Sitz, darunter der Hochsitz. Beispielzahlen, darum steht „Beispiel“ dabei.
private struct SeatTallySample: View {
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(T("paywall.b.wind")).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("map.example")).jk(13).foregroundStyle(AppRecipe.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 16) {
                ForEach([6, 4, 3, 1], id: \.self) { count in
                    VStack(spacing: 3) {
                        Capsule().fill(AppRecipe.ink).frame(width: 6, height: CGFloat(count) * 4)
                        SeatIcon(size: 19).foregroundStyle(AppRecipe.ink)
                    }
                }
            }
            .accessibilityHidden(true)
        }
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }
}
