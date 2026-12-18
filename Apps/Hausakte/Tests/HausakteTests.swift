import XCTest
import UIKit
import PDFKit
@testable import Hausakte

private let cal: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = .current
    return c
}()

private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
    cal.date(from: DateComponents(year: y, month: m, day: d))!
}

/// Freigabetest „Fristen nie geraten“: nur mit Schlüsselwort und Datum, immer mit Textstelle.
final class DeadlineFinderTests: XCTestCase {
    let now = day(2026, 12, 14)

    func testIdCardExpiryGerman() {
        let hit = DeadlineFinder.find(pages: ["BUNDESREPUBLIK DEUTSCHLAND\nPERSONALAUSWEIS\nGültig bis 03.03.2029"], now: now)
        XCTAssertEqual(hit?.kind, .expires)
        XCTAssertEqual(hit?.date, day(2029, 3, 3))
        XCTAssertEqual(hit?.quote, "Gültig bis 03.03.2029")
        XCTAssertEqual(hit?.page, 1)
        XCTAssertEqual(hit?.line, 3)
        XCTAssertEqual(hit?.certainty, .sure)
    }

    func testPassportEnglishWrittenMonth() {
        let hit = DeadlineFinder.find(pages: ["PASSPORT\nDate of expiry 14 November 2027"], now: now)
        XCTAssertEqual(hit?.kind, .expires)
        XCTAssertEqual(hit?.date, day(2027, 11, 14))
    }

    func testOtherLanguages() {
        XCTAssertEqual(DeadlineFinder.find(pages: ["Carte nationale d'identité\nValable jusqu'au 12.05.2030"], now: now)?.date,
                       day(2030, 5, 12))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Fecha de caducidad: 31 de diciembre de 2028"], now: now)?.date,
                       day(2028, 12, 31))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Data di scadenza 01/02/2031"], now: now)?.date, day(2031, 2, 1))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Válido até 15.06.2029"], now: now)?.date, day(2029, 6, 15))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Geldig tot 20-04-2032"], now: now)?.date, day(2032, 4, 20))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Ważny do 07.09.2033"], now: now)?.date, day(2033, 9, 7))
    }

    func testNoticePeriodMonthsBeforeYearEnd() {
        let text = "Der Vertrag verlängert sich um ein Jahr, wenn er nicht spätestens drei Monate vor Ablauf (31.12.) gekündigt wird."
        let hit = DeadlineFinder.find(pages: ["Hausratversicherung", text], now: now)
        XCTAssertEqual(hit?.kind, .cancelBy)
        XCTAssertEqual(hit?.date, day(2027, 9, 30))
        XCTAssertEqual(hit?.page, 2)
        XCTAssertEqual(hit?.quote, text)
        XCTAssertEqual(hit?.certainty, .likely, "ohne Jahr nur wahrscheinlich")
    }

    func testInspectionMonthYear() {
        let hit = DeadlineFinder.find(pages: ["Fahrzeugschein VW Golf\nNächste HU 02/27"], now: now)
        XCTAssertEqual(hit?.kind, .inspection)
        XCTAssertEqual(hit?.date, day(2027, 2, 28))
    }

    func testWarrantyMonthsFromPurchase() {
        let hit = DeadlineFinder.find(pages: ["Kaufbeleg\nGarantie 24 Monate ab 18.03.2025"], now: now)
        XCTAssertEqual(hit?.kind, .warrantyEnd)
        XCTAssertEqual(hit?.date, day(2027, 3, 18))
    }

    func testDateOnNextLine() {
        let hit = DeadlineFinder.find(pages: ["Kündigungsfrist:\n30.06.2027"], now: now)
        XCTAssertEqual(hit?.kind, .cancelBy)
        XCTAssertEqual(hit?.date, day(2027, 6, 30))
        XCTAssertEqual(hit?.certainty, .likely)
        XCTAssertEqual(hit?.quote, "Kündigungsfrist: 30.06.2027")
    }

    /// Ohne Schlüsselwort keine Frist, auch wenn Daten im Text stehen.
    func testNeverGuesses() {
        XCTAssertNil(DeadlineFinder.find(pages: ["Rechnung vom 03.11.2026\nBetrag 49,95 €"], now: now))
        XCTAssertNil(DeadlineFinder.find(pages: ["Gültig bis"], now: now))
        XCTAssertNil(DeadlineFinder.find(pages: [""], now: now))
        XCTAssertNil(DeadlineFinder.find(pages: ["Gültig bis 31.02.2029"], now: now), "kein 31. Februar")
    }

    func testDeadlineKeepsQuoteAndReminderDate() {
        let deadline = DeadlineFinder.find(pages: ["Gültig bis 03.03.2029"], now: now)!.deadline
        XCTAssertNotNil(deadline.quote)
        XCTAssertEqual(deadline.leadDays, 90)
        XCTAssertLessThan(deadline.reminderDate(calendar: cal), deadline.date)
    }
}

final class ClassifierTests: XCTestCase {
    func testFolderSuggestions() {
        XCTAssertEqual(Classifier.suggest(text: "PERSONALAUSWEIS\nBerger Jana").folder, .ids)
        XCTAssertEqual(Classifier.suggest(text: "Passport / Passeport").kind, .passport)
        XCTAssertEqual(Classifier.suggest(text: "Wohnraummietvertrag zwischen Vermieter und Mieter").kind, .lease)
        XCTAssertEqual(Classifier.suggest(text: "Nordstern Versicherung AG\nHausratversicherung\nVersicherungsschein").kind, .contents)
        XCTAssertEqual(Classifier.suggest(text: "Zulassungsbescheinigung Teil I").folder, .car)
        XCTAssertEqual(Classifier.suggest(text: "Patientenverfügung").folder, .health)
        XCTAssertEqual(Classifier.suggest(text: "Gehaltsabrechnung November").folder, .work)
        XCTAssertEqual(Classifier.suggest(text: "Kassenbon\nGarantie 2 Jahre").folder, .warranty)
    }

    func testOtherLanguages() {
        XCTAssertEqual(Classifier.suggest(text: "Contrat de location").kind, .lease)
        XCTAssertEqual(Classifier.suggest(text: "Contratto di lavoro").folder, .work)
        XCTAssertEqual(Classifier.suggest(text: "Huurovereenkomst").kind, .lease)
        XCTAssertEqual(Classifier.suggest(text: "Dowód osobisty").kind, .idCard)
        XCTAssertEqual(Classifier.suggest(text: "Pełnomocnictwo").kind, .powerOfAttorney)
        XCTAssertEqual(Classifier.suggest(text: "Seguro de hogar").kind, .contents)
    }

    func testWordBoundariesAndUnknown() {
        let unknown = Classifier.suggest(text: "Einladung zum Sommerfest")
        XCTAssertEqual(unknown.kind, .other)
        XCTAssertEqual(unknown.certainty, .likely)
        // „police“ darf nicht in „policeman“ stecken.
        XCTAssertNotEqual(Classifier.suggest(text: "policeman").kind, .policy)
    }

    func testTitleParts() {
        let parts = Classifier.titleParts(text: "Nordstern Versicherung AG\nHausratversicherung\nBeginn 01.01.2026", kind: .contents)
        XCTAssertEqual(parts.first, DocKind.contents.title)
        XCTAssertTrue(parts.contains("Nordstern Versicherung AG"))
        XCTAssertEqual(parts.count, 3)
    }
}

@MainActor
final class StoreTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func sampleImage() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 200, height: 280)).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 200, height: 280))
        }
    }

    func testRoundTrip() throws {
        let store = DocStore(root: root)
        store.setHousehold("Berger")
        store.addPerson("Jana")
        let jana = try XCTUnwrap(store.people.first)
        let pdf = PDFMaker.pdf(from: [sampleImage(), sampleImage()])
        XCTAssertEqual(PDFMaker.pageCount(pdf), 2)
        let deadline = Deadline(kind: .expires, date: day(2029, 3, 3), quote: "Gültig bis 03.03.2029", page: 1, line: 3,
                                certainty: .sure)
        let saved = try store.add(Doc(title: "Personalausweis Jana", kind: .idCard, folder: .ids, personID: jana.id,
                                      pageCount: 2, pageTexts: ["Gültig bis 03.03.2029", ""], deadline: deadline), pdf: pdf)
        XCTAssertEqual(saved.serial, 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.pdfURL(for: saved).path))

        let reloaded = DocStore(root: root)
        XCTAssertEqual(reloaded.docs, store.docs)
        XCTAssertEqual(reloaded.index.household, "Berger")
        XCTAssertEqual(reloaded.people.map(\.name), ["Jana"])
        XCTAssertEqual(reloaded.docs.first?.deadline, deadline)
        XCTAssertEqual(reloaded.search("gültig").map(\.id), [saved.id])
        XCTAssertEqual(reloaded.search("GULTIG 2029").map(\.id), [saved.id], "Groß/klein und Umlaute egal")
        XCTAssertTrue(reloaded.search("Mietvertrag").isEmpty)

        reloaded.delete(saved)
        XCTAssertFalse(FileManager.default.fileExists(atPath: reloaded.pdfURL(for: saved).path))
        XCTAssertTrue(DocStore(root: root).docs.isEmpty)
    }

    func testFreeLimitAndCompleteness() throws {
        let store = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [sampleImage()])
        try store.add(Doc(title: "Mietvertrag", kind: .lease, folder: .home, pageCount: 1, pageTexts: [""]), pdf: pdf)
        let home = store.completeness(of: .home)
        XCTAssertEqual(home.present, [.lease])
        XCTAssertEqual(home.missing, [.handover])
        store.toggleDismissed(.handover)
        XCTAssertTrue(store.completeness(of: .home).isComplete)

        for i in 1..<DocStore.freeDocuments {
            try store.add(Doc(title: "Beleg \(i)", kind: .receipt, folder: .warranty, pageCount: 1, pageTexts: [""]), pdf: pdf)
        }
        XCTAssertFalse(store.canAdd(hasAccess: false))
        XCTAssertTrue(store.canAdd(hasAccess: true))
    }

    /// Notfallmappe: Inhaltsverzeichnis + alle Seiten der Mappen + Kontaktblatt in einem PDF.
    func testEmergencyBinderPageCount() throws {
        let store = DocStore(root: root)
        try store.add(Doc(title: "Ausweis", kind: .idCard, folder: .ids, pageCount: 2, pageTexts: ["", ""]),
                      pdf: PDFMaker.pdf(from: [sampleImage(), sampleImage()]))
        try store.add(Doc(title: "Patientenverfügung", kind: .livingWill, folder: .health, pageCount: 3, pageTexts: ["", "", ""]),
                      pdf: PDFMaker.pdf(from: [sampleImage(), sampleImage(), sampleImage()]))
        try store.add(Doc(title: "Mietvertrag", kind: .lease, folder: .home, pageCount: 1, pageTexts: [""]),
                      pdf: PDFMaker.pdf(from: [sampleImage()]))

        let sections = EmergencyBinder.sections(for: [.ids, .health, .insurance], in: store.docs)
        XCTAssertEqual(sections.map(\.folder), [.ids, .health], "leere Mappen fallen weg")
        let plan = EmergencyBinder.plan(sections: sections, hasContacts: true) { $0.pageCount }
        XCTAssertEqual(plan.tocPages, 1)
        XCTAssertEqual(plan.totalPages, 1 + 2 + 3 + 1)
        XCTAssertEqual(plan.entries.first?.page, 2)
        XCTAssertEqual(plan.contactsPage, 7)

        let data = EmergencyBinder.build(title: "Notfallmappe Berger", date: .now, sections: sections,
                                         contacts: ["Hausarzt · 089 123"]) { store.pdfURL(for: $0) }
        let pdf = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(pdf.pageCount, plan.totalPages)
        XCTAssertEqual(pdf.outlineRoot?.numberOfChildren, 3)

        let noContacts = EmergencyBinder.build(title: "X", date: .now, sections: sections, contacts: []) { store.pdfURL(for: $0) }
        XCTAssertEqual(PDFDocument(data: noContacts)?.pageCount, 6)
    }

    /// Abgehakte Fristen verschwinden aus „kommt noch“ und aus den Erinnerungen und lassen sich zurückholen.
    func testDoneDeadline() throws {
        let store = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [sampleImage()])
        let future = Calendar.current.date(byAdding: .year, value: 1, to: .now)!
        let saved = try store.add(Doc(title: "Haftpflicht", kind: .liability, folder: .insurance, pageCount: 1, pageTexts: [""],
                                      deadline: Deadline(kind: .cancelBy, date: future, certainty: .sure)), pdf: pdf)
        XCTAssertEqual(store.upcoming().map(\.id), [saved.id])
        store.setDone(saved, true)
        XCTAssertTrue(store.upcoming().isEmpty)
        XCTAssertEqual(store.doneDeadlines.map(\.id), [saved.id])
        XCTAssertTrue(ReminderPlanner.plans(docs: store.docs).isEmpty)
        XCTAssertEqual(DocStore(root: root).doneDeadlines.count, 1, "bleibt nach Neustart erledigt")
        store.setDone(try XCTUnwrap(store.docs.first), false)
        XCTAssertEqual(store.upcoming().count, 1)
    }

    func testLongTableOfContentsGetsMorePages() {
        XCTAssertEqual(EmergencyBinder.tocPages(forLines: EmergencyBinder.firstPageLines), 1)
        XCTAssertEqual(EmergencyBinder.tocPages(forLines: EmergencyBinder.firstPageLines + 1), 2)
        XCTAssertEqual(EmergencyBinder.tocPages(forLines: EmergencyBinder.firstPageLines + EmergencyBinder.otherPageLines + 1), 3)
    }

    func testReminderPlans() {
        let now = day(2026, 12, 14)
        var doc = Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: [""],
                      deadline: Deadline(kind: .expires, date: day(2027, 11, 14), certainty: .sure))
        XCTAssertEqual(ReminderPlanner.plans(docs: [doc], now: now, calendar: cal).count, 1)
        doc.deadline?.remind = false
        XCTAssertTrue(ReminderPlanner.plans(docs: [doc], now: now, calendar: cal).isEmpty)
        let past = Doc(title: "Alt", kind: .passport, folder: .ids, pageCount: 1, pageTexts: [""],
                       deadline: Deadline(kind: .expires, date: day(2026, 12, 20), certainty: .sure))
        XCTAssertTrue(ReminderPlanner.plans(docs: [past], now: now, calendar: cal).isEmpty, "Erinnerung läge vor heute")
    }

    func testDraftFromText() {
        let draft = FilingDraft.make(pageTexts: ["REISEPASS\nDate of expiry 14.11.2027"], pdf: Data(), pageCount: 1,
                                     now: day(2026, 12, 14))
        XCTAssertEqual(draft.kind, .passport)
        XCTAssertEqual(draft.folder, .ids)
        XCTAssertEqual(draft.deadline?.date, day(2027, 11, 14))
    }
}
