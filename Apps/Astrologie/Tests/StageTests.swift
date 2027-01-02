import XCTest
import SwiftUI
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung von „Heute“: Der Himmel sagt in Worten, was er zeigt, und kein Name verdeckt etwas.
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

    private let rooms = [TodayRoom(width: 375, viewport: 575, isBig: false, top: 20), TodayRoom(width: 375, viewport: 656, isBig: false, top: 50),
                         TodayRoom(width: 390, viewport: 691, isBig: false, top: 47), TodayRoom(width: 420, viewport: 745, isBig: false, top: 68),
                         TodayRoom(width: 375, viewport: 575, isBig: true, top: 20)]

    /// Übliche und größte Schrift im Bild, jeweils der niedrigste Himmel und höhere.
    private func maps(_ scene: StageScene, _ words: StageWords, _ room: TodayRoom) -> [SkyMap] {
        let scales: [CGFloat] = room.isBig ? [1.3] : [1, 1.15]
        let base: CGFloat = room.isBig ? 150 : (room.isCompact ? 126 : 170)
        var found: [SkyMap] = []
        for scale in scales {
            for more in [CGFloat(0), 40, 110] {
                let size = CGSize(width: room.width, height: (base * scale).rounded() + more)
                found.append(SkyMap(scene: scene, words: words, size: size, scale: scale))
            }
        }
        return found
    }

    /// Abstand eines Rechtecks zum Mittelpunkt einer Scheibe.
    private func distance(_ rect: CGRect, _ disc: StageDisc) -> CGFloat {
        let x: CGFloat = min(max(disc.center.x, rect.minX), rect.maxX)
        let y: CGFloat = min(max(disc.center.y, rect.minY), rect.maxY)
        return hypot(x - disc.center.x, y - disc.center.y)
    }

    private func check(_ map: SkyMap, _ name: String) {
        let page = CGRect(origin: .zero, size: map.size)
        for (i, label) in map.labels.enumerated() {
            XCTAssertTrue(page.contains(label.rect), "\(name) \(label.role) \(label.rect)")
            for other in map.labels[(i + 1)...] { XCTAssertFalse(label.rect.intersects(other.rect), "\(name) \(label.role) \(other.role)") }
            if let birth = map.birth { XCTAssertGreaterThanOrEqual(distance(label.rect, birth), birth.radius, "\(name) \(label.role)") }
            // Nur „Mond heute“ liegt auf dem Mond, auf eigenem hellem Grund.
            if label.role != .sky { XCTAssertGreaterThanOrEqual(distance(label.rect, map.sky), map.sky.radius, "\(name) \(label.role)") }
            for line in label.lines { XCTAssertGreaterThanOrEqual(line.size, 11, "\(name) \(line.text)") }
        }
        let pill = map.labels.first { $0.role == .sky }
        XCTAssertLessThanOrEqual(pill?.rect.maxY ?? 0, map.size.height - 12, "klebt nicht an der Unterkante: \(name)")
        XCTAssertGreaterThan(map.sky.box.minY, 0, "der Mond beginnt unter der Überschrift: \(name)")
        XCTAssertGreaterThan(map.sky.box.maxX, map.size.width, "rechts angeschnitten: \(name)")
        XCTAssertGreaterThan(map.sky.box.maxY, map.size.height, "unten angeschnitten: \(name)")
        if let birth = map.birth { XCTAssertTrue(page.contains(birth.box), name) }
    }

    /// Jede Stellung zu jedem Geburtsplaneten, in jeder Sprache, auf jedem iPhone: Namen und Körper haben Platz und berühren sich nicht.
    func testNamesAndBodiesNeverOverlap() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in DailyReading.bodies {
                for kind in kinds {
                    let scene = try makeScene(kind, sky: 70, apart: kind.rawValue, natal: natal)
                    let words = StageWords(scene)
                    for room in rooms {
                        for map in maps(StageScene(scene), words, room) {
                            XCTAssertEqual(Set(map.labels.map(\.role)), kind == .opposition ? [.sky, .birth, .word, .note] : [.sky, .birth, .note])
                            let link = try XCTUnwrap(map.link)
                            XCTAssertGreaterThan(hypot(link.to.x - link.from.x, link.to.y - link.from.y), 20)
                            let name = "\(option.id) \(kind) \(natal) \(map.size)"
                            let birth = try XCTUnwrap(map.birth)
                            XCTAssertGreaterThan(distance(birth.box, map.sky), map.sky.radius, "nebeneinander: \(name)")
                            check(map, name)
                        }
                    }
                }
            }
            for room in rooms {
                for map in maps(.welcome(at: evening), .welcome, room) {
                    XCTAssertEqual(Set(map.labels.map(\.role)), [.sky, .birth, .note])
                    check(map, option.id)
                }
                for map in maps(.quiet(at: evening, place: vienna), .quiet(at: evening), room) {
                    XCTAssertEqual(map.labels.map(\.role), [.sky], "am ruhigen Tag nur der Mond")
                    XCTAssertNil(map.birth)
                    XCTAssertNil(map.link)
                    check(map, option.id)
                }
            }
        }
    }

    /// Abstand zwischen den Rändern der beiden Körper.
    private func gap(_ map: SkyMap, _ natal: Planet) throws -> CGFloat {
        let birth = try XCTUnwrap(map.birth)
        let apart: CGFloat = hypot(birth.center.x - map.sky.center.x, birth.center.y - map.sky.center.y)
        return apart - map.sky.radius - SkyMap.side(natal, birth.radius)
    }

    /// „Gleiche Stelle“: Der Geburtsplanet steht dicht neben dem Mond, näher als bei jedem anderen Winkel, mit kurzer Linie und vollem Namen darüber.
    func testBirthPlanetStandsCloseToTheMoon() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            for natal in DailyReading.bodies {
                for transiting in [Planet.moon, .mercury] {
                    let scene = try makeScene(.conjunction, sky: 70, apart: 1, transiting: transiting, natal: natal)
                    let next = try makeScene(.sextile, sky: 70, apart: 60, transiting: transiting, natal: natal)
                    for room in rooms {
                        let others = maps(StageScene(next), StageWords(next), room)
                        for (map, other) in zip(maps(StageScene(scene), StageWords(scene), room), others) {
                            let name = "\(option.id) \(natal) \(map.size)"
                            let birth = try XCTUnwrap(map.birth)
                            let near: CGFloat = try gap(map, natal)
                            XCTAssertEqual(near, SkyMap.meetingGap, accuracy: 1, name)
                            let wider: CGFloat = try gap(other, natal)
                            XCTAssertLessThan(near, wider, name)
                            let link = try XCTUnwrap(map.link)
                            XCTAssertEqual(hypot(link.to.x - link.from.x, link.to.y - link.from.y), 20, accuracy: 1, name)
                            let label = try XCTUnwrap(map.labels.first { $0.role == .birth })
                            XCTAssertEqual(label.lines.count, 2, "auch „bei deiner Geburt“: \(name)")
                            XCTAssertLessThan(distance(label.rect, birth), birth.radius + 12, "direkt am Planeten: \(name)")
                            check(map, name)
                        }
                    }
                }
            }
        }
    }

    /// Jeder Planet hat seine eigene Zeichnung, und alles liegt auf der Kugel.
    func testEveryPlanetHasItsOwnSurface() {
        let planets: [Planet] = [.mercury, .venus, .mars, .jupiter, .uranus, .neptune, .pluto]
        let skins: [StageBall.Skin] = planets.map { StageBall.skin($0) }
        XCTAssertEqual(Set(skins.map(\.base)).count, planets.count)
        for skin in skins {
            XCTAssertFalse(skin.marks.isEmpty)
            for mark in skin.marks { XCTAssertLessThan(hypot(mark.x, mark.y), 1) }
        }
    }

    /// Im Tagebuch-Reiter steht in der neuen Gestaltung ein Buch; die bisherige bleibt, wie sie war.
    func testDiaryTabShowsABook() {
        XCTAssertNotNil(UIImage(systemName: TabSymbol.diaryTab(.bold)))
        XCTAssertNotEqual(TabSymbol.diaryTab(.bold), TabSymbol.diaryTab(.classic))
        XCTAssertEqual(TabSymbol.diaryTab(.classic), "circle.dotted")
    }

    /// Nicht maßstäblich, aber nie falsch herum: Ein größerer Winkel steht weiter auseinander.
    func testWiderAnglesStandFurtherApart() {
        let order: [AspectKind] = [.conjunction, .sextile, .square, .trine, .opposition]
        for (near, far) in zip(order, order.dropFirst()) { XCTAssertLessThan(SkyMap.reach(near), SkyMap.reach(far)) }
        XCTAssertLessThanOrEqual(SkyMap.reach(.opposition), 1)
    }

    private func height<Content: View>(_ view: Content, _ room: TodayRoom) -> CGFloat {
        let whole = view.fixedSize(horizontal: false, vertical: true)
        return UIHostingController(rootView: whole).sizeThatFits(in: CGSize(width: room.width, height: 5000)).height
    }

    /// Jeder Tagessatz in jeder Sprache: zwei oder drei Zeilen, nur die längsten auf schmalen iPhones vier, und darunter bleibt Platz für das Bild.
    func testEveryHeadlineLeavesRoomForTheMoon() {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            var texts: [String] = (1...3).map { T("day.quiet.\($0)") }
            for body in DailyReading.bodies {
                for kind in ["conjunction", "opposition"] { texts.append(T("day.\(body.rawValue).\(kind)")) }
                for kind in ["sextile.1", "sextile.2", "square.1", "square.2", "trine.1", "trine.2"] { texts.append(T("day.\(body.rawValue).\(kind)")) }
            }
            for room in rooms where !room.isBig {
                for text in texts {
                    let size: CGFloat = room.titleSize(text)
                    let lines: Int = TodayRoom.titleLines(text, size: size, width: room.width - 2 * Ink.gutter)
                    XCTAssertFalse(text.hasPrefix("day."), text)
                    XCTAssertLessThanOrEqual(lines, 4, "\(option.id): \(text)")
                }
            }
        }
        let scene = StageScene.quiet(at: evening, place: vienna)
        for room in rooms {
            let view = TodaySky(day: "Dienstag", headline: T("day.saturn.trine.1"), scene: scene, words: .quiet(at: evening), room: room)
            XCTAssertGreaterThan(height(view, room), room.top + room.leastPicture + 40)
        }
    }

    /// „Gleiche Stelle“ und der ruhige Tag: alle Worte da, in jeder Sprache.
    func testWordsSayWhatIsGoingOn() throws {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            let same = StageWords(try makeScene(.conjunction, sky: 70, apart: 1, natal: .mars))
            XCTAssertTrue(same.sky.contains(TransitText.body(.moon)), "\(option.id): auch der Mond hat seinen Namen")
            XCTAssertTrue(try XCTUnwrap(same.birth).contains(TransitText.body(.mars)), "\(option.id): der Name steht am Planeten")
            XCTAssertTrue(try XCTUnwrap(same.sentence).contains(T("the.mars")), "\(option.id): der Satz erklärt „gleiche Stelle“")
            XCTAssertTrue(same.spoken.contains(T("word.conjunction").firstUpper))
            let quiet = StageWords.quiet(at: evening)
            XCTAssertNil(quiet.birth)
            for words in [same, quiet] {
                for shown in [words.spoken, words.sentence ?? ""] {
                    XCTAssertFalse(shown.isEmpty)
                    XCTAssertFalse(["%", "°", "stage.", "phase.", "word.", "proof."].contains { shown.contains($0) }, "\(option.id): \(shown)")
                }
            }
            for body in DailyReading.bodies {
                XCTAssertTrue(T("stage.your.\(body.rawValue)").contains(TransitText.body(body)), "\(option.id) \(body)")
            }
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
        let met = StageWords(try makeScene(.conjunction, sky: 70, apart: 1, natal: .mars))
        XCTAssertEqual(met.birth, "Dein Mars")
        XCTAssertEqual(met.sentence, "Der Mond steht heute dort, wo Mars bei deiner Geburt stand.")
        XCTAssertEqual(StageWords.sentence(.moon, .trine, .saturn), "Der Mond und Saturn stehen günstig zueinander.")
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
        let font = UIFont.systemFont(ofSize: InkFont.scaled(16), weight: .semibold)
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

    /// Auf dem SE ist das Bild niedriger, und ein langer Tagessatz wird kleiner.
    func testRoomForThePicture() {
        let small = rooms[0], large = rooms[3]
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(large.isCompact)
        XCTAssertLessThan(small.leastPicture, large.leastPicture)
        let text = T("day.saturn.trine.1")
        XCTAssertLessThan(small.titleSize(String(repeating: text, count: 2)), small.titleSize("Kurz."))
        XCTAssertEqual(large.titleSize("Kurz."), 32)
    }

    /// Der Himmel füllt, was Text und Knopf übrig lassen: Was danach kommt, beginnt erst unter der Menüleiste. Ist der Inhalt zu hoch, rollt die Seite.
    func testFirstScreenEndsAtTheTabBar() {
        let room = rooms[0]
        XCTAssertEqual(SkyFirst.sky(room, rest: 250, least: 200), 317)
        XCTAssertEqual(SkyFirst.sky(room, rest: 450, least: 200), 200, "nie kleiner als sein Inhalt")
        XCTAssertEqual(SkyFirst.sky(rooms[4], rest: 100, least: 200), 200, "große Schrift: niedrig")
        for (rest, expected) in [(CGFloat(250), CGFloat(567)), (100, 567), (500, 700)] {
            let view = SkyFirst(room: room, id: "test") {
                Color.clear.frame(minHeight: 200, maxHeight: .infinity)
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
