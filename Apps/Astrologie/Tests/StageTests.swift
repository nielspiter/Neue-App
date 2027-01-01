import XCTest
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung von „Heute“: Das Bild zeigt den gerechneten Winkel, und Mond und Geburtsstelle verdecken das Feld nie.
@MainActor
final class StageTests: XCTestCase {
    private let evening = Date(timeIntervalSince1970: 1_797_963_240)
    private let vienna = SkyPlace(latitude: 48.2082, longitude: 16.3738, timeZone: TimeZone(identifier: "Europe/Vienna")!, birthPlace: "Wien", lastSeen: nil)
    private let kinds: [AspectKind] = [.conjunction, .sextile, .square, .trine, .opposition]

    override func setUp() async throws { UserDefaults.standard.set("de", forKey: AspektaLanguage.key) }
    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AspektaLanguage.key) }

    /// Eine Stellung nach Wunsch: Himmelskörper bei `sky`, Geburtsstelle im Abstand `apart`, der Horizont bei 0°.
    private func makeScene(_ kind: AspectKind, sky: Double, apart: Double, transiting: Planet = .moon, natal: Planet = .mercury) throws -> AngleScene {
        let hit = TransitHit(transiting: transiting, natal: natal, kind: kind, exactness: 0, weight: 1)
        let positions = NatalChart(birth: .demo).positions
        let proof = try XCTUnwrap(TransitProof(hit: hit, natal: positions, reference: evening))
        var scene = AngleScene(proof: proof, place: vienna)
        scene.ascendant = 180
        scene.sky = Ephemeris.norm(sky)
        scene.birth = Ephemeris.norm(sky + apart)
        scene.angle = Aspects.separation(scene.sky, scene.birth)
        return scene
    }

    private func box(_ disc: StageDisc) -> CGRect {
        CGRect(x: disc.center.x - disc.radius, y: disc.center.y - disc.radius, width: 2 * disc.radius, height: 2 * disc.radius)
    }

    private func direction(_ p: CGPoint, _ c: CGPoint) -> Double { Double(atan2(c.y - p.y, p.x - c.x)) * 180 / .pi }
    private func apart(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    /// Jeder Winkel, auch knapp daneben, auf SE, großem iPhone und bei großer Schrift: echt gemessen, ganz im Bild, das Feld bleibt frei.
    func testAnglesAreRealAndTheFieldStaysFree() throws {
        let sizes = [CGSize(width: 161, height: 111), CGSize(width: 182, height: 138), CGSize(width: 201, height: 104)]
        for kind in kinds {
            for (step, size) in sizes.enumerated() {
                for off in [-2.0, 0, 2] {
                    let scene = try makeScene(kind, sky: Double(step * 110 + 10), apart: kind.rawValue + off, transiting: step == 2 ? .venus : .moon)
                    let name = "\(kind) \(off) \(size)"
                    let figure = StageFigure(scene: StageScene(scene), size: size)
                    let dot = try XCTUnwrap(figure.dot, name)
                    let page = CGRect(origin: .zero, size: size).insetBy(dx: -0.5, dy: -0.5)
                    XCTAssertTrue(page.contains(box(figure.body)) && page.contains(box(dot)), name)
                    XCTAssertEqual(figure.sweep, scene.angle, accuracy: 0.01, name)
                    let measured = Aspects.separation(direction(figure.body.center, figure.tip), direction(dot.center, figure.tip))
                    XCTAssertEqual(measured, scene.angle, accuracy: 0.01, name)
                    XCTAssertLessThanOrEqual(figure.body.center.x, dot.center.x + 0.01, name)
                    XCTAssertEqual(figure.hasField, kind != .conjunction, name)
                    guard figure.hasField else { continue }
                    for disc in [figure.body, dot] { XCTAssertGreaterThan(apart(disc.center, figure.tip) - disc.radius, figure.radius, name) }
                    XCTAssertGreaterThan(apart(figure.body.center, dot.center), figure.body.radius + dot.radius, name)
                    XCTAssertGreaterThan(figure.radius, 30, name)
                }
            }
        }
    }

    /// Mond und Geburtsstelle an derselben Stelle: Der Punkt sitzt ganz auf dem Mond.
    func testConjunctionPutsThePointOnTheMoon() throws {
        for off in [0.0, 1, 4] {
            let scene = try makeScene(.conjunction, sky: 70, apart: off)
            let figure = StageFigure(scene: StageScene(scene), size: CGSize(width: 161, height: 111))
            let dot = try XCTUnwrap(figure.dot)
            XCTAssertFalse(figure.hasField)
            XCTAssertLessThan(apart(dot.center, figure.body.center) + dot.radius, figure.body.radius, "\(off)")
        }
    }

    /// Die Farbe steht nie allein: Zu jedem Winkel gehören ein Wort und ein ganzer Satz, in jeder Sprache. Grad und Jahr stehen erst im Detail.
    func testEveryAngleHasItsWordAndSentence() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for kind in kinds {
                let scene = try makeScene(kind, sky: 80, apart: kind.rawValue)
                let words = StageWords(scene)
                XCTAssertEqual(StageScene(scene).isTense, kind == .square || kind == .opposition)
                let sentence = TransitText.plain(.moon, kind, .mercury) + " " + T("stands.mercury")
                for shown in [words.sky, try XCTUnwrap(words.birth), try XCTUnwrap(words.word), sentence, words.spoken] {
                    XCTAssertFalse(shown.isEmpty || shown.contains("%") || shown.contains("°"), "\(option.id): \(shown)")
                    XCTAssertFalse(["stage.", "plain.", "stands.", "your."].contains { shown.hasPrefix($0) }, "\(option.id): \(shown)")
                }
            }
            XCTAssertNotEqual(StageWords.word(.trine), StageWords.word(.square), option.id)
            XCTAssertNotEqual(StageWords.word(.conjunction), StageWords.word(.opposition), option.id)
        }
    }

    func testQuietDayAndWelcome() {
        let size = CGSize(width: 161, height: 111)
        let quiet = StageFigure(scene: .quiet(at: evening, place: vienna), size: size)
        XCTAssertNil(quiet.dot)
        XCTAssertFalse(quiet.hasField)
        XCTAssertEqual(quiet.body.center.x, 80.5, accuracy: 0.1)
        XCTAssertEqual(quiet.body.center.y, 55.5, accuracy: 0.1)
        XCTAssertNil(StageWords.quiet.birth)
        XCTAssertTrue(StageFigure(scene: .welcome(at: evening), size: size).hasField)
        XCTAssertNil(StageWords.welcome.word)
    }

    /// Ohne Geburtsstellen steht sofort ein ruhiger Satz da, und er wechselt jeden Tag.
    func testNoBirthPointsAnswersAtOnce() {
        let started = Date()
        let keys: [String] = (0..<3).map { DailyReading(natal: [:], date: evening.addingTimeInterval(Double($0) * 86_400)).headlineKey }
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
        XCTAssertEqual(Set(keys).count, 3)
        XCTAssertTrue(keys.allSatisfy { $0.hasPrefix("day.quiet.") })
    }

    /// Auf dem kleinsten iPhone stehen Satz, Bild, Grund, beide Tipps, Knopf und Schutzhinweis im ersten Ausschnitt.
    func testRoomForThePicture() {
        let text = T("day.saturn.trine.1"), reason = TransitText.plain(.moon, .trine, .saturn) + " " + T("stands.saturn")
        let hints = [T("do.saturn"), T("dont.moon")]
        let small = TodayRoom(width: 375, viewport: 598, isBig: false), large = TodayRoom(width: 420, viewport: 767, isBig: false)
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(large.isCompact)
        for room in [small, large] {
            // Nichts muss weichen: Das Bild hat seine volle Höhe, etwa die Hälfte der früheren.
            XCTAssertEqual(room.stage(headline: text, reason: reason, hints: hints), room.picture)
            XCTAssertLessThan(room.picture, room.width * 0.42)
        }
        XCTAssertEqual(small.stage(headline: String(repeating: text, count: 6), reason: reason, hints: hints), TodayRoom.least)
        XCTAssertLessThan(small.titleSize(String(repeating: text, count: 2)), small.titleSize("Kurz."))
        XCTAssertEqual(large.titleSize(text), 34)
    }

    /// Die Beispieltage der Bildschirmfotos gibt es wirklich.
    func testSampleDaysExist() throws {
        let natal = NatalChart(birth: .demo).reliable
        for kind in kinds {
            let day = try XCTUnwrap(StageSample.firstDay("\(kind)", natal: natal, from: evening), "\(kind)")
            XCTAssertEqual(DailyReading(natal: natal, date: day).lead?.kind, kind)
        }
        XCTAssertNil(DailyReading(natal: [:], date: evening).lead)
    }
}
