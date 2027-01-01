import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Laechelcheck

final class LaechelcheckTests: XCTestCase {
    private func demo() throws -> SmileAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        return try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.stage, 8, "am Beispielbild gemessen, siehe testDemoStagesAreMeasured")
        XCTAssertEqual(analysis.stageRange, 7...9)
        XCTAssertEqual(analysis.conditions.comparability, .good)
        XCTAssertEqual(analysis.trustLevel, .medium, "höchstens mittel, bis Testfotos die Licht-Schwankung messen")
    }

    func testScaleOrderMatchesProxy() {
        XCTAssertEqual(ShadeScale.codes.count, 16)
        XCTAssertEqual(ShadeScale.stage(of: "B1"), 1)
        XCTAssertEqual(ShadeScale.stage(of: "c4"), 16)
        XCTAssertEqual(ShadeScale.stage(of: "Unsinn"), 5)
        XCTAssertEqual(ShadeScale.code(of: 0), "B1")
        XCTAssertEqual(ShadeScale.code(of: 99), "C4")
        XCTAssertEqual(ShadeScale.group(of: 1), 1)
        XCTAssertEqual(ShadeScale.group(of: 6), 2)
        XCTAssertEqual(ShadeScale.group(of: 16), 4)
    }

    /// Ohne weißes Blatt nie „recht sicher“; mit Blitz oder halb verdeckten Zähnen immer „unsicher“.
    func testConfidenceIsCapped() throws {
        var noPaper = try demo()
        noPaper.photo.whiteReference = "none"
        XCTAssertEqual(noPaper.trustLevel, .medium)
        XCTAssertEqual(noPaper.conditions.comparability, .fair)

        var flash = try demo()
        flash.photo.lighting = "flash"
        XCTAssertEqual(flash.trustLevel, .low)
        XCTAssertEqual(flash.conditions.comparability, .poor)

        var partial = try demo()
        partial.teethVisible = "partial"
        XCTAssertEqual(partial.trustLevel, .low)
    }

    func testRangeIsAlwaysOrdered() throws {
        var odd = try demo()
        odd.shade.lighterBound = "C4"
        odd.shade.darkerBound = "B1"
        XCTAssertTrue(odd.stageRange.contains(odd.stage))
    }

    /// Zwei oder drei Fotos ergeben nie „heller“ oder „dunkler“, egal wie groß der Unterschied ist.
    func testNoVerdictBeforeTheFourthPhoto() {
        func good(_ stages: [Int]) -> [ShadeReading] { .weekly(stages) }
        XCTAssertNil(ShadeTrend.overall([]))
        XCTAssertEqual(ShadeTrend.overall(good([16])), .tooEarly(3))
        XCTAssertEqual(ShadeTrend.overall(good([16, 1])), .tooEarly(2))
        XCTAssertEqual(ShadeTrend.overall(good([1, 16, 16])), .tooEarly(1))
        XCTAssertEqual(ShadeTrend.overall(good([16, 16, 1, 1])), .brighter(15))
        XCTAssertEqual(ShadeTrend.tooEarly(1).verdict, T("early.left.one", 3, 4))
        XCTAssertEqual(ShadeTrend.tooEarly(3).verdict, T("early.left.many", 3, 1, 4))
        XCTAssertEqual(ShadeTrend.tooEarly(2).title, T("early.title"))
    }

    /// Lächeln als Farbfelder: Blatt links, Haut in der Mitte, dunkler Hintergrund, auf Wunsch ein Fenster hinten rechts.
    private func grid(paper: ColorGrid.Cell?, light: (Double, Double, Double) = (1, 1, 1), window: ColorGrid.Cell? = nil) -> ColorGrid {
        let side = 64
        return ColorGrid(side: side, aspect: 1, cells: (0..<side * side).map { index in
            let x = index % side, y = index / side
            if let window, x >= 54, y < 20 { return window }
            if let paper, x < 16, (20...50).contains(y) { return paper }
            if (18...52).contains(x) { return ColorGrid.Cell(red: 0.74 * light.0, green: 0.6 * light.1, blue: 0.53 * light.2) }
            return ColorGrid.Cell(red: 0.3, green: 0.3, blue: 0.3)
        })
    }

    private let gridMouth = CGRect(x: 27.0 / 64, y: 38.0 / 64, width: 17.0 / 64, height: 9.0 / 64)

    func testLightCheckOnPaper() {
        func cast(_ red: Double, _ green: Double, _ blue: Double) -> LightCheck.Cast? {
            LightCheck.measure(grid(paper: ColorGrid.Cell(red: red, green: green, blue: blue)), mouth: gridMouth)?.cast
        }
        XCTAssertEqual(cast(0.9, 0.9, 0.9), .neutral)
        XCTAssertEqual(cast(0.93, 0.9, 0.82), .warm)
        XCTAssertEqual(cast(0.75, 0.85, 0.95), .cool)
        XCTAssertEqual(cast(1, 1, 1), .clipped, "ausgebrannt ist nicht neutral")
        XCTAssertNil(cast(0.2, 0.2, 0.2), "zu dunkel: keine Aussage")
        XCTAssertNil(LightCheck.measure(grid(paper: nil), mouth: gridMouth), "ohne Blatt keine Aussage")
    }

    /// Das Hellste im Bild ist oft ein Fenster. Es darf das gelbe Blatt nicht neutral aussehen lassen.
    func testWindowIsNeverThePaper() {
        let window = ColorGrid.Cell(red: 1, green: 1, blue: 1)
        let warmPaper = grid(paper: ColorGrid.Cell(red: 0.95, green: 0.88, blue: 0.75), light: (1.05, 0.95, 0.78), window: window)
        XCTAssertEqual(LightCheck.measure(warmPaper, mouth: gridMouth)?.cast, .warm)
        XCTAssertNil(LightCheck.measure(grid(paper: nil, window: window), mouth: gridMouth))
    }

    /// Nur ein neutral gemessenes Blatt macht ein Foto gut vergleichbar; Farbstich und Überbelichtung zählen nie.
    func testOnlyMeasuredNeutralLightIsGood() throws {
        let analysis = try demo()
        func quality(_ cast: LightCheck.Cast?) -> Comparability {
            analysis.conditions.adjustedComparability(light: cast.map { LightCheck.Result(warmth: 0, cast: $0) })
        }
        XCTAssertEqual(quality(.neutral), .good)
        XCTAssertEqual(quality(nil), .fair)
        for cast in [LightCheck.Cast.warm, .cool, .clipped] { XCTAssertEqual(quality(cast), .poor, cast.rawValue) }
        for lighting in ["too_dark", "mixed", "flash", "too_warm", "too_cool"] {
            var bad = analysis
            bad.photo.lighting = lighting
            XCTAssertEqual(bad.conditions.comparability, .poor, "\(lighting) zählt auch mit Blatt nicht")
        }
    }

    func testStainLoadLevels() {
        XCTAssertEqual(StainLoad.level(points: 0), .low)
        XCTAssertEqual(StainLoad.level(points: 10), .low)
        XCTAssertEqual(StainLoad.level(points: 11), .medium)
        XCTAssertEqual(StainLoad.level(points: 26), .high)
    }

    func testCareTipsPreferDiaryAndDeduplicate() {
        let tips = CareTips.merged(diary: [.coffee], habits: ["coffee", "red_wine"], ai: ["A", "A", "B", "C"])
        XCTAssertEqual(tips.first, StainKind.coffee.tip)
        XCTAssertEqual(tips[1], StainKind.redWine.tip)
        XCTAssertEqual(tips.count, 3)
        XCTAssertEqual(Set(tips).count, tips.count)
    }

    func testDentistDueDate() {
        let last = Date(timeIntervalSince1970: 1_700_000_000)
        let due = DentistPlan.nextDue(lastVisit: last, months: 6)
        let months = Calendar.current.dateComponents([.month], from: last, to: due!).month
        XCTAssertEqual(months, 6)
        XCTAssertNil(DentistPlan.nextDue(lastVisit: nil, months: 6))
    }

    func testColourCastIsNeverComparable() throws {
        var warm = try demo()
        warm.photo.lighting = "too_warm"
        XCTAssertEqual(warm.conditions.comparability, .poor)
        var cool = try demo()
        cool.photo.lighting = "too_cool"
        XCTAssertEqual(cool.conditions.comparability, .poor)
        XCTAssertEqual(ShadeTrend.overall([ShadeReading(stage: 9, quality: .good, date: .now), ShadeReading(stage: 4, quality: .poor, date: .now)]), .notComparable)
    }

    /// Messlatte Nr. 37: Ein kaum vergleichbares Foto zählt in keiner Folgeansicht (Vergleich, Bilanz, Export).
    func testPoorPhotoNeverCountsInFollowUpViews() throws {
        let good = try demo()
        var warm = try demo()
        warm.photo.lighting = "too_warm"
        warm.shade.nearest = "B1"
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let first = SmileCheck(analysis: good, photo: nil, date: start)
        let poor = SmileCheck(analysis: warm, photo: nil, date: start.addingTimeInterval(86_400 * 7))
        context.insert(first)
        context.insert(poor)
        XCTAssertFalse(poor.countsInTrend)
        XCTAssertEqual(TrendSet.comparable([poor, first]).map(\.id), [first.id])
        // Bilanz: nur ein vergleichbares Foto, also keine Aussage statt „viel heller“.
        XCTAssertNil(WhiteningPlan.balance(checks: [first, poor], since: start))
        XCTAssertTrue(HistoryExport.csv([first, poor]).contains(T("export.inTrend.no")))
    }

    /// Absturz unter iOS 17: Eine Aufgabe las das Foto eines gerade gelöschten Eintrags. `isGone` muss das vorher sagen.
    @MainActor
    func testDeletedCheckIsGoneButUnsavedIsNot() throws {
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let check = SmileCheck(analysis: try demo(), photo: Data([1, 2, 3]))
        XCTAssertFalse(check.isGone, "nie eingefügt: Beispiele bleiben lesbar")
        context.insert(check)
        XCTAssertFalse(check.isGone)
        try context.save()
        XCTAssertFalse(check.isGone)
        context.delete(check)
        try context.save()
        XCTAssertTrue(check.isGone)
    }

    // MARK: Aussagen (SmileStory)

    private func check(_ nearest: String, daysAgo: Int = 0, lighting: String = "daylight", paper: Bool = true) throws -> SmileCheck {
        var analysis = try demo()
        analysis.shade.nearest = nearest
        analysis.shade.lighterBound = nearest
        analysis.shade.darkerBound = nearest
        analysis.photo.lighting = lighting
        analysis.photo.whiteReference = paper ? "paper_visible" : "none"
        return SmileCheck(analysis: analysis, photo: nil, date: Date(timeIntervalSince1970: 1_765_000_000 - Double(daysAgo) * 86_400),
                          light: LightCheck.Result(warmth: 0, cast: .neutral))
    }

    /// Heute und Verlauf: bis zum dritten zählenden Foto Fortschritt und aktuelle Stufe, ab dem vierten das Ergebnis der ganzen Reihe.
    func testStoryNeedsFourPhotos() throws {
        let first = try check("A3", daysAgo: 28), second = try check("A3", daysAgo: 21), third = try check("A2", daysAgo: 7), newest = try check("A2")
        XCTAssertNil(SmileStory.overall([]))
        let latest = T("early.latest", SmileStory.shade(stage: third.stage, low: third.lowStage, high: third.highStage))
        let early = try XCTUnwrap(SmileStory.overall([third, second, first]))
        XCTAssertEqual(early.title, T("early.title"))
        XCTAssertEqual(early.detail, T("early.left.one", 3, 4) + " " + latest)
        XCTAssertEqual(SmileStory.overall([first])?.title, T("early.title"))
        let story = try XCTUnwrap(SmileStory.overall([newest, third, second, first]))
        XCTAssertEqual(story.title, T("trend.brighter", 4))
        XCTAssertEqual(story.detail, T("story.mean", Day.long(first.date)))
    }

    /// Vergleichen: Das vorige Foto allein bekommt nie ein Urteil, auch nicht bei großem Unterschied.
    func testPairOfPhotosIsNeverJudged() throws {
        let first = try check("A3", daysAgo: 28), second = try check("A3", daysAgo: 21), third = try check("C4", daysAgo: 7), newest = try check("B1")
        let list = [newest, third, second, first]
        XCTAssertEqual(SmileStory.compared(list, isAgainstFirst: false)?.story.title, T("compare.pair.title"))
        XCTAssertEqual(SmileStory.compared(list, isAgainstFirst: true)?.story, SmileStory.overall(list))
        for isAgainstFirst in [true, false] {
            XCTAssertEqual(SmileStory.compared([third, first], isAgainstFirst: isAgainstFirst)?.story.title, T("early.title"))
        }
        XCTAssertNil(SmileStory.compared([first], isAgainstFirst: true))
    }

    /// Ein kleiner Unterschied heißt weder „heller“ noch „unverändert“, auch nicht „höchstens so viel“.
    func testSmallDifferenceIsNamedHonestly() throws {
        let before = try check("C2", daysAgo: 7)
        for delta in -3...3 {
            let trend = ShadeTrend.withinNoise(delta)
            XCTAssertEqual(SmileStory.against(trend, date: before.date).title, T("trend.unclear"))
            XCTAssertEqual(trend.title, T("trend.unclear"))
        }
        XCTAssertEqual(ShadeTrend.withinNoise(1).detail, T("trend.noise.detail.one"))
        XCTAssertTrue(ShadeTrend.rule.contains(ShadeTrend.step(3.5)) && ShadeTrend.rule.contains(" " + ShadeTrend.step(5)), "die Erklärung nennt die echten Schwellen")
    }

    /// „Gelb statt weiß“ steht nur da, wenn das iPhone es am Blatt gemessen hat.
    func testLampTextNeedsMeasuredPaper() throws {
        let lamp = try XCTUnwrap(try check("A3", lighting: "too_warm").analysis).conditions
        let noPaper = try XCTUnwrap(try check("A3", lighting: "too_warm", paper: false).analysis).conditions
        let warm = LightCheck.Result(warmth: 0.2, cast: .warm)
        XCTAssertEqual(SmileStory.misleading(lamp, light: warm).detail, T("poor.paper.warm"))
        XCTAssertEqual(SmileStory.misleading(lamp, light: nil).detail, T("cond.lighting.too_warm"))
        XCTAssertEqual(SmileStory.misleading(noPaper, light: warm).detail, T("cond.lighting.too_warm"))
        XCTAssertEqual(SmileStory.poorReason(lamp, light: nil), T("reason.too_warm"))
        XCTAssertEqual(SmileStory.poorReason(nil, light: nil), T("reason.unclear"))
        // Die KI hielt das Licht für Tageslicht, das Blatt war gelb: Der Verlauf nennt das Blatt als Grund.
        let day = try XCTUnwrap(try check("A3").analysis).conditions
        XCTAssertEqual(SmileStory.poorReason(day, light: warm), T("reason.paper.warm"))
        XCTAssertNotEqual(SmileStory.conditions(day, light: nil), T("cond.allGood"), "nicht gemessen ist nicht „Blatt weiß“")
    }

    /// Jeder zusammengesetzte Textschlüssel hat einen Text (die Prüfung im Skript sieht nur feste Schlüssel).
    func testComposedTextsExist() {
        var keys: [String] = []
        for kind in StainKind.allCases { keys += ["stain.\(kind.rawValue)", "stain.\(kind.rawValue).tip", "stain.count.\(kind.rawValue)"] }
        for method in WhiteningMethod.allCases { keys += ["whitening.\(method.rawValue)", "whitening.\(method.rawValue).expect"] }
        for value in Comparability.allCases { keys += ["comparability.\(value.rawValue)", "result.comparability.\(value.rawValue)"] }
        for light in ["too_warm", "too_cool", "flash", "too_dark", "mixed"] { keys += ["reason.\(light)", "cond.lighting.\(light)"] }
        for cast in LightCheck.Cast.allCases { keys.append("cond.cast.\(cast.rawValue)") }
        for cast in ["warm", "cool", "clipped"] { keys.append("reason.paper.\(cast)") }
        for stain in ["coffee_tea", "red_wine", "smoking", "edge_lines", "white_spots", "other"] { keys.append("seen.\(stain)") }
        keys += (1...4).map { "group.\($0)" } + (0...2).map { "load.\($0)" }
        for goal in GoalView.goals { keys += ["q.goal.\(goal)", "goal.\(goal).sheet", "goal.\(goal).detail"] }
        for key in keys { XCTAssertNotEqual(T(key), key, key) }
    }

    // MARK: Tagebuch

    /// Sieben Kalendertage: Heute und die sechs davor, nicht der Rest des achten.
    func testDiaryWeekIsSevenCalendarDays() throws {
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let calendar = Calendar.current
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 10)))
        func entry(_ kind: StainKind, _ days: Int, _ hour: Int) throws -> StainEntry {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: -days, to: now))
            let entry = StainEntry(kind: kind, date: try XCTUnwrap(calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day)))
            context.insert(entry)
            return entry
        }
        let entries = [try entry(.coffee, 0, 8), try entry(.tea, 6, 1), try entry(.coffee, 1, 20), try entry(.redWine, 7, 23)]
        XCTAssertEqual(StainLoad.entries(entries, now: now).count, 3, "der Rotwein vor sieben Tagen zählt nicht mehr")
        let week = StainLoad.week(entries, now: now)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.first?.kinds, [.tea])
        XCTAssertEqual(week.last?.kinds, [.coffee])
        let counts = StainLoad.weekCounts(entries, now: now)
        XCTAssertEqual(counts.map(\.kind), [.coffee, .tea])
        XCTAssertEqual(counts.map(\.count), [2, 1])
    }

    /// Das Tagebuch zählt ab dem letzten vergleichbaren Foto vor heute, höchstens sieben Tage zurück.
    func testDiaryFindsPhotoDays() throws {
        let now = Date(timeIntervalSince1970: 1_765_000_000)
        let old = try check("A3", daysAgo: 8), week = try check("C2", daysAgo: 7)
        let lamp = try check("A3", daysAgo: 2, lighting: "too_warm"), today = try check("C1")
        XCTAssertNil(DiaryPhotos.previous([today, old], now: now))
        XCTAssertEqual(DiaryPhotos.previous([today, lamp, week, old], now: now)?.id, week.id)
        XCTAssertEqual(DiaryPhotos.today([today, lamp], now: now)?.id, today.id)
        XCTAssertEqual(DiaryPhotos.column(of: week.date, now: now), 0)
        XCTAssertEqual(DiaryPhotos.column(of: lamp.date, now: now), 4)
        XCTAssertEqual(DiaryPhotos.column(of: now, now: now), 6)
        // Ein Foto vor genau sieben Tagen bekommt seinen eigenen, achten Tag.
        let days = DiaryPhotos.dayCount(since: week.date, now: now)
        XCTAssertEqual(days, 8)
        let shown = StainLoad.week([], days: days, now: now).map { $0.day }
        for photo in [week, lamp, today] {
            let column = DiaryPhotos.column(of: photo.date, dayCount: days, now: now)
            XCTAssertTrue(Calendar.current.isDate(shown[column], inSameDayAs: photo.date))
        }
        XCTAssertEqual(DiaryPhotos.dayCount(since: lamp.date, now: now), 7)
        XCTAssertEqual(DiaryPhotos.dayCount(since: nil, now: now), 7)
    }

    /// Die Ziel-Seite speichert dieselben Antworten, die der Fragebogen kennt.
    func testGoalsMatchTheQuestion() throws {
        let question = try XCTUnwrap(AppRecipe.questions.first)
        XCTAssertEqual(question.id, "goal")
        guard case .choice(let options) = question.kind else { return XCTFail("keine Auswahl") }
        XCTAssertEqual(options.map(\.id), GoalView.goals)
    }

    func testDotsAlwaysFitTheColumn() {
        XCTAssertEqual(DotWeek.dotSize(1), 36)
        for count in 1...18 {
            let height = CGFloat(count) * DotWeek.dotSize(count) + CGFloat(count - 1) * DotWeek.gap
            XCTAssertLessThanOrEqual(height, DotWeek.height + 0.01, "\(count)")
        }
    }

    // MARK: Fotostreifen

    /// Mund gleich breit an gleicher Stelle, und der Streifen ist immer ganz gefüllt.
    func testStripCropPlacesMouthAndFillsStrip() {
        let strip = CGSize(width: 393, height: 182)
        let image = CGSize(width: 1200, height: 1600)
        let mouth = CGRect(x: 0.38, y: 0.55, width: 0.25, height: 0.1)
        let frame = StripCrop.frame(image: image, mouth: mouth, strip: strip)
        XCTAssertEqual(mouth.width * frame.width, strip.width * StripCrop.mouthShare, accuracy: 0.5)
        XCTAssertEqual(frame.minX + mouth.midX * frame.width, strip.width * StripCrop.mouthX, accuracy: 0.5)
        XCTAssertEqual(frame.minY + mouth.midY * frame.height, strip.height / 2, accuracy: 0.5)
        let outline = StripCrop.mouthFrame(image: image, mouth: mouth, strip: strip)
        XCTAssertEqual(outline.width, strip.width * StripCrop.mouthShare, accuracy: 0.5)
        XCTAssertEqual(outline.midX, strip.width * StripCrop.mouthX, accuracy: 0.5)
        XCTAssertEqual(outline.midY, strip.height / 2, accuracy: 0.5)
        let edges = [nil, mouth, CGRect(x: 0, y: 0, width: 0.3, height: 0.1), CGRect(x: 0.7, y: 0.9, width: 0.3, height: 0.1)]
        for mouth in edges {
            let frame = StripCrop.frame(image: image, mouth: mouth, strip: strip)
            XCTAssertLessThanOrEqual(frame.minX, 0.01)
            XCTAssertLessThanOrEqual(frame.minY, 0.01)
            XCTAssertGreaterThanOrEqual(frame.maxX, strip.width - 0.01)
            XCTAssertGreaterThanOrEqual(frame.maxY, strip.height - 0.01)
        }
    }

    /// Schieberegler: Verschoben, vergrößert und gedreht liegt derselbe Mund wieder genau auf dem anderen.
    func testLipsAlignExactly() throws {
        let lips = try XCTUnwrap(Sample.first.lips).placed(in: CGRect(x: 0, y: 0, width: 400, height: 234))
        let move = CGAffineTransform(translationX: 20, y: -12).rotated(by: 0.05).scaledBy(x: 1.1, y: 1.1)
        var moved = lips
        moved.upper = lips.upper.map { $0.applying(move) }
        moved.lower = lips.lower.map { $0.applying(move) }
        let fit = lips.aligned(to: moved)
        for (point, target) in zip(lips.points, moved.points) {
            let placed = point.applying(fit)
            XCTAssertEqual(placed.x, target.x, accuracy: 0.01)
            XCTAssertEqual(placed.y, target.y, accuracy: 0.01)
        }
    }

    /// Die Münder der Beispiele liegen im Regler aufeinander, und nirgends bleibt ein leerer Rand.
    func testSliderPairFillsStrip() throws {
        let strip = CGSize(width: 393, height: 240)
        let new = try XCTUnwrap(Sample.today.picture)
        for sample in [Sample.first, .fourth] {
            var old = try XCTUnwrap(sample.picture)
            old = SmilePicture(image: old.image, look: SmileLook(hasPaper: true, lips: sample.lips))
            let after = SmilePicture(image: new.image, look: SmileLook(hasPaper: true, lips: Sample.today.lips))
            let place = PairPlacement(old: old, new: after, strip: strip)
            XCTAssertTrue(PairPlacement.covers(strip, size: place.oldSize, transform: place.old))
            XCTAssertTrue(PairPlacement.covers(strip, size: place.newSize, transform: place.new))
            let before = try XCTUnwrap(sample.lips).placed(in: CGRect(origin: .zero, size: place.oldSize)).points
            let now = try XCTUnwrap(Sample.today.lips).placed(in: CGRect(origin: .zero, size: place.newSize)).points
            for (a, b) in zip(before, now) {
                let p = a.applying(place.old), q = b.applying(place.new)
                XCTAssertLessThan(hypot(p.x - q.x, p.y - q.y), 9)
            }
        }
    }

    /// Der Umriss aus dem Foto wird an gleich verteilten Stellen abgetastet, egal wo er beginnt.
    func testLipLineFromContour() throws {
        let contour = [CGPoint(x: 0.5, y: 0.7), CGPoint(x: 0.2, y: 0.5), CGPoint(x: 0.5, y: 0.4), CGPoint(x: 0.8, y: 0.5)]
        let line = try XCTUnwrap(LipLine(contour: contour))
        XCTAssertEqual(line.upper.count, LipLine.steps)
        XCTAssertEqual(line.upper[8].y, 0.4, accuracy: 0.001)
        XCTAssertEqual(line.lower[8].y, 0.7, accuracy: 0.001)
        XCTAssertEqual(line.mirrored.mirrored.points[3].x, line.points[3].x, accuracy: 0.001)
        XCTAssertNil(LipLine(contour: []))
    }

    /// Das Datum steht nur auf einer hellen, gleichmäßigen Fläche ohne weißen Grund.
    func testPaperNeedsBrightAndEvenArea() {
        let side = LumaGrid.side
        let left = CGRect(x: 0.05, y: 0.2, width: 0.2, height: 0.5)
        let right = CGRect(x: 0.75, y: 0.2, width: 0.2, height: 0.5)
        let paperLeft = LumaGrid(values: (0..<side * side).map { $0 % side < side / 2 ? 0.92 : 0.45 })
        XCTAssertTrue(paperLeft.isPaper(left))
        XCTAssertFalse(paperLeft.isPaper(right))
        let striped = LumaGrid(values: (0..<side * side).map { $0 % 2 == 0 ? 0.95 : 0.65 })
        XCTAssertFalse(striped.isPaper(left))
    }

    func testPoorLightCostsNoFreeScan() throws {
        var analysis = try demo()
        analysis.photo.lighting = "daylight"
        XCTAssertTrue(analysis.costsFreeScan)
        for lighting in ["flash", "too_dark", "too_bright"] {
            analysis.photo.lighting = lighting
            XCTAssertFalse(analysis.costsFreeScan, lighting)
        }
    }

    @MainActor
    func testPaywallIsOfferedOnceAfterTheFirstStage() throws {
        var analysis = try demo()
        analysis.photo.lighting = "daylight"
        XCTAssertTrue(RootView.offersPaywall(analysis, isDemo: false, hasAccess: false, wasShown: false))
        XCTAssertFalse(RootView.offersPaywall(analysis, isDemo: false, hasAccess: false, wasShown: true))
        XCTAssertFalse(RootView.offersPaywall(analysis, isDemo: false, hasAccess: true, wasShown: false))
        XCTAssertFalse(RootView.offersPaywall(analysis, isDemo: true, hasAccess: false, wasShown: false))
        analysis.photo.lighting = "flash"
        XCTAssertFalse(RootView.offersPaywall(analysis, isDemo: false, hasAccess: false, wasShown: false))
    }

    // MARK: Beispiele und Gestaltung

    func testSamplesAndDemoSeriesExist() throws {
        for sample in [Sample.first, .second, .lamplit, .fourth, .today, .welcomeWindow, .welcomeLamp, .firstDay] {
            XCTAssertNotNil(sample.picture, sample.rawValue)
        }
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmileLamp", withExtension: "json"))
        let lamp = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
        XCTAssertEqual(lamp.conditions.comparability, .poor)
    }

    /// Die Fotoreihe zeigt, was die App mit diesen Bildern macht: 11, 11, zählt nicht, 8, 8, also kein sicherer Unterschied.
    @MainActor
    func testDemoSeriesShowsTheRealAnswer() {
        let checks = DemoSeries.checks { Date(timeIntervalSince1970: 1_765_000_000 - Double($0) * 86_400) }
        XCTAssertEqual(checks.map(\.stage), [11, 11, 9, 8, 8])
        XCTAssertEqual(checks.map(\.countsInTrend), [true, true, false, true, true])
        let comparable = Array(TrendSet.comparable(checks).reversed())
        XCTAssertEqual(SmileStory.overall(comparable)?.title, T("trend.unclear"))
        XCTAssertEqual(SmileStory.overall(Array(comparable.dropFirst()))?.title, T("early.title"), "drei zählende Fotos")
        XCTAssertEqual(checks.map { $0.light?.cast }, [.neutral, .neutral, .warm, .neutral, .neutral], "am Blatt im Bild gemessen")
        // Die Bezahlseite nennt für diese vier Bilder dieses Ergebnis.
        XCTAssertEqual(ShadeTrend.overall(comparable.reversed().map(\.reading)), .withinNoise(-3))
    }

    /// Beispielpreise der Bildschirmfotos sind die geplanten Preise.
    /// Viele Fotos: das erste und die letzten vier bleiben sichtbar, ausgeblendet werden nie weniger als zwei.
    func testLongHistoryIsFolded() {
        XCTAssertEqual(HistoryView.hidden(of: 0), 0)
        XCTAssertEqual(HistoryView.hidden(of: 6), 0)
        XCTAssertEqual(HistoryView.hidden(of: 7), 2)
        XCTAssertEqual(HistoryView.hidden(of: 30), 25)
    }

    func testSamplePricesMatchPlan() {
        let config = AppRecipe.config.subscriptions
        XCTAssertEqual(config.sampleYearlyPrice, 19.99)
        XCTAssertEqual(config.sampleMonthlyPrice, 3.99)
        XCTAssertEqual(config.trialDays, 7)
    }

    /// Ohne Gratis-Tage gilt der Betrag ab heute, mit Gratis-Tagen steht der Abbuchungstag da.
    func testPaywallTermsNameTheCharge() {
        let now = Date(timeIntervalSince1970: 1_765_000_000)
        let yearly = PlanLine(id: "y", isYearly: true, price: "19,99 €", perMonth: "1,67 €", trialDays: 7)
        let charge = Calendar.current.date(byAdding: .day, value: 7, to: now)!.formatted(Day.style(.dateTime.day().month(.wide).year()))
        XCTAssertTrue(yearly.terms(now: now).contains(charge))
        XCTAssertTrue(yearly.terms(now: now).contains("19,99 €"))
        XCTAssertTrue(yearly.renewalLine.contains("19,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        let monthly = PlanLine(id: "m", isYearly: false, price: "3,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(monthly.terms(now: now), T("paywall.terms.today", T("paywall.perMonth", "3,99 €")))
    }

    func testColoursAreReadable() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for color in [Smile.ink, Smile.mute, Smile.lamp, Smile.accent] {
                XCTAssertGreaterThanOrEqual(Theme.contrast(color, Smile.page, style: style), 4.5)
            }
            XCTAssertGreaterThanOrEqual(Theme.contrast(Smile.onAccent, Smile.accent, style: style), 4.5)
            XCTAssertGreaterThanOrEqual(Theme.contrast(Smile.accent, Smile.tint, style: style), 4.5)
        }
    }
}
