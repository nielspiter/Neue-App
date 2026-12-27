import Foundation

/// Ein Wort der gelesenen Zutatenliste mit seiner Markierung (Markenzeichen "angestrichenes Etikett").
struct MarkedWord: Identifiable, Equatable {
    let id: Int
    /// Satzzeichen vor dem Wort (z. B. "("), steht nie im Balken.
    var lead: String = ""
    /// Das Wort, wie es gezeigt wird, ohne Satzzeichen und Leerzeichen. Nur das steht im Balken (D12).
    let text: String
    /// Was nach dem Wort folgt (Satzzeichen, Komma, Leerzeichen), steht nie im Balken.
    var tail: String = " "
    /// `nil` = nicht markiert (Rest der Liste).
    let status: FindingStatus?
    /// Wonach im Foto gesucht wird, wenn man auf den Balken tippt (Wort im Original, ohne Satzzeichen).
    let term: String

    /// Wort, wie es im Fließtext steht (Satzzeichen davor, Wort, Rest dahinter).
    var full: String { lead + text + tail }

    /// Teilt ein Wort in Satzzeichen davor, Kern und Satzzeichen dahinter ("(Milch)," → "(", "Milch", "),").
    /// Besteht das Wort nur aus Satzzeichen, bleibt es ganz im Kern.
    static func split(_ word: String) -> (lead: String, core: String, trail: String) {
        let marks = CharacterSet.punctuationCharacters.union(.symbols).union(.whitespaces)
        func isMark(_ c: Character) -> Bool { c.unicodeScalars.allSatisfy { marks.contains($0) } }
        guard word.contains(where: { !isMark($0) }) else { return ("", word, "") }
        let lead = String(word.prefix(while: isMark))
        let rest = word.dropFirst(lead.count)
        let trailCount = rest.reversed().prefix(while: isMark).count
        return (lead, String(rest.dropLast(trailCount)), String(rest.suffix(trailCount)))
    }
}

/// Die Zutatenliste als Fließtext, Wort für Wort markiert: Treffer der eigenen Allergene rot ("enthält"),
/// Spuren gelb, unsichere Herkunft hellgelb ("möglich"). Läuft auf dem Gerät, mit demselben Abgleich wie das Urteil.
struct LabelMarking: Equatable {
    var ingredients: [MarkedWord]
    var traces: [MarkedWord]

    var isEmpty: Bool { ingredients.isEmpty && traces.isEmpty }

    static func make(_ analysis: AllergenAnalysis, profile: AllergyProfile, translated: Bool) -> LabelMarking {
        var id = 0
        var words: [MarkedWord] = []
        let count = analysis.ingredients.count
        for (index, ingredient) in analysis.ingredients.enumerated() {
            let shown = translated ? (ingredient.shownTranslation ?? ingredient.text) : ingredient.text
            let checks = personalChecks(in: Detector.texts(of: ingredient), profile: profile, traces: false)
            let parts = shown.split(separator: " ").map(String.init)
            var statuses = parts.map { word in strongest(checks.compactMap { $0(word) }) }
            // Treffer nur über die Übersetzung oder über mehrere Wörter: dann die ganze Zutat markieren.
            if let whole = strongest(checks.compactMap { $0(Detector.texts(of: ingredient)) }), statuses.allSatisfy({ $0 == nil }) {
                statuses = parts.map { _ -> FindingStatus? in whole }
            }
            for (n, word) in parts.enumerated() {
                let last = n == parts.count - 1
                let tail = last && index < count - 1 ? ", " : " "
                let term = translated && ingredient.shownTranslation != nil ? ingredient.text : clean(word)
                let piece = MarkedWord.split(word)
                words.append(MarkedWord(id: id, lead: piece.lead, text: piece.core, tail: piece.trail + tail,
                                        status: statuses[n], term: term))
                id += 1
            }
        }
        let original = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
        let sentence = translated && !analysis.tracesStatement.isEmpty ? analysis.tracesStatement : original
        var traceWords: [MarkedWord] = []
        if !sentence.isEmpty {
            let full = Detector.traces(of: analysis)
            let checks = personalChecks(in: full, profile: profile, traces: true)
            let parts = sentence.split(separator: " ").map(String.init)
            var statuses = parts.map { word in strongest(checks.compactMap { $0(word) }) }
            if let whole = strongest(checks.compactMap { $0(full) }), statuses.allSatisfy({ $0 == nil }) {
                statuses = parts.map { _ -> FindingStatus? in whole }
            }
            for (n, word) in parts.enumerated() {
                let piece = MarkedWord.split(word)
                traceWords.append(MarkedWord(id: id, lead: piece.lead, text: piece.core, tail: piece.trail + " ",
                                             status: statuses[n], term: clean(word)))
                id += 1
            }
        }
        return LabelMarking(ingredients: words, traces: traceWords)
    }

    /// Je eigenem Allergen bzw. Eintrag, der im ganzen Text vorkommt, eine Prüfung für ein einzelnes Wort.
    /// So zählt ein Wort nur, wenn die ganze Zutat das Allergen wirklich enthält (z. B. "milk" in "coconut milk" nicht).
    private static func personalChecks(in full: String, profile: AllergyProfile, traces: Bool) -> [(String) -> FindingStatus?] {
        var out: [(String) -> FindingStatus?] = []
        for allergen in profile.allergens {
            guard let found = Detector.find(allergen, in: full) else { continue }
            if traces && !found.sure { continue }
            out.append({ (word: String) -> FindingStatus? in
                guard let hit = Detector.find(allergen, in: word) else { return nil }
                if traces { return hit.sure ? .traces : nil }
                return hit.sure ? .contains : .possible
            })
        }
        for entry in profile.custom where Detector.findCustom(entry, in: full) {
            out.append({ (word: String) -> FindingStatus? in
                // Lauf 4 (N1): Treffer nur als Wortteil bleiben "möglich" (hellgelb).
                guard let level = Detector.customStatus(entry, in: word) else { return nil }
                if level == .possible { return .possible }
                return traces ? .traces : .contains
            })
        }
        return out
    }

    private static func strongest(_ list: [FindingStatus]) -> FindingStatus? { list.max() }

    private static func clean(_ word: String) -> String {
        word.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespaces))
    }
}
