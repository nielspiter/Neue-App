import SwiftUI
import PhotoCore

// Design „Schaufenster“, zweite Reihe der Seiten: Einnahmen, „Angebot prüfen“ und die Liste zum Eintragen eines Verkaufs in der
// Sprache der Startseite: dünne große Zahl, Zeilen mit feiner Linie, ein schwarzer Knopf unten, keine grauen Kästen.

/// Einnahmen: der Betrag des gewählten Zeitraums genau einmal, das Monatsziel als schmaler Balken, darunter die Verkäufe.
struct ShowcaseEarnings: View {
    let items: [ClosetItem]
    let months: [MonthEarning]
    let accuracy: OrientationAccuracy?
    let curve: [EarningPoint]
    /// Ziel je Monat; 0 = keines gespeichert.
    let goal: Double
    let onScan: () -> Void
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @State private var period: EarningsPeriod = .month
    @State private var showSellable = false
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
        earned >= goal ? T("show.goal.done", Money.format(goal, currency: currency))
            : T("show.goal.left", Money.format(goal - earned, currency: currency), Money.format(goal, currency: currency))
    }

    var body: some View {
        let style = SurfaceStyle.current
        let sales = Self.sales(items, period: period)
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SoldHeader(items: items, period: $period)
                    if typeSize.isAccessibilitySize { SoldCaption(period: period) }
                    if period == .month, goal > 0 { goalBar.padding(.top, 16) }
                    VStack(spacing: 0) {
                        ForEach(sales) { item in
                            NavigationLink { SellPlanView(item: item) } label: {
                                WareRow(item: item, content: StackRowContent(item: item, showPrice: showPrice))
                            }
                            .buttonStyle(.plain)
                            .padding(.vertical, 8)
                            if item.id != sales.last?.id { RowLine() }
                        }
                    }
                    .padding(.top, 20)
                    if sales.isEmpty {
                        Text(T(items.contains { $0.stage.isSold } ? "earn.period.empty" : "earn.noSalesYet"))
                            .font(.body).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    more.padding(.top, 32)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .onAppear {
                // Nur für Belegbilder (`-shotScrollTo accuracy | months`).
                guard let target = UserDefaults.standard.string(forKey: "shotScrollTo") else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target, anchor: .top) }
            }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                if EarningsOne.sellable(items).isEmpty {
                    Button(action: onScan) { Text(NewSurface.isOn ? T("scan.button.new") : T("scan.button")) }.buttonStyle(SurfaceSecondaryButtonStyle())
                } else {
                    Button { showSellable = true } label: { Text(T("earn3.sell")) }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                        .accessibilityIdentifier("enterSale")
                }
            }
        }
        .navigationTitle(T("tab.earnings"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showSellable) { SellableListView(items: items) }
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

    /// Monate, Orientierung und Verlauf: ruhig darunter, ohne Kästen.
    private var more: some View {
        let style = SurfaceStyle.current
        let sold = months.filter { $0.sold > 0 }
        let result = Selling.periodEarnings(items, period: period)
        return VStack(alignment: .leading, spacing: 28) {
            if sold.count >= 2 { monthRows(months).id("months") }
            if showPrice, let accuracy { AccuracyCard(accuracy: accuracy).id("accuracy") }
            if curve.count >= 2 { EarningsCurveCard(points: curve) }
            if result.soldCount > 0 {
                Text(result.hasProfit ? T("earn.period.profit.note", result.profitCount, result.soldCount) : T("earn.period.noCost"))
                    .font(.footnote).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .environment(\.plainCards, true)
    }

    /// Je Monat Name, schmaler Balken und Betrag; ein Monat ohne Verkauf bleibt als Lücke sichtbar.
    private func monthRows(_ months: [MonthEarning]) -> some View {
        let style = SurfaceStyle.current
        let currency = EarningsOne.currency(of: items).code
        let top = max(months.map(\.earned).max() ?? 1, 1)
        return VStack(alignment: .leading, spacing: 14) {
            Text(T("months.title")).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ForEach(months) { month in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(month.month.formatted(.dateTime.month(.wide).locale(AppLanguage.locale))).foregroundStyle(style.primaryText.color)
                        Spacer(minLength: 8)
                        Text(month.earned > 0 ? Money.format(month.earned, currency: currency) : T("months.none"))
                            .foregroundStyle(month.earned > 0 ? style.primaryText.color : style.secondaryText.color)
                    }
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    Capsule().fill(style.cardBorder.color).frame(height: 4)
                        .overlay(alignment: .leading) {
                            GeometryReader { proxy in
                                Capsule().fill(style.accent.color).frame(width: proxy.size.width * month.earned / top)
                            }
                        }
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// „Angebot prüfen“: was die Seite tut in einem Satz, darunter die letzten Ergebnisse als Zeilen, der Weg zum Foto als Knopf.
struct ShowcaseBargains: View {
    let history: [BargainCheck]
    let onCheck: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("bargain.hero.body")).font(.body).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if history.isEmpty { steps.padding(.top, 28) } else {
                    Text(T("bargain.history")).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 28).padding(.bottom, 4)
                    ForEach(history) { check in
                        NavigationLink { BargainCheckDetail(check: check) } label: { BargainRow(check: check) }
                            .buttonStyle(.plain)
                        if check.id != history.last?.id { RowLine() }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button(action: onCheck) { Text(T("bargain.scan")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("checkOffer")
            }
        }
    }

    private var steps: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 16) {
            Text(T("bargain.how")).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color).accessibilityAddTraits(.isHeader)
            ForEach(1...3, id: \.self) { step in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(verbatim: String(step)).font(.title3.weight(.light)).foregroundStyle(style.secondaryText.color)
                    Text(T("bargain.how.\(step)")).font(.body).foregroundStyle(style.primaryText.color)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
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
            VStack(alignment: .leading, spacing: 2) {
                Text(check.title).font(.body).foregroundStyle(style.primaryText.color)
                Text(BargainHistory.line(check)).font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !large { Spacer(minLength: 8) }
            VStack(alignment: large ? .leading : .trailing, spacing: 2) {
                Text(Money.format(check.asking, currency: check.estimate.currency)).font(.title3).foregroundStyle(style.primaryText.color)
                Text(check.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLanguage.locale)))
                    .font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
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
                Text(T(items.isEmpty ? "earn3.sell.none" : "earn3.sell.lead")).font(.body).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 12)
                ForEach(items) { item in
                    NavigationLink { SellPlanView(item: item, asksSold: true) } label: {
                        WareRow(item: item, content: StackRowContent(item: item, showPrice: showPrice))
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 8)
                    if item.id != items.last?.id { RowLine() }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .pageGround()
    }
}
