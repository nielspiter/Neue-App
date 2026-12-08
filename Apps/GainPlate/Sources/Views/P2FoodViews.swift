import SwiftUI
import PhotoCore

// Paket P2 „Lebensmittel-Daten“: Ansichten für Grundlebensmittel ohne Netz (Nr. 10), Symbole in Listen (Nr. 11),
// Nutri-Score (Nr. 12) und „Bei Open Food Facts ergänzen oder Fehler melden“ (Nr. 13).

/// Kleines Symbol vor einem Lebensmittel in Listen: grau, ohne Farbe, mit Namen der Gruppe für VoiceOver.
struct FoodIconView: View {
    let symbol: String
    let label: String

    var body: some View {
        Image(systemName: symbol)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(width: 24)
            .accessibilityLabel(label)
    }
}

/// Treffer aus den Grundlebensmitteln als eigener Abschnitt (Blatt „Eintragen“ › Suchen), vor Open Food Facts.
/// Sucht beim Tippen, nur auf dem iPhone.
struct BasicFoodSection: View {
    let query: String
    let onPick: (FoodProduct) -> Void

    var body: some View {
        let hits: [BasicFood] = BasicFoods.isEnabled ? BasicFoods.search(query) : []
        if !hits.isEmpty {
            Section {
                ForEach(hits) { food in
                    BasicFoodRow(food: food) { onPick(food.product()) }
                }
            } header: {
                Text(T("p2.basic.header"))
            } footer: {
                Text(T("p2.basic.footer"))
            }
        }
    }
}

/// Dieselben Treffer als Zeilen in einem vorhandenen Abschnitt (Zutaten-Suche bei eigenen Gerichten).
struct BasicFoodRows: View {
    let query: String
    var limit: Int = 5
    let onPick: (FoodProduct) -> Void

    var body: some View {
        ForEach(BasicFoods.isEnabled ? BasicFoods.search(query, limit: limit) : []) { food in
            BasicFoodRow(food: food) { onPick(food.product()) }
        }
    }
}

/// Zeile eines Grundlebensmittels: Symbol der Gruppe, Name, Werte für die übliche Menge, „+“.
struct BasicFoodRow: View {
    let food: BasicFood
    let onOpen: () -> Void

    var body: some View {
        let product: FoodProduct = food.product()
        let grams: Double = product.defaultGrams
        let amount: FoodProduct.Amount = product.amount(grams: grams)
        HStack(spacing: 8) {
            Button(action: onOpen) {
                HStack(spacing: 10) {
                    FoodIconView(symbol: food.group.symbol, label: food.group.title)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(product.name).foregroundStyle(.primary).lineLimit(2)
                        MacroLine(kcal: amount.kcal, protein: amount.protein, fat: amount.fat, carbs: amount.carbs)
                        Text(T("p2.basic.rowAmount", product.amountText(grams)))
                            .font(GPText.caption.font)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("log.product.hint"))
            QuickPlusButton(label: product.name, action: onOpen)
        }
    }
}

/// Unter den Nährwerten in der Mengen-Auswahl: Herkunft der Grundlebensmittel (USDA) oder bei Packungen aus Open Food
/// Facts der Nutri-Score (neutral, ohne Farbe) und der Knopf zur Produktseite. Tippen öffnet Safari; die App sendet
/// dabei selbst nichts.
struct P2ProductInfoSection: View {
    @Environment(\.openURL) private var openURL
    let product: FoodProduct

    var body: some View {
        if product.isBasicFood {
            Section {
                // Quelle samt Datenstand aus dem Kopf von BasicFoods.json (Messlatte Nr. 38).
                Label(BasicFoods.sourceLine(), systemImage: "books.vertical")
                    .font(GPText.body.font)
            } footer: {
                Text(T("p2.basic.sourceFooter"))
            }
        } else if let url = product.openFoodFactsURL {
            Section {
                // GP-0211: Schalter für E10 (ab Werk unverändert sichtbar).
                if let grade = Z2NoFoodGrades.shown(product.nutriScore) {
                    HStack {
                        Text(T("p2.nutriscore.title"))
                        Spacer()
                        Text(grade)
                            .font(.subheadline.weight(.semibold).monospaced())
                            .foregroundStyle(.primary)
                            .frame(minWidth: 28, minHeight: 28)
                            .overlay(Circle().stroke(Color.secondary.opacity(0.5), lineWidth: 1))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(T("p2.nutriscore.a11y", grade))
                }
                Button {
                    openURL(url)
                } label: {
                    Label(T("p2.off.button"), systemImage: "safari")
                }
            } footer: {
                Text(Z2NoFoodGrades.shown(product.nutriScore) == nil ? T("p2.off.footer") : T("p2.nutriscore.footer") + " " + T("p2.off.footer"))
            }
        }
    }
}

/// Nutri-Score als kleiner, grauer Hinweis in einer Trefferzeile („Nutri-Score B“); ohne Wert nichts.
struct NutriScoreBadge: View {
    let grade: String?

    var body: some View {
        if let grade {
            Text(T("p2.nutriscore.short", grade))
                .font(GPText.caption.font)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .overlay(Capsule().stroke(Color.secondary.opacity(0.4), lineWidth: 1))
                .accessibilityLabel(T("p2.nutriscore.a11y", grade))
        }
    }
}
