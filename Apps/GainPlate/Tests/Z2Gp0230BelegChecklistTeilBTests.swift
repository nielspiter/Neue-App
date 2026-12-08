import XCTest
@testable import GainPlate

/// GP-0230: Prüfliste für die Teil-B-Fotos. Jedes Foto aus `Z2BelegShotsTeilB` hat entweder eine Liste oder steht
/// begründet ohne; jeder Schlüssel steht in DE und EN und wird vom Code gezeigt (direkt oder über `Stage2Wording`).
final class Z2Gp0230BelegChecklistTeilBTests: XCTestCase {
    private var appURL: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func sources(excluding name: String) throws -> String {
        let root = appURL.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return "" }
        var all = ""
        for case let url as URL in walker where url.pathExtension == "swift" && url.lastPathComponent != name {
            all += try String(contentsOf: url, encoding: .utf8)
        }
        return all
    }

    func testEveryTeilBPhotoIsCovered() {
        let fotos = Set(Z2BelegShotsTeilB.belege.flatMap { $0.fotos })
        let listed = Set(Z2BelegChecklistTeilB.mussZeigen.keys).union(Z2BelegChecklistTeilB.darfNichtZeigen.keys)
        XCTAssertEqual(listed.union(Z2BelegChecklistTeilB.ohneListe), fotos)
        XCTAssertTrue(listed.isDisjoint(with: Z2BelegChecklistTeilB.ohneListe))
        for (name, keys) in Z2BelegChecklistTeilB.mussZeigen { XCTAssertFalse(keys.isEmpty, name) }
    }

    func testKeysExistInBothLanguages() throws {
        for lang in ["de", "en"] {
            let text = try String(contentsOf: appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for (name, keys) in Z2BelegChecklistTeilB.mussZeigen {
                for key in keys { XCTAssertTrue(text.contains("\"\(key)\" = "), "\(name): \(key) fehlt in \(lang)") }
            }
        }
    }

    func testKeysAreShownByTheCode() throws {
        let code = try sources(excluding: "Z2BelegChecklistTeilB.swift")
        let titleKeys = Set(NewEntryChoice.allCases.map { $0.titleKey })
        for (name, keys) in Z2BelegChecklistTeilB.mussZeigen {
            for key in keys {
                if key.hasPrefix("s2.") {
                    let base = String(key.dropFirst(3))
                    XCTAssertEqual(Stage2Wording.key(base, on: true), key, "\(name): \(key) ist keine Stufe-2-Fassung")
                    XCTAssertTrue(titleKeys.contains(base), "\(name): \(base) ist kein Weg im Blatt „Eintragen“")
                    XCTAssertTrue(code.contains("T(Stage2Wording.key(choice.titleKey))"), "\(name): Kachel zeigt \(key) nicht")
                } else {
                    XCTAssertTrue(code.contains("T(\"\(key)\""), "\(name): \(key) wird im Code nicht gezeigt")
                }
            }
        }
    }

    /// Die beiden Wege ohne Foto stehen in Stufe 2 als Kacheln im Blatt (B1.3).
    func testNoPhotoWaysAreTiles() {
        XCTAssertTrue(Z2PlusSheet.tileOrder.contains(.barcode))
        XCTAssertTrue(Z2PlusSheet.tileOrder.contains(.search))
    }

    /// Im Schutzfall zeigt „Heute“ keine Zahl auf der Tageskarte; darum steht dort der ruhige Satz (B1.4).
    func testProtectionHidesDayCardNumbers() {
        let state = GateState(protection: true, littleAppetite: false)
        XCTAssertFalse(ProtectionGate.showsNumbers(.todayDayCard, state))
    }
}
