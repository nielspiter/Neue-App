import Foundation

/// Wiederholung nach Plan (SOLL V-Punkt 2): Abstände 1, 3, 7, 14, 30 Tage. Ein Fehler rückt das Wort nur ein Fach zurück
/// und holt es morgen wieder; es gibt keine Sperre, keine Energie, keine Herzen.
enum Wiederholung {
    static let abstaende = [1, 3, 7, 14, 30]
    static var letztesFach: Int { abstaende.count - 1 }

    /// Richtig beantwortet: Abstand des aktuellen Fachs, dann ein Fach weiter.
    static func richtig(_ word: WordCard, now: Date, calendar: Calendar = .current) -> WordCard {
        var word = word
        let fach = min(max(word.box, 0), letztesFach)
        word.due = tage(abstaende[fach], ab: now, calendar: calendar)
        word.box = min(fach + 1, letztesFach)
        word.correct += 1
        word.lastSeen = now
        return word
    }

    /// Falsch beantwortet: ein Fach zurück, morgen wieder dran (nie gesperrt, nie gelöscht).
    static func falsch(_ word: WordCard, now: Date, calendar: Calendar = .current) -> WordCard {
        var word = word
        word.box = max(min(word.box, letztesFach) - 1, 0)
        word.due = tage(1, ab: now, calendar: calendar)
        word.wrong += 1
        word.lastSeen = now
        return word
    }

    /// Beginn des Tages `days` Tage nach `now`.
    static func tage(_ days: Int, ab now: Date, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: days, to: start) ?? start.addingTimeInterval(Double(days) * 86_400)
    }

    /// Anzahl Wörter je Fach (für den Karteikasten auf „Heute“).
    static func faecher(_ words: [WordCard]) -> [Int] {
        var counts = Array(repeating: 0, count: abstaende.count)
        for word in words { counts[min(max(word.box, 0), letztesFach)] += 1 }
        return counts
    }
}

/// Serie: Tage in Folge mit einer Runde. Je Kalenderwoche darf ein Tag fehlen, ohne dass die Serie reißt (gratis).
/// Ein noch offener heutiger Tag zählt nicht als Lücke.
enum Serie {
    static func laenge(runden: [Date], heute: Date, calendar: Calendar = .current) -> Int {
        let tage = Set(runden.map { calendar.startOfDay(for: $0) })
        guard let erster = tage.min() else { return 0 }
        var tag = calendar.startOfDay(for: heute)
        if !tage.contains(tag) {
            guard let gestern = calendar.date(byAdding: .day, value: -1, to: tag) else { return 0 }
            tag = gestern
        }
        var zahl = 0
        var freieWochen = Set<String>()
        while tag >= erster {
            if tage.contains(tag) {
                zahl += 1
            } else {
                let teile = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: tag)
                let woche = "\(teile.yearForWeekOfYear ?? 0)-\(teile.weekOfYear ?? 0)"
                if freieWochen.contains(woche) { break }
                freieWochen.insert(woche)
            }
            guard let davor = calendar.date(byAdding: .day, value: -1, to: tag) else { break }
            tag = davor
        }
        return zahl
    }

    /// Ist der freie Tag dieser Woche schon verbraucht (ein Tag dieser Woche vor heute ohne Runde, nach der ersten Runde)?
    static func freierTagGenutzt(runden: [Date], heute: Date, calendar: Calendar = .current) -> Bool {
        let tage = Set(runden.map { calendar.startOfDay(for: $0) })
        guard let erster = tage.min(), let woche = calendar.dateInterval(of: .weekOfYear, for: heute) else { return false }
        var tag = max(calendar.startOfDay(for: woche.start), erster)
        let heuteStart = calendar.startOfDay(for: heute)
        while tag < heuteStart {
            if !tage.contains(tag) { return true }
            guard let next = calendar.date(byAdding: .day, value: 1, to: tag) else { break }
            tag = next
        }
        return false
    }
}

/// Art einer Aufgabe in der Tagesrunde.
enum UebungsArt: String, Codable {
    /// Bedeutung sehen (Übersetzung, Szene) → Wort wählen.
    case bedeutung
    /// Wort hören (iOS-Stimme auf dem iPhone) → Wort wählen.
    case hoeren
    /// Beispielsatz aus Wortkacheln legen.
    case satz
    /// Vier Paare zuordnen.
    case paare
}

/// Eine Aufgabe der Tagesrunde.
struct Uebung: Identifiable {
    let id = UUID()
    let art: UebungsArt
    /// Das geübte Wort (bei Paaren das erste).
    let ziel: WordCard
    /// Antworten zur Wahl (Ziel plus bis zu drei andere, gemischt). Bei Paaren: die vier Wörter.
    let optionen: [WordCard]
    /// Nur beim Satz: richtige Reihenfolge und gemischte Kacheln.
    let loesung: [String]
    let kacheln: [String]
    /// Wiederholung nach einem Fehler in derselben Runde (zählt nicht noch einmal für den Plan).
    let istWiederholung: Bool
}

/// Stellt die Tagesrunde zusammen: fällige Wörter zuerst, dann neue, 10 bis 15 Aufgaben.
enum RundenPlan {
    static let maxWoerter = 12
    static let minAufgaben = 10

    /// Wörter für die Runde: fällige (älteste zuerst), aufgefüllt mit neuen Wörtern, dann mit bald fälligen.
    static func auswahl(_ words: [WordCard], now: Date, limit: Int = maxWoerter) -> [WordCard] {
        let faellig = words.filter { $0.due <= now }.sorted { ($0.due, $0.lemma) < ($1.due, $1.lemma) }
        var gewaehlt = Array(faellig.prefix(limit))
        if gewaehlt.count < minAufgaben - 2 {
            let ids = Set(gewaehlt.map(\.id))
            let rest = words.filter { !ids.contains($0.id) }
                .sorted { a, b in
                    if a.isNew != b.isNew { return a.isNew && !b.isNew }
                    return (a.due, a.lemma) < (b.due, b.lemma)
                }
            gewaehlt += rest.prefix(min(limit, minAufgaben - 2) - gewaehlt.count)
        }
        return gewaehlt
    }

    /// Wie viele Wörter heute fällig sind.
    static func faelligeZahl(_ words: [WordCard], now: Date) -> Int {
        words.filter { $0.due <= now }.count
    }

    static func baue(words: [WordCard], alle: [WordCard], now: Date) -> [Uebung] {
        var rng = SystemRandomNumberGenerator()
        return baue(words: words, alle: alle, now: now, rng: &rng)
    }

    /// `words`: alle Wörter der Lernsprache; `alle`: Vorrat für falsche Antworten (meist dieselben Wörter).
    static func baue<G: RandomNumberGenerator>(words: [WordCard], alle: [WordCard], now: Date, rng: inout G) -> [Uebung] {
        let gewaehlt = Self.auswahl(words, now: now)
        var aufgaben: [Uebung] = []
        for (index, word) in gewaehlt.enumerated() {
            let art: UebungsArt
            switch index % 3 {
            case 0: art = .bedeutung
            case 1: art = .hoeren
            default: art = Satzkacheln.passt(word.example) ? .satz : .bedeutung
            }
            aufgaben.append(aufgabe(art, word, vorrat: alle, rng: &rng))
            // Nach je vier Wörtern eine Paar-Aufgabe mit genau diesen vier.
            if index % 4 == 3 {
                let vier = Array(gewaehlt[(index - 3)...index])
                if Set(vier.map(\.display)).count == 4 && Set(vier.map(\.translation)).count == 4 {
                    aufgaben.append(Uebung(art: .paare, ziel: vier[0], optionen: vier.shuffled(using: &rng),
                                           loesung: [], kacheln: [], istWiederholung: false))
                }
            }
        }
        return Array(aufgaben.prefix(15))
    }

    /// Eine Aufgabe für ein Wort bauen (auch für die Wiederholung nach einem Fehler).
    static func aufgabe<G: RandomNumberGenerator>(_ art: UebungsArt, _ word: WordCard, vorrat: [WordCard],
                                                  wiederholung: Bool = false, rng: inout G) -> Uebung {
        switch art {
        case .satz:
            let loesung = Satzkacheln.zerlege(word.example)
            return Uebung(art: .satz, ziel: word, optionen: [word], loesung: loesung,
                          kacheln: Satzkacheln.mische(loesung, rng: &rng), istWiederholung: wiederholung)
        case .bedeutung, .hoeren, .paare:
            let wahlArt: UebungsArt = art == .paare ? .bedeutung : art
            return Uebung(art: wahlArt, ziel: word, optionen: optionen(fuer: word, vorrat: vorrat, rng: &rng),
                          loesung: [], kacheln: [], istWiederholung: wiederholung)
        }
    }

    /// Das Ziel plus bis zu drei andere Wörter derselben Sprache mit anderem Text, gemischt.
    static func optionen<G: RandomNumberGenerator>(fuer word: WordCard, vorrat: [WordCard], rng: inout G) -> [WordCard] {
        var gesehen: Set<String> = [word.display.lowercased()]
        var andere: [WordCard] = []
        for kandidat in vorrat.shuffled(using: &rng) where kandidat.language == word.language {
            let key = kandidat.display.lowercased()
            if gesehen.contains(key) || kandidat.translation.lowercased() == word.translation.lowercased() { continue }
            gesehen.insert(key)
            andere.append(kandidat)
            if andere.count == 3 { break }
        }
        return ([word] + andere).shuffled(using: &rng)
    }
}

/// Beispielsatz in Kacheln zerlegen und mischen.
enum Satzkacheln {
    /// Wörter an Leerzeichen trennen; reine Satzzeichen (z. B. das „?“ im Französischen) hängen am Wort davor.
    static func zerlege(_ satz: String) -> [String] {
        var teile: [String] = []
        for stueck in satz.split(whereSeparator: { $0 == " " || $0 == "\u{00A0}" }).map(String.init) {
            if !teile.isEmpty, stueck.allSatisfy({ $0.isPunctuation }) {
                teile[teile.count - 1] += " " + stueck
            } else {
                teile.append(stueck)
            }
        }
        return teile
    }

    /// Für eine Satz-Aufgabe geeignet: 3 bis 9 Kacheln.
    static func passt(_ satz: String) -> Bool {
        (3...9).contains(zerlege(satz).count)
    }

    /// Gemischt, möglichst nicht in der richtigen Reihenfolge.
    static func mische<G: RandomNumberGenerator>(_ teile: [String], rng: inout G) -> [String] {
        guard teile.count > 1, Set(teile).count > 1 else { return teile }
        for _ in 0..<6 {
            let gemischt = teile.shuffled(using: &rng)
            if gemischt != teile { return gemischt }
        }
        return Array(teile.reversed())
    }

    /// Antwort prüfen: gleiche Kacheln in gleicher Reihenfolge (Groß/Klein egal).
    static func stimmt(_ antwort: [String], _ loesung: [String]) -> Bool {
        antwort.map { $0.lowercased() } == loesung.map { $0.lowercased() }
    }
}
