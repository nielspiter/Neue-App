import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: erkannte Zutaten und drei passende Rezepte.
struct FridgeResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let analysis: FridgeAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; optional zu einem Tab wechseln.
    let onDone: (String?) -> Void

    @State private var saved: [String: SavedRecipe] = [:]
    @State private var appeared = false
    @State private var pantryAdded: Int?

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isFoodScene && !analysis.recipes.isEmpty {
                    content
                } else {
                    EmptyStateView(systemImage: "questionmark.circle", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved.isEmpty ? nil : "recipes") }
                }
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(height: 180).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        CountUp(Double(analysis.ingredients.count), font: .system(size: 44, weight: .heavy, design: theme.fontDesign))
                            .foregroundStyle(theme.gradient)
                        Text(T("result.found")).font(theme.font(.title3, weight: .semibold))
                    }
                    Text(T("result.found.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                FlowLayout(spacing: 8) {
                    ForEach(sortedIngredients, id: \.self) { item in
                        IngredientChip(item: item)
                    }
                }
                pantryCard

                SectionHeader(T("result.recipes"))
                ForEach(Array(analysis.recipes.enumerated()), id: \.element.id) { index, idea in
                    NavigationLink {
                        RecipeDetailView(saved: savedRecipe(for: idea))
                    } label: {
                        IdeaCard(idea: idea, isSaved: saved[idea.title] != nil,
                                 rescuesUrgent: idea.uses.filter { use in urgentNames.contains { Pantry.matches(use, $0) } }.count)
                    }
                    .buttonStyle(.plain)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 30)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6 + Double(index) * 0.15), value: appeared)
                }

                if !analysis.tip.isEmpty {
                    Card {
                        Label(analysis.tip, systemImage: "lightbulb.fill")
                            .font(theme.font(.subheadline))
                    }
                }
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .onAppear { appeared = true }
    }

    /// Was zuerst weg muss, steht vorn.
    private var sortedIngredients: [Ingredient] {
        analysis.ingredients.sorted { $0.useWithinDays < $1.useWithinDays }
    }

    private var urgentNames: Set<String> {
        Set(analysis.ingredients.filter { $0.useWithinDays <= 2 }.map { Pantry.normalized($0.name) })
    }

    private var pantryCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 14) {
                Image(systemName: pantryAdded == nil ? "refrigerator" : "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    if let pantryAdded {
                        Text(T("result.pantry.done", pantryAdded)).font(theme.font(.headline, weight: .bold))
                        Text(T("result.pantry.done.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    } else {
                        Text(T("result.pantry.title")).font(theme.font(.headline, weight: .bold))
                        Text(T("result.pantry.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            if pantryAdded == nil {
                Button(action: addToPantry) {
                    Label(T("result.pantry.button", analysis.ingredients.count), systemImage: "plus")
                }
                .buttonStyle(.secondary)
                .padding(.top, 6)
            }
            }
        }
    }

    private func addToPantry() {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let result = Pantry.merge(analysis.ingredients, into: open)
        result.new.forEach { context.insert($0) }
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { pantryAdded = result.new.count + result.refreshed }
        Task { await PantryReminder.refresh(context: context) }
    }

    /// Öffnen = speichern, damit nichts verloren geht.
    private func savedRecipe(for idea: RecipeIdea) -> SavedRecipe {
        if let existing = saved[idea.title] { return existing }
        let recipe = SavedRecipe(idea: idea, photo: ImagePrep.thumbnailJPEG(image))
        context.insert(recipe)
        try? context.save()
        saved[idea.title] = recipe
        Achievements.evaluate(context: context, badges: badges)
        return recipe
    }
}

struct IdeaCard: View {
    @Environment(\.theme) private var theme
    let idea: RecipeIdea
    let isSaved: Bool
    var rescuesUrgent: Int = 0

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    Text(idea.title).font(theme.font(.title3, weight: .bold)).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isSaved ? "bookmark.fill" : "chevron.right")
                        .foregroundStyle(isSaved ? theme.accent : .secondary)
                }
                HStack(spacing: 8) {
                    InfoPill(T("recipe.minutes", idea.minutes), systemImage: "clock", tint: theme.accent)
                    InfoPill(difficulty, systemImage: "chart.bar.fill", tint: .secondary)
                    InfoPill("\(idea.kcalPerServing) kcal", systemImage: "flame", tint: .secondary)
                }
                if rescuesUrgent > 0 {
                    Label(rescuesUrgent == 1 ? T("recipe.rescues.one") : T("recipe.rescues", rescuesUrgent), systemImage: "leaf.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }
                Text(T("recipe.uses", idea.uses.joined(separator: ", "))).font(.footnote).foregroundStyle(.secondary)
                if !idea.missing.isEmpty {
                    Text(T("recipe.missing", idea.missing.joined(separator: ", "))).font(.footnote).foregroundStyle(.orange)
                }
            }
        }
    }

    private var difficulty: String {
        switch idea.difficulty {
        case "easy": return T("recipe.easy")
        case "hard": return T("recipe.hard")
        default: return T("recipe.medium")
        }
    }
}

/// Zutat mit Haltbarkeit: was bald weg muss, ist farbig markiert.
struct IngredientChip: View {
    @Environment(\.theme) private var theme
    let item: Ingredient

    var body: some View {
        let urgent = item.useWithinDays <= 2
        HStack(spacing: 6) {
            Image(systemName: Pantry.symbol(for: item.category)).font(.caption.weight(.semibold))
            Text(item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)").font(theme.font(.subheadline))
            if urgent {
                Text(item.useWithinDays <= 0 ? T("days.today") : item.useWithinDays == 1 ? T("days.one") : T("days.n", item.useWithinDays))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.orange)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background((urgent ? Color.orange : theme.accent).opacity(0.13), in: Capsule())
        .accessibilityElement(children: .combine)
    }
}
