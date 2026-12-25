import UIKit
import PhotoCore

/// Mitgelieferte Beispielszenen (`Resources/DemoSzenen.json`, Fotos in `Resources/DemoPhotos`, Lizenzen in `BILDNACHWEISE.md`).
/// Einstieg, Plan und Bezahlseite zeigen daran, wie die App aussieht; `-seedDemo YES` füllt damit die Bildschirmfotos.
struct BeispielSzenen: Decodable {
    let szenen: [Szene]

    struct Szene: Decodable {
        let id: String
        /// Dateiname des Fotos ohne Endung.
        let foto: String
        /// Name je Sprache.
        let titel: [String: String]
        let woerter: [Wort]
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

    static let alle: [Szene] = {
        guard let url = Bundle.main.url(forResource: "DemoSzenen", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let paket = try? JSONDecoder().decode(BeispielSzenen.self, from: data) else { return [] }
        return paket.szenen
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
/// ihr Lernstand und eine Serie mit einem freien Tag. Acht Wörter fehlen heute, 16 sitzen.
enum DemoDaten {
    /// Das Beispiel-Ergebnis zeigt ein italienisches Frühstück, egal welche Sprache gerade gelernt wird.
    static let sprache = "it"

    /// Beispiel-Ergebnis in der Erklärsprache (`DemoFang-en.json` …), sonst das deutsche `DemoFang.json`.
    static var ergebnisURL: URL? {
        Bundle.main.url(forResource: "DemoFang-\(Erklaersprache.code(fuer: sprache))", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoFang", withExtension: "json")
    }

    static let minuten = 5

    /// Setzt den Beispielstand. Vorhandene eigene Szenen werden ersetzt, damit zwei Bildschirmfotos nacheinander
    /// (andere Sprache, eben beendete Runde) immer denselben Tag zeigen.
    static func seed(_ store: WortSpeicher, now: Date = CoreClock.now, calendar: Calendar = .current, defaults: UserDefaults = .standard) {
        let language = Lernsprache.code
        for szene in store.scenes where !szene.isStarter { store.deleteScene(szene.id) }
        store.vergissStartpaketStand()
        let szenen = BeispielSzenen.alle
        for (index, szene) in szenen.enumerated() {
            let woerter = szene.woerter.compactMap { wort -> WordCard? in
                guard var karte = wort.karte(lernsprache: language, muttersprache: Erklaersprache.code(fuer: language), now: now) else { return nil }
                karte.box = wort.stufe
                karte.correct = wort.stufe
                karte.lastSeen = calendar.date(byAdding: .day, value: -2, to: now)
                karte.due = Wiederholung.tage(wort.tage, ab: now, calendar: calendar)
                karte.dueDay = Kalendertag.text(karte.due, calendar: calendar)
                karte.confirmed = true
                return karte
            }
            let tag = calendar.date(byAdding: .day, value: -index * 3 - 1, to: now) ?? now
            store.addScene(title: szene.titel[AppSprache.code] ?? szene.titel["en"] ?? "", language: language, words: woerter,
                           image: BeispielSzenen.foto(szene), now: tag)
        }
        // Serie: die letzten sieben Tage, einer davon frei (zählt nicht, reißt aber nicht).
        store.seedRounds([1, 2, 4, 5, 6, 7].compactMap { calendar.date(byAdding: .day, value: -$0, to: now) })
        defaults.set(minuten, forKey: AppRecipe.minutesKey)
        defaults.set("Bologna", forKey: Reise.ortKey)
        let abreise = calendar.date(byAdding: .day, value: 13, to: now) ?? now
        defaults.set(Reise.speicherwert(abreise, calendar: calendar), forKey: Reise.datumKey)
    }
}
