import Foundation

/// Was die Suche im Lexikon sagt. Reine Rechenlogik, getestet. „Steht nicht im Lexikon“ heißt es nur, wenn auch die Prüfung einer
/// Packung damit nichts anfangen könnte.
enum LexiconLookup: Equatable {
    case entries([LexiconEntry])
    /// In dieser Auswahl nichts, unter „Alle“ schon.
    case elsewhere
    /// Zucker, Mehl, Salz: ohne eigenen Eintrag, aber bekannt und nie fraglich.
    case plain
    case unknown

    /// Ab so vielen Zeichen gilt eine Eingabe als ganzes Wort und nicht mehr als angefangen.
    static let wordLength = 3

    static func find(_ query: String, filter: LexiconView.Filter, profile: DietProfile, lexicon: Lexicon = .shared) -> LexiconLookup {
        let typed: String = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let all: [LexiconEntry] = known(typed, lexicon: lexicon)
        let shown: [LexiconEntry] = all.filter { includes($0, filter: filter, isSearching: !typed.isEmpty, profile: profile) }
        if !shown.isEmpty { return .entries(shown) }
        if !all.isEmpty { return .elsewhere }
        return isPlain(typed, lexicon: lexicon) ? .plain : .unknown
    }

    /// Erst Namen und Nummern, die das Getippte enthalten; sonst, was die Prüfung darin erkennt („Gelatine vom Rind“).
    static func known(_ typed: String, lexicon: Lexicon = .shared) -> [LexiconEntry] {
        let direct: [LexiconEntry] = lexicon.search(typed)
        guard direct.isEmpty, typed.count >= wordLength else { return direct }
        return lexicon.matches(ReadIngredient.typed(typed))
    }

    private static func includes(_ entry: LexiconEntry, filter: LexiconView.Filter, isSearching: Bool, profile: DietProfile) -> Bool {
        switch filter {
        case .all: return true
        case .additives: return entry.isAdditive
        case .ingredients: return !entry.isAdditive
        case .mine:
            // Wer gezielt sucht, soll auch Unbedenkliches finden.
            return isSearching || profile.diets.contains { Rules.verdict(entry, diet: $0, profile: profile) != .fits }
        }
    }

    /// Nur, wenn die Prüfung es bei jeder Ernährungsweise auch streng durchlässt.
    private static func isPlain(_ typed: String, lexicon: Lexicon) -> Bool {
        guard typed.count >= wordLength else { return false }
        let item = ReadIngredient.typed(typed)
        guard lexicon.isPlain(item) else { return false }
        return Diet.allCases.allSatisfy { diet in
            Rules.evaluate(item, override: nil, diet: diet, strictness: .strict, lexicon: lexicon).verdict == .fits
        }
    }
}
