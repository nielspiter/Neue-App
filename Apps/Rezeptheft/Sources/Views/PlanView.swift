import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan (Safranfaden): Woche vor/zurück, Karte zur Einkaufsliste, je Tag links Kürzel und Zahl (heute im Safran-Kreis),
/// rechts eine Karte mit den Mahlzeiten; freie Tage gestrichelt „+ Rezept einplanen“. Tippen auf den Tag plant eine weitere Mahlzeit.
struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query private var entries: [PlanEntry]
    @State private var addingDay: AddTarget?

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
        let set = Set(days.map { calendar.startOfDay(for: $0) })
        return entries.filter { set.contains(calendar.startOfDay(for: $0.day)) }
    }

    private func entries(on day: Date) -> [PlanEntry] {
        let order = Meal.allCases
        return weekEntries
            .filter { calendar.isDate($0.day, inSameDayAs: day) }
            .sorted { (order.firstIndex(of: $0.mealKind) ?? 0, $0.createdAt) < (order.firstIndex(of: $1.mealKind) ?? 0, $1.createdAt) }
    }

    private var plannedRecipes: Int { Set(weekEntries.compactMap(\.recipeID)).count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    if !calendar.isDate(nav.weekStart, inSameDayAs: Week.start(of: .now)) {
                        Button {
                            Haptics.tick()
                            nav.weekStart = Week.start(of: .now)
                        } label: {
                            Text(T("plan.week.today"))
                                .font(Typo.note().weight(.semibold))
                                .foregroundStyle(Palette.ink)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    shoppingBar
                    VStack(spacing: 8) {
                        ForEach(days, id: \.self) { day in
                            dayRow(day)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .screenBg()
            .navigationTitle(T("tab.plan"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $addingDay) { target in
                PlanAddSheet(day: target.day)
            }
        }
    }

    /// Kopf: „KW 51 · 7 Mahlzeiten“ (ISO 8601), Titel „14.–20. Dezember“, rechts ‹ › und Teilen.
    private var header: some View {
        HStack(alignment: .bottom, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(headLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                Text(WeekLabel.range(nav.weekStart))
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 6)
            RoundIconButton(symbol: "chevron.left", label: T("plan.week.prev"), size: 40) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: nav.weekStart) ?? nav.weekStart
            }
            RoundIconButton(symbol: "chevron.right", label: T("plan.week.next"), size: 40) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: nav.weekStart) ?? nav.weekStart
            }
            ShareLink(item: planText) {
                RoundIcon(symbol: "square.and.arrow.up", size: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.share"))
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
    }

    /// „KW 51 · 7 Mahlzeiten“.
    private var headLine: String {
        let week = T("plan.week.title", WeekLabel.isoWeek(weekStart: nav.weekStart))
        return weekEntries.isEmpty ? week : week + " · " + T("plan.meals.count", weekEntries.count)
    }

    /// Karte „Einkaufsliste aktualisieren · nur Neues kommt dazu“ mit schwarzer Kapsel → Einkauf (die Liste rechnet sich
    /// aus dem Plan, gleiche Zutaten werden zusammengezählt, nichts doppelt).
    private var shoppingBar: some View {
        Button {
            Haptics.tap()
            nav.tab = .shopping
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("plan.shop.update"))
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("plan.shop.update.sub", plannedRecipes))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Text(T("plan.shop.view"))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.onPrimary)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 40)
                    .background(Capsule().fill(Palette.primary))
            }
            .panel(padding: 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func dayRow(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let list = entries(on: day)
        let weekday = day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale))
            .replacingOccurrences(of: ".", with: "")
        let dayName = day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
        return HStack(alignment: .top, spacing: 10) {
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
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(isToday ? Palette.accent : Color.clear))
                }
                .frame(width: 44)
                .padding(.top, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.add.a11y", dayName) + (isToday ? ", " + T("home.day.today") : ""))
            if list.isEmpty {
                addButton(day: day, dayName: dayName)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(list) { entry in entryCard(entry, isToday: isToday) }
                }
                .panel(padding: 14, radius: 16)
            }
        }
    }

    @ViewBuilder
    private func entryCard(_ entry: PlanEntry, isToday: Bool) -> some View {
        let recipe = entry.recipeID.flatMap { byID[$0] }
        let card = HStack(alignment: .top, spacing: 10) {
            if let recipe {
                DishThumb(style: recipe.dishStyle, photo: recipe.imageData, size: 40, radius: 12)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(isToday ? T("plan.meal.today", entry.mealKind.title) : entry.mealKind.title)
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                Text(recipe?.title ?? (entry.text.isEmpty ? T("plan.entry.missing") : entry.text))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if let recipe {
                Text(entryMeta(recipe, servings: entry.servings))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .contextMenu {
            Button {
                entry.servings += 1
                try? context.save()
            } label: {
                Label(T("plan.entry.more"), systemImage: "plus")
            }
            Button {
                entry.servings = max(1, entry.servings - 1)
                try? context.save()
            } label: {
                Label(T("plan.entry.less"), systemImage: "minus")
            }
            Button(role: .destructive) {
                remove(entry)
            } label: {
                Label(T("plan.entry.remove"), systemImage: "trash")
            }
        }

        if let recipe {
            NavigationLink { RecipeDetailView(recipe: recipe) } label: { card }
                .buttonStyle(.plain)
        } else {
            card
        }
    }

    /// „35 Min · 2 P.“
    private func entryMeta(_ recipe: SavedRecipe, servings: Int) -> String {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        parts.append(T("plan.entry.servings", servings))
        return parts.joined(separator: " · ")
    }

    /// Freier Tag: gestrichelter Kasten „+ Rezept einplanen“.
    private func addButton(day: Date, dayName: String) -> some View {
        Button {
            Haptics.tap()
            addingDay = AddTarget(day: day)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .regular))
                Text(T("plan.add.long"))
                    .font(Typo.body())
                Spacer(minLength: 4)
            }
            .foregroundStyle(Palette.sub)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52)
            .dashedBox()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.add.a11y", dayName))
    }

    private func remove(_ entry: PlanEntry) {
        context.delete(entry)
        try? context.save()
        Haptics.tick()
    }

    private var planText: String {
        var out = [T("plan.share.title", WeekLabel.range(nav.weekStart))]
        for day in days {
            let list = entries(on: day)
            guard !list.isEmpty else { continue }
            out.append("")
            out.append(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)))
            for e in list {
                let title = e.recipeID.flatMap { byID[$0]?.title } ?? e.text
                out.append("• \(e.mealKind.title): \(title)")
            }
        }
        return out.joined(separator: "\n")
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
        let taken = Set(entries.filter { Calendar.current.isDate($0.day, inSameDayAs: day) }.map(\.mealKind))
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
