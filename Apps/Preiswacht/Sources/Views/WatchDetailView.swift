import SwiftUI
import SwiftData
import PhotoCore
import UIKit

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
    @State private var allShops = false
    /// Gerade gelöschte Messung, solange der Streifen „Rückgängig“ steht.
    @State private var deleted: Watch.RemovedMark?
    @AccessibilityFocusState private var undoFocus: Bool
    @Environment(\.jetzt) private var clock
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    /// Nie früher als die letzte Prüfung, sonst läge sie in der Zukunft.
    private var now: Date { max(clock, watch.links.compactMap(\.checkedAt).max() ?? clock) }
    private var big: Bool { typeSize.isAccessibilitySize }

    /// Welcher Betrag gerade im Eingabefenster steht.
    private enum Edit { case target, shipping, shop }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    if big { mainAction.padding(.top, 12) }
                    if !watch.marks.isEmpty { stairsBlock.padding(.top, watch.isPurchased ? 0 : 12) }
                    shopsBlock.padding(.top, big ? 28 : 0)
                    if !big { mainAction.padding(.top, 8) }
                    secondAction
                    marksList.id("verlauf").padding(.top, 16)
                    details.padding(.top, 28)
                    Text(T("detail.disclaimer")).font(Typo.label).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
                .padding(.horizontal, 20).padding(.bottom, 20)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .task { await shotScroll(scroll) }
        }
        .overlay(alignment: .bottom) { undoStrip }
        .task(id: deleted?.mark.id) { await closeUndo() }
        .onChange(of: watch.isPurchased) { _, _ in deleted = nil }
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

    /// Name, Preis und was noch fehlt, wie auf dem Start.
    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(watch.title.isEmpty ? watch.displayShop : watch.title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !watch.isPurchased {
                BigPrice(watch.currentTotal.map { $0.money(watch.currency) } ?? "–")
                if watch.current != nil {
                    GapLine(current: watch.currentTotal, target: shotTarget ?? watch.targetPrice, currency: watch.currency)
                }
                shippingLine.padding(.top, 4)
            }
        }
    }

    @ViewBuilder private var shippingLine: some View {
        if watch.isSoldOut {
            Text(T("status.soldOut")).font(Typo.text(15, .medium)).foregroundStyle(Palette.up)
        } else if watch.shipping == 0 {
            Text(T("detail.freeShipping")).font(Typo.label).foregroundStyle(Palette.muted)
        } else {
            ShippingNote(watch: watch)
        }
    }

    /// Treppe mit Goldlinie (nach dem Kauf Treppe und Frist wie unter „Gekauft“), darunter die Zeiträume allein in ihrer Zeile.
    @ViewBuilder private var stairsBlock: some View {
        if watch.isPurchased {
            ReceiptCard.Picture(watch: watch, now: now)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                GoldLine(steps: PriceRules.marks(watch.sortedMarks, since: range.start(now: now)).map {
                    StairGeometry.Step(date: $0.date, price: $0.price + max(0, watch.shipping ?? 0))
                }, target: Binding(get: { shotTarget ?? watch.targetPrice }, set: { setTarget($0) }), currency: watch.currency, now: now,
                         lineAt: Screen.isSmall ? 78 : big ? 100 : 136, before: ShotDemo.dragged ? watch.targetPrice : nil, showsHint: true) {
                    input = watch.targetPrice.map(\.editable) ?? ""
                    editing = .target
                }
                if watch.marks.count >= 3 { ranges.padding(.top, 12).padding(.leading, -12) }
            }
        }
    }

    private var ranges: some View {
        HStack(spacing: 0) {
            ForEach(ChartRange.allCases, id: \.self) { r in
                Button { range = r } label: {
                    VStack(spacing: 4) {
                        Text(r.label).font(Typo.text(15, range == r ? .semibold : .regular))
                        Capsule().fill(range == r ? Palette.accent : Color.clear).frame(height: 3)
                    }
                    .fixedSize()
                    .foregroundStyle(range == r ? Palette.ink : Palette.muted)
                    .padding(.horizontal, 12).padding(.top, 8)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(range == r ? .isSelected : [])
            }
        }
    }

    /// Nur für das Bildschirmfoto `4b-ziehen`: die Linie wie mitten im Ziehen, ohne etwas zu speichern.
    private var shotTarget: Double? {
        ShotDemo.dragged ? watch.targetPrice.map { $0 - StairGeometry.step($0) * 6 } : nil
    }

    /// Alle Shops zu diesem Produkt, günstigster lieferbarer oben. Mehr als drei klappen auf.
    @ViewBuilder private var shopsBlock: some View {
        let links = watch.rankedLinks
        if !links.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                FlexRow(spacing: 8) {
                    Text(T("shops.title")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    FlexGap()
                    checkButton
                }
                GaugeRule()
                if let code = watch.suggestedCurrency { currencyQuestion(code) }
                ForEach(allShops ? links : Array(links.prefix(3))) { link in
                    if link.id != links.first?.id { GaugeRule() }
                    shopRow(link)
                }
                if links.count > 3, !allShops {
                    GaugeRule()
                    Button { withAnimation { allShops = true } } label: {
                        row(T("shops.all", links.count)) { Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)) }
                            .foregroundStyle(Palette.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
        } else if let code = watch.suggestedCurrency { currencyQuestion(code) }
    }

    /// „Gerade geprüft“ mit Kreispfeil: Antippen prüft jetzt.
    private var checkButton: some View {
        Button { Task { await checkNow() } } label: {
            HStack(spacing: big ? 10 : 6) {
                Text(checking ? T("detail.checking") : Self.sharedCheck(watch, now: now) ?? T("detail.check"))
                // Ohne eigene Größe: Das Zeichen ist so hoch wie die Schrift daneben und wächst mit.
                Image(systemName: "arrow.clockwise")
            }
            .font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.accent)
            .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(checking)
        .accessibilityLabel(checking ? T("detail.checking") : T("detail.check"))
        .accessibilityValue(checking ? "" : Self.sharedCheck(watch, now: now) ?? "")
        .accessibilityIdentifier("checkNow")
    }

    /// Schlichte Zeile, 52 hoch: links die Bezeichnung, rechts Wert oder Zeichen.
    private func row<Value: View>(_ title: String, @ViewBuilder value: () -> Value) -> some View {
        let shown = value()
        return FlexRow {
            Text(title).font(Typo.text(17)).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            shown
        }
        .padding(.vertical, 4).frame(minHeight: 52).contentShape(Rectangle())
    }

    /// Versand, Währung, weiterer Shop.
    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            GaugeRule()
            Button {
                input = watch.shipping.map(\.editable) ?? ""
                editing = .shipping
            } label: {
                row(T("add.shipping")) {
                    Text(watch.shipping.map { $0.money(watch.currency) } ?? T("shops.shipping.unknown"))
                        .font(Typo.text(17).monospacedDigit()).foregroundStyle(Palette.muted)
                }
                .foregroundStyle(Palette.ink)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("shippingField")
            GaugeRule()
            row(T("currency.title")) {
                if watch.canChangeCurrency {
                    CurrencyMenu(code: Binding(get: { watch.currency }, set: { change(currency: $0) }))
                } else {
                    Text(watch.currency).font(Typo.text(17)).foregroundStyle(Palette.muted)
                }
            }
            .foregroundStyle(Palette.ink)
            GaugeRule()
            if !watch.isPurchased {
                Button {
                    input = ""
                    editing = .shop
                } label: {
                    row(T("shops.add")) { Image(systemName: "plus").font(.system(size: 17, weight: .medium)) }
                        .foregroundStyle(Palette.accent)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("addShop")
                GaugeRule()
            }
        }
    }

    /// Dass ein Shop einfach nur geprüft ist, ohne Fehler oder Hinweis.
    private static func isPlain(_ link: ShopLink, in watch: Watch) -> Bool {
        link.error.isEmpty && link.inStock != false && watch.sameCurrency(link) && link.checkedAt != nil
    }

    /// Wurden alle Shops zur selben Zeit geprüft, steht das einmal oben statt unter jedem Shop.
    static func sharedCheck(_ watch: Watch, now: Date = Date()) -> String? {
        let texts: Set<String> = Set(watch.links.filter { isPlain($0, in: watch) }.compactMap { $0.checkedAt?.checkedText(now) })
        return texts.count == 1 ? texts.first : nil
    }

    private func shopRow(_ link: ShopLink) -> some View {
        // Der günstigste steht oben und ist kräftiger gesetzt.
        let first = watch.links.count > 1 && watch.rankedLinks.first?.id == link.id
        return HStack(alignment: .firstTextBaseline, spacing: 4) {
            FlexRow(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.displayShop).font(Typo.text(17, first ? .semibold : .regular)).foregroundStyle(Palette.ink).lineLimit(typeSize.isAccessibilitySize ? nil : 1)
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
                    } else if let at = link.checkedAt, Self.sharedCheck(watch, now: now) == nil {
                        Text(at.checkedText(now)).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    }
                }
                FlexGap()
                Text(link.error == "from" ? "–" : watch.linkTotal(link).map { $0.money(link.currency ?? watch.currency) } ?? "–").font(Typo.text(17, first ? .semibold : .regular).monospacedDigit()).foregroundStyle(Palette.ink)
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
        .frame(minHeight: 52)
    }

    /// Der eine volle Knopf: zum günstigsten lieferbaren Shop, ohne Link „Gekauft“.
    @ViewBuilder private var mainAction: some View {
        if let url = watch.shopURL {
            BlockButton(title: watch.shopButton, oneLine: true) { openURL(url) }.accessibilityIdentifier("openShop")
        } else if !watch.isPurchased {
            BlockButton(title: T("detail.bought")) { showBought = true }.accessibilityIdentifier("markBought")
        }
    }

    @ViewBuilder private var secondAction: some View {
        if watch.shopURL != nil, !watch.isPurchased {
            Button { showBought = true } label: {
                Text(T("detail.bought")).font(Typo.text(17, .medium)).foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
            .accessibilityIdentifier("markBought")
        }
    }

    private var marksList: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(T("detail.history")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button { showManual = true } label: {
                    Image(systemName: "plus").font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.accent)
                        .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("detail.manual"))
                .accessibilityIdentifier("addPrice")
            }
            // Gleicht der tiefste Preis dem heutigen, sagt die Zeile nichts Neues.
            if let stats = watch.stats, stats.count >= 2, let current = watch.current, stats.lowest < current - 0.004 {
                Text(T("stats.lowest", (stats.lowest + max(0, watch.shipping ?? 0)).money(watch.currency)))
                    .font(Typo.text(15)).foregroundStyle(Palette.muted).padding(.bottom, 8)
            }
            GaugeRule()
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(watch.sortedMarks.reversed())) { m in
                    MarkRow(mark: m, total: m.price + max(0, watch.shipping ?? 0), currency: watch.currency, now: now,
                            canDelete: watch.marks.count > 1) { delete(m) }
                    GaugeRule()
                }
            }
        }
    }

    private func delete(_ mark: PriceMark) {
        guard let gone = watch.take(mark.id) else { return }
        try? context.save()
        Haptics.tick()
        withAnimation(ShotDemo.isShot ? nil : .default) { deleted = gone }
        UIAccessibility.post(notification: .announcement, argument: T("detail.markDeleted"))
        undoFocus = true
    }

    /// Fünf Sekunden Zeit, mit VoiceOver zwanzig.
    private func closeUndo() async {
        guard deleted != nil, !ShotDemo.undo else { return }
        try? await Task.sleep(for: .seconds(voiceOver ? 20 : 5))
        guard !Task.isCancelled else { return }
        withAnimation { deleted = nil }
    }

    @ViewBuilder private var undoStrip: some View {
        // Hat sich inzwischen etwas anderes geändert, passt die Messung nicht mehr: Der Streifen verschwindet.
        if let gone = deleted, watch.canUndo(gone) {
            HStack(spacing: 12) {
                Text(T("detail.markDeleted")).foregroundStyle(Palette.paper)
                Spacer(minLength: 8)
                Button {
                    watch.undo(gone)
                    try? context.save()
                    withAnimation { deleted = nil }
                } label: {
                    Text(T("action.undo")).font(Typo.text(17, .medium)).foregroundStyle(Palette.accentOnInk)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityFocused($undoFocus)
                .accessibilityIdentifier("undoDelete")
            }
            .font(Typo.text(17))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 16).padding(.vertical, 4)
            .frame(minHeight: 52)
            .background(Palette.ink, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            // Über der Leiste (66), die als Ebene über der Seite liegt.
            .padding(.horizontal, 20).padding(.bottom, 66 + 12)
            .transition(.opacity)
        }
    }

    /// Nur für Bildschirmfotos: zum Preisverlauf rollen, eine Messung löschen.
    private func shotScroll(_ scroll: ScrollViewProxy) async {
        guard ShotDemo.scrollToHistory else { return }
        try? await Task.sleep(for: .milliseconds(900))
        scroll.scrollTo("verlauf", anchor: .top)
        if ShotDemo.undo, watch.marks.count > 3, deleted == nil { delete(watch.sortedMarks[2]) }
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
        deleted = nil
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
        deleted = nil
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

/// Eine Messung: Zeitpunkt, Herkunft nur bei eigenen Angaben, Preis. Nach links wischen oder lange drücken löscht.
struct MarkRow: View {
    let mark: PriceMark
    let total: Double
    let currency: String
    let now: Date
    let canDelete: Bool
    let onDelete: () -> Void
    @State private var offset: CGFloat = 0
    @State private var base: CGFloat = 0
    /// Breite der Fläche „Löschen“ hinter der Zeile.
    private static let reveal: CGFloat = 104

    var body: some View {
        FlexRow(spacing: 8) {
            Text(mark.date.markTime(now)).font(Typo.text(15).monospacedDigit()).foregroundStyle(Palette.ink)
            if mark.source != .web { Text(mark.source.label).font(Typo.label).foregroundStyle(Palette.muted) }
            FlexGap()
            Text(total.money(currency)).font(Typo.text(15, .medium).monospacedDigit()).foregroundStyle(Palette.ink)
        }
        .frame(minHeight: 48)
        .background(Palette.paper)
        .contentShape(Rectangle())
        .offset(x: offset)
        .background(alignment: .trailing) { if offset < 0 { deleteArea } }
        .clipped()
        .simultaneousGesture(swipe, including: canDelete ? .all : .subviews)
        .contextMenu {
            if canDelete { Button(role: .destructive, action: onDelete) { Label(T("action.delete"), systemImage: "trash") } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([mark.date.spokenTime, mark.source == .web ? nil : mark.source.label, total.money(currency)].compactMap { $0 }.joined(separator: ", "))
        .modifier(DeleteAction(active: canDelete, action: onDelete))
    }

    private var deleteArea: some View {
        Button(action: onDelete) {
            Text(T("action.delete")).font(Typo.text(15, .medium)).foregroundStyle(Palette.paper).lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 8)
                .frame(width: Self.reveal).frame(maxHeight: .infinity)
                .background(Palette.up)
        }
        .buttonStyle(.plain)
    }

    /// Nur waagerechtes Wischen zählt, senkrecht rollt die Seite weiter.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { move in
                guard abs(move.translation.width) > abs(move.translation.height) else { return }
                offset = min(0, max(-Self.reveal, base + move.translation.width))
            }
            .onEnded { _ in
                base = offset < -Self.reveal / 2 ? -Self.reveal : 0
                withAnimation(.snappy) { offset = base }
            }
    }

    private struct DeleteAction: ViewModifier {
        let active: Bool
        let action: () -> Void
        func body(content: Content) -> some View {
            if active { content.accessibilityAction(named: Text(T("action.delete")), action) } else { content }
        }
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
        let start = watch.paidAtOpening
        _price = State(initialValue: start)
        _suggested = State(initialValue: start)
        _link = State(initialValue: watch.currentLink?.id)
    }

    /// Neuer Vorschlag nach einem Shopwechsel. Was der Nutzer selbst getippt hat, bleibt.
    static func price(typed: String, suggested: String, next: String) -> String { typed == suggested ? next : typed }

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
                let next = watch.paidSuggestion(in: chosen)
                price = Self.price(typed: price, suggested: suggested, next: next)
                suggested = next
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
