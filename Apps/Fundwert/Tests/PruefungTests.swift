import XCTest
import SwiftData
import UserNotifications
import PhotoCore
@testable import Fundwert

/// Funktionsprüfung vom 24.12.2026: Nachlass aufteilen, Einzahl, Währungen, Berichte, Korrigieren und eigene Angaben.
@MainActor
final class PruefungTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        _ = AppRecipe.makeCore()
    }

    private func use(_ language: String) { UserDefaults.standard.set(language, forKey: FundLanguage.key) }

    private func demo(low: Double = 0, typical: Double = 0, high: Double = 0, currency: String = "EUR") throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var analysis = try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
        if high > 0 { analysis.value = PriceEstimate(low: low, typical: typical, high: high, currency: currency) }
        return analysis
    }

    private func makeFind(_ analysis: AntiqueAnalysis) -> Find {
        let find = Find(analysis: analysis, photo: nil)
        container.mainContext.insert(find)
        return find
    }

    private func makePiece() throws -> Piece {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPiece", withExtension: "json"))
        let analysis = try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url))
        let piece = Piece(analysis: analysis, photo: nil, photoCount: 3)
        container.mainContext.insert(piece)
        return piece
    }

    // MARK: Nachlass aufteilen

    private let anna = Teilung.Person(id: "A", name: "Anna", weight: 1)
    private let ben = Teilung.Person(id: "B", name: "Ben", weight: 1)

    private func item(_ title: String, _ value: Double?, heir: String = "", wishes: [String] = []) -> Teilung.Item {
        let estimate = value.map { PriceEstimate(low: $0, typical: $0, high: $0, currency: "EUR") }
        return Teilung.Item(id: UUID(), title: title, value: estimate, heir: heir, wishes: wishes)
    }

    func testSplitShowsWhoPaysWhom() {
        let lines = Teilung.lines([item("Vase", 300, heir: "A"), item("Uhr", 100, heir: "B"), item("offen", 900)], [anna, ben])
        XCTAssertEqual(lines.map(\.target), [200, 200], "nur Zugeteiltes zählt")
        XCTAssertEqual(Teilung.transfers(lines), [Teilung.Transfer(from: anna, to: ben, amount: 100)])
    }

    func testSplitRespectsShares() {
        let double = Teilung.Person(id: "A", name: "Anna", weight: 2)
        let lines = Teilung.lines([item("Vase", 200, heir: "A"), item("Uhr", 100, heir: "B")], [double, ben])
        XCTAssertTrue(Teilung.transfers(lines).isEmpty)
    }

    func testSmallDifferencesNeedNoPayment() {
        let lines = Teilung.lines([item("a", 100, heir: "A"), item("b", 96, heir: "B")], [anna, ben])
        XCTAssertTrue(Teilung.transfers(lines).isEmpty)
        XCTAssertTrue(Teilung.lines([], []).isEmpty)
    }

    func testSuggestionPutsWishesFirstThenBalances() {
        let vase = item("Vase", 300, wishes: ["B"])
        let clock = item("Uhr", 200)
        let bowl = item("Schale", 100)
        let kept = item("Bild", 50, heir: "B", wishes: ["A"])
        let unclear = item("Teller", nil)
        let wanted = item("Brief", nil, wishes: ["A"])
        let result = Teilung.suggestion([vase, clock, bowl, kept, unclear, wanted], [anna, ben])
        XCTAssertEqual(result[vase.id], "B")
        XCTAssertEqual(result[clock.id], "A")
        XCTAssertEqual(result[bowl.id], "A")
        XCTAssertNil(result[kept.id], "schon Zugeteiltes bleibt")
        XCTAssertNil(result[unclear.id], "ohne Wert und ohne Wunsch kein Vorschlag")
        XCTAssertEqual(result[wanted.id], "A")
        XCTAssertTrue(Teilung.suggestion([vase], []).isEmpty)
    }

    func testSplitUsesOwnValueAndSkipsSoldAndForeignCurrency() throws {
        let own = makeFind(try demo())
        own.appraisedValue = 900
        let sold = makeFind(try demo())
        sold.decision = .sold
        let foreign = makeFind(try demo(low: 100, typical: 150, high: 200, currency: "CHF"))
        let normal = makeFind(try demo())
        let items = Teilung.items(finds: [own, sold, foreign, normal], pieces: [try makePiece()])
        XCTAssertEqual(items.count, 4)
        XCTAssertEqual(items.first { $0.id == own.id }?.value?.typical, 900)
        XCTAssertNil(items.first { $0.id == sold.id })
        XCTAssertNil(items.first { $0.id == foreign.id }?.value)
    }

    func testRemovingAPersonFreesPiecesAndWishes() throws {
        let context = container.mainContext
        let one = Heir(name: "Anna"), two = Heir(name: "Ben")
        context.insert(one)
        context.insert(two)
        let find = makeFind(try demo())
        let piece = try makePiece()
        find.heirRaw = one.id.uuidString
        find.wishRaw = [one.id.uuidString, two.id.uuidString].joined(separator: ",")
        piece.heirRaw = two.id.uuidString
        Teilung.remove(one, finds: [find], pieces: [piece], from: context)
        XCTAssertEqual(find.heirRaw, "")
        XCTAssertEqual(find.wishRaw, two.id.uuidString)
        XCTAssertEqual(piece.heirRaw, two.id.uuidString)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Heir>()).map(\.name), ["Ben"])
    }

    func testSharedListNamesPeopleSettlementAndNote() {
        use("de")
        let text = Teilung.text([item("Vase", 300, heir: "A"), item("Uhr", 100, heir: "B"), item("Teller", nil)], [anna, ben], currency: "EUR")
        XCTAssertTrue(text.contains("Anna gibt Ben etwa"), text)
        XCTAssertTrue(text.contains(T("split.open")) && text.contains("Teller"), text)
        XCTAssertTrue(text.contains(T("split.note")), text)
    }

    func testBackupKeepsTheSplit() throws {
        let heir = Heir(name: "Anna", weight: 2)
        container.mainContext.insert(heir)
        let find = makeFind(try demo())
        find.heirRaw = heir.id.uuidString
        find.wishRaw = heir.id.uuidString
        let file = try Backup.decode(Backup.encode([find], heirs: [heir]))
        let other = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(other)
        XCTAssertEqual(Backup.restore(file, existing: [], into: context), 1, "Personen zählen nicht als Stücke")
        try context.save()
        XCTAssertEqual(Backup.restore(file, existing: [find.id], into: context), 0)
        let people = try context.fetch(FetchDescriptor<Heir>())
        XCTAssertEqual(people.map(\.name), ["Anna"], "nicht doppelt")
        XCTAssertEqual(people.first?.weight, 2)
        XCTAssertEqual(people.first?.id, heir.id)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Find>()).first?.heirRaw, heir.id.uuidString)
    }

    // MARK: Texte

    func testSingularTextsExistInAllLanguages() {
        let keys = ["inventory.total", "collection.unclear", "collection.foreign", "home.free.line", "backup.ready.body", "backup.restored", "mw.channel.days"]
        for option in FundLanguage.options {
            for key in keys {
                let one = BundleCache.shared.bundle(for: option.id).localizedString(forKey: key + ".one", value: "__fehlt__", table: nil)
                let many = BundleCache.shared.bundle(for: option.id).localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(one, "__fehlt__", "\(option.id): \(key)")
                XCTAssertEqual(one.components(separatedBy: "%").count, many.components(separatedBy: "%").count, "\(option.id): \(key)")
            }
        }
        use("de")
        XCTAssertTrue(TZ("home.free.line", 1, 1).contains("1 Einschätzung gratis"))
        XCTAssertTrue(TZ("home.free.line", 2, 2).contains("2 Einschätzungen gratis"))
    }

    func testCenturyReadsNaturallyInEveryLanguage() {
        let expected = ["de": "19", "en": "19th", "fr": "XIXe", "es": "XIX", "it": "XIX", "pt": "XIX", "nl": "19e", "pl": "XIX"]
        for (language, text) in expected { XCTAssertEqual(Jahrhundert.text(19, language: language), text, language) }
        XCTAssertEqual(Jahrhundert.text(21, language: "en"), "21st")
        XCTAssertEqual(Jahrhundert.text(12, language: "en"), "12th")
        use("en")
        XCTAssertEqual(T("era.century", Jahrhundert.text(18)), "18th century")
    }

    /// Ein Wechsel im Profil gilt auch sofort für die Sprache, in der die KI antwortet.
    func testLanguageChoiceReachesTheAIRightAway() {
        use("pl")
        AppRecipe.applyLanguage()
        XCTAssertEqual(AppLanguage.current, "pl")
        use("nl")
        AppRecipe.applyLanguage()
        XCTAssertEqual(AppLanguage.current, "nl")
    }

    // MARK: Werte und Währungen

    func testStallPriceUsesTheCurrencyOfTheEstimate() {
        XCTAssertEqual(Markt.currency(region: "CH"), "CHF")
        XCTAssertEqual(Markt.currency(region: "gb"), "GBP")
        XCTAssertEqual(Markt.currency(region: "AT"), "EUR")
        XCTAssertEqual(Markt.currency(region: "PL"), "EUR", "wie im Vermittler")
    }

    func testDifferentCurrenciesAreNeverAddedUp() throws {
        let first = makeFind(try demo(low: 100, typical: 150, high: 200))
        let second = makeFind(try demo(low: 100, typical: 150, high: 200))
        let foreign = makeFind(try demo(low: 700, typical: 800, high: 900, currency: "CHF"))
        let totals = Valuation.totals(of: [first, second, foreign])
        XCTAssertEqual(totals.currency, "EUR")
        XCTAssertEqual(totals.typical, 300)
        XCTAssertEqual(totals.foreignCount, 1)
    }

    func testClassifiedsLinkOnlyInGermany() throws {
        let channel = try XCTUnwrap(SaleChannel.find("kleinanzeigen"))
        XCTAssertNotNil(channel.sellLink(region: "DE"))
        XCTAssertNil(channel.sellLink(region: "FR"))
        XCTAssertNil(channel.searchURL(for: "Teak", region: "FR"))
        XCTAssertEqual(channel.name(region: "FR"), T("mw.channel.local"))
    }

    // MARK: Korrigieren

    func testAppraisalAndDecisionCanBeCorrected() throws {
        let find = makeFind(try demo())
        Valuation.setAppraisal(700, for: find)
        XCTAssertEqual(Valuation.stage(of: find), .appraised)
        Valuation.setDecision(.sold, for: find)
        XCTAssertEqual(find.stage, .decided)
        Valuation.setDecision(nil, for: find)
        XCTAssertNil(find.decision)
        XCTAssertEqual(find.stage, .appraised)
        Valuation.setAppraisal(0, for: find)
        XCTAssertEqual(find.appraisedValue, 0)
        XCTAssertLessThan(find.stage, .appraised)
    }

    func testFurnitureDecisionClearsSaleWhenNoLongerSold() throws {
        let piece = try makePiece()
        piece.listedAt = .now
        piece.soldPrice = 200
        piece.soldAt = .now
        Selling.decide(.sold, for: piece)
        XCTAssertEqual(piece.soldPrice, 200)
        Selling.decide(.keep, for: piece)
        XCTAssertEqual(piece.soldPrice, 0)
        XCTAssertNil(piece.soldAt)
        XCTAssertNil(piece.listedAt)
    }

    func testNewEstimateKeepsOwnNameAndAllPhotos() throws {
        let find = makeFind(try demo())
        find.title = "Omas Vase"
        find.valueFeedback = "yes"
        find.evidence = ["maker_mark": Data([1]), "wear": Data([2])]
        XCTAssertTrue(find.looseEvidence.isEmpty)
        var updated = try demo()
        updated.object.title = "Deckelvase, neu bestimmt"
        updated.checklist.removeAll { $0.id == "wear" }
        find.apply(updated)
        XCTAssertEqual(find.title, "Omas Vase")
        XCTAssertEqual(find.valueFeedback, "", "Rückmeldung galt der alten Spanne")
        XCTAssertEqual(find.looseEvidence, ["wear"], "Foto bleibt sichtbar und löschbar")
    }

    func testOwnerFactsReturnToTheirFields() {
        use("de")
        let facts = OwnerFacts(mark: "Krone", material: "Porzellan; handbemalt", size: "30 cm", history: "Von Oma")
        XCTAssertEqual(OwnerFacts(parsing: facts.text), facts)
        // Nach einem Sprachwechsel und bei früher verschachtelten Angaben.
        let old = "\(T("refine.history")): " + facts.text
        use("fr")
        XCTAssertEqual(OwnerFacts(parsing: facts.text), facts)
        XCTAssertEqual(OwnerFacts(parsing: old), facts)
        XCTAssertEqual(OwnerFacts(parsing: "einfach Text").history, "einfach Text")
        XCTAssertEqual(OwnerFacts(parsing: ""), OwnerFacts())
    }

    // MARK: Berichte

    func testLongNotesAreNeverCutOffInTheReport() throws {
        let find = makeFind(try demo())
        let words = (1...1500).map { "Wort\($0)" }
        find.notes = words.joined(separator: " ")
        let pages = BerichtSeiten.split(BerichtSeiten.facts(find))
        XCTAssertGreaterThan(pages.count, 1)
        let all = pages.flatMap { $0 }.map(\.value).joined(separator: " ")
        for word in ["Wort1 ", "Wort750 ", "Wort1500"] { XCTAssertTrue(all.contains(word), word) }
        for (index, page) in pages.enumerated() {
            let height = page.map(BerichtSeiten.height).reduce(0, +)
            XCTAssertLessThanOrEqual(height, index == 0 ? BerichtSeiten.firstHeight : BerichtSeiten.nextHeight)
        }
        find.notes = (1...300).map { "Zeile \($0)" }.joined(separator: "\n")
        XCTAssertGreaterThan(BerichtSeiten.split(BerichtSeiten.facts(find)).count, 2, "auch Notizen aus vielen Zeilen")
    }

    func testTableFileOpensWithUmlauts() {
        let data = Valuation.csvFile("Stück")
        XCTAssertEqual(Array(data.prefix(3)), [0xEF, 0xBB, 0xBF])
        XCTAssertEqual(String(data: data.dropFirst(3), encoding: .utf8), "Stück")
    }

    func testTableCellsAreTextNotFormulas() {
        XCTAssertEqual(Valuation.csvCell("=1+1"), "\"'=1+1\"")
        XCTAssertEqual(Valuation.csvCell("- Vase"), "\"'- Vase\"")
        XCTAssertEqual(Valuation.csvCell("Vase"), "\"Vase\"")
    }

    func testDueReminderShowsWhileAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
    }

    func testDossierAndInventoryFollowOwnValueAndFurniture() throws {
        let find = makeFind(try demo())
        find.appraisedValue = 900
        XCTAssertTrue(Valuation.dossier(for: find).contains(Geld.format(900, currency: "EUR")))
        let piece = try makePiece()
        XCTAssertTrue(Valuation.inventory(of: [find], furniture: [piece]).contains(piece.title))
    }
}
