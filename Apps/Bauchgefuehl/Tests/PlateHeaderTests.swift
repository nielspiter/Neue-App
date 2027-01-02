import SwiftUI
import XCTest
import PhotoCore
@testable import Bauchgefuehl

/// Neue Gestaltung des Foto-Ergebnisses: Kopf mit Foto und die Seite, wenn das Foto kein Urteil hergibt.
@MainActor
final class PlateHeaderTests: XCTestCase {
    func testPlateGrowsWithTheScreen() {
        XCTAssertTrue(PlateSize.isSmall(647), "iPhone SE")
        XCTAssertTrue(PlateSize.isSmall(728), "iPhone mini")
        XCTAssertFalse(PlateSize.isSmall(759), "iPhone 16")
        XCTAssertFalse(PlateSize.isSmall(0), "noch nicht gemessen")
        let sizes: [CGFloat] = [647, 728, 759, 810, 860].map { PlateSize.plate($0) }
        XCTAssertEqual(sizes, sizes.sorted())
        XCTAssertEqual(PlateSize.plate(810), 168)
        XCTAssertEqual(PlateSize.plate(2000), 180)
    }

    /// Das Foto führt, lässt aber mindestens 60 % der Seite für Urteil, Frage und Hinweis und ist höher als Uhr, Tasten und Name zusammen.
    func testPhotoLeadsAndLeavesRoomForTheVerdict() {
        let phones: [(height: CGFloat, top: CGFloat)] = [(647, 20), (728, 50), (759, 59), (810, 68), (860, 62)]
        for phone in phones {
            let page: CGFloat = phone.height + phone.top
            let photo: CGFloat = PlateSize.photo(page: page, isSmall: PlateSize.isSmall(phone.height))
            XCTAssertLessThanOrEqual(photo, page * 0.4, "\(phone.height)")
            XCTAssertGreaterThanOrEqual(photo - phone.top, 175, "\(phone.height)")
        }
        XCTAssertLessThanOrEqual(PlateSize.photo(page: 667, isSmall: true), 201, "iPhone SE: Der Hinweis bleibt im ersten Bild")
        XCTAssertEqual(PlateSize.photo(page: 2000, isSmall: false), 320)
        XCTAssertEqual(PlateSize.air(0), 0, "noch nicht gemessen")
    }

    /// Tofu, Curry und Haferbrei sind Vermutungen aus dem Foto, keine Feststellungen.
    func testExamplesSoundLikeGuesses() throws {
        let words: [String: String] = ["de": "wahrscheinlich", "en": "probably", "fr": "probablement", "es": "probablemente",
                                       "it": "probabilmente", "pt": "provavelmente", "nl": "waarschijnlijk", "pl": "prawdopodobnie"]
        for (code, word) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["demo.s.tofu.r", "demo.s.curry.r", "demo.s.oats.r"] {
                XCTAssertTrue(texts[key]?.contains(word) == true, "\(code): \(key)")
            }
        }
    }

    /// Ohne feste Leiste beginnt Verschobenes erst unter dem Home-Balken.
    func testListStartsWholeOrBelowThePage() {
        XCTAssertEqual(WholeBlocks.tops([700, 200, 50], viewport: 800, next: 834).tops, [0, 834, 1034])
        XCTAssertEqual(WholeBlocks.tops([800, 200], viewport: 800, next: 834).tops, [0, 834], "Beginnt nie im Streifen am Home-Balken")
        XCTAssertEqual(WholeBlocks.tops([600, 200], viewport: 800, next: 834).tops, [0, 600])
        XCTAssertEqual(WholeBlocks.tops([650, 200], viewport: 800).tops, [0, 800], "Über einer festen Leiste ebenso")
    }

    /// Jede Stufe für die Bildschirmfotos ist wirklich diese Stufe und hat einen Satz, was zu tun ist.
    func testEveryStageShowsItsVerdict() throws {
        let stages: [(key: String, verdict: Verdict, headline: String)] = [
            ("ok", .ok, "verdict.ok"), ("avoid", .avoid, "verdict.avoid"), ("ask", .caution, "act.ask"), ("many", .caution, "act.wait")
        ]
        for stage in stages {
            let analysis = try XCTUnwrap(DemoCheck.result(stage.key))
            let verdict = SafetyRules.finalVerdict(analysis)
            XCTAssertEqual(verdict, stage.verdict, stage.key)
            XCTAssertEqual(ResultHeadline.key(analysis, verdict: verdict), stage.headline, stage.key)
            if verdict != .ok { XCTAssertNotNil(ResultHeadline.todo(analysis, verdict: verdict), stage.key) }
        }
        XCTAssertNil(DemoCheck.result("gibtesnicht"))
    }

    /// Der kurze Satz neben der Frage ist wörtlich der Schutz-Teil des langen.
    func testShortSentenceKeepsTheWarning() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let short = try XCTUnwrap(texts["todo.answer.short"], code)
            XCTAssertTrue(texts["todo.answer"]?.hasSuffix(short) == true && !short.isEmpty, code)
        }
    }

    /// „Passt“ hat in jeder Sprache einen Schritt zum Selbstprüfen, und der Hinweis nennt jede Grenze.
    func testFittingKeepsEveryLimit() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["result.ok.found", "result.ok.found.answered", "result.cooked.look", "result.correct.short", "result.check.title", "result.check.done", "result.note.limit",
                        "result.note.doubt", "result.note.limits", "result.note.all", "disclaimer.noMedication"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
            XCTAssertTrue(texts["result.check.done"]?.contains("?") == true, "\(code): eine Frage, keine Feststellung")
            // Der neue Hinweis beginnt wörtlich wie der bisherige: Schätzung, kann sich irren.
            let old = try XCTUnwrap(texts["result.estimate.note"]?.components(separatedBy: ". ").first, code)
            XCTAssertTrue(texts["result.note.doubt"]?.hasPrefix(old) == true, code)
            // Der gemeinsame Hinweis lässt keine Grenze weg.
            let all: String = try XCTUnwrap(texts["result.note.all"], code)
            XCTAssertTrue(all.hasPrefix(old), code)
            XCTAssertTrue(all.contains(try XCTUnwrap(texts["result.note.limits"])), code)
            XCTAssertTrue(all.contains(try XCTUnwrap(texts["disclaimer.noMedication"]?.components(separatedBy: ". ").first)), code)
        }
    }

    /// Die neue Überschrift nennt die Bedingung mit, am Urteil selbst ändert sie nichts.
    func testFittingNamesItsCondition() throws {
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        XCTAssertEqual(ResultHeadline.titleKey(falafel, verdict: .ok), "verdict.ok.cooked")
        XCTAssertEqual(ResultHeadline.key(falafel, verdict: .ok), "verdict.ok", "die bisherige Gestaltung bleibt")
        var listed = falafel
        listed.checkYourself = ["Blüten essbar?"]
        XCTAssertEqual(ResultHeadline.titleKey(listed, verdict: .ok), "verdict.ok.if")
        var label = falafel
        label.photoKind = "label"
        XCTAssertEqual(ResultHeadline.titleKey(label, verdict: .ok), "verdict.ok.if")
        var raw = falafel
        raw.items[0].name = "Tomaten"
        XCTAssertEqual(ResultHeadline.titleKey(raw, verdict: .ok), "verdict.ok.if", "Rohes wird nicht durchgegart")
        for stage in ["avoid", "ask", "many"] {
            let analysis = try XCTUnwrap(DemoCheck.result(stage))
            let verdict: Verdict = SafetyRules.finalVerdict(analysis)
            XCTAssertEqual(ResultHeadline.titleKey(analysis, verdict: verdict), ResultHeadline.key(analysis, verdict: verdict), stage)
        }
    }

    /// Der geteilte Text klingt nie sicherer als die Seite; die bisherige Gestaltung und die Warnungen bleiben, wie sie sind.
    func testSharedTextNamesTheCondition() throws {
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        let shared: String = ShareSummary.text(falafel, verdict: .ok, namesCondition: true)
        XCTAssertTrue(shared.hasPrefix("\(falafel.dishName): \(T("verdict.ok.cooked"))\n"))
        XCTAssertTrue(shared.contains(T("result.check.done")))
        var listed = falafel
        listed.checkYourself = ["Blüten essbar?"]
        let other: String = ShareSummary.text(listed, verdict: .ok, namesCondition: true)
        XCTAssertTrue(other.contains(T("verdict.ok.if")) && other.contains("Blüten essbar?"))
        XCTAssertTrue(ShareSummary.text(falafel, verdict: .ok).hasPrefix("\(falafel.dishName): \(T("verdict.ok"))\n"))
        let avoid = try XCTUnwrap(DemoCheck.result("avoid"))
        XCTAssertEqual(ShareSummary.text(avoid, verdict: .avoid, namesCondition: true), ShareSummary.text(avoid, verdict: .avoid))
    }

    /// Der Prüfvermerk steht nicht bei der Zutat, geht aber nicht verloren.
    func testSourcesKeepTheReviewNoteBehindMore() throws {
        for entry in Lexicon.entries {
            XCTAssertFalse(entry.sourceShort.isEmpty, entry.id)
            XCTAssertFalse(entry.sourceShort.contains("2027"), entry.id)
            XCTAssertTrue(entry.sourceText.hasPrefix(entry.sourceShort), entry.id)
        }
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let notes: [String] = ["source.review", "source.review.alt"].compactMap { texts[$0] }
            for source in LexiconEntry.Source.allCases {
                let text: String = try XCTUnwrap(texts["source.\(source.rawValue)"], code)
                XCTAssertTrue(notes.contains { text.contains($0) }, "\(code): \(source.rawValue)")
            }
        }
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        let full: String = EstimateNotice.full(falafel, verdict: .ok)
        XCTAssertFalse(FittingCondition.sources(falafel).isEmpty)
        for source in FittingCondition.sources(falafel) { XCTAssertTrue(full.contains(source)) }
    }

    /// Die Begründung mit ihrer Bedingung steht immer bei der Zutat und gibt ihr das Zeichen „selbst prüfen“ statt des Hakens.
    func testTheConditionStandsWithTheIngredient() throws {
        let falafel = try XCTUnwrap(DemoCheck.result("ok")?.items.first)
        let why: String = SafetyRules.reason(falafel, level: .ok, answers: [:])
        XCTAssertFalse(why.isEmpty)
        XCTAssertTrue(FittingCondition.isNamed(in: why), why)
        for text in ["Passt nur ohne Rinde.", "Fine if pasteurised.", "Alleen gaar.", "W porządku, jeśli ugotowane."] {
            XCTAssertTrue(FittingCondition.isNamed(in: text), text)
        }
        XCTAssertFalse(FittingCondition.isNamed(in: "Gebacken, passt."))
    }

    /// Nur wenn der Grund nichts weiter sagt als der Titel („ganz durchgegart“), entfällt er beim einzigen Gericht. Alles andere bleibt stehen.
    func testOnlyThePureCookedReasonIsDropped() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let falafel: String = try XCTUnwrap(texts["demo.s.falafel.r"], code)
            XCTAssertTrue(FittingCondition.isOnlyCooked(falafel), "\(code): \(falafel)")
            for key in ["lex.mussels.d", "lex.shrimp.d", "lex.meat.d", "lex.fish.d", "lex.sushi.d", "lex.steakrare.d"] {
                let other: String = try XCTUnwrap(texts[key], "\(code) \(key)")
                XCTAssertFalse(FittingCondition.isOnlyCooked(other), "\(code): \(other)")
            }
        }
        for text in ["Nur ganz durchgegart und ohne Rinde essen.", "Gebacken, passt.", "Ganz durchgegart. Nicht kalt essen.", ""] {
            XCTAssertFalse(FittingCondition.isOnlyCooked(text), text)
        }
    }

    /// „Lieber nicht“: Grund, Risiko und besserer Weg je einmal; im Zweifel bleibt die Zeile mit dem Risiko stehen.
    func testAvoidSaysEverythingOnce() {
        let split = AvoidWords.make(reason: "Salmonellen sind möglich. Eier durchbraten.", safer: "Eier durchbraten.", risk: "Risiko: Salmonellen")
        XCTAssertEqual(split, AvoidWords(reason: "Salmonellen sind möglich.", safer: "Eier durchbraten.", namesRisk: true))
        let other = AvoidWords.make(reason: "Roh nicht geeignet.", safer: "Gegart essen.", risk: "Risiko: Listerien")
        XCTAssertEqual(other, AvoidWords(reason: "Roh nicht geeignet.", safer: "Gegart essen.", namesRisk: false))
        let same = AvoidWords.make(reason: "Gegart essen.", safer: "Gegart essen.", risk: "Lieber nicht")
        XCTAssertEqual(same, AvoidWords(reason: "Gegart essen.", safer: "", namesRisk: false))
    }

    /// Kurz heißt: höchstens drei Zeilen auf dem iPhone SE, mit „Mehr“. Der volle Wortlaut nennt weiter jede Grenze.
    func testShortNoticeKeepsTheCore() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let short: String = try XCTUnwrap(texts["result.note.short"], code)
            let estimate: String = try XCTUnwrap(texts["result.note.all"]?.components(separatedBy: ". ").first, code)
            XCTAssertTrue(short.hasPrefix(estimate), "\(code): Schätzung, kann sich irren")
            XCTAssertEqual(short.components(separatedBy: ". ").count, 3, "\(code): Schätzung, keine Beratung, wen fragen")
            let width: CGFloat = TextMass.width(short + " " + (texts["common.more"] ?? ""), 13, .regular)
            XCTAssertLessThan(width, 3 * 335 * 0.9, code)
            for key in ["verdict.ok.cooked", "verdict.ok.if"] {
                XCTAssertTrue(texts[key]?.hasPrefix(texts["verdict.ok"] ?? "-") == true, "\(code): \(key)")
            }
        }
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        let full: String = EstimateNotice.full(falafel, verdict: .ok)
        XCTAssertTrue(full.contains(T("result.note.all")) && full.contains(T("result.note.limit")))
    }

    func testUnreadablePhotoGivesNoVerdictAndCostsNothing() {
        let analysis = DemoCheck.unreadable()
        XCTAssertTrue(analysis.isFood)
        XCTAssertFalse(analysis.isUsable)
        XCTAssertFalse(analysis.isRemedy)
        XCTAssertFalse(analysis.countsAsCheck)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 0, answers: [:]), .unclear)
    }

    func testStepsHaveATextInEveryLanguage() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in UnreadableHelp.steps + ["result.unusable.steps", "todo.ask", "home.lexicon.button"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
        }
    }
}
