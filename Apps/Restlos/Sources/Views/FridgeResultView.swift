import SwiftUI
import SwiftData
import PhotoCore

/// Was die Ergebnis-Seite zeigt (getestet): passende Rezepte, wie viele ausgeblendet sind, ob alle ausgeblendet sind,
/// und der Hinweis, wenn die KI keine Allergene gemeldet hat.
struct ResultPlan {
    let shown: [RecipeIdea]
    let hidden: Int
    let allHidden: Bool
    let limitedNote: String?

    init(_ analysis: FridgeAnalysis, diet: String?, allergies: [String], language: String = AppLanguage.current) {
        var safe: [RecipeIdea] = []
        for idea in analysis.recipes where RecipeSafety.isSafe(idea, diet: diet, allergies: allergies, language: language) {
            safe.append(idea)
        }
        shown = safe
        hidden = analysis.recipes.count - safe.count
        allHidden = RecipeSafety.offersRetry(analysis, diet: diet, allergies: allergies, language: language)
        limitedNote = AllergyCheck.isLimited(safe, allergies: allergies) ? AllergyCheck.limitedNote(language: language) : nil
    }
}

/// Ein Vorschlag auf der Ergebnis-Seite. Die Stelle macht ihn eindeutig, auch bei zwei Rezepten mit gleichem Titel (L6).
struct ResultLink: Hashable {
    let position: Int
    let idea: RecipeIdea
}

/// Ziel eines Vorschlags: Der Eintrag entsteht erst, wenn das Rezept wirklich erscheint (Lauf 5, L3). Früher erzeugte
/// das Ziel des Links ihn schon beim Zeichnen der Liste, alle gezeigten Rezepte galten als „geöffnet“.
struct OpenedRecipeView: View {
    let idea: RecipeIdea
    let open: (RecipeIdea) -> SavedRecipe
    @State private var recipe: SavedRecipe?

    var body: some View {
        Group {
            if let recipe {
                RecipeDetailView(saved: recipe)
            } else {
                Color.clear
            }
        }
        .onAppear {
            if recipe == nil { recipe = open(idea) }
        }
    }
}

/// Ergebnis: erkannte Zutaten und drei passende Rezepte.
struct FridgeResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    private let analysis: FridgeAnalysis
    private let image: UIImage
    private let isDemo: Bool
    private let canReanalyze: Bool
    private let reanalyze: ([String: String]) -> Void
    private let retake: () -> Void
    /// Schließen; optional zu einem Tab wechseln.
    let onDone: (String?) -> Void

    init(scan: ScanResult<FridgeAnalysis>, onDone: @escaping (String?) -> Void) {
        self.init(analysis: scan.output, image: scan.image, isDemo: scan.isDemo, canReanalyze: scan.canReanalyze,
                  reanalyze: scan.reanalyze, retake: scan.retake, onDone: onDone)
    }

    /// Auch für Tests: dieselbe Seite ohne Kamera-Ablauf.
    init(analysis: FridgeAnalysis, image: UIImage, isDemo: Bool, canReanalyze: Bool = false,
         reanalyze: @escaping ([String: String]) -> Void = { _ in }, retake: @escaping () -> Void = {},
         onDone: @escaping (String?) -> Void) {
        self.analysis = analysis
        self.image = image
        self.isDemo = isDemo
        self.canReanalyze = canReanalyze
        self.reanalyze = reanalyze
        self.retake = retake
        self.onDone = onDone
    }

    /// Je Vorschlag (ganzes Rezept, nicht nur der Titel) sein gespeicherter Eintrag: Ein neues Rezept mit altem Titel
    /// öffnet so nie das alte (Lauf 4, J1).
    @State private var saved: [RecipeIdea: SavedRecipe] = [:]
    @State private var appeared = false
    @State private var pantryAdded: Int?
    /// Vom Nutzer abgewählte Zutaten (falsch erkannt) und selbst ergänzte.
    @State private var excluded: Set<String> = []
    @State private var extra: [Ingredient] = []
    @State private var newIngredient = ""
    /// Sind Erinnerungen wirklich an (Schalter und Erlaubnis)? Erst dann verspricht die Karte eine Erinnerung.
    @State private var remindersOn = false
    /// Mitteilungen in iOS abgelehnt: Hinweis und Weg in die Einstellungen statt stillem Nichtstun.
    @State private var remindersDenied = false
    @Environment(\.openURL) private var openURL
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var pantry: [PantryItem]
    private let allergies = RecipeSafety.profile().allergies
    private let diet = RecipeSafety.profile().diet

    /// Hat der Nutzer die Zutaten geändert? Dann passen die Rezepte nicht mehr ganz: neu vorschlagen lassen.
    private var ingredientsChanged: Bool { !excluded.isEmpty || !extra.isEmpty }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isFoodScene && !analysis.recipes.isEmpty {
                    content
                } else {
                    EmptyStateView(systemImage: "questionmark.circle", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: retake)
                }
            }
            .navigationDestination(for: ResultLink.self) { link in
                OpenedRecipeView(idea: link.idea, open: { open($0) })
            }
            .background(Kitchen.background.ignoresSafeArea())
            .task { remindersOn = await PantryReminder.isActive() }
            // Auch beim Wegwischen: gezeigte Rezepte bleiben erhalten.
            .onDisappear { keepShown() }
            .onChange(of: analysis) { _, _ in
                // Neue Vorschläge mit der geänderten Auswahl: Liste neu beginnen.
                excluded = []
                extra = []
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) {
                        let opened = !saved.isEmpty
                        keepShown()
                        onDone(opened ? "recipes" : nil)
                    }
                }
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // D9: Kopf (Zahl) → Rezepte → Prüfliste → Vorratskarte mit dem einzigen gefüllten Knopf.
                // Lauf 4, D13: statt Kopfbild ein Vorschaubild 64 × 64 links neben der Zahl.
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .center, spacing: 14) {
                        thumbnail
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            CountUp(Double(analysis.ingredients.count), font: .system(size: 44, weight: .light))
                                .foregroundStyle(Kitchen.ink)
                            Text(T("result.found")).font(theme.font(.title3, weight: .semibold))
                        }
                    }
                    Text(T("result.found.sub")).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                    // „KI-Schätzung aus dem Foto“ in lesbarem Grau (über 4,5:1 statt 3,7:1 beim Grau des Kerns).
                    Label(SourceNote(.estimated).text, systemImage: "sparkles")
                        .font(.caption)
                        .foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Sperrfehler-Schutz: Rezepte gegen Ernährungsweise oder Allergie werden nicht gezeigt, nur gezählt.
                let plan = ResultPlan(analysis, diet: diet, allergies: allergies)
                let groups = plan.shown.groupedByMissing(rescues: { rescueCount($0) })
                if plan.hidden > 0 {
                    hiddenCard(hidden: plan.hidden, allHidden: plan.allHidden)
                }
                // J2/L1: Die KI hat keine Allergene gemeldet (in jeder Sprache): nicht so tun, als sei vollständig geprüft.
                if let note = plan.limitedNote {
                    Card {
                        Label(note, systemImage: "exclamationmark.triangle")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !groups.complete.isEmpty {
                    SectionHeader(T("result.group.complete"))
                    ideaCards(groups.complete, offset: 0)
                }
                if !groups.needsShopping.isEmpty {
                    SectionHeader(T("result.group.shopping"))
                    ideaCards(groups.needsShopping, offset: groups.complete.count)
                }

                ingredientChecklist
                if ingredientsChanged, canReanalyze { refreshCard }
                if !analysis.tip.isEmpty {
                    Card {
                        Label(analysis.tip, systemImage: "lightbulb.fill")
                            .font(theme.font(.subheadline))
                    }
                }
                pantryCard
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .onAppear { appeared = true }
    }

    /// Vorschaubild 64 × 64, Radius 14. Im Beispiel kein Foto, sondern die Kühlschrank-Linie auf kühlem Grund.
    @ViewBuilder
    private var thumbnail: some View {
        let shape = RoundedRectangle(cornerRadius: IdeaCard.thumbnailRadius, style: .continuous)
        if isDemo {
            Image(systemName: "refrigerator")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(Kitchen.ink)
                .frame(width: IdeaCard.thumbnailSize, height: IdeaCard.thumbnailSize)
                .background(Kitchen.pictureGround, in: shape)
                .accessibilityHidden(true)
        } else {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(width: IdeaCard.thumbnailSize, height: IdeaCard.thumbnailSize)
                .clipShape(shape)
                .accessibilityHidden(true)
        }
    }

    /// Lauf 5: Link mit Wert statt Ziel (L3: nichts wird beim Anzeigen gespeichert), Kennung je Stelle statt Titel (L6).
    private func ideaCards(_ ideas: [RecipeIdea], offset: Int) -> some View {
        ForEach(Array(ideas.enumerated()), id: \.offset) { index, idea in
            NavigationLink(value: ResultLink(position: index + offset, idea: idea)) {
                IdeaCard(idea: idea, isSaved: saved[idea] != nil,
                         rescuesUrgent: rescueCount(idea),
                         allergyHits: AllergyCheck.hits(in: idea, allergies: allergies),
                         dietConflicts: DietCheck.conflicts(in: idea, diet: diet),
                         usesRemoved: idea.uses.filter { use in excluded.contains { Pantry.matches(use, Pantry.normalized($0)) } })
            }
            .buttonStyle(.plain)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6 + Double(index + offset) * 0.15), value: appeared)
        }
    }

    private func isSafe(_ idea: RecipeIdea) -> Bool {
        RecipeSafety.isSafe(idea, diet: diet, allergies: allergies)
    }

    /// Wie viel bald Fälliges (aus dem Foto und aus dem Vorrat) ein Rezept verbraucht.
    private func rescueCount(_ idea: RecipeIdea) -> Int {
        Pantry.rescueCount(idea, urgent: urgentNames)
    }

    /// Rezepte gegen Ernährung oder Allergie werden nicht gezeigt. Sind alle weg, gibt es neue Vorschläge mit
    /// demselben Foto (zählt nicht als neue Auswertung).
    private func hiddenCard(hidden: Int, allHidden: Bool) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(hidden == 1 ? T("result.hidden.one") : T("result.hidden", hidden), systemImage: "eye.slash")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if allHidden {
                    if canReanalyze {
                        Button {
                            Haptics.tap()
                            reanalyze([T("result.refresh.rules"): rulesText])
                        } label: {
                            Text(T("result.hidden.retry"))
                        }
                        // D9: Der einzige gefüllte Knopf ist „In den Vorrat“; dieser ist umrandet.
                        .buttonStyle(.secondary)
                    } else {
                        Button(T("result.none.retake"), action: retake).buttonStyle(.secondary)
                    }
                }
            }
        }
    }

    /// Für die KI: was die vorigen Rezepte falsch gemacht haben (`RecipeSafety.retryRules`, getestet).
    private var rulesText: String {
        RecipeSafety.retryRules(analysis.recipes, diet: diet, allergies: allergies)
    }

    /// Was zuerst weg muss, steht vorn. Selbst ergänzte Zutaten kommen ans Ende.
    private var sortedIngredients: [Ingredient] {
        analysis.ingredients.sorted { $0.useWithinDays < $1.useWithinDays } + extra
    }

    private var chosenIngredients: [Ingredient] {
        sortedIngredients.filter { !excluded.contains($0.name) }
    }

    /// Zutaten zum Abhaken: falsch Erkanntes abwählen, Fehlendes ergänzen.
    private var ingredientChecklist: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.check.title")).font(theme.font(.headline, weight: .bold))
                Text(T("result.check.sub")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                if sortedIngredients.contains(where: \.isUnsure) {
                    Label(T("result.unsure.hint"), systemImage: "questionmark.circle")
                        .font(.caption).foregroundStyle(Color.readableSecondary)
                }
                FlowLayout(spacing: 8) {
                    ForEach(sortedIngredients, id: \.self) { item in
                        Button {
                            Haptics.tick()
                            if excluded.contains(item.name) { excluded.remove(item.name) } else { excluded.insert(item.name) }
                        } label: {
                            IngredientChip(item: item, isOff: excluded.contains(item.name))
                        }
                        .buttonStyle(.plain)
                        .disabled(pantryAdded != nil)
                        .accessibilityAddTraits(excluded.contains(item.name) ? [] : .isSelected)
                        .accessibilityHint(T("result.check.hint"))
                    }
                }
                if pantryAdded == nil {
                    HStack {
                        TextField(T("result.check.add"), text: $newIngredient)
                            .submitLabel(.done)
                            .onSubmit(addIngredient)
                        Button(action: addIngredient) { Image(systemName: "plus.circle.fill").font(.title3) }
                            .disabled(newIngredient.trimmingCharacters(in: .whitespaces).isEmpty)
                            .accessibilityLabel(T("shopping.addButton"))
                    }
                    .font(theme.font(.subheadline))
                }
            }
        }
    }

    /// Nach dem Abhaken: Rezepte zur echten Auswahl neu vorschlagen lassen (gleiches Foto, kostet nichts).
    private var refreshCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.refresh.title"), systemImage: "arrow.triangle.2.circlepath")
                    .font(theme.font(.headline, weight: .bold))
                Text(T("result.refresh.sub")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                Button {
                    Haptics.tap()
                    reanalyze(refreshChanges)
                } label: {
                    Text(T("result.refresh.button"))
                }
                // D9: nur ein gefüllter Knopf auf der Seite („In den Vorrat“).
                .buttonStyle(.secondary)
            }
        }
    }

    /// Was die KI beim neuen Vorschlag wissen muss. Schlüssel sind Beschriftungen, wie im Ergänzen-Blatt des Kerns.
    private var refreshChanges: [String: String] {
        var changes: [String: String] = [:]
        if !excluded.isEmpty { changes[T("result.refresh.notThere")] = excluded.sorted().joined(separator: ", ") }
        if !extra.isEmpty { changes[T("result.refresh.alsoThere")] = extra.map(\.name).joined(separator: ", ") }
        return changes
    }

    private func addIngredient() {
        let name = newIngredient.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !sortedIngredients.contains(where: { Pantry.normalized($0.name) == Pantry.normalized(name) }) else { return }
        extra.append(Ingredient(name: name, amount: "", category: "other", useWithinDays: 3, estValue: 0))
        newIngredient = ""
    }

    private var urgentNames: [String] {
        analysis.ingredients.filter { $0.useWithinDays <= 2 && !excluded.contains($0.name) }.map(\.name) + Pantry.urgentNames(pantry)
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
                        Text(T("result.pantry.done.sub")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    } else {
                        Text(T("result.pantry.title")).font(theme.font(.headline, weight: .bold))
                        Text(remindersOn ? T("result.pantry.sub.on") : T("result.pantry.sub.off"))
                            .font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
            if pantryAdded == nil {
                Button(action: addToPantry) {
                    Label(T("result.pantry.button", chosenIngredients.count), systemImage: "plus")
                }
                .buttonStyle(KitchenPrimaryButtonStyle())
                .disabled(chosenIngredients.isEmpty)
                .padding(.top, 6)
            }
            if !remindersOn {
                Button {
                    Task {
                        remindersOn = await PantryReminder.enable(context: context)
                        remindersDenied = !remindersOn
                    }
                } label: {
                    Label(T("result.pantry.remind"), systemImage: "bell")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .padding(.top, 4)
                // Abgelehnt: iOS fragt nicht noch einmal. Sagen, warum nichts passiert, und den Weg zeigen.
                if remindersDenied {
                    Text(T("profile.reminder.denied"))
                        .font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: {
                        Label(T("result.pantry.remind.settings"), systemImage: "gear")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                }
            }
            }
        }
    }

    private func addToPantry() {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let result = Pantry.merge(chosenIngredients, into: open)
        result.new.forEach { context.insert($0) }
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { pantryAdded = result.new.count + result.refreshed }
        Task { await PantryReminder.refresh(context: context) }
    }

    /// Beim Schließen: Die gezeigten Rezepte bleiben unter „Rezepte“, auch wenn keines geöffnet wurde. Sonst wären sie
    /// weg, die Gratis-Auswertung aber verbraucht (`RecipeStore.keep`, getestet). Ausgeblendete Rezepte nicht.
    private func keepShown() {
        guard analysis.isFoodScene, !isDemo else { return }
        let shown: [RecipeIdea] = analysis.recipes.filter { isSafe($0) && saved[$0] == nil }
        guard !shown.isEmpty else { return }
        let kept: [RecipeIdea: SavedRecipe] = RecipeStore.keep(shown, photo: ImagePrep.thumbnailJPEG(image), in: context)
        for idea in shown {
            if let recipe = kept[idea] { saved[idea] = recipe }
        }
        Achievements.evaluate(context: context, badges: badges)
    }

    /// Öffnen = speichern, damit nichts verloren geht; erst beim Antippen (`OpenedRecipeView`). Dasselbe Rezept offen in
    /// der Liste wird wiederverwendet, ein neues mit altem Titel bekommt einen eigenen Eintrag, Beispiel-Rezepte keinen
    /// (`RecipeStore.entry`, getestet).
    private func open(_ idea: RecipeIdea) -> SavedRecipe {
        if let existing = saved[idea] { return existing }
        let recipe = RecipeStore.entry(for: idea, photo: isDemo ? nil : ImagePrep.thumbnailJPEG(image), isDemo: isDemo, in: context)
        guard !isDemo else { return recipe }
        saved[idea] = recipe
        Achievements.evaluate(context: context, badges: badges)
        return recipe
    }
}

struct IdeaCard: View {
    @Environment(\.theme) private var theme
    let idea: RecipeIdea
    let isSaved: Bool
    var rescuesUrgent: Int = 0
    var allergyHits: [String] = []
    /// Zutaten, die nicht zur Ernährungsweise passen (vegan, vegetarisch).
    var dietConflicts: [String] = []
    /// Zutaten, die das Rezept nutzt, der Nutzer aber abgewählt hat.
    var usesRemoved: [String] = []

    /// Lauf 4, D13: eigene Hülle (Radius 24, 1 pt Glaslinie) statt der Karte des Kerns.
    static let cornerRadius: CGFloat = 24
    static let thumbnailSize: CGFloat = 64
    static let thumbnailRadius: CGFloat = 14

    /// „15 Min. · Einfach · ca. 300–460 kcal“ in einer Zeile statt drei Kapseln.
    static func metaLine(_ idea: RecipeIdea) -> String {
        [T("recipe.minutes", idea.minutes), difficultyText(idea.difficulty), idea.kcalText].joined(separator: " · ")
    }

    static func difficultyText(_ value: String) -> String {
        switch value {
        case "easy": return T("recipe.easy")
        case "hard": return T("recipe.hard")
        default: return T("recipe.medium")
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
        VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    Text(idea.title).font(theme.font(.title3, weight: .bold)).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isSaved ? "bookmark.fill" : "chevron.right")
                        .foregroundStyle(isSaved ? theme.accent : .secondary)
                }
                Text(Self.metaLine(idea))
                    .font(.footnote)
                    .foregroundStyle(Color.readableSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                if haveTotal > 0 {
                    // „5 von 6 da“ wie bei Foodoholic: auf einen Blick, wie viel noch fehlt.
                    HStack(spacing: 8) {
                        ProgressView(value: Double(haveCount), total: Double(haveTotal))
                            .tint(haveCount == haveTotal ? theme.accent : Kitchen.today)
                            .frame(maxWidth: 90)
                            .accessibilityHidden(true)
                        Text(T("recipe.have", haveCount, haveTotal))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(haveCount == haveTotal ? theme.accent : Kitchen.today)
                    }
                    .accessibilityElement(children: .combine)
                }
                if !usesRemoved.isEmpty {
                    Label(T("recipe.usesRemoved", usesRemoved.joined(separator: ", ")), systemImage: "minus.circle")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.today)
                }
                if !dietConflicts.isEmpty {
                    Label(T("recipe.dietWarn", dietConflicts.joined(separator: ", ")), systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                }
                if !allergyHits.isEmpty {
                    Label(T("recipe.allergyWarn", allergyHits.map { T("q.allergies.\($0)") }.joined(separator: ", ")),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                }
                if rescuesUrgent > 0 {
                    Label(rescuesUrgent == 1 ? T("recipe.rescues.one") : T("recipe.rescues", rescuesUrgent), systemImage: "leaf.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }
                Text(T("recipe.uses", idea.uses.joined(separator: ", "))).font(.footnote).foregroundStyle(Color.readableSecondary)
                if !idea.missing.isEmpty {
                    Text(T("recipe.missing", idea.missing.joined(separator: ", "))).font(.footnote).foregroundStyle(Kitchen.today)
                }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.surface, in: shape)
        .overlay { shape.strokeBorder(Kitchen.glass, lineWidth: 1) }
        .contentShape(shape)
    }

    /// Zutaten, die da sind (genutzt und nicht abgewählt), und alle, die das Rezept braucht.
    private var haveCount: Int { max(idea.uses.count - usesRemoved.count, 0) }
    private var haveTotal: Int { idea.uses.count + idea.missing.count }
}

/// Zutat mit Haltbarkeit (D9): weiße Kapsel mit feiner Glaslinie; Orange nur im Tage-Text bei bald Fälligem.
struct IngredientChip: View {
    @Environment(\.theme) private var theme
    let item: Ingredient
    var isOff = false

    var body: some View {
        let urgent = item.useWithinDays <= 2 && !isOff
        HStack(spacing: 6) {
            Image(systemName: isOff ? "circle" : "checkmark.circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(isOff ? Color.readableSecondary : Kitchen.ink)
            Text(item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)")
                .font(theme.font(.subheadline))
                .strikethrough(isOff)
                .foregroundStyle(isOff ? Color.readableSecondary : Color.primary)
            if item.isUnsure && !isOff {
                Image(systemName: "questionmark.circle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.readableSecondary)
                    .accessibilityLabel(T("result.unsure"))
            }
            if urgent {
                Text(item.useWithinDays <= 0 ? T("days.today") : item.useWithinDays == 1 ? T("days.one") : T("days.n", item.useWithinDays))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Kitchen.today)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Kitchen.surface, in: Capsule())
        .overlay { Capsule().strokeBorder(Kitchen.glass, lineWidth: 1) }
        .opacity(isOff ? 0.7 : 1)
        .accessibilityElement(children: .combine)
    }
}
