import SwiftData
import XCTest
@testable import Restitu

/// Voller Speicher: Anlegen und Löschen melden es, und danach ist alles wie davor.
@MainActor
final class CaseStoreTests: XCTestCase {
    private struct Full: Error {}

    func testFailedSaveIsReportedAndChangesNothing() throws {
        let box = try ModelContainer(for: CaseFile.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = box.mainContext
        context.autosaveEnabled = false
        func count() throws -> Int { try context.fetchCount(FetchDescriptor<CaseFile>()) }
        let first = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 400")

        XCTAssertFalse(CaseStore.add([first], to: context, saving: { _ in throw Full() }))
        XCTAssertEqual(try count(), 0, "nicht gesichert, also auch nicht in der Liste")

        let second = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 400")
        XCTAssertTrue(CaseStore.add([second], to: context))
        XCTAssertEqual(try count(), 1)

        // Das Sichern der offenen Änderungen geht noch, das Löschen nicht mehr.
        var saves = 0
        XCTAssertFalse(CaseStore.remove([second], from: context, saving: { context in
            saves += 1
            if saves == 2 { throw Full() }
            try context.save()
        }))
        XCTAssertEqual(try count(), 1, "die Akte ist noch da")

        XCTAssertTrue(CaseStore.remove(try context.fetch(FetchDescriptor<CaseFile>()), from: context))
        XCTAssertEqual(try count(), 0)
        withExtendedLifetime(box) {}
    }
}
