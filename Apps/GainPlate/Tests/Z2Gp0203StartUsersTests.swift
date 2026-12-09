import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0203 (Messlatte A18): Bremse gegen neues Anwachsen des Einstiegs. Jede Seite, die in Stufe 2 erscheinen kann,
/// hat einen belegten Nutzer, und die Zahl der Seiten bleibt höchstens `Z2StartUsers.ceiling`.
final class Z2Gp0203StartUsersTests: XCTestCase {
    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    private func sourceFile(named name: String) -> URL? {
        guard let walker = FileManager.default.enumerator(at: sourcesURL, includingPropertiesForKeys: nil) else { return nil }
        for case let url as URL in walker where url.lastPathComponent == name { return url }
        return nil
    }

    private var stage2IDs: [String] { Z2StartUsers.stage2PageIDs(NewQuestionnaire.questions.map(\.id)) }

    func testEveryStage2PageHasAUser() {
        for id in stage2IDs {
            XCTAssertNotNil(Z2StartUsers.users[id], "Einstieg: Seite \(id) ohne Nutzer in Z2StartUsers")
        }
    }

    func testNamedFileReallyReadsTheAnswer() throws {
        for (id, user) in Z2StartUsers.users {
            let url = try XCTUnwrap(sourceFile(named: user.file), "\(id): Datei \(user.file) fehlt")
            let text = try String(contentsOf: url, encoding: .utf8)
            XCTAssertTrue(text.contains(user.needle), "\(id): \(user.file) enthält „\(user.needle)“ nicht")
            XCTAssertFalse(user.purpose.isEmpty, id)
        }
    }

    func testNoStaleEntries() {
        let all = Set(NewQuestionnaire.questions.map(\.id))
        for id in Z2StartUsers.users.keys {
            XCTAssertTrue(all.contains(id), "Z2StartUsers nennt \(id), die Seite gibt es nicht mehr")
            XCTAssertFalse(Z2StartTrim.pageIDs.contains(id), "\(id) ist in Stufe 2 ausgeblendet und gehört nicht hierher")
        }
    }

    func testStage2PageCountStaysUnderTheCeiling() {
        XCTAssertLessThanOrEqual(stage2IDs.count, Z2StartUsers.ceiling,
                                 "Einstieg Stufe 2 hat \(stage2IDs.count) Seiten, Obergrenze \(Z2StartUsers.ceiling)")
        XCTAssertEqual(Set(stage2IDs).count, stage2IDs.count, "Seiten-Kennungen doppelt")
    }

    func testTrimmedPagesAreNotCounted() {
        XCTAssertEqual(Z2StartUsers.stage2PageIDs(["a", "b", "c"], trimmed: ["b"]), ["a", "c"])
        for id in Z2StartTrim.pageIDs {
            XCTAssertFalse(stage2IDs.contains(id), id)
        }
    }
}
