import SwiftUI
import SwiftData
import PhotoCore

/// Einkaufsliste (Entwurf Einkauf-A1): aus dem Plan der gewählten Woche berechnet, gleiche Zutaten zusammengezählt,
/// eigene Einträge getrennt; nach Gang oder nach Rezept; „Habe ich immer“ ausgeblendet.
struct ShoppingView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query(sort: \PantryStaple.name) private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query(sort: \ShoppingExtra.createdAt) private var extras: [ShoppingExtra]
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

    private var checkedKeys: Set<String> {
        Set(checks.filter { calendar.isDate($0.weekStart, inSameDayAs: weekStart) }.map(\.key))
    }

    private var items: [Item] {
        let lines = ShoppingBuilder.lines(entries: weekEntries, recipes: recipes, staples: Set(staples.map(\.key)))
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
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header(open: open.count, done: done.count)
                    weekRow
                    addRow
                    if all.isEmpty {
                        emptyState
                    } else if open.isEmpty {
                        Text(T("shop.allDone"))
                            .font(.heft(.title3))
                            .foregroundStyle(Palette.basil)
                            .padding(.vertical, 8)
                    }
                    groups(open)
                    if !done.isEmpty { doneSection(done) }
                    staplesBox
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .paperBackground()
            .navigationTitle(T("tab.shopping"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { ShoppingAddSheet() }
            .sheet(isPresented: $showStaples) {
                NavigationStack { StaplesEditor() }.tint(Palette.tomato)
            }
        }
    }

    private func header(open: Int, done: Int) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("tab.shopping"))
                    .font(.heft(.largeTitle))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(T("shop.counts", open, done))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 6)
            HeftSegments(options: [(Grouping.aisle.rawValue, T("shop.byAisle")), (Grouping.recipe.rawValue, T("shop.byRecipe"))],
                         selection: $grouping)
                .fixedSize()
                .padding(.top, 6)
        }
        .padding(.top, 8)
    }

    private var weekRow: some View {
        HStack(spacing: 4) {
            Button {
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: weekStart) ?? weekStart
            } label: {
                Image(systemName: "chevron.left").frame(width: 36, height: 32)
            }
            .accessibilityLabel(T("plan.week.prev"))
            Text(T("shop.week", WeekLabel.range(weekStart)))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Palette.muted)
            Button {
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
            } label: {
                Image(systemName: "chevron.right").frame(width: 36, height: 32)
            }
            .accessibilityLabel(T("plan.week.next"))
            Spacer()
        }
        .foregroundStyle(Palette.ink)
        .buttonStyle(.plain)
    }

    private var addRow: some View {
        Button {
            showAdd = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus").foregroundStyle(Palette.tomato)
                Text(T("shop.add")).foregroundStyle(Palette.muted)
                Spacer()
            }
            .font(.body)
            .heftCard(padding: 14, radius: 14)
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("shop.empty.title"))
                .font(.heft(.title3))
                .foregroundStyle(Palette.ink)
            Text(T("shop.empty.text"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("shop.empty.button")) { nav.tab = .plan }
                .buttonStyle(OutlineButtonStyle(tint: Palette.tomato))
        }
        .padding(.vertical, 8)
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

    private func group(title: String, _ list: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(title)
                .padding(.top, 8)
                .padding(.bottom, 4)
            ForEach(Array(list.enumerated()), id: \.element.id) { index, item in
                row(item)
                if index < list.count - 1 {
                    Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 44)
                }
            }
        }
    }

    private func row(_ item: Item) -> some View {
        Button {
            toggle(item)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(item.checked ? Palette.muted : Palette.line)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        if !item.amount.isEmpty {
                            Text(item.amount).font(.body.weight(.bold))
                        }
                        Text(item.name).font(.body)
                    }
                    .foregroundStyle(item.checked ? Palette.muted : Palette.ink)
                    .strikethrough(item.checked, color: Palette.muted)
                    .multilineTextAlignment(.leading)
                    if !item.checked && item.recipes.count > 1 {
                        HStack(spacing: 6) {
                            Text(T("shop.fromRecipes", item.recipes.count))
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Palette.basilSoft, in: RoundedRectangle(cornerRadius: 6))
                            Text(item.recipes.joined(separator: ", "))
                                .font(.footnote)
                                .lineLimit(1)
                        }
                        .foregroundStyle(Palette.basil)
                    } else if !item.checked && grouping == Grouping.aisle.rawValue && item.recipes.count == 1 {
                        Text(item.recipes[0])
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1)
                    }
                    if !item.checked && !item.unmerged.isEmpty {
                        Label(T("shop.check", item.unmerged.joined(separator: ", ")), systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(Palette.warn)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
                Kicker(T("shop.done"))
                Spacer()
                Button(T("shop.clearDone")) { clearDone() }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
            }
            .padding(.top, 10)
            .padding(.bottom, 4)
            ForEach(done) { row($0) }
        }
    }

    private var staplesBox: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "archivebox")
                .font(.title3)
                .foregroundStyle(Palette.ink)
            VStack(alignment: .leading, spacing: 2) {
                (Text(T("shop.staples.title")).font(.subheadline.weight(.bold))
                    + Text(" " + T("shop.staples.hidden")).font(.subheadline))
                    .foregroundStyle(Palette.ink)
                Text(staples.isEmpty ? T("shop.staples.none") : staples.map(\.name).joined(separator: ", "))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button(T("common.change")) { showStaples = true }
                .font(.headline)
                .foregroundStyle(Palette.tomato)
        }
        .padding(14)
        .dashedBox(radius: 16)
        .padding(.top, 10)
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
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                TextEditor(text: $text)
                    .focused($focused)
                    .scrollContentBackground(.hidden)
                    .heftCard(padding: 8, radius: 14)
            }
            .padding(16)
            .paperBackground()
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
        .tint(Palette.tomato)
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
                        .foregroundStyle(Palette.tomato)
                }
            } footer: {
                Text(T("staples.footer"))
            }
            .listRowBackground(Palette.card)
            Section {
                if staples.isEmpty {
                    Text(T("shop.staples.none")).foregroundStyle(Palette.muted)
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
        .paperBackground()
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
