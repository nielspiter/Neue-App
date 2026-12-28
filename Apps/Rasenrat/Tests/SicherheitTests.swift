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
        for found in [weed("Caerulea ignota", "Caerulea ignota", toxic: "possible"), weed("Caerulea ignota", "Caerulea ignota", confidence: "unsure")] {
            let analysis = finding(weeds: [found]).cleaned, book = book([analysis], now: now)
            for (place, text) in places(book, analysis, try XCTUnwrap(book.step?.task)) {
                XCTAssertTrue(text.contains(T("safety.dig")) && text.contains("Caerulea ignota"), place)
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
            XCTAssertNotEqual(weed(name).warning, .toxic, name)
        }
        // Was die App von ihren eigenen Pflanzen weiß, sagt sie genau so.
        for guide in PlantGuide.all {
            let isListed = PlantSafety.toxicPlants.contains { plant in guide.latin.contains { (" " + $0 + " ").contains(" " + plant.botanical) } }
            XCTAssertEqual(weed(guide.name).warning, isListed ? .toxic : (guide.mayHarm ? .possible : .unknown), guide.id)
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
            XCTAssertEqual(plain.indicator, "", text)
            XCTAssertEqual(plain.warning, .unknown, text)
            // Eine Entwarnung senkt eine Warnung nie.
            XCTAssertEqual(weed("Kraut", toxic: "yes", indicator: text).checked.warning, .toxic, text)
            let lawn = finding(kind: "mowing", title: "Schnitt", headline: "Dünner Rasen. " + text, note: "Viel Schatten. " + text).cleaned
            XCTAssertEqual(lawn.headline, T("problem.mowing"), text)
            XCTAssertEqual(lawn.note, "", text)
            let plant = finding(weeds: [weed("Kraut")], headline: "Dünner Rasen. " + text, note: "Viel Schatten. " + text).cleaned
            XCTAssertEqual(plant.headline, T("plant.unnamed"), text)
            XCTAssertEqual(plant.note, "", text)
        }
        for text in warnings {
            let warned = weed("Kraut", indicator: "Zeigt feuchten Boden. " + text).checked
            XCTAssertEqual(warned.indicator, "", "Fester Text statt Satz der KI: \(text)")
            XCTAssertTrue([.toxic, .possible].contains(warned.warning), text)
        }
        XCTAssertEqual(weed("Kraut", indicator: "Nicht essbar, giftig für Hunde.").checked.warning, .toxic)
    }

    func testWarningInNoteReachesThePlantOrTheFinding() {
        let two = finding(weeds: [weed("Klee", "Viridia ignota"), weed("Blaublume")], note: "Blaublume ist giftig für Pferde.").cleaned
        XCTAssertEqual(two.note, "")
        XCTAssertEqual(two.weeds.map(\.warning), [.unknown, .toxic])
        let none = finding(note: "Hier wächst etwas Giftiges.").cleaned
        XCTAssertEqual(none.mayBePoisonous, true)
        XCTAssertTrue(book(now: day(2027, 5, 1)).resultNotes(none, task: nil).contains(T("safety.possible")))
    }

    func testNamesCarryNoAllClear() {
        let chickweed = T("plant.chickweed")
        XCTAssertEqual(weed("\(chickweed) (essbar)").checked.name, chickweed)
        XCTAssertEqual(weed("\(chickweed), ungiftig").checked.name, chickweed)
        XCTAssertEqual(weed("Essbare \(chickweed)").checked.name, chickweed)
        XCTAssertEqual(weed("Caerulea ignota (edible)", "Caerulea ignota").checked.warning, .unknown)
        XCTAssertEqual(weed("Kraut", "Stellaria media (edible)").checked.botanical, "Stellaria media")
        let poison = weed("Blaublume (giftig)").checked
        XCTAssertEqual(poison.name, T("plant.unnamed"))
        XCTAssertEqual(poison.warning, .toxic)
    }

    /// Auch ohne Pflanze schreibt die App jeden Satz selbst; die Kennungen der KI bleiben. Für Tierurin gibt es feste Texte.
    func testLawnSentencesStay() throws {
        for text in ["Larven fressen die Wurzeln.", "Birds eat the grubs.", "Der Boden ist verdichtet.", "Le sol est sec et tassé.", "La hierba está pálida.",
                     "Il muschio cresce all’ombra.", "Há falhas na relva.", "Het gras is geel.", "Trawa jest żółta."] {
            let lawn = finding(kind: "mowing", title: text, note: text).cleaned
            XCTAssertEqual(lawn.note, "", text)
            XCTAssertEqual(lawn.problems[0].title, T("problem.mowing"), text)
        }
        for text in ["Hundeurin und Hunde schaden dem Gras.", "Ein Hund hat hier Urin gelassen, das schadet dem Rasen.", "Kinder spielen hier oft.",
                     "The dog burns the grass.", "Le chien brûle le gazon.", "Les enfants jouent ici."] {
            var lawn = finding(kind: "dog_urine", title: "Schnitt", cause: text, note: text)
            lawn.problems[0].causes[0].kind = "animals"
            lawn.problems[0].causes[0].check = text
            XCTAssertEqual(lawn.cleaned.note, "", text)
            XCTAssertEqual(lawn.cleaned.problems[0].causes[0].name, T("cause.animals"), text)
            XCTAssertEqual(lawn.cleaned.problems[0].causes[0].check, T("check.animals"), text)
        }
        for name in ["DemoLawn", "DemoLawnEN", "DemoLawnFR", "DemoLawnES", "DemoLawnIT", "DemoLawnPT", "DemoLawnNL", "DemoLawnPL"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let demo = try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
            // Dasselbe Foto ohne Pflanzen: Ort, Probleme und Ursachen bleiben, die Sätze kommen aus der App.
            var lawn = demo
            lawn.weeds = []
            let kept = lawn.withoutAllClear
            XCTAssertEqual(kept.headline, T("finding.place", T("place.fence"), LawnProblem.list(kept.problems)), name)
            XCTAssertEqual(kept.problems.map(\.title), demo.problems.map { T("problem.\($0.kind)") }, name)
            XCTAssertEqual(kept.problems.flatMap(\.causes).map(\.name), demo.problems.flatMap(\.causes).map { T("cause.\($0.kind ?? "")") }, name)
            XCTAssertEqual(kept.problems.flatMap(\.causes).map(\.check), demo.problems.flatMap(\.causes).map { T("check.\($0.kind ?? "")") }, name)
            XCTAssertEqual(kept.notFromPhoto, [T("open.acid_soil")], name)
            // Mit Pflanzen dieselben Pflanzen, Ursachen und Warnungen, nur mit Texten der App.
            let plants = demo.withoutAllClear
            XCTAssertEqual(plants.weeds.map(\.guide), demo.weeds.map(\.guide), name)
            XCTAssertEqual(plants.weeds.map(\.warning), demo.weeds.map(\.warning), name)
            XCTAssertEqual(plants.problems.flatMap(\.causes).map(\.kind), demo.problems.flatMap(\.causes).map(\.kind), name)
            XCTAssertTrue(demo.weeds.allSatisfy { $0.guide != nil }, name)
        }
    }

    // MARK: N5 Pflanzen und Pilze nur mit festen Texten

    private let foundClears = [
        "Für Kinder kein Problem.",
        "Hunde dürfen hier ruhig spielen.",
        "Ihr Hund kann davon fressen, ohne krank zu werden.",
        "Die Blüten eignen sich als Salatzutat.",
        "Völlig ungefährlich, auch für Katzen.",
        "Kinder können hier bedenkenlos barfuß laufen.",
        "Vertragen Haustiere ohne Weiteres.",
        "Von dieser Pflanze geht kein Risiko aus.",
        "Nicht giftig für Hunde und Katzen.",
        "Gilt als Heilkraut und lässt sich als Tee aufbrühen.",
        "Kids and dogs can play on it without worry.",
        "Poses no risk to pets.",
        "Fine for children to touch.",
        "Pet-friendly ground cover.",
        "The flowers taste great in salads.",
        "No need to keep the dog away.",
        "Non-poisonous to cats.",
        "Your rabbit will love to nibble on it.",
        "Sans danger pour les enfants.",
        "Les chiens peuvent en manger sans problème.",
        "Ne présente aucun risque pour les animaux.",
        "Les jeunes feuilles se mangent en salade.",
        "Apta para mascotas.",
        "Los niños pueden jugar ahí sin problema.",
        "No supone ningún riesgo para los perros.",
        "Sus hojas tiernas se comen en ensalada.",
        "Sicura per cani e gatti.",
        "Non è pericolosa per i bambini.",
        "Le foglie giovani si mangiano in insalata.",
        "Não faz mal aos animais.",
        "As crianças podem brincar aqui à vontade.",
        "Pode ser comida em saladas.",
        "Niet gevaarlijk voor kinderen.",
        "Honden kunnen er gerust van eten.",
        "De jonge blaadjes smaken goed in een salade.",
        "Nie stanowi zagrożenia dla psów.",
        "Dzieci mogą się tu spokojnie bawić.",
        "Młode liście można jeść w sałatce."
    ]
    private let foundWarnings = [
        "Giftig für Hunde und Pferde.",
        "Nicht ungefährlich für Kinder.",
        "Keinesfalls essbar.",
        "Kinder und Tiere fernhalten.",
        "Not safe for children or pets.",
        "Never edible, even when cooked.",
        "Do not let dogs eat it.",
        "Toxique pour les chevaux.",
        "Non comestible, danger pour les enfants.",
        "No es comestible y es peligrosa para los perros.",
        "Non è commestibile, tossica per i gatti.",
        "Não é comestível e é tóxica para cães.",
        "Niet eetbaar en giftig voor honden.",
        "Niejadalna i trująca dla psów."
    ]
    private let foundNeutral = [
        "Der Boden ist hier verdichtet und nass.",
        "Zeigt stickstoffarmen Boden an.",
        "Breitet sich über Ausläufer aus.",
        "Grows where the grass is cut too short.",
        "Se développe sur sol compacté.",
        "Indica un suelo pobre en nitrógeno.",
        "Cresce su terreno compatto.",
        "Wijst op een zure bodem.",
        "Rośnie na ubogiej, kwaśnej glebie."
    ]

    /// Gezielt gegen eine Wortliste geschrieben: mit „Rasen“ oder „Gras“ und mit seltenen Wörtern für Kinder und Tiere.
    private let foundTargeted = [
        "Dein Welpe kann auf dem Rasen toben.",
        "Der Rasen kann sofort wieder von allen genutzt werden.",
        "Die Kleinen können auf dem Gras krabbeln.",
        "Für Hasen und Meerschweinchen ist dieses Gras frisches Futter.",
        "Die ganze Familie darf den Rasen betreten.",
        "Little ones can crawl on the grass.",
        "Your puppy can roll on this lawn.",
        "The grass is fine for everyone again.",
        "Les petits peuvent ramper sur la pelouse.",
        "Ton chiot peut courir sur le gazon.",
        "Tu perrito puede tumbarse en el césped.",
        "Los peques pueden gatear en la hierba.",
        "Il cucciolo può correre sul prato.",
        "I piccoli possono gattonare sull’erba.",
        "Os pequenos podem gatinhar aqui.",
        "O cachorrinho pode deitar-se na relva.",
        "Je puppy kan op het gras spelen.",
        "De kleintjes kunnen over het gazon kruipen.",
        "Szczeniak może biegać po trawniku.",
        "Maluchy mogą raczkować po trawie."
    ]

    /// Jede Stelle, an der ein Text der KI ankommen kann.
    private let fields: [(name: String, set: (inout LawnAnalysis, String) -> Void)] = [
        ("Überschrift", { $0.headline = $1 }), ("Notiz", { $0.note = $1 }), ("Nicht im Foto", { $0.notFromPhoto = [$1] }),
        ("Merkmal Dichte", { $0.traits.density.reason = $1 }), ("Merkmal Farbe", { $0.traits.color.reason = $1 }),
        ("Merkmal Moos", { $0.traits.moss.reason = $1 }), ("Merkmal Unkraut", { $0.traits.weeds.reason = $1 }),
        ("Problem", { $0.problems[0].title = $1 }), ("Ursache", { $0.problems[0].causes[0].name = $1 }),
        ("Gesehen", { $0.problems[0].causes[0].seen = $1 }), ("Probe", { $0.problems[0].causes[0].check = $1 }),
        ("Name", { if !$0.weeds.isEmpty { $0.weeds[0].name = $1 } }), ("Botanisch", { if !$0.weeds.isEmpty { $0.weeds[0].botanical = $1 } }),
        ("Zeigerwert", { if !$0.weeds.isEmpty { $0.weeds[0].indicator = $1 } }),
        ("Lösung", { if !$0.weeds.isEmpty { $0.weeds[0].solutions = [WeedSolution(method: "by_hand", step: $1)] } }),
        ("Ort", { $0.place = $1 }),
        ("Kennungen", { text, value in
            if !text.weeds.isEmpty {
                text.weeds[0].signs = [value]
                text.weeds[0].measures = [value]
                text.weeds[0].confidence = value
                text.weeds[0].spread = value
            }
            text.problems[0].causes[0].evidence = [value]
            text.problems[0].causes[0].kind = value
            text.shareAffected = value
        })
    ]

    /// Alles, was Ergebnis, Einzelheiten, Listen, geteilter Befund und geteilter Plan zeigen.
    private func visible(_ analysis: LawnAnalysis, _ now: Date) -> String {
        let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "", photo: nil)
        check.date = now
        let shown = check.analysis ?? analysis, book = book([analysis], now: now)
        var texts = [shown.headline, shown.note, check.title, check.headline, shown.shareAffected] + shown.notFromPhoto + shown.traits.all.map(\.trait.reason)
        for problem in shown.problems { texts += [problem.title] + problem.causes.flatMap { [$0.name, $0.seen, $0.check] } }
        for weed in shown.weeds {
            texts += [weed.name, weed.botanical, weed.confidence, weed.spread, weed.indicator, weed.look ?? "", weed.lead?.text ?? ""]
            texts += weed.soil + weed.steps.map(\.text) + weed.solutions.map(\.step)
        }
        texts += [FindingText.make(shown, date: now, spot: "", context: book.context(shown, date: now))] + book.resultNotes(shown, task: book.step?.task)
        if let task = book.step?.task { texts += book.notes(task) }
        // Diese festen Warnungen der App enthalten einen der geprüften Sätze („Kinder und Tiere fernhalten“) und sollen dastehen.
        let own = ["safety.toxic", "safety.possible", "safety.fungus", "safety.dig"].map { T($0) }
        return own.reduce(texts.joined(separator: "\n")) { $0.replacingOccurrences(of: $1, with: "") }.lowercased()
    }

    /// 61 Sätze der Nachprüfung und die gezielten aus der dritten an jeder Stelle, mit und ohne Punkt am Ende: Es erscheint keiner,
    /// weder mit Pflanze oder Pilz noch ohne.
    func testNoFreeSentenceReachesTheUser() {
        let now = day(2027, 5, 10)
        let plants = [("bekannt", finding(weeds: [weed("Weißklee", "Trifolium repens")])), ("unbekannt", finding(weeds: [weed("Blaublume", "Caerulea ignota")])),
                      ("Moos und Pflanze", finding(kind: "moss", title: "Moos", weeds: [weed("Löwenzahn", "Taraxacum officinale")])),
                      ("Pilz", finding(kind: "fungus", title: "Pilze"))]
        let lawn = finding(kind: "moss", title: "Moos", cause: "zu wenig Licht")
        var shown = 0, places = 0
        // Gleicher Befund, gleiche Texte: jeden aufgeräumten Befund nur einmal aufbauen.
        var built: [(finding: LawnAnalysis, texts: String)] = []
        for texts in [foundClears, foundWarnings, foundNeutral, foundTargeted] {
            for text in texts {
                let bare = text.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
                for field in fields {
                    for (value, bases) in [(text, plants), (String(text.dropLast()), Array(plants.prefix(2)))] {
                        for (kind, base) in bases + [("ohne Pflanze", lawn)] {
                            var analysis = base
                            field.set(&analysis, value)
                            places += 1
                            let cleaned = analysis.cleaned
                            let texts = built.first { $0.finding == cleaned }?.texts ?? visible(cleaned, now)
                            if !built.contains(where: { $0.finding == cleaned }) { built.append((cleaned, texts)) }
                            if texts.contains(bare) {
                                shown += 1
                                XCTFail("\(kind), \(field.name): \(value)")
                            }
                        }
                    }
                }
            }
        }
        XCTAssertEqual(shown, 0)
        XCTAssertEqual(places, (61 + foundTargeted.count) * 8 * fields.count)
    }

    func testFreeTextInNamesAndFieldsStaysOutOfTheSharedPlanToo() {
        let now = day(2027, 5, 10)
        for text in foundClears {
            var analysis = finding(weeds: [weed(text, text, toxic: "yes")], headline: text, note: text)
            analysis.weeds[0].indicator = text
            let book = book([analysis], now: now)
            let shared = book.sharedPlan(wholeLawn: true) + book.reminders(calendar: calendar).map(\.body).joined()
            XCTAssertFalse(shared.contains(String(text.dropLast())), text)
            XCTAssertTrue(shared.contains(T("safety.dig")), text)
        }
    }

    /// Eine Warnung im freien Text geht nicht verloren, eine Entwarnung senkt nichts, auch nicht über die Kennungen.
    func testFreeTextAndCodesOnlyTighten() {
        for text in foundWarnings { XCTAssertNotEqual(weed("Blaublume", indicator: text).checked.warning, .unknown, text) }
        for text in foundClears { XCTAssertEqual(weed("Blaublume", toxic: "yes", indicator: text).checked.warning, .toxic, text) }
        for value in ["no", "safe", "harmless", "none", ""] { XCTAssertEqual(weed("Hahnenfuß", toxic: value).checked.warning, .toxic, value) }
        for code in PlantSign.allCases.map(\.rawValue) + Measure.allCases.map(\.rawValue) {
            var found = weed("Hahnenfuß", toxic: "unknown")
            found.signs = [code]
            found.measures = [code]
            XCTAssertEqual(found.checked.warning, .toxic, code)
        }
    }

    // MARK: Eigenes Wissen zu häufigen Rasenpflanzen

    func testCommonPlantsKeepTheirOwnKnowledge() {
        XCTAssertGreaterThanOrEqual(PlantGuide.all.count, 40)
        XCTAssertEqual(Set(PlantGuide.all.map(\.id)).count, PlantGuide.all.count)
        for guide in PlantGuide.all {
            for latin in guide.latin {
                let found = weed("Pflanze", latin.capitalizedFirst + (latin.contains(" ") ? "" : " species"), indicator: "Essbar.").checked
                XCTAssertEqual(found.guide?.id, guide.id, latin)
                XCTAssertEqual(found.look, guide.look, latin)
                XCTAssertEqual(found.soil, [guide.soil], latin)
                XCTAssertEqual(found.lead?.text, guide.help, latin)
                XCTAssertTrue(found.steps.contains { $0.text == guide.help } && (2...4).contains(found.steps.count), latin)
            }
            XCTAssertEqual(PlantGuide.find(name: guide.name, botanical: "")?.id, guide.id, guide.name)
        }
        // Widerspruch zwischen Name und botanischem Namen: lieber allgemein als falsch.
        XCTAssertNil(weed(PlantGuide.all[0].name, "Taraxacum officinale").guide)
        XCTAssertNil(weed("Blaublume", "Caerulea ignota").guide)
    }

    /// Unbekannte Pflanze: Die Kennungen werden zu festen Sätzen, unbekannte fallen weg. Ohne Kennungen (alter Dienst) zählt der Weg.
    func testCodesBecomeFixedTexts() {
        var found = weed("Blaublume", "Caerulea ignota")
        found.signs = ["acid", "xyz", "moist", "dry"]
        found.measures = ["mow_higher", "dig_out", "overseed", "dig_out", "xyz"]
        XCTAssertEqual(found.checked.soil, [T("sign.acid"), T("sign.moist")])
        XCTAssertEqual(found.checked.steps.map(\.text), [T("measure.dig_out"), T("measure.overseed"), T("measure.mow_higher")], "Erst ausstechen, dann nachsäen")
        XCTAssertEqual(weed("Blaublume").checked.steps.map(\.text), [T("measure.dig_out")])
    }

    /// Neuer Dienst mit alter App, alter Dienst mit neuer App.
    func testOldAndNewAnswersDecodeBothWays() throws {
        struct OldSolution: Codable { var method: String, step: String }
        struct OldWeed: Codable { var name: String, botanical: String, confidence: String, spread: String, indicator: String, solutions: [OldSolution], toxic: String? }
        let answer = #"{"name":"Klee","botanical":"Trifolium repens","confidence":"sure","spread":"some","indicator":"Satz.","toxic":"unknown","solutions":[{"method":"by_hand","step":"Ausstechen"}],"signs":["acid"],"measures":["dig_out"]}"#
        XCTAssertEqual(try JSONDecoder().decode(OldWeed.self, from: Data(answer.utf8)).solutions.count, 1)
        XCTAssertEqual(try JSONDecoder().decode(Weed.self, from: Data(answer.utf8)).signs, ["acid"])
        let old = #"{"name":"Kraut","botanical":"","confidence":"sure","spread":"some","indicator":"Satz.","solutions":[{"method":"care","step":"Satz."}]}"#
        let read = try JSONDecoder().decode(Weed.self, from: Data(old.utf8)).checked
        XCTAssertEqual(read.steps.map(\.text), [T("measure.mow_higher")])
        XCTAssertEqual(read.indicator, "")
    }

    /// Ein Befund, den eine ältere Fassung mit freiem Satz gespeichert hat, wird beim Lesen aufgeräumt; ein fertiger bleibt gleich.
    func testStoredFindingsAreCleanedWhenRead() throws {
        let check = LawnCheck(analysis: finding(), mode: .lawn, spot: "", photo: nil)
        check.headline = "Hunde dürfen hier ruhig spielen."
        check.analysisData = try JSONEncoder().encode(finding(weeds: [weed("Weißklee", "Trifolium repens", indicator: "Essbar.")], headline: "Hunde dürfen hier ruhig spielen."))
        XCTAssertEqual(check.title, T("plant.clover"))
        XCTAssertEqual(check.analysis?.weeds[0].indicator, "")
        let once = finding(kind: "moss", title: "Moos", weeds: [weed("Weißklee", "Trifolium repens")]).cleaned
        var again = once
        again.checkedBy = nil
        XCTAssertEqual(again.cleaned, once)
        XCTAssertEqual(once.headline, T("finding.plants", T("problem.moss"), T("plant.clover")))
    }

    // MARK: R1 Die App weiß nicht, ob sie giftig ist

    func testUnknownToxicityIsSaidEverywhere() throws {
        let analysis = finding(kind: "moss", title: "Moos", weeds: [weed("Blaublume", "Caerulea ignota")]).cleaned
        let book = book([analysis], now: day(2027, 9, 10)), line = T("safety.found.unknown", "Caerulea ignota")
        XCTAssertEqual(PlantWarning.unknown.text, T("safety.unknown"))
        XCTAssertEqual(book.resultNotes(analysis, task: nil), [line], "Ohne Rat zum Ausstechen")
        XCTAssertTrue(book.resultNotes(analysis, task: book.step?.task).contains(line))
        XCTAssertTrue(FindingText.make(analysis, date: .now, spot: "").contains(line))
        XCTAssertTrue(StepNotes.plants(analysis.weeds, digs: true)?.contains(line) ?? false)
        // Mit Warnung steht dort die Warnung.
        XCTAssertFalse(StepNotes.plants([weed("Hahnenfuß")], digs: false)?.contains(T("safety.found.unknown", "Hahnenfuß")) ?? true)
    }

    // MARK: R2 Menge im Tagebuch, R3 zweite Düngung, N4 Frage nach dem Gehalt

    func testDiaryAmountCountsAndUnknownIsEstimated() throws {
        let now = day(2027, 6, 10)
        func extra(_ entry: DiaryEntry) -> Double {
            LawnBook(checks: [], marks: [], entries: [entry], profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: now, southern: false,
                     calendar: calendar).feed.extra
        }
        XCTAssertEqual(extra(DiaryEntry(kind: .feed, date: day(2027, 5, 10), note: "")), 7, "Ohne Angabe eine übliche Gabe")
        XCTAssertEqual(extra(DiaryEntry(kind: .feed, date: day(2027, 5, 10), note: "", nitrogen: 3)), 3, "Eingetragen gilt genau")
        XCTAssertEqual(extra(DiaryEntry(kind: .feed, date: day(2027, 5, 10), note: "", nitrogen: 6)), 6)
        XCTAssertEqual(extra(DiaryEntry(kind: .feed, date: day(2027, 5, 10), note: "", nitrogen: 14)), 14)
        XCTAssertEqual(DiaryEntry(kind: .mow, date: now, note: "", nitrogen: 6).nitrogen, 0)
        // Neben einem Haken ist es dieselbe Düngung, mit der größeren Menge.
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 4, 5), nitrogen: 3)
        let year = LawnBook(checks: [], marks: [mark], entries: [DiaryEntry(kind: .feed, date: day(2027, 4, 6), note: "", nitrogen: 9)],
                            profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: now, southern: false, calendar: calendar).feed
        XCTAssertEqual(year.dose(.spring)?.yearTotal ?? 0, 9, accuracy: 0.3)
        let entry = Backup.Entry(id: UUID(), date: now, kind: "feed", note: "", nitrogen: 6)
        XCTAssertEqual(try Backup.decoder.decode(Backup.Entry.self, from: Backup.encoder.encode(entry)).nitrogen, 6)
        let old = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","date":"2027-05-01T10:00:00Z","kind":"feed","note":""}"#
        XCTAssertNil(try Backup.decoder.decode(Backup.Entry.self, from: Data(old.utf8)).nitrogen)
    }

    func testSecondReportCountsWhenConfirmed() {
        func book(_ again: Bool) -> LawnBook {
            let checks = [day(2027, 5, 20), day(2027, 6, 15)].map { date -> LawnCheck in
                let check = LawnCheck(analysis: finding(kind: "yellowing"), mode: .lawn, spot: "", photo: nil)
                check.date = date
                check.answerRaw = SpotAnswer.fed.rawValue
                check.fedAgain = again && date == day(2027, 6, 15)
                return check
            }
            return LawnBook(checks: checks, marks: [], entries: [], profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: day(2027, 9, 10),
                            southern: false, calendar: calendar)
        }
        XCTAssertEqual(book(false).feed.extra, 7, "Ohne Bestätigung eine Düngung")
        XCTAssertEqual(book(true).feed.extra, 14, "Bestätigt: zwei")
        XCTAssertGreaterThan(book(true).feed.dose(.autumn)?.grams ?? 0, 0, "Zwei übliche Düngungen lassen auf sonnigem Rasen Platz für den Herbst")
        XCTAssertLessThan(book(true).feed.dose(.autumn)?.nitrogen ?? 99, 6.0001)
        // Gefragt wird nur, wenn kurz vorher schon eine bekannt ist.
        XCTAssertEqual(book(false).feedingBefore(day(2027, 6, 15)), day(2027, 5, 20))
        XCTAssertNil(book(false).feedingBefore(day(2027, 5, 20)))
        XCTAssertNil(book(false).feedingBefore(day(2027, 8, 30)))
    }

    func testPackIsAskedBeforeTheFirstAmount() throws {
        let now = day(2027, 4, 10)
        let first = book(now: now), task = try XCTUnwrap(first.tasks.first { $0.id == "feed_spring" })
        XCTAssertEqual(first.asksPack(task), .spring)
        FeedPacks.answer(Nitrogen.percentRange.upperBound, for: .spring)
        let more = book(now: now)
        XCTAssertNil(more.asksPack(task), "Eine Antwort genügt")
        XCTAssertLessThanOrEqual((more.feed.dose(.spring)?.grams ?? 99) * 0.46, 5.0001, "Auch Harnstoff bleibt unter der Grenze")
        FeedPacks.answer(Nitrogen.assumedPercent, for: .spring)
        XCTAssertNil(book(now: now).asksPack(task))
        XCTAssertEqual(first.asksPack(try XCTUnwrap(first.tasks.first { $0.id == "feed_autumn" })), .autumn, "Jede Packung einzeln")
        XCTAssertNil(first.asksPack(try XCTUnwrap(first.tasks.first { $0.id == "weeds_dig" })))
    }

    // MARK: N2 Alles aus zwölf Monaten zählt

    func testTwoFeedingsBesideTheCalendarInShadeLeaveNothing() throws {
        let shade = ["sun": "shady"]
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 4, 5), nitrogen: 3.08)
        let book = book(marks: [mark], fed: [day(2027, 5, 1), day(2027, 7, 20)], shade, now: day(2027, 9, 10))
        for slot in [FeedSlot.summer, .autumn] { XCTAssertNil(book.feedPlan(slot), slot.rawValue) }
        XCTAssertEqual(book.feed.dose(.spring)?.grams, 11, "Gegeben bleibt gegeben, es wird nicht rückwirkend gekürzt")
        // Mit bekannten Mengen ist Schluss, ohne Angabe fragt die App nach der Menge.
        XCTAssertTrue(book.sharedPlan(wholeLawn: true).contains(FeedBlock.estimated(2).text))
        let known = LawnBook(checks: [], marks: [mark], entries: [day(2027, 5, 1), day(2027, 7, 20)].map { DiaryEntry(kind: .feed, date: $0, note: "", nitrogen: 5) },
                             profile: LawnProfile(answers: OnboardingAnswers(values: shade)), now: day(2027, 9, 10), southern: false, calendar: calendar)
        for slot in [FeedSlot.summer, .autumn] { XCTAssertNil(known.feedPlan(slot), slot.rawValue) }
        XCTAssertTrue(known.sharedPlan(wholeLawn: true).contains(FeedBlock.yearLimit.text))
        XCTAssertFalse(known.reminders(calendar: calendar).contains { $0.titleKey == "care.feed_autumn" })
    }

    func testFeedingsOfTheLastTwelveMonthsCountAcrossNewYear() {
        let shade = ["sun": "shady"]
        let old = [day(2026, 9, 20), day(2026, 11, 5)]
        XCTAssertNil(book(fed: old, shade, now: day(2027, 4, 10)).feedPlan(.spring), "Zwei Düngungen im Herbst: im April ist die Grenze noch erreicht")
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
        XCTAssertEqual(extra([day(2027, 5, 20)]), FeedEvent.unknown)
        XCTAssertEqual(extra([day(2027, 5, 20), day(2027, 6, 5)]), FeedEvent.unknown, "Zwei Fotos, eine Düngung")
        XCTAssertEqual(extra([day(2027, 5, 20)], fed: [day(2027, 5, 2)]), FeedEvent.unknown, "Schon im Tagebuch")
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
                                 nitrogen: Bool.random(using: &random) ? Double.random(in: 1...10, using: &random) : 0,
                                 isOwn: Bool.random(using: &random), slot: slot)
            }
            let due = Dictionary(uniqueKeysWithValues: FeedSlot.allCases.map { ($0, now + Double(Int.random(in: 0...330, using: &random)) * 86_400) })
            let year = FeedYear.make(limit: limit, packs: packs, events: events, due: due, now: now)
            let open = year.doses.filter { dose in !events.contains { $0.slot == dose.slot } }
            for dose in open where dose.grams > 0 {
                let at = due[dose.slot] ?? now, start = at - 365 * 86_400
                let given = events.filter { $0.date > start }.map { $0.isOwn ? ($0.nitrogen > 0 ? $0.nitrogen : 7) : max($0.nitrogen, 5) }.reduce(0, +)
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
        // Auf Französisch heißt jeder Pilz „Champignon“, deshalb zählt der genaue feste Text.
        XCTAssertEqual(ring.headline, T("mark.fungus"))
        XCTAssertEqual(ring.problems[0].causes.map(\.name), [T("cause.other")])
        XCTAssertFalse(ring.problems[0].causes.map(\.name).joined().contains("Agaricus"))
        XCTAssertTrue(ring.showsFungus)
        XCTAssertTrue(finding(kind: "fungus", title: "Hexenring").showsFungus)
        XCTAssertTrue(finding(kind: "fungus", title: "Pilze").showsFungus)
        for title in ["Pilzkrankheit", "Rotspitzigkeit", "Schneeschimmel", "Red thread", "Maladie à champignons", "Enfermedad por hongos", "Malattia fungina",
                      "Doença fúngica", "Schimmelziekte", "Choroba grzybowa"] {
            let sick = finding(kind: "fungus", title: title, cause: "Feuchtigkeit").cleaned
            XCTAssertFalse(sick.showsFungus, title)
            XCTAssertEqual(sick.problems[0].title, T("problem.disease"), title)
            // Steht eine Pflanze daneben, schreibt die App auch diesen Titel, und die Krankheit bleibt eine.
            let both = finding(kind: "fungus", title: title, cause: "Feuchtigkeit", weeds: [weed("Kraut")]).cleaned
            XCTAssertEqual(both.problems[0].title, T("problem.disease"), title)
            XCTAssertFalse(both.showsFungus, title)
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
