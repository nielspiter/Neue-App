import SwiftUI
import SwiftData
import PhotoCore

/// GP-0131 (Nr. 74, nur Stufe 2): Abschnitt „Menge“ im Eintrag-Detail mit Umschalter Portion / g / oz und Zahlfeld.
/// Ändert über die vorhandenen Wege (`Meal.setAmount`, `Meal.scaleAmount`), „Rückgängig“ in der einen Leiste.
struct Z2EntryAmountSection: View {
    @Environment(\.modelContext) private var context
    @Bindable var meal: Meal
    /// Menge beim Öffnen des Details (Bezug für „Portion“ bei Einträgen in g oder ml).
    let gramsAtOpen: Double?

    @AppStorage(Z2EntryAmount.unitStorageKey) private var unitRaw = Z2EntryAmount.Unit.portion.rawValue
    @State private var field: Double?
    @FocusState private var focused: Bool

    private var isLiquid: Bool { meal.unit == "ml" || meal.name.contains(" ml)") }
    private var units: [Z2EntryAmount.Unit] { Z2EntryAmount.units(amountGrams: meal.amountGrams, isLiquid: isLiquid) }
    private var unit: Z2EntryAmount.Unit {
        let chosen = Z2EntryAmount.Unit(rawValue: unitRaw) ?? .portion
        return units.contains(chosen) ? chosen : .portion
    }
    private var portions: Double {
        Z2EntryAmount.portions(storedAmount: meal.amount, storedUnit: meal.unit, grams: meal.amountGrams,
                               gramsAtOpen: gramsAtOpen)
    }
    private var shownValue: Double? { Z2EntryAmount.shown(unit, grams: meal.amountGrams, portions: portions) }

    private func unitTitle(_ u: Z2EntryAmount.Unit) -> String {
        u == .grams && isLiquid ? "ml" : T(u.titleKey)
    }

    var body: some View {
        Section {
            if units.count > 1 {
                Picker(T("gp131.entry.amount"), selection: Binding(get: { unit.rawValue }, set: { unitRaw = $0 })) {
                    ForEach(units) { u in Text(unitTitle(u)).tag(u.rawValue) }
                }
                .pickerStyle(.segmented)
                .frame(minHeight: Z2EntryAmount.minTap)
            }
            Z2TwoPart(minGap: 8) {
                Text(T("gp131.entry.field"))
            } trailing: {
                HStack {
                    // Kein eigenes „ca.“ hier: es steht auf dieser Seite schon am Schätzwert (Regel P3).
                    TextField(shownValue.map { Z2EntryAmount.text($0, unit: unit) } ?? "1", value: $field,
                              format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(minWidth: 70, minHeight: Z2EntryAmount.minTap)
                        .fixedSize()
                        .focused($focused)
                        .accessibilityLabel(T("gp131.entry.field") + ", " + unitTitle(unit))
                    Text(unitTitle(unit)).foregroundStyle(Color.surfaceSecondary)
                }
            }
            if focused || field != nil {
                Button(T("gp131.entry.apply")) { apply() }
                    .frame(minHeight: Z2EntryAmount.minTap, alignment: .leading)
            }
        } header: {
            Text(T("gp131.entry.amount"))
        } footer: {
            if unit == .portion && meal.unit != "portion" && meal.amountGrams != nil {
                Text(T("gp131.entry.portionNote"))
            }
        }
        .onChange(of: unitRaw) { _, _ in field = nil }
        .onChange(of: focused) { _, isFocused in
            if !isFocused { apply() }
        }
        .onDisappear(perform: apply)
    }

    /// Erst eine echte Änderung rechnet um; „Rückgängig“ bringt den Stand davor zurück.
    private func apply() {
        defer { field = nil }
        guard let factor = Z2EntryAmount.factor(unit, entered: field, grams: meal.amountGrams, portions: portions)
        else { return }
        let before = MealSnapshot(meal)
        Z2Motion.change(.snappy) {
            if let grams = meal.amountGrams {
                meal.setAmount(grams: grams * factor)
            } else {
                meal.scaleAmount(by: factor)
            }
        }
        EntryService(context: context).save()
        Haptics.tick()
        UndoBar.mealAmountChanged(meal, before: before)
    }
}
