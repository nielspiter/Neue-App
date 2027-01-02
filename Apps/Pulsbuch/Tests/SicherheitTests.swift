import XCTest
import PDFKit
import SwiftData
import PhotoCore
@testable import Pulsbuch

/// Ziel zu Hause, Notruf, Warnhinweis, Apple Health, Speichern und Löschen (Nachprüfung vom 27.12.2026).
final class SicherheitTests: XCTestCase {
    private let home = TargetRange(systolicBelow: 135, diastolicBelow: 85)
    private let practice = TargetRange(systolicBelow: 140, diastolicBelow: 90)

    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }()

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func value(_ date: Date, _ s: Int, _ d: Int) -> ReadingValue { ReadingValue(date: date, systolic: s, diastolic: d, pulse: 70) }

    private let suite = "pulsbuch.tests.sicherheit"

    private func freshDefaults() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @MainActor
    private func freshContainer() throws -> ModelContainer {
        try ModelContainer(for: Reading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    @MainActor
    private func all(_ context: ModelContext) throws -> [Reading] {
        try context.fetch(FetchDescriptor<Reading>(sortBy: [SortDescriptor(\.date)]))
    }

    private func table(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    // MARK: N1, Ziel für zu Hause

    /// „Im Ziel“ widerspricht der eigenen Anleitung nie: Ab 135/85 sagt es kein Ziel, auch kein früher gespeichertes.
    @MainActor
    func testInTargetNeverContradictsTheGuide() throws {
        for upper in stride(from: 100, through: 180, by: 5) {
            for lower in stride(from: 60, through: 110, by: 5) {
                let entered = TargetRange(systolicBelow: upper, diastolicBelow: lower)
                let person = Person(id: "", name: "", target: entered)
                XCTAssertEqual(person.target, entered, "Nie still umgerechnet")
                guard let compared = person.homeTarget else {
                    XCTAssertEqual(person.practiceTarget, entered)
                    continue
                }
                XCTAssertEqual(compared, entered)
                XCTAssertNil(person.practiceTarget)
                XCTAssertFalse(compared.check(systolic: 135, diastolic: 60).isUnder, entered.numbers)
                XCTAssertFalse(compared.check(systolic: 110, diastolic: 85).isUnder, entered.numbers)
            }
        }
        // Schon gespeichert, aus der Zeit vor mehreren Personen und danach.
        let defaults = try freshDefaults()
        defaults.set(try JSONEncoder().encode(practice), forKey: TargetRange.legacyKey)
        let people = People(defaults: defaults)
        XCTAssertEqual(people.active.target, practice, "Das Ziel bleibt erhalten")
        XCTAssertNil(people.active.homeTarget, "138/88 zu Hause ist nicht „Im Ziel“")
        people.setTarget(home, for: Person.mainID)
        XCTAssertEqual(People(defaults: defaults).active.homeTarget, home)
    }

    /// Ein höheres Ziel gilt erst, wenn die Person es für zu Hause bestätigt. Früher gespeicherte Ziele sind nicht bestätigt.
    @MainActor
    func testHigherTargetCountsOnlyWhenConfirmed() throws {
        let entered = TargetRange(systolicBelow: 145, diastolicBelow: 85)
        XCTAssertNil(entered.compared)
        XCTAssertEqual(entered.confirmed(true).compared, entered.confirmed(true))
        XCTAssertEqual(entered.confirmed(true).confirmed(false), entered)
        XCTAssertEqual(home.confirmed(true), home, "Bis 135/85 ist nichts zu bestätigen")

        let old = try JSONDecoder().decode(TargetRange.self, from: Data(#"{"systolicBelow":140,"diastolicBelow":90}"#.utf8))
        XCTAssertEqual(old, practice)
        XCTAssertNil(old.compared)

        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        people.setTarget(entered, for: Person.mainID)
        XCTAssertEqual(people.active.practiceReason, T("goal.practice.today", "145/85"))
        XCTAssertEqual(MeView.goalNote(people.active, hasSeveral: false), "", "Keine leere Zeile")
        people.setTarget(entered.confirmed(true), for: Person.mainID)
        let again = People(defaults: defaults).active
        XCTAssertEqual(again.homeTarget?.numbers, "145/85", "Die Bestätigung bleibt gespeichert")
        XCTAssertNil(again.practiceReason)
        XCTAssertEqual(MeView.goalNote(again, hasSeveral: false), T("me.goal.note"))
        XCTAssertEqual(again.homeTarget?.check(systolic: 142, diastolic: 80).isUnder, true)
    }

    /// Über 145/85 steht nie „Im Ziel“, auch nicht mit Schalter oder schon gespeicherter Bestätigung. Alle einstellbaren Ziele.
    @MainActor
    func testConfirmedTargetHasALimit() throws {
        for upper in TargetEditor.uppers {
            for lower in TargetEditor.lowers(upper) {
                let plain = TargetRange(systolicBelow: upper, diastolicBelow: lower)
                let stored = TargetRange(systolicBelow: upper, diastolicBelow: lower, forHome: true)
                let data = try JSONEncoder().encode(Person(id: "", name: "", target: stored))
                let person = try JSONDecoder().decode(Person.self, from: data)
                XCTAssertEqual(person.target?.numbers, plain.numbers, "Bleibt gespeichert")
                let fits = upper <= 145 && lower <= 85
                XCTAssertEqual(person.homeTarget != nil, fits, plain.numbers)
                XCTAssertEqual(plain.confirmed(true).compared != nil, fits, plain.numbers)
                XCTAssertEqual(person.practiceReason == nil, fits, plain.numbers)
                if let compared = person.homeTarget {
                    XCTAssertFalse(compared.check(systolic: 145, diastolic: 60).isUnder, plain.numbers)
                    XCTAssertFalse(compared.check(systolic: 110, diastolic: 85).isUnder, plain.numbers)
                }
                // Ab 135/85 gilt zu Hause als erhöht: Das steht bei jedem höheren Ziel, mit und ohne Bestätigung.
                let isAbove = upper > 135 || lower > 85
                XCTAssertEqual(plain.canConfirm, isAbove && fits, plain.numbers)
                XCTAssertEqual(stored.explanation, !isAbove ? nil : fits ? T("goal.home.raised") : T("goal.practice") + " " + T("goal.practice.most"))
                XCTAssertEqual(plain.explanation, !isAbove ? nil : T("goal.practice") + " " + T(fits ? "goal.practice.confirm" : "goal.practice.most"))
            }
        }
    }

    func testPracticeTargetInPDFIsNotCompared() throws {
        let readings = [value(date(14, 7), 138, 88)]
        func text(_ target: TargetRange?) throws -> String {
            let data = DoctorReport.pdf(readings: readings, period: .week, target: target, name: "", now: date(14, 22))
            return try XCTUnwrap(PDFDocument(data: data)?.string).components(separatedBy: .whitespacesAndNewlines).joined()
        }
        func bare(_ text: String) -> String { text.components(separatedBy: .whitespacesAndNewlines).joined() }
        let shown = try text(practice)
        XCTAssertTrue(shown.contains("140/90"), "Das eingetragene Ziel steht im Kopf")
        XCTAssertTrue(shown.contains(bare(T("report.practice"))))
        XCTAssertFalse(shown.contains(bare(T("report.inTarget"))))
        let compared = try text(home)
        XCTAssertTrue(compared.contains(bare(T("report.inTarget"))))
        // Eine gespeicherte Bestätigung über 145/85 ändert auch im PDF nichts.
        let tooHigh = try text(TargetRange(systolicBelow: 180, diastolicBelow: 110, forHome: true))
        XCTAssertTrue(tooHigh.contains(bare(T("report.practice"))))
        XCTAssertFalse(tooHigh.contains(bare(T("report.inTarget"))))
        XCTAssertFalse(compared.contains(bare(T("report.practice"))))
    }

    func testGoalTextsNameHomeInEveryLanguage() throws {
        let words = ["de": "zu hause", "en": "at home", "fr": "à domicile", "es": "en casa", "it": "a casa", "pt": "em casa", "nl": "thuis", "pl": "w domu"]
        for (code, word) in words {
            let texts = try table(code)
            for key in ["q.target.home", "goal.practice"] { XCTAssertTrue(try XCTUnwrap(texts[key]).lowercased().contains(word), "\(code) \(key)") }
            for key in ["goal.practice", "goal.home.raised"] { XCTAssertTrue(try XCTUnwrap(texts[key]).contains("135/85"), "\(code) \(key)") }
            let most = try XCTUnwrap(texts["goal.practice.most"])
            XCTAssertTrue(most.contains("145") && most.contains("85"), code)
            XCTAssertFalse(try XCTUnwrap(texts["goal.single"]).isEmpty, code)
            XCTAssertTrue(try XCTUnwrap(texts["goal.practice.today"]).contains("%@"), code)
            // Schwangerschaft: die Grenze für zu Hause, nie die aus der Praxis.
            let pregnancy = try XCTUnwrap(texts["guide.pregnancy"])
            XCTAssertTrue(pregnancy.contains("135/85"), code)
            XCTAssertTrue(pregnancy.contains("160/110"), code)
            XCTAssertFalse(pregnancy.contains("140/90"), code)
        }
    }

    // MARK: N2, Notruf

    func testEmergencyNumberFollowsTheCountry() {
        let expected = ["DE": "112", "AT": "112", "PT": "112", "PL": "112", "CH": "144", "GB": "999", "US": "911", "CA": "911", "MX": "911",
                        "BR": "192", "AU": "000", "NZ": "111"]
        for (region, number) in expected {
            XCTAssertEqual(EmergencyCall.number(region: region), number, region)
            XCTAssertEqual(EmergencyCall.text(region: region), T("veryhigh.emergency", number), region)
            XCTAssertEqual(EmergencyCall.url(region: region)?.absoluteString, "tel:" + number, region)
        }
        for region in ["JP", "TR", "XX", ""] {
            XCTAssertNil(EmergencyCall.number(region: region), region)
            XCTAssertNil(EmergencyCall.url(region: region), region)
            XCTAssertEqual(EmergencyCall.text(region: region), T("veryhigh.emergency.local"))
        }
        XCTAssertNil(EmergencyCall.number(region: nil))
    }

    /// Kein Text bringt eine Nummer selbst mit: Sonst hinge sie wieder an der Sprache.
    func testNoLanguageCarriesItsOwnNumber() throws {
        for code in LanguageChoice.codes {
            let texts = try table(code)
            XCTAssertTrue(try XCTUnwrap(texts["veryhigh.emergency"]).contains("%@"), code)
            XCTAssertTrue(try XCTUnwrap(texts["veryhigh.call"]).contains("%@"), code)
            XCTAssertEqual(try XCTUnwrap(texts["veryhigh.emergency.place"]).components(separatedBy: "%@").count, 3, "\(code): Land und Nummer")
            for key in ["veryhigh.emergency", "veryhigh.emergency.local", "veryhigh.emergency.place", "veryhigh.call"] {
                XCTAssertNil(try XCTUnwrap(texts[key]).rangeOfCharacter(from: .decimalDigits), "\(code) \(key)")
            }
        }
    }

    /// Neben der Nummer steht ihr Land, und was auf Reisen gilt. Ohne Nummer steht dort nichts.
    func testEmergencyNumberNamesItsCountry() throws {
        for (region, number) in ["CH": "144", "DE": "112", "GB": "999"] {
            let country = try XCTUnwrap(LanguageChoice.locale.localizedString(forRegionCode: region))
            XCTAssertEqual(EmergencyCall.place(region: region), T("veryhigh.emergency.place", country, number))
        }
        XCTAssertNil(EmergencyCall.place(region: "JP"))
        XCTAssertNil(EmergencyCall.place(region: nil))
    }

    // MARK: N3, Apples Datenschutz-Datei

    func testPrivacyFileNamesFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(NSDictionary(contentsOf: url))
        let used = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let stamps = used.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(stamps?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    // MARK: Warnhinweis

    /// Ein halb getippter Puls nimmt den Hinweis nicht weg.
    @MainActor
    func testEntryNoticeDependsOnBothValuesOnly() {
        XCTAssertTrue(EntryView.showsVeryHigh(systolic: "184", diastolic: "100"))
        XCTAssertTrue(EntryView.showsVeryHigh(systolic: "150", diastolic: "112"))
        XCTAssertFalse(EntryView.showsVeryHigh(systolic: "179", diastolic: "99"))
        XCTAssertFalse(EntryView.showsVeryHigh(systolic: "184", diastolic: "11"), "Noch mitten in der Zahl")
        XCTAssertFalse(EntryView.showsVeryHigh(systolic: "184", diastolic: ""))
        XCTAssertFalse(EntryView.showsVeryHigh(systolic: "100", diastolic: "184"), "Vertauscht: erst prüfen")
    }

    /// Auf „Heute“ steht er, bis ihn jemand schließt: nach niedrigeren Werten, nach einem Neustart und am übernächsten Tag.
    @MainActor
    func testNoticeStaysUntilClosed() throws {
        let defaults = try freshDefaults()
        let high = value(date(14, 7), 184, 100)
        let later = [high, value(date(14, 7, 32), 128, 80), value(date(14, 19), 126, 78)]
        let notes = VeryHighNotes(defaults: defaults)
        XCTAssertEqual(notes.current([high], person: "", now: date(14, 7, 1)), high, "Sofort, noch bevor etwas gemerkt ist")
        notes.update([high], person: "", now: date(14, 7, 1))
        XCTAssertTrue(notes.hasOpen)
        XCTAssertEqual(notes.current(later, person: "", now: date(14, 20)), high)
        let again = VeryHighNotes(defaults: defaults)
        again.update(later, person: "", now: date(16, 9))
        XCTAssertEqual(again.current(later, person: "", now: date(16, 9)), high)
        XCTAssertNil(again.current(later, person: "helga", now: date(16, 9)), "Gemerkt wird je Person")

        again.close(later, person: "", now: date(16, 9))
        XCTAssertNil(again.current(later, person: "", now: date(16, 9)))
        XCTAssertFalse(again.hasOpen)
    }

    @MainActor
    func testClosedNoticeStaysClosedAndNextOneOpens() throws {
        let defaults = try freshDefaults()
        let notes = VeryHighNotes(defaults: defaults)
        let first = value(date(14, 7), 184, 100), second = value(date(14, 7, 35), 186, 101)
        notes.update([first], person: "", now: date(14, 7, 1))
        notes.close([first], person: "", now: date(14, 7, 2))
        notes.update([first], person: "", now: date(14, 7, 3))
        XCTAssertNil(VeryHighNotes(defaults: defaults).current([first], person: "", now: date(14, 7, 3)))
        notes.update([first, second], person: "", now: date(14, 7, 36))
        XCTAssertEqual(notes.current([first, second], person: "", now: date(14, 7, 36)), second)
        // Gelöscht oder berichtigt: kein Hinweis mehr.
        notes.update([first], person: "", now: date(14, 7, 40))
        XCTAssertFalse(notes.hasOpen)
        // Ein nachgetragener alter Wert öffnet keinen Hinweis „in 30 Minuten noch einmal“.
        XCTAssertNil(notes.current([value(date(3, 7), 190, 100)], person: "", now: date(14, 8)))
    }

    /// Mittel im Ziel trotz sehr hohem Wert davor: Solange die Wiederholung fehlt, gilt Ruhe und kein Urteil.
    func testNoVerdictWhileResting() throws {
        let readings = [value(date(14, 7), 182, 84), value(date(14, 7, 3), 110, 70), value(date(14, 7, 6), 110, 70)]
        let mean = try XCTUnwrap(Insights.newestSitting(readings, calendar: calendar)).mean
        XCTAssertTrue(home.check(mean).isUnder, "Das Mittel allein sagte „Im Ziel“")
        XCTAssertNotNil(Insights.veryHigh(readings, now: date(14, 7, 7)))
    }

    /// Eine Tageszeit mit sehr hohem Einzelwert zählt nirgends als „Im Ziel“, auch wenn ihr Mittel darunter liegt.
    func testVeryHighReadingIsNeverInTarget() throws {
        let high = [value(date(14, 7), 182, 84), value(date(14, 7, 3), 110, 70), value(date(14, 7, 6), 110, 70)]
        let calm = [value(date(13, 7), 128, 80), value(date(13, 7, 3), 126, 78)]
        XCTAssertFalse(Insights.isInTarget(high, target: home))
        XCTAssertTrue(Insights.isInTarget(calm, target: home))
        let found = Insights.daysInTarget(high + calm, .morning, target: home, calendar: calendar)
        XCTAssertEqual(found.hits, 1)
        XCTAssertEqual(found.days, 2)
        XCTAssertNil(Insights.verdict(try XCTUnwrap(Insights.newestSitting(high, calendar: calendar)), target: home))
        XCTAssertEqual(Insights.verdict(try XCTUnwrap(Insights.newestSitting(calm, calendar: calendar)), target: home), true)
        // Der Satz dazu steht nur, wo Mittel und Zählung auseinandergehen.
        XCTAssertTrue(Insights.hidesVeryHigh(high + calm, target: home, calendar: calendar))
        XCTAssertFalse(Insights.hidesVeryHigh(calm, target: home, calendar: calendar))
        XCTAssertFalse(Insights.hidesVeryHigh([high[0]] + calm, target: home, calendar: calendar), "Das Mittel selbst ist darüber")
        XCTAssertFalse(Insights.hidesVeryHigh(high, target: nil, calendar: calendar))
        XCTAssertEqual(HistoryDay.days(high + calm, calendar: calendar).map { $0.misses(home) }, [true, false])
    }

    /// An Tagen mit sehr hohem Wert: keine Feier, kein Abzeichen, keine Bewertungsfrage.
    @MainActor
    func testQuietDay() {
        let high = [value(date(14, 7), 184, 100), value(date(14, 19), 125, 78)]
        XCTAssertTrue(VeryHighNotes.isQuietDay(high, now: date(14, 23), calendar: calendar))
        XCTAssertFalse(VeryHighNotes.isQuietDay(high, now: date(15, 9), calendar: calendar))
        XCTAssertFalse(VeryHighNotes.isQuietDay([high[1]], now: date(14, 23), calendar: calendar))
        let key = "pulsbuch.tests.badges"
        UserDefaults.standard.removeObject(forKey: key)
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: key)
        Achievements.evaluate(readings: high, badges: badges, sharedReport: true, now: date(14, 20))
        XCTAssertNil(badges.justUnlocked)
        Achievements.evaluate(readings: high, badges: badges, now: date(16, 9))
        XCTAssertEqual(badges.justUnlocked?.id, "first")
        badges.reset()
    }

    // MARK: Apple Health

    private func candidate(_ id: String, _ date: Date, pulse: Int = 0) -> HealthMerge.Candidate {
        HealthMerge.Candidate(id: id, date: date, systolic: 132, diastolic: 84, pulse: pulse, utcOffset: nil)
    }

    private func known(_ id: String, _ date: Date) -> HealthMerge.Known { HealthMerge.Known(healthID: id, date: date, systolic: 132, diastolic: 84) }

    func testTwoEqualMeasurementsAreBothKept() {
        let a = candidate("a", date(14, 7)), b = candidate("b", date(14, 7, 2))
        // Beide auf einmal, und die zweite erst beim nächsten Öffnen.
        XCTAssertEqual(HealthMerge.toImport([a, b], known: [], ignored: []).map(\.id), ["a", "b"])
        XCTAssertEqual(HealthMerge.toImport([a, b], known: [known("a", a.date)], ignored: []).map(\.id), ["b"])
        // Eine davon steht schon von Hand da: Nur die andere kommt dazu.
        XCTAssertEqual(HealthMerge.toImport([a, b], known: [known("", date(14, 7, 0))], ignored: []).map(\.id), ["b"])
        XCTAssertEqual(HealthMerge.toImport([a, b], known: [known("", a.date), known("", b.date)], ignored: []), [])
        // Früher zugeordnet geht vor, auch wenn die zweite näher liegt.
        let plan = HealthMerge.plan([a, b], known: [known("", date(14, 7, 2))], ignored: [], matched: ["a"])
        XCTAssertEqual(plan.fresh.map(\.id), ["b"])
    }

    func testSameMomentIsOneMeasurement() {
        let a = candidate("a", date(14, 7)), copy = candidate("copy", date(14, 7))
        XCTAssertEqual(HealthMerge.toImport([a, copy], known: [], ignored: []).map(\.id), ["a"])
        XCTAssertEqual(HealthMerge.toImport([copy], known: [known("a", a.date)], ignored: []), [])
    }

    /// Zwei Apps legen dieselbe Messung ab: Ist eine gelöscht, berichtigt oder zugeordnet, kommt die andere nicht als neue herein.
    func testDeletedCopyStaysDeleted() {
        let a = candidate("a", date(14, 7)), copy = candidate("copy", date(14, 7)), other = candidate("b", date(14, 9))
        for order in [[a, copy, other], [copy, a, other]] {
            XCTAssertEqual(HealthMerge.toImport(order, known: [], ignored: ["a"]).map(\.id), ["b"], "gelöscht")
            var corrected = known("a", date(14, 7, 5))
            corrected.systolic = 130
            XCTAssertEqual(HealthMerge.toImport(order, known: [corrected], ignored: []).map(\.id), ["b"], "berichtigt")
            XCTAssertEqual(HealthMerge.plan(order, known: [], ignored: [], matched: ["a"]).fresh.map(\.id), ["b"], "zugeordnet")
        }
    }

    @MainActor
    func testRepeatedImportAddsNothingTwice() throws {
        let defaults = try freshDefaults()
        let container = try freshContainer()
        let context = container.mainContext
        let hand = try ReadingStore.save(ReadingDraft(systolic: 132, diastolic: 84, date: date(14, 7)), over: nil, person: "", in: context, now: date(14, 8))
        let a = candidate("a", date(14, 7, 1)), b = candidate("b", date(14, 7, 3), pulse: 66)
        XCTAssertEqual(HealthSync.merge([a], into: context, defaults: defaults), 0, "Steht schon von Hand da")
        XCTAssertEqual(HealthSync.merge([a, b], into: context, defaults: defaults), 1)
        XCTAssertEqual(HealthSync.merge([a, b], into: context, defaults: defaults), 0)
        XCTAssertEqual(try all(context).map(\.healthID), ["", "b"])
        XCTAssertEqual(try all(context).last?.pulse, 66)
        // Der Eintrag von Hand wird berichtigt: Die Messung dazu kommt nicht als neue herein.
        _ = try ReadingStore.save(ReadingDraft(systolic: 130, diastolic: 84), over: hand, person: "", in: context)
        XCTAssertEqual(HealthSync.merge([a, b], into: context, defaults: defaults), 0)
        // Gelöschtes kommt nicht wieder.
        let imported = try XCTUnwrap(try all(context).last)
        HealthSync.ignore(imported.healthID, defaults: defaults)
        try ReadingStore.delete([imported], in: context)
        XCTAssertEqual(HealthSync.merge([a, b], into: context, defaults: defaults), 0)
        XCTAssertEqual(try all(context).count, 1)
    }

    /// Voller Speicher bei der Übernahme: Die Einstellungen sagen das, statt „nichts gefunden“.
    @MainActor
    func testFailedImportIsReported() throws {
        struct FullDisk: Error {}
        let container = try freshContainer()
        let item = candidate("a", date(14, 7))
        XCTAssertEqual(HealthSync.merge([item], into: container.mainContext, defaults: try freshDefaults(), commit: { _ in throw FullDisk() }), 0)
        XCTAssertEqual(HealthSync.activity.problem, .unsaved)
        XCTAssertTrue(try all(container.mainContext).isEmpty)
        XCTAssertEqual(MeView.importNote(count: 0, problem: .unsaved), T("entry.failed.message"))
        XCTAssertEqual(MeView.importNote(count: 0, problem: .unread), T("health.failed"))
        XCTAssertNil(MeView.importNote(count: 0, problem: nil))
    }

    // MARK: Reise und Zeitumstellung

    func testNewestIsByRealTimeAfterFlyingWest() throws {
        // 12:30 in Berlin, dann 9:30 in New York (15:30 in Berlin).
        var berlin = value(date(14, 12, 30), 150, 92)
        berlin.moment = date(14, 12, 30)
        var newYork = value(date(14, 9, 30), 128, 80)
        newYork.moment = date(14, 15, 30)
        let sitting = try XCTUnwrap(Insights.newestSitting([newYork, berlin], calendar: calendar))
        XCTAssertEqual(sitting.mean.text, "128/80")
        XCTAssertEqual(sitting.part, .morning)
    }

    func testWallTimeAcrossClockChange() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin")), tokyo = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        var there = Calendar(identifier: .gregorian); there.timeZone = tokyo
        var here = Calendar(identifier: .gregorian); here.timeZone = berlin
        for (month, day) in [(3, 28), (10, 31), (6, 1)] {
            let measured = try XCTUnwrap(there.date(from: DateComponents(year: 2027, month: month, day: day, hour: 8)))
            let wall = Reading.wall(measured, offset: tokyo.secondsFromGMT(for: measured), zone: berlin)
            XCTAssertEqual(here.dateComponents([.month, .day, .hour, .minute], from: wall), DateComponents(month: month, day: day, hour: 8, minute: 0))
        }
        // Zu Hause ändert sich nichts, auch nicht rund um die Umstellung.
        let night = try XCTUnwrap(here.date(from: DateComponents(year: 2027, month: 3, day: 28, hour: 0, minute: 30)))
        for hours in 0..<8 {
            let moment = night.addingTimeInterval(TimeInterval(hours) * 3600)
            XCTAssertEqual(Reading.wall(moment, offset: berlin.secondsFromGMT(for: moment), zone: berlin), moment)
        }
    }

    /// Sieben Tage über die Umstellung hinweg sind sieben Tage.
    func testWeekAcrossClockChange() throws {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        for (month, last) in [(3, 30), (10, 31)] {
            let now = try XCTUnwrap(berlin.date(from: DateComponents(year: 2027, month: month, day: last, hour: 22)))
            let readings = try (0..<7).map { offset in
                value(try XCTUnwrap(berlin.date(from: DateComponents(year: 2027, month: month, day: last - offset, hour: 12))), 130, 80)
            }
            let columns = Insights.weekColumns(readings, now: now, calendar: berlin)
            XCTAssertEqual(columns.map(\.readings.count), Array(repeating: 1, count: 7))
        }
    }

    // MARK: Bericht

    func testPercentNeverRoundsUpToAll() throws {
        XCTAssertEqual(Insights.percent(249, of: 250), 99)
        XCTAssertEqual(Insights.percent(250, of: 250), 100)
        XCTAssertEqual(Insights.percent(1, of: 250), 1)
        XCTAssertEqual(Insights.percent(0, of: 250), 0)
        XCTAssertEqual(Insights.percent(17, of: 24), 71)
        XCTAssertEqual(Insights.percent(0, of: 0), 0)
        let readings = (0..<250).map { value(date(14, 7).addingTimeInterval(TimeInterval($0)), $0 == 0 ? 150 : 130, 80) }
        let row = try XCTUnwrap(DoctorReport.summary(readings, target: home).first { $0.0 == T("report.inTarget") })
        XCTAssertTrue(row.1.contains("99"), row.1)
        XCTAssertFalse(row.1.contains("100"), row.1)
    }

    // MARK: Speichern, Ändern, Löschen

    @MainActor
    func testSaveChangeDelete() throws {
        let container = try freshContainer()
        let context = container.mainContext
        let now = date(14, 8)
        let new = try ReadingStore.save(ReadingDraft(systolic: 132, diastolic: 84, pulse: 68, weightKg: 72.5, tags: [.sitting], note: "  müde \n"),
                                        over: nil, person: "helga", in: context, now: now)
        XCTAssertEqual(new.date, now, "Ohne eigene Zeit zählt der Augenblick des Speicherns")
        XCTAssertEqual(new.note, "müde")
        XCTAssertEqual(new.person, "helga")
        XCTAssertEqual(new.exportID, "", "Ohne Apple Health keine Kennung")
        XCTAssertFalse(context.hasChanges)

        _ = try ReadingStore.save(ReadingDraft(systolic: 128, diastolic: 80), over: new, person: "helga", exports: true, in: context, now: date(15, 9))
        let changed = try XCTUnwrap(try all(context).first)
        XCTAssertEqual(try all(context).count, 1, "Ändern legt nichts Neues an")
        XCTAssertEqual(changed.value.pressure, "128/80")
        XCTAssertEqual(changed.date, now, "Die Zeit bleibt, solange sie niemand stellt")
        XCTAssertEqual(changed.pulse, 0)
        XCTAssertNil(changed.weightKg)
        let exportID = changed.exportID
        XCTAssertFalse(exportID.isEmpty)

        // Zeit selbst gestellt; die Zukunft gibt es nicht. Die Kennung für Apple Health bleibt dieselbe.
        _ = try ReadingStore.save(ReadingDraft(systolic: 128, diastolic: 80, date: date(13, 19)), over: changed, person: "helga", exports: true, in: context, now: date(15, 9))
        XCTAssertEqual(changed.date, date(13, 19))
        _ = try ReadingStore.save(ReadingDraft(systolic: 128, diastolic: 80, date: date(20, 19)), over: changed, person: "helga", exports: true, in: context, now: date(15, 9))
        XCTAssertEqual(changed.date, date(15, 9))
        XCTAssertEqual(changed.exportID, exportID)

        try ReadingStore.delete([changed], in: context)
        XCTAssertTrue(try all(context).isEmpty)
    }

    private struct FullDisk: Error {}

    /// Klappt das Schreiben nicht, bleibt alles, wie es war, und der Aufrufer erfährt es.
    @MainActor
    func testFailedWriteChangesNothing() throws {
        let container = try freshContainer()
        let context = container.mainContext
        let kept = try ReadingStore.save(ReadingDraft(systolic: 132, diastolic: 84), over: nil, person: "", in: context, now: date(14, 8))
        let fails: ReadingStore.Commit = { _ in throw FullDisk() }
        XCTAssertThrowsError(try ReadingStore.save(ReadingDraft(systolic: 120, diastolic: 70), over: nil, person: "", in: context, commit: fails))
        XCTAssertThrowsError(try ReadingStore.delete([kept], in: context, commit: fails))
        XCTAssertEqual(try all(context).map(\.systolic), [132])
        let people = People(defaults: try freshDefaults())
        let helga = try XCTUnwrap(people.add(name: "Helga"))
        XCTAssertThrowsError(try ReadingStore.remove(helga, people: people, notes: VeryHighNotes(defaults: try freshDefaults()), in: context, commit: fails))
        XCTAssertTrue(people.hasSeveral, "Ohne gelöschte Messungen bleibt auch die Person")
    }

    @MainActor
    func testRemovePersonTakesOnlyTheirReadings() throws {
        let defaults = try freshDefaults()
        let container = try freshContainer()
        let context = container.mainContext
        let people = People(defaults: defaults)
        let notes = VeryHighNotes(defaults: defaults)
        let helga = try XCTUnwrap(people.add(name: "Helga"))
        let now = date(14, 8)
        _ = try ReadingStore.save(ReadingDraft(systolic: 130, diastolic: 80), over: nil, person: "", in: context, now: now)
        for systolic in [184, 140] { _ = try ReadingStore.save(ReadingDraft(systolic: systolic, diastolic: 90), over: nil, person: helga.id, in: context, now: now) }
        notes.update([value(now, 184, 90)], person: helga.id, now: now)

        // Die Tabelle nennt jede Person mit ihren Messungen.
        let groups = ReadingStore.exportGroups(people.list, readings: try all(context))
        XCTAssertEqual(groups.map(\.name), [T("people.me"), "Helga"])
        XCTAssertEqual(groups.map(\.readings.count), [1, 2])

        try ReadingStore.remove(people.list[0], people: people, notes: notes, in: context)
        XCTAssertEqual(try all(context).count, 3, "Die Hauptperson lässt sich nicht entfernen")
        try ReadingStore.remove(helga, people: people, notes: notes, in: context)
        XCTAssertEqual(try all(context).map(\.systolic), [130])
        XCTAssertFalse(people.hasSeveral)
        XCTAssertFalse(notes.hasOpen)
    }

    /// Nach „Alle Daten löschen“ ist keine Messung und kein Schlüssel der App mehr da.
    @MainActor
    func testEraseEverythingLeavesNothing() throws {
        let defaults = try freshDefaults()
        let container = try freshContainer()
        let context = container.mainContext
        let people = People(defaults: defaults)
        let notes = VeryHighNotes(defaults: defaults)
        let now = date(14, 8)
        people.add(name: "Helga")
        for person in people.list { _ = try ReadingStore.save(ReadingDraft(systolic: 184, diastolic: 90), over: nil, person: person.id, in: context, now: now) }
        notes.update([value(now, 184, 90)], person: "", now: now)
        WeekMilestone.mark(person: "", now: now, defaults: defaults)
        ReminderPlan().save(defaults)
        HealthSync.ignore("a", defaults: defaults)
        for key in [HealthSync.readKey, HealthSync.writeKey, HealthSync.matchedKey, GoalQuestionView.askedKey, LanguageChoice.storageKey,
                    "core.stage", "core.onboarding.index", "core.positiveMoments", "core.reviewAskedVersion"] { defaults.set("1", forKey: key) }
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "pulsbuch.tests.badges")

        XCTAssertThrowsError(try ReadingStore.eraseEverything(people: people, badges: badges, notes: notes, in: context, defaults: defaults,
                                                              commit: { _ in throw FullDisk() }))
        XCTAssertTrue(people.hasSeveral, "Fehlgeschlagen heißt: nichts ist weg")
        XCTAssertEqual(try all(context).count, 2)

        try ReadingStore.eraseEverything(people: people, badges: badges, notes: notes, in: context, defaults: defaults)
        XCTAssertTrue(try all(context).isEmpty)
        XCTAssertFalse(people.hasSeveral)
        XCTAssertFalse(notes.hasOpen)
        XCTAssertFalse(ReminderPlan.load(defaults).isOn)
        XCTAssertNotNil(defaults.string(forKey: "core.stage"), "Die Seite wechselt erst, wenn die Einstellungen zu sind")
        ReadingStore.eraseStart(defaults)
        XCTAssertEqual((defaults.persistentDomain(forName: suite) ?? [:]).keys.sorted(), [])
    }

    // MARK: Ältere Daten

    @MainActor
    func testOldDatabaseOpensWithoutLoss() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("alt.store")
        try autoreleasepool {
            let old = try ModelContainer(for: Before.Reading.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(old)
            context.insert(Before.Reading(date: date(10, 7), systolic: 138, diastolic: 88, pulse: 70, weightKg: 71.5,
                                          tagsRaw: "leftArm,sitting", note: "Kaffee", person: ""))
            context.insert(Before.Reading(date: date(10, 19), systolic: 128, diastolic: 79, pulse: 0, weightKg: nil, tagsRaw: "", note: "", person: "helga"))
            try context.save()
        }
        let container = try ModelContainer(for: Reading.self, configurations: ModelConfiguration(url: url))
        let found = try all(container.mainContext)
        XCTAssertEqual(found.map(\.systolic), [138, 128])
        let first = try XCTUnwrap(found.first)
        XCTAssertEqual(first.value, ReadingValue(date: date(10, 7), systolic: 138, diastolic: 88, pulse: 70, weightKg: 71.5,
                                                 tags: [.leftArm, .sitting], note: "Kaffee", moment: date(10, 7)))
        XCTAssertNil(first.utcOffset)
        XCTAssertEqual(first.healthID + first.exportID, "")
        XCTAssertEqual(found.last?.person, "helga")
        // Und sie lässt sich weiter ändern.
        _ = try ReadingStore.save(ReadingDraft(systolic: 136, diastolic: 86, tags: first.tags, note: first.note), over: first, person: "", in: container.mainContext)
        XCTAssertEqual(try all(container.mainContext).map(\.systolic), [136, 128])
    }
}

/// Die Datenbank der Fassung vom 16.12.2026: ohne Ort der Zeit und ohne Kennungen für Apple Health.
enum Before {
    @Model
    final class Reading {
        var date: Date = Date()
        var systolic: Int = 0
        var diastolic: Int = 0
        var pulse: Int = 0
        var weightKg: Double?
        var tagsRaw: String = ""
        var note: String = ""
        var person: String = ""

        init(date: Date, systolic: Int, diastolic: Int, pulse: Int, weightKg: Double?, tagsRaw: String, note: String, person: String) {
            self.date = date
            self.systolic = systolic
            self.diastolic = diastolic
            self.pulse = pulse
            self.weightKg = weightKg
            self.tagsRaw = tagsRaw
            self.note = note
            self.person = person
        }
    }
}
