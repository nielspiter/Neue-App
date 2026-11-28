import SwiftUI
import SwiftData
import PhotoCore

/// Fortschritt: gerettete Zutaten, Wochen-Fahrplan, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SavedRecipe.savedAt) private var recipes: [SavedRecipe]
    @Query private var pantry: [PantryItem]
    let onScan: () -> Void

    private var balance: Pantry.Balance { Pantry.balance(pantry) }

    private var cooked: [SavedRecipe] { recipes.filter { $0.cookedAt != nil } }
    private var rescued: Int { cooked.reduce(0) { $0 + ($1.idea?.uses.count ?? 0) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card(padding: 20) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("progress.rescued")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                            CountUp(Double(rescued), font: .system(size: 56, weight: .heavy, design: theme.fontDesign))
                                .foregroundStyle(theme.gradient)
                            Text(T("progress.rescued.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                    if balance.usedCount + balance.wastedCount > 0 { balanceCard }
                    HStack(spacing: 10) {
                        StatTile(value: "\(cooked.count)", label: T("progress.cooked"), systemImage: "frying.pan.fill")
                        StatTile(value: "\(Achievements.cookedThisWeek(recipes))/\(Achievements.weeklyGoal)", label: T("progress.week"), systemImage: "calendar")
                        StatTile(value: "\(Streaks.compute(dates: cooked.compactMap(\.cookedAt)).best)", label: T("progress.streak"), systemImage: "flame.fill")
                    }
                    SectionHeader(T("progress.weekPlan"))
                    RoadmapView(steps: weekSteps)
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
        }
    }

    /// Ehrliche Bilanz aus dem Vorrat: verbraucht gegen weggeworfen.
    private var balanceCard: some View {
        Card(padding: 20) {
            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(progress: balance.rescueRate, lineWidth: 11)
                    Text("\(Int((balance.rescueRate * 100).rounded())) %")
                        .font(theme.font(.headline, weight: .bold))
                        .monospacedDigit()
                }
                .frame(width: 84, height: 84)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("progress.balance")).font(theme.font(.headline, weight: .bold))
                    Text(T("progress.balance.used", balance.usedCount)).font(theme.font(.subheadline))
                    Text(T("progress.balance.wasted", balance.wastedCount)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if Pantry.valueUsedThisWeek(pantry) > 0 {
                        Text(T("home.week.saved", LocalMoney.local(Pantry.valueUsedThisWeek(pantry))))
                            .font(theme.font(.footnote, weight: .semibold))
                    }
                    if balance.usedValue > 0 {
                        Text(T("progress.balance.value", LocalMoney.local(balance.usedValue)))
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(theme.accent)
                    }
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var weekSteps: [RoadmapStep] {
        let done = Achievements.cookedThisWeek(recipes)
        let goal = Achievements.weeklyGoal
        return (0..<goal).map { index in
            let state: RoadmapStep.Status = index < done ? .done : index == done ? .current : .upcoming
            return RoadmapStep(
                id: "w\(index)",
                title: T("progress.dish", index + 1),
                detail: state == .done ? T("progress.dish.done") : state == .current ? T("progress.dish.current") : T("progress.dish.later"),
                state: state,
                actionTitle: state == .current ? T("scan.title") : nil,
                action: state == .current ? onScan : nil
            )
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("restlos.reminder") private var reminder = false
    @AppStorage(Staples.key) private var staples = ""
    @Query private var pantryItems: [PantryItem]
    @Query private var savedRecipes: [SavedRecipe]

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ShareLink(item: KitchenExport.make(pantry: pantryItems, recipes: savedRecipes), preview: SharePreview("Restlos.csv")) {
                        Label(T("export.button"), systemImage: "square.and.arrow.up")
                    }
                    .disabled(pantryItems.isEmpty && savedRecipes.isEmpty)
                } footer: {
                    Text(T("export.footer"))
                }
                Section {
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            Task {
                                Reminders.cancel(["restlos.evening"])
                                if on {
                                    if await Reminders.requestPermission() {
                                        await Reminders.scheduleDaily(id: "restlos.evening", hour: 17, minute: 30, title: "Restlos", body: T("rem.evening"))
                                    } else {
                                        reminder = false
                                    }
                                }
                                await PantryReminder.refresh(context: context)
                            }
                        }
                } header: {
                    Text(T("profile.kitchen"))
                }
                Section {
                    TextField(T("staples.placeholder"), text: $staples, axis: .vertical)
                        .lineLimit(2...5)
                    if Staples.parse(staples).isEmpty {
                        Button(T("staples.suggest")) { staples = T("staples.defaults") }
                    }
                } header: {
                    Text(T("staples.title"))
                } footer: {
                    Text(T("staples.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: SavedRecipe.self)
        try? context.delete(model: PantryItem.self)
        try? context.delete(model: ShoppingItem.self)
        try? context.save()
        badges.reset()
        reminder = false
        Reminders.cancel(["restlos.evening", PantryReminder.id, "restlos.timer"])
    }
}

/// Nach dem Fragebogen: dein Küchenprofil.
struct KitchenProfileView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(theme.gradient)
                    .scaleEffect(appeared ? 1 : 0.4)
                    .padding(.top, 32)
                Text(T("profile.ready.title")).font(theme.font(.largeTitle, weight: .bold))
                Text(T("profile.ready.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        row("fork.knife", T("profile.row.diet"), dietText)
                        row("person.2.fill", T("profile.row.servings"), answers["servings"] ?? "2")
                        row("clock.fill", T("profile.row.time"), T("recipe.minutes", answers.int("time") ?? 30))
                        row("exclamationmark.shield.fill", T("profile.row.allergies"), allergiesText)
                        row("target", T("profile.row.goal"), T("profile.row.goalValue", answers.int("goal") ?? 3))
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                Text(T("profile.ready.fact")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 22)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("profile.ready.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
            Haptics.success()
        }
    }

    private var dietText: String {
        switch answers["diet"] {
        case "vegetarian": return T("q.diet.vegetarian")
        case "vegan": return T("q.diet.vegan")
        default: return T("q.diet.all")
        }
    }

    private var allergiesText: String {
        let list = answers.list("allergies").filter { $0 != "none" }
        return list.isEmpty ? T("q.allergies.none") : list.map { T("q.allergies.\($0)") }.joined(separator: ", ")
    }

    private func row(_ icon: String, _ title: String, _ value: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(theme.accent).frame(width: 26)
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
        }
        .font(theme.font(.subheadline))
    }
}
