import XCTest
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung von „Heute“: Das Bild zeigt den gerechneten Winkel, und kein Schild verdeckt etwas.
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

    private func check(_ layout: StageLayout, _ name: String) {
        let page = CGRect(origin: .zero, size: layout.frame.size)
        XCTAssertFalse(layout.labels.isEmpty, name)
        for (i, label) in layout.labels.enumerated() {
            XCTAssertTrue(page.contains(label.rect), name)
            XCTAssertTrue(layout.frame.isFree(label.rect, inside: label.isInside), name)
            for other in layout.labels[(i + 1)...] { XCTAssertFalse(label.rect.intersects(other.rect), name) }
        }
        for disc in [layout.frame.body, layout.frame.dot].compactMap({ $0 }) {
            let box = CGRect(x: disc.center.x - disc.radius, y: disc.center.y - disc.radius, width: 2 * disc.radius, height: 2 * disc.radius)
            XCTAssertTrue(page.contains(box), name)
        }
    }

    private func direction(_ p: CGPoint, _ c: CGPoint) -> Double { Double(atan2(c.y - p.y, p.x - c.x)) * 180 / .pi }

    /// Jeder Winkel, rund um den Horizont, auch knapp daneben: Alle vier Schilder haben Platz, das Bild misst den echten Winkel.
    func testLabelsNeverOverlapAndAnglesAreReal() throws {
        let sizes: [(size: CGSize, isBig: Bool, isCompact: Bool)] = [(CGSize(width: 393, height: 290), false, false), (CGSize(width: 375, height: 230), false, true),
                                                                      (CGSize(width: 375, height: 248), true, true)]
        for (n, language) in ["de", "pl"].enumerated() {
            UserDefaults.standard.set(language, forKey: AspektaLanguage.key)
            for kind in kinds {
                for step in 0..<6 {
                    let sky = Double(step * 60 + n * 30 + 10)
                    let off = Double(step % 3)
                    let sign: Double = step % 2 == 0 ? 1 : -1
                    let scene = try makeScene(kind, sky: sky, apart: sign * (kind.rawValue + off), transiting: step % 3 == 2 ? .venus : .moon)
                    let words = StageWords(scene, year: "1992", timeKnown: step % 2 == 0)
                    let form = sizes[step % sizes.count]
                    let name = "\(language) \(kind) \(sky) \(form.size)"
                    let layout = try XCTUnwrap(StageLayout.make(scene: StageScene(scene), words: words, size: form.size, isBig: form.isBig, isCompact: form.isCompact), name)
                    XCTAssertEqual(Set(layout.labels.map(\.role)), [.word, .you, .birth, .sky], name)
                    check(layout, name)
                    let dot = try XCTUnwrap(layout.frame.dot)
                    let c = layout.frame.center
                    XCTAssertEqual(Aspects.separation(direction(layout.frame.body.center, c), direction(dot.center, c)), scene.angle, accuracy: 0.01, name)
                    XCTAssertEqual(layout.frame.sweep, scene.angle, accuracy: 0.01, name)
                    // Über dem Horizont bleibt über dem Horizont.
                    XCTAssertEqual(Aspects.separation(direction(layout.frame.body.center, c), scene.skyTurn), 0, accuracy: 0.01, name)
                    XCTAssertEqual(Aspects.separation(direction(dot.center, c), scene.birthTurn), 0, accuracy: 0.01, name)
                }
            }
        }
    }

    /// Mond und Geburtsstelle fast aufeinander: Der Punkt sitzt auf dem Mond, beide Namen stehen frei daneben.
    func testConjunctionPutsThePointOnTheMoon() throws {
        for apart in [0.0, 1, 4] {
            let scene = try makeScene(.conjunction, sky: 70, apart: apart)
            let layout = try XCTUnwrap(StageLayout.make(scene: StageScene(scene), words: StageWords(scene, year: "1992", timeKnown: true),
                                                        size: CGSize(width: 393, height: 300), isBig: false, isCompact: false))
            XCTAssertTrue(layout.frame.overlaps)
            check(layout, "\(apart)")
            XCTAssertEqual(layout.labels.count, 4)
        }
    }

    /// Die Farbe steht nie allein: Zu jedem Winkel gehört ein Wort, in jeder Sprache, und günstig heißt nie wie angespannt.
    func testEveryAngleHasItsWord() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for kind in kinds {
                let scene = try makeScene(kind, sky: 80, apart: kind.rawValue)
                let known = StageWords(scene, year: "1992", timeKnown: true), unknown = StageWords(scene, year: "1992", timeKnown: false)
                XCTAssertEqual(StageScene(scene).isTense, kind == .square || kind == .opposition)
                let texts: [String?] = [known.you, known.sky, known.birth, known.year, known.word, known.detail, known.short, unknown.detail, unknown.short]
                for text in texts {
                    let shown: String = try XCTUnwrap(text)
                    XCTAssertFalse(shown.isEmpty || shown.contains("%") || shown.contains("stage."), "\(option.id): \(shown)")
                }
                XCTAssertTrue(known.detail?.contains("\(Int(kind.rawValue))°") == true)
                XCTAssertNotEqual(known.detail, unknown.detail, "Ohne Geburtszeit nur ungefähr")
            }
            XCTAssertNotEqual(StageWords.word(.trine), StageWords.word(.square), option.id)
            XCTAssertNotEqual(StageWords.word(.conjunction), StageWords.word(.opposition), option.id)
        }
    }

    func testQuietDayAndWelcome() throws {
        let quiet = StageScene.quiet(at: evening, place: vienna)
        XCTAssertNil(quiet.birthTurn)
        let size = CGSize(width: 375, height: 240)
        let calm = try XCTUnwrap(StageLayout.make(scene: quiet, words: .quiet, size: size, isBig: false, isCompact: true))
        XCTAssertNil(calm.frame.dot)
        XCTAssertEqual(Set(calm.labels.map(\.role)), [.word, .you, .sky])
        check(calm, "ohne Winkel")
        let start = try XCTUnwrap(StageLayout.make(scene: .welcome(at: evening), words: .welcome, size: size, isBig: false, isCompact: true))
        XCTAssertEqual(Set(start.labels.map(\.role)), [.you, .birth, .sky])
        check(start, "ohne Geburtsdaten")
        XCTAssertNil(StageLayout.make(scene: quiet, words: .quiet, size: .zero, isBig: false, isCompact: false))
    }

    /// Ohne Geburtsstellen steht sofort ein ruhiger Satz da, und er wechselt jeden Tag.
    func testNoBirthPointsAnswersAtOnce() {
        let started = Date()
        let keys: [String] = (0..<3).map { DailyReading(natal: [:], date: evening.addingTimeInterval(Double($0) * 86_400)).headlineKey }
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
        XCTAssertEqual(Set(keys).count, 3)
        XCTAssertTrue(keys.allSatisfy { $0.hasPrefix("day.quiet.") })
    }

    /// Das Bild wird auf kleinen Geräten kleiner, aber nie winzig, und verdrängt den Satz nicht.
    func testRoomForThePicture() {
        let text = T("day.saturn.trine.1")
        let small = TodayRoom(width: 375, viewport: 598, isBig: false), large = TodayRoom(width: 420, viewport: 767, isBig: false)
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(large.isCompact)
        for room in [small, large] {
            XCTAssertGreaterThanOrEqual(room.stage(headline: text), TodayRoom.least)
            XCTAssertLessThanOrEqual(room.stage(headline: text), room.width * 0.84)
        }
        XCTAssertEqual(small.stage(headline: String(repeating: text, count: 6)), TodayRoom.least)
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
