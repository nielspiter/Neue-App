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

    // D179: Die P8-Artikel nennen auf der neuen Oberfläche keine Wege der alten (Plan ›, Tagebuch, App und Daten, Mein Ziel/Essen).
    func testP8ArticlesAvoidOldWays() {
        XCTAssertTrue(NewSurface.isOn)
        let old: [String] = ["Plan ›", T("tab.diary"), "App und Daten", "Mein Ziel", "Mein Essen",
                             "Plan › App", "App and data", "My goal", "My food"]
        for article in P8Help.articles {
            let line: String = article.whereToFind
            XCTAssertFalse(line.isEmpty, article.rawValue)
            XCTAssertFalse(line.hasPrefix("ns."), "Text fehlt: \(article.rawValue)")
            for word in old { XCTAssertFalse(line.contains(word), "\(article.rawValue): \(line)") }
            for word in old where word != T("tab.diary") {
                XCTAssertFalse(article.body.contains(word), "\(article.rawValue) Text: \(word)")
            }
        }
        XCTAssertFalse(HelpCenter.Article.missedDays.body.contains("im Tagebuch"))
    }

    // D180: Abkürzungen nennen die echten drei Schnellaktionen; Grundlagen verweisen auf Profil statt Plan.
    func testShortcutsAndBasicsOnNewSurface() {
        let body: String = HelpCenter.Article.shortcuts.body
        for key in ["qa.scan", "qa.log", "qa.weight"] {
            XCTAssertTrue(body.contains(T(key)), key)
        }
        XCTAssertFalse(HelpCenter.Article.shortcuts.whereToFind.contains("Plan ›"))
        let calm: String = BasicsLesson.calm.body(plan: nil)
        XCTAssertFalse(calm.hasPrefix("ns."))
        XCTAssertFalse(calm.contains("unter Plan"))
        XCTAssertTrue(calm.contains(T("np13.row.help")))
    }
}
