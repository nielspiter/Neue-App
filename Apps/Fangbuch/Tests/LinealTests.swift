import XCTest
import CoreLocation
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Rechnungen hinter dem Bild „Der eigene Fisch hängt am Lineal“: Silhouetten, Länge und Herkunft, Bildregel, Beißzeit, Sonne, Urteil, Beispieldaten, Preise.
@MainActor
final class LinealTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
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

    /// Jede Zeichnung ist genau so lang wie das Maß: Maul links, Schwanzende rechts. Beide laufen rund aus, statt an der Bildkante
    /// abgeschnitten zu wirken.
    func testEveryFigureFillsItsLengthWithoutACut() throws {
        for figure in FishFigure.allCases {
            let image = try XCTUnwrap(UIImage(named: figure.assetName)?.cgImage, figure.rawValue)
            let columns = try Self.solidShares(image)
            let edge = max(image.width / 60, 4)
            XCTAssertLessThan(columns[0], 0.04, "Maul angeschnitten: \(figure.rawValue)")
            XCTAssertLessThan(columns[image.width - 1], 0.04, "Schwanz angeschnitten: \(figure.rawValue)")
            XCTAssertTrue(columns.prefix(edge).contains { $0 > 0.01 }, "links leer: \(figure.rawValue)")
            XCTAssertTrue(columns.suffix(edge).contains { $0 > 0.01 }, "rechts leer: \(figure.rawValue)")
        }
        XCTAssertEqual(FishFigure.of(.pike), .pike)
        XCTAssertEqual(FishFigure.of(.eel), .eel)
        XCTAssertEqual(ExampleCatch.picture, .drawing(.perch))
    }

    /// Anteil gut deckender Bildpunkte je Spalte.
    private static func solidShares(_ image: CGImage) throws -> [Double] {
        let width = image.width, height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
                return false
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        XCTAssertTrue(drawn)
        return (0..<width).map { x -> Double in
            var solid = 0
            for y in 0..<height where pixels[(y * width + x) * 4 + 3] > 127 { solid += 1 }
            return Double(solid) / Double(height)
        }
    }

    /// Das Seitenverhältnis stimmt mit dem Bild überein, sonst wäre der Fisch am Lineal verzerrt.
    func testDrawingsKeepTheirProportions() throws {
        for figure in FishFigure.allCases {
            let size = try XCTUnwrap(UIImage(named: figure.assetName), figure.rawValue).size
            XCTAssertEqual(size.height / size.width, figure.ratio, accuracy: 0.002, figure.rawValue)
        }
    }

    func testStepButtonsMoveHalfCentimetres() {
        XCTAssertEqual(LengthEntry.stepped(63.5, up: true), 64)
        XCTAssertEqual(LengthEntry.stepped(63.5, up: false), 63)
        XCTAssertEqual(LengthEntry.stepped(63.2, up: true), 63.5)
        XCTAssertEqual(LengthEntry.stepped(0.5, up: false), 0.5)
        XCTAssertEqual(LengthEntry.stepped(250, up: true), 250)
    }

    // MARK: Bildregel

    /// Am Lineal liegt immer die Zeichnung der Art, auch mit eigenem Foto und mit einem früher ausgeschnittenen Bild.
    func testRulerAlwaysShowsTheDrawing() {
        let item = entry(.pike, 78)
        XCTAssertEqual(FishPicture.of(item), .drawing(.pike))
        item.photo = TestImage.png
        item.cutout = TestImage.png
        XCTAssertEqual(FishPicture.of(item), .drawing(.pike))
    }

    /// Das eigene Foto bleibt ein Foto: klein neben Art und Tag, sonst nichts an seiner Stelle.
    func testOwnPhotoIsShownWhereThereIsOne() {
        XCTAssertNil(CatchPhoto(nil))
        XCTAssertNil(CatchPhoto(Data()))
        XCTAssertNil(CatchPhoto(Data("kein Bild".utf8)))
        let photo = CatchPhoto(TestImage.png)
        XCTAssertNotNil(photo)
        XCTAssertEqual(photo?.width, 60)
    }

    /// Am Rekord liegt die Zeichnung der Art, mit und ohne eigenes Foto; was nicht zählt, ist ein grauer Schatten.
    func testRecordShowsTheDrawing() throws {
        let short = entry(.pike, 64), long = entry(.pike, 78)
        short.photo = Data([1])
        long.photo = Data([2])
        let record = try XCTUnwrap(CatchInsights.records([short, long]).first)
        XCTAssertEqual(record.longestCm, 78)
        XCTAssertEqual(RecordShelves.picture(record), .drawing(.pike))
        let guess = try XCTUnwrap(CatchInsights.records([guessed(.perch, low: 34, mid: 36, high: 38)]).first)
        XCTAssertEqual(RecordShelves.picture(guess), .outline(.perch))
    }

    private enum TestImage {
        @MainActor static var png: Data? {
            UIGraphicsImageRenderer(size: CGSize(width: 40, height: 12)).image { context in
                context.fill(CGRect(x: 0, y: 0, width: 40, height: 12))
            }.pngData()
        }
    }

    /// Ein Fisch auf einfarbigem Grund wird ohne den leeren Rand gezeigt, nie angeschnitten. Mit echter Umgebung bleibt das Foto, wie es ist.
    func testSmallPhotoLosesOnlyItsPlainBorder() throws {
        let columns = 40, rows = 20
        func picture(_ color: (Int, Int) -> UInt8) -> [UInt8] {
            (0..<rows).flatMap { y in (0..<columns).flatMap { x in [color(x, y), color(x, y), color(x, y), 255] } }
        }
        let fish = picture { x, y in (10..<30).contains(x) && (5..<15).contains(y) ? 160 : 4 }
        let found = try XCTUnwrap(PhotoTrim.subject(fish, columns: columns, rows: rows))
        XCTAssertEqual(found.minX, 0.25, accuracy: 0.001)
        XCTAssertEqual(found.maxX, 0.75, accuracy: 0.001)
        XCTAssertEqual(found.minY, 0.25, accuracy: 0.001)
        XCTAssertEqual(found.maxY, 0.75, accuracy: 0.001)
        XCTAssertNil(PhotoTrim.subject(picture { x, _ in x < 20 ? 40 : 200 }, columns: columns, rows: rows), "Umgebung bleibt")
        XCTAssertNil(PhotoTrim.subject(picture { _, _ in 4 }, columns: columns, rows: rows), "nichts zu sehen")
        XCTAssertNil(PhotoTrim.subject([], columns: columns, rows: rows))
        let size = CGSize(width: 800, height: 400)
        let part = PhotoTrim.frame(found, in: size, aspect: 1.25)
        XCTAssertEqual(part.width / part.height, 1.25, accuracy: 0.001)
        XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(part))
        XCTAssertTrue(part.contains(CGRect(x: 200, y: 100, width: 400, height: 200)), "der Fisch bleibt ganz")
        XCTAssertEqual(PhotoTrim.whole(found, in: size, aspect: 1.25), part, "passt er hinein, ändert sich nichts")
        // Ein langer Fisch in einer quadratischen Kachel: Maul und Schwanz bleiben drin, der Grund wird ergänzt.
        let long = CGRect(x: 0.125, y: 0.2, width: 0.75, height: 0.6)
        let square = PhotoTrim.whole(long, in: size, aspect: 1)
        XCTAssertEqual(square.width, square.height, accuracy: 0.001)
        XCTAssertTrue(square.contains(CGRect(x: 100, y: 80, width: 600, height: 240)))
    }

    /// Erlaubt und verboten sind auf der Fangkarte gleich schnell zu lesen, und ein Verbot ist nie eingeklappt.
    func testCardAnswerHasItsOwnMarkAndNeverFoldsABan() {
        let summer = date(hour: 12, day: 1, month: 7), spring = date(hour: 12, day: 1, month: 3)
        let above = verdict(.brown_trout, summer, .measured(52))
        XCTAssertEqual(above.headline, T("verdict.above.short"))
        XCTAssertEqual(above.under, T("verdict.today.none"))
        XCTAssertEqual(above.compact, T("verdict.season.today.none", T("verdict.above.short")))
        XCTAssertNil(above.today, "steht schon unter der Antwort")
        XCTAssertEqual(above.mark, .unconfirmed, "ohne Beleg gelb, nie der grüne Haken")
        XCTAssertTrue(above.folds)
        let guess = verdict(.brown_trout, summer, .estimated(low: 49, mid: 52, high: 55))
        XCTAssertEqual(guess.headline, T("verdict.above.guess.short"))
        XCTAssertEqual(guess.mark, .measure, "geschätzt bekommt nie den Haken")
        XCTAssertNotNil(guess.caveat)
        XCTAssertEqual(guess.under, guess.caveat, "der Vorbehalt steht direkt unter der Antwort")
        XCTAssertEqual(guess.today, T("verdict.today.none"))
        for text in [verdict(.pike, summer, .measured(42)), verdict(.pike, spring, .measured(70)), verdict(.sturgeon, summer, .unknown)] {
            XCTAssertEqual(text.mark, .stop, text.title)
            XCTAssertEqual(text.headline, text.title)
            XCTAssertFalse(text.folds, text.title)
            XCTAssertEqual(text.source, T("verdict.unproven", FishingRegion.by.title), "der Vorbehalt steht auch beim Verbot")
        }
        XCTAssertEqual(verdict(.pike, summer, .measured(42)).under, T("verdict.size.d", CatchInsights.cm(50).glued, FishingRegion.by.title))
    }

    // MARK: Beißzeit und Sonne

    /// Je Art eine Zeile, die häufigste zuerst, und kein Fang geht verloren oder verrutscht auf eine andere Uhrzeit.
    func testBiteLanesKeepEveryCatchAtItsTime() {
        XCTAssertTrue(BiteLanes.lanes([], calendar: calendar).isEmpty)
        let catches = [entry(.pike, 78, date: date(hour: 19, minute: 30)), entry(.perch, 31, date: date(hour: 9, minute: 12)),
                       entry(.perch, 36, date: date(hour: 6)), entry(.bream, 48, date: date(hour: 14))]
        let lanes = BiteLanes.lanes(catches, calendar: calendar)
        XCTAssertEqual(lanes.first?.species, .perch)
        XCTAssertEqual(lanes.first?.hours.first ?? 0, 6, accuracy: 0.001)
        XCTAssertEqual(lanes.first?.hours.last ?? 0, 9.2, accuracy: 0.001)
        XCTAssertEqual(lanes.map(\.hours.count).reduce(0, +), catches.count)
        XCTAssertEqual(Set(lanes.map(\.species)), [.perch, .pike, .bream])
        XCTAssertEqual(lanes.dropFirst().map(\.species), [FishSpecies.pike, .bream].sorted(by: FishSpecies.byTitle))
    }

    func testBestWindowAcrossMidnightHasTwoParts() {
        XCTAssertTrue(BiteLanes.spans(nil).isEmpty)
        XCTAssertEqual(BiteLanes.spans(CatchInsights.BiteWindow(start: 5, end: 8, count: 3)), [5...8])
        XCTAssertEqual(BiteLanes.spans(CatchInsights.BiteWindow(start: 23, end: 26, count: 3)), [23...24, 0...2])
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

    private func verdict(_ species: FishSpecies, _ day: Date, _ length: LengthInfo, now: Date? = nil) -> VerdictText {
        let outcome = RuleCheck.evaluate(species: species, region: .by, date: day, length: length, calendar: calendar)
        return VerdictText(outcome: outcome, species: species, region: .by, length: length, date: day, now: now ?? day)
    }

    /// Unbelegte Tabellenwerte: über dem Schonmaß steht nur der Vergleich mit der Tabelle, kein Prüftag und nie „erlaubt“.
    func testVerdictTextNeverAllows() {
        let summer = date(hour: 12, day: 1, month: 7)
        let length = LengthInfo.measured(52)
        let text = verdict(.brown_trout, summer, length)
        XCTAssertEqual(text.title, T("verdict.season.today.none", T("verdict.above")))
        XCTAssertTrue(text.detail.contains(FishingRegion.by.title), text.detail)
        XCTAssertEqual(text.tone, .ink)
        XCTAssertNil(text.caveat)
        XCTAssertEqual(text.source, T("verdict.unproven", FishingRegion.by.title), "der Hinweis bleibt immer stehen")
        XCTAssertNil(text.checked, "Ohne Beleg gibt es keinen Prüftag")
        let outcome = RuleCheck.evaluate(species: .brown_trout, region: .by, date: summer, length: length, calendar: calendar)
        XCTAssertTrue(VerdictText.isClear(outcome, length: length))
    }

    /// Liegt die ganze Spanne über dem Schonmaß, ist die Antwort „wohl darüber“. Der Vorbehalt der Schätzung bleibt sichtbar.
    func testGuessWhollyAboveTheMinimumIsAnAnswer() {
        let summer = date(hour: 12, day: 1, month: 7)
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        let text = verdict(.brown_trout, summer, guess)
        XCTAssertEqual(text.title, T("verdict.season.today.none", T("verdict.above.guess")))
        XCTAssertNotEqual(text.title, Verdict.measure.title)
        XCTAssertEqual(text.caveat, T("verdict.guess.note"))
        XCTAssertEqual(text.tone, .ink)
        let outcome = RuleCheck.evaluate(species: .brown_trout, region: .by, date: summer, length: guess, calendar: calendar)
        XCTAssertFalse(VerdictText.isClear(outcome, length: guess), "geschätzt reicht nie zum Mitnehmen")
        XCTAssertFalse(CatchResultView.asksForMeasure(outcome, length: guess))
    }

    /// Berührt oder unterschreitet die Spanne das Schonmaß, bleibt es beim Nachmessen oder Zurücksetzen.
    func testGuessTouchingTheMinimumIsNoAnswer() {
        let summer = date(hour: 12, day: 1, month: 7)
        for (low, mid, high) in [(26.0, 28.0, 30.0), (24, 27, 30), (18, 20, 22)] {
            let guess = LengthInfo.estimated(low: low, mid: mid, high: high)
            let outcome = RuleCheck.evaluate(species: .brown_trout, region: .by, date: summer, length: guess, calendar: calendar)
            XCTAssertFalse(VerdictText.isAboveByGuess(outcome, length: guess), "\(low)")
            XCTAssertNil(verdict(.brown_trout, summer, guess).caveat, "\(low)")
        }
        XCTAssertEqual(verdict(.brown_trout, summer, .estimated(low: 26, mid: 28, high: 30)).title, Verdict.measure.title)
        XCTAssertEqual(verdict(.brown_trout, summer, .estimated(low: 18, mid: 20, high: 22)).title, Verdict.undersized.title)
    }

    /// Über der Obergrenze eines Entnahmefensters gilt die Spanne nicht als „darüber“.
    func testGuessRespectsTheUpperLimit() {
        let rule = FishRule(minSizeCm: 50, minSizeArea: nil, seasons: [], maxSizeCm: 90)
        let outcome = RuleOutcome(verdict: .notVerified, rule: rule, tableFound: true, areaNote: nil, unproven: true)
        XCTAssertTrue(VerdictText.isAboveByGuess(outcome, length: .estimated(low: 60, mid: 64, high: 68)))
        XCTAssertFalse(VerdictText.isAboveByGuess(outcome, length: .estimated(low: 84, mid: 88, high: 92)))
        XCTAssertFalse(VerdictText.isAboveByGuess(outcome, length: .measured(64)))
        XCTAssertFalse(VerdictText.isAboveByGuess(outcome, length: .unknown))
    }

    func testVerdictTextWarnsInWords() {
        let spring = date(hour: 12, day: 1, month: 3)
        let summer = date(hour: 12, day: 1, month: 7)
        XCTAssertEqual(verdict(.pike, summer, .measured(42)).title, Verdict.undersized.title)
        XCTAssertEqual(verdict(.pike, summer, .measured(42)).tone, .bad)
        let closed = verdict(.pike, spring, .measured(70))
        XCTAssertEqual(closed.title, T("verdict.season.today", MonthDay(30, 4).text.glued))
        XCTAssertEqual(closed.tone, .bad)
        XCTAssertNil(closed.season, "sonst stünde die Schonzeit zweimal da")
        XCTAssertEqual(verdict(.sturgeon, summer, .unknown).title, Verdict.protected.title)
        for (species, day, length) in [(FishSpecies.pike, summer, LengthInfo.measured(42)), (.pike, spring, .measured(70)),
                                       (.sturgeon, summer, .unknown)] {
            let outcome = RuleCheck.evaluate(species: species, region: .by, date: day, length: length, calendar: calendar)
            XCTAssertFalse(VerdictText.isClear(outcome, length: length))
        }
    }

    /// Forelle in Bayern: im Juni keine Schonzeit, ab 1. Oktober schon. „Heute“ heißt es nur am Fangtag selbst.
    func testVerdictAnswersForTheDayOfTheCatch() {
        let june = date(hour: 12), october = date(hour: 12, day: 1, month: 10)
        let next = june.addingTimeInterval(86_400)
        XCTAssertEqual(verdict(.brown_trout, june, .measured(52)).title, T("verdict.season.today.none", T("verdict.above")))
        XCTAssertEqual(verdict(.brown_trout, june, .measured(52), now: next).title, T("verdict.season.day.none", T("verdict.above")))
        let end = MonthDay(15, 3).text.glued
        XCTAssertEqual(verdict(.brown_trout, october, .measured(52)).title, T("verdict.season.today", end))
        XCTAssertEqual(verdict(.brown_trout, october, .measured(52), now: october.addingTimeInterval(86_400)).title,
                       T("verdict.season.day", end))
    }

    /// „Keine Schonzeit“ steht nur da, wenn die Tabelle es für diesen Tag ohne Wenn und Aber hergibt.
    func testNoSeasonIsOnlyClaimedWhenTheTableSaysSo() {
        let day = date(hour: 12, day: 1, month: 11)
        let area = FishRule(minSizeCm: nil, minSizeArea: nil, seasons: [.range(MonthDay(1, 10), MonthDay(15, 3), area: "area.by.d")])
        func outcome(_ rule: FishRule?, note: String? = nil, lookalike: FishSpecies? = nil) -> RuleOutcome {
            RuleOutcome(verdict: .notVerified, rule: rule, tableFound: true, areaNote: note, lookalike: lookalike, unproven: true)
        }
        XCTAssertTrue(VerdictText.hasNoSeason(outcome(.free), date: day))
        XCTAssertFalse(VerdictText.hasNoSeason(outcome(area), date: day), "örtliche Schonzeit läuft")
        XCTAssertFalse(VerdictText.hasNoSeason(outcome(.free, note: "club.applied"), date: day))
        XCTAssertFalse(VerdictText.hasNoSeason(outcome(.free, lookalike: .salmon), date: day))
        XCTAssertFalse(VerdictText.hasNoSeason(outcome(nil), date: day))
        XCTAssertNotNil(verdict(.brown_trout, date(hour: 9), .measured(52)).season, "das Datum der Schonzeit steht immer dabei")
        XCTAssertNotNil(verdict(.brown_trout, date(hour: 9), .measured(20)).season, "die Zeile darunter bleibt")
        let free = VerdictText(outcome: outcome(.free), species: .perch, region: .by, length: .unknown, date: day, now: day)
        XCTAssertEqual(free.title, T("verdict.noRules"))
        XCTAssertNil(free.season)
        let local = VerdictText(outcome: outcome(area), species: .perch, region: .by, length: .unknown, date: day, now: day)
        XCTAssertEqual(local.title, T("verdict.noSize"))
        XCTAssertEqual(local.season, T("verdict.season.area"))
    }

    /// Die Schonzeit steht immer dabei, auch wenn sie gerade nicht läuft; nur örtliche Zeiten heißen auch so.
    func testVerdictNamesTheSeason() {
        let summer = date(hour: 12, day: 1, month: 7)
        let season = SeasonRule.range(MonthDay(1, 10), MonthDay(15, 3))
        XCTAssertEqual(verdict(.brown_trout, summer, .measured(52)).season, T("verdict.season.range", season.text))
        XCTAssertEqual(verdict(.brown_trout, summer, .measured(20)).season, T("verdict.season.line.today", season.text))
        XCTAssertEqual(VerdictText.seasonText(.free), T("verdict.season.none"))
        let local = FishRule(minSizeCm: nil, minSizeArea: nil, seasons: [.range(MonthDay(1, 10), MonthDay(15, 3), area: "area.by.d")])
        XCTAssertEqual(VerdictText.seasonText(local), T("verdict.season.area"))
    }

    // MARK: Länge und Herkunft

    /// Gemessen ist eine Zahl, geschätzt eine Spanne, und nur Gemessenes kann ein Rekord sein.
    func testLengthLabelNamesTheOrigin() {
        let measured = LengthLabel(.measured(52))
        XCTAssertEqual(measured.number, "52")
        XCTAssertEqual(measured.word, T("result.length.measured"))
        XCTAssertTrue(measured.canBeRecord)
        let guess = LengthLabel(.estimated(low: 49, mid: 52, high: 55))
        XCTAssertEqual(guess.number, T("result.range.short", "49", "55"))
        XCTAssertEqual(guess.word, T("measure.fromPhoto"))
        XCTAssertFalse(guess.canBeRecord)
        XCTAssertTrue(LengthLabel(.estimated(low: 52, mid: 52, high: 52)).number.hasPrefix("≈"), "ohne Spanne nie wie gemessen")
        XCTAssertEqual(LengthLabel(.unknown).number, "")
        XCTAssertFalse(LengthLabel(.unknown).canBeRecord)
        XCTAssertFalse(LengthLabel(.measured(0)).canBeRecord)
    }

    /// Dieselbe Herkunft am Fang, in den Rekorden und beim Teilen: Eine Schätzung schlägt nie einen Rekord.
    func testOriginAgreesWithTheRecordRule() {
        let measured = entry(.perch, 31, date: date(hour: 6, day: 1))
        let guess = guessed(.perch, low: 34, mid: 36, high: 38, date: date(hour: 9))
        for item in [measured, guess, entry(.pike, 0)] {
            XCTAssertEqual(item.lengthLabel.canBeRecord, item.lengthMeasured)
            if item.countsAsRecord { XCTAssertTrue(item.lengthLabel.canBeRecord) }
        }
        let span = T("unit.cm", T("result.range.short", "34", "38")).glued
        XCTAssertEqual(guess.lengthLabel.text, span)
        XCTAssertEqual(guess.displayLength, T("length.approx", span))
        XCTAssertFalse(CatchInsights.isRecord(guess, among: [measured, guess]))
        XCTAssertEqual(CatchInsights.records([measured, guess]).first.map { RecordShelves.shown($0) }, .measured(31))
        XCTAssertEqual(CatchInsights.records([guess]).first.map { RecordShelves.shown($0) }, .estimated(low: 34, mid: 36, high: 38))
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.perch.title, in: [guess]))
    }

    /// Liegt die gespeicherte Länge nicht in der Spanne des Fotos, wird keine Spanne behauptet.
    func testSpanOnlyWhenItFits() {
        let odd = guessed(.perch, low: 34, mid: 36, high: 38, stored: 70)
        XCTAssertNil(odd.shownLength.span)
        XCTAssertTrue(odd.lengthLabel.number.hasPrefix("≈"))
    }

    /// Fang mit geschätzter Länge aus einem Foto mit Maßband, Art bestätigt.
    private func guessed(_ species: FishSpecies, low: Double, mid: Double, high: Double, stored: Double? = nil,
                         date: Date = Date(timeIntervalSince1970: 1_780_000_000)) -> Catch {
        var analysis = CatchAnalysis.manual(species: species, name: species.title, lengthCm: mid)
        analysis.hasReference = true
        analysis.lengthLowCm = low
        analysis.lengthHighCm = high
        return Catch(analysis: analysis, species: species, region: .by, lengthCm: stored ?? mid, measured: false, bait: .worm, water: "",
                     released: true, photo: nil, date: date)
    }

    // MARK: Hängendes Lineal

    /// Die Maßlinie ist nur rot, wenn der Fisch sicher darunter liegt.
    func testMinimumIsRedOnlyBelow() {
        XCTAssertTrue(TapeMath.isBelow(.measured(23), minSize: 26))
        XCTAssertFalse(TapeMath.isBelow(.measured(26), minSize: 26))
        XCTAssertFalse(TapeMath.isBelow(.measured(52), minSize: 26))
        XCTAssertTrue(TapeMath.isBelow(.estimated(low: 20, mid: 22, high: 24), minSize: 26))
        XCTAssertFalse(TapeMath.isBelow(.estimated(low: 24, mid: 25, high: 27), minSize: 26))
        XCTAssertFalse(TapeMath.isBelow(.unknown, minSize: 26))
        XCTAssertFalse(TapeMath.isBelow(.measured(10), minSize: 0))
    }

    /// Unter jeder Rekordlinie bleiben 16 Punkte Luft, zwischen zwei Spalten auch.
    func testColumnsLeaveAir() {
        XCTAssertEqual(HangMath.air, 16)
        XCTAssertEqual(HangMath.gap, 16)
        let two = HangMath.columns([119, 132], room: 301)
        XCTAssertFalse(two.scrolls)
        XCTAssertEqual(two.widths.reduce(0, +) + HangMath.gap, 301, accuracy: 0.01)
        XCTAssertTrue(two.widths.allSatisfy { $0 >= 128 })
        let three = HangMath.columns([119, 132, 60], room: 301)
        XCTAssertTrue(three.scrolls)
        XCTAssertEqual(three.widths, [128, 132, 128])
        XCTAssertTrue(HangMath.columns([], room: 301).widths.isEmpty)
    }

    /// „Heute“: Der große Fisch lässt Platz für weitere Fänge und den Weg ohne Foto, wird aber nie zu klein.
    func testTodayLeavesRoomForTheRest() {
        XCTAssertEqual(HangMath.air, 16)
        XCTAssertEqual(TodayMath.height(room: 625, others: 0), 426)
        XCTAssertEqual(TodayMath.height(room: 625, others: 1), 343)
        XCTAssertEqual(TodayMath.height(room: 625, others: 2), 275)
        XCTAssertEqual(TodayMath.height(room: 625, others: 5), 275, "weitere Fänge rollen")
        XCTAssertEqual(TodayMath.height(room: 440, others: 1), 200)
        XCTAssertEqual(TodayMath.height(room: 900, others: 0), 460)
        // Mehrere hängen am selben Lineal; darunter bleibt Platz für ihre Worte, die alle auf einer Höhe beginnen.
        XCTAssertEqual(TodayMath.columns(room: 625, others: 0), 364, accuracy: 0.01)
        XCTAssertLessThan(TodayMath.columns(room: 625, others: 1), 364)
        XCTAssertEqual(TodayMath.columns(room: 300, others: 0), 200)
        XCTAssertEqual(TodayMath.columns(room: 900, others: 0), 460)
    }

    /// Heute: Worte stehen nur neben dem Fisch, wenn sie über seiner Zahl Platz haben.
    func testWordsBesideTheFishNeedRoom() {
        XCTAssertGreaterThanOrEqual(TodayMath.free(entry(.perch, 38), height: 400), 180)
        XCTAssertLessThan(TodayMath.free(entry(.perch, 9), height: 400), TodayMath.head)
    }

    /// Fangbuch: Die Linie jeder Zeile ist im selben Maßstab, ohne Länge steht keine da.
    func testLogLineIsToScale() {
        XCTAssertEqual(CatchRow.share(78, of: 78), 1)
        XCTAssertEqual(CatchRow.share(39, of: 78), 0.5)
        XCTAssertEqual(CatchRow.share(0, of: 78), 0)
        XCTAssertEqual(CatchRow.share(39, of: nil), 0)
        XCTAssertEqual(CatchRow.share(0, of: 0), 0)
    }

    /// Rekorde: höchstens drei je Anschlag, keiner fehlt, die Reihenfolge bleibt; auch ein zu breiter bekommt seine Reihe.
    func testShelvesHoldEveryFish() {
        XCTAssertEqual(HangMath.shelves([64, 110, 58, 54, 53, 90], room: 301), [0..<3, 3..<6])
        XCTAssertEqual(HangMath.shelves([400, 50], room: 301), [0..<1, 1..<2])
        XCTAssertEqual(HangMath.shelves([50, 50], room: 301, most: 1), [0..<1, 1..<2])
        XCTAssertTrue(HangMath.shelves([], room: 301).isEmpty)
        XCTAssertEqual(HangMath.shelfTop(78), 80)
        XCTAssertEqual(HangMath.shelfTop(0), 20)
    }

    /// Breite Fische machen das Lineal niedriger, nie den Fisch schmaler: Der Maßstab bleibt wahr.
    func testWideFishShortenTheRuler() {
        XCTAssertEqual(HangMath.height(most: 300, ratio: 0.27, share: 0.9, widest: 150), 300)
        let low = HangMath.height(most: 300, ratio: 0.65, share: 0.9, widest: 150)
        XCTAssertEqual(low * 0.65 * 0.9, 150, accuracy: 0.01)
    }

    /// Fangkarte: Keine Linie läuft durch Zahl oder Worte.
    func testCardKeepsLinesOutOfTheWords() {
        // Weit über dem Schonmaß: Die Zahl steht auf ihrer Linie, „Schonmaß“ darunter an seiner.
        XCTAssertEqual(CardPlan(low: 235, high: 235, minimum: 118, number: 68).label, .below)
        XCTAssertNil(CardPlan(low: 235, high: 235, minimum: 118, number: 68).numberTop)
        // Unter dem Schonmaß: Die Zahl rutscht unter beide Linien.
        let short = CardPlan(low: 150, high: 150, minimum: 170, number: 68)
        XCTAssertEqual(short.label, .below)
        XCTAssertGreaterThanOrEqual(short.numberTop ?? 0, 170 + CardPlan.word)
        // Knapp darüber: Zahl unter der Längenlinie, die Worte über der Maßlinie.
        let close = CardPlan(low: 180, high: 180, minimum: 170, number: 68)
        XCTAssertEqual(close.label, .above)
        XCTAssertGreaterThan(close.numberTop ?? 0, 180)
        // Neben dem Namen steht nie eine Linie mit Worten.
        XCTAssertEqual(CardPlan(low: 235, high: 235, minimum: 60, number: 68).label, .none)
        // Auf der Fangkarte steht die Art darüber: Auch ein kleines Schonmaß bekommt dann seine Worte.
        XCTAssertEqual(CardPlan(low: 235, high: 235, minimum: 60, number: 68, head: 0).label, .below)
        XCTAssertNil(CardPlan(low: 100, high: 100, minimum: nil, number: 68, head: 0).numberTop)
        for low in stride(from: CGFloat(10), through: 260, by: 10) {
            for minimum in stride(from: CGFloat(10), through: 260, by: 10) {
                let plan = CardPlan(low: low, high: low + 20, minimum: minimum, number: 52)
                let top = plan.numberTop ?? low - 52
                XCTAssertGreaterThanOrEqual(top, CardPlan.head, "\(low) \(minimum)")
                if plan.label != .none {
                    XCTAssertFalse(minimum > top && minimum < top + 52, "\(low) \(minimum)")
                }
            }
        }
    }

    /// Liegendes Lineal: volle Breite, hohe Fische verkleinern den Maßstab, nie ihr Seitenverhältnis.
    func testLyingRulerUsesTheWidth() {
        XCTAssertEqual(LyingMath.scale(width: 393, top: 60, ratio: 0.2, tallest: 136), 353 / 60, accuracy: 0.001)
        let tall = LyingMath.scale(width: 393, top: 40, ratio: 0.5, tallest: 136)
        XCTAssertEqual(tall * 40 * 0.5, 136, accuracy: 0.001)
        XCTAssertEqual(LyingMath.scale(width: 393, top: 0, ratio: 0.5, tallest: 136), 1)
        XCTAssertEqual(HangMath.end(393), 373)
        XCTAssertEqual(TapeMath.labelStep(scale: 2.4), 10)
        XCTAssertEqual(TapeMath.labelStep(scale: 2.4, room: 31), 20, "große Zahlen brauchen mehr Abstand")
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
        XCTAssertEqual(today, T("calendar.today", CatchTable.timeText(item.date, calendar: calendar)).glued + ", Ammersee")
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

    func testShelvesShowEstimateOnlyWithoutMeasurement() {
        let measured = SpeciesRecord(key: "a", name: "A", count: 2, longestCm: 60, longestDate: .now, longestMeasured: true,
                                     averageCm: 60, estimatedCm: 80, estimate: .estimated(low: 76, mid: 80, high: 84))
        XCTAssertEqual(RecordShelves.shown(measured), .measured(60))
        let guessed = SpeciesRecord(key: "b", name: "B", count: 1, longestCm: 0, longestDate: .now, longestMeasured: false,
                                    averageCm: 0, estimatedCm: 48, estimate: .estimated(low: 45, mid: 48, high: 51))
        XCTAssertEqual(RecordShelves.shown(guessed), .estimated(low: 45, mid: 48, high: 51))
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

    /// Eigene Fische auf „Ich“: ein Maßstab für alle, auch ein Wels bleibt im Bild, und keiner ragt über den Rand.
    func testOwnShoalKeepsProportions() {
        XCTAssertEqual(ShoalMath.scale(longest: 78) * 78, 170, accuracy: 0.001)
        XCTAssertEqual(ShoalMath.scale(longest: 220) * 220, 170, accuracy: 0.001)
        XCTAssertEqual(ShoalMath.scale(longest: 20), 3, "ein kleiner Fisch wird nicht aufgeblasen")
        XCTAssertEqual(ShoalMath.most, 12)
        let wide: [CGFloat] = [90, 80, 60, 50, 40, 40, 30]
        let rows = ShoalMath.rows(wide, room: 313)
        XCTAssertEqual(rows, [0..<4, 4..<7])
        for row in rows {
            let widths = Array(wide[row])
            let starts = ShoalMath.starts(widths, room: 313)
            for index in 1..<widths.count {
                XCTAssertGreaterThanOrEqual(starts[index], starts[index - 1] + widths[index - 1] + ShoalMath.gap - 0.001, "keiner überdeckt den anderen")
            }
            XCTAssertLessThanOrEqual((starts.last ?? 0) + (widths.last ?? 0), 313.001, "keiner ragt über den Rand")
        }
        XCTAssertEqual(ShoalMath.rows([400, 20], room: 313), [0..<1, 1..<2])
        XCTAssertTrue(ShoalMath.rows([], room: 313).isEmpty)
        // Wenige hängen groß in einer Reihe, zwölf in zwei, alle im selben Maßstab.
        let few = ShoalMath.plan([78, 31], ratios: [0.29, 0.49], room: 313)
        XCTAssertEqual(few.rows, [0..<2])
        XCTAssertEqual(few.scale, ShoalMath.scale(longest: 78))
        let cms: [Double] = [74, 71, 63, 58, 52, 48, 34, 34, 30, 27, 22]
        let ratios: [CGFloat] = [0.29, 0.51, 0.29, 0.33, 0.35, 0.61, 0.49, 0.35, 0.49, 0.4, 0.4]
        let many = ShoalMath.plan(cms, ratios: ratios, room: 313)
        XCTAssertEqual(many.rows.count, 2)
        XCTAssertEqual(many.rows.last?.upperBound, cms.count, "keiner fehlt")
        XCTAssertLessThan(many.scale, ShoalMath.scale(longest: 74))
        let filled = many.rows.map { row -> CGFloat in
            let widths: [CGFloat] = row.map { CGFloat(cms[$0]) * many.scale * ratios[$0] }
            return (ShoalMath.starts(widths, room: 313, most: 24).last ?? 0) + (widths.last ?? 0)
        }
        for end in filled {
            XCTAssertGreaterThan(end, 313 * 0.8, "Keine Reihe bleibt überwiegend leer")
            XCTAssertLessThanOrEqual(end, 313.001)
        }
        let loose = ShoalMath.starts([60, 50], room: 313)
        XCTAssertEqual(loose, [0, 74], "Platz genug: Sie stehen nebeneinander mit 14 Punkten Luft")
        XCTAssertEqual(ShoalMath.starts([60], room: 313), [0])
        XCTAssertTrue(ShoalMath.starts([], room: 313).isEmpty)
        // Fänge ohne Länge haben an der Latte keinen Platz, der längste hängt links.
        let shown = OwnShoal(catches: [entry(.perch, 31), entry(.roach, 0), entry(.pike, 78)]).fish
        XCTAssertEqual(shown.map(\.lengthCm), [78, 31])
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

    /// Das neueste eigene Foto trägt die Zeile eines Gewässers; Fänge ohne Foto oder von woanders zählen nicht.
    func testWaterShowsItsNewestPhoto() {
        let old = entry(.pike, 78, water: "Ammersee", date: date(hour: 6, day: 1))
        let new = entry(.perch, 0, water: "ammersee ", date: date(hour: 7, day: 2))
        let bare = entry(.zander, 58, water: "Ammersee", date: date(hour: 8, day: 3))
        XCTAssertNil(WaterStat.newestPhoto([old, new, bare], at: "ammersee"))
        for item in [old, new] { item.photo = Data([1]) }
        XCTAssertEqual(WaterStat.newestPhoto([old, new, bare], at: "ammersee")?.fishSpecies, .perch)
        XCTAssertNil(WaterStat.newestPhoto([old, new, bare], at: "loisach"))
        // Ein ausgewertetes Foto zeigt den Fisch. Ein älteres von Hand hinzugefügtes kann das Wasser zeigen und geht darum vor.
        var scanned = CatchAnalysis.manual(species: .perch, name: "Flussbarsch", lengthCm: 34)
        scanned.sizeBasis = "Maßband"
        new.analysisData = try? JSONEncoder().encode(scanned)
        XCTAssertTrue(new.photoShowsFish)
        XCTAssertEqual(WaterStat.newestPhoto([old, new, bare], at: "ammersee")?.fishSpecies, .pike)
        old.photo = nil
        XCTAssertEqual(WaterStat.newestPhoto([old, new, bare], at: "ammersee")?.fishSpecies, .perch)
    }

    /// Striche an Maul und Schwanzende nur, wo beide Punkte glaubhaft sind; ältere Fänge ohne das Feld bleiben lesbar.
    func testFishEndsAreCheckedAndOptional() throws {
        let good = FishEnds(mouthX: 0.1, mouthY: 0.5, tailX: 0.9, tailY: 0.5)
        XCTAssertEqual(good.checked, good)
        XCTAssertNil(FishEnds(mouthX: 0, mouthY: 0, tailX: 0, tailY: 0).checked, "nicht gefunden")
        XCTAssertNil(FishEnds(mouthX: 0.1, mouthY: 0.5, tailX: 1.4, tailY: 0.5).checked, "außerhalb")
        XCTAssertNil(FishEnds(mouthX: 0.4, mouthY: 0.5, tailX: 0.5, tailY: 0.5).checked, "zu nah beieinander")
        var analysis = CatchAnalysis.manual(species: .pike, name: "Hecht", lengthCm: 74)
        let bare = try JSONEncoder().encode(analysis)
        XCTAssertFalse(String(decoding: bare, as: UTF8.self).contains("fish_ends"))
        XCTAssertNil(try JSONDecoder().decode(CatchAnalysis.self, from: bare).ends)
        analysis.ends = good
        XCTAssertEqual(try JSONDecoder().decode(CatchAnalysis.self, from: JSONEncoder().encode(analysis)).cleaned.ends, good)
    }

    /// Das Foto füllt seine Fläche immer, der Fisch rückt so weit in die Mitte, wie das Bild reicht, und die Striche stehen quer zu ihm.
    func testPhotoFrameCentersTheFish() {
        let box = CGSize(width: 300, height: 100), image = CGSize(width: 1500, height: 1000)
        XCTAssertEqual(PhotoFrame.rect(image: image, box: box, ends: nil), CGRect(x: 0, y: -50, width: 300, height: 200))
        let low = FishEnds(mouthX: 0.1, mouthY: 0.6, tailX: 0.9, tailY: 0.6)
        let rect = PhotoFrame.rect(image: image, box: box, ends: low)
        XCTAssertEqual(rect.minY, -70, accuracy: 0.001)
        XCTAssertEqual(PhotoFrame.rect(image: image, box: box, ends: FishEnds(mouthX: 0.1, mouthY: 1, tailX: 0.9, tailY: 1)).minY, -100, accuracy: 0.001)
        let marks = PhotoFrame.marks(low, in: rect, reach: 40)
        XCTAssertEqual(marks.count, 2)
        XCTAssertEqual(marks[0].from.x, 30, accuracy: 0.001)
        XCTAssertEqual(marks[0].to.x, 30, accuracy: 0.001)
        XCTAssertEqual(abs(marks[1].to.y - marks[1].from.y), 80, accuracy: 0.001)
        XCTAssertEqual(marks[1].to.x, 270, accuracy: 0.001)
        XCTAssertEqual(PhotoFrame.reach(low, in: rect), 240 * PhotoFrame.share, accuracy: 0.001)
    }

    /// Die Striche enden vor den Zahlen des Maßbands: „52“ und „23“ auf den Beispielfotos bleiben lesbar.
    func testMarksEndBeforeTheNumbersOnTheTape() throws {
        // Lage der Ziffern auf den Bildern (1536 × 1024): Kante, die dem Fisch am nächsten ist.
        let numbers: [String: CGFloat] = ["demo-forelle": 738, "demo-forelle-klein": 690, "demo-barsch": 797]
        let frame = CGRect(x: 0, y: 0, width: 1536, height: 1024)
        for (name, edge) in numbers {
            let ends = try XCTUnwrap(DemoPhoto.ends[name])
            let line = CGFloat(ends.mouthY) * 1024
            XCTAssertLessThan(PhotoFrame.reach(ends, in: frame), abs(edge - line) - 5, name)
            XCTAssertGreaterThan(PhotoFrame.reach(ends, in: frame), 100, "\(name): so hoch wie die Schwanzflosse")
            // Auch das Schonmaß verdeckt seine Zahl nicht.
            let minimum = try XCTUnwrap(PhotoFrame.minimumLine(ends, share: 0.5, in: frame, box: frame.size))
            XCTAssertLessThan(minimum.to.y, edge - 5, name)
        }
    }

    /// Große Schrift: Über der festen Leiste stehen nur ganze Zeilen.
    func testFoldShowsWholeLinesOnly() {
        XCTAssertEqual(FangFold.shown(top: 0, height: 100, line: 50, fold: 200), 100)
        XCTAssertEqual(FangFold.shown(top: 0, height: 100, line: 48, fold: 80), 50)
        XCTAssertEqual(FangFold.shown(top: 60, height: 100, line: 50, fold: 80), 0)
        XCTAssertEqual(FangFold.shown(top: 90, height: 100, line: 50, fold: 80), 0)
        XCTAssertEqual(FangFold.shown(top: 0, height: 100, line: 50, fold: .infinity), 100)
    }

    /// Bezahlseite in größter Schrift: Ein Satz steht ganz über der Leiste oder gar nicht.
    func testFoldNeverCutsASentence() {
        XCTAssertEqual(FangFold.whole(top: 0, height: 100, fold: 200), 100)
        XCTAssertEqual(FangFold.whole(top: 100, height: 100, fold: 200), 100, "genau passend")
        XCTAssertEqual(FangFold.whole(top: 120, height: 100, fold: 200), 0)
        XCTAssertEqual(FangFold.whole(top: 0, height: 100, fold: .infinity), 100)
    }

    /// Größte Schrift: Das Foto gibt nach, damit Antwort und Quelle ganz über der Leiste stehen.
    func testPhotoGivesWayToTheAnswer() {
        XCTAssertEqual(FangFold.photo(usual: 230, least: 110, below: 300, fold: 600), 230)
        XCTAssertEqual(FangFold.photo(usual: 230, least: 110, below: 420, fold: 600), 180)
        XCTAssertEqual(FangFold.photo(usual: 230, least: 110, below: 560, fold: 600), 110)
        XCTAssertEqual(FangFold.photo(usual: 230, least: 110, below: 0, fold: 600), 230, "vor der ersten Messung")
        XCTAssertEqual(FangFold.photo(usual: 230, least: 110, below: 420, fold: .infinity), 230)
    }

    /// Die Linie „Jetzt“ lässt die Zeile eines fast gleichzeitigen Fangs frei.
    func testNowLineLeavesRoomForDots() {
        XCTAssertEqual(BiteLanes.pieces(from: 0, to: 100, around: [], free: 10), [0...100])
        XCTAssertEqual(BiteLanes.pieces(from: 0, to: 100, around: [40], free: 10), [0...30, 50...100])
        XCTAssertEqual(BiteLanes.pieces(from: 0, to: 100, around: [5, 98], free: 10), [15...88])
        XCTAssertEqual(BiteLanes.pieces(from: 0, to: 100, around: [120], free: 10), [0...100])
    }

    /// Das Schonmaß verdrängt keine Zahl vom Lineal: 26 und 30 stehen beide da, die 26 rückt nur ein wenig ab.
    func testMinimumKeepsTheTensOnTheRuler() throws {
        XCTAssertEqual(TapeMath.minimumSpot(line: 260, step: 100, gap: 15), 260, "genug Platz")
        XCTAssertEqual(try XCTUnwrap(TapeMath.minimumSpot(line: 80, step: 31, gap: 15)), 78, accuracy: 0.001, "26 neben 30")
        XCTAssertEqual(try XCTUnwrap(TapeMath.minimumSpot(line: 105, step: 50, gap: 15)), 115, accuracy: 0.001, "unter der Zehnerzahl")
        XCTAssertEqual(try XCTUnwrap(TapeMath.minimumSpot(line: 150, step: 30, gap: 15)), 150, accuracy: 0.001, "genau auf der 50")
        XCTAssertNil(TapeMath.minimumSpot(line: 65, step: 25, gap: 15), "kein Platz zwischen zwei Zahlen")
    }

    /// Das Schonmaß liegt im Foto dort, wo es am Maßband steht; berührt die Schätzung es, steht keine Linie da.
    func testMinimumLineInThePhoto() throws {
        XCTAssertNil(PhotoMinimum(info: .unknown, minSize: 26))
        XCTAssertNil(PhotoMinimum(info: .measured(34), minSize: 0))
        XCTAssertNil(PhotoMinimum(info: .estimated(low: 24, mid: 26, high: 28), minSize: 26))
        let above = try XCTUnwrap(PhotoMinimum(info: .measured(52), minSize: 26))
        XCTAssertEqual(above.share, 0.5, accuracy: 0.001)
        XCTAssertFalse(above.isBelow)
        XCTAssertTrue(try XCTUnwrap(PhotoMinimum(info: .measured(23), minSize: 26)).isBelow)
        let box = CGSize(width: 390, height: 260), frame = CGRect(origin: .zero, size: box)
        let ends = FishEnds(mouthX: 0.1, mouthY: 0.5, tailX: 0.9, tailY: 0.5)
        let line = try XCTUnwrap(PhotoFrame.minimumLine(ends, share: 0.5, in: frame, box: box))
        XCTAssertEqual(line.from.x, 195, accuracy: 0.001)
        XCTAssertEqual(line.to.x, 195, accuracy: 0.001)
        XCTAssertEqual(line.label.x, 195, accuracy: 0.001)
        XCTAssertLessThan(line.from.y, 0, "vom oberen Bildrand")
        XCTAssertEqual(line.to.y, 130 + 312 * PhotoFrame.minimumShare, accuracy: 0.001, "endet vor den Ziffern des Maßbands")
        // Schaut der Fisch nach rechts, endet die Linie genauso unten.
        let turned = FishEnds(mouthX: 0.9, mouthY: 0.5, tailX: 0.1, tailY: 0.5)
        let back = try XCTUnwrap(PhotoFrame.minimumLine(turned, share: 0.5, in: frame, box: box))
        XCTAssertEqual(back.to.y, line.to.y, accuracy: 0.001)
        XCTAssertNil(PhotoFrame.minimumLine(ends, share: 1.3, in: frame, box: box), "neben dem Bild")
        // Stehender Fisch: Die Linie liegt waagerecht, das Schild am rechten Rand.
        let upright = FishEnds(mouthX: 0.5, mouthY: 0.1, tailX: 0.5, tailY: 0.9)
        let level = try XCTUnwrap(PhotoFrame.minimumLine(upright, share: 0.5, in: frame, box: box))
        XCTAssertEqual(level.label.y, 130, accuracy: 0.001)
        XCTAssertEqual(level.label.x, 390 - PhotoFrame.labelRoom(1).width, accuracy: 0.001)
        // Mit großer Schrift wächst das Schild und bleibt ganz im Bild.
        let near = try XCTUnwrap(PhotoFrame.minimumLine(ends, share: 0, in: frame, box: box, scale: 1.7))
        XCTAssertEqual(near.label.x, PhotoFrame.labelRoom(1.7).width, accuracy: 0.001)
        XCTAssertGreaterThan(near.label.y, 28 * 1.7 / 2)
    }

    /// Sehr große Schrift: Das Schild steht unter dem Maßband statt über der Hand, auf allen iPhone-Breiten.
    func testLargeMinimumLabelLeavesTheHandFree() throws {
        let ends = try XCTUnwrap(DemoPhoto.ends["demo-forelle"]), scale: CGFloat = 19 / 13
        for width in [375.0, 393, 402, 440] {
            let box = CGSize(width: width, height: 230)
            let frame = PhotoFrame.rect(image: CGSize(width: 1536, height: 1024), box: box, ends: ends)
            let label = try XCTUnwrap(PhotoFrame.lowLabel(ends, share: 0.5, in: frame, box: box, scale: scale), "\(width)")
            // Unterkante des Maßbands auf dem Bild: 771 von 1024.
            XCTAssertGreaterThan(label.y - 14 * scale, frame.minY + frame.height * 771 / 1024 - 1, "\(width)")
            XCTAssertLessThanOrEqual(label.y + 14 * scale, 230)
        }
        let upright = FishEnds(mouthX: 0.5, mouthY: 0.1, tailX: 0.5, tailY: 0.9), box = CGSize(width: 390, height: 260)
        XCTAssertNil(PhotoFrame.lowLabel(upright, share: 0.5, in: CGRect(origin: .zero, size: box), box: box, scale: scale))
    }

    /// Eine Schätzung liegt als Band im Foto: von der kürzesten bis zur längsten Länge, unten so weit wie die Linie des Schonmaßes.
    func testEstimatedSpanLiesInThePhoto() throws {
        XCTAssertNil(PhotoFrame.spanShares(.measured(52)))
        let shares = try XCTUnwrap(PhotoFrame.spanShares(.estimated(low: 45, mid: 50, high: 55)))
        XCTAssertEqual(shares.lowerBound, 0.9, accuracy: 0.001)
        XCTAssertEqual(shares.upperBound, 1.1, accuracy: 0.001)
        let box = CGSize(width: 390, height: 260)
        let ends = FishEnds(mouthX: 0.1, mouthY: 0.5, tailX: 0.8, tailY: 0.5)
        let corners = PhotoFrame.spanCorners(ends, shares: shares, in: CGRect(origin: .zero, size: box), box: box)
        XCTAssertEqual(corners.count, 4)
        XCTAssertEqual(corners[3].x, 39 + 273 * 0.9, accuracy: 0.001)
        XCTAssertEqual(corners[2].x, 39 + 273 * 1.1, accuracy: 0.001)
        XCTAssertEqual(corners[2].y, 130 + 273 * PhotoFrame.minimumShare, accuracy: 0.001)
        XCTAssertLessThan(corners[0].y, 0)
    }

    /// Nur ein Foto, auf dem der Fisch ganz zu sehen ist, ersetzt die Zeichnung am Lineal.
    func testPhotoMeasuresOnlyWhenTheFishIsWhole() {
        let box = CGSize(width: 393, height: 262)
        let lying = FishEnds(mouthX: 0.05, mouthY: 0.5, tailX: 0.95, tailY: 0.5)
        XCTAssertTrue(PhotoFrame.shows(lying, image: CGSize(width: 1536, height: 1024), box: box))
        let standing = FishEnds(mouthX: 0.5, mouthY: 0.05, tailX: 0.5, tailY: 0.95)
        XCTAssertFalse(PhotoFrame.shows(standing, image: CGSize(width: 1024, height: 1536), box: box))
    }

    /// Jeder Fang steht auf „Heute“ einmal: Lineal, Worte und leise Wege füllen genau die Seite über dem Knopf. Das Gewässer steht einmal
    /// unter dem Datum, wenn es für alle gilt.
    func testTodayUsesTheWholePageForTheRuler() {
        for room in [CGFloat(480), 560, 625, 700] {
            XCTAssertLessThanOrEqual(TodayMath.columns(room: room, others: 0) + TodayMath.words, max(room, 200 + TodayMath.words))
        }
        XCTAssertGreaterThan(TodayMath.columns(room: 625, others: 0) / 60, 5.4, "Punkte je Zentimeter bei zwei Barschen und Forellen")
        XCTAssertEqual(TodayMath.commonPlace(["Bergfluss", " Bergfluss "]), "Bergfluss")
        XCTAssertNil(TodayMath.commonPlace(["Bergfluss", "Ammersee"]))
        XCTAssertNil(TodayMath.commonPlace(["Bergfluss", ""]))
        XCTAssertNil(TodayMath.commonPlace(["", ""]))
        XCTAssertNil(TodayMath.commonPlace([]))
        XCTAssertEqual(TodayMath.caption(origin: "", isRecord: true, time: "09:12"), T("record.word") + " · 09:12")
        XCTAssertEqual(TodayMath.caption(origin: "", isRecord: false, time: "09:12"), "09:12")
        XCTAssertTrue(TodayMath.caption(origin: T("length.estimated.word"), isRecord: false, time: "09:12").hasPrefix(T("length.estimated.word")))
    }

    /// Die Beispiele sind so lang, wie das Maßband auf ihrem Foto zeigt.
    func testDemoPhotosKnowTheirEnds() {
        for name in ["demo-forelle", "demo-forelle-klein", "demo-barsch", "demo-hecht", "demo-zander"] {
            XCTAssertNotNil(DemoPhoto.ends[name]?.checked, name)
            XCTAssertNotNil(ScreenshotSupport.demoFile(name), name)
        }
    }

    /// Zahl und Bild auf „Ich“ passen zusammen: Fehlt an der Latte ein Fang, steht da, warum.
    func testShoalTextExplainsMissingFish() {
        XCTAssertNil(ProfileScreen.shoalText([]))
        XCTAssertNil(ProfileScreen.shoalText([entry(.perch, 31)]))
        XCTAssertEqual(ProfileScreen.shoalText([entry(.perch, 31), entry(.pike, 78), entry(.roach, 0)]),
                       CatchTable.list(T("me.shoal.hung", 2), T("me.shoal.without", 1)))
        let many = (0..<14).map { _ in entry(.perch, 31) }
        XCTAssertEqual(ProfileScreen.shoalText(many), T("me.shoal.latest", 12))
    }

    // MARK: Seiten

    /// Passt der Inhalt nicht über die Knöpfe, rollen sie mit; vor der ersten Messung bleiben sie unten.
    func testActionsRollWhenThePageIsTooShort() {
        XCTAssertFalse(PageFit.rolls(content: 0, actions: 0, page: 0))
        XCTAssertFalse(PageFit.rolls(content: 600, actions: 58, page: 759))
        XCTAssertTrue(PageFit.rolls(content: 700, actions: 58, page: 759))
        XCTAssertFalse(PageFit.rolls(content: 688, actions: 58, page: 759), "genau passend")
    }

    /// Bei großer Schrift bleibt ein einzelner Knopf stehen, zwei hohe rollen mit, sonst bliebe zu wenig Seite.
    func testButtonStaysOnlyWhileItLeavesRoom() {
        XCTAssertTrue(PageFit.holds(actions: 80, page: 818))
        XCTAssertFalse(PageFit.holds(actions: 170, page: 818))
        XCTAssertFalse(PageFit.holds(actions: 0, page: 818), "noch nicht gemessen")
        XCTAssertFalse(PageFit.holds(actions: 80, page: 0))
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
        XCTAssertEqual(FangStyle.bounded(17, huge), 17 * 2.6, accuracy: 0.01, "der Text wächst bis zur größten Stufe mit")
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

    /// Verkauft wird die Schätzung aus dem Foto, also zeigt die Bezahlseite nie einen selbst gemessenen Fang.
    func testPaywallShowsOwnNewestEstimate() {
        XCTAssertNil(FangPaywall.shown([entry(.pike, 78)]))
        let old = guessed(.pike, low: 74, mid: 78, high: 82, date: date(hour: 6, day: 1))
        let new = guessed(.perch, low: 34, mid: 36, high: 38, date: date(hour: 6))
        let measured = entry(.zander, 58, date: date(hour: 8))
        XCTAssertNil(FangPaywall.shown([old]), "ohne Foto nichts Eigenes")
        for item in [old, new, measured] { item.photo = Data([1]) }
        XCTAssertEqual(FangPaywall.shown([old, new, measured])?.fishSpecies, .perch)
    }

    /// Der Preis steht in der Zeile und im Satz am Knopf; die Probezeit nur dort, wo es sie gibt.
    func testPlansNameThePrice() {
        let plans = FangPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.isYearly), [true, false])
        for plan in plans {
            XCTAssertTrue(plan.title.contains(plan.price.glued), plan.title)
            XCTAssertTrue(plan.charge.contains(plan.price.glued), plan.charge)
        }
        XCTAssertTrue(plans[0].charge.contains(T("pay.trial.short", 7)))
        XCTAssertFalse(plans[1].charge.contains(T("pay.trial.short", 7)))
        XCTAssertEqual(plans[0].button(), T("pay.trial", 7))
        XCTAssertEqual(plans[0].button(short: true), T("pay.trial.short", 7))
        XCTAssertEqual(plans[1].button(), T("pay.start.month"))
        XCTAssertEqual(plans[1].detail, T("pay.now"))
    }

    /// Betrag, Tag der ersten Abbuchung und Kündigungsweg stehen auf der Bezahlseite.
    func testPlansNameFirstChargeDayAndCancelPath() throws {
        let plans = FangPlan.samples(AppRecipe.config.subscriptions)
        let today = try XCTUnwrap(FangClock.day("2026-06-13"))
        let later = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: today))
        let yearly = plans[0].chargeText(today: today), monthly = plans[1].chargeText(today: today)
        XCTAssertTrue(yearly.contains(T("pay.charge.first", FangPlan.dayText(later))), yearly)
        XCTAssertTrue(monthly.contains(T("pay.charge.first", FangPlan.dayText(today))), monthly)
        for plan in plans { XCTAssertTrue(plan.cancelPath.hasPrefix(T("pay.cancel.path")), plan.cancelPath) }
        for plan in plans {
            XCTAssertTrue(plan.renewalLine.contains(plan.price.glued), "Betrag und Verlängerung stehen fest am Knopf")
            XCTAssertNotEqual(plan.renewalLine, T("paywall.renewsLine"))
        }
        XCTAssertTrue(plans[0].cancelPath.hasSuffix(T("pay.cancel.trial")))
        XCTAssertFalse(plans[1].cancelPath.contains(T("pay.cancel.trial")))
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

    /// Der gewählte Köder steht beim Öffnen vorn, die anderen behalten ihre Reihenfolge, keiner geht verloren.
    func testChosenBaitComesFirst() {
        XCTAssertEqual(BaitPicker.ordered([.worm, .dough, .deadbait], first: .deadbait), [.deadbait, .worm, .dough])
        XCTAssertEqual(BaitPicker.ordered([.worm, .dough], first: .worm), [.worm, .dough])
        XCTAssertEqual(BaitPicker.ordered([.worm, .dough], first: .fly), [.worm, .dough])
    }
}
