import SwiftUI
import SwiftData
import PhotoCore

/// Ziel einer geöffneten Rezept-Ansicht: Gericht, Portionsfaktor (1 = Standardportion) und ob „Heute eintragen“ passt.
struct RecipeRoute: Equatable {
    let dish: PlanDish
    var factor: Double = 1
    var logsToday = true
    /// Portion auf das eigene Tagesziel umgerechnet („Passt zu mir“).
    var forGoal = false
}

/// Rezeptliste mit Filtern (Vorlage BULKR „Recipes“): Mahlzeit, leicht zu essen, vegetarisch, Zeit und „ohne …“.
struct RecipeListSection: View {
    @Environment(\.theme) private var theme
    @Binding var filter: RecipeFilter
    /// „Das esse ich nicht“ (Profil): ausgeschlossene Gerichte fehlen auch hier.
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    /// Tagesziel für „Passt zu mir“; ohne Plan bleibt es bei der Standardportion.
    let kcalTarget: Double?
    /// Öffnet ein Rezept mit Portionsfaktor (1 = Standardportion).
    let onOpen: (PlanDish, Double) -> Void

    private func factor(_ dish: PlanDish) -> Double {
        guard filter.fitsMe, let target = kcalTarget else { return 1 }
        return RecipeFilter.goalFactor(for: dish, kcalTarget: target)
    }

    var body: some View {
        let exclusions = FoodExclusion.decode(exclusionsRaw)
        let list = filter.apply(excluding: exclusions)
        let hidden = PlanDish.all.filter { $0.isExcluded(by: exclusions) }.count
        VStack(alignment: .leading, spacing: 14) {
            Text(T("recipes.intro")).font(.subheadline).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            chipRow {
                PlanChip(title: T("recipes.filter.all"), selected: filter.slot == nil) { update { $0.slot = nil } }
                ForEach(PlanDish.Slot.allCases, id: \.self) { slot in
                    PlanChip(title: PlanText.slotTitle(slot), selected: filter.slot == slot) {
                        update { $0.slot = $0.slot == slot ? nil : slot }
                    }
                }
            }
            chipRow {
                if kcalTarget != nil {
                    PlanChip(title: T("recipes.filter.fitsMe"), selected: filter.fitsMe) { update { $0.fitsMe.toggle() } }
                }
                PlanChip(title: T("recipes.filter.easy"), selected: filter.easyOnly) { update { $0.easyOnly.toggle() } }
                PlanChip(title: T("recipes.filter.cheap"), selected: filter.cheapOnly) { update { $0.cheapOnly.toggle() } }
                PlanChip(title: DishTag.vegetarian.title, selected: filter.vegetarianOnly) { update { $0.vegetarianOnly.toggle() } }
                ForEach(RecipeFilter.minuteSteps, id: \.self) { minutes in
                    PlanChip(title: T("recipes.filter.minutes", minutes), selected: filter.maxMinutes == minutes) {
                        update { $0.maxMinutes = $0.maxMinutes == minutes ? nil : minutes }
                    }
                }
                ForEach(RecipeFilter.excludable, id: \.self) { tag in
                    PlanChip(title: T("recipes.filter.without", tag.title), selected: filter.excluded.contains(tag)) {
                        update { $0.excluded.formSymmetricDifference([tag]) }
                    }
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(T("recipes.count", list.count)).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                Spacer()
                if filter.isActive {
                    Button(T("recipes.reset")) { update { $0 = RecipeFilter() } }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }
            }
            if list.isEmpty {
                SurfaceOrCard(padding: GPSpace.outer) {
                    EmptyStateView(systemImage: "magnifyingglass", title: T("recipes.empty.title"), message: T("recipes.empty.body"))
                }
            }
            ForEach(PlanDish.Slot.allCases, id: \.self) { slot in
                let items = list.filter { $0.slot == slot }
                if !items.isEmpty {
                    Text(PlanText.slotTitle(slot)).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                    SurfaceOrCard(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(items) { dish in
                                row(dish)
                                if dish.id != items.last?.id { Divider().padding(.leading, NewSurface.isOn ? 0 : 16) }
                            }
                        }
                    }
                }
            }
            if hidden > 0 {
                Text(T(Stage2Wording.key("recipes.hidden"), hidden)).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("recipe.tagsNote")).font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func update(_ change: (inout RecipeFilter) -> Void) {
        var f = filter
        change(&f)
        withAnimation(.snappy) { filter = f }
        Haptics.tick()
    }

    /// Waagerecht wischbare Reihe, bis an den Bildschirmrand.
    private func chipRow<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) { content() }
                .padding(.horizontal, 20)
        }
        .padding(.horizontal, -20)
    }

    private func row(_ dish: PlanDish) -> some View {
        Button {
            onOpen(dish, factor(dish))
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(PlanText.dishName(dish.id)).font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    let f = factor(dish)
                    Text(!filter.fitsMe || kcalTarget == nil
                         ? T("week.dishValues", dish.kcal.whole, dish.protein.whole)
                         : T("recipes.forGoal", (dish.kcal * f).whole, (dish.protein * f).whole))
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    Text(RecipeText.infoLine(dish))
                        .font(.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(.horizontal, NewSurface.isOn ? 0 : 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("recipe.open.hint"))
    }
}

enum RecipeText {
    /// „25 Min. · Leicht zu essen · Vegetarisch · enthält Laktose, Gluten“.
    static func infoLine(_ dish: PlanDish) -> String {
        var parts = [T("week.minutes", dish.minutes)]
        if dish.easy { parts.append(T("recipes.filter.easy")) }
        if dish.cheap { parts.append(T("recipes.filter.cheap")) }
        if dish.tags.contains(.vegetarian) { parts.append(DishTag.vegetarian.title) }
        let contains = dish.tags.filter { $0 != .vegetarian }.map(\.title)
        if !contains.isEmpty { parts.append(T("recipes.contains", contains.joined(separator: ", "))) }
        return parts.joined(separator: " · ")
    }
}

/// Ein Rezept: vier Nährwerte, Zutaten mit Mengen, Zubereitung in Schritten und „Heute eintragen“.
struct RecipeDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    let route: RecipeRoute
    @State private var logged = false

    private var dish: PlanDish { route.dish }
    /// Eintragen ist ein Essens-Vorschlag: in Schutzfällen nie (G-14), sonst nur für heute.
    private var canLog: Bool { route.logsToday && Protection.allowsFoodSuggestions(plan: planStore.plan) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                SurfaceOrCard(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(route.forGoal ? T("recipe.portionGoal") : (route.factor == 1 ? T("dish.perPortion") : T("recipe.portionPlan")))
                            .font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                        PlanMacroRow(kcal: dish.kcal * route.factor, protein: dish.protein * route.factor,
                                     carbs: dish.carbs * route.factor, fat: dish.fat * route.factor)
                    }
                }
                SurfaceOrCard(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("dish.items")).font(theme.font(.headline, weight: .semibold))
                            .accessibilityAddTraits(.isHeader)
                        ForEach(dish.ingredients, id: \.id) { ing in
                            HStack {
                                Text(PlanText.ingredientName(ing.id)).font(.subheadline)
                                Spacer()
                                Text(PlanText.amountText(ing.id, ing.grams * route.factor, exact: true))
                                    .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                            }
                            .accessibilityElement(children: .combine)
                        }
                        Text(T("recipe.spices")).font(.caption).foregroundStyle(.secondary)
                    }
                }
                SurfaceOrCard(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("recipe.steps")).font(theme.font(.headline, weight: .semibold))
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array(dish.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text(verbatim: "\(index + 1)")
                                    .font(.footnote.weight(.bold).monospacedDigit())
                                    .foregroundStyle(Color(uiColor: .systemBackground))
                                    .frame(width: 26, height: 26)
                                    .background(Color.primary, in: Circle())
                                Text(step).font(.subheadline)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                if canLog {
                    Button {
                        guard !logged else { return }
                        PlanText.log(dish, factor: route.factor, context: context)
                        withAnimation(.snappy) { logged = true }
                    } label: {
                        Label(logged ? T("recipe.logged") : T("week.log"),
                              systemImage: logged ? "checkmark.circle.fill" : "plus.circle.fill")
                    }
                    .surfacePrimaryButton()
                    .disabled(logged)
                }
                Text(T("recipe.tagsNote")).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                SourceNote(.calculated, source: T("week.source"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .surfaceScreenBackground()
        .navigationTitle(T("recipe.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(PlanText.slotTitle(dish.slot)).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            Text(PlanText.dishName(dish.id)).font(theme.font(.title2, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(RecipeText.infoLine(dish)).font(.footnote).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }
}
