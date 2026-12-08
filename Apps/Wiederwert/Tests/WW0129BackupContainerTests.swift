import XCTest
import SwiftData
@testable import Wiederwert

/// WW-0129: Sicherung direkt aus dem Speicher der App, Teil für Teil im Hintergrund; eigener Fehlertext. Fester Zeitpunkt.
final class WW0129BackupContainerTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    @MainActor
    func testAusDemSpeicherImHintergrund() async throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        for index in 0..<50 {
            let item = ClosetItem(analysis: analysis, photo: Data(repeating: UInt8(index), count: 2_000), strategy: .fair)
            item.askingPrice = Double(index)
            item.createdAt = now.addingTimeInterval(Double(index))
            context.insert(item)
        }
        try context.save()
        let file = try await StackBackup.writeTemporary(container: container, now: now)
        defer { try? FileManager.default.removeItem(at: file) }
        let backup = try StackBackup.decode(try Data(contentsOf: file))
        XCTAssertEqual(backup.items.count, 50)
        XCTAssertEqual(backup.items.map(\.askingPrice), (0..<50).map(Double.init), "in der Reihenfolge der Erfassung")
        XCTAssertEqual(backup.items.first?.photo?.count, 2_000)
    }

    func testStromMitAuslassung() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("WW0129-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        try StackBackup.writeStreaming(count: 3, createdAt: now, to: url) { _ in nil }
        XCTAssertEqual(try StackBackup.decode(try Data(contentsOf: url)).items, [], "fehlende Teile ergeben trotzdem eine gültige Datei")
    }

    func testEigenerFehlertext() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BackupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("note = T(\"backup.makeFailed\")"), "Erstellen fragt nicht „Ist es eine Wiederwert-Sicherung?“")
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            XCTAssertNotEqual(bundle.localizedString(forKey: "backup.makeFailed", value: "__fehlt__", table: nil), "__fehlt__")
        }
    }
}
