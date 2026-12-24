import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan (Safranfaden, Runde 2, entwuerfe/v3/theme-werte.md §6): keine Karten. Kopf „KW 51 · 6 Mahlzeiten aus 5 Rezepten“
/// mit dem Datum der Woche als einzigem großen Text, Woche vor/zurück und Teilen. Darunter die Tage untereinander:
/// links die Datumsachse (heute im Safran-Kreis, Tippen plant eine weitere Mahlzeit), rechts je Mahlzeit ein kleines Gericht
/// (40 pt) mit Name und „Abend · 35 Min · 2 Port.“; freie Tage leicht „+ Einplanen“. Unten schwebt eine helle Kapsel
/// „Einkauf · 14 Posten aus 4 Rezepten“ über der Menüleiste und führt zur Einkaufsliste (sie rechnet sich aus dem Plan).
struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.colorScheme) private var scheme
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @Query private var staples: [PantryStaple]
    @Query private var checks: [ShoppingCheck]
    @Query private var listedRecipes: [ShoppingRecipe]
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

    /// Einkauf dieser Woche wie auf der Einkaufsliste: offene Posten (aus Plan und „Zur Einkaufsliste“) und Zahl der Rezepte.
    private var shopSummary: (open: Int, recipes: Int) {
        let ids = Set(recipes.map(\.id))
        let listed = ShoppingBuilder.extras(listedRecipes, weekStart: nav.weekStart).filter { ids.contains($0.recipeID) }
        let open = ShoppingBuilder.week(nav.weekStart, entries: entries, recipes: recipes, staples: staples,
                                        listed: listedRecipes, checks: checks).filter { $0.state == .open }.count
        let recipeIDs = Set(weekEntries.compactMap(\.recipeID).filter { ids.contains($0) } + listed.map(\.recipeID))
        return (open: open, recipes: recipeIDs.count)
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
                        .padding(.horizontal, 4)
                    }
                    VStack(spacing: 0) {
                        ForEach(days, id: \.self) { day in
                            Hairline()
                            dayRow(day)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .clearStatusBar()
            .screenBg()
            .safeAreaInset(edge: .bottom) {
                if summary.recipes > 0 {
                    shoppingCapsule(open: summary.open, recipes: summary.recipes)
                }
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

    /// Kopf: „KW 51 · 6 Mahlzeiten aus 5 Rezepten“ (ISO 8601), Titel „14.–20. Dezember“, rechts ‹ › und Teilen.
    private var header: some View {
        Adaptive(spacing: 8, alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(headLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                Text(WeekLabel.range(nav.weekStart))
                    .titleStyle()
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
            RoundIconButton(symbol: "chevron.left", label: T("plan.week.prev"), size: 44) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: nav.weekStart) ?? nav.weekStart
            }
            RoundIconButton(symbol: "chevron.right", label: T("plan.week.next"), size: 44) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: nav.weekStart) ?? nav.weekStart
            }
            ShareLink(item: planText) {
                RoundIcon(symbol: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.share"))
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
        .padding(.horizontal, 4)
    }

    /// „KW 51 · 6 Mahlzeiten aus 5 Rezepten“ (ohne Plan nur „KW 51“).
    private var headLine: String {
        let week = T("plan.week.title", WeekLabel.isoWeek(weekStart: nav.weekStart))
        let meals = weekEntries.count
        guard meals > 0 else { return week }
        var line = week + " · " + TN("plan.meals.count", meals)
        let count = plannedRecipes
        if count > 1 { line += " " + T("plan.meals.recipes", count) }
        return line
    }

    /// Schwebende helle Kapsel über der Menüleiste: „Einkauf · 14 Posten aus 4 Rezepten“ und schwarze Kapsel „Ansehen“.
    private func shoppingCapsule(open: Int, recipes: Int) -> some View {
        let detail = open == 0 ? T("plan.shop.done") : TN("count.items", open) + " " + TN("plan.meals.recipes", recipes)
        let title = Text(T("plan.shop.title"))
            .font(Typo.rowTitle())
            .foregroundStyle(Palette.ink)
        return Button {
            Haptics.tap()
            nav.tab = .shopping
        } label: {
            HStack(spacing: 12) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        title
                        Text(" · " + detail)
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                    }
                    .lineLimit(1)
                    VStack(alignment: .leading, spacing: 1) {
                        title
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text(detail)
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 4)
                Text(T("plan.shop.view"))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.onPrimary)
                    .lineLimit(1)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 44)
                    .background(Capsule().fill(Palette.primary))
            }
            .padding(.leading, 20)
            .padding(.trailing, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(
                Capsule()
                    .fill(Palette.card)
                    .shadow(color: scheme == .dark ? .clear : Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            )
            .overlay(Capsule().strokeBorder(scheme == .dark ? Palette.line : Color.clear, lineWidth: Look.line))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.shop.title") + ", " + detail)
        .accessibilityHint(T("plan.shop.view"))
        .accessibilityAddTraits(.isButton)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    /// Ein Tag: links die Datumsachse (Kürzel, Zahl; heute im Safran-Kreis 32 pt), rechts die Mahlzeiten oder „+ Einplanen“.
    private func dayRow(_ day: Date) -> some View {
        let isToday = nav.isToday(day)
        let list = entries(on: day)
        let weekday = day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale))
            .replacingOccurrences(of: ".", with: "")
        let dayName = day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
        return HStack(alignment: list.isEmpty ? .center : .top, spacing: 12) {
            // Tippen auf den Tag: weitere Mahlzeit einplanen.
            Button {
                Haptics.tap()
                addingDay = AddTarget(day: day)
            } label: {
                VStack(spacing: 2) {
                    Text(weekday)
                        .font(isToday ? Typo.label().weight(.semibold) : Typo.small())
                        .foregroundStyle(isToday ? Palette.ink : Palette.sub)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(day.formatted(.dateTime.day().locale(AppLanguage.locale)))
                        .font(.system(.title3, design: .default, weight: isToday ? .semibold : .regular).monospacedDigit())
                        .foregroundStyle(isToday ? Palette.onAccent : Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(isToday ? Palette.accent : Color.clear))
                }
                .frame(width: 44)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.add.a11y", dayName) + (isToday ? ", " + T("home.day.today") : ""))
            if list.isEmpty {
                addButton(day: day, dayName: dayName)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(list) { entry in entryRow(entry) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 12)
    }

    /// Mahlzeit: Gericht 40 pt (freier Eintrag wie „Reste“: leere Kachel), Name und „Abend · 35 Min · 2 Port.“.
    /// „…“ öffnet Verschieben, Portionen, Entfernen.
    @ViewBuilder
    private func entryRow(_ entry: PlanEntry) -> some View {
        let recipe = entry.recipeID.flatMap { byID[$0] }
        let row = HStack(alignment: .center, spacing: 12) {
            if let recipe {
                DishThumb(style: recipe.dishStyle, photo: recipe.imageData, size: 40, radius: 12)
            } else {
                Image(systemName: entry.mealKind.symbol)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Palette.sub)
                    .frame(width: 40, height: 40)
                    .softFill(Palette.soft, radius: 12)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title(entry))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                Text(entryMeta(entry, recipe: recipe))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)

        HStack(spacing: 4) {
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
        }
    }

    private func title(_ entry: PlanEntry) -> String {
        if let id = entry.recipeID, let recipe = byID[id] { return recipe.title }
        return entry.text.isEmpty ? T("plan.entry.missing") : entry.text
    }

    /// „Abend · 35 Min · 2 Port.“ (freier Eintrag: nur die Mahlzeit).
    private func entryMeta(_ entry: PlanEntry, recipe: SavedRecipe?) -> String {
        var parts: [String] = [entry.mealKind.title]
        guard let recipe else { return parts[0] }
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        parts.append(T("plan.entry.servings", entry.servings))
        return parts.joined(separator: " · ")
    }

    /// Freier Tag: leicht „+ Einplanen“ (keine Karte, kein Rahmen).
    private func addButton(day: Date, dayName: String) -> some View {
        Button {
            Haptics.tap()
            addingDay = AddTarget(day: day)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .regular))
                Text(T("plan.pick.add"))
                    .font(Typo.body())
                Spacer(minLength: 4)
            }
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.add.a11y", dayName))
    }

    private var planText: String {
        var out = [T("plan.share.title", WeekLabel.range(nav.weekStart))]
        for day in days {
            let list = entries(on: day)
            guard !list.isEmpty else { continue }
            out.append("")
            out.append(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)))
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
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var day: Date
    @State private var meal: Meal
    @State private var servings: Int
    @State private var done = false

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
                            Text(d.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))).tag(d)
                        }
                    }
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(Meal.allCases) { Text($0.title).tag($0) }
                    }
                    if entry.recipeID != nil {
                        Stepper(value: $servings, in: 1...50) { Text(TN("common.servings", servings)) }
                    }
                }
                .listRowBackground(Palette.card)
                Section {
                    Button(role: .destructive) {
                        guard !done else { return }
                        done = true
                        context.delete(entry)
                        try? context.save()
                        Haptics.tick()
                        dismiss()
                    } label: {
                        Label(T("plan.entry.remove"), systemImage: "trash")
                    }
                }
                .listRowBackground(Palette.card)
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
                        try? context.save()
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(Palette.ink)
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
                .listRowBackground(Palette.card)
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
                .listRowBackground(Palette.card)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .screenBg()
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("books.search"))
            .navigationTitle(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)))
            .navigationBarTitleDisplayMode(.inline)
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
        context.insert(PlanEntry(day: day, meal: meal, recipeID: recipe.id, servings: Prefs.household))
        try? context.save()
        Haptics.success()
        dismiss()
    }

    private func addText() {
        let text = freeText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !saved, !text.isEmpty else { return }
        saved = true
        context.insert(PlanEntry(day: day, meal: meal, recipeID: nil, servings: Prefs.household, text: text))
        try? context.save()
        Haptics.success()
        dismiss()
    }
}
