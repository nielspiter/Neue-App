import Foundation

/// Startpaket ohne Kamera (SOLL Abschnitt 3.4): 12 Alltagsszenen mit je 6 Wörtern, mitgeliefert in `Resources/Startpaket.json`.
/// Jedes Wort steht in mehreren Sprachen mit gleichbedeutendem Satz; so passt dieselbe Liste zu jeder Lern- und App-Sprache.
struct Startpaket: Decodable {
    let languages: [String]
    let scenes: [StarterScene]

    struct StarterScene: Decodable {
        let id: String
        let symbol: String
        let words: [StarterWord]
    }

    struct StarterWord: Decodable {
        let id: String
        /// Sprache → [Artikel, Grundform, Mehrzahl mit Artikel, Beispielsatz, bei Bedarf Geschlecht „m“/„f“].
        let f: [String: [String]]
    }

    static func laden(bundle: Bundle = .main) -> Startpaket? {
        guard let url = bundle.url(forResource: "Startpaket", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Startpaket.self, from: data)
    }

    /// Gibt es ein Startpaket für diese Lernsprache?
    func hat(_ language: String) -> Bool { languages.contains(language) }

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
