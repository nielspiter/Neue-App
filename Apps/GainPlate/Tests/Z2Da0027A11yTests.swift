import XCTest
@testable import GainPlate

/// DA-0027: Vorlesetexte der neuen und geänderten Stufe-2-Elemente. Prüft in Deutsch und Englisch, dass jeder Text
/// existiert (kein Schlüssel als Ersatz), die Platzhalter ihre Werte tragen und nichts leer vorgelesen wird.
final class Z2Da0027A11yTests: XCTestCase {
    private func table(_ lang: String) throws -> Bundle {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        return try XCTUnwrap(Bundle(path: path), lang)
    }

    private func spoken(_ key: String, _ lang: String, _ args: [CVarArg] = []) throws -> String {
        let format = try table(lang).localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(format, "__fehlt__", "\(key) fehlt in \(lang)")
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    /// Wochenleiste (GP-0020): jeder Tag hat einen eigenen Vorlesetext mit Datum.
    func testWeekStripSpokenTexts() throws {
        for lang in ["de", "en"] {
            for key in ["np45.day.today", "np45.day.entries", "np45.day.none"] {
                XCTAssertTrue(try spoken(key, lang, ["Montag"]).contains("Montag"), "\(key) \(lang)")
            }
            XCTAssertFalse(try spoken("np45.week.a11y", lang).isEmpty)
            XCTAssertFalse(try spoken("ns.week.hint", lang).isEmpty)
        }
    }

    /// GP-0374: eine Liste „Gegessen“ statt der Gruppen je Tageszeit; Gegessenes und Rest stehen in einem Satz am Teller.
    func testPlateSpokenTexts() throws {
        for lang in ["de", "en"] {
            let sentence = try spoken("gp374.intake.ax", lang, ["1.850", "890"])
            XCTAssertTrue(sentence.contains("1.850") && sentence.contains("890"), lang)
            XCTAssertFalse(try spoken("gp374.list.eaten", lang).isEmpty, lang)
            XCTAssertNotEqual(try spoken("gp374.fold.open", lang), try spoken("gp374.fold.closed", lang), lang)
        }
    }

    /// Schutzfall: Die vorgelesene Überschrift „Gegessen“ nennt keine Kalorien (Prüfung aus GP-0034, mit der Gestaltung vom
    /// 25.12. weggefallen, seit der Nachprüfung vom 28.12. wieder da; jetzt über dieselbe Regel wie die Ansicht).
    func testGroupHeaderSpokenTexts() throws {
        for lang in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let title = try spoken("gp374.list.eaten", lang)
            XCTAssertFalse(title.isEmpty, lang)
            XCTAssertFalse(title.lowercased().contains("kcal"), "Schutzfall ohne Zahl: \(lang)")
            XCTAssertNil(title.rangeOfCharacter(from: .decimalDigits), "Schutzfall ohne Zahl: \(lang)")
        }
        XCTAssertNil(Z2EatenHeader.sumText(kcal: 1_850, estimate: false, gate: GateState(protection: true)))
        XCTAssertNil(Z2EatenHeader.sumText(kcal: 1_850, estimate: true, gate: GateState(protection: true)))
        XCTAssertNil(Z2EatenHeader.sumText(kcal: 1_850, estimate: false, gate: GateState(fewNumbersChosen: true)))
        let open = try XCTUnwrap(Z2EatenHeader.sumText(kcal: 520, estimate: false, gate: GateState()))
        XCTAssertTrue(open.contains("520") && open.contains("kcal"))
        // Die Ansicht benutzt genau diese Regel und fasst Titel und Summe zu einem Satz zusammen.
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(try String(contentsOf: file, encoding: .utf8).contains("Z2EatenHeader.sumText("))
    }

    /// „Mehr Nährwerte“ (GP-0039) und Tagesübersicht (GP-0050).
    func testTodayCardAndDaySheetTexts() throws {
        for lang in ["de", "en"] {
            let more = try spoken("s2.today.more", lang)
            let less = try spoken("s2.today.less", lang)
            XCTAssertNotEqual(more, less, lang)
            XCTAssertNotEqual(try spoken("ns.day.reached", lang), try spoken("ns.day.open", lang), lang)
            XCTAssertFalse(try spoken("ns.day.title", lang).isEmpty)
        }
    }

    /// Strichcode-Vergleich (GP-0036), Rückgängig-Leiste (GP-0024), Tage mit Einträgen (GP-0021).
    func testBarcodeUndoAndDaysTexts() throws {
        for lang in ["de", "en"] {
            let compare = try spoken("s2.barcode.compare.a11y", lang, ["Hafer", "g", "370 kcal", "185 kcal, 50 g"])
            for part in ["Hafer", "370 kcal", "185 kcal, 50 g"] { XCTAssertTrue(compare.contains(part), "\(part) \(lang)") }
            XCTAssertTrue(try spoken("ns.undo.a11y", lang, ["Gelöscht"]).contains("Gelöscht"), lang)
            XCTAssertFalse(try spoken("ns.saved.undo", lang).isEmpty)
            let days = try spoken("s2.days.title", lang, [5, 7])
            XCTAssertTrue(days.contains("5") && days.contains("7"), lang)
        }
    }

    /// Wochenrückblick (GP-0040), Suchtreffer-Etiketten (GP-0023), Training (GP-0035), Hilfe (GP-0041, GP-0048).
    func testRemainingCardTexts() throws {
        for lang in ["de", "en"] {
            for key in ["s2.weekReview.average", "s2.weekReview.days", "s2.weekReview.weight", "s2.weekReview.most",
                        "s2.weekReview.few", "z2.origin.basic", "z2.origin.package", "z2.origin.own",
                        "z2.origin.estimated", "s2.weightCurve.legend", "gp41.suggest", "gp41.suggest.footer",
                        "gp48.faq.header", "gp48.faq.open", "gp26.dataCard.title", "gp26.dataCard.body",
                        "s2.training.otherKinds", "s2.barcode.yourAmount"] {
                XCTAssertFalse(try spoken(key, lang).isEmpty, "\(key) \(lang)")
            }
            XCTAssertTrue(try spoken("s2.training.result", lang, [250]).contains("250"), lang)
            XCTAssertTrue(try spoken("s2.weekReview.daysValue", lang, [4]).contains("4"), lang)
            XCTAssertTrue(try spoken("p4.ex.minutesValue", lang, [30]).contains("30"), lang)
        }
    }

    /// Tippflächen: die festen Mindestmaße der Stufe-2-Knöpfe liegen bei mindestens 44 pt.
    func testMinimumTapSizes() {
        XCTAssertGreaterThanOrEqual(Stage2Training.minButtonHeight, 44)
        XCTAssertGreaterThanOrEqual(QuickPickMetrics.minHeight, 44)
    }
}
