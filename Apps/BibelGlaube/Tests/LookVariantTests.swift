import XCTest
import PhotoCore
@testable import BibelGlaube

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter dem großen Buch.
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

    /// „Ich“: 66 Blätter, für jedes Bibelbuch eins. Ungelesen weiß, begonnen sichtbar golden, ganz gelesen ganz golden.
    @MainActor
    func testFanBookShowsOneLeafPerBook() throws {
        XCTAssertEqual(FanBook.start(0), 256)
        XCTAssertEqual(FanBook.start(1), 0)
        XCTAssertEqual(FanBook.start(0.01), FanBook.start(FanBook.least), "ein Kapitel ist schon zu sehen")
        XCTAssertGreaterThan(FanBook.start(0.3), FanBook.start(0.6))
        XCTAssertGreaterThan(FanBook.start(0.999), 0)
        let read: Set<ChapterRef> = [ChapterRef(book: "PSA", chapter: 1), ChapterRef(book: "JUD", chapter: 1)]
        let starts = FanBook.starts(read: read)
        XCTAssertEqual(starts.count, Bible.books.count)
        XCTAssertEqual(starts.filter { $0 < 256 }.count, Shelf.started(read: read))
        XCTAssertEqual(starts[try XCTUnwrap(Bible.order["JUD"])], 0)

        let map = try XCTUnwrap(FanBook.map())
        var gold = [Int](repeating: 0, count: 256)
        for i in 0..<map.leaf.count where Int(map.place[i]) >= FanBook.start(0.01) { gold[Int(map.leaf[i])] += 1 }
        XCTAssertEqual(map.leaf.max(), UInt8(Bible.books.count))
        for leaf in 1...Bible.books.count { XCTAssertGreaterThan(gold[leaf], 500, "\(leaf)") }

        let image = try XCTUnwrap(FanBook.image(starts, night: false))
        XCTAssertEqual(image.size.width, FanBook.size.width, accuracy: 0.5)
        XCTAssertNotNil(FanBook.known(starts, night: false))
        for language in AppLang.codes { XCTAssertNotNil(BookImage.file("faecher-text-\(language)"), language) }
        for screen in [CGSize(width: 320, height: 568), CGSize(width: 375, height: 667), CGSize(width: 440, height: 956)] {
            XCTAssertLessThanOrEqual(ProfileView.fanWidth(screen: screen), screen.width)
        }
    }

    /// Auf jedem Bildschirm und bei jeder Kapitelzahl ist das Buch ganz zu sehen und die Zahlen stehen unter dem Vers.
    func testWholeBookFitsBetweenVerseAndPlan() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            for height in [220, 260, 350, 480] as [CGFloat] {
                let frame = BoldBook.frame(room: CGSize(width: width, height: height))
                XCTAssertEqual(frame.width / frame.height, BookTips.size.width / BookTips.size.height, accuracy: 0.001)
                XCTAssertLessThanOrEqual(frame.minY + frame.height * BoldBook.bottom, height + 0.01)
                XCTAssertGreaterThanOrEqual(frame.minX + frame.width * BoldBook.left, BoldBook.margin - 0.01)
                XCTAssertLessThanOrEqual(frame.minX + frame.width * BoldBook.right, width - BoldBook.margin + 0.01)
                for total in 1...BookTips.all.count {
                    for slot in 0..<total {
                        let y = frame.minY + BookTips.label(slot, of: total, isNow: true).y / BookTips.size.height * frame.height
                        // Halbe Höhe der größten Ziffern (24 pt).
                        XCTAssertGreaterThanOrEqual(y, 9, "\(width) x \(height)")
                    }
                }
            }
        }
    }

    /// Noch ohne Plan: drei verschiedene Pläne, der kürzeste zuerst, die Empfehlung ist dabei, begonnene nicht.
    func testPlansAsPages() {
        XCTAssertEqual(BoldBook.plans(known: []).map(\.id), ["anfang5", "trost7", "psalmen30"])
        let later = BoldBook.plans(known: ["anfang5", "trost7"])
        XCTAssertEqual(later.count, 3)
        XCTAssertTrue(later.contains { $0.id == "markus16" })
        XCTAssertFalse(later.contains { $0.id == "trost7" })
        XCTAssertEqual(later.map(\.length), later.map(\.length).sorted())
        XCTAssertTrue(BoldBook.plans(known: Set(PlanCatalog.all.map(\.id))).isEmpty)
    }

    /// „30 Tage“ und die übrigen stehen innerhalb des Seitenrands (24 Punkte), gleich weit von der Ecke ihres Blatts, und berühren sich nicht.
    func testPlanLabelsSitEvenlyInsideTheMargin() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            let frame = BoldBook.frame(room: CGSize(width: width, height: 420))
            let scale = frame.width / BookTips.size.width
            var last: CGFloat = 0
            for slot in 0..<3 {
                let spot = BookTips.planLabel(slot, of: 3, scale: scale)
                let left = frame.minX + spot.x - BookTips.planBox.width / 2
                let corner = frame.minX + BookTips.all[2][slot].back.x * scale
                XCTAssertEqual(corner - left, BookTips.planShift, accuracy: 0.01)
                XCTAssertGreaterThanOrEqual(left, 24, "\(width)")
                // „30 Tage“ mit 17 Punkt ist rund 62 breit.
                XCTAssertLessThanOrEqual(left + 66, width - 24, "\(width)")
                XCTAssertGreaterThan(left - last, slot == 0 ? 0 : 60, "\(width)")
                last = left
            }
        }
    }

    func testWordSaysWhatTheNumbersAre() {
        XCTAssertEqual(BoldBook.word([ChapterRef(book: "PSA", chapter: 21)]), Bible.book("PSA")?.placeName)
        XCTAssertEqual(BoldBook.word([ChapterRef(book: "JHN", chapter: 3), ChapterRef(book: "JHN", chapter: 4)]), T("today.chapter"))
        XCTAssertNil(BoldBook.word([ChapterRef(book: "PSA", chapter: 1), ChapterRef(book: "JHN", chapter: 1)]))
        XCTAssertNil(BoldBook.word([]))
    }

    func testLongVersesAreSmaller() {
        XCTAssertGreaterThan(BoldBook.verse(count: 60, isLow: false), BoldBook.verse(count: 150, isLow: false))
        XCTAssertGreaterThan(BoldBook.verse(count: 150, isLow: false), BoldBook.verse(count: 250, isLow: false))
        XCTAssertLessThan(BoldBook.verse(count: 60, isLow: true), BoldBook.verse(count: 60, isLow: false))
    }

    /// Die Zeitleiste verspricht die Erinnerung nur, wenn sie kommen kann, und rechnet mit der Probezeit des Produkts.
    func testTrialTimeline() {
        let now = Date(timeIntervalSince1970: 1_798_372_800) // 27. Dezember 2026
        XCTAssertEqual(PlusText.steps(trialDays: 7, reminds: true, now: now).count, 3)
        XCTAssertEqual(PlusText.steps(trialDays: 7, reminds: false, now: now).count, 2)
        XCTAssertEqual(PlusText.steps(trialDays: 2, reminds: true, now: now).count, 2)
        XCTAssertTrue(PlusText.steps(trialDays: 0, reminds: true, now: now).isEmpty)
        let last = PlusText.steps(trialDays: 7, reminds: true, now: now).last?.spoken ?? ""
        XCTAssertTrue(last.contains(PlusText.day(PlusText.chargeDay(trialDays: 7, now: now))))
    }

    func testDaysToCome() {
        XCTAssertEqual(PlanStand.toCome(length: 30, done: 4), 25)
        XCTAssertEqual(PlanStand.toCome(length: 30, done: 29), 0)
        XCTAssertEqual(PlanStand.toCome(length: 0, done: 0), 0)
    }
}
