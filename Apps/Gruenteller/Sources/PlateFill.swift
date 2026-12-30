import Foundation
import PhotoCore

/// Ein Feld auf dem Teller: wie voll es ist und woher der größte Beitrag stammt.
struct PlateField: Equatable, Sendable {
    enum Source: Equatable, Sendable {
        /// Aus einem Foto geschätzt; das Feld zeigt dieses Foto.
        case photo(UUID)
        /// Ohne Foto eingetragen oder abgehakt; das Feld zeigt ein Bild der Zutat oder ihren Namen (`FieldMotif`).
        case own
    }

    /// 0 = noch Platz, 1 = etwas, 2 = voll.
    var level: Int
    var source: Source = .own
    /// Jod aus Algen: Das Feld bleibt leer, heißt aber „unklar“ statt „noch Platz“.
    var isUnclear = false

    static let empty = PlateField(level: 0)

    /// Das eine Wort je Stufe, auf jeder Seite gleich: „gut“, „etwas“, „noch Platz“.
    var word: String { isUnclear ? T("light.unclear") : T(level == 2 ? "light.green" : level == 1 ? "light.yellow" : "light.red") }
    static let allEmpty: [Nutrient: PlateField] = Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, .empty) })
}

/// Rechnet aus, was in den sechs Feldern liegt. Nur auf dem Gerät.
enum PlateFill {
    struct Meal: Sendable {
        var id: UUID
        var name: String
        var date: Date
        var amounts: NutrientAmounts
        var hasPhoto: Bool
    }

    /// Jod und B12 sieht kein Foto: Was dort liegt, hat immer der Nutzer angegeben.
    static func isInvisible(_ nutrient: Nutrient) -> Bool { nutrient == .iodine || nutrient == .b12 }

    /// Die Mahlzeit hinter einem Feld und wie oft es sie in der Woche gab.
    struct Share: Sendable {
        var meal: Meal
        var times: Int
    }

    /// Zeigt das Feld ein Foto, ist es dessen Mahlzeit, sonst die mit dem größten Beitrag. Ohne jeden Beitrag `nil`.
    static func share(of nutrient: Nutrient, field: PlateField, week: WeekStatus, meals: [Meal], calendar: Calendar = TextLanguage.calendar) -> Share? {
        let eaten = counted(meals, in: week, calendar: calendar)
        let pool = dishes(eaten)
        var pick = pool.max { $0.amounts[nutrient] < $1.amounts[nutrient] }
        if field.level > 0, case .photo(let id) = field.source, let shown = pool.first(where: { $0.id == id }) { pick = shown }
        guard let pick, pick.amounts[nutrient] > 0 else { return nil }
        return Share(meal: pick, times: eaten.filter { $0.name.lowercased() == pick.name.lowercased() }.count)
    }

    private static func counted(_ meals: [Meal], in week: WeekStatus, calendar: Calendar) -> [Meal] {
        meals.filter { week.countedDays.contains(calendar.startOfDay(for: $0.date)) }
    }

    /// Jedes Gericht einmal, mit seinem jüngsten Teller; das jüngste zuerst.
    private static func dishes(_ meals: [Meal]) -> [Meal] {
        var newest: [String: Meal] = [:]
        for meal in meals {
            let key = meal.name.lowercased()
            if let known = newest[key], known.date >= meal.date { continue }
            newest[key] = meal
        }
        return newest.values.sorted { $0.date == $1.date ? $0.name < $1.name : $0.date > $1.date }
    }

    /// Felder einer Woche: Stand aus dem Wochenschnitt, Bild aus der Mahlzeit mit dem größten Beitrag. Liegt eine noch nicht
    /// gezeigte Mahlzeit höchstens 20 % darunter, kommt sie dran, damit nicht ein Foto alle Felder füllt.
    static func week(_ week: WeekStatus, meals: [Meal], covered: Set<Nutrient> = [], calendar: Calendar = TextLanguage.calendar) -> [Nutrient: PlateField] {
        let pool = dishes(counted(meals, in: week, calendar: calendar))
        var used: Set<UUID> = []
        var fields = PlateField.allEmpty
        for nutrient in [Nutrient.iron, .calcium, .protein, .omega3, .iodine, .b12] {
            let light = week.coverage(for: nutrient)?.light ?? .empty
            let level = light.fill
            if light == .unclear { fields[nutrient] = PlateField(level: 0, isUnclear: true) }
            guard level > 0 else { continue }
            let ranked = pool.sorted { $0.amounts[nutrient] > $1.amounts[nutrient] }
            guard let top = ranked.first, top.hasPhoto, !isInvisible(nutrient), !covered.contains(nutrient) else {
                fields[nutrient] = PlateField(level: level, source: .own)
                continue
            }
            let close = ranked.filter { $0.hasPhoto && $0.amounts[nutrient] >= top.amounts[nutrient] * 0.8 }
            let pick = close.first { !used.contains($0.id) } ?? top
            used.insert(pick.id)
            fields[nutrient] = PlateField(level: level, source: .photo(pick.id))
        }
        return fields
    }

    /// Füllt eine abgehakte Ergänzung dieses Feld? „Unklar“ hebt sie nie auf. Danach richten sich Feld, Überschrift, Plus und
    /// der Satz darunter; keine Ansicht entscheidet das selbst.
    static func isFilledByTick(_ insight: NutrientInsight, covered: Set<Nutrient>) -> Bool {
        covered.contains(insight.nutrient) && insight.level != .unclear
    }

    /// Nährstoffe, die nur wegen der Ergänzung „gut“ heißen: Das Essen selbst liefert dort weniger.
    static func onlyByTick(_ insights: [NutrientInsight], covered: Set<Nutrient>) -> [Nutrient] {
        insights.filter { isFilledByTick($0, covered: covered) && $0.level != .much }.map(\.nutrient)
    }

    /// Felder eines einzelnen Tellers. `covered`: heute abgehakte Ergänzungen, `extras`: was der Nutzer am Ergebnis angetippt hat.
    static func plate(_ id: UUID, insights: [NutrientInsight], extras: NutrientAmounts = .zero, covered: Set<Nutrient> = [],
                      hasPhoto: Bool = true) -> [Nutrient: PlateField] {
        var fields = PlateField.allEmpty
        for insight in insights {
            let nutrient = insight.nutrient
            if insight.level == .unclear {
                fields[nutrient] = PlateField(level: 0, isUnclear: true)
                continue
            }
            if isFilledByTick(insight, covered: covered) {
                fields[nutrient] = PlateField(level: 2, source: .own)
                continue
            }
            let level = insight.level.fill
            let isOwn = !hasPhoto || isInvisible(nutrient) || extras[nutrient] > insight.amount / 2
            fields[nutrient] = PlateField(level: level, source: isOwn ? .own : .photo(id))
        }
        return fields
    }
}

/// Welche Stelle des Fotos ein Feld am Ergebnis zeigt.
enum PlateSource {
    struct Part: Equatable, Sendable {
        var box: ItemBox
        /// Zeigt schon ein anderes Feld diese Zutat, kommt eine andere Stelle von ihr dran.
        var isSecond: Bool
    }

    /// Je Nährstoff die Zutat mit dem größten Beitrag. Ohne bekannte Lage kein Eintrag, nie ersatzweise eine andere Zutat.
    static func parts(_ items: [PlateItem]) -> [Nutrient: Part] {
        var out: [Nutrient: Part] = [:]
        var used: Set<String> = []
        for nutrient in [Nutrient.iron, .protein, .calcium, .omega3] {
            let best = items.max { $0.amounts[nutrient] < $1.amounts[nutrient] }
            guard let best, best.amounts[nutrient] > 0, let box = best.box, box.isUsable else { continue }
            out[nutrient] = Part(box: box, isSecond: used.contains(best.id))
            used.insert(best.id)
        }
        return out
    }

    /// Quadrat innerhalb der Zutat, in Anteilen des Fotos: zuerst die Mitte, beim zweiten Mal weiter unten links.
    static func square(_ part: Part, in size: CGSize) -> CGRect {
        let width = part.box.w * size.width
        let height = part.box.h * size.height
        let side = min(width, height) * 0.62
        let left = part.box.x * size.width + (width - side) * (part.isSecond ? 0.25 : 0.5)
        let top = part.box.y * size.height + (height - side) * (part.isSecond ? 1 : 0.5)
        return CGRect(x: left / size.width, y: top / size.height, width: side / size.width, height: side / size.height)
    }
}

extension NutrientInsight.Level {
    var fill: Int {
        switch self {
        case .much: return 2
        case .some: return 1
        case .little, .unclear: return 0
        }
    }
}

/// Überschriften, die der Teller selbst erzählt.
enum PlateStory {
    /// Überschrift am Ergebnis: die stärksten Nährstoffe, dann der erste leere Platz oder das gerade Ergänzte.
    static func result(_ insights: [NutrientInsight], covered: Set<Nutrient> = [], added: Nutrient? = nil) -> String {
        let open = insights.filter { !PlateFill.isFilledByTick($0, covered: covered) }
        let strong = open.filter { $0.level == .much }.sorted { $0.ratio > $1.ratio }.prefix(2).map(\.nutrient.inSentence)
        let first: String
        switch strong.count {
        case 0: first = T("result.title.none")
        case 1: first = T("result.title.one", strong[0])
        default: first = T("result.title.two", strong[0], strong[1])
        }
        if let added, let now = open.first(where: { $0.nutrient == added }), now.level == .much || now.level == .some {
            return first + ",\n" + T("result.title.added", added.inSentence) + "."
        }
        if let empty = Self.gap(insights, covered: covered) { return first + ".\n" + T("room.for", empty.inSentence) }
        return first + "."
    }

    /// Satz unter dem Teller zu Feldern, die nur wegen einer abgehakten Ergänzung voll sind.
    static func tickNote(_ insights: [NutrientInsight], covered: Set<Nutrient>) -> String? {
        let names = PlateFill.onlyByTick(insights, covered: covered).map(\.title)
        return names.isEmpty ? nil : T("result.covered", names.formatted(.list(type: .and)))
    }

    /// Der leerste Platz eines Tellers.
    static func gap(_ insights: [NutrientInsight], covered: Set<Nutrient> = []) -> Nutrient? {
        insights.filter { $0.level == .little && !PlateFill.isFilledByTick($0, covered: covered) }.min { $0.ratio < $1.ratio }?.nutrient
    }

    /// Genau ein Lebensmittel mit Menge für den leersten Platz des Tellers; was im Haus ist, wird nicht vorgeschlagen.
    static func idea(_ insights: [NutrientInsight], covered: Set<Nutrient> = [], owned: Set<String> = []) -> GapFoods.Food? {
        guard let empty = gap(insights, covered: covered) else { return nil }
        return GapFoods.foods(for: empty).first { !owned.contains($0.id) }
    }

    /// Nährstoff, der in allen vier Wochen mit Daten leer blieb; sonst `nil`.
    static func emptyForWeeks(_ weeks: [WeekStatus]) -> Nutrient? {
        guard weeks.count == 4, weeks.allSatisfy({ $0.plateCount > 0 }) else { return nil }
        let always = Nutrient.allCases.filter { nutrient in weeks.allSatisfy { $0.coverage(for: nutrient)?.light == .red } }
        let last = weeks[weeks.count - 1]
        return always.min { (last.coverage(for: $0)?.ratio ?? 0) < (last.coverage(for: $1)?.ratio ?? 0) }
    }

    /// Überschrift im Verlauf (älteste Woche zuerst, die laufende zuletzt).
    static func journey(_ weeks: [WeekStatus]) -> String {
        guard weeks.contains(where: { $0.plateCount > 0 }) else { return T("journey.empty.title") }
        if let empty = emptyForWeeks(weeks) { return T("journey.title.empty", empty.title) }
        let full = weeks.last?.greenCount ?? 0
        switch full {
        case 0: return T("journey.title.none")
        case 1: return T("journey.title.one")
        case 6: return T("week.title.full")
        default: return T("journey.title.many", full)
        }
    }

    /// Vollste der gezeigten Wochen mit mindestens drei erfassten Tagen, bei Gleichstand die jüngste (älteste Woche zuerst übergeben).
    static func best(_ weeks: [WeekStatus]) -> Int? {
        var best: Int?
        for (index, week) in weeks.enumerated() where week.loggedDays >= 3 {
            if let known = best, weeks[known].greenCount > week.greenCount { continue }
            best = index
        }
        return best
    }

    /// Eine Aussage zum Weg: „Deine beste Woche: vier von sechs Plätzen voll.“
    static func road(full: Int?, language: String = Bundle.main.preferredLocalizations.first ?? "de") -> String {
        switch full {
        case nil, 0: return T("journey.road")
        case 1: return T("journey.best.one")
        case 6: return T("journey.best.full")
        case let count?: return T("journey.best.many", number(count, language: language).lowercased())
        }
    }

    /// Überschrift der Woche bei mehreren leeren Feldern: „Vier Plätze sind noch frei, vor allem für Jod.“
    static func openPlaces(_ count: Int, first: Nutrient, short: Bool = false,
                           language: String = Bundle.main.preferredLocalizations.first ?? "de") -> String {
        let word = number(count, language: language)
        return short ? T("week.title.gaps.short", word) : T("week.title.gaps", word, first.inSentence)
    }

    /// Überschrift im Einkauf: „Zwei Dinge für die leeren Plätze.“
    static func shopping(open count: Int, language: String = Bundle.main.preferredLocalizations.first ?? "de") -> String {
        switch count {
        case 0: return T("shop.title.none")
        case 1: return T("shop.title.one")
        default: return T("shop.title.many", number(count, language: language))
        }
    }

    /// Zahl als Wort bis zwölf, am Satzanfang groß. Polnisch zeigt Ziffern: Dort hängt die Form des Worts vom ganzen Satz ab.
    static func number(_ value: Int, language: String) -> String {
        guard value <= 12, language != "pl" else { return String(value) }
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: language)
        let word = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return word.prefix(1).uppercased() + word.dropFirst()
    }

    /// Kurze Zeile unter einem Teller: der stärkste Nährstoff in Worten.
    static func strongest(_ amounts: NutrientAmounts, seaweed: Bool = false, day: DayCover = .none, targets: NutrientTargets) -> String? {
        let known = Nutrient.allCases.filter { day.level($0, amounts: amounts, seaweed: seaweed, targets: targets) != .unclear }
        let ranked = known.map { ($0, amounts[$0] / max(targets.daily[$0], 0.0001)) }
        guard let top = ranked.max(by: { $0.1 < $1.1 }) else { return nil }
        let level = NutrientInsight.level(for: top.1)
        guard level != .little else { return nil }
        return T(level == .much ? "row.much" : "row.some", top.0.inSentence)
    }
}
