import XCTest
import UIKit
import PhotoCore
@testable import Nachgefragt

final class NachgefragtTests: XCTestCase {
    // Fester Zeitpunkt und feste Zeitzone (Bauhandbuch Schritt 5: Tests nie mit der echten Uhrzeit).
    private let vienna = TimeZone(identifier: "Europe/Vienna")!
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = vienna
        return cal
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private func freshDefaults() -> UserDefaults {
        let suite = "nachgefragt.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private func tempFolder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("nachgefragt-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    // MARK: Schema `helper_note` (proxy/src/recipes/askhelper.ts)

    func testSchemaSampleQuestionDecodes() throws {
        let json = """
        {"mode":"question","title":"Blutdruck-Messgerät zeigt Err","short_answer":"Das Gerät konnte nicht messen. Meist sitzt die Manschette zu locker.",
         "steps":["Manschette fester anlegen","Ruhig sitzen und nicht sprechen","Erneut auf Start drücken"],
         "more":"","careful_topic":"health","ask_whom":"Ihre Hausärztin oder Apotheke","unsure":"",
         "scam":{"verdict":"none","reasons":[],"what_to_do":[]},"spoken":"Das Gerät konnte nicht messen."}
        """
        let note = try JSONDecoder().decode(HelperNote.self, from: Data(json.utf8))
        XCTAssertEqual(note.askMode, .question)
        XCTAssertEqual(note.title, "Blutdruck-Messgerät zeigt Err")
        XCTAssertEqual(note.cleanSteps.count, 3)
        XCTAssertEqual(note.topic, .health)
        XCTAssertEqual(note.askWhom, "Ihre Hausärztin oder Apotheke")
        XCTAssertEqual(note.verdict, .none)
        XCTAssertFalse(note.isEmergency)
        XCTAssertTrue(note.isUsable)
        XCTAssertEqual(note.readAloudText, "Das Gerät konnte nicht messen.")
    }

    func testSchemaSampleScamDecodes() throws {
        let json = """
        {"mode":"scam","title":"Hallo Mama, neue Nummer","short_answer":"Das ist eine bekannte Betrugsmasche.","steps":[],"more":"",
         "careful_topic":"money","ask_whom":"Ihr Kind unter der alten Nummer","unsure":"",
         "scam":{"verdict":"caution","reasons":["Unbekannte Nummer","Bitte um Geld"],"what_to_do":["Nicht antworten","Kind unter alter Nummer anrufen"]},
         "spoken":""}
        """
        let note = try JSONDecoder().decode(HelperNote.self, from: Data(json.utf8))
        XCTAssertEqual(note.askMode, .scam)
        XCTAssertEqual(note.verdict, .caution)
        XCTAssertEqual(note.scam.reasons.count, 2)
        XCTAssertEqual(note.scam.whatToDo, ["Nicht antworten", "Kind unter alter Nummer anrufen"])
        // Ohne `spoken` liest die App Überschrift und Kurzantwort vor.
        XCTAssertTrue(note.readAloudText.hasPrefix("Hallo Mama, neue Nummer"))
    }

    func testVerdictAndTopicValues() throws {
        let harmless = try JSONDecoder().decode(HelperNote.self, from: Data(#"{"title":"x","short_answer":"y","careful_topic":"emergency","scam":{"verdict":"likely_harmless"}}"#.utf8))
        XCTAssertEqual(harmless.verdict, .likelyHarmless)
        XCTAssertTrue(harmless.isEmergency)
        // Unbekannter Wert: lieber „Unklar“ als „harmlos“.
        let odd = try JSONDecoder().decode(HelperNote.self, from: Data(#"{"title":"x","scam":{"verdict":"maybe"}}"#.utf8))
        XCTAssertEqual(odd.verdict, .unclear)
        XCTAssertEqual(odd.topic, .none)
    }

    func testMissingFieldsGetDefaults() throws {
        let note = try JSONDecoder().decode(HelperNote.self, from: Data(#"{"title":"Nur ein Titel"}"#.utf8))
        XCTAssertEqual(note.mode, "question")
        XCTAssertEqual(note.steps, [])
        XCTAssertEqual(note.scam.verdict, "none")
        XCTAssertTrue(note.isUsable)
        let empty = try JSONDecoder().decode(HelperNote.self, from: Data("{}".utf8))
        XCTAssertFalse(empty.isUsable)
    }

    func testCleanStepsDropsEmptyAndLimitsToFive() {
        let note = HelperNote(title: "t", shortAnswer: "a", steps: ["1", " ", "2", "3", "4", "5", "6"])
        XCTAssertEqual(note.cleanSteps, ["1", "2", "3", "4", "5"])
    }

    func testDemoFilesDecode() throws {
        for (name, mode) in [("DemoNote", AskMode.question), ("DemoScam", AskMode.scam)] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
            let note = try JSONDecoder().decode(HelperNote.self, from: Data(contentsOf: url))
            XCTAssertEqual(note.askMode, mode)
            XCTAssertTrue(note.isUsable)
        }
        XCTAssertEqual(DemoNotes.decoded(for: .scam)?.verdict, .caution)
    }

    func testEncodeKeepsSnakeCaseKeys() throws {
        let note = HelperNote(title: "t", shortAnswer: "a", carefulTopic: "law", askWhom: "Beratung",
                              scam: HelperNote.ScamPart(verdict: "unclear", reasons: ["r"], whatToDo: ["w"]))
        let data = try JSONEncoder().encode(note)
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertTrue(text.contains("\"short_answer\""))
        XCTAssertTrue(text.contains("\"what_to_do\""))
        XCTAssertEqual(try JSONDecoder().decode(HelperNote.self, from: data), note)
    }

    // MARK: Gratis-Zähler (3 Fragen am Tag)

    func testFreeAllowanceCountsPerDay() {
        let allowance = DailyAllowance(defaults: freshDefaults(), calendar: calendar)
        let morning = date(2026, 12, 14, 9)
        XCTAssertEqual(allowance.left(premium: false, on: morning), 3)
        allowance.record(on: morning)
        allowance.record(on: date(2026, 12, 14, 12))
        XCTAssertEqual(allowance.left(premium: false, on: morning), 1)
        XCTAssertTrue(allowance.canAsk(premium: false, on: morning))
        allowance.record(on: date(2026, 12, 14, 23, 59))
        XCTAssertFalse(allowance.canAsk(premium: false, on: date(2026, 12, 14, 23, 59)))
        // Mit Abo gilt die faire Tagesgrenze.
        XCTAssertTrue(allowance.canAsk(premium: true, on: morning))
        XCTAssertEqual(allowance.left(premium: true, on: morning), DailyAllowance.premiumPerDay - 3)
        // Nach Mitternacht (Wiener Zeit) gibt es neue Fragen.
        let nextDay = date(2026, 12, 15, 0, 1)
        XCTAssertEqual(allowance.used(on: nextDay), 0)
        XCTAssertEqual(allowance.left(premium: false, on: nextDay), 3)
        allowance.record(on: nextDay)
        XCTAssertEqual(allowance.used(on: nextDay), 1)
    }

    func testAllowanceReset() {
        let allowance = DailyAllowance(defaults: freshDefaults(), calendar: calendar)
        let day = date(2026, 12, 14, 10)
        allowance.record(on: day)
        allowance.reset()
        XCTAssertEqual(allowance.used(on: day), 0)
    }

    // MARK: Zettel-Speicher

    func testNoteStoreSavesAndReloads() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = NoteStore(directory: folder)
        XCTAssertTrue(store.notes.isEmpty)
        let older = Zettel(date: date(2026, 12, 13, 10), mode: .question, question: "Wecker?", photoCount: 0,
                           note: HelperNote(title: "Wecker stellen", shortAnswer: "So geht es."))
        let newer = Zettel(date: date(2026, 12, 14, 10), mode: .scam, question: "SMS", photoCount: 1,
                           note: HelperNote(mode: "scam", title: "Paket-SMS", shortAnswer: "Vorsicht.",
                                            scam: HelperNote.ScamPart(verdict: "caution", reasons: ["Link"], whatToDo: ["Löschen"])))
        store.add(older)
        store.add(newer)
        XCTAssertEqual(store.notes.map(\.id), [newer.id, older.id])
        XCTAssertEqual(store.latest(.question)?.id, older.id)
        XCTAssertEqual(store.latest()?.id, newer.id)

        let reloaded = NoteStore(directory: folder)
        XCTAssertEqual(reloaded.notes, store.notes)

        var simpler = older.note
        simpler.shortAnswer = "Ganz einfach."
        reloaded.replaceNote(id: older.id, with: simpler)
        XCTAssertEqual(NoteStore(directory: folder).note(id: older.id)?.note.shortAnswer, "Ganz einfach.")

        reloaded.delete(id: newer.id)
        XCTAssertEqual(NoteStore(directory: folder).notes.map(\.id), [older.id])

        reloaded.deleteAll()
        XCTAssertTrue(NoteStore(directory: folder).notes.isEmpty)
    }

    // MARK: Kontext für das Rezept

    func testContextForTextQuestion() {
        let request = AskRequest(mode: .question, text: "  Wie stelle ich den Wecker?  ", images: [])
        let context = Asker.context(for: request, style: .normal, now: date(2026, 12, 14, 10), region: "AT")
        XCTAssertEqual(context["mode"], "question")
        XCTAssertEqual(context["today"], "2026-12-14")
        XCTAssertEqual(context["country"], "AT")
        // Bei reinem Text setzt der Kern `description` selbst (AnalysisClient.analyze(text:)).
        XCTAssertNil(context["description"])
        XCTAssertNil(context["simpler"])
        XCTAssertNil(context["longer"])
    }

    func testContextForPhotoScamSimpler() {
        let request = AskRequest(mode: .scam, text: "Ist das echt?", images: [Data([0xFF, 0xD8])])
        let context = Asker.context(for: request, style: .simpler, now: date(2026, 12, 14, 10), region: nil)
        XCTAssertEqual(context["mode"], "scam")
        XCTAssertEqual(context["description"], "Ist das echt?")
        XCTAssertEqual(context["simpler"], "true")
        XCTAssertNil(context["country"])
        let longer = Asker.context(for: request, style: .longer, now: date(2026, 12, 14, 10), region: nil)
        XCTAssertEqual(longer["longer"], "true")
    }

    func testEmptyRequest() {
        XCTAssertTrue(AskRequest(mode: .question, text: "   \n", images: []).isEmpty)
        XCTAssertFalse(AskRequest(mode: .question, text: "", images: [Data([1])]).isEmpty)
    }

    func testFallbackTextUsesQuestionOrAnswer() {
        let note = HelperNote(title: "Titel", shortAnswer: "Antwort")
        XCTAssertEqual(Asker.fallbackText(for: Zettel(mode: .question, question: "Frage", photoCount: 0, note: note)), "Frage")
        XCTAssertEqual(Asker.fallbackText(for: Zettel(mode: .question, question: "", photoCount: 1, note: note)), "Titel. Antwort")
    }

    // MARK: Vertrauensperson, Sprache

    func testTrustedPersonLinks() {
        let person = TrustedPerson(name: "Anna", phone: "+43 660 123 45 67")
        XCTAssertTrue(person.isSet)
        XCTAssertEqual(person.digits, "+436601234567")
        XCTAssertEqual(person.callURL?.absoluteString, "tel:+436601234567")
        let url = person.messageURL(body: "Frage & Antwort")
        XCTAssertNotNil(url)
        XCTAssertTrue(url?.absoluteString.hasPrefix("sms:+436601234567&body=") ?? false)
        XCTAssertFalse(url?.absoluteString.contains(" ") ?? true)
        XCTAssertNil(TrustedPerson(name: "Anna", phone: "").messageURL(body: "x"))
    }

    func testLanguageResolution() {
        XCTAssertEqual(AppLanguageChoice.resolve(choice: .fr, preferred: ["de-AT"]), "fr")
        XCTAssertEqual(AppLanguageChoice.resolve(choice: .system, preferred: ["ja-JP", "pl-PL"]), "pl")
        XCTAssertEqual(AppLanguageChoice.resolve(choice: .system, preferred: ["ja-JP"]), "en")
    }

    func testShareTextContainsAnswerAndFooter() {
        let note = HelperNote(title: "Wecker stellen", shortAnswer: "Uhr-App öffnen.", steps: ["Wecker antippen", "Plus antippen"])
        let text = note.shareText(question: "Wecker?", intro: "Ich habe gefragt:", footer: "Kann sich irren.")
        XCTAssertTrue(text.hasPrefix("Ich habe gefragt:"))
        XCTAssertTrue(text.contains("1. Wecker antippen"))
        XCTAssertTrue(text.hasSuffix("Kann sich irren."))
    }

    func testOnboardingAnswersApply() {
        let defaults = freshDefaults()
        AppRecipe.apply(OnboardingAnswers(values: ["textSize": "largest", "readAloud": "no"]), defaults: defaults)
        XCTAssertEqual(defaults.string(forKey: Prefs.textSize), "largest")
        XCTAssertEqual(defaults.object(forKey: Prefs.readAloud) as? Bool, false)
    }

    // MARK: Meine Zettel: nach Tagen, Suche, Filter

    func testNotesGroupedByDayNewestFirst() {
        let note = HelperNote(title: "t", shortAnswer: "a")
        let a = Zettel(date: date(2026, 12, 14, 10, 12), mode: .question, question: "a", photoCount: 0, note: note)
        let b = Zettel(date: date(2026, 12, 14, 9, 30), mode: .question, question: "b", photoCount: 0, note: note)
        let c = Zettel(date: date(2026, 12, 13, 18, 4), mode: .scam, question: "c", photoCount: 1, note: note)
        let d = Zettel(date: date(2026, 12, 8, 11), mode: .question, question: "d", photoCount: 0, note: note)
        let groups = [d, b, c, a].groupedByDay(calendar: calendar)
        XCTAssertEqual(groups.count, 3)
        XCTAssertEqual(groups.map { $0.notes.map(\.question) }, [["a", "b"], ["c"], ["d"]])
        XCTAssertEqual(groups[0].day, calendar.startOfDay(for: a.date))
        XCTAssertTrue([Zettel]().groupedByDay(calendar: calendar).isEmpty)
    }

    func testNotesSearchAndCheckFilter() {
        let paket = Zettel(date: date(2026, 12, 13, 18), mode: .scam, question: "SMS Paket wartet", photoCount: 1,
                           note: HelperNote(mode: "scam", title: "SMS „Paket wartet“", shortAnswer: "Vorsicht."))
        let handy = Zettel(date: date(2026, 12, 14, 10), mode: .question, question: "Wie stelle ich mein Handy lauter?", photoCount: 0,
                           note: HelperNote(title: "Handy lauter stellen", shortAnswer: "Obere Taste drücken."))
        let all = [handy, paket]
        XCTAssertEqual(all.matching("", onlyChecks: false).count, 2)
        XCTAssertEqual(all.matching("  ", onlyChecks: true).map(\.id), [paket.id])
        // Groß-/Kleinschreibung und Umlaute egal, alle Wörter müssen vorkommen.
        XCTAssertEqual(all.matching("HANDY taste", onlyChecks: false).map(\.id), [handy.id])
        XCTAssertEqual(all.matching("drucken", onlyChecks: false).map(\.id), [handy.id])
        XCTAssertTrue(all.matching("handy", onlyChecks: true).isEmpty)
        XCTAssertTrue(all.matching("Wecker", onlyChecks: false).isEmpty)
    }

    // MARK: Profil: je zwei Knöpfe (Kleiner/Größer, Langsamer/Schneller)

    func testTextSizeSteps() {
        XCTAssertNil(TextSize.system.smaller)
        XCTAssertEqual(TextSize.system.larger, .large)
        XCTAssertEqual(TextSize.large.smaller, .system)
        XCTAssertEqual(TextSize.large.larger, .larger)
        XCTAssertEqual(TextSize.largest.smaller, .larger)
        XCTAssertNil(TextSize.largest.larger)
        XCTAssertEqual(Set(TextSize.ladder), Set(TextSize.allCases))
    }

    func testReadingRateSteps() {
        XCTAssertNil(ReadingRate.slow.slower)
        XCTAssertEqual(ReadingRate.slow.faster, .normal)
        XCTAssertEqual(ReadingRate.normal.slower, .slow)
        XCTAssertEqual(ReadingRate.normal.faster, .fast)
        XCTAssertNil(ReadingRate.fast.faster)
    }

    func testVerdictScaleShowsAllThreeLevels() {
        XCTAssertEqual(ScamVerdict.scale, [.caution, .unclear, .likelyHarmless])
        XCTAssertEqual(ScamVerdict.none.scaleLevel, .unclear)
        XCTAssertEqual(ScamVerdict.caution.scaleLevel, .caution)
    }

    // MARK: Schriften des Grundstils (Resources/Fonts, project.yml → UIAppFonts)

    func testBundledFontsAreRegistered() {
        for name in ["InclusiveSans-Regular", "InclusiveSans-Bold", "Arvo-Bold"] {
            XCTAssertNotNil(Bundle.main.url(forResource: name, withExtension: "ttf"), name)
            XCTAssertNotNil(UIFont(name: name, size: 17), "Schrift nicht geladen: \(name)")
        }
        XCTAssertTrue(Look.hasTextFont)
        XCTAssertTrue(Look.hasHeadFont)
    }
}
