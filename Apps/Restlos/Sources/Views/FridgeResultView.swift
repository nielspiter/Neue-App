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
    /// Schließen; optional zu einem Tab wechseln.
    let onDone: (String?) -> Void

    @State private var saved: [String: SavedRecipe] = [:]
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isFoodScene {
                    content
                } else {
                    EmptyStateView(systemImage: "questionmark.circle", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("common.close"), action: { onDone(nil) })
                }
            }
            .background(Color.screenBackground)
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
                        Text(item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)")
                            .font(.subheadline)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(theme.accent.opacity(0.12), in: Capsule())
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
                if isDemo { InfoPill(T("result.demo"), systemImage: "theatermasks.fill", tint: .orange) }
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

/// Einfaches Fließ-Layout für Zutaten-Chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
