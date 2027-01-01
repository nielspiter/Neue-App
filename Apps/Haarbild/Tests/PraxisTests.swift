import XCTest
import SwiftData
import UserNotifications
import PhotoCore
@testable import Haarbild

/// Dritte Nachprüfung vom 28.12.2026: Bei „lichter“ steht überall der Rat zur Hautarztpraxis (N8), dazu K11 und K14 bis K17.
@MainActor
final class PraxisTests: XCTestCase {
    private let calendar = Calendar.current

    private func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: .now) ?? .now }

    private func rated(_ values: [Double], capture: String = "good") -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, values).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: "yes", comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: capture, captureIssues: [])
    }

    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    /// Alle vier Wochen ein Check mit Ansatz, Oberkopf und Wirbel. `weak`: der letzte ist unsicher.
    private func checks(_ values: [[Double]], restarts: Set<Int> = [], weak: Bool = false, in context: ModelContext) -> [HairCheck] {
        values.enumerated().map { index, value in
            let check = HairCheck(date: day((index - values.count + 1) * 28), photo: Data([1]), extraPhotos: [Data([1]), Data([1])],
                                  analysis: rated(value, capture: weak && index == values.count - 1 ? "partly" : "good"))
            if restarts.contains(index) {
                check.changes = HairChange.coloured.rawValue
                check.role = HairCheck.Role.newStart.rawValue
            }
            context.insert(check)
            return check
        }
    }

    /// Nur der Ansatz ändert sich.
    private func hairline(_ values: [Double]) -> [[Double]] { values.map { [$0, 7, 7] } }

    private func story(_ all: [HairCheck]) throws -> HairMath.Story { try XCTUnwrap(all.last.flatMap { HairMath.story(of: $0, in: all) }) }

    private func lines(_ story: HairMath.Story) -> [String] { StoryNotes.lines(story, weakReason: nil, showsTreatment: false) }

    // MARK: N8

    /// Jede Art von „lichter“ an jedem Ort: Ergebnis, Heute und Einzelansicht, Vergleich, zwei Checks im Großen.
    func testEveryLossNamesTheDermatologistEverywhere() throws {
        let (container, context) = try store()
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let losses: [(name: String, all: [HairCheck], zone: HairZone)] = [
            ("deutlich", checks(hairline([9, 9, 3, 3]), in: context), .hairline),
            ("Beispiel 7, 7, 4, 4, 4", checks(hairline([7, 7, 4, 4, 4]), in: context), .hairline),
            ("etwas", checks(hairline([7, 7, 7, 5, 5, 5]), in: context), .hairline),
            ("nach dem Startbild", checks(hairline([9, 3, 3, 3]), in: context), .hairline),
            ("überall deutlich", checks(Array(repeating: [9, 9, 9], count: 2) + Array(repeating: [5, 5, 5], count: 2), in: context), .crown),
            ("überall etwas", checks(Array(repeating: [8, 8, 8], count: 3) + Array(repeating: [6, 6, 6], count: 3), in: context), .crown),
            ("anderer Bereich dichter", checks([[3, 8, 7], [3, 8, 7], [9, 4, 7], [9, 4, 7]], in: context), HairZone.allCases[1]),
            ("dieses Foto unsicher", checks(hairline([9, 9, 3, 3, 3]), weak: true, in: context), .hairline)
        ]
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let care = T("thinner.care")
            XCTAssertNotEqual(care, "thinner.care", code)
            for loss in losses {
                let saved = try story(loss.all), last = try XCTUnwrap(loss.all.last)
                XCTAssertEqual(lines(saved).filter { $0 == care }.count, 1, "\(code), \(loss.name): Heute und Einzelansicht")
                XCTAssertTrue(StoryNotes.overview(saved).contains(care), "\(code), \(loss.name): Vergleich")
                XCTAssertFalse(lines(saved).contains(T("slow.note")), "\(loss.name): nur ein Satz zur Praxis")
                let fresh = HairMath.story(new: try XCTUnwrap(last.analysis), date: last.date, history: Array(loss.all.dropLast()))
                XCTAssertTrue(lines(fresh).contains(care), "\(code), \(loss.name): Ergebnis")
                guard last.isSure else { continue }
                let trend = HairMath.pairTrend(loss.all[0], last, zone: loss.zone, in: loss.all)
                XCTAssertEqual(trend, .down, loss.name)
                XCTAssertTrue(StoryNotes.pair(trend, appointments: loss.all.count).contains(care), "\(code), \(loss.name): zwei Checks")
            }
        }
        let calm = try story(checks(hairline([7, 7, 7, 7]), in: context))
        XCTAssertFalse(lines(calm).contains(T("thinner.care")), "ohne Rückgang nicht")
        withExtendedLifetime(container) {}
    }

    func testThreePointsAreCalledClear() throws {
        let (container, context) = try store()
        let title = HairZone.hairline.title
        for (values, strong) in [([9.0, 9, 3, 3], true), ([7, 7, 4, 4], true), ([7, 7, 7, 5, 5, 5], false)] {
            let all = checks(hairline(values), in: context), story = try story(all), last = all[all.count - 1]
            XCTAssertEqual(story.verdict, .thinner)
            XCTAssertEqual(story.title, T(strong ? "verdict.zone.thinner.strong" : "verdict.zone.thinner", title), "\(values)")
            XCTAssertEqual(story.change.strong.contains(.hairline), strong)
            XCTAssertEqual(HairMath.isStrongPair(all[0], last, zone: .hairline, in: all), strong)
        }
        XCTAssertEqual(HairWords.change(old: .dense, new: .thin, trend: .down, strong: true), T("zone.thinner.strong"))
        let everywhere = try story(checks(Array(repeating: [9, 9, 9], count: 2) + Array(repeating: [5, 5, 5], count: 2), in: context))
        XCTAssertEqual(everywhere.title, T("verdict.thinner.strong"))
        withExtendedLifetime(container) {}
    }

    // MARK: K14 und K15 Sprung gleich nach dem Startbild

    /// 8, 5, 5, 6, 5, 7, 6: Der eine höhere Wert löschte den Hinweis und brachte das Abzeichen „Gleich geblieben“.
    func testAJumpAfterTheStartEarnsNoBadge() throws {
        let (container, context) = try store()
        let all = checks(hairline([8, 5, 5, 6, 5, 7, 6]), in: context)
        for count in 4...7 {
            let known = Array(all.prefix(count)), story = try story(known)
            XCTAssertTrue(story.isStartApart, "Check \(count)")
            XCTAssertEqual(story.verdict, .pending, "Check \(count): nicht „kein Unterschied“")
            XCTAssertFalse(Achievements.isSteady(known), "Check \(count)")
            for shown in [lines(story), StoryNotes.overview(story)] {
                XCTAssertTrue(shown.contains(T("start.apart")))
                XCTAssertTrue(shown.contains(T("start.apart.fix")), "Ausweg")
                XCTAssertTrue(shown.contains(T("apart.care")), "auch bei plötzlichem Ausfall")
                XCTAssertFalse(shown.contains(T("slow.note")), "nicht nur „langsam“")
                XCTAssertFalse(shown.contains { $0.hasPrefix(T("result.sinceStart", "")) })
            }
        }
        XCTAssertEqual(HairMath.pairTrend(all[0], all[6], zone: .hairline, in: all), .unsure, "auch im Großen nicht „kein Unterschied“")
        XCTAssertTrue(HairMath.isApartPair(all[0], all[6], zone: .hairline, in: all))
        XCTAssertFalse(HairMath.isApartPair(all[1], all[6], zone: .hairline, in: all), "nur gegen das Startbild")
        XCTAssertTrue(StoryNotes.pair(.unsure, appointments: 7, isApart: true).contains(T("apart.care")))
        XCTAssertTrue(Achievements.isSteady(checks(hairline([7, 7, 7, 6, 7, 7]), in: context)), "ruhige Reihe behält es")
        withExtendedLifetime(container) {}
    }

    /// Der genannte Ausweg stimmt: Das erste Foto markiert, danach gilt das zweite als Startbild.
    func testMarkingTheFirstPhotoStartsFromTheSecond() throws {
        let (container, context) = try store()
        let all = checks(hairline([8, 5, 5, 5, 5, 5, 5]), in: context)
        XCTAssertTrue(try story(all).isStartApart)
        all[0].correction = CheckCorrection.light.rawValue
        let story = try story(all)
        XCTAssertFalse(story.isStartApart)
        XCTAssertTrue(story.startCheck === all[1])
        XCTAssertEqual(story.verdict, .unchanged)
        withExtendedLifetime(container) {}
    }

    // MARK: K16 Neubeginn

    func testARestartNeedsThreePointsForThenAndNow() throws {
        let (container, context) = try store()
        let calm = checks(hairline([8, 8, 6, 6, 6, 6, 6]), restarts: [2], in: context), story = try story(calm)
        XCTAssertNil(story.originText, "zwei Punkte liegen oft am Foto")
        XCTAssertTrue(lines(story).contains(T("result.sinceNewStart", calm[2].date.dayMonth)), "„neues Startbild“, nicht das erste")
        XCTAssertFalse(lines(story).contains(T("result.sinceStart", calm[2].date.dayMonth)))
        let lower = checks(hairline([9, 9, 6, 6, 6, 6, 6]), restarts: [2], in: context)
        XCTAssertNotNil(try self.story(lower).originText, "drei Punkte bleiben genannt")
        withExtendedLifetime(container) {}
    }

    // MARK: K17 und „nicht sicher“

    func testTheOfferNamesTheFourthCheckBeforeTheFirst() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let text = HairWords.startOffer(free: 3)
            XCTAssertTrue(text.contains(T("reveal.price", 3)) && text.contains(T("paywall.honest")), code)
        }
    }

    /// „Nicht sicher“ sagt, was es heißt und was das nächste Foto besser macht. Steht der Rat zur Aufnahme schon da, kommt kein zweiter.
    func testUncertainMeansSomethingAndHelps() throws {
        let (container, context) = try store()
        let open = try story(checks(hairline([7, 7, 7, 5]), in: context))
        XCTAssertEqual(open.verdict, .pending)
        XCTAssertTrue(lines(open).contains(T("pending.tip")))
        XCTAssertTrue(StoryNotes.overview(open).contains(T("verdict.pending.d")))
        XCTAssertEqual(StoryNotes.pair(.unsure, appointments: 4), [T("verdict.pending.d"), T("slow.note")])
        let apart = try story(checks(hairline([8, 4, 4, 4]), in: context))
        XCTAssertFalse(lines(apart).contains(T("pending.tip")), "hier liegt es am ersten Foto")
        withExtendedLifetime(container) {}
    }

    // MARK: N9, K20 Aus Text wird keine Angabe

    /// Besserung, Mittel, andere Menschen: Daraus machte die Worterkennung „Du hast geschrieben: plötzlicher oder starker Ausfall“.
    private let harmless: [(String, String)] = [
        ("de", "Der Haarausfall ist viel besser geworden"), ("de", "Haarausfall hat stark nachgelassen"), ("de", "Nicht mehr so viel Haarausfall"),
        ("de", "Nehme seit März ein Mittel gegen starken Haarausfall"), ("de", "Mein Vater hatte starken Haarausfall"), ("de", "Kein starker Haarausfall"),
        ("en", "hair loss is a lot better"), ("en", "My dad had severe hair loss"), ("it", "La caduta dei capelli è molto diminuita"),
        ("fr", "Ma chute de cheveux va beaucoup mieux"), ("es", "Ya no se me cae tanto el pelo"), ("pt", "A queda de cabelo melhorou muito"),
        ("nl", "Veel minder haaruitval"), ("pl", "Włosy wypadają dużo mniej"), ("de", "Alle drei Fotos auf einmal gemacht"),
        ("de", "Alle Checks auf einmal nachgeholt"), ("de", "Mein Haar ist stark und dick"), ("pt", "O cabelo cai muito bem sobre a testa"),
        ("nl", "Mijn haar valt erg mooi")
    ]
    /// Echter Ausfall, auch die Sätze, die die Wortliste übersah.
    private let losses: [(String, String)] = [
        ("de", "Meine Haare fallen seit zwei Wochen stark aus"), ("de", "starker Haarausfall nach Fieber"), ("de", "Ich verliere sehr viele Haare"),
        ("de", "Die Haare fallen mir massenhaft aus"), ("de", "Haare gehen rapide aus"), ("de", "Haarausfall seit einer Woche, sehr stark!"),
        ("de", "Auf dem Foto fallen auf einmal Haare aus"), ("de", "Mir gehen büschelweise Haare aus"),
        ("en", "My hair is falling out fast"), ("en", "heavy hair loss"), ("en", "I'm losing a ton of hair"), ("en", "so much hair is falling out"),
        ("en", "hair is coming out in chunks"), ("en", "I am shedding like crazy"),
        ("fr", "Je perds beaucoup de cheveux"), ("fr", "Perte de cheveux brutale"), ("fr", "Mes cheveux tombent par poignées"),
        ("es", "Se me cae mucho el pelo"), ("es", "El pelo se me cae a puñados"), ("es", "Estoy perdiendo pelo"),
        ("it", "Perdo molti capelli"), ("it", "I capelli cadono a manciate"), ("pt", "O cabelo cai muito"), ("pt", "Estou a perder muito cabelo"),
        ("nl", "Ik heb veel haaruitval"), ("nl", "Mijn haar valt met plukken uit"), ("nl", "Ik verlies veel haar"),
        ("pl", "Włosy mocno wypadają"), ("pl", "Tracę dużo włosów"), ("pl", "Włosy wychodzą garściami")
    ]

    /// Kein Satz, ob harmlos oder ernst, wird zur Angabe: nicht im Hinweis, nicht gespeichert, nicht im PDF.
    func testTextNeverBecomesAStatementAboutHairLoss() throws {
        let (container, context) = try store()
        for (language, text) in harmless + losses {
            XCTAssertEqual(Symptom.found(in: text, language: language), [], text)
            var memory = ScanMemory()
            let shown = rated([7, 7, 7])
            memory.ask([T("ask.fact"): text], about: shown)
            XCTAssertFalse(memory.hasLoss, text)
            let hint = DoctorHint(memory.output(shown), symptoms: memory.stated(shown))
            XCTAssertEqual(hint?.facts ?? [], [], text)
            XCTAssertNil(hint?.shared, text)
            XCTAssertEqual(hint?.text, Symptom.mentionsLoss(text) ? T("loss.ask") : nil, "höchstens die Frage mit dem allgemeinen Rat: " + text)
            let check = checks(hairline([7]), in: context)[0]
            check.symptoms = Symptom.raw(memory.stated(shown))
            XCTAssertFalse(check.hasLoss, text)
            XCTAssertNil(HairReportPage.stated(check), text)
        }
        withExtendedLifetime(container) {}
    }

    /// N10: Schalter aus, kein Arzthinweis der KI. Der Rat steht trotzdem da: am Ergebnis, bei unbrauchbarem Foto, nach neuer Aufnahme und am
    /// gespeicherten Check (Heute, Einzelansicht), in acht Sprachen. Nicht im PDF und nicht im geteilten Text.
    func testSeriousTextAlwaysBringsTheAdvice() throws {
        let (container, context) = try store()
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for (language, text) in losses + sudden {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            let advice = T("loss.ask")
            XCTAssertTrue(advice.lowercased().contains(language == "nl" ? "huidarts" : language == "de" ? "hautarztpraxis" : "dermat"), language)
            var memory = ScanMemory(), broken = rated([7, 7, 7])
            broken.usable = false
            let shown = rated([7, 7, 7])
            memory.ask([T("ask.fact"): text], about: shown)
            for result in [shown, broken] {
                let output = memory.output(result)
                XCTAssertFalse(output.seeDoctor)
                let hint = try XCTUnwrap(DoctorHint(output, symptoms: memory.stated(output), declined: memory.declined), text)
                XCTAssertEqual(hint.title, T("doctor.question"), text)
                XCTAssertTrue(hint.text.contains(advice), text)
            }
            memory.retake()
            XCTAssertTrue(memory.stated(shown).contains(.lossAsked), text)
            let check = checks(hairline([7]), in: context)[0]
            check.symptoms = Symptom.raw(memory.stated(shown))
            let kept = try XCTUnwrap(DoctorHint(check), text)
            XCTAssertTrue(kept.text.contains(advice), text)
            XCTAssertNil(kept.shared, text)
            XCTAssertTrue(check.showsLossSwitch, text)
            XCTAssertNil(HairReportPage.stated(check), text)
        }
        withExtendedLifetime(container) {}
    }

    /// K22: „von heute auf morgen“ und Ähnliches, ohne ein Wort für Ausfall.
    private let sudden: [(String, String)] = [
        ("de", "Von heute auf morgen ist der Ansatz dünner"), ("de", "Über Nacht viel weniger Haar"), ("de", "Auf einmal viel weniger Haar"),
        ("de", "Auf einmal viel weniger Haar, siehe Foto"), ("de", "Auf dem Foto auf einmal weniger Haar"), ("it", "All’improvviso meno capelli"),
        ("en", "Overnight my hairline got thinner"), ("en", "My hair got thin all at once"), ("en", "I am going bald"),
        ("fr", "Tout à coup, moins de cheveux"), ("es", "De golpe tengo menos pelo"), ("it", "Di colpo ho meno capelli"),
        ("pt", "De um dia para o outro tenho menos cabelo"), ("pt", "Estou a ficar careca"), ("nl", "Opeens veel minder haar"),
        ("pl", "Z dnia na dzień mam mniej włosów"), ("pl", "Raptownie mniej włosów"), ("pl", "Łysieję")
    ]

    func testSuddenChangesAreRecognized() {
        for (_, text) in sudden { XCTAssertTrue(Symptom.mentionsLoss(text), text) }
    }

    /// K23: „Trifft nicht zu“ schließt jede offene Frage. Die Notiz bleibt gespeichert, Angetipptes und der Hinweis der KI bleiben stehen.
    func testDoesNotApplyClosesTheQuestion() throws {
        let (container, context) = try store()
        for raw in ["lossAsked", "pain,sudden", "itch,lossAsked", "patchy"] {
            let check = checks(hairline([7]), in: context)[0]
            check.symptoms = raw
            XCTAssertNotNil(DoctorHint(check), raw)
            check.declineQuestions()
            XCTAssertNil(DoctorHint(check), raw)
            XCTAssertFalse(check.showsLossSwitch, raw)
            XCTAssertEqual(check.symptoms, raw, "die Notiz bleibt")
        }
        // Bei eingeschaltetem Schalter ist nur nach Schmerzen gefragt. Wieder ausgeschaltet, kommt die Frage nach Ausfall zurück.
        let check = checks(hairline([7]), in: context)[0]
        check.symptoms = "pain,loss,lossAsked"
        check.declineQuestions()
        XCTAssertEqual(DoctorHint(check)?.text, T("doctor.loss"))
        XCTAssertNotNil(HairReportPage.stated(check))
        check.hasLoss = false
        XCTAssertEqual(DoctorHint(check)?.text, T("loss.ask"))
        check.declineQuestions()
        XCTAssertNil(DoctorHint(check))
        withExtendedLifetime(container) {}
    }

    func testDoesNotApplyAtTheResult() {
        var memory = ScanMemory(), seen = rated([7, 7, 7])
        let shown = rated([7, 7, 7])
        memory.ask([T("ask.fact"): "Haarausfall und Schmerzen"], about: shown)
        XCTAssertEqual(Set(memory.stated(shown)), [.pain, .lossAsked])
        memory.decline(shown)
        XCTAssertNil(DoctorHint(shown, symptoms: memory.stated(shown), declined: memory.declined))
        XCTAssertEqual(Set(memory.stated(shown)), [.pain, .lossAsked], "die Notiz bleibt")
        seen.seeDoctor = true
        seen.doctorReason = "Runde Stelle am Wirbel."
        XCTAssertEqual(DoctorHint(seen, symptoms: memory.stated(seen), declined: memory.declined)?.text, seen.doctorReason)
        memory.ask([T("ask.fact"): "frisch gewaschen"], about: shown)
        XCTAssertNil(DoctorHint(shown, symptoms: memory.stated(shown), declined: memory.declined), "schon beantwortet")
        memory.ask([T("ask.fact"): "Jetzt fallen viele Haare aus"], about: shown)
        XCTAssertEqual(DoctorHint(shown, symptoms: memory.stated(shown), declined: memory.declined)?.text, T("loss.ask"), "neu geschrieben, neu gefragt")
    }

    /// Klingt es nach Ausfall, macht die App auf den Schalter aufmerksam. Nach einer gewöhnlichen Notiz nicht.
    func testLossInTheTextPointsToTheSwitch() {
        for (_, text) in losses {
            var memory = ScanMemory()
            memory.ask([T("ask.question"): text], about: rated([7, 7, 7]))
            XCTAssertTrue(memory.asksLoss(rated([7, 7, 7])), text)
        }
        for text in ["Sind das Schuppen?", "Haare waren frisch gewaschen", "Are those flakes?", "Hair was freshly washed", "Alle drei Fotos auf einmal gemacht",
                     "Pelo recién lavado", "Capelli appena lavati", "Cabelo acabado de lavar", "Haar was net gewassen", "Włosy świeżo umyte", "Cheveux fraîchement lavés"] {
            XCTAssertFalse(Symptom.mentionsLoss(text), text)
        }
    }

    /// Rät die KI erst seit der Notiz zur Praxis, bleibt der Rat, aber ihr Satz über den Text fällt weg.
    func testTheAIOnlyPointsToTheSwitchToo() {
        var memory = ScanMemory(), new = rated([7, 7, 7])
        new.seeDoctor = true
        new.doctorReason = "Du hast starken Ausfall beschrieben."
        for field in ["ask.question", "ask.fact"] {
            memory.ask([T(field): "Mein Vater hatte das auch"], about: rated([7, 7, 7]))
            let shown = memory.output(new)
            XCTAssertTrue(shown.seeDoctor, "der Rat geht nicht verloren")
            XCTAssertEqual(shown.doctorReason, T("doctor.afterNote"))
            XCTAssertTrue(memory.asksLoss(shown))
        }
        var before = rated([7, 7, 7])
        before.seeDoctor = true
        before.doctorReason = "Runde Stelle am Wirbel."
        memory.ask([T("ask.fact"): "frisch gewaschen"], about: before)
        XCTAssertEqual(memory.output(new).doctorReason, before.doctorReason, "was auf dem Foto zu sehen war, bleibt stehen")
        memory.retake()
        XCTAssertEqual(memory.output(new).doctorReason, new.doctorReason, "neues Foto ohne Notiz: der Satz der KI")
    }

    /// Nur der Schalter löst Hinweis und PDF-Zeile aus, in acht Sprachen, und lässt sich zurücknehmen.
    func testOnlyTheSwitchStatesHeavyLoss() throws {
        let (container, context) = try store()
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let check = checks(hairline([7]), in: context)[0]
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            check.hasLoss = true
            XCTAssertEqual(check.symptoms, "loss")
            let hint = try XCTUnwrap(DoctorHint(check))
            XCTAssertEqual(hint.title, T("doctor.title"))
            XCTAssertEqual(hint.text, T("doctor.loss"))
            XCTAssertEqual(HairReportPage.stated(check), T("report.typed", T("symptom.loss")), code)
            check.hasLoss = false
            XCTAssertNil(DoctorHint(check), code)
            XCTAssertNil(HairReportPage.stated(check), code)
        }
        withExtendedLifetime(container) {}
    }

    /// Früher aus dem Text gespeichert: bleibt als Frage, wird nicht zur Angabe und nicht gelöscht. Ein Versehen am Schalter löscht sie nicht,
    /// „Trifft nicht zu“ schließt sie.
    func testOldNotesStayAsAQuestion() throws {
        let (container, context) = try store()
        let old = checks(hairline([7]), in: context)[0]
        old.symptoms = "pain,sudden"
        let hint = try XCTUnwrap(DoctorHint(old))
        XCTAssertEqual(hint.title, T("doctor.question"))
        XCTAssertTrue(hint.facts.isEmpty)
        XCTAssertNil(hint.shared, "eine Frage wird nicht geteilt")
        XCTAssertTrue(hint.text.contains(T("symptom.sudden")) && hint.text.contains(T("symptom.pain")))
        XCTAssertFalse(old.hasLoss)
        XCTAssertNil(HairReportPage.stated(old))
        XCTAssertEqual(old.symptoms, "pain,sudden", "nichts still umgedeutet")
        old.hasLoss = true
        XCTAssertEqual(DoctorHint(old)?.facts, [T("doctor.loss")])
        XCTAssertFalse(try XCTUnwrap(DoctorHint(old)).text.contains(T("symptom.sudden")), "beantwortet")
        old.hasLoss = false
        XCTAssertEqual(old.symptoms, "pain,sudden")
        XCTAssertEqual(DoctorHint(old)?.text, hint.text, "die Frage steht wieder da")
        old.declineQuestions()
        XCTAssertNil(DoctorHint(old))
        withExtendedLifetime(container) {}
    }

    func testOtherComplaintsAreStillFound() {
        XCTAssertEqual(Symptom.found(in: "coçar muito", language: "pt"), [.itch])
        XCTAssertEqual(Symptom.found(in: "Starker Haarausfall und Schmerzen", language: "de"), [.pain])
    }

    // MARK: K18, K19, K21

    /// Erst ab zwei Punkten gilt das erste Foto als Ausnahme.
    func testTheFirstPhotoIsApartFromTwoPoints() throws {
        let (container, context) = try store()
        XCTAssertFalse(try story(checks(hairline([7, 5, 5, 6, 5, 6, 5]), in: context)).isStartApart, "1,67 Punkte")
        XCTAssertTrue(try story(checks(hairline([7, 5, 5, 5, 5, 5, 5]), in: context)).isStartApart, "zwei Punkte")
        withExtendedLifetime(container) {}
    }

    func testTheSharedTextCarriesTheAdvice() throws {
        let (container, context) = try store()
        let loss = StoryNotes.shared(try story(checks(hairline([9, 9, 3, 3]), in: context)))
        XCTAssertTrue(loss[0].contains(T("verdict.zone.thinner.strong", HairZone.hairline.title)))
        XCTAssertTrue(loss.contains(T("thinner.care")))
        XCTAssertEqual(StoryNotes.shared(try story(checks(hairline([7, 7, 7, 7, 7, 7, 7]), in: context))).count, 1, "ohne Anlass kein Rat")
        withExtendedLifetime(container) {}
    }

    /// Neben „sehr licht“ steht nie „etwas lichter“, und fünf Punkte seit dem Startbild sind „deutlich“.
    func testSlightlyNeverStandsNextToVeryThin() throws {
        let (container, context) = try store()
        for values in [[7.0, 4, 4, 4, 3, 2, 2], [4, 4, 4, 2, 2, 2], [9, 7, 7, 5, 5, 5]] {
            let all = checks(hairline(values), in: context), story = try story(all)
            XCTAssertEqual(story.verdict, .thinner, "\(values)")
            XCTAssertEqual(story.title, T("verdict.zone.thinner.strong", HairZone.hairline.title), "\(values)")
            XCTAssertTrue(HairMath.isStrongPair(all[0], all[all.count - 1], zone: .hairline, in: all), "\(values)")
        }
        withExtendedLifetime(container) {}
    }
}
