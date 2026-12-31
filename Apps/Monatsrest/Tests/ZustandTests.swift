import CoreGraphics
import Foundation
import XCTest
import PhotoCore
@testable import Monatsrest

/// Neue Gestaltung (`LookVariant.bold`): Monat ohne Einkommen und Kontoauszug, der sich nicht lesen ließ.
@MainActor
final class ZustandTests: XCTestCase {
    /// Genau eine Stufe je Tag, von Rand zu Rand, immer abwärts und im Bild.
    func testPlanHasOneStairPerDay() {
        for size in [CGSize(width: 420, height: 176), CGSize(width: 375, height: 104)] {
            for days in 1...31 {
                let stairs = MonthStart.stairs(days, in: size)
                XCTAssertEqual(stairs.count, days)
                XCTAssertEqual(stairs.first?.minX ?? 0, StairGeometry.margin, accuracy: 0.01)
                XCTAssertEqual(stairs.last?.maxX ?? 0, size.width - StairGeometry.margin, accuracy: 0.01)
                for (left, right) in zip(stairs, stairs.dropFirst()) {
                    XCTAssertLessThan(left.minY, right.minY)
                    XCTAssertEqual(left.maxX, right.minX, accuracy: 0.01)
                }
                XCTAssertTrue(stairs.allSatisfy { $0.minY >= 0 && $0.height > 0 && $0.maxY <= size.height })
            }
        }
        XCTAssertEqual(MonthStart.stairs(0, in: CGSize(width: 375, height: 104)).count, 1)
    }

    func testQuestionNamesTheDays() {
        XCTAssertTrue(MonthStart.question(8).contains("8"))
        XCTAssertEqual(MonthStart.question(1), T("start.question.today"))
    }

    func testUnreadFileSaysWhatHelps() {
        let pdf = UnreadStatement(name: "Auszug.PDF", error: StatementReader.Failure.pdf)
        XCTAssertTrue(pdf.needsOtherKind)
        XCTAssertEqual(pdf.kind, "PDF")
        XCTAssertEqual(pdf.goodKind, "CSV")
        XCTAssertEqual(pdf.title, T("unread.pdf"))
        let csv = UnreadStatement(name: "umsatz.csv", error: StatementReader.Failure.noTable)
        XCTAssertTrue(csv.needsOtherKind)
        XCTAssertNotEqual(csv.kind, csv.goodKind)
        for failure in [StatementReader.Failure.zip, .cut, .tooLarge] {
            let file = UnreadStatement(name: "a.zip", error: failure)
            XCTAssertFalse(file.needsOtherKind)
            XCTAssertTrue(file.text.contains(StatementDraft.text(for: failure)), "die genaue Hilfe bleibt")
            XCTAssertTrue(file.text.contains(T("unread.nothing")))
        }
        let closed = UnreadStatement(name: "", error: CocoaError(.fileReadUnknown))
        XCTAssertFalse(closed.needsOtherKind)
        XCTAssertTrue(closed.text.contains(T("statement.error.open")))
        XCTAssertEqual(closed.kind, "")
    }
}
