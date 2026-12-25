import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Rezeptseite: links Titel, Herkunft und Zeit, rechts das Glas (oder das eigene Foto) auf dem Brett. Darunter die Zutaten
/// mit der Farbe ihrer Schicht und Mengen für die gewählte Portionenzahl, Zubereitung und Notiz; unten Planen · Jetzt kochen.
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(AppNav.self) private var nav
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
    @State private var saveFailed = false
    @State private var showToList = false
    /// Abgehakte Zutaten (nur solange die Seite offen ist, nicht gespeichert).
    @State private var ticked: Set<Int> = []

    /// `servings`: Portionen aus dem Plan; sonst die des Rezepts.
    init(recipe: SavedRecipe, servings: Int? = nil) {
        _recipe = Bindable(wrappedValue: recipe)
        _servings = State(initialValue: max(1, servings ?? recipe.servings))
    }

    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }
    private var lines: [IngredientLine] {
        recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: units) }
    }

    /// Steht das Rezept (ohne Plan) auf der Einkaufsliste dieser Woche?
    private var onList: Bool {
        ShoppingBuilder.extras(listed, weekStart: nav.thisWeek).contains { $0.recipeID == recipe.id }
    }

    private var bookSelection: Binding<Set<UUID>> {
        Binding(get: { Set(recipe.cookbookIDs) }, set: { recipe.cookbookIDs = Array($0) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                VStack(alignment: .leading, spacing: 4) {
                    ingredients
                    toListButton
                }
                steps
                note
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBg()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: RecipeText.text(recipe, servings: servings, units: units)) {
                    toolbarIcon("square.and.arrow.up")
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
            CookModeView(recipe: recipe, servings: servings, units: units)
        }
        .sheet(isPresented: $editing) {
            NavigationStack {
                ReviewRecipeView(draft: $editDraft, books: $editBooks, dishKey: recipe.id.uuidString,
                                 isNew: false, isSaving: false,
                                 onCancel: { editing = false },
                                 onSave: saveEdit)
            }
            .tint(Palette.ink)
            // Änderungen nicht durch Wischen verlieren.
            .interactiveDismissDisabled(editDraft != recipe.draft || editBooks != Set(recipe.cookbookIDs))
            .saveFailedAlert(isPresented: $saveFailed)
        }
        .sheet(isPresented: $pickBooks) {
            CookbookPicker(selection: bookSelection)
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete.confirm"), role: .destructive) { deleteRecipe() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(verbatim: recipe.title + "\n" + T("detail.delete.message"))
        }
    }

    /// Symbol in der Navigationsleiste: ohne eigenen Kreis, den setzt iOS 26 selbst.
    private func toolbarIcon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .frame(minWidth: 40, minHeight: 44)
            .contentShape(Rectangle())
    }

    /// Kopf: Titel links, Glas rechts auf dem Brett; ein eigenes Foto steht über die ganze Breite.
    @ViewBuilder
    private var header: some View {
        if let data = recipe.imageData, let image = UIImage(data: data) {
            VStack(alignment: .leading, spacing: 0) {
                PhotoStage(image: image, height: 260)
                ShelfBoard(bleed: 20)
                headerText.padding(.top, 16)
            }
        } else {
            VStack(spacing: 0) {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        headerText
                        jar
                    }
                } else {
                    HStack(alignment: .bottom, spacing: 14) {
                        headerText
                            .padding(.bottom, 14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        jar
                    }
                }
                ShelfBoard(bleed: 20)
            }
        }
    }

    private var jar: some View {
        JarView(layers: recipe.jarLayers, seed: recipe.jarSeed, width: 146)
    }

    private var headerText: some View {
        VStack(alignment: .leading, spacing: 4) {
            FittedTitle(recipe.title, size: 36, lines: 4)
                .accessibilityAddTraits(.isHeader)
            if !recipe.person.isEmpty {
                Text(T("detail.from", recipe.person))
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !metaLine.isEmpty {
                Text(metaLine)
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(3)
            }
            sourceLink
        }
    }

    /// „35 Min · Schnell & warm“.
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
                    Text(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"))
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Image(systemName: "arrow.up.right").font(.system(.caption2, design: .default, weight: .semibold))
                }
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.openLink"))
        } else if recipe.person.isEmpty {
            Text(recipe.originShort)
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
        }
    }

    /// Portionen „− 2 Portionen +“ neben „Zutaten“ (große Tasten für die Küche).
    private var servingsControl: some View {
        HStack(spacing: 0) {
            RoundIconButton(symbol: "minus", label: T("detail.servings.less")) {
                if servings > 1 { servings -= 1; Haptics.tick() }
            }
            Text(TN("common.servings", servings))
                .font(Typo.bodyBold().monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            RoundIconButton(symbol: "plus", label: T("detail.servings.more")) {
                if servings < 50 { servings += 1; Haptics.tick() }
            }
        }
        .padding(.trailing, -10)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 0) {
            Adaptive(spacing: 8) {
                Text(T("detail.ingredients"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                servingsControl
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

    /// Zutat antippen = abhaken (durchgestrichen); nur für diesen Besuch der Seite. Menge links, rechts die Farbe der Schicht im Glas.
    private func ingredientRow(_ index: Int, line: IngredientLine) -> some View {
        let done = ticked.contains(index)
        return Button {
            Haptics.tick()
            if done { ticked.remove(index) } else { ticked.insert(index) }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                AmountColumn(amount: IngredientFormat.amount(line)) {
                    Text(IngredientFormat.name(line))
                        .font(Typo.body())
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                LayerChip(line.name, faded: done)
            }
            .foregroundStyle(done ? Palette.sub : Palette.ink)
            .strikethrough(done, color: Palette.sub)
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
                        Image(systemName: "checkmark").font(.system(.footnote, design: .default, weight: .semibold))
                    }
                    Text(onList ? T("detail.toList.done") : T("detail.toList"))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Image(systemName: "chevron.right").font(.system(.footnote, design: .default, weight: .semibold))
                }
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 14) {
            Adaptive(spacing: 8, alignment: .firstTextBaseline) {
                Text(T("detail.steps"))
                    .font(Typo.section())
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                Text(TN("detail.steps.count", recipe.steps.count))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
            }
            if servings != recipe.servings, recipe.steps.contains(where: { StepAmounts.contains($0) }) {
                Text(TN("cook.textAmounts", recipe.servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)")
                        .font(Typo.quantity())
                        .foregroundStyle(Palette.ink)
                        .frame(minWidth: 24, alignment: .leading)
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
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            TextField(T("detail.note.placeholder"), text: $recipe.notes, axis: .vertical)
                .font(Typo.body())
                .lineLimit(2...8)
                .inputField(padding: 14)
                .onDisappear { if !deleted { try? context.save() } }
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
        .padding(.top, 6)
        .padding(.bottom, 10)
        .softFooter()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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
            toolbarIcon("ellipsis")
        }
        .accessibilityLabel(T("detail.menu"))
    }

    private func saveEdit() {
        recipe.apply(editDraft)
        recipe.cookbookIDs = Array(editBooks)
        servings = recipe.servings
        do {
            try context.save()
        } catch {
            saveFailed = true
            return
        }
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
        CookProgress.clear(id)
        CookTimers.shared.stopAll(recipeID: id)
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var day: Date = Calendar.current.startOfDay(for: CoreClock.now)
    @State private var meal: Meal = Prefs.meals.contains(.dinner) ? .dinner : (Prefs.meals.first ?? .dinner)
    @State private var servings = Prefs.household
    @State private var saved = false

    private var days: [Date] {
        let start = Calendar.current.startOfDay(for: CoreClock.now)
        return (0..<14).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center, spacing: 14) {
                        RecipeJar(recipe: recipe, width: 52)
                        Text(recipe.title)
                            .titleStyle(Typo.dishTitle())
                    }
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
                                            .font(.system(.title2, design: .default, weight: on ? .bold : .medium).width(.condensed).monospacedDigit())
                                    }
                                    .foregroundStyle(Palette.ink)
                                    .padding(.horizontal, 6)
                                    .frame(minWidth: 52, minHeight: 64)
                                    .background(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .fill(Palette.card))
                                    .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .strokeBorder(on ? Palette.ink : Palette.line2, lineWidth: on ? 2 : Look.line))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(on ? .isSelected : [])
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                    Kicker(T("plan.pick.meal"))
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(Prefs.meals) { Text($0.title).tag($0) }
                    }
                    .modifier(MealPickerStyle(large: typeSize.isAccessibilitySize))
                    Stepper(value: $servings, in: 1...50) {
                        Text(TN("common.servings", servings))
                            .font(Typo.bodyBold())
                    }
                    Button {
                        add()
                    } label: {
                        Text(T("plan.pick.add"))
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(saved)
                }
                .padding(20)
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

/// Mahlzeiten als Segmente; bei sehr großer Schrift als Menü (Segmente schneiden den Text ab).
struct MealPickerStyle: ViewModifier {
    let large: Bool

    func body(content: Content) -> some View {
        if large { content.pickerStyle(.menu) } else { content.pickerStyle(.segmented) }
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
