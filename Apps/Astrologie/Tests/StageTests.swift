import XCTest
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung von „Heute“: Das Bild zeigt den gerechneten Winkel, und kein Schild verdeckt etwas.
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

    private func check(_ layout: StageLayout, _ name: String) {
        let page = CGRect(origin: .zero, size: layout.frame.size)
        XCTAssertFalse(layout.labels.isEmpty, name)
        for (i, label) in layout.labels.enumerated() {
            XCTAssertTrue(page.contains(label.rect), name)
            XCTAssertTrue(layout.frame.isFree(label.rect, inside: label.isInside), name)
            for other in layout.labels[(i + 1)...] { XCTAssertFalse(label.rect.intersects(other.rect), name) }
        }
        for disc in [layout.frame.body, layout.frame.dot] {
            let box = CGRect(x: disc.center.x - disc.radius, y: disc.center.y - disc.radius, width: 2 * disc.radius, height: 2 * disc.radius)
            XCTAssertTrue(page.contains(box), name)
        }
    }

    private func direction(_ p: CGPoint, _ c: CGPoint) -> Double { Double(atan2(c.y - p.y, p.x - c.x)) * 180 / .pi }

    /// Jeder Winkel, rund um den Horizont, auch knapp daneben: Alle Schilder haben Platz, das Bild misst den echten Winkel.
    func testLabelsNeverOverlapAndAnglesAreReal() throws {
        let sizes: [(size: CGSize, isBig: Bool, isCompact: Bool)] = [(CGSize(width: 393, height: 290), false, false), (CGSize(width: 375, height: 190), false, true),
                                                                      (CGSize(width: 375, height: 248), true, true)]
        for (n, language) in ["de", "pl"].enumerated() {
            UserDefaults.standard.set(language, forKey: AspektaLanguage.key)
            for kind in kinds {
                for step in 0..<6 {
                    let sky = Double(step * 60 + n * 30 + 10)
                    let off = Double(step % 3)
                    let sign: Double = step % 2 == 0 ? 1 : -1
                    let scene = try makeScene(kind, sky: sky, apart: sign * (kind.rawValue + off), transiting: step % 3 == 2 ? .venus : .moon)
                    let form = sizes[step % sizes.count]
                    let name = "\(language) \(kind) \(sky) \(form.size)"
                    let layout = try XCTUnwrap(StageLayout.make(scene: StageScene(scene), words: StageWords(scene), size: form.size, isBig: form.isBig,
                                                                isCompact: form.isCompact), name)
                    XCTAssertEqual(Set(layout.labels.map(\.role)), [.word, .you, .birth, .sky], name)
                    check(layout, name)
                    let dot = layout.frame.dot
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

    /// „Gleiche Stelle“ und der ruhige Tag: alle Worte da, in jeder Sprache, und kein Wort bricht, auch auf dem SE und bei großer Schrift.
    func testMoonBlockSaysWhatIsGoingOn() throws {
        let rooms = [TodayRoom(width: 375, viewport: 575, isBig: false), TodayRoom(width: 420, viewport: 745, isBig: false), TodayRoom(width: 375, viewport: 575, isBig: true)]
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            let scene = try makeScene(.conjunction, sky: 70, apart: 1, natal: .mars)
            for room in rooms {
                let same = MoonBlock.same(scene, room: room)
                XCTAssertEqual(same.planet, TransitText.body(.mars))
                XCTAssertEqual(same.lines.map(\.isBirth), [false, true])
                let quiet = MoonBlock.quiet(at: evening, place: vienna, room: room)
                XCTAssertNil(quiet.planet)
                for block in [same, quiet] {
                    XCTAssertFalse(block.spoken.contains("%") || block.spoken.contains("°") || block.spoken.contains("stage.") || block.spoken.contains("phase."),
                                   "\(option.id): \(block.spoken)")
                    let whole = block.fixedSize(horizontal: false, vertical: true)
                    let height = UIHostingController(rootView: whole).sizeThatFits(in: CGSize(width: room.width, height: 5000)).height
                    XCTAssertGreaterThanOrEqual(height, 104)
                    if !room.isBig { XCTAssertLessThan(height, 210, "\(option.id): \(block.title)") }
                }
            }
        }
        let wide = MoonBlock.fit("Geburtsplaneten", size: 16, weight: .semibold, width: 300), narrow = MoonBlock.fit("Geburtsplaneten", size: 16, weight: .semibold, width: 90)
        XCTAssertLessThan(narrow, wide)
    }

    /// Die Farbe steht nie allein: Zu jedem gefärbten Winkel gehört ein Wort, in jeder Sprache. Grad und Jahr stehen erst im Detail.
    func testEveryAngleHasItsWordAndSentence() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for kind in kinds {
                let scene = try makeScene(kind, sky: 80, apart: kind.rawValue)
                let words = StageWords(scene)
                XCTAssertEqual(StageScene(scene).isTense, kind == .square || kind == .opposition)
                let word = try XCTUnwrap(words.word)
                let hit = TransitHit(transiting: .moon, natal: .mercury, kind: kind, exactness: 0, weight: 1)
                let origin = try XCTUnwrap(words.origin)
                for shown in [words.you, words.sky, words.birth, origin, word, String(TransitText.daySentence(hit).characters), words.spoken] {
                    XCTAssertFalse(shown.isEmpty || shown.contains("%") || shown.contains("°"), "\(option.id): \(shown)")
                    XCTAssertFalse(["stage.", "bridge.", "body.", "word."].contains { shown.hasPrefix($0) }, "\(option.id): \(shown)")
                }
            }
            XCTAssertNotEqual(StageWords.word(.trine), StageWords.word(.square), option.id)
        }
    }

    /// Unter dem Bild steht ein Satz, und nur die Aussage darin ist fett, in jeder Sprache und bei jeder Stelle.
    func testOneSentenceWithTheAdviceInBold() {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in DailyReading.bodies {
                for kind in kinds + [.conjunction] {
                    let hit = TransitHit(transiting: .moon, natal: natal, kind: kind, exactness: 0, weight: 1)
                    let sentence = TransitText.daySentence(hit)
                    let parts = TransitText.bridge(hit)
                    let strong: String = sentence.runs.filter { $0.inlinePresentationIntent == .stronglyEmphasized }
                        .map { String(sentence[$0.range].characters) }.joined()
                    XCTAssertEqual(strong, parts.advice, "\(option.id) \(natal) \(kind)")
                    XCTAssertEqual(String(sentence.characters), T("bridge.fmt", parts.angle, parts.advice), option.id)
                }
            }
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

    func testWelcome() throws {
        let size = CGSize(width: 375, height: 200)
        let start = try XCTUnwrap(StageLayout.make(scene: .welcome(at: evening), words: .welcome, size: size, isBig: false, isCompact: true))
        XCTAssertEqual(Set(start.labels.map(\.role)), [.you, .birth, .sky])
        check(start, "ohne Geburtsdaten")
        XCTAssertNil(StageLayout.make(scene: .welcome(at: evening), words: .welcome, size: .zero, isBig: false, isCompact: false))
    }

    /// Ohne Geburtsstellen steht sofort ein ruhiger Satz da, und er wechselt jeden Tag.
    func testNoBirthPointsAnswersAtOnce() {
        let started = Date()
        let keys: [String] = (0..<3).map { DailyReading(natal: [:], date: evening.addingTimeInterval(Double($0) * 86_400)).headlineKey }
        XCTAssertLessThan(Date().timeIntervalSince(started), 10)
        XCTAssertEqual(Set(keys).count, 3)
        XCTAssertTrue(keys.allSatisfy { $0.hasPrefix("day.quiet.") })
    }

    /// Das Bild füllt genau, was bis zum weichen Rand über der Menüleiste frei ist: nie winzig, nie höher als nötig.
    func testRoomForThePicture() {
        let small = TodayRoom(width: 375, viewport: 575, isBig: false), large = TodayRoom(width: 420, viewport: 745, isBig: false)
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(large.isCompact)
        for room in [small, large] {
            XCTAssertEqual(FirstScreen.fit(room, others: room.viewport - FirstScreen.fade - 200).stage, 200)
            XCTAssertEqual(FirstScreen.fit(room, others: room.viewport).stage, room.least)
            XCTAssertEqual(FirstScreen.fit(room, others: 0).stage, room.ideal)
        }
        let text = T("day.saturn.trine.1")
        XCTAssertLessThan(small.titleSize(String(repeating: text, count: 2)), small.titleSize("Kurz."))
        XCTAssertEqual(large.titleSize(text), 34)
    }

    /// Titel, Bild und Rest füllen den ersten Ausschnitt; was folgt, beginnt erst darunter. Ist der Rest zu hoch, rollt die Seite.
    func testFirstScreenEndsAtTheTabBar() {
        let room = TodayRoom(width: 375, viewport: 575, isBig: false)
        for (rest, expected) in [(CGFloat(250), CGFloat(547)), (100, 547), (500, 770)] {
            let view = FirstScreen(room: room, id: "test") {
                Color.clear.frame(height: 100)
                Color.clear
                Color.clear.frame(height: rest)
            }
            let size = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 375, height: 5000))
            XCTAssertEqual(size.height, expected, accuracy: 0.5, "\(rest)")
        }
    }

    /// Ruhiger Tag: Das Tagebuch steht ganz im ersten Ausschnitt oder ganz darunter, nie halb.
    func testDiaryIsNeverCutByTheTabBar() {
        let room = TodayRoom(width: 375, viewport: 575, isBig: false)
        let inside = FirstScreen.fit(room, others: 300, extra: 120, least: 110, ideal: 188)
        XCTAssertEqual(inside, FirstScreen.Fit(stage: 127, holdsExtra: true))
        let below = FirstScreen.fit(room, others: 330, extra: 120, least: 110, ideal: 188)
        XCTAssertEqual(below, FirstScreen.Fit(stage: 188, holdsExtra: false))
        for (rest, expected) in [(CGFloat(200), CGFloat(547)), (230, 547 + FirstScreen.drop + 120)] {
            let view = FirstScreen(room: room, id: "test", ideal: 188, least: 0) {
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
