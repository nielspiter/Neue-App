import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Was gezeichnet wird, stimmt mit den Zahlen überein: Höhen am Himmel, Winkel auf „Heute“, gezählte Tage, Sichtbarkeit, Worte.
@MainActor
final class ZeichnungsTests: XCTestCase {
    /// 22.12.2026, 19:14 in Wien: der Augenblick der Bildschirmfotos.
    private let evening = Date(timeIntervalSince1970: 1_797_963_240)
    private let vienna = SkyPlace(latitude: 48.2082, longitude: 16.3738, timeZone: TimeZone(identifier: "Europe/Vienna")!, birthPlace: "Wien", lastSeen: nil)

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AspektaLanguage.key)
        UserDefaults.standard.removeObject(forKey: "shotNow")
    }

    private func inEveryLanguage(_ check: (String) -> Void) {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            check(option.id)
        }
    }

    // MARK: Himmel

    private func panorama(_ date: Date, _ place: SkyPlace) -> (layout: PanoramaLayout, sights: [Planet: Sight]) {
        let rows = SkyRow.all(at: date, place: place)
        let sights = SkyRow.sights(rows, moonLit: MoonPhase(at: date).illuminated)
        let layout = PanoramaLayout(rows: rows, size: CGSize(width: 393, height: 279), isSouthern: place.latitude < 0) { sights[$0]?.isNaked == true }
        return (layout, sights)
    }

    /// Jeder Körper steht im Bild so hoch, wie die Liste sagt, und liegt ganz im Bild.
    func testHeightsInThePictureAreTheCalculatedOnes() throws {
        for hour in stride(from: 0, to: 24 * 30, by: 7) {
            for place in [vienna, SkyPlace(latitude: -33.9, longitude: 18.4, timeZone: .gmt, birthPlace: "Kapstadt", lastSeen: nil)] {
                let (layout, _) = panorama(evening.addingTimeInterval(Double(hour) * 3600), place)
                for row in layout.rows {
                    let p = layout.point(row.pos)
                    XCTAssertEqual(Double((layout.size.height - p.y) / layout.perDegree), max(0, row.pos.altitude), accuracy: 0.001)
                    XCTAssertGreaterThanOrEqual(p.y, PanoramaLayout.headroom - 0.01)
                    XCTAssertTrue((0...layout.size.width).contains(p.x))
                    // Auch die Höhenlinien gelten im selben Maßstab.
                    for line in layout.altitudes { XCTAssertEqual(layout.y(line) < p.y, line > max(0, row.pos.altitude)) }
                }
            }
        }
    }

    func testTheEveningOfTheScreenshots() {
        let (layout, sights) = panorama(evening, vienna)
        XCTAssertEqual(layout.rows.map(\.body), [.uranus, .moon, .saturn, .neptune])
        XCTAssertEqual(layout.rows.map { Int($0.pos.altitude.rounded()) }, [48, 46, 41, 38])
        XCTAssertEqual([Planet.uranus, .moon, .saturn, .neptune].map { sights[$0] }, [.binoculars, .naked, .naked, .telescope])
        // Links Osten, rechts Westen: Der Mond steht weiter östlich als Saturn.
        let x = Dictionary(uniqueKeysWithValues: layout.rows.map { ($0.body, layout.x($0.pos.azimuth)) })
        XCTAssertLessThan(x[.moon]!, x[.saturn]!)
        XCTAssertLessThan(x[.saturn]!, x[.neptune]!)
    }

    /// Am Abend der Bildschirmfotos berühren sich weder Mond und Uranus noch Saturn und Neptun; die Höhe bleibt genau.
    func testRingsDoNotTouch() {
        let (layout, _) = panorama(evening, vienna)
        for (i, row) in layout.rows.enumerated() {
            let spot = layout.spot(row), home = layout.point(row.pos)
            XCTAssertEqual(spot.y, home.y, accuracy: 0.001)
            XCTAssertLessThanOrEqual(abs(spot.x - home.x), PanoramaLayout.nudge)
            for other in layout.rows[(i + 1)...] {
                let there = layout.spot(other)
                let need = PanoramaLayout.extent(row.body) + PanoramaLayout.extent(other.body)
                XCTAssertGreaterThan(hypot(spot.x - there.x, spot.y - there.y), need)
            }
        }
    }

    /// „Neptun“ steht am Abend der Bildschirmfotos gerade unter seinem Punkt, nicht unter Saturn.
    func testNeptunesNameHangsBelowNeptune() throws {
        let (layout, sights) = panorama(evening, vienna)
        let boxes = Dictionary(uniqueKeysWithValues: layout.rows.map { ($0.body, CGSize(width: 56, height: 18)) })
        let labels = layout.labels(boxes) { sights[$0]?.isNaked == true }
        let row = try XCTUnwrap(layout.rows.first { $0.body == .neptune })
        let label = try XCTUnwrap(labels[.neptune])
        let spot = layout.spot(row)
        XCTAssertEqual(label.midX, spot.x, accuracy: 0.5)
        XCTAssertGreaterThan(label.minY, spot.y)
        XCTAssertNil(layout.leader(row, to: label))
    }

    func testNamesNeverCoverEachOther() {
        let box = CGSize(width: 64, height: 19)
        for hour in stride(from: 0, to: 24 * 40, by: 5) {
            let (layout, sights) = panorama(evening.addingTimeInterval(Double(hour) * 3600), vienna)
            let boxes = Dictionary(uniqueKeysWithValues: layout.rows.map { ($0.body, box) })
            let labels = Array(layout.labels(boxes) { sights[$0]?.isNaked == true }.values)
            for i in labels.indices {
                for j in labels.indices where i < j { XCTAssertFalse(labels[i].intersects(labels[j])) }
                XCTAssertTrue(CGRect(origin: .zero, size: layout.size).contains(labels[i]))
            }
        }
    }

    func testSightIsCautious() {
        XCTAssertEqual(Sight(.venus, altitude: 20, sunAltitude: 30, moonLit: 0.5), .bright)
        XCTAssertEqual(Sight(.venus, altitude: 20, sunAltitude: -4, moonLit: 0.5), .naked)
        XCTAssertEqual(Sight(.saturn, altitude: 20, sunAltitude: -4, moonLit: 0.5), .bright)
        XCTAssertEqual(Sight(.mars, altitude: 3, sunAltitude: -30, moonLit: 0.5), .low)
        XCTAssertEqual(Sight(.pluto, altitude: 40, sunAltitude: -30, moonLit: 0.5), .telescope)
        XCTAssertEqual(Sight(.uranus, altitude: 40, sunAltitude: -8, moonLit: 0.5), .bright)
        XCTAssertEqual(Sight(.moon, altitude: 40, sunAltitude: 20, moonLit: 0.01), .thin)
        XCTAssertEqual(Sight(.sun, altitude: 40, sunAltitude: 40, moonLit: 0.5), .sun)
    }

    /// Sterne stehen an ihrer echten Stelle (Vergleichswerte: PyEphem, Wien, 22.12.2026, 19:14) und nur bei dunklem Himmel.
    func testStarsStandWhereTheyShould() throws {
        let jd = Ephemeris.julianDay(evening)
        for (ra, altitude, azimuth) in [(88.79, 20.1, 101.8), (79.17, 51.1, 70.6), (68.98, 39.7, 111.9), (344.41, 5.7, 211.3)] {
            let star = try XCTUnwrap(BrightStars.all.first { abs($0.ra - ra) < 0.02 })
            let pos = BrightStars.horizontal(star, jdUT: jd, latitude: vienna.latitude, longitude: vienna.longitude)
            XCTAssertEqual(pos.altitude, altitude, accuracy: 0.6)
            XCTAssertEqual(pos.azimuth, azimuth, accuracy: 0.8)
        }
        XCTAssertTrue(BrightStars.visible(at: evening, latitude: vienna.latitude, longitude: vienna.longitude, sunAltitude: 5).isEmpty)
        XCTAssertGreaterThan(BrightStars.visible(at: evening, latitude: vienna.latitude, longitude: vienna.longitude, sunAltitude: -30).count, 20)
    }

    // MARK: Geburtsrad

    /// Jeder Planet hat seinen Namen außen am Rad: Punkt im echten Winkel, kein Name auf einem anderen, jeder auf der Seite seines Punkts,
    /// keine Linie kreuzt eine andere.
    func testEveryPlanetHasItsNameInTheWheel() {
        inEveryLanguage { language in
            for step in 0..<12 {
                var birth = BirthData.demo
                birth.instant = birth.instant.addingTimeInterval(Double(step) * 86_400 * 911.3)
                let chart = NatalChart(birth: birth), names = WheelNames(chart: chart, scale: 1).places
                XCTAssertEqual(Set(names.map(\.body)), Set(DailyReading.bodies.filter { chart.reliable[$0] != nil }), "\(language) \(step)")
                for (i, name) in names.enumerated() {
                    let angle = WheelLayout.angle(chart.reliable[name.body]!.longitude, ascendant: chart.ascendant ?? 0)
                    XCTAssertEqual(cos(angle - atan2(Double(-name.dot.y), Double(name.dot.x))), 1, accuracy: 0.0001)
                    XCTAssertEqual(name.dot.y < 0, name.rect.midY < 0, "\(language) \(step)")
                    let near = WheelNames.nearest(.zero, in: name.rect)
                    XCTAssertGreaterThan(hypot(near.x, near.y), WheelNames.disc, "\(language) \(step)")
                    XCTAssertLessThanOrEqual(max(abs(name.rect.minX), abs(name.rect.maxX)), WheelNames.halfWidth, "\(language) \(step)")
                    XCTAssertLessThanOrEqual(max(abs(name.rect.minY), abs(name.rect.maxY)), 153, "\(language) \(step)")
                    for other in names[(i + 1)...] {
                        XCTAssertFalse(name.rect.intersects(other.rect), "\(language) \(step)")
                        XCTAssertFalse(WheelNames.crosses(name.dot, name.end, other.dot, other.end), "\(language) \(step)")
                        XCTAssertGreaterThan(hypot(name.dot.x - other.dot.x, name.dot.y - other.dot.y), 7.2, "\(language) \(step)")
                    }
                }
            }
        }
    }

    /// Auf der kleinen Scheibe im Profil verschmelzen Nachbarn nicht.
    func testNeighboursStayApartOnTheSmallWheel() {
        let items = WheelNames.items(NatalChart(birth: .demo))
        func size(_ isBig: Bool) -> CGFloat { isBig ? 4.93 : 3.19 }
        let dots = WheelNames.smallDots(items, radius: 58, size: size)
        for i in dots.indices {
            for j in dots.indices where i < j {
                let gap = hypot(dots[i].x - dots[j].x, dots[i].y - dots[j].y) - size(items[i].isBig) - size(items[j].isBig)
                XCTAssertGreaterThan(gap, 0)
            }
        }
    }

    // MARK: Mond

    /// Bei Halbmond liegt die Lichtkante längs der Mondachse: Die helle Seite steht rund 90° zum Nordpol.
    func testMoonAxisStandsAcrossTheLight() {
        for day in 0..<60 {
            let date = evening.addingTimeInterval(Double(day) * 86_400)
            let look = MoonLook(at: date, place: vienna)
            guard (0.3...0.7).contains(look.illuminated) else { continue }
            XCTAssertEqual(Aspects.separation(look.brightSide, look.north), 90, accuracy: 12, "Tag \(day)")
        }
    }

    // MARK: Winkel auf „Heute“

    /// Zwischen den beiden Linien im Bild liegt genau der gerechnete Winkel, und die Zahl hat immer einen freien Platz.
    func testDomeDrawsTheRealAngle() throws {
        let natal = NatalChart(birth: .demo).reliable
        var drawn = 0
        for day in 0..<60 {
            let reading = DailyReading(natal: natal, date: evening.addingTimeInterval(Double(day) * 86_400))
            guard let lead = reading.lead, let proof = TransitProof(hit: lead, natal: natal, reference: reading.reference) else { continue }
            let layout = DomeLayout(scene: AngleScene(proof: proof, place: vienna), width: 393, big: false)
            func direction(_ p: CGPoint) -> Double { Double(atan2(layout.center.y - p.y, p.x - layout.center.x)) * 180 / .pi }
            XCTAssertEqual(Aspects.separation(direction(layout.skyPoint), direction(layout.birthPoint)), proof.angle, accuracy: 0.01)
            XCTAssertEqual(layout.arc.sweep, proof.angle, accuracy: 0.01)
            let spot = try XCTUnwrap(layout.numberSpot(CGSize(width: 62, height: 34), name: nil), "Tag \(day)")
            XCTAssertTrue(layout.isFree(spot))
            XCTAssertTrue(layout.fits(spot))
            drawn += 1
        }
        XCTAssertGreaterThan(drawn, 20)
    }

    /// Mit Tierkreiszeichen am Rand bleibt zwischen Zeichen und Himmelskörper Luft; der Winkel bleibt der gerechnete.
    func testSignsStayClearOfTheMoon() throws {
        let natal = NatalChart(birth: .demo).reliable
        for day in 0..<60 {
            let reading = DailyReading(natal: natal, date: evening.addingTimeInterval(Double(day) * 86_400))
            guard let lead = reading.lead, let proof = TransitProof(hit: lead, natal: natal, reference: reading.reference) else { continue }
            let layout = DomeLayout(scene: AngleScene(proof: proof, place: vienna), width: 393, big: false, showsSigns: true)
            func direction(_ p: CGPoint) -> Double { Double(atan2(layout.center.y - p.y, p.x - layout.center.x)) * 180 / .pi }
            XCTAssertEqual(Aspects.separation(direction(layout.skyPoint), direction(layout.birthPoint)), proof.angle, accuracy: 0.01)
            for item in layout.signs {
                let gap = hypot(item.point.x - layout.skyPoint.x, item.point.y - layout.skyPoint.y) - layout.bodyRadius - 7
                XCTAssertGreaterThanOrEqual(gap, 6.9, "Tag \(day)")
            }
        }
    }

    /// Der Satz unter dem Bogen verbindet Winkel und Rat, in jeder Sprache, für jeden Winkel und jede Geburtsstelle.
    func testBridgeExistsInEveryLanguage() {
        inEveryLanguage { language in
            for kind in AspectKind.allCases {
                for natal in DailyReading.bodies {
                    for transiting in [Planet.moon, natal] {
                        let hit = TransitHit(transiting: transiting, natal: natal, kind: kind, exactness: 0, weight: 1)
                        let parts = TransitText.bridge(hit)
                        for text in [parts.angle, parts.advice] {
                            XCTAssertFalse(text.contains("%") || text.contains("bridge.") || text.contains("advice."), "\(language): \(text)")
                        }
                        XCTAssertTrue(parts.angle.hasPrefix(TransitText.body(transiting)), "\(language): \(parts.angle)")
                    }
                }
            }
        }
    }

    // MARK: Gezählte Tage

    func testEveryCountedDayIsVisibleOnItsOwn() {
        let dots = ExamplePattern.dots
        let counted = dots.indices.filter { dots[$0].isCounted }
        XCTAssertEqual(dots.count, 56)
        XCTAssertEqual(counted.count, 4)
        for radius: CGFloat in [64, 84, 104, 162] {
            let layout = MonthLayout(dots: dots, center: .zero, radius: radius, countedRadius: 7)
            for (n, i) in counted.enumerated() {
                for j in counted[(n + 1)...] {
                    let a = layout.points[i], b = layout.points[j]
                    XCTAssertGreaterThanOrEqual(hypot(a.x - b.x, a.y - b.y), 18.9)
                }
            }
        }
    }

    /// Das Beispiel-Tagebuch der Bildschirmfotos: Der Satz, die Zahlen und die gezählten Punkte gehören zusammen.
    func testDemoReportAgreesWithItsPicture() throws {
        UserDefaults.standard.set(evening.timeIntervalSince1970, forKey: "shotNow")
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        let container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        // Zweimal: Beispieldaten ersetzen, was schon da ist.
        DemoDiary.seed(context: context, birth: .demo)
        DemoDiary.seed(context: context, birth: .demo)
        let entries = try context.fetch(FetchDescriptor<DiaryEntry>(sortBy: [SortDescriptor(\.createdAt)]))
        XCTAssertEqual(entries.count, DemoDiary.days + 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Companion>()), 1)
        let report = PatternReport.make(records: entries.map { PatternReport.Record(date: $0.createdAt, zone: $0.zone, mood: $0.mood) }, natal: NatalChart(birth: .demo).reliable)
        XCTAssertEqual(report.checkedDays, 56)
        XCTAssertEqual(report.checked.count, 56)
        let first = try XCTUnwrap(report.findings.first)
        XCTAssertEqual(first.key, "moon.square.sun")
        XCTAssertLessThan(first.difference, -1.5)
        XCTAssertEqual(PatternView.dots(report, finding: first, birth: .demo).filter(\.isCounted).count, first.days)
        XCTAssertEqual(PatternText.headline(first), "Stand der Mond im rechten Winkel, war dein Tag schwerer.")
        XCTAssertEqual(PatternText.white(first), "Weiß: \(first.days) Tage, Mond im rechten Winkel (90°)")
        XCTAssertEqual(PatternText.line(report, isOpen: true), "Schwerere Tage: Mond im rechten Winkel")
        XCTAssertFalse(PatternText.line(report, isOpen: false).contains("Winkel"), "Ohne Plus verrät die Zeile nichts")
    }

    func testEqualFindingsStartWithTheSun() {
        func finding(_ key: String) -> PatternReport.Finding { PatternReport.Finding(key: key, days: 4, moodWith: 1.5, moodWithout: 3.8, chance: 0.002) }
        XCTAssertTrue(PatternReport.isStronger(finding("moon.square.sun"), finding("moon.square.jupiter")))
        XCTAssertFalse(PatternReport.isStronger(finding("moon.square.jupiter"), finding("moon.square.sun")))
    }

    // MARK: Vergleich

    /// Zuerst drei Verbindungen: Ihre Linien enden an den gerechneten Stellen, die Nummern verdecken sich nicht.
    func testComparisonShowsTheThreeClosestLinks() {
        let me = NatalChart(birth: .demo), them = NatalChart(birth: .demoFriend)
        let result = Synastry(me, them)
        XCTAssertEqual(result.top.count, Synastry.shown)
        func key(_ link: Aspect) -> String { "\(link.a.rawValue).\(link.b.rawValue)" }
        XCTAssertEqual(Set(result.top.map(key)), Set(result.links.prefix(Synastry.shown).map(key)))
        let center = CGPoint(x: 196.5, y: 134)
        let layout = LinkLayout(links: result.top, mine: me, theirs: them, center: center, radius: 132)
        XCTAssertEqual(layout.lines.count, Synastry.shown)
        for (i, line) in layout.lines.enumerated() {
            XCTAssertEqual(Double(hypot(line.mine.x - center.x, line.mine.y - center.y)), Double(layout.inner), accuracy: 0.01)
            XCTAssertEqual(Double(hypot(line.theirs.x - center.x, line.theirs.y - center.y)), Double(layout.outer), accuracy: 0.01)
            for other in layout.lines[(i + 1)...] {
                XCTAssertGreaterThanOrEqual(hypot(line.mark.x - other.mark.x, line.mark.y - other.mark.y), 2 * LinkLayout.markRadius)
            }
        }
    }

    /// Jeder Punkt im Vergleich trägt seinen Namen: Kein Name verdeckt Nummer, Punkt, Linie oder einen anderen Namen; keine Linie streift
    /// eine fremde Nummer.
    func testNamesAndNumbersInTheComparisonAreFree() {
        let me = NatalChart(birth: .demo), them = NatalChart(birth: .demoFriend)
        let layout = LinkLayout(links: Synastry(me, them).top, mine: me, theirs: them, center: CGPoint(x: 196.5, y: 134), radius: 132)
        for (i, line) in layout.lines.enumerated() {
            for (j, other) in layout.lines.enumerated() where j != i {
                XCTAssertGreaterThanOrEqual(WheelNames.distance(line.mark, other.mine, other.theirs), LinkLayout.markRadius)
            }
            XCTAssertEqual(layout.line(at: line.mark), i)
        }
        let font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        inEveryLanguage { language in
            var boxes: [CGSize] = []
            for spot in layout.spots { boxes.append((TransitText.body(spot.body) as NSString).size(withAttributes: [.font: font])) }
            let names = layout.names(boxes)
            XCTAssertEqual(names.count, layout.spots.count)
            for (i, spot) in layout.spots.enumerated() {
                var others = names
                others.remove(at: i)
                // Ab 0 stimmt der Wunschabstand, bis -3 berührt sich nichts.
                XCTAssertGreaterThan(layout.room(names[i], of: spot, besides: others), -3, "\(language) \(spot.body)")
            }
        }
    }

    /// Das Winkelzeichen steht auf der Seite, auf der kein gezählter Tag nah an der Mitte liegt.
    func testAngleMarkIsFreeOfCountedDays() {
        let dots = ExamplePattern.dots
        for radius: CGFloat in [64, 84, 100, 116] {
            let layout = MonthLayout(dots: dots, center: .zero, radius: radius, countedRadius: 5.5)
            let edge = 14 * min(1, radius / 130)
            let corner = CGPoint(x: layout.freeSide(dots) * edge, y: -edge)
            for i in dots.indices where dots[i].isCounted {
                XCTAssertGreaterThan(hypot(layout.points[i].x - corner.x, layout.points[i].y - corner.y), 8)
            }
        }
    }

    /// Das Abo heißt überall gleich, auch in den Texten des Kerns.
    func testSubscriptionHasOneName() {
        inEveryLanguage { language in
            for (key, text) in AppRecipe.coreTexts { XCTAssertFalse(text.contains("Premium"), "\(language) \(key)") }
            XCTAssertTrue(T("paywall.sub").contains("Aspekta Plus"), language)
            XCTAssertEqual(AppRecipe.paywall.headline, "Aspekta Plus", language)
            XCTAssertTrue(T("core.onboarding.price.trial").contains("Aspekta Plus"), language)
        }
    }

    // MARK: Aszendent an der Grenze

    func testAscendantEdgeMatchesTheCalculation() {
        let start = BirthData.demo
        var near = 0
        for minute in stride(from: 0, to: 24 * 60, by: 2) {
            var birth = start
            birth.instant = start.instant.addingTimeInterval(Double(minute) * 60)
            func sign(_ offset: Double) -> Sign {
                Sign(longitude: Ephemeris.angles(jdUT: Ephemeris.julianDay(birth.instant.addingTimeInterval(offset * 60)), latitude: birth.latitude, longitude: birth.longitude).ascendant)
            }
            let edge = AscendantEdge(birth: birth)
            XCTAssertEqual(edge != nil, sign(5) != sign(0) || sign(-5) != sign(0))
            if let edge {
                near += 1
                XCTAssertEqual(edge.neighbour, sign(edge.isBefore ? 5 : -5))
            }
        }
        XCTAssertGreaterThan(near, 20)
        var unknown = start
        unknown.timeKnown = false
        XCTAssertNil(AscendantEdge(birth: unknown))
    }

    // MARK: Worte und Preise

    /// Zu jedem Winkel gibt es in jeder Sprache ein Alltagswort und den Fachbegriff, zu jedem Körper Name und Bedeutung.
    func testEveryAngleHasPlainWordsInEveryLanguage() {
        inEveryLanguage { language in
            for kind in AspectKind.allCases {
                for key in ["word.\(kind)", "word.\(kind).short", "pattern.when.\(kind)", "plain.\(kind)", "aspect.\(kind)"] {
                    XCTAssertNotEqual(T(key), key, language)
                }
                XCTAssertTrue(TransitText.term(kind).contains("\(Int(kind.rawValue))°"), language)
                for body in DailyReading.bodies {
                    let text = TransitText.plain(.moon, kind, body)
                    XCTAssertTrue(text.contains(T("yours.\(body.rawValue)")), "\(language): \(text)")
                    XCTAssertFalse(text.contains("%") || text.contains("the.") || text.contains("yours."), "\(language): \(text)")
                }
            }
            for body in DailyReading.bodies {
                for key in ["the.\(body.rawValue)", "your.\(body.rawValue)", "stands.\(body.rawValue)"] { XCTAssertNotEqual(T(key), key, language) }
            }
            for sight in Sight.allCases { XCTAssertFalse(sight.text.hasPrefix("sight."), language) }
        }
    }

    func testPlansSayWhatIsChargedAndWhen() throws {
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        let plans = AspektaPlan.samples(AppRecipe.config.subscriptions)
        let yearly = try XCTUnwrap(plans.first), monthly = try XCTUnwrap(plans.last)
        XCTAssertTrue(yearly.isYearly)
        XCTAssertEqual(yearly.priceText(), "34,99\u{00A0}€ pro Jahr")
        XCTAssertEqual(yearly.perMonthText, "2,92\u{00A0}€ im Monat")
        XCTAssertEqual(yearly.note, "7 Tage gratis")
        XCTAssertEqual(monthly.note, "jederzeit kündbar")
        XCTAssertEqual(yearly.buttonPrice, "danach 34,99\u{00A0}€ pro Jahr")
        XCTAssertEqual(monthly.buttonPrice, monthly.priceText())
        XCTAssertEqual(yearly.reminderDay, 5)
        XCTAssertNil(monthly.reminderDay)
        for text in [yearly.price, monthly.price] { XCTAssertTrue(text.contains(",") && !text.contains("."), text) }
        let charge = yearly.charge(now: evening)
        XCTAssertTrue(charge.contains("29.\u{00A0}Dezember"), charge)
        XCTAssertTrue(charge.contains("34,99\u{00A0}€ pro Jahr"), charge)
        XCTAssertFalse(monthly.charge(now: evening).contains("29."))
    }

    /// Zahlen und Preise folgen der Sprache der Texte, nicht der Region des iPhones (GitHub-Mac: Englisch, USA).
    func testNumbersFollowTheLanguageOfTheTexts() {
        func price(_ language: String, _ device: String) -> String {
            34.99.formatted(.currency(code: "EUR").locale(AspektaLanguage.numbers(language: language, device: Locale(identifier: device))))
        }
        for device in ["en_US", "de_US", "de_DE", "en_GB", "ja_JP", "en"] { XCTAssertEqual(price("de", device), "34,99\u{00A0}€", device) }
        for device in ["de_DE", "en_US", "en_DE", "fr_FR"] { XCTAssertEqual(price("en", device), "€34.99", device) }
        for language in ["fr", "es", "it", "pt", "nl", "pl"] { XCTAssertTrue(price(language, "ja_JP").contains("34,99"), language) }
        // Wo man die Sprache spricht, bleibt die Schreibweise des Landes.
        let zurich = Locale(identifier: "de_CH")
        XCTAssertEqual(AspektaLanguage.numbers(language: "de", device: zurich), zurich)
        XCTAssertEqual(AspektaLanguage.numbers(language: "de", device: Locale(identifier: "en_AT")).region?.identifier, "AT")
        // Auch Prozent, Grad und Stimmung.
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertEqual(72.5.oneDecimal, "72,5")
        XCTAssertEqual(0.97.percent, "97\u{00A0}%")
        UserDefaults.standard.set("en", forKey: AspektaLanguage.key)
        XCTAssertEqual(72.5.oneDecimal, "72.5")
        XCTAssertEqual(0.97.percent, "97%")
    }

    /// Betrag und Währung kommen immer von Apple, auch wenn Sprache der App und Land des Kontos nicht zusammenpassen.
    func testApplesPriceKeepsAmountAndCurrency() throws {
        func text(_ amount: String, _ code: String, _ locale: String, _ apple: String?) throws -> String {
            AspektaPlan.money(try XCTUnwrap(Decimal(string: amount)), style: Decimal.FormatStyle.Currency(code: code, locale: Locale(identifier: locale)), apple: apple)
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertEqual(try text("34.99", "EUR", "de_DE", "34,99 €"), "34,99 €", "Apples Text bleibt unverändert")
        XCTAssertEqual(try text("34.99", "USD", "en_US", "$34.99"), "34,99\u{00A0}$")
        XCTAssertEqual(try text("34.99", "USD", "de_US", "34.99 $"), "34,99\u{00A0}$")
        XCTAssertEqual(try text("34.99", "EUR", "en_US", nil), "34,99\u{00A0}€")
        XCTAssertEqual(try text("5000", "JPY", "ja_JP", "¥5,000").filter(\.isNumber), "5000")
        XCTAssertEqual(try text("990", "TWD", "zh_TW", "$990").filter(\.isNumber), "990", "keine erfundenen Nachkommastellen")
        UserDefaults.standard.set("en", forKey: AspektaLanguage.key)
        XCTAssertEqual(try text("34.99", "EUR", "de_DE", "34,99 €"), "€34.99")
        XCTAssertEqual(try text("29.99", "GBP", "en_GB", "£29.99"), "£29.99")
    }

    /// Ein Antippen führt von der Begrüßung zu den Geburtsdaten, dazwischen steht keine Frage.
    func testWelcomeLeadsStraightToTheBirthDetails() {
        XCTAssertTrue(WelcomeView.isShown(stage: 0))
        XCTAssertFalse(WelcomeView.isShown(stage: WelcomeView.nextStage))
        XCTAssertFalse(WelcomeView.isShown(stage: 2))
        XCTAssertEqual(WelcomeView.nextStage, 1, "Plan-Seite des Kerns = Geburtsdaten")
    }

    /// Die Begrüßung nennt Gratis-Auswertungen und Preis; ohne Antwort von Apple nennt sie keinen Betrag.
    func testWelcomeShowsThePriceBeforeFirstUse() throws {
        inEveryLanguage { language in
            let unknown = WelcomeView.priceText(free: 3, plan: nil)
            XCTAssertTrue(unknown.contains("3") && unknown.contains("Aspekta Plus"), language)
            XCTAssertFalse(unknown.contains("€") || unknown.contains("%"), language)
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        let yearly = try XCTUnwrap(AspektaPlan.samples(AppRecipe.config.subscriptions).first)
        let text = WelcomeView.priceText(free: 3, plan: yearly)
        XCTAssertTrue(text.contains("34,99\u{00A0}€") && text.contains("7 Tage gratis"), text)
    }

    /// Antippen eines Gestirns nennt Zeichen und Haus; ohne Geburtszeit steht kein Haussatz da.
    func testMeaningNamesTheHouseOnlyWithABirthTime() throws {
        var unknown = BirthData.demo
        unknown.timeKnown = false
        inEveryLanguage { language in
            let houses = (1...12).map { T("house.\($0)") }
            XCTAssertEqual(Set(houses).count, 12, language)
            if language == "es" { XCTAssertFalse(houses.contains { $0.contains(" de el ") }, "auf Spanisch „del“") }
            for (index, text) in houses.enumerated() { XCTAssertTrue(text.contains("\(index + 1)"), "\(language): \(text)") }
            for system in [Ephemeris.HouseSystem.placidus, .wholeSign] {
                let chart = NatalChart(birth: .demo, system: system)
                for body in DailyReading.bodies + [.node] {
                    guard let longitude = chart.positions[body]?.longitude, let house = chart.house(of: longitude) else {
                        XCTFail("\(body) ohne Haus")
                        continue
                    }
                    let text = TransitText.meaning(chart, body)
                    XCTAssertTrue(text.hasPrefix(T("meaning.\(body.rawValue)", TransitText.signs(chart.signs(of: body)))), text)
                    XCTAssertTrue(text.hasSuffix(houses[house - 1]), text)
                }
            }
            let chart = NatalChart(birth: unknown)
            for body in DailyReading.bodies {
                XCTAssertEqual(TransitText.meaning(chart, body), T("meaning.\(body.rawValue)", TransitText.signs(chart.signs(of: body))), language)
            }
        }
    }
}
