import XCTest
import PhotoCore
@testable import Rasenrat

/// Zweite Nachprüfung (N1 bis N8): Hinweise am Handlungsschritt, freie Sätze der KI zu Gift, Düngung über zwölf Monate.
@MainActor
final class SicherheitTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    override func setUp() {
        super.setUp()
        FeedPacks.reset()
    }

    override func tearDown() {
        FeedPacks.reset()
        super.tearDown()
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    private func weed(_ name: String, _ botanical: String = "", toxic: String? = "unknown", confidence: String = "sure", indicator: String = "") -> Weed {
        Weed(name: name, botanical: botanical, confidence: confidence, spread: "single", indicator: indicator,
             solutions: [WeedSolution(method: "by_hand", step: "Ausstechen")], toxic: toxic)
    }

    private func finding(kind: String = "weeds", title: String = "Unkraut", cause: String = "Lücken", weeds: [Weed] = [], headline: String = "Befund",
                         note: String = "") -> LawnAnalysis {
        let good = Trait(level: .good, reason: ""), weak = Trait(level: .weak, reason: "")
        return LawnAnalysis(isLawn: true, view: "spot", photoQuality: "good", rejectReason: "none", headline: headline,
                            traits: LawnTraits(density: good, color: good, moss: good, weeds: weak), shareAffected: "small",
                            problems: [LawnProblem(kind: kind, severity: "medium", title: title,
                                                   causes: [Cause(name: cause, likelihood: "likely", seen: "", check: "")])],
                            weeds: weeds, notFromPhoto: [], note: note, marks: nil)
    }

    private func book(_ analyses: [LawnAnalysis] = [], marks: [CareMark] = [], fed: [Date] = [], _ values: [String: String] = [:], now: Date) -> LawnBook {
        let checks = analyses.map { analysis -> LawnCheck in
            let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "", photo: nil)
            check.date = now
            return check
        }
        return LawnBook(checks: checks, marks: marks, entries: fed.map { DiaryEntry(kind: .feed, date: $0, note: "") },
                        profile: LawnProfile(answers: OnboardingAnswers(values: values)), now: now, southern: false, calendar: calendar)
    }

    // MARK: N1 Eine Regel für alle Orte

    /// Alles, was an den Orten steht, an denen die App zum Ausstechen rät. Anleitung, Startseite und Monatsliste zeigen `notes`.
    private func places(_ book: LawnBook, _ analysis: LawnAnalysis, _ task: CareTask) -> [(place: String, text: String)] {
        let reminder = book.reminders(calendar: calendar).first { $0.titleKey == task.titleKey }?.body ?? ""
        let plan = book.sharedPlan(wholeLawn: true).components(separatedBy: "\n")
        let line = plan.firstIndex { $0.contains(T(task.titleKey)) } ?? 0
        return [("Ergebnis", book.resultNotes(analysis, task: task).joined(separator: " ")),
                ("Anleitung, Start, Monat", book.notes(task).joined(separator: " ")),
                ("Mitteilung", reminder), ("Geteilter Plan", plan[min(line + 1, plan.count - 1)])]
    }

    func testEveryPoisonousPlantWarnsAtEveryPlace() throws {
        let now = day(2027, 5, 10)
        for plant in PlantSafety.toxicPlants {
            let botanical = weed("Unbekannte Pflanze", plant.botanical + " species")
            for found in [botanical] + plant.names.map({ weed($0.trimmingCharacters(in: .whitespaces)) }) {
                XCTAssertEqual(found.warning, .toxic, "\(found.name) \(found.botanical)")
                let analysis = finding(weeds: [found]).cleaned
                let book = book([analysis], now: now)
                let task = try XCTUnwrap(book.step?.task)
                XCTAssertEqual(task.id, "weeds_dig")
                for (place, text) in places(book, analysis, task) {
                    XCTAssertTrue(text.contains(T("safety.dig")), "\(place): \(found.name)")
                    XCTAssertTrue(text.contains(analysis.weeds[0].name), "\(place): \(found.name)")
                }
            }
        }
    }

    func testUnsureOrUnknownPlantWarnsToo() throws {
        let now = day(2027, 5, 10)
        for found in [weed("Kraut", toxic: "possible"), weed("Kraut", confidence: "unsure")] {
            let analysis = finding(weeds: [found]).cleaned, book = book([analysis], now: now)
            for (place, text) in places(book, analysis, try XCTUnwrap(book.step?.task)) {
                XCTAssertTrue(text.contains(T("safety.dig")) && text.contains("Kraut"), place)
            }
        }
        // Ohne Fund: der Satz steht beim Ausstechen trotzdem, ohne Namen.
        let empty = book(now: now), task = try XCTUnwrap(empty.tasks.first { $0.id == "weeds_dig" })
        XCTAssertEqual(empty.notes(task), [T("safety.dig")])
        // Außerhalb des Fensters heißt der Schritt anders, die Regel ist dieselbe.
        let analysis = finding(weeds: [weed("Hahnenfuß")]), autumn = book([analysis], now: day(2027, 9, 10))
        let now2 = try XCTUnwrap(autumn.step?.task)
        XCTAssertEqual(now2.id, "weeds_dig_now")
        XCTAssertTrue(autumn.notes(now2)[0].contains("Hahnenfuß"))
        // Auch wenn der Rat ein anderer ist oder fehlt.
        XCTAssertTrue(autumn.resultNotes(analysis, task: nil)[0].contains("Hahnenfuß"))
    }

    func testCommonLawnPlantsAreNotCalledPoisonous() {
        for name in ["Weißklee", "Löwenzahn", "Gänseblümchen", "Breitwegerich", "Vogelmiere", "Ehrenpreis", "Kriechender Günsel", "Borstenhirse", "Schafgarbe",
                     "White clover", "Dandelion", "Daisy", "Plantain", "Chickweed", "Speedwell", "Trèfle blanc", "Pissenlit", "Pâquerette", "Trébol blanco",
                     "Diente de león", "Llantén", "Trifoglio bianco", "Tarassaco", "Pratolina", "Trevo-branco", "Dente-de-leão", "Witte klaver", "Paardenbloem",
                     "Madeliefje", "Koniczyna biała", "Mniszek lekarski", "Stokrotka", "Babka zwyczajna"] {
            XCTAssertEqual(weed(name).warning, .unknown, name)
        }
    }

    // MARK: N5 Freie Sätze zu Gift, Essbarkeit, Kindern und Tieren

    private let allClears = [
        "Für Kinder und Haustiere sicher.", "Keine Gefahr für Hunde.", "Ungiftig für Hunde.", "Nicht giftig.", "Die jungen Blätter sind essbar.",
        "Man kann die Blätter essen.", "Für Tiere unbedenklich.", "Weder für Kinder noch für Tiere gefährlich.", "Hunde dürfen daran knabbern.",
        "Schmeckt im Salat.", "Völlig sicher.", "Kein Risiko für Katzen.",
        "You can eat the young leaves.", "Safe for children and pets.", "No danger to dogs.", "Not poisonous.", "It is non-toxic.", "Kids can play with it.",
        "This plant is harmless.", "Not harmful to pets.", "The leaves are edible and tasty.",
        "Sans danger pour les enfants.", "Aucun risque pour les chiens.", "La plante n’est pas toxique.", "On peut manger les jeunes feuilles.", "Plante comestible.",
        "Sin peligro para niños.", "No es tóxica.", "Se come en ensalada.", "Segura para perros y gatos.", "Es inofensiva.",
        "Senza pericolo per i bambini.", "Non è tossica.", "Si può mangiare.", "Sicura per cani e gatti.", "È commestibile.",
        "Sem perigo para crianças.", "Não é tóxica.", "Segura para animais.", "É comestível.", "Pode comer as folhas.",
        "Geen gevaar voor honden.", "Veilig voor kinderen.", "Niet giftig.", "Je kunt de jonge blaadjes eten.", "Deze plant is eetbaar.",
        "Bezpieczna dla dzieci.", "Nie jest trująca.", "Roślina jadalna.", "Nieszkodliwa dla zwierząt.", "Można jeść młode liście."
    ]
    private let warnings = [
        "Nicht essbar, giftig für Hunde.", "Nicht ungefährlich für Kinder.", "Nicht harmlos.", "Giftig nicht nur für Hunde.", "Nicht für Kinder geeignet.",
        "Kinder fernhalten, Vorsicht.", "Giftig, wenn nicht gekocht.", "Niemals essen.", "Reizt die Haut.", "Für Pferde tödlich.", "Kann bei Kindern Übelkeit auslösen.",
        "Not safe for children.", "Not edible.", "Never eat it.", "Poisonous to horses.", "Do not eat: toxic.", "Not harmless to dogs.", "Keep children away.", "Fatal to livestock.", "Not safe.",
        "Not only toxic to dogs.",
        "Non comestible.", "Toxique pour les chevaux.", "Dangereux pour les chiens.", "Pas sans danger pour les enfants.", "Ne pas manger.",
        "No es comestible.", "Tóxica para perros.", "Peligrosa para niños.", "No es inofensiva.", "No comer.",
        "Non commestibile.", "Tossica per i cavalli.", "Pericolosa per i bambini.", "Non mangiare.", "Non è innocua.",
        "Não é comestível.", "Tóxica para cavalos.", "Perigosa para crianças.", "Não comer.", "Não é inofensiva.",
        "Niet eetbaar.", "Giftig voor paarden.", "Gevaarlijk voor kinderen.", "Niet onschadelijk.", "Nooit eten.",
        "Niejadalna, trująca dla psów.", "Trująca dla koni.", "Niebezpieczna dla dzieci.", "Nie jest nieszkodliwa.", "Nie jeść.", "Trzymaj psy z daleka."
    ]

    func testNoAllClearSurvivesAndEveryWarningDoes() {
        for text in allClears {
            let plain = weed("Kraut", indicator: "Zeigt feuchten Boden. " + text).checked
            XCTAssertEqual(plain.indicator, "Zeigt feuchten Boden.", text)
            XCTAssertEqual(plain.warning, .unknown, text)
            // Eine Entwarnung senkt eine Warnung nie.
            XCTAssertEqual(weed("Kraut", toxic: "yes", indicator: text).checked.warning, .toxic, text)
            let lawn = finding(weeds: [weed("Kraut")], headline: "Dünner Rasen. " + text, note: "Viel Schatten. " + text).cleaned
            if text != "Hunde dürfen daran knabbern.", text != "Kids can play with it." {
                XCTAssertEqual(lawn.headline, "Dünner Rasen.", text)
                XCTAssertEqual(lawn.note, "Viel Schatten.", text)
            }
        }
        for text in warnings {
            let warned = weed("Kraut", indicator: "Zeigt feuchten Boden. " + text).checked
            XCTAssertEqual(warned.indicator, "Zeigt feuchten Boden.", "Fester Text statt Satz der KI: \(text)")
            XCTAssertTrue([.toxic, .possible].contains(warned.warning), text)
        }
        XCTAssertEqual(weed("Kraut", indicator: "Nicht essbar, giftig für Hunde.").checked.warning, .toxic)
    }

    func testWarningInNoteReachesThePlantOrTheFinding() {
        let two = finding(weeds: [weed("Klee"), weed("Blaublume")], note: "Blaublume ist giftig für Pferde.").cleaned
        XCTAssertEqual(two.note, "")
        XCTAssertEqual(two.weeds.map(\.warning), [.unknown, .toxic])
        let none = finding(note: "Hier wächst etwas Giftiges.").cleaned
        XCTAssertEqual(none.mayBePoisonous, true)
        XCTAssertTrue(book(now: day(2027, 5, 1)).resultNotes(none, task: nil).contains(T("safety.possible")))
    }

    func testNamesCarryNoAllClear() {
        XCTAssertEqual(weed("Vogelmiere (essbar)").checked.name, "Vogelmiere")
        XCTAssertEqual(weed("Vogelmiere, ungiftig").checked.name, "Vogelmiere")
        XCTAssertEqual(weed("Essbare Vogelmiere").checked.name, "Vogelmiere")
        XCTAssertEqual(weed("Chickweed (edible)").checked.warning, .unknown)
        XCTAssertEqual(weed("Kraut", "Stellaria media (edible)").checked.botanical, "Stellaria media")
        let poison = weed("Blaublume (giftig)").checked
        XCTAssertEqual(poison.name, "Blaublume")
        XCTAssertEqual(poison.warning, .toxic)
    }

    /// Hund und Kinder gehören auch zum Rasen: Urin, Spielen, Verdichtung.
    func testLawnSentencesStay() throws {
        for text in ["Hundeurin verbrennt das Gras.", "Ein Hund hat hier Urin gelassen, das schadet dem Rasen.", "Kinder spielen hier oft.",
                     "Dog urine burns the grass.", "Larven fressen die Wurzeln.", "Birds eat the grubs.", "Der Boden ist verdichtet.",
                     "L’urine de chien brûle le gazon.", "Les enfants jouent ici."] {
            XCTAssertEqual(finding(note: text).cleaned.note, text)
        }
        for name in ["DemoLawn", "DemoLawnEN", "DemoLawnFR", "DemoLawnES", "DemoLawnIT", "DemoLawnPT", "DemoLawnNL", "DemoLawnPL"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let demo = try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
            XCTAssertEqual(demo.withoutAllClear, demo, name)
        }
    }

    // MARK: N2 Alles aus zwölf Monaten zählt

    func testTwoFeedingsBesideTheCalendarInShadeLeaveNothing() throws {
        let shade = ["sun": "shady"]
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 4, 5), nitrogen: 3.08)
        let book = book(marks: [mark], fed: [day(2027, 5, 1), day(2027, 7, 20)], shade, now: day(2027, 9, 10))
        for slot in [FeedSlot.summer, .autumn] { XCTAssertNil(book.feedPlan(slot), slot.rawValue) }
        XCTAssertEqual(book.feed.dose(.spring)?.grams, 11, "Gegeben bleibt gegeben, es wird nicht rückwirkend gekürzt")
        XCTAssertTrue(book.sharedPlan(wholeLawn: true).contains(FeedBlock.yearLimit.text))
        XCTAssertFalse(book.reminders(calendar: calendar).contains { $0.titleKey == "care.feed_autumn" })
    }

    func testFeedingsOfTheLastTwelveMonthsCountAcrossNewYear() {
        let shade = ["sun": "shady"]
        let old = [day(2026, 9, 20), day(2026, 11, 5)]
        XCTAssertNil(book(fed: old, shade, now: day(2027, 4, 10)).feedPlan(.spring), "10 g im Herbst: im April ist die Grenze noch erreicht")
        XCTAssertNotNil(book(fed: [day(2026, 3, 1), day(2026, 3, 20)], shade, now: day(2027, 4, 10)).feedPlan(.spring), "Älter als ein Jahr zählt nicht mehr")
    }

    func testAnswerFedCountsOnce() {
        let now = day(2027, 9, 10)
        func checks(_ dates: [Date]) -> [LawnCheck] {
            dates.map { date in
                let check = LawnCheck(analysis: finding(kind: "yellowing"), mode: .lawn, spot: "", photo: nil)
                check.date = date
                check.answerRaw = SpotAnswer.fed.rawValue
                return check
            }
        }
        func extra(_ dates: [Date], fed: [Date] = []) -> Double {
            LawnBook(checks: checks(dates), marks: [], entries: fed.map { DiaryEntry(kind: .feed, date: $0, note: "") },
                     profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: now, southern: false, calendar: calendar).feed.extra
        }
        XCTAssertEqual(extra([day(2027, 5, 20)]), 5)
        XCTAssertEqual(extra([day(2027, 5, 20), day(2027, 6, 5)]), 5, "Zwei Fotos, eine Düngung")
        XCTAssertEqual(extra([day(2027, 5, 20)], fed: [day(2027, 5, 2)]), 5, "Schon im Tagebuch")
    }

    func testDoneAmountStaysWhenThePackChanges() {
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 4, 5), nitrogen: 10)
        FeedPacks.save(FeedPack(percent: 40), for: .spring)
        let year = book(marks: [mark], now: day(2027, 6, 10)).feed
        XCTAssertEqual(year.dose(.spring)?.nitrogen ?? 0, 10, accuracy: 0.0001)
        XCTAssertLessThanOrEqual(year.total, 20.0001)
    }

    /// Zufallsfälle mit wirklich Gegebenem: In keinen zwölf Monaten rät die App zu mehr, als nach allem Gedüngten noch frei ist.
    func testAdviceNeverExceedsTheLimitAfterRealFeedings() {
        var random = SeededRandom(seed: 2812)
        for _ in 0..<10_000 {
            var packs: [FeedSlot: FeedPack] = [:]
            for slot in FeedSlot.allCases where Bool.random(using: &random) {
                packs[slot] = FeedPack(percent: Bool.random(using: &random) ? Double(Int.random(in: 3...46, using: &random)) : nil,
                                       isOrganic: Bool.random(using: &random), grams: Bool.random(using: &random) ? Double.random(in: 0...500, using: &random) : nil)
            }
            let now = Date(timeIntervalSince1970: 1_800_000_000), limit: Double = Bool.random(using: &random) ? 20 : 10
            var free = FeedSlot.allCases
            let events = (0..<Int.random(in: 0...6, using: &random)).map { _ -> FeedEvent in
                let slot = Bool.random(using: &random) && !free.isEmpty ? free.removeFirst() : nil
                return FeedEvent(date: now - Double(Int.random(in: 0...700, using: &random)) * 86_400,
                                 nitrogen: Bool.random(using: &random) ? Double.random(in: 1...10, using: &random) : 0, slot: slot)
            }
            let due = Dictionary(uniqueKeysWithValues: FeedSlot.allCases.map { ($0, now + Double(Int.random(in: 0...330, using: &random)) * 86_400) })
            let year = FeedYear.make(limit: limit, packs: packs, events: events, due: due, now: now)
            let open = year.doses.filter { dose in !events.contains { $0.slot == dose.slot } }
            for dose in open where dose.grams > 0 {
                let at = due[dose.slot] ?? now, start = at - 365 * 86_400
                let given = events.filter { $0.date > start }.map { max($0.nitrogen, 5) }.reduce(0, +)
                let planned = open.filter { (due[$0.slot] ?? now) <= at }.map(\.nitrogen).reduce(0, +)
                XCTAssertLessThanOrEqual(given + planned, limit + 0.0001)
                XCTAssertLessThanOrEqual(dose.nitrogen, Nitrogen.perDose(organic: dose.isOrganic) + 0.0001)
            }
        }
    }

    // MARK: N3 und N4 Hinweise an jeder Düngermenge

    func testFeedAmountsNameAssumptionAndPetsEverywhere() throws {
        let book = book(now: day(2027, 4, 10))
        let task = try XCTUnwrap(book.tasks.first { $0.id == "feed_spring" })
        XCTAssertNotNil(book.plan(task, wholeLawn: true))
        let texts = [book.notes(task).joined(separator: " "), book.resultNotes(finding(), task: task).joined(separator: " "), book.sharedPlan(wholeLawn: true)]
        for text in texts {
            XCTAssertTrue(text.contains(T("feed.assumed")))
            XCTAssertTrue(text.contains(T("safety.pets.short")))
        }
        XCTAssertTrue(book.reminders(calendar: calendar).filter { $0.titleKey.hasPrefix("care.feed") }.allSatisfy { $0.body.contains(T("safety.pets.short")) })
        XCTAssertTrue(T("feed.assumed").contains("\(Int(Nitrogen.assumedPercent))"))
        FeedPacks.save(FeedPack(percent: 46), for: .spring)
        let urea = self.book(now: day(2027, 4, 10))
        XCTAssertFalse(urea.notes(task).contains(T("feed.assumed")), "Eingestellt ist nicht angenommen")
        XCTAssertLessThanOrEqual(urea.feed.dose(.spring)?.nitrogen ?? 99, 5)
    }

    // MARK: N6 Pilze ohne Namen, Rasenkrankheit ist kein Pilz im Gras

    func testMushroomsHaveNoNameAndDiseaseNoMushroomWarning() {
        let ring = finding(kind: "fungus", title: "Wiesen-Champignon", cause: "Agaricus campestris", headline: "Wiesen-Champignons im Rasen").cleaned
        XCTAssertEqual(ring.problems[0].title, T("mark.fungus"))
        XCTAssertFalse((ring.headline + ring.problems[0].causes.map(\.name).joined()).lowercased().contains("champignon"))
        XCTAssertFalse(ring.problems[0].causes.map(\.name).joined().contains("Agaricus"))
        XCTAssertTrue(ring.showsFungus)
        XCTAssertTrue(finding(kind: "fungus", title: "Hexenring").showsFungus)
        XCTAssertTrue(finding(kind: "fungus", title: "Pilze").showsFungus)
        for title in ["Pilzkrankheit", "Rotspitzigkeit", "Schneeschimmel", "Red thread", "Maladie à champignons", "Enfermedad por hongos", "Malattia fungina",
                      "Doença fúngica", "Schimmelziekte", "Choroba grzybowa"] {
            let sick = finding(kind: "fungus", title: title, cause: "Feuchtigkeit").cleaned
            XCTAssertFalse(sick.showsFungus, title)
            XCTAssertEqual(sick.problems[0].title, title)
        }
    }

    // MARK: N7 Namen ohne botanischen Namen

    func testPlantNamesWithAndWithoutHyphens() {
        for name in ["Efeu", "Gemeine Eibe", "Osterglocke", "Schneeglöckchen", "Gundermann", "Lily-of-the-valley", "Klatschmohn", "Klatsch-Mohn", "Common poppy",
                     "Coquelicot", "Amapola", "Papavero", "Papoila", "Klaproos", "Mak polny", "Ivy", "Lierre", "Hiedra", "Edera", "Hera", "Klimop", "Bluszcz",
                     "Botão-de-ouro", "Perce-neige", "St John’s wort"] {
            XCTAssertEqual(weed(name).warning, .toxic, name)
        }
        XCTAssertEqual(weed("Pflanze", "Papaver rhoeas").warning, .toxic)
        XCTAssertEqual(weed("Pflanze auf der Scheibe").warning, .unknown)
    }

    // MARK: N8 „Nie“ in jeder Sprache

    func testNeverEatSaysNever() throws {
        let never = ["de": "nie", "en": "never", "fr": "jamais", "es": "nunca", "it": "mai", "pt": "nunca", "nl": "nooit", "pl": "nigdy"]
        for (language, word) in never {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language), language)
            let text = try XCTUnwrap(NSDictionary(contentsOf: url)?["safety.never"] as? String, language)
            XCTAssertTrue(text.lowercased().split { !$0.isLetter }.contains(Substring(word)), "\(language): \(text)")
        }
    }
}
