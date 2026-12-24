import SwiftUI
import PhotoCore

/// „Werte berichtigen“ zu einem gescannten Produkt: kcal, Eiweiß, Kohlenhydrate und Fett je 100 g (oder 100 ml).
/// Wird nur auf diesem iPhone gespeichert und nicht gesendet (Entscheidung des Inhabers 2.12.2026).
struct ProductCorrectionEditor: View {
    @Environment(\.dismiss) private var dismiss
    let product: FoodProduct
    let onSave: (Nutrients) -> Void

    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var carbs: Double?
    @State private var fat: Double?

    init(product: FoodProduct, onSave: @escaping (Nutrients) -> Void) {
        self.product = product
        self.onSave = onSave
        _kcal = State(initialValue: product.kcal100)
        _protein = State(initialValue: product.protein100)
        _carbs = State(initialValue: product.carbs100)
        _fat = State(initialValue: product.fat100)
    }

    private var values: Nutrients {
        Nutrients(kcal: kcal ?? 0, protein: protein ?? 0, carbs: carbs ?? 0, fat: fat ?? 0)
    }

    private var valid: Bool { kcal != nil && ProductCorrections.isPlausible(values) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(product.displayName).font(.headline)
                    field(T("macro.kcal"), unit: "kcal", value: $kcal)
                    field(T("macro.protein"), unit: "g", value: $protein)
                    field(T("macro.carbs"), unit: "g", value: $carbs)
                    field(T("macro.fat"), unit: "g", value: $fat)
                } header: {
                    Text(T("pcorr.per100", product.unit.symbol))
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        if !valid {
                            Text(T("pcorr.invalid"))
                        }
                        Text(T("pcorr.footer"))
                    }
                }
            }
            .navigationTitle(T("pcorr.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("pcorr.save")) {
                        onSave(values)
                        dismiss()
                    }
                    .disabled(!valid)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func field(_ title: String, unit: String, value: Binding<Double?>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Color.surfaceSecondary)
        }
    }
}
