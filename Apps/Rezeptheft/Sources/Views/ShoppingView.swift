import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste (Safranfaden): große leichte Zahl offener Posten, aus dem Plan der gewählten Woche berechnet, gleiche Zutaten
/// zusammengezählt, eigene Einträge getrennt; nach Gang oder nach Rezept; „Habe ich immer“ ausgeblendet.
/// Mengen-Spalte (78 pt); Herkunft kompakt („2 Rezepte ⌄“), aufgeklappt als Verzweigung mit Teilmengen je Rezept,
/// Zutaten ohne Menge im eigenen Abschnitt „Ohne feste Menge“ (nie zu einer Zahl zusammengezählt), Abhaken (Feld 34 pt rechts,
/// ganze Zeile tippbar) mit heller „Rückgängig“-Kapsel (ca. 5 s) und „Im Laden“: eine Zutat groß, „Im Wagen“ oder „Später“, die nächsten drei.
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
                            header(open: open.count, done: done.count, share: shareBody)
                            weekRow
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
                        .padding(.vertical, 12)
                    }
                }
            }
            .clearStatusBar()
            .screenBg()
            .safeAreaInset(edge: .bottom) {
                if let undo, !inStore { undoBar(undo, all: all) }
            }
            .navigationTitle(T("tab.shopping"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { ShoppingAddSheet() }
            .sheet(isPresented: $showStaples) {
                NavigationStack { StaplesEditor() }.tint(Palette.ink)
            }
        }
    }

    private func header(open: Int, done: Int, share: String) -> some View {
        Adaptive(spacing: 10) {
            Text(T("tab.shopping"))
                .titleStyle()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 14) {
                if open > 0 {
                    ShareLink(item: share) {
                        RoundIcon(symbol: "square.and.arrow.up")
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("shop.share"))
                }
                Button {
                    showAdd = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 15, weight: .medium))
                        Text(T("shop.add"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    /// Woche der Liste (folgt dem Plan): vor und zurück.
    private var weekRow: some View {
        HStack(spacing: 10) {
            RoundIconButton(symbol: "chevron.left", label: T("plan.week.prev"), size: 44) {
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: weekStart) ?? weekStart
            }
            Text(T("shop.week", WeekLabel.range(weekStart)))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            RoundIconButton(symbol: "chevron.right", label: T("plan.week.next"), size: 44) {
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("shop.empty.title"))
                .titleStyle(Typo.section())
            Text(T("shop.empty.text"))
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("shop.empty.button")) { nav.tab = .plan }
                .buttonStyle(SoftButtonStyle())
                .padding(.top, 4)
        }
        .panel(padding: 20)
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

    /// Liste ohne Kasten: große Zahl offener Posten, Ordnung („Nach Gängen ⌄“), „Im Laden“, Gang-Abschnitte,
    /// „Ohne feste Menge“, Erledigtes am Ende.
    private func receipt(open: [Item], done: [Item]) -> some View {
        let byRecipe = grouping == Grouping.recipe.rawValue
        let known = Set(recipes.map(\.id))
        let recipeCount = Set(weekEntries.compactMap(\.recipeID) + weekListed.map(\.recipeID)).intersection(known).count
        let current = byRecipe ? T("shop.byRecipe") : T("shop.byAisle")
        let counted = open.filter { !$0.withoutAmount }
        let vague = open.filter(\.withoutAmount)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                BigNumber("\(open.count)", size: 56)
                Text(recipeCount == 0 ? T("shop.open") : TN("shop.summary", recipeCount))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(TN("count.items", open.count + done.count)
                                + (recipeCount == 0 ? "" : " " + TN("plan.meals.recipes", recipeCount)) + " · " + T("count.done", done.count))
            Adaptive(spacing: 10) {
                Button {
                    Haptics.tick()
                    grouping = byRecipe ? Grouping.aisle.rawValue : Grouping.recipe.rawValue
                } label: {
                    HStack(spacing: 4) {
                        Text(current)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Image(systemName: "arrow.up.arrow.down").font(.system(size: 12, weight: .semibold))
                    }
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shop.sort.a11y", current))
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                if !open.isEmpty {
                    Button {
                        Haptics.tap()
                        withAnimation(.easeInOut(duration: 0.2)) { inStore = true }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "cart").font(.system(size: 14, weight: .regular))
                            Text(T("shop.store"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .font(Typo.note().weight(.semibold))
                    }
                    .buttonStyle(SoftButtonStyle(height: 44, outlined: true))
                    .accessibilityHint(T("shop.store.hint"))
                }
            }
            .padding(.bottom, 4)
            if open.isEmpty {
                Text(T("shop.allDone"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 12)
            }
            groups(counted)
            if !vague.isEmpty { group(title: T("shop.noAmount"), vague) }
            if !done.isEmpty { doneSection(done) }
        }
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

    /// Abschnitt-Überschrift („Obst & Gemüse“): klein und halbfett, normale Schreibweise.
    private func groupHeader(_ title: String) -> some View {
        Text(title)
            .font(Typo.note().weight(.semibold))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 18)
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
                    AmountColumn(amount: item.withoutAmount ? "" : item.amount) {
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
                .padding(.top, 9)
                .padding(.bottom, showsBranch(item) ? 2 : 9)
                .frame(minHeight: 48)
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

    /// „●● 2 Rezepte ⌄“, aufgeklappt die Verzweigung mit Teilmengen.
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
                    ForEach(0..<min(item.recipes.count, 3), id: \.self) { _ in
                        Circle().fill(Palette.accent).frame(width: 7, height: 7)
                    }
                    Text(TN("books.count", item.recipes.count))
                        .padding(.leading, 2)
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
        .padding(.leading, typeSize.isAccessibilitySize ? 0 : 90)
        .padding(.bottom, open ? 0 : -14)
    }

    /// Herkunft zeigen: nach Gang immer, nach Rezept nur bei mehreren Rezepten; nie bei Erledigtem.
    private func showsOrigin(_ item: Item) -> Bool {
        !item.checked && !item.recipes.isEmpty && (grouping == Grouping.aisle.rawValue || item.recipes.count > 1)
    }

    /// Herkunft: ein Rezept als Punkt + Name, mehrere als Verzweigung mit Teilmengen („2 · Pasta“ / „1 · Ofenfeta“).
    @ViewBuilder
    private func origin(_ item: Item) -> some View {
        if item.parts.isEmpty {
            OriginBranch(parts: item.recipes.map { ShoppingPart(recipe: $0, quantity: nil) }, unit: nil)
        } else {
            OriginBranch(parts: item.parts, unit: item.unit)
        }
    }

    private func doneSection(_ done: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("shop.done"))
                    .font(Typo.note().weight(.semibold))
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
            .padding(.top, 10)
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
        .panel(padding: 16)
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

    /// Einzelansicht im Laden: eine Zutat groß, „Im Wagen“, die nächsten drei darunter, „Rückgängig“; „‹ Liste“ zurück.
    private func storeView(open: [Item], all: [Item]) -> some View {
        let queue = storeOrder(open)
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Adaptive(spacing: 10) {
                    Button {
                        Haptics.tick()
                        later = []
                        withAnimation(.easeInOut(duration: 0.2)) { inStore = false }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left").font(.system(size: 16, weight: .bold))
                            Text(T("shop.store.list"))
                        }
                    }
                    .buttonStyle(SoftButtonStyle(height: Look.icon))
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 6) }
                    Text(T("shop.store.left", queue.count))
                        .font(Typo.note())
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.top, 8)
                Text(T("shop.store"))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
                if let current = queue.first {
                    VStack(alignment: .leading, spacing: 10) {
                        Kicker(current.withoutAmount ? T("shop.noAmount") : current.aisle.title)
                        if !current.amount.isEmpty {
                            BigNumber(current.amount, size: 56)
                        }
                        Text(current.name)
                            .titleStyle(Typo.dishTitle())
                        if !current.unmerged.isEmpty {
                            Text(current.unmerged.map { "„" + $0 + "“" }.joined(separator: " · "))
                                .font(Typo.note())
                                .foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if !current.recipes.isEmpty {
                            Text(current.recipes.joined(separator: " · "))
                                .font(Typo.note())
                                .foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .panel(padding: 20)
                    Button {
                        toggle(current)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "cart").font(.system(size: 20, weight: .regular))
                            Text(T("shop.store.inCart"))
                        }
                    }
                    .buttonStyle(FilledButtonStyle(height: 76))
                    .accessibilityHint(current.name)
                    if queue.count > 1 {
                        // Nicht gefunden oder anderer Gang: ans Ende stellen, nicht abhaken.
                        Button {
                            Haptics.tick()
                            later.removeAll { $0 == current.id }
                            later.append(current.id)
                        } label: {
                            Text(T("shop.store.later")).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SoftButtonStyle(height: 52))
                        .accessibilityHint(T("shop.store.later.hint"))
                    }
                    let next = Array(queue.dropFirst().prefix(3))
                    if !next.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            Kicker(T("cook.after"))
                                .padding(.bottom, 6)
                            ForEach(next) { item in
                                Hairline()
                                AmountColumn(amount: item.amount) {
                                    Text(item.name)
                                        .font(Typo.body())
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .foregroundStyle(Palette.ink)
                                .padding(.vertical, 10)
                                .accessibilityElement(children: .combine)
                            }
                        }
                        .panel(padding: 16)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("shop.allDone"))
                            .font(Typo.section())
                            .foregroundStyle(Palette.ink)
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { inStore = false }
                        } label: {
                            Text(T("shop.store.list"))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SoftButtonStyle())
                    }
                    .panel(padding: 16)
                }
                if let undo, let item = all.first(where: { $0.id == undo.itemID }), item.checked {
                    Button {
                        performUndo(undo, all: all)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.uturn.backward").font(.system(size: 16, weight: .bold))
                            Text(T("shop.undo"))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SoftButtonStyle())
                    .accessibilityLabel(T("shop.undo.a11y", undo.name))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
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

    /// Helle Kapsel über der Menüleiste (Karte, feine Linie, leichter Schatten): „Risottoreis abgehakt · ↶ Rückgängig“.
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
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 20)
        .frame(minHeight: 52)
        .background(
            Capsule()
                .fill(Palette.card)
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
        )
        .overlay(Capsule().strokeBorder(Palette.line, lineWidth: Look.line))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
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
