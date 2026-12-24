import XCTest
import UIKit
import PhotoCore
@testable import Notenpult

final class TempoLadderTests: XCTestCase {
    func testStepsRunFromStartToTargetInFours() {
        let ladder = TempoLadder(start: 64, target: 120)
        XCTAssertEqual(ladder.steps.first, 64)
        XCTAssertEqual(ladder.steps.last, 120)
        XCTAssertEqual(ladder.steps.count, 15)
        XCTAssertEqual(Set(zip(ladder.steps, ladder.steps.dropFirst()).map { $1 - $0 }), [4])
    }

    func testTargetNotOnGridIsStillLastStep() {
        let ladder = TempoLadder(start: 60, target: 70)
        XCTAssertEqual(ladder.steps, [60, 64, 68, 70])
    }

    func testTargetBelowStartIsRaisedToStart() {
        let ladder = TempoLadder(start: 90, target: 80)
        XCTAssertEqual(ladder.targetBpm, 90)
        XCTAssertEqual(ladder.steps, [90])
    }

    func testBpmIsClampedTo30To240() {
        XCTAssertEqual(TempoLadder(start: 10, target: 400).startBpm, 30)
        XCTAssertEqual(TempoLadder(start: 10, target: 400).targetBpm, 240)
    }

    func testCleanRaisesByFourUntilTarget() {
        let ladder = TempoLadder(start: 64, target: 72)
        var state = ladder.initialState()
        XCTAssertEqual(state.status, .open)
        state = ladder.clean(state)
        XCTAssertEqual(state.currentBpm, 68)
        XCTAssertEqual(state.status, .shaky)
        state = ladder.clean(state)
        XCTAssertEqual(state.currentBpm, 72)
        XCTAssertEqual(state.status, .shaky, "Erst sauber im Zieltempo gilt der Abschnitt als sauber")
        state = ladder.clean(state)
        XCTAssertEqual(state.currentBpm, 72)
        XCTAssertEqual(state.status, .clean)
        XCTAssertEqual(state.cleanPasses, 3)
    }

    func testCleanNeverOvershootsTarget() {
        let ladder = TempoLadder(start: 60, target: 70)
        var state = SectionState(status: .shaky, currentBpm: 68)
        state = ladder.clean(state)
        XCTAssertEqual(state.currentBpm, 70)
    }

    func testTwoAgainInARowLowersByFour() {
        let ladder = TempoLadder(start: 64, target: 120)
        var state = SectionState(status: .shaky, currentBpm: 80)
        state = ladder.again(state)
        XCTAssertEqual(state.currentBpm, 80, "Einmal nochmal: Tempo bleibt")
        XCTAssertEqual(state.againInRow, 1)
        state = ladder.again(state)
        XCTAssertEqual(state.currentBpm, 76, "Zweimal nochmal in Folge: 4 langsamer")
        XCTAssertEqual(state.againInRow, 0)
    }

    func testCleanResetsAgainCounter() {
        let ladder = TempoLadder(start: 64, target: 120)
        var state = SectionState(status: .shaky, currentBpm: 80)
        state = ladder.again(state)
        state = ladder.clean(state)
        XCTAssertEqual(state.currentBpm, 84)
        state = ladder.again(state)
        XCTAssertEqual(state.currentBpm, 84, "Nach sauber beginnt die Zählung neu")
    }

    func testAgainNeverGoesBelowStart() {
        let ladder = TempoLadder(start: 64, target: 120)
        var state = ladder.initialState()
        for _ in 0..<6 { state = ladder.again(state) }
        XCTAssertEqual(state.currentBpm, 64)
        XCTAssertEqual(state.status, .shaky)
    }

    func testAgainOnCleanSectionMakesItShaky() {
        let ladder = TempoLadder(start: 64, target: 72)
        let clean = SectionState(status: .clean, currentBpm: 72)
        XCTAssertEqual(ladder.again(clean).status, .shaky)
    }

    func testProgressCountsSteps() {
        let ladder = TempoLadder(start: 64, target: 80)   // 64, 68, 72, 76, 80
        XCTAssertEqual(ladder.progress(ladder.initialState()), 0)
        XCTAssertEqual(ladder.progress(SectionState(status: .shaky, currentBpm: 72)), 2.0 / 5.0, accuracy: 0.0001)
        XCTAssertEqual(ladder.progress(SectionState(status: .shaky, currentBpm: 80)), 4.0 / 5.0, accuracy: 0.0001)
        XCTAssertEqual(ladder.progress(SectionState(status: .clean, currentBpm: 80)), 1)
    }

    func testPieceProgressIsWeightedByBars() {
        var piece = Piece.from(try! SheetMusicFixture.analysis())
        // Abschnitt 1 (8 Takte) sauber, Rest offen.
        piece.sections[0].state = SectionState(status: .clean, currentBpm: piece.targetBpm)
        let total = Double(piece.sections.reduce(0) { $0 + $1.bars })
        XCTAssertEqual(piece.progress, 8.0 / total, accuracy: 0.0001)
        XCTAssertEqual(piece.count(.clean), 1)
        XCTAssertEqual(piece.count(.open), piece.sections.count - 1)
    }

    func testNextSectionPrefersShakyOverOpen() {
        var piece = Piece.from(try! SheetMusicFixture.analysis())
        XCTAssertEqual(piece.nextSection?.id, piece.sections[0].id)
        piece.sections[2].state.status = .shaky
        XCTAssertEqual(piece.nextSection?.id, piece.sections[2].id)
    }

    func testChangingTargetKeepsSectionsInsideLadder() {
        var piece = Piece.from(try! SheetMusicFixture.analysis())
        piece.sections[0].state.currentBpm = 116
        piece.setTarget(100)
        XCTAssertEqual(piece.targetBpm, 100)
        XCTAssertEqual(piece.sections[0].state.currentBpm, 100)
        XCTAssertTrue(piece.sections.allSatisfy { $0.startBpm <= 100 })
    }

    func testTapTempo() {
        var tap = TapTempo()
        XCTAssertNil(tap.tap(at: 10.0))
        XCTAssertEqual(tap.tap(at: 10.5), 120)
        XCTAssertEqual(tap.tap(at: 11.0), 120)
        // Nach langer Pause beginnt die Messung neu.
        XCTAssertNil(tap.tap(at: 20.0))
        XCTAssertEqual(tap.tap(at: 21.0), 60)
    }

    func testMeterBeats() {
        XCTAssertEqual(Meter.beats("4/4"), 4)
        XCTAssertEqual(Meter.beats("3/4"), 3)
        XCTAssertEqual(Meter.beats("6/8"), 6)
        XCTAssertEqual(Meter.beats("C"), 4)
        XCTAssertEqual(Meter.beats("¢"), 2)
        XCTAssertEqual(Meter.beats(""), 4)
    }

    func testAutoSectionsCoverAllBars() {
        let sections = Meter.autoSections(totalBars: 38)
        XCTAssertEqual(sections.first?.fromBar, 1)
        XCTAssertEqual(sections.last?.toBar, 38)
        for (a, b) in zip(sections, sections.dropFirst()) { XCTAssertEqual(b.fromBar, a.toBar + 1) }
        XCTAssertTrue(sections.allSatisfy { $0.toBar - $0.fromBar + 1 >= 4 })
    }

    func testClickBarHasOneBeatPerQuarterAndAccentOnOne() {
        let samples = ClickSound.bar(bpm: 120, beats: 3, sampleRate: 1000)
        XCTAssertEqual(samples.count, 3 * 500)
        let accentPeak = samples[0..<30].map { abs($0) }.max() ?? 0
        let beatPeak = samples[500..<530].map { abs($0) }.max() ?? 0
        XCTAssertGreaterThan(accentPeak, beatPeak)
        XCTAssertEqual(samples[200], 0)
    }
}

final class PracticePlanTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func date(_ day: Int, hour: Int = 10) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    func testDaysLeft() {
        XCTAssertEqual(PracticePlan.daysLeft(until: date(26), from: date(14, hour: 23), calendar: calendar), 12)
        XCTAssertEqual(PracticePlan.daysLeft(until: date(14, hour: 8), from: date(14, hour: 20), calendar: calendar), 0)
        XCTAssertEqual(PracticePlan.daysLeft(until: date(10), from: date(14), calendar: calendar), 0)
    }

    func testSectionsPerDayRoundsUp() {
        XCTAssertEqual(PracticePlan.sectionsPerDay(pending: 5, practiceDays: 3), 2)
        XCTAssertEqual(PracticePlan.sectionsPerDay(pending: 6, practiceDays: 3), 2)
        XCTAssertEqual(PracticePlan.sectionsPerDay(pending: 5, practiceDays: 0), 5)
        XCTAssertEqual(PracticePlan.sectionsPerDay(pending: 0, practiceDays: 4), 0)
    }

    func testScheduleCoversAllPendingSectionsAndEndsWithRunThrough() throws {
        var piece = Piece.from(try SheetMusicFixture.analysis())
        piece.performanceDate = date(19)  // 5 Tage: 4 Übetage + 1 Tag Durchspielen
        piece.sections[0].state.status = .clean
        let plan = PracticePlan.schedule(piece, from: date(14), calendar: calendar)
        XCTAssertEqual(plan.count, 5)
        XCTAssertTrue(plan.last?.isRunThrough ?? false)
        XCTAssertEqual(calendar.startOfDay(for: plan[0].date), calendar.startOfDay(for: date(14)))
        let planned = Set(plan.flatMap(\.sectionIDs))
        let pending = Set(piece.sections.filter { $0.state.status != .clean }.map(\.id))
        XCTAssertEqual(planned, pending)
        XCTAssertFalse(planned.contains(piece.sections[0].id), "Saubere Abschnitte kommen nicht in den Plan")
        XCTAssertTrue(plan.dropLast().allSatisfy { $0.sectionIDs.count == 1 })
    }

    func testShakySectionsComeFirst() throws {
        var piece = Piece.from(try SheetMusicFixture.analysis())
        piece.sections[3].state.status = .shaky
        XCTAssertEqual(PracticePlan.pendingSections(piece).first?.id, piece.sections[3].id)
    }

    func testPerformanceTodayIsRunThroughOnly() throws {
        var piece = Piece.from(try SheetMusicFixture.analysis())
        piece.performanceDate = date(14, hour: 19)
        let plan = PracticePlan.schedule(piece, from: date(14), calendar: calendar)
        XCTAssertEqual(plan.count, 1)
        XCTAssertTrue(plan[0].isRunThrough)
    }

    func testNoDateNoPlan() throws {
        let piece = Piece.from(try SheetMusicFixture.analysis())
        XCTAssertTrue(PracticePlan.schedule(piece, from: date(14), calendar: calendar).isEmpty)
    }

    func testWeekPlanOnlyFromTwoWeeks() throws {
        var piece = Piece.from(try SheetMusicFixture.analysis())
        piece.performanceDate = date(27)  // 13 Tage: Tag-für-Tag-Plan
        XCTAssertTrue(WeekPlan.weeks(piece, from: date(14), calendar: calendar).isEmpty)
        piece.performanceDate = date(28)  // 14 Tage: zwei Wochen
        XCTAssertEqual(WeekPlan.weeks(piece, from: date(14), calendar: calendar).count, 2)
    }

    func testWeekPlanRisesToTargetAndEndsWithBuffer() throws {
        var piece = Piece.from(try SheetMusicFixture.analysis())
        piece.performanceDate = calendar.date(byAdding: .day, value: 41, to: date(14))
        piece.sections[0].state.status = .clean
        let weeks = WeekPlan.weeks(piece, from: date(14), calendar: calendar)
        XCTAssertEqual(weeks.count, 6)
        XCTAssertTrue(weeks[0].isCurrent)
        XCTAssertTrue(weeks.last?.isBuffer ?? false)
        XCTAssertTrue(weeks.last?.goals.isEmpty ?? false)
        XCTAssertFalse(weeks[0].goals.contains { $0.sectionID == piece.sections[0].id }, "Saubere Abschnitte haben kein Wochenziel")
        let lastPractice = weeks[weeks.count - 2]
        for goal in lastPractice.goals {
            XCTAssertEqual(goal.bpm, piece.targetBpm, "Vorletzte Woche: Zieltempo")
        }
        // Ziele steigen nie und liegen auf Stufen der Tempo-Leiter.
        for section in piece.sections.dropFirst() {
            let ladder = piece.ladder(for: section)
            let bpms = weeks.dropLast().compactMap { $0.goals.first { $0.sectionID == section.id }?.bpm }
            XCTAssertEqual(bpms, bpms.sorted())
            XCTAssertTrue(bpms.allSatisfy { ladder.steps.contains($0) })
        }
        // Die letzte Übewoche endet am Tag vor dem Auftritt.
        XCTAssertEqual(PracticePlan.daysLeft(until: piece.performanceDate!, from: weeks.last!.end, calendar: calendar), 1)
    }

    func testTodayPiecePrefersSelectionThenNextPerformance() throws {
        var a = Piece.from(try SheetMusicFixture.analysis(), now: date(1))
        var b = Piece.from(try SheetMusicFixture.analysis(), now: date(2))
        a.performanceDate = date(30)
        b.performanceDate = date(20)
        XCTAssertEqual(PracticePlan.todayPiece([a, b], selected: nil, sessions: [], now: date(14), calendar: calendar)?.id, b.id)
        XCTAssertEqual(PracticePlan.todayPiece([a, b], selected: a.id, sessions: [], now: date(14), calendar: calendar)?.id, a.id)
    }

    func testDiaryWeekSumsMinutesWithoutTeacherNotes() {
        let now = date(14, hour: 20)
        let sessions = [
            PracticeSession(date: date(14, hour: 9), minutes: 20, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: ""),
            PracticeSession(date: date(13), minutes: 15, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: ""),
            PracticeSession(date: date(13), minutes: 30, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: "", isTeacherNote: true),
            PracticeSession(date: date(1), minutes: 40, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: "")
        ]
        let week = DiaryMath.week(sessions, now: now, calendar: calendar)
        XCTAssertEqual(week.perDay.count, 7)
        XCTAssertEqual(week.perDay.last, 20)
        XCTAssertEqual(week.minutes, 35)
        XCTAssertEqual(week.days, 2)
    }
}

final class SheetMusicDecodingTests: XCTestCase {
    func testDemoAnswerDecodes() throws {
        let analysis = try SheetMusicFixture.demo()
        XCTAssertTrue(analysis.isSheetMusic)
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.composer, "", "Eigene Etüde, kein fremdes Werk")
        XCTAssertEqual(analysis.timeSignature, "4/4")
        XCTAssertEqual(analysis.tempoBpm, 120)
        XCTAssertEqual(analysis.totalBars, 32)
        XCTAssertEqual(analysis.sections.count, 4)
        XCTAssertEqual(analysis.sections.last?.toBar, 32)
        XCTAssertEqual(analysis.hardSpots.first?.kind, "fast_run")
        XCTAssertEqual(Confidence(analysis.confidence), .high)
    }

    func testRecipeShapedAnswerDecodes() throws {
        let analysis = try SheetMusicFixture.analysis()
        XCTAssertEqual(analysis.sections.count, 5)
        XCTAssertEqual(analysis.sections[1].startBpm, 64)
        XCTAssertEqual(analysis.hardSpots.first?.howToPractice, "Langsam, punktiert.")
        XCTAssertEqual(analysis.level, "elementary")
    }

    func testNotSheetMusicIsRejected() throws {
        let json = """
        {"is_sheet_music": false, "title": "", "composer": "", "instrument": "", "key": "", "time_signature": "",
         "tempo_marking": "", "tempo_bpm": 0, "total_bars": 0, "pages_seen": 0, "level": "unknown", "sections": [],
         "hard_spots": [], "first_step": "", "confidence": "low", "missing_photo": "", "note": "Kein Notenblatt.", "answer": ""}
        """
        let analysis = try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(json.utf8))
        XCTAssertFalse(analysis.isUsable)
    }

    func testMissingFieldsGetDefaults() throws {
        let json = #"{"is_sheet_music": true, "total_bars": 16}"#
        let analysis = try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(json.utf8))
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.sections.count, 0)
        let piece = Piece.from(analysis)
        XCTAssertEqual(piece.sections.count, 2, "Ohne Vorschlag: Abschnitte zu 8 Takten")
        XCTAssertEqual(piece.targetBpm, Meter.defaultTarget)
    }

    func testPieceFromAnalysisClampsStartTempo() throws {
        let piece = Piece.from(try SheetMusicFixture.analysis())
        XCTAssertEqual(piece.targetBpm, 120)
        XCTAssertEqual(piece.sections.map(\.startBpm), [72, 64, 68, 72, 68])
        XCTAssertTrue(piece.sections.allSatisfy { $0.state.status == .open && $0.state.currentBpm == $0.startBpm })
        XCTAssertEqual(piece.hardSpots.count, 2)
    }

    @MainActor
    func testStoreSavesAndLoads() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let piece = Piece.from(try SheetMusicFixture.analysis())
        let store = PieceStore(folder: folder)
        store.add(piece)
        store.record(clean: true, pieceID: piece.id, sectionID: piece.sections[0].id)
        let reloaded = PieceStore(folder: folder)
        XCTAssertEqual(reloaded.pieces.count, 1)
        XCTAssertEqual(reloaded.pieces[0].sections[0].state.currentBpm, 76)
        XCTAssertEqual(reloaded.pieces[0].sections[0].state.status, .shaky)
        XCTAssertEqual(reloaded.selectedPieceID, piece.id)
    }
}

final class TunerTests: XCTestCase {
    func testA440IsAInTune() throws {
        let reading = try XCTUnwrap(NoteMath.reading(frequency: 440))
        XCTAssertEqual(reading.midi, 69)
        XCTAssertEqual(reading.cents, 0, accuracy: 0.001)
        XCTAssertEqual(NoteMath.name(midi: reading.midi, system: .german), "A")
        XCTAssertEqual(NoteMath.octave(midi: reading.midi), 4)
    }

    func testGermanNamesUseH() throws {
        let h = try XCTUnwrap(NoteMath.reading(frequency: 493.88))
        XCTAssertEqual(NoteMath.name(midi: h.midi, system: .german), "H")
        let b = try XCTUnwrap(NoteMath.reading(frequency: 466.16))
        XCTAssertEqual(NoteMath.name(midi: b.midi, system: .german), "B")
        XCTAssertEqual(NoteMath.name(midi: b.midi, system: .english), "B♭")
        XCTAssertEqual(NoteMath.name(midi: h.midi, system: .english), "B")
        XCTAssertEqual(NoteMath.name(midi: b.midi, system: .dutch), "Bes")
        XCTAssertEqual(NoteMath.name(midi: 61, system: .german), "Cis")
        XCTAssertEqual(NoteMath.name(midi: 63, system: .german), "Es")
    }

    func testSolfegeNames() {
        XCTAssertEqual(NoteMath.name(midi: 60, system: .solfegeFrench), "Do")
        XCTAssertEqual(NoteMath.name(midi: 62, system: .solfegeFrench), "Ré")
        XCTAssertEqual(NoteMath.name(midi: 62, system: .solfege), "Re")
        XCTAssertEqual(NoteMath.name(midi: 71, system: .solfege), "Si")
        XCTAssertEqual(NoteMath.system(for: "it"), .solfege)
        XCTAssertEqual(NoteMath.system(for: "pl"), .german)
    }

    func testMiddleC() throws {
        let c = try XCTUnwrap(NoteMath.reading(frequency: 261.63))
        XCTAssertEqual(c.midi, 60)
        XCTAssertEqual(NoteMath.octave(midi: c.midi), 4)
        XCTAssertEqual(c.cents, 0, accuracy: 0.1)
    }

    func testCentsSharpAndFlat() throws {
        let sharp = try XCTUnwrap(NoteMath.reading(frequency: 445))
        XCTAssertEqual(sharp.midi, 69)
        XCTAssertEqual(sharp.cents, 19.56, accuracy: 0.05)
        let flat = try XCTUnwrap(NoteMath.reading(frequency: 435))
        XCTAssertEqual(flat.cents, -19.79, accuracy: 0.05)
    }

    func testConcertPitchChangesReference() throws {
        let reading = try XCTUnwrap(NoteMath.reading(frequency: 442, a4: 442))
        XCTAssertEqual(reading.midi, 69)
        XCTAssertEqual(reading.cents, 0, accuracy: 0.001)
        let at440 = try XCTUnwrap(NoteMath.reading(frequency: 442, a4: 440))
        XCTAssertEqual(at440.cents, 7.85, accuracy: 0.05)
        XCTAssertEqual(NoteMath.frequency(midi: 57, a4: 440), 220, accuracy: 0.001)
    }

    func testInvalidFrequency() {
        XCTAssertNil(NoteMath.reading(frequency: 0))
        XCTAssertNil(NoteMath.reading(frequency: -5))
    }

    func testYinFindsSinePitch() throws {
        for target in [110.0, 220.0, 440.0, 659.25] {
            let samples = Self.sine(frequency: target, sampleRate: 44_100, count: 4096)
            let found = try XCTUnwrap(PitchDetector.detect(samples, sampleRate: 44_100), "\(target) Hz")
            XCTAssertEqual(found, target, accuracy: target * 0.005, "\(target) Hz")
        }
    }

    func testYinIgnoresSilence() {
        XCTAssertNil(PitchDetector.detect([Float](repeating: 0, count: 4096), sampleRate: 44_100))
    }

    static func sine(frequency: Double, sampleRate: Double, count: Int) -> [Float] {
        (0..<count).map { Float(0.5 * sin(2 * Double.pi * frequency * Double($0) / sampleRate)) }
    }
}

final class PhotoAreaTests: XCTestCase {
    func testSectionPositionIsTakenFromAnalysis() throws {
        let piece = Piece.from(try SheetMusicFixture.analysis())
        let area = try XCTUnwrap(piece.sections[0].area)
        XCTAssertEqual(area.pageIndex, 0)
        XCTAssertEqual(area.top, 0.12, accuracy: 0.0001)
        XCTAssertEqual(area.bottom, 0.30, accuracy: 0.0001)
    }

    func testTooSmallOrMissingPositionIsIgnored() throws {
        let piece = Piece.from(try SheetMusicFixture.analysis())
        XCTAssertNil(piece.sections[1].area, "nur 1 % hoch: unstimmig")
        XCTAssertNil(piece.sections[2].area, "keine Angabe")
        XCTAssertNil(PhotoArea(page: 0, top: 10, bottom: 40))
        XCTAssertNil(PhotoArea(page: 1, top: 50, bottom: 120))
        XCTAssertTrue(SheetMarks.canMark(piece.sections))
    }

    func testTagShowsBarsAndName() throws {
        let piece = Piece.from(try SheetMusicFixture.analysis())
        XCTAssertEqual(SheetMarks.tag(piece.sections[0]), "1–8 · Thema")
        XCTAssertEqual(SheetMarks.tag(piece.sections[1]), "9–15")
    }

    @MainActor
    func testPhotosAreStoredLocallyAndRemovedWithPiece() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = PieceStore(folder: folder)
        var piece = Piece.from(try SheetMusicFixture.analysis())
        let image = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        store.attachPhotos([image], to: &piece)
        store.add(piece)
        XCTAssertEqual(piece.photoFiles?.count, 1)
        let loaded = try XCTUnwrap(store.photo(of: piece, page: 0))
        let area = try XCTUnwrap(piece.sections[0].area)
        let crop = try XCTUnwrap(SectionCrop.crop(loaded, area))
        XCTAssertLessThan(crop.size.height, loaded.size.height / 2)
        store.delete(piece.id)
        XCTAssertNil(store.photo(of: piece, page: 0))
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Beispiel-Antworten im Format des Rezepts `sheetmusic`.
enum SheetMusicFixture {
    static func demo() throws -> SheetMusicAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSheetMusic", withExtension: "json"))
        return try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(contentsOf: url))
    }

    static func analysis() throws -> SheetMusicAnalysis {
        let json = """
        {
          "is_sheet_music": true, "title": "Sonatine", "composer": "M. Clementi", "instrument": "Klavier",
          "key": "C-Dur", "time_signature": "4/4", "tempo_marking": "Allegro", "tempo_bpm": 120, "total_bars": 38,
          "pages_seen": 1, "level": "elementary",
          "sections": [
            {"from_bar": 1, "to_bar": 8, "label": "Thema", "difficulty": 2, "start_bpm": 72, "tip": "Rechte Hand allein.", "page": 1, "y_top": 12, "y_bottom": 30},
            {"from_bar": 9, "to_bar": 15, "label": "", "difficulty": 4, "start_bpm": 64, "tip": "", "page": 1, "y_top": 30, "y_bottom": 31},
            {"from_bar": 16, "to_bar": 23, "label": "Mittelteil", "difficulty": 3, "start_bpm": 68, "tip": ""},
            {"from_bar": 24, "to_bar": 31, "label": "Reprise", "difficulty": 2, "start_bpm": 72, "tip": ""},
            {"from_bar": 32, "to_bar": 38, "label": "Schluss", "difficulty": 3, "start_bpm": 68, "tip": ""}
          ],
          "hard_spots": [
            {"bar": 11, "kind": "fast_run", "what": "Lauf", "how_to_practice": "Langsam, punktiert."},
            {"bar": 36, "kind": "chords", "what": "Akkorde", "how_to_practice": "Hände getrennt."}
          ],
          "first_step": "Thema bei 72.", "confidence": "medium", "missing_photo": "", "note": "", "answer": ""
        }
        """
        return try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(json.utf8))
    }
}
