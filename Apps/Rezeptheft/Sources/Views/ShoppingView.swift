import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste: aus dem Plan der gewählten Woche berechnet, gleiche Zutaten zusammengezählt, nach Gang oder Rezept.
/// Oben zeigt ein Balken, wie viel besorgt ist, darunter Ordnen, Teilen und „+ Eintrag“; jede Zeile ist ganz tippbar.
/// Unten fest „Im Laden“: eine Zutat riesig in echter Stückzahl auf ihrer Farbe, Knöpfe unten fest.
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
    @State private var saveFailed = false

    init(inStore: Bool = false) {
        _inStore = State(initialValue: inStore)
    }

    struct UndoItem: Equatable {
        let token = UUID()
        let itemID: String
        let name: String
        /// Gelöschter eigener Eintrag; `nil` = nur abgehakt. Diese Zeile verschwindet nicht von selbst.
        var deleted: ShoppingExtra.Copy?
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
        /// Schon besorgte Menge, wenn nur noch ein Rest fehlt („2 von 4 besorgt“).
        var had: String?
        /// Zubereitung aus dem Rezept („fein gewürfelt“): trennt die Ware nicht, bleibt aber lesbar.
        var note: String?
        /// „Tasse“ ohne genormtes Maß: wird nicht umgerechnet.
        var localCup = false
        /// Sprache des Rezepts, für die Einheit.
        var language: String?

        /// Teilmenge dieser Zeile in den gewählten Maßen.
        func text(_ quantity: Double?, _ lower: Double?) -> String {
            var line = IngredientLine(quantity: quantity, unit: unit, name: "", raw: "", confident: true)
            line.lower = lower
            line.localCup = localCup
            line.language = language
            return IngredientFormat.amount(UnitSystem.convert(line, to: Prefs.units))
        }

        /// „Noch 2“, wenn ein Teil schon besorgt ist, sonst „2“.
        var need: String {
            if amount.isEmpty || withoutAmount { return "" }
            return had == nil ? amount : T("shop.still", amount)
        }

        @MainActor
        var form: ZutatForm { ZutatCache.form(name, unit: unit) }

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
            var item = Item(id: "line:" + line.id, source: .line(row), amount: IngredientFormat.amount(UnitSystem.convert(line.amountLine, to: Prefs.units)),
                            name: Mehrzahl.name(line.name, quantity: line.quantity, unit: line.unit, language: line.language ?? AppLanguage.current) + Quantity.size(line.amountLine),
                            recipes: line.recipes, unmerged: line.unmerged, aisle: line.aisle,
                            checked: row.state == .checked, parts: line.parts, unit: line.unit)
            item.note = line.note
            item.localCup = line.localCup
            item.language = line.language
            item.had = row.had.map {
                T("shop.had", item.text($0, nil), IngredientFormat.amount(UnitSystem.convert(row.full.amountLine, to: Prefs.units)))
            }
            return item
        }
        result += extras.map { extra in
            // „2 Zitronen“ steht wie die übrigen Zeilen: Menge links, Name daneben.
            let parsed = IngredientParser.parse(extra.text)
            let split = parsed.quantity != nil && parsed.name != parsed.raw
            let shown = UnitSystem.convert(parsed, to: Prefs.units)
            var item = Item(id: "extra:" + extra.id.uuidString, source: .extra(extra),
                            amount: split ? IngredientFormat.amount(shown) : "", name: split ? IngredientFormat.name(shown) : extra.text,
                            recipes: [], unmerged: [], aisle: Aisle(rawValue: extra.aisle) ?? .other, checked: extra.checked)
            if split {
                item.unit = parsed.unit
                item.language = parsed.language
            }
            return item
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
                        .rollEnde()
                        .padding(.bottom, 28)
                    }
                    .clearStatusBar()
                    .festerFuss { listFooter(open: open, all: all) }
                    .onAppear {
                        // Nur für automatische Bildschirmfotos: `-shotUndo YES` zeigt die Zeile nach „Löschen“.
                        if UserDefaults.standard.bool(forKey: "shotUndo") {
                            let gone = ShoppingExtra(text: "Küchenrolle")
                            undo = UndoItem(itemID: "shot", name: gone.text, deleted: gone.copy)
                        }
                    }
                }
            }
            .screenBg()
            .navigationTitle(T("tab.shopping"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { ShoppingAddSheet() }
            .sheet(isPresented: $showStaples) {
                NavigationStack { StaplesEditor() }.tint(Palette.ink)
            }
            .saveFailedAlert(isPresented: $saveFailed)
        }
    }

    /// Kopf: Woche mit ‹ ›, Titel, „8 offen, 15 besorgt“ mit dem Balken, darunter „+ Eintrag“, „nach Gang“ und Teilen.
    private func header(open: [Item], done: [Item], share: String) -> some View {
        let total = open.count + done.count
        return VStack(alignment: .leading, spacing: 0) {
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
            }
            FittedTitle(T("tab.shopping"))
                .accessibilityAddTraits(.isHeader)
            if total > 0 {
                Text(T("shop.progress", open.count, done.count))
                    .font(Typo.note().monospacedDigit())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                FortschrittBalken(done: done.count, total: total)
                    .padding(.top, 10)
            }
            HStack(spacing: 4) {
                addButton
                Spacer(minLength: 8)
                if !open.isEmpty {
                    ordnen
                    ShareLink(item: share) { RoundIcon(symbol: "square.and.arrow.up") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("shop.share"))
                        .padding(.trailing, -10)
                }
            }
            .padding(.top, 6)
        }
    }

    /// „nach Gang ⌄“: Ordnung der Liste.
    private var ordnen: some View {
        Menu {
            Picker(T("sort.menu"), selection: $grouping) {
                Text(T("shop.byAisle")).tag(Grouping.aisle.rawValue)
                Text(T("shop.byRecipe")).tag(Grouping.recipe.rawValue)
            }
        } label: {
            HStack(spacing: 5) {
                Text(grouping == Grouping.recipe.rawValue ? T("shop.byRecipe") : T("shop.byAisle"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Image(systemName: "chevron.up.chevron.down").font(.system(.caption2, design: .default, weight: .semibold))
            }
            .font(Typo.body())
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("sort.menu"))
        .accessibilityValue(grouping == Grouping.recipe.rawValue ? T("shop.byRecipe") : T("shop.byAisle"))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var addButton: some View {
        Button { showAdd = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                Text(T("shop.add")).lineLimit(1).minimumScaleFactor(0.8)
            }
            .font(Typo.bodyBold())
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        LeereSeite(form: .tomate, title: T("shop.empty.title"), text: T("shop.empty.text")) {
            Button(T("shop.empty.button")) { nav.tab = .plan }
                .buttonStyle(FilledButtonStyle())
        }
        .padding(.top, 20)
    }

    /// Fest am Daumen: „Im Laden“, direkt nach dem Abhaken darüber „Rückgängig“.
    @ViewBuilder
    private func listFooter(open: [Item], all: [Item]) -> some View {
        if undo != nil || !open.isEmpty {
            VStack(spacing: 2) {
                if let undo { undoBar(undo, all: all) }
                if !open.isEmpty { storeButton }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 8)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private var storeButton: some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.2)) { inStore = true }
        } label: {
            Text(T("shop.store")).lineLimit(1)
        }
        .buttonStyle(FilledButtonStyle())
        .accessibilityHint(T("shop.store.hint"))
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

    /// Gang-Abschnitte, „Ohne feste Menge“, Erledigtes am Ende.
    private func receipt(open: [Item], done: [Item]) -> some View {
        let counted = open.filter { !$0.withoutAmount }
        let vague = open.filter(\.withoutAmount)
        return VStack(alignment: .leading, spacing: 0) {
            if open.isEmpty {
                Text(T("shop.allDone"))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 20)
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

    /// Abschnitt-Überschrift („Obst & Gemüse“).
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

    /// Zeile: Form, „**Noch 2** rote Paprika“, darunter „2 von 4 besorgt · 2 Rezepte ⌄“, rechts das Abhakfeld. Die ganze Zeile
    /// hakt ab, nur „2 Rezepte ⌄“ klappt die Teilmengen auf.
    private func row(_ item: Item) -> some View {
        HStack(alignment: .center, spacing: 12) {
            ZutatIcon(form: item.form, faded: item.checked)
            VStack(alignment: .leading, spacing: 1) {
                listTitle(item)
                    .strikethrough(item.checked, color: Palette.sub)
                    .foregroundStyle(item.checked ? Palette.sub : Palette.ink)
                if !item.checked {
                    hints(item)
                    if opened.contains(item.id), showsBranch(item) { origin(item).padding(.top, 2) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            CheckBox(checked: item.checked)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 54)
        .contentShape(Rectangle())
        .onTapGesture { toggle(item) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(item))
        .accessibilityAddTraits(item.checked ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { toggle(item) }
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
                    save()
                }
                Button {
                    // Der Eintrag verschwindet erst, wenn „Habe ich immer“ gesichert ist.
                    guard addStaple(IngredientParser.parse(extra.text).name) else { return }
                    context.delete(extra)
                    save()
                } label: {
                    Label(T("shop.staple"), systemImage: "archivebox")
                }
                Button(role: .destructive) {
                    let entry = UndoItem(itemID: item.id, name: item.name, deleted: extra.copy)
                    context.delete(extra)
                    guard save() else { return }
                    withAnimation(.easeInOut(duration: 0.2)) { undo = entry }
                } label: {
                    Label(T("common.delete"), systemImage: "trash")
                }
            }
        }
    }

    /// Menge und Name in einer Zeile; bei sehr großer Schrift untereinander, damit kein Wort zerbricht.
    @ViewBuilder
    private func listTitle(_ item: Item) -> some View {
        if typeSize.isAccessibilitySize {
            if !item.need.isEmpty {
                Text(item.need)
                    .font(Typo.amount())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            GrosseZeile(item.name, faded: item.checked)
        } else {
            rowTitle(item)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func rowTitle(_ item: Item) -> Text {
        let name = Text(item.name).font(Typo.body())
        guard !item.need.isEmpty else { return name }
        return Text(item.need).font(Typo.amount()) + Text(verbatim: " ") + name
    }

    /// Für VoiceOver: Menge, Zutat, Stand und alle Rezepte mit ihren Teilmengen.
    private func spoken(_ item: Item) -> String {
        var parts = [item.need.isEmpty ? item.name : item.need + " " + item.name]
        if let note = item.note { parts.append(note) }
        if let had = item.had { parts.append(had) }
        parts += item.unmerged
        parts += originLines(item)
        return parts.joined(separator: ", ")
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

    /// Kleine Zeilen unter dem Namen: Unklares, schon Besorgtes und Herkunft.
    @ViewBuilder
    private func hints(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            if let note = item.note { Text(note) }
            if !item.unmerged.isEmpty {
                Text(item.withoutAmount ? item.unmerged.map { "„" + $0 + "“" }.joined(separator: " · ")
                     : T("shop.check", item.unmerged.joined(separator: ", ")))
            }
            Adaptive(spacing: 5) {
                if let had = item.had {
                    Text(showsOrigin(item) && !typeSize.isAccessibilitySize ? had + " ·" : had)
                }
                if showsBranch(item) {
                    branchButton(item)
                } else if showsOrigin(item) {
                    Text(item.recipes[0])
                }
            }
        }
        .font(Typo.small())
        .foregroundStyle(Palette.sub)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func showsBranch(_ item: Item) -> Bool { showsOrigin(item) && item.recipes.count > 1 }

    /// „2 Rezepte ⌄“: klappt die Teilmengen auf.
    private func branchButton(_ item: Item) -> some View {
        let open = opened.contains(item.id)
        return Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) {
                if open { opened.remove(item.id) } else { opened.insert(item.id) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(TN("books.count", item.recipes.count))
                Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 11, weight: .semibold))
            }
            // Größere Tippfläche, ohne die Zeile höher zu machen.
            .padding(EdgeInsets(top: 10, leading: 4, bottom: 14, trailing: 28))
            .contentShape(Rectangle())
            .padding(EdgeInsets(top: -10, leading: -4, bottom: -14, trailing: -28))
        }
        .buttonStyle(.plain)
    }

    /// Herkunft zeigen: nach Gang immer, nach Rezept nur bei mehreren Rezepten; nie bei Erledigtem.
    private func showsOrigin(_ item: Item) -> Bool {
        !item.checked && !item.recipes.isEmpty && (grouping == Grouping.aisle.rawValue || item.recipes.count > 1)
    }

    /// Teilmengen je Rezept: „2 Stück · Ofengemüse“.
    private func originLines(_ item: Item) -> [String] {
        let parts = item.parts.isEmpty ? item.recipes.map { ShoppingPart(recipe: $0, quantity: nil) } : item.parts
        return parts.map { part in
            let amount = item.text(part.quantity, part.lower)
            return amount.isEmpty ? part.recipe : amount + " · " + part.recipe
        }
    }

    private func origin(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(originLines(item).enumerated()), id: \.offset) { _, line in
                Text(line).fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(Typo.small())
        .foregroundStyle(Palette.sub)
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
                        Text(([byID[entry.recipeID]?.servingsKnown == false ? nil : TN("common.servings", entry.servings),
                               entry.skipped.isEmpty ? nil : TN("shop.listed.skipped", entry.skipped.count)] as [String?])
                            .compactMap { $0 }.joined(separator: " · "))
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
                        save()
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
                out.append("☐ " + (item.amount.isEmpty ? item.name : item.amount + " " + item.name) + (item.note.map { ", " + $0 } ?? ""))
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

    /// Einzelansicht im Laden: eine Zutat riesig, was danach kommt klein; „Später“, „Im Wagen“ und „Rückgängig“ unten fest.
    private func storeView(open: [Item], all: [Item]) -> some View {
        let queue = storeOrder(open)
        return GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let current = queue.first {
                        BildKopf(zutaten: Self.bild(current), top: top, height: storeHeight(proxy))
                            .overlay(alignment: .top) { storeTop(queue.count) }
                        VStack(alignment: .leading, spacing: 0) {
                            storeItem(current, all: all)
                            if queue.count > 1 { storeNext(queue[1]).padding(.top, typeSize.isAccessibilitySize ? 12 : 20) }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                    } else {
                        BildKopf(zutaten: Self.einkauf(all.filter(\.checked)), top: top, height: storeHeight(proxy))
                            .overlay(alignment: .top) { storeTop(0) }
                        FittedTitle(T("shop.allDone"))
                            .accessibilityAddTraits(.isHeader)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                    }
                }
                .rollEnde()
                .padding(.bottom, 20)
            }
            .uhrUeberBild(top)
            .festerFuss { storeBar(queue, all: all) }
        }
    }

    private func storeHeight(_ proxy: GeometryProxy) -> CGFloat {
        BildKopf.hoehe(proxy, share: typeSize.isAccessibilitySize ? 0.26 : 0.55)
    }

    /// „‹ Liste“ und „noch 9 Zutaten“ auf dem Bild.
    private func storeTop(_ left: Int) -> some View {
        HStack(spacing: 10) {
            Button {
                Haptics.tick()
                leaveStore()
            } label: {
                BildKapsel {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text(T("shop.store.list"))
                    }
                }
            }
            .buttonStyle(.plain)
            Spacer(minLength: 6)
            if left > 0 { BildKapsel { Text(TN("shop.store.left", left)) } }
        }
        .padding(.horizontal, 20)
    }

    /// Das Bild einer Zeile: „Noch 2 rote Paprika“ sind zwei Paprika, „500 g Mehl“ fünfhundert Punkte.
    static func bild(_ item: Item) -> [RezeptZutat] {
        let text = item.amount.isEmpty ? item.name : item.amount + " " + item.name
        var zutat = Zutaten.make(title: "", ingredients: [IngredientParser.parse(text)], steps: [])
        // Form wie in der Liste, auch wenn der zusammengesetzte Text anders gelesen würde.
        if !zutat.isEmpty { zutat[0].form = Zutaten.form(for: item.name, unit: item.unit) }
        return zutat
    }

    /// Alles Besorgte in einem Bild, wenn nichts mehr offen ist.
    static func einkauf(_ items: [Item]) -> [RezeptZutat] {
        let lines = items.prefix(16).map { IngredientParser.parse($0.amount.isEmpty ? $0.name : $0.amount + " " + $0.name) }
        return Zutaten.make(title: "", ingredients: lines, steps: [])
    }

    /// „4 von 8 Zutaten erledigt“ in der Abteilung dieser Zutat.
    static func abteilung(_ aisle: Aisle, in all: [Item]) -> (done: Int, total: Int) {
        let list = all.filter { $0.aisle == aisle }
        return (list.filter(\.checked).count, list.count)
    }

    private func leaveStore() {
        later = []
        withAnimation(.easeInOut(duration: 0.2)) { inStore = false }
    }

    /// Eine Zutat, auf Armlänge lesbar: Menge riesig, Name, Abteilung mit ihrem Stand.
    private func storeItem(_ item: Item, all: [Item]) -> some View {
        let stand = Self.abteilung(item.aisle, in: all)
        return VStack(alignment: .leading, spacing: 0) {
            if !item.need.isEmpty {
                // Die leichten Ziffern haben links Luft: optisch an die Kante des Namens rücken.
                BigNumber(item.need, size: 78, limit: 84)
                    .padding(.leading, -5)
            }
            FittedTitle(item.name, size: item.need.isEmpty ? 54 : 38, limit: 56)
            VStack(alignment: .leading, spacing: 2) {
                // Eine Zahl reicht: Wie viel noch fehlt, steht oben rechts. Vorgelesen wird auch der Stand der Abteilung.
                Text(item.aisle.title)
                    .accessibilityLabel(item.aisle.title + ": " + T(stand.total == 1 ? "shop.store.aisle.one" : "shop.store.aisle", stand.done, stand.total))
                if let note = item.note { Text(note) }
                if item.withoutAmount { Text(T("shop.noAmount")) }
                // Bei sehr großer Schrift zählt nur Menge, Name und Ort; der Rest bliebe unter dem Knopf.
                if let had = item.had, !typeSize.isAccessibilitySize { Text(had) }
                if !item.unmerged.isEmpty {
                    Text(item.unmerged.map { "„" + $0 + "“" }.joined(separator: " · "))
                }
                if !item.recipes.isEmpty, !typeSize.isAccessibilitySize {
                    Text(item.recipes.joined(separator: " · "))
                }
            }
            .font(Typo.body())
            .foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// „Danach: 2 Zwiebeln“.
    private func storeNext(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 8 : 14) {
            Hairline()
            // Bei sehr großer Schrift steht „Danach“ über der Zutat, sonst bliebe ihr kaum Breite.
            let isLarge = typeSize.isAccessibilitySize
            let row = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
            row {
                Text(T("cook.after"))
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .fixedSize()
                if !isLarge { ZutatIcon(form: item.form) }
                rowTitle(item)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(Typo.body())
            // Der Name der nächsten Zutat muss ganz über den Knöpfen stehen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .accessibilityElement(children: .combine)
    }

    /// Fest am Daumen: „Später“, „Im Wagen“ (72 pt), direkt nach dem Abhaken „Rückgängig“.
    @ViewBuilder
    private func storeBar(_ queue: [Item], all: [Item]) -> some View {
        VStack(spacing: 4) {
            if let undo, let item = all.first(where: { $0.id == undo.itemID }), item.checked {
                undoBar(undo, all: all)
            }
            if let current = queue.first {
                HStack(spacing: 10) {
                    if queue.count > 1 {
                        // Nicht gefunden oder anderer Gang: ans Ende stellen, nicht abhaken.
                        Button {
                            Haptics.tick()
                            later.removeAll { $0 == current.id }
                            later.append(current.id)
                        } label: {
                            Text(T("shop.store.later")).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .buttonStyle(SoftButtonStyle(height: Look.bigButton))
                        .accessibilityHint(T("shop.store.later.hint"))
                    }
                    Button {
                        toggle(current)
                    } label: {
                        Text(T("shop.store.inCart"))
                            .font(.system(.title2, design: .default, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                    .buttonStyle(FilledButtonStyle(height: Look.bigButton))
                    .accessibilityHint(current.name)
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
            Text(T(undo.deleted == nil ? "shop.undo.done" : "shop.undo.deleted", undo.name))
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
            .accessibilityLabel(undo.deleted == nil ? T("shop.undo.a11y", undo.name) : T("shop.undo") + ": " + undo.name)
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
        if let copy = entry.deleted {
            context.insert(ShoppingExtra(copy))
            // Scheitert es, bleibt „Rückgängig“ stehen.
            guard save() else { return }
        } else if let item = all.first(where: { $0.id == entry.itemID }), item.checked {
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
        if !save() { undo = nil }
    }

    /// Sichern; scheitert es, steht die Liste wieder wie davor und es wird gemeldet.
    @discardableResult
    private func save() -> Bool {
        let done = context.sichern()
        if !done { saveFailed = true }
        return done
    }

    /// `false` nur, wenn das Sichern gescheitert ist.
    @discardableResult
    private func addStaple(_ name: String) -> Bool {
        let key = IngredientParser.key(for: name)
        guard !key.isEmpty, !staples.contains(where: { $0.currentKey == key }) else { return true }
        context.insert(PantryStaple(name: name))
        guard save() else { return false }
        Haptics.success()
        return true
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
        if save() { undo = nil }
    }

    private func showHidden() {
        for check in weekChecks where check.cleared { check.cleared = false }
        save()
    }
}

/// Eigene Einträge: mehrere Zeilen auf einmal (je Zeile ein Eintrag).
struct ShoppingAddSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var saved = false
    @State private var saveFailed = false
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
        .saveFailedAlert(isPresented: $saveFailed)
        .presentationDetents([.medium, .large])
    }

    private func save() {
        guard !saved else { return }
        saved = true
        let lines = text.components(separatedBy: .newlines)
            .map { IngredientParser.cleanLine($0) }
            .filter { !$0.isEmpty }
        for line in lines { context.insert(ShoppingExtra(text: line)) }
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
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
    @State private var saveFailed = false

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
            .listRowBackground(Palette.tile)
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
                    if !context.sichern() { saveFailed = true }
                }
            }
            .listRowBackground(Palette.tile)
        }
        .scrollContentBackground(.hidden)
        .screenBg()
        .navigationTitle(T("shop.staples.title"))
        .saveFailedAlert(isPresented: $saveFailed)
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
        if !staples.contains(where: { $0.currentKey == key }) {
            context.insert(PantryStaple(name: name))
            guard context.sichern() else {
                saveFailed = true
                return
            }
        }
        newName = ""
    }
}
