import Foundation

// Nährstoff-Übersicht: weitere Nährwerte (Ballaststoffe, Vitamine, Mineralstoffe, Alkohol …) je Eintrag speichern,
// je Tag und Zeitraum zusammenzählen und ehrlich sagen, aus wie vielen Einträgen sie bekannt sind.
// Grundregel: Werte kommen nur aus der Datenbank (Open Food Facts, auf die gegessene Menge umgerechnet), aus eigenen
// Gerichten mit solchen Zutaten oder aus eigener Eingabe (Alkohol im Schnell-Eintrag). Ein Foto liefert nie Vitamine:
// Foto-Einträge sind „nicht bekannt“, nie 0. Reine Rechnungen ohne Ansicht, damit die Tests sie festhalten.

// MARK: - Katalog

enum NutrientCatalog {
    /// Alkohol in Gramm. Open Food Facts nennt ihn in % vol; umgerechnet mit 0,789 g je ml (Dichte von Alkohol).
    static let alcohol = NutrientSpec(key: "alcohol", name: "alcohol", unit: .g, group: .other)
    /// Energie je Gramm Alkohol (für den Schnell-Eintrag).
    static let alcoholKcalPerGram = 7.0
    static let alcoholDensity = 0.789

    /// Alle Nährstoffe der Übersicht, in der Reihenfolge der Anzeige.
    static var all: [NutrientSpec] { OpenFoodFacts.nutrientSpecs + [alcohol] }

    static func spec(_ key: String) -> NutrientSpec? { all.first { $0.key == key } }

    /// Name für Überschriften. Unterwerte („davon Zucker“) bekommen hier einen eigenen Namen ohne „davon“.
    static func title(_ spec: NutrientSpec) -> String {
        switch spec.group {
        case .carbs, .fat: return T("nutrx.name.\(spec.name)")
        case .other, .micro: return T("nutr.\(spec.name)")
        }
    }

    /// Name in Listen unter Kohlenhydraten bzw. Fett („davon Zucker“).
    static func rowLabel(_ spec: NutrientSpec) -> String { T("nutr.\(spec.name)") }

    /// „3,2 g“, „120 mg“, „2,5 µg“: kleine Werte mit Nachkommastellen, damit nichts zu „0“ wird.
    static func format(_ value: Double, _ unit: NutrientUnit) -> String {
        let digits = value >= 10 ? 0...0 : (value >= 1 ? 0...1 : 0...2)
        return "\(value.formatted(.number.precision(.fractionLength(digits)))) \(unit.symbol)"
    }
}

extension OpenFoodFacts {
    /// Alkohol aus `nutriments` („alcohol_100g“ in % vol) als Gramm je 100. Nur 0…100 % vol, sonst nichts.
    static func alcoholNutrient(_ nutriments: [String: Any]) -> FoodNutrient? {
        guard let vol = number(nutriments["alcohol_100g"]), vol.isFinite, vol > 0, vol <= 100 else { return nil }
        return FoodNutrient(spec: NutrientCatalog.alcohol, per100: vol * NutrientCatalog.alcoholDensity)
    }
}

// MARK: - Speichern am Eintrag

enum NutrientStorage {
    static func encode(_ values: [String: Double]) -> Data? {
        let clean = values.filter { $0.value.isFinite && $0.value >= 0 }
        guard !clean.isEmpty else { return nil }
        return try? JSONEncoder().encode(clean)
    }

    static func decode(_ data: Data?) -> [String: Double] {
        guard let data else { return [:] }
        return (try? JSONDecoder().decode([String: Double].self, from: data)) ?? [:]
    }

    /// Alle Werte mal `factor` (Anteil einer Portion).
    static func scale(_ values: [String: Double], _ factor: Double) -> [String: Double] {
        values.mapValues { $0 * max(factor, 0) }
    }

    /// Summe mehrerer Zutaten. Bekannt ist ein Nährstoff nur, wenn ihn jede Zutat kennt; fehlt er bei einer, wäre die
    /// Summe zu niedrig und sähe trotzdem fertig aus. Eine Zutat ohne jede Angabe macht das Gericht „nicht bekannt“.
    static func combine(_ parts: [[String: Double]?]) -> [String: Double] {
        guard !parts.isEmpty else { return [:] }
        let lists = parts.map { $0 ?? [:] }
        guard var keys = lists.first.map({ Set($0.keys) }) else { return [:] }
        for list in lists.dropFirst() { keys.formIntersection(list.keys) }
        var out: [String: Double] = [:]
        for key in keys { out[key] = lists.reduce(0.0) { $0 + ($1[key] ?? 0) } }
        return out
    }
}

extension Meal {
    /// Weitere Nährwerte dieses Eintrags für die gegessene Menge (Schlüssel wie `NutrientSpec.key`, Anzeige-Einheit).
    /// Leer heißt „nicht bekannt“ (Foto, Text, eigene Zahl), nie 0.
    var micros: [String: Double] {
        get { NutrientStorage.decode(microsData) }
        set { microsData = NutrientStorage.encode(newValue) }
    }

}

extension FoodProduct {
    /// Weitere Nährwerte für die gegessene Menge: Menge / 100 × Wert je 100, wie die vier Hauptwerte.
    func micros(amount: Double) -> [String: Double] {
        var out: [String: Double] = [:]
        for n in extras { out[n.spec.key] = n.value(amount: amount) }
        return out
    }
}

// MARK: - Zusammenzählen

/// Ein Eintrag, einmal für die Rechnung gelesen (die weiteren Nährwerte liegen als JSON am Eintrag; so wird jeder
/// Eintrag nur einmal entpackt). Ohne SwiftData, damit die Tests Einträge frei bauen können.
struct NutrientEntry: Equatable {
    let date: Date
    let name: String
    let kcal: Double
    let carbs: Double
    let micros: [String: Double]

    init(date: Date, name: String, kcal: Double, carbs: Double = 0, micros: [String: Double] = [:]) {
        self.date = date
        self.name = name
        self.kcal = kcal
        self.carbs = carbs
        self.micros = micros
    }

    init(_ meal: Meal) {
        self.init(date: meal.date, name: meal.name, kcal: meal.kcal, carbs: meal.carbs, micros: meal.micros)
    }

    func value(_ key: String) -> Double? { micros[key] }
}

/// Summe eines Nährstoffs über Einträge, mit Angabe, wie viel davon bekannt ist.
struct NutrientTotal: Equatable {
    let key: String
    /// Summe der bekannten Werte.
    let value: Double
    /// Einträge, die diesen Wert kennen.
    let knownEntries: Int
    let totalEntries: Int
    /// Kalorien der Einträge mit bekanntem Wert und aller Einträge (für „≈ 40 % der Kalorien“).
    let knownKcal: Double
    let totalKcal: Double

    var isKnown: Bool { knownEntries > 0 }
    /// Alle Einträge kennen den Wert: die Summe ist vollständig.
    var isComplete: Bool { totalEntries > 0 && knownEntries == totalEntries }
    /// Anteil der Kalorien mit bekanntem Wert (0…1); ohne Kalorien nach Einträgen.
    var kcalShare: Double {
        if totalKcal > 0 { return min(max(knownKcal / totalKcal, 0), 1) }
        return totalEntries > 0 ? Double(knownEntries) / Double(totalEntries) : 0
    }
}

/// Teil des Tages für „Wann am Tag“.
enum DayPart: String, CaseIterable, Identifiable {
    case morning, midday, afternoon, evening

    var id: String { rawValue }
    var title: String { T("nutrx.part.\(rawValue)") }

    /// Morgen 4–11 Uhr, Mittag 11–15, Nachmittag 15–18, Abend 18–4 Uhr.
    static func of(hour: Int) -> DayPart {
        switch hour {
        case 4..<11: return .morning
        case 11..<15: return .midday
        case 15..<18: return .afternoon
        default: return .evening
        }
    }
}

/// Eine Quelle eines Nährstoffs: Lebensmittel (Name ohne Mengenangabe), Summe und wie oft gegessen.
struct NutrientSource: Equatable {
    let name: String
    let value: Double
    let count: Int
}

/// Datenlage eines Zeitraums: wie viele Einträge überhaupt weitere Nährwerte haben.
struct NutrientCoverage: Equatable {
    let knownEntries: Int
    let totalEntries: Int
    let knownKcal: Double
    let totalKcal: Double

    var kcalShare: Double {
        if totalKcal > 0 { return min(max(knownKcal / totalKcal, 0), 1) }
        return totalEntries > 0 ? Double(knownEntries) / Double(totalEntries) : 0
    }
}

enum NutrientMath {
    /// Summe eines Nährstoffs über diese Einträge.
    static func total(_ key: String, entries: [NutrientEntry]) -> NutrientTotal {
        var value = 0.0, known = 0, knownKcal = 0.0, totalKcal = 0.0
        for meal in entries {
            totalKcal += meal.kcal
            if let v = meal.value(key) {
                value += v
                known += 1
                knownKcal += meal.kcal
            }
        }
        return NutrientTotal(key: key, value: value, knownEntries: known, totalEntries: entries.count,
                             knownKcal: knownKcal, totalKcal: totalKcal)
    }

    /// Wie viele Einträge irgendeinen weiteren Nährwert kennen (Vollständigkeit der Daten).
    static func coverage(_ entries: [NutrientEntry]) -> NutrientCoverage {
        var known = 0, knownKcal = 0.0, totalKcal = 0.0
        for meal in entries {
            totalKcal += meal.kcal
            if !meal.micros.isEmpty {
                known += 1
                knownKcal += meal.kcal
            }
        }
        return NutrientCoverage(knownEntries: known, totalEntries: entries.count, knownKcal: knownKcal, totalKcal: totalKcal)
    }

    /// Einträge vom Starttag bis vor `end` (Tagesbeginn).
    static func entries(_ entries: [NutrientEntry], from start: Date, to end: Date) -> [NutrientEntry] {
        entries.filter { $0.date >= start && $0.date < end }
    }

    /// Schnitt je Tag über einen Zeitraum: Summe der bekannten Werte geteilt durch die Tage, an denen der Wert
    /// mindestens einmal bekannt ist. `days` sagt, aus wie vielen Tagen. Tage ohne bekannten Wert zählen nicht (nie 0).
    static func dailyAverage(_ key: String, entries: [NutrientEntry], calendar: Calendar = .current) -> (value: Double, days: Int) {
        let groups = Dictionary(grouping: entries.filter { $0.value(key) != nil }) { calendar.startOfDay(for: $0.date) }
        guard !groups.isEmpty else { return (0, 0) }
        let sum = groups.values.reduce(0.0) { acc, list in acc + list.reduce(0.0) { $0 + ($1.value(key) ?? 0) } }
        return (sum / Double(groups.count), groups.count)
    }

    /// Balken für das Diagramm: je Tag (oder Kalenderwoche) der Schnitt der Tagessummen mit bekanntem Wert.
    /// Tage ohne bekannten Wert bekommen keinen Balken. Gleiche Einteilung wie `InsightMath.series`.
    static func series(_ key: String, entries: [NutrientEntry], from start: Date, now: Date = .now, bucketDays: Int = 1,
                       calendar: Calendar = .current) -> [InsightPoint] {
        let size = max(bucketDays, 1)
        let rangeStart = calendar.startOfDay(for: start)
        var first = rangeStart
        if size == 7, let week = calendar.dateInterval(of: .weekOfYear, for: first) { first = week.start }
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        var perDay: [Date: Double] = [:]
        for meal in entries where meal.date >= rangeStart && meal.date < end {
            guard let v = meal.value(key) else { continue }
            perDay[calendar.startOfDay(for: meal.date), default: 0] += v
        }
        var buckets: [Int: (sum: Double, count: Int)] = [:]
        for (day, value) in perDay {
            let offset = calendar.dateComponents([.day], from: first, to: day).day ?? 0
            let k = offset / size
            let old = buckets[k] ?? (sum: 0, count: 0)
            buckets[k] = (sum: old.sum + value, count: old.count + 1)
        }
        return buckets.keys.sorted().compactMap { k in
            guard let b = buckets[k], let date = calendar.date(byAdding: .day, value: k * size, to: first) else { return nil }
            return InsightPoint(date: date, value: b.sum / Double(b.count), days: b.count)
        }
    }

    /// Name ohne Mengenangabe am Ende („Skyr (150 g)“ → „Skyr“), damit dasselbe Lebensmittel zusammengezählt wird.
    static func sourceName(_ name: String) -> String {
        var n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let range = n.range(of: #"\s*\([^()]*\)$"#, options: .regularExpression) { n.removeSubrange(range) }
        return n.isEmpty ? name : n
    }

    /// Größte Quellen eines Werts (bekannte Werte), größte zuerst. `value` gibt `nil`, wenn der Wert unbekannt ist.
    static func topSources(_ entries: [NutrientEntry], limit: Int = 6, value: (NutrientEntry) -> Double?) -> [NutrientSource] {
        var groups: [String: (name: String, value: Double, count: Int)] = [:]
        for meal in entries {
            guard let v = value(meal), v > 0 else { continue }
            let name = sourceName(meal.name)
            let key = name.lowercased()
            let old = groups[key] ?? (name: name, value: 0, count: 0)
            groups[key] = (name: old.name, value: old.value + v, count: old.count + 1)
        }
        return groups.values
            .sorted { $0.value != $1.value ? $0.value > $1.value : $0.name < $1.name }
            .prefix(limit)
            .map { NutrientSource(name: $0.name, value: $0.value, count: $0.count) }
    }

    /// Anteil je Tagesteil (0…1, Summe 1) über alle bekannten Werte; leer, wenn nichts bekannt ist.
    static func dayParts(_ entries: [NutrientEntry], calendar: Calendar = .current, value: (NutrientEntry) -> Double?) -> [DayPart: Double] {
        var sums: [DayPart: Double] = [:]
        for meal in entries {
            guard let v = value(meal), v > 0 else { continue }
            sums[DayPart.of(hour: calendar.component(.hour, from: meal.date)), default: 0] += v
        }
        let total = sums.values.reduce(0, +)
        guard total > 0 else { return [:] }
        return sums.mapValues { $0 / total }
    }

    /// Kohlenhydrate ohne mehrwertige Alkohole (Zuckeralkohole): nur aus Einträgen, die Polyole kennen; sonst `nil`.
    /// In der EU sind Ballaststoffe in den Kohlenhydraten schon nicht enthalten.
    static func netCarbs(_ entries: [NutrientEntry]) -> Double? {
        let polyols = total("polyols", entries: entries)
        guard polyols.isKnown else { return nil }
        let carbs = entries.reduce(0.0) { $0 + $1.carbs }
        return max(carbs - polyols.value, 0)
    }
}

// MARK: - Richtwerte

/// Richtwert eines Nährstoffs: mindestens (`low`), höchstens (`high`) oder beides. Beide leer: kein Richtwert.
struct NutrientTarget: Codable, Equatable {
    var low: Double?
    var high: Double?

    var isEmpty: Bool { low == nil && high == nil }
}

/// Eine Änderung eines Richtwerts, für „Frühere Werte“.
struct NutrientTargetChange: Codable, Equatable {
    let key: String
    let date: Date
    let low: Double?
    let high: Double?
}

/// Wie ein Wert zum Richtwert steht. Unvollständige Tage sagen nie „zu wenig“: es kann noch Unbekanntes fehlen.
enum NutrientTargetStatus: Equatable {
    /// Kein Richtwert oder kein bekannter Wert.
    case none
    /// Mindestwert erreicht und (falls gesetzt) unter der Obergrenze.
    case within
    /// Unter dem Mindestwert, obwohl alle Einträge den Wert kennen.
    case below
    /// Unter dem Mindestwert, aber nicht alle Einträge kennen den Wert: offen.
    case open
    /// Über der Obergrenze (schon mit den bekannten Werten).
    case above

    static func make(total: NutrientTotal, target: NutrientTarget?) -> NutrientTargetStatus {
        guard let target, !target.isEmpty, total.isKnown else { return .none }
        if let high = target.high, total.value > high { return .above }
        if let low = target.low, total.value < low { return total.isComplete ? .below : .open }
        if target.low == nil && !total.isComplete { return .open }
        return .within
    }

    /// Füllstand zum Mindestwert (0…1), sonst zur Obergrenze.
    static func fill(value: Double, target: NutrientTarget) -> Double {
        if let low = target.low, low > 0 { return min(max(value / low, 0), 1) }
        if let high = target.high, high > 0 { return min(max(value / high, 0), 1) }
        return 0
    }
}

enum NutrientTargets {
    static let storageKey = "gain.nutrients.targets"
    static let historyKey = "gain.nutrients.targetHistory"

    /// Richtwerte für Erwachsene nach den Referenzwerten der DGE (D-A-CH), wo die DGE keinen Wert nennt nach EFSA.
    /// Ohne Angabe des Geschlechts gelten die Werte für Männer; jeder Wert lässt sich ändern oder abschalten.
    static func defaults(sex: GainPlan.Sex?, age: Int?) -> [String: NutrientTarget] {
        let female = sex == .female
        let older = (age ?? 30) >= 51
        func pick(_ m: Double, _ f: Double) -> NutrientTarget { NutrientTarget(low: female ? f : m, high: nil) }
        return [
            "fiber": NutrientTarget(low: 30, high: nil),
            "salt": NutrientTarget(low: nil, high: 6),
            "caffeine": NutrientTarget(low: nil, high: 400),
            "potassium": NutrientTarget(low: 4000, high: nil),
            "calcium": NutrientTarget(low: 1000, high: nil),
            "magnesium": pick(350, 300),
            "iron": pick(11, older ? 10 : 16),
            "zinc": pick(14, 8),
            "phosphorus": NutrientTarget(low: 550, high: nil),
            "iodine": NutrientTarget(low: older ? 180 : 200, high: nil),
            "selenium": pick(70, 60),
            "vitamin-a": pick(850, 700),
            "vitamin-d": NutrientTarget(low: 20, high: nil),
            "vitamin-e": pick(14, 12),
            "vitamin-k": pick(70, 60),
            "vitamin-c": pick(110, 95),
            "vitamin-b1": pick(1.2, 1.0),
            "vitamin-b2": pick(1.4, 1.1),
            "vitamin-pp": pick(15, 12),
            "vitamin-b6": pick(1.6, 1.4),
            "vitamin-b9": NutrientTarget(low: 300, high: nil),
            "vitamin-b12": NutrientTarget(low: 4, high: nil)
        ]
    }

    /// Eigene Änderungen (Schlüssel → Richtwert; ein leerer Richtwert heißt „abgeschaltet“).
    static func overrides(_ raw: String) -> [String: NutrientTarget] {
        guard let data = raw.data(using: .utf8), !raw.isEmpty else { return [:] }
        return (try? JSONDecoder().decode([String: NutrientTarget].self, from: data)) ?? [:]
    }

    static func encode(_ overrides: [String: NutrientTarget]) -> String {
        guard let data = try? JSONEncoder().encode(overrides) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    /// Geltender Richtwert: eigene Änderung vor Standard; abgeschaltet oder ohne Standard `nil`.
    static func effective(_ key: String, overrides: [String: NutrientTarget], plan: GainPlan?) -> NutrientTarget? {
        if let own = overrides[key] { return own.isEmpty ? nil : own }
        return defaults(sex: plan?.sex, age: plan?.age)[key]
    }

    /// Richtwert setzen (oder mit `nil` auf den Standard zurück) und die Änderung im Verlauf merken.
    static func set(_ target: NutrientTarget?, for key: String, defaults store: UserDefaults = .standard, now: Date = .now) {
        var all = overrides(store.string(forKey: storageKey) ?? "")
        all[key] = target
        store.set(encode(all), forKey: storageKey)
        var history = self.history(store)
        history.append(NutrientTargetChange(key: key, date: now, low: target?.low, high: target?.high))
        if let data = try? JSONEncoder().encode(Array(history.suffix(200))) { store.set(data, forKey: historyKey) }
    }

    static func history(_ store: UserDefaults = .standard) -> [NutrientTargetChange] {
        guard let data = store.data(forKey: historyKey) else { return [] }
        return (try? JSONDecoder().decode([NutrientTargetChange].self, from: data)) ?? []
    }

    static func history(for key: String, _ store: UserDefaults = .standard) -> [NutrientTargetChange] {
        history(store).filter { $0.key == key }.sorted { $0.date > $1.date }
    }

    /// „mind. 30 g“, „höchstens 6 g“, „20–35 g“.
    static func text(_ target: NutrientTarget, unit: NutrientUnit) -> String {
        switch (target.low, target.high) {
        case let (low?, high?): return T("nutrx.target.range", NutrientCatalog.format(low, unit), NutrientCatalog.format(high, unit))
        case let (low?, nil): return T("nutrx.target.min", NutrientCatalog.format(low, unit))
        case let (nil, high?): return T("nutrx.target.max", NutrientCatalog.format(high, unit))
        default: return T("nutrx.target.none")
        }
    }
}

// MARK: - Angeheftet

/// Nährstoffe, die oben in der Übersicht und in der Tageszeile des Tagebuchs stehen.
enum NutrientPins {
    static let storageKey = "gain.nutrients.pinned"
    static let defaultKeys = ["fiber", "calcium", "iron"]

    static func decode(_ raw: String) -> [String] {
        guard !raw.isEmpty else { return defaultKeys }
        if raw == "-" { return [] }
        return raw.split(separator: ",").map(String.init).filter { NutrientCatalog.spec($0) != nil }
    }

    static func encode(_ keys: [String]) -> String { keys.isEmpty ? "-" : keys.joined(separator: ",") }

    static func toggle(_ key: String, in raw: String) -> String {
        var keys = decode(raw)
        if let i = keys.firstIndex(of: key) { keys.remove(at: i) } else { keys.append(key) }
        return encode(keys)
    }
}

/// Alkohol (33, entschieden 30.11.2026): beide Schalter stehen nur unter App und Daten › Eintragen (`AD-EIN`, D-33).
/// `alcoholFieldKey`: Feld „Alkohol“ im Schnellwert (ab Werk aus). `alcoholShownKey`: Zeile „Alkohol“ in der
/// Nährstoff-Übersicht (ab Werk an, wie bisher).
enum NutrientPrefs {
    static let alcoholFieldKey = "gain.nutrients.alcoholField"
    static let alcoholShownKey = "gain.nutrients.alcoholShown"

    /// Kalorien aus Eiweiß, Kohlenhydraten, Fett und Alkohol (4 / 4 / 9 / 7 kcal je Gramm), auf 5 gerundet.
    static func kcal(protein: Double, carbs: Double, fat: Double, alcohol: Double) -> Double {
        let v = 4 * max(protein, 0) + 4 * max(carbs, 0) + 9 * max(fat, 0) + NutrientCatalog.alcoholKcalPerGram * max(alcohol, 0)
        return (v / 5).rounded() * 5
    }
}
