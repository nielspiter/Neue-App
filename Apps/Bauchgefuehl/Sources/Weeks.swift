import Foundation

/// Durchschnittliches Wachstum, gerechnet aus veröffentlichten Formeln (nichts getippt).
/// Quelle steht in der App unter jeder Woche (`week.source`).
enum Growth {
    /// Robinson HP, Fleming JEE (1975), Br J Obstet Gynaecol 82:702: Scheitel–Steiß-Länge in Millimetern aus dem Schwangerschaftstag
    /// (gültig etwa 6+0 bis 13+6). Umgestellt aus Tage = 8,052 · √(1,037 · SSL) + 23,73.
    static func crownRumpMm(day: Int) -> Double {
        let root = max((Double(day) - 23.73) / 8.052, 0)
        return root * root / 1.037
    }

    /// Regel nach Haase, umgerechnet von Mondmonaten (4 Wochen) auf Wochen: bis zum 5. Monat Monat², danach Monat · 5.
    /// Länge von Kopf bis Fuß in Zentimetern; ab dem Termin zählt die App nicht weiter hoch.
    static func crownHeelCm(week: Int) -> Double {
        let month = Double(min(week, 40)) / 4
        return month <= 5 ? month * month : month * 5
    }

    /// Hadlock FP u. a. (1991), Radiology 181:129: geschätztes Gewicht im Mittel, ln(g) = 0,578 + 0,332 · Woche − 0,00354 · Woche².
    static func weightG(week: Int) -> Double {
        let w = Double(min(week, 40))
        return exp(0.578 + 0.332 * w - 0.00354 * w * w)
    }

    /// Auf zwei Stellen gerundet: 567 → 570, 1210 → 1200. Genauer ist ein Mittelwert nicht.
    static func rounded(_ grams: Double) -> Int {
        let step: Double = grams < 100 ? 5 : (grams < 1000 ? 10 : 100)
        return Int((grams / step).rounded() * step)
    }
}

/// Woche für Woche: Vergleich mit einer Frucht (eigene Zeichnung, `Fruit`) und Richtwerte aus `Growth`.
/// Bis Woche 13 zählt die Länge („so groß wie“), danach das Gewicht („so schwer wie“): Ein Baby von 29 cm ist nicht
/// so groß wie eine Grapefruit, aber so schwer. `week` sind vollendete Wochen (23 = 23+0 bis 23+6).
/// Texte: `wk.<n>.baby`, `wk.<n>.you`, `wk.<n>.tip`, `size.<key>` in Localizable.strings.
struct WeekInfo: Identifiable, Equatable {
    let week: Int
    let sizeKey: String

    var id: Int { week }
    var size: String { T("size.\(sizeKey)") }
    var baby: String { T("wk.\(week).baby") }
    var you: String { T("wk.\(week).you") }
    var tip: String { T("wk.\(week).tip") }

    static let first = 4
    static let last = 42
    /// Ab hier Kopf–Fuß statt Scheitel–Steiß und Vergleich nach Gewicht.
    static let firstByWeight = 14

    var isByWeight: Bool { week >= Self.firstByWeight }

    /// Länge in cm; `nil` für die Wochen 4 und 5 (dafür gibt es keine gültige Formel).
    var lengthCm: Double? {
        if week < 6 { return nil }
        return isByWeight ? Growth.crownHeelCm(week: week) : Growth.crownRumpMm(day: week * 7) / 10
    }

    /// Gewicht erst ab Woche 14; davor ist es zu ungenau.
    var weightG: Int? { isByWeight ? Growth.rounded(Growth.weightG(week: week)) : nil }

    /// Beschriftung der Messlinie: „29 cm“, „23 mm“.
    var lengthText: String {
        guard let lengthCm else { return T("size.tiny") }
        if lengthCm < 6 { return T("unit.mm", Int((lengthCm * 10).rounded())) }
        return T("unit.cm", Int(lengthCm.rounded()))
    }

    var weightText: String? {
        guard let weightG else { return nil }
        return weightG >= 1000 ? T("unit.kg", (Double(weightG) / 1000).oneDecimal) : T("unit.g", weightG)
    }

    /// „So schwer wie eine Grapefruit“ bzw. „So groß wie eine Himbeere“.
    var headline: String { T(isByWeight ? "week.headline.weight" : "week.headline.size", size) }

    /// „Etwa 29 cm von Kopf bis Fuß, rund 570 g“.
    var measures: String {
        guard lengthCm != nil else { return T("size.tiny") }
        guard let weightText else { return T("size.sitting", lengthText) }
        return T("size.standing", lengthText, weightText)
    }

    static let all: [WeekInfo] = [
        // nach Länge (Scheitel–Steiß)
        "poppy", "sesame", "lentil", "blueberry", "raspberry", "cherry", "strawberry", "fig", "lime", "peapod",
        // nach Gewicht: 14 = 90 g … 40 = 3,6 kg
        "kiwi", "lemon", "peach", "apple", "pear", "avocado", "tomato", "mango", "cucumber", "grapefruit",
        "papaya", "cauliflower", "coconut", "pointedcabbage", "butternut", "hokkaido", "pineapple", "redcabbage", "cabbage", "honeydew",
        "melon", "spaghettisquash", "watermelon", "smallpumpkin", "jackfruit", "bigwatermelon", "pumpkin", "pumpkin", "pumpkin"
    ].enumerated().map { WeekInfo(week: first + $0.offset, sizeKey: $0.element) }

    /// Woche zwischen 4 und 42 (davor zeigt die App Woche 4).
    static func info(for week: Int) -> WeekInfo {
        all[min(max(week, first), last) - first]
    }

    /// Meilensteine und übliche Vorsorge (Deutschland), als Hinweis auf der Wochenseite.
    static func milestone(for week: Int) -> CareStep? {
        CareStep.all.first { $0.isVisit && $0.contains(week: week) } ?? CareStep.all.first { $0.contains(week: week) }
    }
}

/// Übliche Vorsorge und Meilensteine in vollendeten Wochen („8+0 bis 11+6“).
/// Ultraschall: Mutterschafts-Richtlinien des G-BA, Abschnitt A.5 (8+0–11+6, 18+0–21+6, 28+0–31+6); Zuckertest 24+0–27+6.
struct CareStep: Identifiable, Equatable {
    let id: String
    let weeks: ClosedRange<Int>
    /// Untersuchung zum Abhaken; sonst nur ein Meilenstein.
    let isVisit: Bool

    var title: String { T("ms.\(id)") }

    func contains(week: Int) -> Bool { weeks.contains(week) }

    var range: String {
        weeks.count == 1 ? "\(weeks.lowerBound)+0" : T("care.range", "\(weeks.lowerBound)+0", "\(weeks.upperBound)+6")
    }

    enum State: Equatable { case done, now, past, upcoming }

    /// Ein Haken nur, wenn sie ihn selbst gesetzt hat. Vergangenes ohne Haken heißt „Zeitraum vorbei“, nie „erledigt“.
    func state(week: Int?, done: Set<String>) -> State {
        if isVisit, done.contains(id) { return .done }
        guard let week else { return .upcoming }
        if contains(week: week) { return .now }
        return week > weeks.upperBound ? .past : .upcoming
    }

    static let all: [CareStep] = [
        CareStep(id: "us1", weeks: 8...11, isVisit: true),
        CareStep(id: "tri2", weeks: 13...13, isVisit: false),
        CareStep(id: "us2", weeks: 18...21, isVisit: true),
        CareStep(id: "glucose", weeks: 24...27, isVisit: true),
        CareStep(id: "tri3", weeks: 28...28, isVisit: false),
        CareStep(id: "us3", weeks: 28...31, isVisit: true),
        CareStep(id: "leave", weeks: 34...34, isVisit: false),
        CareStep(id: "term", weeks: 37...37, isVisit: false),
        CareStep(id: "due", weeks: 40...40, isVisit: false)
    ]

    static let doneKey = "bauch.careDone"

    static func done(_ raw: String) -> Set<String> { Set(raw.split(separator: ",").map(String.init)) }

    static func toggled(_ id: String, in raw: String) -> String {
        var set = done(raw)
        if set.remove(id) == nil { set.insert(id) }
        return set.sorted().joined(separator: ",")
    }
}
