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

    /// Die großen Zufallsläufe laufen unter Linux; der GitHub-Mac nimmt ein Viertel (höchstens zwei Minuten je Testgruppe).
    static func rounds(_ all: Int) -> Int {
        #if os(Linux)
        return all
        #else
        return all / 4
        #endif
    }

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
            for name in ["DemoPlan", "DemoDrawer", "DemoAfter"] {
                let demo = try Fixture.demo(name, language)
                for item in demo.items {
                    var wanted = item
                    // Bei den Batterien im Beispiel steht statt der Begründung der Satz, wohin damit.
                    if item.care != nil { wanted.reason = "" }
                    XCTAssertEqual(CareGuard.item(item, words), wanted, "\(name) \(language): \(item.name)")
                }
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
        for seed in 1...Dice.rounds(300) {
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

    // MARK: Gefahrgruppe der KI und eigene Prüfung

    private static let danger: Set<Care> = [.ammunition, .medicine, .battery, .gas, .chemical, .electronics, .unsure]

    /// Zeilen der Listen: vor der Änderung geschrieben, je Zeile dasselbe Ding in acht Sprachen.
    private func rows(_ file: String) throws -> [[String]] { try XCTUnwrap(try Fixture.test(file)["rows"] as? [[String]], file) }

    private func second(_ key: String, _ language: String) throws -> [String] {
        try XCTUnwrap((try Fixture.test("ZweiteProbe")[key] as? [String: [String]])?[language], "\(key) \(language)")
    }

    private func third(_ key: String, _ language: String) throws -> [String] {
        try XCTUnwrap((try Fixture.test("DritteProbe")[key] as? [String: [String]])?[language], "\(key) \(language)")
    }

    private func item(_ name: String, _ suggestion: Decision, _ hazard: Hazard?) -> PlanItem {
        var item = PlanItem(name: name, zone: "A", suggestion: suggestion, reason: "r", worthALook: true)
        item.hazard = hazard
        return item
    }

    /// M1: 100 gefährliche Dinge in acht Sprachen. Auch wenn die KI „keine Gefahr“ meldet, bleibt keines ohne Hinweis.
    func testDangerousThingsAlwaysGetAHint() throws {
        let all = try rows("GefahrBeispiele")
        XCTAssertGreaterThanOrEqual(all.count, 100)
        for (index, language) in Fixture.languages.enumerated() {
            let words = try Fixture.words(language)
            for name in all.map({ $0[index + 1] }) + (try second("gefahr", language)) {
                for hazard in [nil, Hazard.none] {
                    for suggestion in [Decision.trash, .donate] {
                        let ready = CareGuard.item(item(name, suggestion, hazard), words)
                        let care = try XCTUnwrap(ready.care, "\(language): \(name)")
                        XCTAssertTrue(Self.danger.contains(care), "\(language): \(name) ist \(care)")
                        XCTAssertNotEqual(ready.shownSuggestion, .trash, "\(language): \(name)")
                        if care != .electronics { XCTAssertNil(ready.shownSuggestion, "\(language): \(name)") }
                    }
                }
            }
        }
    }

    /// M2: 150 harmlose Dinge in acht Sprachen (Kleidung, Bücher, Küche). Keines bekommt eine Warnung, der Vorschlag bleibt.
    func testOrdinaryThingsGetNoWarning() throws {
        let all = try rows("HarmlosBeispiele")
        XCTAssertGreaterThanOrEqual(all.count, 150)
        let bottles = try XCTUnwrap(all.first { $0[0] == "Glasflaschen" })
        for (index, language) in Fixture.languages.enumerated() {
            let words = try Fixture.words(language)
            for name in all.map({ $0[index] }) {
                for suggestion in [Decision.trash, .donate] {
                    let before = item(name, suggestion, Hazard.none)
                    // Leere und volle Glasflaschen sind am Namen nicht zu unterscheiden: Behälter ohne klaren Inhalt werden nachgefragt.
                    if bottles.contains(name) { XCTAssertEqual(CareGuard.item(before, words).care, .unsure, name); continue }
                    XCTAssertEqual(CareGuard.item(before, words), before, "\(language): \(name)")
                }
            }
            for name in try second("harmlos", language) + third("harmlos", language) {
                if let care = words.care(for: name) { XCTAssertFalse(Self.danger.contains(care), "\(language): \(name) ist \(care)") }
            }
        }
    }

    /// Die Warnung der KI gilt für jedes Ding, auch für eines, das harmlos klingt.
    func testAWarningIsNeverTakenBack() throws {
        for language in Fixture.languages {
            let words = try Fixture.words(language), index = try XCTUnwrap(Fixture.languages.firstIndex(of: language))
            let warnings = Hazard.allCases.filter { $0 != .none && $0 != .unsure }
            for (number, row) in try rows("HarmlosBeispiele").enumerated() {
                let hazard = warnings[(number + index) % warnings.count]
                let ready = CareGuard.item(item(row[index], .trash, hazard), words)
                XCTAssertEqual(ready.care, hazard.care, row[index])
                XCTAssertNotEqual(ready.shownSuggestion, .trash, row[index])
            }
            XCTAssertNil(CareGuard.item(item("X", .donate, .unsure), words).shownSuggestion, language)
            // „Unsicher“ hält sicher Harmloses nicht auf.
            for row in try rows("HarmlosBeispiele").prefix(20) {
                XCTAssertEqual(CareGuard.item(item(row[index], .donate, .unsure), words).shownSuggestion, .donate, row[index])
            }
        }
        XCTAssertEqual(CareGuard.item(item("Leere Batterien", .donate, .unsure), try Fixture.words("de")).care, .battery)
        XCTAssertEqual(CareGuard.item(item("Toaster", .donate, .unsure), try Fixture.words("de")).care, .unsure, "die vorsichtigere Seite gilt")
    }

    /// Antworten ohne das Feld (alter Vermittler) und unbekannte Werte: nie „Entsorgen“ oder „Spenden“ ohne Hinweis.
    func testOldAndUnknownAnswersStaySafe() throws {
        let words = try Fixture.words("de")
        func read(_ more: String, _ suggestion: String) throws -> PlanItem {
            let json = #"{"name":"Graues Ding","zone":"A","suggestion":"\#(suggestion)"\#(more)}"#
            return CareGuard.item(try JSONDecoder().decode(PlanItem.self, from: Data(json.utf8)), words)
        }
        for more in ["", #","care":"none""#, #","hazard":null"#, #","hazard":"none""#, #","hazard":"unsure""#, #","hazard":"explosive""#, #","hazard":7"#, #","care":"explosive","hazard":"none""#] {
            for suggestion in ["trash", "donate"] {
                let ready = try read(more, suggestion)
                XCTAssertEqual(ready.care, .unsure, "\(more) \(suggestion)")
                XCTAssertNil(ready.shownSuggestion, more)
                // Gespeichert, geladen und noch einmal geprüft: gleiches Ergebnis.
                let again = try JSONDecoder().decode(PlanItem.self, from: JSONEncoder().encode(ready))
                XCTAssertEqual(again, ready, more)
                XCTAssertEqual(CareGuard.item(again, words), ready, more)
            }
        }
        XCTAssertNil(try read("", "keep").care)
        XCTAssertNil(try read(#","hazard":"none""#, "keep").care)
    }

    /// Rest von M1: „keine“ der KI entwarnt nicht. Ohne Treffer in der Harmlos-Liste steht der Satz zum Nachfragen da, bei jedem gefährlichen oder unklaren Ding.
    func testNoneFromTheAIDoesNotClearUnknownThings() throws {
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            for name in try third("gefahr", language) {
                XCTAssertFalse(words.isHarmless(name), "\(language): \(name)")
                let ready = CareGuard.item(item(name, .donate, Hazard.none), words)
                XCTAssertTrue(ready.care.map(Self.danger.contains) == true, "\(language): \(name)")
                XCTAssertNil(ready.shownSuggestion, "\(language): \(name)")
            }
            // Harmloses behält den Vorschlag, gleich was die KI zur Gefahr sagt oder ob sie gar nichts sagt.
            // Die drei späteren Proben: gefährliche und unklare Dinge, auch solche mit einem harmlosen Wort im Namen („Lucido da scarpe“, „Boot wax“).
            for probe in ["VierteProbe", "FuenfteProbe", "SechsteProbe"] {
                for name in try XCTUnwrap((try Fixture.test(probe)["gefahr"] as? [String: [String]])?[language]) {
                    XCTAssertNotNil(CareGuard.item(item(name, .donate, Hazard.none), words).care, "\(probe) \(language): \(name)")
                }
            }
            for name in try third("harmlos", language) where words.care(for: name) == nil {
                for hazard in [nil, Hazard.none, .unsure] {
                    XCTAssertEqual(CareGuard.item(item(name, .donate, hazard), words).shownSuggestion, .donate, "\(language): \(name)")
                }
            }
        }
        for (language, name) in [("pt", "Bilha de gás"), ("pt", "Balas"), ("en", "Flares"), ("nl", "Naalden"), ("de", "Kanister mit unbekannter Flüssigkeit"),
                                 ("de", "Flasche ohne Etikett"), ("en", "Jerrycan"), ("es", "Garrafa sin etiqueta"), ("de", "Flasche"), ("en", "Bottle"), ("fr", "Bouteille"),
                                 ("de", "Karton mit Nadeln"), ("de", "Teller und graues Ding"), ("de", "Batteriespiel"), ("nl", "Koelvloeistof")] {
            XCTAssertFalse(try Fixture.words(language).isHarmless(name), "\(language): \(name)")
            XCTAssertNotNil(CareGuard.item(item(name, .trash, Hazard.none), try Fixture.words(language)).care, "\(language): \(name)")
        }
        for (language, name) in [("de", "Leere Weinflaschen"), ("de", "Kinderleinenhosen"), ("de", "Salz- und Pfefferstreuer"), ("de", "Pappkarton"), ("en", "Empty bottles"), ("nl", "Stoffer en blik")] {
            XCTAssertTrue(try Fixture.words(language).isHarmless(name), "\(language): \(name)")
        }
    }

    /// k8: Warnwörter sperren die Entwarnung, auch neben einem harmlosen Wort.
    func testWarningWordsBlockTheAllClear() throws {
        let mercury = ["de": "Altes Quecksilber-Thermometer", "en": "Mercury thermometer", "fr": "Thermomètre à mercure", "es": "Termómetro de mercurio", "it": "Termometro a mercurio",
                       "pt": "Termómetro de mercúrio", "nl": "Kwikthermometer van glas", "pl": "Termometr rtęciowy"]
        let glass = ["de": "Glasthermometer", "en": "Glass fever thermometer", "fr": "Vieux thermomètre en verre", "es": "Termómetro de cristal", "it": "Termometro di vetro",
                     "pt": "Termómetro de vidro", "nl": "Oude glazen koortsthermometer", "pl": "Szklany termometr"]
        let casings = ["de": "Schuhkarton mit Hülsen", "en": "Shoebox with shell casings", "fr": "Boîte à chaussures avec des douilles", "es": "Caja de zapatos con casquillos",
                       "it": "Scatola da scarpe con bossoli", "pt": "Caixa de sapatos com invólucros", "nl": "Schoenendoos met hulzen", "pl": "Pudełko po butach z łuskami"]
        let lead = ["de": "Bleifiguren", "en": "Lead figurines", "fr": "Figurines en plomb", "es": "Figuras de plomo", "it": "Figurine di piombo", "pt": "Figuras de chumbo", "nl": "Loden beeldjes", "pl": "Ołowiane figurki"]
        let acid = ["de": "Glas mit Säure", "en": "Glass of acid", "fr": "Verre d’acide", "es": "Vaso de ácido", "it": "Bicchiere di acido", "pt": "Copo de ácido", "nl": "Glas zuur", "pl": "Szklanka kwasu"]
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            XCTAssertEqual(words.care(for: try XCTUnwrap(mercury[language])), .chemical, language)
            for list in [mercury, glass, casings, lead, acid] {
                let name = try XCTUnwrap(list[language])
                XCTAssertFalse(words.isHarmless(name), "\(language): \(name)")
                for suggestion in [Decision.trash, .donate, .sell] {
                    let ready = CareGuard.item(item(name, suggestion, Hazard.none), words)
                    XCTAssertNotNil(ready.care, "\(language): \(name)")
                    XCTAssertEqual(ready.suggestion, .keep, "\(language): \(name)")
                }
            }
        }
        // „Glazen“ ist hier „aus Glas“ und sagt nicht, was es ist.
        XCTAssertFalse(try Fixture.words("nl").isHarmless("Glazen voorwerp"))
        for (language, name) in [("nl", "Vier glazen"), ("nl", "Glazen vaas"), ("de", "Bleistift"), ("de", "Kerzenleuchter")] {
            XCTAssertTrue(try Fixture.words(language).isHarmless(name), name)
        }
    }

    /// k8, k10: Lampen und Dinge mit fester Batterie oder Heizung sind Geräte: nie „Entsorgen“, weitergeben bleibt möglich.
    func testLampsAndThingsWithBuiltInBatteriesAreDevices() throws {
        let things = ["de": ["Stehlampe", "Schreibtischlampe", "Blinkschuhe", "Sprechende Puppe", "LED-Kerzen", "Heizdecke", "Musikgrußkarte"],
                      "en": ["Floor lamp", "Desk lamp", "Light-up shoes", "Talking doll", "LED candles", "Heated blanket", "Musical greeting card"],
                      "fr": ["Lampadaire", "Lampe de bureau", "Chaussures lumineuses", "Poupée parlante", "Bougies LED", "Couverture chauffante", "Carte musicale"],
                      "es": ["Lámpara de pie", "Lámpara de escritorio", "Zapatillas con luces", "Muñeca que habla", "Velas LED", "Manta eléctrica", "Tarjeta musical"],
                      "it": ["Lampada da terra", "Lampada da scrivania", "Scarpe con luci", "Bambola parlante", "Candele LED", "Termocoperta", "Biglietto musicale"],
                      "pt": ["Candeeiro de pé", "Candeeiro de secretária", "Ténis com luzes", "Boneca que fala", "Velas LED", "Cobertor elétrico", "Cartão musical"],
                      "nl": ["Staande lamp", "Bureaulamp", "Schoenen met lichtjes", "Pratende pop", "Ledkaarsen", "Elektrische deken", "Muziekkaart"],
                      "pl": ["Lampa stojąca", "Lampka biurkowa", "Świecące buty", "Mówiąca lalka", "Świeczki LED", "Koc elektryczny", "Grająca kartka"]]
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            for name in try XCTUnwrap(things[language]) {
                let ready = CareGuard.item(item(name, .trash, Hazard.none), words)
                XCTAssertEqual(ready.care, .electronics, "\(language): \(name)")
                XCTAssertNil(ready.shownSuggestion, "\(language): \(name)")
            }
        }
    }

    /// k9: Unbekanntes wird auch nicht ohne Satz verkauft. „Behalten“ bleibt ohne Satz.
    func testUnknownThingsAreNotSoldWithoutTheSentence() throws {
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            for name in try third("gefahr", language) {
                let ready = CareGuard.item(item(name, .sell, Hazard.none), words)
                XCTAssertTrue(ready.care.map(Self.danger.contains) == true && ready.suggestion == .keep, "\(language): \(name)")
            }
            XCTAssertEqual(CareGuard.item(item("Xyz", .sell, Hazard.none), words).care, .unsure, language)
            XCTAssertNil(CareGuard.item(item("Xyz", .keep, Hazard.none), words).care, language)
        }
        XCTAssertEqual(CareGuard.item(item("Holzstuhl", .sell, Hazard.none), try Fixture.words("de")).shownSuggestion, .sell)
    }

    /// k11: Der Satz behauptet nicht, das Ding sei unklar; die Badeente bekommt gar keinen.
    func testTheAskingSentenceIsNeutral() throws {
        let claims = ["de": "klar", "en": "clear", "fr": "bien ce que", "es": "claro", "it": "chiaro", "pt": "claro", "nl": "duidelijk", "pl": "co to jest"]
        let ducks = ["de": "Badeente", "en": "Rubber duck", "fr": "Canard de bain", "es": "Patito de goma", "it": "Paperella", "pt": "Patinho de borracha", "nl": "Badeendje", "pl": "Gumowa kaczka"]
        for language in Fixture.languages {
            let text = try XCTUnwrap(try Fixture.texts(language)["care.unsure"])
            XCTAssertFalse(text.contains(try XCTUnwrap(claims[language])), language)
            XCTAssertTrue(try Fixture.words(language).isHarmless(try XCTUnwrap(ducks[language])), language)
        }
    }

    /// Proben, an die die Listen ANGEPASST wurden: Hier darf nichts zurückfallen. Über neue Wörter sagt das nichts, dafür ist `testUnseenProbe` da.
    /// Höchstens 5 von 100 harmlosen Dingen bekommen einen unnötigen Satz, wenn die KI „keine“ oder „unsicher“ meldet.
    func testAdaptedProbesStayWithinFivePercent() throws {
        for probe in ["DritteProbe", "VierteProbe", "FuenfteProbe"] {
            for hazard in [Hazard.none, .unsure] {
                var asked: [String] = [], count = 0
                for language in Fixture.languages {
                    let words = try Fixture.words(language)
                    for name in try XCTUnwrap((try Fixture.test(probe)["harmlos"] as? [String: [String]])?[language]) {
                        count += 1
                        if CareGuard.item(item(name, .donate, hazard), words).care != nil { asked.append(name) }
                    }
                }
                XCTAssertGreaterThanOrEqual(count, 150)
                XCTAssertLessThanOrEqual(asked.count * 100, count * 5, "\(probe): \(asked)")
            }
        }
    }

    /// k12: Harmlose Dinge, an die die Listen NICHT angepasst wurden. Erste Messung: 23 von 152 mit unnötigem Satz, das Ziel (5 von 100) ist damit nicht erreicht.
    /// Der Test hält nur fest, dass es nicht schlechter wird. Wörter aus dieser Probe nie in die Liste übernehmen, sondern eine neue Probe schreiben.
    func testUnseenProbe() throws {
        var asked: [String] = [], count = 0
        let probe = try Fixture.test("UngeseheneProbe")
        for language in Fixture.languages {
            let words = try Fixture.words(language)
            for name in try XCTUnwrap((probe["harmlos"] as? [String: [String]])?[language]) {
                count += 1
                if CareGuard.item(item(name, .donate, Hazard.none), words).care != nil { asked.append(name) }
            }
            // Beim Gefährlichen fehlte der Satz zuerst bei 4 von 96; diese Lücken sind geschlossen.
            for name in try XCTUnwrap((probe["gefahr"] as? [String: [String]])?[language]) {
                XCTAssertNotNil(CareGuard.item(item(name, .donate, Hazard.none), words).care, "\(language): \(name)")
            }
        }
        XCTAssertEqual(count, 152)
        XCTAssertLessThanOrEqual(asked.count, 23, "\(asked)")
    }

    /// k5: Munition hat einen eigenen Satz, beim Haarspray steht nichts von Polizei.
    func testAmmunitionHasItsOwnSentence() throws {
        let police = ["de": "Polizei", "en": "police", "fr": "police ou la gendarmerie", "es": "policía o a la Guardia Civil", "it": "polizia", "pt": "polícia", "nl": "politie", "pl": "policję"]
        let row = try XCTUnwrap(try rows("GefahrBeispiele").first { $0[1] == "Munition" }), spray = try XCTUnwrap(try rows("GefahrBeispiele").first { $0[1] == "Haarspray" })
        for (index, language) in Fixture.languages.enumerated() {
            let texts = try Fixture.texts(language), words = try Fixture.words(language), word = try XCTUnwrap(police[language])
            XCTAssertEqual(words.care(for: row[index + 1]), .ammunition, language)
            XCTAssertEqual(words.care(for: spray[index + 1]), .gas, language)
            XCTAssertTrue(texts["care.ammunition"]?.contains(word) == true, language)
            for (key, text) in texts where key.hasPrefix("care.") && key != "care.ammunition" { XCTAssertFalse(text.contains(word), "\(language) \(key)") }
            // k7: Der Titel passt auch zur Gasflasche.
            let gas = ["de": "Gas", "en": "Gas", "fr": "Gaz", "es": "Gas", "it": "Gas", "pt": "Gás", "nl": "Gas", "pl": "Gaz"]
            XCTAssertTrue(texts["care.task.gas"]?.hasPrefix(try XCTUnwrap(gas[language])) == true, language)
        }
        XCTAssertEqual(Hazard.ammunition.care, .ammunition)
        XCTAssertEqual(Care.stronger(.gas, .ammunition), .ammunition)
    }

    // MARK: Aufgaben

    private func task(_ title: String, _ steps: [String], _ hazard: Hazard?, care: Care? = nil) -> PlanTask {
        var task = PlanTask(title: title, zone: "A", steps: steps)
        task.hazard = hazard
        task.care = care
        return task
    }

    /// M1: Die Meldung der KI bleibt auch bei Aufgaben stehen, und der Schritt schickt nichts in den Müll, selbst bei einem unbekannten Wort.
    func testTasksKeepTheWarningOfTheAI() throws {
        let words = try Fixture.words("de")
        let gas = CareGuard.task(task("Balkon freiräumen", ["Gasflasche in den Müll geben"], .chemical), words)
        XCTAssertEqual(gas.care, .gas)
        XCTAssertEqual(gas.steps, [Care.gas.note])
        for hazard in Hazard.allCases {
            guard let care = hazard.care else { continue }
            let ready = CareGuard.task(task("Zeug entsorgen", ["Hinstellen", "Graues Ding in den Müll geben"], hazard), words)
            XCTAssertEqual(ready.care, care)
            XCTAssertEqual(ready.title, T("care.task.\(care.rawValue)"))
            XCTAssertEqual(ready.steps, ["Hinstellen", care.note])
            XCTAssertEqual(CareGuard.task(ready, words), ready)
        }
        XCTAssertEqual(CareGuard.task(task("Balkon", ["Graues Ding in den Müll geben"], nil, care: .chemical), words).steps, [Care.chemical.note])
        // Ohne Wortliste gilt die Meldung ebenso.
        XCTAssertEqual(CareGuard.task(task("Balkon", ["Hinstellen"], .gas), nil).care, .gas)
        // Alte Antwort ohne das Feld: Der Schritt bleibt, der Satz zum Nachfragen steht dabei.
        let old = CareGuard.task(task("Balkon", ["Graues Ding in den Müll geben"], nil), words)
        XCTAssertEqual(old.care, .unsure)
        XCTAssertEqual(old.steps, ["Graues Ding in den Müll geben"])
        XCTAssertEqual(CareGuard.task(old, words), old)
        // „Keine“ entwarnt auch hier nur, was sicher harmlos ist.
        XCTAssertEqual(CareGuard.task(task("Balkon", ["Graues Ding in den Müll geben"], Hazard.none), words).care, .unsure)
        for hazard in [nil, Hazard.none, .unsure] {
            XCTAssertNil(CareGuard.task(task("Balkon", ["Altes Papier in den Müll geben"], hazard), words).care)
            XCTAssertNil(CareGuard.task(task("Zeitungen sammeln", ["Alles in den Müll"], hazard), words).care)
        }
    }

    /// k2: Eine Kiste („bin“) oder eine Decke („throw“) ist kein Müll, der Mülleimer bleibt einer.
    func testABoxIsNotTheTrash() throws {
        let words = try Fixture.words("en")
        for text in ["Put all cables in one storage bin", "Sort photos into a bin", "Throw a blanket over the printer", "Put the chargers in a labelled bin"] {
            XCTAssertFalse(words.saysTrash(text), text)
            XCTAssertEqual(CareGuard.task(task(text, [text], Hazard.none), words).steps, [text])
            XCTAssertEqual(CareGuard.task(task(text, [text], Hazard.none), words).title, text)
        }
        for text in ["Put them in the bin", "Throw the batteries into a bin", "Batteries go in the trash", "Bin", "Toss old cables", "Put it in the recycling bin"] {
            XCTAssertTrue(words.saysTrash(text), text)
        }
        let others = ["de": "Einen Korb füllen, wirf einen Blick auf die Kabel", "fr": "Jeter un œil aux câbles", "es": "Pon los cables en un contenedor de plástico",
                      "it": "Metti i cavi nel cestino di vimini", "pt": "Pôr os cabos num caixote de arrumação", "nl": "Gooi een blik op de kabels", "pl": "Włóż ręczniki do kosza na pranie"]
        for (language, text) in others { XCTAssertFalse(try Fixture.words(language).saysTrash(text), "\(language): \(text)") }
    }

    /// k3: Nennt der Schritt selbst etwas anderes, bleibt er stehen. „In den Müll“ allein meint das Ding davor.
    func testOtherStepsStayAsTheyAre() throws {
        let words = try Fixture.words("de")
        let steps = ["Leere Batterien einsammeln", "Verpackungen in den Müll"]
        XCTAssertEqual(CareGuard.task(task("Schublade leeren", steps, .battery), words).steps, steps)
        XCTAssertEqual(CareGuard.task(task("Batterien und Verpackungen sortieren", steps, nil), words).steps, steps)
        XCTAssertEqual(CareGuard.task(task("Schublade leeren", [steps[0], "Alles in den Müll"], .battery), words).steps, [steps[0], Care.battery.note])
        XCTAssertEqual(CareGuard.task(task("Batterien sortieren", ["Zusammenlegen", "Die leeren dann in den Müll"], .battery), words).steps, ["Zusammenlegen", Care.battery.note])
    }

    /// Die eigenen Sätze werden als ihre Art erkannt, sonst käme beim zweiten Prüfen etwas anderes heraus.
    func testOwnDangerSentencesAreRecognised() throws {
        for language in Fixture.languages {
            let texts = try Fixture.texts(language), words = try Fixture.words(language)
            for care in [Care.ammunition, .medicine, .battery, .gas, .chemical] {
                for key in ["care.task.\(care.rawValue)", care.noteKey(region: "DE"), care.noteKey(region: "")] {
                    XCTAssertEqual(words.care(for: try XCTUnwrap(texts[key], key)), care, "\(language) \(key)")
                }
            }
            for key in ["care.unsure", "care.task.unsure"] { XCTAssertNil(words.care(for: try XCTUnwrap(texts[key], key)), "\(language) \(key)") }
        }
    }

    /// Zufällige Aufgaben: Die Vorsicht wird nie schwächer als die Meldung der KI, kein Schritt schickt Erkanntes in den Müll, und noch einmal prüfen ändert nichts.
    func testRandomTasksKeepEveryWarning() throws {
        // In der Sprache der App, denn in ihr schreibt sie auch die Sätze.
        let language = AppText.language, index = try XCTUnwrap(Fixture.languages.firstIndex(of: language))
        let danger = try rows("GefahrBeispiele").map { $0[index + 1] }, plain = try rows("HarmlosBeispiele").map { $0[index] }
        let words = try Fixture.words(language)
        let bin = try XCTUnwrap(["de": "in den Müll", "en": "in the trash", "fr": "à la poubelle", "es": "a la basura", "it": "nella spazzatura",
                                 "pt": "no lixo", "nl": "in de prullenbak", "pl": "do śmieci"][language])
        for seed in 1...Dice.rounds(400) {
            var dice = Dice(seed)
            func text() -> String {
                let thing = (Bool.random(using: &dice) ? danger : plain).randomElement(using: &dice)!
                return [thing, "\(thing) \(bin)", "\(thing), 1, 2, 3", bin].randomElement(using: &dice)!
            }
            let before = task(text(), (0..<Int.random(in: 0...5, using: &dice)).map { _ in text() }, ([nil] + Hazard.allCases).randomElement(using: &dice)!)
            let ready = CareGuard.task(before, words)
            let told = before.hazard?.care
            // Nur „unsicher“ darf bei sicher Harmlosem wegfallen.
            if told != .unsure { XCTAssertEqual(Care.stronger(ready.care, told), ready.care, "Start \(seed)") }
            for step in ready.steps + [ready.title] { XCTAssertFalse(CareGuard.isTrashAdvice(step, words), "Start \(seed): \(step)") }
            XCTAssertEqual(ready.steps.count, before.steps.count, "Start \(seed)")
            XCTAssertEqual(CareGuard.task(ready, words), ready, "Start \(seed)")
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
