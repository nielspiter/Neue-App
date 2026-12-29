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
    /// Lauf 11 (AA1): Die KI hat keine tierischen Zutaten gemeldet (`animal_products` fehlt), eine Ernährung ist gewählt.
    let dietNote: String?

    init(_ analysis: FridgeAnalysis, diet: String?, allergies: [String], language: String = AppLanguage.current) {
        var safe: [RecipeIdea] = []
        for idea in analysis.recipes where RecipeSafety.isSafe(idea, diet: diet, allergies: allergies, language: language) {
            safe.append(idea)
        }
        shown = safe
        hidden = analysis.recipes.count - safe.count
        allHidden = RecipeSafety.offersRetry(analysis, diet: diet, allergies: allergies, language: language)
        limitedNote = AllergyCheck.isLimited(safe, allergies: allergies) ? AllergyCheck.limitedNote(language: language) : nil
        dietNote = DietCheck.isLimited(safe, diet: diet) ? DietCheck.limitedNote(language: language) : nil
    }
}

/// Lauf 7 (S8): Zwischenzeilen der Ergebnis-Seite. „Es fehlt noch etwas“ steht vor der ersten Karte mit Fehlendem;
/// „Alles da“ nur, wenn es beide Gruppen gibt (sonst sagen es schon die Kapseln).
enum ResultGroups {
    static func titles(complete: Int, shopping: Int) -> (complete: String?, shopping: String?) {
        let first: String? = complete > 0 && shopping > 0 ? T("result.group.complete") : nil
        let second: String? = shopping > 0 ? T("result.group.shopping") : nil
        return (first, second)
    }
}

/// Lauf 8 (G10): Beschriftung des Hauptknopfs der Ergebnis-Seite („Zucchini-Feta-Omelett kochen“, getestet).
enum ResultCTA {
    static func title(for idea: RecipeIdea) -> String {
        T("result.cta", idea.title)
    }
}

/// Lauf 18 (V2, V4, V11): Ergebnis-Seite in Ruhelage nachgerechnet (Bild „9-ergebnis“ von Lauf 17, ≈ 1 px je pt):
/// Dock-Linie y = 780, zweite Karte ab 673, Karte ≈ 144 hoch (endete bei ≈ 817, „Verwendet: Eier, Zucchini.“ halb hinter
/// dem Knopf). Gespart: Luft über „Daraus kochst du heute“ 14 → 4 (10), keine Zeile „Alles da“ über den ersten Karten
/// (Zeile 18 + Abstand 16), Karten 12 statt 16 pt auseinander (4). Zweite Karte endet bei ≈ 769 (11 pt über der Linie),
/// „Es fehlt noch etwas“ beginnt bei ≈ 791 unter dem Dock. Getestet (`testLauf18DesignResultEndsWithWholeCard`).
enum ResultLayout {
    static let headerTop: CGFloat = 4
    static let cardSpacing: CGFloat = 12
    static let measuredDockLine: CGFloat = 780
    static let measuredSecondCardTop: CGFloat = 673
    static let measuredCardHeight: CGFloat = 144
    static let measuredHeaderTop: CGFloat = 14
    static let measuredGroupTitle: CGFloat = 18
    static let measuredSpacing: CGFloat = 16
    static let shoppingTitleTop: CGFloat = 6

    static var secondCardBottom: CGFloat {
        measuredSecondCardTop + measuredCardHeight - (measuredHeaderTop - headerTop) - (measuredGroupTitle + measuredSpacing)
            - (measuredSpacing - cardSpacing)
    }
    static var nextTop: CGFloat { secondCardBottom + measuredSpacing + shoppingTitleTop }

    /// „ · bitte prüfen“ hinter „6 Zutaten erkannt“.
    static var checkSuffix: String { " · " + T("result.found.check") }

    /// „3 Rezepte · zuerst, was heute weg muss.“
    static func subtitle(count: Int) -> String {
        count == 1 ? T("result.cook.sub.one") : T("result.cook.sub.count", count)
    }
}

/// Lauf 12 (M11): Das × der Ergebnis-Seite steht links wie auf den Kern-Seiten des Ablaufs (getestet).
enum ResultClose {
    static var placement: ToolbarItemPlacement { .topBarLeading }
    static let isLeading: Bool = true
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

    /// Ausdrücklich, damit die Tests die Seite bauen können (Lauf 6, Q9): Mit `private` @State wäre der automatische
    /// Initialisierer nicht überall sichtbar.
    init(idea: RecipeIdea, open: @escaping (RecipeIdea) -> SavedRecipe) {
        self.idea = idea
        self.open = open
    }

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
    /// Lauf 16 (F2): was mit schon Vorhandenem passiert ist („2 neu. 1 war abgelaufen, hat jetzt das neue Datum.“).
    @State private var pantryNote: String = ""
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
            .toolbarBackground(Kitchen.background, for: .navigationBar)
            .toolbar {
                // Lauf 7 (Rest D21): Schließen als × mit Namen für VoiceOver. Lauf 12 (M11): oben links wie auf den
                // Kern-Seiten (Kamera, Analyse), damit das × im ganzen Ablauf an derselben Stelle steht.
                ToolbarItem(placement: ResultClose.placement) {
                    Button {
                        let opened = !saved.isEmpty
                        keepShown()
                        onDone(opened ? "recipes" : nil)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Kitchen.ink)
                    }
                    .accessibilityLabel(T("common.close"))
                }
                // Lauf 10 (K15): oben nur noch das ×. „Neues Foto machen“ steht als Textknopf unter „5 Zutaten erkannt“
                // (vorher ein Kamera-Knopf, gleich gestaltet wie das ×).
            }
        }
    }

    /// Lauf 5 „Küchentisch“: gezeichnetes Regal mit den erkannten Zutaten (je ein dunkelbraunes Häkchen und ein
    /// Namensschild am Bild), „8 Zutaten erkannt“ mit „Ändern“, eine Serifen-Hauptzeile „Daraus kochst du heute“,
    /// die Rezeptkarten (erst „alles da“, dann „fehlt noch“), danach Prüfliste und Vorratskarte.
    private var content: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DetectedScene(ingredients: sortedIngredients, excluded: excluded, photo: isDemo ? nil : image)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline) {
                            // Lauf 18 (V11): als Schätzung gekennzeichnet („6 Zutaten erkannt · bitte prüfen“), ohne
                            // Haken-Siegel an den Zutaten im Regal.
                            HStack(alignment: .firstTextBaseline, spacing: 0) {
                                Text(foundText)
                                    .font(.headline)
                                    .foregroundStyle(Kitchen.ink)
                                    .layoutPriority(1)
                                Text(ResultLayout.checkSuffix)
                                    .font(.subheadline)
                                    .foregroundStyle(Kitchen.secondary)
                            }
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            Spacer(minLength: 8)
                            // Lauf 15 (P13): „Ändern“ mit Stift wie „Neues Foto machen“ mit Kamera darunter: beide rechts
                            // gleich gestaltet (Fußnote halbfett, Symbol davor; `ResultLinks`).
                            Button {
                                withAnimation(.easeInOut) { proxy.scrollTo("check", anchor: .top) }
                            } label: {
                                Label(T("result.change"), systemImage: ResultLinks.changeSymbol)
                                    .lineLimit(1)
                            }
                            .font(ResultLinks.font)
                            .foregroundStyle(Kitchen.ink)
                        }
                        // Lauf 8 (G1): Quelle der Angaben hier statt abgeschnitten oben links.
                        HStack(alignment: .center, spacing: 8) {
                            // Lauf 12 (M11): kurz „KI-Schätzung“ in einer Zeile (der Kern-Text „… aus dem Foto“ brach um
                            // und ließ „Foto“ allein in der zweiten Zeile stehen).
                            // Lauf 15 (P12): als kleine Kapsel in Textfarbe (Espresso auf neutraler Fläche, über 10:1) statt
                            // dünner grauer Fußnote, die im Bild wie ≈ 2,7:1 wirkte. Der Sicherheits-Hinweis „Schätzung“
                            // soll nicht übersehen werden.
                            Label(T("result.source"), systemImage: "sparkles")
                                .lineLimit(1)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Kitchen.ink)
                                .padding(.horizontal, 8)
                                .frame(minHeight: 24)
                                .background(Kitchen.neutralFill, in: Capsule())
                            Spacer(minLength: 8)
                            // Lauf 10 (K15): Kamera als Textknopf statt als zweiter runder Knopf neben dem ×.
                            Button {
                                Haptics.tap()
                                retake()
                            } label: {
                                Label(T("result.none.retake"), systemImage: ResultLinks.retakeSymbol)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .font(ResultLinks.font)
                            .foregroundStyle(Kitchen.ink)
                        }
                    }
                    // Sperrfehler-Schutz: Rezepte gegen Ernährungsweise oder Allergie werden nicht gezeigt, nur gezählt.
                    let plan = ResultPlan(analysis, diet: diet, allergies: allergies)
                    let groups = plan.shown.groupedByMissing(rescues: { rescueCount($0) })
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("result.cook.title"))
                            .font(Kitchen.serifTitle)
                            .foregroundStyle(Kitchen.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        // Lauf 18 (V4): die Zahl der Rezepte steht da („3 Rezepte · zuerst, was heute weg muss.“), auch
                        // wenn in Ruhelage nur zwei Karten über dem Knopf stehen.
                        Text(ResultLayout.subtitle(count: plan.shown.count))
                            .font(.subheadline)
                            .foregroundStyle(Kitchen.secondary)
                    }
                    // Lauf 10 (K15): mehr Luft zwischen „5 Zutaten erkannt“ und der Hauptzeile (vorher zwei dichte Überschriften).
                    // Lauf 18 (V2): 4 statt 14 pt (`ResultLayout.headerTop`), damit die zweite Karte in Ruhelage ganz über dem
                    // Dock endet.
                    .padding(.top, ResultLayout.headerTop)
                    if plan.hidden > 0 {
                        hiddenCard(hidden: plan.hidden, allHidden: plan.allHidden)
                    }
                    // J2/L1: Die KI hat keine Allergene gemeldet (in jeder Sprache): nicht so tun, als sei vollständig geprüft.
                    if let note = plan.limitedNote {
                        KitchenNotice(text: note, systemImage: "exclamationmark.triangle")
                    }
                    // Lauf 11 (AA1): dasselbe für die Ernährung, wenn `animal_products` fehlt.
                    if let note = plan.dietNote {
                        KitchenNotice(text: note, systemImage: "exclamationmark.triangle")
                    }
                    // Lauf 7 (S8): kleine Zwischenzeilen „Alles da“ / „Es fehlt noch etwas“ (`ResultGroups`, getestet).
                    // Lauf 18 (V2): „Alles da“ steht nicht mehr als eigene Zeile über den ersten Karten (jede Karte trägt die
                    // Kapsel „Alles da“, 34 pt gespart); „Es fehlt noch etwas“ trennt weiter die zweite Gruppe.
                    let titles = ResultGroups.titles(complete: groups.complete.count, shopping: groups.needsShopping.count)
                    if !groups.complete.isEmpty {
                        VStack(alignment: .leading, spacing: ResultLayout.cardSpacing) {
                            ideaCards(groups.complete, offset: 0)
                        }
                    }
                    if let title = titles.shopping { groupTitle(title).padding(.top, groups.complete.isEmpty ? 0 : 6) }
                    if !groups.needsShopping.isEmpty {
                        VStack(alignment: .leading, spacing: ResultLayout.cardSpacing) {
                            ideaCards(groups.needsShopping, offset: groups.complete.count)
                        }
                    }

                    ingredientChecklist
                        .id("check")
                        .padding(.top, 8)
                    if ingredientsChanged, canReanalyze { refreshCard }
                    if !analysis.tip.isEmpty {
                        KitchenBox {
                            Label(analysis.tip, systemImage: "lightbulb")
                                .font(.subheadline)
                                .foregroundStyle(Kitchen.ink)
                        }
                    }
                    pantryCard
                    if isDemo { DemoPill() }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            // Lauf 8 (G10): Hauptknopf „<erstes Rezept> kochen“ unten; die dritte Karte endet nicht mehr abgeschnitten
            // am Rand, sondern läuft weich unter dem Knopf aus.
            .safeAreaInset(edge: .bottom, spacing: 0) { cookButton }
        }
        .onAppear { appeared = true }
    }

    /// Rezepte in der gezeigten Reihenfolge (erst „alles da“, dann „fehlt noch“), wie die Karten.
    private var shownInOrder: [RecipeIdea] {
        let plan = ResultPlan(analysis, diet: diet, allergies: allergies)
        let groups = plan.shown.groupedByMissing(rescues: { rescueCount($0) })
        return groups.complete + groups.needsShopping
    }

    @ViewBuilder
    private var cookButton: some View {
        if let first = shownInOrder.first {
            NavigationLink(value: ResultLink(position: 0, idea: first)) {
                Text(ResultCTA.title(for: first))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .buttonStyle(KitchenPrimaryButtonStyle())
            .padding(.horizontal, Kitchen.edge)
            // Lauf 17 (S3): Dock mit Linie statt Verlauf; die zweite Karte stand in Ruhelage halb durchsichtig darunter.
            .padding(.top, KitchenButtonDock.gap)
            .padding(.bottom, 10)
            .background { KitchenButtonDock() }
        }
    }

    /// Zwischenzeile vor einer Gruppe von Rezeptkarten: klein, halbfett, Warmgrau (keine fünfte Farbe).
    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Kitchen.secondary)
            .accessibilityAddTraits(.isHeader)
    }

    /// „8 Zutaten erkannt“ (was gerade angehakt ist).
    private var foundText: String {
        let count = chosenIngredients.count
        return count == 1 ? T("result.found.count.one") : T("result.found.count", count)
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
        KitchenBox {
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
        KitchenBox {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.check.title")).font(theme.font(.headline, weight: .bold))
                Text(T("result.check.sub")).font(theme.font(.footnote)).foregroundStyle(Kitchen.secondary)
                if sortedIngredients.contains(where: \.isUnsure) {
                    Label(T("result.unsure.hint"), systemImage: "questionmark.circle")
                        .font(.caption).foregroundStyle(Kitchen.secondary)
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
        KitchenBox {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.refresh.title"), systemImage: "arrow.triangle.2.circlepath")
                    .font(theme.font(.headline, weight: .bold))
                Text(T("result.refresh.sub")).font(theme.font(.footnote)).foregroundStyle(Kitchen.secondary)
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
        KitchenBox {
            VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 14) {
                Image(systemName: pantryAdded == nil ? "refrigerator" : "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    if let pantryAdded {
                        Text(T("result.pantry.done", pantryAdded)).font(theme.font(.headline, weight: .bold))
                        if !pantryNote.isEmpty {
                            Text(pantryNote).font(theme.font(.footnote)).foregroundStyle(Kitchen.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(T("result.pantry.done.sub")).font(theme.font(.footnote)).foregroundStyle(Kitchen.secondary)
                    } else {
                        Text(T("result.pantry.title")).font(theme.font(.headline, weight: .bold))
                        Text(remindersOn ? T("result.pantry.sub.on") : T("result.pantry.sub.off"))
                            .font(theme.font(.footnote)).foregroundStyle(Kitchen.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            if pantryAdded == nil {
                Button(action: addToPantry) {
                    Label(T("result.pantry.button", chosenIngredients.count), systemImage: "plus")
                }
                // Lauf 8 (G10): umrandet; der eine gefüllte Knopf der Seite ist jetzt „<Rezept> kochen“ unten.
                .buttonStyle(.secondary)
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
                        .font(theme.font(.footnote)).foregroundStyle(Kitchen.secondary)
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
        pantryNote = Pantry.mergeNote(new: result.new.count, refreshed: result.refreshed, renewed: result.renewed)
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

    /// Lauf 5 „Küchentisch“: weiße Karte Radius 20 mit weichem Schatten, links das gezeichnete Gericht 84 pt auf Creme.
    static let cornerRadius: CGFloat = Kitchen.cardRadius
    /// Lauf 7 (E8): Bild 72 statt 84 pt und Titel eine Stufe kleiner (`Kitchen.serifCard`), damit „Zucchini-Feta-Omelett“
    /// und „Ofentomaten mit Feta“ in eine Zeile passen statt hässlich zu brechen.
    static let thumbnailSize: CGFloat = 72
    static let thumbnailRadius: CGFloat = 16

    /// Kapseln: grün „Rettet 3“, dann neutral „Alles da“, „3 von 4 Zutaten da“ (abgewählt) oder blau „Fehlt: Sojasauce“.
    static func pills(rescues: Int, missing: [String], have: Int, total: Int) -> [(String, KitchenPill.Kind)] {
        var out: [(String, KitchenPill.Kind)] = []
        if rescues > 0 { out.append((T("recipe.rescuesShort", rescues), .saved)) }
        if !missing.isEmpty {
            out.append((T("recipe.missingChip", NameList.joined(missing, limit: 2)), .missing))
        } else if have < total {
            out.append((T("recipe.have", have, total), .neutral))
        } else if total > 0 {
            // Lauf 16 (F7): ohne Zutaten kein „Alles da“.
            out.append((T("recipe.allThere"), .neutral))
        }
        return out
    }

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
        HStack(alignment: .top, spacing: 14) {
            DishThumbnail(title: idea.title, size: Self.thumbnailSize)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Text(idea.title)
                        .font(Kitchen.serifCard)
                        .foregroundStyle(Kitchen.ink)
                        .multilineTextAlignment(.leading)
                        .minimumScaleFactor(0.9)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: isSaved ? "bookmark.fill" : "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(isSaved ? Kitchen.ink : Kitchen.secondary)
                        .padding(.top, 3)
                }
                Text(Self.metaLine(idea))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                FlowLayout(spacing: 6) {
                    ForEach(Array(Self.pills(rescues: rescuesUrgent, missing: needs.toBuy, have: needs.have,
                                             total: needs.total).enumerated()), id: \.offset) { _, pill in
                        KitchenPill(text: pill.0, systemImage: pill.1 == .saved ? KitchenSymbols.saved : (pill.1 == .neutral ? "checkmark" : nil),
                                    kind: pill.1)
                    }
                }
                .padding(.top, 2)
                // Hinweise bleiben eigene Zeilen (Allergie, Ernährung, abgewählte Zutat), ohne Rot.
                if !usesRemoved.isEmpty {
                    KitchenNotice(text: T("recipe.usesRemoved", usesRemoved.joined(separator: ", ")), systemImage: "minus.circle")
                }
                if !dietConflicts.isEmpty {
                    KitchenNotice(text: T("recipe.dietWarn", dietConflicts.joined(separator: ", ")))
                }
                if !allergyHits.isEmpty {
                    KitchenNotice(text: T("recipe.allergyWarn", allergyHits.map { T("q.allergies.\($0)") }.joined(separator: ", ")))
                }
                // Lauf 8 (G10): Wörter nur ganz umbrechen („Cherrytomaten“, nicht „Cherry-/tomaten“).
                UnbrokenText(text: T("recipe.uses", idea.uses.joined(separator: ", ")))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard(radius: Self.cornerRadius)
        .contentShape(shape)
    }

    /// Zutaten, die da sind (genutzt und nicht abgewählt), und alle, die das Rezept braucht. Lauf 16 (F7): dieselbe
    /// Rechnung wie Rezeptkarte und Rezeptseite (`RecipeNeeds`): Grundvorrat zählt als da, steht nicht unter „Fehlt“.
    private var needs: RecipeNeeds.Count {
        RecipeNeeds.count(idea, removed: usesRemoved.count, staples: Staples.load(), language: AppLanguage.current)
    }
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
                .foregroundStyle(isOff ? Kitchen.secondary : Kitchen.ink)
            Text(item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)")
                .font(theme.font(.subheadline))
                .strikethrough(isOff)
                .foregroundStyle(isOff ? Kitchen.secondary : Color.primary)
            if item.isUnsure && !isOff {
                Image(systemName: "questionmark.circle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
                    .accessibilityLabel(T("result.unsure"))
            }
            if urgent {
                // Lauf 5: Rot nur für „heute“, „noch 1 Tag“ in Warmgrau.
                Text(item.useWithinDays <= 0 ? T("days.today") : item.useWithinDays == 1 ? T("days.one") : T("days.n", item.useWithinDays))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(item.useWithinDays <= 0 ? Kitchen.today : Kitchen.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Kitchen.surface, in: Capsule())
        .overlay { Capsule().strokeBorder(Kitchen.line, lineWidth: 1) }
        .opacity(isOff ? 0.7 : 1)
        .accessibilityElement(children: .combine)
    }
}

/// Lauf 15 (P13): beide Textknöpfe rechts unter dem Regal („Ändern“, „Neues Foto machen“) gleich: Symbol davor,
/// Fußnote halbfett. Getestet.
enum ResultLinks {
    static let changeSymbol: String = "pencil"
    static let retakeSymbol: String = "camera"
    static let font: Font = .footnote.weight(.semibold)
}

/// Lauf 5: Regal-Zeichnung (`scene_fridge`) mit bis zu acht erkannten Zutaten, oben vier auf dem Glasboden, unten vier
/// auf der Bodenleiste. Je Zutat ein dunkelbraunes Häkchen (20 pt, weißer Haken) und ein Namensschild (weiße Kapsel
/// 24 pt, 13 halbfett) direkt am Bild statt einer Chipleiste. Abgewählte stehen blass ohne Häkchen da.
struct DetectedScene: View {
    let ingredients: [Ingredient]
    let excluded: Set<String>
    var photo: UIImage?

    static let slots = 8
    /// Vorschaubild des eigenen Fotos oben links.
    static let photoSize: CGFloat = 44
    /// Lauf 15 (P12): Höhe der Schilder oben rechts („Symbolbild“, „+2“).
    static let tagHeight: CGFloat = 20
    /// Lauf 8 (G10): Häkchen im Namensschild, gleich groß und gleich hoch für alle.
    /// Lauf 18 (V11): Das Häkchen-Siegel steht nicht mehr im Regal (`showsCheckSeal`); das Maß bleibt für die Prüfliste.
    static let checkSize: CGFloat = 16
    static let showsCheckSeal: Bool = false
    static let aspect: CGFloat = 350.0 / 176.0
    /// Glasboden und Bodenleiste als Anteil der Höhe (wie in `warm_art.py`: 84 und 160 von 176).
    static let shelfLines: [CGFloat] = [86.0 / 176.0, 162.0 / 176.0]

    /// Stelle einer Zutat als Anteil von Breite und Höhe (Mitte unten des Bildes, auf dem Boden). Oben die erste Hälfte.
    static func slot(_ index: Int, count: Int) -> CGPoint {
        let shown = min(count, slots)
        let top = (shown + 1) / 2
        let row = index < top ? 0 : 1
        let inRow = row == 0 ? top : shown - top
        let position = row == 0 ? index : index - top
        let x = (CGFloat(position) + 0.5) / CGFloat(max(inRow, 1))
        return CGPoint(x: 0.06 + x * 0.88, y: shelfLines[row])
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let size = h * 0.3
            let shown: [Ingredient] = Array(ingredients.prefix(Self.slots))
            let tagWidth: CGFloat = w / CGFloat(max((shown.count + 1) / 2, 1)) - 6
            ZStack(alignment: .topLeading) {
                Image("scene_fridge")
                    .resizable()
                    .frame(width: w, height: h)
                ForEach(Array(shown.enumerated()), id: \.offset) { index, item in
                    let point = Self.slot(index, count: shown.count)
                    let isOff = excluded.contains(item.name)
                    let x = w * point.x
                    let base: CGFloat = h * point.y
                    FoodPicture(name: item.name, category: item.category, size: size)
                        .opacity(isOff ? 0.35 : 1)
                        .position(x: x, y: base - size / 2 - 4)
                    // Lauf 8 (G10): Namensschild für alle Zutaten auf derselben Höhe.
                    // Lauf 18 (V11): ohne Haken-Siegel (wirkte wie sicher erkannt); die Schätzung sagt die Zeile darunter
                    // („6 Zutaten erkannt · bitte prüfen“), abwählen geht in der Prüfliste.
                    HStack(spacing: 4) {
                        Text(item.name)
                            .font(.footnote.weight(.semibold))
                            .strikethrough(isOff)
                            .foregroundStyle(isOff ? Kitchen.secondary : Kitchen.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                        .padding(.horizontal, 8)
                        .frame(height: 24)
                        .background {
                            Capsule().fill(Kitchen.surface).shadow(color: .black.opacity(0.08), radius: 3, x: 0, y: 1)
                        }
                        .frame(maxWidth: tagWidth)
                        .position(x: x, y: base + 2)
                }
                // Oben links das eigene Foto, wenn vorhanden (nicht bei Beispieldaten).
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: Self.photoSize, height: Self.photoSize)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Kitchen.surface, lineWidth: 2) }
                        .padding(10)
                }
                // Lauf 15 (P12): oben rechts immer das Schild „Symbolbild“ (über den Zeichnungen der oberen Reihe): Das
                // Regal ist eine Zeichnung, nicht das, was die Kamera gesehen hat; so wirkt die KI-Schätzung nicht wie
                // fest erkannte Wahrheit. Bei mehr als acht Zutaten steht „+2“ daneben.
                HStack(spacing: 6) {
                    Text(T("result.scene.symbolic"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                        .lineLimit(1)
                        .padding(.horizontal, 7)
                        .frame(height: Self.tagHeight)
                        .background(Kitchen.surface.opacity(0.92), in: Capsule())
                    if ingredients.count > Self.slots {
                        Text("+\(ingredients.count - Self.slots)")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Kitchen.ink)
                            .padding(.horizontal, 8)
                            .frame(height: Self.tagHeight)
                            .background(Kitchen.surface, in: Capsule())
                    }
                }
                .padding(8)
                .frame(width: w, alignment: .trailing)
            }
        }
        .aspectRatio(Self.aspect, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ingredients.filter { !excluded.contains($0.name) }.map(\.name).joined(separator: ", "))
    }
}
