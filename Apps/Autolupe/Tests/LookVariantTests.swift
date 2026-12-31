import CoreGraphics
import PhotoCore
import XCTest
@testable import Autolupe

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, der Stand je Kachel und die Maße der Tafel.
@MainActor
final class LookVariantTests: XCTestCase {
    private let fixedNow = Date(timeIntervalSince1970: 1_797_000_000)

    private func store() -> GarageStore {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        addTeardownBlock { _ = try? FileManager.default.removeItem(at: folder) }
        return GarageStore(directory: folder)
    }

    /// Das erste Beispiel-Auto: Riss am rechten Kotflügel, sonst alles beurteilt.
    private func complete() -> Inspection {
        DemoData.examples(now: fixedNow)[0].inspection(started: fixedNow)
    }

    private func mark(_ station: StationID, _ inspection: Inspection) -> StationTile.Mark {
        StationTile(station, in: inspection).mark
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeletingEverythingRestoresTheCurrentLook() {
        let defaults = UserDefaults.standard
        defaults.set(LookVariant.bold.rawValue, forKey: LookVariant.storageKey)
        defer { defaults.removeObject(forKey: LookVariant.storageKey) }
        store().deleteAll()
        XCTAssertNotEqual(defaults.string(forKey: LookVariant.storageKey), LookVariant.bold.rawValue)
    }

    func testCompleteWalkShowsFindingsAndChecks() {
        let inspection = complete()
        let tile = StationTile(.fenderFR, in: inspection)
        XCTAssertEqual(tile.mark, .found([T("kind.crack"), T("kind.scratch")]), "der wichtigste Fund zuerst")
        XCTAssertEqual(tile.tag, T("kind.crack") + ", " + T("kind.scratch"))
        XCTAssertTrue(tile.spoken.contains(T("kind.crack")))
        XCTAssertTrue(tile.spoken.contains(StationID.fenderFR.title))
        for station in StationID.allCases where station != .fenderFR {
            XCTAssertEqual(mark(station, inspection), .clear, station.rawValue)
        }
    }

    func testDismissedFindingIsNotNamed() {
        var inspection = complete()
        for index in inspection.findings.indices { inspection.findings[index].dismissed = true }
        XCTAssertEqual(mark(.fenderFR, inspection), .clear)
        XCTAssertNil(StationTile(.fenderFR, in: inspection).tag)
    }

    func testHalfWalkHasExactlyOneNextStation() {
        var inspection = complete()
        let open: [StationID] = Array(StationID.allCases.dropFirst(6))
        for station in open { inspection.update(station) { $0 = StationRecord(station: station) } }
        XCTAssertEqual(mark(.sideL, inspection), .next)
        for station in open where station != .sideL { XCTAssertEqual(mark(station, inspection), .open, station.rawValue) }
        inspection.update(.sideL) { $0.skipped = true }
        XCTAssertEqual(mark(.sideL, inspection), .open, "Übersprungenes bleibt offen")
        XCTAssertEqual(mark(.fenderFL, inspection), .next)
    }

    func testUncheckedNeverLooksDone() {
        var inspection = complete()
        inspection.update(.tires) {
            $0.treadFrontMm = nil
            $0.treadRearMm = nil
        }
        let tile = StationTile(.tires, in: inspection)
        XCTAssertEqual(tile.mark, .unchecked)
        XCTAssertNil(tile.tag)
        XCTAssertTrue(tile.spoken.contains(T("state.unchecked")))
        XCTAssertFalse(tile.spoken.contains(T("state.clear")))
    }

    func testReadingsAreNamedWithoutAFinding() {
        var inspection = complete()
        inspection.update(.interior) { $0.warningLights = ["Öldruck"] }
        inspection.update(.tires) { $0.treadFrontMm = 1 }
        XCTAssertEqual(mark(.interior, inspection), .found([T("kind.warning_light")]))
        XCTAssertEqual(mark(.tires, inspection), .found([T("kind.tire")]))
    }

    /// Alle Kacheln groß genug zum Tippen, und die Tafel geht genau auf: SE, gängige Größe, Air.
    func testBoardFitsAndStaysTappable() {
        let screens: [(CGFloat, CGFloat)] = [(355, 580), (373, 700), (400, 765)]
        for (width, screen) in screens {
            let height = BoardSizes.height(screen: screen)
            let sizes = BoardSizes(area: CGSize(width: width, height: height), gap: 6)
            for size in [sizes.outer, sizes.middle, sizes.inner] {
                XCTAssertGreaterThanOrEqual(size.height, 44)
                XCTAssertGreaterThanOrEqual(size.width, 44)
            }
            let rows: CGFloat = 2 * sizes.outer.height + sizes.middle.height + sizes.inner.height + 18
            XCTAssertEqual(rows, height, accuracy: 0.5)
            XCTAssertEqual(3 * sizes.outer.width + 12, width, accuracy: 0.5)
            XCTAssertEqual(4 * sizes.inner.width + 18, width, accuracy: 0.5)
        }
        XCTAssertLessThan(BoardSizes.height(screen: 580), BoardSizes.height(screen: 765))
    }
}
