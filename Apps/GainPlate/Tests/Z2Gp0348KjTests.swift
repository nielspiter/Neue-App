import XCTest
@testable import GainPlate

/// GP-0348 (Prüfbefund): Mit gewählter Einheit kJ wurde Energie auf der neuen Oberfläche (Stufe 2) zweimal umgerechnet.
/// `Z2Balance.energy` / `Z2Units.energyNumber` liefern schon die kJ-Zahl; die Sätze liefen danach noch durch `T()`,
/// und `Units.localize` machte aus „4.184 kcal“ noch einmal „17.506 kJ“ (bei „bis“ und „von“ nur die zweite Zahl).
/// Regel jetzt: eine Umrechnung je Zahl, in `Z2Units.energyNumber`; Sätze mit solchen Zahlen über `Z2Units.sentence`.
///
/// Gespeichert wird die Wahl unter `Units.energyKey` in `UserDefaults.standard` (so liest `Units.energy` sie); der Test
/// setzt kJ (kg und cm bleiben) und stellt danach den vorigen Stand wieder her.
/// 1.000 kcal = 4.184 kJ; doppelt umgerechnet wären es 17.506 kJ.
final class Z2Gp0348KjTests: XCTestCase {
    private var saved: [String: Any?] = [:]

    override func setUp() {
        super.setUp()
        let defaults = UserDefaults.standard
        for key in Units.allKeys { saved[key] = defaults.object(forKey: key) }
        defaults.set(Units.Energy.kJ.rawValue, forKey: Units.energyKey)
        defaults.set(Units.Mass.kg.rawValue, forKey: Units.massKey)
        defaults.set(Units.Length.cm.rawValue, forKey: Units.lengthKey)
    }

    override func tearDown() {
        let defaults = UserDefaults.standard
        for key in Units.allKeys {
            if let value = saved[key] ?? nil { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
        }
        saved = [:]
        super.tearDown()
    }

    // MARK: Hilfen

    /// Ganze Zahl im Format der Sprache, wie die App sie zeigt („4.184“ / „4,184“).
    private func n(_ value: Double) -> String { Units.number(value, decimals: 0, signed: false) }

    /// Erwarteter Satz: Vorlage mit den einmal umgerechneten Zahlen, „kcal“ als „kJ“.
    private func expected(_ key: String, _ args: CVarArg...) -> String {
        String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args)
            .replacingOccurrences(of: "kcal", with: "kJ")
    }

    private func assertOnce(_ text: String, _ kJ: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertFalse(text.contains("kcal"), text, file: file, line: line)
        XCTAssertTrue(text.contains("kJ"), text, file: file, line: line)
        for value in kJ {
            XCTAssertTrue(text.contains(n(value)), "\(n(value)) fehlt: \(text)", file: file, line: line)
            // Doppelt umgerechnet wäre value × 4,184.
            XCTAssertFalse(text.contains(n(value * Units.kJPerKcal)), "doppelt umgerechnet: \(text)", file: file, line: line)
        }
    }

    private func values(goal: Double, eaten: Double, burned: Double? = nil, estimates: Bool = false) -> Z2Balance.Values {
        Z2Balance.Values(goal: goal, eaten: eaten, protein: 0, carbs: 0, fat: 0, proteinGoal: nil, carbsGoal: nil,
                         fatGoal: nil, burned: burned, steps: nil, activities: [], isBudget: false, hasEstimates: estimates)
    }

    // MARK: Grundlage

    /// Vorher wie nachher grün: die eine Umrechnung selbst (1.000 kcal → 4.184 kJ, ganze Zahl, Rundung kaufmännisch).
    func testStoredUnitIsKilojoulesAndNumberConvertsOnce() {
        XCTAssertEqual(Units.energy, .kJ)
        XCTAssertEqual(Z2Balance.energy(1000), n(4184))
        XCTAssertEqual(Z2Units.energyNumber(1000), n(4184))
        XCTAssertEqual(Z2Balance.energy(300), n(1255), "1.255,2 kJ wird zu 1.255")
        XCTAssertEqual(Z2Balance.energy(0), "0")
    }

    /// Vorher wie nachher grün (zeigt die Falle, gegen die die Regel schützt): `T()` rechnet jede „… kcal“ um, auch eine
    /// Zahl, die schon in kJ steht.
    func testTStillConvertsEveryKcalNumber() {
        XCTAssertEqual(T("gp300.range.eaten", n(1000)), expected("gp300.range.eaten", n(4184)))
        XCTAssertNotEqual(Z2Units.relabel(T("gp300.range.eaten", Z2Balance.energy(1000))),
                          Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(1000)))
    }

    // MARK: Reine Funktionen (vorher rot: Zahl doppelt umgerechnet)

    /// Vorher rot: „Noch 17.506 kJ bis zum Tagesziel“.
    func testDeltaTextUnderAndOver() {
        let under = values(goal: 3000, eaten: 2000)
        XCTAssertEqual(Z2Balance.deltaText(under), expected("gp291.delta.under", n(4184)))
        assertOnce(Z2Balance.deltaText(under), [4184])
        let over = values(goal: 1000, eaten: 2000)
        XCTAssertEqual(Z2Balance.deltaText(over), expected("gp291.delta.over", n(4184)))
        let underCa = values(goal: 3000, eaten: 2000, estimates: true)
        XCTAssertEqual(Z2Balance.deltaText(underCa), expected("gp291.delta.under.ca", n(4184)))
        let overCa = values(goal: 1000, eaten: 2000, estimates: true)
        XCTAssertEqual(Z2Balance.deltaText(overCa), expected("gp291.delta.over.ca", n(4184)))
        XCTAssertEqual(Z2Balance.deltaText(values(goal: 1000, eaten: 1000)), T("gp291.delta.in"))
    }

    /// Vorher rot: Soll, gegessen und verbraucht im Vorlesetext doppelt umgerechnet.
    func testAccessibilityTextConvertsOnce() {
        let text = Z2Balance.accessibilityText(values(goal: 1000, eaten: 500, burned: 250))
        XCTAssertTrue(text.contains(expected("gp291.ax.goal", n(4184))), text)
        XCTAssertTrue(text.contains(expected("gp291.ax.eaten", n(2092))), text)
        XCTAssertTrue(text.contains(expected("gp291.ax.burned", n(1046))), text)
        assertOnce(text, [4184, 2092, 1046])
        let approx = Z2Balance.accessibilityText(values(goal: 1000, eaten: 500, estimates: true))
        XCTAssertTrue(approx.contains(expected("gp291.ax.eaten", T("gp291.approx", n(2092)))), approx)
    }

    /// Vorher rot: „Etwa 17.506 kJ am Tag über deinem Verbrauch“.
    func testProgressBalanceTextConvertsOnce() {
        let surplus = Z2ProgressBoard.Balance(intake: 3000, expenditure: 2000)
        XCTAssertEqual(Z2ProgressBoard.balanceText(surplus), expected("gp295.balance.surplus", n(4184)))
        let deficit = Z2ProgressBoard.Balance(intake: 2000, expenditure: 3000)
        XCTAssertEqual(Z2ProgressBoard.balanceText(deficit), expected("gp295.balance.deficit", n(4184)))
    }

    /// Vorher rot: „Montag, 4.184 von 43.765 kJ“ (nur die Zahl vor „kcal“ wurde ein zweites Mal umgerechnet).
    func testWeekDayLineConvertsBothNumbersOnce() {
        let day = NewProgressSummary.DayBar(date: Date(timeIntervalSince1970: 1_800_000_000), eaten: 1000, target: 2500,
                                            hasEntries: true, isToday: false)
        let line = NewProgressSummary.a11yDayLine(day, weekday: "Montag", energy: .kJ)
        XCTAssertEqual(line, expected("ns.week.dayA11y", "Montag", n(4184), n(10460)))
        assertOnce(line, [4184, 10460])
    }

    /// Vorher rot („Ø 17.506 kJ“). Ohne Stufe 2 (on: false) rechnet `T()` die kcal-Zahl genau einmal um, vorher wie nachher.
    func testWeekAverageConvertsOnce() {
        XCTAssertEqual(Z2Units.weekAverageText(1000, on: true), expected("ns.week.average", n(4184)))
        XCTAssertEqual(Z2Units.weekAverageText(1000, on: false), expected("ns.week.average", n(4184)))
    }

    // MARK: Sätze der Ansichten, genau wie dort gebaut (vorher rot: dort stand `Z2Units.relabel(T(…))`)

    /// Heute (Bilanz-Karte), Mahlzeiten-Reiter, Tagesblatt, Fortschritt, Profil, Neu berechnen: je ein Satz mit einer Zahl.
    func testSingleNumberSentencesConvertOnce() {
        let e = Z2Balance.energy(1000)
        for key in ["gp300.meals.room", "gp328.eaten", "gp328.goal", "gp291.ofGoal", "gp300.range.eaten",
                    "gp300.range.need", "gp300.range.below", "gp300.range.above", "gp300.range.surplus",
                    "gp300.range.deficit", "gp321.capsule", "gp313.handle.value", "gp295.kcalPerDay",
                    "gp300.progress.below", "gp300.progress.inside", "gp300.progress.above"] {
            let text = Z2Units.sentence(key, e)
            XCTAssertEqual(text, expected(key, n(4184)), key)
            assertOnce(text, [4184])
        }
        XCTAssertEqual(Z2Units.sentence("gp300.meals.logged", "Müsli", e), expected("gp300.meals.logged", "Müsli", n(4184)))
        XCTAssertEqual(Z2Units.sentence("gp291.activityKcal", 30, Z2Balance.energy(300)),
                       expected("gp291.activityKcal", 30, n(1255)))
        XCTAssertEqual(Z2Units.sentence("gp300.progress.day.a11y", "Montag", e, "im Sollbereich"),
                       expected("gp300.progress.day.a11y", "Montag", n(4184), "im Sollbereich"))
        XCTAssertEqual(Z2Units.sentence("gp300.progress.cell.a11y", e, "im Sollbereich"),
                       expected("gp300.progress.cell.a11y", n(4184), "im Sollbereich"))
        XCTAssertEqual(Z2Units.sentence("gp295.kcal.average", e, 3, 5), expected("gp295.kcal.average", n(4184), 3, 5))
        // „ca.“ an der Zahl (Bilanz-Karte, Bereichs-Karte).
        XCTAssertEqual(Z2Units.sentence("gp328.eaten", T("gp291.approx", e)),
                       expected("gp328.eaten", T("gp291.approx", n(4184))))
        // Wort „kcal“ ohne Zahl.
        XCTAssertEqual(Z2Units.sentence("gp291.unit"), "kJ")
    }

    /// Spannen: beide Zahlen genau einmal, mit Strich, „bis“/„to“ und „von“/„of“ (vorher bei „bis“ und „von“ die erste
    /// Zahl einfach, die zweite doppelt; beim Strich beide doppelt).
    func testRangeSentencesConvertBothNumbersOnce() {
        let low = Z2Balance.energy(1000)
        let high = Z2Balance.energy(1500)
        for key in ["gp300.range.band", "gp300.numbers.range", "gp330.toGo", "gp301.range.onTheWay", "gp291.kcalOf",
                    "gp300.goal.suggestion"] {
            let text = Z2Units.sentence(key, low, high)
            XCTAssertEqual(text, expected(key, n(4184), n(6276)), key)
            assertOnce(text, [4184, 6276])
        }
        // Grenzen mit Vorzeichen (Z2GoalRangeView.signed).
        let offsets = Z2Units.sentence("gp300.goal.offsets", "\u{2212}" + Z2Balance.energy(500), "+" + Z2Balance.energy(250))
        XCTAssertEqual(offsets, expected("gp300.goal.offsets", "\u{2212}" + n(2092), "+" + n(1046)))
        assertOnce(offsets, [2092, 1046])
        // Vorlesezeile der Woche (Fortschritt): „%1$@: %2$@ von %3$@ kcal“.
        let a11y = Z2Units.sentence("gp295.kcal.a11y", "Montag", low, high)
        XCTAssertEqual(a11y, expected("gp295.kcal.a11y", "Montag", n(4184), n(6276)))
        // Neu berechnen: drei Zahlen.
        let before = Z2Units.sentence("gp302.before", Z2Balance.energy(2500), low, high)
        XCTAssertEqual(before, expected("gp302.before", n(10460), n(4184), n(6276)))
        assertOnce(before, [10460, 4184, 6276])
    }

    /// „So wird gerechnet“: kg und cm bleiben wie gewählt (hier metrisch), die zwei Energie-Zahlen einmal umgerechnet.
    func testHowTextConvertsEnergyOnceAndKeepsBody() {
        let kg = Units.massText(72.5)
        let cm = Units.lengthText(175)
        let text = Z2Units.sentence("gp302.how.text", kg, cm, 30, "+ 5", Z2Balance.energy(1000), "1,50",
                                    Z2Balance.energy(1500))
        XCTAssertEqual(text, expected("gp302.how.text", kg, cm, 30, "+ 5", n(4184), "1,50", n(6276)))
        XCTAssertTrue(text.contains(kg) && text.contains(cm), text)
        assertOnce(text, [4184, 6276])
    }

    // MARK: Wächter im Code (vorher rot: 62 Stellen)

    private static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    private static let files = [
        "Sources/Z2Balance.swift", "Sources/Z2Units.swift", "Sources/NewProgressSummary.swift", "Sources/Z2ProgressBoard.swift",
        "Sources/Views/Z2BalanceCard.swift", "Sources/Views/Z2GoalRangeView.swift", "Sources/Views/Z2ProfilePlanCard.swift",
        "Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2ProgressCards.swift", "Sources/Views/Z2ProgressRangeCards.swift",
        "Sources/Views/NewProgressView.swift", "Sources/Views/Z2RecalculateView.swift", "Sources/Views/Z2MealsTabView.swift",
        "Sources/Views/NewDaySheet.swift", "Sources/Views/NewTodayView.swift", "Sources/Views/Z2MeasureStripsCard.swift",
    ]
    /// Hilfen, die schon umgerechnete Energie liefern (`number`, `signed`, `signedEnergy` rufen `Z2Balance.energy`).
    private static let convertedMarkers = ["energy(", "energyNumber(", "signed(", "signedEnergy(", "number("]

    /// Jeder Aufruf `T(…)` im Text (auch über mehrere Zeilen), Zeichenketten übersprungen.
    private static func tCalls(in source: String) -> [String] {
        let chars: [Character] = Array(source)
        var calls: [String] = []
        var i = 0
        while i + 1 < chars.count {
            guard chars[i] == "T", chars[i + 1] == "(" else { i += 1; continue }
            if i > 0 {
                let prev: Character = chars[i - 1]
                if prev.isLetter || prev.isNumber || prev == "_" || prev == "." { i += 2; continue }
            }
            var j = i + 1
            var depth = 0
            var inString = false
            while j < chars.count {
                let c: Character = chars[j]
                if inString {
                    if c == "\\" { j += 2; continue }
                    if c == "\"" { inString = false }
                } else if c == "\"" {
                    inString = true
                } else if c == "(" {
                    depth += 1
                } else if c == ")" {
                    depth -= 1
                    if depth == 0 { break }
                }
                j += 1
            }
            calls.append(String(chars[i...min(j, chars.count - 1)]))
            i += 2
        }
        return calls
    }

    /// Kein Satz mit „kcal“ im Text bekommt über `T()` eine schon umgerechnete Zahl, und `relabel(T(` gibt es nicht mehr.
    func testNoConvertedNumberGoesThroughT() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil,
                                                localization: "de"))
        let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
        var problems: [String] = []
        for file in Self.files {
            let source = try String(contentsOf: Self.root.appendingPathComponent(file), encoding: .utf8)
            if source.contains("Z2Units.relabel(T(") { problems.append("\(file): Z2Units.relabel(T(") }
            for call in Self.tCalls(in: source) where call.hasPrefix("T(\"") {
                let rest = call.dropFirst(3)
                guard let quote = rest.firstIndex(of: "\"") else { continue }
                let key = String(rest[..<quote])
                guard (table[key] ?? "").contains("kcal") else { continue }
                let args = String(rest[rest.index(after: quote)...])
                if Self.convertedMarkers.contains(where: { args.contains($0) }) { problems.append("\(file): \(call)") }
            }
        }
        XCTAssertEqual(problems, [], problems.joined(separator: "\n"))
    }

    /// Sätze über `Z2Units.sentence` dürfen keine feste Zahl mit kcal, kg oder cm enthalten (die bliebe unumgerechnet).
    func testSentenceKeysHaveNoFixedNumbers() throws {
        var keys: Set<String> = ["gp291.delta.under", "gp291.delta.under.ca", "gp291.delta.over", "gp291.delta.over.ca"]
        let pattern = try NSRegularExpression(pattern: #"sentence\("([^"]+)""#)
        for file in Self.files {
            let source = try String(contentsOf: Self.root.appendingPathComponent(file), encoding: .utf8)
            let ns = source as NSString
            for match in pattern.matches(in: source, range: NSRange(location: 0, length: ns.length)) {
                keys.insert(ns.substring(with: match.range(at: 1)))
            }
        }
        XCTAssertGreaterThan(keys.count, 30)
        let fixed = try NSRegularExpression(pattern: #"\d[  ]?(kcal|kg|cm)\b"#)
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil,
                                                    localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in keys {
                let text = try XCTUnwrap(table[key], "\(language) fehlt: \(key)")
                let range = NSRange(location: 0, length: (text as NSString).length)
                XCTAssertNil(fixed.firstMatch(in: text, range: range), "\(language) \(key): \(text)")
            }
        }
    }
}
