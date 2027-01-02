import XCTest
@testable import Fangbuch

/// Was ausgeliefert wird: Bayern, NRW, Hessen und Niedersachsen sind am amtlichen Text belegt, Baden-Württemberg nicht. Ohne Beleg
/// kein Grün, kein Prüftag, keine Erinnerung, und kein Text verspricht etwas davon. Rot aus Vorsicht bleibt.
/// Wer einen Eintrag belegt oder einen Beleg zurücknimmt, passt diese Tests bewusst an.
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

    /// Bachforelle in Bayern, ausgelieferte Tabelle, Schonzeit 1. Oktober bis 15. März: Anfang, Ende und Jahreswechsel, beide Ränder
    /// zählen mit. Auch kurz nach Mitternacht und kurz davor gilt der deutsche Kalendertag.
    func testTroutSeasonAcrossNewYearInTheShippedTable() throws {
        let days: [(day: Int, month: Int, year: Int, closed: Bool)] = [
            (30, 9, 2026, false), (1, 10, 2026, true), (31, 12, 2026, true), (1, 1, 2027, true), (15, 3, 2027, true), (16, 3, 2027, false)
        ]
        for one in days {
            for (hour, minute) in [(0, 1), (12, 0), (23, 59)] {
                let parts = DateComponents(year: one.year, month: one.month, day: one.day, hour: hour, minute: minute)
                let date = try XCTUnwrap(RuleCheck.calendar.date(from: parts))
                let outcome = RuleCheck.evaluate(species: .brown_trout, region: .by, date: date, length: .measured(52))
                let name = "\(one.day).\(one.month). \(hour):\(minute)"
                XCTAssertEqual(outcome.verdict == .closedSeason, one.closed, name)
                XCTAssertEqual(VerdictText.hasNoSeason(outcome, date: date), !one.closed, name)
            }
        }
    }

    func testProofsMatchWhatWasCompared() {
        XCTAssertTrue(RulesTables.testTables.isEmpty, "Test-Tabellen dürfen nicht liegen bleiben")
        let expected: [FishingRegion: Int] = [.by: 38, .nw: 19, .he: 21, .ni: 17, .bw: 0]
        for table in shipped {
            XCTAssertEqual(table.proofs.count, expected[table.region], table.source)
            XCTAssertEqual(table.provenCount, expected[table.region], table.source)
            for (species, proof) in table.proofs {
                XCTAssertNotNil(table.rules[species], "Beleg ohne Eintrag: \(species)")
                XCTAssertTrue(hasDate(proof.checked), proof.checked)
                XCTAssertFalse(proof.place.isEmpty)
            }
        }
        XCTAssertEqual(RulesTables.badenWuerttemberg.region.coverage, .unproven)
        XCTAssertFalse(FishingRegion.bw.hasProvenRules)
        XCTAssertEqual(FishingRegion.by.coverage, .full)
    }

    /// Ampel: der Haken nur mit Beleg, sonst das gelbe Zeichen; unter der Antwort stehen Quelle und Prüftag.
    func testLightNeedsAProof() {
        func text(_ species: FishSpecies, _ region: FishingRegion, _ length: LengthInfo) -> VerdictText {
            let outcome = RuleCheck.evaluate(species: species, region: region, date: day(1, 7), length: length, calendar: calendar)
            return VerdictText(outcome: outcome, species: species, region: region, length: length, date: day(1, 7), now: day(1, 7))
        }
        let proven = text(.pike, .by, .measured(70))
        XCTAssertEqual(proven.mark, .passes)
        XCTAssertEqual(proven.source, T("verdict.checked", RulesTables.bavaria.source, "30.12.2026"))
        let open = text(.pike, .bw, .measured(70))
        XCTAssertEqual(open.mark, .unconfirmed)
        XCTAssertNil(open.checked)
        // Geschätzt, örtlich abweichend oder verboten: auch mit Beleg nie der Haken.
        XCTAssertNotEqual(text(.pike, .by, .estimated(low: 60, mid: 64, high: 68)).mark, .passes)
        XCTAssertNotEqual(text(.eel, .by, .measured(70)).mark, .passes)
        XCTAssertEqual(text(.pike, .by, .measured(42)).mark, .stop)
        for species in RulesTables.badenWuerttemberg.rules.keys {
            XCTAssertNotEqual(text(species, .bw, .measured(150)).mark, .passes, "\(species)")
        }
    }

    /// Kein Grün: jede Art, jeder Monat, jede Länge, auch mit bestätigter Art und mit lockerer eigener Regel.
    func testUnprovenShippedTableNeverShowsGreen() {
        let lengths: [LengthInfo] = [.unknown, .estimated(low: 60, mid: 65, high: 70), .measured(55), .measured(80), .measured(150)]
        for table in shipped where table.proofs.isEmpty {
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
    func testUnprovenShippedTableShowsNoCheckDate() {
        for table in shipped where table.proofs.isEmpty {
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
        useUnprovenTables()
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
        useUnprovenTables()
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
                    "verdict.lookalike.area", "species.notAll", "result.free.today", "result.free.day", "result.stop.season.today",
                    "result.stop.season.day", "result.season.until", "result.confuse.area", "result.confuse.area.single"]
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
