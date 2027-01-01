import StoreKit
import SwiftUI
import PhotoCore

/// Bezahlseite der App. Auf großen iPhones in normaler Schrift die gemeinsame Seite des Kerns, auf dem kleinen iPhone (SE: 647 Punkte
/// ohne Statuszeile) und in größter Schrift eine eigene Fassung: Beide Abos und der Knopf sind dort ohne Rollen zu sehen.
struct AppPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { geo in
            if typeSize.isAccessibilitySize || geo.size.height < 700 {
                SmallPaywall(onClose: onClose)
            } else {
                PaywallView(content: core.paywall, onClose: onClose)
            }
        }
        .screenBackground()
    }
}

/// Text des Kerns mit eingesetzten Werten.
private func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: TextLanguage.numbers, arguments: args)
}

/// Ein Abo, wie es die kleine Bezahlseite zeigt. Preise kommen immer von Apple; Beispielpreise gibt es nur auf Bildschirmfotos.
struct SmallPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    let trialDays: Int
    let product: Product?

    var name: String { CoreText.current(isYearly ? "plan.yearly" : "plan.monthly") }
    var period: String { CoreText.current(isYearly ? "period.year" : "period.month") }
    /// „14,99 € pro Jahr“
    var priceText: String { coreText("paywall.cta.price", price, period) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = period
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung.
    func terms(now: Date) -> String {
        guard trialDays > 0 else { return coreText("paywall.fine.plain", price, period) }
        let day: Date = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
        return coreText("paywall.fine.trialDate", trialDays, day.inTextLanguage(), price, period)
    }

    /// Jahr zuerst; leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [SmallPlan] {
        if showsSamples(purchases) { return samples(purchases.config) }
        var list: [SmallPlan] = []
        if let yearly = purchases.yearly {
            list.append(SmallPlan(id: yearly.id, isYearly: true, price: yearly.textPrice, trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            list.append(SmallPlan(id: monthly.id, isYearly: false, price: monthly.textPrice, trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return list
    }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert; wie im Kern.
    @MainActor
    private static func showsSamples(_ purchases: Purchases) -> Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        if purchases.products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return purchases.products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    static func samples(_ config: SubscriptionConfig) -> [SmallPlan] {
        let yearly: String = Money.format(config.sampleYearlyPrice, cents: true)
        let monthly: String = Money.format(config.sampleMonthlyPrice, cents: true)
        return [
            SmallPlan(id: "sample.year", isYearly: true, price: yearly, trialDays: config.trialDays, product: nil),
            SmallPlan(id: "sample.month", isYearly: false, price: monthly, trialDays: 0, product: nil)
        ]
    }
}

/// Titel, Schließen, beide Abos und der Knopf stehen fest, dazwischen rollt der Rest.
private struct SmallPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBusy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    private static let margin: CGFloat = 22
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let plans: [SmallPlan] = SmallPlan.all(core.purchases)
        let selected: SmallPlan? = plans.first { $0.id == selectedID } ?? plans.first
        VStack(spacing: 0) {
            header
            WholeBlocksScroll { details(selected) }
            foot(plans, selected)
        }
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: Text(notice.message), dismissButton: .cancel(Text(CoreText.current("common.ok"))))
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                Haptics.tap()
                onClose()
            } label: {
                // Feste Größe: Das Kreuz wächst nicht aus seinem Kreis.
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.readableSecondary)
                    .frame(width: 44, height: 44)
                    .background(.thinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(CoreText.current("common.close"))
            Text(core.paywall.headline)
                .font(theme.heading(.title2))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Self.margin)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: Was dazukommt und was gratis bleibt

    @ViewBuilder
    private func details(_ selected: SmallPlan?) -> some View {
        Group {
            if isLarge {
                // Größte Schrift: Die Bedingungen stehen zuerst, gleich über den Preisen.
                if let selected { note(selected.terms(now: CoreClock.now)).padding(.top, 8) }
                if let text = reminder(selected) { note(text).padding(.top, 6) }
            }
            if let sub = core.paywall.subheadline {
                Text(sub).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, isLarge ? 20 : 4)
            }
            if !isLarge, let text = reminder(selected) { note(text).padding(.top, 8) }
            columnHead.padding(.top, isLarge ? 16 : 6)
            ForEach(core.paywall.benefits) { benefit in benefitRow(benefit) }
        }
        .padding(.horizontal, Self.margin)
        if isLarge {
            VStack(alignment: .leading, spacing: 0) { linkButtons }
                .padding(.horizontal, Self.margin)
                .padding(.vertical, 12)
        } else {
            Color.clear.frame(height: 6)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.footnote))
            .foregroundStyle(Color.readableSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var columnHead: some View {
        HStack(spacing: 8) {
            Spacer(minLength: 0)
            column { Text(CoreText.current("paywall.col.free")).foregroundStyle(Color.readableSecondary) }
            column { Text(CoreText.current("paywall.col.premium")) }
        }
        .font(theme.font(.caption, weight: .semibold))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
    }

    /// Links der Vorteil, rechts, was es gratis und mit Abo gibt.
    private func benefitRow(_ benefit: PaywallBenefit) -> some View {
        HStack(spacing: 8) {
            Text(benefit.text)
                .font(theme.font(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            column { Text(benefit.freeValue ?? "–").foregroundStyle(Color.readableSecondary) }
            column { Text(benefit.premiumValue ?? "✓") }
        }
        .font(theme.font(.subheadline, weight: .semibold))
        .padding(.vertical, 7)
        .overlay(alignment: .top) { Divider() }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
    }

    private func column<Value: View>(@ViewBuilder _ value: () -> Value) -> some View {
        value()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: 62)
    }

    // MARK: Abos und Knopf

    private func foot(_ plans: [SmallPlan], _ selected: SmallPlan?) -> some View {
        VStack(spacing: 0) {
            Divider()
            VStack(spacing: 8) {
                planList(plans, selected)
                if !isLarge, let selected { note(selected.terms(now: CoreClock.now)) }
                buyButton(selected)
                // Größte Schrift: Betrag und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                if isLarge, let selected {
                    Text(selected.renewalLine)
                        .font(theme.font(.footnote))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("paywall.renewal")
                }
                if !isLarge {
                    HStack(spacing: 8) { linkButtons }.padding(.top, -6)
                }
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Self.margin)
            .padding(.top, 8)
            .padding(.bottom, isLarge ? 10 : 0)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(Color(uiColor: .systemBackground))
    }

    @ViewBuilder
    private func planList(_ plans: [SmallPlan], _ selected: SmallPlan?) -> some View {
        if !plans.isEmpty {
            ForEach(plans) { plan in row(plan, isOn: plan.id == selected?.id) }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 120)
        } else {
            note(CoreText.current("paywall.unavailable"))
            Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }
                .buttonStyle(.secondary)
            if core.purchases.canUseDeveloperUnlock {
                Button(CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                    .font(.footnote)
                    .frame(minHeight: 44)
            }
        }
    }

    /// Der volle Preis, darunter Name und Gratis-Tage in einer Zeile: So passen beide Abos und der Knopf auf jedes iPhone.
    private func row(_ plan: SmallPlan, isOn: Bool) -> some View {
        let trial: String = plan.trialDays > 0 ? ", " + coreText("plan.trialShort", plan.trialDays) : ""
        return Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            HStack(spacing: 14) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isOn ? theme.accent : Color.readableSecondary)
                VStack(alignment: .leading, spacing: 0) {
                    Text(plan.priceText).font(theme.font(.body, weight: .semibold)).monospacedDigit()
                    Text(plan.name + trial).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .cardSurface(selected: isOn)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func buyButton(_ plan: SmallPlan?) -> some View {
        let days: Int = plan?.trialDays ?? 0
        let title: String = days > 0 ? coreText("paywall.cta.trial", days) : CoreText.current("paywall.cta.start")
        return Button { Task { await buy(plan) } } label: {
            if isBusy {
                ProgressView().tint(theme.onAccent)
            } else {
                Text(title)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 6)
            }
        }
        .buttonStyle(.primary)
        .disabled(plan == nil || isBusy)
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann.
    private func reminder(_ plan: SmallPlan?) -> String? {
        guard let plan, plan.trialDays > 1 else { return nil }
        let day: Int = Reminders.trialReminderDay(trialDays: plan.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    /// Kurze Wörter, damit alle drei in eine Zeile passen; VoiceOver liest die vollen.
    @ViewBuilder
    private var linkButtons: some View {
        link(T("pay.link.restore"), spoken: "paywall.restore") { Task { await restore() } }
        if !isLarge { Spacer(minLength: 0) }
        link(T("pay.link.terms"), spoken: "paywall.terms") { openURL(core.config.legal.terms) }
        if !isLarge { Spacer(minLength: 0) }
        link(CoreText.current("paywall.privacy"), spoken: "paywall.privacy") { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, spoken: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? theme.font(.body) : theme.font(.caption, weight: .medium))
                .foregroundStyle(Color.readableSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
        .accessibilityLabel(CoreText.current(spoken))
    }

    // MARK: Kauf

    private func buy(_ plan: SmallPlan?) async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard let plan, let product = plan.product, !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    // Kennung wie im Kern: Es gibt nie zwei Erinnerungen an denselben Gratis-Test.
                    await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: plan.trialDays), hour: 10,
                                                 title: core.config.displayName, body: CoreText.current("trial.notification"))
                }
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
        }
    }

    private func restore() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }
        switch await core.purchases.restorePurchases() {
        case .restored: Haptics.success()
        case let outcome:
            if let note = RestoreNote.failed(outcome) { notice = Notice(title: note.title, message: note.text) }
        }
    }
}

/// Was nach „Käufe wiederherstellen“ dasteht. „Kein Abo“ nur, wenn der App Store geantwortet hat: Ohne Netz ist das offen.
enum RestoreNote {
    /// `nil`: wieder aktiv oder selbst abgebrochen.
    static func failed(_ outcome: Purchases.RestoreOutcome) -> (title: String, text: String)? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return (title: CoreText.current("paywall.restore.none.title"), text: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return (title: CoreText.current("paywall.error.title"), text: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
