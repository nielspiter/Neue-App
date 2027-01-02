import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Entdeckerfuchs

/// Neue Gestaltung (`LookVariant.bold`) und die Zeile über dem Namen.
@MainActor
final class LookVariantTests: XCTestCase {
    private func demo() throws -> FindAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(FindAnalysis.self, from: Data(contentsOf: url))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertFalse(LookVariant.isBold("bold", .accessibility1), "große Schrift: bisheriger Aufbau")
        XCTAssertFalse(LookVariant.isBold("classic", .large))
        XCTAssertTrue(ParentsView.keysToDelete.contains(LookVariant.storageKey))
    }

    /// „Sicher“ über dem Namen einer gefährlichen Sache läse ein Kind als „ungefährlich“.
    func testNoWordForSureBesideAWarning() throws {
        // Ein Ding, kein Tier: Bei Tieren gilt statt des Schilds der feste Satz „nur anschauen“.
        var find = try demo().renamed(to: "Schere")
        find.origin = nil
        find.subjectKind = "thing"
        find.category = FindCategory.home.rawValue
        find.traits = []
        for level in [SafetyLevel.askAdult, .keepAway] {
            find.safety = level.rawValue
            XCTAssertTrue(find.effectiveSafety.isAlarm)
            for certainty in [Certainty.sure, .fairlySure] {
                find.confidence = certainty.rawValue
                XCTAssertNil(find.nameLead(confirmed: false), "\(level) \(certainty)")
                let text = Find(analysis: find, photo: nil).certaintyText
                XCTAssertFalse(text.contains(certainty.title), text)
            }
            find.confidence = Certainty.guess.rawValue
            XCTAssertNotNil(find.nameLead(confirmed: false), "Geraten bleibt auch unter dem Schild ehrlich")
        }
    }

    func testSureAlwaysSaysThatTheNameIsMeant() throws {
        let alone: Set<String> = ["sicher", "ziemlich sicher", "sure", "fairly sure", "sûr", "assez sûr", "seguro", "bastante seguro",
                                  "sicuro", "abbastanza sicuro", "zeker", "vrij zeker"]
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            for key in ["certainty.sure", "certainty.fairly_sure"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertFalse(alone.contains(text.lowercased()), "\(code): \(text)")
            }
        }
    }

    func testColourSpotOnlyForColourTasks() {
        let spots = Mission.all.filter { $0.dotColor != nil }.map(\.id)
        XCTAssertEqual(Set(spots), ["in.red", "in.blue", "in.yellow", "in.green", "red", "yellow"])
        XCTAssertEqual(Mission.all.first { $0.id == "in.blue" }?.dotColor, .blue)
    }

    /// Fuchs, Knopf und Kammer liegen untereinander, von iPhone SE bis zum größten iPhone.
    func testStartSceneFits() {
        for height in stride(from: CGFloat(350), through: 700, by: 10) {
            let plan = StartScene(height: height)
            XCTAssertGreaterThanOrEqual(plan.foxHeight, 78, "\(height)")
            XCTAssertGreaterThanOrEqual(plan.button, 100, "\(height)")
            XCTAssertGreaterThan(plan.buttonTop - plan.ring, plan.hill, "\(height)")
            XCTAssertGreaterThan(plan.roomTop, plan.buttonTop + plan.button + plan.ring, "\(height)")
            XCTAssertLessThan(plan.roomTop + plan.roomHeight, height, "\(height)")
        }
    }

    /// „Foto machen“ bleibt in jeder Sprache mit Luft im runden Knopf.
    func testPhotoLabelKeepsClearOfTheRim() {
        for height in stride(from: CGFloat(350), through: 700, by: 50) {
            let plan = StartScene(height: height)
            let font = UIFont.systemFont(ofSize: plan.labelSize, weight: .heavy)
            // Zeichen, Abstand und zwei Zeilen stehen zusammen mittig im Kreis.
            let half: CGFloat = (plan.button * 0.33 + 2 * font.lineHeight) / 2
            let corner: CGFloat = hypot(plan.labelWidth / 2, half)
            XCTAssertLessThan(corner, plan.button / 2 * 0.95, "\(height)")
            for (code, _) in AppLang.options {
                let text = BundleCache.shared.bundle(for: code).localizedString(forKey: "home.go", value: nil, table: nil)
                for word in text.split(separator: " ") {
                    let width: CGFloat = (String(word) as NSString).size(withAttributes: [.font: font]).width
                    XCTAssertLessThan(width, plan.labelWidth, "\(code): \(word)")
                }
            }
        }
    }

    /// Der Schutzsatz bricht nach dem ersten Satz um und verliert kein Zeichen.
    func testAdultRuleBreaksBetweenSentences() {
        for (code, _) in AppLang.options {
            let text = BundleCache.shared.bundle(for: code).localizedString(forKey: "task.adult", value: nil, table: nil)
            let lines = BoldStart.bySentence(text).components(separatedBy: "\n")
            XCTAssertEqual(lines.count, 2, code)
            XCTAssertEqual(lines.joined(separator: " "), text, code)
            for line in lines { XCTAssertTrue(line.contains(" "), "\(code): kein einzelnes Wort: \(line)") }
        }
        XCTAssertEqual(BoldStart.bySentence("Nur anschauen."), "Nur anschauen.")
    }

    func testFindTitle() throws {
        var find = try demo()
        find.name = "Marienkäfer"
        find.displayName = "ein Marienkäfer"
        find.confidence = Certainty.fairlySure.rawValue
        XCTAssertEqual(FindTitle.text(for: find, confirmed: false), "Ein Marienkäfer")
        find.displayName = "einen Marienkäfer"
        XCTAssertEqual(FindTitle.text(for: find, confirmed: false), "Marienkäfer")
        find.displayName = "Marienkäfer"
        XCTAssertEqual(FindTitle.text(for: find, confirmed: false), "Marienkäfer")
        find.displayName = "ein Marienkäfer"
        find.confidence = Certainty.guess.rawValue
        XCTAssertEqual(FindTitle.text(for: find, confirmed: false), T("result.unsure.title"), "Geratenes bekommt keinen Namen")
        XCTAssertEqual(FindTitle.text(for: find, confirmed: true), "Ein Marienkäfer")
    }

    /// Kein Wort der Überschrift bricht in der Mitte um, auch neben dem Schließen-Knopf auf dem iPhone SE.
    func testFindTitleNeverBreaksInsideAWord() {
        var texts = ["Ein Marienkäfer", "Eine Siebenpunkt-Marienkäferlarve", "Ein Feuerwehrdrehleiterfahrzeug", "Un coléoptère à sept points"]
        for (code, _) in AppLang.options {
            texts.append(BundleCache.shared.bundle(for: code).localizedString(forKey: "result.unsure.title", value: nil, table: nil))
        }
        for width in [CGFloat(279), 335, 380] {
            for size in FindSize.all {
                for text in texts {
                    let points = FindTitle.size(for: text, wanted: size.title, width: width)
                    XCTAssertGreaterThanOrEqual(points, 14, text)
                    XCTAssertLessThanOrEqual(points, size.title, text)
                    for word in text.split(separator: " ") {
                        XCTAssertLessThan(FindTitle.width(of: String(word), size: points), width, "\(word) \(width)")
                    }
                }
            }
        }
    }

    /// Erst mit Platz, dann immer niedriger: So nimmt die Seite die größte Bühne, die passt.
    func testFindSizesShrink() {
        let stages = FindSize.all.map(\.stage)
        XCTAssertEqual(stages, stages.sorted(by: >))
        XCTAssertEqual(Set(stages).count, stages.count)
        XCTAssertEqual(FindSize.all.last, .smallest)
        XCTAssertFalse(FindSize.all.contains(.tiny), "Ohne Wiese nur, wenn der Fuchs fragt")
        XCTAssertGreaterThan(FindSize.tinyWide.beside, FindSize.tiny.beside)
    }

    /// Jeder Satz steht für sich, und kein Wort des Schutzsatzes geht verloren.
    func testSafetyNotesAreSplitWithoutLosingAWord() {
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            for level in [SafetyLevel.askAdult, .dontTouch, .dontEat, .keepAway, .askFirst] {
                let note = bundle.localizedString(forKey: "safety.\(level.rawValue).note", value: nil, table: nil)
                let lines = SentenceLines.split(note)
                XCTAssertEqual(lines.joined(separator: " "), note, code)
                XCTAssertGreaterThanOrEqual(lines.count, 2, "\(code): \(note)")
            }
        }
        XCTAssertEqual(SentenceLines.split("Viens, on demande à un adulte !"), ["Viens, on demande à un adulte !"])
        XCTAssertEqual(SentenceLines.split(""), [])
    }

    /// „nicht anfassen“ bleibt in einer Zeile, in jeder Sprache, und kein Wort ändert sich.
    func testSafetyNotesKeepTheBanTogether() {
        let bans = ["de": "nicht anfassen", "en": "don't touch", "es": "no tocar", "fr": "sans toucher", "it": "non toccare",
                    "nl": "niet aanraken", "pl": "nie dotykaj", "pt": "não mexer"]
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            for level in [SafetyLevel.askAdult, .dontTouch, .dontEat, .keepAway, .askFirst] {
                let note = bundle.localizedString(forKey: "safety.\(level.rawValue).note", value: nil, table: nil)
                let bound = FindNote.bound(note)
                XCTAssertEqual(bound.replacingOccurrences(of: "\u{00A0}", with: " "), note, code)
                XCTAssertGreaterThanOrEqual(SentenceLines.split(bound).count, 2, "\(code): \(bound)")
            }
            let note = bundle.localizedString(forKey: "safety.\(SafetyLevel.dontTouch.rawValue).note", value: nil, table: nil)
            let ban = (bans[code] ?? "?").replacingOccurrences(of: " ", with: "\u{00A0}")
            XCTAssertTrue(FindNote.bound(note).contains(ban), "\(code): \(note)")
        }
        XCTAssertEqual(FindNote.bound("ne touche pas, viens !"), "ne\u{00A0}touche\u{00A0}pas, viens\u{00A0}!")
    }

    func testDangerSignsMatchTheSentence() {
        XCTAssertEqual(DangerSign.all(for: .askAdult), [.noHands, .noMouth, .adult])
        XCTAssertEqual(DangerSign.all(for: .keepAway), [.noHands, .adult])
        XCTAssertTrue(DangerSign.all(for: .none).isEmpty)
        for sign in [DangerSign.noHands, .adult] {
            guard let symbol = sign.symbol else { return XCTFail("\(sign)") }
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        // „Nicht in den Mund“ ist selbst gezeichnet und füllt sein Feld.
        XCTAssertNil(DangerSign.noMouth.symbol)
        let face = EatingFace().path(in: CGRect(x: 0, y: 0, width: 50, height: 50)).boundingRect
        XCTAssertGreaterThan(face.width, 34)
        XCTAssertGreaterThan(face.height, 28)
        XCTAssertLessThan(face.maxX, 50)
        XCTAssertLessThan(face.maxY, 50)
    }

    /// Der Schutzsatz fehlt nur dort auf der Seite, wo jedes Verbot und „Erwachsene holen“ als Zeichen mit Wort dasteht.
    func testSentenceIsOnlyReplacedByCompleteSigns() {
        XCTAssertTrue(DangerSign.sayAll(for: .askAdult))
        XCTAssertFalse(DangerSign.sayAll(for: .keepAway), "„Bleib weg davon“ sagt kein Zeichen")
        XCTAssertFalse(DangerSign.sayAll(for: .dontTouch))
        XCTAssertFalse(DangerSign.sayAll(for: .none))
    }

    /// Freundlicher Hinweis als Zeichen: Jede Stufe zeigt alles, was ihr Satz verlangt, und sieht nie aus wie eine erkannte Gefahr.
    func testFriendlySignsSayTheWholeNote() {
        XCTAssertEqual(DangerSign.friendly(for: .dontTouch), [.noHands, .adult])
        XCTAssertEqual(DangerSign.friendly(for: .dontEat), [.noHands, .noMouth, .adult])
        XCTAssertEqual(DangerSign.friendly(for: .askFirst), [.noHands, .noMouth, .adult])
        for level in SafetyLevel.allCases {
            let hasNote: Bool = SafetyRules.note(for: level, aiNote: "") != nil
            XCTAssertEqual(DangerSign.friendly(for: level).isEmpty, level.isAlarm || !hasNote, "\(level): kein Hinweis ohne Zeichen")
        }
        for size in FindSize.all + [.tiny, .tinyWide] {
            XCTAssertLessThan(size.sign, DangerSize.tiny.sign)
            XCTAssertGreaterThanOrEqual(size.sign, 44)
        }
        for symbol in ["hand.thumbsup.fill", "hand.thumbsdown.fill"] { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
    }

    /// SOLL P6: Der ausgeschriebene Schutzsatz steht unter den Zeichen auf der ersten Seite, in jeder Sprache ohne ein fehlendes Wort.
    func testWrittenNoteStandsBelowTheFriendlySigns() {
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            for level in [SafetyLevel.dontTouch, .dontEat, .askFirst] {
                let key = "safety.\(level.rawValue).note"
                let note = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertFalse(note.isEmpty || note == key, "\(code) \(level)")
                let shown = DangerSigns.noteLines(note).joined(separator: " ").replacingOccurrences(of: "\u{00A0}", with: " ")
                XCTAssertEqual(shown, note, code)
            }
        }
    }

    /// Die Worte unter den Zeichen brechen nicht mitten im Wort um und bleiben auch auf dem iPhone SE groß.
    func testSignWordsStayLarge() {
        let signs = DangerSign.all(for: .askAdult)
        for scale in [CGFloat(0.8), 1, 1.6] {
            XCTAssertGreaterThanOrEqual(DangerSigns.wordSize(signs, width: 335, scale: scale), 15)
        }
    }

    func testWordSizeKeepsWordsWhole() {
        let text = "Eine verschluckte Batterie ist sehr gefährlich."
        let points = FindTitle.wordSize(for: text, wanted: 30, width: 150)
        XCTAssertLessThan(points, 30)
        XCTAssertLessThan(FindTitle.width(of: "verschluckte", size: points), 150)
        XCTAssertEqual(FindTitle.wordSize(for: "Ja", wanted: 20, width: 150), 20)
    }

    /// Das Feld liegt genau um das Motiv, hoch wie quer.
    func testFindPictureFits() {
        let high = FindPicture.fit(CGSize(width: 50, height: 100), wide: 112, tall: 132)
        XCTAssertEqual(high.width, 66, accuracy: 0.01)
        XCTAssertEqual(high.height, 132, accuracy: 0.01)
        let flat = FindPicture.fit(CGSize(width: 100, height: 50), wide: 112, tall: 132)
        XCTAssertEqual(flat.width, 112, accuracy: 0.01)
        XCTAssertEqual(flat.height, 56, accuracy: 0.01)
        XCTAssertEqual(FindPicture.fit(.zero, wide: 10, tall: 20), CGSize(width: 10, height: 20))
    }

    /// Von groß nach klein, und nur die kleinste Seite kommt ohne Wiese aus.
    func testDangerSizesShrink() {
        let stages = DangerSize.all.map(\.stage)
        XCTAssertEqual(stages, stages.sorted(by: >))
        XCTAssertEqual(DangerSize.all.last, .tiny)
        XCTAssertEqual(stages.filter { $0 == 0 }.count, 1)
        // Der schmalere Fund für lange Sätze nimmt den Zeichen nichts weg.
        XCTAssertEqual(DangerSize.compact.sign, DangerSize.tiny.sign)
        XCTAssertLessThan(DangerSize.compact.beside, DangerSize.tiny.beside)
    }

    /// Das Beispiel der Gefahr-Seite trägt in jeder Sprache das Schild und erklärt genau diese Gefahr.
    func testDangerExampleExplainsItsDanger() throws {
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            var find = try demo().renamed(to: bundle.localizedString(forKey: "seed.battery", value: nil, table: nil))
            find.origin = nil
            find.language = code
            find.subjectKind = "thing"
            find.category = FindCategory.tech.rawValue
            find.traits = []
            find.confidence = Certainty.sure.rawValue
            let shown = find.cleaned
            XCTAssertTrue(shown.effectiveSafety.isAlarm, code)
            let facts = ["facts.battery.1", "facts.battery.2"].map { bundle.localizedString(forKey: $0, value: nil, table: nil) }
            XCTAssertEqual(shown.explanation, facts, code)
        }
        XCTAssertNotNil(DemoData.sticker("battery"))
    }

    /// Unter jedem Zeichen steht ein eigenes kurzes Wort, das in eine von drei Spalten passt (auch auf dem iPhone SE).
    func testEveryDangerSignHasAShortWord() {
        let font = UIFont.systemFont(ofSize: 15, weight: .heavy)
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            var seen: Set<String> = []
            for sign in [DangerSign.noHands, .noMouth, .adult] {
                let text = bundle.localizedString(forKey: sign.key, value: nil, table: nil)
                XCTAssertNotEqual(text, sign.key, code)
                XCTAssertLessThanOrEqual(text.count, 22, "\(code): \(text)")
                seen.insert(text)
                for word in text.split(separator: " ") {
                    let width: CGFloat = (String(word) as NSString).size(withAttributes: [.font: font]).width
                    XCTAssertLessThan(width, 98, "\(code): \(word)")
                }
            }
            XCTAssertEqual(seen.count, 3, code)
        }
    }

    /// Kein Wort des Schutzsatzes geht verloren, in keiner Sprache.
    func testWarningKeepsEveryWord() {
        for (code, _) in AppLang.options {
            let bundle = BundleCache.shared.bundle(for: code)
            for level in [SafetyLevel.askAdult, .keepAway, .dontEat] {
                let note = bundle.localizedString(forKey: "safety.\(level.rawValue).note", value: nil, table: nil)
                let parts = DangerHeader.split(note)
                let whole = [parts.head, parts.rest].compactMap { $0 }.joined(separator: " ")
                XCTAssertEqual(whole, note, code)
                if level == .dontEat { XCTAssertNil(parts.head, code) } else { XCTAssertNotNil(parts.head, code) }
            }
        }
        XCTAssertNotNil(DangerHeader.words(for: "Wir gucken nur.").head)
    }
}
