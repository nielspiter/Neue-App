import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis in zwei Schritten: erst „Stimmt das?“, dann die Rezepte, das mit der fälligsten Zutat zuerst.
struct FridgeResultView: View {
    private enum Step { case check, recipes }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }) private var pantry: [PantryItem]

    let scan: ScanResult<FridgeAnalysis>
    /// Schließen; optional zu einem Reiter wechseln.
    let onDone: (String?) -> Void

    @State private var step: Step
    /// Nicht vorhanden: abgewählt oder nur vermutet und noch nicht bestätigt.
    @State private var excluded: Set<String>
    @State private var extra: [Ingredient] = []
    @State private var newIngredient = ""
    @State private var isAdding = false
    @State private var didSave: Bool
    @State private var opened: SavedRecipe?
    @FocusState private var addFocused: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var bigWord: CGFloat = 41

    private let allergies: [String]
    private let diet: String?

    init(scan: ScanResult<FridgeAnalysis>, onDone: @escaping (String?) -> Void) {
        self.scan = scan
        self.onDone = onDone
        let answers = OnboardingStore.load()
        allergies = answers.list("allergies").filter { $0 != "none" }
        diet = answers["diet"]
        // Nach „neue Rezepte zu meiner Auswahl“ ist schon alles geprüft: gleich zu den Rezepten.
        let isSecondRound = !scan.corrections.isEmpty
        var start: Step = isSecondRound ? .recipes : .check
        #if DEBUG
        if UserDefaults.standard.string(forKey: "resultStep") == "recipes" { start = .recipes }
        #endif
        _step = State(initialValue: start)
        _didSave = State(initialValue: isSecondRound)
        let removed = (scan.corrections[T("result.refresh.notThere")] ?? "").split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
        _excluded = State(initialValue: isSecondRound ? Set(removed) : Self.unsure(scan.output))
    }

    private static func unsure(_ analysis: FridgeAnalysis) -> Set<String> {
        Set(analysis.ingredients.filter(\.isUnsure).map(\.name))
    }

    private var analysis: FridgeAnalysis { scan.output }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if !analysis.isFoodScene || analysis.recipes.isEmpty {
                nothingFound
            } else if step == .check {
                check
            } else {
                recipes
            }
        }
        .seite()
        .fullScreenCover(item: $opened) { recipe in
            RecipeDetailView(saved: recipe, onFinished: { onDone("fridge") }).schriftgrenze()
        }
        .onChange(of: analysis) { _, new in
            // Neue Vorschläge mit der geänderten Auswahl.
            extra = []
            if scan.corrections.isEmpty { excluded = Self.unsure(new) } else { step = .recipes }
        }
    }

    private var closeButton: some View {
        RunderKnopf(symbol: "xmark", label: T("common.close")) { onDone(didSave ? "fridge" : nil) }
            .padding(.leading, Kante.rand)
            .padding(.top, 8)
    }

    private var nothingFound: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                closeButton
                Brett().padding(.top, 96)
                Titel(text: T("result.none.title")).padding(.horizontal, Kante.rand).padding(.top, 24)
                Text(analysis.tip.isEmpty ? T("result.none.body") : analysis.tip)
                    .foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 8)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { mainButton(T("result.none.retake"), action: scan.retake) }
    }

    private func mainButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(KantenKnopf())
            .padding(.horizontal, Kante.rand)
            .padding(.vertical, 12)
            .background(Kante.grund)
            .weicherRand(isLarge)
            .overlay(alignment: .top) { if isLarge { Linie() } }
    }

    // MARK: Schritt 1, Stimmt das?

    /// Was zuerst weg muss, steht vorn. Selbst Ergänztes kommt ans Ende.
    private var sorted: [Ingredient] { analysis.ingredients.sorted { $0.useWithinDays < $1.useWithinDays } }
    private var due: [Ingredient] { sorted.filter { $0.useWithinDays <= 0 } }
    private var later: [Ingredient] { sorted.filter { $0.useWithinDays > 0 } + extra }
    private var chosen: [Ingredient] { (sorted + extra).filter { !excluded.contains($0.name) } }

    private var check: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    closeButton
                    Titel(text: analysis.ingredients.count == 1 ? T("result.check.title.one") : T("result.check.title", analysis.ingredients.count), size: 30)
                        .padding(.horizontal, Kante.rand)
                        .padding(.top, 16)
                    if scan.isDemo { BeispielZeile().padding(.horizontal, Kante.rand).padding(.top, 6) }
                }
                VStack(spacing: 0) {
                    ForEach(due + later, id: \.self) { row($0) }
                }
                .padding(.top, 10)
                addRow.padding(.horizontal, Kante.rand).padding(.top, 10)
                if needsNewRecipes {
                    Text(T("result.refresh.sub")).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Kante.rand)
                        .padding(.top, 8)
                }
            }
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            mainButton(chosen.isEmpty ? T("result.toRecipes") : T("result.put", chosen.count), action: confirm)
        }
    }

    private func row(_ item: Ingredient) -> some View {
        let isOn = !excluded.contains(item.name)
        return Button {
            Haptics.tick()
            if isOn { excluded.insert(item.name) } else { excluded.remove(item.name) }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                FachZeile(name: item.isUnsure ? item.name + "?" : item.name, rechts: Tage.kurz(item.useWithinDays), haken: isOn, gedimmt: !isOn,
                          brett: item == sorted.first ? Kante.brettDicke(tage: item.useWithinDays) : 1,
                          haupt: item == sorted.first ? 28 : nil,
                          rot: isOn && item.useWithinDays <= 0)
                if item.isUnsure {
                    Text(T("result.unsure.hint")).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, isLarge ? Kante.rand : 58)
                        .padding(.trailing, Kante.rand)
                        .padding(.vertical, 6)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(item))
        .accessibilityHint(T("result.check.hint"))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func spoken(_ item: Ingredient) -> String {
        var parts = [item.name]
        if !item.amount.isEmpty { parts.append(item.amount) }
        parts.append(Tage.lang(item.useWithinDays))
        if item.isUnsure { parts.append(T("result.unsure")) }
        return parts.joined(separator: ", ")
    }

    @ViewBuilder
    private var addRow: some View {
        if isAdding {
            HStack(spacing: 8) {
                TextField(T("result.check.add"), text: $newIngredient)
                    .focused($addFocused)
                    .submitLabel(.done)
                    .onSubmit(addIngredient)
                Button(action: addIngredient) {
                    Image(systemName: "plus").font(.body.weight(.semibold)).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(newIngredient.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel(T("fridge.add.button"))
            }
            .frame(minHeight: 48)
            .overlay(alignment: .bottom) { Linie() }
        } else {
            Button {
                isAdding = true
                addFocused = true
            } label: {
                Label(T("fridge.add"), systemImage: "plus")
                    .font(.body.weight(.semibold))
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func addIngredient() {
        let name = newIngredient.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        newIngredient = ""
        // Schon erkannt: nur anhaken statt doppelt eintragen.
        if let known = (sorted + extra).first(where: { Pantry.normalized($0.name) == Pantry.normalized(name) }) {
            excluded.remove(known.name)
            return
        }
        extra.append(Ingredient(name: name, amount: "", category: Pantry.category(forName: name), useWithinDays: 3))
    }

    /// Die Vorschläge passen nicht mehr: etwas ergänzt, sicher Erkanntes abgewählt oder Abgewähltes steckt in einem Rezept.
    private var needsNewRecipes: Bool {
        guard scan.canReanalyze else { return false }
        if !extra.isEmpty { return true }
        return analysis.ingredients.contains { item in
            guard excluded.contains(item.name) else { return false }
            return !item.isUnsure || analysis.recipes.contains { idea in idea.uses.contains { Pantry.matches($0, item.name) } }
        }
    }

    /// Was die KI beim neuen Vorschlag wissen muss. Schlüssel sind Beschriftungen, wie im Ergänzen-Blatt des Kerns.
    private var changes: [String: String] {
        var changes: [String: String] = [:]
        if !excluded.isEmpty { changes[T("result.refresh.notThere")] = excluded.sorted().joined(separator: ", ") }
        if !extra.isEmpty { changes[T("result.refresh.alsoThere")] = extra.map(\.name).joined(separator: ", ") }
        return changes
    }

    private func confirm() {
        // Getipptes, das noch im Feld steht, zählt mit.
        addIngredient()
        addFocused = false
        if !chosen.isEmpty {
            let result = Pantry.merge(chosen, into: pantry)
            result.new.forEach { context.insert($0) }
            PantryActions.save(context)
            didSave = true
            Haptics.success()
        }
        if needsNewRecipes {
            scan.reanalyze(changes)
        } else {
            withAnimation(.easeInOut(duration: 0.25)) { step = .recipes }
        }
    }

    // MARK: Schritt 2, Rezepte

    /// Tage aus dem Kühlschrank (dort gilt auch ein selbst gesetztes Datum), ergänzt um das, was nur auf dem Foto ist.
    private var things: [Faellig] {
        let stored = pantry.map(\.faellig)
        let names = Set(stored.map { Pantry.normalized($0.name) })
        return stored + chosen.filter { !names.contains(Pantry.normalized($0.name)) }.map { Faellig(name: $0.name, days: $0.useWithinDays) }
    }

    /// Sperrfehler-Schutz: Rezepte gegen Ernährungsweise oder Allergie werden nicht gezeigt, nur gezählt.
    private func isSafe(_ idea: RecipeIdea) -> Bool {
        DietCheck.conflicts(in: idea, diet: diet).isEmpty && AllergyCheck.hits(in: idea, allergies: allergies).isEmpty
    }

    /// Rezepte mit verdorbenem Fleisch oder Fisch stehen zuletzt.
    private var ideas: [RecipeIdea] {
        let sorted = RecipeOrder.sorted(analysis.recipes.filter(isSafe), things)
        return sorted.filter { RecipeChoice.expired($0, items: pantry).isEmpty } + sorted.filter { !RecipeChoice.expired($0, items: pantry).isEmpty }
    }

    private var recipes: some View {
        let ideas = self.ideas
        let hidden = analysis.recipes.count - ideas.count
        let word = ideas.first.flatMap { RecipeOrder.rescued($0, things).first }
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head(word: word)
                if let first = ideas.first { hero(first, namesRescued: word == nil) }
                if ideas.count > 1 {
                    Text(T("result.or")).foregroundStyle(Kante.grau).padding(.horizontal, Kante.rand).padding(.top, 20)
                    others(Array(ideas.dropFirst()))
                }
                VStack(alignment: .leading, spacing: 14) {
                    if hidden > 0 { Warnung(text: hidden == 1 ? T("result.hidden.one") : T("result.hidden", hidden)) }
                    if !analysis.tip.isEmpty { Text(analysis.tip).font(.subheadline).foregroundStyle(Kante.grau) }
                    if scan.isDemo { BeispielZeile() }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Kante.rand)
                .padding(.top, 26)
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let first = ideas.first {
                cookBar(first)
            } else {
                mainButton(T("result.none.retake"), action: scan.retake)
            }
        }
    }

    /// Der Knopf nennt das Rezept. Bei großer Schrift steht der Name schon darüber, der Knopf bleibt kurz.
    @ViewBuilder
    private func cookBar(_ idea: RecipeIdea) -> some View {
        if isLarge {
            mainButton(T("recipe.start")) { opened = saved(idea) }
        } else {
            KochKnopf(rezept: idea.title, zusatz: T("recipe.start")) { opened = saved(idea) }
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
        }
    }

    /// Rot steht nur hinter dem Wort, das heute weg muss, und nur so hoch wie dessen Zeile.
    private func head(word: Faellig?) -> some View {
        let isDue = (word?.days ?? 1) <= 0
        let rot = Kante.rotBreite(gross: false)
        return VStack(alignment: .leading, spacing: 0) {
            closeButton
            Titel(text: word.map { Rettung.satz($0.name) } ?? T("result.recipes.title"))
                .padding(.horizontal, Kante.rand)
                .padding(.top, 16)
            if let word {
                if isDue, !isLarge {
                    KippWort(name: word.name, groesse: bigWord, kante: rot, hoechsterUeberstand: 95, grad: 0)
                        .padding(.vertical, 8)
                        .background(alignment: .trailing) { Kante.rot.frame(width: rot).accessibilityHidden(true) }
                        .padding(.top, 14)
                } else {
                    Text(word.name)
                        .font(.system(size: Kante.passend(word.name, bigWord, platz: Kante.breite - 2 * Kante.rand), weight: .semibold))
                        .tracking(-0.025 * bigWord)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Kante.rand)
                        .padding(.top, 22)
                        .padding(.bottom, 10)
                    if isDue {
                        Text(Tage.kurz(word.days)).font(.title3.weight(.semibold)).foregroundStyle(Color.white)
                            .padding(.horizontal, 12).padding(.vertical, 4).background(Kante.rot)
                            .padding(.leading, Kante.rand)
                            .padding(.bottom, 16)
                    }
                }
            } else {
                Color.clear.frame(height: 20)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Laut ist hier nur das Rot über dem Foto. Das Foto bleibt so flach, dass auch das zweite Gericht ganz auf die Seite passt.
    private func hero(_ idea: RecipeIdea, namesRescued: Bool) -> some View {
        Button { opened = saved(idea) } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Größte Schrift: Der Name des Gerichts braucht den Platz im ersten Bild.
                if !isLarge, let datei = Beispielbild.datei(idea) {
                    GerichtFoto(datei: datei, hoehe: 158)
                }
                Brett(farbe: Kante.tinte)
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(idea.title).wort(28, relativeTo: .title)
                        Text(RecipeOrder.line(idea, things, namesRescued: namesRescued)).foregroundStyle(Kante.grau)
                        warnings(idea)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    chevron.padding(.top, 10)
                }
                .padding(.horizontal, Kante.rand)
                .padding(.top, 18)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Zwei weitere Gerichte mit Foto stehen nebeneinander: So sind alle drei Vorschläge im ersten Bild. Sonst untereinander.
    @ViewBuilder
    private func others(_ ideas: [RecipeIdea]) -> some View {
        let photos = ideas.compactMap { Beispielbild.datei($0) }
        if !isLarge, ideas.count == 2, photos.count == 2 {
            HStack(alignment: .top, spacing: 12) {
                tile(ideas[0], datei: photos[0])
                tile(ideas[1], datei: photos[1])
            }
            .padding(.horizontal, Kante.rand)
            .padding(.top, 10)
        } else {
            ForEach(Array(ideas.enumerated()), id: \.element.id) { index, idea in row(idea, top: index == 0 ? 24 : 56) }
        }
    }

    private func tile(_ idea: RecipeIdea, datei: String) -> some View {
        Button { opened = saved(idea) } label: {
            VStack(alignment: .leading, spacing: 0) {
                GerichtFoto(datei: datei, hoehe: 84, klein: true)
                Brett(dicke: 1, farbe: Kante.tinte)
                VStack(alignment: .leading, spacing: 4) {
                    Text(idea.title).wort(18, weight: .regular)
                    Text(RecipeOrder.line(idea, things)).font(.subheadline).foregroundStyle(Kante.grau)
                    warnings(idea)
                }
                .padding(.top, 8)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func row(_ idea: RecipeIdea, top: CGFloat) -> some View {
        // Größte Schrift: ohne Foto, der Pfeil steht dann neben dem Namen, sonst neben der Zeile darunter.
        let datei = isLarge ? nil : Beispielbild.datei(idea)
        return Button { opened = saved(idea) } label: {
            VStack(alignment: .leading, spacing: 0) {
                if let datei {
                    HStack(alignment: .bottom, spacing: 12) {
                        Text(idea.title).wort(22, weight: .regular).multilineTextAlignment(.leading)
                            .padding(.leading, Kante.rand)
                            .padding(.bottom, 4)
                        Spacer(minLength: 0)
                        GerichtFoto(datei: datei, hoehe: 96, klein: true).frame(width: 150)
                    }
                    .padding(.top, top)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(idea.title).wort(22, weight: .regular).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        chevron
                    }
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 20)
                }
                Brett(dicke: 1, farbe: Kante.tinte)
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(RecipeOrder.line(idea, things)).font(.subheadline).foregroundStyle(Kante.grau)
                        warnings(idea)
                    }
                    if datei != nil {
                        Spacer(minLength: 0)
                        chevron
                    }
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Kante.rand)
                .padding(.top, 10)
            }
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right").font(.body.weight(.semibold)).foregroundStyle(Kante.grau).accessibilityHidden(true)
    }

    @ViewBuilder
    private func warnings(_ idea: RecipeIdea) -> some View {
        let removed = idea.uses.filter { use in excluded.contains { Pantry.matches(use, $0) } }
        if !removed.isEmpty { Warnung(text: T("recipe.usesRemoved", removed.joined(separator: ", "))) }
        let expired = RecipeChoice.expired(idea, items: pantry)
        if !expired.isEmpty { Warnung(text: T("recipe.expiredMeat", expired.map(\.name).joined(separator: ", "))) }
    }

    /// Öffnen = speichern, damit nichts verloren geht. Dasselbe offene Rezept wird nicht doppelt gespeichert.
    private func saved(_ idea: RecipeIdea) -> SavedRecipe {
        let title = idea.title
        let open = FetchDescriptor<SavedRecipe>(predicate: #Predicate { $0.title == title && $0.cookedAt == nil })
        if let stored = try? context.fetch(open).first {
            // Mengen und Schritte können sich beim neuen Vorschlag geändert haben.
            stored.ideaData = (try? JSONEncoder().encode(idea)) ?? stored.ideaData
            return stored
        }
        let recipe = SavedRecipe(idea: idea, photo: nil)
        context.insert(recipe)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        return recipe
    }
}
