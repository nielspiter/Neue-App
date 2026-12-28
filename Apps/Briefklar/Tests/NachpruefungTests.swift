import XCTest
@testable import Briefklar

/// Punkte der Nachprüfung vom 28.12.2026: Fälle, in denen eine falsche Aussage Geld oder eine Frist kostet.
@MainActor
final class NachpruefungTests: XCTestCase {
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

    /// Brief mit genau einer Frist.
    private func letter(_ quote: String, kind: String = "objection", sender: String = "authority", basis: String = "after_receipt") throws -> LetterAnalysis {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.sender.kind = sender
        analysis.deadline.kind = kind
        analysis.deadline.basis = basis
        analysis.deadline.quote = quote
        analysis.deadline.action = ""
        analysis.deadline.description = ""
        return analysis
    }

    private func day(_ text: String) throws -> Date { try XCTUnwrap(Letters.parseDay(text)) }

    // MARK: N1 Rechtsmittel bleiben, was im Brief steht

    func testRemedyIsExactlyTheWordInTheLetter() throws {
        let cases: [(quote: String, word: String, way: Remedy.Way, place: String)] = [
            ("Gegen diesen Bescheid kann innerhalb eines Monats nach Bekanntgabe Klage beim Verwaltungsgericht Düsseldorf erhoben werden.", "Klage", .court, "Verwaltungsgericht Düsseldorf"),
            ("Gegen diesen Widerspruchsbescheid kann innerhalb eines Monats Klage beim Sozialgericht erhoben werden.", "Klage", .court, "Sozialgericht"),
            ("Gegen dieses Urteil ist die Berufung innerhalb eines Monats zulässig.", "Berufung", .court, ""),
            ("Gegen das Urteil kann Revision beim Bundessozialgericht eingelegt werden.", "Revision", .court, "Bundessozialgericht"),
            ("Gegen die Beschwerdevorentscheidung kann binnen eines Monats ein Vorlageantrag gestellt werden.", "Vorlageantrag", .other, ""),
            ("Gegen den Zahlungsbefehl kann innert 10 Tagen Rechtsvorschlag beim Betreibungsamt Zürich erhoben werden.", "Rechtsvorschlag", .other, "Betreibungsamt Zürich"),
            ("Der Einspruch ist innerhalb eines Monats einzulegen.", "Einspruch", .letter, ""),
            ("Zur Einlegung des Widerspruchs haben Sie einen Monat Zeit.", "Widerspruch", .letter, ""),
            ("Gegen dieses Straferkenntnis kann binnen vier Wochen Beschwerde erhoben werden.", "Beschwerde", .letter, ""),
            ("Gegen diese Verfügung kann innert 30 Tagen Einsprache erhoben werden.", "Einsprache", .letter, "")
        ]
        for item in cases {
            for country in ["DE", "AT", "CH"] {
                let analysis = try letter(item.quote)
                XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: country), item.word, item.quote)
                let remedy = try XCTUnwrap(Remedy.find(for: analysis))
                XCTAssertEqual(remedy.way, item.way, item.quote)
                XCTAssertEqual(remedy.place, item.place, item.quote)
                XCTAssertEqual(Remedy.label(for: analysis.deadline), item.word)
                XCTAssertEqual(ReplyTemplates.kinds(for: analysis, country: country).contains(.objection), item.way == .letter, item.quote)
                XCTAssertTrue(Letters.actionText(analysis.deadline, in: analysis).hasPrefix(item.word), item.quote)
            }
        }
        XCTAssertNil(Remedy.find(in: "Lesen Sie den Widerspruchsbescheid und die Klageschrift."))
        XCTAssertEqual(Remedy.find(in: "Gegen den Bescheid kann Wider-\nspruch erhoben werden.")?.word, "Widerspruch")
    }

    func testCourtLettersSayWhereWhenAndWhoHelps() throws {
        let analysis = try letter("Gegen diesen Bescheid kann innerhalb eines Monats Klage beim Verwaltungsgericht Köln erhoben werden.")
        let until = try day("2026-12-24")
        for country in ["DE", "AT", "CH"] {
            let lines = RemedyBlock.lines(analysis.deadline, until: until, isEstimated: true, country: country)
            XCTAssertEqual(lines.count, 3)
            XCTAssertTrue(lines[0].contains("Verwaltungsgericht Köln"))
            XCTAssertTrue(lines[1].contains("24."))
            XCTAssertTrue(lines[1].contains("geschätzt"))
        }
        XCTAssertTrue(RemedyBlock.lines(analysis.deadline, until: nil, isEstimated: false, country: "DE")[2].contains("Rechtsantragstelle"))
        let appeal = try letter("Gegen dieses Urteil ist die Berufung innerhalb eines Monats zulässig.")
        XCTAssertEqual(RemedyBlock.lines(appeal.deadline, until: nil, isEstimated: false, country: "DE").last, T("remedy.help.appeal"))
        XCTAssertEqual(analysis.neededHelp.level, "lawyer")
        // Für Einspruch und Widerspruch bleibt die Vorlage, ohne Block.
        XCTAssertTrue(RemedyBlock.lines(try letter("Der Einspruch ist möglich.").deadline, until: nil, isEstimated: false, country: "DE").isEmpty)
    }

    /// Ein KI-Entwurf „Widerspruch“ auf einen Brief, der eine Klage verlangt, wird nicht angeboten.
    func testDraftWithAnotherRemedyIsDropped() throws {
        var analysis = try letter("Gegen diesen Bescheid kann Klage beim Sozialgericht erhoben werden.")
        analysis.reply = .init(needed: true, subject: "Widerspruch", body: "Hiermit lege ich Widerspruch ein.")
        XCTAssertNil(ReplyTemplates.aiReply(for: analysis, country: "DE"))
        XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.ai))
        analysis.deadline.quote = "Gegen diesen Bescheid kann Widerspruch erhoben werden."
        XCTAssertNotNil(ReplyTemplates.aiReply(for: analysis, country: "DE"))
        analysis.deadline.quote = "Gegen diesen Bescheid kann Einspruch erhoben werden."
        XCTAssertNil(ReplyTemplates.aiReply(for: analysis, country: "DE"))
        // Fehlt der Satz, führt schon die Handlung „Klage erheben“ zum Gericht.
        analysis.deadline.quote = ""
        analysis.deadline.action = "Klage erheben"
        XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.objection))
    }

    func testTemplateNeverGuessesTheRemedy() throws {
        let unnamed = try letter("Sie können sich innerhalb eines Monats dagegen wehren.")
        let draft = ReplyTemplates.draft(.objection, analysis: unnamed, country: "DE")
        XCTAssertGreaterThanOrEqual(ReplyTemplates.openPlaceholders(draft.subject, draft.body), 3)
        XCTAssertFalse(draft.body.contains("gilt dieses Schreiben als solches"))
        // N14: Ohne erkannten Weg fragt die App; bis zur Antwort gibt es keine Vorlage.
        XCTAssertEqual(Remedy.label(for: unnamed.deadline), T("remedy.which"))
        XCTAssertFalse(ReplyTemplates.kinds(for: unnamed, country: "DE").contains(.objection))
        var office = unnamed
        office.deadline.chosenRemedy = Remedy.Route.office.rawValue
        XCTAssertEqual(RemedyBlock.lines(office.deadline, until: nil, isEstimated: false, country: "DE"), [T("remedy.unnamed")])
        XCTAssertTrue(ReplyTemplates.kinds(for: office, country: "DE").contains(.objection))
        XCTAssertTrue(try XCTUnwrap(ReplyTemplates.caution(.objection, analysis: office, country: "DE")).contains(T("remedy.unnamed")))
        let named = ReplyTemplates.draft(.objection, analysis: try letter("Der Einspruch ist möglich."), country: "DE")
        XCTAssertTrue(named.body.contains("lege ich hiermit Einspruch ein"))
    }

    /// K10: In Österreich und der Schweiz gehört die Begründung gleich dazu.
    func testReasonsBelongInTheLetterInAustriaAndSwitzerland() throws {
        let analysis = try letter("Dagegen kann Beschwerde erhoben werden.")
        for country in ["AT", "CH"] {
            XCTAssertTrue(try XCTUnwrap(ReplyTemplates.caution(.objection, analysis: analysis, country: country)).contains(T("writer.note.reasons")))
            let body = ReplyTemplates.draft(.objection, analysis: analysis, country: country).body
            XCTAssertTrue(body.contains("Begründung: ["))
            XCTAssertFalse(body.contains("reiche ich"))
        }
        XCTAssertTrue(ReplyTemplates.draft(.objection, analysis: analysis, country: "DE").body.contains("reiche ich"))
    }

    // MARK: N2 Ohne Briefdatum kein Tag

    func testWithoutLetterDateNoDayIsNamed() throws {
        var analysis = try demo()
        analysis.letterDate = ""
        let plan = DeadlineRules.plan(for: analysis, receivedAt: nil, country: "DE", now: try day("2027-01-20"))
        XCTAssertNil(plan.date)
        XCTAssertTrue(plan.asksForReceipt)
        XCTAssertTrue(plan.needsDay)

        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertEqual(item.mainDeadline, .needsDay)
        XCTAssertTrue(item.isUnclear)
        XCTAssertTrue(item.dueDates.isEmpty, "keine Erinnerung ohne Tag")
        XCTAssertNil(Headline(item, now: .now).when)
        XCTAssertTrue(item.noDayText.contains("vermutlich früher"))
        XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: true), .askLetterDate, "K25: zuerst das Briefdatum")
        XCTAssertNotNil(item.receiptDeadline(in: analysis))

        item.confirmReceipt(try day("2026-11-24"))
        XCTAssertEqual(item.deadline.map { Letters.dayString($0) }, "2026-12-24")
        // N13: Der angetippte Tag kann der Fundtag sein. Erst das Bestätigen des Datums schließt die Frage.
        XCTAssertTrue(item.deadlineIsOpen)
        item.setDeadline(item.deadline)
        XCTAssertFalse(item.deadlineIsOpen)
        XCTAssertFalse(item.dueDates.isEmpty)
    }

    /// K2: Ein Briefdatum in der Zukunft ist falsch gelesen und zählt wie keines.
    func testLetterDateInTheFutureCountsAsUnread() throws {
        let now = try day("2026-12-28")
        var analysis = try demo()
        analysis.letterDate = "2027-12-01"
        XCTAssertTrue(DeadlineRules.plan(for: analysis, receivedAt: nil, country: "DE", now: now).needsDay)
        XCTAssertNil(analysis.letterDay(now: now))
        analysis.letterDate = "2026-12-28"
        XCTAssertNotNil(analysis.letterDay(now: now))
        XCTAssertTrue(ReplyTemplates.draft(.documents, analysis: try { var a = try demo(); a.letterDate = "2027-12-01"; return a }(), now: now).body.contains("[Datum des Briefs]"))

        var fromLetter = try letter("Zahlbar innerhalb von 14 Tagen ab Rechnungsdatum.", kind: "pay", basis: "after_letter_date").deadline
        fromLetter.periodAmount = 14
        fromLetter.periodUnit = "days"
        let unread = DeadlineRules.plan(for: fromLetter, letterDate: try day("2027-12-01"), receivedAt: try day("2026-12-20"), country: "DE", now: now)
        XCTAssertNil(unread.date)
        XCTAssertFalse(unread.asksForReceipt, "der Ankunftstag läge zu spät")
        // Auch ein mögliches Datum hat nur die KI gelesen: geschätzt bis zur Bestätigung.
        let read = DeadlineRules.plan(for: fromLetter, letterDate: try day("2026-12-01"), receivedAt: nil, country: "DE", now: now)
        XCTAssertEqual(read.date.map { Letters.dayString($0) }, "2026-12-15")
        XCTAssertTrue(read.isEstimated)
    }

    func testCalendarOffersDaysWithoutSuggestingOne() throws {
        let today = try day("2027-01-20")
        let grid = ArrivalDays(letterDate: nil, arrived: nil, end: nil, today: today)
        XCTAssertEqual(grid.weeks, ArrivalDays.maxWeeks)
        XCTAssertNil(grid.arrived)
        XCTAssertTrue(grid.days.contains(grid.today))
        XCTAssertGreaterThan(grid.days.filter { grid.isSelectable($0) }.count, 40)
        XCTAssertNil(grid.band(inWeek: 0))
    }

    // MARK: K3 bis K8 Fristtexte

    func testPeriodFromLetterDateIsNotCountedFromArrival() throws {
        for quote in ["innerhalb von 14 Tagen ab Rechnungsdatum", "14 Tage nach Datum dieses Schreibens", "binnen 14 Tagen ab Datum"] {
            XCTAssertTrue(QuotePeriod.countsFromLetterDate(quote), quote)
            var deadline = try letter(quote, kind: "pay").deadline
            deadline.periodAmount = 14
            deadline.periodUnit = "days"
            let plan = DeadlineRules.plan(for: deadline, letterDate: try day("2026-12-01"), senderKind: "authority", receivedAt: nil, country: "DE", now: try day("2026-12-28"))
            XCTAssertEqual(plan.date.map { Letters.dayString($0) }, "2026-12-15", quote)
            XCTAssertTrue(plan.isEstimated)
            XCTAssertFalse(plan.asksForReceipt)
        }
        for quote in ["innerhalb eines Monats nach Bekanntgabe", "14 Tage nach Erhalt der Rechnung", "einen Monat nach Zugang, Rechnungsdatum 1.12."] {
            XCTAssertFalse(QuotePeriod.countsFromLetterDate(quote), quote)
        }
    }

    func testShortMonthsAndMissingSpacesAreRead() throws {
        for quote in ["bis 14. Dez. 2026", "bis 14.Dezember", "bis zum 14.Dez.2026", "bis 14. Dezember 2026", "by 14 Dec 2026"] {
            XCTAssertTrue(QuoteDate.contains(try day("2026-12-14"), in: quote), quote)
        }
        XCTAssertFalse(QuoteDate.contains(try day("2026-12-14"), in: "bis 15. Dez. 2026"))
        XCTAssertFalse(QuoteDate.contains(try day("2026-12-14"), in: "14 Tage nach dem 3. Dez."))
    }

    func testMorePeriodWordsAreRead() {
        XCTAssertEqual(QuotePeriod.periods(in: "innerhalb eines Kalendermonats"), [.init(amount: 1, unit: "months")])
        XCTAssertEqual(QuotePeriod.periods(in: "innerhalb von 2 Kalenderwochen"), [.init(amount: 2, unit: "weeks")])
        XCTAssertEqual(QuotePeriod.periods(in: "innerhalb von einundzwanzig Tagen"), [.init(amount: 21, unit: "days")])
    }

    func testIBANWithPrefixIsChecked() throws {
        for value in ["IBAN: DE89 3704 0044 0532 0130 01", "IBAN DE89370400440532013001"] {
            XCTAssertTrue(IBANCheck.looksLikeIBAN(value), value)
            XCTAssertFalse(IBANCheck.isValid(value), value)
        }
        XCTAssertTrue(IBANCheck.isValid("IBAN: DE89 3704 0044 0532 0130 00"))
        XCTAssertEqual(IBANCheck.country("IBAN: AT61 1904 3002 3457 3201"), "AT")
        var analysis = try demo()
        analysis.references = [.init(label: "Konto", value: "IBAN: DE89 3704 0044 0532 0130 01")]
        XCTAssertEqual(ScamCheck.signs(for: analysis, country: "DE").count, 1)
    }

    func testRegisteredLetterInAustriaMayArriveNextDay() {
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "AT", quote: "binnen vier Wochen nach Zustellung"), 1)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "AT", quote: "binnen vier Wochen"), 1, "ohne Rückschein-Hinweis vorsichtig")
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "AT", quote: ""), 3)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", quote: "nach Bekanntgabe"), 4)
    }

    func testOtherDeadlineCanBeConfirmed() throws {
        var analysis = try demo()
        var other = analysis.deadline
        other.kind = "submit_documents"
        other.basis = "fixed_date"
        other.date = "2027-03-10"
        other.quote = "Unterlagen bis 11.3.2027"
        analysis.otherDeadlinesRaw = [other]
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let ordered = try XCTUnwrap(item.analysis)
        let found = try XCTUnwrap(ordered.allDeadlines.first { $0.kind == "submit_documents" })
        XCTAssertTrue(item.canConfirm(item.rule(for: found, in: ordered)))
        item.confirm(found)
        let plan = item.rule(for: found, in: ordered)
        XCTAssertFalse(plan.isEstimated)
        XCTAssertFalse(plan.dateDiffers)
        XCTAssertFalse(item.canConfirm(plan))
    }

    // MARK: N4 Verdächtige Briefe

    func testSuspiciousLetterNeverRepeatsTheDemand() throws {
        let analysis = ScreenshotSupport.variant("scam", of: try demo())
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertTrue(item.isSuspicious)
        // Titel, Start, Liste und Kalender: nie die „Zahlungsaufforderung“ aus dem Betreff.
        XCTAssertEqual(item.title, T("title.check"))
        XCTAssertFalse(Headline(item, now: .now).what.contains("ahlung"))
        for detailed in [true, false] {
            let spoken = Spoken.text(analysis, detailed: detailed, country: "DE", isDoubtful: item.isDoubtful)
            XCTAssertTrue(spoken.hasPrefix(T("scam.title")))
            let advice = try XCTUnwrap(spoken.range(of: T("scam.advice")))
            let claim = try XCTUnwrap(spoken.range(of: T("scam.claim")))
            XCTAssertLessThan(advice.lowerBound, claim.lowerBound)
            XCTAssertFalse(spoken.contains(analysis.inOneSentence))
            // Was passiert, wenn man nichts tut, bleibt gesagt, aber erst als Behauptung des Briefs.
            XCTAssertFalse(spoken[..<claim.lowerBound].contains(analysis.ifIgnored))
            XCTAssertTrue(spoken.contains(analysis.ifIgnored))
            // Vor der Einordnung steht kein Betrag.
            XCTAssertFalse(spoken[..<claim.lowerBound].contains("490"))
        }
        // Mitteilung: nennt die Frist, nicht die Forderung, und sagt „zuerst prüfen“.
        XCTAssertFalse(item.reminderTitle.contains("ahlung"))
        for offset in ReminderPlan.offsets {
            let fire = ReminderFire(id: "x", date: .now, daysBefore: offset, isOpen: false)
            let plain = ReminderPlan.text(fire, title: item.reminderTitle)
            let text = ReminderPlan.text(fire, title: item.reminderTitle, hasWarning: true)
            XCTAssertTrue(text.hasSuffix(plain))
            XCTAssertTrue(text.hasPrefix(T("notify.check")))
        }
        // Der Entwurf bleibt, mit Warnung.
        var withReply = analysis
        withReply.reply = .init(needed: true, subject: "Ihr Schreiben", body: "Bitte erklären Sie die Forderung.")
        XCTAssertNotNil(ReplyTemplates.aiReply(for: withReply, country: "DE"))
        XCTAssertEqual(ReplyTemplates.caution(.ai, analysis: withReply, country: "DE"), T("scam.advice"))
        // Ein unauffälliger Brief wird wie bisher vorgelesen.
        XCTAssertTrue(Spoken.text(try demo(), detailed: true, country: "DE", isDoubtful: false).hasPrefix(try demo().inOneSentence))
    }

    // MARK: N5 Werte in Vorlagen

    func testUncertainReferenceIsAGapUntilChecked() throws {
        var analysis = try letter("Zahlen Sie bis 14.12.2026.", kind: "pay", sender: "debt_collector")
        analysis.references = [.init(label: "Aktenzeichen", value: "8B 7719/26", uncertain: true)]
        analysis.reply = .init(needed: true, subject: "Ihr Zeichen 8B7719/26", body: "zu 8B 7719/26 schreibe ich Ihnen.")
        for kind in [ReplyTemplates.Kind.ai, .instalments, .documents, .proof, .objection, .extensionRequest] {
            let draft = ReplyTemplates.draft(kind, analysis: analysis, country: "DE")
            XCTAssertFalse((draft.subject + draft.body).contains("7719"), kind.rawValue)
            XCTAssertGreaterThan(ReplyTemplates.openPlaceholders(draft.subject), 0, kind.rawValue)
        }
        let checked: Set<String> = [ReplyTemplates.key(0, analysis.references[0])]
        XCTAssertTrue(ReplyTemplates.draft(.documents, analysis: analysis, checked: checked, country: "DE").subject.contains("8B 7719/26"))
        XCTAssertTrue(ReplyTemplates.draft(.ai, analysis: analysis, checked: checked, country: "DE").body.contains("8B 7719/26"))
    }

    func testTemplateUsesTheAmountThatIsDue() throws {
        var analysis = try letter("Bitte zahlen Sie 412,50 € bis 14.12.2026.", kind: "pay")
        analysis.amounts = [.init(label: "Hauptforderung", value: 89, currency: "EUR", uncertain: false),
                            .init(label: "Zu zahlen", value: 412.5, currency: "EUR", uncertain: false)]
        func body(_ checked: Set<String> = []) -> String {
            ReplyTemplates.draft(.instalments, analysis: analysis, checked: checked, country: "DE").body.replacingOccurrences(of: "\u{00A0}", with: " ")
        }
        XCTAssertTrue(body().contains("412,50 €"))
        XCTAssertFalse(body().contains("89,00"))
        // K11: deutsch, auch wenn die App englisch spricht.
        UserDefaults.standard.set("en", forKey: AppLang.key)
        XCTAssertTrue(body().contains("412,50 €"))
        UserDefaults.standard.set("de", forKey: AppLang.key)
        // Unsicher gelesen: Lücke, bis der Nutzer ihn bestätigt.
        analysis.amounts[1].uncertain = true
        XCTAssertTrue(body().contains("[Betrag]"))
        XCTAssertFalse(body().contains("412"))
        XCTAssertTrue(body([ReplyTemplates.key(1, analysis.amounts[1])]).contains("412,50 €"))
        analysis.reply = .init(needed: true, subject: "Zahlung", body: "Die 412,50 € vom 3.12.2026 zahle ich in Raten.")
        let own = ReplyTemplates.draft(.ai, analysis: analysis, country: "DE").body
        XCTAssertFalse(own.contains("412"))
        XCTAssertTrue(own.contains("3.12.2026"))
        // Nennt der Fristsatz keinen Betrag, bleibt die Stelle offen.
        analysis.amounts[1].uncertain = false
        analysis.deadline.quote = "Bitte zahlen Sie bis 14.12.2026."
        XCTAssertTrue(body().contains("[Betrag]"))
    }

    // MARK: N6 Raten und Nachweis

    func testInstalmentsWarnAndAcknowledgeNothing() throws {
        var analysis = try demo()
        XCTAssertEqual(ReplyTemplates.caution(.instalments, analysis: analysis, country: "DE"), T("writer.note.instalments"))
        XCTAssertTrue(ReplyTemplates.draft(.instalments, analysis: analysis, country: "DE").body.contains("Ohne Anerkennung einer Rechtspflicht"))
        XCTAssertFalse(ReplyTemplates.kinds(for: analysis, country: "DE").contains(.proof))
        analysis.sender.kind = "debt_collector"
        XCTAssertEqual(ReplyTemplates.kinds(for: analysis, country: "DE").first, .proof)
        analysis = try demo()
        analysis.letterType = "warning"
        XCTAssertEqual(ReplyTemplates.kinds(for: analysis, country: "DE").first, .proof)
        XCTAssertEqual(ReplyTemplates.kinds(for: ScreenshotSupport.variant("scam", of: try demo()), country: "DE").first, .proof)
        let proof = ReplyTemplates.draft(.proof, analysis: analysis, country: "DE").body
        XCTAssertTrue(proof.contains("keine Anerkennung"))
        XCTAssertFalse(proof.contains("zahle"))
    }

    // MARK: N7 Kündigung und „Keine Frist“

    func testDismissalShowsTheRuleOfTheCountry() throws {
        let analysis = ScreenshotSupport.variant("termination", of: try demo())
        XCTAssertTrue(Termination.applies(to: analysis))
        XCTAssertTrue(Termination.text(country: "DE").contains("drei Wochen") && Termination.text(country: "DE").contains("§ 4"))
        XCTAssertTrue(Termination.text(country: "AT").contains("§ 105"))
        XCTAssertTrue(Termination.text(country: "CH").contains("336b"))
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertNil(item.deadline, "kein gerechnetes Datum")
        XCTAssertTrue(item.dueDates.isEmpty)
        XCTAssertTrue(Headline(item, now: .now).note.hasSuffix(T("termination.short")))
        XCTAssertTrue(item.needsLook)
        XCTAssertEqual(analysis.neededHelp.level, "lawyer")
        XCTAssertEqual(analysis.neededHelp.topic, "labour")
        XCTAssertTrue(Spoken.text(analysis, detailed: false, country: "DE", isDoubtful: false).contains("drei Wochen"))
        var other = analysis
        other.sender.kind = "landlord"
        XCTAssertEqual(Termination.kind(of: other), .home, "der Vermieter hat seine eigene Regel")
        XCTAssertFalse(Termination.applies(to: try demo()))
    }

    func testNoLanguageClaimsThereIsNoDeadline() {
        let old = ["Keine Frist", "No deadline", "Aucun délai", "Sin plazo", "Nessuna scadenza", "Sem prazo", "Geen termijn", "Brak terminu",
                   "ohne Frist", "sans délai", "senza scadenza", "zonder termijn", "bez terminu"].map { $0.lowercased() }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            for key in ["deadline.none.title", "deadline.none.short"] {
                XCTAssertFalse(old.contains(T(key).lowercased()), "\(language) \(key)")
            }
        }
    }
}
