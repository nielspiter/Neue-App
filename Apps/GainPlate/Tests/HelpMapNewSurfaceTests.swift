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

    // MARK: GP-0058 (D228): Wo-Zeilen und Hilfe-Texte der Stufe 2

    /// Stufe 2 für die Dauer des Tests einschalten (nur Schreiben des Schalters; gelesen wird über `Stage2Wording`/`SurfaceStyle`).
    private func withStage2(_ on: Bool = true, _ body: () throws -> Void) rethrows {
        let old = UserDefaults.standard.object(forKey: SurfaceStyle.stage2DefaultsKey)
        UserDefaults.standard.set(on, forKey: SurfaceStyle.stage2DefaultsKey)
        defer {
            if let old { UserDefaults.standard.set(old, forKey: SurfaceStyle.stage2DefaultsKey) }
            else { UserDefaults.standard.removeObject(forKey: SurfaceStyle.stage2DefaultsKey) }
        }
        try body()
    }

    private func s2(_ choice: NewEntryChoice) -> String { T(Stage2Wording.key(choice.titleKey, on: true)) }

    /// Jeder Weg „Profil › Gruppe › Zeile“ stimmt mit `NewProfileRows` überein: die Gruppe gibt es, die Zeile liegt in ihr.
    private func assertProfilePaths(in text: String, _ label: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let profile = NSRegularExpression.escapedPattern(for: T("ns.tab.profile"))
        let regex = try NSRegularExpression(pattern: profile + " › ([^›;,„“”]+?) › ([^›;,„“”]+?)(?=[;,„“”]|$)")
        let range = NSRange(text.startIndex..., in: text)
        for match in regex.matches(in: text, range: range) {
            let g = String(text[Range(match.range(at: 1), in: text)!]).trimmingCharacters(in: .whitespaces)
            let r = String(text[Range(match.range(at: 2), in: text)!]).trimmingCharacters(in: .whitespaces)
            let group = try XCTUnwrap(NewProfileRows.Group.allCases.first { T($0.titleKey) == g },
                                      "\(label): Gruppe „\(g)“ gibt es nicht: \(text)", file: file, line: line)
            let row = try XCTUnwrap(NewProfileRows.Row.allCases.first { T($0.titleKey) == r },
                                    "\(label): Zeile „\(r)“ gibt es nicht: \(text)", file: file, line: line)
            XCTAssertEqual(NewProfileRows.group(of: row), group, "\(label): „\(r)“ liegt nicht in „\(g)“: \(text)", file: file, line: line)
        }
    }

    func testStage2WhereLinesFollowProfileGroups() throws {
        try withStage2 {
            XCTAssertTrue(NewSurface.isOn)
            XCTAssertTrue(SurfaceStyle.current(defaults: .standard) == .stage2)
            var checked = 0
            for article in HelpCenter.Article.allCases {
                let line: String = article.whereToFind
                XCTAssertFalse(line.isEmpty, article.rawValue)
                for prefix in ["ns.", "s2.", "p8.", "help3."] { XCTAssertFalse(line.hasPrefix(prefix), "Text fehlt: \(article.rawValue)") }
                for old in ["Plan ›", "App und Daten", "App and data"] {
                    XCTAssertFalse(line.contains(old), "\(article.rawValue): \(line)")
                }
                XCTAssertFalse(line.lowercased().contains("plus"), "\(article.rawValue): \(line)")
                try assertProfilePaths(in: line, article.rawValue)
                if line.contains(T("ns.tab.profile") + " ›") { checked += 1 }
            }
            XCTAssertGreaterThanOrEqual(checked, 10, "Profil-Wege der Wo-Zeilen")
            // Die Bodies der vier häufigen Fragen nennen ebenfalls nur echte Wege.
            for item in HelpFAQ.all { try assertProfilePaths(in: item.answer, item.id) }
        }
    }

    func testStage2WhereLinesNameRealButtons() {
        withStage2 {
            let photo: String = T("scan.short")
            let sheet: String = T("np45.sheet.title")
            // Der Mittelknopf der Leiste heißt „Foto“ und öffnet das Blatt „Eintragen“; ein „Plus-Knopf“ gibt es dort nicht.
            XCTAssertEqual(HelpCenter.Article.map.whereToFind, T("ns.help3.map.where"))
            for part in [T("tab.today"), photo, T("tab.progress"), T("ns.tab.profile")] {
                XCTAssertTrue(HelpCenter.Article.map.whereToFind.contains(part), part)
            }
            let logging: String = HelpCenter.Article.logging.whereToFind
            for part in [photo, sheet, s2(.photo), s2(.barcode), s2(.search), s2(.saved)] {
                XCTAssertTrue(logging.contains(part), "\(part): \(logging)")
            }
            XCTAssertTrue(HelpCenter.Article.barcode.whereToFind.contains(photo))
            XCTAssertTrue(HelpCenter.Article.barcode.whereToFind.contains(s2(.barcode)))
            XCTAssertTrue(HelpCenter.Article.training.whereToFind.contains(s2(.training)))
            let own: String = HelpCenter.Article.ownFoods.whereToFind
            XCTAssertTrue(own.contains(s2(.saved)) && own.contains(T("s2.ns.search.tab.saved")), own)
            XCTAssertTrue(HelpCenter.Article.weighing.whereToFind.contains(T("weight.add")))
            XCTAssertTrue(HelpCenter.Article.expenditure.whereToFind.contains(T("ns.energy.title")))
            XCTAssertTrue(HelpCenter.Article.energy.whereToFind.contains(T("ns.energy.title")))
            XCTAssertTrue(HelpCenter.Article.weekly.whereToFind.contains(T("tab.progress")))
            // Profil-Gruppe „Hilfe“ steht im Schutzfall vorn (`NewProfileRows.groupOrder`/`grouped`).
            XCTAssertTrue(HelpCenter.Article.protection.whereToFind.contains(T(NewProfileRows.Group.help.titleKey)))
        }
    }

    func testStage2FAQAnswersUseKeepWordsAndVerbs() {
        withStage2 {
            XCTAssertEqual(HelpFAQ.all.count, 4)
            let banned: [String] = ["favorit", "favorite", "gespeichert", "saved", "speichern", "plus-knopf", "plus button", "plan ›"]
            for item in HelpFAQ.all {
                let answer: String = item.answer
                XCTAssertFalse(answer.hasPrefix("ns.") || answer.hasPrefix("s2.") || answer.hasPrefix("p8."), item.id)
                XCTAssertLessThanOrEqual(Z2CoverageHelpLengthTests.sentenceCount(answer), 4, "\(item.id): \(answer)")
                for word in banned { XCTAssertFalse(answer.lowercased().contains(word), "\(item.id) enthält „\(word)“: \(answer)") }
            }
            let diary: String = HelpCenter.Article.diary.body
            for part in [T("s2.ns.detail.save"), T("meal.again"), T("common.delete"), T("ns.saved.undo")] {
                XCTAssertTrue(diary.contains(part), "\(part): \(diary)")
            }
            let logging: String = HelpCenter.Article.logging.body
            for part in [T("scan.short"), T("np45.sheet.title"), s2(.photo), s2(.barcode), s2(.search), s2(.saved), s2(.training), s2(.weight)] {
                XCTAssertTrue(logging.contains(part), "\(part): \(logging)")
            }
            // Auch der Artikel zu eigenen Lebensmitteln sagt „Gemerktes“ statt „Favoriten“.
            let own: String = HelpCenter.Article.ownFoods.title + " " + HelpCenter.Article.ownFoods.body
            for word in ["favorit", "favorite", "bibliothek", "library"] { XCTAssertFalse(own.lowercased().contains(word), own) }
        }
    }

    func testStage1AndStage2TextsStayApart() {
        // Stufe 1 der neuen Oberfläche: unverändert die `ns.`-Schlüssel.
        let pairs: [(HelpCenter.Article, String)] = [
            (.weekly, "ns.help3.weekly.where"), (.data, "ns.help3.data.where"), (.subscription, "ns.help3.subscription.where"),
            (.diary, "ns.help3.diary.where"), (.protection, "ns.help3.protection.where"), (.health, "ns.help.health.where"),
            (.reminders, "ns.help.reminders.where"), (.backup, "ns.help.backup.where"), (.protein, "ns.help.protein.where")
        ]
        withStage2(false) {
            for (article, key) in pairs { XCTAssertEqual(article.whereToFind, T(key), article.rawValue) }
            XCTAssertEqual(HelpCenter.Article.shortcuts.body, T("help3.shortcuts.body"))
            XCTAssertEqual(HelpCenter.Article.reminders.body, T("p8.help.reminders.body"))
        }
        withStage2 {
            for (article, key) in pairs { XCTAssertEqual(article.whereToFind, T("s2." + key), article.rawValue) }
            XCTAssertEqual(HelpCenter.Article.shortcuts.body, T("s2.help3.shortcuts.body"))
        }
    }
}
