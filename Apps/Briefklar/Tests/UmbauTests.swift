import XCTest
import SwiftData
import UserNotifications
import UIKit
import PhotoCore
@testable import Briefklar

/// Prüfungen zum Umbau (Kennungen P1 bis P8 aus dem Prüfbericht).
@MainActor
final class UmbauTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func moment(_ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    private func photo() throws -> UIImage {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "demo-scan", withExtension: "jpg"))
        return try XCTUnwrap(UIImage(contentsOfFile: url.path))
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    // MARK: P1 Erinnerungen

    func testReminderOnlyInTheFuture() {
        let due = [DueDate(kind: "pay", date: moment(24), isOpen: false)]
        let all = ReminderPlan.fires(id: UUID(), dueDates: due, now: moment(10), calendar: calendar)
        XCTAssertEqual(all.map(\.daysBefore), [3, 1, 0])
        XCTAssertEqual(all.map(\.date), [moment(21, 9), moment(23, 9), moment(24, 9)])
        // Zwei Tage vorher ist der erste Zeitpunkt schon vorbei.
        XCTAssertEqual(ReminderPlan.fires(id: UUID(), dueDates: due, now: moment(22), calendar: calendar).map(\.daysBefore), [1, 0])
        XCTAssertTrue(ReminderPlan.fires(id: UUID(), dueDates: due, now: moment(24, 10), calendar: calendar).isEmpty)
    }

    func testReminderCoversEveryDeadlineOnce() {
        let id = UUID()
        let due = [DueDate(kind: "pay", date: moment(28), isOpen: false), DueDate(kind: "objection", date: moment(18), isOpen: true),
                   DueDate(kind: "respond", date: moment(28), isOpen: true)]
        let fires = ReminderPlan.fires(id: id, dueDates: due, now: moment(1), calendar: calendar)
        XCTAssertEqual(fires.count, 6)
        XCTAssertEqual(fires.filter(\.isOpen).count, 3)
        XCTAssertEqual(Set(fires.map(\.id)).count, 6)
        XCTAssertTrue(Set(fires.map(\.id)).isSubset(of: Set(ReminderPlan.identifiers(id))))
    }

    /// Ratenplan mit acht Terminen, sechs sind vorbei: Die letzten beiden werden trotzdem erinnert.
    func testPastInstalmentsDoNotUseUpTheReminders() {
        let id = UUID()
        let due = [1, 4, 7, 10, 13, 16, 24, 28].map { DueDate(kind: "pay", date: moment($0), isOpen: false) }
        let fires = ReminderPlan.fires(id: id, dueDates: due, now: moment(17), calendar: calendar)
        XCTAssertEqual(fires.map(\.date), [moment(21, 9), moment(23, 9), moment(24, 9), moment(25, 9), moment(27, 9), moment(28, 9)])
        XCTAssertTrue(Set(fires.map(\.id)).isSubset(of: Set(ReminderPlan.identifiers(id))))
    }

    func testNoReminderAfterAnEarlyAppointment() {
        let early = [DueDate(kind: "appear", date: moment(28), isOpen: false, time: ClockTime(hour: 6, minute: 30))]
        let fires = ReminderPlan.fires(id: UUID(), dueDates: early, now: moment(1), calendar: calendar)
        XCTAssertEqual(fires.map(\.date), [moment(25, 9), moment(27, 9)])
    }

    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
    }

    func testReminderStateNeverClaimsMoreThanPlanned() {
        func state(_ wanted: Bool, _ permission: Reminders.Promise, _ planned: [Date], _ possible: Int, due: Bool = true) -> ReminderState {
            ReminderPlan.state(wanted: wanted, hasDueDate: due, permission: permission, planned: planned, possible: possible)
        }
        XCTAssertEqual(state(true, .none, [], 3), .denied)
        XCTAssertEqual(state(true, .ifAllowed, [], 3), .ask)
        XCTAssertEqual(state(true, .sure, [], 3), .off)
        XCTAssertEqual(state(true, .sure, [moment(23, 9), moment(21, 9)], 2), .planned(moment(21, 9)))
        XCTAssertEqual(state(true, .sure, [], 0), .tooLate)
        XCTAssertEqual(state(false, .sure, [], 3), .off)
        XCTAssertEqual(state(true, .sure, [], 0, due: false), .nothing)
    }

    func testCalendarAlarmsOnlyInTheFuture() {
        XCTAssertEqual(CalendarSheet.alarms(for: moment(24), now: moment(10), calendar: calendar), [moment(21, 9), moment(23, 9)])
        XCTAssertEqual(CalendarSheet.alarms(for: moment(24), now: moment(22), calendar: calendar), [moment(23, 9)])
    }

    // MARK: P2 Fristrechnung

    func testUnclearDeadlineIsNotShownAsNoDeadline() throws {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.basis = "fixed_date"
        analysis.deadline.date = ""
        analysis.deadline.quote = "Bitte zahlen Sie unverzüglich."
        XCTAssertEqual(LetterCase(analysis: analysis, pages: []).mainDeadline, .noPeriod)
        analysis.deadline.quote = ""
        XCTAssertEqual(LetterCase(analysis: analysis, pages: []).mainDeadline, .missingQuote)
        analysis.deadline.kind = "none"
        analysis.deadline.basis = "none"
        XCTAssertEqual(LetterCase(analysis: analysis, pages: []).mainDeadline, .none)
    }

    func testPeriodWithoutAmountUsesNoGuessedDate() throws {
        var deadline = try demo().deadline
        deadline.periodAmount = 0
        deadline.date = "2026-12-24"
        let plan = DeadlineRules.plan(for: deadline, letterDate: moment(1), receivedAt: moment(3), country: "DE", calendar: calendar)
        XCTAssertNil(plan.date)
        XCTAssertTrue(plan.noPeriod)
    }

    func testFixedDateMustStandInTheQuote() throws {
        var deadline = try demo().deadline
        deadline.basis = "fixed_date"
        deadline.isEstimated = false
        deadline.date = "2026-12-14"
        for quote in ["Zahlen Sie bis zum 14.12.2026.", "bis spätestens 14. Dezember 2026", "bis 14.12.", "bis 14.12. 15 Uhr", "bis 14.12.26", "jusqu'au 14 décembre 2026"] {
            deadline.quote = quote
            let plan = DeadlineRules.plan(for: deadline, letterDate: nil, receivedAt: nil, country: "DE")
            XCTAssertFalse(plan.dateDiffers, quote)
            XCTAssertFalse(plan.isEstimated, quote)
        }
        deadline.quote = "Zahlen Sie bis zum 24.12.2026."
        let wrong = DeadlineRules.plan(for: deadline, letterDate: nil, receivedAt: nil, country: "DE")
        XCTAssertTrue(wrong.dateDiffers)
        XCTAssertTrue(wrong.isEstimated)
    }

    func testAppointmentStaysOnItsDay() throws {
        // Sa 5.12.2026 + 14 Tage = Sa 19.12.
        var deadline = try demo().deadline
        deadline.periodAmount = 14
        deadline.periodUnit = "days"
        deadline.kind = "appear"
        let plan = DeadlineRules.plan(for: deadline, letterDate: nil, receivedAt: moment(5), country: "DE", calendar: calendar)
        XCTAssertEqual(plan.date.map { calendar.component(.day, from: $0) }, 19)
    }

    func testReceiptSuggestionIsNeverLateForPrivateSenders() {
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "tax_office"), 4)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "landlord"), 1)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "court"), 1)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "AT", senderKind: "authority"), 3)
    }

    func testEarliestDeadlineComesFirst() throws {
        var analysis = try demo()
        analysis.letterDate = Letters.dayString(.now)
        analysis.otherDeadlinesRaw?[0].periodAmount = 7
        analysis.otherDeadlinesRaw?[0].periodUnit = "days"
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        XCTAssertEqual(item.analysis?.deadline.kind, "objection")
        XCTAssertEqual(item.analysis?.otherDeadlines.map(\.kind), ["pay"])
        XCTAssertEqual(item.dueDates.count, 2)
        XCTAssertEqual(item.nextDue()?.kind, "objection")
        // „Keine“ als wichtigste Frist verdeckt eine genannte weitere nicht.
        analysis.deadline.kind = "none"
        XCTAssertNotNil(LetterCase(analysis: analysis, pages: []).deadline)
    }

    func testEditorInventsNothing() throws {
        var analysis = try demo()
        analysis.deadline.kind = "none"
        analysis.deadline.basis = "none"
        analysis.otherDeadlinesRaw = nil
        let none = LetterCase(analysis: analysis, pages: [])
        none.setDeadline(nil)
        XCTAssertNil(none.deadline)
        // Ohne Briefdatum: Der Ankunftstag allein bestätigt nichts, unverändert sichern schon.
        var undated = try demo()
        undated.letterDate = ""
        undated.otherDeadlinesRaw = nil
        let open = LetterCase(analysis: undated, pages: [], country: "DE")
        open.confirmReceipt(moment(1))
        XCTAssertTrue(open.deadlineIsOpen)
        open.setDeadline(open.deadline)
        XCTAssertFalse(open.deadlineManual)
        XCTAssertFalse(open.deadlineIsOpen)
        // Eigenes Datum bleibt, auch wenn danach der Ankunftstag kommt.
        open.setDeadline(moment(30))
        open.confirmReceipt(moment(2))
        XCTAssertEqual(open.deadline, moment(30))
    }

    func testActionNeverShowsForeignAmount() throws {
        var analysis = try demo()
        XCTAssertEqual(Letters.actionText(analysis.deadline, in: analysis), "412 € zahlen")
        analysis.deadline.action = "421 € zahlen"
        XCTAssertEqual(Letters.actionText(analysis.deadline, in: analysis), T("action.pay"))
        analysis.deadline.action = ""
        XCTAssertEqual(Letters.actionText(analysis.deadline, in: analysis), T("action.pay"))
        XCTAssertEqual(Letters.numbers(in: "1.234,50 € und 1,234.50 und 3.865 und 412"), [1234.5, 1234.5, 3865, 412])
    }

    // MARK: P4 Datenverlust

    func testFollowUpKeepsOneLetter() throws {
        let box = try container()
        let session = ResultSession()
        let capture = UUID()
        let item = LetterCase(analysis: try demo(), pages: [])
        box.mainContext.insert(item)
        session.remember(item, for: capture)
        let again = try XCTUnwrap(session.item(for: capture))
        again.add(question: "Kann ich in Raten zahlen?", answer: "Ja, frag nach.")
        again.add(question: "Kann ich in Raten zahlen?", answer: "Ja, frag nach.")
        try box.mainContext.save()
        XCTAssertNil(session.item(for: UUID()))
        let all = try box.mainContext.fetch(FetchDescriptor<LetterCase>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.questions.count, 1)
    }

    func testDraftAndSpotsAreStored() throws {
        let box = try container()
        let item = LetterCase(analysis: try demo(), pages: [])
        box.mainContext.insert(item)
        let draft = ReplyDraft(kind: "instalments", recipient: "Finanzamt", subject: "Raten", body: "Mein Text")
        item.draft = draft
        let point = CGPoint(x: 0.1, y: 0.2)
        let spot = QuoteSpot(page: 0, quads: [.init(topLeft: point, topRight: point, bottomRight: point, bottomLeft: point)])
        item.spots = [nil, spot]
        item.checkedValues = ["a"]
        try box.mainContext.save()
        XCTAssertEqual(item.draft, draft)
        XCTAssertEqual(item.spots, [nil, spot])
        XCTAssertEqual(item.checkedValues, ["a"])
        item.draft = nil
        XCTAssertNil(item.draft)
    }

    // MARK: P5 Löschen

    func testDeleteAllRemovesLettersSenderAndPDFs() throws {
        let box = try container()
        box.mainContext.insert(LetterCase(analysis: try demo(), pages: []))
        try box.mainContext.save()
        UserDefaults.standard.set("Erika Beispiel", forKey: SenderProfile.nameKey)
        UserDefaults.standard.set("Lindenweg 7", forKey: SenderProfile.addressKey)
        UserDefaults.standard.set("Musterstadt", forKey: SenderProfile.placeKey)
        let pdf = try XCTUnwrap(ReplyPDF.make(senderName: "E", senderAddress: "L", recipient: "F", subject: "S", body: "B", place: "M", date: .now))
        XCTAssertTrue(FileManager.default.fileExists(atPath: pdf.path))
        AllData.delete(in: box.mainContext)
        XCTAssertEqual(try box.mainContext.fetchCount(FetchDescriptor<LetterCase>()), 0)
        for key in [SenderProfile.nameKey, SenderProfile.addressKey, SenderProfile.placeKey] {
            XCTAssertNil(UserDefaults.standard.string(forKey: key))
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: pdf.path))
    }

    // MARK: P6 Antwort

    func testRemedyWordFollowsLetterThenCountry() throws {
        var analysis = try demo()
        XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: "AT"), "Einspruch")
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.quote = "Zahlen Sie innerhalb eines Monats."
        XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: "DE"), "Einspruch")
        XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: "AT"), "Beschwerde")
        XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: "CH"), "Einsprache")
        analysis.sender.kind = "job_center"
        XCTAssertEqual(ReplyTemplates.remedyWord(for: analysis, country: "DE"), "Widerspruch")
        XCTAssertFalse(ReplyTemplates.draft(.objection, analysis: analysis).body.contains("fristgerecht"))
    }

    func testSignaturePlaceholdersAreRemovedOnce() {
        let body = "Text [Grund]\n\nMit freundlichen Grüßen\n\n[Vorname Nachname]\n[Datum], [Unterschrift]"
        let clean = ReplyTemplates.withoutSignature(body)
        XCTAssertEqual(clean, "Text [Grund]\n\nMit freundlichen Grüßen")
        XCTAssertEqual(ReplyTemplates.openPlaceholders("[Datum]", clean), 2)
    }

    func testReplyPDFIsA4AndReadable() throws {
        let long = Array(repeating: "Ein langer Absatz, der mehrere Seiten füllt.", count: 200).joined(separator: "\n")
        let url = try XCTUnwrap(ReplyPDF.make(senderName: "Erika Beispiel", senderAddress: "Lindenweg 7", recipient: "Finanzamt",
                                              subject: "Betreff", body: long, place: "Musterstadt", date: .now))
        let result = try XCTUnwrap(PDFPages.load(url))
        XCTAssertGreaterThan(result.pageCount, 2)
        let first = try XCTUnwrap(result.images.first)
        XCTAssertEqual(first.size.height / first.size.width, 841.8 / 595.2, accuracy: 0.02)
        ReplyPDF.deleteAll()
    }

    // MARK: P7 Stelle im Brief

    func testQuoteFoundAcrossLinesAndHyphens() throws {
        let lines = ["Bei der Pauschale wurden 180 Tage", "anerkannt. Die Abschluss-", "zahlung ist innerhalb eines Monats", "nach Bekanntgabe zu entrichten. Bank"]
        let found = try XCTUnwrap(QuoteFinder.match("Die Abschlusszahlung ist innerhalb eines Monats nach Bekanntgabe zu entrichten.", in: lines))
        XCTAssertEqual(found.keys.sorted(), [1, 2, 3])
        XCTAssertEqual(found[1].map { String(lines[1][$0]) }, "Die Abschluss-")
        XCTAssertEqual(found[3].map { String(lines[3][$0]) }, "nach Bekanntgabe zu entrichten.")
    }

    func testQuoteWithSmallReadingErrorIsFoundButWrongDateIsNot() {
        let lines = ["Zahlen Sie den offenen Betrag", "bis spätestens zum 14.12.2026 auf unser Konto."]
        XCTAssertNotNil(QuoteFinder.match("Zahlen Sie den offencn Betrag bis spatestens zum 14.12.2026", in: lines))
        XCTAssertNil(QuoteFinder.match("Zahlen Sie den offenen Betrag bis spätestens zum 24.12.2026", in: lines))
        XCTAssertNil(QuoteFinder.match("Reichen Sie die Unterlagen innerhalb von zwei Wochen ein", in: lines))
        XCTAssertNil(QuoteFinder.match("", in: lines))
    }

    /// Texterkennung auf dem Gerät findet beide Fristsätze im Beispielbrief an der richtigen Stelle.
    func testQuotesFoundOnDemoPhoto() async throws {
        let analysis = try demo()
        let spots = await QuoteFinder.locate(analysis.allDeadlines.map(\.quote), in: [try photo()])
        XCTAssertEqual(spots.count, 2)
        let payment = try XCTUnwrap(spots[0]), objection = try XCTUnwrap(spots[1])
        XCTAssertEqual(payment.quads.count, 2)
        // Zeilen „Die Abschlusszahlung …“ und „Bekanntgabe dieses …“: 0,615 bis 0,652 der Bildhöhe (Ecken aus beispielbrief.py).
        XCTAssertEqual(payment.quads[0].minY, 0.614, accuracy: 0.02)
        XCTAssertEqual(payment.bottom, 0.651, accuracy: 0.02)
        XCTAssertEqual(payment.quads[0].minX, 0.122, accuracy: 0.02)
        XCTAssertGreaterThan(objection.quads[0].minY, payment.bottom)
    }

    /// Der Strich der Begrüßung beginnt auf dem Fristsatz im Foto: Texterkennung und feste Zeilenlage stimmen überein.
    func testWelcomeMarkerSitsOnTheSentence() async throws {
        let photo = try XCTUnwrap(UIImage(named: "welcome-letter.jpg"))
        XCTAssertEqual(photo.size.height / photo.size.width, WelcomeDrawing.ratio, accuracy: 0.002)
        let found = await QuoteFinder.locate([try demo().deadline.quote], in: [photo])
        let spot = try XCTUnwrap(found.first ?? nil)
        XCTAssertEqual(spot.quads.count, 2)
        for (quad, line) in zip(spot.quads, WelcomeDrawing.lines) {
            XCTAssertEqual((quad.minY + quad.maxY) / 2, line.midY, accuracy: 0.012)
            XCTAssertEqual(quad.minX, line.minX, accuracy: 0.02)
            XCTAssertEqual(quad.maxX, line.maxX, accuracy: 0.03)
        }
    }

    /// Die Sprachwahl zeigt dieselbe Frist in der Schreibweise der Sprache, die Länderwahl die Frist nach den Regeln des Landes.
    @MainActor
    func testQuestionsShowTheSameDeadline() throws {
        let day = moment(24)
        XCTAssertEqual(SampleSentence.when(day, in: "simple_german"), "bis 24. Dez.")
        XCTAssertTrue(SampleSentence.when(day, in: "Turkish").contains("24"))
        XCTAssertNotEqual(SampleSentence.when(day, in: "Polish"), SampleSentence.when(day, in: "English"))
        let germany = try XCTUnwrap(SampleSentence.day(country: "DE")), swiss = try XCTUnwrap(SampleSentence.day(country: "CH"))
        XCTAssertLessThanOrEqual(swiss, germany)
    }

    /// Der Ausschnitt zeigt den ganzen Satz, bleibt im Bild und endet kurz unter der letzten Fundzeile.
    func testCropKeepsMarkedSentenceVisible() throws {
        let quad = QuoteSpot.Quad(topLeft: .init(x: 0.1, y: 0.95), topRight: .init(x: 0.7, y: 0.95),
                                  bottomRight: .init(x: 0.7, y: 0.97), bottomLeft: .init(x: 0.1, y: 0.97))
        let size = CGSize(width: 1320, height: 1840)
        let frame = try XCTUnwrap(LetterCrop.frame(image: size, spot: QuoteSpot(page: 0, quads: [quad])))
        XCTAssertEqual(frame.angle, 0, accuracy: 0.0001)
        XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -0.5, dy: -0.5).contains(frame.rect))
        let line = try XCTUnwrap(frame.lines.first)
        XCTAssertGreaterThanOrEqual(line.minX, 0)
        XCTAssertLessThanOrEqual(line.maxX, 1)
        XCTAssertGreaterThan(line.minY, 0.5)
        XCTAssertLessThanOrEqual(line.maxY, 1)
        XCTAssertNil(LetterCrop.frame(image: size, spot: QuoteSpot(page: 0, quads: [])))
    }

    /// Schief fotografiert: Der Ausschnitt wird gedreht, die Zeile steht danach waagerecht.
    func testCropStraightensTheLine() throws {
        let quad = QuoteSpot.Quad(topLeft: .init(x: 0.1, y: 0.5), topRight: .init(x: 0.7, y: 0.53),
                                  bottomRight: .init(x: 0.7, y: 0.55), bottomLeft: .init(x: 0.1, y: 0.52))
        let frame = try XCTUnwrap(LetterCrop.frame(image: CGSize(width: 1000, height: 1000), spot: QuoteSpot(page: 0, quads: [quad])))
        XCTAssertEqual(frame.angle, atan2(30, 600), accuracy: 0.0001)
        XCTAssertLessThan(try XCTUnwrap(frame.lines.first).height * frame.rect.height, 25)
    }

    /// Beträge am rechten Rand des Ausschnitts stehen nie über den Seitenrand hinaus.
    func testCutoutEndsAtTheMargin() {
        for width in [CGFloat(375), 390, 440] {
            for isCard in [false, true] {
                let frame = LetterHero.photoFrame(width: width, ratio: 0.4, isCard: isCard)
                XCTAssertEqual(frame.maxX, width - Post.margin, accuracy: 0.01)
                XCTAssertEqual(frame.height, frame.width * 0.4, accuracy: 0.01)
            }
        }
    }

    /// Kleines iPhone, langer Fristsatz: Das Foto wird kleiner, damit der Knopf ohne Rollen zu sehen bleibt.
    func testTallCutoutShrinksOnSmallPhones() {
        let small = LetterHero.photoLimit(page: 647, bar: 60)
        XCTAssertEqual(small, 223, accuracy: 0.01)
        let frame = LetterHero.photoFrame(width: 375, ratio: 0.8, isCard: false, maxHeight: small)
        XCTAssertEqual(frame.height, small, accuracy: 0.01)
        XCTAssertEqual(frame.width, small / 0.8, accuracy: 0.01)
        XCTAssertLessThanOrEqual(frame.maxX, 375 - Post.margin)
        // Kurzer Satz oder großes iPhone: wie bisher bis zum Seitenrand.
        let short = LetterHero.photoFrame(width: 375, ratio: 0.4, isCard: false, maxHeight: small)
        XCTAssertEqual(short.maxX, 375 - Post.margin, accuracy: 0.01)
        let large = LetterHero.photoFrame(width: 440, ratio: 0.8, isCard: false, maxHeight: LetterHero.photoLimit(page: 860, bar: 60))
        XCTAssertEqual(large.maxX, 440 - Post.margin, accuracy: 0.01)
        // Sehr wenig Platz: Das Foto bleibt erkennbar. Ohne Messung gilt keine Grenze.
        XCTAssertEqual(LetterHero.photoLimit(page: 400, bar: 60), 130, accuracy: 0.01)
        XCTAssertEqual(LetterHero.photoLimit(page: 0, bar: 0), .infinity)
    }

    /// Im Rahmen ragt der Marker links nicht über die runden Ecken, rechts und unten läuft er frei weiter.
    func testMarkerStaysInsideRoundedCorner() {
        let photo = CGRect(x: 20, y: 0, width: 350, height: 140)
        let card = LetterHero.markerArea(photo: photo, corner: 16)
        XCTAssertFalse(card.contains(CGPoint(x: 21, y: 139)))
        XCTAssertFalse(card.contains(CGPoint(x: 18, y: 100)))
        XCTAssertTrue(card.contains(CGPoint(x: 22, y: 100)))
        XCTAssertTrue(card.contains(CGPoint(x: 300, y: 100)))
        XCTAssertTrue(card.contains(CGPoint(x: 380, y: 130)))
        XCTAssertTrue(card.contains(CGPoint(x: 0, y: 180)))
        XCTAssertTrue(LetterHero.markerArea(photo: photo, corner: 0).contains(CGPoint(x: 21, y: 139)))
    }

    /// Das Begrüßungsfoto endet unten rein weiß, sonst wechselt der Marker an der Bildkante den Gelbton.
    func testWelcomePhotoEndsWhite() throws {
        let photo = try XCTUnwrap(UIImage(named: "welcome-letter.jpg")?.cgImage)
        let edge = try XCTUnwrap(photo.cropping(to: CGRect(x: 0, y: photo.height - 6, width: photo.width, height: 6)))
        let width = edge.width, height = edge.height
        var pixels = [UInt8](repeating: 0, count: width * height)
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.draw(edge, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        XCTAssertTrue(isDrawn)
        XCTAssertGreaterThan(pixels.min() ?? 0, 245)
    }

    // MARK: P8 PDF

    func testPDFTakesFourPagesAndSaysWhatIsMissing() throws {
        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let data = UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            for _ in 0..<6 { context.beginPage() }
        }
        let result = try XCTUnwrap(PDFPages.render(data))
        XCTAssertEqual(result.images.count, 4)
        XCTAssertEqual(result.leftOut, 2)
        XCTAssertNil(PDFPages.render(Data("kein PDF".utf8)))
    }

    // MARK: Sprachen

    func testAllLanguagesAreInTheBundle() throws {
        let german = Bundle.main.path(forResource: "de", ofType: "lproj").flatMap { Bundle(path: $0) }
        for option in AppLang.options {
            let path = try XCTUnwrap(Bundle.main.path(forResource: option.id, ofType: "lproj"), option.id)
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "remind.ask", value: nil, table: nil)
            XCTAssertNotEqual(text, "remind.ask", option.id)
            if option.id != "de" { XCTAssertNotEqual(text, german?.localizedString(forKey: "remind.ask", value: nil, table: nil)) }
        }
    }

    func testChosenLanguageDrivesTextDateAndExplanation() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        XCTAssertEqual(T("common.cancel"), "Anuluj")
        XCTAssertTrue(moment(28).dayMonth.contains("grudnia"))
        XCTAssertEqual(AppLang.englishName(AppLang.effective), "Polish")
    }

    func testIBANInGroupsOfFour() {
        XCTAssertEqual(Letters.readable("DE46370501980000123456"), "DE46 3705 0198 0000 1234 56")
        XCTAssertEqual(Letters.readable("214/5032/1187"), "214/5032/1187")
        XCTAssertTrue("نص عربي".isRightToLeft)
        XCTAssertFalse("Deutscher Text".isRightToLeft)
    }
}
