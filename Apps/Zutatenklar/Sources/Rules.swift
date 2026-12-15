import Foundation

/// Stufe einer Zutat oder eines Produkts. Bewusst kein religiöses Urteil:
/// "passt" heißt nur "keine fragliche Zutat gefunden".
enum Verdict: Int, Comparable, CaseIterable {
    case fits = 0, unclear = 1, conflicts = 2

    static func < (a: Verdict, b: Verdict) -> Bool { a.rawValue < b.rawValue }

    var word: String {
        switch self {
        case .fits: return T("verdict.fits")
        case .unclear: return T("verdict.unclear")
        case .conflicts: return T("verdict.conflicts")
        }
    }

    var symbol: String {
        switch self {
        case .fits: return "checkmark.circle.fill"
        case .unclear: return "questionmark.circle.fill"
        case .conflicts: return "xmark.octagon.fill"
        }
    }
}

/// Woher die Einstufung stammt (A13: Tabelle und KI-Vermutung getrennt).
enum Basis: String {
    /// Zutaten-Tabelle der App.
    case table
    /// Herkunft steht auf der Packung.
    case label
    /// Eigene Angabe des Nutzers (z. B. Antwort des Herstellers).
    case user
    /// Nicht in der Tabelle; Herkunft von der KI vermutet.
    case ai

    var title: String { T("basis.\(rawValue)") }
}

/// Zustand eines geprüften Produkts in Listen. "Nicht vollständig gelesen" ist eigener Zustand, nie "passt".
enum CheckStatus: Int, CaseIterable, Comparable {
    case fits, unclear, incomplete, conflicts

    static func < (a: CheckStatus, b: CheckStatus) -> Bool { a.rawValue < b.rawValue }

    var word: String { T("status.\(key)") }
    /// Kurzes Wort für die Zählleiste (passt in eine Viertel-Breite).
    var shortWord: String { T("status.short.\(key)") }
    var key: String {
        switch self {
        case .fits: return "fits"
        case .unclear: return "unclear"
        case .incomplete: return "incomplete"
        case .conflicts: return "conflicts"
        }
    }
    var symbol: String {
        switch self {
        case .fits: return Verdict.fits.symbol
        case .unclear: return Verdict.unclear.symbol
        case .incomplete: return "text.badge.xmark"
        case .conflicts: return Verdict.conflicts.symbol
        }
    }
    /// Farbe wie die nächste Stufe (unvollständig = gelb wie fraglich).
    var tone: Verdict {
        switch self {
        case .fits: return .fits
        case .unclear, .incomplete: return .unclear
        case .conflicts: return .conflicts
        }
    }
}

struct DietVerdict: Equatable {
    var verdict: Verdict
    var reason: String
    var basis: Basis
    var disputed: Bool
}

struct IngredientResult: Identifiable, Equatable {
    /// Nr. 38: Die Einordnung stammt von der KI (nicht aus Tabelle, Packung oder eigener Angabe), ist also eine Vermutung.
    var guessed: Bool { perDiet.values.contains { $0.basis == .ai } }
    /// Kurzform für Listen, Export und Bildkarte: Name, Stufe und gegebenenfalls „vermutet“.
    var listLabel: String { guessed ? "\(displayName) (\(worst.word), \(T("basis.ai.short")))" : "\(displayName) (\(worst.word))" }
    var id: Int { index }
    let index: Int
    let ingredient: ReadIngredient
    let entry: LexiconEntry?
    let perDiet: [Diet: DietVerdict]
    let overridden: Bool

    /// Schlechteste Stufe über alle gewählten Ernährungsweisen.
    var worst: Verdict { perDiet.values.map(\.verdict).max() ?? .fits }

    /// Fertige Frage an den Hersteller, wenn die Herkunft unklar ist.
    var question: String? {
        guard worst == .unclear else { return nil }
        if let ask = entry?.ask, !ask.isEmpty { return ask }
        return T("ask.generic", ingredient.name)
    }

    var displayName: String {
        if let entry, entry.isAdditive { return "\(ingredient.name) (\(entry.e))" }
        if !ingredient.eNumber.isEmpty { return "\(ingredient.name) (\(ingredient.eNumber))" }
        return ingredient.name
    }
}

struct ProductResult: Equatable {
    let diet: Diet
    let verdict: Verdict
    let unclearCount: Int
    let conflictCount: Int
    /// Zusätzliche Gründe auf Produktebene (Liste unvollständig, Fleisch und Milch zusammen).
    let notes: [String]
    /// Liste nicht ganz gelesen: dann nie "passt", sondern "nicht vollständig gelesen" (Nr. 37).
    var incomplete: Bool = false

    var headline: String {
        if incomplete && verdict != .conflicts { return T("product.incomplete") }
        switch verdict {
        case .fits: return T("product.fits")
        case .unclear:
            if unclearCount == 1 { return T("product.unclear.one") }
            return unclearCount > 0 ? T("product.unclear.n", unclearCount) : T("product.unclear")
        case .conflicts: return conflictCount == 1 ? T("product.conflicts.one") : T("product.conflicts.n", conflictCount)
        }
    }
}

/// Der Abgleich auf dem Gerät. Gleicher gelesener Text + gleiches Profil = immer gleiches Ergebnis (A9).
enum Rules {
    static func evaluate(_ ingredient: ReadIngredient, override: Override?, diet: Diet, strictness: Strictness,
                         topics: [Topic: TopicChoice] = [:], lexicon: Lexicon = .shared) -> DietVerdict {
        let entry = lexicon.match(ingredient)
        let source = override?.source ?? ingredient.source
        let stated = override != nil || ingredient.sourceStated
        let alcohol = override.map { !$0.alcoholFree && ingredient.alcohol } ?? ingredient.alcohol

        var result: DietVerdict
        let applied: RuleValue
        if stated, entry == nil || entry!.isAmbiguous, source != .unknown {
            // Die Packung (oder der Nutzer) sagt, woher es kommt: das schlägt die "kann tierisch sein"-Regel.
            let rule = sourceRule(source, diet)
            applied = rule
            result = DietVerdict(verdict: rule.verdict(strictness), reason: T("why.\(source.rawValue)"),
                                 basis: override != nil ? .user : .label, disputed: rule.isDisputed)
        } else if let entry {
            let rule = entry.rule(diet)
            applied = rule
            result = DietVerdict(verdict: rule.verdict(strictness), reason: entry.why, basis: .table, disputed: rule.isDisputed)
        } else {
            let rule = sourceRule(source, diet)
            applied = rule
            // Nr. 38: Eine KI-Einordnung ist eine Vermutung und wird überall so formuliert.
            result = DietVerdict(verdict: rule.verdict(strictness), reason: T("why.ai", T("why.\(source.rawValue)")),
                                 basis: .ai, disputed: rule.isDisputed)
        }

        // Einstellung „Bei unklarer Herkunft: vorsorglich ausschließen“ (Astra Runde 1): Herkunft unbekannt oder mehrdeutig
        // → „passt nicht“, aber die Unsicherheit bleibt im Grund sichtbar (nie als festgestellte Tatsache ausgeben).
        let unknownOrigin = source == .unknown && (entry == nil || entry!.isAmbiguous)
        if strictness == .strict, applied == .unclearStrictNo || (applied == .unclear && unknownOrigin) {
            result = DietVerdict(verdict: .conflicts, reason: result.reason + " " + T("why.precaution"),
                                 basis: result.basis, disputed: result.disputed)
        }

        // Strittiger Punkt mit eigener Wahl: "für mich in Ordnung" oder "meide ich" statt der allgemeinen Strenge.
        if result.disputed, let topic = topic(source: source, entry: entry), let choice = topics[topic], choice != .auto {
            result = DietVerdict(verdict: choice == .acceptable ? .fits : .conflicts,
                                 reason: result.reason + " " + T("topic.applied.\(choice.rawValue)", topic.title),
                                 basis: result.basis, disputed: true)
        }

        // Alkohol als Trägerstoff (z. B. im Aroma): nur für halal von Bedeutung, Auslegungen unterscheiden sich.
        let isAlcoholItself = source == .alcohol || entry?.origins == [.alcohol]
        if diet == .halal, alcohol, !isAlcoholItself {
            let choice = topics[.alcoholCarrier] ?? .auto
            let carrier: Verdict
            switch choice {
            case .auto: carrier = RuleValue.okStrictUnclear.verdict(strictness)
            case .acceptable: carrier = .fits
            case .avoid: carrier = .conflicts
            }
            if carrier > result.verdict || (result.verdict == .fits && choice == .auto) {
                let reason = choice == .auto ? T("why.alcohol_carrier")
                    : T("why.alcohol_carrier") + " " + T("topic.applied.\(choice.rawValue)", Topic.alcoholCarrier.title)
                result = DietVerdict(verdict: max(carrier, result.verdict), reason: reason, basis: result.basis, disputed: true)
            }
        }
        return result
    }

    /// Zu welchem strittigen Punkt eine Zutat gehört (Alkohol als Trägerstoff wird oben getrennt behandelt).
    static func topic(source: Source, entry: LexiconEntry?) -> Topic? {
        let origins = entry?.origins ?? []
        if source == .insect || origins.contains(.insect) { return .insect }
        if source == .shellfish || origins.contains(.shellfish) { return .shellfish }
        return nil
    }

    /// Einstufung eines Tabelleneintrags für das Lexikon, mit eigener Wahl bei strittigen Punkten.
    static func verdict(_ entry: LexiconEntry, diet: Diet, profile: DietProfile) -> Verdict {
        let rule = entry.rule(diet)
        if rule.isDisputed, let topic = topic(source: .unknown, entry: entry) {
            switch profile.choice(topic) {
            case .acceptable: return .fits
            case .avoid: return .conflicts
            case .auto: break
            }
        }
        return rule.verdict(profile.strictness)
    }

    /// Regel nach Herkunft, wenn die Tabelle die Zutat nicht kennt oder die Packung die Herkunft nennt.
    static func sourceRule(_ source: Source, _ diet: Diet) -> RuleValue {
        switch (source, diet) {
        case (.plant, _), (.syntheticOrMineral, _), (.microbial, _): return .ok
        case (.dairy, .vegan), (.egg, .vegan), (.bee, .vegan): return .no
        case (.dairy, _), (.egg, _), (.bee, _): return .ok
        case (.fish, .halal): return .ok
        case (.fish, .kosher): return .unclear
        case (.shellfish, .halal): return .okStrictUnclear
        case (.insect, .halal): return .unclearStrictNo
        case (.pork, _): return .no
        case (.beef, .halal), (.poultry, .halal), (.otherMeat, .halal), (.animalUnspecified, .halal): return .unclear
        case (.beef, .kosher), (.poultry, .kosher), (.otherMeat, .kosher), (.animalUnspecified, .kosher): return .unclear
        case (.fish, _), (.shellfish, _), (.insect, _), (.beef, _), (.poultry, _), (.otherMeat, _), (.animalUnspecified, _): return .no
        case (.alcohol, .halal): return .no
        case (.alcohol, .kosher), (.alcohol, .vegan): return .okStrictUnclear
        case (.alcohol, .vegetarian): return .ok
        case (.unknown, _): return .unclear
        }
    }

    static func results(for reading: LabelReading, overrides: [String: Override], profile: DietProfile,
                        lexicon: Lexicon = .shared) -> [IngredientResult] {
        reading.ingredients.enumerated().map { index, ingredient in
            let override = overrides[key(ingredient)]
            var perDiet: [Diet: DietVerdict] = [:]
            for diet in profile.diets {
                perDiet[diet] = evaluate(ingredient, override: override, diet: diet, strictness: profile.strictness,
                                         topics: profile.topics, lexicon: lexicon)
            }
            return IngredientResult(index: index, ingredient: ingredient, entry: lexicon.match(ingredient),
                                    perDiet: perDiet, overridden: override != nil)
        }
    }

    static func product(_ diet: Diet, results: [IngredientResult], reading: LabelReading,
                        lexicon: Lexicon = .shared, now: Date = Date()) -> ProductResult {
        let verdicts = results.compactMap { $0.perDiet[diet]?.verdict }
        var verdict = verdicts.max() ?? .unclear
        var notes: [String] = []
        // A12: "Nichts gefunden" ist nur gut, wenn die ganze Liste lesbar war.
        if reading.readable != .full || results.isEmpty {
            verdict = max(verdict, .unclear)
            notes.append(T("note.partial"))
        }
        // Tabelle abgelaufen: keine Entwarnung mehr, bis eine neue Fassung geprüft ist.
        if lexicon.isExpired(now: now) {
            verdict = max(verdict, .unclear)
            notes.append(T("note.expired", lexicon.validUntil ?? "–"))
        }
        if diet == .kosher {
            let meat = results.contains { r in
                let source = r.ingredient.source
                return source.isMeat || (r.entry.map { e in e.origins.contains { $0.isMeat } && !e.isAmbiguous } ?? false)
            }
            let dairy = results.contains { $0.ingredient.source == .dairy || $0.entry?.origins == [.dairy] }
            if meat && dairy {
                verdict = .conflicts
                notes.append(T("note.meat_dairy"))
            }
        }
        return ProductResult(
            diet: diet, verdict: verdict,
            unclearCount: results.filter { $0.perDiet[diet]?.verdict == .unclear }.count,
            conflictCount: max(results.filter { $0.perDiet[diet]?.verdict == .conflicts }.count, verdict == .conflicts ? 1 : 0),
            notes: notes,
            incomplete: reading.readable != .full || results.isEmpty
        )
    }

    /// Schlüssel für eigene Angaben je Zutat (unabhängig von der Reihenfolge).
    static func key(_ ingredient: ReadIngredient) -> String {
        Lexicon.fold(ingredient.printed)
    }

    /// Gesamtstufe über alle gewählten Ernährungsweisen (für Regal und Verlauf).
    static func overall(_ reading: LabelReading, overrides: [String: Override], profile: DietProfile) -> Verdict {
        let results = results(for: reading, overrides: overrides, profile: profile)
        return profile.diets.map { product($0, results: results, reading: reading).verdict }.max() ?? .unclear
    }

    /// Ein Zustand für alle Folgeansichten (Start, Regal, Export, Teilen, Kennzahlen): Messlatte Nr. 37.
    static func status(_ reading: LabelReading, overrides: [String: Override], profile: DietProfile) -> CheckStatus {
        let verdict = overall(reading, overrides: overrides, profile: profile)
        if verdict == .conflicts { return .conflicts }
        if reading.readable != .full || reading.ingredients.isEmpty { return .incomplete }
        return verdict == .fits ? .fits : .unclear
    }

    static func status(_ check: Check, profile: DietProfile) -> CheckStatus {
        guard let reading = check.reading else { return .incomplete }
        return status(reading, overrides: check.overrides, profile: profile)
    }
}

/// Fertige Frage an den Hersteller (A16: entsteht auf dem Gerät).
enum MakerQuestion {
    static func text(productName: String, brand: String, results: [IngredientResult]) -> String {
        let product = [productName, brand].filter { !$0.isEmpty }.joined(separator: ", ")
        let questions = uniqueQuestions(results)
        var lines = [T("ask.greeting"), "", product.isEmpty ? T("ask.intro.noname") : T("ask.intro", product), ""]
        for (number, question) in questions.enumerated() {
            lines.append("\(number + 1). \(question)")
        }
        lines += ["", T("ask.seal"), "", T("ask.thanks")]
        return lines.joined(separator: "\n")
    }

    static func subject(productName: String) -> String {
        productName.isEmpty ? T("ask.subject.noname") : T("ask.subject", productName)
    }

    static func uniqueQuestions(_ results: [IngredientResult]) -> [String] {
        var seen = Set<String>()
        return results.compactMap(\.question).filter { seen.insert($0).inserted }
    }
}
