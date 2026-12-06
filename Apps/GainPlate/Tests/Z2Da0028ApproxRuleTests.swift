import XCTest
@testable import GainPlate

/// DA-0028: „ca.“ („approx.“ in EN) steht in Stufe 2 auf keinem Bildschirm mehr als einmal. Die Texte je Bildschirm-Zustand
/// werden aus den echten Schlüsseln der Ansichten zusammengesetzt (DE und EN) und mit `NewSurfaceWording.approxCount`
/// gezählt (Vorbild `NewSurfaceWordingTests`). Zahlen sind Beispielwerte; „≈“ zählt nicht (kein „ca.“-Wort).
final class Z2Da0028ApproxRuleTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    /// Text zu einem Schlüssel samt Platzhaltern; ein fehlender oder leerer Schlüssel ist selbst ein Fehler.
    private func text(_ table: [String: String], _ key: String, _ args: CVarArg..., file: StaticString = #filePath,
                      line: UInt = #line) -> String {
        let format: String = table[key] ?? ""
        XCTAssertFalse(format.isEmpty, "Schlüssel fehlt: \(key)", file: file, line: line)
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    private func count(_ parts: [String]) -> Int { parts.reduce(0) { $0 + NewSurfaceWording.approxCount($1) } }

    private func forEachLanguage(_ body: (String, [String: String]) throws -> Void) throws {
        for language in ["de", "en"] { try body(language, try table(language)) }
    }

    // MARK: Foto-Ergebnis (Entwurf), Stufe 2 mit Spanne (GP-0022)

    /// Alle Zustände: Anteil (ganz, Hälfte, eigene Menge) × Spanne an/aus × Frage offen × kleine Portion.
    /// Genau ein „ca.“: die große Zahl; Spanne, Hinweis, Kacheln und Rest tragen keines.
    func testPhotoResultDraftHasExactlyOneApprox() throws {
        try forEachLanguage { language, t in
            let prefixes: [String] = [text(t, "astra2.res.forAll"), text(t, "astra2.res.forHalf"),
                                      text(t, "astra2.res.forAmount", "1½ ×")]
            for prefix in prefixes {
                for withRange in [false, true] {
                    for questionOpen in [false, true] {
                        for small in [false, true] {
                            var parts: [String] = [text(t, "astra1.result.draft"), prefix + ":", text(t, "one.kcal", "650")]
                            if withRange {
                                // Wie `Z2PhotoRange.line`: Spanne und Herkunft in einer Zeile.
                                let range = text(t, "z2.range.line", "520", "640")
                                parts.append(text(t, "z2.range.joined", range, text(t, "z2.range.origin")))
                            }
                            if questionOpen { parts.append(text(t, "q.open.hint")) }
                            if small { parts += [text(t, "one.rough"), text(t, "one.rough.amount")] }
                            parts.append(text(t, NewSurfaceWording.key(small ? "one.hint.small" : "one.hint", on: true)))
                            parts.append(text(t, NewSurfaceWording.key(small ? "one.text.hint.small" : "one.text.hint", on: true)))
                            // Kacheln Eiweiß, Kohlenhydrate, Fett: auf der neuen Oberfläche „40 g“ ohne „ca.“.
                            parts += ["40 g", "60 g", "20 g"]
                            // Posten und Hinweise der Karte (feste Schlüssel der Ansicht).
                            parts += ["result.portion.hint", "result.items", "result.items.hint", "boost.note", "result.tip",
                                      "est6.plate.hint", "fat.hint", "fat.hint.likely", "q.portion.assumed", "rob.small.hint"]
                                .map { text(t, $0) }
                            XCTAssertEqual(count(parts), 1, "\(language): Foto-Ergebnis \(prefix) Spanne \(withRange) Frage \(questionOpen) klein \(small)")
                        }
                    }
                }
            }
        }
    }

    func testRangeLineHasNoApprox() throws {
        try forEachLanguage { language, t in
            let range = text(t, "z2.range.line", "520", "640")
            let line = text(t, "z2.range.joined", range, text(t, "z2.range.origin"))
            XCTAssertEqual(count([line]), 0, "\(language): \(line)")
        }
    }

    /// Nach dem Eintragen: Statuszeile oben und Beleg unten zusammen genau ein „ca.“ (Befund DA-0028: vorher zwei).
    func testPhotoResultSavedHasExactlyOneApprox() throws {
        XCTAssertEqual(ResultWording.savedStatusKey(showsNumbers: true, stage2: true), "astra1.result.loggedIn")
        XCTAssertEqual(ResultWording.savedStatusKey(showsNumbers: false, stage2: true), "astra1.result.loggedIn")
        XCTAssertEqual(ResultWording.savedStatusKey(showsNumbers: false, stage2: false), "astra1.result.loggedIn")
        // Stufe 1 bleibt unverändert.
        XCTAssertEqual(ResultWording.savedStatusKey(showsNumbers: true, stage2: false), "astra1.result.loggedInKcal")
        try forEachLanguage { language, t in
            for showsNumbers in [true, false] {
                let key = ResultWording.savedStatusKey(showsNumbers: showsNumbers, stage2: true)
                var parts: [String] = [text(t, key, "Mittag"), text(t, "astra2.res.receipt.title", "Mittag"),
                                       text(t, "astra2.res.receipt.slot"), text(t, "astra2.res.receipt.share"),
                                       text(t, "astra2.res.share.half"), text(t, "gp2.origin.photo"),
                                       text(t, "astra2.res.receipt.fix")]
                if showsNumbers { parts += [text(t, "astra2.res.receipt.value"), text(t, "one.kcal", "650")] }
                XCTAssertEqual(count(parts), showsNumbers ? 1 : 0,
                               "\(language): Foto-Ergebnis nach dem Eintragen, Zahlen \(showsNumbers)")
            }
        }
    }

    // MARK: Strichcode-Ergebnis (GP-0036)

    /// Feste Zahlen aus Packung oder eigenen Werten: nirgends ein „ca.“, in keiner Quelle und keinem Zustand.
    func testBarcodeResultHasNoApprox() throws {
        try forEachLanguage { language, t in
            for source in ["np11.source.package", "np11.source.corrected", "np11.source.own"] {
                for known in [false, true] {
                    var parts: [String] = [text(t, source), text(t, "np11.kcalUnit"), text(t, "np11.macroG", "12"),
                                           text(t, "s2.barcode.per100", "g"), text(t, "s2.barcode.yourAmount"),
                                           text(t, "food.amount"), text(t, "np11.add"), text(t, "np11.again"),
                                           text(t, "np11.slot"), text(t, "food.serving", "30 g"),
                                           text(t, "food.servings2")]
                    if known { parts.append(text(t, "s2.barcode.lastTime", "150 g")) }
                    XCTAssertEqual(count(parts), 0, "\(language): Strichcode-Ergebnis \(source) bekannt \(known)")
                }
            }
        }
    }

    // MARK: Training (GP-0035)

    func testTrainingSheetHasNoMoreThanOneApprox() throws {
        try forEachLanguage { language, t in
            for hasNumber in [true, false] {
                for manual in [false, true] {
                    var parts: [String] = [text(t, "np14.training.title"), text(t, "s2.training.otherKinds"),
                                           text(t, "np14.training.duration"), text(t, "p4.ex.minutesValue", 30),
                                           text(t, "p4.ex.intensity"), text(t, "np14.save"), text(t, "np14.cancel")]
                    // Ergebniszeile wie `Stage2Training.resultKey`.
                    parts.append(hasNumber ? text(t, "s2.training.result", 250) : text(t, "s2.training.resultNoNumber"))
                    if hasNumber { parts += [text(t, "ns.training.manual")] }
                    if manual { parts.append(text(t, "ns.training.manualCap", NewQuickSheetsLogic.maxManualKcal)) }
                    XCTAssertEqual(count(parts), 0, "\(language): Training Zahl \(hasNumber) eigener Wert \(manual)")
                }
            }
            // „Eingetragen“-Ansicht nach dem Speichern.
            let saved: [String] = [text(t, "ns.training.saved"), text(t, "ns.training.savedLine", "Laufen", 30),
                                   text(t, "np14.training.kcal", 250), text(t, "ns.training.done")]
            XCTAssertEqual(count(saved), 0, "\(language): Training eingetragen")
        }
    }

    // MARK: Wochenrückblick (GP-0040) auf dem Fortschritt-Bildschirm

    func testWeekReviewCardHasNoApprox() throws {
        try forEachLanguage { language, t in
            for sentence in ["p5.report.empty", "s2.weekReview.empty", "s2.weekReview.few", "s2.weekReview.most", "p5.report.neutral"] {
                let parts: [String] = [text(t, "p5.report.title"), text(t, "s2.weekReview.average"),
                                       text(t, "s2.weekReview.days"), text(t, "s2.weekReview.daysValue", 5),
                                       text(t, "s2.weekReview.weight"), "≈ 2.450 kcal", text(t, sentence)]
                XCTAssertEqual(count(parts), 0, "\(language): Wochenrückblick \(sentence)")
            }
        }
    }

    /// Fortschritt mit Wochenrückblick, Gewichtskarte (DE „Voraussichtlich ca. …“), Wochenkarte und Tage mit Einträgen:
    /// zusammen höchstens ein „ca.“.
    func testProgressScreenWithWeekReviewHasAtMostOneApprox() throws {
        try forEachLanguage { language, t in
            let parts: [String] = [text(t, "np12.weight.title"), text(t, "np12.weight.goal", "75 kg"),
                                   text(t, "np12.weight.expected", "März 2027"), text(t, "np12.week.sub"),
                                   text(t, "ns.week.average", "2.450"), text(t, "ns.week.empty"),
                                   text(t, "s2.days.title", 5, 7), text(t, "s2.days.note"),
                                   text(t, "p5.report.title"), text(t, "s2.weekReview.average"),
                                   text(t, "s2.weekReview.few"), text(t, "s2.weekReview.most")]
            XCTAssertLessThanOrEqual(count(parts), 1, "\(language): Fortschritt mit Wochenrückblick")
        }
    }
}
