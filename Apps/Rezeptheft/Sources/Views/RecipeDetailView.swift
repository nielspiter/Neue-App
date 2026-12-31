import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Rezeptseite: oben von Rand zu Rand die Zutaten in ihrer Menge (oder das eigene Foto), darunter Titel, Zeit und Herkunft. Ein Umschalter
/// zeigt Zutaten (mit Mengen für die gewählte Portionenzahl) oder die Schritte; unten fest Planen · Jetzt kochen.
struct RecipeDetailView: View {
    @Bindable var recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var entries: [PlanEntry]
    @Query private var listed: [ShoppingRecipe]
    @Query(sort: \Cookbook.sortIndex) private var cookbooks: [Cookbook]

    @State private var servings: Int
    @State private var units: UnitSystem = Prefs.units
    @State private var showPlan = false
    @State private var cooking = false
    @State private var editing = false
    @State private var editDraft = RecipeDraft()
    @State private var editBooks: Set<UUID> = []
    @State private var pickBooks = false
    @State private var confirmDelete = false
    @State private var deleted = false
    @State private var saveFailed = false
    @State private var showToList = false
    @State private var pickPhoto = false
    @State private var removingPhoto = false
    /// Umschalter: Zutaten oder Schritte.
    @State private var showSteps: Bool
    /// Abgehakte Zutaten (nur solange die Seite offen ist, nicht gespeichert).
    @State private var ticked: Set<Int> = []

    /// `servings`: Portionen aus dem Plan; sonst die des Rezepts.
    init(recipe: SavedRecipe, servings: Int? = nil, showSteps: Bool = false) {
        _showSteps = State(initialValue: showSteps)
        _recipe = Bindable(wrappedValue: recipe)
        _servings = State(initialValue: max(1, servings ?? recipe.servings))
    }

    private var large: Bool { typeSize.isAccessibilitySize }
    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }
    /// Alle Zeilen mit Zwischenüberschriften: Die Stelle ist die in `recipe.ingredients` (Haken, Einkauf).
    private var lines: [IngredientLine] {
        recipe.ingredientRows.map { IngredientFormat.display($0, factor: factor, units: units) }
    }

    /// Steht das Rezept (ohne Plan) auf der Einkaufsliste dieser Woche?
    private var onList: Bool {
        ShoppingBuilder.extras(listed, weekStart: nav.thisWeek).contains { $0.recipeID == recipe.id }
    }

    private var bookSelection: Binding<Set<UUID>> {
        Binding(get: { Set(recipe.cookbookIDs) }, set: { recipe.cookbookIDs = Array($0) })
    }

    var body: some View {
        GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BildKopf(zutaten: recipe.zutaten, foto: recipe.photo, factor: factor, top: top, knoepfe: 0,
                             height: top + (proxy.size.width * (large ? 0.3 : (recipe.photo == nil ? 0.43 : 0.62))).rounded())
                    VStack(alignment: .leading, spacing: 0) {
                        header
                        // Sehr große Schrift: Die Knöpfe stehen oben und rollen mit, unten bleibt der ganze Platz für den Text.
                        if large { actionButtons.padding(.top, 16) }
                        switcher
                            .padding(.top, 14)
                        if showSteps {
                            steps.padding(.top, 14)
                        } else {
                            ingredients.padding(.top, 10)
                            toListButton
                        }
                        note
                            .padding(.top, 28)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .rollEnde()
                .padding(.bottom, 32)
            }
            .scrollClipDisabled()
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBg()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Zwei weiße Kreise wie auf Start und beim Kochen; iOS fasste sie sonst zu einer gelb durchscheinenden Kapsel zusammen.
            if #available(iOS 26, *) {
                ToolbarItem(placement: .topBarTrailing) { shareButton }.sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) { menu }.sharedBackgroundVisibility(.hidden)
            } else {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    shareButton
                    menu
                }
            }
        }
        .festerFuss {
            if !large { actionBar }
        }
        .fotoWahl(for: recipe, isPresented: $pickPhoto, removing: $removingPhoto)
        .sheet(isPresented: $showToList) {
            AddToShoppingSheet(recipe: recipe, servings: servings, preSkipped: ticked)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showPlan) {
            PlanRecipeSheet(recipe: recipe)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $cooking) {
            CookModeView(recipe: recipe, servings: servings, units: units)
        }
        .sheet(isPresented: $editing) {
            NavigationStack {
                ReviewRecipeView(draft: $editDraft, books: $editBooks, dishKey: recipe.id.uuidString,
                                 isNew: false, isSaving: false,
                                 onCancel: { editing = false },
                                 onSave: saveEdit)
            }
            .tint(Palette.ink)
            // Änderungen nicht durch Wischen verlieren.
            .interactiveDismissDisabled(editDraft != recipe.draft || editBooks != Set(recipe.cookbookIDs))
            .saveFailedAlert(isPresented: $saveFailed)
        }
        .sheet(isPresented: $pickBooks, onDismiss: {
            if !context.sichern() { nav.saveFailed = true }
        }) {
            CookbookPicker(selection: bookSelection)
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete.confirm"), role: .destructive) { deleteRecipe() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(verbatim: recipe.title + "\n" + T("detail.delete.message"))
        }
    }

    private var shareButton: some View {
        ShareLink(item: RecipeText.text(recipe, servings: servings, units: units)) {
            toolbarIcon("square.and.arrow.up")
        }
        .accessibilityLabel(T("detail.share"))
    }

    /// Symbol in der Navigationsleiste auf dem Bild, auf einem weißen Kreis.
    private func toolbarIcon(_ symbol: String) -> some View {
        // Das Bild bleibt auch im Dunklen hell, darum sind Kreis und Symbol dort dieselben.
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.black)
            .frame(width: 44, height: 44)
            .background(Circle().fill(Color.white))
            .contentShape(Circle())
    }

    /// Kopf: Titel, „von Oma“, Zeit und Kochbuch, Quelle.
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            FittedTitle(recipe.title, lines: 4)
                .accessibilityAddTraits(.isHeader)
            if !recipe.person.isEmpty {
                Text(T("detail.from", recipe.person))
                    .font(Typo.bodyBold())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 5) {
                    if !metaParts.isEmpty {
                        Text(metaParts.joined(separator: " · ") + (hasSource ? " ·" : ""))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .lineLimit(1)
                            .fixedSize()
                    }
                    sourceLink.fixedSize()
                }
                VStack(alignment: .leading, spacing: 0) {
                    if !metaParts.isEmpty {
                        MetaZeile(metaParts)
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                    }
                    sourceLink
                }
            }
        }
    }

    /// Steht neben der Zeit noch eine Quelle?
    private var hasSource: Bool { sourceURL != nil || recipe.person.isEmpty }

    private var sourceURL: URL? {
        guard let raw = recipe.sourceURL, let url = URL(string: raw), url.scheme?.hasPrefix("http") == true else { return nil }
        return url
    }

    /// „Zutaten | 5 Schritte“.
    private var switcher: some View {
        Adaptive(spacing: 4) {
            switchButton(T("detail.ingredients"), steps: false)
            switchButton(TN("detail.steps.count", recipe.steps.count), steps: true)
        }
        .padding(4)
        .softFill(Palette.soft, radius: Look.smallRadius)
    }

    private func switchButton(_ title: String, steps: Bool) -> some View {
        let on = showSteps == steps
        return Button {
            Haptics.tick()
            showSteps = steps
        } label: {
            Text(title)
                .font(on ? Typo.bodyBold() : Typo.body())
                .foregroundStyle(on ? Palette.ink : Palette.subOnSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(on ? Palette.bg : Color.clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// „35 Min · Schnell & warm“.
    private var metaParts: [String] {
        var parts: [String] = []
        if let m = recipe.minutes { parts.append(T("common.minutes", m)) }
        if let book = bookName { parts.append(book) }
        return parts
    }

    /// Erstes Kochbuch, in dem das Rezept steht.
    private var bookName: String? {
        cookbooks.first { recipe.cookbookIDs.contains($0.id) }?.name
    }

    /// Quelle als Textlink („🔗 kuechenliebe.de“); ohne Link die kurze Herkunft.
    @ViewBuilder
    private var sourceLink: some View {
        if let url = sourceURL {
            Button {
                openURL(url)
            } label: {
                HStack(spacing: 4) {
                    Text(url.host?.replacingOccurrences(of: "www.", with: "") ?? T("detail.openLink"))
                        .lineLimit(1)
                        // Die Adresse bleibt lesbar: lieber kleiner als in der Mitte gekürzt.
                        .minimumScaleFactor(0.45)
                        .truncationMode(.middle)
                    Image(systemName: "arrow.up.right").font(.system(.caption2, design: .default, weight: .semibold))
                }
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.openLink"))
        } else if recipe.person.isEmpty {
            Text(recipe.originShort)
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
        }
    }

    /// „Menge für  − 4 Portionen +“ (große Tasten für die Küche).
    private var servingsControl: some View {
        MengenWahl(TN("common.servings", servings), less: T("detail.servings.less"), more: T("detail.servings.more"),
                   canLess: servings > 1, canMore: servings < 50, stretch: large,
                   onLess: { servings -= 1 }, onMore: { servings += 1 })
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 0) {
            Adaptive(spacing: 8) {
                Text(recipe.servingsKnown ? T("detail.amountFor") : T("detail.servings.unknown") + " " + T("detail.servings.add"))
                    .font(Typo.body())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(recipe.servingsKnown ? 1 : 6)
                    .minimumScaleFactor(0.7)
                if !typeSize.isAccessibilitySize, recipe.servingsKnown { Spacer(minLength: 4) }
                if recipe.servingsKnown { servingsControl }
            }
            .frame(minHeight: 48)
            // Untereinander brauchen die Knöpfe Luft zur Linie.
            .padding(.vertical, large ? 12 : 0)
            if recipe.servingsMaybeGuessed {
                Text(T("detail.servings.guessed"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
            if lines.isEmpty {
                Hairline()
                Text(T("detail.ingredients.none"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .padding(.vertical, 10)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                if line.isHeading {
                    ZutatZeile(line: line)
                        .padding(.top, 14)
                        .padding(.bottom, 6)
                } else {
                    Hairline()
                    ingredientRow(index, line: line)
                }
            }
        }
    }

    /// Zutaten, die der Schritt nennt, mit den Mengen der gewählten Portionen.
    private func needed(in step: String, from lines: [IngredientLine]) -> [IngredientLine] {
        let found = Set(StepIngredients.find(lines, in: step).map(\.raw))
        return lines.filter { found.contains($0.raw) }
    }

    /// „320 g Risottoreis · 1 Zwiebel · 40 g Butter“ unter dem Schritt.
    @ViewBuilder
    private func neededLine(_ needed: [IngredientLine]) -> some View {
        if !needed.isEmpty {
            // Menge und Name bleiben beisammen, umgebrochen wird nur zwischen zwei Zutaten.
            let parts = needed.map { line -> String in
                let text = IngredientFormat.full(line.kurzZeile)
                return large || text.count > 28 ? text : text.replacingOccurrences(of: " ", with: "\u{00A0}")
            }
            Text(parts.joined(separator: " · "))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Zutat antippen = abhaken (durchgestrichen); nur für diesen Besuch der Seite.
    private func ingredientRow(_ index: Int, line: IngredientLine) -> some View {
        let done = ticked.contains(index)
        return Button {
            Haptics.tick()
            if done { ticked.remove(index) } else { ticked.insert(index) }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                ZutatIcon(line.name.isEmpty ? line.raw : line.name, unit: line.unit, size: large ? 44 : 32, faded: done)
                VStack(alignment: .leading, spacing: 2) {
                    ZutatZeile(line: line, faded: done)
                    // Eine nicht sicher gelesene Zahl rechnet nicht mit und steht nie still da wie eine sichere.
                    if line.needsCheck {
                        Text(T("detail.check"))
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.leading, large ? 0 : 92)
                    }
                }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(done ? .isSelected : [])
        .accessibilityHint(T("detail.tick.hint"))
    }

    /// „Zum Einkauf ›“ (ohne Plan): öffnet die Auswahl mit Portionen und Zutaten.
    @ViewBuilder
    private var toListButton: some View {
        if !recipe.ingredients.isEmpty {
            Button {
                Haptics.tap()
                showToList = true
            } label: {
                HStack(spacing: 4) {
                    if onList {
                        Image(systemName: "checkmark").font(.system(.footnote, design: .default, weight: .semibold))
                    }
                    Text(onList ? T("detail.toList.done") : T("detail.toList"))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Image(systemName: "chevron.right").font(.system(.footnote, design: .default, weight: .semibold))
                }
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var steps: some View {
        let all = lines
        return VStack(alignment: .leading, spacing: 14) {
            if servings != recipe.servings, recipe.steps.contains(where: { StepAmounts.contains($0) }) {
                Text(TN("cook.textAmounts", recipe.servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)")
                        .font(Typo.section().monospacedDigit())
                        .foregroundStyle(Palette.ink)
                        .frame(minWidth: 24, alignment: .leading)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(StepHighlight.attributed(step))
                            .font(Typo.body())
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        neededLine(needed(in: step, from: all))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("detail.note"))
                .font(Typo.section())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            TextField(T("detail.note.placeholder"), text: $recipe.notes, axis: .vertical)
                .font(Typo.body())
                .lineLimit(2...8)
                .inputField(padding: 14)
                // Ohne Zurücknehmen: Der getippte Text bleibt stehen und wird beim nächsten Sichern noch einmal versucht.
                .onDisappear {
                    guard !deleted else { return }
                    do { try context.save() } catch { nav.saveFailed = true }
                }
        }
    }

    /// Unten fest: „Planen“ (hellgraue Kapsel) so breit wie sein Text, höchstens die Hälfte; „Jetzt kochen“ (schwarze Kapsel) füllt den Rest.
    /// Ohne `layoutPriority`: Der schwarze Knopf nimmt jede Breite an und ließe „Planen“ keinen Platz.
    private var actionBar: some View {
        actionButtons
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 10)
    }

    private var actionButtons: some View {
        HStack(spacing: 10) {
            Button {
                showPlan = true
            } label: {
                Text(T("detail.plan"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(SoftButtonStyle())
            Button {
                Haptics.tap()
                cooking = true
            } label: {
                Text(T("home.cookNow"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(FilledButtonStyle())
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var menu: some View {
        Menu {
            Picker(T("detail.units"), selection: $units) {
                Text(T("units.metric.short")).tag(UnitSystem.metric)
                Text(T("units.us.short")).tag(UnitSystem.us)
            }
            Button {
                editDraft = recipe.draft
                editBooks = Set(recipe.cookbookIDs)
                editing = true
            } label: {
                Label(T("detail.menu.edit"), systemImage: "pencil")
            }
            Button {
                pickBooks = true
            } label: {
                Label(T("detail.menu.books"), systemImage: "book.closed")
            }
            FotoMenuItems(recipe: recipe, onPick: { pickPhoto = true }, onRemove: { removingPhoto = true })
            Button(role: .destructive) {
                confirmDelete = true
            } label: {
                Label(T("detail.menu.delete"), systemImage: "trash")
            }
        } label: {
            toolbarIcon("ellipsis")
        }
        .accessibilityLabel(T("detail.menu"))
    }

    private func saveEdit() {
        let before = recipe.servings
        let wasKnown = recipe.servingsKnown
        recipe.apply(editDraft)
        if !wasKnown, recipe.servingsKnown {
            // Bisher unbekannt und im Ganzen eingeplant: Das bleibt ein ganzes Rezept.
            for entry in entries where entry.recipeID == recipe.id && entry.servings == before { entry.servings = recipe.servings }
            for entry in listed where entry.recipeID == recipe.id && entry.servings == before { entry.servings = recipe.servings }
        }
        recipe.cookbookIDs = Array(editBooks)
        // Scheitert es, wird die Änderung zurückgenommen; der Entwurf bleibt offen.
        guard context.sichern() else {
            saveFailed = true
            return
        }
        servings = recipe.servings
        Haptics.success()
        editing = false
    }

    private func deleteRecipe() {
        guard !deleted else { return }
        deleted = true
        let id = recipe.id
        let target = recipe
        let planned = entries.filter { $0.recipeID == id }
        let onLists = listed.filter { $0.recipeID == id }
        let context = context
        let nav = nav
        // Erst zurück zur Liste, dann löschen: die Seite greift so nie auf ein gelöschtes Rezept zu.
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            for entry in planned { context.delete(entry) }
            for entry in onLists { context.delete(entry) }
            context.delete(target)
            guard context.sichern() else {
                nav.saveFailed = true
                return
            }
            CookProgress.clear(id)
            CookTimers.shared.stopAll(recipeID: id)
        }
    }
}

/// Rezept einplanen: Tag (nächste zwei Wochen) und Mahlzeit wählen.
struct PlanRecipeSheet: View {
    let recipe: SavedRecipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var day: Date = Calendar.current.startOfDay(for: CoreClock.now)
    @State private var meal: Meal = Prefs.meals.contains(.dinner) ? .dinner : (Prefs.meals.first ?? .dinner)
    @State private var servings: Int
    @State private var saved = false
    @State private var saveFailed = false

    init(recipe: SavedRecipe) {
        self.recipe = recipe
        _servings = State(initialValue: recipe.plannedServings(household: Prefs.household))
    }

    private var days: [Date] {
        let start = Calendar.current.startOfDay(for: CoreClock.now)
        return (0..<14).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center, spacing: 14) {
                        RezeptBild(recipe: recipe, width: 72)
                        Text(recipe.title)
                            .titleStyle()
                    }
                    Kicker(T("plan.pick.day"))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(days, id: \.self) { d in
                                let on = Calendar.current.isDate(d, inSameDayAs: day)
                                Button {
                                    Haptics.tick()
                                    day = d
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(d.formatted(AppLanguage.dateStyle.weekday(.abbreviated)))
                                            .font(Typo.small())
                                        Text(d.formatted(AppLanguage.dateStyle.day()))
                                            .font(.system(.title3, design: .default, weight: on ? .semibold : .regular).monospacedDigit())
                                    }
                                    .foregroundStyle(Palette.ink)
                                    .padding(.horizontal, 6)
                                    .frame(minWidth: 52, minHeight: 64)
                                    .background(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .fill(Palette.bg))
                                    .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                                        .strokeBorder(on ? Palette.ink : Palette.line2, lineWidth: on ? 2 : Look.line))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(on ? .isSelected : [])
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                    Kicker(T("plan.pick.meal"))
                    Picker(T("plan.pick.meal"), selection: $meal) {
                        ForEach(Prefs.meals) { Text($0.title).tag($0) }
                    }
                    .modifier(MealPickerStyle(large: typeSize.isAccessibilitySize))
                    if recipe.servingsKnown {
                        MengenWahl(TN("common.servings", servings), less: T("detail.servings.less"), more: T("detail.servings.more"),
                                   canLess: servings > 1, canMore: servings < 50, stretch: true,
                                   onLess: { servings -= 1 }, onMore: { servings += 1 })
                    } else {
                        Text(T("detail.servings.unknown"))
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button {
                        add()
                    } label: {
                        Text(T("plan.pick.add"))
                    }
                    .buttonStyle(FilledButtonStyle())
                    .disabled(saved)
                }
                .padding(20)
            }
            .screenBg()
            .navigationTitle(T("detail.plan"))
            .navigationBarTitleDisplayMode(.inline)
            .saveFailedAlert(isPresented: $saveFailed)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .tint(Palette.ink)
    }

    private func add() {
        guard !saved else { return }
        saved = true
        context.insert(PlanEntry(day: day, meal: meal, recipeID: recipe.id, servings: servings))
        guard context.sichern() else {
            saved = false
            saveFailed = true
            return
        }
        Haptics.success()
        dismiss()
    }
}

/// Mahlzeiten als Segmente; bei sehr großer Schrift als Menü (Segmente schneiden den Text ab).
struct MealPickerStyle: ViewModifier {
    let large: Bool

    func body(content: Content) -> some View {
        if large { content.pickerStyle(.menu) } else { content.pickerStyle(.segmented) }
    }
}

/// Mengen im Schritt-Text hervorheben („in **10 g** Butter“): Zahl mit Einheit fett.
enum StepHighlight {
    private static let pattern = try? NSRegularExpression(
        pattern: "(?<![\\p{L}\\d])(?:\\d+(?:[.,/]\\d+)?|[½¼¾⅓⅔])(?:\\s?[–-]\\s?\\d+(?:[.,]\\d+)?)?"
            + "(?:\\s?(?:kg|g|mg|ml|cl|dl|l|EL|TL|Prisen?|Stück|cups?|tbsp|tsp|oz|lb)(?![\\p{L}]))?",
        options: []
    )

    static func attributed(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        guard let regex = pattern else { return result }
        let whole = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in regex.matches(in: text, options: [], range: whole) {
            guard let range = Range(match.range, in: text),
                  let target = Range<AttributedString.Index>(range, in: result) else { continue }
            result[target].inlinePresentationIntent = .stronglyEmphasized
        }
        return result
    }
}
