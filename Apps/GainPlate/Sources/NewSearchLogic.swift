import Foundation

/// Paket P10: Rechenlogik des Suchen-Blatts der neuen Oberfläche, ohne Oberfläche.
/// Reihenfolge von „Zuletzt“, Doppelte entfernen, welche Abschnitte erscheinen, was bei leerem Feld oder ohne Treffer steht.
/// Die Suche selbst (Grundlebensmittel, eigene Lebensmittel, Open Food Facts) bleibt in den vorhandenen Bausteinen.
enum NewSearchLogic {
    /// Höchstens so viele Zeilen unter „Zuletzt“.
    static let recentLimit = 10
    /// Höchstens so viele Zeilen unter „Gespeichert“.
    static let savedLimit = 10
    /// Ab so vielen Zeichen wird online gesucht (wie bisher).
    static let minQueryLength = 2
    /// Höchstens so viele Treffer aus Open Food Facts.
    static let onlineLimit = 20
    /// Höchstens so viele eigene Lebensmittel unter den Treffern.
    static let ownLimit = 5

    /// D21: so viele geladene Online-Treffer liegen noch hinter „N weitere Treffer zeigen“ (0 = kein Knopf).
    /// D87: „Zuletzt“-Zeile; ab gestern mit dem Tag davor („Gestern · 420 kcal · …“, sonst Wochentag und Datum).
    static func recentDetail(values: String, date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return values }
        let day: String = calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: now) ?? now)
            ? T("ns.search.yesterday")
            : date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return day + " · " + values
    }

    static func moreOnlineCount(total: Int, showsAll: Bool, limit: Int = onlineLimit) -> Int {
        showsAll ? 0 : max(total - limit, 0)
    }

    // MARK: Suchwort

    static func trimmed(_ query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Es steht etwas im Feld: dann zeigt das Blatt Treffer statt „Gespeichert“ und „Zuletzt“.
    static func isTyping(_ query: String) -> Bool { !trimmed(query).isEmpty }

    /// Lang genug für die Online-Suche.
    static func canSearchOnline(_ query: String) -> Bool { trimmed(query).count >= minQueryLength }

    /// Name ohne Leerzeichen am Rand und ohne Groß/klein (gleiche Regel wie `Favorites.key`).
    static func key(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    // MARK: Zuletzt

    /// Stellen der Einträge für „Zuletzt“: je Name der jüngste, neueste zuerst, höchstens `limit`.
    /// `skip[i] == true` lässt Eintrag i weg (nachträgliche Tagessummen sind kein Lebensmittel); leere Namen fallen weg.
    /// Gleiche Zeit: der frühere Platz in der Liste zuerst, damit die Reihenfolge stabil bleibt.
    static func recentIndices(names: [String], dates: [Date], skip: [Bool] = [], limit: Int = recentLimit) -> [Int] {
        guard limit > 0 else { return [] }
        var latest: [String: Int] = [:]
        for i in names.indices where i < dates.count {
            if i < skip.count && skip[i] { continue }
            let k = key(names[i])
            guard !k.isEmpty else { continue }
            if let j = latest[k] {
                if dates[i] > dates[j] || (dates[i] == dates[j] && i < j) { latest[k] = i }
            } else {
                latest[k] = i
            }
        }
        let ordered: [Int] = latest.values.sorted { (a: Int, b: Int) -> Bool in
            dates[a] != dates[b] ? dates[a] > dates[b] : a < b
        }
        return Array(ordered.prefix(limit))
    }

    /// Die ersten `savedLimit` gespeicherten Einträge (die Reihenfolge der Bibliothek bleibt).
    static func limitedSaved<Element>(_ items: [Element]) -> [Element] {
        Array(items.prefix(savedLimit))
    }

    // MARK: Grundlebensmittel

    /// GP-0044 (D182): Treffer aus den Grundlebensmitteln für das Suchwort, das gemeinte Grundlebensmittel zuerst
    /// („Butter“ vor „Butterkeksen“, „Milch“ → Vollmilch). Stufe 1 und 2 gleich.
    static func basicSearch(_ query: String, in foods: [BasicFood]? = nil, language: String = BasicFoods.appLanguage,
                            limit: Int = 10, list: [Grundlebensmittel] = Grundlebensmittel.alle) -> [BasicFood] {
        BasicFoods.search(trimmed(query), in: foods, language: language, limit: limit, grundlebensmittel: list)
    }

    // MARK: Eigene Treffer

    /// Stellen der Namen, die alle Wörter des Suchworts enthalten (gleiche Regel wie die Bibliothek), höchstens `limit`.
    static func localMatches(names: [String], query: String, limit: Int = ownLimit) -> [Int] {
        guard isTyping(query), limit > 0 else { return [] }
        let words: String = trimmed(query)
        var found: [Int] = []
        for i in names.indices where LibrarySearch.matches(names[i], query: words) {
            found.append(i)
            if found.count >= limit { break }
        }
        return found
    }

    // MARK: Abschnitte

    enum Section: Equatable {
        case saved, recent, describe
    }

    /// Abschnitte bei leerem Feld, von oben nach unten: „Gespeichert“ nur mit Einträgen, „Zuletzt“ nur mit Einträgen,
    /// „Mit Worten beschreiben“ nur, wenn der Weg angeboten wird.
    static func idleSections(savedCount: Int, recentCount: Int, describeOffered: Bool) -> [Section] {
        var sections: [Section] = []
        if savedCount > 0 { sections.append(.saved) }
        if recentCount > 0 { sections.append(.recent) }
        if describeOffered { sections.append(.describe) }
        return sections
    }

    /// Bei leerem Feld und ohne Gespeichertes und Zuletzt: ein ruhiger Hinweis statt leerer Fläche.
    static func showsEmptyHint(savedCount: Int, recentCount: Int) -> Bool {
        savedCount <= 0 && recentCount <= 0
    }

    // MARK: Trefferliste

    enum ResultsState: Equatable {
        /// Feld leer: keine Trefferliste.
        case hidden
        /// Ein Zeichen: noch zu kurz für die Online-Suche und nichts Eigenes gefunden.
        case tooShort
        case loading
        case results
        case empty
        case offline
    }

    /// Was unter dem Suchfeld steht. Treffer (auch eigene oder Grundlebensmittel) gehen immer vor Meldungen.
    static func resultsState(query: String, isLoading: Bool, offline: Bool, hitCount: Int) -> ResultsState {
        guard isTyping(query) else { return .hidden }
        if hitCount > 0 { return .results }
        guard canSearchOnline(query) else { return .tooShort }
        if isLoading { return .loading }
        if offline { return .offline }
        return .empty
    }

    /// Hinweis „keine Verbindung“ über den Treffern, wenn es Treffer gibt, aber die Online-Suche nicht ging.
    static func showsOfflineNote(query: String, offline: Bool, isLoading: Bool, hitCount: Int) -> Bool {
        offline && !isLoading && hitCount > 0 && canSearchOnline(query)
    }

    /// „Mit Worten beschreiben“ auch ohne Treffer anbieten: der Ausweg, wenn die Suche nichts findet.
    static func offersDescribeInResults(_ state: ResultsState) -> Bool {
        state == .empty || state == .offline
    }
}
