import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Haarbild

final class SpitzeTests: XCTestCase {
    /// Region Saudi-Arabien: Daten bleiben gregorianisch.
    func testDatesStayGregorianOnIslamicDevices() {
        let date = Date(timeIntervalSince1970: 1_800_000_000) // 15. Januar 2027
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.locale = Locale(identifier: "en_SA")
        let style = AppLang.dates(.dateTime.year(), locale: Locale(identifier: "en_SA@calendar=islamic-umalqura"),
                                  calendar: TextLanguage.calendar(device: islamic))
        XCTAssertTrue(date.formatted(style).contains("2027"))
    }

    @MainActor
    func testDeletedOrStoppedTreatmentComesBack() throws {
        let container = try ModelContainer(for: Treatment.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let item = Treatment(name: "Shampoo", start: start)
        context.insert(item)
        try context.save()

        let stopped = TreatmentUndo.stop(item, now: start.addingTimeInterval(86_400))
        XCTAssertFalse(item.isActive)
        stopped.revert(in: context)
        XCTAssertTrue(item.isActive)

        let deleted = TreatmentUndo.delete(item, in: context)
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<Treatment>()).count, 0)
        deleted.revert(in: context)
        let back = try context.fetch(FetchDescriptor<Treatment>())
        XCTAssertEqual(back.map(\.name), ["Shampoo"])
        XCTAssertEqual(back.first?.start, start)
        XCTAssertNil(back.first?.end)
    }

    func testRoutineUndoOnlyWhileNothingElseChanged() {
        let a = CareItem(id: "a", title: "A", detail: "", timesPerWeek: 7)
        let b = CareItem(id: "b", title: "B", detail: "", timesPerWeek: 2, fromCheck: true)
        let undo = RoutineUndo(before: [a, b], after: [a])
        XCTAssertEqual(undo.restored([a]), [a, b])
        XCTAssertNil(undo.restored([a, a]))
    }

    func testSeamPlaysAtMostOneSecondAndEndsInTheMiddle() {
        XCTAssertLessThanOrEqual(SeamPlay.steps.reduce(0) { $0 + $1.seconds }, 1.001)
        XCTAssertEqual(SeamPlay.steps.last?.to, 0.5)
    }

    func testPlaceholderIsReadable() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let text = luminance(UIColor(Ink.placeholder).resolvedColor(with: traits))
            let page = luminance(UIColor(Ink.page).resolvedColor(with: traits))
            XCTAssertGreaterThanOrEqual((max(text, page) + 0.05) / (min(text, page) + 0.05), 4.5)
        }
    }

    private func luminance(_ color: UIColor) -> Double {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        func linear(_ value: CGFloat) -> Double {
            let v = Double(value)
            return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }
}
