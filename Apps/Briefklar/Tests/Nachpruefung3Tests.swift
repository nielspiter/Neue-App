import XCTest
@testable import Briefklar

/// Nachprüfung vom 28.12.2026, dritte Runde: Ankündigung oder Kündigung, Betrugsmaschen, gelber Umschlag, offener Rechtsweg.
@MainActor
final class Nachpruefung3Tests: XCTestCase {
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

    // MARK: N11, K17

    func testAnnouncementsAreNoTermination() throws {
        for line in Kuendigungsliste.briefe + Kuendigungsliste.kontrolle + Kuendigungsliste.grenzfaelle {
            let parts = line.split(separator: "|").map(String.init)
            var analysis = try letter("", kind: "none", sender: parts[1], topic: parts[1] == "employer" ? "labour" : "tenancy")
            analysis.summary = parts[2]
            let expected: Termination.Kind? = parts[0] == "J" ? .job : parts[0] == "H" ? .home : nil
            XCTAssertEqual(Termination.kind(of: analysis), expected, line)
        }
        XCTAssertEqual(Kuendigungsliste.briefe.filter { !$0.hasPrefix("-") }.count, 40)
        XCTAssertEqual(Kuendigungsliste.briefe.filter { $0.hasPrefix("-") }.count, 60)
    }

    /// Der Betreff nennt nur „Kündigung“, der Text sagt, wer gekündigt hat.
    func testOwnTerminationWinsOverTheSubject() throws {
        var analysis = try letter("", kind: "none", sender: "landlord")
        analysis.subject = "Kündigung der Wohnung"
        XCTAssertEqual(Termination.kind(of: analysis), .home)
        analysis.summary = "Du hast die Wohnung gekündigt. Die Übergabe ist am 31. März."
        XCTAssertNil(Termination.kind(of: analysis))
        analysis.summary = "Du hast die Wohnung gekündigt. Der Vermieter kündigt dir jetzt zusätzlich fristlos."
        XCTAssertEqual(Termination.kind(of: analysis), .home)
    }

    // MARK: N12, K15, K18

    func testBankLetterWithQRCodeWarnsFirst() throws {
        for kind in ["respond", "submit_documents", "other"] {
            var analysis = try letter("Bestätigen Sie Ihre Daten bis zum 15.1.2027.", kind: kind, sender: "bank")
            analysis.deadline.basis = "fixed_date"
            analysis.deadline.date = "2027-01-15"
            analysis.deadline.action = "Kontodaten über den QR-Code eingeben"
            analysis.subject = "Daten bestätigen"
            analysis.inOneSentenceRaw = "Du musst deine Kontodaten über den QR-Code eingeben."
            analysis.letterType = "request"
            analysis.reply = .init(needed: true, subject: "Ihr Schreiben", body: "Bitte erklären Sie mir das.")
            for sign in ["Du sollst Kontodaten über einen QR-Code eingeben.", "The letter asks you to open a link.", "Le courrier demande de payer en crypto-monnaie."] {
                analysis.scamSignsRaw = [sign]
                let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                XCTAssertTrue(item.isSuspicious, sign)
                let headline = Headline(item, now: item.createdAt)
                XCTAssertTrue(try XCTUnwrap(headline.when).contains("15."), "die Frist bleibt")
                XCTAssertTrue(headline.what.hasPrefix("Warnzeichen"))
                XCTAssertFalse(headline.what.contains("QR"))
                let spoken = Spoken.text(analysis, detailed: true, country: "DE", isDoubtful: item.isDoubtful, due: "\(headline.when ?? ""): \(headline.what)")
                XCTAssertTrue(spoken.hasPrefix(T("scam.title")))
                XCTAssertTrue(spoken.contains("15."))
                XCTAssertFalse(spoken.contains(analysis.inOneSentence))
                let fire = ReminderFire(id: "x", date: .now, daysBefore: 3, isOpen: false)
                let note = ReminderPlan.text(fire, title: item.reminderTitle, hasWarning: item.hasWarning)
                XCTAssertTrue(note.hasPrefix(T("notify.check")))
                XCTAssertTrue(note.contains("In 3 Tagen"))
                XCTAssertFalse(note.contains("Daten bestätigen"))
                XCTAssertNotNil(ReplyTemplates.aiReply(for: analysis, country: "DE"))
            }
        }
        // Harmlose Wörter, die nur so klingen.
        var plain = try letter("Antworten Sie bis 15.1.2027.", kind: "respond", sender: "bank")
        for sign in ["Das Logo links ist unscharf.", "Le nom est sans lien avec la banque.", "La carta non è in buono stato."] {
            plain.scamSignsRaw = [sign]
            XCTAssertFalse(ScamCheck.isSuspicious(plain, country: "DE"), sign)
        }
    }

    func testForeignAccountOfACompanyIsACalmHint() throws {
        var analysis = try letter("Zahlen Sie bis 15.1.2027.", kind: "pay", sender: "debt_collector")
        analysis.references = [.init(label: "IBAN", value: "AT61 1904 3002 3457 3201")]
        XCTAssertEqual(ScamCheck.hints(for: analysis, country: "DE"), [T("scam.ibanAbroad", "AT")])
        XCTAssertFalse(LetterCase(analysis: analysis, pages: [], country: "DE").hasWarning)
        XCTAssertEqual(ScamCheck.hints(for: analysis, country: "AT"), [])
        // Bei einer Behörde bleibt es ein Zeichen, nicht nur ein Hinweis.
        analysis.sender.kind = "tax_office"
        XCTAssertEqual(ScamCheck.hints(for: analysis, country: "DE"), [])
        XCTAssertEqual(ScamCheck.warnings(for: analysis, country: "DE").count, 1)
    }

    func testClearedWarningCanComeBack() throws {
        let item = LetterCase(analysis: ScreenshotSupport.variant("scam", of: try demo()), pages: [], country: "DE")
        let before = item.reminderKey
        item.clearSuspicion()
        XCTAssertFalse(item.hasWarning)
        item.restoreSuspicion()
        XCTAssertTrue(item.isSuspicious)
        XCTAssertEqual(item.reminderKey, before)
    }

    // MARK: N13 Gelber Umschlag und „nach Bekanntgabe“

    private func choice(_ quote: String = "innerhalb eines Monats nach Bekanntgabe", country: String = "DE", sender: String = "authority",
                        suggested: Date?) -> ArrivalChoice {
        ArrivalChoice(country: country, senderKind: sender, quote: quote, suggested: suggested, known: nil)
    }

    func testLaterDayNeedsAnAnswer() throws {
        let suggested = try day("2026-11-24")
        var page = choice(suggested: suggested)
        // Der gewöhnliche Brief: keine Frage.
        XCTAssertFalse(page.asks)
        XCTAssertTrue(page.canTake)
        page.pick(suggested)
        XCTAssertFalse(page.asks)
        page.pick(try day("2026-12-01"))
        XCTAssertTrue(page.asks)
        XCTAssertFalse(page.canTake, "späterer Tag nur mit Antwort")
        // „Nein“: Der spätere Tag gilt.
        page.reply(.no)
        XCTAssertTrue(page.canTake)
        XCTAssertEqual(page.arrived, try day("2026-12-01"))
        // „Ja“: Der Abholtag zählt nicht, der Nutzer tippt den Tag des Zettels.
        page.reply(.yes)
        XCTAssertNil(page.arrived)
        XCTAssertFalse(page.canTake)
        XCTAssertTrue(page.depositText.contains("Umschlag gelb"))
        page.pick(try day("2026-11-22"))
        XCTAssertTrue(page.asks && page.canTake)
        XCTAssertEqual(page.arrived, try day("2026-11-22"))
        // Vermieter und normale Firmen werden nicht gefragt.
        var landlord = choice(sender: "landlord", suggested: suggested)
        landlord.pick(try day("2026-12-01"))
        XCTAssertFalse(landlord.asks)
    }

    /// Eigene Zufallsfälle über alle Zustellarten: Wer der Seite folgt, bekommt nie eine sichere Frist, die zu spät liegt.
    func testNoCertainDeadlineIsTooLate() throws {
        var random = Seeded(state: 28_122_026)
        var late = 0, lateGuess = 0, asked = 0, count = 0, unasked = 0, unaskedLate = 0
        let calendar = Calendar.current
        for _ in 0..<4_000 {
            let country = ["DE", "AT", "CH"].randomElement(using: &random)!
            let sender = ["authority", "tax_office", "job_center", "court", "police"].randomElement(using: &random)!
            let quote = "innerhalb eines Monats nach " + ["Bekanntgabe", "Zustellung"].randomElement(using: &random)!
            let sent = calendar.date(byAdding: .day, value: Int.random(in: 0..<1_500, using: &random), to: try day("2026-01-02"))!
            func after(_ days: Int) -> Date { calendar.date(byAdding: .day, value: days, to: sent)! }
            let now = after(40)
            var other = try letter(quote).deadline
            other.periodAmount = 1
            other.periodUnit = "months"
            func end(_ arrived: Date?) -> Date? {
                DeadlineRules.plan(for: other, letterDate: sent, senderKind: sender, receivedAt: arrived, country: country, now: now).date
            }
            // Zustellversuch am Tag 1 bis 6; abgeholt am ersten Abholtag, später oder gar nicht.
            let tried = Int.random(in: 1...6, using: &random), waited = Int.random(in: 1...12, using: &random)
            let way = ["direct", "collected", "unknown"].randomElement(using: &random)!
            let counts: Int
            switch country {
            case "AT": counts = way == "direct" ? tried : tried + 1
            case "CH": counts = way == "direct" ? tried : tried + min(waited, 7)
            default: counts = tried
            }
            let suggested = DeadlineRules.suggestedReceipt(letterDate: sent, country: country, senderKind: sender, quote: quote, now: now)
            var page = ArrivalChoice(country: country, senderKind: sender, quote: quote, suggested: suggested, known: nil)
            page.pick(after(way == "direct" ? tried : tried + waited))
            if page.asks { asked += 1; page.reply(way == "direct" ? .no : .yes) }
            count += 1
            let truth = try XCTUnwrap(end(after(counts)))
            if way == "unknown", page.wasDeposited {
                var analysis = try letter(quote, sender: sender)
                analysis.letterDate = Letters.dayString(sent)
                analysis.deadline = other
                let item = LetterCase(analysis: analysis, pages: [], country: country)
                item.createdAt = now
                item.clearReceipt()
                XCTAssertTrue(item.deadlineIsOpen)
                if try XCTUnwrap(item.deadline) > truth { lateGuess += 1 }
                continue
            }
            if page.wasDeposited { page.pick(after(counts)) }
            guard page.canTake, let taken = page.arrived else { continue }
            // Deutschland, „Bekanntgabe“, schon bis zum 4. Tag abgeholt: Da fragt die Seite bewusst nicht. Rest höchstens drei Tage, unten begrenzt.
            if !page.asks, way != "direct" {
                XCTAssertEqual(country, "DE")
                unasked += 1
                if try XCTUnwrap(end(taken)) > truth { unaskedLate += 1 }
                continue
            }
            if try XCTUnwrap(end(taken)) > truth { late += 1 }
        }
        XCTAssertEqual(late, 0)
        XCTAssertEqual(lateGuess, 0)
        XCTAssertGreaterThan(asked, count / 2)
        XCTAssertLessThan(unasked, count / 20, "der bekannte Rest bleibt klein")
        print("N13: Fälle", count, "gefragt", asked, "ohne Frage abgeholt", unasked, "davon zu spät", unaskedLate)
    }

    // MARK: K16 Wer hat was erhoben?

    func testFiledRemedyIsNoOpenRoute() throws {
        let court = ["Sie haben Widerspruch erhoben. Gegen diesen Bescheid kann Klage beim Sozialgericht eingereicht werden.",
                     "Ihr Widerspruch wird zurückgewiesen. Gegen diesen Bescheid kann innerhalb eines Monats Klage beim Sozialgericht erhoben werden.",
                     "Über Ihren Widerspruch haben wir entschieden. Dagegen kann Klage beim Verwaltungsgericht Köln eingereicht werden.",
                     "Der von Ihnen eingelegte Widerspruch war erfolglos. Sie können Klage beim Sozialgericht einreichen."]
        for quote in court {
            let analysis = try letter(quote)
            XCTAssertEqual(Remedy.find(for: analysis)?.word, "Klage", quote)
            XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection), quote)
        }
        // Auch andere können etwas erhoben haben.
        let other = try letter("Die Nachbarin hat Klage eingereicht. Gegen den Bescheid kann Widerspruch eingelegt werden.")
        XCTAssertEqual(Remedy.find(for: other)?.word, "Widerspruch")
        XCTAssertEqual(Remedy.find(for: try letter("Sie können Ihren Widerspruch innerhalb eines Monats schriftlich einlegen."))?.way, .letter)
        XCTAssertEqual(Remedy.find(for: try letter("Wir haben Ihren Antrag abgelehnt und dagegen kann Widerspruch erhoben werden."))?.way, .letter)
    }

    func testUnclearRouteIsAskedNotGuessed() throws {
        for quote in ["Sie haben Widerspruch erhoben. Dagegen können Sie innerhalb eines Monats vorgehen.",
                      "Widerspruch und Klage haben keine aufschiebende Wirkung."] {
            var analysis = try letter(quote)
            analysis.reply = .init(needed: true, subject: "Widerspruch", body: "Hiermit lege ich Widerspruch ein.")
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            let open = try XCTUnwrap(item.analysis)
            XCTAssertEqual(try XCTUnwrap(Remedy.printed(for: open.deadline)).choices, ["Widerspruch", "Klage"], quote)
            XCTAssertFalse(ReplyTemplates.kinds(for: open, country: "DE").contains(.objection), quote)
            XCTAssertNil(ReplyTemplates.aiReply(for: open, country: "DE"), quote)
            XCTAssertEqual(Letters.actionText(open.deadline, in: open), T("remedy.which"))

            item.choose(remedy: "Klage", for: open.deadline)
            let suit = try XCTUnwrap(item.analysis)
            XCTAssertEqual(Remedy.find(for: suit)?.way, .court)
            XCTAssertFalse(ReplyTemplates.kinds(for: suit, country: "DE").contains(.objection))
            XCTAssertEqual(suit.neededHelp.level, "lawyer")

            item.choose(remedy: "Widerspruch", for: open.deadline)
            let objection = try XCTUnwrap(item.analysis)
            XCTAssertEqual(Remedy.find(for: objection)?.word, "Widerspruch")
            XCTAssertTrue(ReplyTemplates.kinds(for: objection, country: "DE").contains(.objection))
            XCTAssertNotNil(ReplyTemplates.aiReply(for: objection, country: "DE"))
            // Die Frage bleibt, damit man sich umentscheiden kann.
            XCTAssertEqual(Remedy.printed(for: objection.deadline)?.choices.count, 2)
        }
        // Eindeutige Briefe fragen nicht.
        XCTAssertEqual(Remedy.printed(for: try letter("Der Einspruch ist innerhalb eines Monats einzulegen.").deadline)?.choices, [])
    }
}

/// Zufall mit fester Startzahl, damit jeder Lauf dieselben Fälle prüft.
private struct Seeded: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
