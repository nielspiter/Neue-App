import XCTest
import SwiftData
@testable import Wiederwert

/// WW-0157: Sicherung einlesen Teil für Teil, ohne die ganze Datei auf einmal zu dekodieren. Fester Zeitpunkt.
final class WW0157BackupScanTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    private func items(_ count: Int) -> [ClosetItem] {
        (0..<count).map { index in
            let item = ClosetItem(restoringID: UUID())
            // Zeichen, die einen einfachen Durchlauf verwirren könnten.
            item.title = "Jacke \"rot\" [neu] {x} \\ Teil \(index)"
            item.createdAt = now.addingTimeInterval(Double(index))
            item.photo = Data(repeating: UInt8(index % 255), count: 1_000)
            return item
        }
    }

    func testGleicheTeileWieDecodeAusBeidenSchreibwegen() throws {
        let file = StackBackup.make(items(7), now: now)
        // Weg 1: JSONEncoder (Schlüssel in beliebiger Reihenfolge).
        let encoded = try StackBackup.encode(file)
        let scan1 = try StackBackup.scan(encoded)
        XCTAssertEqual(try scan1.items.map { try StackBackup.item(in: encoded, range: $0) }, file.items)
        // Weg 2: Teil für Teil geschrieben (Kopf vorn, `items` hinten).
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        defer { try? FileManager.default.removeItem(at: url) }
        try StackBackup.writeStreaming(file.items, createdAt: now, to: url)
        let streamed = try Data(contentsOf: url)
        let scan2 = try StackBackup.scan(streamed)
        XCTAssertEqual(try scan2.items.map { try StackBackup.item(in: streamed, range: $0) }, file.items)
    }

    func testKopfWirdGeprueft() throws {
        XCTAssertThrowsError(try StackBackup.scan(Data("{\"app\":\"Andere\",\"version\":1,\"createdAt\":0,\"items\":[]}".utf8))) {
            XCTAssertEqual($0 as? StackBackup.Failure, .unreadable)
        }
        XCTAssertThrowsError(try StackBackup.scan(Data("{\"items\":[],\"app\":\"Wiederwert\",\"version\":99}".utf8))) {
            XCTAssertEqual($0 as? StackBackup.Failure, .tooNew, "Kopf auch hinter den Teilen")
        }
        XCTAssertThrowsError(try StackBackup.scan(Data("kein json".utf8)))
        XCTAssertThrowsError(try StackBackup.scan(Data("{\"app\":\"Wiederwert\",\"version\":1,\"items\":[{\"id\":".utf8)))
        XCTAssertEqual(try StackBackup.scan(Data("{\"app\":\"Wiederwert\",\"version\":1,\"items\":[]}".utf8)).items.count, 0)
    }

    func testEinlesenUeberDenSpeicher() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = StackBackup.make(items(25), now: now)
        let json = folder.appendingPathComponent("s.json")
        try StackBackup.writeStreaming(file.items, createdAt: now, to: json)
        let container = try ModelContainer(for: ClosetItem.self,
                                           configurations: ModelConfiguration(url: folder.appendingPathComponent("t.store")))
        let first = try await StackBackup.read(json, container: container)
        XCTAssertEqual(first, StackBackup.Outcome(added: 25, skipped: 0))
        let second = try await StackBackup.read(json, container: container)
        XCTAssertEqual(second, StackBackup.Outcome(added: 0, skipped: 25))
        let titles = try ModelContext(container).fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt)])).map(\.title)
        XCTAssertEqual(titles, file.items.map(\.title))
    }
}
