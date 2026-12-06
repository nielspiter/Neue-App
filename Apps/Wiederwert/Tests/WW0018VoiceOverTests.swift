import XCTest
@testable import Wiederwert

/// Paket WW-0018: Vorlesetexte der nahen Fassung. Prüft in Deutsch und Englisch, dass jeder Schlüssel existiert
/// (kein Schlüssel als Ersatz), nicht leer ist und Platzhalter ihre Werte tragen. Vorbild: GainPlate `Z2Da0027A11yTests`.
final class WW0018VoiceOverTests: XCTestCase {
    private func table(_ lang: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        return try XCTUnwrap(Bundle(path: path), lang)
    }

    private func spoken(_ key: String, _ lang: String, _ args: [CVarArg] = []) throws -> String {
        let format = try table(lang).localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(format, "__fehlt__", "\(key) fehlt in \(lang)")
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    /// Alle Schlüssel, die die neue Oberfläche vorliest (Etiketten, Werte, Hinweise).
    func testAllSpokenKeysExistAndAreNotEmpty() throws {
        let keys = [
            "price.kind.title", "price.kind.note", "price.kind.fixed", "price.kind.negotiable", "price.kind.giveaway",
            "check.ok", "check.tap", "factpick.hint", "pcat.hint", "pcat.dialog",
            "stack.row.menuHint", "stack.row.edit", "stack.row.sold",
            "preview.title", "preview.photo", "preview.noPrice", "preview.back",
            "afterShare.title", "afterShare.title.online", "afterShare.noNext", "afterShare.next.hint", "afterShare.back",
            "result.undo", "result.undo.hint", "form.photo.enlarge", "form.photos.title", "result.studio.a11y",
            "plan.copy", "reply.card.title", "reply.card.hint",
        ]
        for lang in ["de", "en"] {
            for key in keys {
                XCTAssertFalse(try spoken(key, lang).trimmingCharacters(in: .whitespaces).isEmpty, "\(key) \(lang)")
            }
        }
    }

    /// Kopieren-Knopf der Antworten: vorher „… kopieren“, danach „… kopiert“, beide mit dem Namen des Bausteins.
    func testCopyLabelsCarryTitleAndDiffer() throws {
        for lang in ["de", "en"] {
            let before = try spoken("plan.copy.a11y", lang, ["Preis"])
            let after = try spoken("plan.copied", lang, ["Preis"])
            XCTAssertTrue(before.contains("Preis") && after.contains("Preis"), lang)
            XCTAssertNotEqual(before, after, lang)
        }
    }

    /// Zustandszeile: die Mängel werden mit Namen vorgelesen.
    func testFlawsAreSpokenWithValue() throws {
        for lang in ["de", "en"] {
            XCTAssertTrue(try spoken("factpick.flaws", lang, ["Kratzer"]).contains("Kratzer"), lang)
        }
    }

    /// „Stimmt“ und „Antippen“ klingen verschieden, sonst sagt der Wert nichts über den Stand.
    func testStateValuesDiffer() throws {
        for lang in ["de", "en"] {
            XCTAssertNotEqual(try spoken("check.ok", lang), try spoken("check.tap", lang), lang)
            XCTAssertNotEqual(try spoken("afterShare.next.hint", lang), try spoken("afterShare.noNext", lang), lang)
        }
    }
}
