import UIKit
import PhotoCore

/// Mitgelieferte Beispielszenen (`Resources/DemoSzenen.json`, Fotos in `Resources/DemoPhotos`, Lizenzen in `BILDNACHWEISE.md`).
/// Einstieg, Plan und Bezahlseite zeigen daran, wie die App aussieht; `-seedDemo YES` füllt damit die Bildschirmfotos.
struct BeispielSzenen: Decodable {
    let szenen: [Szene]
    /// Nur für Bildschirmfotos: Lernstand einzelner Wörter des Startpakets, damit die Runde auch dessen Fotos zeigt.
    let start: [Startstand]

    struct Startstand: Decodable {
        let id: String
        let stufe: Int
        let tage: Int
    }

    struct Szene: Decodable {
        let id: String
        /// Dateiname des Fotos ohne Endung.
        let foto: String
        /// Name je Sprache.
        let titel: [String: String]
        let woerter: [Wort]
        /// Stellen im Foto ohne Schild (Kopf, Anhänger und Hals des Hundes, das Gericht), die wichtigste zuerst.
        let frei: [[Double]]?

        var freieStellen: [CGRect] { SceneEntry.flaechen(frei) }
    }

    struct Wort: Decodable {
        let id: String
        let x: Double
        let y: Double
        let w: Double
        let h: Double
        /// Nur für Bildschirmfotos: erreichte Stufe und Tage bis zum nächsten Termin.
        let stufe: Int
        let tage: Int
        /// Sprache → [Artikel, Grundform, Mehrzahl mit Artikel, Beispielsatz, bei Bedarf Geschlecht].
        let f: [String: [String]]

        func karte(lernsprache: String, muttersprache: String, now: Date) -> WordCard? {
            guard let ziel = f[lernsprache], ziel.count >= 4, let mutter = f[muttersprache] ?? f["en"], mutter.count >= 4 else { return nil }
            return WordCard(language: lernsprache, lemma: ziel[1], article: ziel[0], plural: ziel[2], example: ziel[3],
                            exampleTranslation: mutter[3], translation: WordCard.join(mutter[0], mutter[1]),
                            confidence: "high", needsReview: false, due: now, px: x, py: y, pw: w, ph: h,
                            gender: ziel.count > 4 ? ziel[4] : nil)
        }
    }

    static var alle: [Szene] { paket?.szenen ?? [] }

    static var startstand: [Startstand] { paket?.start ?? [] }

    private static let paket: BeispielSzenen? = {
        guard let url = Bundle.main.url(forResource: "DemoSzenen", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(BeispielSzenen.self, from: data)
    }()

    static func szene(_ id: String) -> Szene? { alle.first { $0.id == id } }

    static func foto(_ szene: Szene) -> UIImage? { UIImage(named: szene.foto + ".jpg") }

    /// Lernsprache für Beispiele: vor der Wahl nie die eigene Sprache.
    static func sprache(_ gewuenscht: String? = nil) -> String {
        let lern = gewuenscht ?? Lernsprache.code
        guard gewuenscht == nil, lern == AppSprache.code else { return lern }
        return lern == "it" ? "es" : "it"
    }
}

/// Beispieldaten nur für automatische Bildschirmfotos (`-seedDemo YES`): sechs eigene Fotos mit 31 Wörtern in der Lernsprache,
/// ihr Lernstand und eine Serie mit einem freien Tag, dazu drei Wörter aus dem Supermarkt des Startpakets. Acht Wörter fehlen heute
/// (Hund 3, Garten 2, Supermarkt 3), 16 sitzen. Negative `tage` ordnen die Runde: Früher Fälliges kommt zuerst, so wechselt das Foto.
enum DemoDaten {
    /// Das Beispiel-Ergebnis zeigt ein italienisches Frühstück, egal welche Sprache gerade gelernt wird.
    static let sprache = "it"

    /// Beispiel-Ergebnis in der Erklärsprache (`DemoFang-en.json` …), sonst das deutsche `DemoFang.json`.
    static var ergebnisURL: URL? {
        Bundle.main.url(forResource: "DemoFang-\(Erklaersprache.code(fuer: sprache))", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoFang", withExtension: "json")
    }

    /// Beispiel statt einer echten Auswertung: nur in der Entwicklerfassung und nur auf Verlangen (`-shotScan YES`, Bildschirmfotos).
    /// Sonst immer `nil`: Zu einem eigenen Foto darf nie ein fremdes Ergebnis erscheinen.
    static func beispiel(defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        guard defaults.bool(forKey: "shotScan") else { return nil }
        return ergebnisURL.flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    static let minuten = 5

    private static func gelernt(_ word: WordCard, stufe: Int, tage: Int, now: Date, calendar: Calendar) -> WordCard {
        var word = word
        word.box = stufe
        word.correct = stufe
        word.lastSeen = calendar.date(byAdding: .day, value: min(-2, tage - 1), to: now)
        word.due = Wiederholung.tage(tage, ab: now, calendar: calendar)
        word.dueDay = Kalendertag.text(word.due, calendar: calendar)
        return word
    }

    /// Setzt den Beispielstand. Vorhandene eigene Szenen werden ersetzt, damit zwei Bildschirmfotos nacheinander
    /// (andere Sprache, eben beendete Runde) immer denselben Tag zeigen.
    static func seed(_ store: WortSpeicher, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar, defaults: UserDefaults = .standard) {
        let language = Lernsprache.code
        for szene in store.scenes where !szene.isStarter { store.deleteScene(szene.id) }
        store.vergissStartpaketStand()
        let szenen = BeispielSzenen.alle
        for (index, szene) in szenen.enumerated() {
            let woerter = szene.woerter.compactMap { wort -> WordCard? in
                guard let neu = wort.karte(lernsprache: language, muttersprache: Erklaersprache.code(fuer: language), now: now) else { return nil }
                var karte = gelernt(neu, stufe: wort.stufe, tage: wort.tage, now: now, calendar: calendar)
                karte.confirmed = true
                return karte
            }
            let tag = calendar.date(byAdding: .day, value: -index * 3 - 1, to: now) ?? now
            store.addScene(title: szene.titel[AppSprache.code] ?? szene.titel["en"] ?? "", language: language, words: woerter,
                           image: BeispielSzenen.foto(szene), frei: szene.frei, now: tag)
        }
        for eintrag in BeispielSzenen.startstand {
            guard let word = store.words(language: language).first(where: { $0.starterID == eintrag.id }) else { continue }
            store.update(gelernt(word, stufe: eintrag.stufe, tage: eintrag.tage, now: now, calendar: calendar))
        }
        // Serie: die sechs Tage vor heute, heute ist noch offen. Die Felder unter „Ich“ zeigen genau diese Tage.
        store.seedRounds([1, 2, 3, 4, 5, 6].compactMap { calendar.date(byAdding: .day, value: -$0, to: now) })
        defaults.set(minuten, forKey: AppRecipe.minutesKey)
        defaults.set("Bologna", forKey: Reise.ortKey)
        let abreise = calendar.date(byAdding: .day, value: 13, to: now) ?? now
        defaults.set(Reise.speicherwert(abreise, calendar: calendar), forKey: Reise.datumKey)
    }

    /// Beispielstand nach der Runde von heute (`-shotHeute fertig`): alle Wörter gewusst, das Tagesziel ist erreicht.
    static func uebeHeute(_ store: WortSpeicher, now: Date = CoreClock.now) {
        let language = Lernsprache.code
        let runde: [UUID] = store.stand(language: language, minuten: minuten, now: now).runde.map(\.id)
        for id in runde { store.answer(id, correct: true, now: now) }
        store.finishRound(language: language, now: now)
    }
}
