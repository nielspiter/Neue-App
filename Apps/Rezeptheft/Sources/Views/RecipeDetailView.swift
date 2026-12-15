import SwiftUI
import SwiftData
import PhotoCore

/// Rezeptseite (Safranfaden, Runde 2): Kopf ohne Karte mit großer, rechts angeschnittener Gericht-Zeichnung (oder dem Foto),
/// Titel mit Zeit, Kochbuch und Quelle; „Zutaten“ mit Portionen-Kapsel „− 2 Portionen +“, Mengen-Spalte links;
/// „Zum Einkauf ›“ und „Alle 5 Schritte ›“; Zubereitung, Notiz; unten Planen · Jetzt kochen, oben Teilen und „…“.
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    ingredients
                    links(proxy)
                    steps
                        .id(Self.stepsAnchor)
                    note
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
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
                ReviewRecipeView(draft: $editDraft, books: $editBooks, dishKey: recipe.id.uuidString,
                                 isNew: false, isSaving: false,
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

    private static let stepsAnchor = "steps"
    /// Großes Gericht: 270 pt, rechts um 70 pt angeschnitten.
    private static let heroSize: CGFloat = 270
    private static let heroCut: CGFloat = 70

    /// Kopf ohne Karte: Gericht groß rechts (angeschnitten), Titel links mit Zeit, Kochbuch und Quelle.
    /// Titel nur so breit, dass er das sichtbare Gericht nicht überdeckt; bei sehr großer Schrift steht das Gericht darunter.
    @ViewBuilder
    private var header: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                headerText
                    .padding(.top, 8)
                heroDish
            }
        } else {
            ZStack(alignment: .topLeading) {
                heroDish
                    .offset(y: -24)
                headerText
                    .padding(.top, 64)
                    .padding(.trailing, Self.heroSize - Self.heroCut - 20 + 8)
            }
            .frame(minHeight: Self.heroSize - 40, alignment: .topLeading)
        }
    }

    private var heroDish: some View {
        DishPlate(style: recipe.dishStyle, photo: recipe.imageData, size: Self.heroSize)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .offset(x: Self.heroCut + 20)
    }

    private var headerText: some View {
        VStack(alignment: .leading, spacing: 6) {
            FittedTitle(recipe.title)
                .accessibilityAddTraits(.isHeader)
            if !metaLine.isEmpty {
                Text(metaLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(2)
            }
            sourceLink
        }
    }

    /// „35 Min · Schnell & warm“ (Minuten als normaler Text).
    private var metaLine: String {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        if let book = bookName { parts.append(book) }
        return parts.joined(separator: " · ")
    }

    /// Erstes Kochbuch, in dem das Rezept steht.
    private var bookName: String? {
        cookbooks.first { recipe.cookbookIDs.contains($0.id) }?.name
    }

    /// Quelle als Textlink („🔗 kuechenliebe.de“); ohne Link die kurze Herkunft.
    @ViewBuilder
    private var sourceLink: some View {
        if let raw = recipe.sourceURL, let url = URL(string: raw), url.scheme?.hasPrefix("http") == true {
            Button {
                openURL(url)
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "link").font(.system(size: 12, weight: .regular))
                    Text(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.openLink"))
        } else {
            Text(recipe.originShort)
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
        }
    }

    /// Portionen als Kapsel „− 2 Portionen +“ neben „Zutaten“ (große Tasten für die Küche).
    private var servingsCapsule: some View {
        HStack(spacing: 2) {
            RoundIconButton(symbol: "minus", label: T("detail.servings.less"), size: 40) {
                if servings > 1 { servings -= 1; Haptics.tick() }
            }
            Text(T("common.servings", servings))
                .font(Typo.note().weight(.semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 6)
            RoundIconButton(symbol: "plus", label: T("detail.servings.more"), size: 40) {
                if servings < 50 { servings += 1; Haptics.tick() }
            }
        }
        .padding(3)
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
                servingsCapsule
            }
            .padding(.bottom, 6)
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

    /// Zutat antippen = abhaken (durchgestrichen); nur für diesen Besuch der Seite. Mengen-Spalte links (78 pt), gleich breite Ziffern.
    private func ingredientRow(_ index: Int, line: IngredientLine) -> some View {
        let done = ticked.contains(index)
        return Button {
            Haptics.tick()
            if done { ticked.remove(index) } else { ticked.insert(index) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(IngredientFormat.amount(line))
                    .font(.system(.headline, design: .default, weight: .semibold).monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 78, alignment: .leading)
                Text(IngredientFormat.name(line))
                    .font(Typo.body())
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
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

    /// Unter den Zutaten: „Zum Einkauf ›“ links, „Alle 5 Schritte ›“ rechts (springt zur Zubereitung).
    private func links(_ proxy: ScrollViewProxy) -> some View {
        HStack(alignment: .center, spacing: 8) {
            toListButton
            Spacer(minLength: 8)
            if !recipe.steps.isEmpty {
                Button {
                    Haptics.tick()
                    withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(Self.stepsAnchor, anchor: .top) }
                } label: {
                    HStack(spacing: 4) {
                        Text(T("detail.steps.all", recipe.steps.count))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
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
        .padding(.top, -10)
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
                        .font(Typo.rowTitle().monospacedDigit())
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
