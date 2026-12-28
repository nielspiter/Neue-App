import XCTest
@testable import Briefklar

/// Nachprüfung vom 28.12.2026, vierte Runde: sicheres Datum ab Briefdatum, Rechtsweg in anderen Sprachen, neue Maschen, Kündigung fragen, schwarze Balken.
@MainActor
final class Nachpruefung4Tests: XCTestCase {
    private var languageBefore: String?

    override func setUp() {
        super.setUp()
        languageBefore = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    override func tearDown() {
        UserDefaults.standard.set(languageBefore, forKey: AppLang.key)
        super.tearDown()
    }

    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    private func letter(_ quote: String, kind: String = "objection", sender: String = "authority", topic: String = "general") throws -> LetterAnalysis {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.sender.kind = sender
        analysis.subject = "Schreiben"
        analysis.inOneSentenceRaw = "Bitte lies den Brief."
        analysis.summary = "Ein Brief."
        analysis.keyPoints = []
        analysis.references = []
        analysis.help.topic = topic
        analysis.help.level = "none"
        analysis.deadline.kind = kind
        analysis.deadline.basis = kind == "none" ? "none" : "after_receipt"
        analysis.deadline.periodAmount = 1
        analysis.deadline.periodUnit = "months"
        analysis.deadline.quote = quote
        analysis.deadline.action = ""
        analysis.deadline.description = ""
        return analysis
    }

    private func day(_ text: String) throws -> Date { try XCTUnwrap(Letters.parseDay(text)) }

    // MARK: N13 Sicheres Datum

    func testMainDateCountsFromTheLetterAndNeverMoves() throws {
        var analysis = try letter("innerhalb eines Monats nach Bekanntgabe Widerspruch")
        analysis.letterDate = "2026-02-12"
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-03-12")
        XCTAssertFalse(item.deadlineIsOpen)
        item.confirmReceipt(try day("2026-02-20"))
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-03-12")
        XCTAssertEqual(item.dueDates.map { Letters.dayString($0.date) }, ["2026-03-12"], "auch die Mitteilungen bleiben")
        XCTAssertEqual(item.dueDates.first?.stated.map { Letters.dayString($0) }, "2026-03-20")
        item.clearReceipt()
        XCTAssertNil(item.dueDates.first?.stated)
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-03-12")
    }

    func testSafeTextsSayWhatToDo() throws {
        let date = try day("2026-03-12"), sent = try day("2026-02-12"), stated = try day("2026-03-20")
        let before = Letters.safeLines(date: date, stated: stated, letterDate: sent, now: try day("2026-03-01"))
        XCTAssertEqual(before.count, 3)
        XCTAssertTrue(before[0].hasPrefix("Handle bis"))
        XCTAssertTrue(before[0].hasSuffix("Dann bist du rechtzeitig, egal wie der Brief kam."))
        XCTAssertTrue(before[2].hasPrefix("Nach deiner Angabe"))
        XCTAssertEqual(Letters.safeLines(date: date, stated: nil, letterDate: nil, now: try day("2026-03-14")), [T("safe.over.open")])
        XCTAssertTrue(Letters.safeLines(date: date, stated: stated, letterDate: nil, now: try day("2026-03-14"))[0].contains("vielleicht noch bis"))
        XCTAssertTrue(Letters.safeLines(date: date, stated: stated, letterDate: nil, now: try day("2026-03-24"))[0].contains("Frag heute"))
    }

    /// Ist der sichere Tag vorbei, sagt keine Sprache „zu spät“, der Brief bleibt vorn und der Hauptknopf führt zum Ankunftstag.
    func testSafeDayOverIsNeverTooLate() throws {
        var analysis = try letter("innerhalb eines Monats nach Bekanntgabe Widerspruch")
        analysis.letterDate = "2026-02-12"
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let now = try day("2026-03-16")
        XCTAssertTrue(item.isSafeDayOver(now: now))
        XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: false, now: now), .askArrival)
        XCTAssertEqual(item.nextDue(now: now)?.date, item.deadline)
        XCTAssertFalse(try XCTUnwrap(item.nextDue(now: now)).isPast(now: now))
        XCTAssertTrue(try XCTUnwrap(item.nextDue(now: now)).isPast(now: try day("2026-05-01")))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            let texts = [Letters.countdownText(-4, isSafe: true), Headline(item, now: now).note, T("safe.over.open"), T("safe.over.stated", ""), T("remind.late")]
            for text in texts {
                XCTAssertNil(text.range(of: "zu spät|too late|trop tard|demasiado tarde|ya es tarde|troppo tardi|è tardi|tarde demais|é tarde|te laat|za późno|überfällig|overdue",
                                        options: [.regularExpression, .caseInsensitive]), "\(language): \(text)")
            }
            XCTAssertNotEqual(T("safe.act"), "safe.act")
        }
    }

    /// Mitteilungen sagen „handle bis dahin“, nicht „heute endet die Frist“.
    func testSafeRemindersAskToAct() throws {
        var analysis = try letter("innerhalb eines Monats nach Bekanntgabe Widerspruch")
        analysis.letterDate = "2026-02-12"
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let fires = ReminderPlan.fires(id: item.id, dueDates: item.dueDates, now: try day("2026-02-20"))
        XCTAssertEqual(fires.count, 3)
        XCTAssertTrue(fires.allSatisfy(\.isSafe))
        XCTAssertTrue(ReminderPlan.text(try XCTUnwrap(fires.last), title: "Brief").hasPrefix("Handle heute"))
    }

    // MARK: N14 Rechtsweg

    /// G = Gericht, F = fragen oder fremdsprachiges Schreiben ans Amt; nie eine deutsche Vorlage.
    static let routes = [
        "G|Un recours peut être interjeté dans les 30 jours auprès du Tribunal administratif.",
        "G|Contro la presente decisione è dato ricorso al Tribunale cantonale amministrativo entro 30 giorni.",
        "G|You may bring an action before the Administrative Court within one month.",
        "G|Puede interponer recurso contencioso-administrativo ante el Juzgado en el plazo de dos meses.",
        "G|Da decisão cabe recurso para o tribunal administrativo no prazo de 30 dias.",
        "G|Tegen dit besluit kunt u binnen zes weken beroep instellen bij de rechtbank.",
        "G|Od decyzji przysługuje skarga do sądu administracyjnego w terminie 30 dni.",
        "F|Un recours peut être formé contre cette décision dans les 30 jours.",
        "F|Contro la decisione può essere presentato reclamo scritto entro 30 giorni all'ufficio.",
        "F|You can appeal against this decision within 30 days.",
        "F|Contra esta resolución cabe recurso de reposición en el plazo de un mes.",
        "F|Pode apresentar reclamação por escrito no prazo de 15 dias.",
        "F|U kunt binnen zes weken bezwaar maken bij de gemeente.",
        "F|Odwołanie można wnieść w terminie 14 dni.",
        "F|Sie können sich innerhalb eines Monats gegen diesen Bescheid wehren.",
        "F|Gegen diese Entscheidung können Sie innerhalb eines Monats vorgehen."
    ]

    func testForeignNoticesNeverGetTheGermanTemplate() throws {
        for line in Self.routes {
            let quote = String(line.dropFirst(2))
            var analysis = try letter(quote)
            analysis.reply = .init(needed: true, subject: "Widerspruch", body: "Hiermit lege ich Widerspruch ein.")
            let remedy = try XCTUnwrap(Remedy.find(for: analysis), quote)
            XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "CH").contains(.objection), quote)
            XCTAssertNil(ReplyTemplates.aiReply(for: analysis, country: "CH"), quote)
            if line.hasPrefix("G") {
                XCTAssertEqual(remedy.way, .court, quote)
            } else {
                XCTAssertNotEqual(remedy.way, .court, quote)
                XCTAssertTrue(!remedy.choices.isEmpty || remedy.isForeignLetter, quote)
            }
        }
    }

    func testRouteQuestionOffersAWayOutAndTheAnswerCounts() throws {
        var analysis = try letter("Sie können sich innerhalb eines Monats gegen diesen Bescheid wehren.")
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let options = try XCTUnwrap(Remedy.find(for: analysis)).options
        XCTAssertEqual(options.map(\.title), ["An die Behörde schreiben", "Ans Gericht", "Etwas anderes", "Weiß ich nicht"])
        XCTAssertEqual(Letters.actionText(analysis.deadline, in: analysis), "Welcher Weg gilt?")
        item.choose(remedy: Remedy.Route.court.rawValue, for: analysis.deadline)
        analysis = try XCTUnwrap(item.analysis)
        XCTAssertEqual(Remedy.find(for: analysis)?.way, .court)
        XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection))
        item.choose(remedy: Remedy.Route.unknown.rawValue, for: analysis.deadline)
        analysis = try XCTUnwrap(item.analysis)
        XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection))
        item.choose(remedy: Remedy.Route.office.rawValue, for: analysis.deadline)
        analysis = try XCTUnwrap(item.analysis)
        XCTAssertTrue(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection))
        XCTAssertFalse(ReplyTemplates.draft(.objection, analysis: analysis, country: "DE").body.contains("Widerspruch ein"), "das Wort bleibt eine Lücke")
    }

    // MARK: K19, K20 Maschen

    func testPinCallbackAndFakeSummonsAreEnough() throws {
        for sign in ["Du sollst am Telefon deine PIN nennen.", "Du sollst Passwort und TAN schicken.", "They ask for your card details.",
                     "Du sollst sofort eine Handynummer zurückrufen.", "You must call back a mobile number at once.",
                     "Eine Vorladung per Post verlangt deine Bankdaten.", "Le courrier demande votre code secret.", "Podaj hasło do konta."] {
            var analysis = try letter("", kind: "none", sender: "police")
            analysis.scamSignsRaw = [sign]
            XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"), sign)
            // Auch ein angeblicher Termin steht dann nicht als Aufforderung da.
            analysis = try letter("Kommen Sie am 15.1.2027.", kind: "appear", sender: "police")
            analysis.scamSignsRaw = [sign]
            XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"), sign)
        }
    }

    func testOfficialFormLinkIsACalmHint() throws {
        for sender in ["authority", "health_insurance"] {
            var analysis = try letter("Füllen Sie das Formular innerhalb eines Monats nach Erhalt aus.", kind: "submit_documents", sender: sender)
            analysis.scamSignsRaw = ["Ein QR-Code führt zu einem Formular für deine Daten."]
            XCTAssertFalse(ScamCheck.isSuspicious(analysis, country: "DE"))
            XCTAssertEqual(ScamCheck.warnings(for: analysis, country: "DE"), [])
            XCTAssertEqual(ScamCheck.hints(for: analysis, country: "DE"), [T("scam.officialLink")])
            // Geht es um Konto, Karte oder ein zweites Zeichen, bleibt es ein Verdacht.
            for extra in ["Kontodaten sollen über einen QR-Code eingegeben werden.", "Du sollst deine PIN nennen."] {
                analysis.scamSignsRaw = ["Ein QR-Code führt zu einem Formular für deine Daten.", extra]
                XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"), extra)
            }
        }
        var bank = try letter("Antworten Sie innerhalb eines Monats.", kind: "respond", sender: "bank")
        bank.scamSignsRaw = ["Ein QR-Code führt zu einem Formular für deine Daten."]
        XCTAssertTrue(ScamCheck.isSuspicious(bank, country: "DE"))
    }

    // MARK: K21 Kündigung: erkennen oder fragen

    func testRewordedTerminationsAreSeenOrAsked() throws {
        var seen = 0, asked = 0
        for line in Kuendigungsliste.umschrieben {
            let parts = line.split(separator: "|").map(String.init)
            var analysis = try letter("", kind: "none", sender: parts[1], topic: parts[1] == "employer" ? "labour" : "tenancy")
            analysis.summary = parts[2]
            let kind = Termination.kind(of: analysis), question = Termination.asks(analysis)
            if parts[0] == "-" {
                XCTAssertNil(kind, line)
            } else {
                XCTAssertTrue(kind != nil || question != nil, line)
                if kind != nil { seen += 1 } else { asked += 1 }
            }
        }
        print("K21: erkannt", seen, "gefragt", asked)
    }

    func testTerminationQuestionIsAnsweredOnce() throws {
        var analysis = try letter("", kind: "none", sender: "employer", topic: "labour")
        analysis.summary = "Dein letzter Arbeitstag ist der 31. März."
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertTrue(item.asksTermination)
        XCTAssertTrue(item.needsLook)
        XCTAssertFalse(item.isTermination)
        item.answer(isTermination: true)
        XCTAssertTrue(item.isTermination)
        XCTAssertFalse(item.asksTermination)
        XCTAssertNotNil(Termination.unsure(try XCTUnwrap(item.analysis)), "die Antwort lässt sich ändern")
        item.answer(isTermination: false)
        XCTAssertFalse(item.isTermination)
        XCTAssertFalse(item.asksTermination)
    }

    /// Keine Wortliste kennt jede Umschreibung: Die Meldung der KI führt zur Frage, und ohne jedes Zeichen bleibt ein Satz zum Antippen.
    func testEveryJobOrHomeLetterHasAWayToSayTermination() throws {
        for (sender, topic) in [("employer", "labour"), ("landlord", "tenancy")] {
            var analysis = try letter("", kind: "none", sender: sender, topic: topic)
            analysis.summary = "Wir danken dir für alles und wünschen dir viel Glück."
            XCTAssertNil(Termination.asks(analysis))
            // K24: nicht mehr nur ein kleiner Satz, sondern die Frage mit Grund, und in der Liste bis zur Antwort „Kündigung? Bitte prüfen“.
            XCTAssertEqual(Termination.offer(analysis), .notice(sender == "employer" ? .job : .home))
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            XCTAssertTrue(item.needsLook)
            item.answer(isTermination: true)
            XCTAssertTrue(item.isTermination)
            item.answer(isTermination: false)
            XCTAssertFalse(item.isTermination)
            for reported in ["possible", "yes"] {
                analysis.terminationRaw = reported
                XCTAssertNil(Termination.kind(of: analysis), "die KI allein behauptet nichts")
                XCTAssertNotNil(Termination.asks(analysis))
            }
            // „Nein“ der KI entwarnt nie.
            analysis.terminationRaw = "none"
            analysis.summary = sender == "employer" ? "Dein letzter Arbeitstag ist der 31. März." : "Der Vermieter meldet Eigenbedarf an."
            XCTAssertNotNil(Termination.asks(analysis))
        }
        // Andere Absender: kein Satz, keine Frage.
        XCTAssertNil(Termination.offer(try demo()))
    }

    // MARK: Fund 35 Schwarze Balken

    func testBlackBarsAreNoSignAndNoReason() throws {
        var analysis = try letter("innerhalb eines Monats nach Bekanntgabe Widerspruch")
        let before = LetterCase(analysis: analysis, pages: [], country: "DE")
        analysis.scamSignsRaw = ["Das Aktenzeichen ist geschwärzt.", "Name und Anschrift sind von einem schwarzen Balken verdeckt.", "The file number is blacked out."]
        analysis.coveredRaw = []
        XCTAssertEqual(ScamCheck.warnings(for: analysis, country: "DE"), [])
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertEqual(item.deadline, before.deadline)
        XCTAssertEqual(item.deadlineIsOpen, before.deadlineIsOpen)
        XCTAssertEqual(Covered.questions(analysis), [])
        // Nennt der Satz eine Masche, bleibt er stehen.
        analysis.scamSignsRaw = ["Neben dem schwarzen Balken steht: Nennen Sie Ihre PIN."]
        XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"))
    }

    func testCoveredDateDeadlineOrAmountIsAskedNotGuessed() throws {
        var analysis = try letter("innerhalb eines Monats nach Bekanntgabe Widerspruch")
        // Auch wenn die KI trotzdem ein Datum meldet, zählt es nicht.
        analysis.coveredRaw = ["letter_date"]
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertNil(item.deadline)
        XCTAssertEqual(item.mainDeadline, .needsDay)
        XCTAssertEqual(Covered.questions(analysis), [T("covered.letter_date")])
        XCTAssertTrue(T("covered.letter_date").contains("tippe den Balken"))
        analysis = try letter("innerhalb ████ nach Bekanntgabe Widerspruch")
        analysis.coveredRaw = ["deadline", "amount"]
        XCTAssertNil(LetterCase(analysis: analysis, pages: [], country: "DE").deadline)
        XCTAssertEqual(Covered.questions(analysis).count, 2)
        // Ältere Antworten ohne das Feld bleiben lesbar.
        XCTAssertNil(try demo().coveredRaw)
    }
}
