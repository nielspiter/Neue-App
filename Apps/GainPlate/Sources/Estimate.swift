import Foundation
import PhotoCore

/// Ehrliche Kalorien-Schätzung: Spanne statt einer scheingenauen Zahl, verstecktes Fett nachfragen.
/// Alles wird auf dem iPhone gerechnet (Messlatte A7, A12, B1.1, B1.2).
enum MealEstimate {
    /// Halbe Breite der Spanne als Anteil des Werts. Gemischte Gerichte (Eintopf, Auflauf, Soße) sind unsicherer.
    static func spread(confidence: Confidence, mixedDish: Bool) -> Double {
        let base: Double
        switch confidence {
        case .high: base = 0.12
        case .medium: base = 0.2
        case .low: base = 0.3
        }
        return base + (mixedDish ? 0.08 : 0)
    }

    /// Spanne um den wahrscheinlichsten Wert, auf 10 kcal gerundet.
    static func range(kcal: Double, confidence: Confidence, mixedDish: Bool) -> (low: Double, high: Double) {
        let s = spread(confidence: confidence, mixedDish: mixedDish)
        let low = max(((kcal * (1 - s)) / 10).rounded(.down) * 10, 0)
        let high = ((kcal * (1 + s)) / 10).rounded(.up) * 10
        return (low, max(high, low))
    }

    /// Gespeichert und angezeigt wird der wahrscheinlichste Wert, auf 10 kcal gerundet (keine Scheingenauigkeit).
    static func rounded(_ kcal: Double) -> Double { (kcal / 10).rounded() * 10 }
}

/// Antwort auf „War Öl, Butter oder Soße dabei?“. Ein Esslöffel Öl hat rund 90 kcal und 10 g Fett.
enum HiddenFat: String, CaseIterable, Identifiable {
    case none, little, lot
    var id: String { rawValue }

    var tablespoons: Double {
        switch self {
        case .none: return 0
        case .little: return 1
        case .lot: return 2
        }
    }

    var extraKcal: Double { tablespoons * 90 }
    var extraFat: Double { tablespoons * 10 }

    var title: String {
        switch self {
        case .none: return T("fat.none")
        case .little: return T("fat.little")
        case .lot: return T("fat.lot")
        }
    }
}

/// Feste Liste mit Lebensmitteln zum Auffüllen der Tageslücke (Werte gerundet, übliche Portionen).
/// Bewusst ohne KI: gleiche Lücke, gleiche Vorschläge.
struct FillUpFood: Identifiable, Equatable {
    let id: String
    let name: String
    let kcal: Double
    let protein: Double
    /// Leicht zu essen, wenn der Appetit klein ist (flüssig oder energiedicht).
    let easy: Bool

    static let all: [FillUpFood] = [
        FillUpFood(id: "shake", name: T("fill.shake"), kcal: 600, protein: 35, easy: true),
        FillUpFood(id: "milk", name: T("fill.milk"), kcal: 130, protein: 7, easy: true),
        FillUpFood(id: "nuts", name: T("fill.nuts"), kcal: 180, protein: 6, easy: true),
        FillUpFood(id: "oil", name: T("fill.oil"), kcal: 90, protein: 0, easy: true),
        FillUpFood(id: "pbtoast", name: T("fill.pbtoast"), kcal: 290, protein: 11, easy: false),
        FillUpFood(id: "skyr", name: T("fill.skyr"), kcal: 190, protein: 20, easy: true),
        FillUpFood(id: "trail", name: T("fill.trail"), kcal: 240, protein: 6, easy: true),
        FillUpFood(id: "cheesebread", name: T("fill.cheesebread"), kcal: 330, protein: 16, easy: false),
        FillUpFood(id: "eggs", name: T("fill.eggs"), kcal: 220, protein: 18, easy: false),
        FillUpFood(id: "banana", name: T("fill.banana"), kcal: 110, protein: 1, easy: true)
    ]

    /// Zwei bis drei Vorschläge für die offene Menge.
    /// - Bei viel offenem Eiweiß zuerst eiweißreiche Lebensmittel.
    /// - Bei kleinem Appetit (Frage im Fragebogen) zuerst Leichtes zum Trinken oder Knabbern.
    /// - Nichts, das allein deutlich über die Lücke hinausgeht.
    static func suggestions(remainingKcal: Double, remainingProtein: Double, appetite: String?) -> [FillUpFood] {
        guard remainingKcal >= 80 else { return [] }
        let proteinHeavy = remainingProtein >= 25 && remainingProtein * 4 >= remainingKcal * 0.25
        let small = appetite == "hard"
        let fitting = all.filter { $0.kcal <= remainingKcal + 150 }
        let ranked = fitting.sorted { a, b in
            func score(_ f: FillUpFood) -> Double {
                var s = min(f.kcal, remainingKcal) / max(remainingKcal, 1)
                if proteinHeavy { s += f.protein / 40 }
                if small, f.easy { s += 0.5 }
                return s
            }
            let sa = score(a), sb = score(b)
            return sa == sb ? a.id < b.id : sa > sb
        }
        var picked: [FillUpFood] = []
        var total = 0.0
        for food in ranked where picked.count < 3 {
            if picked.count >= 2, total >= remainingKcal * 0.8 { break }
            picked.append(food)
            total += food.kcal
        }
        return picked
    }
}
