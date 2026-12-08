import XCTest
@testable import GainPlate

/// GP-0227: Teil-A-Punkte mit Foto-Beleg (A14, A15, A17, A21) haben zugeordnete Fotos der Stufe 2.
final class Z2Gp0227BelegTeilATests: XCTestCase {
    private func list() throws -> [String: String] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var out: [String: String] = [:]
        for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") where line.hasPrefix("privat-") {
            let parts = line.split(separator: " ", maxSplits: 1)
            out[String(parts[0])] = parts.count > 1 ? String(parts[1]) : ""
        }
        return out
    }

    func testEveryAssignedPhotoExistsInStage2() throws {
        let photos = try list()
        XCTAssertEqual(Z2BelegShotsTeilA.belege.map(\.punkt), ["A14", "A15", "A17", "A21"])
        for beleg in Z2BelegShotsTeilA.belege {
            XCTAssertFalse(beleg.fotos.isEmpty, beleg.punkt)
            for name in beleg.fotos {
                let args = try XCTUnwrap(photos[name], "\(beleg.punkt): \(name) fehlt in screenshots.txt")
                XCTAssertTrue(args.contains("-newSurface YES") && args.contains("-surfaceStage2 YES"), "\(beleg.punkt): \(name)")
            }
        }
    }

    func testDataPageOpensDataRow() throws {
        let args = try XCTUnwrap(try list()["privat-s2-beleg-a-daten"])
        XCTAssertTrue(args.contains("-startTab profile") && args.contains("-npRow data"))
        XCTAssertEqual(NewProfileRows.Row(rawValue: "data"), .data)
    }

    func testSelectionCoversEveryAssignedPhoto() {
        let base = ["privat-s2-beleg-", "privat-s2-foto-ergebnis-"] + Z2BelegShotsTeilA.fotoAuswahl
        for beleg in Z2BelegShotsTeilA.belege {
            for name in beleg.fotos {
                XCTAssertTrue(base.contains { name.hasPrefix($0) }, name)
            }
        }
    }
}
