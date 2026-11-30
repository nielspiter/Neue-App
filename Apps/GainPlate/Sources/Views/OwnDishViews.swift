import SwiftUI
import SwiftData
import PhotoCore

/// „Meine Gerichte“ im Blatt „Schnell eintragen“: eine Portion mit einem Tipp, neues Gericht anlegen.
struct OwnDishSection: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \OwnDish.created, order: .reverse) private var dishes: [OwnDish]
    let onAdd: (Meal) -> Void

    var body: some View {
        Section {
            ForEach(dishes) { dish in
                Button {
                    onAdd(dish.portionMeal())
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(dish.name)
                            Text(T("dish.portionOf", "\(dish.portions)")).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(dish.perPortion.kcal.whole) kcal · \(dish.perPortion.protein.whole) g")
                            .foregroundStyle(.secondary).font(.subheadline).monospacedDigit()
                    }
                }
                .foregroundStyle(.primary)
            }
            .onDelete { offsets in
                for index in offsets { context.delete(dishes[index]) }
                try? context.save()
            }
            NavigationLink {
                OwnDishEditor()
            } label: {
                Label(T("dish.new"), systemImage: "plus")
            }
        } header: {
            Text(T("dish.title"))
        } footer: {
            if dishes.isEmpty { Text(T("dish.empty")) }
        }
    }
}

/// Gericht aus Zutaten anlegen: Zutaten über Strichcode, Suche oder eigene Zahlen, dann Anzahl der Portionen.
struct OwnDishEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme

    @State private var name = ""
    @State private var portions = 2
    @State private var items: [MealItem] = []
    @State private var manualName = ""
    @State private var manualGrams: Double?
    @State private var manualKcal: Double?
    @State private var manualProtein: Double?

    private var total: Nutrients { OwnDishMath.total(items) }
    private var portion: Nutrients { OwnDishMath.portion(items, portions: portions) }

    var body: some View {
        Form {
            Section {
                TextField(T("dish.name"), text: $name)
                Stepper(value: $portions, in: 1...12) {
                    LabeledContent(T("dish.portions"), value: "\(portions)")
                }
            }
            Section {
                if items.isEmpty {
                    Text(T("dish.noItems")).foregroundStyle(.secondary)
                }
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            Text("\(item.grams.whole) g").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(item.kcal.whole) kcal · \(item.protein.whole) g").font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                    }
                }
                .onDelete { items.remove(atOffsets: $0) }
            } header: {
                Text(T("dish.items"))
            }
            FoodLookupSection { product, grams in
                let a = product.amount(grams: grams)
                items.append(MealItem(name: product.displayName, grams: grams, kcal: a.kcal, protein: a.protein, carbs: a.carbs, fat: a.fat))
                Haptics.tick()
            }
            Section(T("dish.manual")) {
                TextField(T("dish.manual.name"), text: $manualName)
                TextField(T("dish.manual.grams"), value: $manualGrams, format: .number).keyboardType(.decimalPad)
                TextField(T("dish.manual.kcal100"), value: $manualKcal, format: .number).keyboardType(.decimalPad)
                TextField(T("dish.manual.protein100"), value: $manualProtein, format: .number).keyboardType(.decimalPad)
                Button(T("dish.manual.add")) {
                    items.append(OwnDishMath.item(name: manualName.isEmpty ? T("dish.manual.defaultName") : manualName,
                                                  grams: manualGrams ?? 0, kcal100: manualKcal ?? 0, protein100: manualProtein ?? 0))
                    manualName = ""; manualGrams = nil; manualKcal = nil; manualProtein = nil
                    Haptics.tick()
                }
                .disabled((manualGrams ?? 0) <= 0 || (manualKcal ?? 0) <= 0)
            }
            if !items.isEmpty {
                Section {
                    LabeledContent(T("dish.total"), value: "\(total.kcal.whole) kcal · \(total.protein.whole) g")
                    LabeledContent(T("dish.perPortion"), value: "\(portion.kcal.whole) kcal · \(portion.protein.whole) g")
                } footer: {
                    Text(T("dish.footer"))
                }
            }
        }
        .navigationTitle(T("dish.new"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.save")) {
                    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    context.insert(OwnDish(name: trimmed.isEmpty ? T("dish.defaultName") : trimmed, portions: portions, items: items))
                    try? context.save()
                    Haptics.success()
                    dismiss()
                }
                .disabled(items.isEmpty)
            }
        }
    }
}
