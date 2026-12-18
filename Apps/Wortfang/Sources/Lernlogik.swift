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

    /// Anzahl Wörter je Fach (= je Stufe der Merktreppe auf „Heute“ und „Wörter“).
    static func faecher(_ words: [WordCard]) -> [Int] {
        var counts = Array(repeating: 0, count: abstaende.count)
        for word in words { counts[min(max(word.box, 0), letztesFach)] += 1 }
        return counts
    }
}

/// Merktreppe (Fortschrittsbild statt Ring oder Balken): fünf Stufen 1 – 3 – 7 – 14 – 30 Tage.
/// Auf jeder Stufe steht, wie viele Wörter dort liegen; oben angekommen sitzt ein Wort.
enum Merktreppe {
    static var stufenZahl: Int { Wiederholung.abstaende.count }

    /// Wörter je Stufe (Stufe 1 = frisch, kommt morgen wieder; Stufe 5 = sitzt, kommt in 30 Tagen).
    static func stufen(_ words: [WordCard]) -> [Int] { Wiederholung.faecher(words) }

    /// Abstand in Tagen, den eine Stufe bedeutet.
    static func tage(stufe index: Int) -> Int {
        Wiederholung.abstaende[min(max(index, 0), Wiederholung.letztesFach)]
    }
}

/// Plan-Vorschau unter der Merktreppe: heute fällig · morgen · diese Woche (die nächsten 7 Tage ab heute).
struct Planvorschau: Equatable {
    let heute: Int
    let morgen: Int
    let woche: Int

    static func zaehle(_ words: [WordCard], now: Date, calendar: Calendar = .current) -> Planvorschau {
        let start = calendar.startOfDay(for: now)
        let morgenStart = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        let uebermorgen = calendar.date(byAdding: .day, value: 2, to: start) ?? start.addingTimeInterval(2 * 86_400)
        let wochenEnde = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86_400)
        let heute = words.filter { $0.due < morgenStart }.count
        let morgen = words.filter { $0.due >= morgenStart && $0.due < uebermorgen }.count
        let woche = words.filter { $0.due < wochenEnde }.count
        return Planvorschau(heute: heute, morgen: morgen, woche: woche)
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

/// Ein Tag der Serien-Woche (Montag bis Sonntag) im Lernausweis und auf „Heute“.
enum TagStatus: Equatable {
    /// Runde gemacht.
    case geuebt
    /// Ausgelassen, aber vom freien Tag der Woche gedeckt (Serie reißt nicht).
    case frei
    /// Ausgelassen ohne freien Tag (oder vor der ersten Runde).
    case offen
    /// Heute, Runde noch offen.
    case heute
    /// Liegt noch vor uns.
    case kommt
}

extension Serie {
    /// Die sieben Tage der laufenden Kalenderwoche. Der erste ausgelassene Tag nach der ersten Runde ist der freie Tag.
    static func woche(runden: [Date], heute: Date, calendar: Calendar = .current) -> [TagStatus] {
        let tage = Set(runden.map { calendar.startOfDay(for: $0) })
        let heuteStart = calendar.startOfDay(for: heute)
        guard let woche = calendar.dateInterval(of: .weekOfYear, for: heute) else { return [] }
        let erster = tage.min()
        var freiVergeben = false
        var ergebnis: [TagStatus] = []
        for versatz in 0..<7 {
            guard let tag = calendar.date(byAdding: .day, value: versatz, to: calendar.startOfDay(for: woche.start)) else { continue }
            if tage.contains(tag) {
                ergebnis.append(.geuebt)
            } else if tag == heuteStart {
                ergebnis.append(.heute)
            } else if tag > heuteStart {
                ergebnis.append(.kommt)
            } else if let erster, tag > erster, !freiVergeben {
                freiVergeben = true
                ergebnis.append(.frei)
            } else {
                ergebnis.append(.offen)
            }
        }
        return ergebnis
    }
}

/// Reise (Fragebogen-Anlass „Reise“, im Lernausweis einstellbar): Ziel und Abreisedatum, nur auf dem iPhone.
enum Reise {
    static let ortKey = "trip.place"
    static let datumKey = "trip.date"

    static func ort(defaults: UserDefaults = .standard) -> String {
        (defaults.string(forKey: ortKey) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func datum(defaults: UserDefaults = .standard) -> Date? {
        let wert = defaults.double(forKey: datumKey)
        return wert > 0 ? Date(timeIntervalSince1970: wert) : nil
    }

    /// Reise-Modus (SOLL V4): bis zu 60 Tage vor der Abreise (und am Abreisetag) üben Wörter aus Reise-Szenen zuerst.
    static let vorlaufTage = 60

    static func aktiv(datum: Date?, now: Date, calendar: Calendar = .current) -> Bool {
        guard let datum else { return false }
        let tage = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: datum)).day ?? -1
        return tage >= 0 && tage <= vorlaufTage
    }

    /// Kennungen der Wörter, die im Reise-Modus Vorrang haben (leer, wenn der Modus nicht aktiv ist).
    static func vorrang(scenes: [SceneEntry], datum: Date?, now: Date) -> Set<UUID> {
        guard aktiv(datum: datum, now: now) else { return [] }
        return Set(scenes.filter { $0.trip == true }.flatMap { $0.words.map(\.id) })
    }

    /// Ganze Tage bis zur Abreise (0 am Abreisetag, nie negativ).
    static func tageBis(_ datum: Date, now: Date, calendar: Calendar = .current) -> Int {
        let tage = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: datum)).day ?? 0
        return max(tage, 0)
    }
}

/// Spickzettel: kurze Grammatik-Hilfe je Wort (Artikel, Geschlecht, Mehrzahl) und eine Regel je Lernsprache.
enum Spickzettel {
    /// Schlüssel für das Geschlecht, das der Artikel verrät (`gender.m`, `gender.f`, `gender.n`, `gender.c`), sonst `nil`.
    static func geschlecht(artikel: String, sprache: String) -> String? {
        let a = artikel.trimmingCharacters(in: .whitespaces).lowercased()
        switch (sprache, a) {
        case ("de", "der"): return "gender.m"
        case ("de", "die"): return "gender.f"
        case ("de", "das"): return "gender.n"
        case ("fr", "le"): return "gender.m"
        case ("fr", "la"): return "gender.f"
        case ("es", "el"), ("es", "los"): return "gender.m"
        case ("es", "la"), ("es", "las"): return "gender.f"
        case ("it", "il"), ("it", "lo"), ("it", "i"), ("it", "gli"): return "gender.m"
        case ("it", "la"), ("it", "le"): return "gender.f"
        case ("pt", "o"), ("pt", "os"): return "gender.m"
        case ("pt", "a"), ("pt", "as"): return "gender.f"
        case ("nl", "de"): return "gender.c"
        case ("nl", "het"): return "gender.n"
        default: return nil
        }
    }

    /// Schlüssel der Mehrzahl- und Artikelregel einer Lernsprache.
    static func regel(_ sprache: String) -> String {
        AppSprache.supported.contains(sprache) ? "hint.rule.\(sprache)" : "hint.rule.en"
    }
}

/// Antworten vergleichen (Tippen und Sprechen): ohne Groß/Klein, ohne Akzente, ohne Satzzeichen.
enum Eingabe {
    static func normal(_ text: String) -> String {
        let gefaltet = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "’", with: " ")
            .replacingOccurrences(of: "'", with: " ")
            .replacingOccurrences(of: "-", with: " ")
        let nurWorte = gefaltet.unicodeScalars.map { CharacterSet.punctuationCharacters.contains($0) ? " " : String($0) }.joined()
        return nurWorte.split(separator: " ").joined(separator: " ")
    }

    /// Getippt: Grundform oder Wort mit Artikel.
    static func stimmt(_ eingabe: String, _ word: WordCard) -> Bool {
        let e = normal(eingabe)
        guard !e.isEmpty else { return false }
        return e == normal(word.lemma) || e == normal(word.display)
    }

    /// Gesprochen: Die Grundform kommt im Erkannten als ganzes Wort vor.
    static func gesagt(_ erkannt: String, _ word: WordCard) -> Bool {
        let lemma = normal(word.lemma)
        guard !lemma.isEmpty else { return false }
        return (" " + normal(erkannt) + " ").contains(" " + lemma + " ")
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
    /// Bedeutung sehen → Wort selbst tippen.
    case tippen
    /// Wort sehen und hören → nachsprechen (Spracherkennung auf dem iPhone).
    case sprechen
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
    /// Unsichere Vorschläge („bitte prüfen“) kommen erst nach dem OK des Nutzers in die Runde (Astra P0 Nr. 1).
    /// Reise-Modus: Wörter in `vorrang` kommen innerhalb der fälligen und der neuen Wörter zuerst.
    static func auswahl(_ alleWoerter: [WordCard], now: Date, limit: Int = maxWoerter, vorrang: Set<UUID> = []) -> [WordCard] {
        let words = alleWoerter.filter(\.wiederholbar)
        let faellig = words.filter { $0.due <= now }.sorted { a, b in
            let va = vorrang.contains(a.id), vb = vorrang.contains(b.id)
            if va != vb { return va }
            return (a.due, a.lemma) < (b.due, b.lemma)
        }
        var gewaehlt = Array(faellig.prefix(limit))
        if gewaehlt.count < minAufgaben - 2 {
            let ids = Set(gewaehlt.map(\.id))
            let rest = words.filter { !ids.contains($0.id) }
                .sorted { a, b in
                    let va = vorrang.contains(a.id), vb = vorrang.contains(b.id)
                    if va != vb { return va }
                    if a.isNew != b.isNew { return a.isNew && !b.isNew }
                    return (a.due, a.lemma) < (b.due, b.lemma)
                }
            gewaehlt += rest.prefix(min(limit, minAufgaben - 2) - gewaehlt.count)
        }
        return gewaehlt
    }

    /// Wie viele Wörter heute fällig sind.
    static func faelligeZahl(_ words: [WordCard], now: Date) -> Int {
        words.filter { $0.wiederholbar && $0.due <= now }.count
    }

    /// Umfang der heutigen Runde, ehrlich getrennt von den fälligen Wörtern (Astra P0 Nr. 2):
    /// „Runde: 14 Aufgaben · danach noch 17 fällig, ohne Strafe“.
    static func umfang(_ words: [WordCard], now: Date, sprechen: Bool = true, vorrang: Set<UUID> = []) -> RundenUmfang {
        var rng = SystemRandomNumberGenerator()
        let runde = baue(words: words, alle: words, now: now, sprechen: sprechen, vorrang: vorrang, rng: &rng)
        var geuebt = Set<UUID>()
        for aufgabe in runde {
            if aufgabe.art == .paare {
                for option in aufgabe.optionen { geuebt.insert(option.id) }
            } else {
                geuebt.insert(aufgabe.ziel.id)
            }
        }
        let faellige = words.filter { $0.wiederholbar && $0.due <= now }
        let danach = faellige.filter { !geuebt.contains($0.id) }.count
        let pruefen = words.filter { $0.needsReview }.count
        return RundenUmfang(aufgaben: runde.count, faellig: faellige.count, faelligDanach: danach, wartenAufPruefung: pruefen)
    }

    /// Fehler merken: jedes Wort höchstens einmal, Paar-Aufgaben nie (dort ist kein einzelnes Wort falsch).
    static func merkeFehler(_ liste: [WordCard], _ word: WordCard, art: UebungsArt) -> [WordCard] {
        guard art != .paare, !liste.contains(where: { $0.id == word.id }) else { return liste }
        return liste + [word]
    }

    /// Freiwilliger Extra-Block nach der Runde: je Fehler eine Wahl-Aufgabe (zählt nicht noch einmal für den Plan).
    static func extraBlock<G: RandomNumberGenerator>(fehler: [WordCard], vorrat: [WordCard], rng: inout G) -> [Uebung] {
        var aufgaben: [Uebung] = []
        for word in fehler {
            aufgaben.append(aufgabe(.bedeutung, word, vorrat: vorrat, wiederholung: true, rng: &rng))
        }
        return aufgaben
    }

    /// Ein einzelnes Wort üben („Jetzt üben“ im Lexikon): Bedeutung, Hören, Tippen und, wenn möglich, Satz.
    static func einzel<G: RandomNumberGenerator>(_ word: WordCard, vorrat: [WordCard], rng: inout G) -> [Uebung] {
        var aufgaben: [Uebung] = [
            aufgabe(.bedeutung, word, vorrat: vorrat, rng: &rng),
            aufgabe(.hoeren, word, vorrat: vorrat, rng: &rng),
            aufgabe(.tippen, word, vorrat: vorrat, rng: &rng)
        ]
        if Satzkacheln.passt(word.example) {
            aufgaben.append(aufgabe(.satz, word, vorrat: vorrat, rng: &rng))
        }
        return aufgaben
    }

    static func baue(words: [WordCard], alle: [WordCard], now: Date, sprechen: Bool = true, vorrang: Set<UUID> = []) -> [Uebung] {
        var rng = SystemRandomNumberGenerator()
        return baue(words: words, alle: alle, now: now, sprechen: sprechen, vorrang: vorrang, rng: &rng)
    }

    /// Ungefähre Dauer einer Runde in Minuten (etwa 20 Sekunden je Aufgabe).
    static func minuten(aufgaben: Int) -> Int {
        max(1, (aufgaben * 20 + 59) / 60)
    }

    /// Art der Aufgabe an einer Stelle der Runde: Bild/Bedeutung, Hören, Satz, Tippen, Sprechen im Wechsel.
    static func art(index: Int, word: WordCard, sprechen: Bool) -> UebungsArt {
        switch index % 5 {
        case 0: return .bedeutung
        case 1: return .hoeren
        case 2: return Satzkacheln.passt(word.example) ? .satz : .bedeutung
        case 3: return .tippen
        default: return sprechen ? .sprechen : .hoeren
        }
    }

    /// `words`: alle Wörter der Lernsprache; `alle`: Vorrat für falsche Antworten (meist dieselben Wörter).
    /// `sprechen`: false, wenn die Spracherkennung auf diesem iPhone fehlt oder nicht erlaubt ist.
    static func baue<G: RandomNumberGenerator>(words: [WordCard], alle: [WordCard], now: Date, sprechen: Bool = true,
                                               vorrang: Set<UUID> = [], rng: inout G) -> [Uebung] {
        let gewaehlt = Self.auswahl(words, now: now, vorrang: vorrang)
        var aufgaben: [Uebung] = []
        for (index, word) in gewaehlt.enumerated() {
            let art = Self.art(index: index, word: word, sprechen: sprechen)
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
        case .tippen, .sprechen:
            return Uebung(art: art, ziel: word, optionen: [word], loesung: [], kacheln: [], istWiederholung: wiederholung)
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

/// Umfang der Tagesrunde (für „Heute“): Aufgaben der Runde, alle fälligen Wörter, was danach noch fällig bleibt,
/// und wie viele Vorschläge noch auf das OK des Nutzers warten.
struct RundenUmfang: Equatable {
    let aufgaben: Int
    let faellig: Int
    let faelligDanach: Int
    let wartenAufPruefung: Int
}

/// Anlass einer Szene (Gliederung „Szenen“ nach Astra 4-b „Anlassindex“): 01 Essen & Trinken, 02 Unterwegs, 03 Zu Hause …
enum Anlass {
    static let reihenfolge = ["essen", "unterwegs", "zuhause", "gesundheit", "gespraech", "andere"]

    /// Anlass einer Szene aus dem Startpaket.
    static func vonStartszene(_ id: String) -> String {
        switch id {
        case "cafe", "restaurant", "supermarkt": return "essen"
        case "bahnhof", "strasse", "hotel": return "unterwegs"
        case "kueche", "kleidung": return "zuhause"
        case "arzt", "apotheke": return "gesundheit"
        case "zeit", "begruessung": return "gespraech"
        default: return "andere"
        }
    }

    /// Name in der Sprache der App (`occasion.essen` …).
    static func name(_ code: String) -> String {
        switch code {
        case "essen": return T("occasion.essen")
        case "unterwegs": return T("occasion.unterwegs")
        case "zuhause": return T("occasion.zuhause")
        case "gesundheit": return T("occasion.gesundheit")
        case "gespraech": return T("occasion.gespraech")
        default: return T("occasion.andere")
        }
    }

    /// Anlass einer Szene: eigene Wahl; Startpaket fest; eigene Fotos nach gleichen Wörtern im Startpaket, sonst „Weitere“.
    static func fuer(_ scene: SceneEntry, startszenen: [SceneEntry]) -> String {
        if let eigen = scene.anlass, reihenfolge.contains(eigen) { return eigen }
        if let id = scene.starterID { return vonStartszene(id) }
        let eigeneWoerter = Set(scene.words.map { Eingabe.normal($0.lemma) })
        var stimmen: [String: Int] = [:]
        for start in startszenen where start.language == scene.language {
            guard let id = start.starterID else { continue }
            let treffer = start.words.filter { eigeneWoerter.contains(Eingabe.normal($0.lemma)) }.count
            if treffer > 0 { stimmen[vonStartszene(id), default: 0] += treffer }
        }
        var bester = "andere"
        var besteZahl = 0
        for code in reihenfolge {
            let zahl = stimmen[code] ?? 0
            if zahl > besteZahl {
                bester = code
                besteZahl = zahl
            }
        }
        return bester
    }

    /// Szenen nach Anlass gegliedert (leere Anlässe fallen weg), Reihenfolge wie `reihenfolge`.
    static func gruppen(_ scenes: [SceneEntry], startszenen: [SceneEntry]) -> [AnlassGruppe] {
        var nachAnlass: [String: [SceneEntry]] = [:]
        for scene in scenes {
            nachAnlass[fuer(scene, startszenen: startszenen), default: []].append(scene)
        }
        var gruppen: [AnlassGruppe] = []
        for code in reihenfolge {
            if let liste = nachAnlass[code], !liste.isEmpty {
                gruppen.append(AnlassGruppe(code: code, nummer: gruppen.count + 1, szenen: liste))
            }
        }
        return gruppen
    }
}

/// Eine Gruppe im Anlassindex: Nummer (01, 02 …), Anlass und ihre Szenen.
struct AnlassGruppe: Identifiable {
    let code: String
    let nummer: Int
    let szenen: [SceneEntry]
    var id: String { code }
}

/// Persönliches Lexikon (Astra 5-b): Wörter alphabetisch nach dem ersten Buchstaben der Grundform (ohne Akzente).
enum Register {
    static func buchstabe(_ lemma: String) -> String {
        let gefaltet = lemma.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        guard let erstes = gefaltet.first(where: { $0.isLetter }) else { return "#" }
        return String(erstes).uppercased()
    }

    /// Gruppen A, B, C … in alphabetischer Reihenfolge; jeder Buchstabe genau einmal.
    static func gruppen(_ words: [WordCard]) -> [RegisterGruppe] {
        let sortiert = words.sorted {
            let a = $0.lemma.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            let b = $1.lemma.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            return a == b ? $0.display < $1.display : a < b
        }
        var reihenfolge: [String] = []
        var nachBuchstabe: [String: [WordCard]] = [:]
        for word in sortiert {
            let b = buchstabe(word.lemma)
            if nachBuchstabe[b] == nil { reihenfolge.append(b) }
            nachBuchstabe[b, default: []].append(word)
        }
        return reihenfolge.map { RegisterGruppe(id: $0, titel: $0, woerter: nachBuchstabe[$0] ?? []) }
    }
}

/// Eine Gruppe im Lexikon: Buchstabe (oder Szene) und ihre Wörter.
struct RegisterGruppe: Identifiable {
    let id: String
    let titel: String
    var woerter: [WordCard]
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

/// Feste Artikel-Prüfung für KI-Wörter (Hürde „KI-Wortqualität“, SOLL Abschnitt 4): erkennt nur eindeutige Fehler
/// (Artikel, den es in der Sprache nicht gibt; it/fr Elision vor Vokal; it „lo“ vor s+Konsonant/z; de Hauptwort klein).
/// Verdächtige Wörter landen als „bitte prüfen“ und kommen erst nach dem OK des Nutzers in die Runde.
enum Artikelpruefung {
    static let erlaubt: [String: Set<String>] = [
        "de": ["der", "die", "das"],
        "en": ["the", "a", "an"],
        "fr": ["le", "la", "l'", "les"],
        "es": ["el", "la", "los", "las"],
        "it": ["il", "lo", "la", "l'", "i", "gli", "le"],
        "pt": ["o", "a", "os", "as"],
        "nl": ["de", "het"],
        "pl": []
    ]

    static func passt(artikel rohArtikel: String, lemma rohLemma: String, sprache: String) -> Bool {
        let artikel = rohArtikel.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: "’", with: "'")
        let lemma = rohLemma.trimmingCharacters(in: .whitespaces)
        guard !lemma.isEmpty else { return false }
        guard let liste = erlaubt[sprache] else { return true }
        if artikel.isEmpty { return true }
        if sprache == "pl" { return false }
        guard liste.contains(artikel) else { return false }
        let klein = lemma.lowercased().folding(options: .diacriticInsensitive, locale: nil)
        let vokal = klein.first.map { "aeiou".contains($0) } ?? false
        switch sprache {
        case "de":
            return lemma.first?.isUppercase ?? false
        case "fr":
            if vokal && (artikel == "le" || artikel == "la") { return false }
            if artikel == "l'" && !vokal && !klein.hasPrefix("h") { return false }
            return true
        case "it":
            if vokal && ["il", "lo", "la"].contains(artikel) { return false }
            if artikel == "l'" && !vokal && !klein.hasPrefix("h") { return false }
            let zweiter = klein.dropFirst().first
            let sKonsonant = klein.hasPrefix("s") && zweiter.map { !"aeiou".contains($0) } == true
            let loFall = sKonsonant || klein.hasPrefix("z") || klein.hasPrefix("gn") || klein.hasPrefix("ps") || klein.hasPrefix("x") || klein.hasPrefix("y")
            if artikel == "il" && loFall { return false }
            if artikel == "lo" && !loFall && !vokal { return false }
            return true
        default:
            return true
        }
    }
}
