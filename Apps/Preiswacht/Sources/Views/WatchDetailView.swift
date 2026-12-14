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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(watch.displayShop.upper).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(watch.title).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                }
                priceBlock
                targetBlock
                if watch.marks.count >= 1 { PriceStairs(watch: watch).frame(height: 190) }
                actions
                marksList
                Text(T("detail.disclaimer")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            .padding(20)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { targetText = watch.targetPrice.map { String(format: "%.2f", $0) } ?? "" }
        .sheet(isPresented: $showManual) { ManualPriceSheet(watch: watch) }
        .sheet(isPresented: $showBought) { BoughtSheet(watch: watch) }
    }

    private var priceBlock: some View {
        HStack(alignment: .lastTextBaseline, spacing: 12) {
            Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                .font(Typo.price(52, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.6).lineLimit(1)
            TrendMark(trend: watch.trend)
            Spacer()
            if let low = watch.lowest, watch.marks.count > 1 {
                VStack(alignment: .trailing, spacing: 0) {
                    Text(T("detail.lowest").upper).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(low.money(watch.currency)).font(Typo.price(16, .semibold)).foregroundStyle(Palette.down)
                }
            }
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
            PegelBar(fill: PriceRules.fill(current: watch.current, target: watch.targetPrice))
            if let gap = PriceRules.gap(current: watch.current, target: watch.targetPrice), gap > 0 {
                Text(T("detail.gap", gap.money(watch.currency))).font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            }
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
            }
            HStack(spacing: 10) {
                BlockButton(title: T("detail.manual"), symbol: "pencil", filled: false) { showManual = true }
                BlockButton(title: T("detail.bought"), symbol: "bag", filled: false) { showBought = true }
            }
        }
    }

    private var marksList: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("detail.marks").upper).font(Typo.label).foregroundStyle(Palette.muted).padding(.bottom, 6)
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
}

/// „Preistreppe“ (eigene Diagrammart): Stufen statt Linie, Tiefpunkt als Kästchen, Wunschpreis als gelbes Band.
struct PriceStairs: View {
    let watch: Watch

    var body: some View {
        let marks = watch.sortedMarks
        let points = marks.count == 1 ? marks + [PriceMark(date: Date(), price: marks[0].price, source: marks[0].source)] : marks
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
        }
        .chartYAxis { AxisMarks(position: .leading) { _ in
            AxisGridLine().foregroundStyle(Palette.hair)
            AxisValueLabel()
        } }
        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 3)) { _ in AxisValueLabel(format: .dateTime.day().month(.abbreviated)) } }
        .accessibilityLabel(T("detail.chart"))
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
