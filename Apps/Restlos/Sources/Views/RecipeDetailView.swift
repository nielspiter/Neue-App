import SwiftUI
import SwiftData
import PhotoCore

/// Rezept Schritt für Schritt, als Fahrplan. Am Ende: "Gekocht!" mit Feier.
/// Lauf 5 „Küchentisch“: oben das gezeichnete Gericht auf warmem Verlauf, darüber ein cremiges Blatt mit Titel (New York),
/// Zeit, Portionen und kcal, grüner Kasten „Rettet …“, Zutaten als Zeilen mit Bild (rot nur „heute verbrauchen“, blau nur
/// „fehlt noch“ mit „+ Einkaufsliste“), Schritte, unten „Jetzt kochen“.
struct RecipeDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var saved: SavedRecipe
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    @Query(sort: \ShoppingItem.addedAt) private var shopping: [ShoppingItem]

    @State private var currentStep = 0
    @State private var cooking = false
    @State private var celebrate = false
    @State private var timerEnd: Date?
    /// Nach dem Kochen aus dem Vorrat abgebucht (sichtbar, mit „Rückgängig“).
    @State private var usedNow: [PantryItem] = []
    /// Timer ohne Mitteilungs-Erlaubnis: Hinweis statt stiller Erwartung.
    @State private var timerNote: String?

    /// Lauf 18 (V2): 244 statt 300 pt, nachgemessen im Bild „4-rezept“ (Lauf 17, ≈ 1 px je pt): Dock-Linie y = 781,
    /// Schritt-Karte ab ≈ 719, Schritt 1 (zwei Zeilen) endete bei ≈ 817 und stand halb hinter dem Knopf. Mit 56 pt
    /// weniger Bild beginnt die Karte bei ≈ 663: „5 Schritte“ und Schritt 1 enden bei ≈ 761 (20 pt über der Linie),
    /// Schritt 2 beginnt bei ≈ 786 ganz unter dem Dock. Getestet (`testLauf18DesignRecipeStepsEndWhole`).
    static let heroHeight: CGFloat = RecipeFold.heroHeight
    /// Lauf 18 (V2): Gericht 220 statt 236 pt breit, damit es im flacheren Bild ganz über dem Blatt steht.
    static let heroArtWidth: CGFloat = 220
    static let sheetRadius: CGFloat = 28

    var body: some View {
        ZStack {
            if let idea = saved.idea {
                ScrollView {
                    VStack(spacing: 0) {
                        hero(idea)
                        VStack(alignment: .leading, spacing: 16) {
                            header(idea)
                            if cooking || saved.cookedAt != nil {
                                RoadmapView(steps: roadmap(idea))
                            } else {
                                ingredients(idea)
                                stepsPreview(idea)
                            }
                        }
                        .padding(.horizontal, Kitchen.edge)
                        .padding(.top, 24)
                        // Lauf 7 (E7), Lauf 8 (G8): Inhalt endet mindestens Knopfhöhe + 24 über „Jetzt kochen“. Lauf 12 (M5):
                        // Knopf und Verlauf rücken das Scroll-Ende schon per `safeAreaInset` (unten am ScrollView) hoch;
                        // `buttonClearance` kam doppelt dazu. Jetzt nur die Luft: Kante (40) + `endPadding` über dem Knopf.
                        .padding(.bottom, Kitchen.endPadding)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Kitchen.background,
                                    in: UnevenRoundedRectangle(topLeadingRadius: Self.sheetRadius, topTrailingRadius: Self.sheetRadius,
                                                               style: .continuous))
                        .padding(.top, -Self.sheetRadius)
                    }
                }
                .ignoresSafeArea(.container, edges: .top)
                .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar(idea) }
            }
            if celebrate { ConfettiView() }
        }
        .safeAreaInset(edge: .top) { timerBanner }
        .background(Kitchen.background.ignoresSafeArea())
        .onChange(of: cooking) { _, on in UIApplication.shared.isIdleTimerDisabled = on }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        // Lauf 8 (E6-Rest): Geöffnet = gemerkt; nur solche Rezepte liefern Einkaufs-Vorschläge. Beispiel-Rezepte liegen nicht
        // im Speicher (`modelContext` leer) und bleiben unberührt.
        .onAppear {
            guard saved.openedAt == nil, saved.modelContext != nil else { return }
            saved.openedAt = .now
            try? context.save()
        }
        .navigationTitle(saved.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        // Lauf 7 (E7): Auf der Unterseite keine Menüleiste unter „Jetzt kochen“ (vorher drei Ebenen übereinander).
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            // Der Titel steht groß auf dem Blatt; oben über dem Bild bleibt nur der Zurück-Knopf.
            ToolbarItem(placement: .principal) { Text("").accessibilityHidden(true) }
        }
        .tint(Kitchen.ink)
    }

    /// Warmer Verlauf (hell Pfirsich, dunkel Braun) mit dem gezeichneten Gericht 236 pt.
    private func hero(_ idea: RecipeIdea) -> some View {
        ZStack {
            RadialGradient(colors: [Kitchen.dynamic(0xFBE3C2, 0x4A3826), Kitchen.dynamic(0xF3D3A8, 0x3A2C1E),
                                    Kitchen.dynamic(0xECC694, 0x2E2318)],
                           center: UnitPoint(x: 0.5, y: 0.58), startRadius: 0, endRadius: 280)
            Image(DishArt.match(idea.title).assetName)
                .resizable()
                .scaledToFit()
                .frame(width: Self.heroArtWidth)
                .padding(.top, 50)
                .accessibilityHidden(true)
        }
        .frame(height: Self.heroHeight)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private func header(_ idea: RecipeIdea) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(idea.title)
                .font(Kitchen.serifTitle)
                .foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 16) {
                Label(T("recipe.minutes", idea.minutes), systemImage: "clock")
                Label(T("recipe.servings", idea.servings), systemImage: "person.2")
                Label(idea.kcalText, systemImage: ProgressLayout.kcalSymbol)
            }
            .font(.footnote)
            .foregroundStyle(Kitchen.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            if saved.cookedAt != nil {
                KitchenPill(text: T("recipe.cooked"), systemImage: "checkmark", kind: .neutral)
            }
            // J11: Mit den heutigen Angaben neu geprüft (Ernährung oder Allergien können sich seit dem Speichern geändert haben).
            ForEach(warnings(idea), id: \.self) { warning in
                KitchenNotice(text: warning)
            }
            let rescued: [String] = rescuedNames(idea)
            if !rescued.isEmpty && saved.cookedAt == nil {
                Label(T("recipe.rescuesNames", NameList.joined(rescued)), systemImage: KitchenSymbols.saved)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.savedText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Kitchen.savedFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            if !usedNow.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label(T("recipe.usedNow", NameList.joined(usedNow.map(\.name), limit: 4)), systemImage: "checkmark.circle")
                        .font(.subheadline.weight(.semibold))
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
                        .foregroundStyle(Kitchen.ink)
                    }
                }
            }
            if let timerNote {
                Label(timerNote, systemImage: "bell.slash")
                    .font(.caption)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if cooking && saved.cookedAt == nil {
                Label(T("recipe.screenOn"), systemImage: "sun.max")
                    .font(.caption)
                    .foregroundStyle(Kitchen.secondary)
            }
        }
    }

    /// Hinweise aus `RecipeSafety.warnings` mit den aktuellen Antworten aus dem Fragebogen, in der Sprache des Rezepts
    /// (Lauf 5, L9: nicht der heutigen iPhone-Sprache).
    private func warnings(_ idea: RecipeIdea) -> [String] {
        let profile = RecipeSafety.profile()
        return RecipeSafety.warnings(for: idea, diet: profile.diet, allergies: profile.allergies, language: saved.recipeLanguage)
    }

    /// Was dieses Rezept von dem verbraucht, was im Kühlschrank bald weg muss (wie `Pantry.rescueCount`).
    private func rescuedNames(_ idea: RecipeIdea) -> [String] {
        let urgent: [String] = Pantry.urgentNames(pantry)
        return idea.uses.filter { use in urgent.contains { Pantry.usesItem(use, $0, language: saved.recipeLanguage) } }
    }

    /// Lauf 6 (Q8): Abgleich in der Sprache des Rezepts, wie die Warnungen. Lauf 16 (F1): zuerst das früheste noch nicht
    /// abgelaufene Ding (`RecipeUseNote.item`), Abgelaufenes nur, wenn es nichts anderes gibt.
    private func pantryItem(for use: String) -> PantryItem? {
        RecipeUseNote.item(for: use, in: pantry, language: saved.recipeLanguage)
    }

    private func isOnList(_ name: String) -> Bool {
        let key = Pantry.normalized(name)
        return shopping.contains { !$0.done && Pantry.normalized($0.name) == key }
    }

    private func ingredients(_ idea: RecipeIdea) -> some View {
        // Lauf 16 (F7): dieselbe Rechnung wie auf der Karte (`RecipeNeeds`, Grundvorrat abgezogen).
        let needs: RecipeNeeds.Count = RecipeNeeds.count(idea, staples: Staples.load(), language: saved.recipeLanguage)
        let toBuy: [String] = needs.toBuy
        let have: Int = needs.have
        let total: Int = needs.total
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("recipe.ingredients"))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                // Lauf 15 (P15): eine Angabe, wie auf der Karte: „Alles da“ statt „4 von 4 Zutaten da“ (`RecipeHave`).
                // Lauf 16 (F7): ohne Zutaten kein „Alles da“ über einer leeren Liste.
                if total > 0 {
                    Text(RecipeHave.text(have: have, total: total)).font(.footnote).foregroundStyle(Kitchen.secondary)
                }
            }
            .padding(.bottom, 4)
            // Lauf 19 (X6): gerettete Zutaten zuerst, in derselben Reihenfolge wie auf den Karten (`RescueOrder`).
            let uses: [String] = RescueOrder.uses(idea.uses, urgent: Pantry.urgentNames(pantry), language: saved.recipeLanguage)
            ForEach(Array(uses.enumerated()), id: \.offset) { index, use in
                if index > 0 { separator }
                useRow(use)
            }
            ForEach(Array(idea.missing.enumerated()), id: \.offset) { index, name in
                if index + idea.uses.count > 0 { separator }
                if toBuy.contains(name) {
                    missingRow(name, recipe: idea.title)
                } else {
                    stapleRow(name)
                }
            }
            if toBuy.count > 1 && !toBuy.allSatisfy({ isOnList($0) }) {
                Button { addMissing(toBuy, recipe: idea.title) } label: {
                    Label(T("recipe.addToList"), systemImage: "cart.badge.plus")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.missing)
                .padding(.top, 10)
            }
            // Nichts stillschweigend voraussetzen (Soll F2).
            Text(T("recipe.basics")).font(.caption).foregroundStyle(Kitchen.secondary).padding(.top, 10)
        }
    }

    private var separator: some View {
        Rectangle().fill(Kitchen.line).frame(height: 1)
    }

    private func picture(_ name: String, ground: Color) -> some View {
        FoodPicture(name: name, category: Pantry.guessCategory(name, language: saved.recipeLanguage), size: 30)
            .frame(width: 38, height: 38)
            .background(ground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// Zutat, die da ist: rot „heute verbrauchen“ nur bei Fälligem von heute, sonst grau „noch 2 Tage“; Menge rechts.
    /// Lauf 16 (F1): Abgelaufenes rot „drüber“ wie im Kühlschrank, nie „heute verbrauchen“ (`RecipeUseNote`).
    private func useRow(_ use: String) -> some View {
        let item: PantryItem? = pantryItem(for: use)
        let days: Int? = item.map { $0.daysLeft() }
        let kind: RecipeUseNote.Kind = RecipeUseNote.kind(daysLeft: days)
        return HStack(spacing: 12) {
            picture(use, ground: Kitchen.pictureGround)
            VStack(alignment: .leading, spacing: 1) {
                Text(use).font(.callout.weight(.semibold)).foregroundStyle(Kitchen.ink)
                if let note = RecipeUseNote.text(daysLeft: days) {
                    if RecipeUseNote.isCalm(kind) {
                        Text(note).font(.footnote).foregroundStyle(Kitchen.secondary)
                    } else {
                        Text(note).font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.today)
                    }
                }
            }
            Spacer(minLength: 8)
            if let amount = item?.amount, !amount.isEmpty {
                Text(amount).font(.subheadline).foregroundStyle(Kitchen.secondary).lineLimit(1)
            }
        }
        .frame(minHeight: 50)
        .accessibilityElement(children: .combine)
    }

    /// Zutat, die fehlt: blau, „fehlt noch“ (13 pt), Knopf „+ Einkaufsliste“ als blaue 12-%-Fläche, 32 pt hoch.
    private func missingRow(_ name: String, recipe: String) -> some View {
        HStack(spacing: 12) {
            picture(name, ground: Kitchen.missingFill)
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.callout.weight(.semibold)).foregroundStyle(Kitchen.missing)
                Text(T("recipe.missingNow")).font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.missing)
            }
            Spacer(minLength: 8)
            if isOnList(name) {
                Label(T("recipe.onListShort"), systemImage: "checkmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
                    .lineLimit(1)
            } else {
                Button { addMissing([name], recipe: recipe) } label: {
                    Label(T("recipe.toList"), systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Kitchen.missing)
                        .lineLimit(1)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 32)
                        .background(Kitchen.missingFill, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(minHeight: 50)
    }

    /// Grundvorrat („Das habe ich immer da“): kommt nicht auf die Liste.
    private func stapleRow(_ name: String) -> some View {
        HStack(spacing: 12) {
            picture(name, ground: Kitchen.pictureGround)
            Text(T("recipe.staple", name)).font(.callout).foregroundStyle(Kitchen.secondary)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 50)
    }

    private func stepsPreview(_ idea: RecipeIdea) -> some View {
        // Lauf 8 (G8): Schritte als Liste mit großen Nummern (New York) und feinen Trennlinien.
        KitchenBox {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("recipe.steps", idea.steps.count)).font(.headline).foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(idea.steps.enumerated()), id: \.offset) { index, step in
                    if index > 0 { Rectangle().fill(Kitchen.line).frame(height: 1) }
                    HStack(alignment: .firstTextBaseline, spacing: 14) {
                        Text("\(index + 1)")
                            .font(.system(.title2, design: .serif, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(Kitchen.ink)
                            .frame(width: RecipeSteps.numberWidth, alignment: .leading)
                        Text(step)
                            .font(.body)
                            .foregroundStyle(Kitchen.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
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
            VStack(spacing: 8) {
                // Lauf 10 (K4) → Lauf 12 (M5): Die Zeile „5 Schritte · 15 Min.“ über dem Knopf ist weg (die Minuten stehen
                // schon unter dem Titel, die Schritte doppelt mit der Karte „5 Schritte“); die Zahl steht nur noch in der
                // Taste: „Jetzt kochen · 5 Schritte“.
                Button {
                    Haptics.tap()
                    withAnimation(.spring) { cooking = true }
                } label: {
                    Text(RecipeSteps.buttonTitle(idea))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(KitchenPrimaryButtonStyle())
            }
            .padding(.horizontal, Kitchen.edge)
            // Lauf 8 (G8): darunter deckend. Lauf 17 (S4): Dock mit Linie statt Verlauf (`KitchenButtonDock`); Schritt 1
            // stand in Ruhelage halb durchsichtig unter dem Knopf.
            .padding(.top, KitchenButtonDock.gap)
            .padding(.bottom, 10)
            .background { KitchenButtonDock() }
        }
    }

    @ViewBuilder
    private var timerBanner: some View {
        if let timerEnd {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let left = max(0, Int(timerEnd.timeIntervalSince(timeline.date)))
                HStack(spacing: 12) {
                    // Lauf 7 (Rest): fertig nicht in Rot (Rot heißt nur „heute verbrauchen“), sondern Espresso mit Glocke.
                    Image(systemName: left == 0 ? "bell.fill" : "timer")
                        .font(.title3)
                        .foregroundStyle(TimerLook.tint(secondsLeft: left))
                    Text(left == 0 ? T("recipe.timer.done") : String(format: "%d:%02d", left / 60, left % 60))
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.ink)
                    Spacer()
                    Button(T("recipe.timer.stop")) { stopTimer() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Kitchen.surface, in: Capsule())
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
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
    }

    /// Nach dem Kochen: passende Dinge im Vorrat als verbraucht markieren (nur ganze Wörter, `Pantry.usedBy`), in der
    /// Sprache des Rezepts (Lauf 6, Q8: `SavedRecipe.usedPantry`).
    private func markPantryUsed(_ idea: RecipeIdea) -> [PantryItem] {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let used = Pantry.usedBy(idea, in: open, language: saved.recipeLanguage)
        for item in used { item.usedAt = .now }
        return used
    }

    /// Falsch abgebucht? Dieses eine Ding zurück in den Kühlschrank (`Pantry.putBack`, getestet).
    private func undoUsed(_ item: PantryItem) {
        let rest = Pantry.putBack(item, from: usedNow)
        // Lauf 8 (E12-Rest): „gerettet“ zählt nur, was abgebucht bleibt.
        saved.rescuedCount = rest.count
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
            // Lauf 8 (E12-Rest): „3 gerettet“ = abgebuchte Vorräte, nicht die Zahl der Zutaten.
            saved.rescuedCount = usedNow.count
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

/// Lauf 15 (P15): Kopf der Zutaten: „Alles da“, wenn nichts fehlt (dasselbe Wort wie auf der Karte), sonst „3 von 4
/// Zutaten da“. Vorher stand „4 von 4 Zutaten da“ neben dem „Alles da“ der Karte doppelt. Getestet.
enum RecipeHave {
    static func text(have: Int, total: Int) -> String {
        have >= total ? T("recipe.allThere") : T("recipe.have", have, total)
    }
}

/// Lauf 16 (F7): eine Rechnung für Rezeptkarte, Vorschlagskarte und Rezeptseite: was wirklich fehlt (ohne Grundvorrat,
/// `Staples.toBuy`), wie viele Zutaten da sind und wie viele das Rezept hat. Vorher nahm die Karte das rohe `missing`
/// („Fehlt: Reis“), die Seite zog den Grundvorrat ab („Alles da“). Getestet.
enum RecipeNeeds {
    struct Count: Equatable {
        let toBuy: [String]
        let have: Int
        let total: Int
    }

    /// `removed`: Zutaten, die das Rezept nutzt, der Nutzer aber abgewählt hat (Vorschlagskarte).
    static func count(uses: [String], missing: [String], removed: Int = 0, staples: [String], language: String) -> Count {
        let toBuy: [String] = Staples.toBuy(missing, staples: staples, language: language)
        let total: Int = uses.count + missing.count
        let have: Int = max(uses.count - removed, 0) + (missing.count - toBuy.count)
        return Count(toBuy: toBuy, have: have, total: total)
    }

    static func count(_ idea: RecipeIdea, removed: Int = 0, staples: [String], language: String) -> Count {
        count(uses: idea.uses, missing: idea.missing, removed: removed, staples: staples, language: language)
    }
}

/// Lauf 16 (F1): Hinweis unter einer Zutat, die da ist, mit denselben Stufen wie der Kühlschrank (`Pantry.urgency`):
/// drüber → „drüber“ (erst ansehen), heute → „heute verbrauchen“, 1–2 Tage → „noch 1 Tag“, sonst nichts. Vorher stand
/// bei Abgelaufenem „heute verbrauchen“ (`days <= 0`), anders als im Kühlschrank und bei `Pantry.urgentNames`. Getestet.
enum RecipeUseNote {
    /// Lauf 17 (S5): `later` für alles mit Zeit („noch ca. 13 Tage“). Vorher stand bei Eiern gar nichts, im Kühlschrank
    /// aber „noch 13 Tage“: Jede Zutat aus dem Vorrat trägt jetzt ihre Tage.
    enum Kind: Equatable { case none, over, today, soon, later }

    static func kind(daysLeft: Int?) -> Kind {
        guard let daysLeft else { return .none }
        switch Pantry.urgency(daysLeft: daysLeft) {
        case .expired: return .over
        case .today: return .today
        case .soon: return .soon
        case .fine: return .later
        }
    }

    static func text(daysLeft: Int?) -> String? {
        guard let daysLeft else { return nil }
        switch kind(daysLeft: daysLeft) {
        case .over: return T("days.over")
        case .today: return T("recipe.useToday")
        // Lauf 19 (X7): 1–2 Tage „bald verbrauchen“ statt grau „noch ca. 1 Tag“: Feta zählt für „Rettet …“ und ist jetzt
        // wie Reis und Spinat markiert.
        case .soon: return T("recipe.useSoon")
        case .later: return FridgeNote.days(daysLeft)
        case .none: return nil
        }
    }

    /// Grau (nicht hervorgehoben): nur, was Zeit hat. Lauf 19 (X7): „bald“ ist hervorgehoben wie „heute“ (vorher grau),
    /// einheitlich für alles, was bald fällig ist und für „Rettet …“ zählt.
    static func isCalm(_ kind: Kind) -> Bool { kind == .later }

    /// Vorrat zu einer Rezept-Zutat: das früheste noch nicht abgelaufene passende Ding, sonst das früheste abgelaufene.
    /// `pantry` ist nach Datum sortiert (wie die Abfrage der Rezeptseite).
    static func item(for use: String, in pantry: [PantryItem], language: String, now: Date = .now,
                     calendar: Calendar = .current) -> PantryItem? {
        let matching: [PantryItem] = pantry.filter { $0.isOpen && Pantry.usesItem(use, $0.name, language: language) }
        return matching.first { $0.daysLeft(now: now, calendar: calendar) >= 0 } ?? matching.first
    }
}

/// Lauf 8 (G8): Maße der Schritt-Liste (große Nummern links, getestet).
enum RecipeSteps {
    static let numberWidth: CGFloat = 28

    /// Lauf 10 (K4): Zeile über „Jetzt kochen“: „5 Schritte · 15 Min.“.
    /// (Lauf 12: nicht mehr über dem Knopf angezeigt; bleibt als Kurzform, z. B. für Tests und Vorlesen.)
    static func summary(_ idea: RecipeIdea) -> String {
        T("recipe.steps", idea.steps.count) + " · " + T("recipe.minutes", idea.minutes)
    }

    /// Lauf 12 (M5): Beschriftung der Taste: „Jetzt kochen · 5 Schritte“ (bei einem Schritt nur „Jetzt kochen“).
    /// Lauf 17 (S4): nur noch „Jetzt kochen“; „5 Schritte“ steht schon als Überschrift der Schritt-Karte darüber.
    static func buttonTitle(_ idea: RecipeIdea) -> String {
        T("recipe.start")
    }
}

/// Lauf 7 (Rest): Farbe des Kurzzeitweckers. Auch „fertig“ in Espresso: Rot bleibt „heute verbrauchen“ (getestet).
enum TimerLook {
    static func tint(secondsLeft: Int) -> Color {
        Kitchen.ink
    }
}

/// Lauf 7 (E12): Rezepte in zwei Abschnitten, offene zuerst, Gekochtes darunter (getestet). Lauf 8 (G11): gedämpft ist
/// nur noch das Bild der gekochten Karte, nicht die Schrift.
enum SavedRecipeSections {
    static let cookedOpacity: Double = 0.72

    /// Lauf 19 (X13): Kopf des zugeklappten Abschnitts mit der Zahl („Schon gekocht (2)“) statt einer Namenszeile.
    static func cookedTitle(_ count: Int) -> String {
        T("saved.cooked.titleCount", count)
    }

    static func split(_ recipes: [SavedRecipe]) -> (open: [SavedRecipe], cooked: [SavedRecipe]) {
        (recipes.filter { $0.cookedAt == nil }, recipes.filter { $0.cookedAt != nil })
    }
}

/// Lauf 17 (S19): Das gestrichelte Feld „Neue Rezepte“ füllt Leere unter wenigen Karten (Lauf 8, G11), höchstens drei.
enum SavedRecipesLayout {
    static let newCardMaxRecipes: Int = 3

    static func showsNewCard(count: Int) -> Bool { count <= newCardMaxRecipes }
}

/// Lauf 18 (V3): Reihenfolge unter „Rezepte“ an einer Stelle (getestet gegen die Ergebnis-Seite): offene nach Rettung,
/// bei Gleichstand das neuere zuerst; danach die gekochten. Gekochtes ist zu Beginn zugeklappt.
enum SavedRecipeOrder {
    static let cookedOpenByDefault: Bool = false

    static func ordered(_ recipes: [SavedRecipe], rescues: (SavedRecipe) -> Int) -> [SavedRecipe] {
        let open: [SavedRecipe] = recipes.filter { $0.cookedAt == nil }.sorted { a, b in
            let ra: Int = rescues(a)
            let rb: Int = rescues(b)
            return ra != rb ? ra > rb : a.savedAt > b.savedAt
        }
        return open + recipes.filter { $0.cookedAt != nil }
    }
}

/// Lauf 18 (V2): Nachrechnung der Rezeptseite in Ruhelage (Messwerte aus dem Bild „4-rezept“ von Lauf 17, pt). Karte
/// „5 Schritte“: 16 Rand + Überschrift 22 + 12 Abstand bis Schritt 1; Schritt mit zwei Zeilen ≈ 48; zwischen zwei Schritten
/// 12 + Linie 1 + 12. Schritt 1 muss ganz über der Dock-Linie enden, Schritt 2 ganz darunter beginnen.
enum RecipeFold {
    static let measuredDockLine: CGFloat = 781
    static let measuredStepsTop: CGFloat = 719
    static let measuredHero: CGFloat = 300
    static let stepRowTop: CGFloat = 50
    static let stepTwoLines: CGFloat = 48
    static let stepGap: CGFloat = 25
    /// Höhe des Bildes oben (`RecipeDetailView.heroHeight`).
    static let heroHeight: CGFloat = 244

    static var stepsTop: CGFloat { measuredStepsTop - (measuredHero - heroHeight) }
    static var firstStepBottom: CGFloat { stepsTop + stepRowTop + stepTwoLines }
    static var secondStepTop: CGFloat { firstStepBottom + stepGap }
}

/// Alle gespeicherten Rezepte (Design D3, Lauf 5): Überschrift in New York, Karten mit gezeichnetem Gericht, oben das
/// Rezept, das am meisten bald Fälliges verbraucht.
struct SavedRecipesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    let onScan: () -> Void
    /// Nur für das Bildschirmfoto „4-rezept“ (`-shotRecipe YES`): das oberste Rezept öffnen, sobald Daten da sind.
    @State private var shotRecipe: SavedRecipe?
    @State private var didShotRecipe = false

    private var urgent: [String] { Pantry.urgentNames(pantry) }

    private func rescues(_ recipe: SavedRecipe) -> Int {
        recipe.idea.map { Pantry.rescueCount($0, urgent: urgent, language: recipe.recipeLanguage) } ?? 0
    }

    /// Lauf 18 (V4): Gekochtes standardmäßig zugeklappt (eine Zeile „Schon gekocht“ mit Namen und „4 gerettet“), damit
    /// die drei offenen Rezepte aus dem Foto und der ganze Abschnitt in Ruhelage über der Leiste stehen.
    @State private var showCooked = SavedRecipeOrder.cookedOpenByDefault

    /// Offene zuerst (meiste Rettung oben, dann neueste), danach die gekochten.
    private var ordered: [SavedRecipe] {
        SavedRecipeOrder.ordered(recipes, rescues: rescues)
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
                        LazyVStack(alignment: .leading, spacing: 12) {
                            KitchenHeader(title: T("tab.recipes"))
                            // Lauf 10 (K11): „Beispieldaten“ dezent als Kopfzeile unter dem Titel.
                            SampleDataNote()
                            let profile = RecipeSafety.profile()
                            let parts = SavedRecipeSections.split(ordered)
                            // Lauf 10 (K14): Die erste Karte bekommt eine Überschrift wie „Schon gekocht“ darunter.
                            if !parts.open.isEmpty {
                                sectionTitle(T("saved.open.title"))
                                    .padding(.top, 6)
                            }
                            ForEach(parts.open) { recipe in
                                card(recipe, diet: profile.diet, allergies: profile.allergies)
                            }
                            // Lauf 7 (E12): Gekochtes in einem eigenen, gedimmten Abschnitt „Schon gekocht“.
                            if !parts.cooked.isEmpty {
                                // Lauf 18 (V4): eine Zeile zum Aufklappen statt zweier großer Karten, die in Ruhelage halb
                                // unter der Leiste lagen.
                                cookedToggle(parts.cooked)
                                    .padding(.top, parts.open.isEmpty ? 6 : 12)
                                if showCooked {
                                    // Lauf 8 (G11): Text voll lesbar; nur das Bild ist gedämpft und trägt ein Häkchen (`RecipeCard`).
                                    ForEach(parts.cooked) { recipe in
                                        card(recipe, diet: profile.diet, allergies: profile.allergies)
                                    }
                                }
                            }
                            // Lauf 8 (G11): Feld „Neue Rezepte“ statt leerer Fläche unter wenigen Karten. Lauf 17 (S19):
                            // nur bei wenigen Karten (`SavedRecipesLayout`); bei vier und mehr lief es in Ruhelage halb
                            // unter die Menüleiste, und Platz zu füllen gibt es dann nicht.
                            if SavedRecipesLayout.showsNewCard(count: recipes.count) {
                                newRecipesCard
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, Kitchen.edge)
                        .padding(.top, 8)
                        // Lauf 12 (M1): Leiste (safeArea) + Streifen (`kitchenBarEdge`) + `endPadding`.
                        .padding(.bottom, Kitchen.endPadding)
                    }
                    .kitchenBarEdge()
                }
            }
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.recipes"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $shotRecipe) { recipe in RecipeDetailView(saved: recipe) }
            .onChange(of: recipes.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotRecipe"), !didShotRecipe, count > 0 else { return }
                didShotRecipe = true
                shotRecipe = ordered.first
            }
        }
    }

    /// Lauf 10 (K14): Abschnitts-Überschrift („Noch offen“ seit Lauf 11, „Schon gekocht“), klein, halbfett, Warmgrau.
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Kitchen.secondary)
            .accessibilityAddTraits(.isHeader)
    }

    /// Lauf 18 (V4): Zeile „Schon gekocht“ mit den Namen, grün „4 gerettet“ und Pfeil; Tippen klappt die Karten auf.
    /// Lauf 19 (X13): statt der abgeschnittenen Namen („Paprika-Kartoffeln und Gem…“) die Zahl im Titel:
    /// „Schon gekocht (2)“. Die Namen stehen nach dem Aufklappen auf den Karten. Weggelassen: Namenszeile.
    private func cookedToggle(_ cooked: [SavedRecipe]) -> some View {
        let rescued: Int = cooked.reduce(0) { $0 + $1.rescuedItems }
        return Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.25)) { showCooked.toggle() }
        } label: {
            HStack(spacing: 10) {
                Text(SavedRecipeSections.cookedTitle(cooked.count))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 6)
                if rescued > 0 {
                    KitchenPill(text: T("recipe.rescuedDone", rescued), systemImage: KitchenSymbols.saved, kind: .saved)
                        .fixedSize()
                }
                Image(systemName: showCooked ? "chevron.up" : "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .kitchenCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint(showCooked ? T("saved.cooked.hide") : T("saved.cooked.show"))
    }

    /// Lauf 8 (G11): gestricheltes Feld mit Kamera: ein neues Foto bringt neue Rezepte.
    private var newRecipesCard: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "camera")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(Kitchen.ink)
                    .frame(width: 52, height: 52)
                    .background(Kitchen.neutralFill, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("saved.new.title")).font(Kitchen.serifCard).foregroundStyle(Kitchen.ink)
                    Text(T("saved.new.sub")).font(.footnote).foregroundStyle(Kitchen.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous)
                    .strokeBorder(Kitchen.secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func card(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> some View {
        NavigationLink { RecipeDetailView(saved: recipe) } label: {
            RecipeCard(recipe: recipe, rescues: rescues(recipe),
                       warning: warning(recipe, diet: diet, allergies: allergies),
                       rescued: recipe.rescuedItems,
                       urgent: urgent)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) { delete(recipe) } label: {
                Label(T("saved.delete"), systemImage: "trash")
            }
        }
        .accessibilityAction(named: T("saved.delete")) { delete(recipe) }
    }

    /// J11: Passt ein gespeichertes Rezept nicht mehr zu Ernährung oder Allergien, steht es auf der Karte.
    private func warning(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        // Lauf 13 (AC1): ein Satz, Allergie-Treffer vor Ernährungs-Konflikt (`RecipeSafety.note`).
        recipe.note(diet: diet, allergies: allergies)
    }

    private func delete(_ recipe: SavedRecipe) {
        withAnimation(.easeInOut(duration: 0.25)) {
            context.delete(recipe)
            try? context.save()
        }
    }
}
