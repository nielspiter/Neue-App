import CoreGraphics
import PhotoCore
import UIKit
import XCTest
@testable import Wiederwert

/// Neue Gestaltung (`LookVariant.bold`): Schalter, Ausschnitte, Ablage und Löschen, Aufbau der Startseite und der Seite eines Teils, Beispielteile.
@MainActor
final class LookVariantTests: XCTestCase {
    private var folder = FileManager.default.temporaryDirectory

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("ausschnitt-" + UUID().uuidString, isDirectory: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: folder)
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(DataReset.isErased(LookVariant.storageKey), "„Alle Daten löschen“ stellt zurück")
    }

    func testOnlyTheNewLookUsesTheNewPages() {
        XCTAssertTrue(FreeStartPlan.isUsed(.bold))
        XCTAssertFalse(FreeStartPlan.isUsed(.classic))
    }

    // MARK: Urteil

    /// Maske 100 × 100 mit gefüllten Rechtecken.
    private func mask(_ rects: [CGRect]) -> CutoutMask {
        var alpha = [UInt8](repeating: 0, count: 10_000)
        for rect in rects {
            for y in Int(rect.minY)..<Int(rect.maxY) {
                for x in Int(rect.minX)..<Int(rect.maxX) { alpha[y * 100 + x] = 255 }
            }
        }
        return CutoutMask(width: 100, height: 100, alpha: alpha)
    }

    func testOnlyCleanCutoutsAreUsed() {
        XCTAssertEqual(mask([CGRect(x: 20, y: 20, width: 60, height: 60)]).verdict, .good)
        XCTAssertEqual(mask([CGRect(x: 10, y: 40, width: 35, height: 20), CGRect(x: 55, y: 40, width: 35, height: 20)]).verdict, .good, "ein Paar Schuhe")
        XCTAssertEqual(mask([]).verdict, .tooSmall)
        XCTAssertEqual(mask([CGRect(x: 50, y: 50, width: 10, height: 10)]).verdict, .tooSmall)
        XCTAssertEqual(mask([CGRect(x: 2, y: 2, width: 96, height: 96)]).verdict, .tooLarge)
        XCTAssertEqual(mask([CGRect(x: 0, y: 30, width: 60, height: 40)]).verdict, .touchesEdge, "links abgeschnitten")
        XCTAssertEqual(mask([CGRect(x: 30, y: 60, width: 40, height: 40)]).verdict, .touchesEdge, "unten abgeschnitten")
        XCTAssertEqual(mask([CGRect(x: 0, y: 48, width: 60, height: 4), CGRect(x: 20, y: 20, width: 60, height: 60)]).verdict, .good, "nur ein Zipfel am Rand")
        let pieces: [CGRect] = (0..<6).map { CGRect(x: 5 + $0 * 15, y: 40, width: 10, height: 20) }
        XCTAssertEqual(mask(pieces).verdict, .frayed, "lauter einzelne Stücke")
        let comb: [CGRect] = (0..<24).map { CGRect(x: 2 + $0 * 4, y: 10, width: 2, height: 80) } + [CGRect(x: 2, y: 88, width: 94, height: 4)]
        XCTAssertEqual(mask(comb).verdict, .frayed, "zerfaserter Umriss")
        var soft = [UInt8](repeating: 0, count: 10_000)
        for y in 20..<80 { for x in 20..<80 { soft[y * 100 + x] = 150 } }
        XCTAssertEqual(CutoutMask(width: 100, height: 100, alpha: soft).verdict, .frayed, "halb durchsichtig")
    }

    func testBoxLeavesALittleAir() throws {
        let box = try XCTUnwrap(mask([CGRect(x: 20, y: 30, width: 40, height: 50)]).box)
        XCTAssertEqual(box.minX, 0.19, accuracy: 0.001)
        XCTAssertEqual(box.maxX, 0.61, accuracy: 0.001)
        XCTAssertEqual(box.minY, 0.29, accuracy: 0.001)
        XCTAssertEqual(box.maxY, 0.81, accuracy: 0.001)
        XCTAssertNil(mask([]).box)
    }

    /// Bild mit durchsichtigem Grund und einer Fläche.
    private func piece(_ rect: CGRect, size: CGSize = CGSize(width: 400, height: 300)) throws -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { canvas in
            UIColor.brown.setFill()
            canvas.fill(rect)
        }
        return try XCTUnwrap(image.cgImage)
    }

    func testGoodCutoutIsTrimmedAndCutOffPieceIsNot() throws {
        guard case .cut(let png) = CutoutMaker.trimmed(try piece(CGRect(x: 100, y: 60, width: 200, height: 180))) else { return XCTFail("sauberes Teil") }
        let image = try XCTUnwrap(UIImage(data: png))
        XCTAssertEqual(image.size.width, 200, accuracy: 16)
        XCTAssertEqual(image.size.height, 180, accuracy: 16)
        guard case .refused = CutoutMaker.trimmed(try piece(CGRect(x: 0, y: 60, width: 200, height: 180))) else { return XCTFail("berührt den Rand") }
        guard case .refused = CutoutMaker.trimmed(try piece(.zero)) else { return XCTFail("nichts erkannt") }
    }

    // MARK: Ablage

    private func found(_ store: CutoutStore, _ id: UUID, _ source: Data, key: String = "k") -> String {
        switch store.find(id, source: source, key: key, side: 100) {
        case .image: return "bild"
        case .refused: return "nein"
        case .unknown: return "neu"
        }
    }

    private func png() throws -> Data {
        let image = try piece(CGRect(x: 50, y: 50, width: 100, height: 100))
        return try XCTUnwrap(UIImage(cgImage: image).pngData())
    }

    func testCutoutsAreKeptAndGoWithTheItem() throws {
        let store = CutoutStore(folder: folder)
        let id = UUID(), other = UUID()
        let photo = Data([1, 2, 3]), newPhoto = Data([4, 5, 6])
        XCTAssertEqual(found(store, id, photo), "neu")
        XCTAssertTrue(store.save(try png(), item: id, source: photo, ticket: store.ticket(id)))
        XCTAssertTrue(store.save(nil, item: other, source: photo, ticket: store.ticket(other)))
        XCTAssertEqual(found(CutoutStore(folder: folder), id, photo), "bild", "nach einem Neustart")
        XCTAssertEqual(found(CutoutStore(folder: folder), other, photo), "nein", "nicht noch einmal versuchen")
        XCTAssertEqual(found(store, id, photo), "bild")
        XCTAssertNotNil(store.remembered(id, key: "k"))
        XCTAssertNil(store.remembered(id, key: "anderes Foto"))
        // Neues Foto: neu rechnen, der alte Ausschnitt verschwindet.
        XCTAssertEqual(found(store, id, newPhoto, key: "k2"), "neu")
        store.save(try png(), item: id, source: newPhoto, ticket: store.ticket(id))
        XCTAssertEqual(found(CutoutStore(folder: folder), id, photo), "neu")
        store.forget(id)
        XCTAssertNil(store.remembered(id, key: "k2"))
        XCTAssertEqual(found(store, id, newPhoto, key: "k2"), "neu")
        XCTAssertEqual(found(store, other, photo), "nein", "andere Teile bleiben")
        store.removeAll()
        XCTAssertEqual(found(store, other, photo), "neu")
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }

    /// Wird das Teil gelöscht, während sein Ausschnitt entsteht, darf er danach nicht auf der Platte liegen.
    func testLateResultOfADeletedItemIsDropped() throws {
        let store = CutoutStore(folder: folder)
        let id = UUID(), photo = Data([7])
        let before = store.ticket(id)
        store.forget(id)
        XCTAssertFalse(store.save(try png(), item: id, source: photo, ticket: before))
        let again = store.ticket(id)
        store.removeAll()
        XCTAssertFalse(store.save(try png(), item: id, source: photo, ticket: again))
        XCTAssertEqual(found(store, id, photo), "neu")
        XCTAssertTrue(store.save(try png(), item: id, source: photo, ticket: store.ticket(id)), "wieder eingelesenes Teil")
    }

    func testLeftoversOfMissingItemsAreRemoved() throws {
        let first = CutoutStore(folder: folder)
        let kept = UUID(), gone = UUID(), photo = Data([9])
        for id in [kept, gone] { first.save(try png(), item: id, source: photo, ticket: first.ticket(id)) }
        first.keepOnly([])
        XCTAssertEqual(found(first, gone, photo), "bild", "eben erst entstanden")
        let later = CutoutStore(folder: folder)
        later.keepOnly([kept])
        XCTAssertEqual(found(CutoutStore(folder: folder), kept, photo), "bild")
        XCTAssertEqual(found(CutoutStore(folder: folder), gone, photo), "neu")
    }

    /// Jede Stelle, die ein Teil löscht, nimmt den Ausschnitt mit.
    func testEveryDeleteForgetsTheCutout() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        for name in ["StackView", "ItemResultView", "SellPlanView"] {
            guard let code = try? String(contentsOf: sources.appendingPathComponent("Views/" + name + ".swift"), encoding: .utf8) else {
                throw XCTSkip("Quelltext nicht lesbar")
            }
            let deletes = code.components(separatedBy: "context.delete(").count
            XCTAssertGreaterThan(deletes, 1, name)
            XCTAssertEqual(code.components(separatedBy: "CutoutStore.shared.forget(").count, deletes, name)
        }
        let profile = try String(contentsOf: sources.appendingPathComponent("Views/OtherViews.swift"), encoding: .utf8)
        XCTAssertTrue(profile.contains("CutoutStore.shared.removeAll()"), "„Alle Daten löschen“")
    }

    func testUnreadablePhotoKeepsTheRoundPicture() async {
        let store = CutoutStore(folder: folder)
        let id = UUID()
        let image = await CutoutMaker().cut(Data([0]), item: id, key: "k", side: 100, ticket: store.ticket(id), store: store)
        XCTAssertNil(image)
        XCTAssertEqual(found(store, id, Data([0])), "neu", "ein Fehler ist kein Urteil")
    }

    // MARK: Aufbau

    /// Groß steht, was etwas braucht; sonst das neueste.
    func testTheMostUrgentItemIsTheHero() {
        let dates: [Int: Date] = [1: Date(timeIntervalSince1970: 10), 2: Date(timeIntervalSince1970: 30), 3: Date(timeIntervalSince1970: 20)]
        func hero(_ items: [Int], needs: (Int) -> Bool) -> Int? {
            FreeStartPlan.hero(items, needs: needs, date: { dates[$0] ?? .distantPast })
        }
        XCTAssertEqual(hero([1, 2, 3], needs: { $0 == 3 }), 2)
        XCTAssertEqual(hero([1, 2, 3], needs: { _ in false }), 1, "nichts offen: das neueste")
        XCTAssertEqual(hero([1], needs: { _ in false }), 0)
        XCTAssertNil(hero([], needs: { _ in true }))
    }

    /// Der Betrag sagt, wofür er steht, und gibt sich nicht als Summe aus, solange ein Preis fehlt.
    @MainActor
    func testTotalSaysWhatItIs() {
        let many = T("free.count.many", 3)
        XCTAssertEqual(FreeWords.total(open: 3, sold: 1, money: "175 €"), T("free.total.all", many, "175 €"))
        XCTAssertEqual(FreeWords.total(open: 3, sold: 1, money: "175 €", pricesOpen: true), T("free.total.sofar", many, "175 €"))
        XCTAssertEqual(FreeWords.total(open: 3, sold: 1, money: nil), many)
        XCTAssertEqual(FreeWords.total(open: 1, sold: 0, money: "30 €"), T("free.count.one") + ", 30 €")
    }

    /// Kein Teil fällt weg, und kein Wort bricht in seiner Spalte.
    func testSmallItemsKeepEveryItem() {
        XCTAssertEqual(FreeStartPlan.columns(count: 0, width: 353, widest: 40), 0)
        XCTAssertEqual(FreeStartPlan.columns(count: 1, width: 353, widest: 40), 1)
        XCTAssertEqual(FreeStartPlan.columns(count: 11, width: 353, widest: 80), 3)
        XCTAssertEqual(FreeStartPlan.columns(count: 11, width: 353, widest: 130), 2, "langes Wort")
        XCTAssertEqual(FreeStartPlan.rows(Array(1...11), columns: 3).map(\.count), [3, 3, 3, 2])
        XCTAssertEqual(FreeStartPlan.rows(Array(1...11), columns: 3).flatMap { $0 }, Array(1...11))
        XCTAssertEqual(FreeStartPlan.rows([Int](), columns: 0).count, 0)
    }

    func testHeadlineAsksSizeThenPriceThenTheRest() {
        XCTAssertEqual(FreeStep.ask([.brand, .size], priceOpen: true), .size)
        XCTAssertEqual(FreeStep.ask([.brand], priceOpen: true), .price)
        XCTAssertEqual(FreeStep.ask([.brand, .category], priceOpen: false), .brand)
        XCTAssertNil(FreeStep.ask([], priceOpen: false))
    }

    // MARK: Seite eines Teils

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func focus(_ missing: MissingField? = nil, condition: Bool = false, brand: String? = nil, price: Bool = false,
                       asks: [DraftAsk] = []) -> DraftFocus {
        BoldDraftRule.focus(missing: missing, sizes: ["S", "M"], conditionUnsure: condition, brand: brand, priceOpen: price, asks: asks)
    }

    func testOneQuestionAtATime() {
        let shipping = DraftAsk(field: .shipping, value: "", boersen: [.vinted])
        XCTAssertEqual(focus(.size(shoes: false), condition: true, brand: "X", price: true, asks: [shipping]), .size(["S", "M"]))
        XCTAssertEqual(focus(condition: true, brand: "X", price: true), .condition)
        XCTAssertEqual(focus(brand: "X", price: true), .brand("X"))
        XCTAssertEqual(focus(price: true, asks: [shipping]), .price)
        XCTAssertEqual(focus(asks: [shipping]), .missing(shipping))
        XCTAssertEqual(focus(.dimensions("")), .dimensions)
        XCTAssertEqual(focus(.dimensions("40 cm")), .ready)
        XCTAssertEqual(focus(), .ready)
    }

    func testUnsureFactsAreAskedOnce() throws {
        var analysis = try demo()
        XCTAssertFalse(BoldDraftRule.conditionUnsure(analysis, confirmed: []))
        XCTAssertNil(BoldDraftRule.unsureBrand(analysis, confirmed: []))
        analysis.brandConfidence = "low"
        XCTAssertEqual(BoldDraftRule.unsureBrand(analysis, confirmed: []), "Lindholm Strick")
        XCTAssertNil(BoldDraftRule.unsureBrand(analysis, confirmed: ["brand"]))
        XCTAssertNil(BoldDraftRule.unsureBrand(analysis, confirmed: [FactPick.noneID(.brand)]))
        XCTAssertFalse(Selling.bulkConfirm(analysis, alreadyConfirmed: []).contains("brand"), "der Knopf bestätigt nichts Unsicheres")
        analysis.condition.grade = "new_with_tags"
        XCTAssertTrue(BoldDraftRule.conditionUnsure(analysis, confirmed: []), "neu mit Etikett, aber mit Mangel")
        XCTAssertFalse(BoldDraftRule.conditionUnsure(analysis, confirmed: ["condition"]))
    }

    /// Alles, was der Knopf bestätigt, steht vorher in der Zeile mit den Angaben.
    func testEverythingTheButtonConfirmsIsShown() throws {
        let analysis = PriceStep.withSize(try demo(), size: "M")
        let row = BoldFacts.make(analysis, confirmed: [])
        let shown = (row.title + " " + row.detail).lowercased()
        for fact in Selling.requiredFacts(analysis) where fact.id != "condition" {
            XCTAssertTrue(shown.contains(fact.value.lowercased()), fact.id)
        }
        XCTAssertTrue(shown.contains(analysis.condition.title.lowercased()))
        XCTAssertTrue(shown.contains(Selling.flawsText(analysis).lowercased()))
        XCTAssertFalse(row.checked)
        XCTAssertTrue(BoldFacts.make(analysis, confirmed: Selling.bulkConfirm(analysis, alreadyConfirmed: [])).checked)
    }

    /// Ohne festgelegten Preis sagt der Knopf es, und der Hinweis nennt, was fehlt.
    func testMissingPriceIsSaid() {
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: true, surfaceOn: false), T("result.cta.noPrice"))
        let ask = DraftAsk(field: .shipping, value: "", boersen: [.vinted])
        XCTAssertEqual(BoldDraftRule.gaps(asks: [ask], sizeOpen: true, priceOpen: true), [.size, .price, .shipping])
        XCTAssertEqual(BoldDraftRule.gaps(asks: [], sizeOpen: false, priceOpen: false), [])
        XCTAssertNil(BoldDraftRule.gapText([]))
        let text = BoldDraftRule.gapText([.size, .price]) ?? ""
        XCTAssertTrue(text.contains(BoerseAssistant.fieldName(.size)))
        XCTAssertTrue(text.contains(BoerseAssistant.fieldName(.price)))
        let four: [BoerseField] = [.size, .price, .shipping, .location]
        XCTAssertTrue((BoldDraftRule.gapText(four) ?? "").contains(BoerseAssistant.fieldName(.location)), "VoiceOver hört alles")
    }

    /// Über dem Knopf steht beim Namen, was fehlt, und wo man es ergänzt; die gerade gestellte Frage nicht doppelt.
    func testHintNamesWhatIsMissingAndWhere() {
        let size = BoerseAssistant.fieldName(.size), shipping = BoerseAssistant.fieldName(.shipping), zip = BoerseAssistant.fieldName(.location)
        XCTAssertNil(BoldDraftRule.gapHint([], focus: .ready))
        let asked = BoldDraftRule.gapHint([.size, .shipping, .location], focus: .size(["M"]))
        XCTAssertEqual(asked?.lead, T("draft.gap.also", shipping + ", " + zip))
        XCTAssertEqual(asked?.way, T("draft.gap.below"))
        let all = BoldDraftRule.gapHint([.size, .shipping], focus: .ready)
        XCTAssertEqual(all?.lead, T("draft.gap.names", size + ", " + shipping), "bewusst ohne Größe: fehlt trotzdem")
        let only = BoldDraftRule.gapHint([.size], focus: .size(["M"]))
        XCTAssertEqual(only?.lead, T("draft.gap.names", size))
        XCTAssertEqual(only?.way, T("draft.gap.go"))
    }

    /// Offenes steht als Zeile mit Zahl und Namen; der Knopf sagt „unvollständig“ und weiterhin, dass er bestätigt.
    func testOpenPointsAreARowAndTheButtonSaysIncomplete() {
        let fields: [BoerseField] = [.size, .shipping, .location]
        let row = BoldDraftRule.gapRow(fields, focus: .size(["M"]))
        XCTAssertEqual(row?.title, T("draft.gap.open", 2))
        XCTAssertEqual(row?.names, BoerseAssistant.fieldName(.shipping) + ", " + BoerseAssistant.fieldName(.location))
        // Viele: die ersten zwei und die Zahl der übrigen; VoiceOver hört alle.
        let many: [BoerseField] = [.size, .category, .brand, .shipping, .location]
        let first: String = BoerseAssistant.fieldName(.category) + ", " + BoerseAssistant.fieldName(.brand)
        XCTAssertEqual(BoldDraftRule.gapRow(many, focus: .size(["M"]))?.names, T("draft.gap.some", first, 2))
        XCTAssertEqual(BoldDraftRule.gapRow(many, focus: .size(["M"]))?.title, T("draft.gap.open", 4))
        XCTAssertTrue((BoldDraftRule.gapHint(many, focus: .size(["M"]))?.lead ?? "").contains(BoerseAssistant.fieldName(.location)))
        XCTAssertNil(BoldDraftRule.gapRow([.size], focus: .size(["M"])), "danach fragt schon die Überschrift")
        XCTAssertNil(BoldDraftRule.gapRow([], focus: .ready))
        XCTAssertEqual(BoldDraftRule.shareTitle("A", confirms: true, quiet: true, gaps: fields), T("draft.share.partConfirm"))
        XCTAssertEqual(BoldDraftRule.shareTitle("A", confirms: false, quiet: true, gaps: fields), T("draft.share.part"))
        XCTAssertEqual(BoldDraftRule.shareTitle("A", confirms: true, quiet: false, gaps: []), "A")
        XCTAssertEqual(BoldDraftRule.shareTitle("A", confirms: true, quiet: true, gaps: [.price]), "A", "„ohne Preis“ steht schon da")
    }

    /// Der leise Knopf passt in jeder Sprache in eine Zeile des kleinen iPhones und behält das Wort „bestätigen“.
    func testQuietButtonIsShortAndStillConfirms() throws {
        let font = UIFont.systemFont(ofSize: 17, weight: .medium)
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            let title = bundle.localizedString(forKey: "draft.share.partConfirm", value: "", table: nil)
            let confirm = bundle.localizedString(forKey: "facts.confirm", value: "", table: nil)
            XCTAssertFalse(confirm.isEmpty, language)
            XCTAssertTrue(title.hasPrefix(confirm), language + ": " + title)
            let width: CGFloat = (title as NSString).size(withAttributes: [.font: font]).width
            XCTAssertLessThan(width * 1.06, 335, language + ": " + title)
        }
    }

    /// Ein langes Wort macht die Überschrift kleiner, statt zu brechen.
    func testLongWordsShrinkTheHeadline() {
        XCTAssertEqual(WordWidth.fitting(34, widest: 200, width: 335), 34)
        let small = WordWidth.fitting(34, widest: 500, width: 335)
        XCTAssertLessThan(500 * small / 34 * 1.05, 335)
    }

    /// Die Überschrift nennt das Teil, der Schritt steht darunter.
    @MainActor
    func testHeadlineNamesTheItem() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        let content = StackRowContent(item: item, showPrice: true)
        let step = FreeStep.make(content, item: item, allSold: false)
        XCTAssertEqual(step.headline, content.title)
        XCTAssertNotNil(step.state)
        XCTAssertTrue(step.spoken.hasPrefix(content.title))
    }

    /// Die Startseite nennt nur den Schritt, zu dem der Knopf führt, auch wenn danach noch mehr fehlt.
    @MainActor
    func testStartNamesOnlyTheNextStep() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        let content = StackRowContent(item: item, showPrice: true)
        let step = FreeStep.make(content, item: item, allSold: false)
        XCTAssertEqual(FreeStep.ask([.brand, .size, .shipping], priceOpen: true), .size)
        XCTAssertEqual(FreeStep.ask([.brand, .shipping], priceOpen: true), .price)
        if content.isOpen, FreeStep.ask(MissingCount.fields(item), priceOpen: content.priceOpen) == .size {
            XCTAssertEqual(step.state, T("show.line.size"))
            XCTAssertEqual(step.button, T("size.question.add"))
        }
    }

    /// Der Pfeil über dem Knopf führt zur ersten Angabe, nach der noch nicht gefragt wird.
    func testGapRowLeadsToTheNextOpenDetail() {
        XCTAssertEqual(BoldDraftRule.gapTarget([.size, .shipping, .location], focus: .size(["M"])), .shipping)
        XCTAssertEqual(BoldDraftRule.gapTarget([.size, .shipping], focus: .ready), .size)
        XCTAssertNil(BoldDraftRule.gapTarget([.size], focus: .size(["M"])))
        XCTAssertNil(BoldDraftRule.gapTarget([], focus: .ready))
    }

    /// Solange eine Frage offen ist und etwas fehlt, ist die Antwort die Hauptsache, nicht der Knopf.
    func testShareStepsBackWhileSomethingIsMissing() {
        XCTAssertTrue(BoldDraftRule.sharesQuietly(focus: .size(["M"]), gaps: [.size]))
        XCTAssertFalse(BoldDraftRule.sharesQuietly(focus: .condition, gaps: []))
        XCTAssertFalse(BoldDraftRule.sharesQuietly(focus: .ready, gaps: [.size]), "bewusst ohne Größe")
    }

    func testSizesFitTheItem() throws {
        var analysis = try demo()
        XCTAssertEqual(SizeChoice.sizes(for: analysis), MissingField.letterSizes)
        analysis.itemGroup = "sneakers_shoes"
        analysis.item.title = "Sneaker"
        analysis.item.category = "Sneaker"
        XCTAssertEqual(SizeChoice.sizes(for: analysis), MissingField.shoeSizes)
        analysis.itemGroup = "jeans_trousers"
        analysis.item.title = "Jeans"
        analysis.item.category = "Jeans"
        XCTAssertNotEqual(SizeChoice.sizes(for: analysis), MissingField.letterSizes)
        XCTAssertNotEqual(SizeChoice.sizes(for: analysis), MissingField.shoeSizes)
    }

    func testSizeButtonsAreWideEnough() {
        XCTAssertEqual(SizeChoice.columns(6, widest: 30, width: 353, gap: 7), 6)
        XCTAssertEqual(SizeChoice.columns(13, widest: 24, width: 353, gap: 7), 7)
        for widest in stride(from: CGFloat(20), through: 120, by: 10) {
            let count = SizeChoice.columns(13, widest: widest, width: 335, gap: 5)
            let one: CGFloat = (335 - 5 * CGFloat(count - 1)) / CGFloat(count)
            XCTAssertTrue(count == 2 || widest * 1.06 + 8 <= one, "\(widest)")
        }
    }

    /// Der Knopf fragt nach, solange die Angaben noch nie ganz über ihm standen.
    func testFactsCountAsSeenOnlyAboveTheButton() {
        let facts = SeenFacts()
        facts.note(bar: 600)
        facts.note(row: 640, key: "a")
        XCTAssertFalse(facts.saw("a"))
        facts.note(row: 580, key: "a")
        XCTAssertTrue(facts.saw("a"))
        facts.note(row: 700, key: "a")
        XCTAssertTrue(facts.saw("a"), "einmal gesehen genügt")
        facts.note(row: 700, key: "b")
        XCTAssertFalse(facts.saw("b"), "neuer Wortlaut")
    }

    func testOnlyOwnWordsCountAsChanges() {
        let first = DraftEdits.originals([:], old: [:], new: ["vinted.title": "Pullover"])
        XCTAssertEqual(first, ["vinted.title": "Pullover"])
        let kept = DraftEdits.originals(first, old: ["vinted.title": "Pullover"], new: ["vinted.title": "Pulli"])
        XCTAssertEqual(kept, first)
        XCTAssertEqual(DraftEdits.changed(["vinted.title": "Pulli"], originals: kept), ["vinted.title": "Pulli"])
        XCTAssertEqual(DraftEdits.changed(["vinted.title": "Pullover"], originals: kept), [:])
    }

    func testNextStepNamesTheSizeFirst() {
        XCTAssertEqual(FreeLine.first([.brand, .category, .size]), .size)
        XCTAssertEqual(FreeLine.first([.brand, .color]), .brand)
        XCTAssertNil(FreeLine.first([]))
    }

    func testPictureKeepsItsShape() {
        let wide = CutoutPicture.fitted(CGSize(width: 480, height: 240), in: CGSize(width: 68, height: 56))
        XCTAssertEqual(wide.width, 68, accuracy: 0.01)
        XCTAssertEqual(wide.height, 34, accuracy: 0.01)
        XCTAssertEqual(CutoutPicture.fitted(.zero, in: CGSize(width: 68, height: 56)), .zero)
    }

    // MARK: Beispielteile

    /// Beispielteile heißen in allen acht Sprachen richtig, nirgends bleibt ein deutscher Name stehen.
    func testSampleNamesAreTranslated() throws {
        for sample in FreeSamples.few + FreeSamples.sold + FreeSamples.more {
            XCTAssertNotNil(FreeSamples.nameKeys[sample.title], sample.title)
        }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for (german, key) in FreeSamples.nameKeys {
                let name = bundle.localizedString(forKey: "sample.name." + key, value: "", table: nil)
                XCTAssertFalse(name.isEmpty, language + " " + key)
                XCTAssertEqual(name == german, language == "de", language + " " + name)
            }
        }
    }

    /// Jedes Beispielteil hat ein eigenes Bild und einen eigenen Namen; alle Dateien liegen bei und ihre Herkunft ist aufgeschrieben.
    func testEverySampleHasItsOwnPicture() throws {
        let samples = FreeSamples.few + FreeSamples.sold + FreeSamples.more
        let cutouts = samples.compactMap(\.cutout) + [FreeSamples.pullover]
        let pictures = samples.compactMap { $0.cutout ?? $0.photo } + [FreeSamples.pullover]
        XCTAssertEqual(pictures.count, samples.count + 1)
        XCTAssertEqual(Set(pictures).count, pictures.count, "kein Bild doppelt")
        XCTAssertEqual(Set(samples.map(\.title)).count, samples.count)
        let licences = try? String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/Samples/LIZENZEN.md"), encoding: .utf8)
        for name in cutouts {
            let data = try XCTUnwrap(FreeSamples.cutoutData(name), name)
            let image = try XCTUnwrap(UIImage(data: data)?.cgImage, name)
            let mask = try XCTUnwrap(CutoutMask(image), name)
            let clear = mask.alpha.filter { $0 < 128 }.count
            XCTAssertGreaterThan(clear * 20, mask.alpha.count, name + ": kein durchsichtiger Grund")
            if let licences { XCTAssertTrue(licences.contains(name + ".png"), name) }
        }
    }

    func testSampleSalesStayInThisMonth() throws {
        let calendar = Calendar.app
        for day in [1, 3, 28] {
            let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 12)))
            let sold = FreeSamples.soldDate(daysBack: 6, now: now)
            XCTAssertEqual(calendar.component(.month, from: sold), 12)
            XCTAssertLessThanOrEqual(sold, now)
        }
    }

    // MARK: Gescheiterte Auswertung

    func testOfflineKeepsThePhotoAndSaysWhatIsWrong() {
        let text = BoldFailureText(.analysis(.offline), keepsPhoto: true)
        XCTAssertEqual(text.title, T("failed.bold.offline"))
        XCTAssertEqual(text.lines, [T("failed.bold.kept"), T("show.failed.free")])
        XCTAssertTrue(text.offline)
        XCTAssertFalse(text.noItem)
        XCTAssertFalse(BoldFailureText(.analysis(.offline), keepsPhoto: false).lines.contains(T("failed.bold.kept")))
    }

    func testOtherErrorsNameTheirReason() {
        let server = BoldFailureText(.analysis(.server(retryable: true)), keepsPhoto: true)
        XCTAssertEqual(server.title, T("show.failed.title"))
        XCTAssertEqual(server.lines, [T("show.failed.server"), T("failed.bold.kept"), T("show.failed.free")])
        XCTAssertFalse(server.offline, "„Ohne Internet weiter“ stünde hier falsch")
    }

    /// Nur ohne eigene Auskunft des Dienstes heißt es „Kein Teil erkannt“ und „So klappt es“.
    func testNoItemShowsTheExample() {
        for tip in [T("result.none.body"), T("bargain.none.body")] {
            let none = BoldFailureText(.rejected(ScanRejection(title: T("result.none.title"), tip: tip)), keepsPhoto: false)
            XCTAssertTrue(none.noItem)
            XCTAssertFalse(none.hasNote)
            XCTAssertEqual(none.title, T("failed.bold.none"))
            XCTAssertEqual(none.lines, [tip, T("show.failed.free")])
        }
        let note = BoldFailureText(.rejected(ScanRejection(title: T("result.none.title"), tip: "Das ist ein Hund.")), keepsPhoto: false)
        XCTAssertTrue(note.hasNote)
        XCTAssertEqual(note.title, T("result.none.title"))
        XCTAssertEqual(note.lines.first, "Das ist ein Hund.")
    }

    /// „Kein Gratis-Teil gezählt“ steht schon im Satz selbst und kommt in keiner Gestaltung doppelt.
    func testIncompleteSaysOnlyOnceThatNothingIsUsedUp() {
        let reason = PhotoCore.ScanFailure.Reason.rejected(ScanRejection(title: T("scan.incomplete.title"), tip: T("scan.incomplete.body")))
        XCTAssertEqual(ScanFailedText.lines(reason), T("scan.incomplete.body"))
        let text = BoldFailureText(reason, keepsPhoto: false)
        XCTAssertEqual(text.lines, [T("scan.incomplete.body")])
        XCTAssertFalse(text.noItem)
    }

    func testExamplePhotosLeaveRoomForTheTips() {
        XCTAssertEqual(BoldFailurePage.tileHeight(screen: 667), 112)
        XCTAssertEqual(BoldFailurePage.tileHeight(screen: 912), 252)
        XCTAssertGreaterThanOrEqual(BoldFailurePage.tileHeight(screen: 812), 150)
    }
}
