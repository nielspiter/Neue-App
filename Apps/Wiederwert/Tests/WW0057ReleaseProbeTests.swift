import XCTest
@testable import Wiederwert

/// WW-0057: Freigabe-Probe. Seit WW-0273 (Stufe A) ist `NewSurface.released = true` gesetzt; die Probe prüft beide
/// Richtungen über `isOn(defaults:fallback:released:)` (Freigabe und Rückweg) und dass kein Mischzustand entsteht: Alle Stellen fragen denselben
/// Schalter `NewSurface.isOn`, jede Auswahl (Text, Maße, Anzeige) kippt dann gemeinsam auf die neue Fassung.
///
/// Stellen mit `NewSurface.isOn` (Stand d11e8d22; die Liste prüft `testEveryNewTextIsGatedBySwitch` mit):
/// - Selling.swift: `SaleStage.title`, Standardwerte von `inseratPriceKind`, `ensuringFlaws`, `handoverPayload`
/// - QuietStates.swift (leerer Stapel), PriceKind.swift (`listingKind`), WWMotion.swift (`change`)
/// - Recipe.swift: Zustimmung, Profil-Datenschutz, Bezahlseite, Scan-Texte, Fragebogen
/// - Views: RootView, ItemResultView, OtherViews, StackView, BargainView, ListingPreviewSheet, ListingCheckCard, SellPlanView
/// - Design: PlanSurface (Karte, Knöpfe), ProfileSurface (Zeile, Schalter-Titel)
final class WW0057ReleaseProbeTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: Schalter

    func testReleaseOverridesEveryStoredChoice() throws {
        XCTAssertTrue(NewSurface.released, "WW-0273: freigegeben; Rückweg ist `released = false`.")
        let defaults = try freshDefaults("ww57-switch")
        // nichts gespeichert, Ab-Werk-Wert aus
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: false, released: false))
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false, released: true))
        // „zurückgewechselt“ (NO / false) gilt nach der Freigabe nicht mehr
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true, released: false))
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false, released: true))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false, released: true))
        // Ohne Angabe gilt die Konstante: ein gespeichertes NO wird nach der Freigabe nicht mehr beachtet.
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false))
    }

    // MARK: Reine Auswahl-Funktionen: mit simuliertem Ein alles neu, mit Aus alles alt

    func testDesignValuesFlipTogether() {
        let on = true, off = false
        let style = SurfaceStyle.current   // Maße der neuen Fassung dürfen den alten gleichen; sie kommen aber aus dem Stil, nicht aus Festwerten
        XCTAssertEqual(PlanSurface.sectionSpacing(on: on), style.spacing.m)
        XCTAssertEqual(PlanSurface.bottomPadding(on: on), style.spacing.l)
        XCTAssertEqual(PlanSurface.rowRadius(on: on), style.buttonRadius)
        XCTAssertEqual(PlanSurface.sectionSpacing(on: off), 16)
        XCTAssertEqual(PlanSurface.bottomPadding(on: off), 24)
        XCTAssertEqual(PlanSurface.rowRadius(on: off), 12)
        XCTAssertEqual(PlanSurface.cardPadding(on: off, legacy: 7), 7)
        XCTAssertEqual(PlanSurface.cardPadding(on: on, legacy: 7), style.spacing.m)
        XCTAssertNotNil(ProfileSurface.rowVerticalInset(on: on))
        XCTAssertNotNil(ProfileSurface.rowHorizontalInset(on: on))
        XCTAssertNil(ProfileSurface.rowVerticalInset(on: off))
        XCTAssertNil(ProfileSurface.rowHorizontalInset(on: off))
        XCTAssertNotNil(ProfileSurface.titleFont(on: on))
        XCTAssertNil(ProfileSurface.titleFont(on: off))
        XCTAssertEqual(ProfileSurface.noteSpacing(on: off), 4)
        XCTAssertEqual(ProfileSurface.noteSpacing(on: on), style.spacing.s)
    }

    func testResultFlowFlipsTogether() {
        // Alt (Schalter aus): nichts von der neuen Oberfläche.
        XCTAssertFalse(ResultHead.showsTopPutAway(surfaceOn: false, usable: true, handedOver: false))
        XCTAssertFalse(ResultHead.sharesCardInMenu(surfaceOn: false, usable: true))
        XCTAssertFalse(ResultHead.showsHeading(surfaceOn: false))
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: false, handedOver: true, usable: true, backToListing: false))
        // Neu (simulierte Freigabe): alles zugleich.
        XCTAssertTrue(ResultHead.showsTopPutAway(surfaceOn: true, usable: true, handedOver: false))
        XCTAssertTrue(ResultHead.sharesCardInMenu(surfaceOn: true, usable: true))
        XCTAssertTrue(ResultHead.showsHeading(surfaceOn: true))
        XCTAssertTrue(AfterShare.showsOwnPage(surfaceOn: true, handedOver: true, usable: true, backToListing: false))
    }

    func testMotionAndPriceKindFlipTogether() {
        XCTAssertNotNil(WWMotion.animation(reduceMotion: true, surfaceOn: false))
        XCTAssertNil(WWMotion.animation(reduceMotion: true, surfaceOn: true))
        let decision = PriceDecision(askingPrice: 20, origin: .own, kind: .negotiable)
        XCTAssertNil(PriceStep.listingKind(decision, enabled: false))
        XCTAssertEqual(PriceStep.listingKind(decision, enabled: true), .negotiable)
    }

    // MARK: Quelltext-Proben: keine Stelle schaltet anders

    /// Nur `NewSurface.swift` darf `released`, `testDefault` oder `isOn(defaults:` im Code nennen. Sonst gäbe es eine zweite
    /// Quelle für den Schalter und nach der Freigabe einen Mischzustand.
    func testNoSecondSourceForTheSwitch() throws {
        var found: [String] = []
        for (name, lines) in try sourceFiles() where name != "NewSurface.swift" {
            for (index, line) in lines.enumerated() where Self.isCode(line) {
                if line.contains("NewSurface.released") || line.contains("NewSurface.testDefault")
                    || line.contains("isOn(defaults") || line.contains("testDefault(") {
                    found.append("\(name):\(index + 1)")
                }
            }
        }
        XCTAssertEqual(found, [], "Zweite Quelle für den Schalter: \(found)")
    }

    /// Jeder `.new`-Text wird nur ausgewählt, wo derselbe Schalter fragt (diese oder die Zeile davor enthält
    /// `NewSurface.isOn`, `newSurface` oder `surfaceOn`). So kippt kein Text allein.
    func testEveryNewTextIsGatedBySwitch() throws {
        let pattern = try NSRegularExpression(pattern: #"T\("[^"]*\.new""#)
        var found: [String] = []
        var checkedLines = 0
        for (name, lines) in try sourceFiles() {
            for (index, line) in lines.enumerated() where Self.isCode(line) {
                guard pattern.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) != nil else { continue }
                checkedLines += 1
                let window = (index > 0 ? lines[index - 1] : "") + line
                let gated = ["NewSurface.isOn", "newSurface", "surfaceOn"].contains { window.contains($0) }
                if !gated { found.append("\(name):\(index + 1)") }
            }
        }
        XCTAssertGreaterThan(checkedLines, 10, "Zu wenige .new-Texte gefunden; Pfad stimmt nicht?")
        XCTAssertEqual(found, [], ".new-Text ohne Schalter in der Nähe: \(found)")
    }

    // MARK: Hilfen

    private static func isCode(_ line: String) -> Bool {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        return !(trimmed.hasPrefix("//") || trimmed.hasPrefix("*") || trimmed.hasPrefix("/*"))
    }

    private func sourceFiles() throws -> [(String, [String])] {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            XCTFail("Sources-Ordner nicht lesbar"); return []
        }
        var result: [(String, [String])] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            result.append((url.lastPathComponent, text.components(separatedBy: .newlines)))
        }
        XCTAssertGreaterThan(result.count, 20)
        return result
    }
}
