import PhotoCore
import UIKit
import XCTest
@testable import Notenpult

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Säulen auf dem Pult, die Noten darunter und die Überschrift.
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
        XCTAssertTrue(DataEraser.keys.contains(PultHint.tappedKey))
    }

    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AppSprache.key) }

    // MARK: Säulen

    private func columns(_ count: Int, _ screen: CGFloat, selected: Int? = 1) -> PultColumns {
        PultColumns(needs: Array(repeating: 50, count: count), selected: selected, screen: screen, margin: 24, gap: 8)
    }

    func testFourColumnsFitAndTheFifthIsCut() {
        for screen in [CGFloat(375), 393, 420, 440] {
            for count in 1...4 {
                let four = columns(count, screen, selected: 0)
                XCTAssertFalse(four.scrolls)
                XCTAssertEqual(four.widths.reduce(0, +) + 8 * CGFloat(count - 1), screen - 48, accuracy: 0.01)
                if count > 1 { XCTAssertEqual(four.widths[0] / four.widths[1], PultColumns.wide, accuracy: 0.01, "die gewählte ist breiter") }
            }
            let many = columns(5, screen)
            XCTAssertTrue(many.scrolls)
            let four: CGFloat = many.widths.prefix(4).reduce(0, +)
            let seen: CGFloat = screen - 24 - four - 32
            XCTAssertEqual(seen / many.widths[4], 0.45, accuracy: 0.01, "die fünfte ist sichtbar angeschnitten")
            XCTAssertGreaterThanOrEqual(many.widths[4], 44)
        }
    }

    func testAColumnIsNeverNarrowerThanItsLongestWord() {
        let uneven = PultColumns(needs: [40, 60, 64, 90], selected: 1, screen: 375, margin: 24, gap: 8)
        XCTAssertFalse(uneven.scrolls)
        XCTAssertEqual(uneven.widths[3], 90, accuracy: 0.01)
        XCTAssertEqual(uneven.widths.reduce(0, +), 303, accuracy: 0.01)
        for (width, need) in zip(uneven.widths, [CGFloat(40), 60, 64, 90]) { XCTAssertGreaterThanOrEqual(width, need - 0.01) }
        XCTAssertTrue(PultColumns(needs: [100, 100, 100, 100], selected: 1, screen: 375, margin: 24, gap: 8).scrolls, "passt es nicht, wird gerollt")
    }

    func testColumnIsAsHighAsItsTempo() {
        func plan(_ bpm: Int) -> ColumnPlan {
            ColumnPlan(share: ColumnPlan.share(bpm, of: 120), base: 0, size: CGSize(width: 76, height: 400), figure: 30, names: 43, note: 72, isSelected: false, isClean: false)
        }
        XCTAssertEqual(plan(60).top, 200, accuracy: 0.01)
        XCTAssertEqual(plan(120).top, 0, accuracy: 0.01)
        XCTAssertNil(plan(60).note)
        XCTAssertTrue(plan(60).hasHintRoom)
        XCTAssertEqual(ColumnPlan.base(height: 400, columns: [(share: 0.5, need: 120), (share: 1, need: 120)]), 0, "kein Sockel, wenn alles hineinpasst")
    }

    /// Jedes Tempo, jede Höhe: Note, Zahl, Haken und Name bleiben in der Fläche und stoßen nicht aneinander; die Note sitzt auf der Säule.
    func testNothingInAColumnTouches() throws {
        for (height, figure) in [(CGFloat(230), CGFloat(44)), (250, 60), (416, 60)] {
            for target in [30, 60, 120, 240] {
                for bpm in stride(from: 30, through: target, by: 3) {
                    for (isSelected, isClean) in [(true, false), (true, true), (false, true), (false, false)] {
                        let name = "\(height), \(bpm) von \(target), gewählt \(isSelected), sauber \(isClean)"
                        let names: CGFloat = 76, share = ColumnPlan.share(bpm, of: target)
                        let need = ColumnPlan.need(figure: figure, names: names, isClean: isClean)
                        let base = ColumnPlan.base(height: height, columns: [(share: share, need: need)])
                        let plan = ColumnPlan(share: share, base: base, size: CGSize(width: 96, height: height), figure: figure, names: names, note: 72,
                                              isSelected: isSelected, isClean: isClean)
                        let bottom: CGFloat = isClean ? plan.markY + ColumnPlan.markHeight : plan.figureY + plan.figureHeight
                        XCTAssertGreaterThanOrEqual(plan.figureY, plan.top, name)
                        XCTAssertLessThanOrEqual(bottom, height - names + 0.01, name)
                        guard let note = plan.note else {
                            XCTAssertTrue(!isSelected || isClean, name)
                            continue
                        }
                        XCTAssertGreaterThanOrEqual(note.minY, 0, name)
                        XCTAssertGreaterThanOrEqual(note.height, ColumnPlan.leastNote, name)
                        XCTAssertLessThanOrEqual(note.maxY, plan.figureY, name)
                        if plan.isNoteInside { XCTAssertGreaterThan(note.minY, plan.top, name) } else { XCTAssertEqual(note.maxY, plan.top, accuracy: 0.01, name) }
                    }
                }
            }
        }
    }

    // MARK: Noten unter den Säulen

    /// Jeder Abschnitt des Beispiels zeigt seine erste Reihe, groß genug und in der Breite.
    func testNotesOfTheChosenColumn() throws {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        let example = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        for section in example.piece.sections {
            let crop = try XCTUnwrap(SectionCrop.crop(example.photos[0], try XCTUnwrap(section.area)))
            let picture = SheetPicture(crop)
            for width in [CGFloat(359), 377, 404] {
                let start = try XCTUnwrap(NoteStart(section, staves: picture.staves, size: picture.size, hasPage: true, width: width), section.label)
                XCTAssertGreaterThanOrEqual(start.row.pitch, NoteStart.pitch - 0.01)
                XCTAssertLessThan(start.row.height, 150)
                XCTAssertEqual(start.row.pieces.first?.bar, 0, "der Anfang des Abschnitts")
                XCTAssertEqual(start.caption, "Anfang der Takte \(section.fromBar)–\(section.toBar)")
            }
            XCTAssertNil(NoteStart(section, staves: picture.staves, size: picture.size, hasPage: false, width: 377), "ohne Druckseite kein Streifen")
            let unsure = SheetStaves(systems: [0...1], left: 0, right: 1)
            XCTAssertNil(NoteStart(section, staves: unsure, size: picture.size, hasPage: true, width: 377), "unsichere Zeilen: kein Streifen")
        }
    }

    func testCropForTheStandIsTheSameAndRemembered() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        store.seedDemo()
        let piece = try XCTUnwrap(store.todayPiece), section = piece.sections[1]
        let loaded = await store.loadCrop(piece, section)
        let picture = try XCTUnwrap(loaded)
        XCTAssertEqual(store.cropPicture(piece, section)?.staves, picture.staves)
        let key = try XCTUnwrap(store.cropKey(piece, section))
        XCTAssertNotNil(store.crops[key])
        let bare = await store.loadCrop(DemoContent.second(now: Date()), section)
        XCTAssertNil(bare)
    }

    // MARK: Worte

    func testGapIsCountedFromRealNumbers() {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        func text(_ bpm: Int, _ status: SectionStatus = .shaky) -> String { TempoGap.text(SectionState(status: status, currentBpm: bpm), target: 120) }
        XCTAssertEqual(text(76), "Noch 44 Schläge bis zum Zieltempo 120.")
        XCTAssertEqual(text(119), "Noch 1 Schlag bis zum Zieltempo 120.")
        XCTAssertEqual(text(120), "Jetzt einmal sauber im Zieltempo 120.")
        XCTAssertEqual(text(120, .clean), "Sauber im Zieltempo 120")
        XCTAssertEqual(text(108, .clean), "Noch 12 Schläge bis zum Zieltempo 120.", "Ziel danach höher gestellt")
        let piece = DemoContent.etude(now: Date(), practiced: true)
        let spoken = piece.sections.map { TempoGap.spoken($0, target: piece.targetBpm).replacingOccurrences(of: "\u{00A0}", with: " ") }
        XCTAssertEqual(spoken[1], "Läufe · Takte 9–16, 76 Schläge pro Minute. Noch 44 Schläge bis zum Zieltempo 120.")
        XCTAssertTrue(spoken[3].contains("offen"))
    }

    func testHeadlineNamesTheSectionAndTheGap() {
        UserDefaults.standard.set("de", forKey: AppSprache.key)
        var section = DemoContent.etude(now: Date(), practiced: true).sections[1]
        XCTAssertEqual(TempoGap.headline(section, target: 120), "Läufe: noch 44 Schläge bis zum Zieltempo")
        XCTAssertEqual(TempoGap.headline(section, target: 77), "Läufe: noch 1 Schlag bis zum Zieltempo")
        XCTAssertEqual(TempoGap.headline(section, target: 76), "Läufe: jetzt einmal sauber im Zieltempo")
        section.state.status = .clean
        XCTAssertEqual(TempoGap.headline(section, target: 76), "Läufe: sauber im Zieltempo")
        section.label = ""
        XCTAssertEqual(TempoGap.headline(section, target: 76), "Takte\u{00A0}9–16: sauber im Zieltempo")
        XCTAssertEqual(PultView.bigStyle("Läufe: noch 44 Schläge bis zum Zieltempo", width: 345, isSmall: false), .title)
        XCTAssertEqual(PultView.bigStyle(String(repeating: "Durchführung ", count: 9), width: 327, isSmall: true), .title3)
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
        XCTAssertEqual(PultFertig.text(piece), "Noch 12 Schläge bis zum Zieltempo 132.")
    }

    func testNamesInTheColumnsNeverBreakAWordAndStayReadable() {
        var piece = DemoContent.etude(now: Date(), practiced: true)
        piece.sections[1].label = "Zakończenie"
        piece.sections[2].label = "Durchführung mit Überleitung"
        let widths = piece.sections.map { ColumnNames.need($0) }
        let names = ColumnNames(piece.sections, widths: widths)
        XCTAssertEqual(ColumnNames.least, 13)
        XCTAssertEqual(names.size, ColumnNames.least)
        XCTAssertLessThanOrEqual(names.lines, 3)
        for (word, width) in [("Zakończenie", widths[1]), ("Durchführung", widths[2]), ("Überleitung", widths[2])] {
            XCTAssertLessThanOrEqual(TextFit.width(word, names.size), (width - 4) * 0.94 + 0.01, word)
        }
        XCTAssertEqual(ColumnNames(piece.sections, widths: widths.map { $0 * 1.2 }).size, 14, "mit Platz größer")
        XCTAssertEqual(names.entries[1], ColumnNames.Entry(name: "Zakończenie", bars: "9–16"))
        let bare = Piece.manual(title: "Menuett", bars: 32, timeSignature: "3/4", target: 112)
        XCTAssertEqual(ColumnNames.entry(bare.sections[0]).bars, "", "ohne Namen stehen die Takte nicht zweimal da")
    }

    func testMoreThanFourSectionsForTheShots() {
        var piece = DemoContent.etude(now: Date(), practiced: true)
        DemoContent.change(&piece, "six")
        XCTAssertEqual(piece.sections.count, 6)
        XCTAssertFalse(piece.isDone)
        DemoContent.change(&piece, "clean")
        XCTAssertTrue(piece.isDone)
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
