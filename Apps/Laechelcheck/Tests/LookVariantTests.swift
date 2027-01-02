import SwiftData
import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Laechelcheck

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, Größen, Texte unter der Farbleiste und was dasteht, wenn das neueste Foto nicht zählt.
@MainActor
final class LookVariantTests: XCTestCase {
    private func check(lighting: String = "daylight", paper: Bool = true, light: LightCheck.Result? = nil) throws -> SmileCheck {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        var analysis = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
        analysis.photo.lighting = lighting
        analysis.photo.whiteReference = paper ? "paper_visible" : "none"
        return SmileCheck(analysis: analysis, photo: nil, light: light)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let old = UserDefaults.standard.string(forKey: LookVariant.storageKey)
        defer { UserDefaults.standard.set(old, forKey: LookVariant.storageKey) }
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        UserDefaults.standard.set("bold", forKey: LookVariant.storageKey)
        AppReset.wipe(context: container.mainContext, badges: BadgeStore(badges: AppRecipe.badges))
        XCTAssertNil(UserDefaults.standard.object(forKey: LookVariant.storageKey))
    }

    /// Titel, Leiste und Text brauchen den Rest: Auf keinem iPhone wird das Foto winzig oder verdrängt sie.
    func testPhotosFitSmallAndLargePhones() {
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: false, isComparing: false), 189, "iPhone SE")
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: true, isComparing: false), 151, "die Lippen bleiben ganz")
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: false, isComparing: true), 159)
        XCTAssertEqual(TodaySize.photo(screen: 620, hasRow: false, isComparing: false), 284, "iPhone Air")
        XCTAssertEqual(TodaySize.photo(screen: 620, hasRow: false, isComparing: true), 274)
        XCTAssertEqual(TodaySize.photo(screen: 0, hasRow: false, isComparing: false), 96, "noch nicht gemessen")
        XCTAssertTrue(TodaySize.isTight(597), "iPhone SE mit größter Schrift")
        XCTAssertFalse(TodaySize.isTight(770), "iPhone Air mit größter Schrift")
        XCTAssertFalse(TodaySize.isTight(0), "noch nicht gemessen")
        XCTAssertEqual(TodaySize.pair(screen: 482, hasRow: false), 134)
        XCTAssertEqual(TodaySize.pair(screen: 900, hasRow: false), 214)
        XCTAssertEqual(TodaySize.pair(screen: 0, hasRow: true), 104)
        func compared(_ screen: CGFloat, _ hasRow: Bool, _ isOneLine: Bool) -> CGFloat {
            TodaySize.compared(screen: screen, hasRow: hasRow, isOneLine: isOneLine)
        }
        XCTAssertEqual(compared(433, false, true), 189, "iPhone SE, zwei Fotos nebeneinander, der Termin steht am Knopf")
        XCTAssertEqual(compared(433, false, false), 165, "zweite Zeile unter dem Urteil")
        XCTAssertEqual(compared(433, true, true), 151)
        XCTAssertEqual(compared(596, false, true), 200, "iPhone Air: höher wird nur das Kinn")
        XCTAssertEqual(compared(596, true, true), 200)
        XCTAssertEqual(TodaySize.compared(screen: 433, hasRow: false, isOneLine: true, hasNote: true), 145, "Platz für „Ohne Blatt“")
        XCTAssertEqual(compared(0, false, true), 96, "noch nicht gemessen")
        for isComparing in [true, false] {
            XCTAssertLessThan(TodaySize.photo(screen: 560, hasRow: true, isComparing: isComparing),
                              TodaySize.photo(screen: 560, hasRow: false, isComparing: isComparing))
        }
    }

    /// Farbleiste: Auch die breiteste Zahl passt auf dem kleinsten und dem größten iPhone in ihr Feld.
    func testEveryStageNumberFitsItsField() {
        for screen in [CGFloat(375), 393, 420, 440] {
            let cell: CGFloat = (screen - 2 * Smile.margin) / CGFloat(ShadeScale.count)
            let size: CGFloat = BigLadder.numberSize(cell)
            XCTAssertGreaterThanOrEqual(size, 14, "lesbar, \(screen)")
            for stage in 1...ShadeScale.count {
                let text = "\(stage)" as NSString
                let width: CGFloat = text.size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
                XCTAssertLessThanOrEqual(width, cell, "\(stage), \(screen)")
            }
        }
    }

    /// Der Knopf nennt nur ein Foto, das heute wirklich dran ist.
    func testButtonNamesThePhotoThatIsDue() throws {
        XCTAssertEqual(TodayNext.dueNumber(counting: 3, newestCounts: true, nextDay: nil), 4)
        XCTAssertNil(TodayNext.dueNumber(counting: 3, newestCounts: true, nextDay: .now), "heute ist keines dran")
        XCTAssertNil(TodayNext.dueNumber(counting: 3, newestCounts: false, nextDay: nil), "das neueste zählt nicht")
        XCTAssertNil(TodayNext.dueNumber(counting: 4, newestCounts: true, nextDay: nil), "es wird schon verglichen")
        let good = try check(light: LightCheck.Result(warmth: 0, cast: .neutral))
        XCTAssertEqual(TodayResult<EmptyView>.dueNumber([good], comparable: [good], nextDay: nil), 2)
        XCTAssertTrue(T("scan.button.number", 4).contains("4"))
    }

    /// Kurz nach Neujahr bleibt „24. Dez.“ kurz; ein Foto, das älter als ein Jahr ist, nennt sein Jahr.
    func testMiniDateNamesTheYearOnlyWhenNeeded() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old: Date = now.addingTimeInterval(-400 * 86_400)
        XCTAssertEqual(Day.mini(old, now: now), Day.short(old, now: now))
        let recent: Date = now.addingTimeInterval(-30 * 86_400)
        XCTAssertFalse(Day.mini(recent, now: now).contains("20"))
        let almost: Date = now.addingTimeInterval(-350 * 86_400)
        XCTAssertFalse(Day.mini(almost, now: now).contains("202"), "noch kein Jahr her")
    }

    /// Der Mund füllt die Breite, vom Blatt bleibt ein schmaler Rand, und die Schneidezähne sind nie abgeschnitten.
    func testCloseCropShowsTheMouthAndOnlyAnEdgeOfThePaper() throws {
        let image = CGSize(width: 1400, height: 820)
        let strips = [CGSize(width: 420, height: 284), CGSize(width: 420, height: 265), CGSize(width: 375, height: 166), CGSize(width: 375, height: 136),
                      CGSize(width: 375, height: 96), CGSize(width: 375, height: 84), CGSize(width: 90, height: 56), CGSize(width: 79, height: 32)]
        for sample in [Sample.first, .second, .fourth, .today] {
            let mouth: CGRect = try XCTUnwrap(sample.lips).box
            for strip in strips {
                let frame: CGRect = StripCrop.closeFrame(image: image, mouth: mouth, strip: strip)
                XCTAssertEqual(mouth.width * frame.width, strip.width * StripCrop.closeShare, accuracy: 0.5)
                XCTAssertEqual(frame.width / frame.height, image.width / image.height, accuracy: 0.001, "nie verzerrt")
                // Die Blattkante liegt in den Beispielen bei rund 29 % der Bildbreite.
                let paper: CGFloat = (frame.minX + 0.29 * frame.width) / strip.width
                XCTAssertGreaterThan(paper, 0.06)
                XCTAssertLessThan(paper, 0.16)
                // Obere Schneidezähne: 20 bis 60 % der Mundhöhe.
                XCTAssertLessThanOrEqual(frame.minY + (mouth.minY + 0.2 * mouth.height) * frame.height, strip.height)
                XCTAssertGreaterThanOrEqual(frame.minY + (mouth.minY + 0.2 * mouth.height) * frame.height, 0)
                XCTAssertLessThanOrEqual(frame.minY + (mouth.minY + 0.6 * mouth.height) * frame.height, strip.height)
                XCTAssertLessThanOrEqual(frame.minX, 0.01)
                XCTAssertLessThanOrEqual(frame.minY, 0.01)
                XCTAssertGreaterThanOrEqual(frame.maxX, strip.width - 0.01)
                XCTAssertGreaterThanOrEqual(frame.maxY, strip.height - 0.01)
            }
        }
    }

    /// Zwei Fotos nebeneinander: Die Münder liegen gleich, die Schneidezähne füllen beide Bilder, die Zähne sind auch auf dem iPhone SE ganz zu sehen, und kein Rand bleibt leer.
    func testComparedPhotosMatchAndShowAllTeeth() throws {
        let strips = [CGSize(width: 219, height: 200), CGSize(width: 209, height: 200), CGSize(width: 186.5, height: 189), CGSize(width: 186.5, height: 165),
                      CGSize(width: 186.5, height: 145), CGSize(width: 186.5, height: 120)]
        func picture(_ sample: Sample) throws -> SmilePicture {
            SmilePicture(image: try XCTUnwrap(sample.picture).image, look: SmileLook(hasPaper: true, lips: sample.lips))
        }
        let after: SmilePicture = try picture(.today), now: LipLine = try XCTUnwrap(Sample.today.lips)
        for sample in [Sample.first, .second, .fourth] {
            let before: SmilePicture = try picture(sample), lips: LipLine = try XCTUnwrap(sample.lips)
            for strip in strips {
                let place = PairPlacement(old: before, new: after, strip: strip, isClose: true)
                XCTAssertTrue(PairPlacement.covers(strip, size: place.oldSize, transform: place.old))
                XCTAssertTrue(PairPlacement.covers(strip, size: place.newSize, transform: place.new))
                let old: [CGPoint] = lips.placed(in: CGRect(origin: .zero, size: place.oldSize)).points.map { $0.applying(place.old) }
                let new: [CGPoint] = now.placed(in: CGRect(origin: .zero, size: place.newSize)).points.map { $0.applying(place.new) }
                // Höchstens 2,6 % der Mundbreite daneben, wie bisher.
                let mouth: CGFloat = (new.map(\.x).max() ?? 0) - (new.map(\.x).min() ?? 0)
                XCTAssertGreaterThan(mouth, 1.6 * strip.width, "die Schneidezähne füllen das Bild")
                for (a, b) in zip(old, new) { XCTAssertLessThan(hypot(a.x - b.x, a.y - b.y), 0.026 * mouth) }
                for points in [old, new] {
                    let top: CGFloat = points.map(\.y).min() ?? 0, bottom: CGFloat = points.map(\.y).max() ?? 0
                    // Zähne: 18 bis 68 % der Mundhöhe.
                    XCTAssertGreaterThanOrEqual(top + 0.18 * (bottom - top), 0, "\(strip)")
                    XCTAssertLessThanOrEqual(top + 0.68 * (bottom - top), strip.height, "\(strip)")
                }
            }
        }
    }

    /// Dieselbe Spanne steht nur einmal, auf der Leiste; verschiedene nennt jedes Foto selbst. Der Termin steht am Knopf, und nur beim Vergleich.
    func testComparisonNamesBothStagesAndTheNextDay() throws {
        var checks: [SmileCheck] = []
        for day in [0, 7, 14, 21] {
            let one = try check()
            one.date = Date().addingTimeInterval(-Double(day) * 86_400)
            one.photo = Sample.today.data
            checks.append(one)
        }
        XCTAssertEqual(PhotoPair.stage(checks[3]), T("strip.a11y.range", checks[3].lowStage, checks[3].highStage))
        XCTAssertEqual(checks[3].shadeRange, checks[0].shadeRange)
        XCTAssertEqual(PhotoPair.label(checks[0], other: checks[3]), T("tab.today"), "keine Stufe doppelt")
        XCTAssertEqual(TodayResult<EmptyView>.ladderTitle(checks[3], checks[0]), T("today.shade.both"))
        checks[3].lowStage = 8
        checks[3].highStage = 8
        XCTAssertEqual(PhotoPair.stage(checks[3]), T("history.step", 8))
        if checks[0].shadeRange != checks[3].shadeRange {
            XCTAssertTrue(PhotoPair.label(checks[3], other: checks[0]).hasSuffix(PhotoPair.stage(checks[3])))
            XCTAssertTrue(PhotoPair.label(checks[0], other: checks[3]).hasSuffix(PhotoPair.stage(checks[0])))
            XCTAssertEqual(TodayResult<EmptyView>.ladderTitle(checks[3], checks[0]), T("today.shade.new"))
        }
        let day = Date().addingTimeInterval(7 * 86_400)
        XCTAssertEqual(TodayResult<EmptyView>.dueLine(checks, comparable: checks, nextDay: day), T("today.photo.next", Day.full(day)))
        XCTAssertEqual(TodayResult<EmptyView>.dueLine(checks, comparable: checks, nextDay: nil), T("today.photo.due"))
        XCTAssertNil(TodayResult<EmptyView>.dueLine(checks, comparable: Array(checks.prefix(3)), nextDay: day), "das steht unter dem Foto")
        XCTAssertNil(TodayResult<EmptyView>.pairNote(T("today.shade.sub")))
        XCTAssertEqual(TodayResult<EmptyView>.pairNote(T("today.shade.noPaper")), T("today.shade.noPaper"))
    }

    /// Das Beispiel für den Vergleich auf „Heute“ beginnt mit einem ähnlichen Bild; jedes Bild behält seine gemessene Stufe.
    func testComparisonExampleLooksLikeItsAnswer() {
        let checks = DemoSeries.checks(DemoSeries.swapped) { Date(timeIntervalSince1970: 1_765_000_000 - Double($0) * 86_400) }
        XCTAssertEqual(checks.map(\.stage), [8, 11, 9, 11, 8])
        XCTAssertEqual(DemoSeries.swapped.map(\.days), DemoSeries.items.map(\.days))
        let comparable: [SmileCheck] = Array(TrendSet.comparable(checks).reversed())
        XCTAssertEqual(SmileStory.overall(comparable)?.title, T("trend.unclear"))
        XCTAssertEqual(SmileStory.start(comparable)?.id, checks[0].id)
        XCTAssertTrue(TodayResult<EmptyView>.isOneLine(comparable))
    }

    /// Die Vorschau ist klein und hat bei den Beispielen schon den richtigen Ausschnitt.
    func testPreviewIsSmallAndPlacedLikeThePhoto() throws {
        let data = try XCTUnwrap(Sample.today.data)
        let small = try XCTUnwrap(SmileFinder.preview(data))
        XCTAssertLessThanOrEqual(max(small.image.size.width, small.image.size.height), 480)
        XCTAssertEqual(small.look.lips, Sample.today.lips)
        XCTAssertFalse(small.look.isMirrored)
        XCTAssertNil(SmileFinder.preview(Data()))
    }

    /// Erst die Vorschau, dann das untersuchte Foto; danach liegt es bereit.
    func testLoadingShowsThePreviewFirst() async throws {
        let photo = try check()
        photo.photo = Sample.today.data
        var widths: [CGFloat] = []
        await SmileAlbum.load(photo, hasPreview: true) { widths.append($0.image.size.width) }
        XCTAssertEqual(widths.count, 2)
        XCTAssertLessThan(try XCTUnwrap(widths.first), try XCTUnwrap(widths.last))
        XCTAssertNotNil(SmileAlbum.cached(photo.id.uuidString))
    }

    /// Bis zum Vergleich führt die Farbstufe; darunter steht, wie viele Fotos fehlen und wann das nächste dran ist; ist es heute, sagt es nur der Knopf.
    func testNextPhotoBeforeTheComparison() {
        let shade = SmileStory(title: "Stufe", detail: "Foto")
        let due = TodayNext.make(shade: shade, counting: 3, nextDay: nil, comparison: nil)
        XCTAssertEqual(due, TodayNext(heading: shade, title: T("today.missing.one")))
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let later = TodayNext.make(shade: shade, counting: 1, nextDay: day, comparison: nil)
        XCTAssertEqual(later, TodayNext(heading: shade, title: T("today.missing.many", 3), due: T("today.photo.next", Day.full(day))))
    }

    /// Ab vier zählenden Fotos steht das Urteil der Reihe ganz oben, die Farbstufe unter der Leiste.
    func testComparisonLeadsThePage() {
        let shade = SmileStory(title: "Stufe", detail: "Foto")
        let story = SmileStory(title: "Titel", detail: "Zeile")
        let next = TodayNext.make(shade: shade, counting: 4, nextDay: nil, comparison: story)
        XCTAssertEqual(next, TodayNext(heading: story, title: shade.title, detail: shade.detail, due: T("today.photo.due")))
        let early = TodayNext.make(shade: shade, counting: 2, nextDay: nil, comparison: story)
        XCTAssertEqual(early.heading, shade, "zu früh für einen Vergleich")
        XCTAssertEqual(early.title, T("today.missing.many", 2))
    }

    /// Neben dem neuesten steht das Foto, mit dem der Vergleich beginnt; ohne Bild bleibt es bei der Farbstufe.
    func testComparisonShowsWhereItStarts() throws {
        var checks: [SmileCheck] = []
        for day in [0, 7, 14, 21] {
            let one = try check()
            one.date = Date().addingTimeInterval(-Double(day) * 86_400)
            one.photo = Sample.today.data
            checks.append(one)
        }
        let start = try XCTUnwrap(SmileStory.start(checks))
        XCTAssertNotEqual(start.id, checks[0].id)
        XCTAssertEqual(TodayResult<EmptyView>.earlier(checks)?.id, start.id)
        start.photo = nil
        XCTAssertNil(TodayResult<EmptyView>.earlier(checks))
        XCTAssertNil(TodayResult<EmptyView>.earlier([checks[0]]))
        XCTAssertNil(TodayResult<EmptyView>.earlier([]))
    }

    /// Im Titel steht nur das Wort; die Zahlen der Spanne stehen auf der Leiste, auch vorgelesen.
    func testRangeStandsOnlyOnTheLadder() throws {
        let photo = try check()
        photo.stage = 8
        photo.lowStage = 7
        photo.highStage = 9
        XCTAssertEqual(SmileStory.todayShade(photo), SmileStory(title: T("group.2"), detail: T("today.shade.sub")))
        photo.lowStage = 8
        photo.highStage = 8
        XCTAssertEqual(SmileStory.todayShade(photo).title, T("group.2"))
        XCTAssertTrue(T("ladder.a11y", 7, 9).contains("7") && T("ladder.a11y", 7, 9).contains("9"))
    }

    func testPhotoWithoutPaperIsCalledLessExact() throws {
        XCTAssertEqual(SmileStory.todayShade(try check(paper: false)).detail, T("today.shade.noPaper"))
    }

    func testPoorPhotoNamesItsDayAndGivesNoWrongAdvice() throws {
        let lamp = try check(lighting: "too_warm")
        XCTAssertEqual(SmileStory.todayPoor(lamp), SmileStory(title: T("today.poor.today"), detail: T("today.nonePoor.body")))
        lamp.date = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(SmileStory.todayPoor(lamp).title, T("today.poor.day", Day.long(lamp.date)))
        let bright = try check(lighting: "too_bright")
        XCTAssertEqual(SmileStory.todayPoor(bright).detail, T("poor.why"), "zu hell: nicht noch näher ans Fenster")
    }

    /// Neben dem gelben Blatt soll möglichst ein weißes stehen.
    func testPairPrefersAPhotoWithPaper() throws {
        let bare = try check(paper: false)
        let good = try check()
        XCTAssertEqual(TodayResult<EmptyView>.reference([bare, good])?.id, good.id)
        XCTAssertEqual(TodayResult<EmptyView>.reference([bare])?.id, bare.id)
        XCTAssertNil(TodayResult<EmptyView>.reference([]))
    }

    /// Zählt das neueste Foto nicht, ist ein neues sofort dran, egal wann das nächste geplant ist.
    func testPoorPhotoMakesTheButtonTheMainThing() throws {
        let later = Date.now.addingTimeInterval(3 * 86_400)
        let good = try check(light: LightCheck.Result(warmth: 0, cast: .neutral))
        XCTAssertFalse(TodayResult<EmptyView>.isDue([good], nextDay: later))
        XCTAssertTrue(TodayResult<EmptyView>.isDue([good], nextDay: nil))
        XCTAssertTrue(TodayResult<EmptyView>.isDue([try check(lighting: "too_warm"), good], nextDay: later))
    }

    func testNewestPoorPhotoLeadsThePage() throws {
        XCTAssertNil(SmileStory.newestPoor(nil))
        XCTAssertNil(SmileStory.newestPoor(try check(light: LightCheck.Result(warmth: 0, cast: .neutral))))
        let lamp = try check(lighting: "too_warm", light: LightCheck.Result(warmth: 0.3, cast: .warm))
        let story = try XCTUnwrap(SmileStory.newestPoor(lamp))
        XCTAssertEqual(story.title, T("poor.light"))
        XCTAssertEqual(story.detail, T("poor.paper.warm"))
        XCTAssertEqual(SmileStory.poorReason(lamp.analysis?.conditions, light: lamp.light), T("reason.too_warm"))
    }
}
