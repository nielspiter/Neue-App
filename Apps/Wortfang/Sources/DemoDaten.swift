import UIKit
import PhotoCore

/// Beispieldaten nur für automatische Bildschirmfotos (`-seedDemo YES`): eine eigene Szene aus dem Demo-Ergebnis,
/// verteilter Lernstand auf der Merktreppe und eine Serie mit einem freien Tag.
enum DemoDaten {
    /// Das Beispiel-Ergebnis zeigt eine italienische Küche, egal welche Sprache gerade gelernt wird.
    static let sprache = "it"

    /// Beispiel-Ergebnis in der Erklärsprache (`DemoFang-en.json` …), sonst das deutsche `DemoFang.json`.
    static var ergebnisURL: URL? {
        Bundle.main.url(forResource: "DemoFang-\(Erklaersprache.code(fuer: sprache))", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoFang", withExtension: "json")
    }

    static func seed(_ store: WortSpeicher, now: Date = CoreClock.now, calendar: Calendar = .current) {
        let language = Lernsprache.code
        let eigene = store.sceneList(language: language).filter { !$0.isStarter }
        let schonGesetzt = !eigene.isEmpty
        // Das Demo-Foto-Ergebnis ist italienisch: nur bei Italienisch als Lernsprache einsetzen (sonst falsche Wörter im Bild).
        // Die Szene steht in der Erklärsprache; wechselt sie zwischen zwei Bildschirmfotos, wird sie neu angelegt.
        if language == sprache, let url = ergebnisURL,
           let data = try? Data(contentsOf: url),
           let demo = try? JSONDecoder().decode(CaptureResult.self, from: data),
           !eigene.contains(where: { $0.title == demo.sceneTitle }) {
            eigene.forEach { store.deleteScene($0.id) }
            let cards = demo.items.map { $0.card(language: language, now: now) }
            // Das gezeichnete Küchenfoto (Resources/DemoPhotos) gehört zur Szene, damit „Heute“ und „Szenen“ ein Bild zeigen.
            let foto = Bundle.main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
            store.addScene(title: demo.sceneTitle, language: language, words: cards, image: foto,
                           now: calendar.date(byAdding: .day, value: -1, to: now) ?? now)
        }
        guard !schonGesetzt else { return }
        // Lernstand: Wörter über die Stufen verteilt, ein Teil heute fällig, ein Teil noch neu.
        for (index, word) in store.words(language: language).enumerated() where word.starterID != nil {
            guard index % 6 != 0 else { continue }
            var changed = word
            changed.box = index % 6
            changed.lastSeen = calendar.date(byAdding: .day, value: -2, to: now)
            let tage = index % 4 == 0 ? 0 : Wiederholung.abstaende[changed.box - 1]
            changed.due = Wiederholung.tage(tage, ab: now, calendar: calendar)
            changed.dueDay = Kalendertag.text(changed.due, calendar: calendar)
            changed.correct = changed.box
            store.update(changed)
        }
        // Zwei Wörter der Küche sitzen schon (ihre Schilder sind umgeklappt).
        if let kueche = store.sceneList(language: language).first(where: { !$0.isStarter }) {
            for word in kueche.words.filter(\.wiederholbar).prefix(2) {
                var changed = word
                changed.box = 3
                changed.lastSeen = calendar.date(byAdding: .day, value: -2, to: now)
                changed.due = Wiederholung.tage(5, ab: now, calendar: calendar)
                changed.dueDay = Kalendertag.text(changed.due, calendar: calendar)
                store.update(changed)
            }
        }
        // Serie: die letzten sieben Tage, einer davon frei (zählt nicht, reißt aber nicht).
        let days = [1, 2, 4, 5, 6, 7].compactMap { calendar.date(byAdding: .day, value: -$0, to: now) }
        store.seedRounds(days)
    }
}
