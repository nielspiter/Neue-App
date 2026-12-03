import Foundation

// Paket P5, Nr. 25 und 26 (Vorbild MacroFactor 23, 24, 26, 28, 29, 30, eigene Umsetzung): frei gestaltete Kacheln
// auf „Heute“. Je Kachel eine Art (Kalorien, Nährwerte, Gewicht, Körperfett, Schritte, Wasser, angeheftete Nährstoffe,
// Einblick), eine eigene Anzeige (gegessen, offen oder Prozent), eine eigene Reihenfolge, „Alle anzeigen“ und
// Wegwischen. Liegt nur auf dem iPhone (`gain.p5.tiles`, kommt mit der Sicherung). Ab Werk aus (V4: zuschaltbare
// Teile ab Werk aus). Schutz geht vor: im Schutzfall keine Körper-, Schritt-, Wasser- und Einblick-Kacheln, zahlenarm
// und im Schutzfall nie eine Restzahl, ein Prozent oder ein Gramm. Reine Rechnung ohne Ansicht, damit die Tests sie
// festhalten; die Ansicht steht in `Views/TodayTilesView.swift`.

/// Art einer Kachel.
enum TodayTileKind: String, Codable, CaseIterable, Identifiable {
    case kcal, protein, carbs, fat, weight, bodyFat, steps, water, nutrient, insight
    var id: String { rawValue }

    /// Zeile der Schutzmatrix, nach der die Kachel fragt.
    var gatedOutput: GatedOutput {
        switch self {
        case .kcal, .protein, .carbs, .fat: return .todayDayCard
        case .nutrient: return .nutrients
        case .weight, .insight: return .progressTrend
        case .bodyFat: return .bodyCompare
        case .steps, .water: return .waterSteps
        }
    }

    var symbol: String {
        switch self {
        case .kcal: return "bolt"
        case .protein: return "fish"
        case .carbs: return "leaf"
        case .fat: return "drop"
        case .weight: return "scalemass"
        case .bodyFat: return "percent"
        case .steps: return "figure.walk"
        case .water: return "drop.fill"
        case .nutrient: return "pin"
        case .insight: return "chart.bar.xaxis"
        }
    }
}

/// Anzeige je Kachel (Nr. 26).
enum TodayTileMode: String, Codable, CaseIterable, Identifiable {
    case eaten, remaining, percent
    var id: String { rawValue }

    var title: String {
        switch self {
        case .eaten: return T("p5.tile.mode.eaten")
        case .remaining: return T("p5.tile.mode.remaining")
        case .percent: return T("p5.tile.mode.percent")
        }
    }
}

/// Eine Kachel: Art, bei angehefteten Nährstoffen der Schlüssel, und die gewählte Anzeige.
struct TodayTile: Codable, Equatable, Hashable, Identifiable {
    var kind: TodayTileKind
    var nutrientKey: String?
    var mode: TodayTileMode

    init(_ kind: TodayTileKind, nutrientKey: String? = nil, mode: TodayTileMode = .eaten) {
        self.kind = kind
        self.nutrientKey = kind == .nutrient ? nutrientKey : nil
        self.mode = mode
    }

    var id: String { kind == .nutrient ? "nutrient." + (nutrientKey ?? "") : kind.rawValue }
}

/// Alle Kacheln in gewählter Reihenfolge und „Alle anzeigen“.
struct TodayTileConfig: Codable, Equatable {
    static let storageKey = "gain.p5.tiles"
    /// Kacheln ein- oder ausgeschaltet (ab Werk aus, V4).
    static let enabledKey = "gain.p5.tiles.on"
    /// So viele Kacheln stehen da, solange „Alle anzeigen“ zu ist.
    static let collapsedCount = 4
    static let allKeys: [String] = [storageKey, enabledKey]

    var tiles: [TodayTile]
    var showAll: Bool

    init(tiles: [TodayTile], showAll: Bool = false) {
        self.tiles = tiles
        self.showAll = showAll
    }

    /// Ab Werk: Kalorien offen, Eiweiß gegessen, Gewicht, Schritte.
    static let standard = TodayTileConfig(tiles: [TodayTile(.kcal, mode: .remaining), TodayTile(.protein),
                                                  TodayTile(.weight), TodayTile(.steps)])

    // MARK: Speichern

    private enum CodingKeys: String, CodingKey { case tiles, showAll }

    /// Gespeicherte Kachel als Text: unbekannte Arten (spätere Fassungen) werden übersprungen statt als Fehler gelesen.
    private struct StoredTile: Decodable {
        let kind: String
        let nutrientKey: String?
        let mode: String?
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let stored: [StoredTile] = try c.decodeIfPresent([StoredTile].self, forKey: .tiles) ?? []
        var list: [TodayTile] = []
        for item in stored {
            guard let kind = TodayTileKind(rawValue: item.kind) else { continue }
            if kind == .nutrient && (item.nutrientKey ?? "").isEmpty { continue }
            let mode: TodayTileMode = TodayTileMode(rawValue: item.mode ?? "") ?? .eaten
            list.append(TodayTile(kind, nutrientKey: item.nutrientKey, mode: mode))
        }
        tiles = list
        showAll = try c.decodeIfPresent(Bool.self, forKey: .showAll) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(tiles, forKey: .tiles)
        try c.encode(showAll, forKey: .showAll)
    }

    /// Doppelte entfernen, Anzeige auf erlaubte Werte setzen.
    func normalized() -> TodayTileConfig {
        var seen = Set<String>()
        var list: [TodayTile] = []
        for tile in tiles where seen.insert(tile.id).inserted {
            var t = tile
            if !TodayTileRules.modes(for: t.kind, hasTarget: true).contains(t.mode) { t.mode = .eaten }
            list.append(t)
        }
        return TodayTileConfig(tiles: list, showAll: showAll)
    }

    /// Leer gespeichert: Standard. Unlesbar: Standard. Eine bewusst leere Liste bleibt leer.
    static func decode(_ raw: String) -> TodayTileConfig {
        guard let data = raw.data(using: .utf8), !data.isEmpty,
              let config = try? JSONDecoder().decode(TodayTileConfig.self, from: data) else { return .standard }
        return config.normalized()
    }

    var encoded: String {
        guard let data = try? JSONEncoder().encode(self) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    // MARK: Ändern

    func contains(_ tile: TodayTile) -> Bool { tiles.contains { $0.id == tile.id } }

    mutating func add(_ tile: TodayTile) {
        guard !contains(tile) else { return }
        tiles.append(tile)
    }

    mutating func remove(id: String) { tiles.removeAll { $0.id == id } }

    /// Weggewischte Kachel an ihren alten Platz zurück („Rückgängig“).
    mutating func restore(_ tile: TodayTile, at index: Int) {
        guard !contains(tile) else { return }
        tiles.insert(tile, at: min(max(index, 0), tiles.count))
    }

    mutating func setMode(_ mode: TodayTileMode, for id: String) {
        guard let i = tiles.firstIndex(where: { $0.id == id }) else { return }
        tiles[i].mode = mode
    }

    mutating func move(fromOffsets: IndexSet, toOffset: Int) {
        // Wie `Array.move(fromOffsets:toOffset:)`, ohne SwiftUI, damit es auch in den Tests läuft (wie `TodayLayout`).
        let moving: [TodayTile] = fromOffsets.sorted().compactMap { tiles.indices.contains($0) ? tiles[$0] : nil }
        let before: Int = fromOffsets.filter { $0 < toOffset }.count
        var rest: [TodayTile] = tiles
        for index in fromOffsets.sorted(by: >) where rest.indices.contains(index) { rest.remove(at: index) }
        let insertAt: Int = min(max(toOffset - before, 0), rest.count)
        rest.insert(contentsOf: moving, at: insertAt)
        tiles = rest
    }

    /// Kacheln, die gerade erscheinen: vom Schutz erlaubt, bei geschlossenem „Alle anzeigen“ nur die ersten.
    func shown(_ state: GateState) -> [TodayTile] {
        let allowed: [TodayTile] = tiles.filter { ProtectionGate.shows($0.kind.gatedOutput, state) }
        return showAll ? allowed : Array(allowed.prefix(Self.collapsedCount))
    }

    /// Wie viele erlaubte Kacheln hinter „Alle anzeigen“ warten.
    func hiddenCount(_ state: GateState) -> Int {
        let allowed: Int = tiles.filter { ProtectionGate.shows($0.kind.gatedOutput, state) }.count
        return showAll ? 0 : max(allowed - Self.collapsedCount, 0)
    }

    /// Kacheln zum Hinzufügen: jede feste Art, die fehlt, und jeder angeheftete Nährstoff, der fehlt.
    func addable(pinned: [String]) -> [TodayTile] {
        var out: [TodayTile] = TodayTileKind.allCases.filter { $0 != .nutrient }.map { TodayTile($0) }
        out += pinned.map { TodayTile(.nutrient, nutrientKey: $0) }
        return out.filter { !contains($0) }
    }
}

/// Inhalt einer Kachel, fertig zum Zeigen.
struct TodayTileContent: Equatable {
    var title: String
    /// Großer Wert („ca. 1.850 kcal“, „62 %“); leer, wenn die Kachel nur einen ruhigen Satz zeigt.
    var value: String
    /// Kleine Zeile darunter („gegessen“, „von 2.900 kcal“, „noch offen“).
    var detail: String
    /// Füllstand 0…1 für den Balken; nil ohne Ziel oder ohne Zahlen.
    var fill: Double?
}

/// Was eine Kachel für heute braucht (ohne SwiftData, damit die Tests es frei bauen).
struct TodayTileInput {
    var totals: Nutrients = Nutrients(kcal: 0, protein: 0, carbs: 0, fat: 0)
    var kcalLow: Double = 0
    var kcalHigh: Double = 0
    var hasEntries: Bool = false
    var estimate: Bool = false
    var proteinEstimate: Bool = false
    var targets: DayTargets = DayTargets(kcal: 0, protein: 0, carbs: nil, fat: nil)
    var hasPlan: Bool = false
    var latestKg: Double?
    var trendChangeKg: Double?
    var latestBodyFat: Double?
    var steps: Int = 0
    var stepGoal: Int?
    var glasses: Int = 0
    var waterGoal: Int?
    var waterOn: Bool = false
    /// Nährstoff → (Summe der bekannten Werte, bekannt?, vollständig?)
    var nutrients: [String: NutrientTotal] = [:]
    var nutrientTargets: [String: NutrientTarget] = [:]
    /// Schnitt der letzten 7 Tage (ohne heute) und aus wie vielen Tagen.
    var weekAverageKcal: Double = 0
    var weekLoggedDays: Int = 0
    var weekHasEstimates: Bool = false
}

enum TodayTileRules {
    /// Mögliche Anzeigen je Art. Ohne Ziel (kein Plan, kein Richtwert, kein Trinkziel) nur „gegessen“.
    static func modes(for kind: TodayTileKind, hasTarget: Bool) -> [TodayTileMode] {
        switch kind {
        case .kcal, .protein, .carbs, .fat, .nutrient, .steps, .water:
            return hasTarget ? [.eaten, .remaining, .percent] : [.eaten]
        case .weight, .bodyFat, .insight:
            return [.eaten]
        }
    }

    /// Nächste Anzeige beim Antippen.
    static func next(after mode: TodayTileMode, in modes: [TodayTileMode]) -> TodayTileMode {
        guard let i = modes.firstIndex(of: mode), !modes.isEmpty else { return modes.first ?? .eaten }
        return modes[(i + 1) % modes.count]
    }

    static func title(_ tile: TodayTile) -> String {
        switch tile.kind {
        case .kcal: return T("p5.tile.kcal")
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        case .weight: return T("p5.tile.weight")
        case .bodyFat: return T("p5.tile.bodyFat")
        case .steps: return T("p5.tile.steps")
        case .water: return T("p5.tile.water")
        case .insight: return T("p5.tile.insight")
        case .nutrient:
            guard let key = tile.nutrientKey, let spec = NutrientCatalog.spec(key) else { return T("p5.tile.nutrient") }
            return NutrientCatalog.title(spec)
        }
    }

    /// Prozent auf 5 gerundet; mit Schätzungen mit „ca.“.
    static func percentText(_ value: Double, of target: Double, estimate: Bool) -> String {
        guard target > 0 else { return "–" }
        let p: Double = (value / target * 100 / 5).rounded() * 5
        let text: String = "\(Int(p)) %"
        return estimate ? T("one.ca", text) : text
    }

    /// Inhalt einer Kachel. `state`: Schutzprüfung. Zahlenarm und Schutzfall: nur ein ruhiger Satz, nie Rest,
    /// Prozent oder Gramm (V3). Kalorien und Nährwerte mit Schätzungen stehen mit „ca.“.
    static func content(_ tile: TodayTile, input: TodayTileInput, state: GateState) -> TodayTileContent {
        let name: String = Self.title(tile)
        if !ProtectionGate.showsNumbers(tile.kind.gatedOutput, state) {
            return TodayTileContent(title: name, value: "", detail: neutral(tile.kind, input: input), fill: nil)
        }
        switch tile.kind {
        case .kcal:
            return food(title: name, mode: tile.mode, value: input.totals.kcal, target: input.hasPlan ? input.targets.kcal : nil,
                        low: input.kcalLow, high: input.kcalHigh, estimate: input.estimate, hasEntries: input.hasEntries,
                        isKcal: true, step: input.estimate ? 50 : 1)
        case .protein:
            return food(title: name, mode: tile.mode, value: input.totals.protein, target: input.hasPlan ? input.targets.protein : nil,
                        low: nil, high: nil, estimate: input.proteinEstimate, hasEntries: input.hasEntries,
                        isKcal: false, step: input.proteinEstimate ? 5 : 1)
        case .carbs:
            return food(title: name, mode: tile.mode, value: input.totals.carbs, target: input.hasPlan ? input.targets.carbs : nil,
                        low: nil, high: nil, estimate: input.estimate, hasEntries: input.hasEntries,
                        isKcal: false, step: input.estimate ? 5 : 1)
        case .fat:
            return food(title: name, mode: tile.mode, value: input.totals.fat, target: input.hasPlan ? input.targets.fat : nil,
                        low: nil, high: nil, estimate: input.estimate, hasEntries: input.hasEntries,
                        isKcal: false, step: input.estimate ? 5 : 1)
        case .weight:
            guard let kg = input.latestKg else {
                return TodayTileContent(title: name, value: "–", detail: T("p5.tile.weight.none"), fill: nil)
            }
            let detail: String = input.trendChangeKg.map { T("p5.tile.weight.trend", Units.massText($0, signed: true)) }
                ?? T("p5.tile.weight.last")
            return TodayTileContent(title: name, value: Units.massText(kg), detail: detail, fill: nil)
        case .bodyFat:
            guard let fat = input.latestBodyFat else {
                return TodayTileContent(title: name, value: "–", detail: T("p5.tile.bodyFat.none"), fill: nil)
            }
            return TodayTileContent(title: name, value: "\(fat.oneDecimal) %", detail: T("p5.tile.bodyFat.last"), fill: nil)
        case .steps:
            return count(title: name, mode: tile.mode, value: input.steps, goal: input.stepGoal,
                         unit: T("p5.tile.steps.value"), empty: T("p5.tile.steps.none"))
        case .water:
            guard input.waterOn else {
                return TodayTileContent(title: name, value: "–", detail: T("p5.tile.water.off"), fill: nil)
            }
            return count(title: name, mode: tile.mode, value: input.glasses, goal: input.waterGoal,
                         unit: T("p5.tile.water.value"), empty: T("p5.tile.water.none"))
        case .nutrient:
            return nutrient(tile, title: name, input: input)
        case .insight:
            guard input.weekLoggedDays > 0 else {
                return TodayTileContent(title: name, value: "–", detail: T("p5.tile.insight.none"), fill: nil)
            }
            let value: String = "≈ " + Units.energyText(input.weekAverageKcal.insightStep(50))
            return TodayTileContent(title: name, value: value, detail: T("p5.tile.insight.basis", input.weekLoggedDays), fill: nil)
        }
    }

    /// Ruhiger Satz ohne Zahl (zahlenarm, Schutzfall).
    static func neutral(_ kind: TodayTileKind, input: TodayTileInput) -> String {
        switch kind {
        case .kcal, .protein, .carbs, .fat, .nutrient:
            return input.hasEntries ? T("p5.tile.neutral.logged") : T("p5.tile.neutral.empty")
        case .weight, .bodyFat, .steps, .water, .insight:
            return T("p5.tile.neutral.other")
        }
    }

    private static func amountText(_ value: Double, estimate: Bool, isKcal: Bool) -> String {
        if isKcal { return ApproxDisplay.kcalText(value, estimate: estimate) }
        return ApproxDisplay.gramsText(value, estimate: estimate)
    }

    private static func food(title: String, mode: TodayTileMode, value: Double, target: Double?, low: Double?, high: Double?,
                             estimate: Bool, hasEntries: Bool, isKcal: Bool, step: Double) -> TodayTileContent {
        let fill: Double? = target.flatMap { $0 > 0 ? min(max(value / $0, 0), 1) : nil }
        guard let target, target > 0 else {
            return TodayTileContent(title: title, value: amountText(value, estimate: estimate, isKcal: isKcal),
                                    detail: T("p5.tile.eaten"), fill: nil)
        }
        let targetText: String = isKcal ? Units.energyText(target) : "\(target.whole) g"
        switch mode {
        case .eaten:
            return TodayTileContent(title: title, value: amountText(value, estimate: estimate, isKcal: isKcal),
                                    detail: T("p5.tile.of", targetText), fill: fill)
        case .percent:
            return TodayTileContent(title: title, value: percentText(value, of: target, estimate: estimate),
                                    detail: T("p5.tile.of", targetText), fill: fill)
        case .remaining:
            // „Noch offen“ nie unter null, mit Schätzungen erst „erreicht“, wenn auch das untere Ende reicht.
            switch RemainingValue.make(value: value, target: target, low: low, high: high, step: step) {
            case .open(let rest):
                let restText: String = isKcal ? Units.energyText(rest) : "\(rest.whole) g"
                return TodayTileContent(title: title, value: estimate ? T("one.ca", restText) : restText,
                                        detail: T("p5.tile.open"), fill: fill)
            case .likely:
                return TodayTileContent(title: title, value: T("p5.tile.likely"), detail: T("p5.tile.of", targetText), fill: fill)
            case .reached:
                return TodayTileContent(title: title, value: T("p5.tile.reached"), detail: T("p5.tile.of", targetText), fill: fill)
            }
        }
    }

    private static func count(title: String, mode: TodayTileMode, value: Int, goal: Int?,
                              unit: String, empty: String) -> TodayTileContent {
        guard let goal, goal > 0 else {
            return TodayTileContent(title: title, value: Double(value).whole,
                                    detail: value > 0 ? unit : empty, fill: nil)
        }
        let fill: Double = min(max(Double(value) / Double(goal), 0), 1)
        let goalText: String = T("p5.tile.of", Double(goal).whole)
        switch mode {
        case .eaten:
            return TodayTileContent(title: title, value: Double(value).whole, detail: goalText, fill: fill)
        case .percent:
            return TodayTileContent(title: title, value: percentText(Double(value), of: Double(goal), estimate: false),
                                    detail: goalText, fill: fill)
        case .remaining:
            let rest: Int = max(goal - value, 0)
            if rest == 0 { return TodayTileContent(title: title, value: T("p5.tile.reached"), detail: goalText, fill: fill) }
            return TodayTileContent(title: title, value: Double(rest).whole, detail: T("p5.tile.open"), fill: fill)
        }
    }

    private static func nutrient(_ tile: TodayTile, title: String, input: TodayTileInput) -> TodayTileContent {
        guard let key = tile.nutrientKey, let spec = NutrientCatalog.spec(key) else {
            return TodayTileContent(title: title, value: "–", detail: T("p5.tile.nutrient.unknown"), fill: nil)
        }
        guard let total = input.nutrients[key], total.isKnown else {
            // Foto-Einträge kennen keine Vitamine: „nicht bekannt“, nie 0.
            return TodayTileContent(title: title, value: "–", detail: T("p5.tile.nutrient.unknown"), fill: nil)
        }
        let valueText: String = NutrientCatalog.format(total.value, spec.unit)
        let partial: Bool = !total.isComplete
        let base: String = partial ? T("p5.tile.nutrient.partial") : ""
        guard let target = input.nutrientTargets[key], let goal = target.low ?? target.high, goal > 0 else {
            return TodayTileContent(title: title, value: valueText, detail: partial ? base : T("p5.tile.eaten"), fill: nil)
        }
        let fill: Double = NutrientTargetStatus.fill(value: total.value, target: target)
        let goalText: String = T("p5.tile.of", NutrientCatalog.format(goal, spec.unit))
        let detail: (String) -> String = { partial ? $0 + " · " + base : $0 }
        switch tile.mode {
        case .eaten:
            return TodayTileContent(title: title, value: valueText, detail: detail(goalText), fill: fill)
        case .percent:
            return TodayTileContent(title: title, value: percentText(total.value, of: goal, estimate: false),
                                    detail: detail(goalText), fill: fill)
        case .remaining:
            let rest: Double = max(goal - total.value, 0)
            // Obergrenze (z. B. Salz): „noch bis zur Grenze“; Mindestwert: „noch offen“.
            if rest <= 0 {
                return TodayTileContent(title: title, value: target.low != nil ? T("p5.tile.reached") : valueText,
                                        detail: detail(goalText), fill: fill)
            }
            let restText: String = NutrientCatalog.format(rest, spec.unit)
            return TodayTileContent(title: title, value: restText,
                                    detail: detail(target.low != nil ? T("p5.tile.open") : T("p5.tile.untilLimit")), fill: fill)
        }
    }
}
