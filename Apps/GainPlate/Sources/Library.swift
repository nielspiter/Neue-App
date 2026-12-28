import Foundation
import SwiftData

// Bibliothek (Etappe 7c–7e): eigene Lebensmittel, Gerichte mit Gewicht nach dem Kochen und verschachtelten Zutaten,
// der Teller zum Sammeln und Vorschläge nach Uhrzeit. Reine Rechnung ohne Ansicht, nur auf dem iPhone, ohne KI.

/// Eigenes Lebensmittel: einmal anlegen (von Hand, vom Etikett gelesen oder als Kopie eines Datenbank-Eintrags),
/// dann mit beliebiger Menge eintragen oder als Zutat nehmen. Werte werden je 100 g (bzw. 100 ml) gespeichert.
@Model
final class OwnFood {
    var name: String = ""
    var brand: String = ""
    var kcal100: Double = 0
    var protein100: Double = 0
    var carbs100: Double = 0
    var fat100: Double = 0
    /// Portion in g oder ml; 0 = keine Portion angegeben.
    var servingGrams: Double = 0
    /// Name der Portion, z. B. „1 Riegel“ (leer = „1 Portion“).
    var servingName: String = ""
    /// Getränk: Werte je 100 ml.
    var isLiquid: Bool = false
    /// Woher die Werte kommen: "own" (eigene Zahlen), "label" (vom Etikett gelesen), "copy" (Kopie aus der Datenbank).
    var source: String = "own"
    var created: Date = Date()
    /// Strichcode der Packung (G-26), nur Ziffern; leer = keiner. Ein Scan findet zuerst eigene Lebensmittel mit diesem
    /// Code, erst dann Open Food Facts: Unbekannte Produkte legt man so einmal an und scannt sie danach wie jedes andere.
    var barcode: String = ""
    /// „Verträglich“ (E-08): bei wenig Appetit zeigen Ideen dieses Lebensmittel zuerst. Gepflegt in `PL-EIG`.
    var tolerable: Bool = false

    init(name: String, brand: String = "", per100: Nutrients, servingGrams: Double = 0, servingName: String = "",
         isLiquid: Bool = false, source: String = "own", created: Date = .now, barcode: String = "") {
        self.name = name
        self.brand = brand
        self.kcal100 = per100.kcal
        self.protein100 = per100.protein
        self.carbs100 = per100.carbs
        self.fat100 = per100.fat
        self.servingGrams = max(servingGrams, 0)
        self.servingName = servingName
        self.isLiquid = isLiquid
        self.source = source
        self.created = created
        self.barcode = OwnFoodBarcode.normalized(barcode)
    }

    var per100: Nutrients { Nutrients(kcal: kcal100, protein: protein100, carbs: carbs100, fat: fat100) }
    var unit: FoodUnit { isLiquid ? .milliliters : .grams }
    var hasServing: Bool { servingGrams > 0 }
    /// Vorschlag für die Menge: die eigene Portion, sonst 100 g.
    var defaultGrams: Double { hasServing ? servingGrams : 100 }
    var displayName: String { brand.isEmpty ? name : "\(name) · \(brand)" }

    func values(grams: Double) -> Nutrients { OwnFoodMath.amount(per100: per100, grams: grams) }

    func amountText(_ grams: Double) -> String { "\(grams.oneDecimal) \(unit.symbol)" }

    /// Name des Eintrags mit der vorgeschlagenen Menge (gleich wie `meal(grams:)`), z. B. für den Favoriten-Stern.
    var defaultMealName: String { "\(name) (\(amountText(defaultGrams)))" }

    /// Zutat für ein Gericht oder den Teller.
    func item(grams: Double) -> MealItem {
        let v = values(grams: grams)
        return MealItem(name: displayName, grams: grams, kcal: v.kcal, protein: v.protein, carbs: v.carbs, fat: v.fat)
    }

    /// Tagebuch-Eintrag für die gegessene Menge. Feste Werte (keine Schätzung); vom Etikett gelesen behält die Herkunft
    /// „Etikett“, sonst „eigener Wert“.
    func meal(grams: Double, date: Date = .now) -> Meal {
        let v = values(grams: grams)
        return Meal(date: date, name: "\(name) (\(amountText(grams)))", kcal: v.kcal, protein: v.protein, carbs: v.carbs,
                    fat: v.fat, confidence: "high", items: [item(grams: grams)], origin: source == "label" ? .label : .own)
    }

    var draft: OwnFoodDraft {
        OwnFoodDraft(name: name, brand: brand, per100: per100, servingGrams: servingGrams, servingName: servingName,
                     isLiquid: isLiquid, source: source, barcode: barcode)
    }

    func apply(_ d: OwnFoodDraft) {
        name = d.name
        brand = d.brand
        kcal100 = d.per100.kcal
        protein100 = d.per100.protein
        carbs100 = d.per100.carbs
        fat100 = d.per100.fat
        servingGrams = max(d.servingGrams, 0)
        servingName = d.servingName
        isLiquid = d.isLiquid
        source = d.source
        barcode = OwnFoodBarcode.normalized(d.barcode)
    }
}

/// Werte eines eigenen Lebensmittels, bevor es gespeichert ist (Formular, Etikett, Kopie aus der Datenbank).
struct OwnFoodDraft: Equatable {
    var name: String = ""
    var brand: String = ""
    var per100: Nutrients = .zero
    var servingGrams: Double = 0
    var servingName: String = ""
    var isLiquid: Bool = false
    var source: String = "own"
    /// Strichcode (G-26); leer = keiner.
    var barcode: String = ""

    /// Kopie eines Datenbank-Eintrags (Open Food Facts) oder Werte vom Etikett, zum Ändern und Speichern.
    static func from(product: FoodProduct) -> OwnFoodDraft {
        OwnFoodDraft(name: product.isFromLabel ? "" : product.name, brand: product.brand,
                     per100: Nutrients(kcal: product.kcal100, protein: product.protein100, carbs: product.carbs100, fat: product.fat100),
                     servingGrams: product.servingGrams ?? 0, servingName: "", isLiquid: product.unit == .milliliters,
                     source: product.isFromLabel ? "label" : "copy",
                     barcode: !product.isFromLabel && OpenFoodFacts.isValidBarcode(product.id) ? product.id : "")
    }

    /// Werte vom Etikett (je 100 g, auf dem iPhone gelesen).
    static func from(label v: NutritionLabel.Values) -> OwnFoodDraft {
        OwnFoodDraft(per100: Nutrients(kcal: v.kcal, protein: v.protein ?? 0, carbs: v.carbs ?? 0, fat: v.fat ?? 0), source: "label")
    }

    /// Ein schon eingetragenes Lebensmittel (eine Zutat mit Gramm) als eigenes Lebensmittel: Werte auf 100 g zurückgerechnet.
    /// Ohne Grammangabe oder bei einer KI-Schätzung nil (eine Schätzung wird nicht zum festen Wert).
    static func from(meal: Meal) -> OwnFoodDraft? {
        guard !meal.isEstimate, meal.items.count == 1, let item = meal.items.first, item.grams > 0 else { return nil }
        let per100 = OwnFoodMath.per100(fromPortion: Nutrients(kcal: item.kcal, protein: item.protein, carbs: item.carbs, fat: item.fat),
                                        grams: item.grams)
        return OwnFoodDraft(name: item.name, per100: per100, source: meal.origin == .label ? "label" : "copy")
    }
}

enum OwnFoodMath {
    /// Werte für eine Menge: kcal ganz, Makros auf 0,1 g gerundet.
    static func amount(per100: Nutrients, grams: Double) -> Nutrients {
        let f = max(grams, 0) / 100
        func r(_ v: Double) -> Double { (v * f * 10).rounded() / 10 }
        return Nutrients(kcal: (per100.kcal * f).rounded(), protein: r(per100.protein), carbs: r(per100.carbs), fat: r(per100.fat))
    }

    /// Werte je Portion (z. B. von der Packungsseite „pro Riegel“) auf 100 g umrechnen. Ohne Portionsgewicht: nil.
    static func per100(fromPortion v: Nutrients, grams: Double) -> Nutrients {
        guard grams > 0 else { return .zero }
        let f = 100 / grams
        return Nutrients(kcal: v.kcal * f, protein: v.protein * f, carbs: v.carbs * f, fat: v.fat * f)
    }

    /// Plausibel je 100 g: höchstens 900 kcal (reines Fett) und zusammen höchstens 100 g Eiweiß, Kohlenhydrate und Fett.
    /// Nur ein Hinweis gegen Tippfehler, kein Verbot.
    static func isPlausible(_ per100: Nutrients) -> Bool {
        per100.kcal >= 0 && per100.kcal <= 900 && per100.protein >= 0 && per100.carbs >= 0 && per100.fat >= 0
            && per100.protein + per100.carbs + per100.fat <= 100.5
    }
}

/// Suche in der Bibliothek: alle Wörter müssen im Namen vorkommen, ohne Groß/klein und Akzente.
enum LibrarySearch {
    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    static func matches(_ name: String, query: String) -> Bool {
        let words = fold(query).split(separator: " ").map(String.init)
        guard !words.isEmpty else { return true }
        let n = fold(name)
        return words.allSatisfy { n.contains($0) }
    }
}

extension MealItem {
    /// Dieselbe Zutat mit einem Anteil (z. B. halbe Menge = 0,5).
    func scaled(by factor: Double) -> MealItem {
        let f = max(factor, 0)
        // Weitere Nährwerte gehen anteilig mit (G-30): sonst verlöre eine halbe Portion ihre Vitamine.
        return MealItem(name: name, grams: grams * f, kcal: kcal * f, protein: protein * f, carbs: carbs * f, fat: fat * f,
                        household: nil, micros: micros.map { NutrientStorage.scale($0, f) }, missing: missing)
    }

    /// Dieselbe Zutat mit neuer Grammzahl; Werte gehen anteilig mit. Ohne alte Grammzahl unverändert.
    func scaled(toGrams newGrams: Double) -> MealItem {
        guard grams > 0, newGrams > 0 else { return self }
        return scaled(by: newGrams / grams)
    }
}

// MARK: - Gerichte: Gewicht nach dem Kochen, Zutat in einem anderen Gericht, Kopie

extension OwnDish {
    /// Summe der Zutaten in Gramm (roh).
    var rawGrams: Double { items.reduce(0) { $0 + max($1.grams, 0) } }

    /// Gewicht des fertigen Gerichts: gewogen nach dem Kochen, sonst die Summe der Zutaten.
    var totalGrams: Double { cookedGrams > 0 ? cookedGrams : rawGrams }

    /// Gramm einer Portion (fertiges Gewicht geteilt durch die Portionen).
    var portionGrams: Double { totalGrams / Double(max(portions, 1)) }

    /// Werte für eine Menge des fertigen Gerichts in Gramm.
    func values(grams: Double) -> Nutrients {
        guard totalGrams > 0 else { return .zero }
        let t = total
        let f = max(grams, 0) / totalGrams
        return Nutrients(kcal: t.kcal * f, protein: t.protein * f, carbs: t.carbs * f, fat: t.fat * f)
    }

    /// Tagebuch-Eintrag für die gegessene Menge in Gramm (z. B. 350 g vom Topf). Zutaten anteilig.
    func meal(grams: Double, date: Date = .now) -> Meal {
        let v = values(grams: grams)
        let share = totalGrams > 0 ? grams / totalGrams : 0
        let parts = items.map { $0.scaled(by: share) }
        return Meal(date: date, name: "\(name) (\(grams.whole) g)", kcal: v.kcal.rounded(), protein: v.protein.rounded(),
                    carbs: v.carbs, fat: v.fat, confidence: "high", items: parts, origin: .recipe)
    }

    /// Dieses Gericht als eine Zutat eines anderen Gerichts (verschachtelt): Werte werden beim Hinzufügen übernommen.
    func ingredient(grams: Double) -> MealItem {
        let v = values(grams: grams)
        return MealItem(name: name, grams: grams, kcal: v.kcal, protein: v.protein, carbs: v.carbs, fat: v.fat)
    }

    /// Kopie mit eigenem Namen, z. B. zum Abwandeln.
    func duplicate(name newName: String, created: Date = .now) -> OwnDish {
        let copy = OwnDish(name: newName, portions: portions, items: items, created: created)
        copy.cookedGrams = cookedGrams
        copy.symbol = symbol
        copy.link = link
        copy.tolerable = tolerable
        copy.stepsData = stepsData
        return copy
    }
}

// MARK: - Teller

/// Ein Teil auf dem Teller: Werte für die Grundmenge und ein Faktor für die Menge. Eine Schätzung bleibt eine Spanne.
struct PlateItem: Identifiable, Equatable {
    let id: UUID
    var title: String
    var base: Nutrients
    var items: [MealItem]
    var origin: String
    var confidence: String
    var confirmed: Bool
    var isEstimate: Bool
    var kcalLow: Double
    var kcalHigh: Double
    var proteinLow: Double
    var proteinHigh: Double
    var photo: Data?
    var factor: Double = 1
    /// Weitere Nährwerte der Grundmenge (G-30); leer = nicht bekannt.
    var micros: [String: Double] = [:]

    init(meal: Meal) {
        id = UUID()
        title = meal.name
        base = Nutrients(kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat)
        items = meal.items
        origin = meal.origin.rawValue
        confidence = meal.confidence
        confirmed = meal.confirmed
        isEstimate = meal.isEstimate
        let k = meal.kcalSpan
        let p = meal.proteinSpan
        kcalLow = k.low
        kcalHigh = k.high
        proteinLow = p.low
        proteinHigh = p.high
        photo = meal.photo
        micros = meal.micros
    }

    /// Ein Teil aus einer Zutat (beim Aufteilen eines Gerichts). Spanne anteilig zur Zutat.
    init(part: MealItem, of parent: PlateItem) {
        id = UUID()
        title = part.name
        base = Nutrients(kcal: part.kcal, protein: part.protein, carbs: part.carbs, fat: part.fat)
        items = [part]
        origin = parent.origin
        confidence = parent.confidence
        confirmed = parent.confirmed
        isEstimate = parent.isEstimate
        let kShare = parent.base.kcal > 0 ? part.kcal / parent.base.kcal : 0
        let pShare = parent.base.protein > 0 ? part.protein / parent.base.protein : 0
        let estimate = parent.isEstimate
        kcalLow = estimate ? parent.kcalLow * kShare : part.kcal
        kcalHigh = estimate ? parent.kcalHigh * kShare : part.kcal
        proteinLow = estimate ? parent.proteinLow * pShare : part.protein
        proteinHigh = estimate ? parent.proteinHigh * pShare : part.protein
        photo = nil
        factor = parent.factor
        micros = part.micros ?? [:]
    }

    var nutrients: Nutrients {
        Nutrients(kcal: base.kcal * factor, protein: base.protein * factor, carbs: base.carbs * factor, fat: base.fat * factor)
    }

    var kcalSpan: (low: Double, high: Double) { (kcalLow * factor, kcalHigh * factor) }
    var proteinSpan: (low: Double, high: Double) { (proteinLow * factor, proteinHigh * factor) }

    /// Gramm der Grundmenge (aus den Zutaten), 0 wenn unbekannt.
    var baseGrams: Double { items.reduce(0) { $0 + max($1.grams, 0) } }

    /// Lässt sich in Zutaten aufteilen (mehr als eine Zutat bekannt).
    var canSplit: Bool { items.count > 1 }

    /// Name im Tagebuch: bei geänderter Menge mit Faktor, damit „(150 g)“ im Namen nicht mehr gilt als gegessen.
    var name: String {
        abs(factor - 1) < 0.001 ? title : "\(title) × \(factor.oneDecimal)"
    }

    /// Aufgeteilt in Zutaten; ohne mehrere Zutaten unverändert.
    func split() -> [PlateItem] {
        guard canSplit else { return [self] }
        return items.map { PlateItem(part: $0, of: self) }
    }

    /// Als einzelner Tagebuch-Eintrag. Eine Schätzung behält Spanne, Stufe und Herkunft.
    func meal(date: Date) -> Meal {
        let n = nutrients
        let m = Meal(date: date, name: name, kcal: n.kcal.rounded(), protein: n.protein.rounded(), carbs: n.carbs, fat: n.fat,
                     confidence: confidence, photo: photo, items: items.map { $0.scaled(by: factor) },
                     origin: Meal.Origin(rawValue: origin),
                     kcalLow: isEstimate ? kcalSpan.low : 0, kcalHigh: isEstimate ? kcalSpan.high : 0,
                     proteinLow: isEstimate ? proteinSpan.low : 0, proteinHigh: isEstimate ? proteinSpan.high : 0)
        m.confirmed = confirmed
        m.micros = NutrientStorage.scale(micros, factor)
        return m
    }

    /// Weitere Nährwerte für die gewählte Menge; `nil` = nicht bekannt (für `NutrientStorage.combine`).
    var scaledMicros: [String: Double]? { micros.isEmpty ? nil : NutrientStorage.scale(micros, factor) }
}

/// Der Teller (Sammeln, prüfen, dann eintragen): Summen und die beiden Arten, ihn einzutragen.
enum Plate {
    static func totals(_ items: [PlateItem]) -> Nutrients {
        items.reduce(into: Nutrients.zero) { sum, item in
            let n = item.nutrients
            sum.kcal += n.kcal
            sum.protein += n.protein
            sum.carbs += n.carbs
            sum.fat += n.fat
        }
    }

    static func hasEstimates(_ items: [PlateItem]) -> Bool { items.contains(where: \.isEstimate) }

    static func kcalSpan(_ items: [PlateItem]) -> (low: Double, high: Double) {
        items.reduce(into: (low: 0.0, high: 0.0)) { sum, item in
            let s = item.kcalSpan
            sum.low += s.low
            sum.high += s.high
        }
    }

    static func proteinSpan(_ items: [PlateItem]) -> (low: Double, high: Double) {
        items.reduce(into: (low: 0.0, high: 0.0)) { sum, item in
            let s = item.proteinSpan
            sum.low += s.low
            sum.high += s.high
        }
    }

    /// Jedes Teil als eigener Eintrag (gleiche Uhrzeit).
    static func separate(_ items: [PlateItem], date: Date) -> [Meal] { items.map { $0.meal(date: date) } }

    /// Herkunft der ganzen Mahlzeit: mit einer Schätzung darin bleibt sie eine Schätzung (Foto vor Text), sonst die
    /// gemeinsame Herkunft, bei gemischter Herkunft „eigenes Gericht, aus Teilen gerechnet“.
    static func combinedOrigin(_ items: [PlateItem]) -> Meal.Origin {
        let estimates = items.filter(\.isEstimate)
        if !estimates.isEmpty {
            return estimates.contains { $0.origin == Meal.Origin.photo.rawValue } ? .photo : .text
        }
        let origins = Set(items.map(\.origin))
        if origins.count == 1, let only = origins.first, let o = Meal.Origin(rawValue: only) { return o }
        return .recipe
    }

    /// Niedrigste Sicherheitsstufe der Schätzungen („low“ vor „medium“ vor „high“).
    static func combinedConfidence(_ items: [PlateItem]) -> String {
        let levels = items.filter(\.isEstimate).map(\.confidence)
        if levels.contains("low") { return "low" }
        if levels.contains("medium") { return "medium" }
        return "high"
    }

    /// Alle Teile als eine Mahlzeit mit Zutaten. Spannen werden addiert: was sicher ist, bleibt sicher; was geschätzt
    /// ist, macht die Summe zur Spanne (nie genauer als die Schätzung).
    static func combined(_ items: [PlateItem], name: String, date: Date) -> Meal {
        let t = totals(items)
        let estimate = hasEstimates(items)
        let k = kcalSpan(items)
        let p = proteinSpan(items)
        let parts = items.flatMap { item -> [MealItem] in
            let scaled = item.items.map { $0.scaled(by: item.factor) }
            if scaled.isEmpty {
                let n = item.nutrients
                return [MealItem(name: item.name, grams: 0, kcal: n.kcal, protein: n.protein, carbs: n.carbs, fat: n.fat)]
            }
            return scaled
        }
        let meal = Meal(date: date, name: name, kcal: t.kcal.rounded(), protein: t.protein.rounded(), carbs: t.carbs, fat: t.fat,
                        confidence: combinedConfidence(items), photo: items.first(where: { $0.photo != nil })?.photo, items: parts,
                        origin: combinedOrigin(items),
                        kcalLow: estimate ? k.low : 0, kcalHigh: estimate ? k.high : 0,
                        proteinLow: estimate ? p.low : 0, proteinHigh: estimate ? p.high : 0)
        // Weitere Nährwerte nur, wenn jedes Teil sie kennt (sonst wäre die Summe zu niedrig und sähe fertig aus, G-30).
        meal.micros = NutrientStorage.combine(items.map(\.scaledMicros))
        return meal
    }

    /// Der Teller als eigenes Gericht (eine Portion). Nur ohne Schätzungen: ein Gericht rechnet mit festen Werten.
    static func dish(_ items: [PlateItem], name: String) -> OwnDish? {
        guard !items.isEmpty, !hasEstimates(items) else { return nil }
        let parts = items.flatMap { item -> [MealItem] in
            let scaled = item.items.map { $0.scaled(by: item.factor) }
            if scaled.isEmpty {
                let n = item.nutrients
                return [MealItem(name: item.name, grams: 0, kcal: n.kcal, protein: n.protein, carbs: n.carbs, fat: n.fat)]
            }
            return scaled
        }
        return OwnDish(name: name, portions: 1, items: parts)
    }

    /// Schritte für die Menge eines Teils: Viertel bis zum Dreifachen.
    static func nextFactor(_ factor: Double, up: Bool) -> Double {
        let step = 0.25
        let next = up ? factor + step : factor - step
        return min(max((next / step).rounded() * step, step), 5)
    }
}

// MARK: - Vorschläge nach Uhrzeit

/// „Passt zu dieser Uhrzeit“ in der Suche: was in den letzten 60 Tagen um diese Zeit (±90 Minuten) mindestens zweimal
/// eingetragen wurde, häufigste zuerst. Heute schon Eingetragenes zählt nicht. Ausgeblendete Namen bleiben weg.
/// Rechnet nur aus dem eigenen Tagebuch auf dem iPhone.
enum TimeSuggestions {
    static let windowMinutes = 90
    static let lookbackDays = 60
    static let minCount = 2
    /// Ausgeblendete Vorschläge (Namen klein), nur auf diesem iPhone.
    static let storageKey = "gain.suggest.hidden"

    static func minuteOfDay(_ date: Date, calendar: Calendar) -> Int {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    /// Abstand zweier Uhrzeiten in Minuten über Mitternacht hinweg (23:30 und 0:30 liegen 60 Minuten auseinander).
    static func distance(_ a: Int, _ b: Int) -> Int {
        let d = abs(a - b) % 1440
        return min(d, 1440 - d)
    }

    static func pick(names: [String], dates: [Date], at time: Date, hidden: Set<String> = [], limit: Int = 5,
                     calendar: Calendar = .current) -> [Int] {
        let target = minuteOfDay(time, calendar: calendar)
        let start = time.addingTimeInterval(-Double(lookbackDays) * 86_400)
        let today = calendar.startOfDay(for: time)
        var groups: [String: (count: Int, latest: Int)] = [:]
        for i in names.indices where i < dates.count {
            let d = dates[i]
            guard d >= start, d < today else { continue }
            guard distance(minuteOfDay(d, calendar: calendar), target) <= windowMinutes else { continue }
            let key = Favorites.key(names[i])
            guard !key.isEmpty, !hidden.contains(key) else { continue }
            if let g = groups[key] {
                groups[key] = (g.count + 1, dates[i] > dates[g.latest] ? i : g.latest)
            } else {
                groups[key] = (1, i)
            }
        }
        return groups.values
            .filter { $0.count >= minCount }
            .sorted { $0.count != $1.count ? $0.count > $1.count : dates[$0.latest] > dates[$1.latest] }
            .prefix(limit)
            .map(\.latest)
    }

    static func hidden(_ defaults: UserDefaults = .standard) -> Set<String> {
        Set(defaults.stringArray(forKey: storageKey) ?? [])
    }

    static func hide(_ name: String, _ defaults: UserDefaults = .standard) {
        var set = hidden(defaults)
        set.insert(Favorites.key(name))
        defaults.set(Array(set).sorted(), forKey: storageKey)
    }

    static func resetHidden(_ defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: storageKey)
    }
}

// MARK: - Reihenfolge der Favoriten

enum FavoriteOrder {
    /// Eigene Reihenfolge zuerst, bei gleichem Platz der neueste vorn.
    static func sorted(_ favorites: [FavoriteMeal]) -> [FavoriteMeal] {
        favorites.sorted { $0.sortOrder != $1.sortOrder ? $0.sortOrder < $1.sortOrder : $0.created > $1.created }
    }

    /// Verschiebt Elemente wie `List.onMove` (ohne SwiftUI, damit es testbar ist).
    static func reordered<T>(_ list: [T], from source: IndexSet, to destination: Int) -> [T] {
        let indices = source.sorted().filter { $0 >= 0 && $0 < list.count }
        guard !indices.isEmpty else { return list }
        let moving = indices.map { list[$0] }
        var result = list
        for i in indices.reversed() { result.remove(at: i) }
        let before = indices.filter { $0 < destination }.count
        let at = min(max(destination - before, 0), result.count)
        result.insert(contentsOf: moving, at: at)
        return result
    }

    /// Neue Reihenfolge speichern (0, 1, 2 …).
    static func move(_ favorites: [FavoriteMeal], from source: IndexSet, to destination: Int) {
        for (index, favorite) in reordered(sorted(favorites), from: source, to: destination).enumerated() {
            favorite.sortOrder = index
        }
    }
}
