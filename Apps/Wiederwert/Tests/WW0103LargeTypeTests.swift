import XCTest
import SwiftUI
@testable import Wiederwert

/// WW-0103: Größte Schrift – nichts abgeschnitten. Reine Regeln und Stellen im Quelltext; keine Uhr beteiligt.
final class WW0103LargeTypeTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(name)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testNurNeueOberflaecheUndBedienhilfenGroessen() {
        XCTAssertTrue(LargeType.stacks(.accessibility1, surfaceOn: true))
        XCTAssertTrue(LargeType.stacks(.accessibility5, surfaceOn: true))
        XCTAssertFalse(LargeType.stacks(.xxxLarge, surfaceOn: true), "normale Größen wie bisher")
        XCTAssertFalse(LargeType.stacks(.accessibility5, surfaceOn: false), "ohne Schalter alles wie bisher")
    }

    func testBeschreibungMehrZeigen() {
        XCTAssertFalse(LargeType.offersMore("Kurz und gut."))
        XCTAssertTrue(LargeType.offersMore(String(repeating: "Wolle ", count: 60)))
        XCTAssertTrue(LargeType.offersMore((1...8).map { "Zeile \($0)" }.joined(separator: "\n")))
        XCTAssertEqual(LargeType.lineLimit(isDescription: true, expanded: false), LargeType.descriptionLines)
        XCTAssertNil(LargeType.lineLimit(isDescription: true, expanded: true))
        XCTAssertNil(LargeType.lineLimit(isDescription: false, expanded: false), "andere Felder nie gekürzt")
    }

    func testKeinSegmentSchalterOhneAnpassung() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: views, includingPropertiesForKeys: nil))
        for case let url as URL in walker where url.pathExtension == "swift" && url.lastPathComponent != "LargeType.swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            XCTAssertFalse(text.contains(".pickerStyle(.segmented)"), "\(url.lastPathComponent): `.adaptiveSegments()` nutzen")
        }
    }

    func testRandSeitenScrollen() throws {
        let result = try source("ItemResultView.swift")
        XCTAssertTrue(result.contains(".scrollsOnSurface(newSurface)"), "„nicht erkannt“ scrollt")
        XCTAssertTrue(result.contains("fieldRowLayout {"), "Größe und Preis: Feld und Knopf umbrechen")
        let root = try source("RootView.swift")
        let cap = try XCTUnwrap(root.range(of: "struct CapReachedSheet"))
        XCTAssertTrue(root[cap.upperBound...].contains(".scrollsOnSurface()"), "„Grenze erreicht“ scrollt")
        XCTAssertTrue(try source("OtherViews.swift").contains("LargeType.stacks(dynamicTypeSize)"), "Monate als Liste")
        let assistant = try source("BoerseAssistantView.swift")
        XCTAssertFalse(assistant.contains("lineLimit(step.field == .description ? 6 : nil)"), "keine feste Grenze mehr")
        XCTAssertTrue(assistant.contains("boerse.assist.more"))
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["boerse.assist.more", "boerse.assist.less"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
