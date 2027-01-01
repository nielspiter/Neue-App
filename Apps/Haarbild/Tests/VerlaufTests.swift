import XCTest
import SwiftData
import UIKit
import PhotoCore
import PhotoCoreShared
@testable import Haarbild

/// Urteil je Bereich, Naht, Vergleich, Termine, Erinnerungen, Sprache und Bericht.
@MainActor
final class VerlaufTests: XCTestCase {
    private let calendar = Calendar.current

    private func analysis(_ density: Double = 6, comparable: String = "yes") -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3,
                     densityIndex: density,
                     zones: HairZone.allCases.map { ZoneRating(zone: $0.rawValue, density: density, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: comparable, comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "")
    }

    private func day(_ offset: Int, from date: Date = .now) -> Date {
        calendar.date(byAdding: .day, value: offset, to: date) ?? date
    }

    private func photo() -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 30, height: 40)).image { context in
            UIColor.brown.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 30, height: 40))
        }.jpegData(compressionQuality: 0.8) ?? Data([1])
    }

    private func check(_ offset: Int, _ density: Double = 6, comparable: String = "yes", zones: Int = 3) -> HairCheck {
        HairCheck(date: day(offset), photo: photo(), extraPhotos: (1..<max(zones, 1)).map { _ in photo() },
                  analysis: analysis(density, comparable: comparable))
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    private func plan(_ values: [String: String] = [:], start: Date = .now) -> HairPlan {
        HairPlan.make(from: OnboardingAnswers(values: values), now: start)
    }

    // MARK: Urteil je Bereich

    /// Auswertung mit eigener Dichte je Bereich.
    private func rated(_ hairline: Double, _ top: Double, _ crown: Double) -> HairAnalysis {
        var result = analysis()
        result.zones = [ZoneRating(zone: "hairline", density: hairline, comment: ""),
                        ZoneRating(zone: "top", density: top, comment: ""),
                        ZoneRating(zone: "crown", density: crown, comment: "")]
        return result
    }

    func testAClearChangeInOneZoneIsReported() {
        let before = rated(7, 7, 7)
        let thinner = HairMath.change(from: before, to: rated(4, 7, 7))
        XCTAssertEqual(thinner.verdict, .thinner, "im Durchschnitt nur minus 1,0: Früher hieß das „kein Unterschied“")
        XCTAssertEqual(thinner.zone, .hairline)
        XCTAssertEqual(thinner.trends, [.hairline: .down, .top: .stable, .crown: .stable])
        XCTAssertEqual(HairMath.verdict(from: before, to: rated(4, 7, 7)), .thinner)
        XCTAssertTrue(thinner.title.contains(HairZone.hairline.title), "der Satz nennt den Bereich")

        let denser = HairMath.change(from: rated(7, 7, 4), to: before)
        XCTAssertEqual(denser.verdict, .denser)
        XCTAssertEqual(denser.zone, .crown)
    }

    func testOppositeChangesDoNotCancelOut() {
        let before = rated(6, 6, 6)
        XCTAssertEqual(HairMath.change(from: before, to: rated(4, 9, 6)).zone, .top, "die stärkste Veränderung wird genannt")
        XCTAssertEqual(HairMath.change(from: before, to: rated(4, 9, 6)).verdict, .denser)
        let tie = HairMath.change(from: before, to: rated(8, 6, 4))
        XCTAssertEqual(tie.verdict, .thinner, "bei Gleichstand geht „lichter“ vor")
        XCTAssertEqual(tie.zone, .crown)
        XCTAssertEqual(tie.trends[.hairline], .up, "die andere Richtung steht weiter am Bereich")
    }

    func testSameChangeEverywhereNamesNoZone() {
        let all = HairMath.change(from: rated(7, 7, 7), to: rated(5, 4, 5))
        XCTAssertEqual(all.verdict, .thinner)
        XCTAssertNil(all.zone)
        XCTAssertEqual(all.title, T("verdict.thinner"))
    }

    func testSmallDifferencesStayUnchanged() {
        let noise = HairMath.change(from: rated(6, 6, 6), to: rated(4.6, 7.4, 6))
        XCTAssertEqual(noise.verdict, .unchanged)
        XCTAssertNil(noise.zone)
        XCTAssertEqual(HairMath.trend(6.6 - 5.1), .up, "ein Rechenrest unter 1,5 ändert das Urteil nicht")
        XCTAssertEqual(HairMath.trend(5.1 - 6.6), .down)
        XCTAssertEqual(HairMath.trend(1.49), .stable)
    }

    func testZonesNotInBothPhotosDoNotCount() {
        var hairlineOnly = rated(6, 6, 6)
        hairlineOnly.zones = [ZoneRating(zone: "hairline", density: 3, comment: "")]
        let change = HairMath.change(from: rated(6, 6, 6), to: hairlineOnly)
        XCTAssertEqual(change.verdict, .thinner)
        XCTAssertEqual(change.zone, .hairline)
        XCTAssertNil(change.trends[.top])
        var crownOnly = hairlineOnly
        crownOnly.zones = [ZoneRating(zone: "crown", density: 3, comment: "")]
        XCTAssertEqual(HairMath.verdict(from: hairlineOnly, to: crownOnly), .notComparable, "kein gemeinsamer Bereich")
    }

    /// Titel und Stufe dürfen sich nicht widersprechen: Ändert sich nur ein Bereich, wechselt auch nur dessen Stufe.
    func testShownLevelFollowsTheSingleZone() {
        // Vier Checks: Erst der zweite passende in Folge bestätigt die Veränderung.
        let entries = [(-90, 7.0), (-60, 7), (-30, 4), (0, 4)].map {
            HairMath.LevelEntry(date: day($0.0), analysis: rated($0.1, 7, 7), counts: true)
        }
        XCTAssertEqual(HairMath.heldLevels(entries), [
            [.hairline: .medium, .top: .medium, .crown: .medium],
            [.hairline: .medium, .top: .medium, .crown: .medium],
            [.hairline: .medium, .top: .medium, .crown: .medium],
            [.hairline: .thin, .top: .medium, .crown: .medium]
        ])
    }

    /// Langsames Zurückgehen: Von Check zu Check fällt es nicht auf, über den ganzen Zeitraum schon.
    func testSlowLossShowsOverTheWholePeriod() {
        let steps = [rated(7, 7, 7), rated(6, 7, 7), rated(5, 7, 7)]
        XCTAssertEqual(HairMath.verdict(from: steps[0], to: steps[1]), .unchanged)
        XCTAssertEqual(HairMath.verdict(from: steps[1], to: steps[2]), .unchanged)
        let whole = HairMath.change(from: steps[0], to: steps[2])
        XCTAssertEqual(whole.zone, .hairline)
        XCTAssertEqual(HairWords.overall(whole, from: day(-56), to: day(0)), T("verdict.zone.thinner", HairZone.hairline.title))
        let calm = HairMath.change(from: steps[0], to: steps[1])
        XCTAssertEqual(HairWords.overall(calm, from: day(-56), to: day(0)), T("timeline.title", HairWords.number(8, feminine: true)))
    }

    func testNoteUnderAZone() {
        XCTAssertNil(HairWords.note(old: .thin, new: .thin, trend: nil), "ohne Vergleich keine Aussage")
        XCTAssertEqual(HairWords.note(old: .medium, new: .thin, trend: .down), T("zone.before", DensityLevel.medium.title))
        XCTAssertEqual(HairWords.note(old: .thin, new: .thin, trend: .down), T("zone.thinner"))
        XCTAssertEqual(HairWords.note(old: .thin, new: .thin, trend: .stable), T("zone.same"))
    }

    func testNumbersAsWords() {
        XCTAssertEqual(HairWords.number(4, language: "de"), "vier")
        XCTAssertEqual(HairWords.number(8, language: "en"), "eight")
        XCTAssertEqual(HairWords.number(2, feminine: true, language: "pt"), "duas")
        XCTAssertEqual(HairWords.number(4, language: "pl"), "4")
        XCTAssertEqual(HairWords.number(13, language: "de"), "13")
    }

    // MARK: Naht und Streifen

    func testEveryCropFillsItsFrame() {
        let photos = [CGSize(width: 300, height: 400), CGSize(width: 900, height: 1200), CGSize(width: 400, height: 300)]
        let frames = [CGSize(width: 393, height: 470), CGSize(width: 48, height: 212), CGSize(width: 118, height: 72), CGSize(width: 353, height: 90)]
        for zone in HairZone.allCases {
            for crop in [zone.strip, zone.tile, zone.thumb, zone.wide] {
                for photo in photos {
                    for frame in frames {
                        let rect = SeamMath.imageRect(image: photo, crop: crop, in: frame)
                        XCTAssertLessThanOrEqual(rect.minX, 0.01)
                        XCTAssertLessThanOrEqual(rect.minY, 0.01)
                        XCTAssertGreaterThanOrEqual(rect.maxX, frame.width - 0.01)
                        XCTAssertGreaterThanOrEqual(rect.maxY, frame.height - 0.01)
                        XCTAssertEqual(rect.width / rect.height, photo.width / photo.height, accuracy: 0.001, "nichts wird verzerrt")
                    }
                }
            }
        }
        XCTAssertEqual(SeamMath.imageRect(image: .zero, crop: HairZone.top.wide, in: frames[0]), .zero)
    }

    /// Drei Checks einer Beispielreihe sind drei verschiedene Fotos.
    @MainActor func testSampleSeriesNeverRepeatsAPhoto() {
        for zone in HairZone.allCases {
            for steady in [true, false] {
                let photos = (0...2).map { DemoArt.hair(zone: zone, step: $0, steady: steady).pngData() }
                XCTAssertFalse(photos.contains(nil))
                XCTAssertEqual(Set(photos).count, 3, zone.rawValue)
            }
        }
    }

    /// Frei gewählte Checks: „wie zuletzt“ stimmt dort nicht, wenn das ältere nicht das letzte Foto ist.
    func testPairNeverSaysAsBefore() {
        XCTAssertEqual(HairWords.pairChange(old: .medium, new: .medium, trend: .stable), T("zone.unchanged"))
        XCTAssertEqual(HairWords.pairChange(old: .medium, new: .thin, trend: .down), T("zone.thinner"))
        XCTAssertNil(HairWords.pairChange(old: nil, new: .thin, trend: .stable))
        XCTAssertEqual(DensityLevel.medium.label, T("level.medium.label"))
    }

    func testEveryZoneHasAnOutlineForEmptyPlaces() {
        for zone in HairZone.allCases { XCTAssertFalse(HeadOutline.path(zone).isEmpty) }
    }

    func testSeamStaysInReach() {
        XCTAssertEqual(SeamMath.clamp(-1), 0.08)
        XCTAssertEqual(SeamMath.clamp(0.5), 0.5)
        XCTAssertEqual(SeamMath.clamp(2), 0.92)
    }

    /// Kamera-Vorlage: links das alte Foto, rechts durchsichtig für das Kamerabild.
    func testTemplateIsClearOnTheRight() throws {
        let photo = try XCTUnwrap(UIImage(data: self.photo()))
        let template = SeamTemplate.image(from: photo, date: .now)
        XCTAssertEqual(template.size.width, photo.size.width * photo.scale)
        XCTAssertGreaterThan(try alpha(of: template, x: 0.1, y: 0.8), 250)
        XCTAssertLessThan(try alpha(of: template, x: 0.9, y: 0.8), 5)
    }

    private func alpha(of image: UIImage, x: CGFloat, y: CGFloat) throws -> UInt8 {
        let source = try XCTUnwrap(image.cgImage)
        let context = try XCTUnwrap(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                              space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        let width = CGFloat(source.width), height = CGFloat(source.height)
        context.draw(source, in: CGRect(x: -(width * x).rounded(.down), y: -(height * (1 - y)).rounded(.down), width: width, height: height))
        let bytes = try XCTUnwrap(context.data)
        return bytes.load(fromByteOffset: 3, as: UInt8.self)
    }

    func testLevelTextNamesTheDirection() {
        XCTAssertEqual(AppRecipe.levelText(LevelReading(gravityX: 0, y: -1, z: 0)), T("scan.level.ok"))
        let one = LevelReading(gravityX: 0.09, y: -0.99, z: 0), other = LevelReading(gravityX: -0.09, y: -0.99, z: 0)
        XCTAssertGreaterThan(one.roll, other.roll)
        XCTAssertEqual(AppRecipe.levelText(LevelReading(gravityX: 0, y: -1, z: 0), ready: "bereit"), "bereit")
        XCTAssertEqual(AppRecipe.levelText(one), T("scan.level.left", Int(one.deviation.rounded())))
        XCTAssertEqual(AppRecipe.levelText(other), T("scan.level.right", Int(other.deviation.rounded())))
    }

    // MARK: Urteil und Vergleich

    func testStoryNeverComparesACheckWithItself() throws {
        let (container, context) = try store()
        let only = check(-1)
        context.insert(only)
        let story = try XCTUnwrap(HairMath.story(of: only, in: [only]))
        XCTAssertEqual(story.verdict, .first)
        XCTAssertNil(story.previousDate)
        XCTAssertTrue(story.previous.isEmpty)
        withExtendedLifetime(container) {}
    }

    func testStoryNamesTheChangeAndTheCheckBefore() throws {
        let (container, context) = try store()
        let first = check(-120, 4), calm = check(-90, 4), rise = check(-60, 7), second = check(-30, 7)
        let all = [second, rise, calm, first]
        all.forEach { context.insert($0) }
        let open = try XCTUnwrap(HairMath.story(of: rise, in: all))
        XCTAssertEqual(open.verdict, .pending, "ein einzelner Check bestätigt noch nichts")
        XCTAssertEqual(open.levels[.hairline], .thin)
        let story = try XCTUnwrap(HairMath.story(of: second, in: all))
        XCTAssertEqual(story.verdict, .denser)
        XCTAssertEqual(story.previousDate, first.date, "verglichen wird mit dem Startbild")
        XCTAssertEqual(story.previous[.hairline], .thin)
        XCTAssertEqual(story.levels[.hairline], .medium)

        let fresh = HairMath.story(new: analysis(4.2), date: .now, history: [first, calm])
        XCTAssertEqual(fresh.verdict, .unchanged)
        XCTAssertEqual(fresh.previousDate, calm.date)

        // Nicht vergleichbare Fotos dürfen keine Veränderung zeigen.
        let wet = HairMath.story(new: analysis(2, comparable: "no"), date: .now, history: [first, second])
        XCTAssertEqual(wet.verdict, .notComparable)
        XCTAssertTrue(wet.previous.isEmpty)
        withExtendedLifetime(container) {}
    }

    func testComparePairIsOldestAndNewestOfOneZone() throws {
        let (container, context) = try store()
        let a = check(-90), b = check(-60, zones: 1), c = check(-30), wet = check(-1, comparable: "no")
        [a, b, c, wet].forEach { context.insert($0) }
        XCTAssertNil(HairMath.comparePair([a], zone: .hairline))
        let hairline = try XCTUnwrap(HairMath.comparePair([c, wet, a, b], zone: .hairline))
        XCTAssertTrue(hairline.before === a && hairline.after === c, "nicht vergleichbare Fotos sind nicht der Vorschlag")
        XCTAssertNil(HairMath.comparePair([a, b], zone: .crown), "nur ein Foto vom Wirbel")
        withExtendedLifetime(container) {}
    }

    func testImportedPhotosDoNotMoveTheNextCheck() throws {
        let (container, context) = try store()
        let real = check(-20)
        let imported = HairCheck(importedOn: day(-2), photos: [.hairline: photo()])
        [real, imported].forEach { context.insert($0) }
        XCTAssertTrue(HairMath.lastCheck([imported, real]) === real)
        XCTAssertNil(HairMath.lastCheck([imported]))
        withExtendedLifetime(container) {}
    }

    // MARK: Plan und Termine

    func testNewAnswersKeepStartRhythmAndSuggestions() {
        var old = plan(["washes": "3"], start: day(-50))
        old.rhythmWeeks = 6
        old.adopt([CareSuggestion(title: "Neu", detail: "d", reason: "", frequency: "weekly")])
        let kept = plan(["washes": "5", "hairType": "curly"]).keeping(old)
        XCTAssertEqual(kept.startDate, old.startDate)
        XCTAssertEqual(kept.rhythmWeeks, 6)
        XCTAssertEqual(kept.washesPerWeek, 5)
        XCTAssertEqual(kept.routine.filter(\.fromCheck).map(\.title), ["Neu"])
        XCTAssertLessThanOrEqual(kept.routine.count, HairPlan.maxRoutine)
    }

    func testANewHalfYearFollowsTheFirst() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let p = plan(start: start)
        XCTAssertEqual(p.currentDates(now: start), p.checkDates)
        XCTAssertEqual(p.currentDates(now: day(168, from: start)), p.checkDates, "der letzte Termin gehört noch dazu")
        let next = p.currentDates(now: day(170, from: start))
        XCTAssertEqual(next.first, p.checkDates.last)
        XCTAssertEqual(next.count, 7)
        XCTAssertGreaterThan(p.currentEnd(now: day(400, from: start)), day(400, from: start))
    }

    func testHalfYearHasOneSlotPerDate() throws {
        let (container, context) = try store()
        let start = day(-56)
        let first = check(-56), later = check(-27), wet = check(-1, comparable: "no")
        let imported = HairCheck(importedOn: day(-55), photos: [.hairline: photo()])
        [first, later, wet, imported].forEach { context.insert($0) }
        let empty = HalfYear(plan: plan(start: start), checks: [], now: .now)
        XCTAssertEqual(empty.dates.count, 7)
        XCTAssertEqual(empty.done, 0)
        let half = HalfYear(plan: plan(start: start), checks: [wet, later, imported, first], now: .now)
        XCTAssertTrue(half.checks[0] === first, "eingelesene Fotos füllen keinen Termin")
        XCTAssertTrue(half.checks[1] === later, "einen Tag später zählt auch")
        XCTAssertNil(half.checks[2], "ein nicht vergleichbarer Check bekommt keinen Streifen")
        XCTAssertEqual(half.done, 2)
        XCTAssertEqual(half.open, 5)
        withExtendedLifetime(container) {}
    }

    /// Eine Gegenprobe nach wenigen Tagen füllt keinen neuen Termin: Streifen und „x von 7“ zählen gleich.
    func testStripsCountLikeTheHalfYear() throws {
        let (container, context) = try store()
        let p = plan(start: day(-58))
        let first = check(-58), probe = check(-54), second = check(-30), third = check(-2)
        [first, probe, second, third].forEach { context.insert($0) }
        let places = HairMath.perPlace([first, probe, second, third], plan: p)
        XCTAssertEqual(places.map(\.id), [probe.id, second.id, third.id])
        XCTAssertEqual(places.count, HalfYear(plan: p, checks: [first, probe, second, third], now: .now).done)
        XCTAssertEqual(HairMath.strips([first, probe], plan: p).count, 2, "vor dem zweiten Termin stehen beide Fotos da")
        XCTAssertEqual(HairMath.perPlace([first, probe], plan: nil).count, 2)
        withExtendedLifetime(container) {}
    }

    func testPlaceBeginsOneWeekBeforeTheDate() {
        let p = plan(start: day(0))
        XCTAssertEqual([0, 20, 21, 28, 48, 49].map { p.place(of: day($0)) }, [0, 0, 1, 1, 1, 2])
    }

    func testCareIsCountedFromPhotoToPhoto() throws {
        let (container, context) = try store()
        let logs = [-10, -5, -5, -1].map { CareLog(date: day($0), itemID: "a") }
        logs.forEach { context.insert($0) }
        XCTAssertEqual(HairMath.careCount(logs, from: day(-11), to: day(-3)), 3)
        XCTAssertEqual(HairMath.careCount(logs, from: day(-3), to: day(0)), 1)
        withExtendedLifetime(container) {}
    }

    // MARK: Fragen

    func testNothingYetReplacesOtherAnswers() {
        let options = [OnboardingOption("a", title: "A"), OnboardingOption("b", title: "B"), OnboardingOption("n", title: "N", isExclusive: true)]
        XCTAssertEqual(HairQuestions.toggled(options[1], in: options, chosen: ["a"]), "a,b")
        XCTAssertEqual(HairQuestions.toggled(options[2], in: options, chosen: ["a", "b"]), "n")
        XCTAssertEqual(HairQuestions.toggled(options[0], in: options, chosen: ["n"]), "a")
        XCTAssertNil(HairQuestions.toggled(options[0], in: options, chosen: ["a"]))
    }

    func testMissedDatesAreNotOpenAnyMore() {
        // Termine heute vor 8 und vor 4 Wochen, heute und später: Die ersten beiden sind vorbei.
        XCTAssertEqual(HalfYear(plan: plan(start: day(-56)), checks: [], now: .now).open, 5)
    }

    func testBandShowsTheHairlineWhenTheWantedZoneHasNoPhoto() throws {
        let (container, context) = try store()
        let hairlineOnly = check(0, zones: 1)
        context.insert(hairlineOnly)
        let half = HalfYear(plan: plan(["concern": "crown"]), checks: [hairlineOnly], now: .now)
        XCTAssertEqual(half.zone(preferring: .crown), .hairline)
        XCTAssertNotNil(half.images(.hairline)[0])
        withExtendedLifetime(container) {}
    }

    func testFocusZoneFollowsTheConcern() {
        XCTAssertEqual(plan(["concern": "crown"]).focusZone, .crown)
        XCTAssertEqual(plan(["concern": "part"]).focusZone, .top)
        XCTAssertEqual(plan(["concern": "temples"]).focusZone, .hairline)
        XCTAssertEqual(plan().focusZone, .hairline)
    }

    func testCareStartsWithDailyStepsAndEndsWithDoneOnes() throws {
        let (container, context) = try store()
        let log = CareLog(itemID: "a")
        context.insert(log)
        func item(_ id: String, _ times: Int) -> CareItem { CareItem(id: id, title: id, detail: "", timesPerWeek: times) }
        let routine = [item("a", 1), item("b", 3), item("c", 7)]
        XCTAssertEqual(HairMath.careOrder(routine, logs: []).map(\.id), ["c", "a", "b"])
        XCTAssertEqual(HairMath.careOrder(routine, logs: [log]).map(\.id), ["c", "b", "a"])
        withExtendedLifetime(container) {}
    }

    // MARK: Erinnerungen

    func testCheckReminderIsInTheMorningOfTheNextCheck() throws {
        let last = try XCTUnwrap(calendar.date(bySettingHour: 20, minute: 30, second: 0, of: .now))
        let p = plan()
        let date = try XCTUnwrap(CheckReminder.date(plan: p, lastCheck: last, now: last))
        XCTAssertEqual(calendar.component(.hour, from: date), 10)
        XCTAssertEqual(HairMath.daysUntil(date, now: last), 28)
        XCTAssertNil(CheckReminder.date(plan: p, lastCheck: nil))
        XCTAssertNil(CheckReminder.date(plan: nil, lastCheck: last))
        XCTAssertNil(CheckReminder.date(plan: p, lastCheck: day(-40)), "kein Termin in der Vergangenheit")
    }

    func testCareReminderSkipsTodayWhenDone() throws {
        let noon = try XCTUnwrap(calendar.date(bySettingHour: 12, minute: 0, second: 0, of: .now))
        let open = CareReminder.evenings(doneToday: false, now: noon)
        XCTAssertEqual(open.map(\.0), Array(0..<7))
        XCTAssertTrue(open.allSatisfy { calendar.component(.hour, from: $0.1) == 21 })
        XCTAssertEqual(CareReminder.evenings(doneToday: true, now: noon).map(\.0), Array(1..<7))
        let late = try XCTUnwrap(calendar.date(bySettingHour: 22, minute: 0, second: 0, of: .now))
        XCTAssertEqual(CareReminder.evenings(doneToday: false, now: late).first?.0, 1)
    }

    // MARK: Löschen, Bericht, Nachfragen

    func testDeleteAllResetsTheReminderSwitches() throws {
        let name = "haarbild.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(false, forKey: CheckReminder.enabledKey)
        defaults.set(true, forKey: CareReminder.enabledKey)
        defaults.set("fr", forKey: AppLang.key)
        defaults.set(true, forKey: Welcome.seenKey)
        LocalData.clearSettings(defaults)
        XCTAssertNil(defaults.object(forKey: Welcome.seenKey), "nach dem Löschen beginnt es wieder mit der Begrüßung")
        XCTAssertNil(defaults.object(forKey: CheckReminder.enabledKey))
        XCTAssertNil(defaults.object(forKey: CareReminder.enabledKey))
        XCTAssertEqual(defaults.string(forKey: AppLang.key), "fr", "die Sprache bleibt")
    }

    func testReportHasRoomForEveryCheckAndNote() {
        for checks in 1...15 {
            for treatments in [0, 3, 10, 11, 60] {
                let pages = HairReport.pages(checks: checks, treatments: treatments)
                XCTAssertEqual(pages.flatMap { Array($0.checks) }, Array(0..<checks))
                XCTAssertEqual(pages.flatMap { Array($0.treatments) }, Array(0..<treatments))
                XCTAssertEqual(pages.filter(\.isFirst).count, 1)
            }
        }
    }

    func testReportIsWrittenAndCleanedUp() throws {
        let (container, context) = try store()
        let checks = [check(-60), check(-30), check(-1)]
        checks.forEach { context.insert($0) }
        XCTAssertNil(HairReport.makePDF(checks: [], treatments: []))
        let url = try XCTUnwrap(HairReport.makePDF(checks: checks, treatments: []))
        let document = try XCTUnwrap(CGPDFDocument(url as CFURL))
        XCTAssertEqual(document.numberOfPages, 2)
        HairReport.removeOldFiles()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path), "Berichte mit Fotos bleiben nicht liegen")
        withExtendedLifetime(container) {}
    }

    /// Voller Speicher: Eine angefangene Datei geht nicht als Bericht hinaus.
    func testHalfWrittenReportIsNotShared() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("halb-\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertFalse(HairReport.isComplete(url, pages: 1))
        try Data("%PDF-1.3".utf8).write(to: url)
        XCTAssertFalse(HairReport.isComplete(url, pages: 1))
    }

    func testAskSheetSendsOnlyWhatWasTyped() {
        XCTAssertTrue(AskSheet.additions(question: "  ", fact: "\n").isEmpty)
        let sent = AskSheet.additions(question: " Schuppen? ", fact: "")
        XCTAssertEqual(Array(sent.values), ["Schuppen?"])
        XCTAssertEqual(AskSheet.additions(question: "a", fact: "b").count, 2)
    }

    func testSteadyBadgeNeedsNoThinnerZone() {
        XCTAssertFalse(Achievements.isSteady(from: [:], to: [:]))
        XCTAssertFalse(Achievements.isSteady(from: [.top: .thin], to: [.crown: .dense]), "keine gemeinsame Zone")
        XCTAssertTrue(Achievements.isSteady(from: [.top: .thin, .crown: .dense], to: [.top: .medium]))
        XCTAssertFalse(Achievements.isSteady(from: [.top: .medium, .crown: .thin], to: [.top: .thin, .crown: .dense]))
    }

    // MARK: Seitenende und Skala

    func testFirstScreenEndsWithAWholeRow() {
        let cut = PageStack.tops(heights: [400, 60, 60, 80], fold: 500, maxGap: 96)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560], "die angeschnittene Zeile beginnt erst unter dem Rand")
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(PageStack.tops(heights: [300, 400], fold: 500, maxGap: 96).tops, [0, 300], "keine große Lücke")
        XCTAssertEqual(PageStack.tops(heights: [400, 90], fold: 500, maxGap: 96).tops, [0, 400])
        XCTAssertEqual(PageStack.tops(heights: [490, 90], fold: nil, maxGap: 96).tops, [0, 490])
    }

    func testScaleHasThreeSteps() {
        XCTAssertEqual(DensityLevel.allCases.map(\.filledSteps), [0, 1, 2, 3])
        XCTAssertEqual(HairWords.change(old: .medium, new: .thin, trend: .down), T("zone.thinner"))
        XCTAssertNil(HairWords.change(old: nil, new: .thin, trend: .stable))
    }

    // MARK: Kamera

    func testCameraHasATemplateForEveryShotAndNoQuestionField() throws {
        let (container, context) = try store()
        let hairlineOnly = check(-30, zones: 1)
        context.insert(hairlineOnly)
        let config = AppRecipe.scanConfig(plan: nil, previous: nil)
        XCTAssertNil(config.descriptionPrompt)
        XCTAssertEqual(config.referenceImages.count, 1 + config.extraShots.count)
        let own = AppRecipe.templates(hairlineOnly)
        XCTAssertEqual(own.count, 3, "eigenes Foto, danach gezeichnete Umrisse")
        withExtendedLifetime(container) {}
    }

    // MARK: Sprache und Widget

    func testEveryLanguageHasEveryText() throws {
        let german = try strings("de")
        for code in AppLang.codes {
            let table = try strings(code)
            XCTAssertEqual(Set(table.keys), Set(german.keys), code)
            XCTAssertFalse(table.values.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }, code)
        }
    }

    private func strings(_ code: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    func testLanguageSwitchAndSingular() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer {
            UserDefaults.standard.set(before, forKey: AppLang.key)
            AppLang.applyToCore()
        }
        AppLang.choose("pl")
        XCTAssertEqual(T("tab.today"), "Dziś")
        AppLang.choose("de")
        XCTAssertEqual(T("tab.today"), "Heute")
        XCTAssertEqual(T("timeline.weeks", 1), "Dazwischen liegt 1 Woche.")
        XCTAssertEqual(T("timeline.weeks", 4), "Dazwischen liegen 4 Wochen.")
        XCTAssertEqual(T("today.all", 1), "Alle 1", "ohne eigene Einzahl bleibt der Text")
        XCTAssertEqual(T("free.count", 1, 3), "1 von 3 Gratis-Checks")
        let wash = HairPlan.baseRoutine(hairType: "straight", washes: 1, concern: "top", currentCare: [], sex: .male)
        AppLang.choose("en")
        XCTAssertEqual(wash.first?.shownTitle, "Scalp massage", "die Grund-Routine folgt der Sprache")
    }

    func testWidgetFollowsTheLanguageAndClears() {
        let store = HairWidget.store
        let before = store.string(HairWidget.Key.language)
        defer { store.set(before, for: HairWidget.Key.language) }
        HairWidget.shareLanguage("nl")
        // Ohne App-Gruppe (unsignierter Testlauf) gibt es keine Ablage; dann ist hier nichts zu prüfen.
        guard store.string(HairWidget.Key.language) != nil else { return }
        XCTAssertEqual(store.string(HairWidget.Key.language), "nl")
        HairWidgetValues(nextCheck: day(3), routineDone: 1, routineTotal: 2).write(to: store)
        XCTAssertEqual(HairWidgetValues.read(from: store)?.daysLeft(), 3)
        HairWidgetValues.clear(store)
        XCTAssertNil(HairWidgetValues.read(from: store))
    }
}
