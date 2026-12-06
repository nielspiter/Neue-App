import XCTest
@testable import GainPlate

/// D169: Hilfe der neuen Oberfläche nennt keine Bereiche, die es dort nicht gibt (D160, D165).
final class HelpMapNewSurfaceTests: XCTestCase {
    private var saved: Any?

    override func setUp() {
        super.setUp()
        saved = UserDefaults.standard.object(forKey: NewSurface.defaultsKey)
        UserDefaults.standard.set(true, forKey: NewSurface.defaultsKey)
    }

    override func tearDown() {
        if let saved { UserDefaults.standard.set(saved, forKey: NewSurface.defaultsKey) }
        else { UserDefaults.standard.removeObject(forKey: NewSurface.defaultsKey) }
        super.tearDown()
    }

    func testWhereLinesAvoidDiaryTab() {
        XCTAssertTrue(NewSurface.isOn)
        let diary: String = T("tab.diary")
        for article in [HelpCenter.Article.map, .range, .logging, .diary, .weekly, .expenditure] {
            let line: String = article.whereToFind
            XCTAssertFalse(line.isEmpty, article.rawValue)
            XCTAssertFalse(line.contains(diary), "\(article.rawValue): \(line)")
            XCTAssertFalse(line.hasPrefix("ns."), "Text fehlt: \(article.rawValue)")
        }
    }

    func testMapNamesProfile() {
        XCTAssertTrue(HelpCenter.Article.map.whereToFind.contains(T("ns.tab.profile")))
        XCTAssertFalse(T("ns.help3.map.progress").hasPrefix("ns."))
        XCTAssertFalse(T("ns.help3.map.profile").hasPrefix("ns."))
    }

    // D163: Suche nach „Profil“ und „Ziel ändern“ findet die Karte auf der neuen Oberfläche.
    func testSearchFindsMapForProfileAndGoal() {
        XCTAssertTrue(HelpCenter.search(T("ns.tab.profile")).contains(.map))
        XCTAssertTrue(HelpCenter.search(T("ns.help3.search.goal")).contains(.map))
    }

    // D176: Auch auf der neuen Oberfläche findet jeder Themen-Knopf Artikel.
    func testTopicsFindArticlesOnNewSurface() {
        for topic in HelpTopics.all {
            XCTAssertFalse(HelpCenter.search(topic.word, plan: nil).isEmpty, topic.word)
        }
    }

    // D179: Die P8-Artikel nennen auf der neuen Oberfläche keine Wege der alten (Plan ›, Tagebuch, App und Daten).
    // Sprachunabhängig: Wörter kommen aus den Texten der alten Oberfläche (Deutsch oder Englisch).
    func testP8ArticlesAvoidOldWays() {
        XCTAssertTrue(NewSurface.isOn)
        let diary: String = T("tab.diary").lowercased()
        let oldWays: [String] = ["Plan ›", "App und Daten", "App and data"]
        for article in P8Help.articles {
            let line: String = article.whereToFind
            XCTAssertFalse(line.isEmpty, article.rawValue)
            XCTAssertFalse(line.hasPrefix("ns."), "Text fehlt: \(article.rawValue)")
            XCTAssertFalse(line.lowercased().contains(diary), "\(article.rawValue): \(line)")
            let oldLine: String = T("p8.help.\(article.rawValue).where")
            if oldWays.contains(where: { oldLine.contains($0) }) {
                XCTAssertNotEqual(line, oldLine, "alte Fassung auf neuer Oberfläche: \(article.rawValue)")
            }
            for word in oldWays {
                XCTAssertFalse(line.contains(word), "\(article.rawValue): \(line)")
                XCTAssertFalse(article.body.contains(word), "\(article.rawValue) Text: \(word)")
            }
        }
        XCTAssertNotEqual(HelpCenter.Article.missedDays.body, T("p8.help.missedDays.body") + " " + T("ns.help.missedDays.extra"))
    }

    // D180: Abkürzungen nennen die echten drei Schnellaktionen; Grundlagen verweisen auf Profil statt Plan.
    func testShortcutsAndBasicsOnNewSurface() {
        let body: String = HelpCenter.Article.shortcuts.body.lowercased()
        for key in ["qa.scan", "qa.log", "qa.weight"] {
            XCTAssertTrue(body.contains(T(key).lowercased()), key)
        }
        XCTAssertFalse(HelpCenter.Article.shortcuts.whereToFind.contains("Plan ›"))
        let calm: String = BasicsLesson.calm.body(plan: nil)
        XCTAssertFalse(calm.hasPrefix("ns."))
        XCTAssertNotEqual(calm, T("p8.basics.calm.body"))
        XCTAssertTrue(calm.contains(T("np13.row.help")))
    }
}
