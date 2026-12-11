import XCTest
@testable import Wiederwert

/// WW-0212: „Anzeige je Börse“, „Nach dem Übergeben“ und „Einnahmen neu“ als Vorschau-Punkte: ab Werk aus, nur mit der
/// neuen Oberfläche, auf der Seite „Vorschau“ schaltbar; Preis heißt „Dein Preis“, nie „empfohlen“.
final class WW0212PreviewFlowTests: XCTestCase {
    private var sources: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    private func read(_ path: String) throws -> String {
        guard let text = try? String(contentsOf: sources.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("\(path) nicht lesbar")
        }
        return text
    }

    func testAbWerkAusUndNurMitNeuerOberflaeche() {
        let suite = "WW0212PreviewFlowTests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        for flag in PreviewFlag.allCases {
            XCTAssertFalse(flag.enabled(defaults: defaults, surfaceOn: true), "\(flag): ab Werk aus")
            defaults.set(true, forKey: flag.rawValue)
            XCTAssertTrue(flag.enabled(defaults: defaults, surfaceOn: true))
            XCTAssertFalse(flag.enabled(defaults: defaults, surfaceOn: false), "\(flag): ohne neue Oberfläche aus")
        }
        defaults.removePersistentDomain(forName: suite)
    }

    func testAufDerVorschauSeite() {
        let keys = Set(PreviewPage.items.map(\.defaultsKey))
        for flag in PreviewFlag.allCases {
            XCTAssertTrue(keys.contains(flag.rawValue), "\(flag) fehlt auf der Seite „Vorschau“")
        }
        for item in PreviewPage.items {
            XCTAssertNotEqual(T(item.titleKey), item.titleKey)
            XCTAssertNotEqual(T(item.noteKey), item.noteKey)
        }
        for key in ["ads.title", "ads.price.yours", "ads.confirm", "after.title", "after.note", "earn2.title", "earn2.note"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testEinstiegeHaengenAmSchalter() throws {
        let stack = try read("Views/StackView.swift")
        XCTAssertTrue(stack.contains("if PreviewFlag.ads.isOn { showAdReview = true } else { showBoard = true }"))
        XCTAssertTrue(stack.contains("if PreviewFlag.after.isOn { AfterEditCard(item: item) }"))
        let other = try read("Views/OtherViews.swift")
        XCTAssertTrue(other.contains("if PreviewFlag.earnings.isOn"))
        XCTAssertTrue(other.contains("ProgressRing("), "Sparziel-Ring bleibt")
    }

    func testKeinEmpfohlenerPreis() throws {
        let views = try read("Views/PreviewFlowViews.swift")
        XCTAssertTrue(views.contains("ads.price.yours"))
        // WW-0270: Einzige erlaubte Stelle ist die Orientierungszeile hinter der Vorschau-Wahl „Empfehlung zeigen“
        // (ab Werk aus: `PriceRecommendation.isOn` ist außerhalb der Vorschau-Seite immer false). Sonst nirgends.
        let gated = "PriceRecommendation.orientationLine(of: item, recommend: PriceRecommendation.isOn)"
        XCTAssertEqual(views.components(separatedBy: gated).count - 1, 2)
        XCTAssertFalse(views.replacingOccurrences(of: gated, with: "").lowercased().contains("recommend"))
        for language in ["de", "en"] {
            let url = sources.deletingLastPathComponent().appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
            guard let strings = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("Texte nicht lesbar") }
            for line in strings.split(separator: "\n") where line.hasPrefix("\"ads.") || line.hasPrefix("\"earn2.") {
                let lower = line.lowercased()
                XCTAssertFalse(lower.contains("empfohlen") || lower.contains("recommended"), String(line))
            }
        }
    }
}
