import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wochenziel, nächster Schritt, zuletzt gefundene Rezepte.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    let onScan: () -> Void
    var onOpenPantry: () -> Void = {}
    var onOpenProfile: () -> Void = {}

    private var urgent: [PantryItem] { pantry.filter { $0.daysLeft() <= 2 } }
    @Query private var allPantry: [PantryItem]
    private var weekValue: Double { Pantry.valueUsedThisWeek(allPantry) }

    private var cookedWeek: Int { Achievements.cookedThisWeek(recipes) }
    private var goal: Int { Achievements.weeklyGoal }
    private var openRecipe: SavedRecipe? { recipes.first { $0.cookedAt == nil } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    weekCard
                    if !urgent.isEmpty { useFirstCard }
                    nextStep
                    if !recipes.isEmpty {
                        SectionHeader(T("home.recent"))
                        ForEach(recipes.prefix(3)) { recipe in
                            NavigationLink { RecipeDetailView(saved: recipe) } label: { SavedRow(recipe: recipe) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(greeting)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onOpenProfile) {
                        Image(systemName: "person.crop.circle").font(.title3)
                    }
                    .accessibilityLabel(T("tab.profile"))
                }
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour < 11 ? T("home.morning") : hour < 17 ? T("home.day") : T("home.evening")
    }

    private var weekCard: some View {
        Card(padding: 20) {
            HStack(spacing: 20) {
                ZStack {
                    ProgressRing(progress: Double(cookedWeek) / Double(max(goal, 1)), lineWidth: 12)
                    Text("\(cookedWeek)/\(goal)").font(theme.font(.title3, weight: .bold)).monospacedDigit()
                }
                .frame(width: 92, height: 92)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("home.week")).font(theme.font(.headline, weight: .bold))
                    Text(cookedWeek >= goal ? T("home.week.done") : T("home.week.left", goal - cookedWeek))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                    if weekValue > 0 {
                        Text(T("home.week.saved", LocalMoney.local(weekValue)))
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(theme.accent)
                    }
                    if !core.purchases.hasAccess {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                    }
                }
            }
        }
    }

    private var useFirstCard: some View {
        Button(action: onOpenPantry) {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(T("home.useFirst"), systemImage: "clock.badge.exclamationmark.fill")
                            .font(theme.font(.headline, weight: .bold))
                            .foregroundStyle(.orange)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    ForEach(urgent.prefix(3)) { item in
                        HStack {
                            Text(item.name).font(theme.font(.body))
                            Spacer()
                            DaysLeftPill(daysLeft: item.daysLeft())
                        }
                    }
                    if urgent.count > 3 {
                        Text(T("home.useFirst.more", urgent.count - 3)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.useFirst.hint"))
    }

    @ViewBuilder
    private var nextStep: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                if let openRecipe {
                    Text(T("next.cook", openRecipe.title)).font(theme.font(.headline, weight: .bold))
                    Text(T("next.cook.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    NavigationLink { RecipeDetailView(saved: openRecipe) } label: {
                        Label(T("next.cook.button"), systemImage: "frying.pan.fill")
                    }
                    .buttonStyle(.primary)
                } else {
                    Text(T("next.scan.title")).font(theme.font(.headline, weight: .bold))
                    Text(T("next.scan.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(action: onScan) { Label(T("scan.title"), systemImage: "camera.fill") }
                        .buttonStyle(.primary)
                }
            }
        }
    }
}

struct SavedRow: View {
    @Environment(\.theme) private var theme
    let recipe: SavedRecipe

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                Group {
                    if let data = recipe.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack { theme.accent.opacity(0.12); Image(systemName: "fork.knife").foregroundStyle(theme.accent) }
                    }
                }
                .frame(width: 54, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                    if let idea = recipe.idea {
                        Text(T("recipe.meta", idea.minutes, idea.uses.count)).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if recipe.cookedAt != nil {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent).font(.title3)
                }
            }
        }
    }
}
