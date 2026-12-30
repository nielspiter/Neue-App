import XCTest
@testable import Aspekta

/// Tagessatz, Transite mit Dauer und der Muster-Bericht.
final class TagesTextTests: XCTestCase {
    private func natal(_ i: Int) -> [Planet: EclipticPosition] {
        Ephemeris.positions(at: Date(timeIntervalSince1970: 300_000_000 + Double(i) * 3_100_000))
    }

    private var vienna: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }

    // MARK: Tagessatz (N2)

    /// 12 Personen, je 60 Tage in Wien.
    private func forEachDay(_ run: (_ natal: [Planet: EclipticPosition], _ noon: Date, _ reading: DailyReading) -> Void) {
        for person in 0..<12 {
            let n = natal(person * 5)
            for day in 0..<60 {
                let noon = vienna.date(from: DateComponents(year: 2027, month: 1, day: 1 + person * 20 + day, hour: 12))!
                run(n, noon, DailyReading(natal: n, date: noon, calendar: vienna))
            }
        }
    }

    /// „Weil heute …“ nennt den Stand, aus dem der Satz kommt, und dieser Stand gilt an diesem Tag wirklich.
    func testSentenceComesFromATransitThatIsRealOnThatDay() {
        var moonDays = 0, days = 0
        forEachDay { n, noon, reading in
            days += 1
            guard let lead = reading.lead else { return XCTAssertTrue(reading.headlineKey.hasPrefix("day.quiet.")) }
            XCTAssertEqual(reading.headlineKey, DailyReading.key(lead))
            XCTAssertTrue(reading.headlineKey.hasPrefix("day.\(lead.natal.rawValue).\(lead.kind)"))
            XCTAssertEqual(reading.hits.first, lead)
            let moment = lead.exactAt ?? noon
            let sky = Ephemeris.position(of: lead.transiting, jdUT: Ephemeris.julianDay(moment)).longitude
            let off = abs(Aspects.separation(sky, n[lead.natal]!.longitude) - lead.kind.rawValue)
            if lead.transiting == .moon {
                moonDays += 1
                XCTAssertTrue(self.vienna.isDate(moment, inSameDayAs: noon))
                XCTAssertLessThan(off, 0.01, "genau zum genannten Zeitpunkt")
            } else {
                XCTAssertLessThanOrEqual(off, lead.kind.orb * 0.5)
            }
        }
        XCTAssertGreaterThan(Double(moonDays) / Double(days), 0.9)
    }

    /// SOLL X3: Im Alltag wiederholt sich der Satz kaum (vorher 12 Sätze, etwa 7 verschiedene in 30 Tagen).
    func testSentencesHardlyRepeatWithinAMonth() {
        var repeats = 0, days = 0
        for person in 0..<20 {
            let n = natal(person * 3)
            let keys = (0..<30).map { DailyReading(natal: n, date: Date(timeIntervalSince1970: 1_800_000_000 + Double($0) * 86_400), calendar: vienna).headlineKey }
            repeats += 30 - Set(keys).count
            days += 30
            XCTAssertGreaterThanOrEqual(Set(keys).count, 20, "Person \(person)")
        }
        XCTAssertLessThan(Double(repeats) / Double(days), 0.10)
    }

    /// 60 Tage am Stück: jeden Tag eine Chance, und derselbe Satz frühestens nach 14 Tagen.
    func testEveryDayHasAChanceAndNoSentenceReturnsWithinTwoWeeks() {
        for person in 0..<12 {
            let n = natal(person * 7)
            var keys: [String] = []
            for day in 0..<60 {
                let noon = vienna.date(from: DateComponents(year: 2027, month: 2, day: 1 + day, hour: 12))!
                let reading = DailyReading(natal: n, date: noon, calendar: vienna)
                XCTAssertFalse(reading.dos.isEmpty)
                XCTAssertFalse(keys.suffix(DailyReading.pause - 1).contains(reading.headlineKey), "Person \(person), Tag \(day)")
                keys.append(reading.headlineKey)
            }
        }
    }

    /// Jede Zeile der Stellungen ist ein ganzer Satz ohne Grad; der Grad steht erst im Kleingedruckten.
    func testChartLinesAreSentencesWithoutDegrees() {
        let birth = BirthData(name: "", instant: Date(timeIntervalSince1970: 700_000_000), timeKnown: true, latitude: 48.2,
                              longitude: 16.4, placeName: "Wien", timeZoneID: "Europe/Vienna")
        let chart = NatalChart(birth: birth)
        var lines = DailyReading.bodies.map { TransitText.meaning(chart, $0) }
        lines += [ChartText.ascendant(95), ChartText.midheaven(200)]
        for line in lines {
            XCTAssertFalse(line.contains("°"), line)
            XCTAssertTrue(line.hasSuffix("."), line)
        }
        XCTAssertTrue(ChartText.point("MC", 200).contains("°"))
    }

    /// Nie beim selben Thema zu- und abraten, nie gegen den Satz des Tages.
    func testTipsNeverContradictEachOtherOrTheSentence() {
        forEachDay { _, _, reading in
            XCTAssertEqual(Set(reading.dos.map(\.key)).count, 3)
            XCTAssertEqual(Set(reading.donts.map(\.key)).count, 3)
            let good = Set(reading.dos.compactMap { $0.hit?.natal }), bad = Set(reading.donts.compactMap { $0.hit?.natal })
            XCTAssertTrue(good.isDisjoint(with: bad))
            if let lead = reading.lead { XCTAssertFalse((lead.kind.isTense ? good : bad).contains(lead.natal)) }
            let blocked = DailyReading.clashes[reading.headlineKey] ?? []
            XCTAssertTrue(blocked.isDisjoint(with: Set((reading.dos + reading.donts).map(\.key))))
        }
    }

    /// Jeder mögliche Satz ist da und einmalig, in allen acht Sprachen.
    func testEverySentenceExistsInEveryLanguage() throws {
        var keys = (1...DailyReading.quietCount).map { "day.quiet.\($0)" }
        for body in DailyReading.bodies {
            for kind in AspectKind.allCases {
                for second in kind.isDouble ? [false, true] : [false] {
                    keys.append(DailyReading.key(TransitHit(transiting: .moon, natal: body, kind: kind, exactness: 0, weight: 1, isSecond: second)))
                }
            }
        }
        XCTAssertEqual(Set(keys).count, 83)
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj").flatMap(Bundle.init(path:)))
            let texts = keys.map { bundle.localizedString(forKey: $0, value: "fehlt", table: nil) }
            XCTAssertFalse(texts.contains("fehlt"), language)
            XCTAssertEqual(Set(texts).count, keys.count, language)
        }
    }

    /// Der Mond wird jeden Winkel genau an einem Tag genau: keiner fehlt, keiner zählt doppelt.
    func testMoonTransitsAreCompleteOverOneOrbit() {
        let n = natal(2).filter { $0.key != .node }
        let start = vienna.date(from: DateComponents(year: 2027, month: 3, day: 10))!
        var seen: [Date] = []
        for day in 0..<120 {
            let from = vienna.date(byAdding: .day, value: day, to: start)!, to = vienna.date(byAdding: .day, value: day + 1, to: start)!
            seen += Transits.moonHits(natal: n, from: from, to: to).filter { $0.natal == .sun && $0.kind == .square && !$0.isSecond }.compactMap(\.exactAt)
        }
        XCTAssertTrue((4...5).contains(seen.count))
        for (a, b) in zip(seen, seen.dropFirst()) { XCTAssertEqual(b.timeIntervalSince(a) / 86_400, 27.3, accuracy: 1) }
    }

    /// Aufgabe P6: ein Satz für den ganzen Tag, auch an den Tagen der Zeitumstellung.
    func testReadingStaysTheSameFromMidnightToMidnight() {
        for i in 0..<120 {
            let noon = vienna.date(from: DateComponents(year: 2027, month: 1, day: 1 + i, hour: 12))!
            let early = vienna.date(bySettingHour: 0, minute: 5, second: 0, of: noon)!
            let late = vienna.date(bySettingHour: 23, minute: 55, second: 0, of: noon)!
            let n = natal(i % 7)
            XCTAssertEqual(DailyReading(natal: n, date: early, calendar: vienna), DailyReading(natal: n, date: late, calendar: vienna))
        }
    }

    /// Ausblick: Der Text für morgen (und jeden weiteren Tag) ist derselbe, den die App an diesem Tag zeigt, auch über die Zeitumstellung.
    func testOutlookShowsExactlyWhatTheAppShowsOnThatDay() {
        for i in stride(from: 0, to: 120, by: 5) {
            let n = natal(i % 7)
            let evening = vienna.date(from: DateComponents(year: 2027, month: 1, day: 1 + i, hour: 23, minute: 40))!
            let outlook = Outlook.readings(natal: n, from: evening, calendar: vienna)
            XCTAssertEqual(outlook.count, 7)
            for (index, reading) in outlook.enumerated() {
                let morning = vienna.date(from: DateComponents(year: 2027, month: 1, day: 2 + i + index, hour: 7))!
                XCTAssertEqual(reading, DailyReading(natal: n, date: morning, calendar: vienna))
            }
        }
    }

    func testTransitWindowContainsNowAndEndsOutsideOrb() {
        let n = natal(4), date = Date(timeIntervalSince1970: 1_798_000_000)
        let hits = Transits.today(natal: n, at: date, limit: 6)
        XCTAssertFalse(hits.isEmpty)
        func offBy(_ hit: TransitHit, _ d: Date) -> Double {
            let p = Ephemeris.position(of: hit.transiting, jdUT: Ephemeris.julianDay(d)).longitude
            return abs(Aspects.separation(p, n[hit.natal]!.longitude) - hit.kind.rawValue)
        }
        for hit in hits {
            let window = Transits.window(hit, natal: n, at: date)!
            XCTAssertTrue(window.contains(date))
            for edge in [window.start, window.end] { XCTAssertEqual(offBy(hit, edge), hit.kind.orb * 0.5, accuracy: 0.1, hit.key) }
        }
    }

    // MARK: Muster-Bericht (Aufgabe P1)

    /// Echte, vollständige Transit-Tage, dazu eine Stimmung nach Vorgabe.
    private func diary(_ i: Int, days: Int, mood: (Set<String>) -> Double) -> [PatternReport.Day] {
        let n = natal(i)
        let entries = (0..<days).map { d in (date: Date(timeIntervalSince1970: 1_790_000_000 + Double(i * 3 + d) * 86_400), mood: 3) }
        return PatternReport.days(from: entries, calendar: vienna) { DailyReading.transits(natal: n, date: $0, calendar: self.vienna).map(\.key) }
            .map { PatternReport.Day(mood: mood($0.keys), keys: $0.keys) }
    }

    /// Alle Berichte eines Tagebuchs, wie sie über die Zeit erscheinen.
    private func alarmEver(_ days: [PatternReport.Day]) -> Bool {
        [14, 28, 56, 112].contains { $0 <= days.count && !PatternReport(days: Array(days.prefix($0))).findings.isEmpty }
    }

    func testRandomMoodsAlmostNeverBecomeAPattern() {
        var random = SeededRandom(seed: 42)
        var alarms = 0
        for i in 0..<60 where alarmEver(diary(i, days: 112, mood: { _ in Double(Int.random(in: 1...5, using: &random)) })) { alarms += 1 }
        XCTAssertLessThanOrEqual(alarms, 6, "höchstens rund 5 % über ALLE Berichte zusammen: 3 von 60 (mit Zufalls-Spielraum 6)")
    }

    func testClearPatternIsFound() {
        var random = SeededRandom(seed: 7)
        var found = 0
        for i in 0..<20 {
            let days = diary(i, days: 90) { keys in
                let base = keys.contains("tone.good") ? 4.4 : (keys.contains("tone.hard") ? 1.6 : 3)
                return min(5, max(1, (base + Double.random(in: -0.8...0.8, using: &random)).rounded()))
            }
            if !PatternReport(days: days).findings.isEmpty { found += 1 }
        }
        XCTAssertGreaterThanOrEqual(found, 16)
    }

    /// N1: Nur an festen Tagen wird geprüft; dazwischen bleibt der Bericht derselbe.
    func testReportIsOnlyRecalculatedOnFixedDays() {
        var random = SeededRandom(seed: 3)
        let days = diary(1, days: 60) { _ in Double(Int.random(in: 1...5, using: &random)) }
        for (count, checked, next) in [(13, 0, 14), (14, 14, 28), (27, 14, 28), (28, 28, 56), (55, 28, 56), (60, 56, 112)] {
            let report = PatternReport(days: Array(days.prefix(count)))
            XCTAssertEqual(report.checkedDays, checked)
            XCTAssertEqual(report.nextCheck, next)
        }
        XCTAssertEqual(PatternReport(days: Array(days.prefix(28))).findings, PatternReport(days: Array(days.prefix(55))).findings)
        let limits = (0..<20).compactMap { PatternReport.check(for: 14 << $0)?.limit }
        XCTAssertLessThanOrEqual(limits.reduce(0, +), 0.0501)
    }

    /// N1: Ein Transit, der jeden Tag gilt, kann die Stimmung nicht erklären. (Mit sechs gespeicherten je Tag fiel er zeitweise heraus und
    /// wurde als Muster gemeldet.)
    func testPermanentTransitIsNeverReported() {
        for i in 0..<20 {
            let n = natal(i)
            let start = vienna.date(from: DateComponents(year: 2027, month: 2, day: 1))!
            let dates = (0..<28).map { vienna.date(byAdding: .day, value: $0, to: start)! }
            let keys = dates.map { Set(DailyReading.transits(natal: n, date: $0, calendar: vienna).map(\.key)) }
            let permanent = keys.reduce(keys[0]) { $0.intersection($1) }
            // Die Stimmung hängt daran, wie voll der Tag ist: genau der Fall, in dem früher Transite aus der Liste fielen.
            let counts = keys.map(\.count).sorted(), middle = counts[counts.count / 2]
            let entries = zip(dates, keys).map { (date: $0, mood: $1.count > middle ? 1 : 5) }
            let report = PatternReport.make(entries: entries, natal: n, calendar: vienna)
            XCTAssertTrue(permanent.isDisjoint(with: Set(report.findings.map(\.key))))
            // Alle an diesem Tag gültigen Transite sind gezählt, nicht nur sechs.
            for (date, day) in zip(dates, keys) {
                let all = Transits.today(natal: n.filter { $0.key != .node }, at: DailyReading.noon(of: date, calendar: vienna), limit: .max)
                XCTAssertTrue(Set(all.filter { $0.transiting != .moon }.map(\.key)).isSubset(of: day))
            }
        }
    }

    func testPatternNamesTheRightTransitAndDirection() {
        // Unregelmäßig verteilte Tage, wie im echten Leben.
        let hard: Set<Int> = [1, 4, 9, 11, 17, 18, 24, 30, 33, 38]
        let days = (0..<40).map { i in
            hard.contains(i) ? PatternReport.Day(mood: 1, keys: ["moon.square.sun"]) : PatternReport.Day(mood: 4, keys: ["venus.trine.moon"])
        }
        let first = PatternReport(days: days).findings.first
        XCTAssertNotNil(first)
        XCTAssertEqual(first.map { abs($0.difference) }, 3)
        XCTAssertLessThanOrEqual(first?.chance ?? 1, 0.05)
        let flat = days.map { PatternReport.Day(mood: 3, keys: $0.keys) }
        XCTAssertTrue(PatternReport(days: flat).findings.isEmpty)
    }

    func testEntriesOfOneDayCountOnce() {
        let start = vienna.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 8))!
        let entries = (0..<30).map { i in (date: start.addingTimeInterval(Double(i) * 600), mood: i % 2 == 0 ? 2 : 4) }
        let days = PatternReport.days(from: entries, calendar: vienna) { _ in ["moon.square.sun"] }
        XCTAssertEqual(days.count, 1)
        XCTAssertEqual(days[0].mood, 3)
        XCTAssertFalse(PatternReport(days: days).isReady)
    }

    /// Ein langsamer Transit, der nur einmal am Stück gilt, ist eine Phase und kein Muster.
    func testOneLongPhaseIsNoPattern() {
        let days = (0..<40).map { i in PatternReport.Day(mood: i < 20 ? 2 : 4, keys: i < 20 ? ["pluto.square.sun"] : []) }
        XCTAssertTrue(PatternReport(days: days).findings.isEmpty)
    }

    // MARK: Ohne Geburtszeit (Aufgabe P5)

    func testUnknownBirthTimeNamesBothMoonSignsAndDropsMoonAngles() {
        var both = 0
        for i in 0..<60 {
            let birth = BirthData(name: "", instant: Date(timeIntervalSince1970: 700_000_000 + Double(i) * 86_400), timeKnown: false,
                                  latitude: 48.2, longitude: 16.4, placeName: "", timeZoneID: "Europe/Vienna")
            let chart = NatalChart(birth: birth)
            XCTAssertNil(chart.reliable[.moon])
            XCTAssertNil(chart.ascendant)
            let signs = chart.signs(of: .moon)
            if signs.count == 2 {
                both += 1
                XCTAssertEqual((signs[0].rawValue + 1) % 12, signs[1].rawValue)
            }
            XCTAssertTrue(signs.contains(Sign(longitude: chart.positions[.moon]!.longitude)))
        }
        // Der Mond wechselt etwa alle 2,3 Tage das Zeichen.
        XCTAssertEqual(Double(both) / 60, 0.44, accuracy: 0.12)
    }

    /// N6: Ohne Geburtsort ist auch die Zeitzone offen. Alle Zeichen, die irgendwo auf der Erde möglich waren, stehen da.
    func testUnknownPlaceNamesEveryPossibleSign() throws {
        for i in 0..<60 {
            var draft = BirthDraft(timeKnown: false)
            draft.day = draft.day.addingTimeInterval(Double(i) * 86_400)
            let chart = NatalChart(birth: try XCTUnwrap(draft.birthData(needsPlace: false)))
            let c = BirthDraft.wall.dateComponents([.year, .month, .day], from: draft.day)
            for zone in ["Australia/Sydney", "Pacific/Honolulu"] {
                for hour in [0, 12, 23] {
                    var local = Calendar(identifier: .gregorian)
                    local.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
                    let real = try XCTUnwrap(local.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: hour)))
                    let moon = Ephemeris.position(of: .moon, jdUT: Ephemeris.julianDay(real)).longitude
                    XCTAssertTrue(chart.signs(of: .moon).contains(Sign(longitude: moon)), "\(zone) \(real)")
                }
            }
        }
    }

    /// N6: Die Himmels-Ansicht nennt nie einen geratenen Mond-Grad.
    func testBirthPositionIsOnlyAsPreciseAsKnown() {
        var birth = BirthData.demo
        XCTAssertNotNil(TransitText.birthPosition(NatalChart(birth: birth), .moon))
        birth.timeKnown = false
        var unsure = 0
        for i in 0..<60 {
            birth.instant = BirthData.demo.instant.addingTimeInterval(Double(i) * 86_400)
            let chart = NatalChart(birth: birth)
            XCTAssertNil(TransitText.birthPosition(chart, .moon))
            if chart.uncertainSigns[.sun] != nil {
                unsure += 1
                XCTAssertEqual(TransitText.birthPosition(chart, .sun), TransitText.signs(chart.signs(of: .sun)))
            }
        }
        XCTAssertGreaterThan(unsure, 0)
        XCTAssertTrue(TransitText.signs([.cancer, .leo, .virgo]).contains(", "))
    }
}
