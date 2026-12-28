import Foundation

/// Eine Angabe aus „Namen und Daten“ mit der Zeile, in der sie steht.
struct Fact: Identifiable, Equatable {
    let id: String
    /// „Aarau, 6. März 1864“ oder „Dr. Schmidlin“.
    let title: String
    /// „Datum“, „Ort“, „Taufe, Johann Meyer“ oder die Rolle der Person.
    let label: String
    let line: ReadLine
    /// Plätze der Wörter in der Zeile; `nil`, wenn sie nur in der heutigen Schreibweise steht.
    let slots: Range<Int>?
    /// Lage im Text der Zeile, zum Sortieren.
    let position: Int
    let isUncertain: Bool

    var shownTitle: String { isUncertain ? title + " ?" : title }

    /// Dasselbe zum Kopieren, mit dem Zeichen aller Texte: „Hansen [?]“.
    var writtenTitle: String { isUncertain ? "\(title) \(DoubtSign.sign)" : title }
}

/// Zieht die Angaben aus einer Seite. Gezeigt wird nur, was sich in einer Zeile wiederfindet: Zu jeder Angabe gehört die Stelle im
/// Original, sonst bleibt sie weg.
enum FactList {
    static func facts(of page: PageText, person: String? = nil) -> [Fact] {
        let key = person?.lowercased() ?? ""
        let events = page.events.filter { key.isEmpty || $0.person.isEmpty || Genealogy.matches($0.person, key) }.compactMap { fact($0, in: page) }
        let people = page.people.filter { key.isEmpty || Genealogy.matches($0.name, key) }.compactMap { fact($0, in: page) }
        let order = Dictionary(page.reading.lines.enumerated().map { ($0.element.id, $0.offset) }, uniquingKeysWith: { first, _ in first })
        var seen = Set<String>()
        return (events + people)
            .filter { seen.insert($0.title + "|" + $0.label).inserted }
            .sorted { a, b in
                let x = order[a.line.id] ?? 0, y = order[b.line.id] ?? 0
                return x == y ? a.position < b.position : x < y
            }
    }

    /// Eine Zeile je Angabe, zum Kopieren.
    static func listText(title: String, facts: [Fact]) -> String {
        let list = ([title] + facts.map { "\($0.writtenTitle) – \($0.label), \(T("line.number", $0.line.line))" }).joined(separator: "\n")
        return DoubtSign.isUsed(in: list) ? list + "\n" + DoubtSign.legend : list
    }

    // MARK: Angaben

    private static func fact(_ event: LifeEvent, in page: PageText) -> Fact? {
        let year = String(event.date.prefix(4))
        let hasYear = year.count == 4 && year.allSatisfy(\.isNumber)
        // Mit Datum zeigt der Ausschnitt die ganze Angabe, sonst nur den Ort.
        let names = (event.date.isEmpty ? [event.place, event.quote, event.person] : [event.quote, event.place, event.person]).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let named = event.line > 0 ? page.reading.lines.filter { $0.line == event.line && $0.page == max(1, event.page) } : []
        guard let place = find(names + (hasYear ? [year] : []), in: named, of: page) ?? find(names, in: page.reading.lines, of: page) else { return nil }
        let when = event.displayDate
        var title = [event.place, when].filter { !$0.isEmpty }.joined(separator: ", ")
        var about = event.person
        if title.isEmpty { title = event.person; about = "" }
        guard !title.isEmpty else { return nil }
        let kind = event.kind == "other" || event.kind.isEmpty ? T(when.isEmpty ? (event.place.isEmpty ? "event.other" : "event.place") : "event.date") : event.label
        // Steht das Jahr nicht in dieser Zeile, ist es erschlossen.
        let texts = page.original(place.line) + " " + page.modern(place.line)
        let isGuessed = hasYear && !texts.contains(year) && !texts.contains(String(year.suffix(2)))
        // Solange in seinen Zeilen ein Wort offen ist, das im Ereignis steckt, ist auch das Ereignis unsicher.
        let own = named + (named.contains { $0.id == place.line.id } ? [] : [place.line])
        let isOpen = page.isOpen(event, in: own) || own.contains(where: page.isDoubtful)
        return Fact(id: "\(place.line.id)|\(event.id)", title: title, label: [kind, about].filter { !$0.isEmpty }.joined(separator: ", "),
                    line: place.line, slots: place.slots, position: place.position, isUncertain: event.uncertain || isGuessed || isOpen)
    }

    private static func fact(_ person: Person, in page: PageText) -> Fact? {
        let name = person.name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        // Steht der Name nicht am Stück da (über zwei Zeilen), genügt der Nachname.
        let last = Words.tokens(name).last.map(Words.bare) ?? ""
        let whole = find([name], in: page.reading.lines, of: page)
        guard let place = whole ?? find(last.count >= 4 ? [last] : [], in: page.reading.lines, of: page) else { return nil }
        // Über zwei Zeilen verteilt: Dann zählt ein offenes Wort in jeder Zeile.
        let isOpen = (whole == nil ? page.reading.lines : [place.line]).contains { line in
            page.openWords(line).contains { word in
                TextLayer.allCases.compactMap { page.name(of: word, in: line, $0) }.contains { Words.contains($0, in: name) }
            }
        } || page.isDoubtful(place.line)
        // Die Auswertung nannte die Person unsicher: Das gilt, bis der Nutzer das Wort entschieden hat.
        let isUnsure = person.uncertain && !page.isDecided(name)
        return Fact(id: "\(place.line.id)|\(person.id)", title: name, label: person.role.isEmpty ? T("facts.person") : person.role,
                    line: place.line, slots: place.slots, position: place.position, isUncertain: isUnsure || isOpen)
    }

    // MARK: Stelle

    struct Place {
        let line: ReadLine
        let slots: Range<Int>?
        let position: Int
    }

    /// Erste Zeile, in der eines der Wörter als ganzes Wort steht; die Reihenfolge der Wörter geht vor.
    static func find(_ needles: [String], in lines: [ReadLine], of page: PageText) -> Place? {
        for needle in needles {
            for line in lines {
                let text = page.original(line)
                if let range = Words.ranges(of: needle, in: text).first {
                    // Hat der Nutzer die Zeile umgebaut, stimmen die Plätze in der Handschrift nicht mehr.
                    let isSame = Words.tokens(text).count == Words.tokens(line.original).count
                    return Place(line: line, slots: isSame ? Words.slots(of: range, in: text) : nil, position: text.distance(from: text.startIndex, to: range.lowerBound))
                }
                let modern = page.modern(line)
                if let range = Words.ranges(of: needle, in: modern).first {
                    return Place(line: line, slots: nil, position: modern.distance(from: modern.startIndex, to: range.lowerBound))
                }
            }
        }
        return nil
    }
}

/// Fundstelle eines alten Begriffs in einer Seite (Wörterbuch).
struct Finding: Identifiable {
    let term: String
    let meaning: String
    let source: PageSource
    let place: FactList.Place
    var id: String { source.id + "|" + term }

    /// Begriffe aus dem Wörterbuch zuerst, danach die aus den Lesungen. Jeder Begriff nur einmal.
    static func all(in sources: [PageSource]) -> [Finding] {
        var seen = Set<String>()
        var known: [Finding] = [], own: [Finding] = []
        for source in sources {
            let lines = source.page.reading.lines
            let used = Glossary.used(in: lines.flatMap { [source.page.original($0), source.page.modern($0)] })
            for entry in Glossary.all where used.contains(entry.term) {
                guard let place = FactList.find(entry.spellings, in: lines, of: source.page), seen.insert(Glossary.normalized(entry.term)).inserted else { continue }
                known.append(Finding(term: entry.term, meaning: entry.todayText().isEmpty ? entry.meaningText() : entry.todayText(), source: source, place: place))
            }
            for term in source.page.reading.terms where !term.meaning.isEmpty {
                guard let place = FactList.find([term.term], in: lines, of: source.page), seen.insert(Glossary.normalized(term.term)).inserted else { continue }
                own.append(Finding(term: term.term, meaning: term.meaning, source: source, place: place))
            }
        }
        // Kürzel wie „u.“ sagen am wenigsten: ans Ende.
        func isShort(_ finding: Finding) -> Bool { Glossary.normalized(finding.term).count < 3 }
        return known.filter { !isShort($0) } + own + known.filter(isShort)
    }
}
