import SwiftUI
import SwiftData
import PhotoCore

/// Eine Wache (Design-Abnahme D2): Preis, Treppe mit Goldlinie zum Ziehen, tiefster Preis; danach Shops, Aktionen, Messpunkte.
struct WatchDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(watch.displayShop).font(Typo.label).foregroundStyle(Palette.muted)
                    Text(watch.title.isEmpty ? watch.displayShop : watch.title).font(Typo.head(24, .title)).foregroundStyle(Palette.ink)
                    priceBlock
                }
                if !watch.marks.isEmpty { stairsBlock }
                // Gleicht der tiefste Preis dem heutigen, sagt die Zeile nichts Neues.
                if let stats = watch.stats, stats.count >= 2, let current = watch.current, stats.lowest < current - 0.004 {
                    Text(T("stats.lowest", (stats.lowest + max(0, watch.shipping ?? 0)).money(watch.currency)))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
                shopsBlock
                actions
                marksList
                Text(T("detail.disclaimer")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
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
        let price = watch.currentTotal.map { $0.money(watch.currency) } ?? "–"
        return VStack(alignment: .leading, spacing: 2) {
            Text(price)
                .font(Typo.price(48, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.6).lineLimit(1)
                .numberEdge(price, size: 48)
            if watch.isSoldOut {
                Text(T("status.soldOut")).font(Typo.text(14, .medium)).foregroundStyle(Palette.up)
            } else if watch.shipping == 0 {
                Text(T("detail.freeShipping")).font(Typo.label).foregroundStyle(Palette.muted)
            } else if !typeSize.isAccessibilitySize {
                // Bei sehr großer Schrift zählt der Abstand zum Ziel mehr; der Versand steht unten in seiner Zeile.
                ShippingNote(watch: watch)
            }
        }
    }

    /// Treppe mit Goldlinie (nach dem Kauf nur die Treppe), darunter die Zeitraum-Knöpfe und was noch fehlt.
    private var stairsBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            if watch.isPurchased {
                BoughtStairs(watch: watch).frame(height: 240)
            } else {
                GoldLine(steps: PriceRules.marks(watch.sortedMarks, since: range.start()).map {
                    StairGeometry.Step(date: $0.date, price: $0.price + max(0, watch.shipping ?? 0))
                }, target: Binding(get: { shotTarget ?? watch.targetPrice }, set: { setTarget($0) }), currency: watch.currency,
                         before: ShotDemo.dragged ? watch.targetPrice : nil, showsHint: true) {
                    input = watch.targetPrice.map(\.editable) ?? ""
                    editing = .target
                }
            }
            if watch.marks.count >= 3, !watch.isPurchased {
                HStack(spacing: 8) {
                    ForEach(ChartRange.allCases, id: \.self) { r in
                        Button { range = r } label: {
                            VStack(spacing: 5) {
                                Text(r.label).font(Typo.text(14, range == r ? .semibold : .regular))
                                Capsule().fill(range == r ? Palette.accent : Color.clear).frame(width: 18, height: 3)
                            }
                            .foregroundStyle(range == r ? Palette.ink : Palette.muted)
                            .padding(.horizontal, 12)
                            .frame(minWidth: 56, minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(range == r ? .isSelected : [])
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                // Am Diagramm, zu dem sie gehört: Beginn unter dem Beginn der Treppe.
                .padding(.leading, typeSize.isAccessibilitySize ? -12 : 60)
            }
            // Bei sehr großer Schrift steht der Satz schon über dem Bild.
            if !watch.isPurchased, !typeSize.isAccessibilitySize {
                GapLine(current: watch.currentTotal, target: shotTarget ?? watch.targetPrice, currency: watch.currency)
            }
        }
    }

    /// Nur für das Bildschirmfoto `4b-ziehen`: die Linie wie mitten im Ziehen, ohne etwas zu speichern.
    private var shotTarget: Double? {
        ShotDemo.dragged ? watch.targetPrice.map { $0 - StairGeometry.step($0) * 6 } : nil
    }

    /// Alle Shops zu diesem Produkt, günstigster lieferbarer oben; dazu Versand und „weiterer Shop“.
    private var shopsBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlexRow(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("shops.title")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                FlexGap()
                if let same = Self.sharedCheck(watch) { Text(same).font(Typo.label).foregroundStyle(Palette.muted) }
            }
            .padding(.top, 10).padding(.bottom, 8)
            GaugeRule()
            if let code = watch.suggestedCurrency { currencyQuestion(code) }
            ForEach(watch.rankedLinks) { link in
                shopRow(link)
                GaugeRule()
            }
            Button {
                input = watch.shipping.map(\.editable) ?? ""
                editing = .shipping
            } label: {
                FlexRow {
                    Text(T("add.shipping")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                    FlexGap()
                    Text(watch.shipping.map { $0.money(watch.currency) } ?? T("shops.shipping.unknown"))
                        .font(Typo.price(15, .regular)).foregroundStyle(Palette.muted)
                }
                .padding(.vertical, 6).frame(minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("shippingField")
            GaugeRule()
            FlexRow {
                Text(T("currency.title")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                FlexGap()
                if watch.canChangeCurrency {
                    CurrencyMenu(code: Binding(get: { watch.currency }, set: { change(currency: $0) }))
                } else {
                    Text(watch.currency).font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
            }
            .padding(.vertical, 2).frame(minHeight: 48)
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

    /// Dass ein Shop einfach nur geprüft ist, ohne Fehler oder Hinweis.
    private static func isPlain(_ link: ShopLink, in watch: Watch) -> Bool {
        link.error.isEmpty && link.inStock != false && watch.sameCurrency(link) && link.checkedAt != nil
    }

    /// Wurden alle Shops zur selben Zeit geprüft, steht das einmal oben statt unter jedem Shop.
    static func sharedCheck(_ watch: Watch, now: Date = Date()) -> String? {
        let texts = Set(watch.links.filter { isPlain($0, in: watch) }.compactMap { $0.checkedAt?.checkedText(now) })
        return texts.count == 1 ? texts.first : nil
    }

    private func shopRow(_ link: ShopLink) -> some View {
        // Der günstigste steht oben und ist kräftiger gesetzt.
        let first = watch.links.count > 1 && watch.rankedLinks.first?.id == link.id
        return HStack(alignment: .firstTextBaseline, spacing: 4) {
            FlexRow(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.displayShop).font(Typo.text(16, first ? .semibold : .regular)).foregroundStyle(Palette.ink).lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    if link.error == "variants" {
                        Button(T("variant.choose")) { Task { await askVariant(link) } }
                            .font(Typo.text(14, .medium)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                    } else if link.error == "from" {
                        Text(T("status.error.from")).font(Typo.text(13)).foregroundStyle(Palette.up)
                        Button(T("detail.manual")) { showManual = true }
                            .font(Typo.text(14, .medium)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                    } else if !watch.sameCurrency(link) {
                        Text(T("shops.otherCurrency")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    } else if !link.error.isEmpty {
                        Text(PriceRules.errorText(link.error)).font(Typo.text(13)).foregroundStyle(Palette.up)
                    } else if link.inStock == false {
                        Text(T("status.soldOut")).font(Typo.text(13)).foregroundStyle(Palette.up)
                    } else if let at = link.checkedAt, Self.sharedCheck(watch) == nil {
                        Text(at.checkedText()).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    }
                }
                FlexGap()
                Text(link.error == "from" ? "–" : watch.linkTotal(link).map { $0.money(link.currency ?? watch.currency) } ?? "–").font(Typo.text(16, first ? .semibold : .regular).monospacedDigit()).foregroundStyle(Palette.ink)
            }
            Menu {
                if let url = link.url { Button { openURL(url) } label: { Label(T("detail.open"), systemImage: "safari") } }
                Button(role: .destructive) {
                    watch.removeLink(link.id)
                    WatchService.settle(watch)
                    try? context.save()
                } label: { Label(T("shops.remove"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis").font(.system(size: 17)).foregroundStyle(Palette.muted)
                    .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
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
            FlexRow(spacing: 10) {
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
                HStack(spacing: 4) {
                    FlexRow(spacing: 8) {
                        Text(m.date.dayAndTime).font(Typo.text(14).monospacedDigit()).foregroundStyle(Palette.ink)
                        Text(m.source.label).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.muted)
                        FlexGap()
                        Text((m.price + max(0, watch.shipping ?? 0)).money(watch.currency)).font(Typo.price(15, .semibold)).foregroundStyle(Palette.ink)
                    }
                    Button {
                        watch.marks.removeAll { $0.id == m.id }
                        try? context.save()
                    } label: { 
                        Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.muted)
                            .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
                    }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("detail.removeMark"))
                }
                GaugeRule()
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

    /// Der Shop rechnet anders: fragen statt still nichts zu melden.
    private func currencyQuestion(_ code: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(watch.shopsLeftCurrency ? "currency.ask.fresh" : "currency.ask", code, watch.currency)).font(Typo.text(15)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            BlockButton(title: T(watch.shopsLeftCurrency ? "currency.restart" : "currency.switch", code), filled: false) { change(currency: code) }
                .accessibilityIdentifier("switchCurrency")
        }
        .padding(.vertical, 12)
    }

    private func change(currency code: String) {
        let fresh = watch.shopsLeftCurrency
        Task {
            await WatchService.setCurrency(code, for: watch)
            try? context.save()
            // Neue Währung, neuer Wunschpreis: Der Vorschlag steht schon im Feld.
            if fresh, let target = watch.targetPrice {
                input = target.editable
                editing = .target
            }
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
                    FlexRow {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(v.name.isEmpty ? v.key : v.name).font(Typo.text(16)).foregroundStyle(Palette.ink)
                            if v.inStock == false { Text(T("status.soldOut")).font(Typo.text(13)).foregroundStyle(Palette.up) }
                        }
                        FlexGap()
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

/// Preis von Hand eintragen oder korrigieren (P7: „Preis stimmt nicht“).
struct ManualPriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let watch: Watch
    @State private var text = ""
    @State private var currency: String

    init(watch: Watch) {
        self.watch = watch
        _currency = State(initialValue: watch.currency)
    }

    var body: some View {
        NavigationStack {
            Form {
                HStack(spacing: 12) {
                    ClearField(T("add.price"), text: $text).keyboardType(.decimalPad).font(Typo.price(22))
                    if watch.canChangeCurrency { CurrencyMenu(code: $currency) } else { Text(currency).font(Typo.text(16)).foregroundStyle(Palette.muted) }
                }
                Text(T("manual.hint")).font(Typo.text(13)).foregroundStyle(Palette.muted)
            }
            .navigationTitle(T("detail.manual"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        if let v = PriceParser.number(text) {
                            watch.changeCurrency(to: currency)
                            watch.add(price: v, source: .manual)
                            if watch.targetPrice == nil, !watch.isPurchased, watch.marks.count == 1 {
                                watch.targetPrice = watch.currentTotal.map(PriceRules.suggestedTarget)
                            }
                            Task { await WatchService.notifyIfNeeded(watch, price: v) }
                            try? context.save()
                        }
                        dismiss()
                    }
                    .disabled(PriceParser.number(text) == nil)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Gekauft: Preis, Datum, Frist → Nachkauf-Wache (P6).
struct BoughtSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    let watch: Watch
    @State private var price: String
    /// Zuletzt vorgeschlagener Preis: Steht etwas anderes im Feld, hat der Nutzer getippt, und das bleibt.
    @State private var suggested: String
    @State private var date = Date()
    @State private var days = PriceRules.defaultDeadlineDays
    /// In welchem Shop gekauft: Nur dessen Preis zählt danach für die Erstattung.
    @State private var link: UUID?

    init(watch: Watch) {
        self.watch = watch
        let start = watch.current.map(\.editable) ?? ""
        _price = State(initialValue: start)
        _suggested = State(initialValue: start)
        _link = State(initialValue: watch.currentLink?.id)
    }

    private var chosen: ShopLink? { watch.links.first { $0.id == link } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        ClearField(T("bought.price"), text: $price).keyboardType(.decimalPad).font(Typo.price(22))
                        Text(chosen?.currency ?? watch.currency).font(Typo.text(16)).foregroundStyle(Palette.muted)
                    }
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
            .onChange(of: link) { _, _ in
                // Anderer Shop, anderer Preis, vielleicht andere Währung. Kommt nur vor, wenn der Nutzer wechselt.
                guard price == suggested else { return }
                suggested = watch.paidSuggestion(in: chosen)
                price = suggested
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        WatchService.buy(watch, paid: PriceParser.number(price), date: date, days: days, link: link)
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
                    .disabled(PriceParser.number(price) == nil)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
