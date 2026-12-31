import CoreGraphics
import PhotoCore
import UIKit
import XCTest
@testable import Wiederwert

/// Neue Gestaltung der Startseite (`LookVariant.bold`): Schalter, Urteil über Ausschnitte, Ablage und Löschen, Reihenfolge, Beispielteile.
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

    func testLargeTypeAndNarrowPhonesKeepTheOldPage() {
        XCTAssertTrue(FreeStartPlan.isUsed(.bold, largeType: false, width: 375))
        XCTAssertFalse(FreeStartPlan.isUsed(.classic, largeType: false, width: 420))
        XCTAssertFalse(FreeStartPlan.isUsed(.bold, largeType: true, width: 420))
        XCTAssertFalse(FreeStartPlan.isUsed(.bold, largeType: false, width: 320))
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

    func testOpenItemsAlwaysComeBeforeSoldOnes() {
        XCTAssertEqual(FreeStartPlan.blocks(open: 12, sold: 2), [.hero, .others, .sold])
        XCTAssertEqual(FreeStartPlan.blocks(open: 3, sold: 2), [.hero, .others, .sold])
        XCTAssertEqual(FreeStartPlan.blocks(open: 1, sold: 0), [.hero])
        XCTAssertEqual(FreeStartPlan.blocks(open: 0, sold: 2), [], "nur Verkauftes: Liste")
        XCTAssertEqual(FreeStartPlan.style(open: 1, short: false), .single)
        XCTAssertEqual(FreeStartPlan.style(open: 3, short: true), .tiles)
        XCTAssertEqual(FreeStartPlan.style(open: 4, short: true), .rows)
        XCTAssertEqual(FreeStartPlan.style(open: 5, short: false), .tiles)
        XCTAssertEqual(FreeStartPlan.style(open: 6, short: false), .rows)
        XCTAssertEqual(FreeStartPlan.hero([1, 2, 3]) { $0 == 2 }, 1)
        XCTAssertEqual(FreeStartPlan.hero([1, 2, 3]) { _ in false }, 0)
        XCTAssertNil(FreeStartPlan.hero([Int]()) { _ in true })
    }

    /// Über der Suchleiste endet eine ganze Zeile.
    func testRowsEndAtTheSearchBar() {
        for space in stride(from: CGFloat(140), through: 620, by: 5) {
            let height = FreeStartPlan.rowHeight(space: space, count: 20)
            XCTAssertGreaterThanOrEqual(height, 64)
            XCTAssertLessThanOrEqual(height, 100)
            let rows = space / height
            XCTAssertEqual(rows, rows.rounded(), accuracy: 0.001, "\(space)")
        }
        XCTAssertEqual(FreeStartPlan.rowHeight(space: 400, count: 3), 76, "alles passt")
        XCTAssertEqual(FreeStartPlan.rowHeight(space: -40, count: 20), 76, "noch nicht gemessen")
        XCTAssertEqual(FreeStartPlan.rowHeight(space: 400, count: 0), 76)
    }

    func testStripShowsTheSameSalesAsItsSum() throws {
        let calendar = Calendar.app
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 12)))
        func sale(_ price: Double, _ day: Int, month: Int = 12, sold: Bool = true) -> ClosetItem {
            let item = ClosetItem(restoringID: UUID())
            item.stage = sold ? .done : .listed
            item.soldPrice = price
            item.soldAt = calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 9))
            return item
        }
        let items = [sale(55, 18), sale(28, 20), sale(99, 30, month: 11), sale(70, 22, sold: false)]
        let shown = FreeStartPlan.soldThisMonth(items, now: now)
        XCTAssertEqual(shown.map(\.soldPrice), [28, 55], "neueste zuerst")
        XCTAssertEqual(shown.map(\.soldPrice).reduce(0, +), Selling.periodEarnings(items, period: .month, now: now).revenue)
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
