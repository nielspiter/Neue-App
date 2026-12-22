import XCTest
import SwiftUI
import SwiftData
import PhotoCore
@testable import Rotstift

/// Abnahme der Design-Prüfung Lauf 5 (Rotstift-D13 bis D30): geprüft wird die Regel hinter dem Bild, ohne Bildschirm.
final class DesignTests: XCTestCase {
    private func rechnen() throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    // MARK: D14: Kinder-Chips mit Kreuz zuerst

    @MainActor
    func testChildChipsPutCrossesFirstAndLeaveOutOpenTasks() throws {
        var analysis = try rechnen()
        let number = { (chip: ChildChip) in analysis.tasks[chip.index].number }
        // a falsch, e offen (keine Chip), b, c, d, f richtig.
        let chips = childChipOrder(analysis.tasks)
        XCTAssertEqual(chips.map(number), ["a", "b", "c", "d", "f"])
        XCTAssertEqual(chips.first?.kind, .cross)
        XCTAssertEqual(chips.dropFirst().map(\.kind), [.check, .check, .check, .check])

        // e als falsch entschieden, b nur halb richtig: Kreuze (a, e), dann halber Haken (b), dann Haken.
        let e = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "e" })
        analysis.tasks[e].decide(correct: false)
        let b = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "b" })
        analysis.tasks[b].pointsMax = 2
        analysis.tasks[b].setPoints(1)
        let decided = childChipOrder(analysis.tasks)
        XCTAssertEqual(decided.map(number), ["a", "e", "b", "c", "d", "f"])
        XCTAssertEqual(decided.map(\.kind), [.cross, .cross, .half, .check, .check, .check])

        // Nicht gewertet: kein Chip.
        analysis.tasks[e].exclude()
        XCTAssertFalse(childChipOrder(analysis.tasks).contains { $0.index == e })
    }

    // MARK: D24: dasselbe Zeichen je Urteil auf dem Foto, in der Liste und in den Chips

    @MainActor
    func testOneMarkPerVerdictEverywhere() throws {
        XCTAssertEqual(PhotoMark.Kind.of(verdict: .correct, open: false), .check)
        XCTAssertEqual(PhotoMark.Kind.of(verdict: .partly, open: false), .half)
        XCTAssertEqual(PhotoMark.Kind.of(verdict: .wrong, open: false), .cross)
        XCTAssertEqual(PhotoMark.Kind.of(verdict: .unanswered, open: false), .cross)
        XCTAssertEqual(PhotoMark.Kind.of(verdict: .correct, open: true), .question)
        let analysis = try rechnen()
        for mark in PhotoMark.from(analysis.tasks, pageCount: 1) {
            let task = analysis.tasks[mark.task]
            XCTAssertEqual(mark.kind, PhotoMark.Kind.of(verdict: task.verdict, open: task.needsCheck), "Aufgabe \(task.number)")
        }
    }

    // MARK: D17: Fächer-Kapseln in fester Reihenfolge

    @MainActor
    func testSubjectCapsulesKeepTheFixedOrder() {
        XCTAssertEqual(SubjectCapsules.order([Subject.science, .math, .german, .math]), [.math, .german, .science])
        XCTAssertEqual(SubjectCapsules.order([Subject.other, .english]), [.english, .other])
        XCTAssertEqual(SubjectCapsules.order(Subject.allCases.reversed()), Subject.allCases)
        XCTAssertTrue(SubjectCapsules.order([Subject]()).isEmpty)
    }

    // MARK: D22: Wortverbinder nach dem Schrägstrich

    @MainActor
    func testSlashTopicsStayTogether() throws {
        XCTAssertEqual("Plus/Minus".keepingSlashTogether, "Plus/\u{2060}Minus")
        XCTAssertEqual("Einmaleins".keepingSlashTogether, "Einmaleins")
        let topic = try rechnen().topic.keepingSlashTogether
        XCTAssertTrue(topic.contains("/\u{2060}"))
        XCTAssertEqual(topic.replacingOccurrences(of: "\u{2060}", with: ""), try rechnen().topic, "sichtbarer Text unverändert")
    }

    // MARK: D13: drei Entscheidungen nur nebeneinander, wenn jede ganz hineinpasst

    @MainActor
    func testDecisionRowNeedsTheNaturalWidthOfTheWidestChip() {
        // „Richtig“, „Falsch“, „Ohne Wertung“: der breiteste bestimmt die Breite aller drei.
        let widths: [CGFloat] = [80, 70, 120]
        XCTAssertFalse(DecisionRowLayout.fitsInRow(naturalWidths: widths, spacing: 8, width: 300), "3 × 120 + 16 > 300: untereinander")
        XCTAssertTrue(DecisionRowLayout.fitsInRow(naturalWidths: widths, spacing: 8, width: 376))
        XCTAssertTrue(DecisionRowLayout.fitsInRow(naturalWidths: [], spacing: 8, width: 0))
    }

    // MARK: D13: Datumsmarken am Rand nach innen

    @MainActor
    func testOuterDateLabelsHangInwards() {
        XCTAssertEqual(ProgressScreen.dateLabelAnchor(index: 0, count: 3), .topLeading)
        XCTAssertEqual(ProgressScreen.dateLabelAnchor(index: 1, count: 3), .top)
        XCTAssertEqual(ProgressScreen.dateLabelAnchor(index: 2, count: 3), .topTrailing)
        XCTAssertEqual(ProgressScreen.dateLabelAnchor(index: 0, count: 1), .top)
    }

    // MARK: D16: große Zählung im Kopf nur, solange sie nicht doppelt ist

    @MainActor
    func testHeaderScoreIsNotRepeatedForSettledAdultResults() {
        XCTAssertFalse(CorrectionResultView.headerScoreVisible(audience: .adult, openCount: 0, gradeHold: nil),
                       "Note und Punkte stehen in der Karte darunter")
        XCTAssertTrue(CorrectionResultView.headerScoreVisible(audience: .adult, openCount: 1, gradeHold: .needsCheck(1)))
        XCTAssertTrue(CorrectionResultView.headerScoreVisible(audience: .adult, openCount: 0, gradeHold: .estimatedPoints))
        XCTAssertTrue(CorrectionResultView.headerScoreVisible(audience: .child, openCount: 0, gradeHold: nil),
                      "fürs Kind gibt es keine Note, also bleibt der Stand")
    }

    // MARK: D29: Vorschau füllt die Breite, nie vergrößert

    @MainActor
    func testSheetPreviewFillsTheWidth() {
        let scale = SheetPreview<EmptyView>.scale(forWidth: 393)
        XCTAssertEqual(scale * CorrectionSheet.pageWidth, 393 - 32, accuracy: 0.5)
        XCTAssertEqual(SheetPreview<EmptyView>.scale(forWidth: 2000), 1)
        XCTAssertEqual(SheetPreview<EmptyView>.scale(forWidth: 0), 1)
        XCTAssertEqual(CorrectionSheet.pageHeight / CorrectionSheet.pageWidth, 1.414, accuracy: 0.01, "A4")
    }

    // MARK: D20: Trend der letzten Arbeit gegenüber der vorigen im selben Fach

    @MainActor
    func testLastWorkTrendComparesWithThePreviousWorkOfTheSameSubject() throws {
        let container = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        var base = try rechnen()
        for index in base.tasksToCheck { base.tasks[index].decide(correct: true) }
        func work(_ subject: Subject, daysAgo: Int, percent: Double) -> Correction {
            var analysis = base
            analysis.subject = subject.rawValue
            let correction = Correction(analysis: analysis, photo: nil, learner: .hare)
            correction.createdAt = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            correction.pointsMax = 20
            correction.pointsAwarded = 20 * percent
            context.insert(correction)
            return correction
        }
        let latest = work(.math, daysAgo: 0, percent: 0.8)
        _ = work(.german, daysAgo: 2, percent: 0.3)
        _ = work(.math, daysAgo: 5, percent: 0.6)
        _ = work(.math, daysAgo: 9, percent: 0.1)
        let all = try context.fetch(FetchDescriptor<Correction>())
        let trend = try XCTUnwrap(HomeView.trend(of: latest, in: all))
        XCTAssertEqual(trend, 20, accuracy: 0.001, "80 % gegen die vorige Mathe-Arbeit mit 60 %")
        let first = try XCTUnwrap(all.first { $0.subject == .math && $0.percent < 20 })
        XCTAssertNil(HomeView.trend(of: first, in: all), "ohne vorige Arbeit kein Trend")
    }
}
