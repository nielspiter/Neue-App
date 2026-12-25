import PhotoCore
import XCTest
@testable import Lichtung

/// Durchgang 25.12.2026: Beispieldaten ohne Widerspruch, Serien nach Größe, Einzahl, Tage auf der Bezahlseite.
final class FuenfterDurchgangTests: XCTestCase {
    private func bytes(_ series: PhotoSeries) -> Int64 { series.deletable().map(\.item.bytes).reduce(0, +) }

    /// Größte Serie zuerst, und die eigene Wahl ändert daran nur etwas über die Größe.
    func testSeriesAreSortedBySize() {
        let demo = DemoLibrary.report()
        var small = LibraryReport()
        small.series = Array(demo.series.suffix(6).reversed())
        let sorted = small.applying(Choices()).series
        XCTAssertEqual(sorted.count, 6)
        for (a, b) in zip(sorted, sorted.dropFirst()) { XCTAssertGreaterThanOrEqual(bytes(a), bytes(b)) }
    }

    /// Die Anzahl auf der Bezahlseite zählt jedes Bild einmal und passt zur großen Zahl.
    func testProposedCountMatchesTheBigNumber() {
        let r = DemoLibrary.report()
        let ids = Set(LibraryReport.counted.flatMap { r.candidates($0).map(\.id) })
        XCTAssertEqual(r.proposedCount, ids.count)
        XCTAssertEqual(LibraryReport().proposedCount, 0)
    }

    /// Nach dem Löschen steht „Kann noch weg“ um genau das Gelöschte tiefer.
    func testDemoDeletionLowersTheRest() {
        let before = DemoLibrary.report()
        let gone = DemoLibrary.deleted(before)
        XCTAssertFalse(gone.isEmpty)
        var after = before
        after.remove(Set(gone.map(\.id)))
        XCTAssertEqual(after.proposedBytes, before.proposedBytes - gone.map(\.bytes).reduce(0, +))
    }

    /// Ein Beispielbild zeigt den Mangel, den die App nennt, und kein anderes zeigt einen.
    func testDemoPicturesShowTheirReason() {
        for s in DemoLibrary.report().series {
            for (i, member) in s.members.enumerated() {
                let reason = s.rejectReason(i)
                let visible = [ShotReason.blurry, .tooDark, .tooBright]
                let expected: ShotReason? = i != s.keepIndex && visible.contains(reason) ? reason : nil
                XCTAssertEqual(member.item.demo?.flaw, expected, member.id)
            }
        }
    }

    func testPastMonthsOldestFirst() {
        var ledger = Ledger()
        ledger.record(bytes: 300, count: 1, area: nil, now: DemoLibrary.date(2026, 11, 2))
        ledger.record(bytes: 200, count: 1, area: nil, now: DemoLibrary.date(2026, 9, 20))
        ledger.record(bytes: 100, count: 1, area: nil, now: DemoLibrary.date(2026, 12, 5))
        XCTAssertEqual(ledger.past(6).map(\.freed), [200, 300, 100])
        XCTAssertEqual(ledger.past(2).map(\.freed), [300, 100])
        XCTAssertTrue(Ledger().past(6).isEmpty)
    }

    /// Bei genau einem Bild steht die Einzahl da, in jeder Sprache.
    func testSingularInEveryLanguage() {
        let saved = UserDefaults.standard.string(forKey: LichtLanguage.key)
        defer { UserDefaults.standard.set(saved, forKey: LichtLanguage.key) }
        for code in LichtLanguage.codes {
            UserDefaults.standard.set(code, forKey: LichtLanguage.key)
            for key in ["balance.deleted", "videos.count", "old.detail", "detail.series", "series.count", "dups.count", "gone.photos", "gone.mixed", "pass.go", "pass.stay"] {
                let one = TCount(key, 1), two = TCount(key, 2)
                XCTAssertTrue(one.contains("1"), "\(code) \(key)")
                XCTAssertTrue(two.contains("2"), "\(code) \(key)")
                XCTAssertFalse(one.contains(".one"), "\(code) \(key)")
            }
        }
        UserDefaults.standard.set("de", forKey: LichtLanguage.key)
        XCTAssertEqual(TCount("balance.deleted", 1), "1 Bild oder Video")
        XCTAssertEqual(TCount("balance.deleted", 2), "2 Bilder und Videos")
    }

    /// Tag der Abbuchung und der Erinnerung auf der Bezahlseite: sieben Tage gratis, Erinnerung davor.
    func testPaywallDates() {
        let offer = PaywallOffer(id: "jahr", isYearly: true, price: "19,99 €", perMonth: nil, zero: "0,00 €", trialDays: 7)
        let start = DemoLibrary.date(2026, 12, 25)
        XCTAssertEqual(offer.chargeDay(from: start), DemoLibrary.date(2027, 1, 1))
        let reminder = offer.reminderDay(from: start)
        XCTAssertGreaterThan(reminder, start)
        XCTAssertLessThan(reminder, offer.chargeDay(from: start))
    }
}
