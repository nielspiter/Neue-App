import Foundation
import PhotoCore

/// Ehrliche Kalorien-Schätzung: Spanne statt einer scheingenauen Zahl, verstecktes Fett nachfragen.
/// Alles wird auf dem iPhone gerechnet (Messlatte A7, A12, B1.1, B1.2).
enum MealEstimate {
    /// Spanne als Vielfache des geschätzten Werts (untere, obere Grenze). Abgestimmt am öffentlichen Teller-Satz
    /// (20 nachgewogene Nutrition5k-Teller, Veröffentlichungs-Modell, 30.11., `docs/qualitaet/teller/gainplate.json`):
    /// ×0,77 bis ×1,23 traf 14 von 20 Tellern. Die Freigaberegel (G-15) zählt eine Kalorienspanne nur bis zum
    /// 1,6-Fachen als Treffer, Eiweiß bis zum 1,8-Fachen; „niedrig“ bleibt ehrlich breiter und zählt dann nicht.
    static func factors(confidence: Confidence) -> (low: Double, high: Double) {
        switch confidence {
        case .high: return (0.85, 1.2)
        case .medium: return (0.77, 1.23)
        case .low: return (0.65, 1.4)
        }
    }

    static func proteinFactors(confidence: Confidence) -> (low: Double, high: Double) {
        switch confidence {
        case .high: return (0.8, 1.25)
        case .medium: return (0.68, 1.22)
        case .low: return (0.6, 1.4)
        }
    }

    /// Höchste Breite (obere durch untere Grenze) je Stufe; Runden darf die Spanne nicht darüber hinaus ziehen.
    static func maxRatio(confidence: Confidence, protein: Bool) -> Double {
        let f = protein ? proteinFactors(confidence: confidence) : factors(confidence: confidence)
        return f.high / f.low
    }

    /// Angezeigte Sicherheit = Stufe der KI. Gemischte Gerichte sind laut Anweisung nie „hoch“; seit der Messung mit dem
    /// Veröffentlichungs-Modell lagen sie nicht weiter daneben als ungemischte, darum keine Extra-Breite mehr.
    static func shown(_ confidence: Confidence, mixedDish: Bool) -> Confidence {
        mixedDish && confidence == .high ? .medium : confidence
    }

    /// Kalorienspanne, auf 10 kcal gerundet, ohne die Höchstbreite der Stufe zu überschreiten.
    static func range(kcal: Double, confidence: Confidence, mixedDish: Bool) -> (low: Double, high: Double) {
        let c = shown(confidence, mixedDish: mixedDish)
        let f = factors(confidence: c)
        let low = max((kcal * f.low / 10).rounded() * 10, 0)
        var high = (kcal * f.high / 10).rounded() * 10
        let cap = (low * maxRatio(confidence: c, protein: false) / 10).rounded(.down) * 10
        if low > 0 { high = min(high, cap) }
        return (low, max(high, low))
    }

    /// Eiweiß-Spanne, auf ganze Gramm gerundet, ohne die Höchstbreite der Stufe zu überschreiten.
    static func proteinRange(protein: Double, confidence: Confidence, mixedDish: Bool) -> (low: Double, high: Double) {
        let c = shown(confidence, mixedDish: mixedDish)
        let f = proteinFactors(confidence: c)
        let low = max((protein * f.low).rounded(), 0)
        var high = (protein * f.high).rounded()
        if low > 0 { high = min(high, (low * maxRatio(confidence: c, protein: true)).rounded(.down)) }
        return (low, max(high, low))
    }

    /// Breite Spanne (oben fast doppelt so hoch wie unten): Dann sagt die App ausdrücklich, welcher Wert ins Tagebuch geht.
    static func isWide(low: Double, high: Double) -> Bool { low > 0 && high / low >= 1.9 }

    /// Große Unsicherheit: gemischtes Gericht oder obere Grenze mindestens doppelt so hoch wie die untere.
    /// Früher stand dann die Fett-Frage vor dem Portionsregler (Urteil Astra 2, Punkt 4); seit G-15-Hebel 1 steht die
    /// eine Frage des Tellers (`PlateQuestion`) immer direkt unter der Spanne, bei „niedrig“ in jedem Fall.
    static func isVeryUnsure(low: Double, high: Double, mixedDish: Bool) -> Bool {
        mixedDish || (low > 0 && high >= 2 * low)
    }

    /// Angezeigte Stufe mit Rückfrage (Prüfer-Bedingung): Steht eine Frage aus oder wurde sie mit „Weiß ich nicht“
    /// übersprungen, zeigt die App statt „mittel“ die breitere Spanne „niedrig“. Erst die Antwort gibt „mittel“ frei.
    /// „niedrig“ der KI bleibt auch nach einer Antwort „niedrig“; „hoch“ hat nie eine Frage.
    static func tier(_ confidence: Confidence, mixedDish: Bool, question: PlateQuestion, state: QuestionState) -> Confidence {
        let c = shown(confidence, mixedDish: mixedDish)
        guard question != .none, state != .answered, c == .medium else { return c }
        return .low
    }

    /// Mindestbreite in absoluten Zahlen (G-15-Hebel 3): Kleine Portionen lagen prozentual am weitesten daneben.
    /// Eine Spanne reicht darum immer mindestens 60 kcal und 5 g Eiweiß unter und über den Schätzwert.
    static let minKcalHalfWidth = 60.0
    static let minProteinHalfWidth = 5.0

    /// Spanne auf mindestens ±`minHalf` um den Schätzwert erweitert (unten abgerundet, oben aufgerundet auf `step`).
    static func widened(_ r: (low: Double, high: Double), value: Double, minHalf: Double,
                        step: Double) -> (low: Double, high: Double) {
        guard value > 0 else { return r }
        let low = min(r.low, max(((value - minHalf) / step).rounded(.down) * step, 0))
        let high = max(r.high, ((value + minHalf) / step).rounded(.up) * step)
        return (low, high)
    }

    /// Passt die Spanne in die Höchstbreite (obere durch untere Grenze)?
    static func fits(_ r: (low: Double, high: Double), cap: Double) -> Bool {
        r.low > 0 && r.high <= r.low * cap + 1e-9
    }

    /// Bei „niedrig“ darf auch die Mindestbreite das Höchstmaß nicht sprengen (G-15: „niedrig“ höchstens 2,2-fach):
    /// Dann bleibt die untere Grenze der Faktor-Spanne, und die obere wächst nur bis zum Höchstmaß.
    static func capped(_ wide: (low: Double, high: Double), base: (low: Double, high: Double), cap: Double,
                       step: Double) -> (low: Double, high: Double) {
        if fits(wide, cap: cap) || wide == base { return wide }
        guard base.low > 0 else { return base }
        let high = max(min(wide.high, (base.low * cap / step).rounded(.down) * step), base.high)
        return (base.low, high)
    }

    /// Eine Stufe tiefer: „hoch“ → „mittel“ → „niedrig“.
    static func lower(_ c: Confidence) -> Confidence { c == .high ? .medium : .low }

    /// Kalorien- und Eiweiß-Spanne eines Tellers samt angezeigter Stufe; dieselbe Regel für Foto und Text.
    /// 1. Stufe aus KI und Rückfrage (`tier`). 2. Spanne nach den Faktoren der Stufe (`range`, unverändert).
    /// 3. Mindestens ±60 kcal; passt das nicht in die Höchstbreite der Stufe, eine Stufe tiefer (bis „niedrig“).
    /// 4. Eiweiß mindestens ±5 g, aber nur bis zur Eiweiß-Höchstbreite seiner Stufe. Die Eiweiß-Stufe ist die der
    ///    Kalorien, außer die KI nennt für das Eiweiß eine niedrigere (`proteinConfidence`, Rezept-Fassung 6): Eiweiß ist
    ///    auf Fotos schwerer zu sehen. Die Faktoren je Stufe bleiben dieselben; höher als die Kalorien wird sie nie.
    static func plateSpan(kcal: Double, protein: Double, confidence: Confidence, mixedDish: Bool,
                          question: PlateQuestion = .none, state: QuestionState = .open,
                          proteinConfidence: Confidence? = nil) -> PlateSpan {
        var t = tier(confidence, mixedDish: mixedDish, question: question, state: state)
        // `t` enthält das gemischte Gericht schon, darum hier ohne `mixedDish`.
        var k = range(kcal: kcal, confidence: t, mixedDish: false)
        var wide = widened(k, value: kcal, minHalf: minKcalHalfWidth, step: 10)
        while kcal > 0 && t != .low && !fits(wide, cap: maxRatio(confidence: t, protein: false)) {
            t = lower(t)
            k = range(kcal: kcal, confidence: t, mixedDish: false)
            wide = widened(k, value: kcal, minHalf: minKcalHalfWidth, step: 10)
        }
        let kc = capped(wide, base: k, cap: maxRatio(confidence: t, protein: false), step: 10)
        let pt: Confidence = proteinTier(kcalTier: t, own: proteinConfidence)
        let p = proteinRange(protein: protein, confidence: pt, mixedDish: false)
        let pw = widened(p, value: protein, minHalf: minProteinHalfWidth, step: 1)
        let pc = capped(pw, base: p, cap: maxRatio(confidence: pt, protein: true), step: 1)
        return PlateSpan(low: kc.low, high: kc.high, proteinLow: pc.low, proteinHigh: pc.high, shown: t, proteinShown: pt)
    }

    /// Eiweiß-Stufe: die eigene Stufe der KI, aber nie höher als die angezeigte Stufe der Kalorien; ohne eigene Stufe
    /// die der Kalorien.
    static func proteinTier(kcalTier: Confidence, own: Confidence?) -> Confidence {
        guard let own else { return kcalTier }
        return own.level < kcalTier.level ? own : kcalTier
    }

    /// Eigene Eiweiß-Stufe einer Antwort der KI (`nil` bei älteren Antworten ohne das Feld).
    static func proteinConfidence(of analysis: MealAnalysis) -> Confidence? {
        guard let raw = analysis.proteinConfidence, !raw.isEmpty else { return nil }
        return Confidence(raw)
    }

    /// Spanne und angezeigte Stufe für eine Antwort der KI (Foto oder Text), gleiche Regel wie im Foto-Ergebnis.
    /// Ohne Rückfrage (Text-Eintrag): Stufe der KI.
    static func span(for analysis: MealAnalysis) -> (low: Double, high: Double, shown: Confidence) {
        let s = plateSpan(for: analysis)
        return (s.low, s.high, s.shown)
    }

    /// Eiweiß-Spanne für eine Antwort der KI (Foto oder Text), gleiche Regel wie im Foto-Ergebnis.
    static func proteinSpan(for analysis: MealAnalysis) -> (low: Double, high: Double) {
        let s = plateSpan(for: analysis)
        return (s.proteinLow, s.proteinHigh)
    }

    /// Ganze Spanne einer Antwort der KI ohne Rückfrage (Text, Speisekarte, Packungen), mit eigener Eiweiß-Stufe.
    static func plateSpan(for analysis: MealAnalysis) -> PlateSpan {
        plateSpan(kcal: analysis.total.kcal, protein: analysis.total.protein,
                  confidence: Confidence(analysis.confidence), mixedDish: analysis.mixedDish,
                  proteinConfidence: proteinConfidence(of: analysis))
    }

    /// Gespeichert und angezeigt wird der wahrscheinlichste Wert, auf 10 kcal gerundet (keine Scheingenauigkeit).
    static func rounded(_ kcal: Double) -> Double { (kcal / 10).rounded() * 10 }
}

/// Spanne eines Tellers: Kalorien, Eiweiß und die Stufe, die dazu angezeigt und gespeichert wird.
struct PlateSpan: Equatable {
    let low: Double
    let high: Double
    let proteinLow: Double
    let proteinHigh: Double
    let shown: Confidence
    /// Eigene Stufe des Eiweißes (nie höher als `shown`).
    let proteinShown: Confidence
}

/// Die eine Rückfrage je Teller (Prüfer: höchstens eine, mit einem Tippen, immer mit „Weiß ich nicht“).
enum PlateQuestion: String, Equatable {
    case portion, plate, fat, none

    /// Welche Frage die App stellt. Die KI nennt die größte Unsicherheit (`main_uncertainty`). „hoch“ bekommt keine Frage.
    /// „niedrig“ bekommt immer eine (sonst die Portion), damit statt einer geratenen Zahl die Frage dasteht.
    /// Ist die Menge laut KI nicht zu sehen (`amount_visible` false, Rezept-Fassung 6), gibt es ebenfalls genau eine.
    /// Ältere Antworten ohne das Feld: wie früher die Fett-Frage, außer Fett ist unwahrscheinlich.
    static func pick(for analysis: MealAnalysis) -> PlateQuestion {
        guard analysis.isFood else { return .none }
        let c = MealEstimate.shown(Confidence(analysis.confidence), mixedDish: analysis.mixedDish)
        if c == .high { return .none }
        let picked: PlateQuestion
        switch analysis.mainUncertainty {
        case "portion"?: picked = .portion
        case "plate"?: picked = .plate
        case "fat"?: picked = .fat
        case "none"?: picked = .none
        default: picked = analysis.hiddenFat == "unlikely" ? .none : .fat
        }
        if picked == .none && (c == .low || analysis.amountVisible == false) { return .portion }
        return picked
    }

    /// Wie `pick`, dazu G-15-Hebel 4: Wird der Teller erst durch die Mindestbreite „niedrig“ (kleine Portion), bekommt
    /// er ebenfalls die Portionsfrage. Wo nichts hilft, steht bei „niedrig“ die Frage, nicht nur eine geratene Zahl.
    /// Gerechnet mit der Menge der KI (nicht mit dem Regler), damit die Frage beim Verschieben nicht springt.
    static func pick(for analysis: MealAnalysis, includingSmallPortions: Bool) -> PlateQuestion {
        let q = pick(for: analysis)
        guard includingSmallPortions, q == .none, analysis.isFood, analysis.total.kcal > 0 else { return q }
        let s = MealEstimate.plateSpan(kcal: analysis.total.kcal, protein: analysis.total.protein,
                                       confidence: Confidence(analysis.confidence), mixedDish: analysis.mixedDish)
        return s.shown == .low ? .portion : .none
    }
}

/// Stand der Rückfrage: offen, beantwortet oder mit „Weiß ich nicht“ übersprungen. Offen und übersprungen zählen gleich.
enum QuestionState: Equatable {
    case open, answered, skipped
}

/// Antwort auf „Wie groß war die Portion?“. „Mittel“ heißt: so, wie die KI es angenommen hat.
/// Die Antwort setzt den Portionsregler: klein ¾ ×, mittel 1 ×, groß 1¼ × (Viertel-Schritte des Reglers).
enum PortionAnswer: String, CaseIterable, Identifiable {
    case small, medium, large
    var id: String { rawValue }

    var scale: Double {
        switch self {
        case .small: return 0.75
        case .medium: return 1
        case .large: return 1.25
        }
    }

    var title: String {
        switch self {
        case .small: return T("q.portion.small")
        case .medium: return T("q.portion.medium")
        case .large: return T("q.portion.large")
        }
    }

    var subtitle: String {
        switch self {
        case .small: return T("q.portion.small.sub")
        case .medium: return T("q.portion.medium.sub")
        case .large: return T("q.portion.large.sub")
        }
    }
}

/// Antwort auf „Wie groß war der Teller oder die Schüssel?“ (Rezept-Fassung 6). „Normal“ heißt: so, wie die KI es
/// angenommen hat (Essteller etwa 26 cm, Schüssel etwa 15 cm). Die Antwort setzt den Portionsregler mit denselben
/// Schritten wie die Portionsfrage (¾ ×, 1 ×, 1¼ ×); nicht an Testtellern abgestimmt.
enum PlateSizeAnswer: String, CaseIterable, Identifiable {
    case small, normal, large
    var id: String { rawValue }

    var scale: Double {
        switch self {
        case .small: return PortionAnswer.small.scale
        case .normal: return PortionAnswer.medium.scale
        case .large: return PortionAnswer.large.scale
        }
    }

    var title: String {
        switch self {
        case .small: return T("est6.plate.small")
        case .normal: return T("est6.plate.normal")
        case .large: return T("est6.plate.large")
        }
    }

    var subtitle: String {
        switch self {
        case .small: return T("est6.plate.small.sub")
        case .normal: return T("est6.plate.normal.sub")
        case .large: return T("est6.plate.large.sub")
        }
    }
}

/// Portion als Vielfaches der fotografierten Menge: „1½ ×“ statt „150 %“ (Urteil Astra 2, Punkt 4).
enum PortionScale {
    static let range: ClosedRange<Double> = 0.25...2.5
    static let step = 0.25
    /// Rastpunkte: halbe, ganze, anderthalbfache und doppelte Portion.
    static let detents: [Double] = [0.5, 1, 1.5, 2]

    /// Auf Viertel gerundet; liegt der Wert nahe an einem Rastpunkt, genau auf diesen.
    static func snapped(_ value: Double) -> Double {
        let clamped = min(max(value, range.lowerBound), range.upperBound)
        if let near = detents.first(where: { abs($0 - clamped) <= 0.1 }) { return near }
        return (clamped * 4).rounded() / 4
    }

    /// „½ ×“, „1 ×“, „1¼ ×“, „2½ ×“.
    static func label(_ value: Double) -> String {
        let quarters = max(Int((value * 4).rounded()), 0)
        let whole = quarters / 4
        let fraction = ["", "¼", "½", "¾"][quarters % 4]
        let number = whole == 0 ? (fraction.isEmpty ? "0" : fraction) : "\(whole)\(fraction)"
        return "\(number) ×"
    }
}

/// Antwort auf „War Öl, Butter oder Soße dabei?“. Ein Esslöffel Öl hat rund 90 kcal und 10 g Fett.
enum HiddenFat: String, CaseIterable, Identifiable {
    case none, little, lot
    var id: String { rawValue }

    /// Zugerechnete Esslöffel Öl. Gemessen am Teller-Satz (30.11., Veröffentlichungs-Modell): Die Schätzung enthält
    /// sichtbares Bratfett schon teilweise; ein voller Löffel je Antwort schob die Mitte zu hoch. Darum ½ und 1 Löffel.
    var tablespoons: Double {
        switch self {
        case .none: return 0
        case .little: return 0.5
        case .lot: return 1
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
    /// Zum Trinken: bei kleinem Appetit zuerst vorgeschlagen, weil Trinken leichter fällt als Kauen.
    var drinkable: Bool = false

    static let all: [FillUpFood] = [
        FillUpFood(id: "shake", name: T("fill.shake"), kcal: 600, protein: 35, easy: true, drinkable: true),
        FillUpFood(id: "milk", name: T("fill.milk"), kcal: 130, protein: 7, easy: true, drinkable: true),
        FillUpFood(id: "nuts", name: T("fill.nuts"), kcal: 180, protein: 6, easy: true),
        FillUpFood(id: "oil", name: T("fill.oil"), kcal: 90, protein: 0, easy: true),
        FillUpFood(id: "pbtoast", name: T("fill.pbtoast"), kcal: 290, protein: 11, easy: false),
        FillUpFood(id: "skyr", name: T("fill.skyr"), kcal: 190, protein: 20, easy: true),
        FillUpFood(id: "trail", name: T("fill.trail"), kcal: 240, protein: 6, easy: true),
        FillUpFood(id: "cheesebread", name: T("fill.cheesebread"), kcal: 330, protein: 16, easy: false),
        FillUpFood(id: "eggs", name: T("fill.eggs"), kcal: 220, protein: 18, easy: false),
        FillUpFood(id: "banana", name: T("fill.banana"), kcal: 110, protein: 1, easy: true),
        FillUpFood(id: "cocoa", name: T("fill.cocoa"), kcal: 210, protein: 9, easy: true, drinkable: true),
        FillUpFood(id: "ricepudding", name: T("fill.ricepudding"), kcal: 220, protein: 7, easy: true),
        FillUpFood(id: "avocadobread", name: T("fill.avocadobread"), kcal: 235, protein: 5, easy: false),
        FillUpFood(id: "datespb", name: T("fill.datespb"), kcal: 200, protein: 5, easy: true),
        FillUpFood(id: "cheesecubes", name: T("fill.cheesecubes"), kcal: 180, protein: 13, easy: true),
        FillUpFood(id: "cream", name: T("fill.cream"), kcal: 145, protein: 1, easy: true),
        // 250 ml Vollmilch, 1 Banane, 30 g Haferflocken.
        FillUpFood(id: "smoothie", name: T("fill.smoothie"), kcal: 380, protein: 14, easy: true, drinkable: true)
    ]

    /// Alle passenden Lebensmittel, beste zuerst (Grundlage für die Vorschläge und die Idee auf „Heute“).
    /// - Bei viel offenem Eiweiß zuerst eiweißreiche Lebensmittel.
    /// - Bei kleinem Appetit (Frage im Fragebogen) zuerst Leichtes, und davor alles zum Trinken.
    /// - Nichts, das allein deutlich über die Lücke hinausgeht.
    /// - Nichts, das der Nutzer ausgeschlossen hat (`excluding`, G-A19).
    static func ranked(remainingKcal: Double, remainingProtein: Double, appetite: String?,
                       excluding: Set<FoodExclusion> = []) -> [FillUpFood] {
        guard remainingKcal >= 80 else { return [] }
        let proteinHeavy = remainingProtein >= 25 && remainingProtein * 4 >= remainingKcal * 0.25
        let small = appetite == "hard"
        let fitting = all.filter { $0.kcal <= remainingKcal + 150 && !$0.isExcluded(by: excluding) }
        let sorted = fitting.sorted { a, b in
            func score(_ f: FillUpFood) -> Double {
                var s = min(f.kcal, remainingKcal) / max(remainingKcal, 1)
                if proteinHeavy { s += f.protein / 40 }
                if small, f.easy { s += 0.5 }
                return s
            }
            let sa = score(a), sb = score(b)
            return sa == sb ? a.id < b.id : sa > sb
        }
        guard small else { return sorted }
        return sorted.filter(\.drinkable) + sorted.filter { !$0.drinkable }
    }

    /// Zwei bis drei Vorschläge für die offene Menge, in der Reihenfolge von `ranked`.
    static func suggestions(remainingKcal: Double, remainingProtein: Double, appetite: String?,
                            excluding: Set<FoodExclusion> = []) -> [FillUpFood] {
        let order = ranked(remainingKcal: remainingKcal, remainingProtein: remainingProtein, appetite: appetite,
                           excluding: excluding)
        var picked: [FillUpFood] = []
        var total = 0.0
        for food in order where picked.count < 3 {
            if picked.count >= 2, total >= remainingKcal * 0.8 { break }
            picked.append(food)
            total += food.kcal
        }
        return picked
    }
}

/// „Mach aus diesem Teller mehr“: zwei feste Zugaben, die zum erkannten Gericht passen (eigene Stärke, Soll-Tabelle 30.11.).
/// Ohne KI und gleich für gleiche Gerichte. Gespeichert wird jede Zugabe als eigener Eintrag aus der festen Liste,
/// damit die Schätzung des Fotos unverändert bleibt.
struct PlateBoost: Identifiable, Equatable {
    let id: String
    let name: String
    let kcal: Double
    let protein: Double

    static let all: [String: PlateBoost] = Dictionary(uniqueKeysWithValues: [
        PlateBoost(id: "oil", name: T("boost.oil"), kcal: 90, protein: 0),
        PlateBoost(id: "parmesan", name: T("boost.parmesan"), kcal: 80, protein: 7),
        PlateBoost(id: "butter", name: T("boost.butter"), kcal: 75, protein: 0),
        PlateBoost(id: "cheese", name: T("boost.cheese"), kcal: 110, protein: 7),
        PlateBoost(id: "pb", name: T("boost.pb"), kcal: 95, protein: 4),
        PlateBoost(id: "milk", name: T("boost.milk"), kcal: 130, protein: 7),
        PlateBoost(id: "nuts", name: T("boost.nuts"), kcal: 180, protein: 6),
        PlateBoost(id: "avocado", name: T("boost.avocado"), kcal: 160, protein: 2),
        PlateBoost(id: "egg", name: T("boost.egg"), kcal: 90, protein: 7),
        PlateBoost(id: "sauce", name: T("boost.sauce"), kcal: 100, protein: 1),
        PlateBoost(id: "honey", name: T("boost.honey"), kcal: 65, protein: 0)
    ].map { ($0.id, $0) })

    /// Stichwörter im Gericht (Deutsch und Englisch) → passende Zugaben, die erste passende Regel gilt.
    private static let rules: [(words: [String], boosts: [String])] = [
        (["haferflocken", "porridge", "oat", "müsli", "muesli", "granola", "hafer"], ["pb", "milk"]),
        (["nudel", "pasta", "spaghetti", "penne", "lasagne", "bolognese"], ["oil", "parmesan"]),
        (["reis", "rice", "curry", "risotto"], ["oil", "egg"]),
        (["salat", "salad", "bowl"], ["avocado", "nuts"]),
        (["brot", "bread", "toast", "brötchen", "sandwich", "bagel"], ["butter", "cheese"]),
        (["kartoffel", "potato", "pommes", "fries"], ["butter", "sauce"]),
        (["joghurt", "yogurt", "skyr", "quark"], ["nuts", "honey"]),
        (["ei", "egg", "omelett", "omelette", "rührei"], ["cheese", "butter"]),
        (["gemüse", "vegetable", "brokkoli", "broccoli"], ["oil", "cheese"]),
        (["fleisch", "chicken", "hähnchen", "steak", "fish", "fisch", "lachs", "salmon"], ["sauce", "oil"])
    ]

    /// Wörter, in denen ein Stichwort nur zufällig steckt („goat“ → „oat“, „eggplant“ → „egg“, „Preiselbeeren“ → „reis“).
    private static let falseFriends: Set<String> = ["goat", "coat", "boat", "eggplant", "eggplants", "licorice",
                                                    "preiselbeere", "preiselbeeren", "preis"]

    /// Ersatz, wenn Ausschlüsse (G-A19) passende Zugaben wegnehmen: passt zu fast jedem Gericht.
    private static let fallback = ["oil", "avocado"]

    static func suggestions(for words: [String], excluding: Set<FoodExclusion> = []) -> [PlateBoost] {
        let tokens = words.joined(separator: " ").lowercased()
            .split(whereSeparator: { !$0.isLetter }).map(String.init)
            .filter { !falseFriends.contains($0) }
        let ids = rules.first { rule in rule.words.contains { word in
            // „ei“ nur als ganzes Wort, sonst steckt es in „Eiweiß“ oder „Reis“. Längere Stichwörter auch in
            // zusammengesetzten Wörtern („Vollkornbrot“, „Nudelsalat“).
            tokens.contains { word.count <= 2 ? $0 == word : $0.contains(word) }
        } }?.boosts ?? ["milk", "nuts"]
        var picked = ids.compactMap { all[$0] }.filter { !$0.isExcluded(by: excluding) }
        // Ausgeschlossenes wird nie vorgeschlagen; fehlt dadurch etwas, kommt ein neutraler Ersatz (höchstens zwei).
        for id in fallback where picked.count < ids.count {
            if let boost = all[id], !boost.isExcluded(by: excluding), !picked.contains(boost) { picked.append(boost) }
        }
        return picked
    }
}
