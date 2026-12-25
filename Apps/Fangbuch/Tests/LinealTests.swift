import XCTest
import CoreLocation
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Rechnungen hinter dem Bild „Der eigene Fisch liegt am Lineal“: Zeichnungen, Freistellen, Beißzeit, Sonne, Urteil, Beispieldaten, Preise.
@MainActor
final class LinealTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func entry(_ species: FishSpecies, _ length: Double, water: String = "", released: Bool = true,
                       date: Date = Date(timeIntervalSince1970: 1_780_000_000)) -> Catch {
        ManualEntryView.makeCatch(species: species, region: .by, lengthCm: length, bait: .worm, rig: "", water: water, note: "",
                                  released: released, photo: nil, date: date)
    }

    private func date(hour: Int, minute: Int = 0, day: Int = 13, month: Int = 6) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    // MARK: Zeichnungen

    /// Jede Art hat Bild und Kontur, beide genau so lang wie das Maß: Maul links, Schwanzende rechts.
    func testEveryFigureFillsItsLength() throws {
        for figure in FishFigure.allCases {
            let image = try XCTUnwrap(UIImage(named: figure.assetName), figure.rawValue)
            XCTAssertEqual(image.size.height / image.size.width, figure.ratio, accuracy: 0.01, figure.rawValue)
            let xs = figure.outline.map(\.x), ys = figure.outline.map(\.y)
            XCTAssertGreaterThan(xs.count, 20, figure.rawValue)
            XCTAssertEqual(try XCTUnwrap(xs.min()), 0, accuracy: 16, figure.rawValue)
            XCTAssertEqual(try XCTUnwrap(xs.max()), 1000, accuracy: 16, figure.rawValue)
            XCTAssertLessThanOrEqual(try XCTUnwrap(ys.max()), figure.ratio * 1000 + 8, figure.rawValue)
        }
        XCTAssertEqual(FishFigure.of(.pike), .pike)
        XCTAssertEqual(FishFigure.of(.eel), .eel)
        XCTAssertNotNil(UIImage(named: "beispiel-barsch"))
    }

    func testOutlineTextIsRead() {
        XCTAssertEqual(FishFigure.read("34,-4 x 40,1.5 7"), [CGPoint(x: 34, y: -4), CGPoint(x: 40, y: 1.5)])
        XCTAssertTrue(FishFigure.read("").isEmpty)
    }

    func testStepButtonsMoveHalfCentimetres() {
        XCTAssertEqual(LengthEntry.stepped(63.5, up: true), 64)
        XCTAssertEqual(LengthEntry.stepped(63.5, up: false), 63)
        XCTAssertEqual(LengthEntry.stepped(63.2, up: true), 63.5)
        XCTAssertEqual(LengthEntry.stepped(0.5, up: false), 0.5)
        XCTAssertEqual(LengthEntry.stepped(250, up: true), 250)
    }

    // MARK: Freistellen

    /// Keilform mit schwerem Kopf, Länge 70 Spalten, um `tilt` Grad gedreht.
    private func mask(headLeft: Bool = true, tilt: Double = 0, shift: Double = 0) -> CutoutMask {
        let width = 120, height = 80
        let angle = tilt * .pi / 180
        var cells: [Bool] = []
        for row in 0..<height {
            for column in 0..<width {
                let dx = Double(column) + 0.5 - 60 - shift, dy = Double(row) + 0.5 - 40
                let along = dx * cos(angle) + dy * sin(angle), across = dy * cos(angle) - dx * sin(angle)
                let fromHead = headLeft ? along + 35 : 35 - along
                let half = 12 - fromHead / 70 * 9
                cells.append(fromHead >= 0 && fromHead <= 70 && abs(across) <= half)
            }
        }
        return CutoutMask(width: width, height: height, cells: cells, aspect: Double(height) / Double(width))
    }

    func testCutoutFindsTheHeadAndTheTilt() throws {
        let left = try XCTUnwrap(CutoutPose(mask()))
        XCTAssertFalse(left.mirrored)
        XCTAssertEqual(left.angle, 0, accuracy: 0.02)
        XCTAssertEqual(left.box.width, 70.0 / 120, accuracy: 0.02)
        XCTAssertTrue(try XCTUnwrap(CutoutPose(mask(headLeft: false))).mirrored)
        let turned = try XCTUnwrap(CutoutPose(mask(tilt: 20)))
        XCTAssertEqual(turned.angle, 20 * .pi / 180, accuracy: 0.05)
    }

    /// Lieber kein Bild als ein falsches: angeschnitten, zu steil, zu klein oder gar kein Fisch.
    func testCutoutRefusesWhatIsNoWholeFish() {
        XCTAssertNil(CutoutPose(mask(shift: 40)), "berührt den Bildrand")
        XCTAssertNil(CutoutPose(mask(tilt: 60)), "steht zu steil")
        let empty = CutoutMask(width: 40, height: 40, cells: Array(repeating: false, count: 1600), aspect: 1)
        XCTAssertNil(CutoutPose(empty))
        let block = CutoutMask(width: 40, height: 40, cells: (0..<1600).map { (10..<30).contains($0 % 40) && (10..<30).contains($0 / 40) },
                               aspect: 1)
        XCTAssertNil(CutoutPose(block), "so hoch wie lang")
    }

    /// Ohne Umriss bleibt das Foto; gezeigt wird die Zeichnung nur, wenn es kein Bild gibt.
    func testPictureFallsBackToTheDrawing() {
        let item = entry(.pike, 78)
        XCTAssertFalse(FishPicture.of(item).isCutout)
        item.cutout = Data("kein Bild".utf8)
        XCTAssertFalse(FishPicture.of(item).isCutout)
        item.cutout = ScreenshotImage.png
        XCTAssertTrue(FishPicture.of(item).isCutout)
    }

    private enum ScreenshotImage {
        @MainActor static var png: Data? {
            UIGraphicsImageRenderer(size: CGSize(width: 40, height: 12)).image { context in
                context.fill(CGRect(x: 0, y: 0, width: 40, height: 12))
            }.pngData()
        }
    }

    // MARK: Beißzeit und Sonne

    func testBiteShoalKeepsNeighboursApart() {
        // Die Fische sind 26 Punkte breit, mit Luft 1,84 Stunden: Wer näher liegt, bekommt eine eigene Reihe.
        XCTAssertEqual(BiteShoal.places([5.35, 5.55, 5.67, 7.2, 9.1, 20.5]).map(\.row), [0, 1, 2, 0, 0, 0])
        XCTAssertEqual(BiteShoal.places([5.35, 5.55, 6]).map(\.onLeft), [false, false, false])
        XCTAssertEqual(BiteShoal.places([]), [])
        let fish = BiteShoal.fish([entry(.pike, 78, date: date(hour: 19, minute: 30)), entry(.perch, 31, date: date(hour: 6))], calendar: calendar)
        XCTAssertEqual(fish.map(\.hour), [6, 19.5])
        XCTAssertEqual(fish.map(\.species), [.perch, .pike])
    }

    /// Die Linie „jetzt“ läuft vom Lineal bis unten durch: Kein Fisch liegt darauf, keine zwei Fische einer Reihe überdecken sich.
    func testFishMakeWayForTheNowLine() {
        XCTAssertTrue(BiteShoal.onLeft(9.2, now: 9.7), "hinge sonst über der Linie")
        XCTAssertFalse(BiteShoal.onLeft(9.7, now: 9.2))
        XCTAssertFalse(BiteShoal.onLeft(5, now: 9.7))
        XCTAssertTrue(BiteShoal.onLeft(23.9, now: nil), "ragte sonst über den Bildrand")
        XCTAssertFalse(BiteShoal.onLeft(0.1, now: nil))
        let hours = [5.35, 5.55, 5.67, 5.8, 6.08, 6.5, 9.2, 14.17, 18.33, 19.25, 20.57, 20.87, 22.5]
        for step in 12...92 {
            let now = Double(step) / 4
            let places = BiteShoal.places(hours, now: now)
            let starts = zip(hours, places).map { $0.1.onLeft ? $0.0 - BiteShoal.gap : $0.0 }
            for (index, start) in starts.enumerated() {
                XCTAssertTrue(now <= start || now >= start + BiteShoal.gap, "\(hours[index]) um \(now)")
                for other in 0..<index where places[other].row == places[index].row {
                    XCTAssertGreaterThanOrEqual(abs(start - starts[other]), BiteShoal.gap - 0.001, "\(hours[index]) um \(now)")
                }
            }
        }
    }

    func testBestWindowAcrossMidnightHasTwoParts() {
        XCTAssertTrue(BiteShoal.spans(nil).isEmpty)
        XCTAssertEqual(BiteShoal.spans(CatchInsights.BiteWindow(start: 5, end: 8, count: 3)), [5...8])
        XCTAssertEqual(BiteShoal.spans(CatchInsights.BiteWindow(start: 23, end: 26, count: 3)), [23...24, 0...2])
    }

    /// Bayern am 13. Juni: Sonne von etwa 5:10 bis 21:18 Uhr. Im hohen Norden geht sie im Juni nicht unter.
    func testSunTimes() throws {
        let day = date(hour: 9, minute: 41)
        let sun = try XCTUnwrap(SunTimes.hours(on: day, at: FishingRegion.by.center, calendar: calendar))
        XCTAssertEqual(sun.rise, 5.17, accuracy: 0.12)
        XCTAssertEqual(sun.set, 21.3, accuracy: 0.12)
        XCTAssertNil(SunTimes.hours(on: day, at: CLLocationCoordinate2D(latitude: 72, longitude: 20), calendar: calendar))
        let item = entry(.perch, 30)
        item.latitude = 47.7
        item.longitude = 11.2
        XCTAssertEqual(SunTimes.place(catches: [item], region: .by).latitude, 47.7)
        XCTAssertEqual(SunTimes.place(catches: [], region: .sh).latitude, FishingRegion.sh.center.latitude)
    }

    func testShotDateIsReadAsMorning() throws {
        let day = try XCTUnwrap(FangClock.day("2026-06-13", calendar: calendar))
        XCTAssertEqual(day, date(hour: 9, minute: 41))
        XCTAssertNil(FangClock.day("morgen"))
    }

    // MARK: Urteil

    /// Unbelegte Tabellenwerte: über dem Schonmaß steht nur der Vergleich mit der Tabelle, kein Prüftag und nie „erlaubt“.
    func testVerdictTextNeverAllows() {
        let summer = date(hour: 12, day: 1, month: 7)
        let length = LengthInfo.measured(52)
        let outcome = RuleCheck.evaluate(species: .brown_trout, region: .by, date: summer, length: length, calendar: calendar)
        let text = VerdictText(outcome: outcome, species: .brown_trout, region: .by, length: length, date: summer)
        XCTAssertEqual(text.title, T("verdict.above"))
        XCTAssertTrue(text.detail.contains(FishingRegion.by.title), text.detail)
        XCTAssertEqual(text.tone, .ink)
        XCTAssertEqual(text.sign, .above)
        XCTAssertNil(text.checked, "Ohne Beleg gibt es keinen Prüftag")
        XCTAssertTrue(VerdictText.isClear(outcome, length: length))
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        let open = RuleCheck.evaluate(species: .brown_trout, region: .by, date: summer, length: guess, calendar: calendar)
        XCTAssertEqual(VerdictText(outcome: open, species: .brown_trout, region: .by, length: guess, date: summer).title, Verdict.measure.title)
        XCTAssertFalse(VerdictText.isClear(open, length: guess), "geschätzt reicht nie zum Mitnehmen")
    }

    func testVerdictTextWarnsInWords() {
        let spring = date(hour: 12, day: 1, month: 3)
        let summer = date(hour: 12, day: 1, month: 7)
        func text(_ species: FishSpecies, _ day: Date, _ length: LengthInfo) -> VerdictText {
            let outcome = RuleCheck.evaluate(species: species, region: .by, date: day, length: length, calendar: calendar)
            XCTAssertFalse(VerdictText.isClear(outcome, length: length))
            return VerdictText(outcome: outcome, species: species, region: .by, length: length, date: day)
        }
        XCTAssertEqual(text(.pike, summer, .measured(42)).sign, .below)
        XCTAssertEqual(text(.pike, summer, .measured(42)).tone, .bad)
        XCTAssertEqual(text(.pike, spring, .measured(70)).sign, .season)
        XCTAssertFalse(text(.pike, spring, .measured(70)).detail.isEmpty)
        XCTAssertEqual(text(.sturgeon, summer, .unknown).title, Verdict.protected.title)
    }

    // MARK: Texte

    func testRowTextsStayTogetherAndSkipEmptyParts() {
        XCTAssertEqual("78 cm".glued, "78\u{00A0}cm")
        XCTAssertEqual(CatchTable.list("09:12", " Loisach ", ""), "09:12, Loisach")
        XCTAssertFalse(CatchTable.dayText(date(hour: 12)).contains(" "))
    }

    func testWhenAndWhereNamesTodayOnlyToday() {
        let item = entry(.pike, 78, water: "Ammersee", date: date(hour: 6))
        let today = item.whenAndWhere(now: date(hour: 20), calendar: calendar)
        XCTAssertEqual(today, T("calendar.today", CatchTable.timeText(item.date)).glued + ", Ammersee")
        let later = item.whenAndWhere(now: date(hour: 20).addingTimeInterval(3 * 86_400), calendar: calendar)
        XCTAssertFalse(later.hasPrefix(today))
        XCTAssertTrue(later.hasSuffix(", Ammersee"))
    }

    func testDeletionAsksWithNameOfTheCatch() {
        var request = DeletionRequest()
        let item = entry(.pike, 78, water: "Ammersee")
        request.ask(item)
        XCTAssertEqual(request.name, item.displaySpecies)
        XCTAssertTrue(request.info.contains("Ammersee"))
        request.cancel()
        XCTAssertFalse(request.isAsking)
    }

    // MARK: Rekord, Ziele, „Ich“, Gewässer

    func testPreviousRecordComesFromMeasuredCatchesOnly() {
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.pike.title, in: []))
        let old = [entry(.pike, 78, water: "Ammersee"), entry(.pike, 64), entry(.perch, 31)]
        let record = SavedMoment.previousRecord(of: FishSpecies.pike.title, in: old)
        XCTAssertEqual(record?.longestCm, 78)
        XCTAssertEqual(record?.water, "Ammersee")
        XCTAssertEqual(record?.species, .pike)
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.eel.title, in: old))
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.pike.title, in: [entry(.pike, 0)]))
    }

    /// „Neuer Rekord“ steht am Fang nur, wenn er einen früheren der Art geschlagen hat.
    func testRecordNeedsAnEarlierShorterCatch() {
        let old = entry(.perch, 31, date: date(hour: 6, day: 1))
        let new = entry(.perch, 36, date: date(hour: 9))
        XCTAssertTrue(CatchInsights.isRecord(new, among: [old, new]))
        XCTAssertFalse(CatchInsights.isRecord(old, among: [old, new]))
        XCTAssertFalse(CatchInsights.isRecord(new, among: [new]))
    }

    func testCountingNumberEndsAtTheDifference() {
        XCTAssertEqual(CountingNumber.text(5), CatchTable.cmText(lengthCm: 5, measured: true))
        XCTAssertEqual(CountingNumber.text(0), 0.0.whole)
    }

    func testPanoramaShowsEstimateOnlyWithoutMeasurement() {
        let measured = SpeciesRecord(key: "a", name: "A", count: 2, longestCm: 60, longestDate: .now, longestMeasured: true,
                                     averageCm: 60, estimatedCm: 80)
        XCTAssertEqual(RecordPanorama.shown(measured).cm, 60)
        XCTAssertTrue(RecordPanorama.shown(measured).measured)
        let guessed = SpeciesRecord(key: "b", name: "B", count: 1, longestCm: 0, longestDate: .now, longestMeasured: false,
                                    averageCm: 0, estimatedCm: 48)
        XCTAssertEqual(RecordPanorama.shown(guessed).cm, 48)
        XCTAssertFalse(RecordPanorama.shown(guessed).measured)
    }

    func testGoalListHasEveryGoalOnce() {
        let empty = GoalLine.all(catches: [], unlocked: [])
        XCTAssertEqual(Set(empty.map(\.id)).count, empty.count)
        XCTAssertFalse(empty.contains(where: \.done))
        XCTAssertFalse(empty.contains { $0.title.hasPrefix("goal.") })
        let ten = (0..<10).map { _ in entry(.perch, 30) }
        let lines = GoalLine.all(catches: ten, unlocked: ["record"])
        XCTAssertEqual(lines.first { $0.id == "release" }?.done, true)
        XCTAssertEqual(lines.first { $0.id == "record" }?.done, true)
        XCTAssertEqual(lines.first { $0.id == "catches" }?.done, false)
    }

    func testMeHeadline() throws {
        XCTAssertNil(ProfileScreen.since([]))
        XCTAssertEqual(ProfileScreen.longest([]), "")
        let catches = [entry(.perch, 31), entry(.pike, 78), entry(.roach, 0)]
        XCTAssertTrue(ProfileScreen.longest(catches).contains(FishSpecies.pike.title))
        XCTAssertTrue(ProfileScreen.longest(catches).contains("78"))
        XCTAssertTrue(try XCTUnwrap(ProfileScreen.since(catches)).contains("2026"))
    }

    /// Schwarm auf „Ich“: im wahren Verhältnis, auch ein Wels bleibt im Bild.
    func testOwnShoalKeepsProportions() {
        XCTAssertEqual(OwnShoal.width(50, longest: 78), 80, accuracy: 0.001)
        XCTAssertEqual(OwnShoal.width(220, longest: 220), 125, accuracy: 0.001)
        XCTAssertEqual(OwnShoal.width(0, longest: 78), OwnShoal.width(24, longest: 78))
        XCTAssertEqual(OwnShoal.spots.count, 12)
    }

    /// Je Gewässer zählt der längste selbst gemessene Fisch von dort, nie einer ohne Maß oder aus einem anderen Gewässer.
    func testWaterShowsItsLongestMeasuredFish() {
        let catches = [entry(.pike, 78, water: "Ammersee"), entry(.perch, 31, water: "ammersee "), entry(.carp, 90, water: "Weiher"),
                       entry(.roach, 0, water: "Bach")]
        XCTAssertEqual(WaterStat.longest(catches, at: CatchInsights.speciesKey("Ammersee"))?.fishSpecies, .pike)
        XCTAssertEqual(WaterStat.longest(catches, at: CatchInsights.speciesKey("Weiher"))?.lengthCm, 90)
        XCTAssertNil(WaterStat.longest(catches, at: CatchInsights.speciesKey("Bach")))
        XCTAssertNil(WaterStat.longest([], at: "ammersee"))
    }

    /// Der eigene Fisch zuerst, die Zeichnung nur, wo es kein eigenes Bild gibt; in Listen genauso wie einzeln.
    func testOwnPictureComesFirst() {
        XCTAssertTrue(FishPicture.of(cutout: ScreenshotImage.png, species: .perch).isCutout)
        XCTAssertFalse(FishPicture.of(cutout: nil, species: .perch).isCutout)
        XCTAssertFalse(FishPicture.of(cutout: Data(), species: .perch).isCutout)
        XCTAssertFalse(FishPicture.of(cutout: Data("kein Bild".utf8), species: .perch).isCutout)
    }

    /// Kleine Fische kommen aus einer fein verkleinerten Fassung, große aus dem ganzen Bild.
    func testSmallFishAreScaledDown() throws {
        let small = try XCTUnwrap(SmallFish.image(.perch, width: 52))
        XCTAssertEqual(small.size.width, 60, accuracy: 0.5)
        XCTAssertEqual(small.size.height / small.size.width, FishFigure.perch.ratio, accuracy: 0.02)
        XCTAssertNil(SmallFish.image(.perch, width: 300))
        XCTAssertNil(SmallFish.image(.perch, width: 0))
    }

    // MARK: Seiten

    /// Passt der Inhalt nicht über die Knöpfe, rollen sie mit; vor der ersten Messung bleiben sie unten.
    func testActionsRollWhenThePageIsTooShort() {
        XCTAssertFalse(PageFit.rolls(content: 0, actions: 0, page: 0))
        XCTAssertFalse(PageFit.rolls(content: 600, actions: 58, page: 759))
        XCTAssertTrue(PageFit.rolls(content: 700, actions: 58, page: 759))
        XCTAssertFalse(PageFit.rolls(content: 688, actions: 58, page: 759), "genau passend")
    }

    /// Linie über den Knöpfen nur, solange Inhalt darunter durchrollt.
    func testLineAboveTheButtonsOnlyWhileScrolling() {
        XCTAssertFalse(PageFit.passes(top: 0, bottom: 1200, room: 688), "noch nicht gerollt")
        XCTAssertTrue(PageFit.passes(top: -100, bottom: 1100, room: 688))
        XCTAssertFalse(PageFit.passes(top: -512, bottom: 688, room: 688), "am Ende")
        XCTAssertFalse(PageFit.passes(top: -100, bottom: 1100, room: 0), "die Knöpfe rollen mit")
    }

    /// Größte Schrift: Eine Überschrift ist nie kleiner als der Text darunter.
    func testHeadingsStayLargerThanText() {
        let huge: CGFloat = 200
        for heading in [CGFloat(20), 22, 28, 34] {
            for text in [CGFloat(13), 15, 17] {
                XCTAssertGreaterThan(FangStyle.bounded(heading, huge), FangStyle.bounded(text, huge), "\(heading) \(text)")
            }
        }
        XCTAssertEqual(FangStyle.bounded(17, 17), 17)
        XCTAssertEqual(FangStyle.bounded(76, huge), 95)
    }

    /// Bezahlseite: Neben dem Fisch bleibt Platz für Art und Länge.
    func testRoomyTapeLeavesSpaceBesideTheFish() {
        XCTAssertEqual(TapeMath.roomy(length: 36, high: 38), 60)
        for length in [12.0, 36, 52, 78, 120, 220] {
            XCTAssertLessThanOrEqual(TapeMath.position(length, max: TapeMath.roomy(length: length)), 0.62, "\(length)")
        }
    }

    /// Auf Seiten mit Tabelle steht kein Verweis auf die Tabelle, der Hinweis auf heute aber schon.
    func testStatementsKeepTheAnswerForToday() {
        let spring = date(hour: 12, day: 1, month: 3)
        XCTAssertEqual(SeasonToday.statements(targets: [.pike], region: .by, now: spring, calendar: calendar).first,
                       T("season.row.closed", FishSpecies.pike.title))
        for species in FishSpecies.targets {
            XCTAssertFalse(SeasonToday.statements(targets: [species], region: .by, now: spring, calendar: calendar).contains(T("season.row.table")))
        }
    }

    /// Die Zeile sagt, was gilt („Schonzeit ab …“). „laut Tabelle“ steht einmal im Titel und nur, wenn es eine Tabelle gibt.
    @MainActor
    func testSeasonRowSaysWhatAppliesAndNamesTheTableOnce() throws {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        defaults.set("de", forKey: FangLanguage.key)
        let now = date(hour: 9)
        XCTAssertEqual(SeasonToday.statements(targets: [.brown_trout], region: .by, now: now, calendar: calendar).first,
                       "Bachforelle: Schonzeit ab 1.\u{00A0}Oktober")
        XCTAssertEqual(SeasonRow.title(region: .by, excluded: false, now: now), "Schonzeiten in Bayern laut Tabelle")
        XCTAssertEqual(SeasonRow.title(region: .by, excluded: true, now: now), T("calendar.title"))
        XCTAssertEqual(SeasonRow.title(region: .other, excluded: false, now: now), T("calendar.title"))
        XCTAssertFalse(T("season.row.closed", "Hecht").contains("Tabelle"))
    }

    // MARK: Bezahlseite

    func testPaywallShowsOwnNewestCutout() {
        XCTAssertNil(FangPaywall.shown([entry(.pike, 78)]))
        let old = entry(.pike, 78, date: date(hour: 6, day: 1)), new = entry(.perch, 36, date: date(hour: 6))
        old.cutout = Data([1])
        new.cutout = Data([1])
        XCTAssertEqual(FangPaywall.shown([old, new])?.fishSpecies, .perch)
    }

    /// Der Preis steht an der Karte und im Satz am Knopf; die Probezeit nur dort, wo es sie gibt.
    func testPlansNameThePrice() {
        let plans = FangPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.isYearly), [true, false])
        for plan in plans {
            XCTAssertTrue(plan.title.contains(plan.price.glued), plan.title)
            XCTAssertTrue(plan.charge.contains(plan.price.glued), plan.charge)
        }
        XCTAssertEqual(plans[0].button(), T("pay.trial", 7))
        XCTAssertEqual(plans[0].button(short: true), T("pay.trial.short", 7))
        XCTAssertEqual(plans[1].button(), T("pay.start.month"))
        XCTAssertEqual(plans[1].detail, T("pay.now"))
    }

    // MARK: Beispieldaten

    /// Beispieldaten ersetzen, was da ist, auch beim zweiten Mal; „leer“ räumt alles weg.
    func testDemoDataReplacesWhatIsThere() throws {
        #if DEBUG
        let answers = OnboardingStore.load()
        let standard = UserDefaults.standard
        let kept = [WaterView.waterKey, Bait.storageKey].map { ($0, standard.object(forKey: $0)) }
        let suite = "LinealTests.seed"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer {
            OnboardingStore.save(answers)
            for (key, value) in kept { standard.set(value, forKey: key) }
        }
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "test.lineal.badges")
        context.insert(entry(.eel, 60))
        ScreenshotSupport.seedIfRequested(context: context, badges: badges, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Catch>()), 1, "ohne Startargument geschieht nichts")
        defaults.set(true, forKey: "seedDemo")
        for _ in 0..<2 {
            ScreenshotSupport.seedIfRequested(context: context, badges: badges, defaults: defaults)
            let all = try context.fetch(FetchDescriptor<Catch>())
            XCTAssertEqual(all.count, ScreenshotSupport.samples().count)
            XCTAssertFalse(all.contains { $0.fishSpecies == .eel })
            XCTAssertEqual(CatchInsights.speciesCount(all), 7)
        }
        defaults.set(false, forKey: "seedDemo")
        defaults.set(true, forKey: "seedEmpty")
        ScreenshotSupport.seedIfRequested(context: context, badges: badges, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Catch>()), 0)
        #endif
    }

    /// Das Bild „Beißzeit“ stimmt mit den Beispielen überein: 6 von 12 Fängen zwischen 5 und 8 Uhr, danach 18 bis 21 Uhr.
    func testDemoDataMatchesTheBiteTimes() {
        #if DEBUG
        let items = ScreenshotSupport.samples().map { ScreenshotSupport.demoCatch($0) }
        let windows = CatchInsights.ownBestWindows(items) ?? []
        XCTAssertEqual(windows.map(\.start), [5, 18])
        XCTAssertEqual(windows.map(\.count), [6, 4])
        #endif
    }
}
