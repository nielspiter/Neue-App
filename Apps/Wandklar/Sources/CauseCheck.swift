import Foundation

/// Ursachen-Check: ein paar Ja/Nein-Fragen zur Stelle. Die Antworten verschieben die Einschätzung der KI
/// (die nur das Foto sieht) in Richtung der wahrscheinlichen Ursache. Alles wird auf dem Gerät gerechnet.
enum CauseCheck {
    enum Answer: String { case yes = "y", no = "n", unknown = "u" }

    struct Question: Identifiable {
        let id: String
        let systemImage: String
        /// Punkte je Ursache bei "Ja". Bei "Nein" wird die Hälfte abgezogen.
        let weights: [Cause: Double]

        var title: String { T("cc.\(id)") }
        var hint: String { T("cc.\(id).hint") }
    }

    struct Ranked: Equatable {
        let cause: Cause
        let percent: Int
        /// Nur eine einzige Antwort und keine Ursache aus dem Foto: höchstens „möglich“.
        var isThin = false

        /// Grobe Stufe statt scheinbar genauer Prozent (Messlatte A7, Soll F5).
        var level: Likelihood { isThin && percent >= 45 ? .possible : Likelihood(percent: percent) }
    }

    enum Likelihood: String {
        case likely, possible, unlikely

        init(percent: Int) {
            switch percent {
            case 45...: self = .likely
            case 20..<45: self = .possible
            default: self = .unlikely
            }
        }

        var title: String { T("likely.\(rawValue)") }
        /// Balkenlänge: drei feste Stufen.
        var fraction: Double {
            switch self {
            case .likely: return 1
            case .possible: return 0.6
            case .unlikely: return 0.25
            }
        }
    }

    static let questions: [Question] = [
        Question(id: "outer_wall", systemImage: "square.split.bottomrightquarter", weights: [.thermalBridge: 22, .ventilation: 6]),
        Question(id: "windows_wet", systemImage: "window.casement", weights: [.ventilation: 22]),
        Question(id: "laundry", systemImage: "tshirt.fill", weights: [.ventilation: 14]),
        Question(id: "furniture", systemImage: "cabinet.fill", weights: [.ventilation: 10, .thermalBridge: 10]),
        Question(id: "after_rain", systemImage: "cloud.rain.fill", weights: [.leak: 32]),
        Question(id: "water_above", systemImage: "arrow.down.to.line", weights: [.leak: 22]),
        Question(id: "floor_level", systemImage: "arrow.up.to.line", weights: [.risingDamp: 30]),
        Question(id: "new_or_renovated", systemImage: "hammer.fill", weights: [.newBuilding: 24, .ventilation: 8]),
        Question(id: "summer_too", systemImage: "sun.max.fill", weights: [.leak: 12, .risingDamp: 12, .ventilation: -8, .thermalBridge: -8])
    ]

    /// Gilt als ausgefüllt, wenn mindestens so viele Fragen beantwortet sind.
    static let minimumAnswered = 5

    static func answeredCount(_ answers: [String: Answer]) -> Int {
        answers.values.filter { $0 != .unknown }.count
    }

    /// Ursachen in Prozent (zusammen 100), wahrscheinlichste zuerst.
    static func rank(ai: [CauseEstimate], answers: [String: Answer]) -> [Ranked] {
        var scores: [Cause: Double] = [:]
        let aiTotal = Double(ai.reduce(0) { $0 + max($1.likelihood, 0) })
        for estimate in ai {
            let cause = Cause(rawValue: estimate.cause) ?? .other
            let share = aiTotal > 0 ? Double(max(estimate.likelihood, 0)) / aiTotal * 100 : 0
            scores[cause, default: 0] += share
        }
        for question in questions {
            guard let answer = answers[question.id], answer != .unknown else { continue }
            for (cause, weight) in question.weights {
                scores[cause, default: 0] += answer == .yes ? weight : -weight / 2
            }
        }
        let positive = scores.mapValues { max($0, 0) }.filter { $0.value > 0 }
        let total = positive.values.reduce(0, +)
        guard total > 0 else { return [] }
        let thin = aiTotal <= 0 && answers.values.filter { $0 == .yes }.count < 2
        var ranked = positive
            .map { Ranked(cause: $0.key, percent: Int(($0.value / total * 100).rounded()), isThin: thin) }
            .filter { $0.percent > 0 }
        ranked.sort { $0.percent != $1.percent ? $0.percent > $1.percent : order($0.cause) < order($1.cause) }
        return ranked
    }

    /// Fragen, bei denen schon ein Ja auf Wasser aus dem Bau hinweist: größer nach Regen, unten an der Wand mit Salzrand.
    static let waterSigns = ["after_rain", "floor_level"]

    /// Deuten Foto oder Antworten auf ein Leck oder Feuchte von unten? Dann hilft Entfernen nicht, die Quelle müssen Fachleute finden.
    /// Zählt, wenn eine dieser Ursachen vorn steht, beide zusammen mindestens 40 % haben oder ein klares Zeichen mit Ja beantwortet ist.
    static func pointsToWater(ai: [CauseEstimate], answers: [String: Answer]) -> Bool {
        if waterSigns.contains(where: { answers[$0] == .yes }) { return true }
        let ranked = rank(ai: ai, answers: answers), water: Set<Cause> = [.leak, .risingDamp]
        if let top = ranked.first, water.contains(top.cause) { return true }
        return ranked.filter { water.contains($0.cause) }.reduce(0) { $0 + $1.percent } >= 40
    }

    /// Fragen, die für ein Leck oder Feuchte von unten sprechen. Ist die Ursache behoben, gelten ihre alten Antworten nicht mehr.
    static let waterQuestions = questions.filter { ($0.weights[.leak] ?? 0) > 0 || ($0.weights[.risingDamp] ?? 0) > 0 }.map(\.id)

    /// Hat diese Antwort den Wasser-Hinweis gestützt? „Ja“ bei einer Frage zu Wasser. Ohne klares Zeichen zählt auch ein „Nein“
    /// bei Lüften, Wäsche und Ähnlichem: Dann bleibt eher Wasser übrig.
    static func supportsWater(_ id: String, in answers: [String: Answer]) -> Bool {
        if waterQuestions.contains(id) { return answers[id] == .yes }
        return answers[id] == .no && !waterSigns.contains { answers[$0] == .yes }
    }

    private static func order(_ cause: Cause) -> Int { Cause.allCases.firstIndex(of: cause) ?? 99 }

    static func encode(_ answers: [String: Answer]) -> String {
        answers.sorted { $0.key < $1.key }.map { "\($0.key):\($0.value.rawValue)" }.joined(separator: ",")
    }

    static func decode(_ raw: String) -> [String: Answer] {
        var out: [String: Answer] = [:]
        for part in raw.split(separator: ",") {
            let pieces = part.split(separator: ":", maxSplits: 1).map(String.init)
            if pieces.count == 2, let answer = Answer(rawValue: pieces[1]) { out[pieces[0]] = answer }
        }
        return out
    }
}
