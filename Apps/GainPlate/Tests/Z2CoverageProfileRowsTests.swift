import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0012 (D185): Reihenfolge der Profil-Zeilen der neuen Oberfläche und Schutz-Fall „Hilfe oben“ passend zum
/// Hilfe-Text D172 (`ns.help3.protection.where` und `.body`). Sprachunabhängig: Namen kommen aus `T()`. Der Hilfe-Text
/// wird nicht Wort für Wort verglichen, nur die Zeilennamen und ihre Reihenfolge (Texte werden gerade gekürzt, GP-0011).
final class Z2CoverageProfileRowsTests: XCTestCase {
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

    private func title(_ row: NewProfileRows.Row) -> String { T(row.titleKey) }

    // MARK: Reihenfolge

    func testOrderIsExactlyTheDocumentedSequence() {
        XCTAssertEqual(NewProfileRows.order.map(\.rawValue),
                       ["angaben", "goals", "reminders", "health", "settings", "subscription", "data", "help", "legal", "deleteAll"])
        XCTAssertEqual(NewProfileRows.order.count, Set(NewProfileRows.order).count, "keine Zeile doppelt")
        XCTAssertEqual(NewProfileRows.order.count, NewProfileRows.Row.allCases.count)
    }

    func testDeleteAllIsLastAndLegalBeforeIt() {
        XCTAssertEqual(NewProfileRows.order.last, .deleteAll)
        XCTAssertEqual(NewProfileRows.order[NewProfileRows.order.count - 2], .legal)
    }

    func testRowTitlesAreNotEmptyAndNotMissing() {
        var seen: Set<String> = []
        for row in NewProfileRows.order {
            let name = title(row)
            XCTAssertFalse(name.isEmpty, row.rawValue)
            XCTAssertFalse(name.hasPrefix("np13."), "Text fehlt: \(row.rawValue)")
            XCTAssertTrue(seen.insert(name).inserted, "Zeilenname doppelt: \(name)")
        }
    }

    func testNormalCaseKeepsOrderInEveryGateWithoutProtection() {
        for gate in GateState.allCombinations where !gate.protection {
            let rows = NewProfileRows.rows(gate: gate)
            let expected = NewProfileRows.order.filter { rows.contains($0) }
            XCTAssertEqual(rows, expected, "Reihenfolge verändert: \(gate)")
        }
    }

    // MARK: Schutz-Fall „Hilfe oben“

    func testProtectionMovesOnlyHelpToTopAndKeepsTheRest() {
        for gate in GateState.allCombinations where gate.protection {
            let rows = NewProfileRows.rows(gate: gate)
            XCTAssertEqual(rows.first, .help, "\(gate)")
            XCTAssertEqual(rows.filter { $0 == .help }.count, 1, "\(gate)")
            let rest = rows.filter { $0 != .help }
            let expectedRest = NewProfileRows.order.filter { $0 != .help && rest.contains($0) }
            XCTAssertEqual(rest, expectedRest, "übrige Reihenfolge verändert: \(gate)")
        }
        XCTAssertEqual(NewProfileRows.rows(gate: .protectionCase).first, .help)
    }

    // MARK: Hilfe-Text D172

    func testProtectionWhereTextIsFromNewSurfaceAndNotMissing() {
        XCTAssertTrue(NewSurface.isOn)
        let line: String = HelpCenter.Article.protection.whereToFind
        XCTAssertFalse(line.isEmpty)
        XCTAssertFalse(line.hasPrefix("ns."), "Text fehlt: ns.help3.protection.where")
        XCTAssertEqual(line, T("ns.help3.protection.where"))
    }

    /// Der Text nennt die Hilfe-Zeile so, wie sie im Profil heißt, und sagt „Profil“ vor „Hilfe“.
    func testProtectionWhereTextNamesHelpRowAsItAppears() {
        let line: String = HelpCenter.Article.protection.whereToFind
        let helpName = title(.help)
        let profileName: String = T("ns.tab.profile")
        XCTAssertTrue(line.contains(helpName), "Zeilenname „\(helpName)“ fehlt in: \(line)")
        XCTAssertTrue(line.contains(profileName), "„\(profileName)“ fehlt in: \(line)")
        if let profile = line.range(of: profileName), let help = line.range(of: helpName, options: .backwards) {
            XCTAssertLessThan(profile.lowerBound, help.lowerBound, "„\(profileName)“ muss vor „\(helpName)“ stehen: \(line)")
        }
    }

    /// Der Text sagt „oben“ oder „top“ passend zur ersten Zeile (Schutz-Fall setzt Hilfe auf Platz 1).
    func testProtectionWhereTextSaysTop() {
        let line: String = HelpCenter.Article.protection.whereToFind.lowercased()
        XCTAssertTrue(line.contains("oben") || line.contains("top"), line)
        XCTAssertEqual(NewProfileRows.rows(gate: .protectionCase).firstIndex(of: .help), 0)
    }

    /// Der Artikeltext verweist auf „Profil“ und die Zeile „Hilfe“ in dieser Reihenfolge.
    func testProtectionBodyNamesProfileThenHelp() {
        let body: String = HelpCenter.Article.protection.body
        XCTAssertFalse(body.hasPrefix("ns."), "Text fehlt: ns.help3.protection.body")
        let helpName = title(.help)
        let profileName: String = T("ns.tab.profile")
        guard let profile = body.range(of: profileName), let help = body.range(of: helpName, options: .backwards) else {
            return XCTFail("Profil/Hilfe fehlen im Text: \(body)")
        }
        XCTAssertLessThan(profile.lowerBound, help.lowerBound, body)
    }

    /// Alle Zeilennamen, die der Hilfe-Text nennt, gibt es im Profil wirklich als Zeile.
    func testNamedRowsExistInProfile() {
        let texts: [String] = [HelpCenter.Article.protection.whereToFind, HelpCenter.Article.protection.body]
        for text in texts {
            for row in NewProfileRows.Row.allCases where text.contains("“\(title(row))”") || text.contains("„\(title(row))“") {
                XCTAssertTrue(NewProfileRows.order.contains(row))
                XCTAssertTrue(NewProfileRows.Row.help.visibility(gate: .protectionCase))
            }
        }
    }

    // MARK: Stufe 2: Gruppen (GP-0026, Nr. 21)

    func testEveryRowBelongsToExactlyOneGroupAndNoneIsLost() {
        for gate in GateState.allCombinations {
            let rows = NewProfileRows.rows(gate: gate)
            let groups = NewProfileRows.grouped(rows, protection: gate.protection)
            let flat = groups.flatMap { $0.rows }
            XCTAssertEqual(flat.count, rows.count, "\(gate)")
            XCTAssertEqual(Set(flat), Set(rows), "\(gate)")
            for entry in groups {
                XCTAssertFalse(entry.rows.isEmpty)
                for row in entry.rows { XCTAssertEqual(NewProfileRows.group(of: row), entry.group) }
            }
        }
    }

    func testGroupsInNormalCaseAreIchZieleDatenHilfe() {
        let groups = NewProfileRows.grouped(NewProfileRows.order, protection: false)
        XCTAssertEqual(groups.map { $0.group.rawValue }, ["me", "goals", "data", "help"])
        XCTAssertEqual(groups.map { $0.rows.map(\.rawValue) },
                       [["angaben", "settings", "subscription"], ["goals", "reminders", "health"],
                        ["data", "deleteAll"], ["help", "legal"]])
    }

    func testProtectionPutsHelpGroupFirstAndKeepsHelpRowFirst() {
        let gate = GateState.protectionCase
        let groups = NewProfileRows.grouped(NewProfileRows.rows(gate: gate), protection: true)
        XCTAssertEqual(groups.first?.group, .help)
        XCTAssertEqual(groups.first?.rows.first, .help)
        XCTAssertEqual(groups.filter { $0.group == .help }.count, 1)
    }

    func testGroupTitlesExistAndStage2SymbolsAreUniqueOutlineSymbols() {
        for group in NewProfileRows.Group.allCases {
            let name = T(group.titleKey)
            XCTAssertFalse(name.isEmpty)
            XCTAssertFalse(name.hasPrefix("gp26."), "Text fehlt: \(group.rawValue)")
        }
        let symbols = NewProfileRows.Row.allCases.map(\.stage2Symbol)
        XCTAssertEqual(Set(symbols).count, symbols.count, "Symbol doppelt")
        for symbol in symbols { XCTAssertFalse(symbol.hasSuffix(".fill"), symbol) }
    }

    /// X-Befund PR 80: Die Datenkarte hat einen eigenen Text und nennt genau die Datenflüsse, die es gibt: Fotos,
    /// Beschreibungen und die Suche. Tageswerte gehen seit 28.12.2026 (K16) nicht mehr hinaus und stehen darum nicht mehr da.
    func testDataCardBodyNamesAllDataFlowsInBothLanguages() throws {
        XCTAssertEqual(GainPrivacy.sentence, T("priv9.sentence"))
        XCTAssertFalse(T("gp26.dataCard.title").hasPrefix("gp26."))
        XCTAssertFalse(T("gp26.dataCard.body").hasPrefix("gp26."))
        XCTAssertNotEqual(T("gp26.dataCard.body"), GainPrivacy.sentence)
        let bundle = Bundle(for: PlanStore.self)
        XCTAssertEqual(Recipe.analysisContext(), [:], "gehen wieder Tageswerte mit, muss die Karte sie nennen")
        let flows: [(lang: String, sent: [String], dayValues: String)] = [
            (lang: "de", sent: ["Fotos", "Beschreibungen", "Suchbegriff", "Strichcode-Nummer"], dayValues: "Tageswerte"),
            (lang: "en", sent: ["Photos", "descriptions", "search term", "barcode number"], dayValues: "day values")
        ]
        for (lang, sent, dayValues) in flows {
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let table = try XCTUnwrap(Bundle(path: path), lang)
            let body = table.localizedString(forKey: "gp26.dataCard.body", value: "__fehlt__", table: nil)
            XCTAssertNotEqual(body, "__fehlt__", lang)
            XCTAssertTrue(body.contains("Open Food Facts"), lang)
            for flow in sent { XCTAssertTrue(body.contains(flow), "\(lang) \(flow)") }
            XCTAssertFalse(body.contains(dayValues), lang)
        }
    }
}
