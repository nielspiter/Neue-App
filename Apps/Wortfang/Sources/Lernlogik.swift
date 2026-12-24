import Foundation

/// Kalendertage als Text („2026-12-14“). Der Plan und die Serie rechnen in Tagen am Ort des Nutzers, nicht in Zeitpunkten:
/// Wer verreist, soll morgens dieselben Wörter fällig haben wie zu Hause, und kein Tag der Serie darf verrutschen.
enum Kalendertag {
    /// Fester Kalender (gregorianisch, Woche ab Montag) in der Zeitzone von `calendar`.
    static func kalender(_ calendar: Calendar = .current) -> Calendar {
        var fest = Calendar(identifier: .gregorian)
        fest.timeZone = calendar.timeZone
        fest.firstWeekday = 2
        fest.minimumDaysInFirstWeek = 4
        return fest
    }

    static func text(_ date: Date, calendar: Calendar = .current) -> String {
        let teile = kalender(calendar).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", teile.year ?? 0, teile.month ?? 0, teile.day ?? 0)
    }

    /// Mittag dieses Tages am jetzigen Ort; `nil` bei unlesbarem Text.
    static func mittag(_ text: String, calendar: Calendar = .current) -> Date? {
        let zahlen = text.split(separator: "-").compactMap { Int($0) }
        guard zahlen.count == 3 else { return nil }
        return kalender(calendar).date(from: DateComponents(year: zahlen[0], month: zahlen[1], day: zahlen[2], hour: 12))
    }

    /// Beginn dieses Tages am jetzigen Ort.
    static func beginn(_ text: String, calendar: Calendar = .current) -> Date? {
        mittag(text, calendar: calendar).map { kalender(calendar).startOfDay(for: $0) }
    }
}

/// Wiederholung nach Plan (SOLL V-Punkt 2): Abstände 1, 3, 7, 14, 30 Tage. Ein Fehler rückt das Wort nur eine Stufe zurück
/// und holt es morgen wieder; es gibt keine Sperre, keine Energie, keine Herzen.
/// `box` zählt die erreichte Stufe: 0 = noch unten (neu), 1 bis 5 = wartet gerade 1, 3, 7, 14 oder 30 Tage.
enum Wiederholung {
    static let abstaende = [1, 3, 7, 14, 30]
    static var hoechsteStufe: Int { abstaende.count }

    /// Richtig beantwortet: eine Stufe höher und deren Abstand abwarten.
    /// Vor dem Termin geübt (z. B. „Noch eine Runde“ am selben Tag): Der Plan bleibt stehen, sonst stünde ein Wort nach
    /// fünf Runden an einem Abend schon auf 30 Tagen, obwohl es niemand behalten hat.
    static func richtig(_ word: WordCard, now: Date, calendar: Calendar = .current) -> WordCard {
        var word = word
        if word.isNew || word.due <= now {
            let stufe = min(max(word.box, 0) + 1, hoechsteStufe)
            word.box = stufe
            setzeTermin(&word, tage: abstaende[stufe - 1], now: now, calendar: calendar)
        }
        word.correct += 1
        word.lastSeen = now
        return word
    }

    /// Falsch beantwortet: eine Stufe zurück, morgen wieder dran (nie gesperrt, nie gelöscht).
    static func falsch(_ word: WordCard, now: Date, calendar: Calendar = .current) -> WordCard {
        var word = word
        word.box = max(min(word.box, hoechsteStufe) - 1, 0)
        setzeTermin(&word, tage: 1, now: now, calendar: calendar)
        word.wrong += 1
        word.lastSeen = now
        return word
    }

    private static func setzeTermin(_ word: inout WordCard, tage: Int, now: Date, calendar: Calendar) {
        word.due = Self.tage(tage, ab: now, calendar: calendar)
        word.dueDay = Kalendertag.text(word.due, calendar: calendar)
    }

    /// Termin auf den Tagesbeginn am jetzigen Ort legen (nach einer Reise in eine andere Zeitzone).
    static func amOrt(_ word: WordCard, calendar: Calendar = .current) -> WordCard {
        guard let tag = word.dueDay, let beginn = Kalendertag.beginn(tag, calendar: calendar), beginn != word.due else { return word }
        var word = word
        word.due = beginn
        return word
    }

    /// Beginn des Tages `days` Tage nach `now`.
    static func tage(_ days: Int, ab now: Date, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: now)
        guard let tag = calendar.date(byAdding: .day, value: days, to: start) else {
            return start.addingTimeInterval(Double(days) * 86_400)
        }
        return calendar.startOfDay(for: tag)
    }
}

/// Merktreppe (Fortschrittsbild statt Ring oder Balken): fünf Stufen 1 – 3 – 7 – 14 – 30 Tage.
/// Auf jeder Stufe steht, wie viele Wörter gerade diesen Abstand abwarten. Neue Wörter stehen noch davor.
enum Merktreppe {
    static var stufenZahl: Int { Wiederholung.abstaende.count }
    /// Ab hier klappt das Wortschild im Foto um: dreimal in Folge zum Termin gewusst.
    static let sitztAb = 3

    /// Wörter je Stufe (Stufe 1 = kommt nach 1 Tag wieder, Stufe 5 = nach 30 Tagen).
    static func stufen(_ words: [WordCard]) -> [Int] {
        var zahlen = Array(repeating: 0, count: stufenZahl)
        for word in words where word.box > 0 { zahlen[min(word.box, stufenZahl) - 1] += 1 }
        return zahlen
    }

    /// Abstand in Tagen, den eine Stufe bedeutet (Index ab 0).
    static func tage(stufe index: Int) -> Int {
        Wiederholung.abstaende[min(max(index, 0), stufenZahl - 1)]
    }
}

/// Zeit am Tag aus dem Fragebogen: Eine Runde dauert etwa 5 Minuten, mehr Zeit heißt mehr kurze Runden.
enum Tagesziel {
    static let minutenJeRunde = 5

    static func runden(minuten: Int) -> Int { min(max(minuten / minutenJeRunde, 1), 4) }

    /// Fertig für heute: Ziel erreicht oder nach mindestens einer Runde nichts mehr zu tun.
    static func erreicht(gemacht: Int, ziel: Int, offen: Int) -> Bool {
        gemacht >= ziel || (gemacht > 0 && offen == 0)
    }
}

/// Vorschau auf den Plan (nach getaner Runde auf „Heute“): heute fällig · morgen · die nächsten 7 Tage ab heute.
struct Planvorschau: Equatable {
    let heute: Int
    let morgen: Int
    let woche: Int

    static func zaehle(_ words: [WordCard], now: Date, calendar: Calendar = .current) -> Planvorschau {
        let start = calendar.startOfDay(for: now)
        let morgenStart = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        let uebermorgen = calendar.date(byAdding: .day, value: 2, to: start) ?? start.addingTimeInterval(2 * 86_400)
        let wochenEnde = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86_400)
        let zaehlbar = RundenPlan.einmalig(words.filter(\.wiederholbar))
        let heute = zaehlbar.filter { $0.due < morgenStart }.count
        let morgen = zaehlbar.filter { $0.due >= morgenStart && $0.due < uebermorgen }.count
        let woche = zaehlbar.filter { $0.due < wochenEnde }.count
        return Planvorschau(heute: heute, morgen: morgen, woche: woche)
    }
}

/// Serie: Tage in Folge mit einer Runde. Je Kalenderwoche (ab Montag) darf ein Tag fehlen, ohne dass die Serie reißt (gratis).
/// Ein noch offener heutiger Tag zählt nicht als Lücke.
enum Serie {
    /// Geht die Tage der Reihe nach durch. `frei`: Tage, die der freie Tag gedeckt hat. Er wird nur verbraucht,
    /// wenn gerade eine Serie läuft.
    private static func verlauf(runden: [Date], heute: Date, calendar: Calendar) -> (laenge: Int, frei: Set<Date>) {
        let kalender = Kalendertag.kalender(calendar)
        let tage = Set(runden.map { kalender.startOfDay(for: $0) })
        guard let erster = tage.min() else { return (0, []) }
        let heuteStart = kalender.startOfDay(for: heute)
        var tag = erster
        var zahl = 0
        var frei = Set<Date>()
        var freieWochen = Set<Int>()
        while tag <= heuteStart {
            if tage.contains(tag) {
                zahl += 1
            } else if tag < heuteStart, zahl > 0 {
                let teile = kalender.dateComponents([.yearForWeekOfYear, .weekOfYear], from: tag)
                let woche = (teile.yearForWeekOfYear ?? 0) * 100 + (teile.weekOfYear ?? 0)
                if freieWochen.insert(woche).inserted { frei.insert(tag) } else { zahl = 0 }
            }
            guard let naechster = kalender.date(byAdding: .day, value: 1, to: tag) else { break }
            tag = kalender.startOfDay(for: naechster)
        }
        return (zahl, frei)
    }

    static func laenge(runden: [Date], heute: Date, calendar: Calendar = .current) -> Int {
        verlauf(runden: runden, heute: heute, calendar: calendar).laenge
    }

    /// Ist der freie Tag dieser Woche schon verbraucht?
    static func freierTagGenutzt(runden: [Date], heute: Date, calendar: Calendar = .current) -> Bool {
        woche(runden: runden, heute: heute, calendar: calendar).contains(.frei)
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
    /// Die sieben Tage der laufenden Kalenderwoche, immer Montag bis Sonntag (auch bei US-Einstellung des iPhones).
    static func woche(runden: [Date], heute: Date, calendar: Calendar = .current) -> [TagStatus] {
        let kalender = Kalendertag.kalender(calendar)
        let tage = Set(runden.map { kalender.startOfDay(for: $0) })
        let heuteStart = kalender.startOfDay(for: heute)
        let frei = verlauf(runden: runden, heute: heute, calendar: calendar).frei
        guard let woche = kalender.dateInterval(of: .weekOfYear, for: heute) else { return [] }
        return (0..<7).compactMap { versatz -> TagStatus? in
            guard let roh = kalender.date(byAdding: .day, value: versatz, to: woche.start) else { return nil }
            let tag = kalender.startOfDay(for: roh)
            if tage.contains(tag) { return .geuebt }
            if tag == heuteStart { return .heute }
            if tag > heuteStart { return .kommt }
            return frei.contains(tag) ? .frei : .offen
        }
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

    /// Szenen des Startpakets, die ohne weiteres Zutun zur Reise gehören.
    static let startszenen: Set<String> = ["bahnhof", "hotel", "restaurant", "strasse"]

    /// Gehört die Szene zur Reise? Eigene Wahl gilt, sonst die Reise-Szenen des Startpakets.
    static func gehoert(_ scene: SceneEntry) -> Bool {
        scene.trip ?? scene.starterID.map { startszenen.contains($0) } ?? false
    }

    /// Kennungen der Wörter, die im Reise-Modus Vorrang haben (leer, wenn der Modus nicht aktiv ist).
    static func vorrang(scenes: [SceneEntry], datum: Date?, now: Date, calendar: Calendar = .current) -> Set<UUID> {
        guard aktiv(datum: datum, now: now, calendar: calendar) else { return [] }
        return Set(scenes.filter { gehoert($0) }.flatMap { $0.words.map(\.id) })
    }

    /// Liegt die Abreise noch vor uns (oder ist heute)? Danach verschwindet die Reise von „Heute“.
    static func stehtAn(_ datum: Date, now: Date, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: datum) >= calendar.startOfDay(for: now)
    }

    /// Mittag des gewählten Tages: So bleibt das Datum auch in einer anderen Zeitzone dasselbe.
    static func speicherwert(_ datum: Date, calendar: Calendar = .current) -> Double {
        (calendar.date(bySettingHour: 12, minute: 0, second: 0, of: datum) ?? datum).timeIntervalSince1970
    }

    /// „noch 12 Tage“, am Abreisetag „heute geht es los“.
    static func restText(_ datum: Date, now: Date, calendar: Calendar = .current) -> String {
        let tage = tageBis(datum, now: now, calendar: calendar)
        return tage == 0 ? T("trip.today") : TN("trip.left", tage)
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
            // Diese Buchstaben gelten für iOS nicht als „mit Akzent“, auf fremden Tastaturen fehlen sie trotzdem.
            .replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "æ", with: "ae")
        let nurWorte = gefaltet.unicodeScalars.map { CharacterSet.punctuationCharacters.contains($0) ? " " : String($0) }.joined()
        return nurWorte.split(separator: " ").joined(separator: " ")
    }

    /// Getippt: Grundform oder Wort mit Artikel.
    static func stimmt(_ eingabe: String, _ word: WordCard) -> Bool {
        let e = normal(eingabe)
        guard !e.isEmpty else { return false }
        return e == normal(word.lemma) || e == normal(word.display)
    }

    /// Gesprochen: Die Grundform kommt im Erkannten als ganzes Wort vor. Ziffern zählen als Zahlwort
    /// (die Erkennung schreibt für „dieci“ gern „10“).
    static func gesagt(_ erkannt: String, _ word: WordCard) -> Bool {
        let lemma = normal(word.lemma)
        guard !lemma.isEmpty else { return false }
        let zahlwort = NumberFormatter()
        zahlwort.numberStyle = .spellOut
        zahlwort.locale = Locale(identifier: word.language)
        let worte = normal(erkannt).split(separator: " ").map { teil -> String in
            guard let zahl = Int(teil), let text = zahlwort.string(from: NSNumber(value: zahl)) else { return String(teil) }
            return normal(text)
        }
        return (" " + worte.joined(separator: " ") + " ").contains(" " + lemma + " ")
    }

    /// Dasselbe Wort (Artikel und Grundform) in zwei Szenen erkennt man an diesem Schlüssel.
    static func schluessel(_ word: WordCard) -> String { word.language + "|" + normal(word.display) }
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
    /// Mit weniger Wörtern gäbe es keine sinnvollen Antworten zur Wahl.
    static let mindestWoerter = 4

    /// Wörter für die Runde, jedes Wort nur einmal: zuerst die zum Termin fälligen (älteste vorn), dann neue – eigene Fotos
    /// vor dem Startpaket und in der Reihenfolge ihrer Szenen –, zum Auffüllen bald fällige.
    /// Unsichere Vorschläge („bitte prüfen“) kommen erst nach dem OK des Nutzers in die Runde (Astra P0 Nr. 1).
    /// Reise-Modus: Wörter in `vorrang` kommen jeweils zuerst.
    static func auswahl(_ alleWoerter: [WordCard], now: Date, limit: Int = maxWoerter, vorrang: Set<UUID> = []) -> [WordCard] {
        var stelle: [UUID: Int] = [:]
        for (index, word) in alleWoerter.enumerated() { stelle[word.id] = index }
        func frueher(_ a: WordCard, _ b: WordCard) -> Bool {
            let va = vorrang.contains(a.id), vb = vorrang.contains(b.id)
            if va != vb { return va }
            if a.isNew != b.isNew { return !a.isNew }
            if !a.isNew, a.due != b.due { return a.due < b.due }
            let eigenA = a.starterID == nil, eigenB = b.starterID == nil
            if eigenA != eigenB { return eigenA }
            return (stelle[a.id] ?? 0) < (stelle[b.id] ?? 0)
        }
        let words = alleWoerter.filter(\.wiederholbar)
        let faellig = einmalig(words.filter { $0.due <= now }.sorted(by: frueher))
        var gewaehlt = Array(faellig.prefix(limit))
        let mindestens = min(limit, minAufgaben - 2)
        if gewaehlt.count < mindestens {
            let schon = Set(gewaehlt.map { Eingabe.schluessel($0) })
            let rest = words.filter { !schon.contains(Eingabe.schluessel($0)) }.sorted { a, b in
                let va = vorrang.contains(a.id), vb = vorrang.contains(b.id)
                if va != vb { return va }
                if a.isNew != b.isNew { return a.isNew }
                return (a.due, a.lemma) < (b.due, b.lemma)
            }
            gewaehlt += einmalig(rest).prefix(mindestens - gewaehlt.count)
        }
        return gewaehlt
    }

    /// Dasselbe Wort aus zwei Szenen nur einmal (das erste bleibt).
    static func einmalig(_ words: [WordCard]) -> [WordCard] {
        var gesehen = Set<String>()
        return words.filter { gesehen.insert(Eingabe.schluessel($0)).inserted }
    }

    /// Wie viele Wörter heute dran sind (fällige und neue).
    static func faelligeZahl(_ words: [WordCard], now: Date) -> Int {
        einmalig(words.filter { $0.wiederholbar && $0.due <= now }).count
    }

    /// Umfang der heutigen Runde: Wörter, Aufgaben und was danach noch offen ist.
    static func umfang(_ words: [WordCard], now: Date, sprechen: Bool = true, vorrang: Set<UUID> = []) -> RundenUmfang {
        var rng = SystemRandomNumberGenerator()
        let runde = baue(words: words, alle: words, now: now, sprechen: sprechen, vorrang: vorrang, rng: &rng)
        var geuebt = Set<String>()
        for aufgabe in runde {
            let dabei = aufgabe.art == .paare ? aufgabe.optionen : [aufgabe.ziel]
            for word in dabei { geuebt.insert(Eingabe.schluessel(word)) }
        }
        let faellige = einmalig(words.filter { $0.wiederholbar && $0.due <= now })
        let danach = faellige.filter { !geuebt.contains(Eingabe.schluessel($0)) }.count
        let pruefen = words.filter { $0.needsReview }.count
        return RundenUmfang(woerter: geuebt.count, aufgaben: runde.count, faellig: faellige.count, faelligDanach: danach,
                            wartenAufPruefung: pruefen)
    }

    /// Welche Wörter eine Antwort im Plan bewegt. Ein Paar-Fehler sagt nicht, welches Wort falsch war: dann keines.
    static func gewertet(_ aufgabe: Uebung, korrekt: Bool) -> [WordCard] {
        guard aufgabe.art == .paare else { return [aufgabe.ziel] }
        return korrekt ? aufgabe.optionen : []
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

/// Umfang der Tagesrunde (für „Heute“): Wörter und Aufgaben der Runde, alle fälligen Wörter, was danach noch fällig bleibt,
/// und wie viele Vorschläge noch auf das OK des Nutzers warten.
struct RundenUmfang: Equatable {
    let woerter: Int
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
        guard let erstes = Eingabe.normal(lemma).first(where: { $0.isLetter }) else { return "#" }
        return String(erstes).uppercased()
    }

    /// Gruppen A, B, C … in alphabetischer Reihenfolge; jeder Buchstabe genau einmal.
    static func gruppen(_ words: [WordCard]) -> [RegisterGruppe] {
        let sortiert = words.sorted {
            let a = Eingabe.normal($0.lemma), b = Eingabe.normal($1.lemma)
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
