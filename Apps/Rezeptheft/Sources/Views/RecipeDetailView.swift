import SwiftUI
import SwiftData
import PhotoCore

/// Rezeptseite (Bonschiene: Rezept als Bon): Speisefeld, Titel, Herkunft, Portionen, g/ml | US, Zutaten-Tabelle, Schritte, Notiz,
/// unten Planen · Kochen, oben Teilen; im Menü Bearbeiten, Kochbücher, Löschen.
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query private var entries: [PlanEntry]
    @Query private var listed: [ShoppingRecipe]

    @State private var servings: Int
    @State private var units: UnitSystem = Prefs.units
    @State private var showPlan = false
    @State private var cooking = false
    @State private var editing = false
    @State private var editDraft = RecipeDraft()
    @State private var editBooks: Set<UUID> = []
    @State private var pickBooks = false
    @State private var confirmDelete = false
    @State private var deleted = false
    @State private var showToList = false
    /// Abgehakte Zutaten (nur solange die Seite offen ist, nicht gespeichert).
    @State private var ticked: Set<Int> = []

    init(recipe: SavedRecipe) {
        _recipe = Bindable(wrappedValue: recipe)
        _servings = State(initialValue: recipe.servings)
    }

    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }
    private var lines: [IngredientLine] {
        recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: units) }
    }

    /// Steht das Rezept (ohne Plan) auf der Einkaufsliste dieser Woche?
    private var onList: Bool {
        ShoppingBuilder.extras(listed, weekStart: Week.start(of: .now)).contains { $0.recipeID == recipe.id }
    }

    private var bookSelection: Binding<Set<UUID>> {
        Binding(get: { Set(recipe.cookbookIDs) }, set: { recipe.cookbookIDs = Array($0) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                receipt
                steps
                note
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .steelBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: RecipeText.text(recipe, servings: servings, units: units)) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("detail.share"))
                menu
            }
        }
        .safeAreaInset(edge: .bottom) { actionBar }
        .sheet(isPresented: $showToList) {
            AddToShoppingSheet(recipe: recipe, servings: servings, preSkipped: ticked)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showPlan) {
            PlanRecipeSheet(recipe: recipe)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $cooking) {
            CookModeView(recipe: recipe, servings: servings)
        }
        .sheet(isPresented: $editing) {
            NavigationStack {
                ReviewRecipeView(draft: $editDraft, books: $editBooks, isNew: false, isSaving: false,
                                 onCancel: { editing = false },
                                 onSave: saveEdit)
            }
            .tint(Palette.accent)
        }
        .sheet(isPresented: $pickBooks) {
            CookbookPicker(selection: bookSelection)
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete.confirm"), role: .destructive) { deleteRecipe() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("detail.delete.message"))
        }
    }

    /// Das Rezept als Bon: Kopf, Portionen, Zutaten-Tabelle, Zackenkante.
    private var receipt: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                RecipeImage(data: recipe.imageData, title: recipe.title)
                    .frame(width: 72, height: 72)
                VStack(alignment: .leading, spacing: 6) {
                    Text(recipe.title)
                        .font(Typo.dishTitle())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(metaLine)
                        .font(Typo.amount(14))
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    sourceLink
                }
            }
            controls
            ingredients
            toListButton
        }
        .bon(padding: 16, torn: true)
    }

    /// „40 MIN · WEBSEITE“.
    private var metaLine: String {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        parts.append(recipe.originStamp)
        return parts.joined(separator: " · ").uppercased(with: AppLanguage.locale)
    }

    @ViewBuilder
    private var sourceLink: some View {
        if let raw = recipe.sourceURL, let url = URL(string: raw), url.scheme?.hasPrefix("http") == true {
            Button {
                openURL(url)
            } label: {
                HStack(spacing: 4) {
                    Text(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"))
                        .lineLimit(1)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                }
                .font(Typo.bodyBold(15))
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.openLink"))
        }
    }

    /// Portionen: große Quadrate − / +, Zahl in Monospace; rechts g/ml | US.
    private var controls: some View {
        HStack(alignment: .center, spacing: 10) {
            SquareIconButton(symbol: "minus", label: T("detail.servings.less"), size: 56) {
                if servings > 1 { servings -= 1; Haptics.tick() }
            }
            VStack(spacing: 0) {
                Text("\(servings)")
                    .font(Typo.number(30))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Text(T("detail.servings.label"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(minWidth: 60)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("common.servings", servings))
            SquareIconButton(symbol: "plus", label: T("detail.servings.more"), size: 56) {
                if servings < 50 { servings += 1; Haptics.tick() }
            }
            Spacer(minLength: 6)
            BonSegments(options: [(UnitSystem.metric, T("units.metric.short")), (UnitSystem.us, T("units.us.short"))],
                        selection: $units)
                .fixedSize()
        }
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(T("detail.ingredients.for", servings))
                .padding(.bottom, 6)
            if lines.isEmpty {
                DashedRule()
                Text(T("detail.ingredients.none"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .padding(.vertical, 10)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                DashedRule()
                ingredientRow(index, line: line)
            }
        }
    }

    /// Zutat antippen = abhaken (durchgestrichen); nur für diesen Besuch der Seite.
    private func ingredientRow(_ index: Int, line: IngredientLine) -> some View {
        let done = ticked.contains(index)
        return Button {
            Haptics.tick()
            if done { ticked.remove(index) } else { ticked.insert(index) }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                BonCheckBox(checked: done, size: 24)
                Text(IngredientFormat.amount(line))
                    .font(Typo.amount(17))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 72, alignment: .trailing)
                    .padding(.top, 1)
                Text(IngredientFormat.name(line))
                    .font(Typo.body())
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 1)
            }
            .foregroundStyle(Palette.ink)
            .strikethrough(done, color: Palette.ink)
            .opacity(done ? 0.5 : 1)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(done ? .isSelected : [])
        .accessibilityHint(T("detail.tick.hint"))
    }

    /// „Zur Einkaufsliste“ (ohne Plan): öffnet die Auswahl mit Portionen und Zutaten.
    @ViewBuilder
    private var toListButton: some View {
        if !recipe.ingredients.isEmpty {
            Button {
                Haptics.tap()
                showToList = true
            } label: {
                Label(onList ? T("detail.toList.done") : T("detail.toList"),
                      systemImage: onList ? "checkmark" : "basket")
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(OutlineButtonStyle(height: 52))
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("detail.steps.head", recipe.steps.count))
                .font(Typo.section(18))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 4)
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)")
                        .font(Typo.amount(20))
                        .foregroundStyle(Palette.accent)
                        .frame(minWidth: 26, alignment: .leading)
                    Text(step)
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(T("detail.note"))
            TextField(T("detail.note.placeholder"), text: $recipe.notes, axis: .vertical)
                .font(Typo.body())
                .lineLimit(2...8)
                .bonField(padding: 14)
        }
    }

    /// Unten fest: „Planen“ (Rahmen, 1 Teil) und „Kochen ›“ (Bonrot, 2 Teile).
    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                showPlan = true
            } label: {
                Text(T("detail.plan"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(OutlineButtonStyle(height: 60))
            Button {
                Haptics.tap()
                cooking = true
            } label: {
                HStack(spacing: 8) {
                    Text(T("detail.cook"))
                    Image(systemName: "chevron.right").font(.system(size: 16, weight: .bold))
                }
            }
            .buttonStyle(FilledButtonStyle(height: 60))
            .frame(maxWidth: .infinity)
            .layoutPriority(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.bg)
    }

    private var menu: some View {
        Menu {
            Button {
                editDraft = recipe.draft
                editBooks = Set(recipe.cookbookIDs)
                editing = true
            } label: {
                Label(T("detail.menu.edit"), systemImage: "pencil")
            }
            Button {
                pickBooks = true
            } label: {
                Label(T("detail.menu.books"), systemImage: "book.closed")
            }
            Button(role: .destructive) {
                confirmDelete = true
            } label: {
                Label(T("detail.menu.delete"), systemImage: "trash")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.body.weight(.semibold))
                .frame(width: 36, height: 36)
        }
        .accessibilityLabel(T("detail.menu"))
    }

    private func saveEdit() {
        recipe.apply(editDraft)
        recipe.cookbookIDs = Array(editBooks)
        servings = recipe.servings
        try? context.save()
        Haptics.success()
        editing = false
    }

    private func deleteRecipe() {
        guard !deleted else { return }
        deleted = true
        let id = recipe.id
        let target = recipe
        let planned = entries.filter { $0.recipeID == id }
        let onLists = listed.filter { $0.recipeID == id }
        let context = context
        // Erst zurück zur Liste, dann löschen: die Seite greift so nie auf ein gelöschtes Rezept zu.
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            for entry in planned { context.delete(entry) }
            for entry in onLists { context.delete(entry) }
            context.delete(target)
            try? context.save()
        }
    }
}

/// Rezept einplanen: Tag (nächste zwei Wochen) und Mahlzeit wählen.
struct PlanRecipeSheet: View {
    let recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var day: Date = Calendar.current.startOfDay(for: .now)
    @State private var meal: Meal = Prefs.meals.contains(.dinner) ? .dinner : (Prefs.meals.first ?? .dinner)
    @State private var servings = Prefs.household
    @State private var saved = false

    private var days: [Date] {
        let start = Calendar.current.startOfDay(for: .now)
        return (0..<14).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(recipe.title)
                        .font(Typo.section(22))
                        .foregroundStyle(Palette.ink)
                    Kicker(T("plan.pick.day"))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(days, id: \.self) { d in
                                let on = Calendar.current.isDate(d, inSameDayAs: day)
                                Button {
                                    Haptics.tick()
                                    day = d
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(d.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)).uppercased())
                                            .font(Typo.label(14))
                                        Text(d.formatted(.dateTime.day().locale(AppLanguage.locale)))
                                            .font(Typo.section())
                                    }
                                    .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                                    .frame(width: 52, height: 64)
                                    .background(on ? Palette.accent : Palette.card)
                                    .overlay(Rectangle().strokeBorder(Palette.ink, lineWidth: on ? 0 : Bon.border))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(on ? .isSelected : [])
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                    Kicker(T("plan.pick.meal"))
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(Meal.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Stepper(value: $servings, in: 1...50) {
                        Label(T("common.servings", servings), systemImage: "person.2")
                    }
                    .bon(padding: 12)
                    Button {
                        add()
                    } label: {
                        Text(T("plan.pick.add"))
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(saved)
                }
                .padding(16)
            }
            .steelBackground()
            .navigationTitle(T("detail.plan"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .tint(Palette.accent)
    }

    private func add() {
        guard !saved else { return }
        saved = true
        context.insert(PlanEntry(day: day, meal: meal, recipeID: recipe.id, servings: servings))
        try? context.save()
        Haptics.success()
        dismiss()
    }
}
