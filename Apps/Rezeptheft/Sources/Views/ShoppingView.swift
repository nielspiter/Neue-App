import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste: aus dem Plan der gewählten Woche berechnet, gleiche Zutaten zusammengezählt, nach Gang oder Rezept.
/// Alles, was man im Gehen braucht, liegt unten am Daumen: „Eintrag“, „Im Laden“, und jede Zeile ist ganz tippbar. Oben
/// zeigt ein Band in den Farben der Zutaten, wie viel schon im Wagen liegt. „Im Laden“: eine Zutat riesig, Knöpfe unten fest.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query(sort: \PantryStaple.name) private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query(sort: \ShoppingExtra.createdAt) private var extras: [ShoppingExtra]
    @Query(sort: \ShoppingRecipe.createdAt) private var listedRecipes: [ShoppingRecipe]
    @AppStorage("shop.grouping") private var grouping = Grouping.aisle.rawValue
    @State private var showAdd = false
    @State private var showStaples = false
    /// Einzelansicht „Im Laden“ (ersetzt die Liste, bis „‹ Liste“ getippt wird).
    @State private var inStore: Bool
    /// Im Laden zurückgestellte Zeilen („Später“), kommen am Ende wieder dran.
    @State private var later: [String] = []
    /// Zeilen mit aufgeklappter Herkunft.
    @State private var opened: Set<String> = []
    /// Neu zeichnen, wenn eine Zutat in einen anderen Gang gelegt wurde.
    @State private var aisleChange = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Zuletzt abgehakt (für „Rückgängig“).
    @State private var undo: UndoItem?

    init(inStore: Bool = false) {
        _inStore = State(initialValue: inStore)
    }

    struct UndoItem: Equatable {
        let token = UUID()
        let itemID: String
        let name: String
    }

    enum Grouping: String { case aisle, recipe }

    /// Eine Zeile der Anzeige: berechnet (aus dem Plan) oder eigener Eintrag.
    struct Item: Identifiable {
        enum Source {
            case line(ShoppingProgress.Row)
            case extra(ShoppingExtra)
        }

        let id: String
        let source: Source
        let amount: String
        let name: String
        let recipes: [String]
        let unmerged: [String]
        let aisle: Aisle
        let checked: Bool
        /// Teilmengen je Rezept (für die Verzweigung).
        var parts: [ShoppingPart] = []
        var unit: MeasureUnit?
        /// Schon besorgte Menge, wenn nur noch ein Rest fehlt („2 schon besorgt“).
        var had: String?

        /// Berechnete Zeile ohne Menge („etwas Feta nach Geschmack“): eigener Abschnitt „Ohne feste Menge“.
        var withoutAmount: Bool {
            if case .line(let row) = source { return row.line.quantity == nil }
            return false
        }
    }

    private var calendar: Calendar { .current }
    private var weekStart: Date { nav.weekStart }

    private var weekEntries: [PlanEntry] {
        let days = DayKey.week(from: weekStart)
        return entries.filter { days.contains($0.key) }
    }

    /// Rezepte ohne Plan auf der Liste dieser Woche (nur solche, die es noch gibt).
    private var weekListed: [ShoppingRecipe] {
        let ids = Set(recipes.map(\.id))
        return ShoppingBuilder.extras(listedRecipes, weekStart: weekStart).filter { ids.contains($0.recipeID) }
    }

    private var rows: [ShoppingProgress.Row] {
        _ = aisleChange
        return ShoppingBuilder.week(weekStart, entries: entries, recipes: recipes, staples: staples, listed: listedRecipes, checks: checks)
    }

    private func items(_ rows: [ShoppingProgress.Row]) -> [Item] {
        var result: [Item] = rows.filter { $0.state != .cleared }.map { row in
            let line = row.line
            var item = Item(id: "line:" + line.id, source: .line(row), amount: IngredientFormat.amount(line.quantity, line.unit),
                            name: line.name, recipes: line.recipes, unmerged: line.unmerged, aisle: line.aisle,
                            checked: row.state == .checked, parts: line.parts, unit: line.unit)
            item.had = row.had.map { IngredientFormat.amount($0, line.unit) }
            return item
        }
        result += extras.map { extra in
            // „2 Zitronen“ steht wie die übrigen Zeilen: Menge links, Name daneben.
            let parsed = IngredientParser.parse(extra.text)
            let split = parsed.quantity != nil && parsed.name != parsed.raw
            return Item(id: "extra:" + extra.id.uuidString, source: .extra(extra),
                        amount: split ? IngredientFormat.amount(parsed.quantity, parsed.unit) : "", name: split ? parsed.name : extra.text,
                        recipes: [], unmerged: [], aisle: Aisle(rawValue: extra.aisle) ?? .other, checked: extra.checked)
        }
        return result
    }

    var body: some View {
        let rows = rows
        let hidden = rows.filter { $0.state == .cleared }.count
        let all = items(rows)
        let open = all.filter { !$0.checked }
        let done = all.filter(\.checked)
        let shareBody = Self.shareText(open: open, week: WeekLabel.range(weekStart))
        return NavigationStack {
            Group {
                if inStore {
                    storeView(open: open, all: all)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            header(open: open, done: done, share: shareBody)
                            if all.isEmpty && hidden == 0 {
                                emptyState
                            } else {
                                receipt(open: open, done: done)
                            }
                            if hidden > 0 { hiddenLine(hidden) }
                            if !weekListed.isEmpty { listedSection }
                            staplesLine
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                        .padding(.bottom, 28)
                    }
                }
            }
            .clearStatusBar()
            .screenBg()
            .safeAreaInset(edge: .bottom) {
                if !inStore { thumbBar(open: open, all: all) }
            }
            .navigationTitle(T("tab.shopping"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { ShoppingAddSheet() }
            .sheet(isPresented: $showStaples) {
                NavigationStack { StaplesEditor() }.tint(Palette.ink)
            }
        }
    }

    /// Kopf: Woche mit ‹ › und Teilen, Titel, darunter das Farbband mit „9 offen, 6 besorgt“.
    private func header(open: [Item], done: [Item], share: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text(WeekLabel.range(weekStart))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .accessibilityLabel(T("shop.week", WeekLabel.range(weekStart)))
                Spacer(minLength: 6)
                RoundIconButton(symbol: "chevron.left", label: T("plan.week.prev")) {
                    nav.weekStart = calendar.date(byAdding: .day, value: -7, to: weekStart) ?? weekStart
                }
                RoundIconButton(symbol: "chevron.right", label: T("plan.week.next")) {
                    nav.weekStart = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
                }
                if !open.isEmpty {
                    ShareLink(item: share) {
                        RoundIcon(symbol: "square.and.arrow.up")
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("shop.share"))
                    .padding(.trailing, -10)
                }
            }
            Text(T("tab.shopping"))
                .titleStyle()
                .accessibilityAddTraits(.isHeader)
            if !open.isEmpty || !done.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    CartBand(names: done.map(\.name) + open.map(\.name), done: done.count)
                    Text(T("shop.progress", open.count, done.count))
                        .font(Typo.note().monospacedDigit())
                        .foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 12)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var emptyState: some View {
        EmptyShelf(title: T("shop.empty.title"), text: T("shop.empty.text")) {
            Button(T("shop.empty.button")) { nav.tab = .plan }
                .buttonStyle(SoftButtonStyle())
        }
        .padding(.top, 20)
    }

    /// Am Daumen: „Eintrag“ und „Im Laden“; direkt nach dem Abhaken steht darüber „Rückgängig“.
    private func thumbBar(open: [Item], all: [Item]) -> some View {
        VStack(spacing: 8) {
            if let undo { undoBar(undo, all: all) }
            HStack(spacing: 10) {
                Button {
                    showAdd = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text(T("shop.add"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: open.isEmpty ? .infinity : nil)
                }
                .buttonStyle(SoftButtonStyle())
                if !open.isEmpty {
                    Button {
                        Haptics.tap()
                        withAnimation(.easeInOut(duration: 0.2)) { inStore = true }
                    } label: {
                        Text(T("shop.store"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .buttonStyle(FilledButtonStyle())
                    .accessibilityHint(T("shop.store.hint"))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .softFooter()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// „3 erledigte Zeilen ausgeblendet · Wieder zeigen“
    private func hiddenLine(_ count: Int) -> some View {
        Button {
            Haptics.tick()
            showHidden()
        } label: {
            (Text(TN("shop.hidden", count) + " · ").foregroundColor(Palette.sub)
                + Text(T("shop.hidden.show")).fontWeight(.semibold).foregroundColor(Palette.ink))
                .font(Typo.note())
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ordnung („nach Gang“), Gang-Abschnitte, „Ohne feste Menge“, Erledigtes am Ende.
    private func receipt(open: [Item], done: [Item]) -> some View {
        let byRecipe = grouping == Grouping.recipe.rawValue
        let current = byRecipe ? T("shop.byRecipe") : T("shop.byAisle")
        let counted = open.filter { !$0.withoutAmount }
        let vague = open.filter(\.withoutAmount)
        return VStack(alignment: .leading, spacing: 0) {
            if open.isEmpty {
                allDone(done)
            } else {
                Button {
                    Haptics.tick()
                    grouping = byRecipe ? Grouping.aisle.rawValue : Grouping.recipe.rawValue
                } label: {
                    HStack(spacing: 5) {
                        Text(current)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Image(systemName: "arrow.up.arrow.down").font(.system(.caption, design: .default, weight: .semibold))
                    }
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shop.sort.a11y", current))
            }
            groups(counted)
            if !vague.isEmpty { group(title: T("shop.noAmount"), vague) }
            if !done.isEmpty { doneSection(done) }
        }
    }

    /// Alles besorgt: das Glas aus allen Zutaten der Woche steht voll auf dem Brett.
    private func allDone(_ done: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            JarView(layers: Self.jar(done), seed: 11, width: 150, look: done.isEmpty ? .open : .full)
                .frame(maxWidth: .infinity)
            ShelfBoard(bleed: 20)
            Text(T("shop.allDone"))
                .titleStyle(Typo.dishTitle())
                .padding(.top, 18)
        }
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    /// Ein Glas aus Einkaufsposten.
    private static func jar(_ items: [Item]) -> [JarLayer] {
        JarCache.layers(ingredients: items.prefix(9).map { $0.amount.isEmpty ? $0.name : $0.amount + " " + $0.name }, steps: [])
    }

    @ViewBuilder
    private func groups(_ open: [Item]) -> some View {
        if grouping == Grouping.recipe.rawValue {
            let mine = T("shop.own")
            let titles = orderedRecipeTitles(open)
            ForEach(titles, id: \.self) { title in
                let list = open.filter { ($0.recipes.first ?? mine) == title }
                if !list.isEmpty { group(title: title, list) }
            }
        } else {
            ForEach(Aisle.ordered) { aisle in
                let list = open.filter { $0.aisle == aisle }
                if !list.isEmpty { group(title: aisle.title, list) }
            }
        }
    }

    private func orderedRecipeTitles(_ open: [Item]) -> [String] {
        let mine = T("shop.own")
        var seen = Set<String>()
        var titles: [String] = []
        for item in open {
            let t = item.recipes.first ?? mine
            if seen.insert(t).inserted { titles.append(t) }
        }
        return titles.filter { $0 != mine } + (seen.contains(mine) ? [mine] : [])
    }

    /// Abschnitt-Überschrift („Obst & Gemüse“): schmal und fett.
    private func groupHeader(_ title: String) -> some View {
        Text(title)
            .font(Typo.section())
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 20)
            .padding(.bottom, 6)
            .accessibilityAddTraits(.isHeader)
    }

    private func group(title: String, _ list: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            groupHeader(title)
            ForEach(list) { item in
                Hairline()
                row(item)
            }
        }
    }

    /// Zeile: Menge und Zutat als Einheit, rechts das Abhakfeld (34 pt); die ganze Zeile ist tippbar. Darunter kompakt die Herkunft:
    /// ein Rezept als Name, mehrere als „2 Rezepte ⌄“ (aufgeklappt mit Teilmengen). Ohne Menge steht der Originaltext darunter.
    private func row(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                toggle(item)
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    LayerChip(item.name, faded: item.checked)
                    LineAmount(amount: item.withoutAmount ? "" : item.amount) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.system(.body, design: .default, weight: .medium))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            if !item.checked { hints(item) }
                        }
                    }
                    CheckBox(checked: item.checked)
                }
                .foregroundStyle(item.checked ? Palette.sub : Palette.ink)
                .strikethrough(item.checked, color: Palette.sub)
                .padding(.top, 10)
                .padding(.bottom, showsBranch(item) ? 2 : 10)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(item.checked ? .isSelected : [])
            if showsBranch(item) { branch(item) }
        }
        .contextMenu {
            switch item.source {
            case .line(let row):
                aisleMenu(item) { moveLine(row.line, to: $0) }
                Button {
                    addStaple(row.line.name)
                } label: {
                    Label(T("shop.staple"), systemImage: "archivebox")
                }
            case .extra(let extra):
                aisleMenu(item) { aisle in
                    extra.aisle = aisle.rawValue
                    try? context.save()
                }
                Button {
                    addStaple(IngredientParser.parse(extra.text).name)
                    context.delete(extra)
                    try? context.save()
                } label: {
                    Label(T("shop.staple"), systemImage: "archivebox")
                }
                Button(role: .destructive) {
                    context.delete(extra)
                    try? context.save()
                } label: {
                    Label(T("common.delete"), systemImage: "trash")
                }
            }
        }
    }

    /// „Anderer Gang“: Zutat von Hand zuordnen (gilt auch für spätere Listen).
    private func aisleMenu(_ item: Item, move: @escaping (Aisle) -> Void) -> some View {
        Menu {
            ForEach(Aisle.ordered) { aisle in
                Button {
                    Haptics.tick()
                    move(aisle)
                } label: {
                    if aisle == item.aisle { Label(aisle.title, systemImage: "checkmark") } else { Text(aisle.title) }
                }
            }
        } label: {
            Label(T("shop.aisle.move"), systemImage: "arrow.left.arrow.right")
        }
    }

    private func moveLine(_ line: ShoppingLine, to aisle: Aisle) {
        Aisle.assign(line.name, to: aisle)
        aisleChange += 1
    }

    /// Kleine Zeilen unter dem Namen: schon Besorgtes, Unklares, Herkunft aus einem Rezept.
    @ViewBuilder
    private func hints(_ item: Item) -> some View {
        Group {
            if let had = item.had { Text(T("shop.had", had)) }
            if !item.unmerged.isEmpty {
                Text(item.withoutAmount ? item.unmerged.map { "„" + $0 + "“" }.joined(separator: " · ")
                     : T("shop.check", item.unmerged.joined(separator: ", ")))
            }
            if showsOrigin(item), item.recipes.count == 1 { Text(item.recipes[0]) }
        }
        .font(Typo.small())
        .foregroundStyle(Palette.sub)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func showsBranch(_ item: Item) -> Bool { showsOrigin(item) && item.recipes.count > 1 }

    /// „2 Rezepte ⌄“, aufgeklappt mit den Teilmengen.
    private func branch(_ item: Item) -> some View {
        let open = opened.contains(item.id)
        return VStack(alignment: .leading, spacing: 4) {
            Button {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) {
                    if open { opened.remove(item.id) } else { opened.insert(item.id) }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(TN("books.count", item.recipes.count))
                    Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 11, weight: .semibold))
                }
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .frame(minHeight: 44, alignment: .top)
                .padding(.trailing, 24)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(item.recipes.joined(separator: ", "))
            if open {
                origin(item)
                    .padding(.top, -20)
                    .padding(.bottom, 12)
            }
        }
        .padding(.leading, typeSize.isAccessibilitySize ? 0 : 42)
        .padding(.bottom, open ? 0 : -14)
    }

    /// Herkunft zeigen: nach Gang immer, nach Rezept nur bei mehreren Rezepten; nie bei Erledigtem.
    private func showsOrigin(_ item: Item) -> Bool {
        !item.checked && !item.recipes.isEmpty && (grouping == Grouping.aisle.rawValue || item.recipes.count > 1)
    }

    /// Teilmengen je Rezept: „2 Stück · Ofengemüse“.
    private func origin(_ item: Item) -> some View {
        let parts = item.parts.isEmpty ? item.recipes.map { ShoppingPart(recipe: $0, quantity: nil) } : item.parts
        return VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                let amount = IngredientFormat.amount(part.quantity, item.unit)
                Text(amount.isEmpty ? part.recipe : amount + " · " + part.recipe)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(Typo.small())
        .foregroundStyle(Palette.sub)
        .accessibilityElement(children: .combine)
    }

    private func doneSection(_ done: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("shop.done"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    clearDone()
                } label: {
                    Text(T("shop.clearDone"))
                        .font(Typo.note().weight(.semibold))
                        .foregroundStyle(Palette.sub)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 18)
            ForEach(done) { item in
                Hairline()
                row(item)
            }
        }
    }

    /// Rezepte, die ohne Plan auf der Liste stehen („Zur Einkaufsliste“ auf der Rezeptseite), mit Entfernen.
    private var listedSection: some View {
        let byID = Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let planned = Set(weekEntries.compactMap(\.recipeID))
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(T("shop.listed"))
                .padding(.bottom, 6)
            ForEach(weekListed) { entry in
                Hairline()
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(byID[entry.recipeID]?.title ?? "")
                            .font(Typo.rowTitle())
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(entry.skipped.isEmpty
                             ? TN("common.servings", entry.servings)
                             : TN("common.servings", entry.servings) + " · " + TN("shop.listed.skipped", entry.skipped.count))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                        if planned.contains(entry.recipeID) {
                            Text(T("shop.listed.double"))
                                .font(Typo.note())
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 6)
                    RoundIconButton(symbol: "xmark", label: T("shop.listed.remove")) {
                        Haptics.tick()
                        context.delete(entry)
                        try? context.save()
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .padding(.top, 16)
    }

    /// Offene Posten als Text zum Teilen: nach Gang, Menge vor der Zutat.
    static func shareText(open: [Item], week: String) -> String {
        var out: [String] = [T("shop.share.title", week)]
        for aisle in Aisle.ordered {
            let list = open.filter { $0.aisle == aisle }
            guard !list.isEmpty else { continue }
            out.append("")
            out.append(aisle.title)
            for item in list {
                out.append("☐ " + (item.amount.isEmpty ? item.name : item.amount + " " + item.name))
            }
        }
        out.append("")
        out.append(T("share.footer"))
        return out.joined(separator: "\n")
    }

    /// „Habe ich immer (ausgeblendet): Salz · Pfeffer“ – antippen öffnet die Liste.
    private var staplesLine: some View {
        Button {
            showStaples = true
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                (Text(T("shop.staples.title") + ": ").font(Typo.note().weight(.semibold)).foregroundColor(Palette.ink)
                    + Text(staples.isEmpty ? T("shop.staples.none") : staples.map(\.name).joined(separator: " · "))
                        .font(Typo.note()).foregroundColor(Palette.sub))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("common.change"))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Im Laden

    /// Einzelansicht im Laden: eine Zutat riesig, was danach kommt klein; „Im Wagen“, „Später“ und „Rückgängig“ unten fest.
    private func storeView(open: [Item], all: [Item]) -> some View {
        let queue = storeOrder(open)
        let done = all.filter(\.checked)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Button {
                        Haptics.tick()
                        leaveStore()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left").font(.system(.headline, design: .default, weight: .semibold))
                            Text(T("shop.store.list")).font(Typo.button())
                        }
                        .foregroundStyle(Palette.ink)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Spacer(minLength: 6)
                    if !queue.isEmpty {
                        Text(T("shop.store.left", queue.count))
                            .font(Typo.bodyBold().monospacedDigit())
                            .foregroundStyle(Palette.ink)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                CartBand(names: done.map(\.name) + queue.map(\.name), done: done.count)
                    .padding(.top, 8)
                if let current = queue.first {
                    storeItem(current)
                        .padding(.top, 36)
                    let next = Array(queue.dropFirst().prefix(3))
                    if !next.isEmpty { storeNext(next).padding(.top, 40) }
                } else {
                    JarView(layers: Self.jar(done), seed: 11, width: 210)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 48)
                    ShelfBoard(bleed: 20)
                    Text(T("shop.allDone"))
                        .titleStyle()
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 24)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom) { storeBar(queue, all: all) }
    }

    private func leaveStore() {
        later = []
        withAnimation(.easeInOut(duration: 0.2)) { inStore = false }
    }

    /// Eine Zutat, auf Armlänge lesbar.
    private func storeItem(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                LayerChip(item.name)
                Text(item.withoutAmount ? T("shop.noAmount") : item.aisle.title)
                    .font(Typo.body())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !item.amount.isEmpty {
                BigNumber(item.amount, size: 76)
                    .padding(.top, 14)
            }
            FittedTitle(item.name, size: item.amount.isEmpty ? 60 : 48)
                .padding(.top, item.amount.isEmpty ? 14 : 0)
            VStack(alignment: .leading, spacing: 2) {
                if !item.unmerged.isEmpty {
                    Text(item.unmerged.map { "„" + $0 + "“" }.joined(separator: " · "))
                }
                if !item.recipes.isEmpty {
                    Text(item.recipes.joined(separator: " · "))
                }
            }
            .font(Typo.body())
            .foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func storeNext(_ next: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(T("cook.after"))
                .padding(.bottom, 6)
            ForEach(next) { item in
                Hairline()
                HStack(spacing: 12) {
                    LayerChip(item.name)
                    Text(item.amount.isEmpty ? item.name : item.amount + " " + item.name)
                        .font(Typo.body())
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Fest am Daumen: „Später“, „Im Wagen“ (92 pt), direkt nach dem Abhaken „Rückgängig“.
    @ViewBuilder
    private func storeBar(_ queue: [Item], all: [Item]) -> some View {
        VStack(spacing: 4) {
            if let undo, let item = all.first(where: { $0.id == undo.itemID }), item.checked {
                undoBar(undo, all: all)
            }
            if let current = queue.first {
                Button {
                    toggle(current)
                } label: {
                    Text(T("shop.store.inCart"))
                        .font(.system(.title, design: .default, weight: .bold).width(.condensed))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .buttonStyle(FilledButtonStyle(height: 92))
                .accessibilityHint(current.name)
                if queue.count > 1 {
                    // Nicht gefunden oder anderer Gang: ans Ende stellen, nicht abhaken.
                    Button {
                        Haptics.tick()
                        later.removeAll { $0 == current.id }
                        later.append(current.id)
                    } label: {
                        Text(T("shop.store.later"))
                            .font(Typo.button())
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("shop.store.later.hint"))
                }
            } else {
                Button(T("common.done")) { leaveStore() }
                    .buttonStyle(FilledButtonStyle())
                    .padding(.bottom, 6)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .softFooter()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Reihenfolge im Laden: nach Gang, Zutaten ohne Menge am Ende.
    private func storeOrder(_ open: [Item]) -> [Item] {
        var result: [Item] = []
        for aisle in Aisle.ordered {
            result += open.filter { $0.aisle == aisle && !$0.withoutAmount }
        }
        result += open.filter(\.withoutAmount)
        // Was keinem bekannten Gang zugeordnet ist, nicht verlieren.
        let seen = Set(result.map(\.id))
        result += open.filter { !seen.contains($0.id) }
        // „Später“ gewählte ans Ende, in der Reihenfolge des Zurückstellens.
        let postponed = later.compactMap { id in result.first { $0.id == id } }
        return result.filter { !later.contains($0.id) } + postponed
    }

    // MARK: Rückgängig

    /// Eine Zeile über den Knöpfen: „Risottoreis abgehakt · ↶ Rückgängig“.
    private func undoBar(_ undo: UndoItem, all: [Item]) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text(T("shop.undo.done", undo.name))
                .font(Typo.note())
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
            Spacer(minLength: 6)
            Button {
                performUndo(undo, all: all)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.uturn.backward").font(.system(size: 14, weight: .semibold))
                    Text(T("shop.undo"))
                }
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("shop.undo.a11y", undo.name))
        }
        .frame(minHeight: 48)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    /// Nur Abhaken merkt sich „Rückgängig“ (nicht das Zurücknehmen eines Hakens); verschwindet nach etwa 5 Sekunden.
    private func noteUndo(_ item: Item) {
        guard !item.checked else {
            if undo?.itemID == item.id { undo = nil }
            return
        }
        let entry = UndoItem(itemID: item.id, name: item.name)
        withAnimation(.easeInOut(duration: 0.2)) { undo = entry }
        let token = entry.token
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            if undo?.token == token {
                withAnimation(.easeInOut(duration: 0.2)) { undo = nil }
            }
        }
    }

    private func performUndo(_ entry: UndoItem, all: [Item]) {
        if let item = all.first(where: { $0.id == entry.itemID }), item.checked {
            toggle(item, recordUndo: false)
        }
        withAnimation(.easeInOut(duration: 0.2)) { undo = nil }
    }

    // MARK: Aktionen

    private func toggle(_ item: Item, recordUndo: Bool = true) {
        Haptics.tick()
        if recordUndo { noteUndo(item) }
        switch item.source {
        case .line(let row):
            let matching = weekChecks.filter { $0.key == row.full.id }
            if item.checked {
                matching.forEach { context.delete($0) }
            } else if let check = matching.first {
                // Ein Rest wird nachgekauft: ab jetzt gilt die ganze Menge als besorgt.
                check.note(row.full)
            } else {
                context.insert(ShoppingCheck(line: row.full, weekStart: weekStart))
            }
        case .extra(let extra):
            extra.checked.toggle()
        }
        try? context.save()
    }

    private func addStaple(_ name: String) {
        let key = IngredientParser.key(for: name)
        guard !key.isEmpty, !staples.contains(where: { $0.key == key }) else { return }
        context.insert(PantryStaple(name: name))
        try? context.save()
        Haptics.success()
    }

    private var weekChecks: [ShoppingCheck] {
        let days = DayKey.week(from: weekStart)
        return checks.filter { $0.isIn(days) }
    }

    /// Erledigte Zeilen ausblenden. Der Haken bleibt gemerkt: Sonst stünden berechnete Zeilen gleich wieder offen auf der Liste.
    private func clearDone() {
        let done = Set(rows.filter { $0.state == .checked }.map(\.full.id))
        for check in weekChecks where done.contains(check.key) { check.cleared = true }
        for extra in extras where extra.checked { context.delete(extra) }
        undo = nil
        try? context.save()
    }

    private func showHidden() {
        for check in weekChecks where check.cleared { check.cleared = false }
        try? context.save()
    }
}

/// Fortschritt des Einkaufs in den Farben der Zutaten: Besorgtes voll, Offenes blass.
struct CartBand: View {
    let names: [String]
    let done: Int
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        let tones = names.map { JarCache.tone($0) }
        let done = self.done
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        Canvas { context, size in
            guard !tones.isEmpty else { return }
            let step = size.width / CGFloat(tones.count)
            for (index, tone) in tones.enumerated() {
                var part = context
                part.translateBy(x: CGFloat(index) * step, y: 0)
                part.opacity = index < done ? 1 : 0.16
                let area = CGRect(x: 0, y: 0, width: max(1, step - 1.5), height: size.height)
                part.clip(to: Path(area))
                JarPainter.chip(tone, dark: dark, in: &part, size: area.size)
            }
        }
        .frame(height: 18)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.glassEdge, lineWidth: 1))
        .accessibilityHidden(true)
    }
}

/// Menge und Zutat dicht beieinander: Menge fett über dem Namen bei sehr großer Schrift, sonst davor.
struct LineAmount<Content: View>: View {
    let amount: String
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            AmountColumn(amount: amount, content: content)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if !amount.isEmpty {
                    Text(amount)
                        .font(Typo.amount())
                        .lineLimit(1)
                        .fixedSize()
                }
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Eigene Einträge: mehrere Zeilen auf einmal (je Zeile ein Eintrag).
struct ShoppingAddSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var saved = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("shop.add.hint"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                TextEditor(text: $text)
                    .focused($focused)
                    .font(Typo.body())
                    .scrollContentBackground(.hidden)
                    .inputField(padding: 8)
            }
            .padding(16)
            .screenBg()
            .navigationTitle(T("shop.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.add")) { save() }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || saved)
                }
            }
            .onAppear { focused = true }
        }
        .tint(Palette.ink)
        .interactiveDismissDisabled(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        .presentationDetents([.medium, .large])
    }

    private func save() {
        guard !saved else { return }
        saved = true
        let lines = text.components(separatedBy: .newlines)
            .map { IngredientParser.cleanLine($0) }
            .filter { !$0.isEmpty }
        for line in lines { context.insert(ShoppingExtra(text: line)) }
        try? context.save()
        Haptics.success()
        dismiss()
    }
}

/// „Habe ich immer“: Grundzutaten, die nie auf der Einkaufsliste erscheinen.
struct StaplesEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \PantryStaple.name) private var staples: [PantryStaple]
    @State private var newName = ""

    var body: some View {
        List {
            Section {
                HStack {
                    TextField(T("staples.placeholder"), text: $newName)
                        .onSubmit(add)
                    Button(T("common.add")) { add() }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                        .fontWeight(.semibold)
                }
            } footer: {
                Text(T("staples.footer"))
            }
            .listRowBackground(Palette.card)
            Section {
                if staples.isEmpty {
                    Text(T("shop.staples.none")).foregroundStyle(Palette.sub)
                }
                ForEach(staples) { staple in
                    Text(staple.name)
                }
                .onDelete { offsets in
                    let list = staples
                    for i in offsets where i < list.count { context.delete(list[i]) }
                    try? context.save()
                }
            }
            .listRowBackground(Palette.card)
        }
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(T("shop.staples.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.done")) { dismiss() }
            }
        }
    }

    private func add() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = IngredientParser.key(for: name)
        guard !name.isEmpty, !key.isEmpty else { return }
        if !staples.contains(where: { $0.key == key }) {
            context.insert(PantryStaple(name: name))
            try? context.save()
        }
        newName = ""
    }
}
