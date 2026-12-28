import Foundation

/// Startpaket ohne Kamera (SOLL Abschnitt 3.4): Szenen mit je 8 Wörtern (12 aus dem Alltag, 8 mit echten Fotos), mitgeliefert in `Resources/Startpaket.json`.
/// Jedes Wort steht in mehreren Sprachen mit gleichbedeutendem Satz; so passt dieselbe Liste zu jeder Lern- und App-Sprache.
struct Startpaket: Decodable {
    let languages: [String]
    let scenes: [StarterScene]

    struct StarterScene: Decodable {
        let id: String
        let symbol: String
        /// Schwierigkeit 1 bis 3: Alltag, mehr Alltag, besondere Orte. Fehlt die Angabe, gilt 1.
        let stufe: Int?
        let words: [StarterWord]
    }

    struct StarterWord: Decodable {
        let id: String
        /// Erst ab dieser Fassung des Pakets dabei; fehlt bei den 72 Wörtern der ersten Fassung (`WortSpeicher.ensureStarterPack`).
        let ab: Int?
        /// Sprache → [Artikel, Grundform, Mehrzahl mit Artikel, Beispielsatz, bei Bedarf Geschlecht „m“/„f“].
        let f: [String: [String]]
    }

    private static let mitgeliefert: Startpaket? = lesen(bundle: .main)

    /// Die mitgelieferte Datei wird nur einmal gelesen.
    static func laden(bundle: Bundle = .main) -> Startpaket? {
        bundle === Bundle.main ? mitgeliefert : lesen(bundle: bundle)
    }

    private static func lesen(bundle: Bundle) -> Startpaket? {
        guard let url = bundle.url(forResource: "Startpaket", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Startpaket.self, from: data)
    }

    /// Gibt es ein Startpaket für diese Lernsprache?
    func hat(_ language: String) -> Bool { languages.contains(language) }

    /// Stufe, mit der ein Niveau aus dem Fragebogen beginnt.
    static func stufe(niveau: String) -> Int {
        switch niveau {
        case "basics": return 2
        case "good": return 3
        default: return 1
        }
    }

    /// Kennungen der Szenen in der Reihenfolge, in der sie zu diesem Niveau passen: erst die eigene Stufe, dann die schwereren, zuletzt die leichteren.
    func reihenfolge(niveau: String) -> [String] {
        let start = Self.stufe(niveau: niveau)
        let stufen = Array(start...3) + Array((1..<start).reversed())
        return stufen.flatMap { stufe in scenes.filter { ($0.stufe ?? 1) == stufe }.map(\.id) }
    }

    /// Szenen für eine Lernsprache; Übersetzungen in der Erklärsprache (sonst Englisch).
    func szenen(lernsprache: String, muttersprache: String, now: Date) -> [SceneEntry] {
        guard hat(lernsprache) else { return [] }
        return scenes.map { scene in
            let words: [WordCard] = scene.words.compactMap { word in
                guard let ziel = word.f[lernsprache], ziel.count >= 4 else { return nil }
                let mutter = word.f[muttersprache] ?? word.f["en"] ?? ziel
                guard mutter.count >= 4 else { return nil }
                return WordCard(language: lernsprache, lemma: ziel[1], article: ziel[0], plural: ziel[2], example: ziel[3],
                                exampleTranslation: mutter[3], translation: WordCard.join(mutter[0], mutter[1]),
                                confidence: "high", needsReview: false, due: now, starterID: word.id,
                                gender: ziel.count > 4 ? ziel[4] : nil)
            }
            return SceneEntry(title: "", language: lernsprache, date: now, starterID: scene.id, symbol: scene.symbol, words: words)
        }
    }
}
