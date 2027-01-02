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

    /// Das Foto bekommt, was der Text übrig lässt: Mit gewöhnlichem Text steht auf jedem iPhone alles im ersten Bild.
    func testPhotoFillsWhatTheTextLeaves() {
        let se = LeadScreen(width: 375, clock: 20, viewport: 477)
        let mini = LeadScreen(width: 375, clock: 50, viewport: 588)
        let air = LeadScreen(width: 420, clock: 68, viewport: 688)
        let tall = LeadScreen(width: 440, clock: 62, viewport: 732)
        XCTAssertTrue(se.isSmall)
        XCTAssertFalse(mini.isSmall)
        XCTAssertFalse(air.isTall)
        XCTAssertTrue(tall.isTall)
        XCTAssertEqual(se.photo(.single, rest: 236), 241)
        XCTAssertEqual(air.photo(.single, rest: 288), 394, "höher wird nur das Kinn")
        for screen in [se, mini, air, tall] {
            for kind in [LeadScreen.Kind.single, .pair, .stacked, .paper] {
                let height: CGFloat = screen.photo(kind, rest: screen.usualRest(kind))
                XCTAssertLessThanOrEqual(height + screen.usualRest(kind), screen.viewport, "\(screen.width), \(kind)")
                XCTAssertGreaterThanOrEqual(height, screen.clock + 0.3 * screen.width)
                XCTAssertGreaterThanOrEqual(screen.photo(kind, rest: 2_000), screen.clock + 0.3 * screen.width, "viel Text: Es wird gerollt")
                XCTAssertLessThanOrEqual(screen.photo(kind, rest: 0), screen.most(kind))
            }
            let both = screen.stacked(screen.photo(.stacked, rest: screen.usualRest(.stacked)))
            XCTAssertEqual(both.top - screen.clock, both.bottom, accuracy: 0.01, "von beiden ist gleich viel zu sehen")
            // Vergleich: kein Leerraum über dem Knopf.
            let rest: CGFloat = screen.usualRest(.pair)
            XCTAssertEqual(screen.photo(.pair, rest: rest) + rest, screen.viewport, accuracy: 1)
        }
        XCTAssertEqual(LeadScreen(width: 0, clock: 0, viewport: 0).photo(.single, rest: 100), 0, "noch nicht gemessen")
        XCTAssertEqual(LeadScreen(width: 0, clock: 0, viewport: 0).stacked(0).bottom, 0)
        XCTAssertEqual(se.photo(.pair, rest: 216, more: 62), 261, "die Zahnarzt-Zeile beginnt erst unter dem Knopf")
        XCTAssertEqual(air.photo(.pair, rest: 246, more: 62), 380)
        let large = LeadScreen(width: 375, clock: 20, viewport: 595, isLarge: true)
        XCTAssertTrue(large.isSmall)
        XCTAssertEqual(large.photo(.single, rest: 900), 104, "größte Schrift: Ergebnis und Knopf folgen gleich")
    }

    /// Neben drei Fotos und dem freien Platz bleibt auch auf dem iPhone SE Platz für „Noch 1 gutes“ in einer Zeile.
    func testSeriesRowLeavesRoomForItsText() {
        XCTAssertGreaterThanOrEqual(SeriesRow.slotWidth, 52)
        let font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        let width: CGFloat = ("Noch 1 gutes" as NSString).size(withAttributes: [.font: font]).width
        XCTAssertGreaterThanOrEqual(SeriesRow.textWidth(row: 375 - 2 * Smile.margin, photos: 3), width)
    }

    /// Die Uhr hinter dem Foto: Der weiche Übergang endet immer über den Lippen.
    func testClockBandNeverTouchesTheLips() {
        XCTAssertEqual(UnderClock<EmptyView>.fade(clock: 68, lipTop: nil), 18)
        XCTAssertEqual(UnderClock<EmptyView>.fade(clock: 68, lipTop: 200), 18)
        XCTAssertEqual(UnderClock<EmptyView>.fade(clock: 20, lipTop: 30), 6)
        XCTAssertEqual(UnderClock<EmptyView>.fade(clock: 20, lipTop: 10), 0)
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

    /// Das große Foto: Mund mittig von Rand zu Rand, kein weißer Streifen, die Nase hinter der Uhr, Schneidezähne nie abgeschnitten.
    func testLeadPhotoShowsTheMouthWithoutNoseOrPaper() throws {
        let image = CGSize(width: 1400, height: 820)
        let strips: [(size: CGSize, clock: CGFloat)] = [
            (CGSize(width: 420, height: 394), 68), (CGSize(width: 393, height: 340), 59), (CGSize(width: 375, height: 300), 50),
            (CGSize(width: 375, height: 241), 20), (CGSize(width: 375, height: 147), 20), (CGSize(width: 375, height: 104), 20),
            (CGSize(width: 52, height: 40), 0)
        ]
        for sample in [Sample.first, .second, .fourth, .today] {
            let mouth: CGRect = try XCTUnwrap(sample.lips).box
            for (strip, clock) in strips {
                let frame: CGRect = StripCrop.heroFrame(image: image, mouth: mouth, strip: strip, clock: clock)
                let hint = "\(sample), \(strip)"
                XCTAssertEqual(frame.width / frame.height, image.width / image.height, accuracy: 0.001, "nie verzerrt")
                XCTAssertEqual(frame.minX + mouth.midX * frame.width, strip.width / 2, accuracy: 0.03 * strip.width, hint)
                // Die Blattkante liegt in den Beispielen bei 28 bis 30 % der Bildbreite, auf Höhe des Mundes bei höchstens 30 %.
                XCTAssertLessThanOrEqual(frame.minX + 0.295 * frame.width, 0.01 * strip.width, hint)
                let top: CGFloat = frame.minY + mouth.minY * frame.height
                let lip: CGFloat = mouth.height * frame.height
                // Obere Schneidezähne: 20 bis 60 % der Mundhöhe.
                XCTAssertGreaterThanOrEqual(top + 0.2 * lip, clock, hint)
                XCTAssertLessThanOrEqual(top + 0.6 * lip, strip.height, hint)
                if strip.height > clock + lip {
                    // Die Nasenspitze liegt in den Beispielen bei rund 20 % der Bildhöhe.
                    let soft: CGFloat = clock > 0 ? UnderClock<EmptyView>.fade(clock: clock, lipTop: top) : 2
                    XCTAssertLessThanOrEqual(frame.minY + 0.2 * frame.height, clock + soft, hint)
                    XCTAssertGreaterThan(top, clock, hint)
                    XCTAssertLessThanOrEqual(top + lip, strip.height, hint)
                }
                assertFilled(frame, strip, hint)
            }
        }
    }

    /// Eigene Fotos im Hoch- und Querformat füllen den Platz immer ganz, auch wenn kein Mund gefunden wurde.
    func testLeadPhotoFitsPortraitAndLandscape() {
        let strip = CGSize(width: 393, height: 340)
        for image in [CGSize(width: 1050, height: 1400), CGSize(width: 1400, height: 1050), CGSize(width: 788, height: 1400)] {
            let middle = CGRect(x: 0.35, y: 0.55, width: 0.35, height: 0.12)
            let edge = CGRect(x: 0.02, y: 0.86, width: 0.3, height: 0.12)
            let mouths: [CGRect?] = [middle, edge, nil]
            for mouth in mouths {
                let frame: CGRect = StripCrop.heroFrame(image: image, mouth: mouth, strip: strip, clock: 59)
                XCTAssertEqual(frame.width / frame.height, image.width / image.height, accuracy: 0.001)
                assertFilled(frame, strip, "\(image)")
            }
            let frame: CGRect = StripCrop.heroFrame(image: image, mouth: middle, strip: strip, clock: 59)
            XCTAssertEqual(frame.minX + middle.midX * frame.width, strip.width / 2, accuracy: 1, "mittig")
            XCTAssertGreaterThan(frame.minY + middle.minY * frame.height, 59, "unter der Uhr")
        }
        XCTAssertEqual(StripCrop.heroFrame(image: .zero, mouth: nil, strip: strip).size, strip)
    }

    /// Zählt das neue Foto nicht, geht es um weiß gegen gelb: Das Blatt bleibt in beiden Fotos breit zu sehen, die Münder gleich groß.
    func testPoorPairKeepsThePaper() throws {
        let image = CGSize(width: 1400, height: 820)
        let good: CGRect = try XCTUnwrap(Sample.second.lips).box
        let sizes: [(width: CGFloat, clock: CGFloat, top: CGFloat, bottom: CGFloat)] = [(420, 68, 268, 200), (375, 20, 152, 132)]
        for (width, clock, top, bottom) in sizes {
            let first: CGRect = StripCrop.heroFrame(image: image, mouth: good, strip: CGSize(width: width, height: top), clock: clock,
                                                    share: HeroStyle.paper.share(SmileLook()), middleX: HeroStyle.paper.middleX)
            let second: CGRect = StripCrop.heroFrame(image: image, mouth: StripCrop.usualMouth, strip: CGSize(width: width, height: bottom),
                                                     share: HeroStyle.paper.share(SmileLook()), middleX: HeroStyle.paper.middleX)
            for frame in [first, second] { XCTAssertGreaterThan(frame.minX + 0.28 * frame.width, 0.18 * width) }
            XCTAssertEqual(first.width, second.width, accuracy: 0.06 * width)
        }
    }

    private func assertFilled(_ frame: CGRect, _ strip: CGSize, _ hint: String) {
        XCTAssertLessThanOrEqual(frame.minX, 0.01, hint)
        XCTAssertLessThanOrEqual(frame.minY, 0.01, hint)
        XCTAssertGreaterThanOrEqual(frame.maxX, strip.width - 0.01, hint)
        XCTAssertGreaterThanOrEqual(frame.maxY, strip.height - 0.01, hint)
    }

    /// Zwei Fotos untereinander: Die Münder liegen gleich, die ganze Zahnreihe ist in beiden zu sehen, kein Blattstreifen, kein leerer Rand.
    func testComparedPhotosMatchAndShowAllTeeth() throws {
        let strips: [(size: CGSize, clock: CGFloat)] = [
            (CGSize(width: 440, height: 303), 62), (CGSize(width: 420, height: 255), 68), (CGSize(width: 393, height: 232), 59),
            (CGSize(width: 375, height: 195), 50), (CGSize(width: 375, height: 139), 20), (CGSize(width: 375, height: 132), 20)
        ]
        func picture(_ sample: Sample) throws -> SmilePicture {
            SmilePicture(image: try XCTUnwrap(sample.picture).image, look: SmileLook(hasPaper: true, lips: sample.lips))
        }
        let after: SmilePicture = try picture(.today), now: LipLine = try XCTUnwrap(Sample.today.lips)
        for sample in [Sample.first, .second, .fourth] {
            let before: SmilePicture = try picture(sample), lips: LipLine = try XCTUnwrap(sample.lips)
            for (strip, clock) in strips {
                let hint = "\(sample), \(strip)"
                let place = PairPlacement(old: before, new: after, strip: strip, isClose: true, clock: clock)
                XCTAssertTrue(PairPlacement.covers(strip, size: place.oldSize, transform: place.old), hint)
                XCTAssertTrue(PairPlacement.covers(strip, size: place.newSize, transform: place.new), hint)
                let old: [CGPoint] = lips.placed(in: CGRect(origin: .zero, size: place.oldSize)).points.map { $0.applying(place.old) }
                let new: [CGPoint] = now.placed(in: CGRect(origin: .zero, size: place.newSize)).points.map { $0.applying(place.new) }
                let mouth: CGFloat = (new.map(\.x).max() ?? 0) - (new.map(\.x).min() ?? 0)
                XCTAssertGreaterThan(mouth, 0.97 * strip.width, hint)
                XCTAssertLessThan(mouth, 1.08 * strip.width, "die Zahnreihe ist nicht seitlich abgeschnitten, \(hint)")
                // Höchstens 2,6 % der Mundbreite daneben, wie bisher.
                for (a, b) in zip(old, new) { XCTAssertLessThan(hypot(a.x - b.x, a.y - b.y), 0.026 * mouth, hint) }
                for points in [old, new] {
                    let top: CGFloat = points.map(\.y).min() ?? 0, bottom: CGFloat = points.map(\.y).max() ?? 0
                    // Zähne: 18 bis 68 % der Mundhöhe.
                    XCTAssertGreaterThanOrEqual(top + 0.18 * (bottom - top), clock, hint)
                    XCTAssertLessThanOrEqual(top + 0.68 * (bottom - top), strip.height, hint)
                }
            }
        }
    }

    /// Jedes Foto nennt Tag und Stufe, auch wenn beide dieselbe Spanne haben. Der Termin steht unter der Leiste.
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
        XCTAssertEqual(PhotoPair.label(checks[0]), T("tab.today") + " · " + PhotoPair.stage(checks[0]))
        XCTAssertNil(TodayResult<EmptyView>.ladderTitle(checks[3], checks[0]), "beide Schilder tragen den Rahmen der Leiste")
        XCTAssertEqual(TodayResult<EmptyView>.ladderTitle(nil, checks[0]), T("today.shade.sub"))
        let framed: ClosedRange<Int> = checks[0].shadeRange
        XCTAssertTrue(PhotoPair.mark(checks[3], framed: framed).isFramed)
        XCTAssertEqual(PhotoPair.mark(checks[0], framed: framed).text, PhotoPair.stage(checks[0]))
        XCTAssertTrue(framed.contains(PhotoPair.mark(checks[0], framed: framed).stage))
        let start: Date = checks[3].date
        let since = SmileStory(title: "Titel", detail: T("story.since", Day.long(start)))
        XCTAssertEqual(TodayResult<EmptyView>.pairStory(since, since: start).detail, T("today.pair.sub", since.detail))
        let mean = SmileStory(title: "Titel", detail: T("story.mean", Day.long(start)))
        XCTAssertEqual(TodayResult<EmptyView>.pairStory(mean, since: start), mean, "sagt selbst, dass geschätzt ist")
        checks[3].lowStage = 8
        checks[3].highStage = 8
        XCTAssertEqual(PhotoPair.stage(checks[3]), T("history.step", 8))
        if checks[0].shadeRange != checks[3].shadeRange {
            XCTAssertTrue(PhotoPair.label(checks[3]).hasSuffix(PhotoPair.stage(checks[3])))
            XCTAssertTrue(PhotoPair.label(checks[0]).hasSuffix(PhotoPair.stage(checks[0])))
            XCTAssertEqual(TodayResult<EmptyView>.ladderTitle(checks[3], checks[0]), T("today.shade.new"))
            XCTAssertFalse(PhotoPair.mark(checks[3], framed: checks[0].shadeRange).isFramed)
        }
        let day = Date().addingTimeInterval(7 * 86_400)
        let shade = SmileStory.todayShade(checks[0]), story = SmileStory(title: "Titel", detail: "Zeile")
        XCTAssertEqual(TodayNext.make(shade: shade, counting: 4, nextDay: day, comparison: story).due, T("today.photo.next", Day.full(day)))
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

    /// Der Titel nennt Wort und Spanne, dieselben Zahlen wie die Leiste; eine einzelne Stufe steht ohne „bis“.
    func testTitleNamesTheSameRangeAsTheLadder() throws {
        let photo = try check()
        photo.stage = 8
        photo.lowStage = 7
        photo.highStage = 9
        XCTAssertEqual(SmileStory.todayShade(photo), SmileStory(title: T("today.shade.range", T("group.2"), 7, 9), detail: T("today.shade.sub")))
        photo.lowStage = 8
        photo.highStage = 8
        XCTAssertEqual(SmileStory.todayShade(photo).title, T("today.shade.one", T("group.2"), 8))
        XCTAssertTrue(T("ladder.a11y", 7, 9).contains("7") && T("ladder.a11y", 7, 9).contains("9"))
    }

    func testPhotoWithoutPaperIsCalledLessExact() throws {
        XCTAssertEqual(SmileStory.todayShade(try check(paper: false)).detail, T("today.shade.noPaper"))
    }

    /// Eine Erklärung, ein Rat: „gelb“ nur gemessen, nie ein falscher Rat, und immer steht da, dass das Foto nicht zählt.
    func testPoorPhotoGetsOneReasonAndNoWrongAdvice() throws {
        func text(_ check: SmileCheck) throws -> PoorText { PoorText.make(check, story: try XCTUnwrap(SmileStory.newestPoor(check))) }
        let measured = try text(try check(lighting: "too_warm", light: LightCheck.Result(warmth: 0.3, cast: .warm)))
        XCTAssertEqual(measured, PoorText(title: T("poor.light"), why: T("today.poor.warm"), advice: T("today.poor.windowTip")))
        let lamp = try text(try check(lighting: "too_warm"))
        XCTAssertTrue(lamp.why.hasPrefix(T("today.poor.out")))
        XCTAssertTrue(lamp.why.hasSuffix(T("cond.lighting.too_warm")))
        XCTAssertEqual(lamp.advice, T("today.poor.windowTip"))
        let bare = try text(try check(lighting: "too_warm", paper: false))
        XCTAssertEqual(bare.advice, T("today.poor.paperTip"), "ohne Blatt gehört es zum Rat")
        let bright = try text(try check(lighting: "too_bright"))
        XCTAssertNil(bright.advice, "zu hell: nicht noch näher ans Fenster")
        XCTAssertTrue(bright.why.hasSuffix(T("cond.lighting.too_bright")))
    }

    /// „Weißes Blatt“ steht auf dem Blatt: in beiden Beispielfotos auch auf dem iPhone SE links vom Mund, nie auf den Lippen.
    func testPaperNameStaysOnThePaper() throws {
        let image = CGSize(width: 1400, height: 820)
        let good: CGRect = try XCTUnwrap(Sample.second.lips).box
        for width in [CGFloat(375), 393, 420, 440] {
            for mouth in [good, StripCrop.usualMouth] {
                let frame: CGRect = StripCrop.heroFrame(image: image, mouth: mouth, strip: CGSize(width: width, height: 150),
                                                        share: HeroStyle.paper.share(SmileLook()), middleX: HeroStyle.paper.middleX)
                let hint = "\(width), \(mouth)"
                XCTAssertTrue(PaperName.fits(mouthLeft: frame.minX + mouth.minX * frame.width, height: 150), hint)
                XCTAssertLessThanOrEqual(PaperName.left + PaperName.width, frame.minX + 0.28 * frame.width + 1, hint)
            }
        }
        XCTAssertFalse(PaperName.fits(mouthLeft: 40, height: 150))
        XCTAssertFalse(PaperName.fits(mouthLeft: 90, height: 60), "kein Platz über dem Datum")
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
