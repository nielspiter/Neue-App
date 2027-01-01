import CoreTransferable
import Foundation
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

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
    /// Kalendertag beim Eintragen („2026-12-28“). Nach einem Flug bleibt die Mahlzeit an ihrem Tag. Leer = ältere Einträge.
    var day: String = ""

    init(date: Date = .now, name: String, macros: KetoMacros, confidence: String = "manual",
         swapsUsed: Int = 0, carbsSaved: Double = 0, photo: Data? = nil, photoIsOutdated: Bool = false,
         photoShowsSwap: Bool = false, items: [KetoItem] = [], calendar: Calendar = TextLanguage.calendar) {
        self.date = date
        self.day = DayKey.key(date, calendar: calendar)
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
    func repeated(at date: Date = .now, calendar: Calendar = TextLanguage.calendar) -> KetoMeal {
        KetoMeal(date: date, name: name, macros: macros, confidence: confidence, swapsUsed: 0, carbsSaved: 0,
                 photo: photo, photoIsOutdated: showsOldFood, photoShowsSwap: photoShowsSwap, items: items, calendar: calendar)
    }

    /// Kalendertag des Eintrags.
    func dayKey(calendar: Calendar = TextLanguage.calendar) -> String { day.isEmpty ? DayKey.key(date, calendar: calendar) : day }

    /// Neuer Zeitpunkt; der Tag wandert nur mit, wenn sich der Zeitpunkt wirklich ändert.
    func move(to new: Date, calendar: Calendar = TextLanguage.calendar) {
        guard new != date else { return }
        date = new
        day = DayKey.key(new, calendar: calendar)
    }

    /// Geänderte Werte übernehmen (`nil` = nicht angefasst). Nur eigene Kohlenhydrate machen den Eintrag zur eigenen Angabe;
    /// wer nur Eiweiß oder Fett ändert, behält die Schätzung mit ihrer Spanne.
    func change(net: Double? = nil, protein: Double? = nil, fat: Double? = nil, fiber: Double? = nil) {
        let before = (net: netCarbs, protein: self.protein, fat: self.fat)
        if let net, net != netCarbs {
            netCarbs = net
            confidence = "manual"
            carbsSaved = 0
        }
        if let protein { self.protein = protein }
        if let fat { self.fat = fat }
        if let fiber { self.fiber = fiber }
        kcal = max(kcal + (netCarbs - before.net) * 4 + (self.protein - before.protein) * 4 + (self.fat - before.fat) * 9, 0)
    }
}

/// Kalendertag als Text, unabhängig von späteren Zeitzonen.
enum DayKey {
    static func key(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let parts = gregorian(calendar).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// Beginn dieses Tages im Kalender des Geräts.
    static func date(_ key: String, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let noon = gregorian(calendar).date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
        return noon.map { calendar.startOfDay(for: $0) }
    }

    private static func gregorian(_ calendar: Calendar) -> Calendar {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        return gregorian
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
    /// "none" = geschätzt, "read" = vom Etikett abgelesen, "unreadable" = Etikett da, Zahl nicht lesbar,
    /// "conflict" = gelesene Werte widersprechen sich (setzt nur die App). `nil` = ältere Antwort.
    var label: String? = nil
    /// Woher die Menge stammt: "seen", "package", "stated" oder "guess".
    var portionFrom: String? = nil
    /// Gedruckte Werte, auf die Portion umgerechnet.
    var labelCarbs: Double? = nil
    var sugarAlcohols: Double? = nil
    var erythritol: Double? = nil
    var allulose: Double? = nil
    var sugarAlcoholName: String? = nil

    enum CodingKeys: String, CodingKey {
        case name, grams, netCarbs = "net_carbs_g", fiber = "fiber_g", protein = "protein_g", fat = "fat_g", kcal
        case mainCarbSource = "main_carb_source", basis, label, portionFrom = "portion_from", labelCarbs = "label_carbs_g"
        case sugarAlcohols = "label_sugar_alcohols_g", erythritol = "label_erythritol_g", allulose = "label_allulose_g"
        case sugarAlcoholName = "sugar_alcohol_name"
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
        label = try c.decodeIfPresent(String.self, forKey: .label)
        portionFrom = try c.decodeIfPresent(String.self, forKey: .portionFrom)
        labelCarbs = try c.decodeIfPresent(Double.self, forKey: .labelCarbs)
        sugarAlcohols = try c.decodeIfPresent(Double.self, forKey: .sugarAlcohols)
        erythritol = try c.decodeIfPresent(Double.self, forKey: .erythritol)
        allulose = try c.decodeIfPresent(Double.self, forKey: .allulose)
        sugarAlcoholName = try c.decodeIfPresent(String.self, forKey: .sugarAlcoholName)
    }

    /// Andere Menge desselben Lebensmittels.
    func scaled(by factor: Double) -> KetoItem {
        var item = self
        item.grams *= factor
        item.netCarbs *= factor
        item.fiber *= factor
        item.protein *= factor
        item.fat *= factor
        item.kcal *= factor
        item.labelCarbs = labelCarbs.map { $0 * factor }
        item.sugarAlcohols = sugarAlcohols.map { $0 * factor }
        item.erythritol = erythritol.map { $0 * factor }
        item.allulose = allulose.map { $0 * factor }
        return item
    }

    /// Rechnung vom gedruckten Wert zum Netto-Wert; `nil`, wenn nichts abgelesen wurde.
    func labelValues(kind: LabelCarbs.Kind) -> LabelValues? {
        guard label == "read" || label == "conflict", let labelCarbs else { return nil }
        return LabelValues(kind: kind, carbs: labelCarbs, fiber: fiber, sugarAlcohols: sugarAlcohols ?? 0, erythritol: erythritol ?? 0,
                           allulose: allulose ?? 0)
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
            item.label = "none"
            result[itemIndex] = item
        }
        return result.enumerated().filter { !excluded.contains($0.offset) }.map { $0.element.scaled(by: portion) }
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
    /// dann eine Beilage weglassen, dann halbe Portion. `allowsLess == false` = nur Tausche, kein Rat zum Weglassen.
    static func best(for analysis: KetoAnalysis, applied: Set<Int>, excluded: Set<Int>, portion: Double,
                     extra: Double, before: Double, budget: Double, allowsLess: Bool = true) -> KetoAdvice {
        func fits(_ a: Set<Int>, _ e: Set<Int>, _ p: Double) -> Bool {
            before + analysis.adjustedTotal(applying: a, excluding: e, portion: p).netCarbs + extra <= budget + 0.5
        }
        if fits(applied, excluded, portion) { return .fits }
        let swaps = analysis.swaps.indices
            .filter { !applied.contains($0) && analysis.itemIndex(for: analysis.swaps[$0]) != nil }
            .filter { !excluded.contains(analysis.itemIndex(for: analysis.swaps[$0]) ?? -1) }
        if let swap = swaps.first(where: { fits(applied.union([$0]), excluded, portion) }) { return .swap(swap) }
        guard allowsLess else { return .over }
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

    func on(_ day: Date, calendar: Calendar = TextLanguage.calendar) -> [KetoMeal] {
        let key = DayKey.key(day, calendar: calendar)
        return filter { $0.dayKey(calendar: calendar) == key }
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
    /// Grenze, die an diesem Tag galt; `nil` = Tagebuch ohne Grenze, dann gibt es auch kein Urteil.
    var limit: Double?

    var isJudged: Bool { hasMeals && limit != nil }
    var hasMeals: Bool { mealCount > 0 }
}

enum KetoStats {
    /// Die letzten `count` Tage bis heute, ältester zuerst. Jeder Tag zählt mit der Grenze, die an ihm galt.
    static func days(_ meals: [KetoMeal], limits: BudgetHistory, count: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [DaySummary] {
        let today = calendar.startOfDay(for: now)
        return (0..<count).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let list = meals.on(day, calendar: calendar)
            let carbs = list.reduce(0.0) { $0 + $1.netCarbs }
            let limit = limits.limit(on: DayKey.key(day, calendar: calendar))
            return DaySummary(day: day, netCarbs: carbs, mealCount: list.count, light: CarbLight.forDay(netCarbs: carbs, budget: limit ?? 0),
                              hasEstimate: list.containsEstimate, limit: limit)
        }
    }

    static func days(_ meals: [KetoMeal], budget: Double, count: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [DaySummary] {
        days(meals, limits: BudgetHistory(always: budget), count: count, now: now, calendar: calendar)
    }

    /// Abgeschlossene Tage in Folge, die ins Budget passten. Der laufende Tag zählt noch nicht mit; liegt er schon über dem
    /// Budget, ist die Serie gerissen.
    static func greenStreak(_ meals: [KetoMeal], limits: BudgetHistory, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let today = calendar.startOfDay(for: now)
        let grouped = Dictionary(grouping: meals) { $0.dayKey(calendar: calendar) }
        func fits(_ day: Date) -> Bool? {
            let key = DayKey.key(day, calendar: calendar)
            guard let list = grouped[key], let limit = limits.limit(on: key) else { return nil }
            return CarbLight.forDay(netCarbs: list.totals.netCarbs, budget: limit) == .green
        }
        guard fits(today) ?? true else { return 0 }
        var streak = 0
        var day = today
        while let previous = calendar.date(byAdding: .day, value: -1, to: day), fits(previous) == true {
            streak += 1
            day = previous
        }
        return streak
    }

    static func greenStreak(_ meals: [KetoMeal], budget: Double, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        greenStreak(meals, limits: BudgetHistory(always: budget), now: now, calendar: calendar)
    }

    /// Anzahl aller abgeschlossenen Tage mit Einträgen, die ins Budget passten.
    static func greenDays(_ meals: [KetoMeal], limits: BudgetHistory, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        fittingDays(meals, limits: limits, now: now, calendar: calendar).count
    }

    static func greenDays(_ meals: [KetoMeal], budget: Double, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        greenDays(meals, limits: BudgetHistory(always: budget), now: now, calendar: calendar)
    }

    /// Diese abgeschlossenen Tage, ältester zuerst.
    static func fittingDays(_ meals: [KetoMeal], limits: BudgetHistory, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let today = DayKey.key(now, calendar: calendar)
        let grouped = Dictionary(grouping: meals) { $0.dayKey(calendar: calendar) }
        return grouped.filter { key, list in
            guard key < today, let limit = limits.limit(on: key) else { return false }
            return CarbLight.forDay(netCarbs: list.totals.netCarbs, budget: limit) == .green
        }.keys.sorted().compactMap { DayKey.date($0, calendar: calendar) }
    }

    /// Fünf Kalenderwochen bis zur laufenden, jede ab dem ersten Wochentag des Landes. Die letzte enthält auch die kommenden Tage.
    static func calendarWeeks(count: Int = 5, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [[Date]] {
        let today = calendar.startOfDay(for: now)
        let back = (calendar.component(.weekday, from: today) - calendar.firstWeekday + 7) % 7 + (count - 1) * 7
        return (0..<count).map { week in
            (0..<7).compactMap { calendar.date(byAdding: .day, value: week * 7 + $0 - back, to: today) }
        }
    }

    /// Wochenbilanz: von den eingetragenen, abgeschlossenen Tagen der letzten sieben passten so viele ins Budget. Tage ohne Grenze zählen nicht.
    static func weekResult(_ meals: [KetoMeal], limits: BudgetHistory, now: Date = .now,
                           calendar: Calendar = TextLanguage.calendar) -> (fitting: Int, finished: Int) {
        let finished = days(meals, limits: limits, count: 7, now: now, calendar: calendar).dropLast().filter(\.isJudged)
        return (finished.filter { $0.light == .green }.count, finished.count)
    }

    static func weekResult(_ meals: [KetoMeal], budget: Double, now: Date = .now,
                           calendar: Calendar = TextLanguage.calendar) -> (fitting: Int, finished: Int) {
        weekResult(meals, limits: BudgetHistory(always: budget), now: now, calendar: calendar)
    }
}

/// Welche Tagesgrenze ab welchem Tag gilt. Ein neues Budget bewertet frühere Tage nicht neu.
struct BudgetHistory: Codable, Equatable {
    struct Entry: Codable, Equatable {
        /// Kalendertag, ab dem die Grenze gilt.
        var from: String
        /// `nil` = Tagebuch ohne Grenze (Schwangerschaft, Stillzeit).
        var limit: Double?
    }

    private(set) var entries: [Entry] = []

    init() {}
    init(always limit: Double?) { entries = [Entry(from: "", limit: limit)] }

    /// Ab diesem Tag gilt eine neue Grenze; mehrere Änderungen an einem Tag zählen als eine.
    mutating func set(_ limit: Double?, from day: String) {
        guard entries.last?.limit != limit || entries.isEmpty else { return }
        entries.removeAll { $0.from >= day }
        if let last = entries.last, last.limit == limit { return }
        entries.append(Entry(from: day, limit: limit))
    }

    /// Vor dem ersten Eintrag gilt die erste bekannte Grenze.
    func limit(on day: String) -> Double? {
        (entries.last { $0.from <= day } ?? entries.first)?.limit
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
    /// Tabelle passend zum Plan. Mit Insulin steht der Satz zur Dosis in jeder Zeile, weil einzelne Zeilen weitergegeben werden.
    static func csv(meals: [KetoMeal], plan: KetoPlan?, doseText: String) -> String {
        csv(meals: meals, showsCalories: plan?.showsCalories ?? true, note: plan?.showsDoseWarning ?? false ? doseText : nil)
    }

    /// - Parameters:
    ///   - showsCalories: `false` bei Hinweis auf eine Essstörung: Dann fehlt die Spalte ganz.
    ///   - note: Text für eine letzte Spalte; `nil` = keine solche Spalte.
    static func csv(meals: [KetoMeal], showsCalories: Bool = true, note: String? = nil, calendar: Calendar = TextLanguage.calendar) -> String {
        // Tag und Uhrzeit wie im Tagebuch, nicht in Weltzeit: Sonst stünde eine Mahlzeit um 0:30 Uhr am Vortag.
        func moment(_ meal: KetoMeal) -> String {
            let parts = calendar.dateComponents([.hour, .minute, .second], from: meal.date)
            return meal.dayKey(calendar: calendar) + String(format: "T%02d:%02d:%02d", parts.hour ?? 0, parts.minute ?? 0, parts.second ?? 0)
        }
        // Text, der wie eine Formel beginnt, bekommt ein Hochkomma; Tabellenprogramme rechneten ihn sonst aus.
        func clean(_ text: String) -> String {
            let safe = text.first.map { "=+-@".contains($0) } ?? false ? "'" + text : text
            return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        // Ganze Zahlen ohne Komma, 0,4 g bleiben 0.4.
        func number(_ value: Double) -> String {
            let tenth = (value * 10).rounded() / 10
            return tenth == tenth.rounded() ? String(Int(tenth)) : String(tenth)
        }
        // Schätzungen bleiben auch im Export Schätzungen: Spanne und Quelle stehen in jeder Zeile.
        let energy = showsCalories ? ["kcal"] : []
        var lines = [(["date", "meal", "net_carbs_g", "net_carbs_low_g", "net_carbs_high_g", "estimate", "fiber_g", "protein_g", "fat_g"]
            + energy + ["source", "carbs_saved_g"] + (note == nil ? [] : ["note"])).joined(separator: ";")]
        for meal in meals {
            let range = meal.netRange
            let values = [moment(meal), clean(meal.name), number(meal.netCarbs), number(range.low),
                          number(range.high), meal.isEstimate ? "yes" : "no", number(meal.fiber), number(meal.protein), number(meal.fat)]
            let end = [meal.confidence, number(meal.carbsSaved)] + (note.map { [clean($0)] } ?? [])
            lines.append((values + (showsCalories ? [number(meal.kcal)] : []) + end).joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }
}

/// Die Tabelle als Datei „Ketoblick.csv“. Als bloßer Text geteilt, käme eine Textdatei an, die Excel nicht als Tabelle öffnet.
struct KetoTable: Transferable {
    let csv: String

    /// Mit UTF-8-Kennung am Anfang: Ohne sie zeigt Excel Umlaute als Zeichensalat.
    var data: Data { Data(("\u{FEFF}" + Self.localized(csv)).utf8) }

    /// Mit Dezimalkomma in der Region stehen auch die Zahlen mit Komma da: Aus „12.5“ machte ein deutsches Excel den 12. Mai.
    static func localized(_ csv: String, locale: Locale = .current) -> String {
        guard locale.decimalSeparator == "," else { return TableRegion.adapted(csv, locale: locale) }
        return csv.replacingOccurrences(of: "(?<=;)(-?[0-9]+)\\.([0-9]+)(?=;|\n|$)", with: "$1,$2", options: .regularExpression)
    }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { table in table.data }
            .suggestedFileName("Ketoblick.csv")
    }
}
