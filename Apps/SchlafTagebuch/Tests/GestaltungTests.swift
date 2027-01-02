import SwiftUI
import XCTest
@testable import SchlafTagebuch

/// Neue Gestaltung zum Vergleichen: Schalter nur in Testversionen, Maße der drei Bilder.
@MainActor
final class GestaltungTests: XCTestCase {
    /// Fläche ohne Statusleiste und Menü: iPhone SE, 16, Air, Pro Max.
    private let screens = [CGSize(width: 375, height: 597), CGSize(width: 393, height: 708), CGSize(width: 420, height: 760),
                           CGSize(width: 440, height: 810)]

    func testTheSwitchNeverShowsInTheStore() {
        XCTAssertFalse(LookVariant.isSwitchable(receipt: "receipt", isDebug: false, isOffered: true), "App Store")
        XCTAssertFalse(LookVariant.isSwitchable(receipt: nil, isDebug: false, isOffered: true))
        XCTAssertTrue(LookVariant.isSwitchable(receipt: "sandboxReceipt", isDebug: false, isOffered: true), "TestFlight")
        XCTAssertFalse(LookVariant.isSwitchable(receipt: "sandboxReceipt", isDebug: true, isOffered: false), "Vor dem Einreichen abgeschaltet")
        XCTAssertEqual(LookVariant.make("bold", isSwitchable: true), .bold)
        XCTAssertEqual(LookVariant.make("bold", isSwitchable: false), .classic, "Auch ein gespeicherter Wert gilt im Store nicht")
        XCTAssertEqual(LookVariant.make("", isSwitchable: true), .classic, "Bisher ist Standard")
        XCTAssertEqual(LookVariant.make("anders", isSwitchable: true), .classic)
    }

    func testThePhotoCoversTheSky() {
        for size in screens {
            for horizon in [240, size.height * 0.69, size.height + 60] {
                let height = DawnPicture<EmptyView>.photoHeight(width: size.width, horizon: horizon)
                XCTAssertGreaterThanOrEqual(height * Valley.horizon / Valley.photo.height, horizon, "Himmel bis oben")
                XCTAssertGreaterThanOrEqual(height * Valley.photo.width / Valley.photo.height, size.width - 0.01, "Bis zu beiden Rändern")
            }
        }
    }

    func testTheSunIsALargeButtonBelowTheText() {
        for size in screens {
            for text in [CGFloat(190), 235, 330] {
                let plan = DawnNight.make(size: size, text: text, ground: 54, isSet: false, isBig: false)
                let top = plan.horizon - plan.lift - plan.radius
                XCTAssertGreaterThanOrEqual(top, text + 39.9, "Die Sonne berührt die Schrift nicht")
                XCTAssertGreaterThanOrEqual(plan.radius, 83.9, "Immer eine große Tippfläche")
                XCTAssertLessThan(plan.radius * 2, size.width)
            }
        }
        let air = DawnNight.make(size: screens[2], text: 240, ground: 54, isSet: false, isBig: false)
        XCTAssertEqual(air.radius, 150, accuracy: 1, "Wie in der Vorlage")
        XCTAssertEqual(air.horizon, 524, accuracy: 2)
        XCTAssertEqual(air.below, air.hill + 54, accuracy: 0.01, "Das Bild endet über den beiden Wegen")
        XCTAssertGreaterThan(air.hill, 90)
        XCTAssertEqual(Double(air.lift + air.radius), 2 * Double(air.radius) * DawnNight.visible, accuracy: 0.01, "Tippfläche = sichtbare Sonne")
    }

    // MARK: Tagebuch

    func testTheDiarySunStaysBelowTheTextAndHigherIsBetter() {
        for size in screens {
            for text in [CGFloat(118), 156, 190, 420] {
                var tops: [CGFloat] = []
                let horizons = Set((0...5).map { DiarySky.make(size: size, text: text, ground: 260, feeling: $0, isBig: false).horizon })
                XCTAssertEqual(horizons.count, 1, "Beim Wählen einer anderen Nacht bleibt der Horizont stehen")
                for feeling in 1...5 {
                    let plan = DiarySky.make(size: size, text: text, ground: 260, feeling: feeling, isBig: false)
                    XCTAssertGreaterThanOrEqual(plan.horizon - plan.lift - plan.radius, text + 11.9, "Unter der Schrift")
                    XCTAssertGreaterThanOrEqual(plan.radius, 59.9)
                    XCTAssertGreaterThan(plan.wordLift, 0, "Das Wort steht über dem Kamm")
                    XCTAssertGreaterThanOrEqual(plan.wordWidth, 40)
                    tops.append(plan.lift + plan.radius)
                }
                // Ist es sehr eng, reichen mehrere Stufen gleich hoch, nie eine bessere tiefer.
                for (low, high) in zip(tops, tops.dropFirst()) { XCTAssertGreaterThanOrEqual(high, low - 0.01, "Je besser, desto höher") }
            }
        }
    }

    func testTheDiaryLooksLikeTheDraft() {
        let air = DiarySky.make(size: screens[2], text: 156, ground: 270, feeling: 4, isBig: false)
        XCTAssertEqual(air.radius, 122, accuracy: 2)
        XCTAssertTrue(air.holdsWord)
        XCTAssertLessThanOrEqual(air.horizon + air.hill + 270, screens[2].height, "Alles im ersten Bild")
        let small = DiarySky.make(size: screens[0], text: 118, ground: 180, feeling: 4, isBig: false)
        XCTAssertEqual(small.radius, 104, accuracy: 1, "Der freie Platz gehört der Sonne")
        XCTAssertLessThanOrEqual(small.horizon + small.hill + 180, screens[0].height)
        XCTAssertFalse(DiarySky.make(size: screens[2], text: 156, ground: 270, feeling: 1, isBig: false).holdsWord, "„Schlecht“ steht über der flachen Sonne")
    }

    /// Das Datum wird kürzer, statt umzubrechen; die Höhe der Sonnen ist immer erklärt; Plus steht beim Vergleich, nicht im Tagebuch.
    func testTheDiaryExplainsItselfBriefly() throws {
        let titles = DiaryDay.titles(Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertGreaterThanOrEqual(titles.count, 2)
        for (long, short) in zip(titles, titles.dropFirst()) { XCTAssertLessThan(short.count, long.count) }
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views")
        let page = try String(contentsOf: views.appendingPathComponent("DiarySky.swift"), encoding: .utf8)
        XCTAssertTrue(page.contains("Text(T(\"diary.legend\"))"))
        XCTAssertFalse(page.contains("explainsUntil"), "nicht nur am Anfang")
        XCTAssertFalse(page.contains("diary.compare"))
        let trend = try String(contentsOf: views.appendingPathComponent("TrendView.swift"), encoding: .utf8)
        XCTAssertTrue(trend.contains("if isBold, let wait = comparisonWait { footnote(wait) }"))
        XCTAssertEqual(DiaryView.waitText(1), T("diary.compare.in.one"))
        XCTAssertEqual(DiaryView.waitText(3), T("diary.compare.in", 3))
    }

    func testTheDiaryWeekEndsToday() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        // Über die Zeitumstellung hinweg.
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 27, hour: 9)))
        let days = DiaryDay.week(today: today, calendar: calendar)
        XCTAssertEqual(days.map { calendar.component(.day, from: $0) }, [21, 22, 23, 24, 25, 26, 27])
        XCTAssertEqual(DiaryDay.shown(nil, days: [days[2], days[5]]), days[5], "Ohne Wahl die jüngste Nacht")
        XCTAssertEqual(DiaryDay.shown(days[2], days: [days[2], days[5]]), days[2])
        XCTAssertEqual(DiaryDay.shown(days[0], days: [days[5]]), days[5], "Gelöscht: wieder die jüngste")
        XCTAssertNil(DiaryDay.shown(days[0], days: []))
    }

    func testTheDiaryLineSaysOnlyWhatIsEntered() throws {
        let night = Night(bedtime: Date(timeIntervalSince1970: 1_800_000_000), notes: [.sport])
        night.getUp(at: night.bedtime.addingTimeInterval(8 * 3600))
        XCTAssertTrue(DiaryDay.detail(night).hasSuffix(T("diary.sky.evening", EveningNote.sport.title)))
        night.notes = [.sport, try XCTUnwrap(EveningNote(own: "Tee"))]
        XCTAssertTrue(DiaryDay.detail(night).hasSuffix("Tee"), "Eigene Notizen ohne „am Abend“")
        night.notes = []
        night.wakeTimeIsOpen = true
        XCTAssertEqual(DiaryDay.detail(night), "", "Vermutete Zeiten stehen nicht da")
    }

    func testTheSetSunStandsHalfAboveTheHill() {
        for size in screens {
            // Tag und Uhrzeit wie auf der Seite.
            let text = 54 + min(168, size.height * 0.215) * 0.95
            let plan = DawnNight.make(size: size, text: text, ground: 296, isSet: true, isBig: false)
            XCTAssertEqual(plan.lift, 0, "Halb über dem Kamm")
            XCTAssertGreaterThanOrEqual(plan.radius, 64, "Kräftig zu sehen")
            XCTAssertGreaterThanOrEqual(plan.horizon - plan.radius, text + 11.9, "Unter der Uhrzeit")
            XCTAssertGreaterThanOrEqual(plan.hill, 44, "Das Tal ist zu sehen, Text und Knopf liegen darunter")
            XCTAssertEqual(plan.horizon + plan.below, size.height, accuracy: 0.5, "Alles im ersten Bild")
        }
    }

    /// Lange Hinweise (Warnung, zweizeilige Nebenwege): Die Seite rollt, nichts schiebt sich ineinander.
    func testLongNotesMakeTheSetPageScroll() {
        let plan = DawnNight.make(size: screens[0], text: 172, ground: 420, isSet: true, isBig: false)
        XCTAssertGreaterThanOrEqual(plan.radius, 63.9)
        XCTAssertGreaterThan(plan.horizon + plan.below, screens[0].height)
        XCTAssertGreaterThanOrEqual(plan.horizon - plan.radius, 183.9)
    }

    func testTheLargestTypePushesTheHorizonDown() {
        let plan = DawnNight.make(size: screens[0], text: 700, ground: 0, isSet: false, isBig: true)
        XCTAssertGreaterThan(plan.horizon - plan.lift - plan.radius, 700)
        XCTAssertGreaterThanOrEqual(plan.radius, 109.9)
    }

    /// Hinweis „ohne Erlaubnis“ auf dem kleinsten iPhone: Die Wege unter dem Tal stehen ganz über der Leiste.
    func testAWarningLowersTheHillNotTheWays() {
        let size = CGSize(width: 375, height: 597)
        let plan = DawnNight.make(size: size, text: 282, ground: 54, isSet: false, isBig: false)
        XCTAssertLessThanOrEqual(plan.horizon + plan.hill + 54, size.height + 0.01)
        XCTAssertGreaterThanOrEqual(plan.hill, 44)
    }

    /// Größte Schrift mit Hinweis: Der Knopf steht ganz über dem weichen Auslauf.
    func testTheLargestTypeKeepsTheButtonInTheFirstPicture() {
        let size = CGSize(width: 375, height: 585)
        let plan = DawnNight.make(size: size, text: 312, ground: 0, isSet: false, isBig: true)
        XCTAssertLessThanOrEqual(plan.horizon, size.height - Metrics.softEdge(isBig: true))
    }

    func testTheWeekStaysInsideTheMargins() {
        for size in screens {
            for count in [1, 2, 7, 9] {
                let plan = DawnWeek.make(width: size.width, height: size.height, text: 110, count: count)
                XCTAssertGreaterThanOrEqual(plan.x(0) - plan.radius, Metrics.side - 0.01)
                XCTAssertLessThanOrEqual(plan.x(count - 1) + plan.radius, size.width - Metrics.side + 0.01)
                XCTAssertGreaterThan(plan.step, 2 * plan.radius, "Luft zwischen den Sonnen")
                XCTAssertGreaterThan(plan.horizon - plan.lift(5) - plan.radius, 110, "Unter dem Satz")
                let lifts = (1...5).map { plan.lift($0) }
                XCTAssertEqual(lifts, lifts.sorted(), "Je besser, desto höher")
                XCTAssertGreaterThan(plan.lift(1) + plan.radius, 0, "Auch „Schlecht“ ist zu sehen")
                XCTAssertLessThanOrEqual(plan.fade.start + plan.fade.length, plan.timeTop, "Das Bild endet über den Uhrzeiten")
                XCTAssertGreaterThanOrEqual(plan.captionTop, plan.timeTop + DawnWeek.timeHeight)
            }
        }
    }

    func testNightsStandInOrderOfTheirBedtime() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        // Tag, Stunde, Gefühl
        let samples = [(3, 0, 2), (3, 23, 4), (5, 1, 3), (5, 22, 5)]
        let facts = try samples.map { day, hour, feeling -> NightFacts in
            let bed = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)))
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling, bedZone: calendar.timeZone)
        }
        let nights = DawnWeek.order(facts, calendar: calendar)
        XCTAssertEqual(nights.map(\.feeling), [5, 4, 2, 3], "22, 23, 0, 1 Uhr")
        XCTAssertEqual(nights.map(\.isEarly), [true, true, false, false])
        let plan = DawnWeek.make(width: 420, height: 760, text: 110, count: 4)
        XCTAssertEqual(try XCTUnwrap(plan.middle(nights)), 210, accuracy: 0.01)
        XCTAssertNil(plan.middle(Array(nights.prefix(2))), "Nur eine Art: keine Trennlinie")
        XCTAssertTrue(DawnWeek.order([], calendar: calendar).isEmpty)
    }

    /// Die Stufen liegen gleich weit auseinander, und jedes Wort steht auf der Höhe seiner Sonnen.
    func testEveryWordStandsAtTheHeightOfItsSuns() throws {
        for size in screens {
            for text in [CGFloat(110), 170, 220] {
                let plan = DawnWeek.make(width: size.width, height: size.height, text: text, count: 7)
                XCTAssertGreaterThan(plan.rise, plan.radius + DawnWeek.Level.height / 2, "Kein Wort berührt eine Sonne der Nachbarstufe")
                let words = plan.scale([4, 4, 5, 3, 4, 2, 2], width: size.width) { Feeling.title($0) }
                for word in words { XCTAssertEqual(word.lift, plan.lift(word.feeling), accuracy: 0.01) }
                let low = try XCTUnwrap(words.first { $0.feeling == 2 }), next = try XCTUnwrap(words.first { $0.feeling == 3 })
                XCTAssertEqual(next.lift - low.lift, plan.rise, accuracy: 0.01)
                XCTAssertLessThan(low.x + low.width / 2, plan.x(5) - plan.radius, "Neben seinen beiden Sonnen")
            }
        }
    }

    func testAFullRowStillNamesItsLevel() throws {
        let plan = DawnWeek.make(width: 420, height: 760, text: 110, count: 7)
        let words = plan.scale([5, 5, 5, 5, 5, 5, 5], width: 420) { Feeling.title($0) }
        XCTAssertEqual(words.count, 1)
        XCTAssertEqual(try XCTUnwrap(words.first).lift, plan.lift(5), accuracy: 0.01)
    }

    /// Jede Stufe der Woche hat genau ein Wort, im Seitenrand, nie auf einem anderen.
    func testTheScaleNamesEveryLevel() {
        let weeks = [[4, 4, 5, 3, 4, 2, 2], [5, 5, 5, 5, 5, 5, 5], [1, 2, 3, 4, 5, 2, 1], [2, 1, 2, 1, 2, 1, 2], [1, 1, 1, 2, 1, 2, 2], [1, 2, 1, 1, 1, 3, 3], [0, 3, 0, 4, 0, 0, 0], [3], [0]]
        for size in screens {
            for feelings in weeks {
                let plan = DawnWeek.make(width: size.width, height: size.height, text: 110, count: feelings.count)
                let words = plan.scale(feelings, width: size.width) { Feeling.title($0) }
                XCTAssertEqual(Set(words.map(\.feeling)), Set(feelings.filter { $0 > 0 }))
                XCTAssertEqual(words.count, Set(words.map(\.feeling)).count)
                for word in words {
                    XCTAssertGreaterThanOrEqual(word.x - word.width / 2, Metrics.side - 0.01)
                    XCTAssertLessThanOrEqual(word.x + word.width / 2, size.width - Metrics.side + 0.01)
                    for other in words where other.feeling < word.feeling {
                        let isBeside = abs(other.x - word.x) >= (other.width + word.width) / 2
                        XCTAssertTrue(isBeside || abs(other.lift - word.lift) >= DawnWeek.Level.height - 0.01, "\(feelings) \(other.feeling) auf \(word.feeling)")
                    }
                }
            }
        }
    }

    /// Die erste Zeile des Schnitts steht ganz im ersten Bild oder beginnt erst darunter, nie halb im weichen Auslauf.
    func testTheFirstValueIsNeverHalfFaded() {
        for size in screens {
            for text in [CGFloat(80), 110, 150] {
                let plan = DawnWeek.make(width: size.width, height: size.height, text: text, count: 7)
                let start = plan.horizon + DawnWeek.chosenEnd(isCompact: plan.isCompact) + plan.valuesGap
                let isWhole = start - 18 + DawnWeek.valuesHeight <= size.height - Metrics.softEdge(isBig: false) + 0.01
                XCTAssertTrue(isWhole || start >= size.height - 0.01, "\(size) \(text)")
            }
        }
        let air = DawnWeek.make(width: 420, height: 760, text: 110, count: 7)
        XCTAssertLessThan(air.horizon + DawnWeek.chosenEnd(isCompact: false) + DawnWeek.valuesHeight, 760, "Auf dem Air ganz zu sehen")
    }

    func testGuidesEndBesideTheirWord() {
        let plan = DawnWeek.make(width: 420, height: 760, text: 110, count: 7)
        let levels = plan.scale([4, 4, 5, 3, 4, 2, 2], width: 420) { Feeling.title($0) }
        let guides = plan.guides(levels, width: 420)
        XCTAssertEqual(Set(guides.map(\.feeling)), [2, 3, 4, 5])
        XCTAssertEqual(Set(guides.map(\.id)).count, guides.count)
        XCTAssertTrue(plan.guides(plan.scale([1, 1], width: 420) { Feeling.title($0) }, width: 420).isEmpty, "Unten ist der Kamm die Linie")
        for guide in guides {
            XCTAssertLessThan(guide.start, guide.end)
            XCTAssertEqual(guide.lift, plan.lift(guide.feeling), accuracy: 0.01)
            for level in levels where abs(level.lift - guide.lift) < DawnWeek.Level.height / 2 {
                XCTAssertTrue(guide.end <= level.x - level.width / 2 || guide.start >= level.x + level.width / 2)
            }
        }
    }

    /// Zwischen Unterzeile und höchstem Wort bleibt nie viel leerer Himmel.
    func testTheMonthHasNoEmptySky() {
        for size in screens {
            for count in [2, 4] {
                for isLocked in [false, true] {
                    for best in [2.0, 4, 5] {
                        let plan = DawnMonth.make(width: size.width, height: size.height, text: 140, count: count, best: best, isLocked: isLocked)
                        let sun = DawnMonth.Sun(id: 0, height: best, word: "", caption: "")
                        let gap = plan.horizon - plan.wordLift(sun) - DawnMonth.word / 2 - 140
                        XCTAssertGreaterThanOrEqual(gap, 15.9)
                        XCTAssertLessThanOrEqual(gap, 16 + DawnMonth.air + 0.1)
                    }
                }
            }
        }
    }

    /// 30 Tage: eine, zwei oder vier Sonnen im Seitenrand, ihre Wörter unter dem Satz.
    func testTheMonthStaysBelowTheTextAndInsideTheMargins() throws {
        for size in screens {
            for count in 1...4 {
                for text in [CGFloat(80), 150, 260] {
                    let plan = DawnMonth.make(width: size.width, height: size.height, text: text, count: count)
                    XCTAssertEqual(plan.centers.count, count)
                    let first = try XCTUnwrap(plan.centers.first), last = try XCTUnwrap(plan.centers.last)
                    XCTAssertGreaterThanOrEqual(first - plan.radius, Metrics.side - 0.01)
                    XCTAssertLessThanOrEqual(last + plan.radius, size.width - Metrics.side + 0.01)
                    XCTAssertGreaterThan(plan.radius, 30)
                    let best = DawnMonth.Sun(id: 0, height: 5, word: "", caption: "")
                    XCTAssertGreaterThanOrEqual(plan.horizon - plan.wordLift(best) - DawnMonth.word / 2, text + 15.9, "Unter dem Satz")
                    XCTAssertLessThan(plan.fade.start + plan.fade.length, plan.caption, "Die Unterschriften stehen unter dem Bild")
                }
            }
        }
    }

    func testMonthSunsKeepWordsAndHeights() {
        let pair = PaywallSuns(sides: [PaywallSuns.Side(average: 4.2, caption: "a"), PaywallSuns.Side(average: 2.1, caption: "b")], radius: 0)
        let suns = MonthPicture.suns(pair)
        XCTAssertEqual(suns.map(\.height), [4, 2])
        XCTAssertEqual(suns.map(\.word), [Feeling.title(4), Feeling.title(2)])
        XCTAssertEqual(suns.map(\.caption), ["a", "b"])
        XCTAssertTrue(MonthPicture.suns([SunItem]()).isEmpty)
    }

    func testPlusSunsKeepTheirDistance() {
        for width in [CGFloat(375), 393, 420, 440] {
            for plan in DawnPlus.all {
                let gap = (DawnPlus.centers[1] - DawnPlus.centers[0]) * width - 2 * plan.fitting(width: width)
                XCTAssertGreaterThanOrEqual(gap, 11.9)
                XCTAssertLessThan(plan.fade.start + plan.fade.length, plan.caption, "Die Unterschriften stehen unter dem Bild")
            }
        }
        let lifts = stride(from: 1.0, through: 5.0, by: 0.5).map { DawnPlus.lift($0) }
        XCTAssertEqual(lifts, lifts.sorted(), "Je besser, desto höher")
        XCTAssertEqual(DawnPlus.lift(4), 0.8, accuracy: 0.001)
        for lift in lifts { XCTAssertGreaterThan(DawnPlus.wordLift(lift), 0, "Das Wort steht über dem Kamm") }
    }

    // MARK: Ich

    /// Linie und Sonne folgen den Uhrzeiten und bleiben bei jedem Plan im Bild.
    func testThePlanSkyFollowsTheClock() {
        for size in screens {
            for need in IntroView.needs {
                for wake in stride(from: 0, to: 1440, by: 15) {
                    let bed = SleepPlan.bedtime(wakeMinutes: wake, needMinutes: need)
                    let place = PlanSky.make(bedtime: bed, need: need, width: size.width)
                    XCTAssertGreaterThanOrEqual(place.dot, Metrics.side)
                    XCTAssertLessThanOrEqual(place.sun + PlanSky.radius, size.width, "\(wake) \(need)")
                    XCTAssertGreaterThan(place.sun - PlanSky.radius - place.dot, size.width * 0.3, "Die Nacht ist eine Linie")
                }
            }
        }
        func place(_ wake: Int, _ need: Int) -> PlanSky {
            PlanSky.make(bedtime: SleepPlan.bedtime(wakeMinutes: wake, needMinutes: need), need: need, width: 420)
        }
        XCTAssertLessThan(place(6 * 60, 450).sun, place(7 * 60, 450).sun, "Früher auf: Die Sonne steht weiter links")
        XCTAssertGreaterThan(place(7 * 60, 420).dot, place(7 * 60, 450).dot, "Weniger Schlaf: kürzere Linie")
    }

    func testTheHeadNamesTheChosenNeed() {
        XCTAssertEqual(PlanSkyHead.hours(450).number, "7½")
        XCTAssertEqual(PlanSkyHead.hours(450).about, T("me.about"), "„etwa“ bleibt")
        XCTAssertNil(PlanSkyHead.hours(540).about)
        XCTAssertEqual(PlanSkyHead.hours(540).unit, T("me.hours.more"))
    }

    func testThePlanPhotoFitsTheHills() throws {
        let light = UITraitCollection(userInterfaceStyle: .light), dark = UITraitCollection(userInterfaceStyle: .dark)
        for traits in [light, dark] {
            let image = try XCTUnwrap(UIImage(named: PlanSkyPicture.name, in: .main, compatibleWith: traits))
            XCTAssertEqual(image.size, PlanSkyPicture.size)
        }
        XCTAssertEqual(PlanSkyPicture.size.width, Valley.photo.width, "Derselbe Kamm verdeckt die Sonne")
    }

    /// Ein fehlender Tag: 14 Plätze im Bild, das PDF behält seine 14 Nächte.
    func testTheProtocolShowsTwoRowsOfSevenDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        let nights = try (1...20).filter { $0 != 10 }.map { day -> NightFacts in
            let bed = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: 23)))
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: 3, bedZone: calendar.timeZone)
        }
        let recent = SleepProtocol.recent(nights)
        XCTAssertEqual(recent.count, 14)
        let all = ProtocolSuns.slots(recent, calendar: calendar)
        XCTAssertEqual(all.count, 15, "14 Nächte und ein fehlender Tag")
        let latest = ProtocolSuns.latest(all)
        XCTAssertEqual(latest.shown.count, 14)
        XCTAssertEqual(latest.older, 1, "Die älteste Nacht steht nur im PDF")
        XCTAssertEqual(ProtocolSuns.latest(Array(all.suffix(5))).shown.count, 5)
        XCTAssertEqual(ProtocolSuns.latest([]).older, 0)
    }
}
