import XCTest
@testable import GainPlate

/// GP-0212: Teil B der Messlatte (B1.1, B1.3, B1.4) hat zugeordnete Fotos der Stufe 2 in `screenshots.txt`.
final class Z2Gp0212BelegTeilBTests: XCTestCase {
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

    func testEveryAssignedPhotoExistsWithItsArguments() throws {
        let photos = try list()
        XCTAssertEqual(Z2BelegShotsTeilB.belege.map(\.punkt), ["B1.1", "B1.2", "B1.3", "B1.4"])
        for beleg in Z2BelegShotsTeilB.belege {
            XCTAssertFalse(beleg.fotos.isEmpty, beleg.punkt)
            for name in beleg.fotos {
                let args = try XCTUnwrap(photos[name], "\(beleg.punkt): \(name) fehlt in screenshots.txt")
                XCTAssertTrue(args.contains("-surfaceStage2 YES"), "\(beleg.punkt): \(name) nicht in Stufe 2")
                for arg in beleg.pflichtArgumente {
                    XCTAssertTrue(args.contains(arg), "\(beleg.punkt): \(name) ohne \(arg)")
                }
            }
        }
    }

    func testSelectionCoversEveryAssignedPhoto() {
        for beleg in Z2BelegShotsTeilB.belege where beleg.punkt != "B1.1" {
            for name in beleg.fotos {
                XCTAssertTrue(Z2BelegShotsTeilB.fotoAuswahl.contains { name.hasPrefix($0) }, name)
            }
        }
    }
}
