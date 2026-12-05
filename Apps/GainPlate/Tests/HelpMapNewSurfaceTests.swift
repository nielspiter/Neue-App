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

    /// D163: „Profil“ und „Ziel ändern“ finden auf der neuen Oberfläche den Karten-Artikel.
    func testSearchFindsMapForProfileAndChangeGoal() {
        let profile: [String] = HelpCenter.search(T("np13.title")).map(\.rawValue)
        XCTAssertTrue(profile.contains("map"))
        let hits: [String] = (HelpCenter.search("Ziel ändern") + HelpCenter.search("change goal")).map(\.rawValue)
        XCTAssertTrue(hits.contains("map"))
    }

    /// D167, D171: Artikel Daten und Abo sowie die Hinweise-Zeile nennen auf der neuen Oberfläche weder Tagebuch noch „App und Daten“.
    func testDataSubscriptionAndTipsAvoidOldAreas() {
        let diary: String = T("tab.diary")
        for article in [HelpCenter.Article.data, .subscription, .diary, .logging] {
            let text: String = article.title + " " + article.body + " " + article.whereToFind
            XCTAssertFalse(text.contains("ns.help3"), article.rawValue)
            XCTAssertFalse(text.contains(diary), article.rawValue)
            XCTAssertFalse(text.contains("App und Daten") || text.contains("App and data"), article.rawValue)
        }
        XCTAssertFalse(T("ns.help3.tips.footer").hasPrefix("ns."))
        XCTAssertFalse(T("ns.help3.tips.footer").contains(diary))
        XCTAssertTrue(HelpCenter.Article.data.whereToFind.contains(T("np13.row.data")))
    }
}
