import XCTest
@testable import Briefklar

/// Nachprüfung vom 28.12.2026, sechste Runde: feste Tafel (`Prueftafel`) mit allen Fällen der Prüfung, je mit und ohne Meldung der KI.
@MainActor
final class Nachpruefung6Tests: XCTestCase {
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

    private func letter(_ sender: String, _ kind: String, action: String, text: String, signs: [String] = [], topic: String = "general") throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        var analysis = try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
        analysis.otherDeadlinesRaw = nil
        analysis.sender = .init(name: "Absender", kind: sender)
        analysis.letterType = "other"
        analysis.subject = "Mitteilung"
        analysis.inOneSentenceRaw = text
        analysis.summary = text
        analysis.keyPoints = []
        analysis.references = []
        analysis.steps = []
        analysis.scamSignsRaw = signs
        analysis.help = .init(level: "none", topic: topic, reason: "")
        analysis.reply = .init(needed: false, subject: "", body: "")
        analysis.deadline.kind = kind
        analysis.deadline.basis = kind == "none" ? "none" : "fixed_date"
        analysis.deadline.date = "2027-01-15"
        analysis.deadline.quote = kind == "none" ? "" : kind == "objection" ? "\(action.prefix(while: { $0 != " " })) bis 15.01.2027" : "bis 15.01.2027"
        analysis.deadline.action = action
        analysis.deadline.description = ""
        let amount = Letters.numbers(in: "\(action) \(text)").first ?? 100
        analysis.amounts = kind == "pay" ? [.init(label: "Betrag", value: amount, currency: "EUR", uncertain: false)] : []
        return analysis
    }

    private func level(_ item: LetterCase, _ analysis: LetterAnalysis) -> String {
        item.isSuspicious ? "ALARM" : item.hasWarning ? "Warnung" : ScamCheck.hints(for: analysis, country: "DE").isEmpty ? "still" : "Hinweis"
    }

    private static let forbidden = "\\blink|\\bcode\\b|\\bqr|scan|zeskan|escane|enlace|\\blien\\b|código|codice|\\bkod|www|aufrufen"

    /// N17, N19, K28, K29: Stufe und Überschrift jeder Zeile, einmal mit und einmal ohne Zeichen der KI.
    func testTableOfSignsAndHeadlines() throws {
        let now = try XCTUnwrap(Letters.parseDay("2026-12-28"))
        for line in Prueftafel.masche + Prueftafel.betrug + Prueftafel.echt + Prueftafel.ruhig + Prueftafel.alarm + Prueftafel.zahlung + Prueftafel.seite + Prueftafel.frisch {
            let p = line.components(separatedBy: "|")
            for (signs, wanted, title) in [([p[2]], p[5], p[6]), ([], p[7], p[8])] where !wanted.isEmpty {
                let analysis = try letter(p[0], p[1], action: p[3], text: p[4], signs: signs)
                let item = LetterCase(analysis: analysis, pages: [], country: "DE", now: now)
                let what = Headline(item, now: now).what
                XCTAssertEqual(level(item, analysis), wanted, "\(signs) \(line)")
                XCTAssertEqual(what, title, "\(signs) \(line)")
                let task = what.replacingOccurrences(of: "Seite selbst öffnen, nicht über den Code", with: "")
                XCTAssertNil(task.range(of: Self.forbidden, options: [.regularExpression, .caseInsensitive]), "\(what) | \(line)")
            }
        }
        XCTAssertTrue(LinkTask.rules.allSatisfy(\.isValid))
    }

    /// N19: Beim Zahlen ans Amt steht der ruhige Satz, auch beim Vorlesen, und kein Schritt nennt den Code.
    func testPayingAnOfficeByCodeSaysWhatToCheck() throws {
        for line in Prueftafel.zahlung {
            let p = line.components(separatedBy: "|")
            var analysis = try letter(p[0], p[1], action: p[3], text: "Du hast falsch geparkt. \(p[3]).")
            analysis.steps = [.init(title: p[3], detail: "Alles aufheben. QR-Code scannen.")]
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            XCTAssertEqual(ScamCheck.hints(for: analysis, country: "DE"), [T("scam.officialPay")], line)
            XCTAssertTrue(Spoken.text(analysis, detailed: false, country: "DE", isDoubtful: false).contains(T("scam.officialPay")), line)
            XCTAssertEqual(LinkTask.safe(analysis.inOneSentence, in: analysis), "Du hast falsch geparkt. \(p[8])", line)
            XCTAssertEqual(item.steps.first?.title, String(p[8].dropLast()), line)
            XCTAssertEqual(item.steps.first?.detail, "Alles aufheben. \(T("scam.openYourself"))", line)
        }
        // Gewöhnliche Zahlung ohne Link: kein Hinweis. Daten eingeben wird nie zu einer Aufgabe ohne Link gekürzt.
        XCTAssertEqual(ScamCheck.hints(for: try letter("tax_office", "pay", action: "412 € zahlen", text: "Du sollst 412 € nachzahlen."), country: "DE"), [])
        let data = try letter("authority", "pay", action: "Kartendaten über den Link eingeben und zahlen", text: "Mitteilung.")
        XCTAssertEqual(Letters.actionText(data.deadline, in: data), T("action.pay"))
    }

    /// Eine Kurz-Adresse verdeckt auch den Termin, allein und neben einem Link: nicht milder als vorher.
    func testShortAddressHidesTheAppointment() throws {
        for signs in [["Eine Kurz-Adresse (bit.ly) steht im Brief."], ["Ein QR-Code führt zur Zahlung.", "Eine Kurz-Adresse (bit.ly) steht im Brief."]] {
            let analysis = try letter("police", "appear", action: "zum Termin gehen", text: "Du sollst kommen.", signs: signs)
            XCTAssertTrue(ScamCheck.hidesDemand("appear", in: analysis, country: "DE"), "\(signs)")
        }
    }

    /// N18: Lohn, Gehalt und Dienstplan sind Wörter zur Arbeit, auch wenn die KI den Absender nur „Firma“ nennt.
    func testPayslipFromACompanyIsAboutWork() throws {
        let loud = try letter("company", "none", action: "", text: "Deine Lohnabrechnung liegt bei. Es ist die letzte, ab Februar brauchen wir dich nicht mehr.")
        XCTAssertEqual(Termination.offer(loud), .question(.job))
        for text in ["Deine Lohnabrechnung liegt bei. Alles Gute für dich.", "Your payslip is attached. Good luck.", "Votre salaire est versé. Bonne chance."] {
            XCTAssertEqual(Termination.offer(try letter("company", "none", action: "", text: text)), .notice(.job), text)
        }
    }

    /// N18 und Rest von K24: groß und in der Liste nur mit passendem Wort oder Meldung der KI.
    func testTableOfTerminations() throws {
        for line in Prueftafel.kuendigung + Prueftafel.frischeKuendigung + Prueftafel.kuendigungWort {
            let p = line.components(separatedBy: "|")
            for (reported, wanted) in [(false, p[3]), (true, p[4])] {
                var analysis = try letter(p[0], "none", action: "", text: p[2], topic: p[1])
                analysis.terminationRaw = reported ? "possible" : "none"
                let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                let found: String
                if item.isTermination { found = "groß" } else {
                    switch Termination.offer(analysis) {
                    case .question: found = "groß"
                    case .notice, .link: found = "klein"
                    case nil: found = "nichts"
                    }
                }
                XCTAssertEqual(found, wanted, "\(reported) \(line)")
                XCTAssertEqual([T("termination.ask.short"), T("termination.short"), T("termination.home.short")].contains(item.noDayShort), wanted == "groß", line)
                XCTAssertEqual(item.needsLook, wanted == "groß", line)
            }
        }
    }

    /// N20: E-Mail-Adressen, Firmennamen mit .de oder .com und bloß genannte Webadressen sind kein Link.
    func testAddressesAndCompanyNamesStayAsWritten() throws {
        let now = try XCTUnwrap(Letters.parseDay("2026-12-28"))
        for line in Prueftafel.adressen + Prueftafel.adressenSprachen {
            let p = line.components(separatedBy: "|")
            var analysis = try letter(p[0], p[1], action: p[2], text: p[3])
            analysis.subject = p[4]
            analysis.steps = p[2].isEmpty ? [] : [.init(title: p[2], detail: p[3])]
            let item = LetterCase(analysis: analysis, pages: [], country: "DE", now: now)
            if p[1] != "none" {
                XCTAssertEqual(Headline(item, now: now).what, Headline.sentence(p.count > 5 ? p[5] : p[2]), line)
                XCTAssertEqual(item.steps.first?.title, p[2], line)
                XCTAssertEqual(item.steps.first?.detail, p[3], line)
            }
            XCTAssertEqual(item.title, p[4], line)
            XCTAssertEqual(LinkTask.safe(p[3], in: analysis), p[3], line)
            XCTAssertEqual(level(item, analysis), "still", line)
        }
    }

    /// N20, Rest von N19: Aufrufen, öffnen, anmelden, „unter … zahlen“ und der Weg über den Code bleiben ersetzt.
    func testRealLinksAreStillReplaced() throws {
        let now = try XCTUnwrap(Letters.parseDay("2026-12-28"))
        for line in Prueftafel.wege {
            let p = line.components(separatedBy: "|")
            let analysis = try letter(p[0], p[1], action: p[2], text: "Es fehlen 35 €.")
            let item = LetterCase(analysis: analysis, pages: [], country: "DE", now: now)
            XCTAssertEqual(Headline(item, now: now).what, p[3], line)
            XCTAssertTrue(level(item, analysis) != "still", line)
        }
        // Verdächtige Endungen zählen überall, auch in der E-Mail-Adresse.
        for text in ["Schreib an post@amt-zahlung.top.", "Mehr steht auf amt-zahlung.xyz."] { XCTAssertTrue(LinkTask.isNamed(text), text) }
        // Im Betreff zählen nur Link, Code, Klick und eine verdächtige Endung.
        for (subject, isKept) in [("Neues auf stadt.de öffnen", true), ("Zahlen auf www.amt.top", false), ("Link zum Formular", false), ("QR-Code zur Prüfung", false), ("Bitte hier klicken", false)] {
            var analysis = try letter("company", "none", action: "", text: "Mitteilung.")
            analysis.subject = subject
            XCTAssertEqual(LetterCase(analysis: analysis, pages: [], country: "DE", now: now).title, isKept ? subject : T("title.check"), subject)
        }
    }

    /// Rest von N17: Haftbefehl, „ziet er vals uit“, „spedire la carta“, „odesłanie karty“.
    func testRemainingFraudSignsHideTheDemand() throws {
        for line in Prueftafel.warnt {
            let p = line.components(separatedBy: "|")
            let analysis = try letter(p[0], "respond", action: "antworten", text: "Du sollst antworten.", signs: [p[1]])
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            XCTAssertEqual(level(item, analysis), "ALARM", line)
            XCTAssertTrue(item.hidesDemand("respond"), line)
        }
    }

    /// Betreff „Kündigung“ fragt; nennt der Text einen anderen Vertrag, fragt er nicht.
    func testSubjectTermination() throws {
        for (text, asks) in [("Mitteilung zum 31. März.", true), ("Wir bestätigen die Kündigung deines Handyvertrags.", false), ("Dein Stromvertrag endet am 31. März.", false)] {
            var analysis = try letter("company", "none", action: "", text: text)
            analysis.subject = "Kündigung"
            XCTAssertEqual(Termination.offer(analysis), asks ? .question(.open) : nil, text)
            // Andere Verträge fragen auch mit Meldung der KI nicht.
            analysis.terminationRaw = "possible"
            XCTAssertEqual(Termination.offer(analysis), asks ? .question(.open) : nil, text)
        }
    }
}
