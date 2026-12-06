import SwiftUI
import SwiftData
import PhotoCore

/// GP-0108 (D278): „Gespeichert“ (in Stufe 2 „Gemerkt“) als Karten. Gemerkte Mahlzeiten und eigene Lebensmittel stehen je als
/// Karte mit Kalorien und den drei Nährwerten, mit Löschen (Rückgängig in der einen Leiste, `UndoBar`) und, bei eigenen
/// Lebensmitteln, Bearbeiten im vorhandenen Editor (`OwnFoodEditor`). Werte kommen aus den vorhandenen Daten; im Schutzfall
/// und bei „wenige Zahlen“ (wie `OwnFoodsScreen`) stehen die Karten ohne Zahlen. Eine Schätzung zeigt „≈“ statt „ca.“, damit
/// „ca.“ nie mehr als einmal je Bildschirm steht. Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2`,
/// nie über den rohen Schlüssel. Stufe 1 und die alte Oberfläche bleiben unverändert. Rein rechnend, ohne Oberfläche.
enum Z2SavedCards {
    /// Nur neue Oberfläche und Stufe 2.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = NewSurface.testDefault,
                     stage2Fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults, fallback: fallback) && SurfaceStyle.isStage2(defaults: defaults, fallback: stage2Fallback)
    }

    /// Mindestgröße jeder Tippfläche.
    static let minTap: CGFloat = 44

    enum Kind: String, CaseIterable {
        case meal, food

        /// Abschnittstitel (Stufe-2-Fassungen mit „Gemerkt“).
        var titleKey: String { self == .meal ? "s2.ns.saved.meals" : "s2.ns.saved.foods" }
        /// Satz in der Rückgängig-Leiste nach dem Löschen.
        var removedKey: String { self == .meal ? Stage2Wording.key("ns.saved.removed", on: true) : "ns.own.foodRemoved" }
        /// Bearbeiten gibt es nur bei eigenen Lebensmitteln (vorhandener Editor); eine gemerkte Mahlzeit ändert man über die Menge.
        var canEdit: Bool { self == .food }
    }

    /// Die vier Werte einer Karte als fertige Texte.
    struct Values: Equatable {
        let kcal: String
        let protein: String
        let carbs: String
        let fat: String
        /// Ein Satz für VoiceOver, z. B. „600 kcal, Eiweiß 40 g, …“.
        func spoken(proteinLabel: String, carbsLabel: String, fatLabel: String) -> String {
            "\(kcal), \(proteinLabel) \(protein), \(carbsLabel) \(carbs), \(fatLabel) \(fat)"
        }
    }

    /// Sind Zahlen erlaubt? Wie in der Liste „Eigene Lebensmittel“: nur wenn der Zustand sie zeigt.
    static func showsValues(_ gate: GateState) -> Bool { ProtectionGate.showsNumbers(.entryValues, gate) }

    private static func grams(_ value: Double) -> String { "\(value.whole) g" }

    /// Gemerkte Mahlzeit: die Portion, wie gespeichert. Eine unbestätigte Schätzung (Foto, Text) steht gerundet mit „≈“.
    static func values(_ favorite: FavoriteMeal) -> Values {
        let origin = Meal.Origin(rawValue: favorite.source)
        let isEstimate: Bool = (origin == .photo || origin == .text) && !favorite.confirmed
        if isEstimate {
            return Values(kcal: "≈ " + Units.energyText(ApproxDisplay.kcal(favorite.kcal)),
                          protein: "≈ " + grams(ApproxDisplay.protein(favorite.protein)),
                          carbs: "≈ " + grams(favorite.carbs), fat: "≈ " + grams(favorite.fat))
        }
        return Values(kcal: Units.energyText(favorite.kcal), protein: grams(favorite.protein),
                      carbs: grams(favorite.carbs), fat: grams(favorite.fat))
    }

    /// Eigenes Lebensmittel: Werte je 100 g bzw. 100 ml (die Einheit steht auf der Karte), wie eingegeben.
    static func values(_ food: OwnFood) -> Values {
        Values(kcal: Units.energyText(food.kcal100), protein: grams(food.protein100),
               carbs: grams(food.carbs100), fat: grams(food.fat100))
    }

    /// Eine Zeile unter dem Namen, wenn keine Zahlen gezeigt werden: Herkunft des eigenen Lebensmittels, sonst nichts.
    static func calmNote(_ food: OwnFood) -> String { food.sourceNote }

    /// Reihenfolge der Abschnitte; leere Abschnitte entfallen.
    static func sections(mealCount: Int, foodCount: Int) -> [Kind] {
        var kinds: [Kind] = []
        if mealCount > 0 { kinds.append(.meal) }
        if foodCount > 0 { kinds.append(.food) }
        return kinds
    }
}

/// Die Karten im Reiter „Gespeichert“/„Gemerkt“ des Suchen-Blatts (nur Stufe 2). Alle Aktionen laufen über die Closures der
/// Suche, damit Eintragen, Löschen mit Rückgängig und Bearbeiten dieselbe Logik nutzen wie bisher.
struct Z2SavedCardsView: View {
    let meals: [FavoriteMeal]
    let foods: [OwnFood]
    let onChooseMeal: (FavoriteMeal) -> Void
    let onDeleteMeal: (FavoriteMeal) -> Void
    let onChooseFood: (OwnFood) -> Void
    let onEditFood: (OwnFood) -> Void
    let onDeleteFood: (OwnFood) -> Void

    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        let shows: Bool = Z2SavedCards.showsValues(gate)
        VStack(alignment: .leading, spacing: style.spacing.m) {
            ForEach(Z2SavedCards.sections(mealCount: meals.count, foodCount: foods.count), id: \.self) { kind in
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(T(kind.titleKey))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    switch kind {
                    case .meal:
                        ForEach(meals, id: \.persistentModelID) { meal in mealCard(meal, shows: shows) }
                    case .food:
                        ForEach(foods, id: \.persistentModelID) { food in foodCard(food, shows: shows) }
                    }
                }
            }
        }
    }

    // MARK: Karten

    private func mealCard(_ meal: FavoriteMeal, shows: Bool) -> some View {
        let values: Z2SavedCards.Values = Z2SavedCards.values(meal)
        return card(title: meal.name, values: shows ? values : nil, caption: nil, kind: .meal,
                    choose: { onChooseMeal(meal) }, edit: nil, delete: { onDeleteMeal(meal) })
    }

    private func foodCard(_ food: OwnFood, shows: Bool) -> some View {
        let values: Z2SavedCards.Values = Z2SavedCards.values(food)
        let caption: String = shows ? T("s2.ns.saved.per100", food.unit.symbol) : Z2SavedCards.calmNote(food)
        return card(title: food.displayName, values: shows ? values : nil, caption: caption, kind: .food,
                    choose: { onChooseFood(food) }, edit: { onEditFood(food) }, delete: { onDeleteFood(food) })
    }

    private func card(title: String, values: Z2SavedCards.Values?, caption: String?, kind: Z2SavedCards.Kind,
                      choose: @escaping () -> Void, edit: (() -> Void)?, delete: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Button(action: choose) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .z2WrapLine(3)
                        .multilineTextAlignment(.leading)
                    if let caption, !caption.isEmpty {
                        Text(caption)
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .multilineTextAlignment(.leading)
                    }
                    if let values { valueRow(values) }
                }
                .frame(maxWidth: .infinity, minHeight: Z2SavedCards.minTap, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken(title: title, values: values, caption: caption))
            .accessibilityHint(T("s2.ns.saved.chooseHint"))
            HStack(spacing: style.spacing.m) {
                if let edit {
                    Button(action: edit) {
                        Label(T("lib7.edit"), systemImage: "pencil")
                            .frame(minHeight: Z2SavedCards.minTap)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("s2.ns.saved.edit.a11y", title))
                }
                Button(role: .destructive, action: delete) {
                    Label(T("common.delete"), systemImage: "trash")
                        .frame(minHeight: Z2SavedCards.minTap)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("s2.ns.saved.delete.a11y", title))
                Spacer(minLength: 0)
            }
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// Vier Werte nebeneinander; bei großer Schrift untereinander (wächst mit).
    @ViewBuilder
    private func valueRow(_ v: Z2SavedCards.Values) -> some View {
        let cells: [(label: String, value: String)] = [
            (T("macro.kcal"), v.kcal), (T("macro.proteinShort"), v.protein),
            (T("macro.carbsShort"), v.carbs), (T("macro.fat"), v.fat)
        ]
        let stacked: Bool = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: style.spacing.xs))
                             : AnyLayout(HStackLayout(alignment: .top, spacing: style.spacing.m))
        layout {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                VStack(alignment: .leading, spacing: 2) {
                    Text(cell.value)
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundColor(style.primaryText.color)
                    Text(cell.label)
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                }
                .accessibilityHidden(true)
            }
        }
    }

    private func spoken(title: String, values: Z2SavedCards.Values?, caption: String?) -> String {
        var parts: [String] = [title]
        if let caption, !caption.isEmpty { parts.append(caption) }
        if let values {
            parts.append(values.spoken(proteinLabel: T("macro.protein"), carbsLabel: T("macro.carbs"), fatLabel: T("macro.fat")))
        }
        return parts.joined(separator: ", ")
    }
}
