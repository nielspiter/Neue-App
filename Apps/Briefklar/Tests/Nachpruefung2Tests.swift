import XCTest
@testable import Briefklar

/// Nachprüfung vom 28.12.2026, zweite Runde: Verdacht, hinterlegte Briefe, Kündigungen und Rechtsmittel.
@MainActor
final class Nachpruefung2Tests: XCTestCase {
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
        analysis.help.topic = topic
        analysis.help.level = "none"
        analysis.deadline.kind = kind
        analysis.deadline.basis = kind == "none" ? "none" : "after_receipt"
        analysis.deadline.quote = quote
        analysis.deadline.action = ""
        analysis.deadline.description = ""
        return analysis
    }

    private func day(_ text: String) throws -> Date { try XCTUnwrap(Letters.parseDay(text)) }

    // MARK: N9 Verdacht mal Dringlichkeit

    private let brokenIBAN = "DE89 3704 0044 0532 0130 01"

    private enum Case: String, CaseIterable { case court, objection, pay, appear, documents, dismissal, landlord, nothing, undated }
    private enum Doubt: String, CaseIterable { case none, misread, misreadAndSameSign, weak, voucher, link, two, cleared }

    private func build(_ what: Case, _ doubt: Doubt) throws -> LetterAnalysis {
        var analysis: LetterAnalysis
        switch what {
        case .court: analysis = try letter("Gegen diesen Bescheid kann innerhalb eines Monats Klage beim Verwaltungsgericht Köln erhoben werden.")
        case .objection: analysis = try letter("Gegen diesen Bescheid kann innerhalb eines Monats Widerspruch erhoben werden.")
        case .undated: analysis = try letter("Gegen diesen Bescheid kann innerhalb eines Monats Widerspruch erhoben werden.")
        case .pay: analysis = try letter("Zahlen Sie innerhalb eines Monats nach Erhalt.", kind: "pay")
        case .appear: analysis = try letter("Kommen Sie am 10.3.2027.", kind: "appear")
        case .documents: analysis = try letter("Schicken Sie die Unterlagen innerhalb eines Monats nach Erhalt.", kind: "submit_documents")
        case .dismissal: analysis = ScreenshotSupport.variant("termination", of: try demo())
        case .landlord: analysis = ScreenshotSupport.variant("landlord", of: try demo())
        case .nothing: analysis = try letter("", kind: "none")
        }
        if what == .appear {
            analysis.deadline.basis = "fixed_date"
            analysis.deadline.date = "2027-03-10"
        }
        if what == .undated { analysis.letterDate = "" }
        analysis.amounts = []
        analysis.references = []
        analysis.scamSignsRaw = []
        analysis.reply = .init(needed: true, subject: "Ihr Schreiben", body: "Bitte erklären Sie mir das Schreiben.")
        if [.court, .dismissal, .landlord].contains(what) { analysis.reply = .init(needed: false, subject: "", body: "") }
        switch doubt {
        case .none: break
        case .misread: analysis.references = [.init(label: "IBAN", value: brokenIBAN)]
        case .misreadAndSameSign:
            analysis.references = [.init(label: "IBAN", value: brokenIBAN)]
            analysis.scamSignsRaw = ["Die IBAN sieht ungewöhnlich aus."]
        case .weak: analysis.scamSignsRaw = ["Es fehlt ein Aktenzeichen."]
        case .voucher: analysis.scamSignsRaw = ["Der Brief verlangt Gutscheinkarten."]
        case .link: analysis.scamSignsRaw = ["Kontodaten sollen über einen QR-Code bestätigt werden."]
        case .two: analysis.scamSignsRaw = ["Es fehlt ein Aktenzeichen.", "Der Briefkopf hat Schreibfehler."]
        case .cleared: analysis.scamSignsRaw = ["Der Brief verlangt Gutscheinkarten.", "Es fehlt ein Aktenzeichen."]
        }
        return analysis
    }

    func testDoubtNeverHidesWhatIsUrgent() throws {
        for what in Case.allCases {
            let calm = LetterCase(analysis: try build(what, .none), pages: [], country: "DE")
            let calmMove = NextMove.pick(for: calm, try build(what, .none), asksReminder: true)
            for doubt in Doubt.allCases {
                let name = "\(what.rawValue) × \(doubt.rawValue)"
                let analysis = try build(what, doubt)
                let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                if doubt == .cleared { item.clearSuspicion() }
                // Gutschein, Krypto, Link und QR-Code genügen allein, ein schwaches Zeichen nicht.
                let isAlarm = [.voucher, .link, .two].contains(doubt)
                XCTAssertEqual(item.isSuspicious, isAlarm, name)
                XCTAssertEqual(item.hasWarning, isAlarm || doubt == .weak || doubt == .misreadAndSameSign, name)

                // Frist, Tag und Erinnerungen sind in jedem Fall dieselben.
                XCTAssertEqual(item.mainDeadline, calm.mainDeadline, name)
                XCTAssertEqual(item.deadline, calm.deadline, name)
                XCTAssertEqual(item.dueDates.map(\.date), calm.dueDates.map(\.date), name)
                XCTAssertEqual(item.needsLook, calm.needsLook, name)
                let headline = Headline(item, now: item.createdAt)
                XCTAssertEqual(headline.when, Headline(calm, now: calm.createdAt).when, name)
                // Gericht und Kündigung bleiben genannt.
                XCTAssertEqual(Remedy.find(for: analysis)?.way, what == .court ? .court : [.objection, .undated].contains(what) ? .letter : nil, name)
                XCTAssertEqual(Termination.kind(of: analysis), what == .dismissal ? .job : what == .landlord ? .home : nil, name)
                XCTAssertEqual(item.isTermination, [.dismissal, .landlord].contains(what), name)
                // Der Entwurf bleibt.
                XCTAssertEqual(ReplyTemplates.aiReply(for: analysis, country: "DE") == nil, [.court, .dismissal, .landlord].contains(what), name)
                XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE", checked: item.checkedValues).isEmpty, name)

                // „Erst prüfen“ verdrängt nur, was der Brief verlangt, nie ein Rechtsmittel.
                let demands = ![.court, .objection, .undated].contains(what)
                let hides = demands && (doubt == .two || [.voucher, .link].contains(doubt) && what != .appear) || doubt == .weak && what == .pay
                XCTAssertEqual(item.hidesDemand(analysis.deadline.kind), hides, name)
                if headline.when != nil { XCTAssertEqual([T("action.check"), T("action.check.link")].map(Headline.sentence).contains(headline.what), hides, name) }
                let move = NextMove.pick(for: item, analysis, asksReminder: true)
                if what == .undated {
                    XCTAssertEqual(move, .askLetterDate, name)
                } else if !hides {
                    XCTAssertEqual(move, calmMove, name)
                } else {
                    XCTAssertFalse([.remindPayment, .paymentData].contains(move), name)
                }

                // Die Mitteilung nennt immer die Frist.
                for offset in ReminderPlan.offsets {
                    let fire = ReminderFire(id: "x", date: .now, daysBefore: offset, isOpen: false)
                    let text = ReminderPlan.text(fire, title: item.reminderTitle, hasWarning: item.hasWarning)
                    XCTAssertTrue(text.hasSuffix(ReminderPlan.text(fire, title: item.reminderTitle)), name)
                    XCTAssertEqual(text.hasPrefix(T("notify.check")), item.hasWarning, name)
                    XCTAssertFalse(ReminderPlan.heading(fire) == T("title.check"), name)
                }

                // Vorlesen: Der Kündigungshinweis fehlt nie, bei Zweifel steht er vor der Behauptung.
                let spoken = Spoken.text(analysis, detailed: false, country: "DE", checked: item.checkedValues, isDoubtful: item.isDoubtful, due: "Bis 15. Januar: X.")
                if let kind = Termination.kind(of: analysis) { XCTAssertTrue(spoken.contains(Termination.text(country: "DE", kind: kind)), name) }
                XCTAssertEqual(spoken.hasPrefix(T("scam.title")), item.hasWarning, name)
                if item.isDoubtful {
                    XCTAssertTrue(spoken.contains("Bis 15. Januar"), name)
                    // Die Aufforderung steht nirgends vor „Das behauptet der Brief“.
                    let claim = try XCTUnwrap(spoken.range(of: T("scam.claim")))
                    XCTAssertFalse(spoken[..<claim.lowerBound].contains(analysis.inOneSentence), name)
                }
            }
        }
    }

    func testMisreadIBANIsOnlyAHint() throws {
        let analysis = try build(.pay, .misread)
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertFalse(item.isDoubtful)
        XCTAssertEqual(ScamCheck.warnings(for: analysis, country: "DE"), [])
        XCTAssertEqual(ScamCheck.hints(for: analysis), [T("scam.ibanInvalid", brokenIBAN)])
        XCTAssertTrue(ScamCheck.hints(for: analysis)[0].contains("mit dem Brief vergleichen, bevor du zahlst"))
        // „Stimmt“ an der Nummer nimmt den Hinweis weg.
        XCTAssertEqual(ScamCheck.hints(for: analysis, checked: [ReplyTemplates.key(0, analysis.references[0])]), [])
    }

    func testOnlyIndependentSignsCount() throws {
        var analysis = try letter("Zahlen Sie sofort.", kind: "pay")
        func count() -> Int { ScamCheck.evidence(for: analysis, country: "DE").count }
        // Dreimal das Konto ist ein Zeichen.
        analysis.references = [.init(label: "IBAN", value: "AT61 1904 3002 3457 3201")]
        analysis.scamSignsRaw = ["Das Konto liegt im Ausland.", "Die IBAN passt nicht zur Behörde.", " "]
        XCTAssertEqual(count(), 1)
        XCTAssertFalse(ScamCheck.isSuspicious(analysis, country: "DE"))
        analysis.scamSignsRaw = ["Das Konto liegt im Ausland.", "Der Brief droht mit Verhaftung."]
        XCTAssertEqual(count(), 2)
        // Zweimal Zeitdruck ist auch nur eins.
        analysis.references = []
        analysis.scamSignsRaw = ["Du sollst in 24 Stunden zahlen.", "Der Brief droht mit Pfändung."]
        XCTAssertEqual(count(), 1)
    }

    func testClearingTheSuspicionRestoresTheLetter() throws {
        let item = LetterCase(analysis: ScreenshotSupport.variant("scam", of: try demo()), pages: [], country: "DE")
        XCTAssertTrue(item.isSuspicious)
        let before = item.reminderKey
        item.clearSuspicion()
        XCTAssertFalse(item.isDoubtful)
        XCTAssertFalse(item.title == T("title.check"))
        XCTAssertFalse(item.reminderKey == before, "die Mitteilungen werden neu geschrieben")
        XCTAssertEqual(ScamCheck.warnings(for: try XCTUnwrap(item.analysis), country: "DE", checked: item.checkedValues), [])
    }

    // MARK: N10 Brief lag bei der Post

    func testDepositQuestionIsAskedWhereTheTrapExists() {
        XCTAssertTrue(Deposit.asks(country: "AT", senderKind: "authority", quote: "binnen vier Wochen"))
        XCTAssertTrue(Deposit.asks(country: "CH", senderKind: "authority", quote: "innert 30 Tagen"))
        XCTAssertTrue(Deposit.asks(country: "CH", senderKind: "court", quote: ""))
        XCTAssertTrue(Deposit.asks(country: "DE", senderKind: "authority", quote: "einen Monat nach Zustellung"))
        XCTAssertTrue(Deposit.asks(country: "DE", senderKind: "court", quote: ""))
        XCTAssertFalse(Deposit.asks(country: "DE", senderKind: "authority", quote: "einen Monat nach Bekanntgabe"))
        XCTAssertFalse(Deposit.asks(country: "AT", senderKind: "utility", quote: "binnen 14 Tagen"))
        XCTAssertTrue(Deposit.text(country: "AT").contains("Verständigung"))
        XCTAssertTrue(Deposit.text(country: "CH").contains("siebte Tag"))
        XCTAssertTrue(Deposit.text(country: "DE").contains("Umschlag"))
    }

    func testDepositedLetterCountsFromTheFirstCollectionDay() throws {
        let analysis = ScreenshotSupport.variant("deposit", of: try demo())
        let item = LetterCase(analysis: analysis, pages: [], country: "AT")
        let sent = try XCTUnwrap(analysis.letterDay(now: item.createdAt))
        // N13: Ohne Angabe zählt das Briefdatum selbst.
        let safe = item.rule(for: analysis.deadline, in: analysis)
        XCTAssertFalse(safe.isEstimated)
        XCTAssertTrue(safe.isSafe)
        XCTAssertEqual(safe.date, DeadlineRules.end(start: sent, amount: 4, unit: "weeks", country: "AT", isOfficial: true)?.date)
        // Abgeholt eine Woche nach dem ersten Abholtag: Der Abholtag ergäbe eine zu späte Frist.
        let first = sent.addingTimeInterval(3 * 86_400), collected = sent.addingTimeInterval(10 * 86_400)
        item.confirmReceipt(collected)
        let late = try XCTUnwrap(item.dueDates.first?.stated)
        XCTAssertEqual(item.deadline, safe.date)
        item.confirmReceipt(first)
        XCTAssertLessThan(try XCTUnwrap(item.dueDates.first?.stated), late)
        XCTAssertEqual(item.deadline, safe.date)
        XCTAssertFalse(item.deadlineIsOpen)
        // „Ich weiß den Tag nicht“: nur das sichere Datum, ohne zweite Zeile.
        item.clearReceipt()
        XCTAssertNil(item.receivedAt)
        XCTAssertNil(item.dueDates.first?.stated)
        XCTAssertEqual(item.deadline, safe.date)
    }

    // MARK: Kündigung ohne Fristsatz, acht Sprachen

    func testTerminationIsSeenWithoutTheWord() throws {
        let job = ["Wir beenden das Arbeitsverhältnis zum 31. März.", "Your employment will end on 31 March.", "Nous mettons fin à votre contrat de travail au 31 mars.",
                   "Su contrato de trabajo termina el 31 de marzo.", "Il rapporto di lavoro è risolto dal 31 marzo.", "O seu contrato de trabalho termina a 31 de março.",
                   "Uw arbeidsovereenkomst eindigt op 31 maart.", "Rozwiązujemy umowę o pracę z dniem 31 marca."]
        let home = ["Das Mietverhältnis endet am 31. März.", "Your tenancy will end on 31 March.", "Nous mettons fin au bail au 31 mars.",
                    "El contrato de alquiler termina el 31 de marzo.", "Il contratto di locazione è risolto dal 31 marzo.", "O contrato de arrendamento termina a 31 de março.",
                    "De huurovereenkomst eindigt op 31 maart.", "Rozwiązujemy umowę najmu z dniem 31 marca."]
        let leave = ["Räumen Sie die Wohnung bis zum 31. März.", "You must vacate the flat by 31 March.", "Vous devez quitter le logement avant le 31 mars.",
                     "Debe abandonar la vivienda antes del 31 de marzo.", "Deve lasciare l'appartamento entro il 31 marzo.", "Tem de sair da habitação até 31 de março.",
                     "U moet de woning voor 31 maart verlaten.", "Proszę opuścić mieszkanie do 31 marca."]
        for (sentences, sender, kind) in [(job, "employer", Termination.Kind.job), (home, "landlord", .home), (leave, "landlord", .home)] {
            for sentence in sentences {
                var analysis = try letter("", kind: "none", sender: sender)
                analysis.summary = sentence
                XCTAssertEqual(Termination.kind(of: analysis), kind, sentence)
                let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                XCTAssertEqual(item.urgency, .high, sentence)
                XCTAssertTrue(item.needsLook, sentence)
                XCTAssertEqual(analysis.neededHelp.level, "lawyer", sentence)
                XCTAssertEqual(analysis.neededHelp.topic, kind == .job ? "labour" : "tenancy", sentence)
                XCTAssertTrue(Headline(item, now: .now).note.hasSuffix(kind == .job ? T("termination.short") : T("termination.home.short")), sentence)
            }
        }
        // Anwalt oder Hausverwaltung schreibt für den Vermieter.
        var agent = try letter("", kind: "none", sender: "other", topic: "tenancy")
        agent.summary = home[0]
        XCTAssertEqual(Termination.kind(of: agent), .home)
    }

    func testOrdinaryLettersAreNoTermination() throws {
        let calm: [(String, String)] = [
            ("landlord", "Die Miete steigt ab März um 40 Euro."), ("landlord", "Zahlen Sie die Miete, sonst droht die Kündigung."),
            ("landlord", "Wir bestätigen Ihre Kündigung zum 31. März."), ("landlord", "Der Handwerker kommt am Montag in die Wohnung."),
            ("landlord", "Nous confirmons la fin de votre bail."), ("landlord", "If you do not pay, we may terminate the lease."),
            ("employer", "Deine Lohnabrechnung für März liegt bei."), ("employer", "Dein Urlaub endet am 31. März."),
            ("utility", "Wir beenden den Vertrag."), ("school", "Das Schuljahr endet im Juni.")]
        for (sender, sentence) in calm {
            var analysis = try letter("", kind: "none", sender: sender)
            analysis.summary = sentence
            XCTAssertNil(Termination.kind(of: analysis), sentence)
        }
    }

    func testLandlordRuleDependsOnTheCountry() {
        XCTAssertTrue(Termination.text(country: "DE", kind: .home).contains("574b"))
        XCTAssertTrue(Termination.text(country: "AT", kind: .home).contains("vier Wochen"))
        XCTAssertTrue(Termination.text(country: "CH", kind: .home).contains("30 Tage"))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            XCTAssertFalse(Termination.title(.home) == Termination.title(.job), language)
            for country in ["DE", "AT", "CH"] {
                XCTAssertFalse(Termination.text(country: country, kind: .home) == Termination.text(country: country, kind: .job), "\(language) \(country)")
            }
        }
    }

    // MARK: L1 bis L6

    func testTheOpenedRemedyWins() throws {
        let tax = try letter("Gegen diesen Bescheid ist der Einspruch gegeben. Eine Klage ist erst nach Abschluss des Einspruchs möglich.")
        XCTAssertEqual(Remedy.find(for: tax)?.word, "Einspruch")
        XCTAssertEqual(Remedy.find(for: tax)?.way, .letter)
        let court = try letter("Ein Widerspruch ist nicht zulässig. Gegen den Bescheid kann Klage beim Verwaltungsgericht Köln erhoben werden.")
        XCTAssertEqual(Remedy.find(for: court)?.word, "Klage")
        XCTAssertEqual(Remedy.find(for: court)?.place, "Verwaltungsgericht Köln")
        // Eröffnet der Brief zwei Wege, wählt die App keinen aus.
        let both = try letter("Dagegen kann Widerspruch erhoben werden. Außerdem kann Klage erhoben werden.")
        XCTAssertFalse(Remedy.find(for: both)?.way == .letter)
    }

    func testCourtIsSeenWithoutTheUsualWord() throws {
        XCTAssertEqual(Remedy.find(for: try letter("Die Frist zur Klageerhebung beim Sozialgericht beträgt einen Monat."))?.word, "Klage")
        for quote in ["Der Bescheid kann binnen eines Monats beim Verwaltungsgericht Köln angefochten werden.",
                      "Sie können innerhalb von zwei Wochen Antrag auf gerichtliche Entscheidung stellen.",
                      "Wenden Sie sich innerhalb eines Monats an das Sozialgericht."] {
            let analysis = try letter(quote)
            XCTAssertEqual(Remedy.find(for: analysis)?.way, .court, quote)
            XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection), quote)
        }
        let plain = try letter("Der Widerspruch ist an die Behörde gerichtet einzulegen.")
        XCTAssertEqual(Remedy.find(for: plain)?.way, .letter)
        XCTAssertNil(Remedy.find(for: try letter("Zahlen Sie an das Amtsgericht.", kind: "pay")))
    }

    func testAtCourtDocumentsComeFirstWithoutExtension() throws {
        let court = ReplyTemplates.kinds(for: try letter("Gegen den Bescheid kann Klage beim Sozialgericht erhoben werden."), country: "DE")
        XCTAssertEqual(court.first, .documents)
        XCTAssertFalse(court.contains(.extensionRequest))
        XCTAssertTrue(ReplyTemplates.kinds(for: try letter("Schicken Sie die Unterlagen.", kind: "submit_documents"), country: "DE").contains(.extensionRequest))
    }

    func testMoreNumbersAreCoveredBeforeSending() {
        for word in ["versicherungs-nummer", "sv nummer", "kv nr", "n° avs", " née le", " nato il"] {
            XCTAssertTrue(AppRecipe.redactedWords.contains(word), word)
        }
        XCTAssertFalse(AppRecipe.redactedWords.contains { "signé le 3 mars".contains($0) })
    }

    // MARK: L7, L8

    func testConfirmedOtherDeadlineChangesTheReminder() throws {
        var analysis = try demo()
        var other = analysis.deadline
        other.kind = "submit_documents"
        other.basis = "fixed_date"
        other.date = "2027-03-10"
        other.quote = "Unterlagen bis 11.3.2027"
        analysis.deadline = other
        other.kind = "respond"
        other.date = "2027-03-20"
        other.quote = "Antwort bis 21.3.2027"
        analysis.otherDeadlinesRaw = [other]
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        // Die weitere Frist, nicht die wichtigste oben auf der Seite.
        let found = try XCTUnwrap(item.analysis?.otherDeadlines.first)
        let before = item.reminderKey
        item.confirm(found)
        XCTAssertFalse(item.reminderKey == before)
    }

    /// K9: „Seite 2 fehlt“ steht auf der Hauptseite; dort könnte eine Frist stehen.
    func testMissingPageIsAHintOnTheMainPage() throws {
        var analysis = try demo()
        analysis.note = "  Seite 2 fehlt.\n"
        XCTAssertEqual(analysis.pageHint, "Seite 2 fehlt.")
        analysis.note = " \n"
        XCTAssertNil(analysis.pageHint)
    }

    func testMissingDayNamesBothReasons() {
        let future = ["de": "Zukunft", "en": "future", "fr": "futur", "es": "futuro", "it": "futuro", "pt": "futuro", "nl": "toekomst", "pl": "przyszłości"]
        for (language, word) in future {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            for key in ["deadline.needsDay.arrival", "deadline.needsDay.letter", "receipt.body.noDate"] {
                XCTAssertTrue(T(key).contains(word), "\(language) \(key)")
            }
        }
    }
}
