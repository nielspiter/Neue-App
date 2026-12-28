import XCTest
import SwiftData
import class PhotoCore.BadgeStore
import struct PhotoCore.AppConfig
@testable import Bauchgefuehl

/// Je Fund der unabhängigen Vorprüfung mindestens ein Test, der ohne die Korrektur scheitert.
@MainActor
final class VorpruefungTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "bauch.vorpruefung.tests"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ name: String, _ status: String = "ok", risk: String = "none", question: String = "", yes: String? = nil, no: String? = nil) -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "", saferOption: "", question: question, ifYes: yes ?? status, ifNo: no ?? status)
    }

    private func analysis(_ verdict: String, _ items: [FoodItem], dish: String = "Teller", kind: String = "dish", confidence: String = "medium",
                          label: String = "") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: kind, photoQuality: "good", dishName: dish, verdict: verdict, verdictReason: "",
                          confidence: confidence, labelText: label, items: items, caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    /// Alle offenen Fragen so beantworten, dass es am günstigsten ausgeht.
    private func bestAnswers(_ analysis: FoodCheckAnalysis) -> SafetyRules.Answers {
        var out: SafetyRules.Answers = [:]
        for question in SafetyRules.effectiveItems(analysis).flatMap({ SafetyRules.questions($0) }) { out[question.key] = question.yes <= question.no }
        return out
    }

    private func text(_ code: String, _ key: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
        let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(value, key, "\(code): \(key) fehlt")
        return value
    }

    // MARK: NP1 Wehen vor 37+0

    func testEveryTextAboutEarlyLabourSays37Plus0() throws {
        let full = ["de": "37 volle Wochen", "en": "37 full weeks", "fr": "37 semaines complètes", "es": "37 semanas completas",
                    "it": "37 settimane complete", "pt": "37 semanas completas", "nl": "37 volle weken", "pl": "37 pełnych tygodni"]
        for code in AppLanguage.supported {
            for key in ["ctr.rule", "ctr.early", "ctr.noweek"] {
                let value = try text(code, key)
                XCTAssertTrue(value.contains("37+0"), "\(code) \(key)")
                XCTAssertTrue(value.contains(try XCTUnwrap(full[code])), "\(code) \(key)")
                // „vor der 37. Woche“ schlösse 36+3 aus, denn die App nennt das selbst die 37. Schwangerschaftswoche.
                for wrong in ["37. ", "37e", "37ª", "37.ª", "week 37", "semana 37", "settimana 37", "semaine 37"] {
                    XCTAssertFalse(value.lowercased().contains(wrong), "\(code) \(key): \(wrong)")
                }
            }
        }
    }

    func testFourContractionsWithoutDueDateAreNotSilent() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let four = [50.0, 35, 20, 5].map { minutes -> Contraction in
            let start = now.addingTimeInterval(-minutes * 60)
            return Contraction(start: start, end: start.addingTimeInterval(40))
        }
        XCTAssertEqual(ContractionMath.advice(four, week: nil, now: now), .unknownWeek)
        XCTAssertEqual(ContractionMath.advice(Array(four.prefix(3)), week: nil, now: now), .none)
        XCTAssertEqual(ContractionMath.advice(four, week: 36, now: now), .early, "36+3 ist Woche 36 und damit vor 37+0")
        XCTAssertEqual(ContractionMath.advice(four, week: 37, now: now), .none)
    }

    // MARK: NP2 Nie falsches Grün

    func testTiramisuWithEspressoStillAsksForRawEgg() {
        let plate = analysis("ok", [item("Mascarpone"), item("Löffelbiskuit"), item("Espresso")], dish: "Tiramisu")
        XCTAssertEqual(SafetyRules.openQuestion(plate)?.entryID, "tiramisu")
        XCTAssertEqual(SafetyRules.finalVerdict(plate, answers: ["Tiramisu": false]), .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(plate, answers: ["Tiramisu": true, "Tiramisu|boozy": true]), .caution, "der Espresso bleibt")
        // Ebenso, wenn die KI schon etwas anderes gelb gefunden hat.
        let other = analysis("caution", [item("Mascarpone", "caution", risk: "listeria", question: "Pasteurisiert?", yes: "ok", no: "avoid")], dish: "Tiramisu")
        XCTAssertEqual(SafetyRules.finalVerdict(other, answers: ["Mascarpone": true]), .caution)
        XCTAssertEqual(SafetyRules.finalVerdict(other, answers: ["Mascarpone": true, "Tiramisu": true, "Tiramisu|boozy": true]), .ok)
    }

    func testAnswerLiftsOnlyTheRiskItAsksAbout() {
        let tuna = analysis("caution", [item("Thunfisch", "caution", risk: "listeria", question: "Aus der Dose?", yes: "ok", no: "avoid")])
        XCTAssertEqual(SafetyRules.finalVerdict(tuna, answers: ["Thunfisch": true]), .caution, "Quecksilber bleibt")
        XCTAssertEqual(SafetyRules.finalVerdict(tuna, answers: ["Thunfisch": false]), .avoid)
        // Umgekehrt klärt die Frage der Tabelle nicht, was die KI meint: Es bleiben zwei Fragen.
        let doener = item("Döner", "caution", risk: "listeria", question: "Salat frisch gewaschen?", yes: "ok", no: "avoid")
        let questions = SafetyRules.questions(doener)
        XCTAssertEqual(questions.count, 2)
        XCTAssertEqual(Set(questions.map(\.key)).count, 2)
        for question in questions {
            XCTAssertEqual(SafetyRules.itemVerdict(doener, answers: [question.key: question.yes == .ok]), .caution, question.text)
        }
        XCTAssertEqual(SafetyRules.itemVerdict(doener, answers: Dictionary(uniqueKeysWithValues: questions.map { ($0.key, $0.yes == .ok) })), .ok)
    }

    func testTwoTableRisksInOneNameNeedTwoAnswers() {
        let both = item("Camembert mit Salami")
        let keys = SafetyRules.questions(both).map(\.key)
        XCTAssertEqual(keys.count, 2)
        XCTAssertEqual(SafetyRules.itemVerdict(both, answers: [keys[0]: true]), .caution)
        XCTAssertEqual(SafetyRules.itemVerdict(both, answers: [keys[0]: true, keys[1]: true]), .ok)
        XCTAssertEqual(SafetyRules.itemVerdict(both, answers: [keys[0]: true, keys[1]: false]), .avoid)
    }

    func testIncompleteListStaysYellowWhateverIsAnswered() throws {
        let cheese = item("Hartkäse", "caution", risk: "listeria", question: "Pasteurisiert?", yes: "ok", no: "avoid")
        for confidence in ["medium"] {
            let label = analysis("caution", [cheese], kind: "packaged", confidence: confidence, label: "Zutaten: Milch, Salz, …")
            XCTAssertEqual(SafetyRules.finalVerdict(label, answers: ["Hartkäse": true]), .caution, confidence)
        }
        XCTAssertEqual(SafetyRules.finalVerdict(analysis("ok", [item("Milch")], kind: "label")), .caution, "Etikett nur teilweise gelesen")
        // Ganz gelesen und beantwortet: kein Fehlalarm.
        let complete = analysis("caution", [cheese], kind: "label", confidence: "high", label: "Zutaten: Milch, Salz")
        XCTAssertEqual(SafetyRules.finalVerdict(complete, answers: ["Hartkäse": true]), .ok)
        for code in AppLanguage.supported { _ = try text(code, "result.incomplete") }
    }

    func testAlcoholInTheDishNameIsAlwaysRed() {
        for dish in ["Vino tinto", "Rotwein", "Glühwein", "Weizenbier", "Aperol Spritz", "Cocktail", "Alkoholfreies Bier und Rum"] {
            let glass = analysis("ok", [item("Trauben")], dish: dish)
            XCTAssertEqual(SafetyRules.finalVerdict(glass), .avoid, dish)
            XCTAssertEqual(SafetyRules.finalVerdict(glass, answers: bestAnswers(glass)), .avoid, dish)
        }
    }

    func testNoAnswerMakesAnythingRedGreen() {
        // Jede Zutat, die die KI oder die Tabelle Rot nennt, bleibt es bei jeder Antwort.
        for entry in Lexicon.entries where entry.verdict == .avoid {
            guard let word = entry.keywords.first else { continue }
            let plate = analysis("ok", [item(word, "caution", question: "Alles gut?", yes: "ok", no: "ok")])
            XCTAssertEqual(SafetyRules.finalVerdict(plate, answers: [word: true]), .avoid, "\(entry.id): \(word)")
        }
    }

    func testReasonNeverContradictsTheColour() throws {
        var plate = analysis("ok", [item("Räucherlachs")])
        plate.verdictReason = "Passt gut."
        let reason = SafetyRules.reason(plate, verdict: .caution)
        XCTAssertNotEqual(reason, "Passt gut.")
        XCTAssertEqual(reason, try XCTUnwrap(Lexicon.match("Räucherlachs")).detail)
    }

    // MARK: NP3 Fehlalarme

    func testHarmlessNamesAreNotRed() {
        for name in ["Cocktailtomaten", "Cocktailsoße", "Garnelencocktail", "Rote-Bete-Carpaccio", "Carpaccio von Roter Bete", "Sauce tartare", "Tomaten-Tatar",
                     "tartare de tomates", "carpaccio di zucchine", "Avocado-Tatar", "Weingummi", "Malzbier", "Schweinebraten", "Rosenkohl", "Virgin Mojito", "Tofu-Tatar", "Weinbergschnecken", "Rotweinessig"] {
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .avoid, name)
        }
        for name in ["Cocktailtomaten", "Rote-Bete-Carpaccio", "Tomaten-Tatar", "Zimtschnecke", "Apfelkuchen mit Zimt", "Zimt",
                     "Bier alkoholfrei 0,0 %", "Alkoholfreies Bier 0,0 %", "Austernpilze"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
        // Berichtigt am 28.12.2026: Hier stand „Passt“, das war sachlich falsch. Sauce tartare enthält selbst gemacht oft rohes Eigelb;
        // veganer Käse aus rohem Nuss-Ansatz hat 2022 einen Listerien-Ausbruch ausgelöst (NEJM, QUELLEN.md). Nicht Rot, aber mit Frage.
        for name in ["Sauce tartare", "Veganer Camembert"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertNotNil(SafetyRules.decidingQuestion(item(name)), name)
        }
    }

    func testRealRisksStayRed() {
        for name in ["Wein", "Bier", "Tatar", "Rindertatar", "Lachstatar", "Thunfisch-Tatar", "Carpaccio", "Rinder-Carpaccio mit Tomaten", "steak tartare",
                     "Tatar mit Gurke", "Weißwein", "Kirschlikör", "Bier (4,9 %)", "nicht alkoholfreies Bier", "Bier 0,5 %", "Wein, 0,0 g Zucker", "Mojito", "Weißweinschorle", "Rotweinsoße", "Weinschorle", "Radler", "Avocado-Tatar mit Lachs", "Mettbrötchen"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name)
        }
    }

    func testAlcoholFreeBeerAsksForZeroPercent() throws {
        for name in ["Alkoholfreies Bier", "Bier (alkoholfrei)", "bière sans alcool", "cerveza sin alcohol", "birra analcolica", "cerveja sem álcool",
                     "alcoholvrij bier", "piwo bezalkoholowe", "alcohol-free beer"] {
            let beer = item(name)
            let question = try XCTUnwrap(SafetyRules.decidingQuestion(beer), name)
            XCTAssertEqual(SafetyRules.baseVerdict(beer), .caution, name)
            XCTAssertEqual(SafetyRules.itemVerdict(beer, answers: [question.key: true]), .ok, name)
            XCTAssertEqual(SafetyRules.itemVerdict(beer, answers: [question.key: false]), .avoid, name)
        }
        // Meldet die Auswertung selbst Alkohol, bleibt es Rot.
        var reported = analysis("ok", [item("Alkoholfreies Bier 0,0 %")])
        reported.containsAlcohol = true
        XCTAssertEqual(SafetyRules.finalVerdict(reported), .avoid)
        for code in AppLanguage.supported {
            for key in ["lexq.alcfreebeer", "lexq.alcfreewine"] {
                XCTAssertTrue(try text(code, key).replacingOccurrences(of: ".", with: ",").contains("0,0"), "\(code) \(key)")
            }
        }
    }

    func testCinnamonIsFineButCapsulesAreNot() throws {
        for name in ["Zimt-Kapseln", "Zimtkapseln", "gélules de cannelle", "cápsulas de canela", "kaneelcapsules"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
        }
        for code in AppLanguage.supported {
            for key in ["lex.cinnamoncaps", "lex.cinnamoncaps.d", "source.bfr"] { _ = try text(code, key) }
        }
    }

    // MARK: NP4 Tageswechsel

    func testTheWeekMovesOnWhileTheAppStaysOpen() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 22)))
        let due = try XCTUnwrap(calendar.date(byAdding: .day, value: 280 - (23 * 7 + 3), to: evening))
        let morning = evening.addingTimeInterval(9 * 3600)
        func label(_ now: Date) -> [Int] {
            let progress = Pregnancy.progress(due: due, now: now, calendar: calendar)
            return [progress.week, progress.day]
        }
        for name in DayClock.events {
            var time = evening
            let center = NotificationCenter()
            let day = DayClock(center: center, clock: { time })
            XCTAssertEqual(label(day.now), [23, 3])
            time = morning
            XCTAssertEqual(label(day.now), [23, 3], "ohne Meldung noch der alte Stand")
            center.post(name: name, object: nil)
            XCTAssertEqual(label(day.now), [23, 4], name.rawValue)
        }
        XCTAssertTrue(DayClock.events.contains(.NSCalendarDayChanged))
        XCTAssertEqual(DayClock.events.count, 4, "Mitternacht, Rückkehr in die App, Uhr, Zeitzone")
    }

    // MARK: NP5 Notruf

    func testNorwayUsesTheMedicalNumber() throws {
        XCTAssertEqual(Warning.emergencyNumber(region: "NO"), "113", "112 ist dort die Polizei")
        XCTAssertEqual(Warning.emergencyNumber(region: "SE"), "112")
        XCTAssertEqual(Warning.emergencyNumber(region: "CH"), "144")
        for code in AppLanguage.supported { XCTAssertTrue(try text(code, "urgent.sos.region").contains("%@"), code) }
    }

    // MARK: NP6 Nach dem Ende

    func testAfterTheEndNothingLeadsToOnboardingOrPaywall() {
        XCTAssertEqual(AppRoute.of(phaseRaw: "active"), .tracking)
        for phase in [PregnancyPhase.born, .loss, .cleared] {
            XCTAssertTrue(phase.isClosed)
            // Begrüßung, Terminfrage und Bezahlseite hängen alle an `CoreRoot`, das es nur in `.tracking` gibt.
            XCTAssertEqual(AppRoute.of(phaseRaw: phase.rawValue), .closed(phase))
        }
        XCTAssertEqual(ClosedSettingsView.Item.allCases.map(\.rawValue), ["language", "subscription", "data", "help", "restart"],
                       "genau ein Weg zum Neubeginn, kein Kaufangebot")
    }

    func testNoCheckButtonInTheArchive() throws {
        XCTAssertNil(HistoryView.emptyState(canScan: false).action)
        XCTAssertEqual(HistoryView.emptyState(canScan: false).message, "closing.entries.none")
        XCTAssertNotNil(HistoryView.emptyState(canScan: true).action)
    }

    func testListsAndAppointmentsAfterTheEndShowOnlyOwnThings() {
        let suggestion = ListItem(list: "bag", key: "bag.x")
        let ticked = ListItem(list: "bag", key: "bag.y", done: true)
        let own = ListItem(list: "bag", custom: "Kissen")
        XCTAssertEqual(Checklists.shown([suggestion, ticked, own], list: "bag", closed: false).count, 3)
        XCTAssertEqual(Checklists.shown([suggestion, ticked, own], list: "bag", closed: true).count, 2)
        XCTAssertEqual(Set(Appointment.kinds(closed: true, current: nil)), ["midwife", "other"])
        XCTAssertEqual(Appointment.kinds(closed: false, current: nil), Appointment.kinds)
    }

    func testBeginningAgainIsExplainedInEveryLanguage() throws {
        for code in AppLanguage.supported {
            for key in ["closing.cleared.title", "closing.cleared.body", "closing.restart.q", "closing.restart.what", "closing.restart.yes"] { _ = try text(code, key) }
        }
        for (code, word) in [("de", "Baby"), ("en", "baby"), ("fr", "bébé"), ("es", "bebé"), ("it", "bambino"), ("pt", "bebé"), ("nl", "baby"), ("pl", "dzieck")] {
            XCTAssertFalse(try text(code, "closing.cleared.body").contains(word), code)
        }
    }

    // MARK: NP7 Glocke

    func testBellOnlyForReallyScheduledReminders() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let later = now.addingTimeInterval(5 * 86_400)
        XCTAssertTrue(AppointmentReminder.showsBell(id: "a", remind: true, date: later, scheduled: ["a"], now: now))
        XCTAssertFalse(AppointmentReminder.showsBell(id: "a", remind: true, date: later, scheduled: [], now: now), "nur gewünscht, nicht geplant")
        XCTAssertFalse(AppointmentReminder.showsBell(id: "a", remind: false, date: later, scheduled: ["a"], now: now))
        XCTAssertFalse(AppointmentReminder.showsBell(id: "a", remind: true, date: now.addingTimeInterval(-60), scheduled: ["a"], now: now))
        XCTAssertTrue(AppointmentReminder.isMissing(id: "a", remind: true, date: later, scheduled: [], now: now))
    }

    func testPendingRemindersAreRewrittenAfterALanguageChange() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let later = now.addingTimeInterval(5 * 86_400)
        XCTAssertTrue(AppointmentReminder.needsRefresh(id: "a", remind: true, date: later, scheduled: ["a"], now: now), "neuer Text")
        XCTAssertTrue(AppointmentReminder.needsRefresh(id: "a", remind: true, date: later, scheduled: [], now: now), "fehlt")
        XCTAssertFalse(AppointmentReminder.needsRefresh(id: "a", remind: false, date: later, scheduled: [], now: now))
        XCTAssertFalse(AppointmentReminder.needsRefresh(id: "a", remind: true, date: now.addingTimeInterval(3 * 3600), scheduled: [], now: now),
                       "die Erinnerung am Vorabend war schon da")
    }

    // MARK: NP8 Daten

    func testDeleteReallyDeletesEverything() throws {
        let container = try ModelContainer(for: Schema(Storage.models), configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        let context = ModelContext(container)
        context.insert(FoodCheck(analysis: analysis("ok", [item("Nudeln")]), verdict: .ok, week: 23, photo: Data([1])))
        context.insert(CaffeineEntry(mg: 80, kind: "coffee"))
        context.insert(KickSession(count: 10))
        context.insert(Contraction())
        context.insert(HealthValue(kind: .weight, value: 64))
        context.insert(SymptomLog(symptoms: ["x"], mood: 3, note: "Notiz"))
        context.insert(Appointment(date: .now, kind: "checkup", note: "", remind: false))
        context.insert(ListItem(list: "names", custom: "Mia"))
        context.insert(BumpPhoto(week: 23, photo: Data([1])))
        try context.save()
        func counts() throws -> [Int] {
            [try context.fetchCount(FetchDescriptor<FoodCheck>()), try context.fetchCount(FetchDescriptor<CaffeineEntry>()),
             try context.fetchCount(FetchDescriptor<KickSession>()), try context.fetchCount(FetchDescriptor<Contraction>()),
             try context.fetchCount(FetchDescriptor<HealthValue>()), try context.fetchCount(FetchDescriptor<SymptomLog>()),
             try context.fetchCount(FetchDescriptor<Appointment>()), try context.fetchCount(FetchDescriptor<ListItem>()),
             try context.fetchCount(FetchDescriptor<BumpPhoto>())]
        }
        XCTAssertEqual(try counts(), Array(repeating: 1, count: 9))
        XCTAssertEqual(Storage.models.count, 9, "neue Tabelle? Dann hier mit einfügen.")

        for key in DataEraser.keys { defaults.set("x", forKey: key) }
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: suite + ".badges")
        badges.evaluate("first_check", when: true)
        XCTAssertFalse(badges.unlocked.isEmpty)
        let folder = try XCTUnwrap(CachedResults.folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data([1]).write(to: folder.appendingPathComponent("ergebnis.json"))

        DataEraser.eraseAll(context: context, badges: badges, defaults: defaults)

        XCTAssertEqual(try counts(), Array(repeating: 0, count: 9))
        for key in DataEraser.keys { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertTrue(badges.unlocked.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path), "zwischengespeicherte Ergebnisse")

        // Nach dem Ende bleibt nur der Hinweis, nicht wieder nach einem Termin zu fragen.
        DataEraser.eraseAll(context: context, badges: badges, defaults: defaults, phase: .cleared)
        XCTAssertEqual(PregnancyPhase.current(defaults), .cleared)
    }

    /// Schwangerschaft: Die App hebt keine KI-Antwort auf, und der Löschtext behauptet das auch nicht.
    func testAnswersAreNeverReused() throws {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
        let words = ["de": "zwischengespeichert", "en": "temporarily stored", "fr": "en mémoire", "es": "temporalmente", "it": "in memoria",
                     "pt": "temporariamente", "nl": "tijdelijk", "pl": "tymczasowo"]
        for code in AppLanguage.supported {
            let word = try XCTUnwrap(words[code], code)
            XCTAssertFalse(try text(code, "core.settings.delete.message").contains(word), code)
        }
    }

    func testConsentAndDeleteTextsNameEverything() throws {
        let country = ["de": "Land", "en": "country", "fr": "pays", "es": "país", "it": "paese", "pt": "país", "nl": "land", "pl": "kraj"]
        let language = ["de": "Sprache", "en": "language", "fr": "langue", "es": "idioma", "it": "lingua", "pt": "idioma", "nl": "taal", "pl": "język"]
        for code in AppLanguage.supported {
            let note = try text(code, "consent.note")
            XCTAssertTrue(note.contains(try XCTUnwrap(country[code])), code)
            XCTAssertTrue(note.contains(try XCTUnwrap(language[code])), code)
            XCTAssertTrue(try text(code, "core.settings.delete.message").lowercased().contains(code == "pl" ? "toksoplazm" : "toxoplasm"), code)
        }
    }

    // MARK: Kleineres

    func testWeek13IsUnambiguous() throws {
        for code in AppLanguage.supported { XCTAssertTrue(try text(code, "support.leave.de").contains("12+0"), code) }
    }
}
