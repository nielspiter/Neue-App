import XCTest
@testable import Lichtung

final class ByteFormatTests: XCTestCase {
    private let de = Locale(identifier: "de_DE")
    private let en = Locale(identifier: "en_US")

    func testGigabytesTwoDecimals() {
        XCTAssertEqual(ByteFormat.parts(2_400_000_000, locale: de).number, "2,40")
        XCTAssertEqual(ByteFormat.parts(2_400_000_000, locale: de).unit, "GB")
        XCTAssertEqual(ByteFormat.string(2_440_000_000, locale: en), "2.44\u{00A0}GB")
    }

    func testMegabytes() {
        XCTAssertEqual(ByteFormat.string(310_000_000, locale: de), "310\u{00A0}MB")
        XCTAssertEqual(ByteFormat.string(8_500_000, locale: de), "8,5\u{00A0}MB")
        XCTAssertEqual(ByteFormat.string(900_000, locale: de), "0,9\u{00A0}MB")
    }

    func testTinyAndZero() {
        XCTAssertEqual(ByteFormat.string(12_000, locale: de), "0,1\u{00A0}MB")
        XCTAssertEqual(ByteFormat.string(0, locale: de), "0,0\u{00A0}MB")
        XCTAssertEqual(ByteFormat.string(-5, locale: de), "0,0\u{00A0}MB")
    }

    /// Nachprüfung 22.12.2026, Gestaltung 6: Französisch rechnet in Mo und Go.
    func testFrenchUnits() {
        let fr = Locale(identifier: "fr_FR")
        XCTAssertEqual(ByteFormat.string(6_100_000_000, locale: fr), "6,10\u{00A0}Go")
        XCTAssertEqual(ByteFormat.string(310_000_000, locale: fr), "310\u{00A0}Mo")
        XCTAssertEqual(ByteFormat.zero(locale: fr), "0\u{00A0}Mo")
        XCTAssertEqual(ByteFormat.zero(locale: de), "0\u{00A0}MB")
        for other in ["de", "en", "es", "it", "pt", "nl", "pl"] {
            XCTAssertTrue(ByteFormat.string(6_100_000_000, locale: Locale(identifier: other)).hasSuffix("GB"), other)
        }
    }

    func testLargeGigabytesWithoutDecimals() {
        XCTAssertEqual(ByteFormat.parts(118_000_000_000, locale: de).number, "118")
    }

    func testDuration() {
        XCTAssertEqual(ByteFormat.duration(252), "4:12")
        XCTAssertEqual(ByteFormat.duration(3725), "1:02:05")
    }
}

final class FreeAllowanceTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Vienna")!; return c }()
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d, hour: 12))! }

    func testCountsUpToLimit() {
        let now = day(2026, 12, 14)
        var a = FreeAllowance(month: FreeAllowance.monthKey(now, calendar: cal), used: 0)
        XCTAssertTrue(a.allows(150, premium: false, now: now, calendar: cal))
        XCTAssertFalse(a.allows(151, premium: false, now: now, calendar: cal))
        a = a.recording(100, premium: false, now: now, calendar: cal)
        XCTAssertEqual(a.remaining(now: now, calendar: cal), 50)
        XCTAssertFalse(a.allows(51, premium: false, now: now, calendar: cal))
        XCTAssertTrue(a.allows(51, premium: true, now: now, calendar: cal))
    }

    func testPremiumDoesNotCount() {
        let now = day(2026, 12, 14)
        let a = FreeAllowance(month: "2026-12", used: 10).recording(500, premium: true, now: now, calendar: cal)
        XCTAssertEqual(a.used, 10)
    }

    func testNewMonthResets() {
        let a = FreeAllowance(month: "2026-12", used: 150)
        XCTAssertEqual(a.remaining(now: day(2026, 12, 31), calendar: cal), 0)
        XCTAssertEqual(a.remaining(now: day(2027, 1, 1), calendar: cal), 150)
        XCTAssertEqual(a.recording(3, premium: false, now: day(2027, 1, 2), calendar: cal), FreeAllowance(month: "2027-01", used: 3))
    }

    func testNextReset() {
        let reset = FreeAllowance.nextReset(after: day(2026, 12, 14), calendar: cal)
        XCTAssertEqual(cal.component(.year, from: reset), 2027)
        XCTAssertEqual(cal.component(.month, from: reset), 1)
        XCTAssertEqual(cal.component(.day, from: reset), 1)
    }

    func testNeverAboveLimit() {
        let a = FreeAllowance(month: "2026-12", used: 149).recording(5, premium: false, now: day(2026, 12, 20), calendar: cal)
        XCTAssertEqual(a.used, 150)
    }
}

final class SeriesGroupingTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func c(_ id: String, _ seconds: Double, _ w: Int = 4032, _ h: Int = 3024) -> SeriesCandidate {
        SeriesCandidate(id: id, date: start.addingTimeInterval(seconds), pixelWidth: w, pixelHeight: h)
    }

    /// Abstand aus der Kennung: gleiche Anfangsbuchstaben = ähnlich.
    private func dist(_ a: SeriesCandidate, _ b: SeriesCandidate) -> Float? {
        a.id.first == b.id.first ? 0.2 : 0.9
    }

    func testGroupsCloseSimilarShots() {
        let items = [c("a1", 0), c("a2", 2), c("a3", 5), c("b1", 300), c("b2", 303), c("x", 1000)]
        let groups = SeriesGrouping.group(items, distance: dist)
        XCTAssertEqual(groups.map { $0.map(\.id) }, [["a1", "a2", "a3"], ["b1", "b2"]])
    }

    func testTimeGapSplits() {
        let items = [c("a1", 0), c("a2", 11)]
        XCTAssertTrue(SeriesGrouping.group(items, distance: dist).isEmpty)
    }

    func testDissimilarSplits() {
        let items = [c("a1", 0), c("b1", 2), c("a2", 4)]
        XCTAssertTrue(SeriesGrouping.group(items, distance: dist).isEmpty)
    }

    func testUnknownDistanceSplits() {
        let items = [c("a1", 0), c("a2", 1)]
        XCTAssertTrue(SeriesGrouping.group(items, distance: { _, _ in nil }).isEmpty)
    }

    func testNeighborsOnlyNearShots() {
        let items = [c("a", 0), c("b", 4), c("c", 100), c("d", 500), c("e", 509)]
        XCTAssertEqual(Set(SeriesGrouping.neighbors(items).map(\.id)), ["a", "b", "d", "e"])
    }

    func testBestPrefersOpenEyesOverSharpness() {
        let metrics = [
            ShotMetrics(sharpness: 900, faceQuality: 0.6, eyesOpen: 1, faces: 2, brightness: 0.5),
            ShotMetrics(sharpness: 700, faceQuality: 0.6, eyesOpen: 2, faces: 2, brightness: 0.5),
        ]
        let best = SeriesGrouping.best(metrics)
        XCTAssertEqual(best.index, 1)
        XCTAssertEqual(best.reasons, [.eyesOpen])
        XCTAssertEqual(SeriesGrouping.rejectReason(metrics[0], best: metrics[1]), .eyesClosed)
    }

    func testBestSharpestWithoutFaces() {
        let metrics = [
            ShotMetrics(sharpness: 200, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5),
            ShotMetrics(sharpness: 800, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5),
            ShotMetrics(sharpness: 760, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5),
        ]
        let best = SeriesGrouping.best(metrics)
        XCTAssertEqual(best.index, 1)
        XCTAssertEqual(best.reasons, [.sharpest])
        XCTAssertEqual(SeriesGrouping.rejectReason(metrics[0], best: metrics[1]), .blurry)
        XCTAssertEqual(SeriesGrouping.rejectReason(metrics[2], best: metrics[1]), .nearDuplicate)
    }

    /// Das Vorschaubild ist nur die Vorauswahl. Kopien sind es erst bei gleichem Dateiinhalt (Fehler 5).
    func testCopiesNeedSameContent() {
        let items = [c("alt", 0), c("neu", 9999), c("fast", 50), c("klein", 5, 1000, 1000), c("wolke", 7)]
        let thumbs: [String: UInt64] = ["alt": 0b1111, "neu": 0b1111, "fast": 0b1110, "klein": 0b1111]
        XCTAssertEqual(SeriesGrouping.possibleCopies(items) { thumbs[$0] }, ["alt", "neu", "fast", "wolke"])
        // „fast“ sieht gleich aus und ist gleich groß, hat aber anderen Inhalt; „wolke“ liegt nur in iCloud.
        let sums = ["alt": "A", "neu": "A", "fast": "B"]
        XCTAssertEqual(SeriesGrouping.copies(items) { sums[$0] }, [["alt", "neu"]])
    }

    /// Ein Schwenk: Jedes Bild ähnelt dem vorigen, das letzte aber nicht mehr dem ersten (Fehler 6).
    func testChainOfSimilarShotsIsNotOneSeries() {
        let items = (0..<6).map { c("\($0)", Double($0)) }
        let step: (SeriesCandidate, SeriesCandidate) -> Float? = { a, b in Float(abs((Int(a.id) ?? 0) - (Int(b.id) ?? 0))) * 0.25 }
        let groups = SeriesGrouping.group(items, distance: step)
        XCTAssertEqual(groups.map { $0.map(\.id) }, [["0", "1", "2"], ["3", "4", "5"]])
        for group in groups {
            for a in group { for b in group { XCTAssertLessThanOrEqual(step(a, b) ?? 1, SeriesGrouping.similarDistance) } }
        }
    }

    func testLaplacianFlatVsEdges() {
        let w = 8, h = 8
        let flat = [UInt8](repeating: 128, count: w * h)
        var stripes = [UInt8](repeating: 0, count: w * h)
        for y in 0..<h { for x in 0..<w where x % 2 == 0 { stripes[y * w + x] = 255 } }
        XCTAssertEqual(SeriesGrouping.laplacianVariance(flat, width: w, height: h), 0, accuracy: 0.0001)
        XCTAssertGreaterThan(SeriesGrouping.laplacianVariance(stripes, width: w, height: h), 1000)
    }
}

final class FirstOfferTests: XCTestCase {
    func testOfferComesOnceAfterFirstFinding() throws {
        let name = "FirstOfferTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertFalse(FirstOffer.isDue(hasAccess: false, proposed: 0, isScanning: false, isBusy: false, defaults: defaults), "nichts gefunden")
        XCTAssertFalse(FirstOffer.isDue(hasAccess: false, proposed: 5, isScanning: true, isBusy: false, defaults: defaults), "sucht noch")
        XCTAssertFalse(FirstOffer.isDue(hasAccess: true, proposed: 5, isScanning: false, isBusy: false, defaults: defaults), "hat ein Abo")
        XCTAssertFalse(FirstOffer.isDue(hasAccess: false, proposed: 5, isScanning: false, isBusy: true, defaults: defaults), "anderes offen")
        XCTAssertTrue(FirstOffer.isDue(hasAccess: false, proposed: 5, isScanning: false, isBusy: false, defaults: defaults))
        FirstOffer.markShown(defaults)
        XCTAssertFalse(FirstOffer.isDue(hasAccess: false, proposed: 5, isScanning: false, isBusy: false, defaults: defaults), "nur einmal")
    }
}

final class ReportTests: XCTestCase {
    func testDemoTotalIsAbout24GB() {
        let report = DemoLibrary.report()
        let gb = Double(report.proposedBytes) / 1_000_000_000
        XCTAssertEqual(gb, 2.4, accuracy: 0.05)
        XCTAssertEqual(report.expired.count, 14)
        // Kommt aus der echten Erkennung: Nur Bordkarten und Sitzplatz-Tickets sind sicher.
        XCTAssertEqual(report.expired.filter(\.isSure).count, 5)
        XCTAssertTrue(report.expired.filter(\.isSure).allSatisfy { $0.kind == .boardingPass || $0.kind == .ticket })
        XCTAssertEqual(report.series.count, 41)
        XCTAssertEqual(report.monthItems.count, 112)
    }

    func testProposedBytesCountsEachPhotoOnce() {
        var report = LibraryReport()
        let item = LibItem(id: "a", bytes: 5_000_000, date: nil, isVideo: false, duration: 0, pixelWidth: 1170, pixelHeight: 2532)
        report.oldScreenshots = [item]
        report.duplicates = [DuplicateGroup(items: [LibItem(id: "b", bytes: 5_000_000, date: nil, isVideo: false, duration: 0,
                                                            pixelWidth: 1170, pixelHeight: 2532), item])]
        XCTAssertEqual(report.proposedBytes, 5_000_000)
    }

    @MainActor
    /// „Gelöscht“: Was weg ist und was bleibt, ergibt je Bereich dieselbe Fläche wie vorher.
    func testDeletionAreasAddUp() {
        let report = DemoLibrary.report()
        let items = Array(report.expired.prefix(2).map(\.item)) + report.series[0].deletable().map(\.item)
        var after = report
        after.remove(Set(items.map(\.id)))
        let areas = LibraryStore.areas(for: items, before: report, after: after)
        XCTAssertEqual(areas.count, 4)
        XCTAssertEqual(areas.reduce(0) { $0 + $1.freed }, items.reduce(0) { $0 + $1.bytes })
        XCTAssertEqual(areas.filter { $0.freed > 0 }.compactMap(\.kind).count, 2)
        XCTAssertEqual(areas.map(\.total), areas.map(\.total).sorted(by: >))
        for area in areas { XCTAssertEqual(area.total, area.kind.map { report.bytes($0) }) }
    }

    func testRemoveUpdatesSeriesAndPassOrder() {
        var report = DemoLibrary.report()
        let first = report.series[0]
        let away = Set(first.deletable().map(\.id))
        report.remove(away)
        XCTAssertNil(report.series.first { $0.id == first.id })
        let order = report.passOrder
        XCTAssertEqual(order.count, report.monthItems.count)
        if let firstHint = order.first.flatMap({ report.passReason(for: $0.id) }) {
            if case .expired = firstHint {} else { XCTFail("Abgelaufenes zuerst") }
        } else {
            XCTFail("Abgelaufenes zuerst")
        }
    }

    func testLedgerRecordsPerMonth() {
        var ledger = Ledger()
        let now = DemoLibrary.date(2026, 12, 14)
        ledger.record(bytes: 1_000, count: 2, area: .series, now: now)
        ledger.record(bytes: 500, count: 1, area: nil, now: now)
        XCTAssertEqual(ledger.month(now).freed, 1_500)
        XCTAssertEqual(ledger.month(now).byArea["series"], 1_000)
        XCTAssertEqual(ledger.month(now).byArea["pass"], 500)
        XCTAssertEqual(ledger.firstMonth, "2026-12")
    }
}

final class DemoPaletteTests: XCTestCase {
    /// Bilder einer Serie teilen das Motiv, das Motiv ist bei jedem Start gleich, und es gibt es wirklich.
    func testSeriesShareStablePalette() {
        XCTAssertEqual(DemoLibrary.palette(for: "demo-ser-3-0"), DemoLibrary.palette(for: "demo-ser-3-4"))
        XCTAssertEqual(DemoLibrary.palette(for: "demo-ser-3-0"), DemoLibrary.palette(for: "demo-ser-3-0"))
        let all = Set((0..<41).map { DemoLibrary.palette(for: "demo-ser-\($0)-0") })
        XCTAssertTrue(all.allSatisfy { DemoMotif.all.indices.contains($0) })
        XCTAssertGreaterThan(all.count, 3)
        XCTAssertGreaterThanOrEqual(DemoMotif.all.count, 14, "nicht immer dieselben Bilder")
    }

    /// Serien zeigen verschiedene Aufnahmen: Ein Bild wiederholt sich erst, wenn alle gezeigt sind, und unscharf ist nur, was so heißt.
    func testSeriesShowDifferentShots() {
        for motif in DemoMotif.all where !motif.frames.isEmpty {
            let files = (0..<motif.frames.count).map { motif.file($0) }
            XCTAssertEqual(Set(files).count, motif.frames.count, motif.name)
            XCTAssertGreaterThanOrEqual(files.count, 3, motif.name)
            if let blurred = motif.blurred {
                XCTAssertFalse(motif.frames.contains(blurred), motif.name)
                XCTAssertFalse(files.contains(motif.file(0, blurry: true)), motif.name)
            }
            if let shaken = motif.shaken {
                XCTAssertNotEqual(shaken, motif.blurred, motif.name)
                XCTAssertFalse(motif.frames.contains(shaken), motif.name)
            }
            XCTAssertEqual(motif.round(motif.frames.count - 1), 0)
            XCTAssertEqual(motif.round(motif.frames.count), 1)
        }
        // Die vier größten Serien stehen in der Liste oben und haben alle echte Aufnahmen.
        for s in DemoLibrary.report().applying(Choices()).series.prefix(4) {
            XCTAssertFalse(DemoMotif.at(DemoLibrary.palette(for: s.members[0].id)).frames.isEmpty, s.id)
        }
    }

    /// „Unscharf“ steht nur an Aufnahmen, die wirklich verwackelt sind, und verwackelte Bilder tragen immer diesen Grund.
    func testBlurryIsReallyShaky() {
        let report = DemoLibrary.report()
        let members = report.series.flatMap(\.members).map(\.item)
        let copies = report.duplicates.flatMap(\.items)
        var items: [LibItem] = members + copies
        items += report.items
        items += report.videos + report.blurry
        let looks: [DemoLook] = items.compactMap { $0.demo }.filter { $0.head.isEmpty }
        for look in looks {
            let motif = DemoMotif.at(look.palette)
            if look.flaw == .blurry { XCTAssertTrue(motif.showsBlur, motif.name) }
            if motif.isShaky { XCTAssertEqual(look.flaw, .blurry, motif.name) }
        }
        XCTAssertTrue(looks.contains { $0.palette == DemoMotif.shakyBike })
        XCTAssertTrue(looks.contains { $0.palette == DemoMotif.shakyCandles })
        for i in DemoMotif.all.indices { XCTAssertEqual(DemoMotif.all[i].isShaky, i >= DemoMotif.sharpCount) }
    }

    /// „Zu dunkel“ und „zu hell“ zeigen eine eigene, wirklich falsch belichtete Aufnahme.
    func testBadExposureIsReal() {
        let report = DemoLibrary.report()
        let items: [LibItem] = report.series.flatMap(\.members).map(\.item) + report.items
        for look in items.compactMap(\.demo) {
            guard let flaw = look.flaw else { continue }
            XCTAssertTrue(DemoMotif.at(look.palette).shows(flaw), "\(DemoMotif.at(look.palette).name) \(flaw)")
        }
        for motif in DemoMotif.all {
            for flaw in [ShotReason.tooDark, .tooBright] where motif.shows(flaw) {
                let file = motif.file(0, flaw: flaw)
                XCTAssertNotNil(Bundle.main.path(forResource: file, ofType: "jpg"), file)
            }
        }
    }

    /// Auf dem Stapel liegt kein gutes Bild: Jedes ist ein Screenshot oder zeigt seinen Mangel.
    func testMarkedDemoPicturesShowWhy() {
        let order = DemoLibrary.report().passOrder
        for place in DemoLibrary.markedAtTheEnd {
            let item = order[place]
            XCTAssertTrue(item.isScreenshot || item.demo?.flaw != nil, item.id)
        }
    }

    /// Unter „beste Bilder“ kommt auf den acht gezeigten kein Motiv zweimal vor.
    func testKeptDemoPicturesDiffer() {
        let kept = DemoLibrary.report().series.map { $0.members[$0.keepIndex].item }
        let varied = DemoLibrary.varied(kept)
        XCTAssertEqual(varied.count, kept.count)
        XCTAssertEqual(Set(varied.prefix(8).compactMap { $0.demo?.palette }).count, 8)
    }

    /// Jede Aufnahme liegt in der App.
    func testEveryDemoPhotoExists() {
        for motif in DemoMotif.all {
            let files = Set((0..<4).map { motif.file($0) } + [motif.file(0, blurry: true), motif.file(0, blurry: true, clearly: true)])
            for file in files { XCTAssertNotNil(Bundle.main.path(forResource: file, ofType: "jpg"), file) }
        }
    }
}
