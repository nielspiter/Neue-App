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
            let checks = personalChecks(in: Detector.texts(of: ingredient), profile: profile, traces: false).map { $0.check }
            let parts = shown.split(separator: " ").map(String.init)
            var statuses = parts.map { word in strongest(checks.compactMap { $0(word) }) }
            // Treffer nur über die Übersetzung oder über mehrere Wörter: dann die ganze Zutat markieren.
            var wholeTerm: String?
            if let whole = strongest(checks.compactMap { $0(Detector.texts(of: ingredient)) }), statuses.allSatisfy({ $0 == nil }) {
                statuses = parts.map { _ -> FindingStatus? in whole }
                // Lauf 12 (Y4): Treffer nur über mehrere Wörter („frutta a guscio“): im Foto die Wortgruppe suchen,
                // nicht jedes Wort einzeln („a“).
                wholeTerm = phrase(in: shown, checks: checks)?.term ?? clean(shown)
            }
            for (n, word) in parts.enumerated() {
                let last = n == parts.count - 1
                let tail = last && index < count - 1 ? ", " : " "
                let term = translated && ingredient.shownTranslation != nil ? ingredient.text : (wholeTerm ?? clean(word))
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
            let tagged = personalChecks(in: full, profile: profile, traces: true)
            let checks = tagged.map { $0.check }
            let parts = sentence.split(separator: " ").map(String.init)
            var statuses = parts.map { word in strongest(checks.compactMap { $0(word) }) }
            var wholeTerm: String?
            if let whole = strongest(checks.compactMap { $0(full) }), statuses.allSatisfy({ $0 == nil }) {
                statuses = parts.map { _ -> FindingStatus? in whole }
                // Lauf 12 (Y4): Wortgruppe statt Einzelwort (siehe oben).
                if sentence == original { wholeTerm = phrase(in: sentence, checks: checks)?.term }
            }
            // Lauf 10 (V7): Steht der übersetzte Spuren-Satz da, sucht „Stelle im Foto“ das Originalwort (wie bei den
            // Zutaten oben), nicht das übersetzte – auf dem Foto steht nur das Original.
            let originalTerms = sentence == original ? [] : originalTraceTerms(original, checks: tagged)
            for (n, word) in parts.enumerated() {
                let piece = MarkedWord.split(word)
                // Lauf 18 (G6): jedes markierte Wort bekommt das Originalwort desselben Allergens („Sesam und
                // Erdnüsse“: Erdnüsse → „arachidi“, nicht das erste markierte Wort „sesamo“).
                let own: Set<String> = statuses[n] == nil ? [] : firing(tagged, in: word)
                let term = statuses[n].flatMap { originalTraceTerm(for: $0, ids: own, in: originalTerms) } ?? wholeTerm ?? clean(word)
                traceWords.append(MarkedWord(id: id, lead: piece.lead, text: piece.core, tail: piece.trail + " ",
                                             status: statuses[n], term: term))
                id += 1
            }
        }
        return LabelMarking(ingredients: words, traces: traceWords)
    }

    /// Eine Prüfung je eigenem Allergen bzw. Eintrag; `id` sagt, wofür (Lauf 18, G6).
    typealias TaggedCheck = (id: String, check: (String) -> FindingStatus?)

    /// Lauf 10 (V7): markierte Wörter des Original-Spurensatzes mit ihrem Befund, in Reihenfolge.
    /// Lauf 18 (G6): auch mit den Allergenen bzw. Einträgen, für die das Wort trifft (`ids`).
    private static func originalTraceTerms(_ original: String,
                                           checks: [TaggedCheck]) -> [(term: String, status: FindingStatus, ids: Set<String>)] {
        var out: [(term: String, status: FindingStatus, ids: Set<String>)] = []
        let plain = checks.map { $0.check }
        for word in original.split(separator: " ").map(String.init) {
            if let status = strongest(plain.compactMap { $0(word) }) {
                out.append((term: clean(word), status: status, ids: firing(checks, in: word)))
            }
        }
        // Lauf 12 (Y4): mehrteiliges Allergen im Original („frutta a guscio“, „fruits à coque“, „frutos de cáscara“):
        // kein einzelnes Wort trifft, also die kürzeste Wortgruppe, die trifft (vorher blieb das übersetzte Wort).
        if out.isEmpty, let group = phrase(in: original, checks: plain) {
            out.append((term: group.term, status: group.status, ids: firing(checks, in: group.term)))
        }
        return out
    }

    /// Lauf 18 (G6): Für welche Allergene bzw. Einträge trifft das Wort?
    private static func firing(_ checks: [TaggedCheck], in word: String) -> Set<String> {
        Set(checks.filter { $0.check(word) != nil }.map { $0.id })
    }

    /// Lauf 12 (Y4): kürzeste Wortgruppe (2 bis 5 Wörter) im Text, die allein einen Befund ergibt; `nil` = keine.
    static func phrase(in text: String, checks: [(String) -> FindingStatus?]) -> (term: String, status: FindingStatus)? {
        let words = text.split(separator: " ").map(String.init)
        guard words.count > 1 else { return nil }
        for size in 2...min(maxPhraseWords, words.count) {
            for start in 0...(words.count - size) {
                let group = words[start..<(start + size)].joined(separator: " ")
                if let status = strongest(checks.compactMap { $0(group) }) { return (term: clean(group), status: status) }
            }
        }
        return nil
    }

    /// Lauf 12 (Y4): längste gesuchte Wortgruppe.
    static let maxPhraseWords = 5

    /// Lauf 10 (V7): Originalwort zu einem markierten übersetzten Wort: zuerst eines mit demselben Befund, sonst das
    /// erste markierte; ohne markiertes Originalwort `nil` (dann bleibt das Wort selbst).
    /// Lauf 18 (G6): vor allem ein Originalwort desselben Allergens bzw. Eintrags (`ids`).
    private static func originalTraceTerm(for status: FindingStatus, ids: Set<String>,
                                          in terms: [(term: String, status: FindingStatus, ids: Set<String>)]) -> String? {
        if !ids.isEmpty, let same = terms.first(where: { !$0.ids.isDisjoint(with: ids) }) { return same.term }
        return terms.first { $0.status == status }?.term ?? terms.first?.term
    }

    /// Je eigenem Allergen bzw. Eintrag, der im ganzen Text vorkommt, eine Prüfung für ein einzelnes Wort.
    /// So zählt ein Wort nur, wenn die ganze Zutat das Allergen wirklich enthält (z. B. "milk" in "coconut milk" nicht).
    private static func personalChecks(in full: String, profile: AllergyProfile, traces: Bool) -> [TaggedCheck] {
        var out: [TaggedCheck] = []
        for allergen in profile.allergens {
            guard let found = Detector.find(allergen, in: full) else { continue }
            if traces && !found.sure { continue }
            out.append((id: "allergen:" + allergen.rawValue, check: { (word: String) -> FindingStatus? in
                guard let hit = Detector.find(allergen, in: word) else { return nil }
                if traces { return hit.sure ? .traces : nil }
                return hit.sure ? .contains : .possible
            }))
        }
        for entry in profile.custom where Detector.findCustom(entry, in: full) {
            out.append((id: "custom:" + entry, check: { (word: String) -> FindingStatus? in
                // Lauf 4 (N1): Treffer nur als Wortteil bleiben "möglich" (hellgelb).
                guard let level = Detector.customStatus(entry, in: word) else { return nil }
                if level == .possible { return .possible }
                return traces ? .traces : .contains
            }))
        }
        return out
    }

    private static func strongest(_ list: [FindingStatus]) -> FindingStatus? { list.max() }

    private static func clean(_ word: String) -> String {
        word.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespaces))
    }
}
