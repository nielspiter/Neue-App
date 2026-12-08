import XCTest
@testable import Wiederwert

/// WW-0120: Sicherung Teil für Teil, außerhalb des Hauptfadens; dieselbe Datei-Form wie bisher. Fester Zeitpunkt.
final class WW0120BackupStreamingTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    private func items(_ count: Int, photoBytes: Int) throws -> [ClosetItem] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return (0..<count).map { index in
            let item = ClosetItem(analysis: analysis, photo: Data(repeating: UInt8(index % 251), count: photoBytes), strategy: .fair)
            item.askingPrice = Double(index)
            item.scanPhotosData = Data(repeating: 7, count: photoBytes)
            return item
        }
    }

    func testStromGleichGanzeDatei() throws {
        let list = try items(3, photoBytes: 64)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("WW0120-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        try StackBackup.writeStreaming(list.map(StackBackup.Item.init), createdAt: now, to: url)
        let file = try StackBackup.decode(try Data(contentsOf: url))
        XCTAssertEqual(file, StackBackup.make(list, now: now), "gleiche Form wie `encode`")
    }

    func testFuenfhundertTeileImHintergrund() async throws {
        let list = try items(500, photoBytes: 4_096)
        let entries = list.map(StackBackup.Item.init)
        let url = try await StackBackup.writeTemporary(entries, now: now)
        defer { try? FileManager.default.removeItem(at: url) }
        let file = try await StackBackup.load(url)
        XCTAssertEqual(file.items.count, 500)
        XCTAssertEqual(file.items.last?.askingPrice, 499)
        XCTAssertEqual(file.items.first?.scanPhotosData?.count, 4_096)
    }

    func testLeererStapel() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("WW0120-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        try StackBackup.writeStreaming([], createdAt: now, to: url)
        XCTAssertEqual(try StackBackup.decode(try Data(contentsOf: url)).items, [])
    }

    func testLadeZustandUndTexte() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BackupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("busy = T(\"backup.making\")"))
        XCTAssertFalse(source.contains("try StackBackup.writeTemporary(items"), "nicht mehr im Hauptfaden")
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            for key in ["backup.making", "backup.reading", "backup.made"] {
                XCTAssertNotEqual(Bundle(path: path)!.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", key)
            }
        }
    }
}
