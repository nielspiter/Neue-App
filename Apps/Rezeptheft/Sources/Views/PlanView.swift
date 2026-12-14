import SwiftUI
import SwiftData
import PhotoCore

/// Wochenplan (Entwurf Plan-A1): Woche vor/zurück, Tage untereinander, oben die Einkaufsliste dieser Woche.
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
                VStack(alignment: .leading, spacing: 14) {
                    header
                    weekSwitcher
                    shoppingCard
                    VStack(spacing: 0) {
                        ForEach(days, id: \.self) { day in
                            dayRow(day)
                            Rectangle().fill(Palette.line).frame(height: 1)
                        }
                    }
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .paperBackground()
            .navigationTitle(T("tab.plan"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $addingDay) { target in
                PlanAddSheet(day: target.day)
            }
        }
    }

    private var header: some View {
        HStack {
            Text(T("tab.plan"))
                .font(.heft(.largeTitle))
                .foregroundStyle(Palette.ink)
            Spacer()
            ShareLink(item: planText) {
                Image(systemName: "square.and.arrow.up")
                    .font(.title3)
                    .foregroundStyle(Palette.tomato)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("plan.share"))
        }
        .padding(.top, 8)
    }

    private var weekSwitcher: some View {
        HStack {
            Button {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: -7, to: nav.weekStart) ?? nav.weekStart
            } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("plan.week.prev"))
            Spacer()
            VStack(spacing: 2) {
                Text(WeekLabel.range(nav.weekStart))
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                if !calendar.isDate(nav.weekStart, inSameDayAs: Week.start(of: .now)) {
                    Button(T("plan.week.today")) { nav.weekStart = Week.start(of: .now) }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.tomato)
                }
            }
            Spacer()
            Button {
                Haptics.tick()
                nav.weekStart = calendar.date(byAdding: .day, value: 7, to: nav.weekStart) ?? nav.weekStart
            } label: {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("plan.week.next"))
        }
        .foregroundStyle(Palette.ink)
        .buttonStyle(.plain)
    }

    private var shoppingCard: some View {
        Button {
            Haptics.tap()
            nav.tab = .shopping
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "basket")
                    .font(.title3)
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 48, height: 48)
                    .background(Palette.tomato, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("plan.shopping.title"))
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                    Text(T("plan.shopping.sub", plannedRecipes))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .heftCard(padding: 12, radius: 18)
        }
        .buttonStyle(.plain)
    }

    private func dayRow(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let list = entries(on: day)
        return HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 2) {
                Text(day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)).uppercased(with: AppLanguage.locale))
                    .font(.caption.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(Palette.muted)
                Text(day.formatted(.dateTime.day().locale(AppLanguage.locale)))
                    .font(.system(.title, design: .serif, weight: .semibold))
                    .foregroundStyle(isToday ? Palette.onAccent : Palette.ink)
                    .frame(width: 46, height: 46)
                    .background(isToday ? Palette.tomato : Color.clear, in: Circle())
            }
            .frame(width: 54)
            .accessibilityElement(children: .combine)
            VStack(spacing: 8) {
                ForEach(list) { entry in entryCard(entry) }
                addButton(day: day, compact: !list.isEmpty)
            }
        }
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private func entryCard(_ entry: PlanEntry) -> some View {
        let recipe = entry.recipeID.flatMap { byID[$0] }
        let card = HStack(spacing: 12) {
            if let recipe {
                RecipeImage(data: recipe.imageData, title: recipe.title, cornerRadius: 10)
                    .frame(width: 46, height: 46)
            } else {
                Image(systemName: "note.text")
                    .foregroundStyle(Palette.muted)
                    .frame(width: 46, height: 46)
            }
            VStack(alignment: .leading, spacing: 2) {
                Kicker(entry.mealKind.title, color: Palette.tomato)
                Text(recipe?.title ?? (entry.text.isEmpty ? T("plan.entry.missing") : entry.text))
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if recipe != nil {
                Text(T("plan.entry.servings", entry.servings))
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
            }
        }
        .heftCard(padding: 10, radius: 16)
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

    private func addButton(day: Date, compact: Bool) -> some View {
        Button {
            Haptics.tap()
            addingDay = AddTarget(day: day)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                Text(T("plan.add"))
                    .font(.headline)
                Spacer(minLength: 4)
                if !compact && isFirstFree(day) {
                    Text(Prefs.meals.map(\.title).joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .foregroundStyle(compact ? Palette.muted : Palette.tomato)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: compact ? 36 : 52)
            .dashedBox(radius: 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.add.a11y", day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))))
    }

    private func isFirstFree(_ day: Date) -> Bool {
        let today = calendar.startOfDay(for: .now)
        let free = days.first { $0 >= today && entries(on: $0).isEmpty }
        return free.map { calendar.isDate($0, inSameDayAs: day) } ?? false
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
                            .foregroundStyle(Palette.tomato)
                    }
                }
                .listRowBackground(Palette.card)
                Section(T("plan.add.recipes")) {
                    if results.isEmpty {
                        Text(recipes.isEmpty ? T("plan.add.norecipes") : T("books.search.none"))
                            .foregroundStyle(Palette.muted)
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
            .paperBackground()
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
        .tint(Palette.tomato)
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
