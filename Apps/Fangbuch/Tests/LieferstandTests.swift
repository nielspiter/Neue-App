import XCTest
@testable import Fangbuch

/// Was ausgeliefert wird, solange niemand die Tabellen mit dem vollen amtlichen Text verglichen hat: kein Grün, kein Prüftag, kein
/// Siegel, keine Erinnerung, und kein Text, der etwas davon verspricht. Rot aus Vorsicht bleibt.
/// Wer einen Eintrag nach dem Vergleich mit dem Volltext belegt, passt diese Tests bewusst an.
final class LieferstandTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private let shipped: [RegionTable] = [RulesTables.bavaria, RulesTables.badenWuerttemberg, RulesTables.hesse,
                                          RulesTables.lowerSaxony, RulesTables.northRhineWestphalia]

    private func day(_ d: Int, _ m: Int, _ y: Int = 2027) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func hasDate(_ text: String) -> Bool {
        text.range(of: "[0-9]{2}\\.[0-9]{2}\\.[0-9]{4}", options: .regularExpression) != nil
    }

    func testNoShippedEntryCountsAsProven() {
        XCTAssertTrue(RulesTables.testTables.isEmpty, "Test-Tabellen dürfen nicht liegen bleiben")
        for table in shipped {
            XCTAssertTrue(table.proofs.isEmpty, "\(table.source): Beleg nur nach Vergleich mit dem amtlichen Volltext")
            XCTAssertFalse(table.hasProofs)
            XCTAssertEqual(table.region.coverage, .unproven)
            XCTAssertFalse(table.region.hasProvenRules)
            XCTAssertNotEqual(table.region.symbol, "checkmark.seal.fill")
        }
    }

    /// Kein Grün: jede Art, jeder Monat, jede Länge, auch mit bestätigter Art und mit lockerer eigener Regel.
    func testShippedTablesNeverShowGreen() {
        let lengths: [LengthInfo] = [.unknown, .estimated(low: 60, mid: 65, high: 70), .measured(55), .measured(80), .measured(150)]
        for table in shipped {
            for species in table.rules.keys {
                for month in 1...12 {
                    for length in lengths {
                        let result = RuleCheck.evaluate(species: species, confidence: "confirmed", alternatives: [], region: table.region,
                                                        date: day(10, month), length: length, club: ClubRule(minSizeCm: 5),
                                                        calendar: calendar)
                        XCTAssertFalse(result.verdict.isGreen, "\(table.region) \(species) \(month)")
                    }
                }
            }
        }
    }

    /// Kein Prüftag: weder unter dem Band noch im Kalender noch unter „Ich“. Der Hinweis steht einmal, mit der amtlichen Stelle.
    func testShippedTablesShowNoCheckDate() {
        for table in shipped {
            let all = Array(table.rules.keys)
            XCTAssertEqual(table.coverageText, T("rules.table.unproven", table.source))
            XCTAssertFalse(hasDate(table.coverageText), table.coverageText)
            XCTAssertTrue(table.coverageText.contains(table.source))
            let footer = SeasonToday.footer(all, table: table)
            XCTAssertFalse(hasDate(footer), footer)
            XCTAssertEqual(footer.components(separatedBy: table.source).count, 2, "einmal, nicht je Art")
            XCTAssertFalse(SeasonToday.proofLines(all, table: table).contains { hasDate($0) })
            // Auch die Zeile auf „Heute“ sagt nie, dass keine Schonzeit gilt.
            let line = SeasonToday.line(targets: [.pike], region: table.region, now: day(1, 7))
            XCTAssertTrue(line.contains(FishSpecies.pike.title), line)
        }
    }

    /// Vorsicht bleibt: untermaßig, Schonzeit und ganzjährig geschont stehen auch ohne Beleg als „zurücksetzen“ da.
    func testCautionStaysWithoutProof() {
        func result(_ species: FishSpecies, _ date: Date, _ length: LengthInfo) -> RuleOutcome {
            RuleCheck.evaluate(species: species, region: .by, date: date, length: length, calendar: calendar)
        }
        let cases: [(RuleOutcome, Verdict)] = [(result(.pike, day(1, 7), .measured(42)), Verdict.undersized),
                                               (result(.pike, day(1, 3), .measured(70)), Verdict.closedSeason),
                                               (result(.sturgeon, day(1, 7), .unknown), Verdict.protected)]
        for (outcome, verdict) in cases {
            XCTAssertEqual(outcome.verdict, verdict)
            XCTAssertTrue(outcome.verdict.suggestsRelease)
            XCTAssertTrue(outcome.unproven)
        }
        // Passt alles zur Tabelle, bleibt der Tabellenwert zu sehen, aber ohne Urteil.
        let fine = result(.pike, day(1, 7), .measured(70))
        XCTAssertEqual(fine.verdict, .notVerified)
        XCTAssertEqual(fine.rule?.minSizeCm, 50)
        // Reicht die geschätzte Spanne ans Schonmaß, führt der Hauptknopf zum Nachmessen, danach nicht mehr; ohne Schonmaß nie.
        // Liegt sie ganz darüber, drängt nichts mehr, der Vorbehalt der Schätzung steht im Urteil.
        let close = LengthInfo.estimated(low: 48, mid: 51, high: 54)
        XCTAssertTrue(CatchResultView.asksForMeasure(result(.pike, day(1, 7), close), length: close))
        XCTAssertTrue(CatchResultView.asksForMeasure(result(.pike, day(1, 7), .unknown), length: .unknown))
        let guess = LengthInfo.estimated(low: 60, mid: 64, high: 68)
        XCTAssertFalse(CatchResultView.asksForMeasure(result(.pike, day(1, 7), guess), length: guess))
        XCTAssertFalse(CatchResultView.asksForMeasure(fine, length: .measured(70)))
        XCTAssertFalse(CatchResultView.asksForMeasure(result(.perch, day(1, 7), guess), length: guess))
    }

    /// Keine Erinnerung, für keine Art; Termine aus einer älteren Fassung der App werden zurückgenommen.
    func testNoRemindersAndOldOnesAreCancelled() async {
        for table in shipped {
            XCTAssertTrue(RuleCheck.upcomingSeasonEvents(targets: Array(table.rules.keys), region: table.region, after: day(1, 1),
                                                         calendar: calendar).isEmpty)
        }
        let suite = "LieferstandTests.reminders"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(true, forKey: SeasonReminders.enabledKey)
        defaults.set(["season.pike.0.start"], forKey: SeasonReminders.idsKey)
        final class Box: @unchecked Sendable { var cancelled: [String] = [] }
        let box = Box()
        let port = SeasonReminders.Port(permission: { XCTFail("nicht um Erlaubnis bitten"); return true },
                                        schedule: { _, _, _, _ in XCTFail("nichts planen") },
                                        cancel: { box.cancelled += $0 })
        let state = await SeasonReminders.reschedule(profile: AnglerProfile(region: .by, targets: [.pike]), now: day(1, 1), port: port,
                                                     defaults: defaults)
        XCTAssertEqual(state, .nothing)
        XCTAssertEqual(box.cancelled, ["season.pike.0.start"])
        XCTAssertFalse(defaults.bool(forKey: SeasonReminders.enabledKey))
    }

    /// Fragebogen, Plan und Bezahlseite versprechen in keiner Sprache Grün oder Erinnerungen.
    func testTextsPromiseNothingTheAppDoesNotDo() {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        let forbidden: [String: [String]] = [
            "de": ["grün", "ampel", "erinner"], "en": ["green", "remind"], "fr": [" vert", "rappel"], "es": ["verde", "recordar", "recordatorio"],
            "it": ["verde", "ricordar", "promemoria"], "pt": ["verde", "lembrete", "avisar-te"], "nl": ["groen", "herinner"],
            "pl": ["zielon", "przypom"]
        ]
        let keys = ["q.state.sub", "q.targets.sub", "q.welcome.sub", "q.welcome.privacy",
                    "plan.subtitle", "plan.subtitle.other", "plan.how.1", "plan.how.2", "plan.how.3", "paywall.headline", "paywall.sub",
                    "pay.trial.short", "pay.charge.trial.year", "pay.perMonth",
                    "profile.section.targets", "rules.unproven", "rules.table.unproven", "verdict.above",
                    "verdict.noGuarantee", "verdict.noSize", "verdict.confirmSpecies.d", "verdict.noSize.short", "verdict.noRules",
                    "verdict.above.club", "verdict.above.guess", "verdict.guess.note", "verdict.season.today", "verdict.season.day", "verdict.season.today.none",
                    "verdict.season.day.none", "verdict.season.line.today", "verdict.season.line.day", "verdict.unproven", "paywall.free",
                    "verdict.today.none", "verdict.day.none", "verdict.confirmSpecies.short", "verdict.lookalike.closed",
                    "verdict.lookalike.area", "species.notAll"]
        for (language, words) in forbidden {
            defaults.set(language, forKey: FangLanguage.key)
            for key in keys {
                // Nur der Rohtext zählt; die Platzhalter bekommen harmlose Werte.
                let text = key == "paywall.sub" ? T(key, 1, 1) : (key == "pay.trial.short" ? T(key, 7) : T(key, "x"))
                XCTAssertNotEqual(text, key, "\(language): Text fehlt")
                for word in words { XCTAssertFalse(text.lowercased().contains(word), "\(language) \(key): \(text)") }
            }
        }
    }
}
