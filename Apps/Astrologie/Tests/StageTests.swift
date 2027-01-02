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
        let discs: [StageDisc] = [sketch.sky, sketch.birth]
        for (i, label) in sketch.labels.enumerated() {
            XCTAssertTrue(page.contains(label.rect), "\(name) \(label.rect)")
            for other in sketch.labels[(i + 1)...] { XCTAssertFalse(label.rect.intersects(other.rect), name) }
            for disc in discs { XCTAssertFalse(label.rect.intersects(disc.box), name) }
            for line in label.lines { XCTAssertGreaterThanOrEqual(line.size, 11, "\(name) \(line.text)") }
        }
        for disc in discs { XCTAssertTrue(page.contains(disc.box), name) }
        XCTAssertFalse(discs[0].box.intersects(discs[1].box), "nebeneinander, nie übereinander: \(name)")
    }

    /// Jede Stellung zu jedem Geburtsplaneten, in jeder Sprache, auf jedem iPhone: Namen und Körper haben Platz und berühren sich nicht.
    func testNamesAndBodiesNeverOverlap() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in DailyReading.bodies {
                for kind in kinds {
                    let scene = try makeScene(kind, sky: 70, apart: kind.rawValue, natal: natal)
                    for room in rooms {
                        let words = StageWords(scene)
                        let found = sketch(StageScene(scene), words, room)
                        XCTAssertEqual(Set(found.labels.map(\.role)), kind == .opposition ? [.sky, .birth, .word] : [.sky, .birth])
                        XCTAssertNotNil(found.link)
                        check(found, "\(option.id) \(kind) \(natal) \(room.width) x \(room.viewport)")
                    }
                }
            }
            for room in rooms {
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

    /// Winkel und „gleiche Stelle“ sind in jeder Sprache gleich hoch: Der Satz hat immer zwei Zeilen Platz.
    func testThePictureIsAlwaysTheSameHeight() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for room in rooms where !room.isBig {
                for natal in [Planet.moon, .mercury] {
                    for kind in kinds {
                        let scene = try makeScene(kind, sky: 70, apart: kind.rawValue, natal: natal)
                        let view = AngleStage(scene: StageScene(scene), words: StageWords(scene), room: room)
                        XCTAssertEqual(height(view, room), room.stage, accuracy: 0.5, "\(option.id) \(view.words.sentence ?? "")")
                    }
                    let same = MoonBlock.same(try makeScene(.conjunction, sky: 70, apart: 1, natal: natal), room: room)
                    XCTAssertEqual(height(same, room), room.stage, accuracy: 0.5, "\(option.id) \(same.spoken)")
                }
            }
        }
    }

    private func height<Content: View>(_ view: Content, _ room: TodayRoom) -> CGFloat {
        let whole = view.fixedSize(horizontal: false, vertical: true)
        return UIHostingController(rootView: whole).sizeThatFits(in: CGSize(width: room.width, height: 5000)).height
    }

    /// „Gleiche Stelle“ und der ruhige Tag: alle Worte da, in jeder Sprache, und der Mond bleibt am ruhigen Tag groß.
    func testMoonBlockSaysWhatIsGoingOn() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            let scene = try makeScene(.conjunction, sky: 70, apart: 1, natal: .mars)
            for room in rooms {
                let same = MoonBlock.same(scene, room: room)
                XCTAssertEqual(same.planet, .mars)
                XCTAssertEqual(same.lines.map(\.isBirth), [false, true])
                XCTAssertTrue(same.lines[0].text.contains(TransitText.body(.moon)), "\(option.id): auch der Mond hat seinen Namen")
                XCTAssertTrue(same.lines[1].text.contains(TransitText.body(.mars)), "\(option.id): der Name steht in der Legende")
                XCTAssertTrue(try XCTUnwrap(same.why).contains(T("the.mars")), "\(option.id): der Satz erklärt „gleiche Stelle“")
                let quiet = MoonBlock.quiet(at: evening, place: vienna, room: room)
                XCTAssertNil(quiet.planet)
                XCTAssertEqual(quiet.lines.count, 1)
                for block in [same, quiet] {
                    XCTAssertFalse(["%", "°", "stage.", "phase.", "word.", "proof."].contains { block.spoken.contains($0) }, "\(option.id): \(block.spoken)")
                }
                XCTAssertGreaterThanOrEqual(height(quiet, room), 104)
                if !room.isBig {
                    XCTAssertGreaterThanOrEqual(height(quiet, room), MoonBlock.quietHeight(room) - 0.5, option.id)
                    XCTAssertLessThanOrEqual(height(quiet, room), (room.width * 0.5).rounded(), "nie im Leeren")
                }
                if !room.isBig, !room.isCompact { XCTAssertGreaterThan(MoonBlock.quietMoon(room), room.width * 0.34, "nicht verloren") }
            }
        }
        let wide = MoonBlock.fit("Geburtsplaneten", size: 16, weight: .semibold, width: 300), narrow = MoonBlock.fit("Geburtsplaneten", size: 16, weight: .semibold, width: 90)
        XCTAssertLessThan(narrow, wide)
    }

    /// „Gleiche Stelle“: Der Geburtsplanet liegt halb auf dem Rand des Monds. So sind beide zu erkennen, und nichts stößt an Rand oder Schrift.
    func testBirthPlanetOverlapsTheEdgeOfTheMoon() {
        let square = CGRect(x: 0, y: 0, width: 160, height: 160)
        for planet in DailyReading.bodies {
            let place = MoonBlock.places(160, planet: planet)
            XCTAssertTrue(square.contains(place.sky.box))
            XCTAssertGreaterThan(place.sky.radius, 160 * 0.48, "der Mond bleibt groß")
            let apart: CGFloat = hypot(place.birth.center.x - place.sky.center.x, place.birth.center.y - place.sky.center.y)
            XCTAssertGreaterThan(apart, place.sky.radius - place.birth.radius, "\(planet) ragt hinaus")
            XCTAssertLessThan(apart, place.sky.radius + place.birth.radius * 0.5, "\(planet) berührt den Mond")
            let wide: CGFloat = place.birth.radius * (planet == .saturn ? 1.86 : 1)
            XCTAssertLessThan(place.birth.center.x + wide, 160 * 1.07, "\(planet)")
            XCTAssertLessThan(place.birth.center.y + place.birth.radius, 160 * 1.07, "\(planet)")
            XCTAssertGreaterThan(place.birth.radius, 20, "\(planet)")
        }
    }

    /// Die Farbe steht nie allein: Zu jeder Linie gehört ein ganzer Satz; das Wort an der Linie nur, wo der Satz es nicht sagt, in jeder Sprache. Grad und Jahr stehen erst im Detail.
    func testEveryAngleHasItsWordAndSentence() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in [Planet.mercury, .moon] {
                for kind in kinds {
                    let scene = try makeScene(kind, sky: 80, apart: kind.rawValue, natal: natal)
                    let words = StageWords(scene)
                    XCTAssertEqual(StageScene(scene).isTense, kind == .square || kind == .opposition)
                    XCTAssertEqual(words.word != nil, kind == .opposition, "nichts steht doppelt")
                    let origin = try XCTUnwrap(words.origin), sentence = try XCTUnwrap(words.sentence)
                    for shown in [words.sky, words.birth, origin, sentence, words.spoken] {
                        XCTAssertFalse(shown.isEmpty || shown.contains("%") || shown.contains("°"), "\(option.id): \(shown)")
                        XCTAssertFalse(["stage.", "the.", "body.", "word.", "proof."].contains { shown.contains($0) }, "\(option.id): \(shown)")
                    }
                }
            }
            XCTAssertNotEqual(StageWords.word(.trine), StageWords.word(.square), option.id)
        }
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        let met = MoonBlock.same(try makeScene(.conjunction, sky: 70, apart: 1, natal: .mars), room: rooms[0])
        XCTAssertEqual(met.why, "Der Mond steht heute dort, wo Mars bei deiner Geburt stand.")
        XCTAssertEqual(StageWords.sentence(.moon, .trine, .saturn), "Der Mond und Saturn stehen günstig zueinander.")
        XCTAssertNil(StageWords.sentence(.moon, .conjunction, .mars))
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

    /// Ruhiger Tag: Das Tagebuch steht ganz im ersten Ausschnitt oder ganz darunter, nie halb; Knopf und Schutzhinweis bleiben immer darin.
    func testDiaryIsNeverCutByTheTabBar() {
        let room = TodayRoom(width: 375, viewport: 575, isBig: false)
        XCTAssertEqual(QuietScreen.fit(room, others: 300, extra: 120, least: 110), QuietScreen.Fit(stage: 127, holdsExtra: true))
        XCTAssertEqual(QuietScreen.fit(room, others: 330, extra: 120, least: 110), QuietScreen.Fit(stage: 188, holdsExtra: false))
        XCTAssertEqual(QuietScreen.fit(room, others: 400, extra: 120, least: 110), QuietScreen.Fit(stage: 147, holdsExtra: false))
        for (rest, expected) in [(CGFloat(200), CGFloat(547)), (230, 547 + QuietScreen.drop + 120)] {
            let view = QuietScreen(room: room, id: "test") {
                Color.clear.frame(height: 100)
                Color.clear.frame(minHeight: 110)
                Color.clear.frame(height: rest)
                Color.clear.frame(height: 120)
            }
            let size = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 375, height: 5000))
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
