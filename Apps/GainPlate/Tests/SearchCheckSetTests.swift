import XCTest
@testable import GainPlate

/// D183: der Suche-Prüfsatz (`docs/suche-pruefsatz.json`, 250 deutsche Suchbegriffe) gegen die Suche, die die App heute
/// wirklich zeigt: `BasicFoods.search` über `Resources/BasicFoods.json` (Grundlebensmittel ohne Netz, deutsche Namen).
/// Die deutsche BLS-Suche (`GermanFoodSearch`) hat noch keine Daten im Repo (D20) und wird hier nicht gemessen.
///
/// Gezählt wird wie in `docs/suche-pruefsatz.md` beschrieben: Ist der **erste** Treffer die erwartete Art? Zusätzlich
/// steht im Log, wie oft sie unter den ersten drei ist. Weil der Prüfsatz nur die Art beschreibt
/// (`erwartet_erster_treffer`), legt `accepted` je Fall fest, welche Einträge aus `BasicFoods.json` als richtig zählen.
/// Fälle ohne Eintrag dort (z. B. Gulasch, Quark, Schnitzel) gibt es in der Liste gar nicht; sie zählen als Fehltreffer
/// und stehen im Log als „nicht in der Liste“.
///
/// Der Test schreibt die Quote und alle Fehltreffer ins Log (Zeilen beginnen mit „D183“) und schlägt nur fehl, wenn die
/// Quote für Platz 1 unter `minimumTop1` fällt. Die CI zeigt nur das Ende der Test-Ausgabe; deshalb steht die
/// Zusammenfassung (Quote, Gruppen, Fehltreffer, deren Lebensmittel in der Liste steht) noch einmal ganz am Schluss
/// aller Tests (`SummaryAtEnd`).
final class SearchCheckSetTests: XCTestCase {

    /// Untergrenze für Platz 1 über alle 250 Fälle. Vorgerechnet (Python-Nachbau der Suche, 6.12.2026): 115 von 250 = 46 %.
    /// Suche und Daten sind fest (kein Zufall, kein Netz), die Zahl schwankt also nicht von Lauf zu Lauf. Die Grenze liegt
    /// trotzdem deutlich darunter (100 von 250), weil der Nachbau in Kleinigkeiten (Groß/Klein, Akzente, Sortierung)
    /// von Swift abweichen kann. Sie soll nur einen echten Rückschritt der Suche oder der Liste melden.
    static let minimumTop1 = 0.40

    private struct CheckSet: Decodable {
        let faelle: [Case]
    }

    private struct Case: Decodable {
        let id: String
        let begriff: String
        let gruppe: String
        let erwartet_erster_treffer: String
        let unsicher: Bool
    }

    private func checkSet() throws -> [Case] {
        let url = Bundle(for: SearchCheckSetTests.self).url(forResource: "suche-pruefsatz", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "suche-pruefsatz.json fehlt im Test-Paket (project.yml)"))
        return try JSONDecoder().decode(CheckSet.self, from: data).faelle
    }

    private func foods() throws -> [BasicFood] {
        let url = Bundle(for: PlanStore.self).url(forResource: BasicFoods.resourceName, withExtension: "json")
            ?? Bundle.main.url(forResource: BasicFoods.resourceName, withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "BasicFoods.json fehlt im App-Bündel"))
        return BasicFoods.decode(data)
    }

    func testCheckSetIsComplete() throws {
        let cases = try checkSet()
        XCTAssertEqual(cases.count, 250)
        XCTAssertEqual(Set(cases.map { $0.id }).count, cases.count, "doppelte Kennung im Prüfsatz")
        let known = Set(cases.map { $0.id })
        XCTAssertEqual(Set(Self.accepted.keys).subtracting(known), [], "Zuordnung nennt Fälle, die es nicht gibt")
    }

    /// Jede Kennung in `accepted` muss es in `BasicFoods.json` geben, sonst zählt der Fall still als Fehltreffer.
    func testAcceptedIDsExist() throws {
        let ids = Set(try foods().map { $0.id })
        XCTAssertFalse(ids.isEmpty)
        for (caseID, list) in Self.accepted {
            for id in list.split(separator: " ") {
                XCTAssertTrue(ids.contains(String(id)), "\(caseID): \(id) gibt es nicht in BasicFoods.json")
            }
        }
    }

    func testHitRate() throws {
        let cases = try checkSet()
        let list = try foods()
        XCTAssertFalse(list.isEmpty)

        var top1 = 0
        var top3 = 0
        var inList = 0
        var inListTop1 = 0
        var groups: [String: (total: Int, top1: Int)] = [:]
        var misses: [String] = []
        var shortMisses: [String] = []

        for item in cases {
            let accepted = Set((Self.accepted[item.id] ?? "").split(separator: " ").map(String.init))
            let hits = BasicFoods.search(item.begriff, in: list, language: "de", limit: 3)
            let first = hits.first.map { accepted.contains($0.id) } ?? false
            let inTop3 = hits.contains { accepted.contains($0.id) }
            if first { top1 += 1 }
            if inTop3 { top3 += 1 }
            if !accepted.isEmpty {
                inList += 1
                if first { inListTop1 += 1 }
            }
            let group = groups[item.gruppe] ?? (0, 0)
            groups[item.gruppe] = (group.total + 1, group.top1 + (first ? 1 : 0))
            if !first {
                let shown = hits.isEmpty ? "keine Treffer" : hits.map { $0.de }.joined(separator: " / ")
                let reason = accepted.isEmpty ? " [nicht in der Liste]" : ""
                if !accepted.isEmpty { shortMisses.append("\(item.id) \(item.begriff) → \(hits.first?.de ?? "nichts")") }
                misses.append("D183 Fehltreffer \(item.id) „\(item.begriff)“\(reason): erwartet \(item.erwartet_erster_treffer); "
                              + "gezeigt: \(shown)")
            }
        }

        let total = cases.count
        let rate = total > 0 ? Double(top1) / Double(total) : 0
        var summary: [String] = [
            String(format: "D183 Trefferquote Platz 1: %d von %d = %.1f %%", top1, total, rate * 100),
            String(format: "D183 Trefferquote unter den ersten 3: %d von %d = %.1f %%", top3, total,
                   Double(top3) / Double(max(total, 1)) * 100),
            String(format: "D183 Nur Fälle, deren Lebensmittel in der Liste steht: %d von %d = %.1f %%", inListTop1, inList,
                   Double(inListTop1) / Double(max(inList, 1)) * 100)
        ]
        for name in groups.keys.sorted() {
            if let group = groups[name] { summary.append("D183 Gruppe \(name): \(group.top1) von \(group.total)") }
        }
        for line in misses { print(line) }
        for line in summary { print(line) }

        // Kurzfassung ans Ende aller Tests: Fehltreffer, deren Lebensmittel es in der Liste gibt, vier je Zeile.
        var end = summary
        end.append("D183 Fehltreffer mit Lebensmittel in der Liste (\(shortMisses.count), Begriff → erster Treffer):")
        var index = 0
        while index < shortMisses.count {
            end.append("D183   " + shortMisses[index..<min(index + 4, shortMisses.count)].joined(separator: " | "))
            index += 4
        }
        SummaryAtEnd.shared.lines = end
        XCTestObservationCenter.shared.addTestObserver(SummaryAtEnd.shared)

        XCTAssertGreaterThanOrEqual(rate, Self.minimumTop1,
                                    "Trefferquote Platz 1 unter der Untergrenze; Fehltreffer stehen im Log (D183)")
    }

    /// DA-0026: Zusatzmessung derselben 250 Fälle gegen `GermanFoodSearch.rank` (die deutsche Suche, die nach GP-0002
    /// Grundlebensmittel vor Wortanfang-Treffern zeigt). BLS-Daten fehlen (D20); als Ersatz dienen die deutschen Namen aus
    /// `BasicFoods.json` (nur Name, keine Suchwörter) als Datensatz. Einmal ohne, einmal mit der Grundlebensmittel-Liste
    /// (`Resources/grundlebensmittel.json`). Nur Ausgabe (Zeilen beginnen mit „DA0026“), keine Mindestquote.
    func testHitRateGermanFoodSearchMeasurement() throws {
        let cases = try checkSet()
        let list = try foods()
        let entries = list.map { GermanFood(id: $0.id, name: $0.de) }
        let url = Bundle(for: PlanStore.self).url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
            ?? Bundle.main.url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
        let basics = try Grundlebensmittel.laden(aus: try Data(contentsOf: try XCTUnwrap(url, "grundlebensmittel.json fehlt")))
        var out: [String] = []
        for (label, signal) in [("ohne Liste", [Grundlebensmittel]()), ("mit Liste", basics)] {
            var misses: [String] = []
            var top1 = 0
            var top3 = 0
            var groups: [String: (total: Int, top1: Int, top3: Int)] = [:]
            for item in cases {
                let accepted = Set((Self.accepted[item.id] ?? "").split(separator: " ").map(String.init))
                let hits = GermanFoodSearch.rank(item.begriff, in: entries, limit: 3, grundlebensmittel: signal)
                let first = hits.first.map { accepted.contains($0.id) } ?? false
                let inTop3 = hits.contains { accepted.contains($0.id) }
                if first { top1 += 1 }
                if inTop3 { top3 += 1 }
                let g = groups[item.gruppe] ?? (0, 0, 0)
                groups[item.gruppe] = (g.total + 1, g.top1 + (first ? 1 : 0), g.top3 + (inTop3 ? 1 : 0))
                if !first {
                    let shown = hits.isEmpty ? "keine Treffer" : hits.map { $0.name }.joined(separator: " / ")
                    if !accepted.isEmpty { misses.append("\(item.id) \(item.begriff) → \(hits.first?.name ?? "nichts")") }
                    _ = shown
                }
            }
            out.append(String(format: "DA0026 GermanFoodSearch %@: Platz 1 %d von %d = %.1f %%, Top 3 %d = %.1f %%", label, top1,
                              cases.count, Double(top1) / Double(cases.count) * 100, top3,
                              Double(top3) / Double(cases.count) * 100))
            out.append("DA0026 " + label + " Gruppen (Platz 1/Top 3 von n): " + groups.keys.sorted().map { name in
                let g = groups[name] ?? (0, 0, 0)
                return "\(name) \(g.top1)/\(g.top3) von \(g.total)"
            }.joined(separator: "; "))
            if label == "mit Liste" {
                out.append("DA0026 Fehltreffer mit Lebensmittel in der Liste (\(misses.count)):")
                var index = 0
                while index < misses.count {
                    out.append("DA0026   " + misses[index..<min(index + 5, misses.count)].joined(separator: " | "))
                    index += 5
                }
            }
        }
        for line in out { print(line) }
        SummaryAtEnd.shared.extra = out
    }

    /// DA-0026 (nur Messzweig mit PR 114): wie `testHitRate`, aber mit `NewSearchLogic.basicSearch` (Suche der neuen Oberfläche).
    func testHitRateNewSurfaceSearch() throws {
        let cases = try checkSet()
        let list = try foods()
        var top1 = 0
        var top3 = 0
        var groups: [String: (Int, Int)] = [:]
        var misses: [String] = []
        for item in cases {
            let accepted = Set((Self.accepted[item.id] ?? "").split(separator: " ").map(String.init))
            let hits = NewSearchLogic.basicSearch(item.begriff, in: list, language: "de", limit: 3)
            let first = hits.first.map { accepted.contains($0.id) } ?? false
            if first { top1 += 1 }
            if hits.contains(where: { accepted.contains($0.id) }) { top3 += 1 }
            let g = groups[item.gruppe] ?? (0, 0)
            groups[item.gruppe] = (g.0 + 1, g.1 + (first ? 1 : 0))
            if !first && !accepted.isEmpty { misses.append("\(item.id) \(item.begriff) → \(hits.first?.de ?? "nichts")") }
        }
        var out = [String(format: "DA0026 MIT PR114 basicSearch: Platz 1 %d von 250 = %.1f %%, Top 3 %d = %.1f %%", top1,
                          Double(top1) / 2.5, top3, Double(top3) / 2.5)]
        out.append("DA0026 MIT PR114 Gruppen: " + groups.keys.sorted().map { "\($0) \(groups[$0]?.1 ?? 0) von \(groups[$0]?.0 ?? 0)" }.joined(separator: "; "))
        out.append("DA0026 MIT PR114 Fehltreffer mit Lebensmittel in der Liste (\(misses.count)):")
        var index = 0
        while index < misses.count {
            out.append("DA0026   " + misses[index..<min(index + 5, misses.count)].joined(separator: " | "))
            index += 5
        }
        for line in out { print(line) }
        SummaryAtEnd.shared.extra += out
        XCTestObservationCenter.shared.addTestObserver(SummaryAtEnd.shared)
    }

    /// Druckt die Zusammenfassung, wenn alle Tests des Pakets fertig sind (damit sie im gekürzten CI-Log steht).
    private final class SummaryAtEnd: NSObject, XCTestObservation {
        static let shared = SummaryAtEnd()
        var lines: [String] = []
        var extra: [String] = []

        func testBundleDidFinish(_ testBundle: Bundle) {
            for line in lines + extra { print(line) }
        }
    }

    /// Fall → Kennungen in `BasicFoods.json`, die als richtiger erster Treffer zählen (mit Leerzeichen getrennt).
    /// Von Hand aus `erwartet_erster_treffer` abgeleitet; „roh oder gekocht“ lässt beide zu, sonst nur die genannte Form.
    /// Nächstliegend statt genau: Hackfleisch gemischt → Rinder- oder Schweinehack, grüner/schwarzer Tee → Tee,
    /// Spätzle → Eiernudeln (Suchwort „spätzle“), Müsli → Knuspermüsli. Fehlt ein Fall, gibt es ihn nicht in der Liste.
    static let accepted: [String: String] = [
        "s001": "apple",
        "s002": "banana",
        "s003": "potatoraw potatoboiled potatobaked",
        "s004": "riceraw ricecooked",
        "s005": "pastacooked pastadry",
        "s006": "whitebread wwbread ryebread multigrainbread",
        "s007": "milkwhole milk2 milk1 milkskim",
        "s008": "egg eggboiled",
        "s010": "butter buttersalted",
        "s011": "gouda edam emmental gruyere tilsit muenster provolone fontina colby montereyjack parmesan pecorino",
        "s012": "oats",
        "s013": "chickenbreast chickenbreastcooked",
        "s014": "salmon salmoncooked salmonwild",
        "s015": "tuna tunawater tunaoil tunacooked",
        "s016": "tomato",
        "s017": "cucumber",
        "s018": "carrot",
        "s019": "onion",
        "s020": "lentilscooked lentilsdry redlentilsdry",
        "s021": "yogurtwhole yogurtlow",
        "s022": "flour",
        "s023": "spinach spinachcooked",
        "s024": "broccoli broccolicooked broccolifrozen",
        "s025": "avocado",
        "s026": "almonds",
        "s027": "oliveoil",
        "s028": "beefground20 beefground10 beefground5 porkground",
        "s033": "potatosalad",
        "s042": "eggnoodlescooked",
        "s047": "eggscrambled",
        "s049": "mashedpotatoes",
        "s050": "pancakes",
        "s053": "fishsticks",
        "s057": "water",
        "s058": "water",
        "s059": "coffee",
        "s062": "tea",
        "s063": "applejuice",
        "s064": "orangejuice",
        "s066": "cola",
        "s068": "lemonlime cola",
        "s069": "beer",
        "s072": "whitewine",
        "s073": "redwine",
        "s075": "chocmilk",
        "s076": "buttermilk",
        "s077": "kefir",
        "s082": "soymilk",
        "s085": "banana",
        "s086": "potatoraw potatoboiled potatobaked",
        "s087": "pastacooked pastadry wwpastacooked",
        "s088": "yogurtwhole yogurtlow",
        "s089": "broccoli broccolicooked broccolifrozen",
        "s090": "broccoli broccolicooked broccolifrozen",
        "s091": "zucchini zucchinicooked",
        "s092": "chickenbreast chickenbreastcooked chickenthigh chickenthighcooked drumstick roastchicken chickenwing",
        "s093": "mozzarella mozzarellalight",
        "s094": "tuna tunawater tunaoil tunacooked",
        "s095": "ketchup",
        "s096": "mayonnaise",
        "s097": "mushrooms mushroomscooked",
        "s098": "raspberries",
        "s099": "avocado",
        "s100": "chickpeascooked chickpeascanned chickpeasdry",
        "s101": "couscouscooked couscousdry",
        "s104": "coffee",
        "s105": "espresso",
        "s107": "wwbread",
        "s109": "strawberries strawberriesfrozen",
        "s110": "redpepper greenpepper yellowpepper",
        "s111": "milkchocolate darkchocolate70 darkchocolate60",
        "s113": "potatoraw potatoboiled potatobaked",
        "s114": "apple",
        "s115": "tomato",
        "s116": "carrot",
        "s117": "strawberries",
        "s118": "walnuts hazelnuts almonds cashews macadamia brazilnuts pecans pistachios peanuts",
        "s119": "walnuts hazelnuts almonds cashews macadamia brazilnuts pecans pistachios peanuts",
        "s120": "egg eggboiled",
        "s121": "greenbeans greenbeanscooked kidneybeans kidneybeansdry blackbeans whitebeans pintobeans limabeans favabeans mungbeans blackeyedpeas",
        "s122": "onion",
        "s123": "lentilscooked lentilsdry redlentilsdry",
        "s124": "peas peascooked",
        "s125": "chickpeascooked chickpeascanned chickpeasdry",
        "s126": "oats",
        "s127": "pastacooked pastadry",
        "s128": "pear",
        "s129": "plum",
        "s130": "cherries",
        "s131": "grapes",
        "s132": "grapes",
        "s133": "mushrooms",
        "s134": "mushrooms mushroomscooked shiitake portobello oystermushroom",
        "s135": "redpepper greenpepper yellowpepper",
        "s136": "olivesgreen olivesblack",
        "s137": "olivesgreen olivesblack",
        "s138": "almonds",
        "s139": "shrimp shrimpcooked",
        "s140": "frankfurter bratwurst",
        "s141": "gouda edam emmental gruyere tilsit muenster provolone fontina colby montereyjack parmesan pecorino",
        "s142": "gouda edam emmental gruyere tilsit muenster provolone fontina colby montereyjack parmesan pecorino",
        "s143": "roll",
        "s144": "roll",
        "s145": "chickenbreast chickenbreastcooked",
        "s146": "granola",
        "s147": "granola",
        "s148": "kale kalecooked",
        "s149": "kale kalecooked",
        "s150": "sweetpotato sweetpotatobaked sweetpotatoboiled",
        "s151": "whitebread",
        "s152": "cottagecheese cottagecheese1",
        "s154": "carrot",
        "s155": "apple",
        "s156": "pumpkin pumpkincooked",
        "s158": "eggnoodlescooked",
        "s159": "peanuts peanutsroasted",
        "s160": "walnuts",
        "s161": "cabbage",
        "s162": "cheesecake",
        "s166": "springonion",
        "s167": "eggscrambled",
        "s168": "mashedpotatoes",
        "s169": "roll",
        "s170": "roll",
        "s171": "roll",
        "s172": "roll",
        "s174": "cream",
        "s175": "cream",
        "s176": "potatoraw potatoboiled potatobaked",
        "s177": "potatoraw potatoboiled potatobaked",
        "s178": "tomato",
        "s179": "cauliflower cauliflowercooked",
        "s180": "horseradish",
        "s181": "apricot",
        "s182": "plum",
        "s183": "redcurrants",
        "s184": "greenbeans greenbeanscooked",
        "s185": "brusselssprouts brusselssproutscooked",
        "s186": "redcabbage redcabbagecooked",
        "s187": "cabbage cabbagecooked",
        "s188": "beefground20 beefground10 beefground5 porkground",
        "s189": "beefground20 beefground10 beefground5 porkground",
        "s190": "roastchicken",
        "s195": "donut",
        "s196": "carrot",
        "s197": "wwbread",
        "s198": "chickenbreast chickenbreastcooked",
        "s199": "chickenbreast chickenbreastcooked",
        "s200": "beefground20 beefground10 beefground5",
        "s202": "turkeybreast",
        "s203": "tea",
        "s204": "tea",
        "s205": "tea",
        "s207": "creamcheese",
        "s209": "milk2 milk1",
        "s210": "ricecooked",
        "s211": "ricecooked",
        "s212": "eggboiled",
        "s213": "potatoboiled",
        "s214": "salmon salmoncooked salmonwild",
        "s215": "tomatosauce",
        "s216": "tomatosauce",
        "s217": "peanutbutter",
        "s218": "sunflowerseeds",
        "s219": "canolaoil",
        "s220": "milkchocolate",
        "s221": "softpretzel",
        "s222": "kidneybeans kidneybeansdry",
        "s223": "tunawater tunaoil",
        "s224": "gouda",
        "s226": "tofu tofufirm",
        "s227": "honey",
        "s228": "sugar",
        "s230": "corn corncooked",
        "s231": "redpepper greenpepper yellowpepper",
        "s232": "asparagus asparaguscooked",
        "s233": "feta",
        "s234": "herring",
        "s235": "turkeybreast turkeyground",
        "s237": "porktenderloin",
        "s238": "fries",
        "s239": "nutspread",
        "s240": "oats",
        "s241": "milkwhole",
        "s242": "gouda edam emmental gruyere tilsit muenster provolone fontina colby montereyjack parmesan pecorino",
        "s243": "apple",
        "s244": "whitebread wwbread ryebread multigrainbread",
        "s245": "whitebread",
        "s246": "kiwi",
        "s247": "pineapple",
        "s249": "garlic",
        "s250": "ginger",
    ]
}
