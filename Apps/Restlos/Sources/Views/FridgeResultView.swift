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
                    ForEach(analysis.ingredients, id: \.self) { item in
                        Chip(item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)")
                    }
                }

                SectionHeader(T("result.recipes"))
                ForEach(Array(analysis.recipes.enumerated()), id: \.element.id) { index, idea in
                    NavigationLink {
                        RecipeDetailView(saved: savedRecipe(for: idea))
                    } label: {
                        IdeaCard(idea: idea, isSaved: saved[idea.title] != nil)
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
