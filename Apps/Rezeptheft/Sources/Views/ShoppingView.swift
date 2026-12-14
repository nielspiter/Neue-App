import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste (Bonschiene: Kassenbon, zusammengezählt): aus dem Plan der gewählten Woche berechnet, gleiche Zutaten zusammengezählt,
/// eigene Einträge getrennt; nach Gang oder nach Rezept; „Habe ich immer“ ausgeblendet.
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

    enum Grouping: String { case aisle, recipe }

    /// Eine Zeile der Anzeige: berechnet (aus dem Plan) oder eigener Eintrag.
    struct Item: Identifiable {
        enum Source {
            case line(ShoppingLine)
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
    }

    private var calendar: Calendar { .current }
    private var weekStart: Date { nav.weekStart }

    private var weekEntries: [PlanEntry] {
        let set = Set(Week.days(from: weekStart).map { calendar.startOfDay(for: $0) })
        return entries.filter { set.contains(calendar.startOfDay(for: $0.day)) }
    }

    /// Rezepte ohne Plan auf der Liste dieser Woche (nur solche, die es noch gibt).
    private var weekListed: [ShoppingRecipe] {
        let ids = Set(recipes.map(\.id))
        return ShoppingBuilder.extras(listedRecipes, weekStart: weekStart).filter { ids.contains($0.recipeID) }
    }

    private var checkedKeys: Set<String> {
        Set(checks.filter { calendar.isDate($0.weekStart, inSameDayAs: weekStart) }.map(\.key))
    }

    private var items: [Item] {
        let lines = ShoppingBuilder.lines(entries: weekEntries, recipes: recipes, staples: Set(staples.map(\.key)),
                                          extras: weekListed)
        let done = checkedKeys
        var result: [Item] = lines.map { line in
            Item(id: "line:" + line.id, source: .line(line),
                 amount: Self.amountText(line),
                 name: line.name, recipes: line.recipes, unmerged: line.unmerged, aisle: line.aisle,
                 checked: done.contains(line.id))
        }
        result += extras.map { extra in
            Item(id: "extra:" + extra.id.uuidString, source: .extra(extra), amount: "", name: extra.text, recipes: [],
                 unmerged: [], aisle: Aisle(rawValue: extra.aisle) ?? .other, checked: extra.checked)
        }
        return result
    }

    /// Menge mit Einheit, z. B. „1,2 kg“; ohne Menge leer.
    private static func amountText(_ line: ShoppingLine) -> String {
        guard let q = line.quantity else { return "" }
        let parts: [String?] = [Quantity.format(q), line.unit?.label]
        return parts.compactMap { $0 }.joined(separator: " ")
    }

    var body: some View {
        let all = items
        let open = all.filter { !$0.checked }
        let done = all.filter(\.checked)
        let shareBody = Self.shareText(open: open, week: WeekLabel.range(weekStart))
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header(open: open.count, done: done.count, share: shareBody)
                    weekRow
                    if all.isEmpty {
                        emptyState
                    } else {
                        receipt(open: open, done: done)
                    }
                    if !weekListed.isEmpty { listedSection }
                    staplesLine
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .steelBackground()
            .navigationTitle(T("tab.shopping"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { ShoppingAddSheet() }
            .sheet(isPresented: $showStaples) {
                NavigationStack { StaplesEditor() }.tint(Palette.accent)
            }
        }
    }

    private func header(open: Int, done: Int, share: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("tab.shopping"))
                    .font(Typo.screenTitle())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 6)
            if open > 0 {
                ShareLink(item: share) {
                    SquareIcon(symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shop.share"))
            }
            Button {
                showAdd = true
            } label: {
                Label(T("shop.add"), systemImage: "plus")
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .buttonStyle(OutlineButtonStyle(height: Bon.square))
        }
        .padding(.top, 8)
    }

    /// Woche der Liste (folgt dem Plan): vor und zurück.
    private var weekRow: some View {
        HStack(spacing: 10) {
            SquareIconButton(symbol: "chevron.left", label: T("plan.week.prev"), size: 44) {
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: weekStart) ?? weekStart
            }
            Text(T("shop.week", WeekLabel.range(weekStart)))
                .font(Typo.bodyBold(16))
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
            SquareIconButton(symbol: "chevron.right", label: T("plan.week.next"), size: 44) {
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("shop.empty.title"))
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("shop.empty.text"))
                .font(Typo.body())
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("shop.empty.button")) { nav.tab = .plan }
                .buttonStyle(OutlineButtonStyle())
        }
        .bon(padding: 16, torn: true)
    }

    /// Ein Einkaufsbon über die ganze Liste: dunkler Kopf mit Summenzeile, Gang-Abschnitte, Mengen rechtsbündig, Erledigtes am Ende.
    private func receipt(open: [Item], done: [Item]) -> some View {
        let byRecipe = grouping == Grouping.recipe.rawValue
        let recipeCount = Set(weekEntries.compactMap(\.recipeID) + weekListed.map(\.recipeID)).count
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T("shop.bon.title", calendar.component(.weekOfYear, from: weekStart)))
                        .font(Typo.section())
                        .foregroundStyle(Palette.onDark)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 4)
                    Button {
                        Haptics.tick()
                        grouping = byRecipe ? Grouping.aisle.rawValue : Grouping.recipe.rawValue
                    } label: {
                        Text(byRecipe ? T("shop.byAisle") : T("shop.byRecipe"))
                            .font(Typo.button(16))
                            .underline()
                            .foregroundStyle(Palette.onDark)
                            .multilineTextAlignment(.trailing)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("shop.sort.a11y", byRecipe ? T("shop.byAisle") : T("shop.byRecipe")))
                }
                Text(T("shop.bon.sum", open.count + done.count, recipeCount, done.count))
                    .font(Typo.bodyBold(16))
                    .foregroundStyle(Palette.onDark)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.dark)
            VStack(alignment: .leading, spacing: 0) {
                if open.isEmpty {
                    Text(T("shop.allDone"))
                        .font(Typo.section())
                        .foregroundStyle(Palette.ok)
                        .padding(.vertical, 12)
                }
                groups(open)
                if !done.isEmpty { doneSection(done) }
            }
            .bon(padding: 14, torn: true)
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

    /// Bon-Abschnitt mit zentrierter Überschrift „— Obst & Gemüse —“.
    private func groupHeader(_ title: String) -> some View {
        Text("— " + title + " —")
            .font(Typo.label(14))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 14)
            .padding(.bottom, 6)
            .accessibilityAddTraits(.isHeader)
    }

    private func group(title: String, _ list: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            groupHeader(title)
            ForEach(list) { item in
                DashedRule()
                row(item)
            }
        }
    }

    private func row(_ item: Item) -> some View {
        Button {
            toggle(item)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    Rectangle()
                        .fill(item.checked ? Palette.mute : Color.clear)
                    Rectangle()
                        .strokeBorder(item.checked ? Palette.mute : Palette.ink, lineWidth: Bon.border)
                    if item.checked {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Palette.card)
                    }
                }
                .frame(width: 32, height: 32)
                Text(item.amount)
                    .font(Typo.amount(17))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 70, alignment: .trailing)
                    .padding(.top, 4)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(Typo.rowTitle())
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if !item.checked && !item.recipes.isEmpty
                        && (grouping == Grouping.aisle.rawValue || item.recipes.count > 1) {
                        Text(item.recipes.joined(separator: ", "))
                            .font(Typo.note())
                            .foregroundStyle(Palette.mute)
                            .lineLimit(2)
                            .accessibilityLabel(T("shop.fromRecipes", item.recipes.count) + ": " + item.recipes.joined(separator: ", "))
                    }
                    if !item.checked && !item.unmerged.isEmpty {
                        Text(T("shop.check", item.unmerged.joined(separator: ", ")))
                            .font(Typo.bodyBold(15))
                            .foregroundStyle(Palette.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 4)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.ink)
            .strikethrough(item.checked, color: Palette.ink)
            .opacity(item.checked ? 0.55 : 1)
            .padding(.vertical, 10)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(item.checked ? .isSelected : [])
        .contextMenu {
            switch item.source {
            case .line(let line):
                Button {
                    addStaple(line.name)
                } label: {
                    Label(T("shop.staple"), systemImage: "archivebox")
                }
            case .extra(let extra):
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

    private func doneSection(_ done: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("— " + T("shop.done") + " —")
                    .font(Typo.label(14))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    clearDone()
                } label: {
                    Text(T("shop.clearDone"))
                        .font(Typo.button(16))
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 10)
            ForEach(done) { item in
                DashedRule()
                row(item)
            }
        }
    }

    /// Rezepte, die ohne Plan auf der Liste stehen („Zur Einkaufsliste“ auf der Rezeptseite), mit Entfernen.
    private var listedSection: some View {
        let byID = Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(T("shop.listed"))
                .padding(.bottom, 6)
            ForEach(weekListed) { entry in
                DashedRule()
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(byID[entry.recipeID]?.title ?? "")
                            .font(Typo.rowTitle(17))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(entry.skipped.isEmpty
                             ? T("common.servings", entry.servings)
                             : T("common.servings", entry.servings) + " · " + T("shop.listed.skipped", entry.skipped.count))
                            .font(Typo.note())
                            .foregroundStyle(Palette.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 6)
                    SquareIconButton(symbol: "xmark", label: T("shop.listed.remove"), size: 44) {
                        Haptics.tick()
                        context.delete(entry)
                        try? context.save()
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .bon(padding: 14, torn: true)
    }

    /// Offene Posten als Text zum Teilen: nach Gang, Menge vor der Zutat.
    static func shareText(open: [Item], week: String) -> String {
        var out: [String] = [T("shop.share.title", week)]
        for aisle in Aisle.ordered {
            let list = open.filter { $0.aisle == aisle }
            guard !list.isEmpty else { continue }
            out.append("")
            out.append(aisle.title.uppercased(with: AppLanguage.locale))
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
                (Text(T("shop.staples.title") + ": ").font(Typo.bodyBold(16))
                    + Text(staples.isEmpty ? T("shop.staples.none") : staples.map(\.name).joined(separator: " · ")).font(Typo.body(16)))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("common.change"))
                    .font(Typo.button(16))
                    .foregroundStyle(Palette.ink)
                    .underline()
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Aktionen

    private func toggle(_ item: Item) {
        Haptics.tick()
        switch item.source {
        case .line(let line):
            let matching = checks.filter { $0.key == line.id && calendar.isDate($0.weekStart, inSameDayAs: weekStart) }
            if matching.isEmpty {
                context.insert(ShoppingCheck(key: line.id, weekStart: weekStart))
            } else {
                matching.forEach { context.delete($0) }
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

    private func clearDone() {
        for check in checks where calendar.isDate(check.weekStart, inSameDayAs: weekStart) { context.delete(check) }
        for extra in extras where extra.checked { context.delete(extra) }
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
                    .foregroundStyle(Palette.mute)
                TextEditor(text: $text)
                    .focused($focused)
                    .font(Typo.body())
                    .scrollContentBackground(.hidden)
                    .bonField(padding: 8)
            }
            .padding(16)
            .steelBackground()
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
        .tint(Palette.accent)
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
                        .foregroundStyle(Palette.accent)
                }
            } footer: {
                Text(T("staples.footer"))
            }
            .listRowBackground(Palette.card)
            Section {
                if staples.isEmpty {
                    Text(T("shop.staples.none")).foregroundStyle(Palette.mute)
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
        .steelBackground()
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
