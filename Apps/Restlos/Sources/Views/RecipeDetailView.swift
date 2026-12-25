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
    @State private var timerEnd: Date?
    @State private var addedToList = false
    @State private var rescuedNow: Int?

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
        .safeAreaInset(edge: .top) { timerBanner }
        .screenBackground()
        .onChange(of: cooking) { _, on in UIApplication.shared.isIdleTimerDisabled = on }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .navigationTitle(saved.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func header(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(idea.title).font(theme.font(.title, weight: .bold))
            HStack(spacing: 8) {
                InfoPill(T("recipe.minutes", idea.minutes), systemImage: "clock", tint: theme.accent)
                InfoPill(T("recipe.servings", idea.servings), systemImage: "person.2", tint: .secondary)
                InfoPill(idea.kcalText, systemImage: "flame", tint: .secondary)
            }
            if saved.cookedAt != nil {
                InfoPill(T("recipe.cooked"), systemImage: "checkmark.seal.fill", tint: theme.accent)
            }
            if let rescuedNow, rescuedNow > 0 {
                Label(T("recipe.rescuedNow", rescuedNow), systemImage: "leaf.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
            }
            if cooking && saved.cookedAt == nil {
                Label(T("recipe.screenOn"), systemImage: "sun.max.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    private func ingredients(_ idea: RecipeIdea) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("recipe.youHave")).font(theme.font(.headline, weight: .bold))
                ForEach(idea.uses, id: \.self) { Label($0, systemImage: "checkmark.circle.fill").foregroundStyle(theme.accent) }
                // Nichts stillschweigend voraussetzen (Soll F2).
                Text(T("recipe.basics")).font(.caption).foregroundStyle(.secondary)
                if !idea.missing.isEmpty {
                    Text(T("recipe.toBuy")).font(theme.font(.headline, weight: .bold)).padding(.top, 6)
                    ForEach(idea.missing, id: \.self) { Label($0, systemImage: "cart").foregroundStyle(.orange) }
                    Button(action: { addMissing(idea) }) {
                        Label(addedToList ? T("recipe.onList") : T("recipe.addToList"),
                              systemImage: addedToList ? "checkmark" : "cart.badge.plus")
                    }
                    .buttonStyle(.secondary)
                    .disabled(addedToList)
                    .padding(.top, 4)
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
            let minutes = state == .current ? Pantry.timerMinutes(in: step) : nil
            return RoadmapStep(
                id: "s\(index)",
                title: T("recipe.stepTitle", index + 1),
                detail: step,
                state: state,
                actionTitle: state == .current ? (isLast ? T("recipe.finish") : T("recipe.next")) : nil,
                action: state == .current ? { advance(isLast: isLast) } : nil,
                secondaryTitle: minutes.map { T("recipe.timer", $0) },
                secondaryAction: minutes.map { m in { startTimer(minutes: m) } }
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

    @ViewBuilder
    private var timerBanner: some View {
        if let timerEnd {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let left = max(0, Int(timerEnd.timeIntervalSince(timeline.date)))
                HStack(spacing: 12) {
                    Image(systemName: left == 0 ? "bell.fill" : "timer")
                        .font(.title3)
                        .foregroundStyle(left == 0 ? .orange : theme.accent)
                    Text(left == 0 ? T("recipe.timer.done") : String(format: "%d:%02d", left / 60, left % 60))
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .monospacedDigit()
                    Spacer()
                    Button(T("recipe.timer.stop")) { stopTimer() }
                        .font(.subheadline.weight(.semibold))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: Capsule())
                .padding(.horizontal, 20)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func startTimer(minutes: Int) {
        Haptics.tap()
        let end = Date.now.addingTimeInterval(Double(minutes) * 60)
        withAnimation(.spring) { timerEnd = end }
        Task {
            if await Reminders.requestPermission() {
                await Reminders.scheduleOnce(id: "restlos.timer", at: end, title: saved.title, body: T("recipe.timer.notify", minutes))
            }
        }
    }

    private func stopTimer() {
        Reminders.cancel(["restlos.timer"])
        withAnimation { timerEnd = nil }
    }

    private func addMissing(_ idea: RecipeIdea) {
        let existing = Set(((try? context.fetch(FetchDescriptor<ShoppingItem>())) ?? []).filter { !$0.done }.map { Pantry.normalized($0.name) })
        for name in idea.missing where !existing.contains(Pantry.normalized(name)) {
            context.insert(ShoppingItem(name: name, fromRecipe: idea.title))
        }
        try? context.save()
        Haptics.success()
        withAnimation { addedToList = true }
    }

    /// Nach dem Kochen: passende Dinge im Vorrat als verbraucht markieren.
    private func markPantryUsed(_ idea: RecipeIdea) -> Int {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        var count = 0
        for item in open where idea.uses.contains(where: { Pantry.matches($0, item.name) }) {
            item.usedAt = .now
            count += 1
        }
        return count
    }

    private func advance(isLast: Bool) {
        Haptics.success()
        if let end = timerEnd, end <= .now { stopTimer() }
        if isLast {
            saved.cookedAt = .now
            if let idea = saved.idea { rescuedNow = markPantryUsed(idea) }
            try? context.save()
            stopTimer()
            celebrate = true
            cooking = false
            Achievements.evaluate(context: context, badges: badges)
            Task { await PantryReminder.refresh(context: context) }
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
            .screenBackground()
            .navigationTitle(T("tab.recipes"))
        }
    }
}
