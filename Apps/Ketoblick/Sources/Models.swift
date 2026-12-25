import Foundation
import SwiftData

/// Eine erfasste Mahlzeit. Liegt nur auf dem iPhone.
@Model
final class KetoMeal {
    var id: UUID = UUID()
    var date: Date = Date()
    var name: String = ""
    var netCarbs: Double = 0
    var fiber: Double = 0
    var protein: Double = 0
    var fat: Double = 0
    var kcal: Double = 0
    /// "low", "medium", "high" oder "manual"
    var confidence: String = "manual"
    /// So viele Low-Carb-Tausche wurden übernommen.
    var swapsUsed: Int = 0
    /// Durch Tausche eingesparte Netto-Kohlenhydrate in Gramm.
    var carbsSaved: Double = 0
    @Attribute(.externalStorage) var photo: Data?
    /// Das Foto zeigt noch das Essen vor dem Tausch (auch bei einem wiederholten Eintrag).
    var photoIsOutdated: Bool = false
    /// Das Foto zeigt das Gericht nach dem Tausch (heute nur im mitgelieferten Beispiel).
    var photoShowsSwap: Bool = false
    var itemsData: Data?

    init(date: Date = .now, name: String, macros: KetoMacros, confidence: String = "manual",
         swapsUsed: Int = 0, carbsSaved: Double = 0, photo: Data? = nil, photoIsOutdated: Bool = false,
         photoShowsSwap: Bool = false, items: [KetoItem] = []) {
        self.date = date
        self.name = name
        self.netCarbs = macros.netCarbs
        self.fiber = macros.fiber
        self.protein = macros.protein
        self.fat = macros.fat
        self.kcal = macros.kcal
        self.confidence = confidence
        self.swapsUsed = swapsUsed
        self.carbsSaved = carbsSaved
        self.photo = photo
        self.photoIsOutdated = photoIsOutdated
        self.photoShowsSwap = photoShowsSwap
        self.itemsData = try? JSONEncoder().encode(items)
    }

    var items: [KetoItem] {
        guard let itemsData else { return [] }
        return (try? JSONDecoder().decode([KetoItem].self, from: itemsData)) ?? []
    }

    var macros: KetoMacros {
        KetoMacros(netCarbs: netCarbs, fiber: fiber, protein: protein, fat: fat, kcal: kcal)
    }

    /// Nach einem Tausch zeigt die Dose das alte Foto nicht mehr, sondern die Bestandteile.
    var showsOldFood: Bool { !photoShowsSwap && (photoIsOutdated || swapsUsed > 0) }

    /// KI-Schätzung vom Foto oder aus der Beschreibung (nicht Etikett, nicht selbst eingetragen).
    var isEstimate: Bool { ["low", "medium", "high"].contains(confidence) }

    /// Dieselbe Spanne wie im Ergebnis; bei Etikett und eigener Angabe der genaue Wert.
    var netRange: (low: Double, high: Double) {
        guard isEstimate else { return (netCarbs, netCarbs) }
        return KetoAnalysis.range(netCarbs: netCarbs, confidence: confidence, itemCount: items.count)
    }

    /// Gleiche Mahlzeit noch einmal (z. B. der tägliche Kaffee mit Sahne), jetzt eingetragen.
    func repeated(at date: Date = .now) -> KetoMeal {
        KetoMeal(date: date, name: name, macros: macros, confidence: confidence, swapsUsed: 0, carbsSaved: 0,
                 photo: photo, photoIsOutdated: showsOldFood, photoShowsSwap: photoShowsSwap, items: items)
    }
}

/// Antwort der KI (Format im Proxy unter recipes/keto.ts).
struct KetoAnalysis: Codable, Equatable {
    var isFood: Bool
    var mealName: String
    var items: [KetoItem]
    var total: KetoMacros
    var swaps: [KetoSwap]
    var hiddenCarbs: [String]
    /// Genau eine Nachfrage zu versteckten Kohlenhydraten in diesem Gericht (leer, wenn nichts zu erwarten ist).
    var hiddenQuestion: String
    /// Werte vom Etikett gelesen statt geschätzt.
    var fromLabel: Bool
    var ketoRating: String
    var confidence: String
    var note: String
    /// Art des gelesenen Etiketts: "available" = Ballaststoffe schon abgezogen (Europa), "total" = noch enthalten (USA, Kanada),
    /// "none" = kein Etikett. Ältere Antworten haben das Feld nicht.
    var labelKind: String? = nil

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", mealName = "meal_name", items, total, swaps, hiddenCarbs = "hidden_carbs"
        case hiddenQuestion = "hidden_question", fromLabel = "from_label", ketoRating = "keto_rating", confidence, note
        case labelKind = "label_kind"
    }
}

struct KetoItem: Codable, Equatable, Hashable {
    var name: String
    var grams: Double
    var netCarbs: Double
    var fiber: Double
    var protein: Double
    var fat: Double
    var kcal: Double
    var mainCarbSource: Bool
    /// Kurzer Grund für die Schätzung („etwa eine Tasse“, „Etikett: 4 g je 100 g“).
    var basis: String

    enum CodingKeys: String, CodingKey {
        case name, grams, netCarbs = "net_carbs_g", fiber = "fiber_g", protein = "protein_g", fat = "fat_g", kcal
        case mainCarbSource = "main_carb_source", basis
    }

    init(name: String, grams: Double, netCarbs: Double, fiber: Double, protein: Double, fat: Double, kcal: Double,
         mainCarbSource: Bool, basis: String = "") {
        self.name = name
        self.grams = grams
        self.netCarbs = netCarbs
        self.fiber = fiber
        self.protein = protein
        self.fat = fat
        self.kcal = kcal
        self.mainCarbSource = mainCarbSource
        self.basis = basis
    }

    /// Gespeicherte Bestandteile älterer Versionen haben noch keinen Grund: dann leer.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        grams = try c.decode(Double.self, forKey: .grams)
        netCarbs = try c.decode(Double.self, forKey: .netCarbs)
        fiber = try c.decode(Double.self, forKey: .fiber)
        protein = try c.decode(Double.self, forKey: .protein)
        fat = try c.decode(Double.self, forKey: .fat)
        kcal = try c.decode(Double.self, forKey: .kcal)
        mainCarbSource = try c.decode(Bool.self, forKey: .mainCarbSource)
        basis = try c.decodeIfPresent(String.self, forKey: .basis) ?? ""
    }
}

struct KetoMacros: Codable, Equatable {
    var netCarbs: Double
    var fiber: Double
    var protein: Double
    var fat: Double
    var kcal: Double

    enum CodingKeys: String, CodingKey {
        case netCarbs = "net_carbs_g", fiber = "fiber_g", protein = "protein_g", fat = "fat_g", kcal
    }

    static let zero = KetoMacros(netCarbs: 0, fiber: 0, protein: 0, fat: 0, kcal: 0)

    static func + (lhs: KetoMacros, rhs: KetoMacros) -> KetoMacros {
        KetoMacros(netCarbs: lhs.netCarbs + rhs.netCarbs, fiber: lhs.fiber + rhs.fiber, protein: lhs.protein + rhs.protein,
                   fat: lhs.fat + rhs.fat, kcal: lhs.kcal + rhs.kcal)
    }
}

struct KetoSwap: Codable, Equatable, Hashable {
    var item: String
    var swapTo: String
    var newNetCarbs: Double
    var reason: String
    /// Kurze Namen für Überschrift und Foto (höchstens zwei Wörter). Fehlen sie, gelten die langen.
    var itemShort: String? = nil
    var swapShort: String? = nil
    /// Nur im mitgelieferten Beispiel: Foto des Gerichts nach dem Tausch. Die KI liefert das Feld nie.
    var samplePhoto: String? = nil

    enum CodingKeys: String, CodingKey {
        case item, swapTo = "swap_to", newNetCarbs = "new_net_carbs_g", reason
        case itemShort = "item_short", swapShort = "swap_short", samplePhoto = "sample_photo"
    }

    var oldName: String { Self.short(itemShort) ?? item }
    var newName: String { Self.short(swapShort) ?? swapTo }

    private static func short(_ text: String?) -> String? {
        guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        return text
    }
}

// MARK: - Rechenlogik für das Ergebnis (Tausch übernehmen, Portion ändern)

extension KetoAnalysis {
    /// Index des Bestandteils, auf den sich ein Tausch bezieht (Name ohne Groß-/Kleinschreibung), sonst `nil`.
    func itemIndex(for swap: KetoSwap) -> Int? {
        let key = swap.item.trimmingCharacters(in: .whitespaces).lowercased()
        return items.firstIndex { $0.name.trimmingCharacters(in: .whitespaces).lowercased() == key }
    }

    /// Bestandteile nach übernommenen Tauschen (Indizes in `swaps`), ohne weggelassene (Indizes in `items`), mit Portion.
    func adjustedItems(applying applied: Set<Int>, excluding excluded: Set<Int> = [], portion: Double) -> [KetoItem] {
        var result = items
        for index in applied.sorted() where swaps.indices.contains(index) {
            let swap = swaps[index]
            guard let itemIndex = itemIndex(for: swap) else { continue }
            var item = result[itemIndex]
            let newCarbs = max(swap.newNetCarbs, 0)
            let saved = item.netCarbs - newCarbs
            item.name = swap.swapTo
            item.kcal = max(item.kcal - saved * 4, 0)
            item.netCarbs = newCarbs
            item.mainCarbSource = false
            // Der Grund der Schätzung galt dem alten Bestandteil.
            item.basis = ""
            result[itemIndex] = item
        }
        return result.enumerated().filter { !excluded.contains($0.offset) }.map { entry in
            let item = entry.element
            var scaled = item
            scaled.grams = item.grams * portion
            scaled.netCarbs = item.netCarbs * portion
            scaled.fiber = item.fiber * portion
            scaled.protein = item.protein * portion
            scaled.fat = item.fat * portion
            scaled.kcal = item.kcal * portion
            return scaled
        }
    }

    /// Summe nach Tauschen und Portion. Ohne Bestandteile wird die Summe der KI genommen.
    func adjustedTotal(applying applied: Set<Int>, excluding excluded: Set<Int> = [], portion: Double) -> KetoMacros {
        guard !items.isEmpty else {
            return KetoMacros(netCarbs: total.netCarbs * portion, fiber: total.fiber * portion, protein: total.protein * portion,
                              fat: total.fat * portion, kcal: total.kcal * portion)
        }
        return adjustedItems(applying: applied, excluding: excluded, portion: portion).reduce(KetoMacros.zero) { sum, item in
            sum + KetoMacros(netCarbs: item.netCarbs, fiber: item.fiber, protein: item.protein, fat: item.fat, kcal: item.kcal)
        }
    }

    /// Eingesparte Netto-Kohlenhydrate durch die übernommenen Tausche.
    func carbsSaved(applying applied: Set<Int>, excluding excluded: Set<Int> = [], portion: Double) -> Double {
        max(adjustedTotal(applying: [], excluding: excluded, portion: portion).netCarbs
            - adjustedTotal(applying: applied, excluding: excluded, portion: portion).netCarbs, 0)
    }

    /// Ehrliche Spanne um die geschätzten Netto-Kohlenhydrate: je unsicherer und je gemischter das Gericht, desto breiter.
    /// Etikett-Fotos ("high") ±10 %, sonst ±20 % bzw. ±35 %; gemischte Gerichte (ab 3 Bestandteilen) +10 Punkte.
    /// Mindestens ±2 g, untere Grenze nie unter 0.
    static func range(netCarbs: Double, confidence: String, itemCount: Int, fromLabel: Bool = false) -> (low: Double, high: Double) {
        var share: Double
        switch fromLabel ? "label" : confidence {
        case "label": share = 0.05
        case "high": share = 0.10
        case "low": share = 0.35
        default: share = 0.20
        }
        if itemCount >= 3 && !fromLabel { share += 0.10 }
        let delta = max(netCarbs * share, fromLabel ? 1 : 2)
        return ((max(netCarbs - delta, 0)).rounded(), (netCarbs + delta).rounded())
    }
}

// MARK: - Hauptschritt vor dem Essen (rechnet das Gerät)

/// Der eine nächste Schritt zum Ergebnis.
enum KetoAdvice: Equatable {
    /// Passt ins Budget.
    case fits
    /// Mit diesem Tausch (Index in `swaps`) passt es.
    case swap(Int)
    /// Ohne diesen Bestandteil (Index in `items`) passt es.
    case leaveOut(Int)
    /// Mit halber Portion passt es.
    case halfPortion
    /// Passt heute nicht mehr; kleinste Variante wählen.
    case over

    /// Sucht den kleinsten Eingriff, mit dem der Tag im Budget bleibt: erst nichts, dann ein Tausch,
    /// dann eine Beilage weglassen, dann halbe Portion.
    static func best(for analysis: KetoAnalysis, applied: Set<Int>, excluded: Set<Int>, portion: Double,
                     extra: Double, before: Double, budget: Double) -> KetoAdvice {
        func fits(_ a: Set<Int>, _ e: Set<Int>, _ p: Double) -> Bool {
            before + analysis.adjustedTotal(applying: a, excluding: e, portion: p).netCarbs + extra <= budget + 0.5
        }
        if fits(applied, excluded, portion) { return .fits }
        let swaps = analysis.swaps.indices
            .filter { !applied.contains($0) && analysis.itemIndex(for: analysis.swaps[$0]) != nil }
            .filter { !excluded.contains(analysis.itemIndex(for: analysis.swaps[$0]) ?? -1) }
        if let swap = swaps.first(where: { fits(applied.union([$0]), excluded, portion) }) { return .swap(swap) }
        let sources = analysis.items.indices
            .filter { !excluded.contains($0) && analysis.items[$0].netCarbs > 0 }
            .sorted { analysis.items[$0].netCarbs > analysis.items[$1].netCarbs }
        if let item = sources.first(where: { fits(applied, excluded.union([$0]), portion) }) { return .leaveOut(item) }
        if portion > 0.5, fits(applied, excluded, 0.5) { return .halfPortion }
        return .over
    }
}

// MARK: - Tag und Woche

extension Array where Element == KetoMeal {
    var totals: KetoMacros { reduce(KetoMacros.zero) { $0 + $1.macros } }

    /// Spanne der Netto-Carbs über alle Einträge (Schätzungen mit ihrer Spanne, Etikett und eigene Angaben genau).
    var netRange: (low: Double, high: Double) {
        reduce((0.0, 0.0)) { sum, meal in (sum.0 + meal.netRange.low, sum.1 + meal.netRange.high) }
    }

    /// Mindestens ein Eintrag ist eine KI-Schätzung: Folgeansichten dürfen dann keine genaue Zahl behaupten.
    var containsEstimate: Bool { contains { $0.isEstimate } }

    func on(_ day: Date, calendar: Calendar = .current) -> [KetoMeal] {
        filter { calendar.isDate($0.date, inSameDayAs: day) }
    }
}

/// Ein Tag im Wochenverlauf.
struct DaySummary: Identifiable, Equatable {
    var id: Date { day }
    let day: Date
    let netCarbs: Double
    let mealCount: Int
    let light: CarbLight
    /// Mindestens eine Mahlzeit des Tages ist eine KI-Schätzung.
    var hasEstimate = false

    var hasMeals: Bool { mealCount > 0 }
}

enum KetoStats {
    /// Die letzten `count` Tage bis heute, ältester zuerst.
    static func days(_ meals: [KetoMeal], budget: Double, count: Int = 7, now: Date = .now, calendar: Calendar = .current) -> [DaySummary] {
        let today = calendar.startOfDay(for: now)
        return (0..<count).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let list = meals.on(day, calendar: calendar)
            let carbs = list.reduce(0.0) { $0 + $1.netCarbs }
            return DaySummary(day: day, netCarbs: carbs, mealCount: list.count, light: CarbLight.forDay(netCarbs: carbs, budget: budget),
                              hasEstimate: list.containsEstimate)
        }
    }

    /// Abgeschlossene Tage in Folge, die ins Budget passten. Der laufende Tag zählt noch nicht mit; liegt er schon über dem
    /// Budget, ist die Serie gerissen.
    static func greenStreak(_ meals: [KetoMeal], budget: Double, now: Date = .now, calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        guard fits(meals.on(today, calendar: calendar), budget: budget) else { return 0 }
        var streak = 0
        var day = today
        while let previous = calendar.date(byAdding: .day, value: -1, to: day) {
            let list = meals.on(previous, calendar: calendar)
            guard !list.isEmpty, fits(list, budget: budget) else { break }
            streak += 1
            day = previous
        }
        return streak
    }

    /// Anzahl aller abgeschlossenen Tage mit Einträgen, die ins Budget passten.
    static func greenDays(_ meals: [KetoMeal], budget: Double, now: Date = .now, calendar: Calendar = .current) -> Int {
        fittingDays(meals, budget: budget, now: now, calendar: calendar).count
    }

    /// Diese abgeschlossenen Tage, ältester zuerst.
    static func fittingDays(_ meals: [KetoMeal], budget: Double, now: Date = .now, calendar: Calendar = .current) -> [Date] {
        let today = calendar.startOfDay(for: now)
        let grouped = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        return grouped.filter { $0.key < today && fits($0.value, budget: budget) }.keys.sorted()
    }

    /// Fünf Kalenderwochen bis zur laufenden, jede ab dem ersten Wochentag des Landes. Die letzte enthält auch die kommenden Tage.
    static func calendarWeeks(count: Int = 5, now: Date = .now, calendar: Calendar = .current) -> [[Date]] {
        let today = calendar.startOfDay(for: now)
        let back = (calendar.component(.weekday, from: today) - calendar.firstWeekday + 7) % 7 + (count - 1) * 7
        return (0..<count).map { week in
            (0..<7).compactMap { calendar.date(byAdding: .day, value: week * 7 + $0 - back, to: today) }
        }
    }

    /// Wochenbilanz: von den eingetragenen, abgeschlossenen Tagen der letzten sieben passten so viele ins Budget.
    static func weekResult(_ meals: [KetoMeal], budget: Double, now: Date = .now,
                           calendar: Calendar = .current) -> (fitting: Int, finished: Int) {
        let finished = days(meals, budget: budget, count: 7, now: now, calendar: calendar).dropLast().filter(\.hasMeals)
        return (finished.filter { $0.light == .green }.count, finished.count)
    }

    private static func fits(_ list: [KetoMeal], budget: Double) -> Bool {
        CarbLight.forDay(netCarbs: list.totals.netCarbs, budget: budget) == .green
    }
}

/// Netto-Kohlenhydrate aus den Angaben einer Packung.
enum LabelCarbs {
    enum Kind: String, CaseIterable {
        /// Europa: „Kohlenhydrate“ stehen schon ohne Ballaststoffe da.
        case available
        /// USA und Kanada: „Total Carbohydrate“ enthält die Ballaststoffe noch.
        case total

        /// Übliche Etikett-Art im Land des Nutzers.
        static func usual(region: String) -> Kind { ["US", "CA"].contains(region.uppercased()) ? .total : .available }
    }

    static func net(carbs: Double, fiber: Double, kind: Kind) -> Double {
        kind == .total ? max(carbs - fiber, 0) : max(carbs, 0)
    }
}

/// Stufe des Tages (bezogen nur auf das selbst gewählte Budget): grün im Budget, gelb bis 50 % darüber, rot darüber.
/// Die App zeigt sie nur als Worte und als Überstand der Dose, nie als Farbe.
/// Eine Schätzung aus den Fotos, keine Messung.
enum CarbLight: String, CaseIterable {
    case green, yellow, red

    static func forDay(netCarbs: Double, budget: Double) -> CarbLight {
        guard budget > 0 else { return .green }
        if netCarbs <= budget + 0.5 { return .green }
        if netCarbs <= budget * 1.5 { return .yellow }
        return .red
    }
}

/// Tagebuch als Tabelle (CSV) zum Teilen: immer frei, Daten werden nie eingesperrt.
enum KetoExport {
    static func csv(meals: [KetoMeal]) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime, .withColonSeparatorInTime]
        func clean(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        func number(_ value: Double) -> String { String(Int(value.rounded())) }
        // Schätzungen bleiben auch im Export Schätzungen: Spanne und Quelle stehen in jeder Zeile.
        var lines = ["date;meal;net_carbs_g;net_carbs_low_g;net_carbs_high_g;estimate;fiber_g;protein_g;fat_g;kcal;source;carbs_saved_g"]
        for meal in meals {
            let range = meal.netRange
            lines.append([formatter.string(from: meal.date), clean(meal.name), number(meal.netCarbs), number(range.low),
                          number(range.high), meal.isEstimate ? "yes" : "no", number(meal.fiber),
                          number(meal.protein), number(meal.fat), number(meal.kcal), meal.confidence,
                          number(meal.carbsSaved)].joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }
}
