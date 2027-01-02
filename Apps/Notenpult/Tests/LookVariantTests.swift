import PhotoCore
import UIKit
import XCTest
@testable import Notenpult

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Säulen auf dem Pult und was darunter und darüber steht.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(DataEraser.keys.contains(LookVariant.storageKey), "„Alles löschen“ setzt die Wahl zurück")
    }

    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AppSprache.key) }

    // MARK: Säulen

    /// Nie ist eine Säule angeschnitten: bis fünf alle, darüber immer vier ganze.
    func testOnlyWholeColumnsAreShown() {
        for screen in [CGFloat(375), 393, 420, 440] {
            let wanted: CGFloat = screen > 375 ? 38 : 34
            for count in 1...12 {
                let gap = PultColumns.gap(count, wanted: 10)
                let columns = PultColumns(count: count, screen: screen, margin: 24, gap: gap)
                XCTAssertEqual(columns.scrolls, count > 5)
                let shown: Int = columns.scrolls ? PultColumns.whole : count
                XCTAssertEqual(columns.width * CGFloat(shown) + gap * CGFloat(shown - 1), screen - 48, accuracy: 0.01, "keine angeschnitten")
                XCTAssertGreaterThanOrEqual(columns.width, 58, "gut zu treffen, Namen lesbar")
                let figure = PultColumns.figure([60, 96, 240], width: columns.width, wanted: wanted)
                XCTAssertLessThanOrEqual(TextFit.width("240", figure, weight: .regular), columns.width, "dreistelliges Tempo passt")
                XCTAssertGreaterThanOrEqual(figure, 24, "gut zu lesen")
                if count != 5 { XCTAssertEqual(figure, wanted) }
            }
        }
    }

    /// Der Pfeil nennt, wie viele noch kommen, und führt bis zur letzten; die gewählte Säule ist immer zu sehen.
    func testArrowsReachEveryColumn() {
        XCTAssertEqual(PultPages.after(0, count: 9), 5)
        XCTAssertEqual(PultPages.after(0, count: 6), 2)
        for count in 6...12 {
            var start = 0
            var seen: Set<Int> = Set(0..<PultColumns.whole)
            for _ in 0..<count where PultPages.after(start, count: count) > 0 {
                start = PultPages.next(start, count: count)
                seen.formUnion(start..<(start + PultColumns.whole))
            }
            XCTAssertEqual(seen, Set(0..<count))
            XCTAssertEqual(PultPages.after(start, count: count), 0)
            for _ in 0..<count { start = PultPages.previous(start) }
            XCTAssertEqual(start, 0)
            for index in 0..<count {
                for from in 0...PultPages.last(count) {
                    let shown: Int = PultPages.start(showing: index, from: from, count: count)
                    XCTAssertTrue((shown..<(shown + PultColumns.whole)).contains(index), "\(index) von \(count)")
                    XCTAssertLessThanOrEqual(shown + PultColumns.whole, count)
                }
            }
        }
    }

    /// Sechs Abschnitte: Unter jeder Säule steht ihr Name ganz, auch auf dem SE.
    func testNamesStayReadableWithSixSections() {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        var piece = DemoContent.etude(now: Date(), practiced: true)
        DemoContent.change(&piece, "six")
        let columns = PultColumns(count: 6, screen: 375, margin: 24, gap: PultColumns.gap(6, wanted: 10))
        let names = ColumnNames(piece.sections, width: columns.width)
        XCTAssertGreaterThanOrEqual(names.size, 12)
        XCTAssertEqual(names.entries[2].name, piece.sections[2].label)
        for entry in names.entries { XCTAssertLessThanOrEqual(TextFit.width(entry.name, names.size), columns.width, entry.name) }
    }

    func testColumnIsAsHighAsItsTempo() {
        let ladder = TempoLadder(start: 60, target: 120), size = CGSize(width: 85, height: 400)
        func plan(_ bpm: Int) -> ColumnPlan { ColumnPlan(bpm: bpm, ladder: ladder, size: size, figure: 38, note: 64, isSelected: false) }
        XCTAssertEqual(plan(60).top, 200, accuracy: 0.01)
        XCTAssertEqual(plan(120).top, 0, accuracy: 0.01)
        XCTAssertNil(plan(60).note)
        XCTAssertTrue(plan(60).lines.isEmpty, "Striche nur beim gewählten Abschnitt")
    }

    /// Jedes Tempo, jede Höhe: Note, Zahl und Säule bleiben in der Fläche und stoßen nicht aneinander; die Note sitzt auf der Säule.
    func testNoteAndNumberNeverTouch() throws {
        for height in [CGFloat(180), 280, 416] {
            for target in [30, 60, 120, 240] {
                for start in stride(from: 30, through: target, by: 15) {
                    let ladder = TempoLadder(start: start, target: target)
                    for bpm in ladder.steps {
                        let name = "\(height), \(bpm) von \(target)"
                        let size = CGSize(width: 74, height: height)
                        let plan = ColumnPlan(bpm: bpm, ladder: ladder, size: size, figure: 38, note: 64, isSelected: true)
                        let note = try XCTUnwrap(plan.note), figure = CGRect(x: 0, y: plan.figureY, width: 74, height: plan.figureHeight)
                        XCTAssertFalse(note.insetBy(dx: 0, dy: 0.01).intersects(figure), name)
                        XCTAssertGreaterThanOrEqual(min(note.minY, figure.minY), 0, name)
                        XCTAssertLessThanOrEqual(max(note.maxY, figure.maxY), height, name)
                        XCTAssertGreaterThanOrEqual(note.height, ColumnPlan.leastNote, name)
                        if plan.isNoteInside {
                            XCTAssertGreaterThan(note.minY, plan.top, name)
                        } else {
                            XCTAssertLessThanOrEqual(note.maxY, plan.top + 0.01, name)
                            XCTAssertEqual(note.maxY, min(plan.top, figure.minY), accuracy: 0.01, "nicht in der Luft: " + name)
                        }
                    }
                }
            }
        }
    }

    /// Der Haken gehört zur Zahl, auch wenn das Ziel nach „sauber“ höher gestellt wurde, und bleibt in der Fläche.
    func testCheckmarkSitsRightUnderTheNumber() throws {
        for height in [CGFloat(180), 280, 416] {
            for bpm in stride(from: 30, through: 240, by: 1) {
                for isSelected in [false, true] {
                    let name = "\(height), \(bpm), \(isSelected)"
                    let plan = ColumnPlan(bpm: bpm, ladder: TempoLadder(start: 30, target: 240), size: CGSize(width: 74, height: height), figure: 38,
                                          note: 64, isSelected: isSelected, isClean: true)
                    let mark = try XCTUnwrap(plan.markY)
                    XCTAssertEqual(mark, plan.figureY + plan.figureHeight, accuracy: 0.01, name)
                    XCTAssertGreaterThanOrEqual(plan.figureY, 0, name)
                    XCTAssertLessThanOrEqual(mark + ColumnPlan.mark, height, name)
                    // Ganz auf der Füllung oder ganz darüber: Sonst wäre er halb unsichtbar.
                    XCTAssertTrue(plan.figureY >= plan.top || mark + ColumnPlan.mark <= plan.top, name)
                    if let note = plan.note, !plan.isNoteInside { XCTAssertLessThanOrEqual(note.maxY, min(plan.top, plan.figureY) + 0.01, name) }
                }
            }
        }
        let open = ColumnPlan(bpm: 76, ladder: TempoLadder(start: 60, target: 120), size: CGSize(width: 74, height: 280), figure: 38, note: 64, isSelected: false)
        XCTAssertNil(open.markY)
    }

    func testFewStepLinesThatLeaveTheNoteFree() throws {
        let plan = ColumnPlan(bpm: 76, ladder: TempoLadder(start: 64, target: 120), size: CGSize(width: 85, height: 407), figure: 38, note: 64, isSelected: true)
        XCTAssertFalse(plan.lines.isEmpty)
        XCTAssertLessThanOrEqual(plan.lines.count, 6, "höchstens jede zweite Stufe")
        for (a, b) in zip(plan.lines, plan.lines.dropFirst()) { XCTAssertGreaterThanOrEqual(a - b, ColumnPlan.lineGap) }
        let note = try XCTUnwrap(plan.note)
        for line in plan.lines where line > note.minY && line < note.maxY {
            for part in plan.parts(of: line, width: 85) {
                XCTAssertTrue(part.upperBound < note.minX || part.lowerBound > note.maxX)
            }
        }
    }

    // MARK: Worte

    func testGapIsCountedFromRealNumbers() {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        func text(_ bpm: Int, _ status: SectionStatus = .shaky) -> String { TempoGap.text(SectionState(status: status, currentBpm: bpm), target: 120) }
        XCTAssertEqual(text(76), "Noch 44 Schläge pro Minute bis zum Zieltempo 120.")
        XCTAssertEqual(text(119), "Noch 1 Schlag pro Minute bis zum Zieltempo 120.")
        XCTAssertEqual(text(120), "Jetzt einmal sauber im Zieltempo 120.")
        XCTAssertEqual(text(120, .clean), "Sauber im Zieltempo 120")
        XCTAssertEqual(text(108, .clean), "Noch 12 Schläge pro Minute bis zum Zieltempo 120.", "Ziel danach höher gestellt")
        let piece = DemoContent.etude(now: Date(), practiced: true)
        let spoken = piece.sections.map { TempoGap.spoken($0, target: piece.targetBpm).replacingOccurrences(of: "\u{00A0}", with: " ") }
        XCTAssertEqual(spoken[1], "Läufe · Takte 9–16, 76 Schläge pro Minute. Noch 44 Schläge pro Minute bis zum Zieltempo 120.")
        XCTAssertTrue(spoken[3].contains("offen"))
    }

    func testBigSentenceLeavesTheGoalToTheLine() {
        defer { UserDefaults.standard.removeObject(forKey: AppSprache.key) }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            UserDefaults.standard.set(language, forKey: AppSprache.key)
            for (bpm, status) in [(76, SectionStatus.shaky), (119, .shaky), (120, .shaky), (120, .clean)] {
                let text = TempoGap.headline(SectionState(status: status, currentBpm: bpm), target: 120)
                XCTAssertFalse(text.isEmpty || text.contains("pult.short"), language)
                XCTAssertFalse(text.contains("120"), "das Ziel steht nur an der Linie: " + language)
            }
        }
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        XCTAssertEqual(TempoGap.headline(SectionState(status: .shaky, currentBpm: 76), target: 120), "Es fehlen 44 Schläge pro Minute")
        XCTAssertEqual(TempoGap.headline(SectionState(status: .shaky, currentBpm: 119), target: 120), "Es fehlt 1 Schlag pro Minute")
    }

    func testReachedOnlyIfEverySectionIsThere() {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        var piece = DemoContent.etude(now: Date(), practiced: true)
        DemoContent.change(&piece, "clean")
        XCTAssertTrue(piece.isDone)
        XCTAssertEqual(PultFertig.text(piece), "Zieltempo erreicht")
        XCTAssertEqual(PultFertig.bpm(piece), 120)
        piece.setTarget(132)
        XCTAssertEqual(PultFertig.bpm(piece), 120)
        XCTAssertEqual(PultFertig.text(piece), "Noch 12 Schläge pro Minute bis zum Zieltempo 132.")
    }

    func testNamesUnderTheColumnsNeverBreakAWord() {
        var piece = DemoContent.etude(now: Date(), practiced: true)
        piece.sections[1].label = "Zakończenie"
        piece.sections[2].label = "Durchführung mit Überleitung"
        let names = ColumnNames(piece.sections, width: 78)
        XCTAssertGreaterThanOrEqual(names.size, ColumnNames.least)
        XCTAssertEqual(names.lines, 3)
        for word in ["Zakończenie", "Durchführung", "Überleitung"] { XCTAssertLessThanOrEqual(TextFit.width(word, names.size), 79, word) }
        XCTAssertEqual(names.entries[1], ColumnNames.Entry(name: "Zakończenie", bars: "9–16"))
        // In schmalen Säulen stehen statt zu langer Namen nur die Takte.
        let narrow = ColumnNames(piece.sections, width: 50)
        XCTAssertEqual(narrow.entries[1], ColumnNames.Entry(name: "9–16", bars: ""))
        XCTAssertLessThanOrEqual(TextFit.width("9–16", narrow.size), 50)
        let bare = Piece.manual(title: "Menuett", bars: 32, timeSignature: "3/4", target: 112)
        XCTAssertEqual(ColumnNames(bare.sections, width: 78).entries[0].bars, "", "ohne Namen stehen die Takte nicht zweimal da")
    }

    func testMoreThanFourSectionsForTheShots() {
        var piece = DemoContent.etude(now: Date(), practiced: true)
        DemoContent.change(&piece, "six")
        XCTAssertEqual(piece.sections.count, 6)
        XCTAssertFalse(piece.isDone)
        DemoContent.change(&piece, "clean")
        XCTAssertTrue(piece.isDone)
        var long = DemoContent.etude(now: Date(), practiced: true)
        DemoContent.change(&long, "nine")
        XCTAssertEqual(long.sections.count, 9)
        XCTAssertEqual(long.sections.last?.toBar, 72)
    }

    // MARK: Beispiele

    func testPieceWithoutPhotoLiesOnTheStandForTheShots() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        store.seedDemo(variant: "second")
        XCTAssertEqual(store.todayPiece?.isExample, false)
        XCTAssertEqual(store.todayPiece?.nextSection?.fromBar, 9)
    }
}
