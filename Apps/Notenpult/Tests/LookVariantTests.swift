import PhotoCore
import UIKit
import XCTest
@testable import Notenpult

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Auswahl der Notenzeilen und die Lage von Zahl, Note und Treppe.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(DataEraser.keys.contains(LookVariant.storageKey), "„Alles löschen“ setzt die Wahl zurück")
    }

    // MARK: Welche Zeilen

    private func part(_ id: UUID, _ rows: Int, _ height: CGFloat = 40) -> BoardPart {
        BoardPart(id: id, heights: Array(repeating: height, count: rows), count: rows)
    }

    func testTodayComesFirstAndNeighboursFillTheRest() {
        let a = UUID(), b = UUID(), c = UUID()
        // Air: eine Zeile davor, der ganze Abschnitt, zwei danach.
        let air = PultBoard.groups(before: part(a, 2), today: part(b, 2), after: part(c, 2), limit: 240)
        XCTAssertEqual(air.map(\.id), [a, b, c])
        XCTAssertEqual(air.map(\.rows), [1..<2, 0..<2, 0..<2])
        XCTAssertTrue(air[0].isOpenTop)
        XCTAssertFalse(air[0].isOpenBottom)
        // SE: Für die Zeilen danach fehlt der Platz.
        let small = PultBoard.groups(before: part(a, 2), today: part(b, 2), after: part(c, 2), limit: 140)
        XCTAssertEqual(small.map(\.id), [a, b])
        // Am Anfang des Stücks gibt es kein Davor.
        XCTAssertEqual(PultBoard.groups(before: nil, today: part(b, 2), after: part(c, 4), limit: 400).map(\.rows), [0..<2, 0..<3])
    }

    /// Klavier und Partitur: hohe Zeilen, darum weniger; passt keine, bleibt die bisherige Seite.
    func testTallRowsMeanFewerOrNone() {
        let a = UUID(), b = UUID(), c = UUID()
        let one = PultBoard.groups(before: part(a, 2, 110), today: part(b, 3, 110), after: part(c, 2, 110), limit: 230)
        XCTAssertEqual(one, [BoardGroup(id: b, rows: 0..<2, count: 3)])
        XCTAssertTrue(one[0].isOpenBottom)
        XCTAssertTrue(PultBoard.groups(before: nil, today: part(b, 1, 300), after: nil, limit: 230).isEmpty)
    }

    func testNeverHigherThanTheLimitAndNeverMoreThanFiveRows() {
        let a = UUID(), b = UUID(), c = UUID()
        for limit in stride(from: CGFloat(40), through: 420, by: 20) {
            for height in [CGFloat(30), 44, 80] {
                for rows in 1...8 {
                    let groups = PultBoard.groups(before: part(a, 2, height), today: part(b, rows, height), after: part(c, 3, height), limit: limit)
                    let count = groups.map(\.rows.count).reduce(0, +)
                    let inner: CGFloat = groups.map { CGFloat($0.rows.count - 1) * PultBoard.rowGap }.reduce(0, +)
                    let used: CGFloat = CGFloat(count) * height + inner + CGFloat(max(0, groups.count - 1)) * PultBoard.groupGap
                    XCTAssertLessThanOrEqual(used, limit)
                    XCTAssertLessThanOrEqual(count, PultBoard.most)
                }
            }
        }
    }

    /// Wechselt der Abschnitt mitten in einer Zeile, steht sie nicht zweimal da.
    func testSharedRowIsShownOnce() {
        let staves = SheetStaves(systems: [0...0.45, 0.55...1], left: 0.05, right: 0.95)
        let today = PhotoArea(pageIndex: 0, top: 0.3, bottom: 0.5)
        XCTAssertEqual(PultBoard.ownRows(staves, PhotoArea(pageIndex: 0, top: 0.2, bottom: 0.4), hiding: today), 0..<1)
        XCTAssertEqual(PultBoard.ownRows(staves, PhotoArea(pageIndex: 0, top: 0.4, bottom: 0.6), hiding: today), 1..<2)
        XCTAssertEqual(PultBoard.ownRows(staves, PhotoArea(pageIndex: 1, top: 0.4, bottom: 0.6), hiding: today), 0..<2, "andere Seite")
        XCTAssertTrue(PultBoard.ownRows(staves, PhotoArea(pageIndex: 0, top: 0.3, bottom: 0.5), hiding: today).isEmpty)
    }

    func testBarsWithoutPhoto() {
        XCTAssertEqual([1, 4, 5, 8, 9].map { PultBoard.rows(ofBars: $0) }, [1, 1, 2, 2, 3])
        var piece = Piece.manual(title: "Menuett", bars: 32, timeSignature: "3/4", target: 112)
        XCTAssertEqual(BoardSource.of(piece, piece.sections[1]), .bars)
        // Ein Blatt ohne markierte Takte ändert daran nichts.
        piece.photoFiles = ["a.jpg"]
        XCTAssertEqual(BoardSource.of(piece, piece.sections[1]), .bars)
        piece.sections[0].area = PhotoArea(pageIndex: 0, top: 0.1, bottom: 0.3)
        XCTAssertEqual(BoardSource.of(piece, piece.sections[0]), .photos)
        XCTAssertEqual(BoardSource.of(piece, piece.sections[1]), .none, "dieser Abschnitt ist nicht markiert")
    }

    /// Das Beispielblatt ist sicher zu lesen; das schiefe Foto nicht, dann bleibt die bisherige Seite.
    func testExampleSheetGivesRowsAndTiltedPhotoDoesNot() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        var piece = ready.piece
        let store = PieceStore(folder: folder)
        store.attachPhotos(ready.photos, to: &piece)
        let near = Array(piece.sections[0...2])
        let crops = await store.boardCrops(piece, near, atOnce: false)
        XCTAssertEqual(crops.count, 3)
        XCTAssertEqual(store.knownCrops(piece, near).count, 3, "gemerkt für das nächste Mal")
        var parts: [BoardPart] = []
        for section in near {
            let picture = try XCTUnwrap(crops[section.id])
            XCTAssertNotNil(picture.page)
            let area: PhotoArea? = section.id == near[1].id ? nil : near[1].area
            parts.append(try XCTUnwrap(PultBoard.part(of: section, picture.size, picture.staves, hiding: area, width: 420, margin: 24)))
        }
        XCTAssertEqual(parts.map(\.heights.count), [2, 2, 2])
        let groups = PultBoard.groups(before: parts[0], today: parts[1], after: parts[2], limit: 230)
        XCTAssertEqual(try XCTUnwrap(groups.first { $0.id == near[1].id }).rows, 0..<2)

        let tilted = try XCTUnwrap(DemoContent.hardPhoto("tilted"))
        let hard = SheetStraightener.prepare([tilted], piece: DemoContent.etude(now: Date(), practiced: true))
        let section = hard.piece.sections[1]
        let crop = SheetPicture(try XCTUnwrap(SectionCrop.crop(hard.photos[0], try XCTUnwrap(section.area))))
        XCTAssertNil(PultBoard.part(of: section, crop.size, crop.staves, width: 420, margin: 24))
    }

    // MARK: Zahl, Note und Treppe

    func testNumberNoteAndStairsNeverTouch() {
        // SE, Air und ein schmaleres Gerät; die Zahl auch dreistellig, das Wort auch auf Polnisch.
        let cases: [(size: CGSize, number: CGSize, note: CGFloat)] = [
            (CGSize(width: 327, height: 132), CGSize(width: 173, height: 49), 40),
            (CGSize(width: 327, height: 132), CGSize(width: 213, height: 49), 40),
            (CGSize(width: 372, height: 176), CGSize(width: 198, height: 62.5), 48),
            (CGSize(width: 345, height: 176), CGSize(width: 248, height: 62.5), 48),
            (CGSize(width: 372, height: 230), CGSize(width: 198, height: 62.5), 48)
        ]
        for item in cases {
            for count in [1, 2, 3, 6, 13, 15, 30, 53] {
                for current in 0..<count {
                    let name = "\(item.size), \(count) Stufen, \(current)"
                    let plan = StairsPlan(count: count, current: current, size: item.size, number: item.number, note: item.note, targetWidth: 50)
                    let g = StairsPlan.geometry(count, CGSize(width: item.size.width, height: plan.height), plan.note)
                    XCTAssertTrue(StairsPlan.isClear(g, top: plan.top, current: current, number: item.number), name)
                    let note = StairsPlan.box(g, top: plan.top, step: current)
                    XCTAssertGreaterThanOrEqual(note.minY, -0.01, name)
                    XCTAssertGreaterThanOrEqual(note.height, 25, name)
                    let target = CGRect(x: item.size.width - 50, y: plan.targetY, width: 50, height: StairsPlan.label)
                    XCTAssertFalse(target.intersects(note), name)
                    XCTAssertFalse(target.intersects(CGRect(origin: .zero, size: item.number)), name)
                    XCTAssertLessThanOrEqual(plan.startY + StairsPlan.label, item.size.height + 0.01, name)
                }
            }
        }
    }

    func testTargetStandsAboveTheLastStepUntilTheNoteIsThere() {
        let size = CGSize(width: 372, height: 176), number = CGSize(width: 198, height: 62.5)
        XCTAssertTrue(StairsPlan(count: 15, current: 3, size: size, number: number, note: 48, targetWidth: 50).isTargetAbove)
        XCTAssertFalse(StairsPlan(count: 15, current: 14, size: size, number: number, note: 48, targetWidth: 50).isTargetAbove)
    }

    /// SE und Air: Auch mit zweizeiligem Titel bleibt Platz für wenigstens eine Zeile.
    func testRoomForNotes() {
        XCTAssertGreaterThanOrEqual(PultBoard.limit(height: 589, head: 44, isSmall: true, scale: 1), 3 * 38 + 10)
        XCTAssertGreaterThanOrEqual(PultBoard.limit(height: 589, head: 73, isSmall: true, scale: 1), 2 * 38 + 2)
        XCTAssertGreaterThanOrEqual(PultBoard.limit(height: 767, head: 44, isSmall: false, scale: 1), 5 * 42 + 20)
    }

    func testPieceWithoutPhotoLiesOnTheStandForTheShots() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        store.seedDemo(variant: "second")
        XCTAssertEqual(store.todayPiece?.isExample, false)
        XCTAssertEqual(store.todayPiece?.nextSection?.fromBar, 9)
    }

    // MARK: Alles sauber

    func testFinishedSectionsSayNameBarsAndTempo() {
        let piece = DemoContent.etude(now: Date(), practiced: true)
        let named = piece.sections[1]
        XCTAssertEqual(PultGeschafft.words(named).name, T("demo.s2"))
        XCTAssertNotNil(PultGeschafft.words(named).bars)
        XCTAssertTrue(PultGeschafft.spoken(named).contains("\(named.state.currentBpm)"))
        let bare = Piece.manual(title: "Menuett", bars: 32, timeSignature: "3/4", target: 112).sections[0]
        XCTAssertEqual(PultGeschafft.words(bare).name, bare.title)
        XCTAssertNil(PultGeschafft.words(bare).bars, "ohne Namen stehen die Takte nicht zweimal da")
    }
}
