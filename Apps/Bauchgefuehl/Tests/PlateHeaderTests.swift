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

    /// Ein quadratischer Teller passt ohne Bedenken fast ganz ins Bild; bei jeder anderen Stufe bleibt über die Hälfte der Seite für Grund und Rat.
    func testPhotoLeadsAndLeavesRoomForTheVerdict() {
        let phones: [(width: CGFloat, height: CGFloat, top: CGFloat)] = [(375, 647, 20), (375, 728, 50), (393, 759, 59), (420, 810, 68), (440, 860, 62)]
        for phone in phones {
            let page: CGFloat = phone.height + phone.top
            let calm = PlateSize.photo(page: page, width: phone.width, clock: phone.top, isCalm: true)
            let other = PlateSize.photo(page: page, width: phone.width, clock: phone.top, isCalm: false)
            XCTAssertGreaterThanOrEqual(calm.upperBound + PlateSize.overlap, phone.width, "\(phone.width)")
            XCTAssertLessThanOrEqual(other.upperBound, page * 0.42 + 0.01, "\(phone.width)")
            XCTAssertEqual(calm.lowerBound, other.lowerBound)
            XCTAssertGreaterThanOrEqual(calm.lowerBound - phone.top, 130, "Tasten und Schild passen übereinander")
        }
        let none = PlateSize.photo(page: 0, width: 0, clock: 0, isCalm: true)
        XCTAssertLessThanOrEqual(none.lowerBound, none.upperBound, "noch nicht gemessen")
        XCTAssertEqual(PlateSize.air(0), 0, "noch nicht gemessen")
    }

    /// Das Foto weicht dem ersten Blick, nie umgekehrt.
    func testPhotoMakesRoomForTheFirstLook() {
        let roomy = PhotoBlocks.plan([200, 60, 50, 90], lead: 3, photo: 180...420, viewport: 740, next: 756)
        XCTAssertEqual(roomy.photo, 420)
        XCTAssertEqual(roomy.tops, [420, 620, 680, 756], "Der Rest beginnt unter dem ersten Bild")
        let tight = PhotoBlocks.plan([200, 60, 50, 90], lead: 3, photo: 180...420, viewport: 526, next: 542)
        XCTAssertEqual(tight.photo, 216)
        XCTAssertEqual(tight.tops, [216, 416, 476, 542])
        // Passt der letzte Block nicht einmal beim kleinsten Foto, bleibt keine Lücke: Das Foto füllt sie.
        let full = PhotoBlocks.plan([300, 200], lead: 2, photo: 180...420, viewport: 526, next: 542)
        XCTAssertEqual(full.photo, 226)
        XCTAssertEqual(full.tops, [226, 542])
        // Schon das Urteil ist höher als der Platz: kleinstes Foto, der Text beginnt gleich darunter.
        XCTAssertEqual(PhotoBlocks.plan([600], lead: 1, photo: 180...420, viewport: 526).photo, 180)
        XCTAssertEqual(PhotoBlocks.plan([200], lead: 1, photo: 220...220, viewport: .infinity).tops, [220], "Verlauf")
        XCTAssertEqual(PhotoBlocks.plan([200, 50], lead: 2, photo: 0...0, viewport: 526).tops, [0, 200], "ohne Foto")
    }

    /// Nur ohne jedes Bedenken wandern die Zutaten in eine Zeile.
    func testIngredientsStayOpenWheneverSomethingMatters() throws {
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        XCTAssertTrue(ResultCalm.isCalm(falafel, verdict: .ok))
        XCTAssertFalse(ResultCalm.isCalm(falafel, verdict: .ok, answers: ["Falafel": true]), "Eine Antwort bleibt sichtbar und änderbar")
        var menu = falafel
        menu.photoKind = "menu"
        XCTAssertFalse(ResultCalm.isCalm(menu, verdict: .ok))
        var milk = falafel
        milk.items[0].saferOption = "Pasteurisierte Milch"
        XCTAssertFalse(ResultCalm.isCalm(milk, verdict: .ok), "Ein Rat zu einer Zutat bleibt offen")
        for stage in ["avoid", "ask", "many"] {
            let analysis = try XCTUnwrap(DemoCheck.result(stage))
            XCTAssertFalse(ResultCalm.isCalm(analysis, verdict: SafetyRules.finalVerdict(analysis)), stage)
            XCTAssertFalse(ResultCalm.isCalm(analysis, verdict: .ok), "\(stage): Die Zutaten selbst zählen auch")
        }
    }

    /// Bei einer Warnung steht die betroffene Zutat beim Grund, einmal.
    func testWarningNamesTheIngredient() throws {
        let toast = try XCTUnwrap(DemoCheck.result("avoid"))
        let egg: String = toast.items[0].name
        XCTAssertEqual(ResultCalm.affected(toast, verdict: .avoid, reason: "Salmonellen sind möglich."), egg)
        XCTAssertEqual(ResultCalm.affected(toast, verdict: .avoid, reason: "\(egg): Salmonellen sind möglich."), "")
        let falafel = try XCTUnwrap(DemoCheck.result("ok"))
        XCTAssertEqual(ResultCalm.affected(falafel, verdict: .ok, reason: "Passt."), "")
    }

    /// Helle Fotos tragen eine schwarze Uhr, dunkle und unruhige eine weiße auf dem Verlauf.
    func testClockFollowsThePhoto() {
        let frame = CGSize(width: 400, height: 420)
        XCTAssertTrue(PhotoTop.isBright(Self.plain(.white), frame: frame, clock: 62))
        XCTAssertFalse(PhotoTop.isBright(Self.plain(.black), frame: frame, clock: 62))
        XCTAssertFalse(PhotoTop.isBright(Self.plain(.white, right: .black), frame: frame, clock: 62))
        XCTAssertFalse(PhotoTop.isBright([]), "nicht messbar: weiße Uhr auf Verlauf")
        XCTAssertTrue(PhotoTop.isBright(Self.plain(.white), frame: .zero, clock: 62))
        let wide: CGRect = PhotoTop.placed(CGSize(width: 200, height: 100), in: CGSize(width: 100, height: 100))
        XCTAssertEqual(wide, CGRect(x: -50, y: 0, width: 200, height: 100))
    }

    private static func plain(_ left: UIColor, right: UIColor? = nil) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100)).image { context in
            left.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
            guard let right else { return }
            right.setFill()
            context.fill(CGRect(x: 50, y: 0, width: 50, height: 100))
        }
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
            for key in ["result.items.sources", "result.ok.found", "result.ok.found.answered", "result.cooked.look", "result.correct.short", "result.check.title", "result.check.done", "result.note.limit",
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
