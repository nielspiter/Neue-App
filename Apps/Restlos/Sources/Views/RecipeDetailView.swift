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
    /// Nach dem Kochen aus dem Vorrat abgebucht (sichtbar, mit „Rückgängig“).
    @State private var usedNow: [PantryItem] = []
    /// Timer ohne Mitteilungs-Erlaubnis: Hinweis statt stiller Erwartung.
    @State private var timerNote: String?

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
        .background(Kitchen.background.ignoresSafeArea())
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
            // J11: Mit den heutigen Angaben neu geprüft (Ernährung oder Allergien können sich seit dem Speichern geändert haben).
            ForEach(warnings(idea), id: \.self) { warning in
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !usedNow.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label(T("recipe.usedNow", NameList.joined(usedNow.map(\.name), limit: 4)), systemImage: "checkmark.circle")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Kitchen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    // Einzeln zurücklegen: Falsch Abgebuchtes kommt zurück, der Rest bleibt verbraucht.
                    ForEach(usedNow) { item in
                        Button {
                            undoUsed(item)
                        } label: {
                            Label(T("recipe.usedNow.back", item.name), systemImage: "arrow.uturn.backward")
                        }
                        .font(.subheadline.weight(.semibold))
                    }
                }
            }
            if let timerNote {
                Label(timerNote, systemImage: "bell.slash")
                    .font(.caption)
                    .foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if cooking && saved.cookedAt == nil {
                Label(T("recipe.screenOn"), systemImage: "sun.max.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    /// Hinweise aus `RecipeSafety.warnings` mit den aktuellen Antworten aus dem Fragebogen, in der Sprache des Rezepts
    /// (Lauf 5, L9: nicht der heutigen iPhone-Sprache).
    private func warnings(_ idea: RecipeIdea) -> [String] {
        let profile = RecipeSafety.profile()
        return RecipeSafety.warnings(for: idea, diet: profile.diet, allergies: profile.allergies, language: saved.recipeLanguage)
    }

    private func ingredients(_ idea: RecipeIdea) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("recipe.youHave")).font(theme.font(.headline, weight: .bold))
                ForEach(idea.uses, id: \.self) { Label($0, systemImage: "checkmark.circle.fill").foregroundStyle(theme.accent) }
                // Nichts stillschweigend voraussetzen (Soll F2).
                Text(T("recipe.basics")).font(.caption).foregroundStyle(.secondary)
                if !idea.missing.isEmpty {
                    let toBuy = Staples.toBuy(idea.missing, staples: Staples.load())
                    Text(T("recipe.toBuy")).font(theme.font(.headline, weight: .bold)).padding(.top, 6)
                    ForEach(idea.missing, id: \.self) { name in
                        if toBuy.contains(name) {
                            Label(name, systemImage: "cart").foregroundStyle(Kitchen.today)
                        } else {
                            // Grundvorrat („Das habe ich immer da“): kommt nicht auf die Liste.
                            Label(T("recipe.staple", name), systemImage: "checkmark.circle").foregroundStyle(Color.readableSecondary)
                        }
                    }
                    if !toBuy.isEmpty {
                        Button(action: { addMissing(toBuy, recipe: idea.title) }) {
                            Label(addedToList ? T("recipe.onList") : T("recipe.addToList"),
                                  systemImage: addedToList ? "checkmark" : "cart.badge.plus")
                        }
                        .buttonStyle(.secondary)
                        .disabled(addedToList)
                        .padding(.top, 4)
                    }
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
            let allowed = await Reminders.requestPermission()
            // Ohne Erlaubnis kein stilles Nichtstun: sagen, dass der Timer nur bei offener App klingelt.
            timerNote = TimerNote.text(notificationsAllowed: allowed)
            if allowed {
                await Reminders.scheduleOnce(id: "restlos.timer", at: end, title: saved.title, body: T("recipe.timer.notify", minutes))
            }
        }
    }

    private func stopTimer() {
        Reminders.cancel(["restlos.timer"])
        withAnimation { timerEnd = nil }
    }

    /// Nur, was wirklich fehlt: Der Grundvorrat ist schon herausgefiltert (`Staples.toBuy`).
    private func addMissing(_ names: [String], recipe: String) {
        let existing = Set(((try? context.fetch(FetchDescriptor<ShoppingItem>())) ?? []).filter { !$0.done }.map { Pantry.normalized($0.name) })
        for name in names where !existing.contains(Pantry.normalized(name)) {
            context.insert(ShoppingItem(name: name, fromRecipe: recipe))
        }
        try? context.save()
        Haptics.success()
        withAnimation { addedToList = true }
    }

    /// Nach dem Kochen: passende Dinge im Vorrat als verbraucht markieren (nur ganze Wörter, `Pantry.usedBy`).
    private func markPantryUsed(_ idea: RecipeIdea) -> [PantryItem] {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let used = Pantry.usedBy(idea, in: open)
        for item in used { item.usedAt = .now }
        return used
    }

    /// Falsch abgebucht? Dieses eine Ding zurück in den Kühlschrank (`Pantry.putBack`, getestet).
    private func undoUsed(_ item: PantryItem) {
        let rest = Pantry.putBack(item, from: usedNow)
        try? context.save()
        withAnimation { usedNow = rest }
        Task { await PantryReminder.refresh(context: context) }
    }

    private func advance(isLast: Bool) {
        Haptics.success()
        if let end = timerEnd, end <= .now { stopTimer() }
        if isLast {
            saved.cookedAt = .now
            if let idea = saved.idea { usedNow = markPantryUsed(idea) }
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

/// Alle gespeicherten Rezepte (Design D3): große Karten, oben das Rezept, das am meisten bald Fälliges verbraucht.
struct SavedRecipesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    let onScan: () -> Void

    private var urgent: [String] { Pantry.urgentNames(pantry) }

    private func rescues(_ recipe: SavedRecipe) -> Int {
        recipe.idea.map { Pantry.rescueCount($0, urgent: urgent) } ?? 0
    }

    /// Offene zuerst (meiste Rettung oben, dann neueste), danach die gekochten.
    private var ordered: [SavedRecipe] {
        let open = recipes.filter { $0.cookedAt == nil }.sorted { a, b in
            let ra = rescues(a), rb = rescues(b)
            return ra != rb ? ra > rb : a.savedAt > b.savedAt
        }
        return open + recipes.filter { $0.cookedAt != nil }
    }

    var body: some View {
        NavigationStack {
            Group {
                if recipes.isEmpty {
                    EmptyStateView(systemImage: "book", title: T("saved.empty.title"), message: T("saved.empty.body"),
                                   actionTitle: T("scan.title"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    // D7: Karten in voller Breite (20 pt Rand), ohne Pfeil der Liste; Löschen über langes Drücken.
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            SampleDataNote()
                            let profile = RecipeSafety.profile()
                            ForEach(ordered) { recipe in
                                NavigationLink { RecipeDetailView(saved: recipe) } label: {
                                    RecipeCard(recipe: recipe, rescues: rescues(recipe),
                                               warning: warning(recipe, diet: profile.diet, allergies: profile.allergies))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) { delete(recipe) } label: {
                                        Label(T("saved.delete"), systemImage: "trash")
                                    }
                                }
                                .accessibilityAction(named: T("saved.delete")) { delete(recipe) }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                    }
                }
            }
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.recipes"))
        }
    }

    /// J11: Passt ein gespeichertes Rezept nicht mehr zu Ernährung oder Allergien, steht es auf der Karte.
    private func warning(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        recipe.warnings(diet: diet, allergies: allergies).first
    }

    private func delete(_ recipe: SavedRecipe) {
        withAnimation(.easeInOut(duration: 0.25)) {
            context.delete(recipe)
            try? context.save()
        }
    }
}
