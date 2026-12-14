import SwiftUI
import SwiftData
import PhotoCore

/// Rezeptseite (Entwurf Rezept-A1): Bild, Titel, Herkunft, Portionen, metrisch | US, Zutaten, Schritte, Notiz,
/// unten Planen · Kochen · Teilen; im Menü Bearbeiten, Kochbücher, Löschen.
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query private var entries: [PlanEntry]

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

    init(recipe: SavedRecipe) {
        _recipe = Bindable(wrappedValue: recipe)
        _servings = State(initialValue: recipe.servings)
    }

    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }
    private var lines: [IngredientLine] {
        recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: units) }
    }

    private var bookSelection: Binding<Set<UUID>> {
        Binding(get: { Set(recipe.cookbookIDs) }, set: { recipe.cookbookIDs = Array($0) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                RecipeImage(data: recipe.imageData, title: recipe.title, cornerRadius: 18)
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                VStack(alignment: .leading, spacing: 6) {
                    Text(recipe.title)
                        .font(.heft(.largeTitle))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    origin
                }
                controls
                ingredients
                steps
                note
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { menu }
        }
        .safeAreaInset(edge: .bottom) { actionBar }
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
            .tint(Palette.tomato)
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

    @ViewBuilder
    private var origin: some View {
        HStack(spacing: 6) {
            Image(systemName: originSymbol)
            Text(recipe.originLabel)
                .lineLimit(1)
            if let raw = recipe.sourceURL, let url = URL(string: raw), url.scheme?.hasPrefix("http") == true {
                Text("·")
                Button {
                    openURL(url)
                } label: {
                    HStack(spacing: 2) {
                        Text(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"))
                            .lineLimit(1)
                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.bold))
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("detail.openLink"))
            }
        }
        .font(.subheadline)
        .foregroundStyle(Palette.muted)
    }

    private var originSymbol: String {
        switch recipe.origin {
        case "social": return "link"
        case "web": return "globe"
        case "photo": return "camera"
        case "screenshot": return "iphone"
        case "text": return "doc.plaintext"
        default: return "pencil"
        }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                Button {
                    if servings > 1 { servings -= 1; Haptics.tick() }
                } label: {
                    Image(systemName: "minus").frame(width: 40, height: 44)
                }
                .accessibilityLabel(T("detail.servings.less"))
                Text(T("common.servings", servings))
                    .font(.headline)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                Button {
                    if servings < 50 { servings += 1; Haptics.tick() }
                } label: {
                    Image(systemName: "plus").frame(width: 40, height: 44)
                }
                .accessibilityLabel(T("detail.servings.more"))
            }
            .foregroundStyle(Palette.ink)
            .tint(Palette.tomato)
            .buttonStyle(.borderless)
            .padding(.horizontal, 4)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            .accessibilityElement(children: .contain)

            HeftSegments(options: [(UnitSystem.metric, T("units.metric.short")), (UnitSystem.us, T("units.us.short"))],
                         selection: $units)
                .fixedSize()
        }
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionTitle(T("detail.ingredients")) {
                if let m = recipe.minutes {
                    Text(T("common.minutes", m)).font(.subheadline).foregroundStyle(Palette.muted)
                }
            }
            if lines.isEmpty {
                Text(T("detail.ingredients.none")).font(.subheadline).foregroundStyle(Palette.muted)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(IngredientFormat.amount(line))
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                        .frame(width: 84, alignment: .trailing)
                    Text(IngredientFormat.name(line))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Palette.line)
                        .frame(height: 1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("detail.steps")) {
                Text(T("detail.steps.count", recipe.steps.count)).font(.subheadline).foregroundStyle(Palette.muted)
            }
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Palette.tomato)
                        .frame(width: 30, height: 30)
                        .overlay(Circle().strokeBorder(Palette.tomato.opacity(0.7), lineWidth: 1.2))
                    Text(step)
                        .font(.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(T("detail.note"))
            TextField(T("detail.note.placeholder"), text: $recipe.notes, axis: .vertical)
                .lineLimit(2...8)
                .heftCard(padding: 14, radius: 14)
        }
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                showPlan = true
            } label: {
                Label(T("detail.plan"), systemImage: "calendar")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(OutlineButtonStyle())
            Button {
                Haptics.tap()
                cooking = true
            } label: {
                Label(T("detail.cook"), systemImage: "frying.pan")
            }
            .buttonStyle(FilledButtonStyle())
            ShareLink(item: RecipeText.text(recipe, servings: servings, units: units)) {
                Image(systemName: "square.and.arrow.up")
                    .frame(width: 22)
            }
            .buttonStyle(OutlineButtonStyle())
            .accessibilityLabel(T("detail.share"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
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
        let context = context
        // Erst zurück zur Liste, dann löschen: die Seite greift so nie auf ein gelöschtes Rezept zu.
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            for entry in planned { context.delete(entry) }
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
                        .font(.heft(.title2))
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
                                            .font(.caption.weight(.bold))
                                        Text(d.formatted(.dateTime.day().locale(AppLanguage.locale)))
                                            .font(.heft(.title3))
                                    }
                                    .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                                    .frame(width: 52, height: 64)
                                    .background(on ? Palette.tomato : Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.line, lineWidth: on ? 0 : 1))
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
                    .heftCard(padding: 12, radius: 14)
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
            .paperBackground()
            .navigationTitle(T("detail.plan"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .tint(Palette.tomato)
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
