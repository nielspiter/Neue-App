import XCTest
@testable import GainPlate

/// GP-0199: Die acht Pflicht-Belegfotos der neuen Oberfläche sind in `screenshots.txt` vorhanden (außer Foto 2, das den
/// Kern-Schalter für die Kamera braucht), und `-npRow` wirkt nur im Fotolauf.
final class Z2Gp0199BelegShotsTests: XCTestCase {
    private func list() throws -> [String: String] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var out: [String: String] = [:]
        for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") where !line.hasPrefix("#") {
            let parts = line.split(separator: " ", maxSplits: 1)
            if parts.count == 2 { out[String(parts[0])] = String(parts[1]) }
        }
        return out
    }

    func testEveryRequiredPhotoExistsInStage2() throws {
        let photos = try list()
        XCTAssertEqual(Z2BelegShots.pflichtfotos.map(\.nummer), Array(1...8))
        for item in Z2BelegShots.pflichtfotos where item.nummer != 2 {
            XCTAssertFalse(item.fotos.isEmpty, "Belegfoto \(item.nummer) ohne Foto")
            for prefix in item.fotos {
                let hits = photos.filter { $0.key.hasPrefix(prefix) }
                XCTAssertFalse(hits.isEmpty, "Belegfoto \(item.nummer): \(prefix) fehlt in screenshots.txt")
                for (name, args) in hits {
                    XCTAssertTrue(args.contains("-newSurface YES") && args.contains("-surfaceStage2 YES"),
                                  "\(name) zeigt nicht die neue Oberfläche, Stufe 2")
                }
            }
        }
    }

    func testProfileRowOnlyInPhotoRun() {
        let d = UserDefaults(suiteName: "z2gp0199-" + UUID().uuidString)!
        d.set("subscription", forKey: Z2BelegShots.rowKey)
        XCTAssertNil(Z2BelegShots.profileRow(defaults: d), "ohne -shotStage nie")
        d.set("2", forKey: "shotStage")
        XCTAssertEqual(Z2BelegShots.profileRow(defaults: d), .subscription)
        d.set("gibtsnicht", forKey: Z2BelegShots.rowKey)
        XCTAssertNil(Z2BelegShots.profileRow(defaults: d))
    }

    func testSubscriptionPageNamesCancelling() {
        XCTAssertTrue(T("np13.sub.manage").lowercased().contains("kündigen") || T("np13.sub.manage").lowercased().contains("cancel"))
    }
}
