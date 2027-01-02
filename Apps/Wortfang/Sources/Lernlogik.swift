import Foundation
import PhotoCore

/// Kalendertage als Text („2026-12-14“). Der Plan und die Serie rechnen in Tagen am Ort des Nutzers, nicht in Zeitpunkten:
/// Wer verreist, soll morgens dieselben Wörter fällig haben wie zu Hause, und kein Tag der Serie darf verrutschen.
enum Kalendertag {
    /// Fester Kalender (gregorianisch, Woche ab Montag) in der Zeitzone von `calendar`.
    static func kalender(_ calendar: Calendar = TextLanguage.calendar) -> Calendar {
        var fest = Calendar(identifier: .gregorian)
        fest.timeZone = calendar.timeZone
        fest.firstWeekday = 2
        fest.minimumDaysInFirstWeek = 4
        return fest
    }

    static func text(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let teile = kalender(calendar).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", teile.year ?? 0, teile.month ?? 0, teile.day ?? 0)
    }

    /// Mittag dieses Tages am jetzigen Ort; `nil` bei unlesbarem Text.
    static func mittag(_ text: String, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let zahlen = text.split(separator: "-").compactMap { Int($0) }
        guard zahlen.count == 3 else { return nil }
        return kalender(calendar).date(from: DateComponents(year: zahlen[0], month: zahlen[1], day: zahlen[2], hour: 12))
    }

    /// Beginn dieses Tages am jetzigen Ort.
    static func beginn(_ text: String, calendar: Calendar = TextLanguage.calendar) -> Date? {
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
    static func richtig(_ word: WordCard, now: Date, calendar: Calendar = TextLanguage.calendar) -> WordCard {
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
    static func falsch(_ word: WordCard, now: Date, calendar: Calendar = TextLanguage.calendar) -> WordCard {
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
    static func amOrt(_ word: WordCard, calendar: Calendar = TextLanguage.calendar) -> WordCard {
        guard let tag = word.dueDay, let beginn = Kalendertag.beginn(tag, calendar: calendar), beginn != word.due else { return word }
        var word = word
        word.due = beginn
        return word
    }

    /// Beginn des Tages `days` Tage nach `now`.
    static func tage(_ days: Int, ab now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let start = calendar.startOfDay(for: now)
        guard let tag = calendar.date(byAdding: .day, value: days, to: start) else {
            return start.addingTimeInterval(Double(days) * 86_400)
        }
        return calendar.startOfDay(for: tag)
    }
}

/// Merktreppe (Fortschrittsbild statt Ring oder Balken): fünf Stufen 1 – 3 – 7 – 14 – 30 Tage.
/// Auf jeder Stufe steht, wie viele Wörter gerade diesen Abstand abwarten. Neue Wörter stehen noch davor; ein Wort, das gleich
/// beim ersten Mal daneben ging, kommt nach einem Tag wieder und zählt deshalb zur ersten Stufe.
enum Merktreppe {
    static var stufenZahl: Int { Wiederholung.abstaende.count }
    /// Ab hier klappt das Wortschild im Foto um: dreimal in Folge zum Termin gewusst.
    static let sitztAb = 3

    /// Wörter je Stufe (Stufe 1 = kommt nach 1 Tag wieder, Stufe 5 = nach 30 Tagen). Dasselbe Wort in zwei Fotos zählt einmal.
    static func stufen(_ words: [WordCard]) -> [Int] { stapel(words).map(\.count) }

    static func stapel(_ words: [WordCard]) -> [[WordCard]] {
        var liste = Array(repeating: [WordCard](), count: stufenZahl)
        for word in RundenPlan.einmalig(words) where word.box > 0 || !word.isNew {
            liste[min(max(word.box, 1), stufenZahl) - 1].append(word)
        }
        return liste
    }

    /// Wörter, die sitzen: die Stapel ab sieben Tagen Pause.
    static func sitzen(_ words: [WordCard]) -> Int { stufen(words).dropFirst(sitztAb - 1).reduce(0, +) }

    /// Abstand in Tagen, den eine Stufe bedeutet (Index ab 0).
    static func tage(stufe index: Int) -> Int {
        Wiederholung.abstaende[min(max(index, 0), stufenZahl - 1)]
    }
}

/// Zeit am Tag aus dem Fragebogen: Eine Runde dauert etwa 5 Minuten, mehr Zeit heißt mehr kurze Runden.
enum Tagesziel {
    static let minutenJeRunde = 5

    static func runden(minuten: Int) -> Int { min(max(minuten / minutenJeRunde, 1), 4) }

    /// Ungefähre Dauer einer Runde: eine übliche (ab acht Wörtern) etwa 5 Minuten, eine kürzere entsprechend weniger.
    static func dauer(woerter: Int) -> Int {
        min(max((woerter * minutenJeRunde + RundenPlan.auffuellenBis - 1) / RundenPlan.auffuellenBis, 1), minutenJeRunde)
    }

    /// Neue Gestaltung: aus der Wortzahl gerechnet und nach oben offen. Zwölf Wörter dauern länger als acht.
    static func minuten(woerter: Int) -> Int {
        max((woerter * minutenJeRunde + RundenPlan.auffuellenBis - 1) / RundenPlan.auffuellenBis, 1)
    }

    /// Fertig für heute: Ziel erreicht oder nichts mehr zu tun.
    static func erreicht(gemacht: Int, ziel: Int, offen: Int) -> Bool {
        gemacht >= ziel || offen == 0
    }
}

/// Der heutige Tag aus einer einzigen Rechnung: was heute fehlt, je Foto und zusammen, was die Runde übt und was morgen kommt.
/// „Heute“, „Fotos“, „Wörter“, die Runde und ihr Abschluss lesen alle Zahlen hier, damit sie immer zusammenpassen.
struct Tagesstand {
    /// Wörter der nächsten Runde, in der Reihenfolge der Aufgaben. Leer, wenn heute nichts mehr fehlt.
    let runde: [WordCard]
    /// Dieselben Wörter als Kennungen: Ihr Schild im Foto ist leer.
    let fehlt: Set<UUID>
    /// Genug Wörter für eine Runde mit sinnvollen Antworten.
    let genug: Bool
    /// Für heute geschafft: Ziel erreicht, oder es ist nichts mehr zu tun.
    let fertig: Bool
    /// Runden, die heute schon gemacht sind, und wie viele es heute sein sollen.
    let gemacht: Int
    let ziel: Int
    /// Wörter, die trotz geschafftem Ziel schon wieder dran wären.
    let warten: Int
    /// So viele Wörter fehlen morgen (dieselbe Auswahl, einen Tag später).
    let morgen: Int
    /// So viele schon geübte Wörter sind bis in sieben Tagen wieder dran, Überfälliges mitgezählt.
    let woche: Int

    var zahl: Int { runde.count }

    /// `angefangen`: Wörter, die in der abgebrochenen Runde von heute noch offen sind. Sie gehen vor jeder neuen Auswahl:
    /// Wer nach sieben von acht Wörtern schließt, dem fehlt noch eins und nicht wieder acht.
    static func berechne(szenen: [SceneEntry], now: Date, gemacht: Int, ziel: Int, reise: Date? = nil, angefangen: [UUID] = [],
                         calendar: Calendar = TextLanguage.calendar) -> Tagesstand {
        let words = szenen.flatMap(\.words)
        let genug = words.filter(\.wiederholbar).count >= RundenPlan.mindestWoerter
        let vorrang = Reise.vorrang(scenes: szenen, datum: reise, now: now, calendar: calendar)
        let rest = angefangen.compactMap { id in words.first { $0.id == id && $0.wiederholbar } }
        let auswahl = !genug ? [] : (rest.isEmpty ? RundenPlan.auswahl(words, now: now, vorrang: vorrang) : rest)
        let fertig = genug && Tagesziel.erreicht(gemacht: gemacht, ziel: ziel, offen: auswahl.count)
        let morgenFrueh = Wiederholung.tage(1, ab: now, calendar: calendar).addingTimeInterval(60)
        let morgen = genug ? RundenPlan.auswahl(words, now: morgenFrueh, vorrang: vorrang).count : 0
        let runde = fertig ? [] : auswahl
        let inAchtTagen = Wiederholung.tage(8, ab: now, calendar: calendar)
        let woche = genug ? RundenPlan.faellige(words, now: inAchtTagen.addingTimeInterval(-60)).count : 0
        return Tagesstand(runde: runde, fehlt: Set(runde.map(\.id)), genug: genug, fertig: fertig, gemacht: gemacht, ziel: ziel,
                          warten: fertig ? RundenPlan.faellige(words, now: now).count : 0, morgen: morgen, woche: woche)
    }

    /// So viele Wörter fehlen heute in dieser Szene. Die Summe über alle Szenen ist `zahl`.
    func fehlen(in szene: SceneEntry) -> Int { szene.words.filter { fehlt.contains($0.id) }.count }

    /// Wie das Schild eines Worts heute aussieht: leer, mit Wort oder nur noch als Ring.
    func zustand(_ word: WordCard) -> SchildZustand {
        if fehlt.contains(word.id) { return .leer }
        return word.sitzt ? .sitzt : .wort
    }

    /// Stand eines Fotos in Worten: „3 fehlen“, „4 von 6 sitzen“ oder, solange nichts sitzt, „6 Wörter“.
    func text(zu szene: SceneEntry) -> String {
        let offen = fehlen(in: szene)
        if offen > 0 { return TN("scene.missing", offen) }
        let sitzen = szene.words.filter(\.sitzt).count
        return sitzen > 0 ? T(sitzen == 1 ? "scene.known.one" : "scene.known", sitzen, szene.words.count) : TN("scene.words", szene.words.count)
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

    static func laenge(runden: [Date], heute: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        verlauf(runden: runden, heute: heute, calendar: calendar).laenge
    }

    /// Ist der freie Tag dieser Woche schon verbraucht?
    static func freierTagGenutzt(runden: [Date], heute: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        woche(runden: runden, heute: heute, calendar: calendar).contains(.frei)
    }
}

/// Ein Tag der Serien-Woche (Montag bis Sonntag) im Bereich „Ich“.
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
    /// Die letzten sieben Tage, heute ganz rechts: Hier stehen die Tage, die die Zahl darüber zählt. Die Kalenderwoche war an jedem Montag leer.
    static func letzteSieben(runden: [Date], heute: Date, calendar: Calendar = TextLanguage.calendar) -> [(tag: Date, status: TagStatus)] {
        let kalender = Kalendertag.kalender(calendar)
        let tage = Set(runden.map { kalender.startOfDay(for: $0) })
        let heuteStart = kalender.startOfDay(for: heute)
        let frei = verlauf(runden: runden, heute: heute, calendar: calendar).frei
        return (0..<7).reversed().compactMap { zurueck in
            guard let roh = kalender.date(byAdding: .day, value: -zurueck, to: heuteStart) else { return nil }
            let tag = kalender.startOfDay(for: roh)
            if tage.contains(tag) { return (tag, .geuebt) }
            if zurueck == 0 { return (tag, .heute) }
            return (tag, frei.contains(tag) ? .frei : .offen)
        }
    }

    /// Die sieben Tage der laufenden Kalenderwoche, immer Montag bis Sonntag (auch bei US-Einstellung des iPhones).
    static func woche(runden: [Date], heute: Date, calendar: Calendar = TextLanguage.calendar) -> [TagStatus] {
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

/// Reise (Fragebogen-Anlass „Reise“, im Bereich „Ich“ einstellbar): Ziel und Abreisedatum, nur auf dem iPhone.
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

    static func aktiv(datum: Date?, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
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
    static func vorrang(scenes: [SceneEntry], datum: Date?, now: Date, calendar: Calendar = TextLanguage.calendar) -> Set<UUID> {
        guard aktiv(datum: datum, now: now, calendar: calendar) else { return [] }
        return Set(scenes.filter { gehoert($0) }.flatMap { $0.words.map(\.id) })
    }

    /// Liegt die Abreise noch vor uns (oder ist heute)? Danach verschwindet die Reise von „Heute“.
    static func stehtAn(_ datum: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        calendar.startOfDay(for: datum) >= calendar.startOfDay(for: now)
    }

    /// Mittag des gewählten Tages: So bleibt das Datum auch in einer anderen Zeitzone dasselbe.
    static func speicherwert(_ datum: Date, calendar: Calendar = TextLanguage.calendar) -> Double {
        (calendar.date(bySettingHour: 12, minute: 0, second: 0, of: datum) ?? datum).timeIntervalSince1970
    }

    /// „noch 12 Tage“, am Abreisetag „heute geht es los“.
    static func restText(_ datum: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let tage = tageBis(datum, now: now, calendar: calendar)
        return tage == 0 ? T("trip.today") : TN("trip.left", tage)
    }

    /// Ganze Tage bis zur Abreise (0 am Abreisetag, nie negativ).
    static func tageBis(_ datum: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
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

    /// Wie `geschlecht(artikel:sprache:)`, nutzt dazu die Angabe am Wort und bei „l'“ im Italienischen die Mehrzahl.
    static func geschlecht(artikel: String, lemma: String, mehrzahl: String, sprache: String, angabe: String?) -> String? {
        if let angabe, ["m", "f", "n"].contains(angabe) { return "gender." + angabe }
        let mehr = mehrzahl.trimmingCharacters(in: .whitespaces).lowercased()
        if verschweigt(artikel) {
            guard sprache == "it" else { return nil }
            if mehr.hasPrefix("gli ") || mehr.hasPrefix("i ") { return "gender.m" }
            // „le uova“, „le orecchie“: Die Einzahl auf -o ist trotzdem männlich, also hier nichts behaupten.
            return mehr.hasPrefix("le ") && !lemma.lowercased().hasSuffix("o") ? "gender.f" : nil
        }
        if sprache == "es" && artikel.lowercased() == "el" && mehr.hasPrefix("las ") { return "gender.f" }
        return geschlecht(artikel: artikel, sprache: sprache)
    }

    /// „m.“ oder „f.“ hinter dem Wort, nur wo der Artikel das Geschlecht verschweigt (l'uovo, les pâtes) oder täuscht (el agua).
    static func kurz(artikel: String, lemma: String, mehrzahl: String, sprache: String, angabe: String?) -> String? {
        let voll = geschlecht(artikel: artikel, lemma: lemma, mehrzahl: mehrzahl, sprache: sprache, angabe: angabe)
        // „les pâtes“: Auch die französische Mehrzahl verrät das Geschlecht nicht.
        let elTaeuscht = sprache == "es" && artikel.lowercased() == "el" && voll == "gender.f"
        let mehrzahlFranzoesisch = sprache == "fr" && artikel.lowercased() == "les"
        guard let voll, verschweigt(artikel) || elTaeuscht || mehrzahlFranzoesisch else { return nil }
        switch voll {
        case "gender.m": return T("gender.short.m")
        case "gender.f": return T("gender.short.f")
        default: return nil
        }
    }

    private static func verschweigt(_ artikel: String) -> Bool {
        let a = artikel.trimmingCharacters(in: .whitespaces)
        return a.hasSuffix("'") || a.hasSuffix("’")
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

    /// Getippt: Grundform oder Wort mit Artikel. Der Apostroph darf fehlen („luovo“).
    static func stimmt(_ eingabe: String, _ word: WordCard) -> Bool {
        let e = normal(eingabe)
        guard !e.isEmpty else { return false }
        return [word.lemma, word.display].contains { e == normal($0) || e == normal(ohneApostroph($0)) }
    }

    /// Ein anderes gelerntes Wort mit derselben Übersetzung ist auch richtig: Gefragt war nur nach der Bedeutung.
    static func auchRichtig(_ eingabe: String, fuer ziel: WordCard, vorrat: [WordCard]) -> WordCard? {
        let bedeutung = genau(ziel.translation)
        guard !bedeutung.isEmpty else { return nil }
        return vorrat.first {
            $0.id != ziel.id && $0.language == ziel.language && $0.wiederholbar && genau($0.translation) == bedeutung && stimmt(eingabe, $0)
        }
    }

    private static func ohneApostroph(_ text: String) -> String {
        text.replacingOccurrences(of: "’", with: "").replacingOccurrences(of: "'", with: "")
    }

    /// Vergleich mit Akzenten: nur Groß/Klein, Leerzeichen und die Form des Apostrophs sind egal.
    static func genau(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "’", with: "'").split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Übersetzung ohne ihren Artikel: „die Tasse“ und „Tasse“ meinen dasselbe.
    private static func bedeutung(_ text: String) -> String {
        let klein = genau(text)
        if klein.hasPrefix("l'") { return String(klein.dropFirst(2)) }
        let teile = klein.split(separator: " ", maxSplits: 1).map(String.init)
        guard teile.count == 2, Artikelpruefung.erlaubt.values.contains(where: { $0.contains(teile[0]) }) else { return klein }
        return teile[1]
    }

    /// Dasselbe Wort mit anderer Übersetzung, das schon gelernt wird („la tazza“: erst „die Tasse“, jetzt „die Kaffeetasse“).
    /// Ob es dasselbe meint, weiß nur der Nutzer („die Bank“). Steht das Wort schon mit gleicher Übersetzung da, gibt es nichts zu fragen.
    static func bekanntAls(_ display: String, uebersetzung: String, vorrat: [WordCard]) -> WordCard? {
        let gleiche = vorrat.filter { genau($0.display) == genau(display) }
        guard !gleiche.contains(where: { bedeutung($0.translation) == bedeutung(uebersetzung) }) else { return nil }
        return gleiche.first { !$0.isNew }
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

    /// Dasselbe Wort in zwei Szenen erkennt man an diesem Schlüssel: Artikel, Grundform und Bedeutung, mit Akzenten.
    /// „kat“ und „kąt“ sind zwei Wörter, ebenso „die Bank“ zum Sitzen und „die Bank“ für Geld. Nachsicht gibt es nur beim Tippen.
    static func schluessel(_ word: WordCard) -> String {
        [word.language, genau(word.display), bedeutung(word.translation)].joined(separator: "|")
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

/// Stellt die Tagesrunde zusammen: fällige Wörter zuerst, dann neue. Jedes Wort kommt genau einmal vor.
enum RundenPlan {
    static let maxWoerter = 12
    /// Bis zu dieser Zahl füllen neue Wörter eine Runde auf.
    static let auffuellenBis = 8
    /// So viele neue Wörter einer Szene des Startpakets stehen beieinander, bevor die nächste Szene an der Reihe ist.
    static let neuJeSzene = 6
    /// Ab so vielen Wörtern stehen vier davon zusammen in einer Paar-Aufgabe.
    static let paareAb = 10
    /// Mit weniger Wörtern gäbe es keine sinnvollen Antworten zur Wahl.
    static let mindestWoerter = 4

    /// Wörter für die Runde, jedes Wort nur einmal: zuerst die zum Termin fälligen (älteste vorn), dann neue, eigene Fotos
    /// vor dem Startpaket und in der Reihenfolge ihrer Szenen. Neue Wörter sind Vorrat, keine Schuld: Sie füllen nur bis acht auf.
    /// Unsichere Vorschläge („bitte prüfen“) kommen erst nach dem OK des Nutzers in die Runde (Astra P0 Nr. 1).
    /// Reise-Modus: Wörter in `vorrang` kommen jeweils zuerst.
    /// `freiwillig`: „Noch eine Runde“; fehlt Fälliges und Neues, kommen die Wörter mit dem nächsten Termin dazu.
    static func auswahl(_ alleWoerter: [WordCard], now: Date, limit: Int = maxWoerter, vorrang: Set<UUID> = [],
                        freiwillig: Bool = false) -> [WordCard] {
        var stelle: [UUID: Int] = [:]
        // Aus jeder Szene des Startpakets kommen erst sechs neue Wörter, die übrigen nach den anderen Szenen: So zeigt eine Runde zwei Fotos.
        var jeSzene: [Substring: Int] = [:]
        var nachlese = Set<UUID>()
        for (index, word) in alleWoerter.enumerated() {
            stelle[word.id] = index
            guard let kennung = word.starterID, let punkt = kennung.firstIndex(of: ".") else { continue }
            let nummer = jeSzene[kennung[..<punkt], default: 0]
            jeSzene[kennung[..<punkt]] = nummer + 1
            if nummer >= neuJeSzene, word.isNew { nachlese.insert(word.id) }
        }
        func frueher(_ a: WordCard, _ b: WordCard) -> Bool {
            let va = vorrang.contains(a.id), vb = vorrang.contains(b.id)
            if va != vb { return va }
            if !a.isNew, !b.isNew, a.due != b.due { return a.due < b.due }
            let eigenA = a.starterID == nil, eigenB = b.starterID == nil
            if eigenA != eigenB { return eigenA }
            let spaetA = nachlese.contains(a.id), spaetB = nachlese.contains(b.id)
            if spaetA != spaetB { return spaetB }
            return (stelle[a.id] ?? 0) < (stelle[b.id] ?? 0)
        }
        let words = alleWoerter.filter(\.wiederholbar)
        var gewaehlt = Array(einmalig(faellige(words, now: now).sorted(by: frueher)).prefix(limit))
        func auffuellen(_ vorrat: [WordCard]) {
            let platz = min(limit, auffuellenBis) - gewaehlt.count
            guard platz > 0 else { return }
            let schon = Set(gewaehlt.map { Eingabe.schluessel($0) })
            gewaehlt += einmalig(vorrat.sorted(by: frueher).filter { !schon.contains(Eingabe.schluessel($0)) }).prefix(platz)
        }
        // Steht dasselbe Wort schon geübt in einem anderen Foto, ist es nicht neu.
        let geuebt = Set(words.filter { !$0.isNew }.map { Eingabe.schluessel($0) })
        auffuellen(words.filter { $0.isNew && !geuebt.contains(Eingabe.schluessel($0)) })
        if freiwillig { auffuellen(words.filter { !$0.isNew }) }
        return gewaehlt
    }

    /// Nur die Wörter eines Orts aus der Runde, in ihrer Reihenfolge. Ohne Auswahl, oder wenn nichts davon mehr offen ist, die ganze Runde.
    static func teil(_ runde: [WordCard], nur: [UUID]) -> [WordCard] {
        let gemeint = Set(nur)
        let eigene: [WordCard] = runde.filter { gemeint.contains($0.id) }
        return eigene.isEmpty ? runde : eigene
    }

    /// Schon einmal geübte Wörter, die jetzt wieder dran sind (jedes Wort einmal).
    static func faellige(_ words: [WordCard], now: Date) -> [WordCard] {
        einmalig(words.filter { $0.wiederholbar && !$0.isNew && $0.due <= now })
    }

    /// Dasselbe Wort aus zwei Szenen nur einmal (das erste bleibt).
    static func einmalig(_ words: [WordCard]) -> [WordCard] {
        var gesehen = Set<String>()
        return words.filter { gesehen.insert(Eingabe.schluessel($0)).inserted }
    }

    /// Was eine Antwort im Plan bewegt: je Wort, ob es richtig war. Bei Paaren zählt jedes Wort für sich.
    static func gewertet(_ aufgabe: Uebung, korrekt: Bool, falsch: Set<UUID> = []) -> [(word: WordCard, korrekt: Bool)] {
        guard aufgabe.art == .paare else { return [(word: aufgabe.ziel, korrekt: korrekt)] }
        return aufgabe.optionen.map { (word: $0, korrekt: !falsch.contains($0.id)) }
    }

    /// Fehler merken: jedes Wort höchstens einmal.
    static func merkeFehler(_ liste: [WordCard], _ word: WordCard) -> [WordCard] {
        liste.contains(where: { $0.id == word.id }) ? liste : liste + [word]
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

    /// Höchstens so viele Wörter und Sätze hat die Runde gleich nach dem Sichern, damit sie kurz bleibt.
    static let neuHoechstens = 8
    static let neuSaetze = 3

    /// Gleich nach dem Sichern mit genau den neuen Wörtern: erst jedes hören, dann jedes nachsprechen, dann bis zu drei
    /// in ihrem kurzen Satz. Unsichere Vorschläge bleiben draußen.
    static func neu<G: RandomNumberGenerator>(_ woerter: [WordCard], vorrat: [WordCard], sprechen: Bool, rng: inout G) -> [Uebung] {
        let liste = Array(einmalig(woerter.filter(\.wiederholbar)).prefix(neuHoechstens))
        var aufgaben: [Uebung] = []
        for word in liste {
            aufgaben.append(aufgabe(.hoeren, word, vorrat: vorrat, rng: &rng))
        }
        if sprechen {
            for word in liste {
                aufgaben.append(aufgabe(.sprechen, word, vorrat: vorrat, rng: &rng))
            }
        }
        for word in liste.filter({ Satzkacheln.passt($0.example) }).prefix(neuSaetze) {
            aufgaben.append(aufgabe(.satz, word, vorrat: vorrat, rng: &rng))
        }
        return aufgaben
    }

    /// Reihenfolge der Aufgaben-Arten: Das Ding im Foto kommt am häufigsten.
    static let folge: [UebungsArt] = [.bedeutung, .hoeren, .bedeutung, .tippen, .satz, .bedeutung, .sprechen, .tippen]

    /// Art der Aufgabe an einer Stelle der Runde. Ein ganz neues Wort wird nur gewählt, nie getippt oder gesprochen.
    static func art(index: Int, word: WordCard, sprechen: Bool) -> UebungsArt {
        if word.isNew { return index % 2 == 0 ? .bedeutung : .hoeren }
        let art = folge[index % folge.count]
        switch art {
        case .satz: return Satzkacheln.passt(word.example) ? .satz : .bedeutung
        case .sprechen: return sprechen ? .sprechen : .hoeren
        case .bedeutung, .hoeren, .tippen, .paare: return art
        }
    }

    /// Aufgaben für genau diese Wörter (`Tagesstand.runde`). `vorrat`: Wörter für falsche Antworten; `orte`: Szene je Wort,
    /// damit die falschen Antworten möglichst aus demselben Foto kommen.
    /// `sprechen`: false, wenn die Spracherkennung auf diesem iPhone fehlt oder nicht erlaubt ist.
    static func baue<G: RandomNumberGenerator>(runde: [WordCard], vorrat: [WordCard], orte: [UUID: UUID] = [:],
                                               sprechen: Bool = true, rng: inout G) -> [Uebung] {
        var aufgaben: [Uebung] = []
        var index = 0
        while index < runde.count {
            // Eine Paar-Aufgabe ersetzt vier einzelne: So zählt die Runde Wörter und jedes nur einmal.
            if index == 4 && runde.count >= paareAb {
                let vier = Array(runde[index..<(index + 4)])
                if Set(vier.map(\.display)).count == 4 && Set(vier.map(\.translation)).count == 4 {
                    aufgaben.append(Uebung(art: .paare, ziel: vier[0], optionen: vier.shuffled(using: &rng),
                                           loesung: [], kacheln: [], istWiederholung: false))
                    index += 4
                    continue
                }
            }
            let word = runde[index]
            aufgaben.append(aufgabe(art(index: index, word: word, sprechen: sprechen), word, vorrat: vorrat, orte: orte, rng: &rng))
            index += 1
        }
        return aufgaben
    }

    /// Eine Aufgabe für ein Wort bauen (auch für die Wiederholung nach einem Fehler).
    static func aufgabe<G: RandomNumberGenerator>(_ art: UebungsArt, _ word: WordCard, vorrat: [WordCard], orte: [UUID: UUID] = [:],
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
            return Uebung(art: wahlArt, ziel: word, optionen: optionen(fuer: word, vorrat: vorrat, orte: orte, rng: &rng),
                          loesung: [], kacheln: [], istWiederholung: wiederholung)
        }
    }

    /// Das Ziel plus bis zu drei andere Wörter derselben Sprache mit anderem Text, gemischt; zuerst aus demselben Foto.
    static func optionen<G: RandomNumberGenerator>(fuer word: WordCard, vorrat: [WordCard], orte: [UUID: UUID] = [:],
                                                   rng: inout G) -> [WordCard] {
        var gesehen: Set<String> = [word.display.lowercased()]
        var andere: [WordCard] = []
        let ort = orte[word.id]
        let gemischt = vorrat.shuffled(using: &rng)
        let nahe = gemischt.filter { ort != nil && orte[$0.id] == ort }
        let fern = gemischt.filter { ort == nil || orte[$0.id] != ort }
        for kandidat in nahe + fern where kandidat.language == word.language {
            let key = kandidat.display.lowercased()
            if gesehen.contains(key) || kandidat.translation.lowercased() == word.translation.lowercased() { continue }
            gesehen.insert(key)
            andere.append(kandidat)
            if andere.count == 3 { break }
        }
        return ([word] + andere).shuffled(using: &rng)
    }
}

/// Zufall einer Runde; mit `fest` (nur Bildschirmfotos und Tests) jedes Mal dieselbe Folge.
struct Rundenzufall: RandomNumberGenerator {
    private var fest: UInt64?

    init(fest: UInt64? = nil) { self.fest = fest }

    mutating func next() -> UInt64 {
        guard let alt = fest else {
            var system = SystemRandomNumberGenerator()
            return system.next()
        }
        let stand = alt &+ 0x9E37_79B9_7F4A_7C15
        fest = stand
        var z = stand
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// Zähler einer Runde in Wörtern: „3 von 8“, bei einer Paar-Aufgabe „5–8 von 12“.
struct Rundenzaehler: Equatable {
    /// Wörter vor der jetzigen Aufgabe, in ihr und in der ganzen Runde.
    let davor: Int
    let jetzt: Int
    let gesamt: Int

    init(aufgaben: [Uebung], index: Int) {
        func woerter(_ aufgabe: Uebung) -> Int { aufgabe.art == .paare ? aufgabe.optionen.count : 1 }
        davor = aufgaben.prefix(index).reduce(0) { $0 + woerter($1) }
        jetzt = aufgaben.indices.contains(index) ? woerter(aufgaben[index]) : 0
        gesamt = aufgaben.reduce(0) { $0 + woerter($1) }
    }

    /// „3“ oder „5–8“.
    var stelle: String { jetzt > 1 ? "\(davor + 1)–\(davor + jetzt)" : "\(min(davor + 1, max(gesamt, 1)))" }
}

/// Anlass einer Szene (Gliederung im Startpaket): 01 Essen & Trinken, 02 Unterwegs, 03 Zu Hause …
enum Anlass {
    static let reihenfolge = ["essen", "unterwegs", "zuhause", "gesundheit", "gespraech", "andere"]

    /// Anlass einer Szene aus dem Startpaket.
    static func vonStartszene(_ id: String) -> String {
        switch id {
        case "cafe", "restaurant", "supermarkt", "markt", "gedeckt": return "essen"
        case "bahnhof", "strasse", "hotel", "berge", "bauernhof", "strand", "hafen": return "unterwegs"
        case "kueche", "kleidung", "wohnzimmer", "schreibtisch": return "zuhause"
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

/// Wörterliste: alphabetisch nach der Grundform, ohne Artikel und Akzente.
enum Register {
    static func sortiert(_ words: [WordCard]) -> [WordCard] {
        words.sorted {
            let a = Eingabe.normal($0.lemma), b = Eingabe.normal($1.lemma)
            return a == b ? $0.display < $1.display : a < b
        }
    }

    /// Eigene Wörter und alles, was schon geübt wurde (jedes Wort einmal). Ungeübtes aus dem Startpaket ist Vorrat.
    static func meine(_ words: [WordCard]) -> [WordCard] {
        RundenPlan.einmalig(words.filter { $0.starterID == nil || !$0.isNew })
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
        let vokal = klein.first.map { "aeiouœæ".contains($0) } ?? false
        switch sprache {
        case "de":
            return lemma.first?.isUppercase ?? false
        case "fr":
            // le onze, le oui: kein Apostroph trotz Selbstlaut. l'yeuse, l'Yonne: Apostroph trotz y.
            if vokal && (artikel == "le" || artikel == "la") { return ["onze", "onzieme", "oui", "ouistiti"].contains(klein) }
            if artikel == "l'" && !vokal && !klein.hasPrefix("h") && !["yeuse", "yonne"].contains(klein) { return false }
            return true
        case "it":
            // Wie ein Mitlaut gesprochen (lo iogurt) oder mit weichem ch (lo chef). Vor pn und y sagt man il und lo.
            let iVorVokal = klein.hasPrefix("i") && klein.dropFirst().first.map { "aeou".contains($0) } == true
            if artikel == "lo" && (iVorVokal || ["chef", "chal", "champ", "pn"].contains(where: { klein.hasPrefix($0) })) { return true }
            if artikel == "il" && klein.hasPrefix("y") { return true }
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
