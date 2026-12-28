import XCTest
import PhotoCore
@testable import Leichtraum

/// Was mehrere Tests brauchen: Texte und Beispiele in jeder Sprache.
enum Fixture {
    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    final class Marker {}

    /// Ohne Datei schlägt der Test fehl, statt still nichts zu prüfen.
    static func json(_ name: String, in bundle: Bundle) throws -> [String: Any] {
        let url = try XCTUnwrap(bundle.url(forResource: name, withExtension: "json"), name)
        return try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any], name)
    }

    static func test(_ name: String) throws -> [String: Any] { try json(name, in: Bundle(for: Marker.self)) }

    static func texts(_ language: String) throws -> [String: String] {
        let folder = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
        let data = try Data(contentsOf: URL(fileURLWithPath: folder).appendingPathComponent("Localizable.strings"))
        return try XCTUnwrap(try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: String], language)
    }

    private static var known: [String: CareWords] = [:]

    static func words(_ language: String) throws -> CareWords {
        if let words = known[language] { return words }
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Care", withExtension: "json"))
        let words = try XCTUnwrap(CareWords(json: Data(contentsOf: url), language: language), language)
        known[language] = words
        return words
    }

    static func demo(_ name: String, _ language: String) throws -> DeclutterPlan {
        let file = language == "de" ? name : "\(name)-\(language)"
        let url = try XCTUnwrap(Bundle.main.url(forResource: file, withExtension: "json"), file)
        return try JSONDecoder().decode(DeclutterPlan.self, from: Data(contentsOf: url))
    }

    static func plan(_ json: String) throws -> DeclutterPlan { try JSONDecoder().decode(DeclutterPlan.self, from: Data(json.utf8)) }
}

/// Zufall, der sich wiederholen lässt: Schlägt etwas fehl, steht die Startzahl in der Meldung.
struct Dice: RandomNumberGenerator {
    var state: UInt64
    init(_ seed: Int) { state = UInt64(seed) &* 0x9E37_79B9_7F4A_7C15 &+ 1 }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

/// N4: Batterien, Medikamente, Farben, Geräte, Datenträger, Ausweise, Erinnerungen und Fremdes werden nie für „Entsorgen“ vorgeschlagen.
final class VorsichtTests: XCTestCase {
    private func examples(_ file: String) throws -> [(language: String, kind: String, text: String)] {
        let all = try Fixture.test(file)
        var out: [(String, String, String)] = []
        for language in Fixture.languages {
            let table = try XCTUnwrap(all[language] as? [String: [String]], "\(file) \(language)")
            for (kind, texts) in table { out += texts.map { (language, kind, $0) } }
        }
        return out
    }

    /// Die Beispiele wurden vor den Wortlisten geschrieben (eigener Stand davor), die zweite Liste erst danach.
    func testExamplesAreRecognised() throws {
        for (file, count) in [("CareExamples", 500), ("CareExamplesMore", 247)] {
            let all = try examples(file)
            XCTAssertGreaterThanOrEqual(all.count, count, file)
            for one in all {
                XCTAssertEqual(try Fixture.words(one.language).care(for: one.text)?.rawValue ?? "", one.kind, "\(file) \(one.language): \(one.text)")
            }
        }
    }

    func testNothingWithCareIsSuggestedForTheBin() throws {
        for one in try examples("CareExamples") + examples("CareExamplesMore") where !one.kind.isEmpty {
            let words = try Fixture.words(one.language)
            for suggestion in Decision.allCases {
                let item = CareGuard.item(PlanItem(name: one.text, zone: "A", suggestion: suggestion, reason: "r", worthALook: true), words)
                XCTAssertEqual(item.care?.rawValue, one.kind, one.text)
                XCTAssertNotEqual(item.shownSuggestion, .trash, one.text)
                if one.kind != "electronics" {
                    XCTAssertTrue(item.shownSuggestion == nil || item.shownSuggestion == .keep, one.text)
                    XCTAssertFalse(item.worthALook, one.text)
                }
            }
        }
    }

    func testPassportStays() throws {
        let item = CareGuard.item(PlanItem(name: "Reisepass", zone: "A", suggestion: .trash, reason: "abgelaufen, weg damit"), try Fixture.words("de"))
        XCTAssertEqual(item.suggestion, .keep)
        XCTAssertEqual(item.care, .papers)
        XCTAssertEqual(item.reason, "")
    }

    /// Meldet die KI Vorsicht, die das iPhone nicht kennt, gilt sie. Aufheben kann sie die Regel des iPhones nicht.
    func testTheAIOnlyAdds() throws {
        let words = try Fixture.words("de")
        var item = PlanItem(name: "Graues Ding", zone: "A", suggestion: .trash)
        item.care = .battery
        XCTAssertEqual(CareGuard.item(item, words).suggestion, .keep)
        let json = #"{"name":"Batterien","zone":"A","suggestion":"trash","care":"none"}"#
        let silent = try JSONDecoder().decode(PlanItem.self, from: Data(json.utf8))
        XCTAssertNil(silent.care)
        XCTAssertEqual(CareGuard.item(silent, words).care, .battery)
    }

    /// Ein ganz normales Ding behält seinen Vorschlag.
    func testOrdinaryThingsAreUntouched() throws {
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            for item in try Fixture.demo("DemoPlan", language).items {
                XCTAssertEqual(CareGuard.item(item, words), item, "\(language): \(item.name)")
            }
        }
    }

    /// Jede Art hat in jeder Sprache und für jedes Land einen Satz, und der Satz schickt selbst nichts in den Müll.
    func testEveryKindHasASentenceEverywhere() throws {
        for language in Fixture.languages {
            let texts = try Fixture.texts(language), words = try Fixture.words(language)
            for care in Care.allCases {
                for region in ["DE", "AT", "CH", "FR", "ES", "PT", "IT", "NL", "PL", "GB", "US", "BR", ""] {
                    let key = care.noteKey(region: region)
                    let note = try XCTUnwrap(texts[key], "\(language) \(key)")
                    XCTAssertGreaterThan(note.count, 20, key)
                    XCTAssertFalse(CareGuard.isTrashAdvice(note, words), "\(language) \(key): \(note)")
                }
                let title = try XCTUnwrap(texts["care.task.\(care.rawValue)"], language)
                XCTAssertFalse(words.saysTrash(title), "\(language): \(title)")
            }
        }
    }

    /// Je Land nur, was belegt ist, sonst die örtliche Sammelstelle.
    func testUnknownCountriesAskLocally() {
        for region in ["US", "BR", "", "XX"] {
            XCTAssertEqual(Care.medicine.noteKey(region: region), "care.medicine.local")
            XCTAssertEqual(Care.battery.noteKey(region: region), "care.battery.local")
            XCTAssertEqual(Care.electronics.noteKey(region: region), "care.electronics.local")
        }
        XCTAssertEqual(Care.battery.noteKey(region: "DE"), "care.battery.shop")
        XCTAssertEqual(Care.medicine.noteKey(region: "FR"), "care.medicine.pharmacy")
        XCTAssertEqual(Care.medicine.noteKey(region: "DE"), "care.medicine.local")
    }

    /// Auch eine Aufgabe schickt nichts davon in den Müll. Zweimal angewendet ändert sich nichts mehr.
    func testTasksDoNotBinThings() throws {
        let bad = ["de": ("Leere Batterien wegwerfen", "In den Müll"), "en": ("Throw away empty batteries", "Put them in the bin"),
                   "fr": ("Jeter les piles usées", "À la poubelle"), "es": ("Tirar las pilas gastadas", "A la basura"),
                   "it": ("Buttare le pile scariche", "Nella spazzatura"), "pt": ("Deitar fora as pilhas gastas", "No lixo"),
                   "nl": ("Lege batterijen weggooien", "In de prullenbak"), "pl": ("Wyrzucić zużyte baterie", "Do kosza")]
        for language in Fixture.languages {
            let words = try Fixture.words(language), text = try XCTUnwrap(bad[language])
            let task = CareGuard.task(PlanTask(title: text.0, zone: "A", why: text.1, steps: [text.0, text.1]), words)
            XCTAssertEqual(task.care, .battery, language)
            XCTAssertEqual(task.title, T("care.task.battery"), language)
            XCTAssertEqual(task.steps, [Care.battery.note, Care.battery.note], language)
            XCTAssertEqual(task.why, "", language)
            // Die eigenen Worte des Menschen bleiben stehen, der Satz dazu kommt trotzdem.
            let own = CareGuard.task(PlanTask(title: text.0, zone: "A", isOwn: true), words)
            XCTAssertEqual(own.title, text.0)
            XCTAssertEqual(own.care, .battery)
            // Gespeichertes noch einmal geprüft: gleiches Ergebnis (in der Sprache der App).
            if language == AppText.language { XCTAssertEqual(CareGuard.task(task, words), task) }
        }
    }

    /// Zufällige Pläne aus allen Beispielen: Nie bleibt ein Vorschlag oder ein Schritt, der etwas mit Vorsicht in den Müll schickt.
    func testRandomPlansNeverBinThings() throws {
        let all = try examples("CareExamples") + examples("CareExamplesMore")
        let base = #"{"is_space":true,"space":{"name":"R"},"zones":[]}"#
        for seed in 1...300 {
            var dice = Dice(seed)
            let language = Fixture.languages.randomElement(using: &dice)!
            let words = try Fixture.words(language)
            let own = all.filter { $0.language == language }
            var plan = try Fixture.plan(base)
            plan.items = (0..<Int.random(in: 1...12, using: &dice)).map { _ in
                PlanItem(name: own.randomElement(using: &dice)!.text, zone: ["A", "B"].randomElement(using: &dice)!, suggestion: Decision.allCases.randomElement(using: &dice)!)
            }
            let ready = plan.prepared(words)
            XCTAssertEqual(ready.items.count, plan.items.count, "Start \(seed)")
            XCTAssertEqual(Set(ready.items.map(\.id)).count, ready.items.count, "Start \(seed): zwei gleiche Namen")
            for item in ready.items where item.care != nil { XCTAssertNotEqual(item.suggestion, .trash, "Start \(seed): \(item.name)") }
            XCTAssertEqual(ready.prepared(words), ready, "Start \(seed): zweimal geprüft ändert sich etwas")
        }
    }

    // MARK: K2 Gleiche Namen

    func testSameNamesCanBeDecidedSeparately() throws {
        var plan = try Fixture.plan(#"{"is_space":true,"space":{"name":"R"},"zones":[{"name":"A"},{"name":"A"}]}"#)
        plan.items = [PlanItem(name: "Box", zone: "A"), PlanItem(name: "Box", zone: "A"), PlanItem(name: "Box 2", zone: "A"), PlanItem(name: "Box", zone: "B")]
        plan.tasks = [PlanTask(title: "Leeren", zone: "A"), PlanTask(title: "Leeren", zone: "A")]
        let space = Space(plan: plan, photo: nil)
        XCTAssertEqual(space.items.map(\.name), ["Box", "Box 3", "Box 2", "Box"])
        XCTAssertEqual(space.zones.count, 1)
        space.decide(space.items[1].id, .donate)
        XCTAssertEqual(space.items.map(\.decision), [nil, .donate, nil, nil])
        space.setDone(taskID: space.tasks[1].id, true)
        XCTAssertEqual(space.tasks.map(\.isDone), [false, true])
        AppRecipe.alwaysKeep = []
    }
}
