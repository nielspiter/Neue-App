import SwiftUI
import StoreKit
import PhotoCore

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    var perMonth: String?
    /// Jahrespreis als Zahl, nur in Euro: für die Beispielrechnung.
    var euroPerYear: Double?
    var trialDays = 0
    var product: Product?

    var title: String { T(isYearly ? "plus.yearly" : "plus.monthly") }
    /// „19,99 € im Jahr“: Der Zeitraum steht immer beim Preis.
    var priceLine: String { T(isYearly ? "plus.price.year" : "plus.price.month", price) }
    var button: String { trialDays > 0 ? T("plus.try", trialDays) : T("plus.start") }

    /// Die Zeile unter dem Knopf: Betrag und Zeitraum, erster Tag der Abbuchung, automatische Verlängerung, kündbar.
    func chargeLine(now: Date = .now, calendar: Calendar = .current) -> String {
        guard trialDays > 0 else { return T(isYearly ? "plus.charge.yearly" : "plus.charge.monthly", price) }
        let day = calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T(isYearly ? "plus.charge.trial.yearly" : "plus.charge.trial.monthly", day.longDay, price)
    }
}

/// Die Beispielrechnung: zwei Fälle je 400 € gleichzeitig. Ein einziger offener Fall ist gratis, dafür braucht niemand Plus.
enum PlusBill {
    static let example = 800.0
    static var withPortal: Double { example - Commission.saved(on: example) }
    /// Selbst gefordert, abzüglich eines Jahres Restitu Plus.
    static func withPlus(yearly: Double) -> Double { example - yearly }
}

/// Bezahlseite. Eine Aussage: zwei gerade Pfeile auf derselben Skala, selbst gefordert (Preis des Abos schon abgezogen) gegen
/// Portal. Unter beiden Preisen stehen der Knopf und die Zeile zu Abbuchung und Verlängerung. Käufe laufen über `core.purchases`.
@MainActor
struct RestituPlusView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var message: String?
    @State private var promise: Reminders.Promise = .none

    private var purchases: Purchases { core.purchases }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Reihenfolge in jeder Schriftgröße: Satz, Vergleich, beide Preise, Knopf, Rechtslinks, Leistungen. Alles rollt zusammen,
    /// nichts wird von einem festen Fuß verdeckt.
    var body: some View {
        NavigationStack {
            page
                .navigationTitle(T("paywall.headline"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { CloseButton(id: "plusClose", action: onClose) } }
        }
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("paywall.sub")).font(Typo.sentence()).sentenceStyle()
                    .padding(.top, 6)
                    .accessibilityIdentifier("plusSentence")
                comparison.padding(.top, 22)
                planList.padding(.top, 28)
                buyBlock.padding(.top, 14)
                links.padding(.top, big ? 8 : 2)
                benefits.padding(.top, 18)
                smallPrint.padding(.top, 18)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        // Nur für automatische Bildschirmfotos (`-shotBottom YES`): zeigt das untere Ende der Seite.
        .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotBottom") ? .bottom : nil)
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
    }

    // MARK: Die Rechnung

    /// Zwei Pfeile auf derselben Skala (volle Breite = der ganze Betrag). Ohne Euro-Preis (noch nicht geladen, andere Währung)
    /// wird nichts abgezogen, aber gesagt, dass er noch abgeht.
    private var comparison: some View {
        let yearly = plans.first(where: \.isYearly)
        let kept = yearly?.euroPerYear.map { PlusBill.withPlus(yearly: $0) }
        let note = kept == nil ? T("plus.bill.selfOpen") : T("plus.lane.after", yearly?.price ?? "")
        return VStack(alignment: .leading, spacing: 16) {
            Text(T("plus.compare", PlusBill.example.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            arrow(kept ?? PlusBill.example, note, Palette.accent, .semibold).accessibilityIdentifier("plusBill")
            arrow(PlusBill.withPortal, T("plus.bill.portal"), Palette.muted, .regular).accessibilityIdentifier("plusPortal")
        }
    }

    private func arrow(_ value: Double, _ note: String, _ color: Color, _ weight: Font.Weight) -> some View {
        let amount = Text(value.money()).font(Typo.fixed(28, weight, max: 36)).foregroundColor(Palette.ink)
        let label = Text(note).font(Typo.text(15, .regular, .subheadline)).foregroundColor(Palette.muted)
        return VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) { amount.lineLimit(1); label.lineLimit(1) }
                VStack(alignment: .leading, spacing: 0) { amount; label }
            }
            BackArrow(share: value / PlusBill.example).fill(color).frame(height: 30)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.money() + " " + note)
    }

    // MARK: Leistungen

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("plus.includes")).padding(.bottom, 4)
            ForEach(["plus.b.cases", "paywall.b.letters", "paywall.b.lists"], id: \.self) { key in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark").font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                        .frame(minWidth: 18).accessibilityHidden(true)
                    Text(T(key)).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.ink)
                }
                .padding(.vertical, 5)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(key == "plus.b.cases" ? "plusBenefit" : key)
            }
            Text(T("plus.free")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .padding(.top, 8)
                .accessibilityIdentifier("plusFree")
        }
    }

    // MARK: Tarife

    @ViewBuilder private var planList: some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(CoreText.current("paywall.unavailable")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    TextLink(title: CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                    if purchases.canUseDeveloperUnlock {
                        TextLink(title: T("plus.devUnlock")) { purchases.setDeveloperUnlock(true) }
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(plans) { plan in
                    Hairline()
                    planRow(plan)
                }
            }
        }
    }

    private func planRow(_ plan: PlusPlan) -> some View {
        let on = plan.id == selected?.id
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            HStack(spacing: 14) {
                RadioMark(isOn: on)
                if big {
                    // „19,99 € im Jahr“ sagt schon, welcher Tarif es ist.
                    planPrice(plan).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                } else {
                    ViewThatFits(in: .horizontal) {
                        planLine(plan, isOneLine: true)
                        planLine(plan, isOneLine: false)
                        VStack(alignment: .leading, spacing: 4) { planName(plan, isOneLine: false); planPrice(plan) }
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.vertical, 8)
            .frame(minHeight: big ? 68 : 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([plan.title, plan.priceLine, plan.perMonth.map { T("plus.perMonth", $0) } ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAction { selectedID = plan.id }
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(plan.isYearly ? "planYearly" : "planMonthly")
    }

    private func planLine(_ plan: PlusPlan, isOneLine: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            planName(plan, isOneLine: isOneLine)
            Spacer(minLength: 0)
            planPrice(plan).lineLimit(1)
        }
    }

    /// „Jährlich · 1,67 € im Monat“, bei wenig Platz untereinander.
    @ViewBuilder private func planName(_ plan: PlusPlan, isOneLine: Bool) -> some View {
        let name = Text(plan.title).font(Typo.text(17, .medium, .body)).foregroundColor(Palette.ink)
        if let month = plan.perMonth.map({ T("plus.perMonth", $0) }) {
            if isOneLine {
                (name + Text(" · " + month).font(Typo.text(15, .regular, .subheadline)).foregroundColor(Palette.muted)).lineLimit(1)
            } else {
                VStack(alignment: .leading, spacing: 1) {
                    name.lineLimit(1)
                    Text(month).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted).lineLimit(1)
                }
            }
        } else {
            name.lineLimit(1)
        }
    }

    private func planPrice(_ plan: PlusPlan) -> some View {
        Text(plan.priceLine).font(Typo.text(17, .semibold, .body)).monospacedDigit().foregroundStyle(Palette.ink)
    }

    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let reminderText { Text(reminderText) }
            Text(T("plus.source"))
            if selected != nil { Text(T("plus.renews")) }
            if showsSamples { Text(T("plus.samples")) }
        }
        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
    }

    @ViewBuilder private var links: some View {
        if big {
            VStack(alignment: .leading, spacing: 0) { linkButtons }
                .font(Typo.text(17)).foregroundStyle(Palette.accent)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    link(T("plus.restore")) { Task { await restore() } }
                    Spacer(minLength: 10)
                    link(T("plus.terms")) { openURL(core.config.legal.terms) }
                    Spacer(minLength: 10)
                    link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
                }
                VStack(alignment: .leading, spacing: 0) { linkButtons }
            }
            .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
        }
    }

    @ViewBuilder private var linkButtons: some View {
        link(T("plus.restore")) { Task { await restore() } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: big ? 52 : 44, alignment: .leading).contentShape(Rectangle()) }
            .buttonStyle(.plain)
    }

    // MARK: Kaufen

    private var buyBlock: some View {
        VStack(spacing: 8) {
            Button { Task { await buy() } } label: {
                Group {
                    if isBuying {
                        ProgressView().tint(Palette.onAccent)
                    } else {
                        Text(selected?.button ?? T("plus.start")).font(Typo.fixed(17, .semibold, max: 25)).foregroundStyle(Palette.onAccent)
                            .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: big ? 64 : 54)
                .background(Palette.accent.opacity(selected == nil ? 0.4 : 1), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(selected == nil || isBuying)
            .accessibilityIdentifier("plusBuy")
            if let selected {
                Text(selected.chargeLine()).font(Typo.fixed(13, max: 18)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("plusCharge")
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Preise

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
            return [
                PlusPlan(id: "yearly", isYearly: true, price: config.sampleYearlyPrice.money(), perMonth: (config.sampleYearlyPrice / 12).money(),
                         euroPerYear: config.sampleYearlyPrice, trialDays: config.trialDays),
                PlusPlan(id: "monthly", isYearly: false, price: config.sampleMonthlyPrice.money())
            ]
        }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            let isEuro = yearly.priceFormatStyle.currencyCode == "EUR"
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                   perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                   euroPerYear: isEuro ? NSDecimalNumber(decimal: yearly.price).doubleValue : nil,
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    // MARK: Erinnerung vor Ende der Gratis-Tage

    /// Zugesagt wird nur, was auch kommen kann.
    private var reminderText: String? {
        guard let days = selected?.trialDays, days > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: days)
        switch promise {
        case .sure: return String(format: CoreText.current("paywall.trialNote"), day)
        case .ifAllowed: return String(format: CoreText.current("paywall.trialNote.ask"), day)
        case .none: return nil
        }
    }

    private func buy() async {
        guard let plan = selected, let product = plan.product, !isBuying else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    let days = Double(Reminders.trialReminderDay(trialDays: plan.trialDays))
                    // Kennung ohne „restitu.“: Diese Erinnerung gehört nicht zu den Akten und bleibt beim Neuplanen stehen.
                    await Reminders.scheduleOnce(id: "core.trial", at: Date.now.addingTimeInterval(days * 86_400),
                                                 title: core.config.displayName, body: CoreText.current("trial.notification"))
                }
                onClose()
            case .pending: message = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            message = T("plus.failed")
        }
    }

    private func restore() async {
        let outcome = await purchases.restorePurchases()
        // Bei Erfolg schließt sich die Seite von selbst.
        if outcome == .restored { Haptics.success() } else { message = Self.restoreMessage(outcome) }
    }

    /// Was nach „Käufe wiederherstellen“ zu sagen ist. Wer selbst abbricht, bekommt keine Meldung.
    static func restoreMessage(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return CoreText.current("paywall.restore.unreachable")
        case .cancelled: return nil
        }
    }
}
