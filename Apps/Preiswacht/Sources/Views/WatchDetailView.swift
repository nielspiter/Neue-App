import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Eine Wache (Design-Abnahme D2): Preis, Treppe, Wunschpreis mit Minus/Plus, eine Zeile Kennzahlen; danach Shops, Aktionen, Messpunkte.
struct WatchDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Bindable var watch: Watch
    @State private var checking = false
    @State private var showManual = false
    @State private var showBought = false
    @State private var input = ""
    @State private var editing: Edit?
    @State private var range: ChartRange = .all
    @State private var variantChoice: VariantChoice?

    /// Welcher Betrag gerade im Eingabefenster steht.
    private enum Edit { case target, shipping, shop }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(watch.displayShop).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(watch.title.isEmpty ? watch.displayShop : watch.title).font(Typo.head(24, .title)).foregroundStyle(Palette.ink)
                    priceBlock
                }
                if !watch.marks.isEmpty { stairsBlock }
                if !watch.isPurchased { targetBlock }
                if let stats = watch.stats, stats.count >= 2 { StatsLine(watch: watch, stats: stats) }
                shopsBlock
                actions
                marksList
                Text(T("detail.disclaimer")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            .padding(20)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .alert(editTitle, isPresented: Binding(get: { editing != nil }, set: { if !$0 { editing = nil } }), presenting: editing) { what in
            TextField(editTitle, text: $input).keyboardType(what == .shop ? .URL : .decimalPad)
            Button(T("action.cancel"), role: .cancel) {}
            Button(T("action.save")) { saveInput(what) }
        }
        .sheet(isPresented: $showManual) { ManualPriceSheet(watch: watch) }
        .sheet(isPresented: $showBought) { BoughtSheet(watch: watch) }
        .sheet(item: $variantChoice) { choice in
            VariantSheet(variants: choice.variants) { picked in choose(picked, for: choice.link) }
        }
    }

    private var priceBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                .font(Typo.price(56, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.6).lineLimit(1)
            if watch.isSoldOut {
                Text(T("status.soldOut")).font(Typo.text(14, .medium)).foregroundStyle(Palette.up)
            } else if let ship = watch.shipping, let total = watch.currentTotal {
                Text(ship > 0 ? T("detail.total", total.money(watch.currency), ship.money(watch.currency)) : T("detail.freeShipping"))
                    .font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            }
        }
    }

    /// Die Treppe zum Wischen, darunter die Zeitraum-Knöpfe.
    private var stairsBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            PriceStairs(watch: watch, since: range.start(), interactive: true).frame(height: 180)
            if watch.marks.count >= 3 {
                HStack(spacing: 0) {
                    ForEach(ChartRange.allCases, id: \.self) { r in
                        Button { range = r } label: {
                            Text(r.label).font(Typo.label)
                                .foregroundStyle(range == r ? Palette.accent : Palette.muted)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(range == r ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var targetBlock: some View {
        HStack(spacing: 10) {
            TargetTag(text: T("detail.target"))
            Spacer(minLength: 4)
            stepButton("minus", up: false)
            Button {
                input = watch.targetPrice.map(\.editable) ?? ""
                editing = .target
            } label: {
                Text(watch.targetPrice.map { $0.money(watch.currency) } ?? "–")
                    .font(Typo.price(20, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(minWidth: 92, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("target.edit.hint"))
            .accessibilityIdentifier("targetField")
            stepButton("plus", up: true)
        }
    }

    private func stepButton(_ symbol: String, up: Bool) -> some View {
        Button {
            guard let base = watch.targetPrice ?? watch.currentTotal else { return }
            Haptics.tick()
            setTarget(PriceRules.stepTarget(base, up: up))
        } label: {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.accent)
                .frame(width: 44, height: 44)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(up ? "target.plus" : "target.minus"))
        .accessibilityIdentifier(up ? "targetPlus" : "targetMinus")
    }

    /// Alle Shops zu diesem Produkt, günstigster lieferbarer oben; dazu Versand und „weiterer Shop“.
    private var shopsBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("shops.title")).font(Typo.label).foregroundStyle(Palette.muted).padding(.bottom, 6)
            GaugeRule()
            ForEach(watch.rankedLinks) { link in
                shopRow(link)
                GaugeRule()
            }
            Button {
                input = watch.shipping.map(\.editable) ?? ""
                editing = .shipping
            } label: {
                HStack {
                    Text(T("add.shipping")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                    Spacer()
                    Text(watch.shipping.map { $0.money(watch.currency) } ?? T("shops.shipping.unknown"))
                        .font(Typo.price(15, .regular)).foregroundStyle(Palette.muted)
                }
                .frame(minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("shippingField")
            GaugeRule()
            if !watch.isPurchased {
                Button {
                    input = ""
                    editing = .shop
                } label: {
                    Label(T("shops.add"), systemImage: "plus").font(Typo.text(15, .medium)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("addShop")
            }
        }
    }

    private func shopRow(_ link: ShopLink) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(link.displayShop).font(Typo.text(15, .medium)).foregroundStyle(Palette.ink).lineLimit(1)
                if link.error == "variants" {
                    Button(T("variant.choose")) { Task { await askVariant(link) } }
                        .font(Typo.text(14, .medium)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                } else if !link.error.isEmpty {
                    Text(PriceRules.errorText(link.error)).font(Typo.text(13)).foregroundStyle(Palette.up)
                } else if link.inStock == false {
                    Text(T("status.soldOut")).font(Typo.text(13)).foregroundStyle(Palette.up)
                } else if let at = link.checkedAt {
                    Text(T("status.checked", at.ago())).font(Typo.text(13)).foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 8)
            Text(link.price.map { $0.money(watch.currency) } ?? "–").font(Typo.price(15, .semibold)).foregroundStyle(Palette.ink)
            Menu {
                if let url = link.url { Button { openURL(url) } label: { Label(T("detail.open"), systemImage: "safari") } }
                Button(role: .destructive) {
                    watch.removeLink(link.id)
                    WatchService.settle(watch)
                    try? context.save()
                } label: { Label(T("shops.remove"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis").foregroundStyle(Palette.muted).frame(width: 44, height: 44)
            }
            .accessibilityLabel(link.displayShop)
        }
        .padding(.vertical, 4)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if watch.url != nil {
                BlockButton(title: checking ? T("detail.checking") : T("detail.check"), symbol: "arrow.clockwise") { Task { await checkNow() } }
                    .disabled(checking)
                if let url = watch.url {
                    BlockButton(title: T("detail.open"), symbol: "safari", filled: false) { openURL(url) }
                }
            }
            HStack(spacing: 10) {
                BlockButton(title: T("detail.manual"), symbol: "pencil", filled: false) { showManual = true }
                if !watch.isPurchased {
                    BlockButton(title: T("detail.bought"), symbol: "bag", filled: false) { showBought = true }
                }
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

    private var editTitle: String {
        switch editing {
        case .shipping: return T("add.shipping")
        case .shop: return T("shops.add")
        default: return T("detail.target")
        }
    }

    private func setTarget(_ value: Double?) {
        watch.targetPrice = value
        watch.notifiedPrice = nil
        try? context.save()
    }

    private func saveInput(_ what: Edit?) {
        let blank = input.trimmingCharacters(in: .whitespaces).isEmpty
        switch what {
        case .target:
            if let v = PriceParser.number(input) { setTarget(v) } else if blank { setTarget(nil) }
        case .shipping:
            let v = PriceRules.shippingValue(input)
            guard v != nil || blank else { return }
            watch.shipping = v
            watch.shippingFromShop = false
            watch.notifiedPrice = nil
            try? context.save()
        case .shop:
            if watch.addLink(input) {
                try? context.save()
                Task { await checkNow() }
            }
        case nil: break
        }
    }

    private func checkNow() async {
        checking = true
        await WatchService.check(watch)
        try? context.save()
        checking = false
    }

    /// Seite noch einmal laden und die Ausführungen zur Wahl stellen.
    private func askVariant(_ link: ShopLink) async {
        guard let url = link.url, let found = try? await PriceFetcher().fetch(url), found.needsChoice else { return await checkNow() }
        variantChoice = VariantChoice(link: link.id, variants: found.variants)
    }

    private func choose(_ variant: PriceParser.Variant, for link: UUID) {
        guard let i = watch.links.firstIndex(where: { $0.id == link }) else { return }
        watch.links[i].variantKey = variant.key
        try? context.save()
        Task { await checkNow() }
    }
}

/// Ausführungen einer Shop-Seite, zwischen denen der Nutzer wählen muss.
struct VariantChoice: Identifiable {
    let id = UUID()
    /// Betroffener Shop-Link (beim Anlegen noch ohne Bedeutung).
    var link = UUID()
    let variants: [PriceParser.Variant]
}

/// „Welche Ausführung?“ – die Seite nennt mehrere Preise, der Link sagt nicht, welche gemeint ist.
struct VariantSheet: View {
    @Environment(\.dismiss) private var dismiss
    let variants: [PriceParser.Variant]
    let pick: (PriceParser.Variant) -> Void

    var body: some View {
        NavigationStack {
            List(variants) { v in
                Button {
                    pick(v)
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(v.name.isEmpty ? v.key : v.name).font(Typo.text(16)).foregroundStyle(Palette.ink)
                            if v.inStock == false { Text(T("status.soldOut")).font(Typo.text(13)).foregroundStyle(Palette.up) }
                        }
                        Spacer()
                        Text(v.price.money(v.currency ?? "EUR")).font(Typo.price(16)).foregroundStyle(Palette.ink)
                    }
                    .frame(minHeight: 44)
                }
            }
            .navigationTitle(T("variant.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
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

/// Kennzahlen gegen Schein-Rabatte in einer Zeile: Tiefster · Durchschnitt · Höchster.
struct StatsLine: View {
    let watch: Watch
    let stats: PriceRules.Stats

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            cell(T("stats.low"), stats.lowest)
            cell(T("stats.avg"), stats.average)
            cell(T("stats.high"), stats.highest)
        }
        .accessibilityElement(children: .combine)
    }

    private func cell(_ label: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(Typo.label).foregroundStyle(Palette.muted)
            Text(value.money(watch.currency)).font(Typo.price(15, .semibold)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „Preistreppe“ (eigene Diagrammart): Stufen statt Linie, Wunschpreis als gelbe Linie mit Schild rechts daneben.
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

    /// Der Wunschpreis gilt mit Versand; die Treppe zeigt den Warenpreis, also wird der Versand hier abgezogen.
    private var target: Double? {
        watch.isPurchased ? nil : watch.targetPrice.map { max(0, $0 - max(0, watch.shipping ?? 0)) }
    }

    /// Messpunkte des Zeitraums, bis heute verlängert (seit der letzten Stufe hat sich nichts geändert).
    private var points: [PriceMark] {
        let marks = PriceRules.marks(watch.sortedMarks, since: since)
        guard let last = marks.last else { return [] }
        return marks + [PriceMark(date: max(Date(), last.date), price: last.price, source: last.source)]
    }

    var body: some View {
        let points = self.points
        let hit = selected.flatMap { mark(at: $0, in: points) }
        chart(points, hit: hit)
            .chartXSelection(value: interactive ? $selected : Binding<Date?>.constant(nil))
            .chartYScale(domain: .automatic(includesZero: false))
            .chartYAxis { yAxis }
            .chartXAxis { xAxis }
            .overlay(alignment: .topLeading) {
                if interactive, let selected, let hit {
                    readout(selected, hit.price).padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
            .accessibilityLabel(T("detail.chart"))
    }

    private func chart(_ points: [PriceMark], hit: PriceMark?) -> some View {
        Chart {
            if let target {
                RuleMark(y: .value(T("detail.target"), target))
                    .foregroundStyle(Palette.mark)
                    .lineStyle(StrokeStyle(lineWidth: 2))
            }
            ForEach(points) { m in
                LineMark(x: .value("t", m.date), y: .value("€", m.price))
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(Palette.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            if let last = points.last {
                PointMark(x: .value("t", last.date), y: .value("€", last.price))
                    .symbolSize(50)
                    .foregroundStyle(Palette.accent)
            }
            if let selected, let hit {
                RuleMark(x: .value("t", selected))
                    .foregroundStyle(Palette.accent)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
                PointMark(x: .value("t", selected), y: .value("€", hit.price))
                    .symbolSize(50)
                    .foregroundStyle(Palette.accent)
            }
        }
    }

    @AxisContentBuilder private var yAxis: some AxisContent {
        AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
            AxisGridLine().foregroundStyle(Palette.hair)
            AxisValueLabel()
        }
        // Das Schild steht rechts neben der Zeichenfläche, nie auf der Treppe.
        AxisMarks(position: .trailing, values: target.map { [$0] } ?? []) { _ in
            AxisValueLabel { TargetTag(text: (watch.targetPrice ?? 0).money(watch.currency)) }
        }
    }

    /// Drei Tage mit Abstand zum Rand, damit keine Beschriftung abgeschnitten wird.
    private var dayMarks: [Date] {
        guard let a = points.first?.date, let b = points.last?.date, b > a else { return [] }
        let span = b.timeIntervalSince(a)
        return [0.08, 0.4, 0.72].map { a.addingTimeInterval(span * $0) }
    }

    @AxisContentBuilder private var xAxis: some AxisContent {
        AxisMarks(values: dayMarks) { _ in
            AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(AppLang.locale))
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
    /// In welchem Shop gekauft: Nur dessen Preis zählt danach für die Erstattung.
    @State private var link: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("bought.price"), text: $price).keyboardType(.decimalPad).font(Typo.price(22))
                    DatePicker(T("bought.date"), selection: $date, displayedComponents: .date)
                    Stepper(T("bought.days", days), value: $days, in: 1...365)
                    if watch.links.count > 1 {
                        Picker(T("add.shop"), selection: $link) {
                            ForEach(watch.rankedLinks) { Text($0.displayShop).tag(Optional($0.id)) }
                        }
                    }
                } footer: {
                    Text(T("bought.hint")).font(Typo.text(13))
                }
            }
            .navigationTitle(T("detail.bought"))
            .onAppear {
                price = watch.current.map(\.editable) ?? ""
                link = watch.currentLink?.id
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        watch.purchasedAt = date
                        watch.purchasePrice = PriceParser.number(price) ?? watch.current
                        watch.deadline = Calendar.current.date(byAdding: .day, value: days, to: date)
                        watch.notifiedPrice = nil
                        if let chosen = watch.links.first(where: { $0.id == link }) {
                            watch.links = [chosen]
                            watch.urlString = chosen.urlString
                            watch.shop = chosen.displayShop
                        }
                        try? context.save()
                        Task {
                            // Ohne Erlaubnis keine Frist-Erinnerung: hier fragen, dann sofort planen.
                            _ = await Reminders.requestPermission()
                            await WatchService.replanDeadlines(context)
                        }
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
