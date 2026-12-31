import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan: das Datum der Woche als einziger großer Text, darunter die Tage untereinander. Heute liegt sein Rezept als flacher
/// farbiger Streifen, die übrigen Tage sind knappe Zeilen, damit die ganze Woche samt Sonntag auf den Schirm passt; freie Tage sind ganz tippbar („Gericht planen“ mit Plus), Gekochtes bekommt einen Haken. Unten der Weg zum Einkauf.
struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query private var listedRecipes: [ShoppingRecipe]
    @Query private var extras: [ShoppingExtra]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var addingDay: AddTarget?
    /// Eintrag, der gerade verschoben oder angepasst wird.
    @State private var editing: PlanEntry?

    struct AddTarget: Identifiable {
        let id = UUID()
        let day: Date
    }

    private var calendar: Calendar { .current }
    private var days: [Date] { Week.days(from: nav.weekStart) }
    private var byID: [UUID: SavedRecipe] {
        Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    private var weekEntries: [PlanEntry] {
        let week = DayKey.week(from: nav.weekStart)
        return entries.filter { week.contains($0.key) }
    }

    private func entries(on day: Date) -> [PlanEntry] {
        let order = Meal.allCases
        return weekEntries
            .filter { $0.isOn(day) }
            .sorted { (order.firstIndex(of: $0.mealKind) ?? 0, $0.createdAt) < (order.firstIndex(of: $1.mealKind) ?? 0, $1.createdAt) }
    }

    /// Verschiedene (noch vorhandene) Rezepte im Plan dieser Woche.
    private var plannedRecipes: Int {
        let ids = byID
        return Set(weekEntries.compactMap(\.recipeID).filter { ids[$0] != nil }).count
    }

    /// Einkauf dieser Woche wie auf der Einkaufsliste: offene und besorgte Posten; `nil`, wenn aus dem Plan nichts zu kaufen ist.
    private var shopSummary: (open: Int, done: Int)? {
        let rows = ShoppingBuilder.week(nav.weekStart, entries: entries, recipes: recipes, staples: staples,
                                        listed: listedRecipes, checks: checks)
        guard !rows.isEmpty else { return nil }
        return (open: rows.filter { $0.state == .open }.count + extras.filter { !$0.checked }.count,
                done: rows.filter { $0.state == .checked }.count + extras.filter(\.checked).count)
    }

    var body: some View {
        let summary = shopSummary
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    header
                    if !calendar.isDate(nav.weekStart, inSameDayAs: nav.thisWeek) {
                        Button {
                            Haptics.tick()
                            nav.weekStart = nav.thisWeek
                        } label: {
                            Text(T("plan.week.today"))
                                .font(Typo.note().weight(.semibold))
                                .foregroundStyle(Palette.ink)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    VStack(spacing: 0) {
                        ForEach(days, id: \.self) { day in
                            Hairline()
                            dayRow(day)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .rollEnde()
                .padding(.bottom, 24)
            }
            .clearStatusBar()
            .screenBg()
            .festerFuss {
                if let summary { shoppingBar(open: summary.open, done: summary.done) }
            }
            .navigationTitle(T("tab.plan"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $addingDay) { target in
                PlanAddSheet(day: target.day)
            }
            .sheet(item: $editing) { entry in
                PlanEntrySheet(entry: entry, title: title(entry), days: days)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    /// Kopf: „KW 51 · 6 Mahlzeiten aus 5 Rezepten“ (ISO 8601) mit ‹ › und Teilen, darunter „14.–20. Dezember“.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text(T("plan.week.title", WeekLabel.isoWeek(weekStart: nav.weekStart)))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 6)
                RoundIconButton(symbol: "chevron.left", label: T("plan.week.prev")) {
                    Haptics.tick()
                    nav.weekStart = calendar.date(byAdding: .day, value: -7, to: nav.weekStart) ?? nav.weekStart
                }
                RoundIconButton(symbol: "chevron.right", label: T("plan.week.next")) {
                    Haptics.tick()
                    nav.weekStart = calendar.date(byAdding: .day, value: 7, to: nav.weekStart) ?? nav.weekStart
                }
                ShareLink(item: planText) {
                    RoundIcon(symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("plan.share"))
                .padding(.trailing, -10)
            }
            FittedTitle(WeekLabel.range(nav.weekStart))
                .accessibilityAddTraits(.isHeader)
            if let mealsLine {
                Text(mealsLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.bottom, 8)
    }

    /// „6 Mahlzeiten aus 5 Rezepten“ (ohne Plan nichts).
    private var mealsLine: String? {
        let meals = weekEntries.count
        guard meals > 0 else { return nil }
        let line = TN("plan.meals.count", meals)
        let count = plannedRecipes
        return count > 1 ? line + " " + T("plan.meals.recipes", count) : line
    }

    /// Fest über der Menüleiste: „Einkauf · 8 offen, 15 besorgt ›“.
    private func shoppingBar(open: Int, done: Int) -> some View {
        let detail = open == 0 ? T("plan.shop.done") : T("shop.progress", open, done)
        return Button {
            Haptics.tap()
            nav.tab = .shopping
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("plan.shop.title"))
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                    Text(detail)
                        .font(Typo.small())
                        .foregroundStyle(Palette.subOnSoft)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(.subheadline, design: .default, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.soft))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.shop.title") + ", " + detail)
        .accessibilityHint(T("plan.shop.view"))
        .accessibilityAddTraits(.isButton)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    /// Ein Tag: links Kürzel und Datum (heute mit Safran-Strich), rechts die Mahlzeiten oder „Gericht planen“ mit Plus.
    private func dayRow(_ day: Date) -> some View {
        let isToday = nav.isToday(day)
        let list = entries(on: day)
        let dayName = day.formatted(AppLanguage.dateStyle.weekday(.wide).day().month(.wide))
        let feature = isToday ? todayFeature(list) : nil
        let row = HStack(alignment: list.isEmpty ? .center : .top, spacing: 12) {
            // Tippen auf den Tag: weitere Mahlzeit einplanen.
            Button {
                Haptics.tap()
                addingDay = AddTarget(day: day)
            } label: {
                VStack(spacing: 0) {
                    Text(WochenZeile.short(day))
                        .font(Typo.small().weight(isToday ? .semibold : .regular))
                        .foregroundStyle(isToday ? Palette.ink : Palette.sub)
                    Text(day.formatted(AppLanguage.dateStyle.day()))
                        .font(.system(.title3, design: .default, weight: isToday ? .semibold : .regular).monospacedDigit())
                        .foregroundStyle(list.isEmpty && isPast(day) ? Palette.sub : Palette.ink)
                    Capsule()
                        .fill(isToday ? Palette.accent : Color.clear)
                        .frame(width: 20, height: 3)
                        .padding(.top, 2)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 40)
                .frame(minHeight: 44)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.add.a11y", dayName) + (isToday ? ", " + T("home.day.today") : ""))
            if list.isEmpty {
                addButton(day: day, dayName: dayName)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    if let feature { entryRow(feature.entry, day: day, featured: true) }
                    ForEach(list.filter { $0.id != feature?.entry.id }) { entry in entryRow(entry, day: day) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        return VStack(alignment: .leading, spacing: 8) {
            if let feature { todayPicture(feature.entry, recipe: feature.recipe) }
            row
        }
        .padding(.vertical, feature != nil ? 8 : (list.isEmpty ? 0 : 5))
    }

    /// Was heute groß dasteht: das Abendessen, sonst die erste Mahlzeit mit Bild. Freie Einträge bleiben eine Zeile.
    private func todayFeature(_ list: [PlanEntry]) -> (entry: PlanEntry, recipe: SavedRecipe)? {
        let ids = byID
        let shown = list.compactMap { entry -> (entry: PlanEntry, recipe: SavedRecipe)? in
            guard let recipe = entry.recipeID.flatMap({ ids[$0] }), recipe.imageData != nil || !recipe.zutaten.isEmpty else { return nil }
            return (entry: entry, recipe: recipe)
        }
        return shown.first { $0.entry.mealKind == .dinner } ?? shown.first
    }

    /// Heute über die ganze Breite: links „Heute Abend“ auf ruhigem Grund, rechts die Hauptzutaten; ein eigenes Foto füllt den Streifen.
    private func todayPicture(_ entry: PlanEntry, recipe: SavedRecipe) -> some View {
        NavigationLink { RecipeDetailView(recipe: recipe, servings: entry.servings) } label: {
            HStack(spacing: 12) {
                BildKapsel { Text(T("home.today.stamp", entry.mealKind.title)) }
                    .layoutPriority(1)
                Spacer(minLength: 0)
                if recipe.imageData == nil { ZutatenReihe(zutaten: recipe.zutaten) }
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background { todayGround(recipe) }
            .clipShape(RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Die Zeile darunter öffnet dasselbe Rezept und trägt den Namen.
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func todayGround(_ recipe: SavedRecipe) -> some View {
        if recipe.imageData != nil {
            RezeptFlaeche(recipe: recipe, pixel: 1200)
        } else {
            Color(cgColor: MengenMaler.farbe(MengenBild.grund(recipe.zutaten)))
        }
    }

    private func isPast(_ day: Date) -> Bool { DayKey.string(day) < DayKey.string(nav.now) }

    /// Schon gekocht? Nur, wenn der Kochmodus an genau diesem Tag zu Ende ging.
    private func isCooked(_ recipe: SavedRecipe?, on day: Date) -> Bool {
        guard let cooked = recipe?.lastCookedAt else { return false }
        return calendar.isDate(cooked, inSameDayAs: day)
    }

    /// Mahlzeit: Bild oder Foto (freier Eintrag wie „Reste“: graue Kachel), Name und „Abend · 35 Min · 2 Port.“.
    /// „…“ öffnet Verschieben, Portionen, Entfernen. `featured`: Das Bild und die Mahlzeit stehen schon groß darüber.
    @ViewBuilder
    private func entryRow(_ entry: PlanEntry, day: Date, featured: Bool = false) -> some View {
        let recipe = entry.recipeID.flatMap { byID[$0] }
        // Sehr große Schrift: Bild oben, Name und Angaben darunter über die ganze Breite, „…“ rechts neben dem Bild.
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        let row = layout {
            if !featured {
                if let recipe {
                    RezeptBild(recipe: recipe, width: 44)
                } else {
                    FreierEintrag(width: 44)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                if large {
                    GrosseZeile(title(entry), weight: .semibold)
                } else {
                    Text(title(entry))
                        .font(featured ? Typo.section() : Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(featured ? 3 : 2)
                        .multilineTextAlignment(.leading)
                }
                MetaZeile(meta(entry, recipe: recipe, cooked: isCooked(recipe, on: day), showsMeal: !featured))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.leading)
            }
            if !large { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)

        let outer = large && !featured ? AnyLayout(ZStackLayout(alignment: .topTrailing)) : AnyLayout(HStackLayout(spacing: 4))
        outer {
            if let recipe {
                NavigationLink { RecipeDetailView(recipe: recipe, servings: entry.servings) } label: { row }
                    .buttonStyle(.plain)
            } else {
                Button { editing = entry } label: { row }
                    .buttonStyle(.plain)
            }
            // Sichtbarer Weg zum Verschieben, Ändern und Entfernen (nicht nur langes Drücken).
            Button {
                Haptics.tick()
                editing = entry
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Palette.sub)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.entry.edit", title(entry)))
            .padding(.trailing, -12)
        }
    }

    private func title(_ entry: PlanEntry) -> String {
        if let id = entry.recipeID, let recipe = byID[id] { return recipe.title }
        return entry.text.isEmpty ? T("plan.entry.missing") : entry.text
    }

    /// „Abend · 35 Min · 2 Port.“ (freier Eintrag: nur die Mahlzeit). Gekocht: Haken vorn, dafür ohne Minuten.
    private func meta(_ entry: PlanEntry, recipe: SavedRecipe?, cooked: Bool, showsMeal: Bool = true) -> [Text] {
        var parts: [String] = showsMeal ? [entry.mealKind.title] : []
        if let recipe {
            if !cooked, let m = recipe.minutes { parts.append(T("common.minutes", m)) }
            if recipe.servingsKnown { parts.append(T("plan.entry.servings", entry.servings)) }
        }
        let line = parts.map { Text(verbatim: $0) }
        guard cooked else { return line }
        let mark = Text(Image(systemName: "checkmark")).fontWeight(.semibold) + Text(verbatim: " ")
            + Text(T("plan.entry.cooked")).fontWeight(.medium)
        return [mark.foregroundColor(Palette.ink)] + line
    }

    /// Freier Tag: die ganze Zeile öffnet das Einplanen, rechts ein Plus. Vergangene Tage sagen ruhig „Nichts geplant“.
    private func addButton(day: Date, dayName: String) -> some View {
        let past = isPast(day)
        return Button {
            Haptics.tap()
            addingDay = AddTarget(day: day)
        } label: {
            HStack(spacing: 8) {
                Text(past ? T("plan.day.none") : T("plan.day.add"))
                    .font(Typo.body())
                    .foregroundStyle(past ? Palette.sub : Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "plus")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(past ? Palette.sub : Palette.ink)
                    .frame(width: 44, height: 44)
                    .padding(.trailing, -12)
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.add.a11y", dayName) + (past ? ", " + T("plan.day.none") : ""))
    }

    private var planText: String {
        var out = [T("plan.share.title", WeekLabel.range(nav.weekStart))]
        for day in days {
            let list = entries(on: day)
            guard !list.isEmpty else { continue }
            out.append("")
            out.append(day.formatted(AppLanguage.dateStyle.weekday(.wide).day().month(.wide)))
            for e in list {
                out.append("• \(e.mealKind.title): \(title(e))")
            }
        }
        return out.joined(separator: "\n")
    }
}

/// Eingeplante Mahlzeit ändern: anderer Tag dieser Woche, andere Mahlzeit, Portionen, oder entfernen.
struct PlanEntrySheet: View {
    let entry: PlanEntry
    let title: String
    let days: [Date]
    @Query private var recipes: [SavedRecipe]
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var day: Date
    @State private var meal: Meal
    @State private var servings: Int
    @State private var done = false
    @State private var saveFailed = false

    init(entry: PlanEntry, title: String, days: [Date]) {
        self.entry = entry
        self.title = title
        self.days = days
        _day = State(initialValue: days.first { entry.isOn($0) } ?? days.first ?? .now)
        _meal = State(initialValue: entry.mealKind)
        _servings = State(initialValue: entry.servings)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(T("plan.pick.day"), selection: $day) {
                        ForEach(days, id: \.self) { d in
                            Text(d.formatted(AppLanguage.dateStyle.weekday(.wide).day().month(.wide))).tag(d)
                        }
                    }
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(Meal.allCases) { Text($0.title).tag($0) }
                    }
                    if let id = entry.recipeID, recipes.first(where: { $0.id == id })?.servingsKnown ?? true {
                        MengenWahl(TN("common.servings", servings), less: T("detail.servings.less"), more: T("detail.servings.more"),
                                   canLess: servings > 1, canMore: servings < 50, stretch: true,
                                   onLess: { servings -= 1 }, onMore: { servings += 1 })
                    }
                }
                .listRowBackground(Palette.tile)
                Section {
                    Button(role: .destructive) {
                        guard !done else { return }
                        done = true
                        context.delete(entry)
                        guard sichern() else { return }
                        Haptics.tick()
                        dismiss()
                    } label: {
                        Label(T("plan.entry.remove"), systemImage: "trash")
                    }
                }
                .listRowBackground(Palette.tile)
            }
            .scrollContentBackground(.hidden)
            .screenBg()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        guard !done else { return }
                        done = true
                        entry.move(to: day)
                        entry.meal = meal.rawValue
                        entry.servings = servings
                        guard sichern() else { return }
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .saveFailedAlert(isPresented: $saveFailed)
        }
        .tint(Palette.ink)
    }

    /// Scheitert das Sichern, bleibt das Blatt mit der Auswahl offen.
    private func sichern() -> Bool {
        let gesichert = context.sichern()
        if !gesichert {
            done = false
            saveFailed = true
        }
        return gesichert
    }
}

/// Eintrag für einen Tag anlegen: gespeichertes Rezept wählen oder freier Text („Reste“, „Essen gehen“).
struct PlanAddSheet: View {
    let day: Date
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SavedRecipe.title) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @State private var meal: Meal = .dinner
    @State private var query = ""
    @State private var freeText = ""
    @State private var saved = false
    @State private var saveFailed = false

    private var meals: [Meal] { Prefs.meals }
    private var results: [SavedRecipe] { recipes.filter { RecipeSearch.matches($0, query) } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(meals) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }
                Section(T("plan.add.free")) {
                    HStack {
                        TextField(T("plan.add.free.placeholder"), text: $freeText)
                        Button(T("plan.add.free.go")) { addText() }
                            .disabled(freeText.trimmingCharacters(in: .whitespaces).isEmpty || saved)
                            .fontWeight(.semibold)
                    }
                }
                .listRowBackground(Palette.tile)
                Section(T("plan.add.recipes")) {
                    if results.isEmpty {
                        Text(recipes.isEmpty ? T("plan.add.norecipes") : T("books.search.none"))
                            .foregroundStyle(Palette.sub)
                    }
                    ForEach(results) { recipe in
                        Button {
                            add(recipe)
                        } label: {
                            RecipeRow(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                        .disabled(saved)
                    }
                }
                .listRowBackground(Palette.tile)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .screenBg()
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("books.search"))
            .navigationTitle(day.formatted(AppLanguage.dateStyle.weekday(.wide).day().month(.wide)))
            .navigationBarTitleDisplayMode(.inline)
            .saveFailedAlert(isPresented: $saveFailed)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .onAppear(perform: chooseMeal)
        }
        .tint(Palette.ink)
    }

    /// Erste noch freie Mahlzeit dieses Tages vorschlagen (sonst Abend).
    private func chooseMeal() {
        let taken = Set(entries.filter { $0.isOn(day) }.map(\.mealKind))
        if meals.contains(.dinner) && !taken.contains(.dinner) {
            meal = .dinner
        } else if let free = meals.first(where: { !taken.contains($0) }) {
            meal = free
        } else {
            meal = meals.contains(.dinner) ? .dinner : (meals.first ?? .dinner)
        }
    }

    private func add(_ recipe: SavedRecipe) {
        guard !saved else { return }
        saved = true
        context.insert(PlanEntry(day: day, meal: meal, recipeID: recipe.id, servings: recipe.plannedServings(household: Prefs.household)))
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
        Haptics.success()
        dismiss()
    }

    private func addText() {
        let text = freeText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !saved, !text.isEmpty else { return }
        saved = true
        context.insert(PlanEntry(day: day, meal: meal, recipeID: nil, servings: Prefs.household, text: text))
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
        Haptics.success()
        dismiss()
    }
}
