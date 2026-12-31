import XCTest
import PhotoCore
@testable import Wortlaut

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Beispiele auf der Bezahlseite.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Der Ausschnitt auf der Bezahlseite zeigt genau die Stelle, aus der die Aufgabe entsteht, auch wenn der Text sie nicht nennt.
    @MainActor
    func testTaskThreadStartsInsideTheExcerpt() {
        let sample = DemoData.appointment()
        XCTAssertFalse(sample.isEmpty)
        let band = Band.make(segments: sample, duration: DemoData.appointmentLength)
        let task = SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text
        XCTAssertNotNil(task)
        for wanted in [task, nil] {
            let place = PlusView.spot(of: wanted, in: sample, band: band)
            XCTAssertLessThan(place.band.duration, band.duration, "nur ein Ausschnitt, damit die Stücke groß sind")
            XCTAssertGreaterThan(place.ring, 0)
            XCTAssertLessThan(place.ring, place.band.duration)
            XCTAssertNotNil(place.band.voice(at: place.ring))
        }
    }

    /// Ohne Zusammenfassung stehen wirklich vier Gespräche da, jedes mit denselben zwei Reihen.
    func testWeekShowsFourConversations() {
        let week = DemoData.week()
        XCTAssertEqual(week.count, 4, "wie im Text darüber")
        XCTAssertGreaterThan(week.count, Allowance.freePerWeek, "mehr als ohne Abo")
        for talk in week {
            XCTAssertFalse(talk.band.spans.isEmpty, talk.title)
            XCTAssertEqual(BandRows(talk.band, lane: 10).voices, [.first, .me], talk.title)
        }
    }
}
