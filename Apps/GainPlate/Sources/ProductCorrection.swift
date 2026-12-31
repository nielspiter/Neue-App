import Foundation
import SwiftData

// Falsche Strichcode-Werte berichtigen (Entscheidung des Inhabers 2.12.2026): Wer bei einem gescannten Produkt aus
// Open Food Facts falsche kcal oder Nährwerte sieht, berichtigt sie je 100 g bzw. 100 ml. Die Berichtigung wird nur
// auf diesem iPhone gespeichert (SwiftData, mit Sicherung) und nicht gesendet, auch nicht an Open Food Facts. Beim
// nächsten Scan desselben Codes gelten die eigenen Werte, mit dem kleinen Hinweis „von dir berichtigt“ und einem Weg
// zurück zu den Werten der Datenbank.

/// Eigene Werte je 100 g (oder 100 ml) zu einem Strichcode.
@Model
final class ProductCorrection {
    var barcode: String = ""
    var kcal100: Double = 0
    var protein100: Double = 0
    var carbs100: Double = 0
    var fat100: Double = 0
    /// Zeitpunkt der Berichtigung (bei mehreren zu einem Code gilt die neueste). Nicht wieder `updated` nennen: Unter diesem Namen kam in
    /// einer anderen App auf dem GitHub-Mac immer der 1.1.2001 zurück, wohl weil der Speicher von Apple selbst ein `isUpdated` hat.
    @Attribute(originalName: "updated") var changedAt: Date = Date()

    init(barcode: String, per100: Nutrients, changedAt: Date = .now) {
        self.barcode = barcode
        self.kcal100 = per100.kcal
        self.protein100 = per100.protein
        self.carbs100 = per100.carbs
        self.fat100 = per100.fat
        self.changedAt = changedAt
    }

    var per100: Nutrients { Nutrients(kcal: kcal100, protein: protein100, carbs: carbs100, fat: fat100) }
}

/// Reine Regeln ohne Ansicht (für Tests).
enum ProductCorrections {
    /// Höchstwert je 100 g: reines Fett hat etwa 900 kcal.
    static let maxKcal100 = 900.0

    /// Darf zu diesem Produkt berichtigt werden? Nur Produkte mit gültigem Strichcode (nicht vom Etikett gelesen).
    static func canCorrect(_ product: FoodProduct) -> Bool {
        !product.isFromLabel && OpenFoodFacts.isValidBarcode(product.id)
    }

    /// Sind die eingegebenen Werte möglich? Nichts negativ, kcal höchstens 900, Eiweiß + Kohlenhydrate + Fett
    /// höchstens 100 g je 100 g.
    static func isPlausible(_ v: Nutrients) -> Bool {
        let values: [Double] = [v.kcal, v.protein, v.carbs, v.fat]
        guard values.allSatisfy({ $0.isFinite && $0 >= 0 }) else { return false }
        guard v.kcal <= maxKcal100 else { return false }
        let macros: Double = v.protein + v.carbs + v.fat
        return macros <= 100.5
    }

    /// Die eigene Berichtigung zu einem Code, falls vorhanden (die neueste, falls es je mehrere gäbe).
    static func find(_ code: String, in stored: [ProductCorrection]) -> ProductCorrection? {
        let matching: [ProductCorrection] = stored.filter { $0.barcode == code }
        return matching.max { $0.changedAt < $1.changedAt }
    }

    /// Produkt mit eigenen Werten. Die Werte der Datenbank bleiben im Produkt gemerkt (`databaseValues`), damit
    /// „Werte der Datenbank nehmen“ ohne Netz zurückgeht. Weitere Nährwerte (Zucker, Salz …) bleiben wie in der Datenbank.
    static func apply(_ values: Nutrients, to product: FoodProduct) -> FoodProduct {
        let original: [Double] = product.databaseValues
            ?? [product.kcal100, product.protein100, product.carbs100, product.fat100]
        var out = FoodProduct(id: product.id, name: product.name, brand: product.brand, kcal100: values.kcal,
                              protein100: values.protein, carbs100: values.carbs, fat100: values.fat,
                              servingGrams: product.servingGrams)
        out.unit = product.unit
        out.extras = product.extras
        out.databaseValues = original
        // K4: Was die Datenbank nicht nennt, fehlt weiter, solange der Nutzer keinen eigenen Wert einträgt.
        let before: Set<SurfaceMacro> = product.isUserCorrected ? product.databaseMissing : product.missing
        out.databaseMissing = before
        out.missing = before.filter { macro in
            switch macro {
            case .protein: return values.protein == 0
            case .carbs: return values.carbs == 0
            case .fat: return values.fat == 0
            }
        }
        return out
    }

    /// Produkt mit der gespeicherten Berichtigung zu seinem Code, sonst unverändert.
    static func apply(stored: [ProductCorrection], to product: FoodProduct) -> FoodProduct {
        guard canCorrect(product), let own = find(product.id, in: stored) else { return product }
        return apply(own.per100, to: product)
    }

    /// Zurück zu den Werten der Datenbank (ohne Berichtigung: unverändert).
    static func restored(_ product: FoodProduct) -> FoodProduct {
        guard let db = product.databaseValues, db.count == 4 else { return product }
        var out = FoodProduct(id: product.id, name: product.name, brand: product.brand, kcal100: db[0],
                              protein100: db[1], carbs100: db[2], fat100: db[3], servingGrams: product.servingGrams)
        out.unit = product.unit
        out.extras = product.extras
        out.missing = product.databaseMissing
        return out
    }

    /// Speichert (oder ersetzt) die Berichtigung zu einem Code. Nur lokal.
    static func save(_ values: Nutrients, code: String, context: ModelContext, now: Date = .now) {
        let stored: [ProductCorrection] = (try? context.fetch(FetchDescriptor<ProductCorrection>())) ?? []
        for old in stored where old.barcode == code { context.delete(old) }
        context.insert(ProductCorrection(barcode: code, per100: values, changedAt: now))
        SaveTrouble.save(context)
    }

    /// Entfernt die Berichtigung zu einem Code.
    static func reset(code: String, context: ModelContext) {
        let stored: [ProductCorrection] = (try? context.fetch(FetchDescriptor<ProductCorrection>())) ?? []
        for old in stored where old.barcode == code { context.delete(old) }
        SaveTrouble.save(context)
    }
}
