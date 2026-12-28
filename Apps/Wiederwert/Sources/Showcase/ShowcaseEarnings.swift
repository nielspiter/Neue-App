import SwiftUI
import PhotoCore

// Design „Schaufenster“, zweite Reihe der Seiten: Einnahmen, „Angebot prüfen“ und die Liste zum Eintragen eines Verkaufs in der
// Sprache der Startseite: dünne große Zahl, Zeilen mit feiner Linie, ein schwarzer Knopf unten, keine grauen Kästen.

/// Einnahmen: der Betrag des gewählten Zeitraums genau einmal, das Monatsziel als schmaler Balken, darunter die Verkäufe.
struct ShowcaseEarnings: View {
    let items: [ClosetItem]
    let months: [MonthEarning]
    let accuracy: OrientationAccuracy?
    /// Ziel je Monat; 0 = keines gespeichert.
    let goal: Double
    let onScan: () -> Void
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @State private var period: EarningsPeriod = .month
    @State private var showSellable = false
    @State private var showNotes = false
    @State private var picksGoal = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Verkäufe des Zeitraums, neueste zuerst (dieselbe Regel wie `Selling.periodEarnings`).
    static func sales(_ items: [ClosetItem], period: EarningsPeriod, now: Date = .now, calendar: Calendar = .current) -> [ClosetItem] {
        let start = period.start(now: now, calendar: calendar), end = period.end(now: now, calendar: calendar)
        return items.filter { item in
            guard item.stage.isSold else { return false }
            guard let start, let end else { return true }
            guard let at = item.soldAt else { return false }
            return at >= start && at < end
        }
        .sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }
    }

    /// „noch 67 € bis 150 €“, nur im Monat und nur mit gespeichertem Ziel.
    static func goalText(earned: Double, goal: Double, currency: String) -> String {
        earned >= goal ? T("show.goal.done", Money.exact(goal, currency: currency))
            : T("show.goal.left", Money.exact(goal - earned, currency: currency), Money.exact(goal, currency: currency))
    }

    var body: some View {
        let style = SurfaceStyle.current
        let sales = Self.sales(items, period: period)
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SoldHeader(items: items, period: $period)
                    if typeSize.isAccessibilitySize { SoldCaption(period: period) }
                    if period == .month {
                        if goal > 0 { goalBar.padding(.top, 16) }
                        TextButton(T(goal > 0 ? "earn.goal.change" : "earn.goal.set"), strong: false) { picksGoal = true }
                            .accessibilityIdentifier("monthGoal")
                    }
                    VStack(spacing: 0) {
                        ForEach(sales) { item in
                            NavigationLink { SellPlanView(item: item) } label: {
                                WareRow(item: item, content: StackRowContent(item: item, showPrice: showPrice), plainPrice: true)
                            }
                            .buttonStyle(.plain)
                            .padding(.vertical, 6)
                        }
                    }
                    .padding(.top, 14)
                    if sales.isEmpty {
                        Text(T(items.contains { $0.stage.isSold } ? "earn.period.empty" : "earn.noSalesYet"))
                            .font(.body).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    more.padding(.top, 18)
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .onAppear {
                // Nur für Belegbilder: `-shotSellable YES` öffnet „Was hast du verkauft?“, `-shotScrollTo accuracy | months` rollt.
                if UserDefaults.standard.bool(forKey: "shotSellable") { showSellable = true }
                guard let target = UserDefaults.standard.string(forKey: "shotScrollTo") else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target, anchor: .top) }
            }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                if EarningsOne.sellable(items).isEmpty {
                    Button(action: onScan) { ButtonText(NewSurface.isOn ? T("scan.button.new") : T("scan.button")) }.buttonStyle(SurfaceSecondaryButtonStyle())
                } else {
                    Button { showSellable = true } label: { ButtonText(T("earn3.sell"), short: T("ads.fill")) }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                        .accessibilityIdentifier("enterSale")
                }
            }
        }
        .navigationTitle(T("tab.earnings"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showSellable) { SellableListView(items: items) }
        // FM3: Das Monatsziel steht hier, wo es wirkt, nicht mehr im Erststart.
        .confirmationDialog(T("q.month.title"), isPresented: $picksGoal, titleVisibility: .visible) {
            ForEach(MonthGoal.amounts, id: \.self) { amount in
                Button(T("q.month.amount", amount)) { MonthGoal.choose(amount) }
            }
            Button(T("q.month.none")) { MonthGoal.choose(nil) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("q.month.sub"))
        }
    }

    private var goalBar: some View {
        let style = SurfaceStyle.current
        let currency = EarningsOne.currency(of: items).code
        let earned = Selling.periodEarnings(items, period: .month).revenue
        return VStack(alignment: .leading, spacing: 8) {
            Capsule().fill(style.cardBorder.color).frame(height: 4)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule().fill(style.accent.color).frame(width: proxy.size.width * min(max(earned / goal, 0), 1))
                    }
                }
                .accessibilityHidden(true)
            Text(Self.goalText(earned: earned, goal: goal, currency: currency))
                .font(.subheadline).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Darunter höchstens ein Satz zur Schätzung (Einzelheiten nach dem Antippen) und, sobald es genug Verkäufe gibt, die Monate.
    private var more: some View {
        let result = Selling.periodEarnings(items, period: period)
        return VStack(alignment: .leading, spacing: 0) {
            if let line = Self.noteLine(accuracy: showPrice ? accuracy : nil, soldCount: result.soldCount) {
                DisclosureGroup(isExpanded: $showNotes) {
                    notes(result).padding(.top, 4)
                } label: {
                    Text(line).font(.body).foregroundStyle(SurfaceStyle.current.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .quietDisclosure()
                .padding(.vertical, 4)
                .overlay(alignment: .top) { RowLine() }
                .overlay(alignment: .bottom) { RowLine() }
                .id("accuracy")
            }
            if MonthChart.shows(months) { MonthChart(months: months, currency: EarningsOne.currency(of: items).code).padding(.top, 24).id("months") }
        }
    }

    /// „2 von 2 Verkäufen lagen in der Spanne“; ohne Schätzung nur, wie der Gewinn zustande kommt.
    static func noteLine(accuracy: OrientationAccuracy?, soldCount: Int) -> String? {
        if let accuracy {
            return accuracy.total == 1 ? T(accuracy.inRange == 1 ? "accuracy.one.in" : "accuracy.one.out")
                : T("accuracy.short", accuracy.inRange, accuracy.total)
        }
        return soldCount > 0 ? T("earn.period.profit") : nil
    }

    private func notes(_ result: PeriodEarnings) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if showPrice, let accuracy {
                Text(Selling.accuracyText(accuracy).detail)
                Text(T("accuracy.source"))
            }
            if result.soldCount > 0 {
                Text(result.hasProfit ? T("earn.period.profit.note", result.profitCount, result.soldCount) : T("earn.period.noCost"))
            }
        }
        .font(.subheadline).foregroundStyle(SurfaceStyle.current.secondaryText.color)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Erlös je Monat als schmale Säulen; der laufende Monat in Orchidee. Erst ab fünf Verkäufen in mindestens zwei Monaten, vorher
/// sagt ein Diagramm nichts. Sehr große Schrift: Zeilen mit Monat und Betrag.
struct MonthChart: View {
    let months: [MonthEarning]
    let currency: String
    @Environment(\.dynamicTypeSize) private var typeSize

    static func shows(_ months: [MonthEarning]) -> Bool {
        months.reduce(0) { $0 + $1.sold } >= 5 && months.filter { $0.sold > 0 }.count >= 2
    }

    private func amount(_ month: MonthEarning) -> String { month.earned > 0 ? Money.exact(month.earned, currency: currency) : T("months.none") }
    private func name(_ month: MonthEarning, _ width: Date.FormatStyle.Symbol.Month) -> String {
        month.month.formatted(.dateTime.month(width).locale(AppLanguage.locale))
    }

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 16) {
            Text(T("months.title")).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if typeSize.isAccessibilitySize { rows } else { columns }
        }
    }

    private var columns: some View {
        let style = SurfaceStyle.current
        let top = max(months.map(\.earned).max() ?? 1, 1)
        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(months) { month in
                let current = month.id == months.last?.id
                VStack(spacing: 6) {
                    Text(verbatim: month.earned > 0 ? Money.exact(month.earned, currency: currency) : " ")
                        .font(.footnote.weight(current ? .semibold : .regular)).foregroundStyle(current ? style.primaryText.color : style.secondaryText.color)
                        .fixedSize()
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(current ? style.accent.color : style.cardBorder.color)
                        .frame(width: 26, height: max(4, 104 * month.earned / top))
                    Text(verbatim: name(month, .abbreviated)).font(.footnote).foregroundStyle(style.secondaryText.color)
                        .fixedSize()
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(name(month, .wide))
                .accessibilityValue(amount(month))
            }
        }
    }

    private var rows: some View {
        let style = SurfaceStyle.current
        return ForEach(months) { month in
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: name(month, .wide)).foregroundStyle(style.secondaryText.color)
                Text(verbatim: amount(month)).foregroundStyle(style.primaryText.color)
            }
            .font(.body)
            .accessibilityElement(children: .combine)
        }
    }
}

/// „Angebot prüfen“: beim ersten Mal ein Beispiel mit dem verlangten Preis und drei kurze Schritte, später die letzten Ergebnisse als
/// Zeilen; der Weg zum Foto ist der Knopf.
struct ShowcaseBargains: View {
    let history: [BargainCheck]
    let onCheck: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if history.isEmpty { firstTime } else { recent }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button(action: onCheck) { ButtonText(T("bargain.scan"), short: T("bargain.scan.short")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("checkOffer")
            }
        }
    }

    private var firstTime: some View {
        let large = typeSize.isAccessibilitySize
        return FoldPage(range: 130...330, ownHeight: large, top: 4) {
            PhotoCorner(data: SamplePhoto.data("show-uhr"), label: Money.format(45), kind: .hero, height: large ? LargePhoto.limit : nil,
                        note: T("corner.asked"))
                .accessibilityHidden(true)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("bargain.how")).font(.title2.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                NumberedLines(lines: (1...3).map { T("bargain.how.\($0)") }, spacing: 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 24)
        } rest: {
            EmptyView()
        }
    }

    private var recent: some View {
        let style = SurfaceStyle.current
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("bargain.hero.body")).font(.body).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("bargain.history")).font(.title2.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 29).padding(.bottom, 6)
                ForEach(history) { check in
                    NavigationLink { BargainCheckDetail(check: check) } label: { BargainRow(check: check) }
                        .buttonStyle(.plain)
                    if check.id != history.last?.id { RowLine() }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }
}

/// Eine Prüfung als Zeile: Name und Abstand links, verlangter Preis und Tag rechts.
private struct BargainRow: View {
    let check: BargainCheck
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 3) {
                Text(check.title).font(.body).foregroundStyle(style.primaryText.color)
                Text(BargainHistory.line(check)).font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !large { Spacer(minLength: 8) }
            VStack(alignment: large ? .leading : .trailing, spacing: 3) {
                Text(Money.exact(check.asking, currency: check.estimate.currency)).font(.title3).foregroundStyle(style.primaryText.color)
                Text(check.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLanguage.locale)))
                    .font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 75, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Welches Teil wurde verkauft? Die Teile, die online sind, als Zeilen.
struct ShowcaseSellables: View {
    let items: [ClosetItem]
    @AppStorage(Selling.showPriceKey) private var showPrice = true

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !items.isEmpty {
                    Text(T("earn3.which")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.bottom, 4)
                }
                Text(T(items.isEmpty ? "earn3.sell.none" : "earn3.online")).font(.body).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 9)
                ForEach(items) { item in
                    NavigationLink { SellPlanView(item: item, asksSold: true) } label: {
                        WareRow(item: item, content: StackRowContent(item: item, showPrice: showPrice))
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 6)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .pageGround()
    }
}
