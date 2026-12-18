import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Eine Wache: Preis groß, Wunschpreis, Preistreppe (P4), Messpunkte mit Korrektur (P7), „Gekauft“ (P6).
struct WatchDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Bindable var watch: Watch
    @State private var checking = false
    @State private var showManual = false
    @State private var showBought = false
    @State private var targetText = ""
    @State private var shippingText = ""
    @State private var range: ChartRange = .all

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(watch.displayShop.upper).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(watch.title).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                }
                priceBlock
                targetBlock
                if let stats = watch.stats, stats.count >= 3 { StatsBlock(watch: watch, stats: stats) }
                if watch.marks.count >= 2 { stairsBlock }
                actions
                marksList
                Text(T("detail.disclaimer")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            .padding(20)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            targetText = watch.targetPrice.map { String(format: "%.2f", $0) } ?? ""
            shippingText = watch.shipping.map { String(format: "%.2f", $0) } ?? ""
        }
        .sheet(isPresented: $showManual) { ManualPriceSheet(watch: watch) }
        .sheet(isPresented: $showBought) { BoughtSheet(watch: watch) }
    }

    private var priceBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                    .font(Typo.price(52, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.6).lineLimit(1)
                TrendMark(trend: watch.trend)
                Spacer()
                // Ab 3 Messpunkten steht der Tiefstpreis in den Kennzahlen.
                if let low = watch.lowest, watch.marks.count == 2 {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(T("detail.lowest").upper).font(Typo.label).foregroundStyle(Palette.muted)
                        Text(low.money(watch.currency)).font(Typo.price(16, .semibold)).foregroundStyle(Palette.down)
                    }
                }
            }
            if let ship = watch.shipping, let total = watch.currentTotal {
                Text(ship > 0 ? T("detail.total", total.money(watch.currency), ship.money(watch.currency)) : T("detail.freeShipping"))
                    .font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            }
        }
    }

    /// Zeitraum-Knöpfe über der Preistreppe, dann die Treppe zum Wischen.
    private var stairsBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(ChartRange.allCases, id: \.self) { r in
                    Button { range = r } label: {
                        VStack(spacing: 5) {
                            Text(r.label.upper).font(Typo.label)
                            Rectangle().fill(range == r ? Palette.accent : Palette.hair).frame(height: range == r ? 2 : 1)
                        }
                        .foregroundStyle(range == r ? Palette.ink : Palette.muted)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(range == r ? .isSelected : [])
                }
            }
            PriceStairs(watch: watch, since: range.start(), interactive: true).frame(height: 214)
        }
    }

    private var targetBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("detail.target").upper).font(Typo.label).foregroundStyle(Palette.onMark)
                    .padding(.horizontal, 6).padding(.vertical, 3).background(Palette.mark)
                Spacer()
                TextField(T("detail.target"), text: $targetText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .font(Typo.price(22, .bold))
                    .frame(maxWidth: 150)
                    .onSubmit(saveTarget)
                    .onChange(of: targetText) { _, _ in saveTarget() }
                    .accessibilityIdentifier("targetField")
                Text(watch.currency).font(Typo.price(14, .regular)).foregroundStyle(Palette.muted)
            }
            if let base = watch.currentTotal {
                QuickTargets(base: base, currency: watch.currency, target: PriceParser.number(targetText)) { v in
                    targetText = String(format: "%.2f", v)
                }
            }
            PegelBar(fill: PriceRules.fill(current: watch.currentTotal, target: watch.targetPrice))
            if let gap = PriceRules.gap(current: watch.currentTotal, target: watch.targetPrice), gap > 0 {
                Text(T("detail.gap", gap.money(watch.currency))).font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            }
            HStack {
                Text(T("add.shipping").upper).font(Typo.label).foregroundStyle(Palette.muted)
                Spacer()
                TextField(T("add.shipping.placeholder"), text: $shippingText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .font(Typo.price(17, .semibold))
                    .frame(maxWidth: 150)
                    .onChange(of: shippingText) { _, _ in saveShipping() }
                    .accessibilityIdentifier("shippingField")
                Text(watch.currency).font(Typo.price(14, .regular)).foregroundStyle(Palette.muted)
            }
            .padding(.top, 6)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if watch.url != nil {
                BlockButton(title: checking ? T("detail.checking") : T("detail.check"), symbol: "arrow.clockwise") {
                    Task {
                        checking = true
                        await WatchService.check(watch)
                        try? context.save()
                        checking = false
                    }
                }
                .disabled(checking)
                if let url = watch.url {
                    BlockButton(title: T("detail.open"), symbol: "safari", filled: false) { openURL(url) }
                }
                if !watch.lastError.isEmpty {
                    Text(PriceRules.errorText(watch.lastError)).font(Typo.text(13, .medium)).foregroundStyle(Palette.up)
                }
                if let last = watch.lastCheck {
                    Text(T("status.checked", last.ago())).font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            HStack(spacing: 10) {
                BlockButton(title: T("detail.manual"), symbol: "pencil", filled: false) { showManual = true }
                BlockButton(title: T("detail.bought"), symbol: "bag", filled: false) { showBought = true }
            }
        }
    }

    private var marksList: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("detail.marks.count", watch.marks.count).upper).font(Typo.label).foregroundStyle(Palette.muted).padding(.bottom, 6)
            GaugeRule()
            ForEach(Array(watch.sortedMarks.reversed())) { m in
                HStack {
                    Text(m.date.dayAndTime).font(Typo.text(14)).foregroundStyle(Palette.ink)
                    Text(m.source.label).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.muted)
                    Spacer()
                    Text(m.price.money(watch.currency)).font(Typo.price(15, .semibold))
                    Button {
                        watch.marks.removeAll { $0.id == m.id }
                        try? context.save()
                    } label: { Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.muted) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("detail.removeMark"))
                }
                .padding(.vertical, 10)
                Rectangle().fill(Palette.hair).frame(height: 1)
            }
        }
    }

    private func saveTarget() {
        if let v = PriceParser.number(targetText) { watch.targetPrice = v; watch.notifiedPrice = nil }
        else if targetText.trimmingCharacters(in: .whitespaces).isEmpty { watch.targetPrice = nil }
        try? context.save()
    }

    private func saveShipping() {
        let v = PriceRules.shippingValue(shippingText)
        guard v != nil || shippingText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        if v != watch.shipping { watch.shipping = v; watch.notifiedPrice = nil }
        try? context.save()
    }
}

/// Zeitraum der Preistreppe.
enum ChartRange: CaseIterable {
    case month1, month3, all

    var label: String {
        switch self {
        case .month1: return T("chart.range.1m")
        case .month3: return T("chart.range.3m")
        case .all: return T("chart.range.all")
        }
    }

    func start(now: Date = Date(), calendar: Calendar = .current) -> Date? {
        switch self {
        case .month1: return calendar.date(byAdding: .month, value: -1, to: now)
        case .month3: return calendar.date(byAdding: .month, value: -3, to: now)
        case .all: return nil
        }
    }
}

/// Wunschpreis mit einem Tipp: −5 / −10 / −15 % vom heutigen Preis (mit Versand), jeweils mit der Ersparnis darunter.
struct QuickTargets: View {
    let base: Double
    let currency: String
    let target: Double?
    let pick: (Double) -> Void

    private static let steps: [Double] = [0.05, 0.10, 0.15]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                ForEach(Self.steps, id: \.self) { step in
                    let value = PriceRules.target(from: base, percentOff: step)
                    let on = target.map { abs($0 - value) < 0.005 } ?? false
                    Button { pick(value) } label: {
                        VStack(spacing: 2) {
                            Text("−" + step.percent).font(Typo.price(15, .bold))
                            Text("−" + (base - value).money(currency)).font(Typo.text(11.5, .medium, .caption))
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(on ? Palette.paper : Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(on ? Palette.ink : Palette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("target.quick.a11y", step.percent, value.money(currency)))
                }
            }
            if let target, target < base - 0.004 {
                Text(T("target.quick.saving", (base - target).money(currency)))
                    .font(Typo.text(13, .medium)).foregroundStyle(Palette.muted)
            }
        }
    }
}

/// Kennzahlen gegen Schein-Rabatte: Durchschnitt · Tiefster (vor X Tagen) · Höchster, dazu ein Satz zu heute.
struct StatsBlock: View {
    let watch: Watch
    let stats: PriceRules.Stats

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("stats.title").upper).font(Typo.label).foregroundStyle(Palette.muted)
            HStack(alignment: .top, spacing: 0) {
                cell(T("stats.avg"), stats.average.money(watch.currency), nil, Palette.ink)
                divider
                cell(T("stats.low"), stats.lowest.money(watch.currency), stats.lowestDate.daysAgo(), Palette.down)
                divider
                cell(T("stats.high"), stats.highest.money(watch.currency), nil, Palette.up)
            }
            .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
            if let dev = PriceRules.deviation(current: watch.current, average: stats.average) {
                sentence(dev)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var divider: some View { Rectangle().fill(Palette.hair).frame(width: 1).padding(.vertical, 8) }

    private func cell(_ label: String, _ value: String, _ note: String?, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.upper).font(Typo.label).foregroundStyle(Palette.muted)
            Text(value).font(Typo.price(15, .semibold)).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.6)
            if let note { Text(note).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.muted).lineLimit(1) }
        }
        .padding(.top, 8).padding(.horizontal, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func sentence(_ dev: Double) -> some View {
        if abs(dev) < 0.005 {
            Text(T("stats.today.same")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
        } else if dev < 0 {
            Text(T("stats.today.below", (-dev).percent)).font(Typo.text(15, .semibold)).foregroundStyle(Palette.down)
        } else {
            Text(T("stats.today.above", dev.percent)).font(Typo.text(15, .semibold)).foregroundStyle(Palette.up)
        }
    }
}

/// „Preistreppe“ (eigene Diagrammart): Stufen statt Linie, Tiefpunkt als Kästchen, Wunschpreis als gelbes Band.
struct PriceStairs: View {
    let watch: Watch
    /// Beginn des Zeitraums (`nil` = alles).
    var since: Date? = nil
    /// Wischen zeigt Datum und Preis (nur im Detail; in der Liste würde es mit dem Antippen kollidieren).
    var interactive = false
    @State private var selected: Date?

    /// Preis der Stufe am gewählten Datum (Treppe: der letzte Messpunkt davor).
    private func mark(at date: Date, in points: [PriceMark]) -> PriceMark? {
        points.last(where: { $0.date <= date }) ?? points.first
    }

    private func readout(_ date: Date, _ price: Double) -> Text {
        let day: Text = Text(date.shortDay + "  ·  ").font(Typo.text(13, .medium)).foregroundColor(Palette.muted)
        let value: Text = Text(price.money(watch.currency)).font(Typo.price(14, .bold)).foregroundColor(Palette.ink)
        return day + value
    }

    var body: some View {
        let marks = PriceRules.marks(watch.sortedMarks, since: since)
        let points = marks.count == 1 ? marks + [PriceMark(date: Date(), price: marks[0].price, source: marks[0].source)] : marks
        let hit = selected.flatMap { mark(at: $0, in: points) }
        VStack(alignment: .leading, spacing: 4) {
            if interactive {
                Group {
                    if let selected, let hit {
                        readout(selected, hit.price)
                    } else {
                        Text(T("chart.hint")).font(Typo.text(13, .medium)).foregroundStyle(Palette.muted)
                    }
                }
                .frame(height: 20, alignment: .leading)
            }
            Chart {
                if let t = watch.targetPrice {
                    RuleMark(y: .value(T("detail.target"), t))
                        .foregroundStyle(Palette.mark)
                        .lineStyle(StrokeStyle(lineWidth: 6))
                        .annotation(position: .top, alignment: .leading, spacing: 2) {
                            Text(T("chart.target", t.money(watch.currency)).upper)
                                .font(Typo.label).foregroundStyle(Palette.onMark)
                                .padding(.horizontal, 4).padding(.vertical, 1).background(Palette.mark)
                        }
                }
                ForEach(points) { m in
                    LineMark(x: .value("t", m.date), y: .value("€", m.price))
                        .interpolationMethod(.stepEnd)
                        .foregroundStyle(Palette.ink)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .square))
                }
                if let low = marks.min(by: { $0.price < $1.price }) {
                    PointMark(x: .value("t", low.date), y: .value("€", low.price))
                        .symbol(.square)
                        .symbolSize(70)
                        .foregroundStyle(Palette.down)
                }
                if let selected, let hit {
                    RuleMark(x: .value("t", selected))
                        .foregroundStyle(Palette.accent)
                        .lineStyle(StrokeStyle(lineWidth: 1.5))
                    PointMark(x: .value("t", selected), y: .value("€", hit.price))
                        .symbol(.square)
                        .symbolSize(50)
                        .foregroundStyle(Palette.accent)
                }
            }
            .chartXSelection(value: interactive ? $selected : Binding<Date?>.constant(nil))
            .chartYAxis { AxisMarks(position: .leading) { _ in
                AxisGridLine().foregroundStyle(Palette.hair)
                AxisValueLabel()
            } }
            .chartXAxis { AxisMarks(values: .automatic(desiredCount: 3)) { _ in AxisValueLabel(format: .dateTime.day().month(.abbreviated)) } }
            .accessibilityLabel(T("detail.chart"))
        }
    }
}

/// Preis von Hand eintragen oder korrigieren (P7: „Preis stimmt nicht“).
struct ManualPriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let watch: Watch
    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("add.price"), text: $text).keyboardType(.decimalPad).font(Typo.price(22))
                Text(T("manual.hint")).font(Typo.text(13)).foregroundStyle(Palette.muted)
            }
            .navigationTitle(T("detail.manual"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        if let v = PriceParser.number(text) {
                            watch.add(price: v, source: .manual)
                            Task { await WatchService.notifyIfNeeded(watch, price: v) }
                            try? context.save()
                        }
                        dismiss()
                    }
                    .disabled(PriceParser.number(text) == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

/// Gekauft: Preis, Datum, Frist → Nachkauf-Wache (P6).
struct BoughtSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    let watch: Watch
    @State private var price = ""
    @State private var date = Date()
    @State private var days = PriceRules.defaultDeadlineDays

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("bought.price"), text: $price).keyboardType(.decimalPad).font(Typo.price(22))
                    DatePicker(T("bought.date"), selection: $date, displayedComponents: .date)
                    Stepper(T("bought.days", days), value: $days, in: 1...365)
                } footer: {
                    Text(T("bought.hint")).font(Typo.text(13))
                }
            }
            .navigationTitle(T("detail.bought"))
            .onAppear { price = watch.current.map { String(format: "%.2f", $0) } ?? "" }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        watch.purchasedAt = date
                        watch.purchasePrice = PriceParser.number(price) ?? watch.current
                        watch.deadline = Calendar.current.date(byAdding: .day, value: days, to: date)
                        watch.notifiedPrice = nil
                        try? context.save()
                        Haptics.success()
                        dismiss()
                        nav.tab = .bought
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
