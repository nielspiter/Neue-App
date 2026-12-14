import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan (Bonschiene: Wochenschiene): Woche vor/zurück, dunkle Leiste zur Einkaufsliste, Tagesstempel mit Bons.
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
                                .font(Typo.button(16))
                                .foregroundStyle(Palette.accent)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    shoppingBar
                    Rectangle()
                        .fill(Palette.rail)
                        .frame(height: Bon.rail)
                        .padding(.top, 4)
                        .accessibilityHidden(true)
                    VStack(spacing: 8) {
                        ForEach(days, id: \.self) { day in
                            dayRow(day)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .steelBackground()
            .navigationTitle(T("tab.plan"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $addingDay) { target in
                PlanAddSheet(day: target.day)
            }
        }
    }

    /// Kopf: Etikett „KW 51“ (ISO 8601), Titel „14.–20. Dezember“, rechts ‹ › und Teilen.
    private var header: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Kicker(T("plan.week.title", WeekLabel.isoWeek(weekStart: nav.weekStart)), color: Palette.mute)
                Text(WeekLabel.range(nav.weekStart))
                    .font(Typo.screenTitle(26))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 6)
            SquareIconButton(symbol: "chevron.left", label: T("plan.week.prev")) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: nav.weekStart) ?? nav.weekStart
            }
            SquareIconButton(symbol: "chevron.right", label: T("plan.week.next")) {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: nav.weekStart) ?? nav.weekStart
            }
            ShareLink(item: planText) {
                SquareIcon(symbol: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.share"))
        }
        .padding(.top, 8)
    }

    /// Dunkle Leiste „Einkaufsliste aktualisieren · nur Neues kommt dazu“ → Einkauf (die Liste rechnet sich aus dem Plan,
    /// gleiche Zutaten werden zusammengezählt, nichts doppelt).
    private var shoppingBar: some View {
        Button {
            Haptics.tap()
            nav.tab = .shopping
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("plan.shop.update"))
                        .font(Typo.section(17))
                        .foregroundStyle(Palette.onDark)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("plan.shop.update.sub", plannedRecipes))
                        .font(Typo.note())
                        .foregroundStyle(Palette.onDark)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Palette.onDark)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(Palette.dark)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func dayRow(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let list = entries(on: day)
        let weekday = day.formatted(.dateTime.weekday(.short).locale(AppLanguage.locale))
            .replacingOccurrences(of: ".", with: "")
            .uppercased(with: AppLanguage.locale)
        return HStack(alignment: .top, spacing: 8) {
            VStack(spacing: 2) {
                Text(weekday)
                    .font(Typo.label(15))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(day.formatted(.dateTime.day().locale(AppLanguage.locale)))
                    .font(Typo.amount(15))
            }
            .foregroundStyle(isToday ? Palette.onAccent : Palette.ink)
            .frame(width: 56)
            .frame(minHeight: 58)
            .background(isToday ? Palette.accent : Palette.card)
            .overlay(Rectangle().strokeBorder(isToday ? Palette.ink : Color.clear, lineWidth: Bon.border))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
                                + (isToday ? ", " + T("home.day.today") : ""))
            // Mahlzeiten eines Tages untereinander (Abstand 4).
            VStack(spacing: 4) {
                ForEach(list) { entry in entryCard(entry, isToday: isToday) }
                addButton(day: day, compact: !list.isEmpty)
            }
        }
    }

    @ViewBuilder
    private func entryCard(_ entry: PlanEntry, isToday: Bool) -> some View {
        let recipe = entry.recipeID.flatMap { byID[$0] }
        let card = HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isToday ? T("plan.meal.today", entry.mealKind.title) : entry.mealKind.title)
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .lineLimit(1)
                Text(recipe?.title ?? (entry.text.isEmpty ? T("plan.entry.missing") : entry.text))
                    .font(Typo.rowTitle(17))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if recipe != nil {
                Text(T("plan.entry.servings", entry.servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .background(Palette.card)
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

    /// Freier Tag: gestrichelter Kasten „+ Rezept einplanen“; an geplanten Tagen ein schmaler Zusatz-Knopf.
    private func addButton(day: Date, compact: Bool) -> some View {
        Button {
            Haptics.tap()
            addingDay = AddTarget(day: day)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                Text(compact ? T("plan.add") : T("plan.add.long"))
                    .font(Typo.button(compact ? 16 : 18))
                Spacer(minLength: 4)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : 58)
            .dashedBox()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.add.a11y", day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))))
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
                            .foregroundStyle(Palette.accent)
                    }
                }
                .listRowBackground(Palette.card)
                Section(T("plan.add.recipes")) {
                    if results.isEmpty {
                        Text(recipes.isEmpty ? T("plan.add.norecipes") : T("books.search.none"))
                            .foregroundStyle(Palette.mute)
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
            .steelBackground()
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
        .tint(Palette.accent)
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
