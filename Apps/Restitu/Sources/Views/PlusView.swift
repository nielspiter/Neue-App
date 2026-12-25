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
    /// Jahrespreis als Zahl, nur in Euro: für die Beispielrechnung auf dem Blatt.
    var euroPerYear: Double?
    var trialDays = 0
    var product: Product?

    var title: String { T(isYearly ? "plus.yearly" : "plus.monthly") }
    var button: String { trialDays > 0 ? T("plus.try", trialDays) : T("plus.start") }

    /// Die eine Zeile unter dem Knopf: erster Tag der Abbuchung, Betrag, kündbar.
    func chargeLine(now: Date = .now, calendar: Calendar = .current) -> String {
        guard trialDays > 0 else { return T(isYearly ? "plus.charge.yearly" : "plus.charge.monthly", price) }
        let day = calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("plus.charge.trial", day.longDay, price)
    }
}

/// Die Rechnung auf dem Blatt: was von einer Beispiel-Entschädigung bleibt.
enum PlusBill {
    static let example = 400.0
    static var withPortal: Double { example - Commission.saved(on: example) }
    /// Selbst gefordert, abzüglich eines Jahres Restitu Plus.
    static func withPlus(yearly: Double) -> Double { example - yearly }
}

/// Bezahlseite. Das Bild ist ein Blatt mit einer ehrlichen Rechnung: Der Preis des Abos ist schon abgezogen. Fest unten
/// stehen nur der Knopf und eine Zeile mit der ersten Abbuchung; alles andere rollt mit. Käufe laufen über `core.purchases`.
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("paywall.headline")).font(Typo.head(32)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.trailing, 48)
                    Text(T("paywall.sub")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                bill
                    .padding(.horizontal, 20).padding(.vertical, 22)
                    .frame(maxWidth: .infinity)
                    .background(Palette.desk)
                    .padding(.top, 20)
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(["plus.b.cases", "paywall.b.letters", "paywall.b.lists"], id: \.self) { key in
                            Text(T(key)).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                        }
                    }
                    planList
                    smallPrint
                    links
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 28)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { buyBar }
        .overlay(alignment: .topTrailing) { closeButton }
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.paper, in: Circle())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("plusClose")
        .padding(.top, 8).padding(.trailing, 10)
    }

    // MARK: Die Rechnung

    private var bill: some View {
        let yearly = plans.first(where: \.isYearly)
        return VStack(alignment: .leading, spacing: 14) {
            Text(T("plus.bill.title", PlusBill.example.money())).font(Typo.serif(15)).foregroundStyle(Palette.muted)
            billRow(T("plus.bill.portal"), PlusBill.withPortal.money(), big: false)
            Rectangle().fill(Palette.muted).frame(height: 1)
            if let price = yearly?.euroPerYear, let yearly {
                billRow(T("plus.bill.self", yearly.price), PlusBill.withPlus(yearly: price).money(), big: true)
            } else {
                // Preis noch nicht da oder in anderer Währung: nichts abziehen, aber sagen, dass er dazukommt.
                billRow(T("plus.bill.selfOpen"), PlusBill.example.money(), big: true)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(22)
        .paperSheet()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plusBill")
    }

    private func billRow(_ label: String, _ value: String, big: Bool) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
        return layout {
            Text(label).font(Typo.serif(17)).foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value).font(Typo.serif(big ? 30 : 17, big ? .bold : .regular)).monospacedDigit().foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .layoutPriority(1)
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
                ForEach(plans) { planRow($0) }
                Rectangle().fill(Palette.line).frame(height: 1)
            }
        }
    }

    private func planRow(_ plan: PlusPlan) -> some View {
        let on = plan.id == selected?.id
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            HStack(spacing: 14) {
                Circle().strokeBorder(on ? Palette.accent : Palette.muted, lineWidth: on ? 7 : 1.5)
                    .frame(width: 22, height: 22)
                    .accessibilityHidden(true)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        planName(plan).lineLimit(1)
                        Spacer(minLength: 8)
                        planPrice(plan).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 4) { planName(plan); planPrice(plan) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(plan.isYearly ? "planYearly" : "planMonthly")
    }

    private func planName(_ plan: PlusPlan) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(plan.title).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
            if let perMonth = plan.perMonth {
                Text(T("plus.perMonth", perMonth)).font(Typo.text(15, .regular, .subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
            }
        }
    }

    private func planPrice(_ plan: PlusPlan) -> some View {
        Text(plan.price).font(Typo.text(17, .semibold, .body)).monospacedDigit().foregroundStyle(Palette.ink)
    }

    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.free")).foregroundStyle(Palette.ink)
            if let reminderText { Text(reminderText) }
            Text(T("plus.source"))
            if selected != nil { Text(T("plus.renews")) }
            if showsSamples { Text(T("plus.samples")) }
        }
        .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { linkButtons }
            VStack(alignment: .leading, spacing: 0) { linkButtons }
        }
        .font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
    }

    @ViewBuilder private var linkButtons: some View {
        link(T("plus.restore")) { Task { await restore() } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
            .buttonStyle(.plain)
    }

    // MARK: Fuß

    private var buyBar: some View {
        VStack(spacing: 8) {
            Button { Task { await buy() } } label: {
                Group {
                    if isBuying {
                        ProgressView().tint(Palette.onAccent)
                    } else {
                        Text(selected?.button ?? T("plus.start")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.onAccent)
                            .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Palette.accent.opacity(selected == nil ? 0.4 : 1), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(selected == nil || isBuying)
            .accessibilityIdentifier("plusBuy")
            if let selected {
                Text(selected.chargeLine()).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
                    .accessibilityIdentifier("plusCharge")
            }
        }
        // Der Fuß bleibt auch bei größter Schrift unter einem Viertel der Höhe.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 20)
        .padding(.top, 10).padding(.bottom, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper)
        .overlay(alignment: .top) {
            LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
        }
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
