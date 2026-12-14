import XCTest
@testable import Zutatenklar

/// DA-0012: Logik in Lexicon.swift (RuleValue, LexiconEntry, LexiconFile, Lexicon) mit einer kleinen, eigenen Tabelle,
/// damit die Ergebnisse nicht von der echten Tabelle abhängen.
final class Z2CoverageLexiconTests: XCTestCase {
    private func entry(_ id: String, e: String = "", keys: [String], origins: [Source],
                       halal: RuleValue = .ok, kosher: RuleValue = .ok, vegetarian: RuleValue = .ok, vegan: RuleValue = .ok,
                       ask: String = "") -> LexiconEntry {
        LexiconEntry(id: id, e: e, keys: keys, de: "Name \(id)", en: "Name \(id)", origins: origins,
                     halal: halal, kosher: kosher, vegetarian: vegetarian, vegan: vegan,
                     whyDe: "Grund \(id)", whyEn: "Reason \(id)", askDe: ask, askEn: ask, group: "g")
    }

    private func lexicon(_ entries: [LexiconEntry], validUntil: String? = "2099-12") -> Lexicon {
        Lexicon(file: LexiconFile(version: "test", validUntil: validUntil, entries: entries))
    }

    private func ingredient(_ printed: String, name: String? = nil, e: String = "") -> ReadIngredient {
        ReadIngredient(printed: printed, name: name ?? printed, eNumber: e, source: .unknown, sourceStated: false, alcohol: false, note: "")
    }

    private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0, _ second: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }

    // MARK: RuleValue

    func testRuleValueVerdictTable() {
        XCTAssertEqual(RuleValue.ok.verdict(.normal), .fits)
        XCTAssertEqual(RuleValue.ok.verdict(.strict), .fits)
        XCTAssertEqual(RuleValue.unclear.verdict(.normal), .unclear)
        XCTAssertEqual(RuleValue.unclear.verdict(.strict), .unclear)
        XCTAssertEqual(RuleValue.no.verdict(.normal), .conflicts)
        XCTAssertEqual(RuleValue.no.verdict(.strict), .conflicts)
        XCTAssertEqual(RuleValue.okStrictUnclear.verdict(.normal), .fits)
        XCTAssertEqual(RuleValue.okStrictUnclear.verdict(.strict), .unclear)
        XCTAssertEqual(RuleValue.unclearStrictNo.verdict(.normal), .unclear)
        XCTAssertEqual(RuleValue.unclearStrictNo.verdict(.strict), .conflicts)
    }

    func testRuleValueIsDisputedOnlyForTheTwoStrictnessValues() {
        XCTAssertTrue(RuleValue.okStrictUnclear.isDisputed)
        XCTAssertTrue(RuleValue.unclearStrictNo.isDisputed)
        XCTAssertFalse(RuleValue.ok.isDisputed)
        XCTAssertFalse(RuleValue.unclear.isDisputed)
        XCTAssertFalse(RuleValue.no.isDisputed)
    }

    func testRuleValueDecodesRawNames() throws {
        let decoded = try JSONDecoder().decode([RuleValue].self, from: Data(#"["ok","unclear","no","ok_strict_unclear","unclear_strict_no"]"#.utf8))
        XCTAssertEqual(decoded, [.ok, .unclear, .no, .okStrictUnclear, .unclearStrictNo])
        XCTAssertThrowsError(try JSONDecoder().decode([RuleValue].self, from: Data(#"["maybe"]"#.utf8)))
    }

    // MARK: LexiconEntry und LexiconFile

    func testEntryRuleIsPickedPerDiet() {
        let e = entry("x", keys: ["x"], origins: [.plant], halal: .no, kosher: .unclear, vegetarian: .okStrictUnclear, vegan: .unclearStrictNo)
        XCTAssertEqual(e.rule(.halal), .no)
        XCTAssertEqual(e.rule(.kosher), .unclear)
        XCTAssertEqual(e.rule(.vegetarian), .okStrictUnclear)
        XCTAssertEqual(e.rule(.vegan), .unclearStrictNo)
    }

    func testEntryFlagsAndTitle() {
        let additive = entry("e471", e: "E471", keys: ["x"], origins: [.plant, .animalUnspecified])
        XCTAssertTrue(additive.isAdditive)
        XCTAssertTrue(additive.isAmbiguous)
        XCTAssertEqual(additive.title, "E471 · \(additive.name)")
        let plain = entry("salt", keys: ["salz"], origins: [.syntheticOrMineral])
        XCTAssertFalse(plain.isAdditive)
        XCTAssertFalse(plain.isAmbiguous)
        XCTAssertEqual(plain.title, plain.name)
        // Ohne Herkunft ist es nicht "mehrdeutig".
        XCTAssertFalse(entry("none", keys: ["n"], origins: []).isAmbiguous)
    }

    func testEntryLocalisedTextsComeFromOneLanguage() {
        let e = LexiconEntry(id: "i", e: "", keys: [], de: "Deutsch", en: "English", origins: [], halal: .ok, kosher: .ok,
                             vegetarian: .ok, vegan: .ok, whyDe: "WarumDE", whyEn: "WhyEN", askDe: "FrageDE", askEn: "AskEN", group: "g")
        let german = [e.name, e.why, e.ask] == ["Deutsch", "WarumDE", "FrageDE"]
        let english = [e.name, e.why, e.ask] == ["English", "WhyEN", "AskEN"]
        XCTAssertTrue(german || english, "Name, Grund und Frage müssen aus derselben Sprache kommen")
    }

    func testLexiconFileDecodesWithAndWithoutValidUntil() throws {
        let entryJSON = #"{"id":"a","e":"","keys":["a"],"de":"A","en":"A","origins":["plant","unbekannt_neu"],"halal":"ok","kosher":"ok","vegetarian":"ok","vegan":"ok","why_de":"w","why_en":"w","ask_de":"","ask_en":"","group":"g"}"#
        let without = try JSONDecoder().decode(LexiconFile.self, from: Data(#"{"version":"v1","entries":[\#(entryJSON)]}"#.utf8))
        XCTAssertNil(without.validUntil)
        XCTAssertEqual(without.version, "v1")
        XCTAssertEqual(without.entries.first?.origins, [.plant, .unknown], "unbekannte Herkunft wird zu unknown")
        let with = try JSONDecoder().decode(LexiconFile.self, from: Data(#"{"version":"v1","valid_until":"2030-01","entries":[]}"#.utf8))
        XCTAssertEqual(with.validUntil, "2030-01")
    }

    // MARK: Ablauf der Tabelle

    func testExpiryBoundariesAreUTCMonths() {
        let table = lexicon([], validUntil: "2027-11")
        XCTAssertFalse(table.isExpired(now: utc(2027, 11, 1, 0, 0, 0)))
        XCTAssertFalse(table.isExpired(now: utc(2027, 11, 30, 23, 59, 59)))
        XCTAssertTrue(table.isExpired(now: utc(2027, 12, 1, 0, 0, 0)))
        XCTAssertFalse(table.isExpired(now: utc(2026, 1, 15)))
    }

    func testMissingOrEmptyValidUntilCountsAsExpired() {
        XCTAssertTrue(lexicon([], validUntil: nil).isExpired(now: utc(2020, 1, 1)))
        XCTAssertTrue(lexicon([], validUntil: "").isExpired(now: utc(2020, 1, 1)))
    }

    func testLexiconKeepsVersionAndValidUntil() {
        let table = lexicon([], validUntil: "2031-05")
        XCTAssertEqual(table.version, "test")
        XCTAssertEqual(table.validUntil, "2031-05")
        XCTAssertTrue(table.entries.isEmpty)
    }

    // MARK: Laden

    func testLoadFromBundleWithoutTableGivesEmptyLexicon() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("z2-empty-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let bundle = try XCTUnwrap(Bundle(path: dir.path))
        let loaded = Lexicon.load(bundle: bundle)
        XCTAssertTrue(loaded.entries.isEmpty)
        XCTAssertEqual(loaded.version, "")
        XCTAssertTrue(loaded.isExpired(), "Eine leere Tabelle gibt nie Entwarnung")
    }

    func testLoadFromBundleWithBrokenTableGivesEmptyLexicon() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("z2-broken-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        try Data("{ kaputt".utf8).write(to: dir.appendingPathComponent("Lexicon.json"))
        let bundle = try XCTUnwrap(Bundle(path: dir.path))
        guard bundle.url(forResource: "Lexicon", withExtension: "json") != nil else { throw XCTSkip("Ordner-Bundle liefert keine Ressource") }
        let loaded = Lexicon.load(bundle: bundle)
        XCTAssertTrue(loaded.entries.isEmpty)
        XCTAssertEqual(loaded.version, "")
    }

    func testBundledTableHasUniqueIdsAndNonEmptyKeys() {
        let entries = Lexicon.shared.entries
        XCTAssertEqual(Set(entries.map(\.id)).count, entries.count, "Doppelte IDs in Lexicon.json")
        for e in entries {
            XCTAssertFalse(e.keys.isEmpty, "Eintrag \(e.id) ohne Suchwort")
            XCTAssertFalse(e.origins.isEmpty, "Eintrag \(e.id) ohne Herkunft")
            XCTAssertFalse(e.whyDe.isEmpty, "Eintrag \(e.id) ohne deutschen Grund")
            XCTAssertFalse(e.whyEn.isEmpty, "Eintrag \(e.id) ohne englischen Grund")
            XCTAssertTrue(e.e.isEmpty || Lexicon.normalizedENumber(e.e) == e.e.uppercased(), "E-Nummer \(e.e) nicht normalisiert")
        }
    }

    // MARK: fold

    func testFoldLowercasesRemovesAccentsAndPunctuation() {
        XCTAssertEqual(Lexicon.fold("Äpfel, Öl & Crème!"), "apfel ol creme")
        XCTAssertEqual(Lexicon.fold("  Zucker   (Rohr) "), "zucker rohr")
        XCTAssertEqual(Lexicon.fold(""), "")
        XCTAssertEqual(Lexicon.fold("!!!"), "")
        XCTAssertEqual(Lexicon.fold("Mono- und Diglyceride"), "mono- und diglyceride")
        XCTAssertEqual(Lexicon.fold("L'Étoile"), "l'etoile")
    }

    // MARK: E-Nummern

    func testNormalizedENumberAcceptsAndRejects() {
        XCTAssertEqual(Lexicon.normalizedENumber("E100"), "E100")
        XCTAssertEqual(Lexicon.normalizedENumber("e1510"), "E1510")
        XCTAssertEqual(Lexicon.normalizedENumber(" e 471 "), "E471")
        XCTAssertEqual(Lexicon.normalizedENumber("E160a(i)"), "E160A")
        XCTAssertEqual(Lexicon.normalizedENumber("E-472-f"), "E472F")
        XCTAssertEqual(Lexicon.normalizedENumber("E12"), "")
        XCTAssertEqual(Lexicon.normalizedENumber("E12345"), "")
        XCTAssertEqual(Lexicon.normalizedENumber("E471 Emulgator"), "")
        XCTAssertEqual(Lexicon.normalizedENumber("471"), "")
        XCTAssertEqual(Lexicon.normalizedENumber(""), "")
    }

    func testEntryForENumberExactFamilyAndInvalid() {
        let table = lexicon([entry("e471", e: "E471", keys: ["k1"], origins: [.plant]),
                             entry("e472a", e: "E472A", keys: ["k2"], origins: [.plant])])
        XCTAssertEqual(table.entry(forENumber: "e 471")?.id, "e471")
        XCTAssertEqual(table.entry(forENumber: "E472A")?.id, "e472a")
        XCTAssertEqual(table.entry(forENumber: "E472f")?.id, "e472a", "Familie E472")
        XCTAssertNil(table.entry(forENumber: "E999"))
        XCTAssertNil(table.entry(forENumber: ""))
        XCTAssertNil(table.entry(forENumber: "Zucker"))
    }

    // MARK: match

    func testMatchPrefersENumberOverText() {
        let table = lexicon([entry("e471", e: "E471", keys: ["emulgator"], origins: [.plant, .animalUnspecified]),
                             entry("gel", keys: ["gelatine"], origins: [.pork])])
        XCTAssertEqual(table.match(ingredient("Gelatine", e: "E471"))?.id, "e471")
        XCTAssertEqual(table.match(ingredient("Gelatine"))?.id, "gel")
    }

    func testMatchFallsBackToNameWhenPrintedHasNoHit() {
        let table = lexicon([entry("gel", keys: ["gelatine"], origins: [.pork])])
        XCTAssertEqual(table.match(ingredient("Gelier-Mittel", name: "Gelatine"))?.id, "gel")
        XCTAssertNil(table.match(ingredient("Zucker", name: "Saccharose")))
    }

    func testLongestKeyWinsAndShortKeysNeedWholeWord() {
        let table = lexicon([entry("butter", keys: ["butter"], origins: [.dairy]),
                             entry("kakao", keys: ["kakaobutter"], origins: [.plant]),
                             entry("egg", keys: ["ei"], origins: [.egg])])
        XCTAssertEqual(table.entry(forText: "Kakaobutter")?.id, "kakao")
        XCTAssertEqual(table.entry(forText: "Butter")?.id, "butter")
        XCTAssertEqual(table.entry(forText: "Ei")?.id, "egg")
        XCTAssertNil(table.entry(forText: "Vollei, gerührt"), "kurzes Suchwort nicht mitten im Wort")
        XCTAssertEqual(table.entry(forText: "Ei (Freiland)")?.id, "egg")
        XCTAssertNil(table.entry(forText: ""))
    }

    func testNeutralCompoundsAreMaskedBeforeSearch() {
        let table = lexicon([entry("meat", keys: ["fleisch"], origins: [.animalUnspecified]),
                             entry("egg", keys: ["ei"], origins: [.egg])])
        XCTAssertNil(table.entry(forText: "Tomatenfruchtfleisch"))
        XCTAssertNil(table.entry(forText: "Kokosfleisch"))
        XCTAssertNil(table.entry(forText: "Fleischtomaten"))
        XCTAssertNil(table.entry(forText: "Eifruchtfleisch"), "durch die Maskierung darf kein eigenes Wort 'ei' entstehen")
        XCTAssertEqual(table.entry(forText: "Rindfleisch")?.id, "meat")
        XCTAssertEqual(table.entry(forText: "Fruchtfleisch und Fleisch")?.id, "meat")
    }

    func testENumberInsideTextIsFound() {
        let table = lexicon([entry("e471", e: "E471", keys: ["mono"], origins: [.plant])])
        XCTAssertEqual(table.entry(forText: "Emulgator E471")?.id, "e471")
        XCTAssertEqual(table.entry(forText: "Emulgator (e 471)")?.id, "e471")
    }

    func testAlcoholOnlyEntryIsLastResort() {
        let table = lexicon([entry("wine", keys: ["wein"], origins: [.alcohol], halal: .no),
                             entry("aroma", keys: ["aroma"], origins: [.plant])])
        XCTAssertEqual(table.entry(forText: "Wein")?.id, "wine")
        XCTAssertEqual(table.entry(forText: "Aroma (mit Wein)")?.id, "aroma")
    }

    // MARK: search

    func testSearchByNumberNameKeyAndEmpty() {
        let table = lexicon([entry("e471", e: "E471", keys: ["Mono-Diglyceride"], origins: [.plant]),
                             entry("salt", keys: ["Speisesalz"], origins: [.syntheticOrMineral])])
        XCTAssertEqual(table.search("e 471").map(\.id), ["e471"])
        XCTAssertEqual(table.search("diglycerid").map(\.id), ["e471"])
        XCTAssertEqual(table.search("SPEISESALZ").map(\.id), ["salt"])
        XCTAssertEqual(table.search("Name salt").map(\.id), ["salt"])
        XCTAssertEqual(table.search("").count, 2)
        XCTAssertEqual(table.search("   ").count, 2, "nur Leerzeichen zeigt alles")
        XCTAssertTrue(table.search("xyzxyz").isEmpty)
    }
}
