import XCTest
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung von „Heute“: Die Skizze sagt in Worten, was sie zeigt, und kein Name verdeckt etwas.
@MainActor
final class StageTests: XCTestCase {
    private let evening = Date(timeIntervalSince1970: 1_797_963_240)
    private let vienna = SkyPlace(latitude: 48.2082, longitude: 16.3738, timeZone: TimeZone(identifier: "Europe/Vienna")!, birthPlace: "Wien", lastSeen: nil)
    private let kinds: [AspectKind] = [.sextile, .square, .trine, .opposition]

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

    private let rooms = [TodayRoom(width: 375, viewport: 575, isBig: false), TodayRoom(width: 375, viewport: 656, isBig: false),
                         TodayRoom(width: 390, viewport: 691, isBig: false), TodayRoom(width: 420, viewport: 745, isBig: false),
                         TodayRoom(width: 375, viewport: 575, isBig: true)]

    private func sketch(_ scene: StageScene, _ words: StageWords, _ room: TodayRoom) -> SkySketch {
        SkySketch(scene: scene, words: words, size: CGSize(width: room.width, height: room.sky), scale: room.isBig ? 1.3 : 1.15)
    }

    private func check(_ sketch: SkySketch, _ name: String) {
        let page = CGRect(origin: .zero, size: sketch.size)
        let discs: [StageDisc] = [sketch.sky, sketch.birth].compactMap { $0 }
        for (i, label) in sketch.labels.enumerated() {
            XCTAssertTrue(page.contains(label.rect), "\(name) \(label.rect)")
            for other in sketch.labels[(i + 1)...] { XCTAssertFalse(label.rect.intersects(other.rect), name) }
            for disc in discs { XCTAssertFalse(label.rect.intersects(disc.box), name) }
            for line in label.lines { XCTAssertGreaterThanOrEqual(line.size, 11, "\(name) \(line.text)") }
        }
        for disc in discs { XCTAssertTrue(page.contains(disc.box), name) }
        if discs.count == 2 { XCTAssertFalse(discs[0].box.intersects(discs[1].box), "nebeneinander, nie übereinander: \(name)") }
    }

    /// Jede Stellung zu jedem Geburtsplaneten, in jeder Sprache, auf jedem iPhone: Namen und Körper haben Platz und berühren sich nicht.
    func testNamesAndBodiesNeverOverlap() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in DailyReading.bodies {
                for kind in kinds + [.conjunction] {
                    let scene = try makeScene(kind, sky: 70, apart: kind.rawValue, natal: natal)
                    for room in rooms {
                        let words = StageWords(scene)
                        let found = sketch(StageScene(scene), words, room)
                        let roles: Set<StageLabel.Role> = kind == .conjunction ? [.sky, .birth] : [.sky, .birth, .word]
                        XCTAssertEqual(Set(found.labels.map(\.role)), roles)
                        XCTAssertEqual(found.link == nil, kind == .conjunction)
                        check(found, "\(option.id) \(kind) \(natal) \(room.width) x \(room.viewport)")
                    }
                }
            }
            for room in rooms {
                let quiet = sketch(.quiet(at: evening, place: vienna), .quiet, room)
                XCTAssertNil(quiet.birth)
                check(quiet, option.id)
                let start = sketch(.welcome(at: evening), .welcome, room)
                XCTAssertEqual(start.labels.map(\.role), [.sky, .birth])
                check(start, option.id)
            }
        }
    }

    /// Nicht maßstäblich, aber nie falsch herum: Ein größerer Winkel steht weiter auseinander.
    func testWiderAnglesStandFurtherApart() {
        let order: [AspectKind] = [.conjunction, .sextile, .square, .trine, .opposition]
        for (near, far) in zip(order, order.dropFirst()) { XCTAssertLessThan(SkySketch.reach(near), SkySketch.reach(far)) }
        XCTAssertLessThan(SkySketch.reach(.opposition), 1)
    }

    /// Winkel, „gleiche Stelle“ und ruhiger Tag sind in jeder Sprache gleich hoch: Der Satz hat immer zwei Zeilen Platz.
    func testThePictureIsAlwaysTheSameHeight() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for room in rooms where !room.isBig {
                var views: [AngleStage] = [AngleStage(scene: .quiet(at: evening, place: vienna), words: .quiet, room: room)]
                for kind in kinds + [.conjunction] {
                    for natal in [Planet.moon, .mercury] {
                        let scene = try makeScene(kind, sky: 70, apart: kind.rawValue, natal: natal)
                        views.append(AngleStage(scene: StageScene(scene), words: StageWords(scene), room: room))
                    }
                }
                for view in views {
                    let height = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: room.width, height: 5000)).height
                    XCTAssertEqual(height, room.stage, accuracy: 0.5, "\(option.id) \(view.words.sentence ?? "")")
                }
            }
        }
    }

    /// Die Farbe steht nie allein: Zu jeder Linie gehört ein Wort und ein ganzer Satz, in jeder Sprache. Grad und Jahr stehen erst im Detail.
    func testEveryAngleHasItsWordAndSentence() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in [Planet.mercury, .moon] {
                for kind in kinds + [.conjunction] {
                    let scene = try makeScene(kind, sky: 80, apart: kind.rawValue, natal: natal)
                    let words = StageWords(scene)
                    XCTAssertEqual(StageScene(scene).isTense, kind == .square || kind == .opposition)
                    XCTAssertEqual(words.word == nil, kind == .conjunction)
                    let birth = try XCTUnwrap(words.birth), origin = try XCTUnwrap(words.origin), sentence = try XCTUnwrap(words.sentence)
                    for shown in [words.sky, birth, origin, sentence, words.spoken] {
                        XCTAssertFalse(shown.isEmpty || shown.contains("%") || shown.contains("°"), "\(option.id): \(shown)")
                        XCTAssertFalse(["stage.", "the.", "body.", "word.", "proof."].contains { shown.contains($0) }, "\(option.id): \(shown)")
                    }
                }
            }
            XCTAssertNotEqual(StageWords.word(.trine), StageWords.word(.square), option.id)
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertEqual(StageWords.sentence(.moon, .trine, .saturn), "Der Mond und Saturn stehen günstig zueinander.")
        XCTAssertEqual(StageWords.sentence(.moon, .conjunction, .mars), "Der Mond steht heute dort, wo bei deiner Geburt Mars stand.")
        XCTAssertEqual(StageWords.sentence(.moon, .square, .moon), "Mond heute und Mond bei deiner Geburt stehen angespannt zueinander.")
    }

    /// Auch am Tag ohne Winkel steht unter dem Bild eine Aussage.
    func testEveryDayHasItsAdvice() {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            let quiet: String = TransitText.dayAdvice(DailyReading(natal: [:], date: evening))
            XCTAssertFalse(quiet.lowercased().hasPrefix("advice."), option.id)
            XCTAssertEqual(quiet, quiet.firstUpper)
        }
    }

    /// Hinter „Eher lassen“ steht nie selbst eine Verneinung („Eher lassen: Mahlzeiten auslassen“).
    func testThingsToLeaveAreNotNegatedTwice() {
        let words: [String: [String]] = [
            "de": ["nicht", "kein", "ohne", "auslassen", "endlos", "unklar", "nie"],
            "en": ["not ", "no ", "without", "skip", "endless", "never"],
            "fr": ["ne ", "pas ", "sans", "sauter", "jamais"],
            "es": ["no ", "sin ", "salta", "nunca"],
            "it": ["non ", "senza", "saltare", "mai "],
            "pt": ["não", "sem ", "pular", "nunca"],
            "nl": ["niet", "geen", "zonder", "overslaan", "eindeloos", "nooit"],
            "pl": ["nie", "bez ", "pomija", "nigdy"]
        ]
        let keys: [String] = DailyReading.bodies.map { "dont.\($0.rawValue)" } + (1...6).map { "dont.generic.\($0)" }
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for key in keys {
                let tip: String = T(key).lowercased()
                XCTAssertNotEqual(tip, key, option.id)
                for word in words[option.id] ?? [] {
                    XCTAssertFalse(tip.hasPrefix(word) || tip.contains(" " + word), "\(option.id): \(tip)")
                }
            }
        }
    }

    /// Auf dem SE bleibt neben Zeichen und Wort in jeder Sprache genug Platz für den Tipp, und kein Wort darin bricht.
    func testTipsHaveRoomBesideTheirLabel() {
        let font = UIFont.systemFont(ofSize: InkFont.scaled(16))
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            let label: CGFloat = TodayRoom.tipLabelWidth([T("today.do"), T("today.dont")])
            let room: CGFloat = 375 - 2 * Ink.gutter - label - 10
            for body in DailyReading.bodies {
                for key in ["do.\(body.rawValue)", "dont.\(body.rawValue)"] {
                    for word in T(key).split(separator: " ") {
                        let width: CGFloat = (String(word) as NSString).size(withAttributes: [.font: font]).width
                        XCTAssertLessThan(width * 1.06, room, "\(option.id): \(word)")
                    }
                }
            }
        }
    }

    /// Ohne Geburtsstellen steht sofort ein ruhiger Satz da, und er wechselt jeden Tag.
    func testNoBirthPointsAnswersAtOnce() {
        let started = Date()
        let keys: [String] = (0..<3).map { DailyReading(natal: [:], date: evening.addingTimeInterval(Double($0) * 86_400)).headlineKey }
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
        XCTAssertEqual(Set(keys).count, 3)
        XCTAssertTrue(keys.allSatisfy { $0.hasPrefix("day.quiet.") })
    }

    /// Das Bild hat je iPhone eine feste Höhe, und auf dem SE wird ein langer Tagessatz kleiner.
    func testRoomForThePicture() {
        let small = TodayRoom(width: 375, viewport: 575, isBig: false), large = TodayRoom(width: 420, viewport: 745, isBig: false)
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(large.isCompact)
        XCTAssertLessThan(small.stage, large.stage)
        for room in rooms { XCTAssertEqual(room.sky + room.ground, room.stage) }
        let text = T("day.saturn.trine.1")
        XCTAssertLessThan(small.titleSize(String(repeating: text, count: 2)), small.titleSize("Kurz."))
        XCTAssertEqual(large.titleSize(text), 34)
    }

    /// Was nach dem ersten Ausschnitt folgt, beginnt erst unter der Menüleiste. Ist der Inhalt zu hoch, rollt die Seite.
    func testFirstScreenEndsAtTheTabBar() {
        let room = TodayRoom(width: 375, viewport: 575, isBig: false)
        for (rest, expected) in [(CGFloat(250), CGFloat(547)), (100, 547), (500, 600)] {
            let view = FirstScreen(room: room) {
                Color.clear.frame(height: 100)
                Spacer(minLength: 0)
                Color.clear.frame(height: rest)
            }
            let size = UIHostingController(rootView: view.fixedSize(horizontal: false, vertical: true)).sizeThatFits(in: CGSize(width: 375, height: 5000))
            XCTAssertEqual(size.height, expected, accuracy: 0.5, "\(rest)")
        }
    }

    /// Die Beispieltage der Bildschirmfotos gibt es wirklich.
    func testSampleDaysExist() throws {
        let natal = NatalChart(birth: .demo).reliable
        for kind in kinds + [.conjunction] {
            let day = try XCTUnwrap(StageSample.firstDay("\(kind)", natal: natal, from: evening), "\(kind)")
            XCTAssertEqual(DailyReading(natal: natal, date: day).lead?.kind, kind)
        }
        XCTAssertNil(DailyReading(natal: [:], date: evening).lead)
    }
}
