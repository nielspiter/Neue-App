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
        case .incomplete: return "ellipsis.circle.fill"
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
    /// Tabelleneintrag, der den Ausschlag gab.
    var entryID: String? = nil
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
    /// Herkünfte, die feststehen (Tabelle, Packung oder eigene Angabe), nie eine Vermutung der KI.
    var knownOrigins: Set<Source> = []

    /// Eigene Angabe zur Herkunft (z. B. Antwort des Herstellers).
    var ownSource: Source? = nil
    /// Angestrichene Abschnitte des gedruckten Textes (`PrintedWord.segment`); `nil` = die ganze Zutat.
    var flagged: Set<Int>? = nil

    /// Was das Urteil bestimmt, wird unterschiedlich ausgelegt.
    var disputed: Bool { perDiet.values.contains { $0.verdict == worst && $0.disputed } }
    /// Auffällig, weil die Herkunft nirgends steht.
    var originOpen: Bool { worst != .fits && !disputed && knownOrigins.isEmpty }

    /// Nach dem Profil nichts Fragliches, aber die Auslegungen gehen auseinander (z. B. Aroma).
    var isHint: Bool { worst == .fits && disputed && !overridden }

    /// Wort im Feld hinter dem Strich: eigene Angabe, „strittig“ oder „woher?“. Bei `isHint` ist die Zutat nie angestrichen,
    /// das Feld „strittig“ steht trotzdem dahinter.
    var field: String? {
        if let ownSource, ownSource != .unknown { return ownSource.title }
        guard worst != .fits else { return isHint ? T("mark.disputed") : nil }
        if disputed { return T("mark.disputed") }
        return knownOrigins.isEmpty ? T("mark.origin") : nil
    }

    /// Schlechteste Stufe über alle gewählten Ernährungsweisen.
    var worst: Verdict { perDiet.values.map(\.verdict).max() ?? .fits }

    /// Fertige Frage an den Hersteller, wenn die Herkunft unklar ist.
    var question: String? {
        guard worst == .unclear else { return nil }
        if let ask = entry?.ask, !ask.isEmpty { return ask }
        // Herkunft bekannt, nur die Auslegungen gehen auseinander (Karmin): Da kann der Hersteller nichts klären.
        if disputed, !knownOrigins.isEmpty { return nil }
        return T("ask.generic", ingredient.name)
    }

    var displayName: String {
        var number = ingredient.eNumber.isEmpty ? (entry?.e ?? "") : ingredient.eNumber
        guard !number.isEmpty else { return ingredient.name }
        number = "E" + number.dropFirst().lowercased()
        // „E471“ nicht als „E471 (E471)“ zeigen.
        let squeezed = ingredient.name.replacingOccurrences(of: " ", with: "").lowercased()
        return squeezed.contains(number.lowercased()) ? ingredient.name : "\(ingredient.name) (\(number))"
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
        let entries = lexicon.matches(ingredient)
        let stated = ingredient.sourceStated && ingredient.source != .unknown

        func judge(_ rule: RuleValue, _ reason: String, _ basis: Basis, entry: LexiconEntry?, source: Source, open: Bool) -> DietVerdict {
            var result = DietVerdict(verdict: rule.verdict(strictness), reason: reason, basis: basis,
                                     disputed: rule.isDisputed, entryID: entry?.id)
            // „Unklar“ statt Entwarnung (Inhaber): Eine Vermutung der KI allein reicht nie für „nichts Fragliches“.
            let guessedFine = basis == .ai && result.verdict == .fits
            if guessedFine { result.verdict = .unclear }
            // Einstellung „Vorsorglich ausschließen“: Herkunft nicht belegt oder mehrdeutig → „passt nicht“, aber die
            // Unsicherheit bleibt im Grund sichtbar (nie als festgestellte Tatsache ausgeben).
            if strictness == .strict, rule == .unclearStrictNo || guessedFine || (rule == .unclear && open) {
                result.verdict = .conflicts
                result.reason = reason + " " + T("why.precaution")
            }
            // Strittiger Punkt mit eigener Wahl: "für mich in Ordnung" oder "meide ich" statt der allgemeinen Strenge.
            if rule.isDisputed, let topic = topic(source: source, entry: entry), let choice = topics[topic], choice != .auto {
                let fine: Verdict = basis == .ai ? .unclear : .fits
                result.verdict = choice == .acceptable ? fine : .conflicts
                result.reason = result.reason + " " + T("topic.applied.\(choice.rawValue)", topic.title)
            }
            return result
        }

        var candidates: [DietVerdict] = []
        let own = override?.source ?? .unknown
        if own != .unknown {
            // Eigene Angabe (z. B. Antwort des Herstellers) gilt vor Packung und Tabelle.
            candidates = [judge(sourceRule(own, diet), T("why.\(own.rawValue)"), .user, entry: nil, source: own, open: false)]
        } else {
            for entry in entries where !(stated && entry.isAmbiguous && !asksAboutAlcohol(entry, diet)) {
                // „Käsearoma“, „Zwiebelschmalz“: Der Name beweist nicht, dass es darin ist. Offen statt „passt nicht“.
                let vague = lexicon.isOpen(entry, in: ingredient) && entry.rule(diet) == .no
                candidates.append(judge(vague ? .unclear : entry.rule(diet), vague ? entry.why + " " + T("why.wording") : entry.why,
                                        .table, entry: entry, source: .unknown, open: vague || entry.isAmbiguous))
            }
            // „peperoni“, „anís“: Hält die Auswertung es für Schwein oder Alkohol, wird daraus nie ein milderes Urteil.
            if !stated, Homonyms.trustsGuess(entries), ![.plant, .syntheticOrMineral, .microbial, .unknown].contains(ingredient.source) {
                candidates.append(judge(sourceRule(ingredient.source, diet), T("why.ai", T("why.\(ingredient.source.rawValue)")), .ai,
                                        entry: nil, source: ingredient.source, open: false))
            }
            if stated {
                // Die Packung sagt, woher es kommt: Das ersetzt die „kann tierisch sein“-Einträge, nie einen eindeutigen.
                candidates.append(judge(sourceRule(ingredient.source, diet), T("why.\(ingredient.source.rawValue)"), .label,
                                        entry: entries.first { $0.isAmbiguous }, source: ingredient.source, open: false))
            } else if entries.isEmpty {
                let harmless: [Source] = [.plant, .syntheticOrMineral, .microbial, .unknown]
                if harmless.contains(ingredient.source), lexicon.isPlain(ingredient) {
                    candidates = [judge(.ok, T("why.plain"), .table, entry: nil, source: .plant, open: false)]
                } else {
                    // Nr. 38: Eine KI-Einordnung ist eine Vermutung und wird überall so formuliert.
                    candidates = [judge(sourceRule(ingredient.source, diet), T("why.ai", T("why.\(ingredient.source.rawValue)")), .ai,
                                        entry: nil, source: ingredient.source, open: ingredient.source == .unknown)]
                }
            }
        }
        // Mehrere Einträge in einer Zeile: Der strengste zählt, bei Gleichstand der mit Hinweis.
        var result = candidates[0]
        for next in candidates.dropFirst()
        where next.verdict > result.verdict || (next.verdict == result.verdict && next.disputed && !result.disputed) {
            result = next
        }

        // Das Bekannte ist in Ordnung, daneben steht aber noch etwas, das die Tabelle nicht kennt: keine Entwarnung.
        if result.verdict == .fits, own == .unknown, !stated, !entries.isEmpty, lexicon.hasUnknownPart(ingredient) {
            let reason = T("why.partly")
            result = DietVerdict(verdict: strictness == .strict ? .conflicts : .unclear,
                                 reason: strictness == .strict ? reason + " " + T("why.precaution") : reason,
                                 basis: .table, disputed: false, entryID: result.entryID)
        }

        // Alkohol als Trägerstoff (z. B. im Aroma): nur für halal von Bedeutung, Auslegungen unterscheiden sich.
        let mayCarry = ingredient.alcohol || lexicon.mentionsCarrierAlcohol(ingredient)
        let alcohol: Bool
        if let override {
            alcohol = !override.alcoholFree && (mayCarry || entries.contains { $0.isAmbiguous && $0.origins.contains(.alcohol) })
        } else {
            alcohol = mayCarry
        }
        let source = own != .unknown ? own : ingredient.source
        let isAlcoholItself = entries.contains { $0.origins == [.alcohol] } || (source == .alcohol && (entries.isEmpty || own != .unknown))
        if diet == .halal, alcohol, !isAlcoholItself {
            let choice = topics[.alcoholCarrier] ?? .auto
            let carrier: Verdict
            switch choice {
            // Steht Alkohol auf der Packung, gibt es nie eine Entwarnung ohne eigene Wahl.
            case .auto: carrier = RuleValue.unclearStrictNo.verdict(strictness)
            case .acceptable: carrier = .fits
            case .avoid: carrier = .conflicts
            }
            if carrier > result.verdict {
                let reason = choice == .auto ? T("why.alcohol_carrier")
                    : T("why.alcohol_carrier") + " " + T("topic.applied.\(choice.rawValue)", Topic.alcoholCarrier.title)
                result = DietVerdict(verdict: max(carrier, result.verdict), reason: reason, basis: result.basis, disputed: true,
                                     entryID: result.entryID)
            }
        }
        return result
    }

    /// Herkünfte, die feststehen: eigene Angabe, Aufdruck oder eindeutiger Tabelleneintrag.
    static func knownOrigins(_ ingredient: ReadIngredient, override: Override?, entries: [LexiconEntry],
                             lexicon: Lexicon = .shared) -> Set<Source> {
        if let own = override?.source, own != .unknown { return [own] }
        var known = Set<Source>()
        if ingredient.sourceStated, ingredient.source != .unknown { known.insert(ingredient.source) }
        for entry in entries where !lexicon.isOpen(entry, in: ingredient) {
            if !entry.isAmbiguous {
                known.formUnion(entry.origins)
            } else if entry.origins.contains(where: \.isMeat), entry.origins.allSatisfy({ $0.isMeat || $0 == .animalUnspecified }) {
                // „Fleisch“ ohne Tierart ist sicher Fleisch, nur das Tier ist offen.
                known.insert(.otherMeat)
            }
        }
        return known
    }

    /// Vanilleextrakt: Für halal geht es um den Alkohol, nicht um die Herkunft. „Pflanzlich“ auf der Packung klärt das nicht.
    private static func asksAboutAlcohol(_ entry: LexiconEntry, _ diet: Diet) -> Bool {
        diet == .halal && entry.id == "vanillaextract"
    }

    /// Zu welchem strittigen Punkt eine Zutat gehört (angegebener Alkohol als Trägerstoff wird oben getrennt behandelt).
    static func topic(source: Source, entry: LexiconEntry?) -> Topic? {
        if entry?.id == "vanillaextract" { return .alcoholCarrier }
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
        let language = Homonyms.language(of: reading)
        return reading.ingredients.enumerated().map { index, ingredient in
            // Zum Nachschlagen zählt die Sprache der Liste, angezeigt wird immer, was gedruckt ist.
            let looked = Homonyms.localized(ingredient, language: language)
            let override = overrides[key(ingredient)]
            var perDiet: [Diet: DietVerdict] = [:]
            for diet in profile.diets {
                perDiet[diet] = evaluate(looked, override: override, diet: diet, strictness: profile.strictness,
                                         topics: profile.topics, lexicon: lexicon)
            }
            let entries = lexicon.matches(looked)
            // Verweis und Herstellerfrage gehören zu dem Eintrag, der das Urteil bestimmt.
            let worst = perDiet.values.map(\.verdict).max()
            let deciding = profile.diets.compactMap { perDiet[$0] }.first { $0.verdict == worst }?.entryID
            return IngredientResult(index: index, ingredient: ingredient,
                                    entry: entries.first { $0.id == deciding } ?? entries.first,
                                    perDiet: perDiet, overridden: override != nil,
                                    knownOrigins: knownOrigins(looked, override: override, entries: entries, lexicon: lexicon),
                                    ownSource: override?.source,
                                    flagged: worst == .fits ? nil : flaggedSegments(looked, profile: profile, lexicon: lexicon))
        }
    }

    /// Welche Teile einer Zutat mit Klammer angestrichen werden: „Salami (Schweinefleisch, Speck, Salz)“ ohne „Salz“.
    /// Nur eine Anzeige; das Urteil über die ganze Zutat steht schon fest. `nil` = alles anstreichen.
    static func flaggedSegments(_ ingredient: ReadIngredient, profile: DietProfile, lexicon: Lexicon) -> Set<Int>? {
        guard !ingredient.alcohol, !lexicon.mentionsCarrierAlcohol(ingredient) else { return nil }
        let words = PrintedWord.split(ingredient.printed)
        let segments = Dictionary(grouping: words, by: \.segment)
        guard segments.count > 1 else { return nil }
        var flagged = Set<Int>()
        for (number, words) in segments {
            let text = words.map(\.text).joined(separator: " ")
            let part = ReadIngredient(printed: text, name: text, eNumber: "", source: .unknown, sourceStated: false, alcohol: false, note: "")
            guard !lexicon.matches(part).isEmpty else { continue }
            let suspicious = profile.diets.contains {
                evaluate(part, override: nil, diet: $0, strictness: profile.strictness, topics: profile.topics, lexicon: lexicon).verdict != .fits
            }
            if suspicious { flagged.insert(number) }
        }
        return flagged.isEmpty ? nil : flagged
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
        // Der Volltext nennt etwas, das in der Aufzählung fehlt: keine Entwarnung, bis jemand mit der Packung verglichen hat.
        let missing = missing(in: reading, lexicon: lexicon)
        if !missing.isEmpty {
            verdict = max(verdict, .unclear)
            notes.append(T("note.missing", missingNames(missing)))
        }
        // Tabelle abgelaufen: keine Entwarnung mehr, bis eine neue Fassung geprüft ist.
        if lexicon.isExpired(now: now) {
            verdict = max(verdict, .unclear)
            notes.append(T("note.expired", lexicon.validUntil ?? "–"))
        }
        if diet == .kosher {
            // Nur feststehende Herkunft zählt, eine Vermutung der KI nicht; eine eigene Angabe („pflanzlich“) hebt es auf.
            let meat = results.contains { $0.knownOrigins.contains(where: \.isMeat) }
            let dairy = results.contains { $0.knownOrigins.contains(.dairy) }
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
            incomplete: reading.readable != .full || results.isEmpty || !missing.isEmpty
        )
    }

    /// Bekannte Zutaten, die nur im gelesenen Volltext stehen, nicht in der Aufzählung.
    static func missing(in reading: LabelReading, lexicon: Lexicon = .shared) -> [ReadIngredient] {
        LabelText.missing(reading, lexicon: lexicon)
    }

    static func missingNames(_ missing: [ReadIngredient]) -> String {
        let names = missing.prefix(3).map(\.printed).joined(separator: ", ")
        return missing.count > 3 ? "\(names) \(T("names.more"))" : names
    }

    /// Nur eine nachweislich ganze Liste darf „nichts Fragliches“ ergeben: ein Foto mit Anfang und Ende oder die Bestätigung der Person,
    /// und nichts, was nur im Volltext steht.
    static func isComplete(_ reading: LabelReading, lexicon: Lexicon = .shared) -> Bool {
        reading.readable == .full && !reading.ingredients.isEmpty && missing(in: reading, lexicon: lexicon).isEmpty
    }

    /// Zutaten ohne Beanstandung, bei denen die Auslegungen aber auseinandergehen (z. B. Aroma). Sie werden im Ergebnis genannt.
    static func hints(_ results: [IngredientResult]) -> [IngredientResult] {
        results.filter(\.isHint)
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
        if !isComplete(reading) { return .incomplete }
        return verdict == .fits ? .fits : .unclear
    }

    static func status(_ check: Check, profile: DietProfile) -> CheckStatus {
        guard let reading = check.reading else { return .incomplete }
        return status(reading, overrides: check.overrides, profile: profile)
    }
}

/// Ein Wort des gedruckten Zutatentextes mit seinem Abschnitt. Klammern und Satzzeichen trennen Abschnitte.
struct PrintedWord: Equatable {
    var lead = ""
    var text: String
    var trail = ""
    var segment: Int

    /// Die letzten Zeichen, solange sie zur Bedingung passen.
    static func ending(_ text: Substring, while matches: (Character) -> Bool) -> String {
        var start = text.endIndex
        while start > text.startIndex, matches(text[text.index(before: start)]) { start = text.index(before: start) }
        return String(text[start...])
    }

    static func split(_ printed: String) -> [PrintedWord] {
        let opening: Set<Character> = ["(", "["]
        let closing: Set<Character> = [")", "]", ",", ";", ":"]
        var segment = 0
        var words: [PrintedWord] = []
        for token in printed.split(whereSeparator: \.isWhitespace) {
            let lead = String(token.prefix(while: { opening.contains($0) }))
            let trail = ending(token) { closing.contains($0) }
            guard token.count > lead.count + trail.count else {
                // Nur Satzzeichen: Es bleibt als Wort stehen und trennt.
                segment += 1
                words.append(PrintedWord(text: String(token), segment: segment))
                segment += 1
                continue
            }
            if !lead.isEmpty, !words.isEmpty { segment += 1 }
            words.append(PrintedWord(lead: lead, text: String(token.dropFirst(lead.count).dropLast(trail.count)), trail: trail, segment: segment))
            if !trail.isEmpty { segment += 1 }
        }
        return words
    }
}

/// Fertige Frage an den Hersteller (A16: entsteht auf dem Gerät).
enum MakerQuestion {
    /// Eine Frage und das Wort darin, das angestrichen wird.
    struct Item: Equatable {
        let text: String
        let mark: String?
    }

    /// Alle Fragen der Reihe nach. Die letzte fragt einmal nach einem Zertifikat, nur für die Ernährungsweisen des Profils.
    static func items(_ results: [IngredientResult]) -> [Item] {
        var seen = Set<String>()
        var items: [Item] = results.compactMap { result in
            guard let question = result.question, seen.insert(question).inserted else { return nil }
            let names = [result.entry?.name, result.ingredient.name, result.ingredient.printed].compactMap { $0 }
            let mark = names.first { !$0.isEmpty && question.range(of: $0, options: .caseInsensitive) != nil }
            return Item(text: question, mark: mark)
        }
        let diets = Diet.allCases.filter { diet in results.contains { $0.perDiet[diet] != nil } }
        if !diets.isEmpty {
            items.append(Item(text: T("ask.seal", diets.map(\.title).joined(separator: ", ")), mark: nil))
        }
        return items
    }

    /// Überschrift mit der richtigen Anzahl, ausgeschrieben bis drei.
    static func title(count: Int) -> String {
        switch count {
        case 1: return T("ask.title.one")
        case 2: return T("ask.title.two")
        case 3: return T("ask.title.three")
        default: return T("ask.title.many")
        }
    }

    static func intro(productName: String, brand: String) -> String {
        let product = [productName, brand].filter { !$0.isEmpty }.joined(separator: ", ")
        return product.isEmpty ? T("ask.intro.noname") : T("ask.intro", product)
    }

    static func text(productName: String, brand: String, results: [IngredientResult]) -> String {
        var lines = [T("ask.greeting"), "", intro(productName: productName, brand: brand), ""]
        for (number, item) in items(results).enumerated() {
            lines.append("\(number + 1). \(item.text)")
        }
        lines += ["", T("ask.thanks")]
        return lines.joined(separator: "\n")
    }

    static func subject(productName: String) -> String {
        productName.isEmpty ? T("ask.subject.noname") : T("ask.subject", productName)
    }

    /// Fragen zu den Zutaten (ohne die Zertifikatsfrage). Leer = es gibt nichts zu fragen.
    static func uniqueQuestions(_ results: [IngredientResult]) -> [String] {
        var seen = Set<String>()
        return results.compactMap(\.question).filter { seen.insert($0).inserted }
    }
}
