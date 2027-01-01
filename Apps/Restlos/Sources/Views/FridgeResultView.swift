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
        let unreported: Bool = safe.contains { $0.allergensMissing }
        limitedNote = AllergyCheck.isLimited(safe, allergies: allergies)
            ? AllergyCheck.limitedNote(language: language, unreported: unreported) : nil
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

    /// „ · bitte prüfen“ hinter „KI-Schätzung“ (Lauf 23, AF10: vorher hinter „6 Zutaten erkannt“).
    static var checkSuffix: String { " · " + T("result.found.check") }
    /// Lauf 23 (AF10): „ · antippen zum Ändern“ hinter „6 Zutaten erkannt“ (vorher Fußzeile unter der Zeitleiste, in
    /// Ruhelage unter dem Knopf verborgen).
    static var editSuffix: String { " · " + T("timeline.result.hint") }

    /// „3 Rezepte · zuerst, was heute weg muss.“
    static func subtitle(count: Int) -> String {
        count == 1 ? T("result.cook.sub.one") : T("result.cook.sub.count", count)
    }
}

/// Lauf 21 (AC10): Ergebnis-Seite in Ruhelage nachgerechnet. Bild „9-ergebnis“ von Lauf 20 (414 × 900 px für
/// 414 × 896 pt, ≈ 1 px je pt): Dock-Linie y = 783, erster Tag der Zeitleiste ab 479; der Tag „Später“ stand halb unter
/// der Linie. Jetzt je Tag eine Karte mit Zeilen wie auf dem Start (≈ 54 pt je Sache, gemessen im Bild „3-start“: zwei
/// Zeilen mit Trennlinie 108 pt) und 14 pt zwischen den Tagen (`TimelineLayout.dayGap`). Beispiel: Heute 2, Morgen 2,
/// In 2 Tagen 1 Sache. Getestet (`testLauf21DesignResultEndsWithWholeDay`).
/// Lauf 23 (AF9, AF10): neu nachgemessen im Bild „9-ergebnis“ von Lauf 22: Bild ab 178 (darüber Leerband ab ≈ 115, Platz
/// für einen leeren großen Titel, 52 pt), erste Tageskarte ab 478, Dock-Linie 783. „Später“ (Eier) und der Hinweis zum
/// Ändern lagen unter dem Knopf. Jetzt: kleine Leiste (− 52), ohne Überschrift „So sortiert sich dein Vorrat“
/// (28 + 6), ohne Extra-Abstand über der Zeitleiste (6), Hinweis oben in der Zeile mit der Zahl (keine Fußzeile).
/// Alle vier Tage (Beispiel 2, 2, 1, 1 Sachen) enden über der Linie. Getestet (`testLauf23DesignResultAllVisible`).
enum ResultFold {
    static let measuredDockLine: CGFloat = 783
    static let measuredTimelineTop: CGFloat = 478
    static let measuredRow: CGFloat = 54
    static let demoItemsBeforeLater: [Int] = [2, 2, 1]
    /// Lauf 23: alle Tage des Beispiels (Heute, Morgen, In 2 Tagen, Später).
    static let demoItems: [Int] = [2, 2, 1, 1]
    static let largeTitleBand: CGFloat = 52
    static let removedHeading: CGFloat = 28 + 6
    static let removedTimelinePadding: CGFloat = 6
    static var timelineTop: CGFloat { measuredTimelineTop - largeTitleBand - removedHeading - removedTimelinePadding }

    /// Höhe einer Tageskarte mit `items` Zeilen (Trennlinien 1 pt).
    static func cardHeight(_ items: Int) -> CGFloat {
        CGFloat(items) * measuredRow + CGFloat(max(items - 1, 0))
    }

    /// Unterkante „In 2 Tagen“ und Oberkante „Später“ (Lauf 23: mit der neuen Oberkante der Zeitleiste).
    static var lastWholeBottom: CGFloat {
        let cards: CGFloat = demoItemsBeforeLater.map { cardHeight($0) }.reduce(0, +)
        return timelineTop + cards + CGFloat(demoItemsBeforeLater.count - 1) * TimelineLayout.dayGap
    }
    static var laterTop: CGFloat { lastWholeBottom + TimelineLayout.dayGap }
    /// Lauf 23: Unterkante des letzten Tags („Später“).
    static var allDaysBottom: CGFloat {
        let cards: CGFloat = demoItems.map { cardHeight($0) }.reduce(0, +)
        return timelineTop + cards + CGFloat(demoItems.count - 1) * TimelineLayout.dayGap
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private let analysis: FridgeAnalysis
    private let image: UIImage
    private let isDemo: Bool
    private let canReanalyze: Bool
    private let reanalyze: ([String: String]) -> Void
    private let retake: () -> Void
    /// Notiz von der Kamera. Eine Allergie darin prüft die App nicht; das wird gesagt (`NoteCheck`).
    private let note: String
    /// Schließen; optional zu einem Tab wechseln.
    let onDone: (String?) -> Void

    init(scan: ScanResult<FridgeAnalysis>, onDone: @escaping (String?) -> Void) {
        self.init(analysis: scan.output, image: scan.image, isDemo: scan.isDemo, canReanalyze: scan.canReanalyze,
                  reanalyze: scan.reanalyze, retake: scan.retake, note: scan.userDescription ?? "", onDone: onDone)
    }

    /// Auch für Tests: dieselbe Seite ohne Kamera-Ablauf.
    init(analysis: FridgeAnalysis, image: UIImage, isDemo: Bool, canReanalyze: Bool = false,
         reanalyze: @escaping ([String: String]) -> Void = { _ in }, retake: @escaping () -> Void = {},
         note: String = "", onDone: @escaping (String?) -> Void) {
        self.analysis = analysis
        self.image = image
        self.isDemo = isDemo
        self.canReanalyze = canReanalyze
        self.reanalyze = reanalyze
        self.retake = retake
        self.note = note
        self.onDone = onDone
    }

    /// Je Vorschlag (ganzes Rezept, nicht nur der Titel) sein gespeicherter Eintrag: Ein neues Rezept mit altem Titel
    /// öffnet so nie das alte (Lauf 4, J1).
    @State private var saved: [RecipeIdea: SavedRecipe] = [:]
    @State private var appeared = false
    @State private var pantryAdded: Int?
    /// Lauf 16 (F2): was mit schon Vorhandenem passiert ist („2 neu. 1 war abgelaufen, hat jetzt das neue Datum.“).
    @State private var pantryNote: String = ""
    @State private var merged: (new: Int, refreshed: Int, renewed: Int) = (0, 0, 0)
    /// Abgelaufenes Fleisch und Fisch vom Foto: behält sein Datum, bis „Neu gekauft“ getippt ist.
    @State private var unconfirmed: [Pantry.Unconfirmed] = []
    /// Vom Nutzer abgewählte Zutaten (falsch erkannt) und selbst ergänzte.
    @State private var excluded: Set<String> = []
    @State private var extra: [Ingredient] = []
    @State private var newIngredient = ""
    /// Lauf 20: auf der Zeitleiste geänderte Tage (Name → Tage ab heute).
    @State private var dayOverride: [String: Int] = [:]
    /// Sind Erinnerungen wirklich an (Schalter und Erlaubnis)? Erst dann verspricht die Karte eine Erinnerung.
    @State private var remindersOn = false
    /// Mitteilungen in iOS abgelehnt: Hinweis und Weg in die Einstellungen statt stillem Nichtstun.
    @State private var remindersDenied = false
    /// „In den Vorrat übernehmen“ ließ sich nicht sichern: Es steht nicht „im Vorrat“ da, sondern was zu tun ist.
    @State private var notSaved = false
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
                    if showsHiddenPage { hiddenPage } else { content }
                } else {
                    EmptyStateView(systemImage: "questionmark.circle", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: retake)
                }
            }
            .navigationDestination(for: ResultLink.self) { link in
                OpenedRecipeView(idea: link.idea, open: { open($0) })
            }
            // Lauf 23 (AF9): kleine Leiste. Ohne Angabe reservierte iOS Platz für einen großen (leeren) Titel: Leerband
            // y ≈ 115–175 im Bild „9-ergebnis“ (Lauf 22) zwischen Leiste und Bild.
            .navigationBarTitleDisplayMode(.inline)
            .background(Kitchen.background.ignoresSafeArea())
            .task { remindersOn = await PantryReminder.isActive() }
            .saveAlert($notSaved)
            // Auch beim Wegwischen: gezeigte Rezepte bleiben erhalten.
            .onDisappear { keepShown() }
            .onChange(of: analysis) { _, _ in
                // Neue Vorschläge mit der geänderten Auswahl: Liste neu beginnen.
                excluded = []
                extra = []
                dayOverride = [:]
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
                // Lauf 20 „Zeitleiste“ (E-2): in der Mitte „Ergebnis“, rechts „Neu“ mit Kamera (neues Foto). Vorher stand
                // „Neues Foto machen“ als Textknopf unter „5 Zutaten erkannt“ (Lauf 10, K15).
                ToolbarItem(placement: .principal) {
                    Text(T("timeline.result.title"))
                        .font(.headline)
                        .foregroundStyle(Kitchen.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Haptics.tap()
                        retake()
                    } label: {
                        Label(T("timeline.result.new"), systemImage: ResultLinks.retakeSymbol)
                            .labelStyle(.titleAndIcon)
                            .font(ResultLinks.font)
                            .foregroundStyle(Kitchen.ink)
                    }
                    .accessibilityLabel(T("result.none.retake"))
                }
            }
        }
    }

    /// „KI-Schätzung · bitte prüfen“, darunter „6 Zutaten erkannt · antippen zum Ändern“.
    private var foundHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Label(T("result.source"), systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .layoutPriority(1)
                Text(ResultLayout.checkSuffix)
                    .font(.subheadline)
                    .foregroundStyle(Kitchen.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(foundText)
                    .foregroundStyle(Kitchen.ink)
                    .layoutPriority(1)
                Text(ResultLayout.editSuffix)
                    .foregroundStyle(Kitchen.secondary)
            }
            .font(.subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var foundTimeline: some View {
        IngredientTimeline(ingredients: chosenIngredients,
                           onMove: { item, target in setDay(item, target) },
                           onRemove: { item in
                               Haptics.tick()
                               excluded.insert(item.name)
                           })
            .disabled(pantryAdded != nil)
    }

    /// Neue Gestaltung: Kein Rezept passt zum Profil.
    private var showsHiddenPage: Bool {
        LookVariant.shown(lookRaw) == .bold && ResultPlan(analysis, diet: diet, allergies: allergies).allHidden
    }

    /// Zuerst warum und was da ist (`HiddenRecipesHead`), dann Vorrat und Prüfliste wie sonst; „Andere Rezepte“ steht fest unten.
    private var hiddenPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HiddenRecipesHead(ingredients: chosenIngredients, recipes: analysis.recipes, diet: diet, allergies: allergies)
                if NoteCheck.mentionsAllergy(note) {
                    KitchenNotice(text: T("result.note.allergy"), systemImage: "exclamationmark.triangle")
                }
                foundHeader
                foundTimeline
                if pantryAdded == nil && !chosenIngredients.isEmpty {
                    Button(action: addToPantry) { Label(T("timeline.result.adopt"), systemImage: "checkmark") }
                        .buttonStyle(.secondary)
                }
                pantryCard
                ingredientChecklist
                if !analysis.tip.isEmpty {
                    KitchenBox {
                        Label(analysis.tip, systemImage: "lightbulb")
                            .font(.subheadline)
                            .foregroundStyle(Kitchen.ink)
                    }
                }
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .hiddenRecipesDock(canRetry: canReanalyze, onRetry: retryHidden, onRetake: retake)
    }

    /// Dasselbe Foto noch einmal, mit den Regeln des Profils und dem, was an den Zutaten geändert wurde.
    private func retryHidden() {
        var changes: [String: String] = refreshChanges
        changes[T("result.refresh.rules")] = rulesText
        reanalyze(changes)
    }

    /// Lauf 5 „Küchentisch“: gezeichnetes Regal mit den erkannten Zutaten (je ein dunkelbraunes Häkchen und ein
    /// Namensschild am Bild), „8 Zutaten erkannt“ mit „Ändern“, eine Serifen-Hauptzeile „Daraus kochst du heute“,
    /// die Rezeptkarten (erst „alles da“, dann „fehlt noch“), danach Prüfliste und Vorratskarte.
    private var content: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DetectedScene(ingredients: sortedIngredients, excluded: excluded, photo: isDemo ? nil : image)
                    // Lauf 20 „Zeitleiste“ (E-2): „So sortiert sich dein Vorrat“, darunter eine Zeile „✦ KI-Schätzung:
                    // 6 Zutaten erkannt · bitte prüfen“ (eine Vorsichtsangabe statt Kapsel plus Zeile, AA16), dann die
                    // Funde sofort auf der Zeitleiste. Tippen auf eine Zutat ändert den Tag oder nimmt sie heraus.
                    // Lauf 23 (AF10): alle erkannten Zutaten und der Weg zum Ändern stehen in Ruhelage über dem Knopf.
                    // Weggelassen: die Überschrift „So sortiert sich dein Vorrat“ (die Leiste sagt „Ergebnis“) und die
                    // Fußzeile unter der Zeitleiste; „antippen zum Ändern“ steht jetzt oben in der Zeile mit der Zahl.
                    foundHeader
                    foundTimeline
                    // Lauf 24 (AI3): Der Hauptknopf steht als normale Zeile direkt unter der Zeitleiste, die er übernimmt
                    // (scrollt mit), statt fest unten im Dock. Dort stand in Ruhelage die Überschrift „Daraus kochst du
                    // heute“ halb hinter dem Knopf (Bild „9-ergebnis“, y 770–790). Weggelassen: Dock und `safeAreaInset`.
                    mainButton
                    // Sperrfehler-Schutz: Rezepte gegen Ernährungsweise oder Allergie werden nicht gezeigt, nur gezählt.
                    let plan = ResultPlan(analysis, diet: diet, allergies: allergies)
                    let groups = plan.shown.groupedByMissing(rescues: { rescueCount($0) })
                    // Sind alle Rezepte ausgeblendet, stünde hier „Daraus kochst du heute, 0 Rezepte“.
                    if !plan.shown.isEmpty {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("result.cook.title"))
                                .font(Kitchen.titleMedium)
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
                    }
                    if plan.hidden > 0 {
                        hiddenCard(hidden: plan.hidden, allHidden: plan.allHidden)
                    }
                    if NoteCheck.mentionsAllergy(note) {
                        KitchenNotice(text: T("result.note.allergy"), systemImage: "exclamationmark.triangle")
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
            // Lauf 8 (G10) bis Lauf 23: Hauptknopf fest unten (`safeAreaInset`, Dock). Lauf 24 (AI3): als Zeile im Inhalt
            // (`mainButton`), nichts steht mehr halb hinter einem Knopf.
        }
        .onAppear { appeared = true }
    }

    /// Lauf 20: erst übernehmen (der Kern der Zeitleiste), dann kochen. Lauf 24 (AI3): an derselben Stelle im Inhalt,
    /// direkt unter der Zeitleiste (vorher `bottomBar` fest unten).
    @ViewBuilder
    private var mainButton: some View {
        if pantryAdded == nil && !chosenIngredients.isEmpty {
            Button(action: addToPantry) {
                Label(T("timeline.result.adopt"), systemImage: "checkmark")
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .buttonStyle(KitchenPrimaryButtonStyle())
        } else {
            cookButton
        }
    }

    /// Lauf 20 (Bau-Hinweis 4): Tag einer erkannten Zutat ändern, bevor sie in den Vorrat kommt.
    private func setDay(_ item: Ingredient, _ target: TimelineMove) {
        Haptics.tick()
        withAnimation(.easeInOut(duration: 0.25)) { dayOverride[item.name] = target.offset }
    }

    /// Zutat mit geändertem Tag (falls gewählt).
    private func withOverride(_ item: Ingredient) -> Ingredient {
        guard let days = dayOverride[item.name] else { return item }
        var changed: Ingredient = item
        changed.useWithinDays = days
        return changed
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
            // Lauf 24 (AI3): ohne Dock und eigenen Rand; steht im Inhalt (Rand der Seite).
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
                IdeaCard(idea: idea,
                         rescuesUrgent: rescueCount(idea),
                         urgent: urgentNames,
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
        // Lauf 20: mit den auf der Zeitleiste geänderten Tagen (`dayOverride`).
        analysis.ingredients.map(withOverride).sorted { $0.useWithinDays < $1.useWithinDays } + extra.map(withOverride)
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
                        Button(action: addIngredient) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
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

    /// Von Hand ergänzte Zutat mit erkannter Art: Bei Fleisch und Fisch hängt daran der Hinweis zum Verbrauchsdatum.
    static func added(_ name: String, language: String = AppLanguage.current) -> Ingredient {
        Ingredient(name: name, amount: "", category: Pantry.guessCategory(name, language: language), useWithinDays: 3, estValue: 0)
    }

    private func addIngredient() {
        let name = newIngredient.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !sortedIngredients.contains(where: { Pantry.normalized($0.name) == Pantry.normalized(name) }) else { return }
        extra.append(FridgeResultView.added(name))
        newIngredient = ""
    }

    private var urgentNames: [String] {
        analysis.ingredients.map(withOverride).filter { $0.useWithinDays <= 2 && !excluded.contains($0.name) }.map(\.name)
            + Pantry.urgentNames(pantry)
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
            ForEach(unconfirmed) { entry in confirmRow(entry) }
            // Lauf 20 „Zeitleiste“: Übernehmen ist der Hauptknopf in der festen Leiste unten („In den Vorrat übernehmen“);
            // hier steht nur noch, was danach passiert, und die Erinnerung.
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
                .buttonStyle(KitchenTextButtonStyle(tight: false))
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
                    .buttonStyle(KitchenTextButtonStyle(tight: false))
                }
            }
            }
        }
    }

    private func confirmRow(_ entry: Pantry.Unconfirmed) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(T("result.pantry.meat.ask", entry.item.name), systemImage: "exclamationmark.triangle.fill")
                .font(theme.font(.footnote)).foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("result.pantry.meat.new")) { confirmNew(entry) }
                .buttonStyle(KitchenChipButtonStyle())
                .accessibilityLabel(entry.item.name + ", " + T("result.pantry.meat.new"))
        }
        .padding(.top, 6)
    }

    private func confirmNew(_ entry: Pantry.Unconfirmed) {
        entry.confirm()
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        Haptics.success()
        merged.renewed += 1
        pantryNote = Pantry.mergeNote(new: merged.new, refreshed: merged.refreshed, renewed: merged.renewed)
        unconfirmed.removeAll { $0.id == entry.id }
        Task { await PantryReminder.refresh(context: context) }
    }

    private func addToPantry() {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        let result = Pantry.merge(chosenIngredients, into: open)
        result.new.forEach { context.insert($0) }
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        Haptics.success()
        pantryNote = Pantry.mergeNote(new: result.new.count, refreshed: result.refreshed, renewed: result.renewed)
        merged = (result.new.count, result.refreshed, result.renewed)
        unconfirmed = result.unconfirmed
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
        // `RootView` sagt es, sobald die Seite zu ist.
        guard !kept.isEmpty else {
            SaveNotice.shared.isShown = true
            return
        }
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
        // Nicht gesichert: zeigen und sagen; beim Schließen versucht es `keepShown` noch einmal.
        guard recipe.modelContext != nil else {
            notSaved = true
            return recipe
        }
        saved[idea] = recipe
        Achievements.evaluate(context: context, badges: badges)
        return recipe
    }
}

struct IdeaCard: View {
    let idea: RecipeIdea
    var rescuesUrgent: Int = 0
    /// Lauf 19 (X6): was bald weg muss (Foto + Kühlschrank), damit die geretteten Zutaten zuerst genannt werden.
    var urgent: [String] = []
    var allergyHits: [String] = []
    /// Zutaten, die nicht zur Ernährungsweise passen (vegan, vegetarisch).
    var dietConflicts: [String] = []
    /// Zutaten, die das Rezept nutzt, der Nutzer aber abgewählt hat.
    var usesRemoved: [String] = []

    /// Lauf 5 „Küchentisch“: weiße Karte Radius 20 mit weichem Schatten, links das gezeichnete Gericht 84 pt auf Creme.
    static let cornerRadius: CGFloat = Kitchen.cardRadius
    /// Lauf 7 (E8): Bild 72 statt 84 pt und Titel eine Stufe kleiner (`Kitchen.serifCard`), damit „Zucchini-Feta-Omelett“
    /// und „Ofentomaten mit Feta“ in eine Zeile passen statt hässlich zu brechen. Lauf 19 (X19): aus der gemeinsamen Karte.
    static let thumbnailSize: CGFloat = RecipeCardLayout.thumbnailSize
    static let thumbnailRadius: CGFloat = RecipeCardLayout.thumbnailRadius

    /// Kapseln: grün „Rettet 3“, dann neutral „Alles da“, „3 von 4 Zutaten da“ (abgewählt) oder blau „Fehlt: Sojasauce“.
    static func pills(rescues: Int, missing: [String], have: Int, total: Int) -> [(String, KitchenPill.Kind)] {
        var out: [(String, KitchenPill.Kind)] = []
        if rescues > 0 { out.append((T("recipe.rescuesShort", rescues), .saved)) }
        if !missing.isEmpty {
            // Lauf 25 (AJ3): dieselbe Regel wie die Karte unter „Rezepte“ (`RecipeCard.missingPill`): eine Zutat mit
            // Namen, mehrere als Zahl („2 fehlen“), damit Ergebnis- und Rezeptkarte dasselbe sagen.
            out.append(RecipeCard.missingPill(missing, onList: []))
        } else if have < total {
            out.append((T("recipe.have", have, total), .neutral))
        } else if total > 0 {
            // Lauf 16 (F7): ohne Zutaten kein „Alles da“.
            out.append((T("recipe.allThere"), .neutral))
        }
        return out
    }

    /// „15 Min. · Einfach · ca. 300–460 kcal“ in einer Zeile statt drei Kapseln.
    /// Lauf 19 (X19): nicht mehr auf der Karte (die zeigt wie die Rezeptliste „15 Min. · verbraucht …“); bleibt als Kurzform.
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

    /// Lauf 19 (X19): dieselbe Karte wie in der Rezeptliste (`RecipeCardLayout`). Hinweise bleiben eigene Zeilen
    /// (abgewählte Zutat, Ernährung, Allergie), ohne Rot.
    var body: some View {
        RecipeCardLayout(
            title: idea.title,
            meta: RecipeCardLayout.meta(minutes: idea.minutes,
                                        uses: RescueOrder.uses(idea.uses, urgent: urgent, language: AppLanguage.current)),
            pills: Self.pills(rescues: rescuesUrgent, missing: needs.toBuy, have: needs.have, total: needs.total),
            notices: notices
        )
    }

    private var notices: [(text: String, symbol: String)] {
        var out: [(text: String, symbol: String)] = []
        if !usesRemoved.isEmpty {
            out.append((text: T("recipe.usesRemoved", usesRemoved.joined(separator: ", ")), symbol: "minus.circle"))
        }
        if !dietConflicts.isEmpty {
            out.append((text: T("recipe.dietWarn", dietConflicts.joined(separator: ", ")), symbol: RecipeCardLayout.warningSymbol))
        }
        if !allergyHits.isEmpty {
            let names: String = allergyHits.map { T("q.allergies.\($0)") }.joined(separator: ", ")
            out.append((text: T("recipe.allergyWarn", names), symbol: RecipeCardLayout.warningSymbol))
        }
        return out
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
        .frame(minHeight: 44)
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
    /// Lauf 22 (AD12): eigenes Foto (nicht bei Beispieldaten) füllt die Fläche; ohne Foto die Zeichnung mit „Symbolbild“.
    var photo: UIImage?

    static let slots = 8
    // Lauf 22 (AD12): `photoSize` (Vorschaubild 44 pt oben links) entfällt; das Foto füllt die ganze Fläche.
    /// Lauf 15 (P12): Höhe der Schilder oben rechts („Symbolbild“, „+2“).
    static let tagHeight: CGFloat = 20
    /// Lauf 23 (AF9): Namensschilder einzeilig, alle gleich hoch (22 pt), Innenrand 6 pt.
    static let nameTagHeight: CGFloat = 22
    static let tagPadding: CGFloat = 6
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

    /// Lauf 25 (AJ8): Bildstreifen 110 pt hoch (vorher Regal im Seitenverhältnis 350 : 176, auf 374 pt Breite 188 pt) und
    /// ohne Namensschilder: Dieselben sechs Zutaten standen im Bild UND in der Zeitleiste darunter (doppelte Angabe), die
    /// Rezepte begannen erst unter dem Knopf (y 855). Die Namen stehen nur noch in der Zeitleiste. Weggelassen: Regal-
    /// Zeichnung `scene_fridge` im Ergebnis und die Namensschilder (`nameTagHeight`, `tagPadding` bleiben als Maße).
    static let bandHeight: CGFloat = 110
    static let showsNameTags: Bool = false
    /// Lauf 25 (AJ9): Schild „Symbolbild“ 12 pt halbfett (vorher 11 pt auf 92 % Weiß, im Bild kaum lesbar), Tinte auf
    /// voll deckender Karte mit feiner Linie: 16:1. Getestet.
    static let symbolTagPointSize: CGFloat = 12
    static let symbolTagFont: Font = .caption.weight(.semibold)

    /// Lauf 25 (AJ8): Größe der Bildchen im Streifen: höchstens halbe Streifenhöhe, alle in eine Reihe.
    static func pictureSize(width: CGFloat, count: Int) -> CGFloat {
        let shown: CGFloat = CGFloat(max(min(count, slots), 1))
        return max(min(bandHeight * 0.5, (width - 24) / shown - 8), 20)
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let shown: [Ingredient] = Array(ingredients.prefix(Self.slots))
            let size: CGFloat = Self.pictureSize(width: w, count: shown.count)
            let shelf: CGFloat = h * 0.62 + size / 2 + 4
            ZStack(alignment: .topLeading) {
                Kitchen.pictureGround
                // Lauf 25 (AJ8): eine Bodenlinie als Regal statt der ganzen Regal-Zeichnung.
                Rectangle()
                    .fill(Kitchen.timeline)
                    .frame(width: w - 24, height: 2)
                    .position(x: w / 2, y: shelf)
                HStack(spacing: 0) {
                    ForEach(Array(shown.enumerated()), id: \.offset) { _, item in
                        // Lauf 18 (V11): ohne Haken-Siegel; Lauf 25 (AJ8): ohne Namensschild (Name in der Zeitleiste).
                        FoodPicture(name: item.name, category: item.category, size: size)
                            .opacity(excluded.contains(item.name) ? 0.35 : 1)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 12)
                .frame(width: w)
                .position(x: w / 2, y: h * 0.62)
                // Lauf 22 (AD12): Das kleine Vorschaubild oben links (44 pt) entfällt; ein eigenes Foto füllt jetzt die
                // ganze Fläche (`overlay` unten).
                // Lauf 15 (P12): oben rechts immer das Schild „Symbolbild“: Das Bild ist eine Zeichnung, nicht das, was
                // die Kamera gesehen hat; so wirkt die KI-Schätzung nicht wie fest erkannte Wahrheit. Bei mehr als acht
                // Zutaten steht „+2“ daneben.
                HStack(spacing: 6) {
                    Text(T("result.scene.symbolic"))
                        .font(Self.symbolTagFont)
                        .foregroundStyle(Kitchen.ink)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .frame(height: Self.tagHeight)
                        .background(Kitchen.surface, in: Capsule())
                        .overlay { Capsule().strokeBorder(Kitchen.line, lineWidth: 1) }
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
        .frame(height: Self.bandHeight)
        // Lauf 22 (AD12): Gibt es ein eigenes Foto, zeigt das Ergebnis es groß über der ganzen Fläche (der „Das ist mein
        // Kühlschrank“-Moment). Die Zeichnung mit „Symbolbild“ bleibt nur ohne Foto (Beispieldaten, Bildschirmfotos).
        .overlay {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ingredients.filter { !excluded.contains($0.name) }.map(\.name).joined(separator: ", "))
    }
}
