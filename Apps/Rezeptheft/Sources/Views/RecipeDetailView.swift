import SwiftUI
import SwiftData
import PhotoCore

/// Rezeptseite (Safranfaden): Titel, Quelle als Pille, große Minutenzahl, Portionen-Leiste, Zutaten mit Mengen rechts,
/// Zubereitung mit hervorgehobenen Mengen, Notiz; unten Planen · Jetzt kochen, oben Teilen und „…“ (Einheiten, Bearbeiten,
/// Kochbücher, Löschen).
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query private var entries: [PlanEntry]
    @Query private var listed: [ShoppingRecipe]
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]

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
            VStack(alignment: .leading, spacing: 18) {
                header
                controls
                ingredients
                steps
                note
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBg()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: RecipeText.text(recipe, servings: servings, units: units)) {
                    RoundIcon(symbol: "square.and.arrow.up", size: 36)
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
            .tint(Palette.ink)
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

    /// Kopf: Name groß, Quelle als Pille, Kochbuch; rechts große leichte Minutenzahl.
    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                if recipe.imageData != nil {
                    RecipeImage(data: recipe.imageData, title: recipe.title, radius: 16)
                        .frame(width: 88, height: 88)
                }
                Text(recipe.title)
                    .titleStyle()
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 8) {
                    sourcePill
                    if let book = bookName {
                        Text(book)
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .lineLimit(1)
                    }
                }
            }
            Spacer(minLength: 8)
            if let m = recipe.minutes {
                VStack(alignment: .trailing, spacing: 0) {
                    BigNumber("\(m)", size: 48)
                    Text(T("home.minutes.unit"))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("common.minutes", m))
            }
        }
    }

    /// Erstes Kochbuch, in dem das Rezept steht.
    private var bookName: String? {
        cookbooks.first { recipe.cookbookIDs.contains($0.id) }?.name
    }

    /// Quelle als antippbare Pille („kuechenliebe.de“); ohne Link die kurze Herkunft.
    @ViewBuilder
    private var sourcePill: some View {
        if let raw = recipe.sourceURL, let url = URL(string: raw), url.scheme?.hasPrefix("http") == true {
            Button {
                openURL(url)
            } label: {
                Pill(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"), symbol: "link")
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.openLink"))
        } else {
            Pill(recipe.originShort, kind: .soft)
                .frame(minHeight: 44)
        }
    }

    /// Portionen-Leiste: ruhige Kapsel mit − Zahl +, die Zahl im Safran-Kreis.
    private var controls: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(T("detail.servings.label"))
                .font(Typo.body().weight(.medium))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 6)
            RoundIconButton(symbol: "minus", label: T("detail.servings.less"), size: 36) {
                if servings > 1 { servings -= 1; Haptics.tick() }
            }
            Text("\(servings)")
                .font(.system(.title3, design: .default, weight: .medium).monospacedDigit())
                .foregroundStyle(Palette.onAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Palette.accent))
                .accessibilityLabel(T("common.servings", servings))
            RoundIconButton(symbol: "plus", label: T("detail.servings.more"), size: 36) {
                if servings < 50 { servings += 1; Haptics.tick() }
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background(Capsule().fill(Palette.soft))
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("detail.ingredients"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                toListButton
            }
            .padding(.bottom, 4)
            if lines.isEmpty {
                Hairline()
                Text(T("detail.ingredients.none"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .padding(.vertical, 10)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                Hairline()
                ingredientRow(index, line: line)
            }
        }
    }

    /// Zutat antippen = abhaken (durchgestrichen); nur für diesen Besuch der Seite. Menge rechts, gleich breite Ziffern.
    private func ingredientRow(_ index: Int, line: IngredientLine) -> some View {
        let done = ticked.contains(index)
        return Button {
            Haptics.tick()
            if done { ticked.remove(index) } else { ticked.insert(index) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(IngredientFormat.name(line))
                    .font(Typo.body())
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(IngredientFormat.amount(line))
                    .font(Typo.amount())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .foregroundStyle(Palette.ink)
            .strikethrough(done, color: Palette.sub)
            .opacity(done ? 0.45 : 1)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(done ? .isSelected : [])
        .accessibilityHint(T("detail.tick.hint"))
    }

    /// „Zum Einkauf ›“ (ohne Plan): öffnet die Auswahl mit Portionen und Zutaten.
    @ViewBuilder
    private var toListButton: some View {
        if !recipe.ingredients.isEmpty {
            Button {
                Haptics.tap()
                showToList = true
            } label: {
                HStack(spacing: 4) {
                    if onList {
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold))
                    }
                    Text(onList ? T("detail.toList.done") : T("detail.toList"))
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                }
                .font(Typo.note().weight(.semibold))
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("detail.steps"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                Text(T("detail.steps.count", recipe.steps.count))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
            }
            .padding(.top, 6)
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)")
                        .font(Typo.quantity())
                        .foregroundStyle(Palette.ink)
                        .frame(minWidth: 22, alignment: .leading)
                    Text(StepHighlight.attributed(step))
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
            Text(T("detail.note"))
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            TextField(T("detail.note.placeholder"), text: $recipe.notes, axis: .vertical)
                .font(Typo.body())
                .lineLimit(2...8)
                .inputField(padding: 14)
        }
    }

    /// Unten fest: „Planen“ (hellgraue Kapsel) und „Jetzt kochen“ (schwarze Kapsel, breiter).
    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                showPlan = true
            } label: {
                Text(T("detail.plan"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(SoftButtonStyle())
            Button {
                Haptics.tap()
                cooking = true
            } label: {
                Text(T("home.cookNow"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(FilledButtonStyle())
            .layoutPriority(1)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Palette.bg)
    }

    private var menu: some View {
        Menu {
            Picker(T("detail.units"), selection: $units) {
                Text(T("units.metric.short")).tag(UnitSystem.metric)
                Text(T("units.us.short")).tag(UnitSystem.us)
            }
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
            RoundIcon(symbol: "ellipsis", size: 36)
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
                        .titleStyle(Typo.section())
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
                                        Text(d.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)))
                                            .font(Typo.small())
                                        Text(d.formatted(.dateTime.day().locale(AppLanguage.locale)))
                                            .font(.system(.title3, design: .default, weight: on ? .semibold : .regular).monospacedDigit())
                                    }
                                    .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                                    .frame(width: 52, height: 64)
                                    .background(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .fill(on ? Palette.accent : Palette.card))
                                    .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .strokeBorder(on ? Color.clear : Palette.line2, lineWidth: Look.line))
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
                    .panel(padding: 12)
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
            .screenBg()
            .navigationTitle(T("detail.plan"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .tint(Palette.ink)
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

/// Mengen im Schritt-Text hervorheben („in **10 g** Butter“): Zahl mit Einheit fett.
enum StepHighlight {
    private static let pattern = try? NSRegularExpression(
        pattern: "(?<![\\p{L}\\d])(?:\\d+(?:[.,/]\\d+)?|[½¼¾⅓⅔])(?:\\s?[–-]\\s?\\d+(?:[.,]\\d+)?)?"
            + "(?:\\s?(?:kg|g|mg|ml|cl|dl|l|EL|TL|Prisen?|Stück|cups?|tbsp|tsp|oz|lb)(?![\\p{L}]))?",
        options: []
    )

    static func attributed(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        guard let regex = pattern else { return result }
        let whole = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in regex.matches(in: text, options: [], range: whole) {
            guard let range = Range(match.range, in: text),
                  let target = Range<AttributedString.Index>(range, in: result) else { continue }
            result[target].inlinePresentationIntent = .stronglyEmphasized
        }
        return result
    }
}
