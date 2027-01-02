import XCTest
import SwiftUI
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
         "scam":{"verdict":"none","reasons":[],"what_to_do":[]}}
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
        // Vorgelesen wird genau das, was auf dem Zettel steht.
        XCTAssertEqual(note.spokenParts(mode: .question).map(\.id), ["title", "answer.0", "answer.1", "careful", "step.0", "step.1", "step.2"] + (note.unsure.isEmpty ? [] : ["unsure"]))
    }

    func testSchemaSampleScamDecodes() throws {
        let json = """
        {"mode":"scam","title":"Hallo Mama, neue Nummer","short_answer":"Das ist eine bekannte Betrugsmasche.","steps":[],"more":"",
         "careful_topic":"money","ask_whom":"Ihr Kind unter der alten Nummer","unsure":"",
         "scam":{"verdict":"caution","reasons":["Unbekannte Nummer","Bitte um Geld"],"what_to_do":["Nicht antworten","Kind unter alter Nummer anrufen"]}}
        """
        let note = try JSONDecoder().decode(HelperNote.self, from: Data(json.utf8))
        XCTAssertEqual(note.askMode, .scam)
        XCTAssertEqual(note.verdict, .caution)
        XCTAssertEqual(note.scam.reasons.count, 2)
        XCTAssertEqual(note.scam.whatToDo, ["Nicht antworten", "Kind unter alter Nummer anrufen"])
        // Zuerst das Urteil, dann was zu tun ist, am Ende (seit N7) wen man bei Geld fragt.
        let parts = note.spokenParts(mode: .scam)
        XCTAssertEqual(parts.first?.id, "verdict")
        XCTAssertEqual(parts.dropLast().last?.id, "todo.1")
        XCTAssertEqual(parts.dropLast().last?.text, "2. Kind unter alter Nummer anrufen")
        XCTAssertEqual(parts.last?.id, "careful")
        XCTAssertEqual(parts.last?.text.contains("Ihr Kind unter der alten Nummer"), true)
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

    func testDemoNotesUseTheTextsOfTheApp() throws {
        for mode in [AskMode.question, .scam] {
            let note = DemoNotes.note(for: mode)
            XCTAssertEqual(note.askMode, mode)
            XCTAssertTrue(note.isUsable)
            XCTAssertFalse(note.title.hasPrefix("demo."), "Text fehlt")
            let data = try XCTUnwrap(DemoNotes.data(for: mode))
            XCTAssertEqual(try JSONDecoder().decode(HelperNote.self, from: data), note)
        }
        XCTAssertEqual(DemoNotes.note(for: .scam).verdict, .caution)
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
        XCTAssertEqual(context["emergency"], "112")
        // Bei reinem Text setzt `fetch` die `description`.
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

    // MARK: Schriften des Grundstils (Resources/Fonts, project.yml → UIAppFonts)

    func testDesignStandardColors() {
        // Grundstil v2 nach DESIGN_STANDARD: keine eingebetteten Schriften mehr, Systemschrift.
        for name in ["InclusiveSans-Regular", "Arvo-Bold"] {
            XCTAssertNil(Bundle.main.url(forResource: name, withExtension: "ttf"), name)
        }
        XCTAssertEqual(Look.radius, 20)
        XCTAssertEqual(Look.border, 1)
    }

    /// Ohne Fund steht das Urteil in Grau, nicht im Grün der App: Es ist keine Entwarnung.
    func testNoFindingIsNeutralNotGreen() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            UIColor(ScamVerdict.likelyHarmless.color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            XCTAssertLessThan(green, blue, "Kein Grünton")
            XCTAssertLessThan(blue - red, 0.12)
        }
    }

    // MARK: Sicherheit: Notruf, Krise, Links, Meldung

    func testEmergencyNumberFollowsTheCountry() {
        XCTAssertEqual(EmergencyNumber.number(region: "DE"), "112")
        XCTAssertEqual(EmergencyNumber.number(region: "us"), "911")
        XCTAssertEqual(EmergencyNumber.number(region: "GB"), "999")
        XCTAssertEqual(EmergencyNumber.number(region: "AU"), "000")
        XCTAssertEqual(EmergencyNumber.number(region: "CH"), "112")
        XCTAssertEqual(EmergencyNumber.number(region: "JP"), "119")
        // Nicht belegt: keine Nummer erfinden, sondern „örtlicher Notruf“.
        XCTAssertNil(EmergencyNumber.number(region: "IN"))
        XCTAssertNil(EmergencyNumber.number(region: nil))
        // k15: In Serbien ist 112 nicht der Notruf für den Rettungsdienst.
        XCTAssertNil(EmergencyNumber.number(region: "RS"))
    }

    /// Lauf 3, M1: Der feste Satz nennt in jeder Sprache Zahlen, Daten, Codes, Karten und die Nummer, die man schon kennt.
    func testFixedAdviceNamesDataCardsAndAKnownNumberInEveryLanguage() throws {
        let words: [String: [String]] = [
            "de": ["zahlen", "antippen", "Daten", "Codes", "Karten", "Nummer, die Sie schon kennen", "nicht der aus der Nachricht"],
            "en": ["Pay nothing", "tap nothing", "details", "codes", "cards", "number you already know", "not the one in the message"],
            "fr": ["payez rien", "touchez", "données", "codes", "carte", "numéro que vous connaissez déjà", "pas celui du message"],
            "es": ["pague nada", "toque nada", "datos", "códigos", "tarjetas", "número que ya conozca", "no al del mensaje"],
            "it": ["paghi nulla", "tocchi nulla", "dati", "codici", "carte", "numero che conosce già", "non a quello del messaggio"],
            "pt": ["pague nada", "toque em nada", "dados", "códigos", "cartões", "número que já conhece", "não o da mensagem"],
            "nl": ["Betaal niets", "tik nergens op", "gegevens", "codes", "passen", "nummer dat u al kent", "niet dat uit het bericht"],
            "pl": ["nie płacić", "nie dotykać", "danych", "kodów", "karty", "numer, który już Państwo znają", "nie ten z wiadomości"]
        ]
        XCTAssertEqual(words.count, 8)
        for (language, parts) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "scam.fixed", value: nil, table: nil)
            for part in parts { XCTAssertTrue(text.contains(part), "\(language): \(part)") }
        }
    }

    func testCrisisLines() {
        XCTAssertEqual(CrisisLine.line(region: "DE", languageCode: "de")?.dialURL?.absoluteString, "tel:116123")
        XCTAssertEqual(CrisisLine.line(region: "AT", languageCode: "de")?.display, "142")
        XCTAssertEqual(CrisisLine.line(region: "BE", languageCode: "nl")?.display, "1813")
        XCTAssertEqual(CrisisLine.line(region: "BE", languageCode: "fr")?.display, "0800 32 123")
        XCTAssertEqual(CrisisLine.line(region: "IT", languageCode: "it")?.hours, 9...24)
        XCTAssertEqual(CrisisLine.line(region: "IT", languageCode: "it")?.text.contains("24"), true)
        XCTAssertNil(CrisisLine.line(region: "DE", languageCode: "de")?.hours)
        // k17: Zeile auf Zustimmung, Warteseite und Antwort; eingeschränkte Stunden stehen dabei.
        XCTAssertEqual(CrisisLine.line(region: "DE", languageCode: "de")?.needText, T("need.crisis", "116 123"))
        XCTAssertEqual(CrisisLine.line(region: "IT", languageCode: "it")?.needText.contains("24"), true)
        XCTAssertNil(CrisisLine.line(region: "JP", languageCode: "en"))
        XCTAssertNil(CrisisLine.line(region: nil, languageCode: "de"))
    }

    func testCrisisCheckFindsClearWordsOnly() {
        for text in ["Ich will nicht mehr leben", "Ich möchte sterben", "Ich mag nicht mehr leben", "Ich nehme mir das Leben", "Ich möchte nicht mehr aufwachen",
                     "I don't want to wake up", "Je ne veux plus vivre", "Non voglio più vivere", "Quero morrer", "Ik wil niet meer leven", "Nie chcę żyć", "I want to\nkill  myself", "Je veux mourir", "Chcę umrzeć", "No quiero vivir"] {
            XCTAssertTrue(CrisisCheck.matches(text), text)
        }
        for text in ["Wie stelle ich den Wecker?", "Wie lange leben Katzen?", "Was kostet eine Todesanzeige?", ""] {
            XCTAssertFalse(CrisisCheck.matches(text), text)
        }
    }

    func testLinksAreRemovedBeforeSharing() {
        let cleaned = LinkCleaner.removingLinks(from: "Zahlen Sie auf https://paket-gebuehr.example/x jetzt", replacement: "[weg]")
        XCTAssertEqual(cleaned, "Zahlen Sie auf [weg] jetzt")
        XCTAssertEqual(LinkCleaner.removingLinks(from: "Kein Link", replacement: "[weg]"), "Kein Link")
        let note = HelperNote(mode: "scam", title: "Paket", shortAnswer: "Betrug.",
                              scam: HelperNote.ScamPart(verdict: "caution", reasons: ["Link"], whatToDo: ["Nicht antippen"]))
        let text = note.shareText(question: "https://paket-gebuehr.example/x", mode: .scam, intro: "I", footer: "F")
        XCTAssertFalse(text.contains("paket-gebuehr"))
        XCTAssertTrue(text.contains(ScamWords.title(.caution)))
        XCTAssertTrue(text.contains("1. Nicht antippen"))
    }

    func testReportOnlyContainsWhatTheUserWantsToSend() throws {
        let zettel = Zettel(mode: .question, question: "Geheime Frage", photoCount: 1, note: HelperNote(title: "Titel", shortAnswer: "Antwort"))
        let full = AnswerReport.text(zettel: zettel, reason: .dangerous, includesNote: true, version: "1.0")
        XCTAssertTrue(full.contains("Geheime Frage"))
        XCTAssertTrue(full.contains(AnswerReport.Reason.dangerous.title))
        let short = AnswerReport.text(zettel: zettel, reason: .wrong, includesNote: false, version: "1.0")
        XCTAssertFalse(short.contains("Geheime Frage"))
        XCTAssertFalse(short.contains("Antwort\n"))
        let url = try XCTUnwrap(AnswerReport.mailURL(address: "hilfe@example.com", subject: "A & B", body: "1 + 1\nZeile"))
        XCTAssertTrue(url.absoluteString.hasPrefix("mailto:hilfe@example.com?"))
        XCTAssertTrue(url.absoluteString.contains("%2B"))
        XCTAssertFalse(url.absoluteString.contains(" "))
    }

    // MARK: Neue Fassungen, Speicher, Sprechen

    func testNewVersionNeverSoftensTheVerdict() {
        let strict = HelperNote(mode: "scam", title: "alt", shortAnswer: "a", scam: HelperNote.ScamPart(verdict: "caution", reasons: ["r"]))
        let mild = HelperNote(mode: "scam", title: "neu", shortAnswer: "b", scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        XCTAssertEqual(mild.keepingStricterVerdict(than: strict).verdict, .caution)
        XCTAssertEqual(mild.keepingStricterVerdict(than: strict).title, "alt")
        XCTAssertEqual(strict.keepingStricterVerdict(than: mild), strict)
    }

    func testOldPhotoNoteSendsPreviousAnswer() {
        let note = HelperNote(title: "Fernseher", shortAnswer: "Kein Signal.", steps: ["Taste drücken"])
        let photo = Asker.requestFromNote(Zettel(mode: .question, question: "Was ist das?", photoCount: 1, note: note))
        XCTAssertEqual(photo.previousAnswer?.contains("Taste drücken"), true)
        XCTAssertNotNil(Asker.context(for: photo, style: .simpler, now: date(2026, 12, 14, 10), region: "DE")["previous_result"])
        XCTAssertNil(Asker.requestFromNote(Zettel(mode: .question, question: "Wecker?", photoCount: 0, note: note)).previousAnswer)
        XCTAssertLessThanOrEqual(HelperNote(title: String(repeating: "x", count: 5000), shortAnswer: "").summary(mode: .question).count, 1900)
    }

    func testTooLongTextIsNotCutSilently() {
        XCTAssertFalse(AskRequest(mode: .scam, text: String(repeating: "a", count: 3000), images: []).isTooLong)
        XCTAssertTrue(AskRequest(mode: .scam, text: String(repeating: "a", count: 3001), images: []).isTooLong)
    }

    func testPreviousVersionComesBack() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = NoteStore(directory: folder)
        let zettel = Zettel(date: date(2026, 12, 14, 10), mode: .question, question: "q", photoCount: 0, note: HelperNote(title: "alt", shortAnswer: "a"))
        store.add(zettel)
        store.replaceNote(id: zettel.id, with: HelperNote(title: "neu", shortAnswer: "b"))
        store.swapWithPrevious(id: zettel.id)
        XCTAssertEqual(NoteStore(directory: folder).note(id: zettel.id)?.note.title, "alt")
        store.swapWithPrevious(id: zettel.id)
        XCTAssertEqual(store.note(id: zettel.id)?.note.title, "neu")
    }

    func testDamagedEntryDoesNotTakeOthersWithIt() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = NoteStore(directory: folder)
        let zettel = Zettel(date: date(2026, 12, 14, 10), mode: .question, question: "gut", photoCount: 0, note: HelperNote(title: "t", shortAnswer: "a"))
        store.add(zettel)
        let inner = folder.appendingPathComponent("Nachgefragt", isDirectory: true)
        let file = inner.appendingPathComponent("zettel.json")
        let good = try String(contentsOf: file, encoding: .utf8)
        try Data(("[{\"kaputt\":1}," + String(good.dropFirst())).utf8).write(to: file)
        let reloaded = NoteStore(directory: folder)
        XCTAssertEqual(reloaded.notes.map(\.id), [zettel.id])
        let kept = inner.appendingPathComponent("zettel-beschaedigt.json")
        XCTAssertTrue(FileManager.default.fileExists(atPath: kept.path))
        reloaded.deleteAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: kept.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    /// Die Kopie des beschädigten Stands geht nicht (Speicher voll): Dann wird das Original nicht überschrieben.
    func testDamagedFileIsNotOverwrittenWithoutCopy() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let inner = folder.appendingPathComponent("Nachgefragt", isDirectory: true)
        // Ein Ordner, wo die Kopie hingehört: Sie lässt sich nicht schreiben.
        let copy = inner.appendingPathComponent("zettel-beschaedigt.json")
        try FileManager.default.createDirectory(at: copy.appendingPathComponent("x"), withIntermediateDirectories: true)
        let file = inner.appendingPathComponent("zettel.json")
        try Data("kaputt".utf8).write(to: file)
        let store = NoteStore(directory: folder)
        store.add(Zettel(date: date(2026, 12, 14, 10), mode: .question, question: "q", photoCount: 0, note: HelperNote(title: "t", shortAnswer: "a")))
        XCTAssertTrue(store.saveFailed)
        XCTAssertEqual(store.notes.count, 1)
        XCTAssertEqual(try Data(contentsOf: file), Data("kaputt".utf8))
        // Wieder möglich: erst die Kopie, dann das Neue.
        try FileManager.default.removeItem(at: copy)
        store.add(Zettel(date: date(2026, 12, 14, 11), mode: .question, question: "r", photoCount: 0, note: HelperNote(title: "t", shortAnswer: "a")))
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(try Data(contentsOf: copy), Data("kaputt".utf8))
        XCTAssertEqual(NoteStore(directory: folder).notes.count, 2)
    }

    func testFailedDeleteIsNotShownAsDeleted() throws {
        let folder = try tempFolder()
        let inner = folder.appendingPathComponent("Nachgefragt", isDirectory: true)
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: inner.path)
            try? FileManager.default.removeItem(at: folder)
        }
        let store = NoteStore(directory: folder)
        store.add(Zettel(date: date(2026, 12, 14, 10), mode: .question, question: "q", photoCount: 0, note: HelperNote(title: "t", shortAnswer: "a")))
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: inner.path)
        store.deleteAll()
        XCTAssertTrue(store.deleteFailed)
        XCTAssertEqual(store.notes.count, 1)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: inner.path)
        store.deleteAll()
        XCTAssertFalse(store.deleteFailed)
        XCTAssertTrue(store.notes.isEmpty)
    }

    /// Die App hebt keine KI-Antwort auf, und das Datenblatt nennt die Geräte-Kennung.
    func testAnswersAreNeverReusedAndDeviceIDIsDeclared() throws {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertTrue(types.contains { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        // „Betrug?“ schickt Nachrichten, die jemand bekommen hat.
        XCTAssertTrue(types.contains { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeEmailsOrTextMessages" })
    }

    func testAnswerCopiesAreDeleted() throws {
        let folder = try tempFolder()
        try Data("x".utf8).write(to: folder.appendingPathComponent("antwort.json"))
        AnswerCopies.clear(in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }

    /// Hilfeblatt: Kein Schritt geht verloren, und nirgends rät die App, die Nachricht zu löschen.
    func testAftermathKeepsEveryStep() {
        let every = (1...5).map { "after.step\($0)" }
        XCTAssertEqual(Aftermath.all.steps, every)
        XCTAssertEqual(Set(Aftermath.answers.flatMap(\.steps)), Set(every), "Jeder Schritt gehört zu mindestens einer Antwort")
        XCTAssertEqual(Aftermath.answers.count, 4)
        for answer in Aftermath.answers {
            XCTAssertTrue(answer.steps.contains("after.step2"), "Beweise sichern gilt immer: \(answer)")
            XCTAssertFalse(answer.title.hasPrefix("after."), "Text fehlt: \(answer)")
        }
        XCTAssertEqual(Aftermath.money.steps.first, "after.step1", "Bei Geld zuerst die Bank")
        XCTAssertFalse(Aftermath.click.needsBlocking)
        // Kurz und ausführlich: gleiche Zahl und Reihenfolge, kein fehlender Text; „Alle Schritte“ immer im ganzen Wortlaut.
        for answer in Aftermath.answers {
            let short = answer.lines(isDetailed: false)
            XCTAssertEqual(short.count, answer.steps.count)
            XCTAssertFalse(short.contains { $0.hasPrefix("after.") }, "Text fehlt: \(answer)")
            XCTAssertEqual(answer.lines(isDetailed: true), answer.steps.map { T($0) })
        }
        XCTAssertEqual(Aftermath.all.lines(isDetailed: false), Aftermath.all.steps.map { T($0) })
    }

    /// Die Schnur zum Haken bleibt hinter der Aussparung, bis sie unter der Statusleiste ist, und läuft nie durch die Überschrift.
    @MainActor
    func testHookCordStaysOutOfTheStatusBar() {
        for width in [335.0, 350.0, 362.0, 400.0] as [CGFloat] {
            let points = HookOnCord.points(width: width, entersCentered: true)
            let inBar = points.filter { $0.y <= 494 - 20 }
            XCTAssertEqual(inBar.count, 3)
            XCTAssertTrue(inBar.allSatisfy { $0.x == width / 2 + 38 })
            XCTAssertLessThanOrEqual(width - HookOnCord.textMargin(width: width, entersCentered: true), width / 2 + 52)
        }
    }

    func testTranscriptKeepsWordsAfterAPause() {
        var collector = TranscriptCollector()
        collector.add("Wie stelle")
        collector.add("Wie stelle ich den Wecker")
        collector.add("")
        collector.add("auf")
        collector.add("auf sieben Uhr")
        XCTAssertEqual(collector.text, "Wie stelle ich den Wecker auf sieben Uhr")
        // Liefert das Endergebnis wieder alles, steht nichts doppelt da.
        collector.add("Wie stelle ich den Wecker auf sieben Uhr")
        XCTAssertEqual(collector.text, "Wie stelle ich den Wecker auf sieben Uhr")
    }

    func testInternationalNumberWithZeroInBrackets() {
        XCTAssertEqual(TrustedPerson(name: "A", phone: "+49 (0)30 123456").digits, "+4930123456")
        XCTAssertFalse(TrustedPerson(name: "A", phone: "12").isSet)
    }

    // MARK: Schrift, Texte des Kerns, Bezahlseite, Sprache

    func testTextIsNeverSmallerThanOnThePhone() {
        XCTAssertEqual(TextSizeModifier.resolved(.large, phone: .medium), .xxxLarge)
        XCTAssertEqual(TextSizeModifier.resolved(.large, phone: .accessibility5), .accessibility5)
        XCTAssertEqual(TextSizeModifier.resolved(.system, phone: .small), .small)
    }

    func testCoreTextsExistInAllLanguages() throws {
        for code in AppLanguageChoice.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in AppRecipe.coreKeys {
                XCTAssertNotEqual(bundle.localizedString(forKey: "core.\(key)", value: nil, table: nil), "core.\(key)", "\(code) \(key)")
            }
        }
    }

    func testPaywallSellsOnlyWhatPremiumAdds() {
        let content = AppRecipe.makePaywall()
        XCTAssertEqual(content.benefits.count, 1)
        XCTAssertTrue(content.headline.contains(String(DailyAllowance.premiumPerDay)))
        // Der Vergleich steht als Perlenschnur auf der eigenen Seite (`KlariloPaywall`), nicht als Balken des Kerns.
        XCTAssertTrue(content.bars.isEmpty)
        XCTAssertTrue(content.freeNote?.contains(String(DailyAllowance.freePerDay)) ?? false)
    }

    @MainActor
    func testPaywallTermsNameAmountAndDay() {
        let now = date(2026, 12, 25, 12)
        let year = KlariloPaywall.Offer(id: "y", isYearly: true, price: "39,99 €", trialDays: 7)
        XCTAssertTrue(year.terms(now: now).contains("39,99 €"))
        XCTAssertTrue(year.renewalLine.contains("39,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(year.renewalLine, T("paywall.renewsLine"))
        XCTAssertTrue(year.terms(now: now).contains("2027"), "Tag der ersten Abbuchung")
        XCTAssertTrue(year.button.contains("7"))
        let month = KlariloPaywall.Offer(id: "m", isYearly: false, price: "4,99 €", trialDays: 0)
        XCTAssertTrue(month.terms(now: now).contains("4,99 €"))
        XCTAssertFalse(month.terms(now: now).contains("2027"))
        XCTAssertEqual(month.trial, T("pw.trial.none"))
        XCTAssertFalse(KlariloPaywall.freeDays(1).contains("%"))
        XCTAssertNotEqual(KlariloPaywall.freeDays(1), KlariloPaywall.freeDays(7))
    }

    func testLanguageResetGoesBackToThePhone() {
        let defaults = freshDefaults()
        AppLanguageChoice.apply(.pl, defaults: defaults)
        XCTAssertEqual(defaults.string(forKey: AppLanguageChoice.storageKey), "pl")
        AppLanguageChoice.reset(defaults: defaults)
        XCTAssertNil(defaults.string(forKey: AppLanguageChoice.storageKey))
    }

    @MainActor
    func testDeletingEverythingClearsTheSession() {
        let asker = Asker(allowance: DailyAllowance(defaults: freshDefaults(), calendar: calendar))
        asker.askPhotos = [UIImage()]
        asker.errorMessage = "x"
        asker.path = [.profile]
        asker.unreadNote = UUID()
        asker.forgetSession()
        XCTAssertTrue(asker.askPhotos.isEmpty)
        XCTAssertNil(asker.errorMessage)
        XCTAssertNil(asker.unreadNote)
        XCTAssertTrue(asker.path.isEmpty)
        XCTAssertFalse(asker.isWorking)
    }

    // MARK: Spitzenplan 30.12.2026

    func testShownDatesStayGregorianInSaudiRegion() {
        let style = Date.shownStyle(locale: Locale(identifier: "de_SA"))
        XCTAssertEqual(style.calendar.identifier, .gregorian)
        let text = date(2026, 12, 14, 12).formatted(style.day().month(.wide).year())
        XCTAssertTrue(text.contains("2026"), text)
        XCTAssertTrue(text.contains("Dez"), text)
    }

    func testSearchFindsTheTitleTheListShows() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = NoteStore(directory: folder)
        // Ohne Fund ersetzt die App den Titel der KI durch ihren eigenen; danach muss die Suche finden.
        let note = HelperNote(mode: "scam", title: "Termin beim Friseur", shortAnswer: "Nur ein Termin.",
                              scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        store.add(Zettel(date: date(2026, 12, 14, 10), mode: .scam, question: "Ihr Termin ist am Freitag.", photoCount: 0, note: note))
        let title = try XCTUnwrap(store.notes.first.map { store.shown($0).note.title })
        XCTAssertNotEqual(title, "Termin beim Friseur")
        XCTAssertEqual(store.matching(title, onlyChecks: false).count, 1)
    }

    func testPastingKeepsWhatWasTyped() {
        XCTAssertEqual(ScamView.pasted("Bitte zahlen", into: "Gestern kam:"), "Gestern kam: Bitte zahlen")
        XCTAssertEqual(ScamView.pasted("Bitte zahlen", into: "  "), "Bitte zahlen")
    }

    func testDeletedAnswerComesBackToItsPlace() throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = NoteStore(directory: folder)
        for day in 12...14 {
            store.add(Zettel(date: date(2026, 12, day, 10), mode: .question, question: "Frage \(day)", photoCount: 0,
                             note: HelperNote(title: "Titel \(day)", shortAnswer: "Antwort")))
        }
        let before = store.notes
        store.delete(id: before[1].id)
        XCTAssertEqual(store.lastDeleted, before[1])
        XCTAssertEqual(NoteStore(directory: folder).notes.count, 2)
        store.undoDelete()
        XCTAssertEqual(store.notes, before)
        XCTAssertNil(store.lastDeleted)
        XCTAssertEqual(NoteStore(directory: folder).notes, before)

        store.delete(id: before[0].id)
        store.deleteAll()
        store.undoDelete()
        XCTAssertTrue(store.notes.isEmpty, "Nach „Alles löschen“ kommt nichts zurück")
    }

    // MARK: Die Schnur

    func testCordCrossesItselfAndAlternates() {
        // Eine Schlinge: Die Schnur kreuzt sich genau einmal, oben liegt der erste Strang.
        let loop = CordTrack(
            through: [(0, 100), (60, 100), (110, 70), (70, 20), (30, 70), (90, 130), (160, 140)].map { CGPoint(x: CGFloat($0.0), y: CGFloat($0.1)) },
            width: 8
        )
        XCTAssertEqual(loop.crossings.count, 1)
        XCTAssertGreaterThan(loop.crossings.first?.reach ?? 0, 0)
        XCTAssertTrue(CordTrack(through: [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 100), CGPoint(x: 0, y: 200)], width: 8).crossings.isEmpty)
    }

    func testEveryHeardWordMakesALoop() {
        XCTAssertTrue(ListeningCord.heights([]).isEmpty)
        let heights = ListeningCord.heights(["Was", "bedeutet"])
        XCTAssertEqual(heights.count, 2)
        XCTAssertLessThan(heights[0], heights[1])
        // Bei langen Fragen bleiben die letzten Wörter.
        XCTAssertEqual(ListeningCord.heights(Array(repeating: "wort", count: 30)).count, ListeningCord.maxLoops)
        let points = ListeningCord.points(heights: heights, in: CGSize(width: 390, height: 156))
        XCTAssertTrue(points.allSatisfy { $0.y >= 0 && $0.y <= 156 })
    }

    // MARK: Grenze in Zahlen, Bitte nachprüfen

    func testLimitLineCountsDownAndNamesBothLimits() {
        let allowance = DailyAllowance(defaults: freshDefaults(), calendar: calendar)
        let day = date(2026, 12, 14, 10)
        for expected in stride(from: DailyAllowance.freePerDay, through: 0, by: -1) {
            XCTAssertEqual(allowance.left(premium: false, on: day), expected)
            XCTAssertEqual(allowance.canAsk(premium: false, on: day), expected > 0)
            let line = AskView.freeLimitText(expected)
            XCTAssertTrue(line.hasPrefix(AskView.freeLeftText(expected)))
            XCTAssertTrue(line.contains(String(DailyAllowance.premiumPerDay)))
            allowance.record(on: day)
        }
        XCTAssertTrue(AskView.premiumLimitText(7).contains("7"))
        XCTAssertTrue(AskView.premiumLimitText(7).contains(String(DailyAllowance.premiumPerDay)))
    }

    func testCheckHintForHealthMoneyLawAndCurrentMatters() {
        let asked: [(String, CarefulTopic)] = [
            ("Darf ich zwei Tabletten nehmen?", .health), ("Mein Blutdruck ist hoch", .health), ("Was hilft gegen Schmerzen?", .health),
            ("Wann soll ich zum Arzt?", .health), ("Ist diese Impfung nötig?", .health),
            ("Wie hoch sind die Zinsen?", .money), ("Muss ich Steuern zahlen?", .money), ("Lohnt sich diese Aktie?", .money),
            ("Wie viel Rente bekomme ich?", .money), ("Brauche ich diese Versicherung?", .money),
            ("Wie schreibe ich ein Testament?", .law), ("Darf er den Mietvertrag kündigen?", .law), ("Wer kann erben?", .law),
            ("Ich habe eine Mahnung bekommen", .law), ("Brauche ich eine Vollmacht?", .law),
            ("Wie wird das Wetter?", .current), ("Was ist derzeit neu?", .current), ("Wie sind die Öffnungszeiten?", .current),
            ("Wo finde ich den Fahrplan?", .current), ("Was ist aktuell los?", .current)
        ]
        for (question, topic) in asked {
            XCTAssertEqual(CheckHint.topic(for: question, language: "de"), topic, question)
        }
        let everyday = ["Wie koche ich Erbsen?", "Wie stelle ich den Wecker?", "Wie pflanze ich Tomaten?", "Was reimt sich auf Haus?",
                        "Wie mache ich den Text am Telefon größer?"]
        for question in everyday {
            XCTAssertNil(CheckHint.topic(for: question, language: "de"), question)
        }
    }

    func testCheckHintNeverReplacesTheTopicOfTheAnswer() {
        let plain = HelperNote(title: "t", shortAnswer: "a")
        let marked = plain.markingCheckTopic(for: "Wie wird das Wetter?", language: "de")
        XCTAssertEqual(marked.topic, .current)
        XCTAssertFalse(marked.shownAskWhom.isEmpty)
        let health = HelperNote(title: "t", shortAnswer: "a", carefulTopic: "health")
        XCTAssertEqual(health.markingCheckTopic(for: "Wie wird das Wetter?", language: "de"), health)
    }

    // MARK: Gratis-Zeile, Herkunft, Reihenfolge, Beispiele

    func testFreeLineHasSingularAndZero() {
        XCTAssertTrue(AskView.freeLeftText(3).contains("3"))
        XCTAssertEqual(AskView.freeLeftText(1), T("ask.freeLeft.one"))
        XCTAssertEqual(AskView.freeLeftText(0), T("ask.freeLeft.none"))
    }

    func testMessageSourceIsKeptAndOptional() throws {
        let note = HelperNote(mode: "scam", title: "t", shortAnswer: "a", scam: HelperNote.ScamPart(verdict: "caution"))
        let call = Zettel(mode: .scam, question: "q", photoCount: 0, note: note, source: .call)
        let data = try JSONEncoder().encode(call)
        XCTAssertEqual(try JSONDecoder().decode(Zettel.self, from: data).source, .call)
        XCTAssertEqual(ScamWords.caption(.caution, source: .call), T("hook.call"))
        XCTAssertEqual(ScamWords.caption(.caution, source: .photo), T("hook.message"))
        // Nur bei „Vorsicht“ hat die Nachricht einen Haken.
        XCTAssertEqual(ScamWords.caption(.likelyHarmless, source: nil), T("source.message"))
        // Ältere Antworten haben das Feld nicht.
        var old = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        old["source"] = nil
        XCTAssertNil(try JSONDecoder().decode(Zettel.self, from: JSONSerialization.data(withJSONObject: old)).source)
    }

    func testScamReadsTheMostImportantAdviceFirst() {
        let note = HelperNote(mode: "scam", title: "Titel", shortAnswer: "Betrug.",
                              scam: HelperNote.ScamPart(verdict: "caution", reasons: ["Grund"], whatToDo: ["Löschen", "Anrufen"]))
        XCTAssertEqual(note.spokenParts(mode: .scam).map(\.id), ["verdict", "title", "fixed", "todo.0", "answer.0", "reason.0", "todo.1"])
    }

    @MainActor
    func testSamplesCoverTodayAndYesterday() {
        let samples = ScreenshotSupport.samples(now: date(2026, 12, 25, 12), calendar: calendar)
        XCTAssertEqual(samples.count, 5)
        XCTAssertEqual(samples.groupedByDay(calendar: calendar).map(\.notes.count), [2, 3])
        XCTAssertFalse(samples.contains { $0.note.title.hasPrefix("demo.") || $0.question.hasPrefix("demo.") })
        XCTAssertEqual(samples.first?.note.verdict, .caution)
    }

    func testSpeechNoticeOnlyWhenNeeded() async {
        await MainActor.run {
            XCTAssertFalse(SpeechInput().needsNotice)
            XCTAssertFalse(SpeechInput().isBusy)
        }
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }

    /// In größter Schrift steht der feste Rat Satz für Satz auf der Bezahlseite, ohne ein Wort zu verlieren.
    func testPaywallKeepsTheWholeAdvice() {
        XCTAssertEqual(KlariloPaywall.advice(.scam).joined(separator: " "), T("scam.fixed"))
        XCTAssertGreaterThan(KlariloPaywall.advice(.scam).count, 1)
        XCTAssertEqual(KlariloPaywall.advice(.question).first, T("ask.fraudHint"))
    }

    // MARK: Ergebnis des Betrugs-Checks: Urteil zuerst, drei nummerierte Schritte

    /// In jeder Sprache ergibt der feste Rat genau drei Schritte, und kein Wort geht verloren.
    func testFixedAdviceIsThreeStepsInEveryLanguage() throws {
        for language in AppLanguageChoice.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "scam.fixed", value: nil, table: nil)
            let steps = PlainText.sentencesWithMarks(text)
            XCTAssertEqual(steps.count, 3, language)
            XCTAssertEqual(steps.joined(separator: " "), text, language)
        }
        XCTAssertEqual(FixedSteps.items, KlariloPaywall.advice(.scam))
    }

    /// Ohne Fund steht unter dem Urteil keine zweite Überschrift, also wird auch keine vorgelesen. Der Rest bleibt.
    func testNoFindingIsReadWithoutASecondHeadline() {
        let note = HelperNote(mode: "scam", title: "Titel", shortAnswer: "Satz.", scam: HelperNote.ScamPart(verdict: "likely_harmless"))
        XCTAssertEqual(note.spokenParts(mode: .scam).map(\.id), ["verdict", "fixed", "answer.0"])
        XCTAssertEqual(note.spokenParts(mode: .scam).first?.text.contains(T("stamp.harmless.sub")), true)
        let unclear = HelperNote(mode: "scam", title: "Titel", shortAnswer: "Satz.", scam: HelperNote.ScamPart(verdict: "unclear"))
        XCTAssertTrue(unclear.spokenParts(mode: .scam).contains { $0.id == "title" })
    }

    /// Kein Ergebnis des Betrugs-Checks trägt die Akzentfarbe: Grün hieße „sicher“.
    func testVerdictIsNeverGreen() {
        for verdict in [ScamVerdict.caution, .unclear, .likelyHarmless, .none] {
            XCTAssertNotEqual(verdict.color, Look.accent)
            XCTAssertNotEqual(verdict.color, Look.accentText)
        }
        XCTAssertEqual(ScamVerdict.likelyHarmless.color, Look.harmless)
        XCTAssertEqual(ScamVerdict.likelyHarmless.cordTone.body, CordTone.gray.body)
        XCTAssertEqual(ScamVerdict.caution.cordTone.body, CordTone.red.body)
        XCTAssertEqual(ScamVerdict.unclear.cordTone.body, CordTone.amber.body)
    }

    /// Kurze Nachrichten stehen ganz da, lange erst nach einem Tipp.
    func testShortMessagesAreShownWhole() {
        XCTAssertTrue(MessageCard.isShort(""))
        XCTAssertTrue(MessageCard.isShort(T("demo.call.question")))
        XCTAssertTrue(MessageCard.isShort(String(repeating: "a", count: MessageCard.shortLength)))
        XCTAssertFalse(MessageCard.isShort(String(repeating: "a", count: MessageCard.shortLength + 1)))
        XCTAssertFalse(MessageCard.isShort("a\nb\nc\nd"))
    }

    /// „Kein klares Zeichen“ sieht nie wie „Vorsicht“ aus: keine Schnur an den Schritten. Alle anderen Urteile behalten sie.
    func testOnlyNoFindingHasNoCord() {
        XCTAssertFalse(ScamVerdict.likelyHarmless.hasCord)
        for verdict in [ScamVerdict.caution, .unclear, .none] { XCTAssertTrue(verdict.hasCord) }
    }

    /// Schlanke feste Zeile auf iPhone SE und mini, der volle Fuß auf hohen Bildschirmen (Höhe ohne Statusleiste).
    @MainActor
    func testLowScreensGetTheSlimFoot() {
        XCTAssertTrue(NoteScreen.isLow(647))
        XCTAssertTrue(NoteScreen.isLow(728))
        XCTAssertFalse(NoteScreen.isLow(763))
        XCTAssertFalse(NoteScreen.isLow(818))
    }

    /// iPhone Air auf Polnisch: „Przeczytaj na głos“ und der Notruf passen nicht nebeneinander, also die schlanke Zeile statt zweier Zeilen über dem Anruf.
    @MainActor
    func testLongWordsGetTheSlimFootToo() {
        XCTAssertTrue(NoteScreen.stacksFoot(width: 420, words: ["Przeczytaj na głos"], typeSize: .xxxLarge))
        XCTAssertFalse(NoteScreen.stacksFoot(width: 420, words: ["Vorlesen", "Pause", "Weiterlesen"], typeSize: .xxxLarge))
        XCTAssertFalse(NoteScreen.stacksFoot(width: 402, words: ["Vorlesen", "Pause", "Weiterlesen"], typeSize: .large))
        XCTAssertTrue(NoteScreen.stacksFoot(width: 300, words: ["Vorlesen", "Weiterlesen"], typeSize: .xxxLarge), "schmal gilt dasselbe")
    }

    // MARK: Neue Gestaltung (`LookVariant.bold`): Urteil, Nachricht und Grund als ein Block

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Prefs.all.contains(LookVariant.storageKey), "„Alle Daten löschen“ setzt auch die Gestaltung zurück")
    }

    @MainActor
    func testResultFitFollowsTheScreenHeight() {
        XCTAssertEqual(ResultFit.of(647), .low)
        XCTAssertEqual(ResultFit.of(728), .low)
        XCTAssertEqual(ResultFit.of(763), .compact)
        XCTAssertEqual(ResultFit.of(778), .compact)
        XCTAssertEqual(ResultFit.of(810), .roomy)
    }

    /// Die drei Regeln gehen vor: Auf dem iPhone SE beginnt die Nachricht darunter, auf hohen Bildschirmen steht bei „Vorsicht“ auch der Grund da.
    @MainActor
    func testFirstScreenTakesWhatFitsBesideTheRules() {
        func plan(_ width: CGFloat, _ viewport: CGFloat, _ fit: ResultFit, reason: String? = nil, message: String = "Ihr Paket wartet, bitte Gebühr zahlen") -> ResultPlan {
            let content = ResultPlan.Content(
                subtitle: "Das sieht nach Betrug aus.", message: message, reason: reason,
                steps: [
                    "Nichts zahlen, nichts antippen.", "Keine Daten, Codes oder Karten herausgeben.",
                    "Rufen Sie selbst an: unter einer Nummer, die Sie schon kennen, nicht der aus der Nachricht."
                ],
                verdictHeight: 64
            )
            return ResultPlan.of(content, width: width, viewport: viewport, fit: fit, typeSize: .xxxLarge)
        }
        let reason = "Eine kleine Gebühr soll schnell über einen Link bezahlt werden."
        XCTAssertEqual(plan(335, 465, .low, reason: reason), .line, "auf dem SE wenigstens eine Zeile der Nachricht")
        XCTAssertEqual(plan(335, 540, .low, reason: reason), .message, "passt die Karte neben die Schritte, rutscht nur „Mehr dazu lesen“ darunter")
        XCTAssertEqual(plan(335, 380, .low, reason: reason), .rules, "die Schritte gehen vor")
        XCTAssertTrue(ResultPlan.line.cardIsBelow, "die ganze Nachricht folgt darunter")
        XCTAssertFalse(ResultPlan.message.cardIsBelow)
        XCTAssertEqual(plan(380, 610, .roomy, reason: reason), .messageAndReason)
        XCTAssertEqual(plan(380, 610, .roomy), .message, "ohne Grund nie eine leere Zeile")
        XCTAssertEqual(plan(380, 610, .roomy, reason: String(repeating: "lang ", count: 80)), .message, "ein langer Grund steht erst darunter")
        XCTAssertEqual(plan(380, 300, .roomy, reason: reason), .rules)
        XCTAssertGreaterThanOrEqual(ResultFit.low.callHeight, 44)
    }

    /// „Kein klares Zeichen“: Die Nachricht steht ganz auf ihrer Karte; auf dem SE ohne Karte, in höchstens drei Zeilen. Nie geht ein Schritt dafür verloren.
    @MainActor
    func testHarmlessShowsTheWholeMessage() {
        let content = ResultPlan.Content(
            subtitle: "Es kann trotzdem Betrug sein.", message: "Die Arztpraxis hat angerufen und meinen Termin auf Donnerstag verschoben.",
            reason: nil,
            steps: [
                "Nachfragen: unter einer Nummer, die Sie kennen, nicht der aus der Nachricht.", "Nichts zahlen, nichts antippen.",
                "Daten, Codes und Karten nie herausgeben."
            ],
            verdictHeight: 100
        )
        XCTAssertEqual(ResultPlan.of(content, width: 380, viewport: 585, fit: .roomy, typeSize: .xxxLarge), .message)
        XCTAssertFalse(CheckedMessage.wording(content.message, width: 340, maxLines: ResultFit.roomy.maxLines, typeSize: .xxxLarge).isCut)
        var last = 0
        for viewport in stride(from: CGFloat(300), through: 700, by: 20) {
            let lines = ResultPlan.messageLines(content, width: 335, viewport: viewport, fit: .low, typeSize: .xxxLarge)
            XCTAssertTrue((0...3).contains(lines))
            XCTAssertGreaterThanOrEqual(lines, last, "mehr Platz, nie weniger Nachricht")
            last = lines
        }
        XCTAssertEqual(last, 3)
    }

    /// Eine gekürzte Nachricht endet nie mitten im Wort, passt samt „ganz lesen“ in ihre Zeilen und hört lieber am Satzende auf.
    @MainActor
    func testCutMessageEndsBetweenWords() {
        // Länger als drei Zeilen, damit in jedem Durchlauf wirklich gekürzt wird.
        let message = "„Die Arztpraxis hat angerufen und meinen Termin auf Donnerstag verschoben, bitte kurz bestätigen und die Karte mitbringen, weil sich die Nummer geändert hat.“"
        let words: [String] = message.components(separatedBy: " ")
        func cut(_ text: String, _ lines: Int, _ link: String) -> MessageCut {
            MessageCut.of(text, lines: lines, link: link, style: .subheadline, width: 335, typeSize: .xxxLarge)
        }
        for link in ["ganz\u{00A0}lesen", "czytaj\u{00A0}całość", ""] {
            for lines in 1...3 {
                let short = cut(message, lines, link)
                XCTAssertTrue(short.isCut)
                XCTAssertTrue(short.text.hasSuffix("\u{00A0}…"), short.text)
                let whole: String = short.text + (link.isEmpty ? "" : short.joint + link)
                XCTAssertLessThanOrEqual(whole.components(separatedBy: "\n").count, lines, whole)
                let kept: [String] = short.text.dropLast(2).split(whereSeparator: \.isWhitespace).map(String.init)
                XCTAssertGreaterThanOrEqual(kept.count, lines, short.text)
                for (word, original) in zip(kept, words) {
                    let comma = CharacterSet(charactersIn: ",")
                    XCTAssertEqual(word.trimmingCharacters(in: comma), original.trimmingCharacters(in: comma), "ganze Wörter")
                }
            }
        }
        XCTAssertFalse(cut("„Kurz.“", 1, "ganz\u{00A0}lesen").isCut)
        let sentence = cut("Ihr Paket wartet hier. Bitte zahlen Sie sofort die fällige Gebühr über diesen Link.", 1, "")
        XCTAssertEqual(sentence.text, "Ihr Paket wartet hier.\u{00A0}…", "am Satzende")
    }

    /// Kurze Nachrichten stehen ganz da, lange gekürzt mit Knopf, lange Wörter brechen nie mitten im Wort.
    @MainActor
    func testCheckedMessageFitsOrIsCut() {
        func wording(_ text: String, _ width: CGFloat, _ lines: Int) -> CheckedMessage.Wording {
            CheckedMessage.wording(text, width: width, maxLines: lines, typeSize: .xxxLarge)
        }
        XCTAssertEqual(wording("Ihr Paket wartet, bitte Gebühr zahlen", 340, 3), CheckedMessage.Wording(style: .body, isCut: false))
        XCTAssertFalse(wording("Ihr Paket wartet, bitte Gebühr zahlen", 295, 2).isCut)
        XCTAssertTrue(wording(T("demo.scam.long"), 268, 3).isCut)
        XCTAssertTrue(wording(String(repeating: "ab ", count: 200), 268, 3).isCut)
        XCTAssertNotEqual(wording("Zustellungsbenachrichtigung", 268, 3).style, .body)
    }

    /// Der Rat je Urteil: überall drei Sätze. „Vorsicht“ behält den festen Rat; sonst steht das Nachfragen unter bekannter Nummer zuerst.
    /// Kein Schutz fällt weg: Jede Fassung nennt Zahlen, Antippen, Daten, Codes, Karten und die bekannte Nummer.
    func testAdviceByVerdictKeepsEveryWarningInEveryLanguage() throws {
        let words: [String: (known: [String], rest: [String])] = [
            "de": (["Nummer, die Sie schon kennen", "nicht der aus der Nachricht"], ["nichts zahlen", "nichts antippen", "Daten", "Codes", "Karten"]),
            "en": (["number you already know", "not the one in the message"], ["pay nothing", "tap nothing", "details", "codes", "cards"]),
            "fr": (["numéro que vous connaissez déjà", "pas celui du message"], ["payez rien", "touchez à rien", "données", "codes", "carte"]),
            "es": (["número que ya conozca", "no al del mensaje"], ["pague nada", "toque nada", "datos", "códigos", "tarjetas"]),
            "it": (["numero che conosce già", "quello del messaggio"], ["paghi nulla", "tocchi nulla", "dati", "codici", "carte"]),
            "pt": (["número que já conhece", "não o da mensagem"], ["pague nada", "toque em nada", "dados", "códigos", "cartões"]),
            "nl": (["nummer dat u al kent", "niet dat uit het bericht"], ["niets", "tik nergens op", "gegevens", "codes", "passen"]),
            "pl": (["numer, który już Państwo znają", "nie ten z wiadomości"], ["nic nie płacić", "niczego nie dotykać", "danych", "kodów", "karty"])
        ]
        XCTAssertEqual(words.count, 8)
        let shortKnown: [String: String] = [
            "de": "Nummer, die Sie kennen", "en": "number you know", "fr": "numéro que vous connaissez", "es": "número que conozca",
            "it": "numero che conosce", "pt": "número que conhece", "nl": "nummer dat u kent", "pl": "numer, który Państwo znają"
        ]
        for (language, parts) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["scam.steps.unclear", "scam.steps.harmless"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                let steps = PlainText.sentencesWithMarks(text)
                XCTAssertEqual(steps.count, 3, "\(language) \(key)")
                XCTAssertEqual(steps.joined(separator: " "), text, "\(language) \(key)")
                // Ohne Fund ist der Satz kürzer: „die Sie kennen“ statt „die Sie schon kennen“. Die Warnung selbst bleibt Wort für Wort.
                let isShort: Bool = key == "scam.steps.harmless"
                let shortWord: String = try XCTUnwrap(shortKnown[language])
                let known: [String] = isShort ? [shortWord, parts.known[1]] : parts.known
                for word in known { XCTAssertTrue(steps.first?.contains(word) == true, "\(language) \(key): \(word) zuerst") }
                for word in parts.rest { XCTAssertTrue(text.lowercased().contains(word.lowercased()), "\(language) \(key): \(word)") }
            }
        }
        XCTAssertEqual(ScamWords.advice(.caution), T("scam.fixed"))
        XCTAssertEqual(ScamWords.advice(.none), ScamWords.advice(.unclear), "ohne Urteil gilt „Unklar“")
        XCTAssertEqual(Set([ScamVerdict.caution, .unclear, .likelyHarmless].map(ScamWords.advice)).count, 3)
    }

    /// Vorgelesen und geschickt wird derselbe Rat, der auf der Seite steht, und nur einmal.
    func testAdviceOnThePageIsReadAndSent() {
        for verdict in ["caution", "unclear", "likely_harmless"] {
            let note = HelperNote(mode: "scam", title: "Titel", shortAnswer: "Satz.", scam: HelperNote.ScamPart(verdict: verdict))
            let advice = ScamWords.advice(note.verdict)
            XCTAssertEqual(note.spokenParts(mode: .scam, advice: advice).filter { $0.id == "fixed" }.map(\.text), [advice])
            let shared = note.shareText(question: "", mode: .scam, intro: "", footer: "", advice: advice)
            XCTAssertEqual(shared.components(separatedBy: advice).count, 2, verdict)
        }
    }

    /// Der Satz neben der Nachricht: bei „Unklar“ nie lang, ohne Fund nie aus der KI.
    func testReasonBesideTheMessage() {
        func note(_ verdict: String, _ reasons: [String] = [], answer: String = "Erster Satz. Zweiter Satz.") -> HelperNote {
            HelperNote(mode: "scam", title: "Titel", shortAnswer: answer, scam: HelperNote.ScamPart(verdict: verdict, reasons: reasons))
        }
        XCTAssertEqual(note("caution", ["Grund"]).verdictReason, "Grund")
        XCTAssertNil(note("caution").verdictReason)
        XCTAssertEqual(note("unclear", ["Grund"]).verdictReason, "Grund")
        XCTAssertEqual(note("unclear").verdictReason, "Erster Satz.")
        XCTAssertNil(note("unclear", answer: String(repeating: "lang ", count: 40) + ".").verdictReason)
        XCTAssertEqual(note("likely_harmless", ["Alles gut"], answer: "Alles gut.").verdictReason, T("net.answer.harmless"))
        XCTAssertTrue(note("unclear").isVerdictReason("answer.0"))
        XCTAssertTrue(note("caution", ["Grund"]).isVerdictReason("reason.0"))
        XCTAssertFalse(note("caution", ["Grund"]).isVerdictReason("fixed"))
        XCTAssertFalse(note("caution", ["Grund"]).isVerdictReason(nil))
    }

    /// „Donnerstag“ bleibt ganz: Umbrüche stehen nur zwischen Wörtern, und kein Wort geht verloren.
    @MainActor
    func testQuotedMessageBreaksOnlyBetweenWords() {
        let text = "Die Arztpraxis hat angerufen und meinen Termin auf Donnerstag verschoben."
        for width in [200, 240, 295, 320, 340] as [CGFloat] {
            let broken = TextFit.wholeWords(text, style: .body, weight: .semibold, width: width, typeSize: .xxxLarge)
            XCTAssertEqual(broken.split(whereSeparator: \.isWhitespace).joined(separator: " "), text)
            XCTAssertTrue(broken.contains("\n"))
            XCTAssertTrue(broken.contains("Donnerstag"))
        }
        XCTAssertEqual(TextFit.wholeWords("a\nb", style: .body, weight: .semibold, width: 300, typeSize: .large), "a\nb")
    }

    /// „Kein klares Zeichen“ hängt nie am Haken und sagt es auch nicht.
    func testOnlyCautionNamesTheHook() {
        XCTAssertEqual(ScamWords.caption(.caution, source: .text), T("hook.message"))
        for verdict in [ScamVerdict.likelyHarmless, .unclear, .none] {
            XCTAssertEqual(ScamWords.caption(verdict, source: .text), T("source.message"))
        }
    }
}
