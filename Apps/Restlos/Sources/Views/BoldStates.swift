import SwiftUI
import SwiftData
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für zwei Zustände: Kein Rezept passt zum Profil, und noch nichts gerettet.

/// Was die Seite „Kein Rezept passt“ sagt (getestet). Ausgeblendete Rezepte werden nie gezeigt, nur gezählt.
enum HiddenReasons {
    /// Was in den Rezepten gegen Ernährung oder Allergie spricht, ohne Doppeltes.
    static func found(_ recipes: [RecipeIdea], diet: String?, allergies: [String], language: String = AppLanguage.current) -> [String] {
        var words: [String] = []
        for recipe in recipes { words += DietCheck.conflicts(in: recipe, diet: diet, language: language) }
        for recipe in recipes {
            words += AllergyCheck.hits(in: recipe, allergies: allergies, language: language).map { T("q.allergies.\($0)") }
        }
        var result: [String] = []
        for word in words where !result.contains(where: { $0.lowercased() == word.lowercased() }) { result.append(word) }
        return result
    }

    /// Passt schon der Name einer Zutat nicht zum Profil? `false` heißt nur „am Namen nicht zu erkennen“, nie „passt“.
    static func leavesOut(_ name: String, recipes: [RecipeIdea], diet: String?, allergies: [String],
                          language: String = AppLanguage.current) -> Bool {
        let animal: [String] = recipes.flatMap(\.animalProducts).filter { Pantry.matches($0, name, language: language) }
        let alone = RecipeIdea(title: "", minutes: 0, difficulty: "easy", servings: 1, uses: [name], missing: [], steps: [],
                               kcalPerServing: 0, animalProducts: animal)
        return !RecipeSafety.isSafe(alone, diet: diet, allergies: allergies, language: language)
    }

    /// „Vegan, ohne Gluten“
    static func profile(diet: String?, allergies: [String]) -> String {
        var parts: [String] = []
        switch diet {
        case "vegan": parts.append(T("q.diet.vegan"))
        case "vegetarian": parts.append(T("q.diet.vegetarian"))
        default: break
        }
        let names: [String] = allergies.map { T("q.allergies.\($0)") }
        if !names.isEmpty { parts.append(T("result.refresh.without", names.joined(separator: ", "))) }
        return parts.joined(separator: ", ")
    }

    static func title(count: Int) -> String {
        count == 1 ? T("hidden.title.one") : T("hidden.title", count)
    }
}

/// Kein Rezept passt: warum, und was im Kühlschrank liegt, mit Markierung an dem, was nicht zum Profil passt.
struct HiddenRecipesHead: View {
    let ingredients: [Ingredient]
    let recipes: [RecipeIdea]
    let diet: String?
    let allergies: [String]
    @Environment(\.dynamicTypeSize) private var typeSize

    init(ingredients: [Ingredient], recipes: [RecipeIdea], diet: String?, allergies: [String]) {
        self.ingredients = ingredients
        self.recipes = recipes
        self.diet = diet
        self.allergies = allergies
    }

    /// Höchstens drei Böden; der Rest steht darunter in der Liste mit den Tagen.
    static let most: Int = 9
    private static let columns: Int = 3

    private var perRow: Int { typeSize.isAccessibilitySize ? 1 : Self.columns }
    private var shown: [Ingredient] { Array(ingredients.prefix(Self.most)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(HiddenReasons.title(count: recipes.count))
                    .font(Kitchen.titleMedium)
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                let words: [String] = HiddenReasons.found(recipes, diet: diet, allergies: allergies)
                if !words.isEmpty {
                    Text(T("hidden.found", words.joined(separator: ", ")))
                        .font(.body)
                        .foregroundStyle(Kitchen.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if !shown.isEmpty { shelves }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("hidden.profile", HiddenReasons.profile(diet: diet, allergies: allergies)))
                    .foregroundStyle(Kitchen.ink)
                if !allergies.isEmpty {
                    Label(T("hidden.allergy"), systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Kitchen.ink)
                }
            }
            .font(.subheadline)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var shelves: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("hidden.shelf"))
                .font(.headline)
                .foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(stride(from: 0, to: shown.count, by: perRow)), id: \.self) { start in
                row(Array(shown[start..<min(start + perRow, shown.count)]))
            }
            VStack(alignment: .leading, spacing: 2) {
                if ingredients.count > shown.count { Text(T("hidden.more", ingredients.count - shown.count)) }
                Text(T("hidden.marked"))
            }
            .font(.footnote)
            .foregroundStyle(Kitchen.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard()
    }

    private func row(_ items: [Ingredient]) -> some View {
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in cell(item) }
                ForEach(items.count..<max(perRow, items.count), id: \.self) { _ in
                    Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                }
            }
            BoldPlank(isToday: false, depth: 8)
        }
    }

    private func cell(_ item: Ingredient) -> some View {
        let isOut: Bool = HiddenReasons.leavesOut(item.name, recipes: recipes, diet: diet, allergies: allergies)
        return VStack(spacing: 4) {
            if isOut {
                Label(T("hidden.out"), systemImage: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Kitchen.today)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Kitchen.todayGround, in: Capsule())
            }
            FoodPicture(name: item.name, category: item.category, size: 54, isPhoto: true)
                .opacity(isOut ? 0.5 : 1)
            Text(item.name)
                .font(.footnote.weight(.medium))
                .foregroundStyle(isOut ? Kitchen.secondary : Kitchen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Fester Knopf für neue Rezepte aus demselben Foto; geht das nicht mehr, ein neues Foto.
struct HiddenRecipesDock: View {
    let canRetry: Bool
    let onRetry: () -> Void
    let onRetake: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button {
                Haptics.tap()
                if canRetry { onRetry() } else { onRetake() }
            } label: {
                Text(canRetry ? T("result.hidden.retry") : T("result.none.retake"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(KitchenPrimaryButtonStyle())
            .accessibilityIdentifier("hidden.retry")
            if canRetry {
                Text(T("hidden.free"))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, Kitchen.edge)
        .padding(.top, KitchenButtonDock.gap)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background { KitchenButtonDock() }
    }
}

extension View {
    func hiddenRecipesDock(canRetry: Bool, onRetry: @escaping () -> Void, onRetake: @escaping () -> Void) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            HiddenRecipesDock(canRetry: canRetry, onRetry: onRetry, onRetake: onRetake)
        }
    }

    /// „Rückgängig“ auf „Gerettet“, nur in der neuen Gestaltung.
    func rescueUndoBar(_ isShown: Bool) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if isShown { UndoBar() }
        }
    }
}

/// Womit man anfangen kann, solange noch nichts gerettet ist (getestet): das Dringendste zuerst, nie Abgelaufenes.
enum FirstRescue {
    static func items(_ pantry: [PantryItem], now: Date = .now) -> [PantryItem] {
        let open: [PantryItem] = pantry.filter { $0.isOpen && $0.daysLeft(now: now) >= 0 }
        return Array(open.sorted { $0.useBy < $1.useBy }.prefix(3))
    }

    static func dayText(_ days: Int) -> String {
        switch days {
        case ...0: return T("timeline.today") + " · " + T("timeline.estimated")
        case 1: return T("timeline.tomorrow") + " · " + T("timeline.estimated")
        default: return T("days.n", days)
        }
    }

    /// Nur für Bildschirmfotos: `-seedDemo YES -shotRescued none` zeigt „Gerettet“ ohne Gerettetes, ohne etwas zu ändern.
    static func isShot(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: "seedDemo") && defaults.string(forKey: "shotRescued") == "none"
    }
}

/// „Gerettet“ am Anfang: der Ring mit dem Dringendsten in der Mitte und der Knopf, der ihn füllt.
struct FirstRescueCard: View {
    let items: [PantryItem]
    let goal: Int
    let onEaten: (PantryItem) -> Void
    let onScan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 14) {
                if let first = items.first { start(first) } else { empty }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .kitchenCard()
            if items.count > 1 {
                TimelineCard {
                    ForEach(Array(items.dropFirst().enumerated()), id: \.element.persistentModelID) { index, item in
                        if index > 0 { TimelineSeparator() }
                        row(item)
                    }
                }
            }
            if !items.isEmpty {
                Text(T("rescue.first.goal", goal))
                    .font(.subheadline)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func start(_ item: PantryItem) -> some View {
        FirstRescueRing(goal: goal) { FoodPicture(name: item.name, category: item.category, size: 84, isPhoto: true) }
        VStack(spacing: 4) {
            Text(T("rescue.first.title", item.name))
                .font(Kitchen.titleMedium)
                .foregroundStyle(Kitchen.ink)
                .accessibilityAddTraits(.isHeader)
            Text(FirstRescue.dayText(item.daysLeft()))
                .font(.subheadline)
                .foregroundStyle(Kitchen.secondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        Button { onEaten(item) } label: {
            Label(T("rescue.first.yes"), systemImage: "checkmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(Kitchen.onSaved)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: Kitchen.buttonHeight)
                .background(Kitchen.saved, in: RoundedRectangle(cornerRadius: Kitchen.buttonHeight / 2, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("rescue.first")
    }

    @ViewBuilder
    private var empty: some View {
        Image(EmptyFridgeView.sceneAsset)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: EmptyFridgeView.sceneHeight)
            .accessibilityHidden(true)
        Text(T("rescue.first.none"))
            .font(.body)
            .foregroundStyle(Kitchen.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        Button(action: onScan) {
            Label(T("scan.title"), systemImage: "camera")
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .buttonStyle(KitchenPrimaryButtonStyle())
    }

    private func row(_ item: PantryItem) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                info(item)
                eaten(item).padding(.trailing, 14)
            }
            VStack(alignment: .leading, spacing: 0) {
                info(item)
                eaten(item).padding(.horizontal, 14).padding(.bottom, 10)
            }
        }
    }

    private func info(_ item: PantryItem) -> some View {
        TimelineItemRow(name: item.name, category: item.category, note: FirstRescue.dayText(item.daysLeft()))
            .accessibilityElement(children: .combine)
    }

    private func eaten(_ item: PantryItem) -> some View {
        Button { onEaten(item) } label: {
            Text(T("rescue.first.eaten"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.savedText)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Kitchen.savedFill, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rescue.first.eaten") + ": " + item.name)
    }
}

/// Ring aus so vielen Feldern wie das Monatsziel; das erste ist blassgrün, es ist als Nächstes dran. Reine Zeichnung.
struct FirstRescueRing<Picture: View>: View {
    let goal: Int
    let picture: Picture

    init(goal: Int, @ViewBuilder picture: () -> Picture) {
        self.goal = goal
        self.picture = picture()
    }

    private static var width: CGFloat { 14 }

    var body: some View {
        // Bei sehr großen Zielen wären die Felder nur noch Punkte.
        let count: Int = min(max(goal, 1), 40)
        let part: Double = 1 / Double(count)
        let gap: Double = count > 1 ? part * 0.18 : 0
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                let from: Double = Double(index) * part + gap / 2
                let to: Double = Double(index + 1) * part - gap / 2
                Circle()
                    .trim(from: CGFloat(from), to: CGFloat(to))
                    .stroke(index == 0 ? Kitchen.saved.opacity(0.5) : Kitchen.savedFill, style: StrokeStyle(lineWidth: Self.width))
                    .rotationEffect(.degrees(-90))
            }
            picture
        }
        .padding(Self.width / 2)
        .frame(width: 156, height: 156)
        .accessibilityHidden(true)
    }
}
