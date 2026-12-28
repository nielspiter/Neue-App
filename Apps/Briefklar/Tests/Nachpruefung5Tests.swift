import XCTest
@testable import Briefklar

/// Nachprüfung vom 28.12.2026, fünfte Runde: Kommendes vor Verstrichenem, Link vom Amt, Kündigung mit Grund, eigene Angabe bleibt genannt.
@MainActor
final class Nachpruefung5Tests: XCTestCase {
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

    private func day(_ text: String) throws -> Date { try XCTUnwrap(Letters.parseDay(text)) }

    private func plain(sender: String, topic: String = "general") throws -> LetterAnalysis {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.sender.kind = sender
        analysis.subject = "Schreiben"
        analysis.letterType = "other"
        analysis.inOneSentenceRaw = "Bitte lies den Brief."
        analysis.summary = "Ein Brief."
        analysis.keyPoints = []
        analysis.references = []
        analysis.amounts = []
        analysis.steps = []
        analysis.scamSignsRaw = []
        analysis.help = .init(level: "none", topic: topic, reason: "")
        analysis.reply = .init(needed: false, subject: "", body: "")
        analysis.deadline.kind = "none"
        analysis.deadline.basis = "none"
        analysis.deadline.quote = ""
        analysis.deadline.action = ""
        analysis.deadline.description = ""
        return analysis
    }

    private func fixed(_ kind: String, _ day: Date, action: String = "") throws -> LetterAnalysis.Deadline {
        var deadline = try demo().deadline
        deadline.kind = kind
        deadline.basis = "fixed_date"
        deadline.date = Letters.dayString(day)
        deadline.periodAmount = 0
        deadline.periodUnit = "none"
        deadline.isEstimated = false
        let parts = deadline.date.split(separator: "-")
        deadline.quote = "Bitte \(kind) bis zum \(parts[2]).\(parts[1]).\(parts[0])."
        deadline.action = action
        deadline.description = ""
        return deadline
    }

    private func objection() throws -> LetterAnalysis.Deadline {
        var deadline = try demo().deadline
        deadline.kind = "objection"
        deadline.basis = "after_receipt"
        deadline.periodAmount = 1
        deadline.periodUnit = "months"
        deadline.quote = "Gegen diesen Bescheid kann innerhalb eines Monats nach Bekanntgabe Einspruch eingelegt werden."
        deadline.action = "Einspruch einlegen"
        deadline.description = ""
        return deadline
    }

    // MARK: N15 Kommendes vor Verstrichenem

    /// Steuerbescheid vom 20.11., Einspruch sicher bis 21.12., 412 € bis 28.12.
    private func taxLetter(objectionFirst: Bool) throws -> LetterAnalysis {
        var analysis = try plain(sender: "tax_office", topic: "tax")
        analysis.letterDate = "2026-11-20"
        analysis.amounts = [.init(label: "Nachzahlung", value: 412, currency: "EUR", uncertain: false)]
        let pay = try fixed("pay", try day("2026-12-28"), action: "412 € zahlen"), remedy = try objection()
        analysis.deadline = objectionFirst ? remedy : pay
        analysis.otherDeadlinesRaw = objectionFirst ? [pay] : [remedy]
        return analysis
    }

    func testPastObjectionNeverHidesTheOpenPayment() throws {
        for objectionFirst in [true, false] {
            for savedOn in ["2026-11-25", "2026-12-22"] {
                let raw = try taxLetter(objectionFirst: objectionFirst)
                let item = LetterCase(analysis: raw, pages: [], country: "DE")
                item.createdAt = try day(savedOn)
                let other = LetterCase(analysis: try { var a = try plain(sender: "authority"); a.deadline = try fixed("respond", try day("2027-01-20")); return a }(), pages: [], country: "DE")
                for now in ["2026-12-20", "2026-12-21", "2026-12-22", "2026-12-27", "2026-12-28", "2026-12-29"] where now >= savedOn {
                    let name = "\(objectionFirst) \(savedOn) \(now)", today = try day(now)
                    let isPay = now >= "2026-12-22"
                    let analysis = try XCTUnwrap(item.analysis)
                    XCTAssertEqual(item.nextDue(now: today)?.kind, isPay ? "pay" : "objection", name)
                    let headline = Headline(item, now: today)
                    XCTAssertEqual(headline.what == "412 € zahlen.", isPay, name)
                    XCTAssertEqual(headline.when, isPay ? "Bis 28. Dezember" : "Bis 21. Dezember", name)
                    let move = NextMove.pick(for: item, analysis, asksReminder: false, now: today)
                    XCTAssertEqual(move, isPay ? .paymentData : .finish, name)
                    XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: true, now: today), isPay ? .remindPayment : .remindDeadline, name)
                    // Der verstrichene Einspruch bleibt sichtbar: als zweite Frist im selben Brief.
                    XCTAssertEqual(item.dueDates.count, 2, name)
                    // Auch neben anderen Briefen: Kommendes zuerst.
                    XCTAssertEqual(Letters.sortedOpen([other, item], now: today).first === item, now <= "2026-12-28", name)
                    // Wird der Brief geöffnet, nennen auch Seite und Hauptdatum dieselbe Frist.
                    let copy = LetterCase(analysis: analysis, pages: [], country: "DE")
                    copy.createdAt = item.createdAt
                    copy.arrange(now: today)
                    XCTAssertEqual(copy.analysis?.deadline.kind, isPay ? "pay" : "objection", name)
                    XCTAssertEqual(copy.deadline.map { Letters.dayString($0) }, isPay ? "2026-12-28" : "2026-12-21", name)
                    XCTAssertEqual(NextMove.pick(for: copy, try XCTUnwrap(copy.analysis), asksReminder: false, now: today), move, name)
                }
            }
        }
    }

    /// Mehrere Fristen je Brief mit Zufallsdaten: Vorn steht nie etwas Verstrichenes, solange noch etwas kommt; der Tag selbst zählt als kommend.
    func testUpcomingDeadlinesAlwaysLead() throws {
        var random = SystemRandomNumberGenerator()
        let kinds = ["pay", "respond", "submit_documents", "appear", "other", "objection"], start = try day("2026-06-15")
        func shifted(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: days, to: start) ?? start }
        let safe = try objection()
        for round in 0..<25 {
            var analysis = try plain(sender: "tax_office")
            analysis.letterDate = Letters.dayString(shifted(Int.random(in: -80 ... -20, using: &random)))
            var all: [LetterAnalysis.Deadline] = []
            for _ in 0..<Int.random(in: 2...4, using: &random) {
                // Ein Teil mit sicherem Datum ab dem Brief, ein Teil mit festem Tag, oft genau heute.
                if Int.random(in: 0..<3, using: &random) == 0 {
                    var deadline = safe
                    deadline.kind = kinds.randomElement(using: &random) ?? "pay"
                    all.append(deadline)
                } else {
                    all.append(try fixed(kinds.randomElement(using: &random) ?? "pay", shifted([0, 0, 1, -1, Int.random(in: -40...40, using: &random)].randomElement(using: &random) ?? 0)))
                }
            }
            analysis.deadline = all[0]
            analysis.otherDeadlinesRaw = Array(all.dropFirst())
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            item.createdAt = shifted(-15)
            for offset in [-10, 0, 1, 12, 45] {
                let now = shifted(offset), dates = item.dueDates.map(\.date), name = "\(round) \(offset)"
                let next = try XCTUnwrap(item.nextDue(now: now), name)
                let coming = dates.filter { Letters.daysLeft(until: $0, now: now) >= 0 }.min()
                if let coming {
                    XCTAssertEqual(next.date, coming, name)
                } else if item.dueDates.contains(where: { $0.kind != "objection" }) {
                    XCTAssertNotEqual(next.kind, "objection", name)
                }
                // Umstellen verliert nichts und stellt genau diese Frist nach vorn.
                item.arrange(now: now)
                XCTAssertEqual(item.deadline, next.date, name)
                XCTAssertEqual(item.analysis?.deadline.kind, next.kind, name)
                XCTAssertEqual(item.dueDates.map(\.date).sorted(), dates.sorted(), name)
                XCTAssertEqual(item.leadIndex(now: now), 0, name)
                let move = NextMove.pick(for: item, try XCTUnwrap(item.analysis), asksReminder: false, now: now)
                if coming != nil { XCTAssertNotEqual(move, .askArrival, name) }
            }
        }
    }

    /// Umstellen behält, was der Nutzer bestätigt oder selbst eingetragen hat, und die Fundstellen auf dem Foto.
    func testArrangingKeepsConfirmedAndOwnDates() throws {
        let item = LetterCase(analysis: try taxLetter(objectionFirst: true), pages: [], country: "DE")
        item.createdAt = try day("2026-11-25")
        item.arrange(now: try day("2026-11-25"))
        let first = QuoteSpot(page: 0, quads: [])
        item.spots = [first, nil]
        item.setDeadline(try day("2026-12-18"))
        XCTAssertTrue(item.arrange(now: try day("2026-12-22")))
        XCTAssertEqual(item.analysis?.deadline.kind, "pay")
        XCTAssertFalse(item.deadlineManual)
        XCTAssertNil(item.spots?.first ?? nil)
        XCTAssertNotNil(item.spots?.last ?? nil)
        let analysis = try XCTUnwrap(item.analysis)
        XCTAssertEqual(item.rule(for: analysis.otherDeadlines[0], in: analysis).date.map { Letters.dayString($0) }, "2026-12-18", "das eigene Datum bleibt")
        XCTAssertTrue(item.rule(for: analysis.otherDeadlines[0], in: analysis).isManual)
        // Alles vorbei: Die Zahlung bleibt vorn, der freiwillige Einspruch dahinter.
        XCTAssertFalse(item.arrange(now: try day("2027-01-05")))
        // Nach dem Erledigen und ohne weitere Frist passiert nichts.
        item.close()
        XCTAssertFalse(item.arrange(now: try day("2026-12-01")))
    }

    /// Eine Zahlung „unverzüglich“ hat keinen Tag. Ein verstrichener Einspruch steht trotzdem nicht davor.
    func testPaymentWithoutDayBeatsPastObjection() throws {
        var analysis = try taxLetter(objectionFirst: true)
        analysis.otherDeadlinesRaw?[0].basis = "none"
        analysis.otherDeadlinesRaw?[0].quote = "Zahlen Sie unverzüglich 412 Euro."
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        item.createdAt = try day("2026-11-25")
        item.arrange(now: try day("2026-11-25"))
        XCTAssertEqual(Headline(item, now: try day("2026-12-21")).when, "Bis 21. Dezember")
        let now = try day("2026-12-23"), headline = Headline(item, now: now)
        XCTAssertNil(headline.when)
        XCTAssertEqual(headline.what, "412 € zahlen.")
        XCTAssertTrue(headline.note.contains(T("deadline.unclear.short")))
        item.arrange(now: now)
        XCTAssertEqual(item.mainDeadline, .noPeriod)
        XCTAssertEqual(item.dueDates.count, 1)
    }

    // MARK: N16 Link vom Amt

    /// Absender | Art | IBAN | Zeichen | Betreff | Satz | Stelle | Handlung
    private func office(_ line: String) throws -> LetterAnalysis {
        let p = line.components(separatedBy: "|")
        var analysis = try plain(sender: p[0])
        analysis.subject = p[4]
        analysis.inOneSentenceRaw = p[5]
        analysis.summary = p[5]
        analysis.scamSignsRaw = p[3].isEmpty ? [] : p[3].components(separatedBy: ";")
        if !p[2].isEmpty { analysis.references = [.init(label: "IBAN", value: p[2], uncertain: false)] }
        if p[1] != "none" {
            analysis.deadline = try fixed(p[1], try day("2027-01-15"), action: p[7])
            analysis.deadline.quote = p[6]
            if p[1] == "pay" { analysis.amounts = [.init(label: "Betrag", value: 100, currency: "EUR", uncertain: false)] }
        }
        return analysis
    }

    private func country(_ analysis: LetterAnalysis) -> String {
        analysis.references.first.map { IBANCheck.country($0.value) } == "AT" ? "AT" : "DE"
    }

    func testEveryFraudIsFlagged() throws {
        for (line, isNew) in Amtsliste.pruefer.map({ ($0, false) }) + Amtsliste.betrug.map({ ($0, true) }) {
            let analysis = try office(line), item = LetterCase(analysis: analysis, pages: [], country: "DE")
            XCTAssertTrue(item.hasWarning, "\(isNew) \(line)")
        }
    }

    func testRealOfficesAreNotSuspected() throws {
        for line in Amtsliste.echt {
            let analysis = try office(line), item = LetterCase(analysis: analysis, pages: [], country: country(analysis))
            XCTAssertFalse(item.hasWarning, line)
            XCTAssertFalse(item.isSuspicious, line)
            XCTAssertFalse(item.hidesDemand(analysis.deadline.kind), line)
        }
    }

    private static let forbidden = "\\blink\\b|\\bqr\\b|qr-|scan|zeskan|escane|enlace|\\blien\\b|collegamento|klick|\\bclic"

    /// In keinem Brief mit Link nennt die App den Link als Aufgabe: Start, Brief, Schritte, Kalendertitel, Mitteilung, Vorlesen.
    func testNoHeadlineEverNamesTheLink() throws {
        let now = try day("2026-12-28")
        for line in Amtsliste.pruefer + Amtsliste.betrug + Amtsliste.echt {
            for isCleared in [false, true] {
                var analysis = try office(line)
                analysis.steps = [.init(title: "QR-Code scannen", detail: "Link öffnen und Daten eingeben")]
                let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                if isCleared { item.clearSuspicion() }
                let texts = [Headline(item, now: now).what, Letters.actionText(analysis.deadline, in: analysis), item.checkText]
                    + (LinkTask.isUsed(in: try office(line)) ? [item.title, item.reminderTitle] : [])
                for text in texts { XCTAssertNil(text.range(of: Self.forbidden, options: [.regularExpression, .caseInsensitive]), "\(text) | \(line)") }
                guard LinkTask.isOfficial(try office(line)) else { continue }
                XCTAssertEqual(item.steps.map(\.title), [T("action.openYourself")], line)
                let what = Headline(item, now: now).what
                if !["pay", "appear", "objection"].contains(analysis.deadline.kind) {
                    XCTAssertTrue(what.contains("eite selbst öffnen, nicht über den Code"), "\(what) | \(line)")
                }
                if !item.hasWarning { XCTAssertTrue(ScamCheck.hints(for: analysis, country: "DE", checked: item.checkedValues).contains(T("scam.officialLink")), line) }
                let spoken = Spoken.text(analysis, detailed: false, country: "DE", checked: item.checkedValues, isDoubtful: item.isDoubtful)
                XCTAssertTrue(spoken.contains("nicht über den Code") || spoken.contains("Nimm nicht den Link"), line)
                let fire = ReminderFire(id: "x", date: now, daysBefore: 1, isOpen: false)
                let text = ReminderPlan.text(fire, title: item.reminderTitle, hasWarning: item.hasWarning, opensYourself: item.opensYourself)
                XCTAssertTrue(text.hasSuffix("Seite selbst öffnen, nicht über den Code."), line)
            }
        }
    }

    func testFakePageAlwaysWarns() throws {
        for sender in ["tax_office", "health_insurance", "bank", "other"] {
            for sign in ["Ein Link führt nicht zur echten Seite.", "Die Internetadresse ist gefälscht.", "Die Webseite ist nicht die offizielle Seite.", "The website is not the official site.",
                         "Le lien ne mène pas au site officiel.", "El enlace no lleva a la página oficial.", "Il link non porta al sito ufficiale.", "De link leidt niet naar de officiële website.",
                         "Link nie prowadzi do prawdziwej strony."] {
                var analysis = try plain(sender: sender)
                analysis.deadline = try fixed("submit_documents", try day("2027-01-15"), action: "Formular ausfüllen")
                analysis.scamSignsRaw = [sign]
                XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"), "\(sender) \(sign)")
            }
        }
        XCTAssertTrue(LinkTask.rules.allSatisfy(\.isValid))
    }

    // MARK: K26 Vorladung und Karte

    func testSummonsAndCardNeedADemand() throws {
        for (sign, isEnough) in [("Der Brief ist eine Vorladung.", false), ("This is a summons.", false), ("Le courrier est une convocation.", false),
                                 ("Der Brief droht mit Sperrung der Kreditkarte.", false), ("Die Vorladung verlangt deine Bankdaten.", true), ("Die Vorladung verlangt einen Anruf.", true),
                                 ("La convocation demande un paiement.", true), ("Du sollst deine Kreditkartendaten nennen.", true), ("Es soll nur mit Kreditkarte gezahlt werden.", true)] {
            var analysis = try plain(sender: "police")
            analysis.deadline = try fixed("appear", try day("2027-01-15"), action: "zum Termin gehen")
            analysis.scamSignsRaw = [sign]
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            XCTAssertEqual(item.isSuspicious, isEnough, sign)
            XCTAssertEqual(item.hidesDemand("appear"), isEnough, sign)
            XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2027-01-15", "der Tag bleibt genannt")
        }
        // Mit einem zweiten Zeichen zählt die Vorladung wieder mit.
        var analysis = try plain(sender: "police")
        analysis.scamSignsRaw = ["Der Brief ist eine Vorladung.", "Der Briefkopf hat Schreibfehler."]
        XCTAssertTrue(ScamCheck.isSuspicious(analysis, country: "DE"))
    }

    // MARK: K24 Kündigung

    func testTerminationQuestionNamesTheReason() throws {
        for (country, sender, words) in [("DE", "employer", "drei Wochen"), ("AT", "employer", "ein bis zwei Wochen"), ("CH", "employer", "Ende der Kündigungsfrist"),
                                         ("DE", "landlord", "oft kurz"), ("AT", "landlord", "vier Wochen"), ("CH", "landlord", "30 Tage"),
                                         ("DE", "other", "drei Wochen"), ("AT", "other", "wenige Wochen"), ("DE", "company", "drei Wochen")] {
            var analysis = try plain(sender: sender)
            analysis.summary = "Wir danken dir für alles und wünschen dir viel Glück."
            let name = "\(country) \(sender)"
            let kind: Termination.Kind = sender == "employer" ? .job : sender == "landlord" ? .home : .open
            // N18: Firma und „sonstige“ fragen nur mit passendem Wort oder Meldung der KI.
            if kind == .open {
                XCTAssertNil(Termination.offer(analysis), name)
                analysis.terminationRaw = "possible"
            }
            let isLoud = kind == .open
            XCTAssertEqual(Termination.offer(analysis), isLoud ? .question(kind) : .notice(kind), name)
            let reason = Termination.reason(country: country, kind: kind)
            XCTAssertTrue(reason.hasPrefix("Ist das eine Kündigung?") && reason.contains(words), reason)
            XCTAssertTrue(Spoken.text(analysis, detailed: false, country: country, isDoubtful: false).contains(reason), name)
            // In der Liste nur mit Anzeichen, und dann bis zur Antwort.
            let item = LetterCase(analysis: analysis, pages: [], country: country)
            XCTAssertEqual(item.noDayShort, T(isLoud ? "termination.ask.short" : "deadline.none.short"), name)
            XCTAssertEqual(item.wantsTerminationCheck, isLoud, name)
            XCTAssertEqual(item.needsLook, isLoud, name)
            item.answerTermination("no")
            XCTAssertFalse(item.wantsTerminationCheck || item.needsLook, name)
            XCTAssertEqual(item.noDayShort, T("deadline.none.short"), name)
            item.answerTermination("job")
            XCTAssertEqual(Termination.kind(of: try XCTUnwrap(item.analysis)), .job, name)
            item.answerTermination("home")
            XCTAssertEqual(Termination.kind(of: try XCTUnwrap(item.analysis)), .home, name)
        }
    }

    /// Meldet die KI eine Kündigung, führt das immer zur Frage, egal bei welchem Absender und Thema.
    func testReportedTerminationAlwaysAsks() throws {
        for sender in ["employer", "landlord", "other", "company", "debt_collector", "insurer", "bank", "authority", "court", "school", "utility"] {
            for topic in ["general", "labour", "tenancy", "social", "consumer"] {
                for reported in ["possible", "yes"] {
                    var analysis = try plain(sender: sender, topic: topic)
                    analysis.terminationRaw = reported
                    let item = LetterCase(analysis: analysis, pages: [], country: "DE")
                    XCTAssertNotNil(Termination.asks(analysis), "\(sender) \(topic)")
                    XCTAssertTrue(item.wantsTerminationCheck)
                    XCTAssertFalse(item.isTermination, "die KI allein behauptet nichts")
                    item.answer(isTermination: true)
                    XCTAssertTrue(item.isTermination)
                }
            }
        }
        // Ohne Meldung: Das Thema Arbeit oder Wohnen zählt bei jedem Absender, dort aber nur als Frage.
        for (sender, topic) in [("other", "labour"), ("other", "general"), ("debt_collector", "labour"), ("insurer", "labour"), ("authority", "labour")] {
            var analysis = try plain(sender: sender, topic: topic)
            analysis.summary = "Wir kündigen Ihr Arbeitsverhältnis zum 31. März."
            XCTAssertTrue(Termination.kind(of: analysis) != nil || Termination.asks(analysis) != nil, "\(sender) \(topic)")
        }
    }

    /// Sicher harmlose Briefe schreien nicht „Kündigung?“, der kleine Satz zum Antippen bleibt.
    func testHarmlessLettersStayCalm() throws {
        for (sender, text) in [("employer", "Deine Lohnabrechnung für Januar liegt bei."), ("employer", "Dein Urlaub ist genehmigt."), ("employer", "Your payslip is attached."),
                               ("employer", "Am 5. Februar ist Betriebsversammlung."), ("landlord", "Mieterhöhung: Die Miete steigt ab März um 40 Euro."), ("landlord", "Die Nebenkostenabrechnung liegt bei."),
                               ("landlord", "Votre loyer augmente en mars."), ("landlord", "Der Handwerker kommt am Montag.")] {
            var analysis = try plain(sender: sender)
            analysis.summary = text
            // Nur wenn jeder Satz harmlos ist; ein weiterer Satz bringt die kleine Frage zurück.
            XCTAssertNotNil(Termination.offer(analysis).flatMap { offer -> Bool? in if case .notice = offer { return true }; return nil }, text)
            analysis.inOneSentenceRaw = text
            let item = LetterCase(analysis: analysis, pages: [], country: "DE")
            guard case .link? = Termination.offer(analysis) else { XCTAssertTrue(false, text); continue }
            XCTAssertFalse(item.wantsTerminationCheck, text)
            XCTAssertEqual(item.noDayShort, T("deadline.none.short"), text)
            // Meldet die KI trotzdem eine, wird gefragt.
            analysis.terminationRaw = "possible"
            XCTAssertNotNil(Termination.asks(analysis), text)
        }
        // Eine Kündigung mit Mieterhöhung im Text bleibt eine Kündigung.
        var analysis = try plain(sender: "landlord")
        analysis.summary = "Sie haben die Mieterhöhung nicht gezahlt. Deshalb kündigen wir fristlos."
        XCTAssertEqual(Termination.kind(of: analysis), .home)
    }

    // MARK: K25 Eigene Angabe

    func testOwnArrivalDayIsAlwaysNamedAsOwn() throws {
        var analysis = try plain(sender: "authority")
        analysis.letterDate = ""
        analysis.deadline = try objection()
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        item.createdAt = try day("2026-12-05")
        let now = try day("2026-12-06")
        XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: true, now: now), .askLetterDate)
        item.confirmReceipt(try day("2026-12-04"))
        item.setDeadline(item.deadline)
        XCTAssertFalse(item.deadlineIsOpen, "„Datum stimmt“ getippt")
        XCTAssertEqual(item.dueDates.first?.isOwnWord, true)
        XCTAssertTrue(Headline(item, now: now).note.contains("nach deiner Angabe"))
        let fire = try XCTUnwrap(ReminderPlan.fires(id: item.id, dueDates: item.dueDates, now: now).first)
        XCTAssertTrue(ReminderPlan.text(fire, title: "Brief").contains("nach deiner Angabe"))

        // Mit dem Briefdatum gilt wieder das sichere Datum, auch über einem Balken.
        item.setLetterDate(try day("2026-11-20"))
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-12-21")
        XCTAssertEqual(item.dueDates.first?.isSafe, true)
        XCTAssertEqual(item.dueDates.first?.isOwnWord, false)
        XCTAssertEqual(Headline(item, now: now).note.contains("nach deiner Angabe"), false)
        analysis.coveredRaw = ["letter_date"]
        let covered = LetterCase(analysis: analysis, pages: [], country: "DE")
        covered.createdAt = item.createdAt
        covered.setLetterDate(try day("2026-11-20"))
        XCTAssertEqual(covered.deadline, item.deadline)
        XCTAssertEqual(Covered.questions(try XCTUnwrap(covered.analysis)), [])
    }

    /// „14 Tage ab Rechnungsdatum“: Mit dem selbst abgelesenen Datum ist die Frist nicht mehr geschätzt.
    func testOwnLetterDateSettlesDeadlinesFromTheLetter() throws {
        var analysis = try plain(sender: "other")
        analysis.letterDate = ""
        analysis.deadline = try objection()
        analysis.deadline.kind = "pay"
        analysis.deadline.basis = "after_letter_date"
        analysis.deadline.periodAmount = 14
        analysis.deadline.periodUnit = "days"
        analysis.deadline.quote = "Zahlbar innerhalb von 14 Tagen ab Rechnungsdatum."
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        item.createdAt = try day("2026-12-05")
        XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: true, now: item.createdAt), .askLetterDate)
        item.setLetterDate(try day("2026-12-01"))
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-12-15")
        XCTAssertFalse(item.deadlineIsOpen)
    }

    /// Die zweite Zeile „Nach deiner Angabe“ mit Zufallstagen: nie vor dem sicheren Datum, und sie verschiebt das Hauptdatum nie.
    func testStatedLineNeverMovesTheSafeDate() throws {
        var analysis = try plain(sender: "authority")
        analysis.deadline = try objection()
        let start = try day("2026-01-02")
        for _ in 0..<150 {
            let sent = Calendar.current.date(byAdding: .day, value: Int.random(in: 0..<700), to: start) ?? start
            let came = Calendar.current.date(byAdding: .day, value: Int.random(in: 0...20), to: sent) ?? sent
            analysis.letterDate = Letters.dayString(sent)
            let plain = DeadlineRules.plan(for: analysis, receivedAt: nil, country: "DE", now: came)
            let told = DeadlineRules.plan(for: analysis, receivedAt: came, country: "DE", now: came)
            XCTAssertEqual(plain.date, told.date, analysis.letterDate)
            XCTAssertGreaterThanOrEqual(try XCTUnwrap(told.stated), try XCTUnwrap(told.date), analysis.letterDate)
        }
    }
}
