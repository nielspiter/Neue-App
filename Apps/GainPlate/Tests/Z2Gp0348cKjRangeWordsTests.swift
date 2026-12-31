import XCTest
@testable import GainPlate

/// GP-0348c (alte Oberfläche, Fassung im App Store): Mit gewählter Einheit kJ erkannte `Units.localize` Spannen nur mit
/// „–“, „/“ oder „-“ zwischen zwei Zahlen. In Sätzen wie „Heute 1.000 von 2.500 kcal eingetragen“ oder
/// „2.500 → 2.800 kcal“ wurde nur die zweite Zahl umgerechnet; die erste blieb ein kcal-Wert mit dem Zeichen „kJ“.
/// Jetzt gelten auch „von|bis|und|of|to|and|→“ als Verbindung, aber nur, wenn direkt dahinter eine Zahl mit „kcal“ steht.
///
/// Vergleich vorher/nachher: `Units.localize(…, rangeWords: false)` rechnet mit dem alten Muster
/// (`Units.patternSource(rangeWords: false)`, hier Zeichen für Zeichen gegen den alten Text geprüft).
/// 1.000 kcal = 4.184 kJ; 1.200 kcal = 5.021 kJ (5.020,8); 2.800 kcal = 11.715 kJ (11.715,2).
final class Z2Gp0348cKjRangeWordsTests: XCTestCase {
    private let de = Locale(identifier: "de_DE")
    private let en = Locale(identifier: "en_US")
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

    /// Alle Schlüssel mit der Wort-Verbindung vor „Zahl kcal“ (DE und EN gleich), ermittelt über alle Texte mit
    /// Beispielwerten. Nur bei ihnen darf sich ein Satz mit kJ ändern.
    private static let rangeWordKeys: Set<String> = [
        "care9.siri.span", "dash.week.ax", "dec5.ahead.d", "dec5.ahead.d.off", "diary.eaten", "diary.missingSpan",
        "diary.ofTarget", "diary.rest.range", "gp291.kcalOf", "gp295.kcal.a11y", "gp300.goal.offsets",
        "gp300.goal.suggestion", "gp301.range.onTheWay", "gp302.before", "gp330.toGo", "gp375.range.band", "gp376.range.limits",
        "gx.goal.kcal.value",
        "gx.history.kcalFrom", "log.counter.a11y", "look.today.goal", "nextcard.remaining.range", "ns.week.dayA11y",
        "p8.help.loseSafety.body", "prot4.zahl.preview.today.n", "s2.plate.a11y", "today.span", "training.footer.off",
    ]

    /// Das Muster vor GP-0348c, Zeilen unverändert aus `Units.swift` (Stand 7891a0adf).
    private static func legacyPatternSource() -> String {
        let num = #"\d[\d.,\u00A0\u202F\u2019']*\d|\d"#
        let source = #"(?<![\p{L}\d])([+\u2212-])?("# + num + #")(?:(\s?[\u2013/-]\s?)("# + num + #"))?[ \u00A0\u202F]?(kcal|kg|cm)(?![\p{L}])"#
        return source
    }

    private static let spec: NSRegularExpression = {
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: #"%(?:(\d+)\$)?[-+0#]*\d*(?:\.\d+)?(?:ll|l|h|q|z|t|j)?([@dDiuUxXfFeEgGs%])"#)
    }()

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil,
                                                localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    /// Vorlage mit typischen Werten füllen, ohne `String(format:)` (kein Absturz bei unerwarteten Platzhaltern):
    /// %@ der Reihe nach (oder nach %n$) 1.200, 2.800, 3.000, 450, 600 im Format der Sprache, ganze Zahlen ab 3,
    /// Kommazahlen 2,5.
    private func fill(_ format: String, german: Bool) -> String {
        let values: [String] = german ? ["1.200", "2.800", "3.000", "450", "600"] : ["1,200", "2,800", "3,000", "450", "600"]
        let ns = format as NSString
        var out = ""
        var cursor = 0
        var next = 0
        for match in Self.spec.matches(in: format, range: NSRange(location: 0, length: ns.length)) {
            out += ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
            cursor = NSMaxRange(match.range)
            let type: String = ns.substring(with: match.range(at: 2))
            if type == "%" { out += "%"; continue }
            let index: Int
            if match.range(at: 1).location != NSNotFound {
                index = max((Int(ns.substring(with: match.range(at: 1))) ?? 1) - 1, 0)
            } else {
                index = next
                next += 1
            }
            switch type {
            case "@": out += values[index % values.count]
            case "f", "F", "e", "E", "g", "G": out += german ? "2,5" : "2.5"
            default: out += String(3 + index)
            }
        }
        out += ns.substring(from: cursor)
        return out
    }

    /// Ganze Zahl im Format der Sprache, wie die App sie zeigt („4.184“ / „4,184“).
    private func n(_ value: Double) -> String { Units.number(value, decimals: 0, signed: false) }

    private func expected(_ key: String, _ args: CVarArg...) -> String {
        String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args)
            .replacingOccurrences(of: "kcal", with: "kJ")
    }

    // MARK: 1. kcal-Nutzer: jeder Text Zeichen für Zeichen wie vorher

    func testLegacyPatternIsTheOldOneCharacterForCharacter() {
        XCTAssertEqual(Units.patternSource(rangeWords: false), Self.legacyPatternSource())
        XCTAssertNotEqual(Units.patternSource(rangeWords: true), Self.legacyPatternSource())
    }

    /// Unveränderlich aus dem Code: Bei kg, cm und kcal gibt `localize` den Text sofort unverändert zurück (erste
    /// Abfrage, vor jedem Muster). Zusätzlich, weil dabei das Muster gar nicht läuft: mit kcal und lb oder in läuft das
    /// Muster, und das neue liefert für jeden Text dasselbe wie das alte (Energie-Treffer werden bei kcal übersprungen).
    func testKcalUsersGetEveryTextUnchanged() throws {
        for (language, locale) in [("de", de), ("en", en)] {
            let strings = try table(language)
            XCTAssertGreaterThan(strings.count, 5000, language)
            for (key, format) in strings {
                for text in [format, fill(format, german: language == "de")] {
                    XCTAssertEqual(Units.localize(text, mass: .kg, length: .cm, energy: .kcal, locale: locale), text,
                                   "\(language): \(key)")
                    let combos: [(Units.Mass, Units.Length)] = [(.lb, .cm), (.kg, .inch), (.lb, .inch)]
                    for (mass, length) in combos {
                        XCTAssertEqual(Units.localize(text, mass: mass, length: length, energy: .kcal, locale: locale),
                                       Units.localize(text, mass: mass, length: length, energy: .kcal, locale: locale,
                                                      rangeWords: false),
                                       "\(language) \(mass) \(length): \(key)")
                    }
                }
            }
        }
    }

    /// Mit kJ ändert sich ein Satz nur bei den Schlüsseln mit Wort-Spanne, und dort nur die erste Zahl (vorher kcal).
    func testKilojouleChangesOnlyTheRangeWordKeys() throws {
        for (language, locale) in [("de", de), ("en", en)] {
            let strings = try table(language)
            var changed: Set<String> = []
            for (key, format) in strings {
                let text = fill(format, german: language == "de")
                let combos: [(Units.Mass, Units.Length)] = [(.kg, .cm), (.lb, .inch)]
                for (mass, length) in combos {
                    let before = Units.localize(text, mass: mass, length: length, energy: .kJ, locale: locale,
                                                rangeWords: false)
                    let after = Units.localize(text, mass: mass, length: length, energy: .kJ, locale: locale)
                    if before != after {
                        changed.insert(key)
                        XCTAssertFalse(after.contains("kcal") && !before.contains("kcal"), "\(language): \(key) \(after)")
                    }
                }
            }
            let difference: [String] = changed.symmetricDifference(Self.rangeWordKeys).sorted()
            XCTAssertEqual(changed, Self.rangeWordKeys, "\(language): " + difference.joined(separator: ", "))
        }
    }

    // MARK: 2. kJ: die vier bestätigten Schlüssel, beide Zahlen genau einmal

    private func assertBothOnce(_ text: String, _ kJ: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertFalse(text.contains("kcal"), text, file: file, line: line)
        XCTAssertTrue(text.contains("kJ"), text, file: file, line: line)
        for value in kJ {
            XCTAssertTrue(text.contains(n(value)), "\(n(value)) fehlt: \(text)", file: file, line: line)
            XCTAssertFalse(text.contains(n(value * Units.kJPerKcal)), "doppelt umgerechnet: \(text)", file: file, line: line)
        }
    }

    /// Vorher rot: „Heute 1.000 von 10.460 kJ eingetragen“ (ApproxText, Vorlesetext der Erfassungsleiste).
    func testCounterA11yConvertsBothNumbers() {
        let line = ApproxDisplay.counterA11y(eaten: 1000, target: 2500, estimate: false)
        XCTAssertEqual(line, expected("log.counter.a11y", n(4184), n(10460)))
        assertBothOnce(line, [4184, 10460])
        // Mit Schätzungen: „ca. 1.000“ wird zu „ca. 4.184“.
        let approx = ApproxDisplay.counterA11y(eaten: 1000, target: 2500, estimate: true)
        XCTAssertEqual(approx, expected("log.counter.a11y", T("one.ca", n(4184)), n(10460)))
        assertBothOnce(approx, [4184, 10460])
    }

    /// „Dein Ziel: 2.740 bis 3.000 kcal.“ (Heute): Die Zahlen kommen schon umgerechnet, der Satz ändert nur das Wort.
    func testTodayGoalNamesBothNumbersInKilojoule() {
        let line = Z2Units.sentence(Z2Intake.boldGoalKey, Z2Units.energyNumber(2740), Z2Units.energyNumber(3000))
        assertBothOnce(line, [11464, 12552])
    }

    /// Vorher rot: „Montag: 1.000 von 10.460 kJ“ (MyWeekView, Vorlesetext je Tag).
    func testWeekAxConvertsBothNumbers() {
        let line = T("dash.week.ax", "Montag", ApproxDisplay.kcalNumber(1000, estimate: false), 2500.0.whole)
        XCTAssertEqual(line, expected("dash.week.ax", "Montag", n(4184), n(10460)))
        assertBothOnce(line, [4184, 10460])
    }

    /// Vorher rot: „2.500 → 11.715 kJ“ (GoalViews, GoalModeViews) und „Tagesziel 2.500 → 11.715 kJ“ (Verlauf).
    func testArrowKeysConvertBothNumbers() {
        for key in ["gx.goal.kcal.value", "gx.history.kcalFrom"] {
            let line = T(key, 2500.0.whole, 2800.0.whole)
            XCTAssertEqual(line, expected(key, n(10460), n(11715)), key)
            assertBothOnce(line, [10460, 11715])
        }
    }

    /// Alte Oberfläche, Wochen-Vorlesezeile ohne Stufe 2 (über `T()`): beide Zahlen einmal.
    func testOldSurfaceWeekDayLineConvertsBothNumbers() {
        let day = NewProgressSummary.DayBar(date: Date(timeIntervalSince1970: 1_800_000_000), eaten: 1000, target: 2500,
                                            hasEntries: true, isToday: false)
        let line = NewProgressSummary.a11yDayLine(day, weekday: "Montag")
        XCTAssertEqual(line, expected("ns.week.dayA11y", "Montag", n(4184), n(10460)))
        assertBothOnce(line, [4184, 10460])
    }

    /// Mit festen Sprachen: Wort, Pfeil und Strich ergeben dieselben Zahlen (gleiche Rundung wie die zweite Zahl).
    func testWordsArrowAndDashGiveTheSameNumbers() {
        let cases: [(String, String, Locale)] = [
            ("Heute 1.000 von 2.500 kcal eingetragen", "Heute 4.184 von 10.460 kJ eingetragen", de),
            ("1.200 bis 2.800 kcal", "5.021 bis 11.715 kJ", de),
            ("zwischen 1.200 und 2.800 kcal", "zwischen 5.021 und 11.715 kJ", de),
            ("2.500 → 2.800 kcal", "10.460 → 11.715 kJ", de),
            ("2.500→2.800 kcal", "10.460→11.715 kJ", de),
            ("1.200–2.800 kcal", "5.021–11.715 kJ", de),
            ("1,000 of 2,500 kcal logged today", "4,184 of 10,460 kJ logged today", en),
            ("about 1,200 to 2,800 kcal", "about 5,021 to 11,715 kJ", en),
            ("between 1,200 and 2,800 kcal", "between 5,021 and 11,715 kJ", en),
            ("Daily target 2,500 → 2,800 kcal", "Daily target 10,460 → 11,715 kJ", en),
        ]
        for (input, output, locale) in cases {
            XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: locale), output, input)
            XCTAssertEqual(Units.localize(input, mass: .lb, length: .inch, energy: .kJ, locale: locale), output, input)
        }
    }

    // MARK: 3. Gegenbeispiele: bleiben, wie sie waren

    func testNumbersWithoutEnergyUnitStay() {
        let cases: [(String, String, Locale)] = [
            ("3 von 5 Tagen", "3 von 5 Tagen", de),
            ("3 von 5 Tagen, 2.000 kcal", "3 von 5 Tagen, 8.368 kJ", de),
            ("2 von 3 Mahlzeiten", "2 von 3 Mahlzeiten", de),
            ("2 von 3 Mahlzeiten, 1.200 kcal", "2 von 3 Mahlzeiten, 5.021 kJ", de),
            ("von 12:00 bis 14:00", "von 12:00 bis 14:00", de),
            ("von 12:00 bis 14:00, 1.200 kcal", "von 12:00 bis 14:00, 5.021 kJ", de),
            ("2025 bis 2026", "2025 bis 2026", de),
            ("2025 bis 2026: 1.200 kcal", "2025 bis 2026: 5.021 kJ", de),
            ("30 g von 120 g Eiweiß", "30 g von 120 g Eiweiß", de),
            ("30 g von 120 g Eiweiß, 1.200 kcal", "30 g von 120 g Eiweiß, 5.021 kJ", de),
            ("80 % von 100 %", "80 % von 100 %", de),
            ("80 % von 100 %, 1.200 kcal", "80 % von 100 %, 5.021 kJ", de),
            ("3 of 5 days, 2,000 kcal", "3 of 5 days, 8,368 kJ", en),
            ("2 of 3 meals and 1,200 kcal", "2 of 3 meals and 5,021 kJ", en),
            ("from 12:00 to 14:00, 1,200 kcal", "from 12:00 to 14:00, 5,021 kJ", en),
            ("2025 to 2026: 1,200 kcal", "2025 to 2026: 5,021 kJ", en),
            ("30 g of 120 g protein, 1,200 kcal", "30 g of 120 g protein, 5,021 kJ", en),
        ]
        for (input, output, locale) in cases {
            XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: locale), output, input)
            XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: locale, rangeWords: false),
                           output, "vorher wie nachher: \(input)")
        }
    }

    /// „70 bis 75 kg“ bleibt Gewicht: mit kJ unberührt, mit lb wie vorher (die neue Regel gilt nur vor „kcal“).
    func testMassRangeWithWordIsNotEnergyAndUnchanged() {
        XCTAssertEqual(Units.localize("70 bis 75 kg", mass: .kg, length: .cm, energy: .kJ, locale: de), "70 bis 75 kg")
        XCTAssertEqual(Units.localize("70 bis 75 kg, 1.200 kcal", mass: .kg, length: .cm, energy: .kJ, locale: de),
                       "70 bis 75 kg, 5.021 kJ")
        for energy in Units.Energy.allCases {
            for text in ["70 bis 75 kg", "170 bis 180 cm", "70 to 75 kg"] {
                XCTAssertEqual(Units.localize(text, mass: .lb, length: .inch, energy: energy, locale: de),
                               Units.localize(text, mass: .lb, length: .inch, energy: energy, locale: de, rangeWords: false),
                               text)
            }
        }
        XCTAssertEqual(Units.localize("70 bis 75 kg", mass: .lb, length: .cm, energy: .kJ, locale: de), "70 bis 165,3 lb")
    }

    /// Beide Zahlen mit eigener Einheit: jede genau einmal, wie vorher.
    func testBothNumbersWithOwnUnitConvertOnceEach() {
        let cases: [(String, String, Locale)] = [
            ("1.200 kcal von 2.800 kcal", "5.021 kJ von 11.715 kJ", de),
            ("1.200 kcal bis 2.800 kcal", "5.021 kJ bis 11.715 kJ", de),
            ("1.200 kcal → 2.800 kcal", "5.021 kJ → 11.715 kJ", de),
            ("1,200 kcal of 2,800 kcal", "5,021 kJ of 11,715 kJ", en),
        ]
        for (input, output, locale) in cases {
            XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: locale), output, input)
            XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: locale, rangeWords: false),
                           output, "vorher wie nachher: \(input)")
        }
    }

    /// Schon umgerechnete Sätze (`Z2Units.sentence`, Stufe 2) rechnen Energie nie um, auch nicht mit Wort-Spanne.
    func testSentencePathStaysWithoutEnergyConversion() {
        let line = Z2Units.sentence("gp291.kcalOf", n(4184), n(10460))
        XCTAssertEqual(line, expected("gp291.kcalOf", n(4184), n(10460)))
        assertBothOnce(line, [4184, 10460])
    }
}
