import SwiftUI
import SwiftData
import PhotoCore

/// Rezept Schritt für Schritt, als Fahrplan. Am Ende: "Gekocht!" mit Feier.
struct RecipeDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var saved: SavedRecipe

    @State private var currentStep = 0
    @State private var cooking = false
    @State private var celebrate = false

    var body: some View {
        ZStack {
            if let idea = saved.idea {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header(idea)
                        if cooking || saved.cookedAt != nil {
                            RoadmapView(steps: roadmap(idea))
                        } else {
                            ingredients(idea)
                            stepsPreview(idea)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                .safeAreaInset(edge: .bottom) { bottomBar(idea) }
            }
            if celebrate { ConfettiView() }
        }
        .background(Color.screenBackground)
        .navigationTitle(saved.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func header(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(idea.title).font(theme.font(.title, weight: .bold))
            HStack(spacing: 8) {
                InfoPill(T("recipe.minutes", idea.minutes), systemImage: "clock", tint: theme.accent)
                InfoPill(T("recipe.servings", idea.servings), systemImage: "person.2", tint: .secondary)
                InfoPill("\(idea.kcalPerServing) kcal", systemImage: "flame", tint: .secondary)
            }
            if saved.cookedAt != nil {
                InfoPill(T("recipe.cooked"), systemImage: "checkmark.seal.fill", tint: theme.accent)
            }
        }
        .padding(.top, 8)
    }

    private func ingredients(_ idea: RecipeIdea) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("recipe.youHave")).font(theme.font(.headline, weight: .bold))
                ForEach(idea.uses, id: \.self) { Label($0, systemImage: "checkmark.circle.fill").foregroundStyle(theme.accent) }
                if !idea.missing.isEmpty {
                    Text(T("recipe.toBuy")).font(theme.font(.headline, weight: .bold)).padding(.top, 6)
                    ForEach(idea.missing, id: \.self) { Label($0, systemImage: "cart").foregroundStyle(.orange) }
                }
            }
            .font(theme.font(.body))
        }
    }

    private func stepsPreview(_ idea: RecipeIdea) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("recipe.steps", idea.steps.count)).font(theme.font(.headline, weight: .bold))
                ForEach(Array(idea.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)").font(.subheadline.weight(.bold)).foregroundStyle(theme.accent).frame(width: 20)
                        Text(step).font(theme.font(.body))
                    }
                }
            }
        }
    }

    private func roadmap(_ idea: RecipeIdea) -> [RoadmapStep] {
        let done = saved.cookedAt != nil
        return idea.steps.enumerated().map { index, step in
            let state: RoadmapStep.Status = done || index < currentStep ? .done : index == currentStep ? .current : .upcoming
            let isLast = index == idea.steps.count - 1
            return RoadmapStep(
                id: "s\(index)",
                title: T("recipe.stepTitle", index + 1),
                detail: step,
                state: state,
                actionTitle: state == .current ? (isLast ? T("recipe.finish") : T("recipe.next")) : nil,
                action: state == .current ? { advance(isLast: isLast) } : nil
            )
        }
    }

    @ViewBuilder
    private func bottomBar(_ idea: RecipeIdea) -> some View {
        if !cooking && saved.cookedAt == nil {
            Button {
                Haptics.tap()
                withAnimation(.spring) { cooking = true }
            } label: {
                Label(T("recipe.start"), systemImage: "frying.pan.fill")
            }
            .buttonStyle(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private func advance(isLast: Bool) {
        Haptics.success()
        if isLast {
            saved.cookedAt = .now
            try? context.save()
            celebrate = true
            Achievements.evaluate(context: context, badges: badges)
        } else {
            withAnimation(.spring) { currentStep += 1 }
        }
    }
}

/// Alle gespeicherten Rezepte.
struct SavedRecipesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if recipes.isEmpty {
                    EmptyStateView(systemImage: "book.fill", title: T("saved.empty.title"), message: T("saved.empty.body"),
                                   actionTitle: T("scan.title"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(recipes) { recipe in
                            NavigationLink { RecipeDetailView(saved: recipe) } label: {
                                SavedRow(recipe: recipe)
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { offsets in offsets.forEach { context.delete(recipes[$0]) } }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color.screenBackground)
            .navigationTitle(T("tab.recipes"))
        }
    }
}
