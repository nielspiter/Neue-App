import Foundation

/// Die App nennt nie ein Mittel und nie eine Dosis. Das Rezept verbietet es der KI, der Vermittler streicht es, und hier fällt es ein letztes Mal heraus.
enum NoAdvice {
    private static let dose = try? NSRegularExpression(
        pattern: "\\d+([.,]\\d+)?\\s*(mg|mcg|µg|ml|milligram|millilit|tropfen|drops|gouttes|gotas|gocce|druppels|kropl|tablet|comprim|compress|pastill|ie\\b|iu\\b)",
        options: .caseInsensitive)
    /// Wirkstoffe und Mittel, die in Haushalten liegen; „Salbe“ und „Creme“ gehören dazu, weil auch sie keine App empfehlen darf.
    private static let drugs = [
        "prednisolon", "cortison", "kortison", "cortisone", "cortisona", "hydrocort", "dexameth", "amoxicill", "antibiotik", "antibiotic", "antibiotique", "antibiotico", "metacam",
        "meloxicam", "rimadyl", "carprofen", "novalgin", "metamizol", "cetirizin", "diphenhydramin", "benadryl", "loratadin", "omeprazol", "bepanthen", "betaisodona",
        "povidon", "peroxid", "wasserstoffperox", "teebaum", "tea tree", "kamillentee", "salbe", "ointment", "pommade", "pomada", "pomata", "zalf", "masc ", "augentropfen",
        "eye drops", "ohrentropfen", "ear drops", "aktivkohle", "activated charcoal"
    ]

    static func hasDose(_ text: String) -> Bool {
        dose?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    static func names(_ text: String) -> Bool {
        if hasDose(text) { return true }
        let folded = " " + Fold.text(text) + " "
        if drugs.contains(where: { folded.contains(Fold.text($0)) }) { return true }
        return FoodSafety.matches(in: [text], species: .dog).contains { $0.id == "painkiller" }
    }

    static func clean(_ lines: [String]) -> [String] { lines.filter { !names($0) } }
    static func clean(_ text: String) -> String { names(text) ? "" : text }
}

extension PetCheckAnalysis {
    /// Ohne Sätze, die ein Mittel oder eine Dosis nennen. Die Dringlichkeit bleibt, wie sie ist.
    var withoutMedication: PetCheckAnalysis {
        var out = self
        out.urgencyReason = NoAdvice.clean(urgencyReason)
        out.observations = NoAdvice.clean(observations)
        out.possibleCauses = possibleCauses.filter { !NoAdvice.names($0.name + " " + $0.explanation) }
        out.warningSigns = NoAdvice.clean(warningSigns)
        out.untilVet = NoAdvice.clean(untilVet)
        out.vetQuestions = NoAdvice.clean(vetQuestions)
        out.note = NoAdvice.clean(note)
        out.confidenceReason = confidenceReason.map { NoAdvice.clean($0) }
        return out
    }
}

extension FoodCheckResult {
    /// Hier darf ein Mittel genannt werden (es liegt auf dem Foto), eine Dosis als Rat nie.
    var withoutDoses: FoodCheckResult {
        var out = self
        if NoAdvice.hasDose(summary) { out.summary = "" }
        if NoAdvice.hasDose(note) { out.note = "" }
        return out
    }
}
