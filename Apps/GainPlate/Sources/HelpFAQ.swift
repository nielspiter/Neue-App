import Foundation

/// GP-0048 (D218, Inventar Nr. 44): Häufige Fragen zum Aufklappen unter den Themen-Knöpfen der Hilfe.
/// Die Antwort ist immer der vorhandene Hilfe-Artikel (`HelpCenter.Article.body`), nichts Neues; nur die Frage ist ein
/// kurzer neuer Text. Jede Antwort nennt den Schlüssel ihres Artikels (`bodyKey`), damit ein Test Länge und Herkunft prüft.
enum HelpFAQ {
    struct Item: Identifiable {
        let article: HelpCenter.Article
        /// Schlüssel der Frage (`gp48.faq.<id>.q`).
        let questionKey: String
        /// Grundschlüssel des Artikel-Textes; in Stufe 2 gilt, wo es sie gibt, die `s2.`-Fassung (`Stage2Wording`).
        let bodyKey: String

        var id: String { article.rawValue }
        var question: String { T(questionKey) }
        /// Genau der Text des Artikels.
        var answer: String { article.body }
    }

    /// Feste Reihenfolge; nur Artikel mit höchstens 4 Sätzen in DE und EN (Längenregel GP-0011).
    static let all: [Item] = [
        Item(article: .logging, questionKey: "gp48.faq.logging.q", bodyKey: "ns.help3.logging.body"),
        Item(article: .diary, questionKey: "gp48.faq.diary.q", bodyKey: "ns.help3.diary.body"),
        Item(article: .reminders, questionKey: "gp48.faq.reminders.q", bodyKey: "p8.help.reminders.body"),
        Item(article: .shortcuts, questionKey: "gp48.faq.shortcuts.q", bodyKey: "help3.shortcuts.body")
    ]

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.current(defaults:)`, nicht aus dem rohen Schalter.
    static func isVisible(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults) == .stage2
    }

    /// Die Fragen, die gezeigt werden (ein vom Schutz ausgeblendeter Artikel bleibt auch hier weg).
    static func items(plan: GainPlan?, defaults: UserDefaults = .standard) -> [Item] {
        guard isVisible(defaults: defaults) else { return [] }
        return all.filter { P8Help.isVisible($0.article, plan: plan) }
    }
}
