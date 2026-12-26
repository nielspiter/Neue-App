import Foundation

/// Ein Wort der gelesenen Zutatenliste mit seiner Markierung (Markenzeichen "angestrichenes Etikett").
struct MarkedWord: Identifiable, Equatable {
    let id: Int
    /// Das Wort, wie es gezeigt wird, mit Komma und Leerzeichen dahinter.
    let text: String
    /// `nil` = nicht markiert (Rest der Liste).
    let status: FindingStatus?
    /// Wonach im Foto gesucht wird, wenn man auf den Balken tippt (Wort im Original, ohne Satzzeichen).
    let term: String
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
                words.append(MarkedWord(id: id, text: word + tail, status: statuses[n], term: term))
                id += 1
            }
        }
        let original = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
        let sentence = translated && !analysis.tracesStatement.isEmpty ? analysis.tracesStatement : original
        var traceWords: [MarkedWord] = []
        if !sentence.isEmpty {
            let full = analysis.tracesOriginal + " | " + analysis.tracesStatement
            let checks = personalChecks(in: full, profile: profile, traces: true)
            let parts = sentence.split(separator: " ").map(String.init)
            var statuses = parts.map { word in strongest(checks.compactMap { $0(word) }) }
            if let whole = strongest(checks.compactMap { $0(full) }), statuses.allSatisfy({ $0 == nil }) {
                statuses = parts.map { _ -> FindingStatus? in whole }
            }
            for (n, word) in parts.enumerated() {
                traceWords.append(MarkedWord(id: id, text: word + " ", status: statuses[n], term: clean(word)))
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
                Detector.findCustom(entry, in: word) ? (traces ? .traces : .contains) : nil
            })
        }
        return out
    }

    private static func strongest(_ list: [FindingStatus]) -> FindingStatus? { list.max() }

    private static func clean(_ word: String) -> String {
        word.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespaces))
    }
}
