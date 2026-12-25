import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Ein Abo auf der Bezahlseite: Betrag und Zeitraum genau so, wie Apple abbucht.
struct PlusOffer: Identifiable, Equatable {
    let id: String
    let titleKey: String
    let price: String
    let periodKey: String
    let trialDays: Int
    /// `nil` nur bei den Beispielpreisen der Bildschirmfotos.
    let product: Product?

    static func samples(_ config: SubscriptionConfig) -> [PlusOffer] {
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
        return [
            PlusOffer(id: "sample.yearly", titleKey: "plan.yearly", price: money(config.sampleYearlyPrice),
                      periodKey: "period.year", trialDays: config.trialDays, product: nil),
            PlusOffer(id: "sample.monthly", titleKey: "plan.monthly", price: money(config.sampleMonthlyPrice),
                      periodKey: "period.month", trialDays: 0, product: nil)
        ]
    }
}

/// Bezahlseite von Tintono Plus. Statt einer Vorteilsliste zeigt sie die Sache selbst: 30 Tage Nächte (sieben davon gefüllt,
/// weil gratis), einen Vergleich und das echte Protokollblatt. Wo es geht, aus den eigenen Einträgen.
/// Preis, Laufzeit, erste Abbuchung, Kündigung, Wiederherstellen und Schließen sind immer da.
struct PlusScreen: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var message: Message?
    @State private var promise: Reminders.Promise = .ifAllowed

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    private var purchases: Purchases { core.purchases }

    /// Text des Kerns in der Sprache der App (Knöpfe, Zeiträume, Fehlermeldungen).
    private func kern(_ key: String, _ args: CVarArg...) -> String {
        String(format: core.config.texts[key] ?? key, locale: AppSprache.locale, arguments: args)
    }

    /// Nur für Bildschirmfotos (`-showPaywall YES`): ohne Abos von Apple Beispielpreise, nie in der App aus dem App Store.
    private var showsSamples: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        if purchases.products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    private var offers: [PlusOffer] {
        if showsSamples { return PlusOffer.samples(purchases.config) }
        var result: [PlusOffer] = []
        if let yearly = purchases.yearly {
            result.append(PlusOffer(id: yearly.id, titleKey: "plan.yearly", price: yearly.displayPrice, periodKey: "period.year",
                                    trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusOffer(id: monthly.id, titleKey: "plan.monthly", price: monthly.displayPrice, periodKey: "period.month",
                                    trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusOffer? { offers.first { $0.id == selectedID } ?? offers.first }

    /// Bei großer Schrift bleibt unten nur der Knopf fest, der Rest scrollt mit.
    private var scrollsFinePrint: Bool { typeSize >= .xxLarge }

    var body: some View {
        let preview = PlusPreview.make(nights.map(\.facts), days: MonthOfNights.days)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("paywall.title")).padding(.top, 4)
                MonthOfNights(preview: preview).padding(.top, 18)
                legend.padding(.top, 8)
                samples(preview).padding(.top, 20)
                if preview.isExample {
                    Text(T("preview.example")).font(Typo.text(13)).foregroundStyle(Palette.muted).padding(.top, 8)
                }
                plans.padding(.top, 16)
                Text(T("paywall.free")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                if scrollsFinePrint { finePrint.padding(.top, 20) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .bottomAction {
            VStack(spacing: 8) {
                buyButton
                if !scrollsFinePrint { finePrint }
            }
        }
        .coversStatusBar()
        .nachtBackground()
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $message) { info in
            Alert(title: Text(info.title), message: Text(info.text), dismissButton: .cancel(Text(T("common.done"))))
        }
    }

    // MARK: Teile

    private var topBar: some View {
        ZStack {
            Text(T("paywall.headline")).font(Typo.scaled(15, weight: .regular, limit: 22)).foregroundStyle(Palette.muted)
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(kern("common.close"))
                Spacer()
            }
        }
        .padding(.horizontal, Metrics.side)
        .background(Palette.ground)
    }

    private var legend: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                legendPlus.fixedSize()
                Spacer(minLength: 12)
                legendFree.fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                legendFree
                legendPlus
            }
        }
    }

    private var legendPlus: some View {
        HStack(spacing: 8) {
            NightStroke(color: Palette.hollow, hollow: true).frame(width: 6, height: 14)
            Text(T("paywall.legend.plus")).foregroundStyle(Palette.muted)
        }
        .font(Typo.text(13))
    }

    private var legendFree: some View {
        HStack(spacing: 8) {
            NightStroke(color: Palette.accent).frame(width: 6, height: 14)
            Text(T("paywall.legend.free")).foregroundStyle(Palette.ink)
        }
        .font(Typo.text(13, bold: true))
    }

    /// Vergleich und Protokollblatt nebeneinander; bei sehr großer Schrift untereinander.
    private func samples(_ preview: PlusPreview) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 20))
        return layout {
            VStack(alignment: .leading, spacing: 8) {
                Group {
                    if let item = preview.comparison {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(item.note.title).font(Typo.text(15))
                            CompareBars(item: item, labelWidth: typeSize.isAccessibilitySize ? 96 : 40)
                        }
                    } else {
                        Text(T("trend.compare.empty")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
                caption(T("paywall.b.compare"))
            }
            VStack(alignment: .leading, spacing: 8) {
                ProtocolSheet(facts: preview.facts)
                caption(T("paywall.b.pdf"))
            }
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(Typo.text(14, bold: true)).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(kern("paywall.unavailable")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(kern("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(QuietButtonStyle())
                    if purchases.canUseDeveloperUnlock {
                        Button(kern("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(Typo.text(14)).tint(Palette.link)
                            .frame(minHeight: 44)
                    }
                }
            }
            .padding(.top, 8)
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in planRow(offer) }
            }
        }
    }

    private func planRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let price = Text(offer.price).font(Typo.text(17, bold: true))
        let per = Text(kern("plan.per", kern(offer.periodKey))).font(Typo.text(13))
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                Circle().strokeBorder(on ? Palette.accent : Palette.hollow, lineWidth: on ? 7 : 1.5).frame(width: 22, height: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(kern(offer.titleKey)).font(Typo.text(17, bold: true))
                    if offer.trialDays > 0 {
                        Text(kern("plan.trialNote", offer.trialDays)).font(Typo.text(14)).foregroundStyle(Palette.link)
                    }
                    if typeSize.isAccessibilitySize {
                        price
                        per.foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !typeSize.isAccessibilitySize {
                    VStack(alignment: .trailing, spacing: 2) {
                        price.monospacedDigit()
                        per.foregroundStyle(Palette.muted)
                    }
                    .fixedSize()
                }
            }
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 8)
            .frame(minHeight: 58)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Palette.onAccent)
            } else if let selected {
                TwoLineLabel(title: selected.trialDays > 0 ? kern("paywall.cta.trial", selected.trialDays) : kern("paywall.cta.start"),
                             detail: kern(selected.trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price",
                                          selected.price, kern(selected.periodKey)))
            } else {
                Text(kern("paywall.cta.start"))
            }
        }
        .buttonStyle(MainButtonStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .disabled(selected == nil || isBuying)
    }

    private var finePrint: some View {
        VStack(spacing: 0) {
            if let text = finePrintText {
                Text(text).font(Typo.text(12)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 22) { links }
                VStack(spacing: 0) { links }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var finePrintText: String? {
        guard let selected else { return nil }
        let period = kern(selected.periodKey)
        var parts: [String] = []
        if showsSamples { parts.append(kern("paywall.fine.sample")) }
        if selected.trialDays > 0 {
            let charge = Calendar.current.date(byAdding: .day, value: selected.trialDays, to: CoreClock.now) ?? CoreClock.now
            parts.append(kern("paywall.fine.trialDate", selected.trialDays, charge.local(date: .long, time: .omitted), selected.price, period))
            if selected.trialDays > 1 {
                let day = Reminders.trialReminderDay(trialDays: selected.trialDays)
                switch promise {
                case .sure: parts.append(kern("paywall.trialNote", day))
                case .ifAllowed: parts.append(kern("paywall.trialNote.ask", day))
                case .none: break
                }
            }
        } else {
            parts.append(kern("paywall.fine.plain", selected.price, period))
        }
        return parts.joined(separator: " ")
    }

    @ViewBuilder private var links: some View {
        Button { Task { await restore() } } label: { linkLabel(kern("paywall.restore")) }.disabled(isRestoring)
        Button { openURL(core.config.legal.terms) } label: { linkLabel(kern("paywall.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { linkLabel(kern("paywall.privacy")) }
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title).font(Typo.text(13)).foregroundStyle(Palette.muted)
            .lineLimit(1)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }

    // MARK: Kauf

    private func buy() async {
        // Beispielpreise lassen sich nicht kaufen.
        guard let offer = selected, let product = offer.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                await Self.remindBeforeTrialEnds(days: offer.trialDays)
                onClose()
            case .pending:
                message = Message(title: kern("paywall.pending.title"), text: kern("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            message = Message(title: kern("paywall.error.title"), text: error.localizedDescription)
        }
    }

    /// Zwei Tage vor Ende des Gratis-Tests, mit dem Weg zum Kündigen (gleiche Kennung wie im Kern).
    static func remindBeforeTrialEnds(days: Int, now: Date = .now) async {
        guard days > 1, await Reminders.requestPermission() else { return }
        let date = now.addingTimeInterval(TimeInterval(Reminders.trialReminderDay(trialDays: days)) * 86_400)
        await Reminders.scheduleOnce(id: "core.trial", at: date, title: "Tintono", body: T("core.trial.notification"))
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        switch await purchases.restorePurchases() {
        case .restored: Haptics.success()
        case .cancelled: break
        case .unreachable: message = Message(title: kern("paywall.error.title"), text: T("profile.restore.unreachable"))
        case .notFound: message = Message(title: kern("paywall.restore.none.title"), text: kern("paywall.restore.none.message"))
        }
    }
}
