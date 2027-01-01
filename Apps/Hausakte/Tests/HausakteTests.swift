import XCTest
import UIKit
import PDFKit
import SwiftUI
@testable import Hausakte

private let cal: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = .current
    return c
}()

private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
    cal.date(from: DateComponents(year: y, month: m, day: d))!
}

private func nineOClock(_ y: Int, _ m: Int, _ d: Int) -> Date {
    cal.date(bySettingHour: 9, minute: 0, second: 0, of: day(y, m, d))!
}

/// Bild einer Seite mit gedruckten Zeilen, ohne Textebene (wie ein Scan).
private func scanImage(_ lines: [String]) -> UIImage {
    let size = CGSize(width: 1240, height: 1754)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
        UIColor.white.setFill()
        ctx.fill(CGRect(origin: .zero, size: size))
        for (i, line) in lines.enumerated() {
            (line as NSString).draw(at: CGPoint(x: 120, y: 160 + CGFloat(i) * 110),
                                    withAttributes: [.font: UIFont.systemFont(ofSize: 52, weight: .semibold), .foregroundColor: UIColor.black])
        }
    }
}

/// PDF mit gedruckten Zeilen und Textebene (wie aus einem Programm).
private func linePDF(_ lines: [String]) -> Data {
    UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
        ctx.beginPage()
        for (i, line) in lines.enumerated() {
            (line as NSString).draw(at: CGPoint(x: 60, y: 80 + CGFloat(i) * 40),
                                    withAttributes: [.font: UIFont.systemFont(ofSize: 15), .foregroundColor: UIColor.black])
        }
    }
}

/// Führt `body` in jeder Sprache der App aus und stellt die Wahl danach wieder her.
private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
    let before = UserDefaults.standard.string(forKey: AppLang.key)
    defer {
        if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
    }
    for code in AppLang.codes {
        UserDefaults.standard.set(code, forKey: AppLang.key)
        try body(code)
    }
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

    /// Hausakte-P1: genau die vier Sätze aus dem Prüfbericht.
    func testReportedWrongDeadlines() {
        let weeks = DeadlineFinder.find(pages: ["Kündigungsfrist 6 Wochen zum 31.12.2027"], now: now)
        XCTAssertEqual(weeks?.kind, .cancelBy)
        XCTAssertEqual(weeks?.date, day(2027, 11, 19))
        XCTAssertEqual(weeks?.certainty, .sure)

        let years = DeadlineFinder.find(pages: ["Garantie 2 Jahre ab 14.12.2026"], now: now)
        XCTAssertEqual(years?.kind, .warrantyEnd)
        XCTAssertEqual(years?.date, day(2028, 12, 14))

        XCTAssertNil(DeadlineFinder.find(pages: ["Vertragsbeginn 01.01.2024, Kündigungsfrist 3 Monate"], now: now))
        XCTAssertNil(DeadlineFinder.find(pages: ["Zahlbar spätestens 15.01.2027"], now: now))
    }

    func testSpansInOtherUnitsAndLanguages() {
        func date(_ s: String) -> Date? { DeadlineFinder.find(pages: [s], now: now)?.date }
        XCTAssertEqual(date("Kündigungsfrist 30 Tage zum 31.12.2027"), day(2027, 12, 1))
        XCTAssertEqual(date("Notice period: 3 months before end of contract 31 December 2027"), day(2027, 9, 30))
        XCTAssertEqual(date("Préavis de 2 mois avant le 31.12.2027"), day(2027, 10, 31))
        XCTAssertEqual(date("Opzegtermijn 4 weken voor 31-12-2027"), day(2027, 12, 3))
        XCTAssertEqual(date("Garanzia 2 anni dal 01.03.2026"), day(2028, 3, 1))
        XCTAssertEqual(date("Gwarancja 24 miesiące od 01.03.2026"), day(2028, 3, 1))
        XCTAssertEqual(date("Garantie 2 Jahre bis 01.03.2028"), day(2028, 3, 1), "„bis“ gilt direkt, nichts wird addiert")
        XCTAssertEqual(date("Kaufdatum 18.03.2026, Garantie 24 Monate"), day(2028, 3, 18))
    }

    /// Unklares und Vergangenes ergibt keine Frist.
    func testUnclearOrPastGivesNothing() {
        for text in ["Kündigungsfrist 3 Monate, Vertragsbeginn 01.01.2028", "Kündigungsfrist 3 Monate zum Quartalsende\nBeginn 01.01.2028",
                     "Kündigungsfrist zum 31.12.2027 beträgt 6 Wochen", "Vertrag vom 01.02.2027 kann gekündigt werden",
                     "Gültig bis 03.03.2019", "Garantie ab 01.03.2027", "Hauptuntersuchung vom 03.02.2027", "TÜV 02/25"] {
            XCTAssertNil(DeadlineFinder.find(pages: [text], now: now), text)
        }
    }

    /// Nachprüfung Fehler 2: Zwischen Bezugswort und Datum steht ein anderes Ziel oder ein neuer Satz → keine Frist.
    func testOtherTargetThanDateGivesNothing() {
        let texts = [
            // Die beiden Sätze aus dem Bericht.
            "Kündigungsfrist 4 Wochen zum Monatsende. Nächste Rechnung: 01.04.2027",
            "Kündigungsfrist 3 Monate zum Quartalsende\nNächste Zahlung 01.07.2027",
            "Kündigungsfrist 3 Monate zum Jahresende, Rechnung 01.04.2027",
            "Kündigungsfrist 3 Monate zum Laufzeitende. Zahlung am 01.04.2027",
            "Kündigungsfrist 3 Monate zum Vertragsende\nStand 01.07.2027",
            "Kündigungsfrist 6 Wochen vor Vertragsende\n01.07.2027 Beitragsanpassung",
            "Kündigungsfrist 3 Monate zum Monatsende (Rechnung 01.04.2027)",
            "Kündigungsfrist 3 Monate vor Ende des Quartals, erste Rate 01.04.2027",
            "Kündigungsfrist 4 Wochen zum 15. eines Monats, Zahlung 01.04.2027",
            "Kündigungsfrist 3 Monate. Zum 01.04.2027 steigt der Beitrag",
            "Kündigungsfrist beachten, Lieferung 6 Wochen vor 01.07.2027",
            "Kündbar zum Monatsende. Nächste Rechnung 01.04.2027",
            "Kündigung bis Monatsende möglich, Zahlung bis 01.04.2027",
            "Notice period: 1 month to the end of a quarter. Next invoice: 01.04.2027",
            "Notice period 3 months before the end of the year. Next payment 1 July 2027",
            "Préavis de 3 mois avant la fin du trimestre. Prochaine facture : 01.07.2027",
            "Préavis de 2 mois avant l'échéance\nProchain paiement 01.07.2027",
            "Preaviso de 1 mes antes de fin de mes. Próxima factura: 01.04.2027",
            "Preavviso di 3 mesi prima della fine dell'anno. Prossima fattura 01.04.2027",
            "Aviso prévio de 30 dias antes do fim do mês. Próxima fatura 01.04.2027",
            "Opzegtermijn 1 maand voor het einde van de maand. Volgende factuur 01.04.2027",
            "Okres wypowiedzenia 3 miesiące przed końcem kwartału. Następna faktura 01.04.2027",
            // Dasselbe Muster bei den anderen Fristarten.
            "Gültig bis auf Widerruf. Stand 01.02.2027",
            "Gültig bis 03.03.2019\n01.04.2027",
            "Vertragsende offen, Rechnung 01.04.2027",
            "Laufzeit bis Jahresende. Rechnung 01.04.2027",
            "Garantie 2 Jahre. Nächste Wartung ab 01.03.2027",
            "Garantie bis Monatsende, Lieferung 01.03.2027",
            "Vertrag läuft ab 01.01.2027",
            "Zahlung bis 01.04.2027, cancellation anytime",
            "Pay by 01.04.2027. Cancellation: see terms",
            "Fattura 12, scadenza 01.04.2027",
            "TÜV Rheinland, Rechnung 02/27"
        ]
        for text in texts {
            let hit = DeadlineFinder.find(pages: [text], now: now)
            XCTAssertNil(hit, text + " → \(String(describing: hit?.date))")
        }
    }

    /// Klare Sätze derselben Bauart bleiben erkannt.
    func testDirectTargetStillCounts() {
        func check(_ text: String, _ date: Date, _ certainty: Certainty, line: UInt = #line) {
            let hit = DeadlineFinder.find(pages: [text], now: now)
            XCTAssertEqual(hit?.date, date, text, line: line)
            XCTAssertEqual(hit?.certainty, certainty, text, line: line)
        }
        check("Kündigungsfrist 3 Monate zum Vertragsende (31.12.2027)", day(2027, 9, 30), .sure)
        check("Kündigungsfrist: 3 Monate zum Ende der Laufzeit am 31.12.2027", day(2027, 9, 30), .sure)
        check("Kündigungsfrist 3 Monate zum\n31.12.2027", day(2027, 9, 30), .likely)
        check("Kündbar bis zum 30.06.2027", day(2027, 6, 30), .sure)
        check("Der Vertrag kann bis zum 30.06.2027 gekündigt werden", day(2027, 6, 30), .likely)
        check("Nächste HU ist fällig im 02/27", day(2027, 2, 28), .likely)
        check("Läuft ab am 03.03.2029", day(2029, 3, 3), .likely)
        check("Scadenza 03/03/2029", day(2029, 3, 3), .likely)
        check("Préavis de 3 mois avant l'échéance du 31.12.2027", day(2027, 9, 30), .sure)
        check("Preavviso di 3 mesi prima della scadenza del 31.12.2027", day(2027, 9, 30), .sure)
    }

    func testRangeRenewalAndWrappedSentence() {
        XCTAssertEqual(DeadlineFinder.find(pages: ["Gültigkeit 01.01.2027 – 01.01.2030"], now: now)?.date, day(2030, 1, 1))
        XCTAssertEqual(DeadlineFinder.find(pages: ["Kündbar bis 30.06.2027, sonst Verlängerung um ein Jahr"], now: now)?.date, day(2027, 6, 30))
        let end = DeadlineFinder.find(pages: ["Laufzeit bis 31.12.2027. Kündigungsfrist 3 Monate"], now: now)
        XCTAssertEqual(end?.kind, .contractEnd)
        XCTAssertEqual(end?.date, day(2027, 12, 31))
        let wrapped = DeadlineFinder.find(pages: ["wenn er nicht spätestens drei Monate\nvor Ablauf (31.12.2027) gekündigt wird"], now: now)
        XCTAssertEqual(wrapped?.date, day(2027, 9, 30))
        XCTAssertEqual(wrapped?.quote, "wenn er nicht spätestens drei Monate vor Ablauf (31.12.2027) gekündigt wird")
        XCTAssertEqual(wrapped?.certainty, .likely)
    }

    /// Datum vor dem Schlüsselwort ist nie „sicher“, ebenso 03/04 in englischen Papieren.
    func testNeverSureWhenOrderOrFormatIsUnclear() {
        XCTAssertEqual(DeadlineFinder.find(pages: ["31.12.2027 Vertragsende"], now: now)?.certainty, .likely)
        XCTAssertEqual(DeadlineFinder.find(pages: ["Expiry date 03/04/2028"], now: now)?.certainty, .likely)
        XCTAssertEqual(DeadlineFinder.find(pages: ["Expiry date 23/04/2028"], now: now)?.certainty, .sure)
    }

    func testDeadlineKeepsQuoteAndReminderDate() {
        let deadline = DeadlineFinder.find(pages: ["Gültig bis 03.03.2029"], now: now)!.deadline
        XCTAssertNotNil(deadline.quote)
        XCTAssertEqual(deadline.leadDays, 90)
        XCTAssertLessThan(deadline.reminderDate(calendar: cal), deadline.date)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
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
        XCTAssertEqual(Classifier.suggest(text: "Nordstern Versicherung AG\nPrivathaftpflichtversicherung\nVersicherungsschein").kind, .liability)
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
        XCTAssertEqual(Classifier.issuer(in: "→Nordstern Versicherung AG"), "Nordstern Versicherung AG")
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

        let data = try EmergencyBinder.build(title: "Notfallmappe Berger", date: .now, sections: sections,
                                         contacts: ["Hausarzt · 089 123"]) { store.pdfURL(for: $0) }
        let pdf = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(pdf.pageCount, plan.totalPages)
        XCTAssertEqual(pdf.outlineRoot?.numberOfChildren, 3)

        let noContacts = try EmergencyBinder.build(title: "X", date: .now, sections: sections, contacts: []) { store.pdfURL(for: $0) }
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
        // Vorlauf (90 Tage) schon vorbei: am nächsten Tag um 9 Uhr nachholen statt gar nicht erinnern.
        XCTAssertEqual(ReminderPlanner.plans(docs: [past], now: now, calendar: cal).map(\.date), [nineOClock(2026, 12, 15)])
    }

    /// Unklar gelesene Daten werden erinnert, aber die Mitteilung bittet ums Prüfen.
    func testUnsureDeadlineRemindsAsPleaseCheck() {
        let now = day(2026, 12, 14)
        var doc = Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: [""],
                      deadline: Deadline(kind: .expires, date: day(2027, 11, 14), quote: "14.11.2027", page: 1, line: 1,
                                         certainty: .likely))
        let unsure = ReminderPlanner.plans(docs: [doc], now: now, calendar: cal)
        XCTAssertEqual(unsure.count, 1)
        doc.deadline?.certainty = .checked
        let checked = ReminderPlanner.plans(docs: [doc], now: now, calendar: cal)
        XCTAssertEqual(checked.count, 1)
        XCTAssertNotEqual(unsure.first?.body, checked.first?.body)
        XCTAssertEqual(unsure.first?.date, checked.first?.date)
    }

    func testDraftFromText() {
        let draft = FilingDraft.make(pageTexts: ["REISEPASS\nDate of expiry 14.11.2027"], pdf: Data(), pageCount: 1,
                                     now: day(2026, 12, 14))
        XCTAssertEqual(draft.kind, .passport)
        XCTAssertEqual(draft.folder, .ids)
        XCTAssertEqual(draft.deadline?.date, day(2027, 11, 14))
    }
}

/// Attrappe der Mitteilungen: Erlaubnis erst nach der Frage, merkt sich Geplantes und Zugestelltes.
private final class FakeCenter: ReminderCenter, @unchecked Sendable {
    var allowed = false
    var answer = true
    var pending: [String: Date] = [:]
    func isAuthorized() async -> Bool { allowed }
    func requestPermission() async -> Bool { allowed = answer; return answer }
    func pendingIDs() async -> [String] { Array(pending.keys) }
    func remove(_ ids: [String]) { ids.forEach { pending[$0] = nil } }
    func schedule(_ plan: ReminderPlanner.Plan) async {
        pending[plan.id] = plan.date
        plans[plan.id] = plan
    }

    private var plans: [String: ReminderPlanner.Plan] = [:]
    /// Fremde Mitteilung (Kern): Sie darf nie verschwinden.
    static let foreign = DeliveredReminder(id: "core.trial", title: "Fremd", about: nil)
    var shown: [DeliveredReminder] = [FakeCenter.foreign]
    func delivered() async -> [DeliveredReminder] { shown }
    func removeDelivered(_ ids: [String]) { shown.removeAll { ids.contains($0.id) } }

    /// Alles Geplante ist fällig geworden und liegt jetzt in der Mitteilungszentrale.
    func deliverAll() {
        shown += pending.keys.compactMap { plans[$0] }.map { DeliveredReminder(id: $0.id, title: $0.title, about: $0.about) }
        pending = [:]
    }
}

@MainActor
final class ReminderFlowTests: XCTestCase {
    private var root: URL!
    private var defaults: UserDefaults!
    private var suite = ""

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        suite = "akte-test-" + UUID().uuidString
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
        defaults.removePersistentDomain(forName: suite)
    }

    private func storeWithDeadline(inDays days: Int) throws -> DocStore {
        let store = DocStore(root: root)
        let date = Calendar.current.date(byAdding: .day, value: days, to: Calendar.current.startOfDay(for: .now))!
        try store.add(Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: [""],
                          deadline: Deadline(kind: .expires, date: date, certainty: .sure)), pdf: PDFMaker.pdf(from: [scanImage(["Pass"])]))
        return store
    }

    /// Hausakte-P2: frische App, ein Papier mit Frist, „Ja“ → sofort eine geplante Mitteilung.
    func testPermissionPlansAtOnce() async throws {
        let store = try storeWithDeadline(inDays: 400)
        let center = FakeCenter()
        await ReminderPlanner.refresh(store: store, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty, "ohne Erlaubnis nichts")
        await ReminderPlanner.askAndPlan(store: store, center: center, defaults: defaults)
        XCTAssertEqual(center.pending.count, 1)
        store.delete(try XCTUnwrap(store.docs.first))
        await ReminderPlanner.refresh(store: store, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty, "gelöschtes Papier erinnert nicht mehr")
    }

    /// Nachprüfung Fehler 4: Schalter aus oder keine Erlaubnis → 0 aktive, kein Datum in der Anzeige.
    func testDisplayFollowsSwitchAndPermission() throws {
        XCTAssertEqual(ReminderStatus.resolve(isWanted: false, promise: .sure), .off)
        XCTAssertEqual(ReminderStatus.resolve(isWanted: true, promise: .ifAllowed), .notAsked)
        XCTAssertEqual(ReminderStatus.resolve(isWanted: true, promise: .none), .denied)
        XCTAssertEqual(ReminderStatus.resolve(isWanted: true, promise: .sure), .on)

        let store = try storeWithDeadline(inDays: 400)
        let doc = try XCTUnwrap(store.docs.first), deadline = try XCTUnwrap(doc.deadline)
        XCTAssertEqual(ReminderPlanner.activeCount(docs: store.docs, status: .on), 1)
        XCTAssertNotEqual(reminderText(deadline, docID: doc.id, status: .on), T("remind.off"))
        for status in [ReminderStatus.off, .notAsked, .denied] {
            XCTAssertEqual(ReminderPlanner.activeCount(docs: store.docs, status: status), 0)
            XCTAssertEqual(reminderText(deadline, docID: doc.id, status: status), T("remind.off"))
        }
    }

    /// Schalter unter „Ich“ aus: Geplantes verschwindet und es wird nicht um Erlaubnis gebeten.
    func testSwitchOffRemovesPlans() async throws {
        let store = try storeWithDeadline(inDays: 400)
        let center = FakeCenter()
        await ReminderPlanner.askAndPlan(store: store, center: center, defaults: defaults)
        XCTAssertEqual(center.pending.count, 1)
        defaults.set(false, forKey: Prefs.remindersKey)
        await ReminderPlanner.refresh(store: store, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty)
        center.allowed = false
        await ReminderPlanner.askAndPlan(store: store, center: center, defaults: defaults)
        XCTAssertFalse(center.allowed, "nicht gefragt")
    }

    /// Nachprüfung Fehler 7: Verzeichnis unlesbar → Geplantes bleibt; wieder lesbar → normal geplant.
    func testUnreadableIndexKeepsReminders() async throws {
        let store = try storeWithDeadline(inDays: 400)
        let center = FakeCenter()
        await ReminderPlanner.askAndPlan(store: store, center: center, defaults: defaults)
        let planned = center.pending
        XCTAssertEqual(planned.count, 1)
        let good = try Data(contentsOf: store.indexURL)
        try Data("{ kaputt".utf8).write(to: store.indexURL)
        let broken = DocStore(root: root)
        XCTAssertTrue(broken.isUnreadable)
        await ReminderPlanner.refresh(store: broken, center: center, defaults: defaults)
        XCTAssertEqual(center.pending, planned)
        XCTAssertFalse(ReminderPlanner.ledger(defaults).isEmpty)
        try good.write(to: store.indexURL)
        broken.load()
        await ReminderPlanner.refresh(store: broken, center: center, defaults: defaults)
        XCTAssertEqual(center.pending, planned)
    }

    func testRefusedPermissionPlansNothing() async throws {
        let store = try storeWithDeadline(inDays: 400)
        let center = FakeCenter()
        center.answer = false
        await ReminderPlanner.askAndPlan(store: store, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty)
    }

    /// Hausakte-P2: Frist in 60 Tagen bei 90 Tagen Vorlauf → am nächsten Tag um 9 Uhr, und das nur einmal.
    func testMissedLeadIsCaughtUpOnce() async throws {
        let now = day(2026, 12, 14).addingTimeInterval(15 * 3600)
        let deadline = Deadline(kind: .expires, date: day(2027, 2, 12), certainty: .sure)
        let doc = Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: [""], deadline: deadline)
        let plans = ReminderPlanner.plans(docs: [doc], now: now, calendar: cal)
        XCTAssertEqual(plans.map(\.date), [nineOClock(2026, 12, 15)])
        let ledger = [ReminderPlanner.key(doc.id, deadline): nineOClock(2026, 12, 15)]
        XCTAssertEqual(ReminderPlanner.plans(docs: [doc], now: now, calendar: cal, ledger: ledger).count, 1, "bleibt am selben Tag")
        XCTAssertTrue(ReminderPlanner.plans(docs: [doc], now: day(2026, 12, 20), calendar: cal, ledger: ledger).isEmpty, "nicht jeden Tag neu")
        // Frist heute und 9 Uhr vorbei: zu spät, ehrlich nichts.
        let today = Deadline(kind: .expires, date: day(2026, 12, 14), certainty: .sure)
        XCTAssertNil(ReminderPlanner.date(for: today, docID: doc.id, now: now, calendar: cal))
    }
}

@MainActor
final class LockTests: XCTestCase {
    /// Hausakte-P3: Papier (Blatt) offen, Sperre an, Face ID abgebrochen → das Sperrfenster liegt über allem.
    func testLockCoversOpenSheet() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let main = try XCTUnwrap(scene.windows.first { $0.rootViewController != nil })
        let sheet = UIViewController()
        sheet.view.backgroundColor = .red
        var top = try XCTUnwrap(main.rootViewController)
        while let next = top.presentedViewController { top = next }
        top.present(sheet, animated: false)

        let lock = LockGuard()
        var asked = 0
        lock.authenticate = { asked += 1; return false }
        lock.lock()
        lock.unlock()
        try await Task.sleep(for: .milliseconds(400))
        XCTAssertEqual(asked, 1)
        XCTAssertTrue(lock.isLocked, "abgebrochen bleibt gesperrt")
        let cover = try XCTUnwrap(lock.window)
        XCTAssertFalse(cover.isHidden)
        XCTAssertEqual(cover.bounds.size, main.bounds.size)
        for other in scene.windows where other !== cover && !other.isHidden {
            XCTAssertGreaterThan(cover.windowLevel.rawValue, other.windowLevel.rawValue)
        }

        lock.authenticate = { true }
        lock.unlock()
        try await Task.sleep(for: .milliseconds(900))
        XCTAssertFalse(lock.isLocked)
        XCTAssertNil(lock.window)
        sheet.dismiss(animated: false)
    }
}

@MainActor
final class SafetyTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    /// Hausakte-P4: kaputtes Verzeichnis wird nie überschrieben; Kopie bleibt; Neuaufbau aus den PDFs auf Wunsch.
    func testBrokenIndexIsNeverOverwritten() async throws {
        let first = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [scanImage(["REISEPASS", "Gültig bis 03.03.2039"])])
        let saved = try first.add(Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["REISEPASS"]), pdf: pdf)
        let broken = Data("{ kaputt".utf8)
        try broken.write(to: first.indexURL)

        let store = DocStore(root: root)
        XCTAssertTrue(store.isUnreadable)
        XCTAssertThrowsError(try store.add(Doc(title: "Neu", kind: .other, folder: .home, pageCount: 1, pageTexts: [""]), pdf: pdf))
        store.setHousehold("Berger")
        XCTAssertTrue(store.saveFailed)
        XCTAssertTrue(store.docs.isEmpty, "nicht Gespeichertes steht nicht im Verzeichnis")
        XCTAssertEqual(try Data(contentsOf: store.indexURL), broken)
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(store.backupURLs.first)), broken)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.pdfURL(for: saved).path))

        try store.rebuild()
        XCTAssertFalse(store.isUnreadable)
        XCTAssertEqual(store.docs.map(\.id), [saved.id])
        await store.recognizePending()
        XCTAssertEqual(store.docs.first?.kind, .passport)
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(store.backupURLs.first)), broken, "alte Fassung bleibt als Kopie")
        XCTAssertEqual(DocStore(root: root).docs.count, 1)
    }

    /// Wer ändert oder löscht, erfährt vom Speicher selbst, ob es gelang; nur dann schließt ein Blatt mit seiner Eingabe.
    func testFailedChangeIsReportedToTheCaller() throws {
        let store = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [scanImage(["x"])])
        let doc = try store.add(Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["x"]), pdf: pdf)
        XCTAssertTrue(store.setContacts(["Hausarzt"]))
        let fm = FileManager.default
        try fm.setAttributes([.posixPermissions: 0o555], ofItemAtPath: root.path)
        defer { try? fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: root.path) }
        var changed = doc
        changed.title = "Reisepass"
        XCTAssertFalse(store.update(changed))
        XCTAssertTrue(store.saveFailed)
        XCTAssertFalse(store.setContacts(["Hausarzt", "Nachbarin"]))
        XCTAssertFalse(store.delete(doc))
        XCTAssertEqual(store.docs.map(\.title), ["Pass"], "gezeigt wird, was gesichert ist")
        XCTAssertEqual(store.index.contacts, ["Hausarzt"])
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(for: doc).path))

        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: root.path)
        XCTAssertTrue(store.update(changed))
        XCTAssertTrue(store.update(changed), "nichts zu ändern ist kein Fehler")
        XCTAssertEqual(DocStore(root: root).docs.map(\.title), ["Reisepass"])
        XCTAssertTrue(store.delete(changed))
    }

    /// Bleiben eingelesene Seiten liegen, heißt es nicht „gelöscht“.
    func testEraseSaysWhenScannedPagesRemain() async throws {
        let suite = "akte-erase-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let fm = FileManager.default
        let parent = fm.temporaryDirectory.appendingPathComponent("akte-inbox-" + UUID().uuidString)
        let inbox = parent.appendingPathComponent("inbox")
        try fm.createDirectory(at: inbox, withIntermediateDirectories: true)
        defer {
            try? fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: parent.path)
            try? fm.removeItem(at: parent)
        }
        try fm.setAttributes([.posixPermissions: 0o555], ofItemAtPath: parent.path)
        let store = DocStore(root: root, inbox: inbox)
        let failed = await Cleanup.eraseEverything(store: store, defaults: defaults, inbox: inbox, center: FakeCenter())
        XCTAssertFalse(failed)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: parent.path)
        let gone = await Cleanup.eraseEverything(store: store, defaults: defaults, inbox: inbox, center: FakeCenter())
        XCTAssertTrue(gone)
    }

    /// Nachprüfung Fehler 6: Auch beim zweiten Schaden bleibt eine Kopie, beide Fassungen sind erhalten.
    func testSecondDamageKeepsBothCopies() throws {
        let first = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [scanImage(["x"])])
        try first.add(Doc(title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["x"]), pdf: pdf)
        let one = Data("{ kaputt 1".utf8), two = Data("{ kaputt 2".utf8)
        try one.write(to: first.indexURL)
        try DocStore(root: root).rebuild()
        try two.write(to: first.indexURL)
        let store = DocStore(root: root)
        XCTAssertTrue(store.isUnreadable)
        store.load()
        XCTAssertEqual(store.backupURLs.count, 2, "dieselbe Fassung wird nicht doppelt gesichert")
        try store.rebuild()
        XCTAssertEqual(try store.backupURLs.map { try Data(contentsOf: $0) }, [one, two])
        XCTAssertEqual(DocStore(root: root).docs.count, 1)
    }

    /// Nachprüfung Fehler 3: „Alle Daten löschen“ lässt keine Kopie zurück, auch nicht die geteilte Notfallmappe.
    func testEraseLeavesNoCopies() async throws {
        let suite = "akte-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(true, forKey: Prefs.lockKey)
        let store = DocStore(root: root)
        store.addPerson("Jana")
        store.setContacts(["Hausarzt"])
        let pdf = PDFMaker.pdf(from: [scanImage(["Papier"])])
        try store.add(Doc(title: "Ausweis", kind: .idCard, folder: .ids, pageCount: 1, pageTexts: [""]), pdf: pdf)
        let binder = try EmergencyBinder.write(title: "Notfallmappe A/B", sections: EmergencyBinder.sections(for: [.ids], in: store.docs),
                                               contacts: []) { store.pdfURL(for: $0) }
        let zip = try ArchiveExport.build(docs: store.docs, people: store.people) { store.pdfURL(for: $0) }
        let old = FileManager.default.temporaryDirectory.appendingPathComponent("Notfallmappe alt.pdf")
        try pdf.write(to: old)
        let inbox = root.deletingLastPathComponent().appendingPathComponent("inbox-" + UUID().uuidString)
        ScanInbox.save(.pdf(pdf), in: inbox)
        for url in [binder, zip, old] { XCTAssertTrue(FileManager.default.fileExists(atPath: url.path)) }

        let gone = await Cleanup.eraseEverything(store: store, defaults: defaults, inbox: inbox, center: FakeCenter())
        XCTAssertTrue(gone)
        XCTAssertTrue(store.docs.isEmpty)
        XCTAssertTrue(store.people.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.path))
        XCTAssertTrue(ScanInbox.pending(in: inbox).isEmpty)
        XCTAssertNil(defaults.object(forKey: Prefs.lockKey))
        let tmp = FileManager.default.temporaryDirectory
        for url in [binder, zip, old] { XCTAssertFalse(FileManager.default.fileExists(atPath: url.path), url.lastPathComponent) }
        let left = try FileManager.default.contentsOfDirectory(atPath: tmp.path).filter { $0.hasSuffix(".pdf") || $0.hasSuffix(".zip") }
        XCTAssertEqual(left, [])
    }

    /// Eine Datei, die noch in iCloud liegt, ist nicht die falsche Art von Datei.
    func testFileThatDoesNotArriveIsNotCalledUnsupported() {
        let missing = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        XCTAssertThrowsError(try PageSource.read(missing)) { XCTAssertEqual($0 as? PageSource.ReadError, .notLoaded) }
        XCTAssertThrowsError(try PageSource.read(Data("kein Bild".utf8))) { XCTAssertEqual($0 as? PageSource.ReadError, .unreadable) }
    }

    /// Fehlt eine PDF, gibt es keine unvollständige Notfallmappe.
    func testEmergencyBinderFailsLoudly() throws {
        let store = DocStore(root: root)
        let doc = try store.add(Doc(title: "Ausweis", kind: .idCard, folder: .ids, pageCount: 1, pageTexts: [""]),
                                pdf: PDFMaker.pdf(from: [scanImage(["x"])]))
        try FileManager.default.removeItem(at: store.pdfURL(for: doc))
        XCTAssertThrowsError(try EmergencyBinder.write(title: "X", sections: EmergencyBinder.sections(for: [.ids], in: store.docs),
                                                       contacts: []) { store.pdfURL(for: $0) })
    }

    /// Die Antwort der Begrüßung bestimmt die Mappe nur, wenn der Text nichts verrät.
    func testWelcomeAnswerIsOnlyAFallback() {
        let unknown = FilingDraft.make(pageTexts: ["Sommerfest"], pdf: Data(), pageCount: 1, hint: .warranty)
        XCTAssertEqual(unknown.folder, .warranty)
        XCTAssertEqual(unknown.folderCertainty, .likely)
        XCTAssertEqual(FilingDraft.make(pageTexts: ["REISEPASS"], pdf: Data(), pageCount: 1, hint: .warranty).folder, .ids)
    }

    /// Schlägt das Schreiben fehl, steht das Papier nicht im Verzeichnis und es bleibt keine PDF übrig.
    func testFailedSaveLeavesNothingBehind() throws {
        let store = DocStore(root: root)
        try FileManager.default.createDirectory(at: store.indexURL, withIntermediateDirectories: true) // index.json ist ein Ordner
        XCTAssertThrowsError(try store.add(Doc(title: "Neu", kind: .other, folder: .home, pageCount: 1, pageTexts: [""]), pdf: Data("x".utf8)))
        XCTAssertTrue(store.docs.isEmpty)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: root.path).filter { $0.hasSuffix(".pdf") }.isEmpty)
    }

    /// Hausakte-P5: vor dem Ende der Erkennung abgelegt, App beendet → beim nächsten Start Text, Art und Mappe.
    func testPendingTextIsReadLater() async throws {
        let first = DocStore(root: root)
        let pdf = PDFMaker.pdf(from: [scanImage(["REISEPASS", "Berger Tobias"])])
        try first.add(Doc(title: "Sonstiges", kind: .other, folder: .home, pageCount: 1, pageTexts: [],
                          openFields: Doc.OpenField.allCases), pdf: pdf)
        let store = DocStore(root: root)
        XCTAssertEqual(store.docs.first?.needsText, true)
        await store.recognizePending()
        let doc = try XCTUnwrap(store.docs.first)
        XCTAssertTrue(doc.fullText.uppercased().contains("REISEPASS"), doc.fullText)
        XCTAssertEqual(doc.kind, .passport)
        XCTAssertEqual(doc.folder, .ids)
        XCTAssertFalse(doc.needsText)
    }

    /// Selbst gesetzte Felder überschreibt die Erkennung nicht.
    func testLateTextKeepsOwnChoices() throws {
        let store = DocStore(root: root)
        let saved = try store.add(Doc(title: "Mein Titel", kind: .other, folder: .work, pageCount: 1, pageTexts: [],
                                      openFields: [.kind]), pdf: PDFMaker.pdf(from: [scanImage(["x"])]))
        store.applyText(["REISEPASS\nGültig bis 03.03.2039"], to: saved.id)
        let doc = try XCTUnwrap(store.docs.first)
        XCTAssertEqual(doc.title, "Mein Titel")
        XCTAssertEqual(doc.folder, .work)
        XCTAssertEqual(doc.kind, .passport)
        XCTAssertNil(doc.deadline, "der Nutzer hatte die Frist selbst entfernt")
    }

    /// Hausakte-P6: ein PDF aus „Dateien“ wird ein Papier mit Text; das Original bleibt unverändert.
    func testImportedPDFBecomesDocument() async throws {
        let data = linePDF(["REISEPASS / PASSPORT", "Berger, Tobias", "Date of expiry 03.03.2039"])
        let file = root.appendingPathComponent("import.pdf")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try data.write(to: file)
        let source = try PageSource.read(file)
        try FileManager.default.removeItem(at: root)
        XCTAssertEqual(source.pageCount, 1)
        XCTAssertEqual(source.previews().count, 1)
        XCTAssertEqual(source.pdfData(), data)
        let texts = await source.texts()
        let draft = FilingDraft.make(pageTexts: texts, pdf: source.pdfData(), pageCount: source.pageCount, now: day(2026, 12, 14))
        XCTAssertEqual(draft.kind, .passport)
        XCTAssertEqual(draft.deadline?.date, day(2039, 3, 3))
        let store = DocStore(root: root)
        let saved = try store.add(Doc(title: draft.title, kind: draft.kind, folder: draft.folder, pageCount: 1,
                                      pageTexts: draft.pageTexts, deadline: draft.deadline), pdf: draft.pdf)
        XCTAssertEqual(store.search("reisepass").map(\.id), [saved.id])
        XCTAssertThrowsError(try PageSource.read(Data("kein Bild".utf8)))
    }

    func testInboxKeepsPDFAndImages() throws {
        let data = linePDF(["Wohnraummietvertrag"])
        let id = UUID()
        XCTAssertTrue(ScanInbox.save(.pdf(data), id: id, in: root))
        guard case .pdf(let back)? = ScanInbox.pending(in: root).first?.source else { return XCTFail("PDF fehlt") }
        XCTAssertEqual(back, data)
        ScanInbox.clear(id, in: root)
        XCTAssertTrue(ScanInbox.save(.images([scanImage(["a"]), scanImage(["b"])]), in: root))
        XCTAssertEqual(ScanInbox.pending(in: root).map(\.source.pageCount), [2])
        ScanInbox.clear(in: root)
        XCTAssertTrue(ScanInbox.pending(in: root).isEmpty)
    }

    func testDamagedPDFIsReported() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertFalse(DocStore.opens(url), "fehlende Datei")
        try Data("kaputt".utf8).write(to: url)
        XCTAssertFalse(DocStore.opens(url), "beschädigte Datei")
        let page = CGRect(x: 0, y: 0, width: 200, height: 280)
        try UIGraphicsPDFRenderer(bounds: page).pdfData { $0.beginPage() }.write(to: url)
        XCTAssertTrue(DocStore.opens(url))
    }

    /// Hausakte-P8: Die ZIP enthält jede PDF im Ordner ihrer Mappe und das Verzeichnis.
    func testExportContainsEveryPDF() throws {
        let store = DocStore(root: root)
        store.addPerson("Jana")
        let jana = store.people.first?.id
        let pdf = PDFMaker.pdf(from: [scanImage(["Papier"])])
        try store.add(Doc(title: "Reisepass", kind: .passport, folder: .ids, personID: jana, pageCount: 1, pageTexts: [""]), pdf: pdf)
        try store.add(Doc(title: "Reisepass", kind: .passport, folder: .ids, personID: jana, pageCount: 1, pageTexts: [""]), pdf: pdf)
        try store.add(Doc(title: "Bon 1/2: \"TV\"", kind: .receipt, folder: .warranty, pageCount: 1, pageTexts: [""]), pdf: pdf)
        let entries = ArchiveExport.entries(for: store.docs) { id in store.person(id)?.name }
        XCTAssertEqual(entries.count, 3)
        XCTAssertEqual(Set(entries.map(\.path)).count, 3, "gleiche Titel überschreiben sich nicht")
        XCTAssertTrue(entries[0].path.hasSuffix("/Reisepass Jana.pdf"), entries[0].path)
        XCTAssertTrue(entries[1].path.hasSuffix("/Reisepass Jana (2).pdf"), entries[1].path)
        XCTAssertEqual(entries[2].path.filter { $0 == "/" }.count, 1, "Schrägstrich im Titel macht keinen Ordner")

        let zip = try ArchiveExport.build(docs: store.docs, people: store.people) { store.pdfURL(for: $0) }
        let bytes = try Data(contentsOf: zip)
        XCTAssertEqual(Array(bytes.prefix(2)), Array("PK".utf8))
        // Einträge im ZIP-Verzeichnis zählen (Kennung PK 01 02) und Namen suchen.
        XCTAssertEqual(count(Data("Reisepass Jana.pdf".utf8), in: centralDirectory(bytes)), 1)
        XCTAssertEqual(count(Data("Reisepass Jana (2).pdf".utf8), in: centralDirectory(bytes)), 1)
        XCTAssertEqual(count(Data(".pdf".utf8), in: centralDirectory(bytes)), 3)
        XCTAssertEqual(count(Data(".csv".utf8), in: centralDirectory(bytes)), 1)
        // Entpackte Größe je Eintrag: Jede PDF ist vollständig enthalten (gepackt ist sie kleiner).
        XCTAssertEqual(unpackedSizes(centralDirectory(bytes)).filter { $0 == pdf.count }.count, 3)
        ArchiveExport.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: zip.path))
        XCTAssertThrowsError(try ArchiveExport.build(docs: [], people: []) { store.pdfURL(for: $0) })
        // Fehlt eine PDF, scheitert der Export laut statt unvollständig zu sein.
        let lost = try XCTUnwrap(store.docs.first)
        try FileManager.default.removeItem(at: store.pdfURL(for: lost))
        XCTAssertThrowsError(try ArchiveExport.build(docs: store.docs, people: store.people) { store.pdfURL(for: $0) })
    }

    private func centralDirectory(_ data: Data) -> Data {
        guard let start = data.range(of: Data([0x50, 0x4B, 0x01, 0x02])) else { return Data() }
        return Data(data[start.lowerBound...])
    }

    /// Entpackte Größen aller Einträge (Feld bei Byte 24, 4 Byte, je Kennung PK 01 02).
    private func unpackedSizes(_ directory: Data) -> [Int] {
        let raw = [UInt8](directory)
        return raw.indices.compactMap { i in
            guard i + 28 <= raw.count, raw[i] == 0x50, raw[i + 1] == 0x4B, raw[i + 2] == 0x01, raw[i + 3] == 0x02 else { return nil }
            return (0..<4).reduce(0) { $0 | Int(raw[i + 24 + $1]) << (8 * $1) }
        }
    }

    private func count(_ needle: Data, in data: Data) -> Int {
        var n = 0
        var from = data.startIndex
        while let r = data.range(of: needle, in: from..<data.endIndex) { n += 1; from = r.upperBound }
        return n
    }
}

/// Texte: Sprache, Datenschutz und Preise (Nachprüfung Fehler 1, 3, 5, 8).
@MainActor
final class WordingTests: XCTestCase {
    private var before: String?

    override func setUp() async throws { before = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws {
        if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
    }

    private func table(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
        let file = URL(fileURLWithPath: path).appendingPathComponent("Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: file) as? [String: String])
    }

    /// Kein Text der App nennt einen KI-Dienst, in keiner Sprache.
    func testNoAIClaimInAnyLanguage() throws {
        let words = try NSRegularExpression(pattern: "(?i)openai|chatgpt|anthropic|\\b(?:KI|AI|IA|SI)\\b[- ]?(?:Dienst|service|servicio|servizio|serviço|usług)|künstliche|artificial|artificielle|sztuczn")
        for code in AppLang.codes {
            let table = try table(code)
            XCTAssertGreaterThan(table.count, 250, code)
            for (key, text) in table {
                XCTAssertNil(words.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)), code + " " + key + ": " + text)
            }
        }
    }

    /// Bezahlseite, „Ich“ und Begrüßung folgen der Wahl in der App, nicht dem iPhone.
    func testScreensFollowChosenLanguage() throws {
        let german = try table("de")
        for code in AppLang.codes where code != "de" {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for key in ["access.restore", "access.fine.yearly", "access.yearly", "me.delete.body", "me.manage", "me.stamp.body", "q.first.title"] {
                XCTAssertNotEqual(T(key), german[key], code + " " + key)
                XCTAssertNotEqual(T(key), key, code)
            }
        }
    }

    /// Die Rückfrage zum Löschen nennt die Papiere.
    func testDeleteQuestionNamesDocuments() throws {
        let words = ["de": "Papiere", "en": "documents", "fr": "documents", "es": "documentos", "it": "documenti", "pt": "documentos",
                     "nl": "documenten", "pl": "dokumenty"]
        for code in AppLang.codes {
            let text = try XCTUnwrap(table(code)["me.delete.body"])
            XCTAssertTrue(text.contains(try XCTUnwrap(words[code])), code)
            XCTAssertTrue(text.contains("PDF") || text.contains("pdf"), code)
        }
    }

    /// Ohne Antwort von Apple steht nirgends ein Preis.
    func testNoPriceWithoutApple() {
        XCTAssertNil(PriceLine.text(yearly: nil, lifetime: nil))
        XCTAssertTrue(PriceLine.text(yearly: "8,49 €", lifetime: nil)?.contains("8,49") == true)
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            XCTAssertNil(T("access.full").rangeOfCharacter(from: .decimalDigits), code)
        }
    }

    /// Das Beispiel der Begrüßung ist in jeder Sprache ein echtes Ergebnis der Erkennung.
    func testWelcomeSampleIsRealInAllLanguages() throws {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let sample = try XCTUnwrap(WelcomeSample.make(now: day(2026, 12, 22)), code)
            XCTAssertEqual(sample.hit.date, day(2027, 11, 30), code)
            XCTAssertEqual(WelcomeSample.make(now: day(2027, 10, 31))?.hit.date, day(2027, 11, 30), code)
            XCTAssertEqual(WelcomeSample.make(now: day(2027, 11, 1))?.hit.date, day(2028, 11, 30), code + ": nie schon vorbei")
            XCTAssertEqual(sample.hit.kind, .cancelBy, code)
            XCTAssertEqual(sample.hit.certainty, .sure, code)
        }
    }
}

/// Fundstelle im echten Papier: gefunden aus Textebene und Scan, sauber geschnitten, nie eine falsche Stelle.
@MainActor
final class ProofTests: XCTestCase {
    private func write(_ data: Data) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        try data.write(to: url)
        return url
    }

    func testLineFromTextLayer() async throws {
        let url = try write(linePDF(["Zulassungsbescheinigung Teil I", "VW Golf", "Nächste HU 02/27"]))
        let hit = await QuoteLocator.find(.file(url), quote: "Nächste HU 02/27", page: 1)
        let found = try XCTUnwrap(hit)
        XCTAssertEqual(found.rows, 1)
        XCTAssertTrue((150...185).contains(found.sheet.line.midY), "\(found.sheet.line)")
        XCTAssertLessThan(found.sheet.cutTop, found.sheet.line.minY)
        XCTAssertGreaterThan(found.sheet.cutBottom, found.sheet.line.maxY - 1)
        XCTAssertGreaterThan(found.line.size.width, found.line.size.height * 3, "eine Zeile, kein Kasten")
    }

    func testLineFromScan() async throws {
        let url = try write(PDFMaker.pdf(from: [scanImage(["Fahrzeugschein", "Gültig bis 03.03.2029", "Berger"])]))
        let found = await QuoteLocator.find(.file(url), quote: "Gültig bis 03.03.2029", page: 1)
        XCTAssertNotNil(found)
        let wrong = await QuoteLocator.find(.file(url), quote: "Kündigungsfrist 3 Monate", page: 1)
        XCTAssertNil(wrong, "lieber kein Ausschnitt als ein falscher")
    }

    /// Beschriftung und Wert einer Tabelle sind eine Zeile, zwei Spalten eines Briefkopfs nicht.
    func testTableRowsAreOneLine() {
        let label = TextLine(text: "Kündigungsfrist", box: CGRect(x: 0.1, y: 0.5, width: 0.2, height: 0.02))
        let value = TextLine(text: "3 Monate zum 31.03.2028", box: CGRect(x: 0.35, y: 0.501, width: 0.3, height: 0.02), confidence: 0.4)
        let merged = TextLine.mergeRows([label, value])
        XCTAssertEqual(merged.map(\.text), ["Kündigungsfrist 3 Monate zum 31.03.2028"])
        XCTAssertEqual(merged.first?.confidence, 0.4, "die unsichere Hälfte zählt")
        let far = TextLine(text: "Postfach 12", box: CGRect(x: 0.6, y: 0.5, width: 0.2, height: 0.02))
        XCTAssertEqual(TextLine.mergeRows([label, far]).count, 2)
        let below = TextLine(text: "Beitrag", box: CGRect(x: 0.35, y: 0.53, width: 0.1, height: 0.02))
        XCTAssertEqual(TextLine.mergeRows([label, below]).count, 2)
    }

    func testCutsRunBetweenLines() {
        // Leer außer zwei Textzeilen (100–110 und 130–140) und der Fundstelle (115–125).
        let blank = (0..<842).map { !((100...110).contains($0) || (115...125).contains($0) || (130...140).contains($0)) }
        let sheet = SheetGeometry(height: 842, line: CGRect(x: 60, y: 115, width: 300, height: 10), blank: blank)
        XCTAssertTrue(blank[Int(sheet.cutTop)])
        XCTAssertTrue(blank[Int(sheet.cutBottom)])
        XCTAssertEqual(sheet.snapped(105), 111)
        XCTAssertEqual(sheet.snapped(-5), 0)
        XCTAssertEqual(sheet.snapped(900), 842)

        let line = CGSize(width: 1000, height: 40)
        for frame in [FoundLayout.Frame.tight, .top(292), .page(lens: 353)] {
            let l = FoundLayout.make(sheet, line: line, rows: 1, frame: frame, width: 353)
            XCTAssertLessThanOrEqual(l.from, l.cutTop)
            XCTAssertGreaterThanOrEqual(l.to, l.cutBottom)
            XCTAssertLessThan(l.line.width, l.lens.width)
            XCTAssertLessThan(l.line.height, l.lens.height)
            XCTAssertGreaterThanOrEqual(l.lens.height, 48)
        }
        let top = FoundLayout.make(sheet, line: line, rows: 1, frame: .top(292), width: 353)
        XCTAssertEqual(top.from, 0, "vom Briefkopf an")
        XCTAssertLessThan(top.height, 320)
        let whole = FoundLayout.make(sheet, line: line, rows: 1, frame: .page(lens: 353), width: 246)
        XCTAssertEqual(whole.to, 842, "ganze Seite")
    }
}

/// Dritter Durchgang (24.12.2026): Kalendertage, abgelaufene Fristen, „Hat keine Frist“, Wege aus Mitteilungen, Schrift.
@MainActor
final class ThirdPassTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func calendar(_ zone: String) throws -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return c
    }

    @discardableResult
    private func add(_ store: DocStore, _ title: String, _ kind: DocKind = .lease, deadline: Deadline? = nil,
                     openFields: [Doc.OpenField]? = nil) throws -> Doc {
        try store.add(Doc(title: title, kind: kind, folder: .home, pageCount: 1, pageTexts: ["x"], deadline: deadline,
                          openFields: openFields), pdf: PDFMaker.pdf(from: [scanImage(["x"])]))
    }

    func testDeadlineIsACalendarDayInEveryZone() throws {
        for zone in ["Europe/Berlin", "America/Los_Angeles", "Pacific/Kiritimati"] {
            let c = try calendar(zone)
            let date = try XCTUnwrap(DayCode.date("2027-09-30", calendar: c))
            XCTAssertEqual(c.component(.day, from: date), 30, zone)
            XCTAssertEqual(DayCode.string(date, calendar: c), "2027-09-30", zone)
        }
        XCTAssertNil(DayCode.date("2027-09"))
        let deadline = Deadline(kind: .cancelBy, date: day(2027, 9, 30), quote: "bis 30.09.2027", page: 1, line: 2, certainty: .checked)
        let data = try JSONEncoder().encode(deadline)
        XCTAssertTrue(String(decoding: data, as: UTF8.self).contains("2027-09-30"))
        XCTAssertEqual(try JSONDecoder().decode(Deadline.self, from: data), deadline)
    }

    /// Verzeichnisse früherer Fassungen speicherten einen Zeitpunkt.
    func testOldDeadlineFormatStaysReadable() throws {
        let seconds = day(2029, 3, 3).timeIntervalSinceReferenceDate
        let json = "{\"kind\":\"expires\",\"date\":\(seconds),\"certainty\":\"sure\",\"leadDays\":90,\"remind\":true}"
        let old = try JSONDecoder().decode(Deadline.self, from: Data(json.utf8))
        XCTAssertEqual(old.date, day(2029, 3, 3))
        XCTAssertEqual(old.leadDays, 90)
        XCTAssertFalse(old.isDone)
    }

    func testOverdueStaysVisibleUntilDone() throws {
        let store = DocStore(root: root)
        let now = day(2026, 12, 24)
        try add(store, "gestern", deadline: Deadline(kind: .contractEnd, date: day(2026, 12, 23), certainty: .sure))
        try add(store, "heute", deadline: Deadline(kind: .contractEnd, date: now, certainty: .sure))
        XCTAssertEqual(store.overdue(from: now).map(\.title), ["gestern"])
        XCTAssertEqual(store.upcoming(from: now).map(\.title), ["heute"])
        store.setDone(try XCTUnwrap(store.overdue(from: now).first), true, now: now)
        XCTAssertTrue(store.overdue(from: now).isEmpty)
    }

    func testNoDeadlineStopsAsking() throws {
        let store = DocStore(root: root)
        var doc = try add(store, "Mietvertrag")
        XCTAssertEqual(store.missingDeadlines.count, 1)
        doc.setDeadline(nil)
        store.update(doc)
        XCTAssertTrue(store.missingDeadlines.isEmpty)
        store.applyText(["Gültig bis 03.03.2039"], to: doc.id)
        XCTAssertNil(store.docs.first?.deadline, "die Wahl des Nutzers gilt auch nach neuem Lesen")
        XCTAssertTrue(DocStore(root: root).missingDeadlines.isEmpty, "bleibt gespeichert")
        doc = try XCTUnwrap(store.docs.first)
        doc.setDeadline(Deadline(kind: .contractEnd, date: day(2030, 1, 1), certainty: .manual))
        XCTAssertNil(doc.noDeadline)
    }

    /// Wer Titel oder Mappe ändert, während der Text noch gelesen wird, behält seine Wahl.
    func testOwnChangeWhileReadingWins() throws {
        let store = DocStore(root: root)
        var doc = try add(store, "Papier", .other, openFields: Doc.OpenField.allCases)
        doc.title = "Pass von Oma"
        store.update(doc)
        XCTAssertEqual(store.docs.first?.openFields?.contains(.title), false)
        XCTAssertEqual(store.docs.first?.openFields?.contains(.kind), true)
        store.applyText(["REISEPASS\nGültig bis 03.03.2039"], to: doc.id)
        XCTAssertEqual(store.docs.first?.title, "Pass von Oma")
        XCTAssertEqual(store.docs.first?.kind, .passport)
    }

    func testEditedDeadline() {
        let found = Deadline(kind: .cancelBy, date: day(2027, 9, 30), quote: "bis 30.09.", page: 1, line: 1, certainty: .likely)
        let same = Deadline.edited(from: found, kind: .cancelBy, date: day(2027, 9, 30), leadDays: 14, remind: false)
        XCTAssertEqual(same.certainty, .checked)
        XCTAssertEqual(same.quote, "bis 30.09.")
        XCTAssertEqual(same.leadDays, 14)
        XCTAssertFalse(same.remind)
        let other = Deadline.edited(from: found, kind: .cancelBy, date: day(2027, 10, 31), leadDays: 28, remind: true)
        XCTAssertEqual(other.certainty, .manual)
        XCTAssertNil(other.quote, "das neue Datum steht nicht im Papier")
        XCTAssertEqual(Deadline.leadChoices(including: 30), [7, 14, 28, 30, 60, 90])
        XCTAssertEqual(Deadline.leadChoices(including: 28), [7, 14, 28, 60, 90])
    }

    /// Viele Kontakte füllen mehrere Seiten; das Inhaltsverzeichnis zählt sie mit.
    func testManyContactsGetMorePages() throws {
        let store = DocStore(root: root)
        try add(store, "Mietvertrag")
        let contacts = (1...90).map { "Kontakt \($0) · 089 123 \($0)" }
        let pages = EmergencyBinder.contactPages(contacts)
        XCTAssertGreaterThan(pages.count, 1)
        XCTAssertEqual(pages.flatMap { $0 }, contacts, "kein Kontakt fehlt")
        let sections = EmergencyBinder.sections(for: [.home], in: store.docs)
        let plan = EmergencyBinder.plan(sections: sections, hasContacts: true, contactPages: pages.count) { $0.pageCount }
        let data = try EmergencyBinder.build(title: "Notfallmappe", date: .now, sections: sections, contacts: contacts) { store.pdfURL(for: $0) }
        XCTAssertEqual(PDFDocument(data: data)?.pageCount, plan.totalPages)
    }

    func testReminderOpensItsPaper() throws {
        let store = DocStore(root: root), nav = AppNav()
        let doc = try add(store, "Pass", .passport)
        XCTAssertEqual(NotificationOpener.docID(ReminderPlanner.prefix + doc.id.uuidString), doc.id)
        XCTAssertNil(NotificationOpener.docID("core.trial"))
        nav.openPaper(doc.id, in: store)
        XCTAssertEqual(nav.openDoc?.id, doc.id)
        XCTAssertEqual(nav.tab, .deadlines)
        nav.openPaper(UUID(), in: store)
        XCTAssertNil(nav.openDoc, "gelöschtes Papier öffnet nichts")
    }

    func testDayChangeMovesToday() {
        let nav = AppNav()
        nav.refreshDay(now: nineOClock(2027, 1, 5))
        XCTAssertEqual(nav.today, Calendar.current.startOfDay(for: day(2027, 1, 5)))
        XCTAssertEqual(daysUntil(day(2027, 1, 6), from: nav.today), 1)
        nav.refreshDay(now: nineOClock(2027, 1, 6))
        XCTAssertEqual(daysUntil(day(2027, 1, 6), from: nav.today), 0)
    }

    func testLockFollowsAppearance() {
        XCTAssertEqual(LockGuard.style(0), .unspecified)
        XCTAssertEqual(LockGuard.style(1), .light)
        XCTAssertEqual(LockGuard.style(2), .dark)
    }

    /// Fehlt eine Schriftdatei im Paket, zeigt iOS still die Systemschrift.
    func testOwnFontIsInTheApp() {
        for weight in [Font.Weight.light, .regular, .medium, .semibold] {
            XCTAssertNotNil(UIFont(name: Typo.face(weight), size: 17), Typo.face(weight))
        }
    }

    func testLongWordsFitOnOneLine() {
        let word = "Krankenversicherungsbescheinigung"
        let size = Typo.fittingSize(word, 60, .semibold, width: 320)
        XCTAssertLessThan(size, 60)
        let width = (word as NSString).size(withAttributes: [.font: Typo.uiFont(size, .semibold)]).width
        XCTAssertLessThanOrEqual(width, 321)
        XCTAssertEqual(Typo.fittingSize("Kurz", 20, .semibold, width: 320), 20)
    }

    /// „Kein Kauf“ steht nur da, wenn Apple das gesagt hat.
    func testRestoreNotices() {
        XCTAssertNil(RestoreNotice.make(.cancelled))
        XCTAssertEqual(RestoreNotice.make(.restored)?.title, T("me.vollActive"))
        XCTAssertEqual(RestoreNotice.make(.notFound)?.title, T("access.none.title"))
        XCTAssertEqual(RestoreNotice.make(.unreachable)?.title, T("access.unreachable.title"))
        XCTAssertNotEqual(RestoreNotice.make(.unreachable), RestoreNotice.make(.notFound))
    }
}

/// Vierter Durchgang: Vollständigkeit nach Inhalt, unsicher gelesene Namen, Erinnerungen nur mit Erlaubnis, Lücken scannen.
@MainActor
final class FolderTruthTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    private let policy = "Nordstern Versicherung AG\nHausratversicherung · Versicherungsschein Nr. HR-4471-208\nVersicherungsnehmer Tobias Berger"

    private func add(_ store: DocStore, _ title: String, _ kind: DocKind, _ folder: Folder, _ text: String = "x") throws {
        try store.add(Doc(title: title, kind: kind, folder: folder, pageCount: 1, pageTexts: [text]),
                      pdf: linePDF([title]))
    }

    /// Kritik des Prüfers: „Hausrat fehlt“, obwohl darunter eine Hausratversicherung liegt.
    func testContentsPolicyIsNotMissing() throws {
        XCTAssertEqual(Classifier.suggest(text: policy).kind, .contents, "die genaue Art schlägt den allgemeinen Versicherungsschein")
        let store = DocStore(root: root)
        XCTAssertEqual(store.completeness(of: .insurance).missing, [.liability, .contents])
        // So wurden Policen bisher abgelegt: als „Versicherungsschein“.
        try add(store, "Versicherungsschein", .policy, .insurance, policy)
        XCTAssertEqual(store.completeness(of: .insurance).missing, [.liability])
        XCTAssertEqual(store.state(of: .insurance).text, T("folder.gap.named", DocKind.liability.title))
    }

    func testTitleAndOtherFolderCount() throws {
        let store = DocStore(root: root)
        try add(store, "Hausratversicherung", .other, .home)
        let check = store.completeness(of: .insurance)
        XCTAssertEqual(check.missing, [.liability])
        XCTAssertEqual(check.elsewhere, [.contents: .home])
        try add(store, "Haftpflichtversicherung", .policy, .insurance)
        XCTAssertTrue(store.completeness(of: .insurance).isComplete)
        XCTAssertFalse(store.state(of: .insurance).isOpen)
    }

    func testUnknownPolicyCoversNothingElse() throws {
        let store = DocStore(root: root)
        try add(store, "Versicherungsschein", .policy, .insurance, "Versicherungsschein Nr. 1\nRechtsschutz")
        XCTAssertEqual(store.completeness(of: .insurance).missing, [.liability, .contents])
        XCTAssertEqual(Classifier.suggest(text: "Kfz-Haftpflichtversicherung\nVersicherungsschein").kind, .carInsurance)
    }

    /// Kritik des Prüfers: „Nordsem Versicherung Af“ war schon angehakt.
    func testMisreadNameIsNeverPreselected() {
        let text = "Nordsem Versicherung Af\nPrivathaftpflichtversicherung\nVersicherungsschein"
        XCTAssertEqual(Classifier.unsureIssuer(in: text), "Nordsem Versicherung Af")
        XCTAssertEqual(Classifier.titleParts(text: text, kind: .liability), [DocKind.liability.title])
        for good in ["Nordstern Versicherung AG", "Muster Bank S.A.", "Umbrella Sp. z o.o.", "Stadtsparkasse"] {
            XCTAssertFalse(Classifier.looksMisread(good), good)
        }
        XCTAssertTrue(Classifier.looksMisread("N0rdstern Versicherung AG"))
        // Auch ein glatt aussehender Name bleibt offen, wenn die Erkennung selbst unsicher war.
        let clean = "Nordstern Versicherung AG\nHausratversicherung"
        XCTAssertNil(Classifier.unsureIssuer(in: clean))
        XCTAssertEqual(Classifier.unsureIssuer(in: clean, unsure: ["Nordstern Versicherung AG"]), "Nordstern Versicherung AG")
        XCTAssertFalse(Classifier.titleParts(text: clean, kind: .contents, unsure: ["Nordstern Versicherung AG"]).contains("Nordstern Versicherung AG"))
    }

    func testReadingMarksUnsureLines() {
        var reading = Reading()
        reading.add([TextLine(text: "Nordsem", box: .zero, confidence: 0.3), TextLine(text: "Berger", box: .zero, confidence: 1)])
        XCTAssertEqual(reading.texts, ["Nordsem\nBerger"])
        XCTAssertEqual(reading.unsure, ["Nordsem"])
    }

    func testCheckedNameKeepsOwnTitle() {
        let parts = ["Haftpflicht", "Nordstern AG", "01.03.2025"]
        XCTAssertEqual(FilingDraft.title("Haftpflicht", adding: "Nordstern AG", parts: parts), "Haftpflicht, Nordstern AG")
        XCTAssertEqual(FilingDraft.title("Haftpflicht, 01.03.2025", adding: "Nordstern AG", parts: parts), "Haftpflicht, Nordstern AG, 01.03.2025")
        XCTAssertEqual(FilingDraft.title("Haftpflicht von Oma", adding: "Nordstern AG", parts: parts), "Haftpflicht von Oma, Nordstern AG")
        XCTAssertEqual(FilingDraft.title("", adding: "Nordstern AG", parts: parts), "Nordstern AG")
    }

    /// Mappe gewählt, während die Erkennung noch lief: Die Mappe bleibt, die erkannte Art kommt trotzdem dazu.
    func testChosenFolderKeepsTheRecognisedKind() {
        let fresh = FilingDraft.make(pageTexts: ["REISEPASS"], pdf: Data(), pageCount: 1)
        var draft = FilingDraft.make(pageTexts: [], pdf: Data(), pageCount: 1)
        draft.folder = .warranty
        draft.folderCertainty = .manual
        draft.adopt(fresh, touched: ["folder"])
        XCTAssertEqual(draft.kind, .passport)
        XCTAssertEqual(draft.folder, .warranty)
        XCTAssertEqual(draft.folderCertainty, .manual)
        draft.kind = .liability
        draft.adopt(fresh, touched: ["kind", "folder"])
        XCTAssertEqual(draft.kind, .liability)
        draft.adopt(fresh, touched: [])
        XCTAssertEqual(draft.folder, .ids)
    }

    /// „Scannen“ an der Lücke: Die fehlende Art gilt nur, wenn der Text nichts anderes sagt.
    func testScanFromGap() {
        let nav = AppNav()
        nav.scanMissing(.liability)
        XCTAssertEqual(nav.expected, .liability)
        XCTAssertEqual(nav.request, .scan)
        let blank = FilingDraft.make(pageTexts: ["Sommerfest"], pdf: Data(), pageCount: 1, expected: .liability)
        XCTAssertEqual(blank.kind, .liability)
        XCTAssertEqual(blank.folder, .insurance)
        XCTAssertEqual(blank.folderCertainty, .likely)
        XCTAssertEqual(FilingDraft.make(pageTexts: ["REISEPASS"], pdf: Data(), pageCount: 1, expected: .liability).kind, .passport)
    }

    /// Bei abgelehnten Mitteilungen führt der Schalter in die iPhone-Einstellungen und fragt nicht noch einmal.
    func testDeniedLeadsToSettings() async throws {
        let suite = "akte-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: Prefs.remindersKey)
        let center = FakeCenter()
        var opened = 0
        _ = await ReminderPlanner.enable(.denied, store: DocStore(root: root), center: center, defaults: defaults) { opened += 1 }
        XCTAssertEqual(opened, 1)
        XCTAssertTrue(ReminderPlanner.isWanted(defaults))
    }

    func testWholePageForTheFolder() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        try linePDF(["Wohnraummietvertrag"]).write(to: url)
        let page = await PageThumbs.page(for: .file(url), pixels: 360)
        let size = try XCTUnwrap(page?.size)
        XCTAssertEqual(size.width / size.height, 595.0 / 842.0, accuracy: 0.02)
    }
}

/// Entwurf „Klammer“ (25.12.2026): Rechenweg, Lesarten, Mappenstand, Abhaken, Beispiel-Akte, Mehrzahl.
@MainActor
final class BracketDesignTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    @discardableResult
    private func add(_ store: DocStore, _ title: String, _ kind: DocKind, _ folder: Folder, deadline: Deadline? = nil) throws -> Doc {
        try store.add(Doc(title: title, kind: kind, folder: folder, pageCount: 1, pageTexts: ["x"], deadline: deadline), pdf: linePDF([title]))
    }

    func testReckoningExplainsTheDate() throws {
        let now = day(2027, 1, 11)
        let cancel = try XCTUnwrap(DeadlineFinder.find(pages: ["Kündigungsfrist 3 Monate zum 31.03.2028"], now: now))
        XCTAssertEqual(cancel.reckoning, Reckoning(value: 3, unit: .month, base: "2028-03-31", isAfter: false))
        let warranty = try XCTUnwrap(DeadlineFinder.find(pages: ["Garantie 24 Monate ab 19.03.2025"], now: now))
        XCTAssertEqual(warranty.reckoning, Reckoning(value: 24, unit: .month, base: "2025-03-19", isAfter: true))
        XCTAssertNil(DeadlineFinder.find(pages: ["Gültig bis 14.04.2029"], now: now)?.reckoning, "steht wörtlich da")
        let saved = cancel.deadline
        XCTAssertEqual(try JSONDecoder().decode(Deadline.self, from: JSONEncoder().encode(saved)), saved)
        let own = Deadline.edited(from: saved, kind: .cancelBy, date: day(2027, 11, 30), leadDays: 28, remind: true)
        XCTAssertNil(own.reckoning, "ein eigenes Datum hat keinen Rechenweg")
        inEveryLanguage { code in
            let text = saved.reckoning?.text ?? ""
            XCTAssertTrue(text.contains("3") && text.contains("2028"), code + ": " + text)
            // Kurz unter dem Datum: Bezugsdatum und Spanne aus denselben Feldern.
            let sum = saved.reckoning?.sum(from: now) ?? ""
            let base = day(2028, 3, 31).plainDay(from: now)
            XCTAssertTrue(sum.hasPrefix(base) && sum.hasSuffix(T("span.months", count: 3)), code + ": " + sum)
            let plus = warranty.reckoning?.sum(from: now) ?? ""
            XCTAssertTrue(plus.hasSuffix(T("span.months", count: 24)) && plus != sum, code + ": " + plus)
        }
    }

    func testTwoReadingsOfAName() {
        XCTAssertEqual(NameReadings.other(for: "Kornau Versicherung AG"), "Komau Versicherung AG")
        XCTAssertEqual(NameReadings.other(for: "Komau Versicherung AG"), "Kornau Versicherung AG")
        XCTAssertEqual(NameReadings.other(for: "N0rdstern AG"), "Nordstern AG")
        XCTAssertNil(NameReadings.other(for: "Stadtwerke"))
        // Eine eigene zweite Lesart der Erkennung geht vor; etwas ganz anderes nicht.
        XCTAssertEqual(NameReadings.other(for: "Halvern AG", others: ["Halvern AG": ["Halvem AG"]]), "Halvem AG")
        XCTAssertNil(NameReadings.other(for: "Stadtwerke", others: ["Stadtwerke": ["Kundendienst"]]))
        let d = NameReadings.difference("Kornau AG", "Komau AG")
        XCTAssertEqual(NameReadings.letters(d.first, of: "Kornau AG"), "rn")
        XCTAssertEqual(NameReadings.letters(d.second, of: "Komau AG"), "m")
        let missing = NameReadings.difference("Berger", "Berge")
        XCTAssertFalse(missing.first.isEmpty || missing.second.isEmpty)
        let share = NameReadings.share(d.first, of: "Kornau AG")
        XCTAssertGreaterThan(share.lowerBound, 0.1)
        XCTAssertLessThan(share.upperBound, 0.6)
    }

    func testPersonFromPaper() {
        let jana = Person(name: "Jana"), tobias = Person(name: "Tobias")
        let people = [jana, tobias]
        XCTAssertEqual(FilingDraft.person(in: "Versichert\nJana Berger und Kinder", people: people), jana.id)
        XCTAssertNil(FilingDraft.person(in: "Jana und Tobias Berger", people: people), "zwei Namen: ganzer Haushalt")
        XCTAssertNil(FilingDraft.person(in: "Janas Haus", people: people), "nur ganze Wörter")
    }

    func testFolderStatesAndOrder() throws {
        let store = DocStore(root: root)
        XCTAssertEqual(store.state(of: .warranty).text, T("folder.empty"))
        XCTAssertEqual(store.state(of: .health).text, T("folder.gaps", count: 3))
        try add(store, "Hausrat", .contents, .insurance, deadline: Deadline(kind: .cancelBy, date: day(2027, 2, 15), certainty: .sure))
        XCTAssertEqual(store.state(of: .insurance).text, T("folder.gap.named", DocKind.liability.title))
        XCTAssertFalse(store.state(of: .insurance).isWarning)
        try add(store, "Kfz", .carInsurance, .car)
        XCTAssertTrue(store.state(of: .car).isWarning, "eine fehlende Frist steht in Rot")
        XCTAssertEqual(store.state(of: .car).text, T("folder.deadlines", count: 1))
        try add(store, "Bon", .receipt, .warranty)
        XCTAssertTrue(store.state(of: .warranty).isComplete)
        XCTAssertEqual(store.missingKinds(in: [.insurance]), [.liability])
        store.toggleDismissed(.liability)
        XCTAssertTrue(store.missingKinds(in: [.insurance]).isEmpty, "„Brauche ich nicht“ zählt nicht als Lücke")
    }

    func testFinishAndUndo() throws {
        let store = DocStore(root: root)
        let saved = try add(store, "Haftpflicht", .liability, .insurance,
                            deadline: Deadline(kind: .cancelBy, date: day(2099, 9, 30), certainty: .sure))
        XCTAssertEqual(saved.deadline?.kind.doneTitle, T("deadline.setCancelled"))
        XCTAssertEqual(Deadline.Kind.inspection.doneTitle, T("deadline.setDone"))
        store.finish(saved)
        let done = try XCTUnwrap(store.docs.first)
        XCTAssertEqual(done.deadline?.isDone, true)
        XCTAssertTrue(store.upcoming().isEmpty)
        XCTAssertTrue(ReminderPlanner.plans(docs: store.docs).isEmpty)
        XCTAssertEqual(done.deadline?.doneText.contains("%"), false)
        store.setDone(done, false)
        XCTAssertEqual(store.upcoming().count, 1)
    }

    func testDeadlinesAreGroupedByYear() throws {
        let store = DocStore(root: root)
        for (title, date) in [("a", day(2027, 2, 15)), ("b", day(2027, 11, 23)), ("c", day(2029, 4, 14))] {
            try add(store, title, .lease, .home, deadline: Deadline(kind: .expires, date: date, certainty: .sure))
        }
        let groups = DeadlineYear.groups(store.upcoming(from: day(2027, 1, 11)))
        XCTAssertEqual(groups.map(\.year), [2027, 2029])
        XCTAssertEqual(groups.map(\.docs.count), [2, 1])
    }

    /// Jedes Musterpapier mit Frist ergibt in jeder Sprache genau das Datum aus dem Entwurf.
    func testDemoPapersAreReadInEveryLanguage() throws {
        let expected: [(DemoPaper.Kind, Date)] = [
            (.idCard, day(2029, 4, 14)), (.passport, day(2027, 11, 23)), (.contents, day(2027, 2, 15)),
            (.registration, day(2027, 4, 30)), (.receipt, day(2027, 3, 19)), (.liability, day(2027, 12, 31))
        ]
        try inEveryLanguage { code in
            for (paper, date) in expected {
                let quote = try XCTUnwrap(DemoPaper.quote(paper), code)
                XCTAssertEqual(DeadlineFinder.find(pages: [quote], now: day(2027, 1, 11))?.date, date, code + ": " + quote)
            }
        }
    }

    /// Ein neuer Start mit Beispiel-Akte ersetzt die alte, statt sie zu verdoppeln.
    func testSeedReplacesOldSamples() {
        let store = DocStore(root: root)
        DemoData.seed(into: store, now: day(2027, 1, 11), isOverdue: true)
        store.wipe()
        DemoData.seed(into: store, now: day(2027, 1, 11), isOverdue: false)
        XCTAssertEqual(store.docs.count, 10)
        XCTAssertEqual(store.people.map(\.name), ["Jana", "Tobias", "Lea"])
        XCTAssertEqual(store.upcoming(from: day(2027, 1, 11)).count, 5)
        XCTAssertEqual(store.missingDeadlines.count, 1)
        XCTAssertEqual(Folder.allCases.filter { store.state(of: $0).isComplete }.count, 3)
        XCTAssertEqual(store.missingKinds(in: EmergencyBinder.Recipient.family.folders).count, 3)
        XCTAssertFalse(AppClock.isDemo, "im Alltag gilt die echte Uhr")
    }

    func testPlurals() {
        XCTAssertEqual(Plural.suffix(1, language: "de"), ".one")
        XCTAssertEqual(Plural.suffix(0, language: "de"), "")
        XCTAssertEqual(Plural.suffix(0, language: "fr"), ".one")
        XCTAssertEqual([1, 2, 4, 5, 12, 14, 22, 25].map { Plural.suffix($0, language: "pl") }, [".one", ".few", ".few", "", "", "", ".few", ""])
        inEveryLanguage { code in
            for n in [1, 3, 5] {
                let text = T("emergency.missing", count: n)
                XCTAssertTrue(text.contains(String(n)) && !text.contains("emergency"), code + ": " + text)
            }
        }
    }

    /// Titelblatt mit vielen Zeilen bleibt auf der Seite; Name und Nummer der Kontakte stehen getrennt.
    func testBinderPagesHoldTheirLines() {
        XCTAssertEqual(EmergencyBinder.contactParts("Hausarzt Dr. Kraus, 0151 555 0134").detail, "0151 555 0134")
        XCTAssertEqual(EmergencyBinder.contactParts("Hausarzt Dr. Kraus · 089 123").name, "Hausarzt Dr. Kraus")
        XCTAssertNil(EmergencyBinder.contactParts("Berger, Jana").detail)
        let docs = (1...40).map { Doc(title: "Papier \($0)", kind: .other, folder: .home, pageCount: 1, pageTexts: [""]) }
        let plan = EmergencyBinder.plan(sections: [EmergencyBinder.Section(folder: .home, docs: docs)], hasContacts: false) { _ in 1 }
        let data = EmergencyBinder.cover(title: "Notfallmappe", household: "Haushalt Berger", date: day(2027, 1, 11), plan: plan)
        let pdf = PDFDocument(data: data)
        XCTAssertEqual(pdf?.pageCount, plan.tocPages)
        for doc in docs { XCTAssertEqual(pdf?.string?.contains(doc.title), true, doc.title) }
    }

    /// Große Zahlen passen immer in ihre Zeile, auch in langen Sprachen.
    func testBigTextFits() {
        inEveryLanguage { code in
            let text = day(2027, 9, 30).shortDate
            let size = Typo.bigSize(text, 54, limit: 62, width: 353)
            let width = (text as NSString).size(withAttributes: [.font: Typo.uiFont(size, .light), .kern: -size * 0.026]).width
            XCTAssertLessThanOrEqual(width, 356, code + ": " + text)
        }
    }

    /// „Weiteres Papier hinzufügen“ merkt sich die Mappe.
    func testScanIntoFolder() {
        let nav = AppNav()
        nav.scan(into: .health)
        XCTAssertEqual(nav.hint, .health)
        XCTAssertEqual(nav.request, .scan)
        XCTAssertNil(nav.expected)
    }
}

/// Nachbesserung nach der blinden Prüfung am Gerät: Firmenzeichen im Namen, Lage des Strichs, Suche, Schnitte.
@MainActor
final class DeviceReviewTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    /// Briefkopf wie auf dem Musterpapier: rundes Zeichen, Name, kleinere Zeile darunter. 595 Punkte breit, dreifach.
    private func letterhead(_ name: String, hasLogo: Bool = true, nameX: CGFloat = 112) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: 1785, height: 600), format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 1785, height: 600))
            ctx.cgContext.scaleBy(x: 3, y: 3)
            if hasLogo {
                UIColor(red: 0.08, green: 0.47, blue: 0.44, alpha: 1).setFill()
                UIBezierPath(ovalIn: CGRect(x: 56, y: 46, width: 42, height: 42)).fill()
            }
            (name as NSString).draw(at: CGPoint(x: nameX, y: 54), withAttributes: [.font: UIFont.systemFont(ofSize: 19, weight: .bold)])
            ("Privathaftpflicht" as NSString).draw(at: CGPoint(x: 112, y: 80), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
        }
    }

    private func area(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
        CGRect(x: x / 595, y: y / 200, width: width / 595, height: height / 200)
    }

    /// Am Gerät stand „R Kornau Versicherung AG“, das „R“ war das Firmenzeichen.
    func testLogoIsNoLetterOfTheName() {
        let page = letterhead("Kornau Versicherung AG")
        let read = TextLine(text: "R Kornau Versicherung AG", box: area(56, 46, 300, 42), confidence: 0.5, others: ["R Komau Versicherung AG"])
        let clean = read.withoutLogo(in: page)
        XCTAssertEqual(clean.text, "Kornau Versicherung AG")
        XCTAssertEqual(clean.others, ["Komau Versicherung AG"])
        XCTAssertGreaterThan(clean.box.minX * 595, 105, "ohne das Zeichen")
        XCTAssertLessThan(clean.box.maxY * 200, 81, "ohne die Zeile darunter")
        // Ein Buchstabe, der wirklich zum Namen gehört, bleibt.
        let own = TextLine(text: "E Wie Einfach GmbH", box: area(60, 55, 240, 24))
        XCTAssertEqual(own.withoutLogo(in: letterhead("E Wie Einfach GmbH", hasLogo: false, nameX: 62)), own)
        XCTAssertFalse(TextLine.mayStartWithLogo("a der Mieter"))
        XCTAssertFalse(TextLine.mayStartWithLogo("4 Zimmer"))
        XCTAssertFalse(TextLine.mayStartWithLogo("Kornau Versicherung AG"))
    }

    /// Der Strich steht unter „rn“ im ersten Wort, nicht unter dem Zeichen und nicht unter der zweiten Zeile.
    func testStrokeSitsUnderTheLetters() throws {
        let page = letterhead("Kornau Versicherung AG")
        let font = UIFont.systemFont(ofSize: 19, weight: .bold)
        func x(_ text: String) -> CGFloat { 112 + (text as NSString).size(withAttributes: [.font: font]).width }
        let readings = [LineInk.Reading(name: "Komau Versicherung AG", letters: 2..<3),
                        LineInk.Reading(name: "Kornau Versicherung AG", letters: 2..<4)]
        for box in [area(56, 46, 300, 42), area(108, 54, 250, 24)] {
            let mark = try XCTUnwrap(LineInk(page, area: box)?.mark(readings))
            let left = (box.minX + mark.minX * box.width) * 595, right = (box.minX + mark.maxX * box.width) * 595
            let bottom = (box.minY + mark.maxY * box.height) * 200
            XCTAssertEqual(left, x("Ko"), accuracy: 3)
            XCTAssertEqual(right, x("Korn"), accuracy: 3)
            XCTAssertEqual(bottom, 54 + font.ascender, accuracy: 2, "auf der Grundlinie des Namens")
        }
        XCTAssertNil(LineInk(page, area: area(400, 10, 150, 20))?.mark(readings), "nichts gedruckt, kein Strich")
    }

    func testLettersAreFoundInTheirWord() {
        XCTAssertEqual(LineInk.word(at: 2..<4, in: "Kornau AG")?.word, 0)
        let second = LineInk.word(at: 5..<6, in: "Alte Komau AG")
        XCTAssertEqual(second?.word, 1)
        XCTAssertEqual(second?.letters, 0..<1)
        XCTAssertNil(LineInk.word(at: 30..<31, in: "Kornau AG"))
    }

    /// Das Musterpapier mit der echten Texterkennung: Kein Buchstabe aus dem Zeichen im Namen.
    func testSampleSenderHasNoLogoLetter() async throws {
        let lines = await TextRecognizer.lines(in: DemoPaper.scan(.liability))
        let name = try XCTUnwrap(Classifier.issuer(in: lines.map(\.text).joined(separator: "\n")))
        XCTAssertGreaterThan(name.split(separator: " ").first?.count ?? 0, 3, name)
    }

    /// „rn“ und „m“ dürfen sich zwischen zwei Lesedurchgängen unterscheiden, die Stelle wird trotzdem gefunden.
    func testQuoteToleratesTheUsualMixup() {
        let line = TextLine(text: "Komau Versicherung AG", box: CGRect(x: 0.2, y: 0.1, width: 0.4, height: 0.02))
        XCTAssertNotNil(QuoteLocator.box(of: "Kornau Versicherung AG", in: [line]))
        XCTAssertNil(QuoteLocator.box(of: "Nordstern Versicherung AG", in: [line]))
    }

    /// Ausschnitte enden mit Luft: Der Rand liegt mitten in einer Lücke, nicht direkt an einer Zeile.
    func testCutsLeaveAir() {
        let blank = (0..<842).map { row in !(row % 30 < 11) }
        let sheet = SheetGeometry(height: 842, line: CGRect(x: 60, y: 300, width: 300, height: 10), blank: blank)
        for y in stride(from: CGFloat(100), to: 700, by: 7) {
            let row = Int(sheet.airy(y))
            for near in (row - 5)...(row + 5) { XCTAssertTrue(blank[near], "\(y)") }
        }
        XCTAssertEqual(sheet.airy(-5), 0)
        XCTAssertEqual(sheet.airy(900), 842)
    }

    /// Am Gerät stand „Jana Berger,“; außerdem zählt die Zeile mit allen Suchwörtern.
    func testSearchShowsTheRightLine() throws {
        let store = DocStore(root: root)
        let doc = Doc(title: "Vollmacht", kind: .powerOfAttorney, folder: .health, pageCount: 2,
                      pageTexts: ["Tobias Berger", "Jana Berger,\nMusterstadt"], deadline: nil)
        XCTAssertEqual(store.hit(in: doc, for: "Jana Berger"), DocStore.SearchHit(line: "Jana Berger", page: 2))
        XCTAssertEqual(store.hit(in: doc, for: "berger")?.line, "Tobias Berger")
        XCTAssertNil(store.hit(in: doc, for: "Vollmacht"), "steht nur im Titel")
        XCTAssertNil(store.hit(in: doc, for: "  "))
    }

    /// Am Gerät blieben unter dem Streifen Striche der verdeckten Zeile stehen: Der Schnitt liegt jetzt frei unter allen Unterlängen.
    func testNothingOfTheLineIsLeftAtTheCut() async throws {
        for paper in [DemoPaper.Kind.contents, .liability, .electricity] {
            let quote = try XCTUnwrap(DemoPaper.quote(paper))
            let hit = await QuoteLocator.find(.draft(DemoPaper.pdf(paper)), quote: quote, page: 1)
            let sheet = try XCTUnwrap(hit).sheet
            XCTAssertTrue(sheet.blank[Int(sheet.cutBottom)] && sheet.blank[Int(sheet.cutBottom) - 1], quote)
            XCTAssertTrue(sheet.blank[Int(sheet.cutTop) - 1], quote)
            XCTAssertGreaterThanOrEqual(sheet.cutBottom, sheet.line.maxY - 1, quote)
        }
    }

    /// Eine einzelne Unterlänge ist nur einen Punkt breit und zählt trotzdem als Schrift.
    func testThinStrokesAreNotBlank() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let page = UIGraphicsImageRenderer(size: CGSize(width: 2000, height: 1000), format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 2000, height: 1000))
            UIColor(white: 0.36, alpha: 1).setFill()
            ctx.fill(CGRect(x: 903, y: 500, width: 3, height: 40))
        }
        let blank = QuoteLocator.blankRows(page)
        XCTAssertEqual(blank.count, 298)
        XCTAssertFalse(blank[155])
        XCTAssertTrue(blank[140] && blank[170])
    }

    /// Fotos mit Rauschen: Lücken werden auch dann gefunden, wenn keine Zeile ganz einfarbig ist.
    func testNoisyPagesStillHaveGaps() {
        let spread: [Float] = (0..<200).map { $0 % 20 < 10 ? 150 : 25 }
        let blank = QuoteLocator.blank(spread, rows: 100)
        XCTAssertFalse(blank[2])
        XCTAssertTrue(blank[7])
    }

    /// Hinter „Tobias Berger“ stand ein grauer Kasten: Der Grund farbiger Papiere wird im Ausschnitt weiß, die Schrift bleibt dunkel.
    func testColouredPaperTurnsWhite() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let line = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 40), format: format).image { ctx in
            UIColor(red: 0.91, green: 0.95, blue: 0.93, alpha: 1).setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 300, height: 40))
            UIColor.black.setFill()
            ctx.fill(CGRect(x: 20, y: 10, width: 40, height: 20))
        }
        let clean = try XCTUnwrap(QuoteLocator.whitened(line).cgImage)
        var pixels = [UInt8](repeating: 0, count: 300 * 40)
        pixels.withUnsafeMutableBytes { buffer in
            CGContext(data: buffer.baseAddress, width: 300, height: 40, bitsPerComponent: 8, bytesPerRow: 300,
                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)?
                .draw(clean, in: CGRect(x: 0, y: 0, width: 300, height: 40))
        }
        XCTAssertGreaterThan(pixels[20 * 300 + 200], 250)
        XCTAssertLessThan(pixels[20 * 300 + 40], 20)
    }

    /// Kommt zu jeder Frist eine Erinnerung, steht kein Satz da; sonst genau, zu wie vielen.
    func testReminderSentenceOnlyWhenSomethingIsMissing() {
        XCTAssertNil(DeadlinesView.remindSentence(active: 5, dated: 5))
        XCTAssertEqual(DeadlinesView.remindSentence(active: 3, dated: 5), T("deadlines.someRemind", 3, 5))
        XCTAssertEqual(DeadlinesView.remindSentence(active: 0, dated: 1), T("deadlines.someRemind", 0, 1))
    }

    /// Restzeit in der Einheit, in der man denkt.
    func testTimeLeftUnits() {
        XCTAssertEqual(timeLeftText(0), T("days.today"))
        XCTAssertEqual(timeLeftText(13), T("days.left", count: 13))
        XCTAssertEqual(timeLeftText(14), T("weeks.left", count: 2))
        XCTAssertEqual(timeLeftText(35), T("weeks.left", count: 5))
        XCTAssertEqual(timeLeftText(59), T("weeks.left", count: 8))
        XCTAssertEqual(timeLeftText(60), T("months.left", count: 2))
        XCTAssertEqual(timeLeftText(-4), T("doc.daysAgo", count: 4))
        XCTAssertEqual(timeLeftText(700), T("months.left", count: 23))
        XCTAssertEqual(timeLeftText(735), T("years.left", count: 2))
        XCTAssertEqual(timeLeftText(824), T("years.over", count: 2))
        XCTAssertEqual(timeLeftText(920), T("months.left", count: 30))
        XCTAssertEqual(timeLeftText(1000), T("years.almost", count: 3))
    }

    /// Briefkopf ganz oder gar nicht: Liegt die Fundstelle tief, beginnt der Ausschnitt nicht mitten in ihm.
    func testHeadIsWholeOrAbsent() {
        // Kopf mit engen Zeilen von 40 bis 120, danach Luft, dann Text.
        let blank: [Bool] = (0..<842).map { (row: Int) -> Bool in
            if row < 40 { return true }
            if row <= 120 { return row % 12 > 8 }
            return row < 150 || row % 30 >= 11
        }
        for y in stride(from: CGFloat(160), to: 700, by: 30) {
            let sheet = SheetGeometry(height: 842, line: CGRect(x: 60, y: y, width: 300, height: 10), blank: blank)
            let l = FoundLayout.make(sheet, line: CGSize(width: 1000, height: 40), rows: 1, frame: .top(290), width: 353)
            XCTAssertTrue(l.from == 0 || l.from > 120, "Zeile \(y): \(l.from)")
        }
    }

    /// Vorschau in „Fristen“: Die Zeile steht ganz in der Klammer, das Papier darum füllt das Bild und endet nie mitten in Schrift.
    func testSpotCutsNothing() {
        let blank = (0..<842).map { $0 % 27 >= 14 }
        for row in [1, 5, 14, 22, 29] {
            for width: CGFloat in [60, 290, 370] {
                let line = CGRect(x: 60, y: CGFloat(row * 27), width: width, height: 14)
                let sheet = SheetGeometry(height: 842, line: line, blank: blank)
                let l = SpotLayout.make(sheet, near: blank, pixels: CGSize(width: width * 3.4, height: 48), rows: 1)
                XCTAssertEqual(l.share, 1, "ganze Zeile")
                XCTAssertTrue(l.lens.insetBy(dx: 20, dy: 6).contains(l.line), "\(l)")
                XCTAssertTrue(CGRect(origin: .zero, size: SpotLayout.size).contains(l.lens), "\(l)")
                XCTAssertLessThanOrEqual(l.lens.maxY + 6 + l.lower, SpotLayout.size.height + 0.5)
                XCTAssertLessThanOrEqual(l.from, sheet.cutTop)
                XCTAssertGreaterThanOrEqual(l.to, sheet.cutBottom)
                XCTAssertTrue(l.from == 0 || blank[Int(l.from)], "\(l.from)")
                XCTAssertTrue(l.to == 842 || blank[Int(l.to)], "\(l.to)")
            }
        }
        let long = SheetGeometry(height: 842, line: CGRect(x: 60, y: 405, width: 475, height: 14), blank: blank)
        let cut = SpotLayout.make(long, near: blank, pixels: CGSize(width: 1600, height: 48), rows: 1)
        XCTAssertLessThan(cut.share, 1, "lange Zeile: nur ihr Ende, dafür lesbar")
        // Neben einem Passfoto ist keine Zeile der Seite leer: Dann zählen die Spalten der Fundstelle.
        let photo = SheetGeometry(height: 842, line: CGRect(x: 234, y: 405, width: 110, height: 14), blank: [Bool](repeating: false, count: 842))
        let beside = SpotLayout.make(photo, near: blank, pixels: CGSize(width: 374, height: 48), rows: 1)
        XCTAssertTrue(blank[Int(beside.from)] && blank[Int(beside.to)], "\(beside)")
    }

    /// Auf Papier ist der Streifen im Hellen wie im Dunkeln hellviolett mit dunkler Schrift; im Dunkeln ist nur das Papier darum etwas gedämpft (E1).
    func testSpotStaysLightInTheDark() async throws {
        for paper in [DemoPaper.Kind.receipt, .passport, .registration] {
            let quote = try XCTUnwrap(DemoPaper.quote(paper))
            let hit = await QuoteLocator.find(.draft(DemoPaper.pdf(paper)), quote: quote, page: 1)
            let found = try XCTUnwrap(hit, "\(paper)")
            XCTAssertTrue(found.isLight)
            for isDark in [false, true] {
                let image = try XCTUnwrap(PaperSpot.cut(found, isDark: isDark))
                XCTAssertEqual(image.size, SpotLayout.size)
                // In der Klammer rechts neben der Zeile: nur ihr Grund, weder Schrift noch die Klammer selbst.
                let layout = try XCTUnwrap(PaperSpot.layout(found))
                let place = CGRect(x: layout.line.maxX + 4, y: layout.lens.midY - 6, width: 12, height: 12).integral
                let field = try XCTUnwrap(image.cgImage?.cropping(to: place))
                let tone = try XCTUnwrap(QuoteLocator.ground(of: UIImage(cgImage: field))).reduce(0, +) / 3
                XCTAssertGreaterThan(tone, 0.9, "\(paper), dunkel: \(isDark)")
                // Die Schrift der Zeile bleibt dunkel genug: mindestens 4,5 zu 1.
                let words = try XCTUnwrap(image.cgImage?.cropping(to: layout.line.integral))
                let gray = try XCTUnwrap(PaperHead.measured(words)?.values.min())
                XCTAssertLessThan(Double(gray) / 255, 0.45, "\(paper), dunkel: \(isDark)")
            }
        }
    }

    /// Notfallmappe: Alle Seiten stehen ganz neben dem Titelblatt.
    func testAllBinderPagesFit() {
        for total: CGFloat in [280, 335, 353, 400] {
            let widest = (total * 0.39).rounded()
            for count in 1...12 {
                let fit = PageFit.make(count, total: total, widest: widest)
                XCTAssertEqual(fit.rows, (count + fit.columns - 1) / fit.columns, "\(count)")
                XCTAssertGreaterThan(fit.width, 30, "\(count)")
                XCTAssertLessThanOrEqual(fit.cover, widest)
                XCTAssertGreaterThan(fit.cover, widest * 0.8, "\(count)")
                let across = CGFloat(fit.columns) * fit.width + CGFloat(fit.columns - 1) * PageFit.gap
                XCTAssertLessThanOrEqual(fit.cover + PageFit.gutter + across, total + 0.01, "\(count)")
                let down = CGFloat(fit.rows) * fit.width * Paper.ratio + CGFloat(fit.rows - 1) * PageFit.gap
                XCTAssertEqual(down, fit.cover * Paper.ratio, accuracy: 0.01, "Titelblatt und Seiten enden auf einer Linie: \(count)")
            }
        }
    }

    /// Das Jahr steht nur dort nicht, wo es sich von selbst versteht.
    func testYearIsShownWhenUnclear() {
        let now = day(2026, 12, 22)
        XCTAssertFalse(day(2027, 2, 15).plainDay(from: now).contains("2027"))
        XCTAssertFalse(day(2026, 1, 3).plainShortDay(from: now).contains("2026"))
        XCTAssertTrue(day(2027, 12, 1).plainDay(from: now).contains("2027"), "fast ein Jahr hin")
        XCTAssertTrue(day(2025, 12, 1).plainShortDay(from: now).contains("2025"))
    }

    /// In Listen reicht der erste Teil des Titels, außer zwei Papiere hießen dann gleich.
    func testListTitleStaysUnique() {
        let one = Doc(title: "Haftpflicht, Kornau Versicherung AG", kind: .liability, folder: .insurance, pageCount: 1, pageTexts: ["x"])
        let two = Doc(title: "Haftpflicht, Nordstern AG", kind: .liability, folder: .insurance, pageCount: 1, pageTexts: ["x"])
        XCTAssertEqual(one.listTitle(among: [one]), "Haftpflicht")
        XCTAssertEqual(one.listTitle(among: [one, two]), one.title)
        XCTAssertEqual(Doc(title: "Mietvertrag", kind: .lease, folder: .home, pageCount: 1, pageTexts: ["x"]).shortTitle, "Mietvertrag")
    }

    /// Bilder der Mappen: eine Regel für alle. Derselbe Maßstab, oben der Kopf des Papiers, nie über den Rand.
    func testPreviewCutsToTheHead() {
        func page(_ dark: CGRect, _ value: UInt8) -> [UInt8] {
            var gray = [UInt8](repeating: 255, count: 595 * 842)
            for y in Int(dark.minY)..<Int(dark.maxY) { for x in Int(dark.minX)..<Int(dark.maxX) { gray[y * 595 + x] = value } }
            return gray
        }
        let places = [CGRect(x: 60, y: 50, width: 200, height: 20), CGRect(x: 0, y: 0, width: 595, height: 124),
                      CGRect(x: 30, y: 250, width: 535, height: 337), CGRect(x: 60, y: 780, width: 100, height: 20)]
        for place in places {
            let area = PaperHead.crop(page(place, 225), cols: 595, rows: 842)
            XCTAssertEqual(area.width, 595 * PaperHead.share, accuracy: 0.01, "gleicher Maßstab für jedes Papier")
            XCTAssertEqual(area.height / area.width, PaperHead.ratio, accuracy: 0.01)
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 595, height: 842.01).contains(area), "\(area)")
            XCTAssertTrue(area.minY <= place.minY && area.maxY > place.minY + 19, "Der Kopf ist zu sehen: \(area)")
            XCTAssertTrue(area.minX <= max(place.minX, 24) && area.maxX >= min(place.maxX, 571), "\(area)")
        }
        XCTAssertEqual(PaperHead.crop([UInt8](repeating: 255, count: 595 * 842), cols: 595, rows: 842).minY, 0)
        XCTAssertEqual(PaperHead.crop([], cols: 0, rows: 0), .zero)
        XCTAssertEqual(PaperHead.size.height / PaperHead.size.width, PaperHead.ratio, accuracy: 0.01)
    }

    /// Bilder der Mappen: das große Merkmal. Titel mit den Punkten darüber, ohne Schmuck am Rand; leere Rahmen sind kein Foto.
    func testFeatureIsTheBigSign() throws {
        var gray = [UInt8](repeating: 255, count: 595 * 842)
        func fill(_ r: CGRect, _ value: UInt8) {
            for y in Int(r.minY)..<Int(r.maxY) { for x in Int(r.minX)..<Int(r.maxX) { gray[y * 595 + x] = value } }
        }
        fill(CGRect(x: 60, y: 60, width: 200, height: 22), 30)
        fill(CGRect(x: 64, y: 54, width: 10, height: 4), 30)
        fill(CGRect(x: 400, y: 50, width: 120, height: 8), 30)
        fill(CGRect(x: 540, y: 0, width: 55, height: 100), 30)
        XCTAssertEqual(PaperFeature.title(gray, cols: 595, rows: 842), CGRect(x: 60, y: 54, width: 200, height: 28))
        XCTAssertNil(PaperFeature.title([UInt8](repeating: 255, count: 595 * 842), cols: 595, rows: 842))
        for paper in DemoPaper.Kind.allCases {
            let image = PaperFeature.cut(DemoPaper.scan(paper))
            // Der Fahrzeugschein hat kein Foto; dort bleibt der ganze Kopf, ebenso bei einem Titel ohne Farbe.
            if paper == .registration { XCTAssertNil(image) }
            if paper == .passport || paper == .idCard { XCTAssertNotNil(image, "\(paper)") }
            if let image { XCTAssertEqual(image.size, PaperHead.size, "\(paper)") }
        }
    }

    /// Ein schwarzer Titel ist kein Firmenzeichen, ein blauer Schriftzug schon.
    func testOnlyColoredSignsStandAlone() throws {
        func band(_ color: UIColor) throws -> CGImage {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let size = CGSize(width: 200, height: 40)
            let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
                UIColor.white.setFill()
                ctx.fill(CGRect(origin: .zero, size: size))
                color.setFill()
                ctx.fill(CGRect(x: 20, y: 10, width: 120, height: 20))
            }
            return try XCTUnwrap(image.cgImage)
        }
        XCTAssertFalse(PaperFeature.isColored(try band(.black)))
        XCTAssertTrue(PaperFeature.isColored(try band(UIColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 1))))
    }

    /// Ausweise in „Fristen“: Die Klammer steht rechts vom Passfoto und unter dem Vornamen, der leere Bogen bleibt draußen.
    func testSpotLeavesPhotoAndNameFree() async throws {
        let quote = try XCTUnwrap(DemoPaper.quote(.passport))
        let hit = await QuoteLocator.find(.draft(DemoPaper.pdf(.passport)), quote: quote, page: 1)
        let l = try XCTUnwrap(PaperSpot.layout(try XCTUnwrap(hit)))
        XCTAssertTrue(l.isFloating)
        let scale = SpotLayout.size.width / l.wide
        XCTAssertGreaterThan(l.lens.minX, (211 - l.left) * scale, "neben dem Foto")
        XCTAssertGreaterThan(l.lens.minY, (362 - l.from) * scale, "unter dem Vornamen")
        let inspection = try XCTUnwrap(DemoPaper.quote(.registration))
        let other = await QuoteLocator.find(.draft(DemoPaper.pdf(.registration)), quote: inspection, page: 1)
        let car = try XCTUnwrap(PaperSpot.layout(try XCTUnwrap(other)))
        XCTAssertGreaterThan(car.from, 200, "kein weißer Bogen über dem Fahrzeugschein")
    }

    /// Kleine Seiten zeigen Ausweise als Karte ohne den weißen Bogen; Briefe bleiben ganze Seiten.
    func testOnlyCardsLoseTheSheet() throws {
        let cards: [DemoPaper.Kind] = [.idCard, .passport, .registration]
        for paper in DemoPaper.Kind.allCases {
            let card = PaperHead.card(on: DemoPaper.scan(paper))
            XCTAssertEqual(card != nil, cards.contains(paper), "\(paper)")
            if let size = card?.size { XCTAssertGreaterThan(size.width, size.height, "\(paper)") }
        }
    }

    /// Die Beispiel-Akte ordnet jedes Papier der Person zu, deren Name darauf steht: „Ich“ und die Suche sagen dasselbe.
    func testSamplesBelongToTheirPerson() throws {
        let store = DocStore(root: root)
        DemoData.seed(into: store, now: day(2027, 1, 11), isOverdue: false)
        let counts = store.people.map { store.count(for: $0) }
        XCTAssertEqual(counts, [2, 4, 0])
        for person in store.people {
            for doc in store.docs where doc.personID == person.id {
                XCTAssertTrue(doc.fullText.lowercased().contains(person.name.lowercased()), doc.title)
            }
        }
    }

    /// Jedes Musterpapier ergibt eine Vorschau, auch bei leicht schief liegenden Karten.
    func testScanLookKeepsPapersReadable() throws {
        for paper in DemoPaper.Kind.allCases {
            let page = DemoPaper.scan(paper)
            XCTAssertEqual(PaperHead.cut(page)?.size, PaperHead.size, "\(paper)")
            let blank = QuoteLocator.blankRows(page)
            XCTAssertGreaterThan(blank.filter { $0 }.count, 120, "\(paper)")
        }
        XCTAssertNotNil(UIImage(named: "muster-pass-jana"))
        XCTAssertNotNil(UIImage(named: "muster-pass-tobias"))
    }

    func testSearchMarksOnlyTheWord() {
        XCTAssertEqual(SearchMark.pieces("Jana Berger, Haus", query: "berger"),
                       [.init(text: "Jana ", isHit: false), .init(text: "Berger", isHit: true), .init(text: ", Haus", isHit: false)])
        XCTAssertEqual(SearchMark.pieces("Große Straße", query: "strasse").last, .init(text: "Straße", isHit: true), "wie die Suche selbst")
        XCTAssertEqual(SearchMark.pieces("Miete", query: "Berger"), [.init(text: "Miete", isHit: false)])
        XCTAssertEqual(SearchMark.pieces("", query: "a"), [])
        XCTAssertEqual(SearchMark.pieces("Miete", query: "  "), [.init(text: "Miete", isHit: false)])

        XCTAssertEqual(SearchMark.excerpt("Mieter: Jana Berger", query: "berger"), "Mieter: Jana Berger", "kurze Zeilen bleiben ganz")
        let long = "Versicherungsnehmer und Beitragszahler Tobias Berger, Musterstadt"
        let cut = SearchMark.excerpt(long, query: "berger")
        XCTAssertEqual(cut, "…\u{00A0}Tobias Berger, Musterstadt")
        XCTAssertTrue(SearchMark.pieces(cut, query: "berger").contains(.init(text: "Berger", isHit: true)))
    }

    /// Die Ablegen-Seite hält festen Platz frei: Kein Papier darf höher werden, wo auch immer die Fundstelle steht.
    func testFoundPaperNeverOutgrowsItsPlace() {
        let blank = (0..<842).map { $0 % 27 >= 14 }
        for row in 1...29 {
            let sheet = SheetGeometry(height: 842, line: CGRect(x: 60, y: CGFloat(row * 27), width: 300, height: 14), blank: blank)
            for rows in 1...3 {
                let l = FoundLayout.make(sheet, line: CGSize(width: 1000, height: 50 * rows), rows: rows, frame: .top(282), width: 353)
                XCTAssertLessThanOrEqual(l.height, 282 + FoundLayout.slack + 1, "Zeile \(row), \(rows) Zeilen")
                XCTAssertGreaterThanOrEqual(l.to, l.cutBottom)
            }
        }
    }

    /// „6 6 Seiten“: Ein Schlüssel in `.stringsdict` überstimmt denselben in `.strings`. Keiner darf in beiden stehen.
    func testNoKeyLivesInBothTables() throws {
        for code in AppLang.codes {
            let folder = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let strings = try XCTUnwrap(NSDictionary(contentsOfFile: folder + "/Localizable.strings"), code)
            let plurals = NSDictionary(contentsOfFile: folder + "/Localizable.stringsdict") ?? [:]
            let both = Set(strings.allKeys.compactMap { $0 as? String }).intersection(plurals.allKeys.compactMap { $0 as? String })
            XCTAssertEqual(both, [], code)
        }
        inEveryLanguage { code in
            XCTAssertTrue(T("doc.pages", count: 6).contains("6"), code + ": „Familie, 6 Seiten“ nennt die Zahl nur hier")
        }
    }
}

/// Nachprüfung 27.12.2026 (N1–N4): zugestellte Mitteilungen, Nachlesen nach dem Nachladen, Person, Hilfeseite, sichtbares „Erledigt“.
@MainActor
final class AfterRebuildTests: XCTestCase {
    private var root: URL!
    private var defaults: UserDefaults!
    private var suite = ""

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        suite = "akte-test-" + UUID().uuidString
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
        defaults.removePersistentDomain(forName: suite)
    }

    private func inDays(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: Calendar.current.startOfDay(for: .now))! }

    @discardableResult
    private func add(_ store: DocStore, _ title: String, days: Int = 400) throws -> Doc {
        try store.add(Doc(title: title, kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["x"],
                          deadline: Deadline(kind: .expires, date: inDays(days), certainty: .sure)), pdf: linePDF([title]))
    }

    private func refresh(_ store: DocStore, _ center: FakeCenter) async {
        await ReminderPlanner.refresh(store: store, center: center, defaults: defaults)
    }

    private func id(_ doc: Doc) -> String { ReminderPlanner.prefix + doc.id.uuidString }

    /// Zwei Papiere, deren Erinnerungen schon zugestellt sind.
    private func delivered() async throws -> (store: DocStore, center: FakeCenter, first: Doc, second: Doc) {
        let store = DocStore(root: root), center = FakeCenter()
        let first = try add(store, "Pass Jana"), second = try add(store, "Pass Tobias")
        center.allowed = true
        await refresh(store, center)
        center.deliverAll()
        XCTAssertEqual(Set(center.shown.map(\.id)), [id(first), id(second), "core.trial"])
        return (store, center, first, second)
    }

    // MARK: N1

    func testDeletedPaperLeavesTheLockScreen() async throws {
        let (store, center, first, second) = try await delivered()
        store.delete(first)
        await refresh(store, center)
        XCTAssertEqual(Set(center.shown.map(\.id)), [id(second), "core.trial"])
    }

    func testDoneDeadlineLeavesTheLockScreen() async throws {
        let (store, center, first, second) = try await delivered()
        store.setDone(first, true)
        await refresh(store, center)
        XCTAssertEqual(Set(center.shown.map(\.id)), [id(second), "core.trial"])
    }

    /// Mehrere nacheinander, dazwischen ohne neue Planung (wie bei schnellem Tippen).
    func testSeveralAtOnce() async throws {
        let (store, center, first, second) = try await delivered()
        store.delete(first)
        store.setDone(second, true)
        await refresh(store, center)
        XCTAssertEqual(center.shown, [FakeCenter.foreign])
    }

    /// Anderes Datum, andere Art, anderer Titel, „Hat keine Frist“: Die alte Mitteilung sagt etwas Falsches und geht.
    func testChangedDeadlineLeavesTheLockScreen() async throws {
        let changes: [(String, (inout Doc) -> Void)] = [
            ("Datum", { [later = inDays(430)] doc in doc.deadline?.date = later }),
            ("Art", { $0.deadline?.kind = .contractEnd }),
            ("Titel", { $0.title = "Pass von Oma" }),
            ("keine Frist", { $0.setDeadline(nil) })
        ]
        for (name, change) in changes {
            try? FileManager.default.removeItem(at: root)
            let (store, center, first, second) = try await delivered()
            var doc = first
            change(&doc)
            store.update(doc)
            await refresh(store, center)
            XCTAssertEqual(Set(center.shown.map(\.id)), [id(second), "core.trial"], name)
        }
    }

    /// Was noch stimmt, bleibt stehen: nichts geändert, nur Mappe, Person oder Vorlauf, App in anderer Sprache.
    func testTrueReminderStays() async throws {
        let (store, center, first, _) = try await delivered()
        await refresh(store, center)
        XCTAssertEqual(center.shown.count, 3)
        var doc = first
        doc.folder = .home
        doc.deadline?.leadDays = 14
        store.update(doc)
        await refresh(store, center)
        XCTAssertEqual(center.shown.count, 3)
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        for code in ["fr", "pl"] {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            await refresh(store, center)
            XCTAssertEqual(center.shown.count, 3, code)
        }
        if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
    }

    /// „Alle Daten löschen“: weder Geplantes noch Zugestelltes noch ein Eintrag der App bleibt; Fremdes bleibt.
    func testEraseClearsRemindersAndEveryKey() async throws {
        let (store, center, _, _) = try await delivered()
        try add(store, "Pass Lea", days: 500)
        await refresh(store, center)
        XCTAssertFalse(center.pending.isEmpty)
        center.pending["core.trial"] = inDays(3)
        XCTAssertFalse(ReminderPlanner.ledger(defaults).isEmpty)
        let keys = [Prefs.remindersKey, Prefs.lockKey, Prefs.appearanceKey, Prefs.firstFolderKey, AppLang.key]
        // Der Schalter steht auf „aus“: Auch dann muss alles weg sein.
        for key in keys { defaults.set("1", forKey: key) }
        defaults.set(false, forKey: Prefs.remindersKey)
        let gone = await Cleanup.eraseEverything(store: store, defaults: defaults, inbox: root.appendingPathComponent("inbox"), center: center)
        XCTAssertTrue(gone)
        XCTAssertEqual(Array(center.pending.keys), ["core.trial"])
        XCTAssertEqual(center.shown, [FakeCenter.foreign])
        XCTAssertEqual((defaults.persistentDomain(forName: suite) ?? [:]).keys.sorted(), [])
        // Die Planung, die die leere Akte danach auslöst, legt nichts Neues an.
        await refresh(store, center)
        XCTAssertEqual((defaults.persistentDomain(forName: suite) ?? [:]).keys.sorted(), [])
    }

    /// Unlesbares Verzeichnis und „Neu aufbauen“: Die Mitteilung bleibt, bis feststeht, dass sie nicht mehr stimmt, und kommt nicht doppelt.
    func testRebuildKeepsWhatIsStillTrue() async throws {
        let store = DocStore(root: root), center = FakeCenter()
        let due = inDays(60)
        let line = "Gültig bis " + String(format: "%02d.%02d.%04d", cal.component(.day, from: due), cal.component(.month, from: due), cal.component(.year, from: due))
        let saved = try store.add(Doc(title: "x", kind: .other, folder: .home, pageCount: 1, pageTexts: [], openFields: Doc.OpenField.allCases),
                                  pdf: linePDF(["REISEPASS", line]))
        await store.recognizePending()
        let read = try XCTUnwrap(store.docs.first)
        let deadline = try XCTUnwrap(read.deadline)
        XCTAssertEqual(deadline.date, due)
        center.allowed = true
        await refresh(store, center)
        center.deliverAll()
        // Gestern zugestellt.
        let ledger = [ReminderPlanner.key(saved.id, deadline): inDays(-1)]
        defaults.set(ledger, forKey: ReminderPlanner.ledgerKey)

        try Data("{ kaputt".utf8).write(to: store.indexURL)
        store.load()
        await refresh(store, center)
        XCTAssertEqual(center.shown.count, 2, "unlesbar heißt nicht gelöscht")
        try store.rebuild()
        await refresh(store, center)
        XCTAssertEqual(center.shown.count, 2, "die Frist wird noch gelesen")
        await store.recognizePending()
        XCTAssertEqual(store.docs.first?.deadline?.date, due)
        await refresh(store, center)
        XCTAssertEqual(center.shown.count, 2)
        XCTAssertTrue(center.pending.isEmpty, "nicht ein zweites Mal erinnern")
        store.delete(try XCTUnwrap(store.docs.first))
        await refresh(store, center)
        XCTAssertEqual(center.shown, [FakeCenter.foreign])
    }

    // MARK: N2, N3

    /// Verzeichnis beim Start unlesbar, dann „Erneut versuchen“ oder Rückkehr: Die unterbrochene Erkennung läuft weiter.
    func testReloadResumesReading() async throws {
        let first = DocStore(root: root)
        try first.add(Doc(title: "Sonstiges", kind: .other, folder: .home, pageCount: 1, pageTexts: [], openFields: Doc.OpenField.allCases),
                      pdf: linePDF(["REISEPASS", "Gültig bis 03.03.2039"]))
        let good = try Data(contentsOf: first.indexURL)
        try Data("{ kaputt".utf8).write(to: first.indexURL)
        let store = DocStore(root: root)
        XCTAssertNil(store.reload(), "noch unlesbar: nichts zu lesen")
        XCTAssertTrue(store.isUnreadable)
        try good.write(to: store.indexURL)
        let reading = store.reload()
        XCTAssertEqual(store.docs.count, 1, "die Papiere sind sofort da")
        await reading?.value
        let doc = try XCTUnwrap(store.docs.first)
        XCTAssertFalse(doc.needsText)
        XCTAssertEqual(doc.kind, .passport)
        XCTAssertEqual(doc.deadline?.date, day(2039, 3, 3))
        XCTAssertNil(store.reload(), "alles gelesen")
    }

    /// Der Tipp auf eine Mitteilung lädt ein unlesbares Verzeichnis nach und liest dann ebenfalls weiter.
    func testOpeningFromReminderResumesReading() async throws {
        let first = DocStore(root: root)
        let saved = try first.add(Doc(title: "Sonstiges", kind: .other, folder: .home, pageCount: 1, pageTexts: [], openFields: Doc.OpenField.allCases),
                                  pdf: linePDF(["REISEPASS"]))
        let good = try Data(contentsOf: first.indexURL)
        try Data("{ kaputt".utf8).write(to: first.indexURL)
        let store = DocStore(root: root), nav = AppNav()
        try good.write(to: store.indexURL)
        nav.openPaper(saved.id, in: store)
        XCTAssertEqual(nav.openDoc?.id, saved.id)
        for _ in 0..<100 where store.docs.first?.needsText == true { try await Task.sleep(for: .milliseconds(100)) }
        XCTAssertEqual(store.docs.first?.kind, .passport)
    }

    /// Früh abgelegt: Die Person wird nachgetragen, außer sie wurde selbst gewählt.
    func testLateTextFillsThePerson() throws {
        let store = DocStore(root: root)
        ["Jana", "Tobias"].forEach { store.addPerson($0) }
        let jana = store.people[0].id, tobias = store.people[1].id
        func file(_ person: UUID?, open: [Doc.OpenField]) throws -> UUID {
            try store.add(Doc(title: "Papier", kind: .other, folder: .home, personID: person, pageCount: 1, pageTexts: [], openFields: open),
                          pdf: linePDF(["x"])).id
        }
        func person(_ id: UUID) -> UUID? { store.docs.first { $0.id == id }?.personID }
        let text = "REISEPASS\nBerger, Jana"
        let open = try file(nil, open: Doc.OpenField.allCases)
        store.applyText([text], to: open)
        XCTAssertEqual(person(open), jana)
        // „Ganzer Haushalt“ auf der Ablegen-Seite selbst gewählt.
        let household = try file(nil, open: Doc.OpenField.allCases.filter { $0 != .person })
        store.applyText([text], to: household)
        XCTAssertNil(person(household))
        let both = try file(nil, open: Doc.OpenField.allCases)
        store.applyText(["Jana und Tobias Berger"], to: both)
        XCTAssertNil(person(both), "zwei Namen: ganzer Haushalt")
        // Auf dem Papier geändert, während der Text noch gelesen wird.
        let changed = try file(nil, open: Doc.OpenField.allCases)
        var doc = try XCTUnwrap(store.docs.first { $0.id == changed })
        doc.personID = tobias
        store.update(doc)
        store.applyText([text], to: changed)
        XCTAssertEqual(person(changed), tobias)
    }

    // MARK: N4 und Texte

    /// Die Hilfeseite nennt nur Knöpfe, die es auf dem Papier gibt.
    func testHelpPageNamesRealButtons() throws {
        let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let page = try String(contentsOf: repo.appendingPathComponent("docs/hausakte/support.html"), encoding: .utf8)
        try inEveryLanguage { code in
            guard ["de", "en"].contains(code) else { return }
            for key in ["deadline.add", "deadline.none"] {
                XCTAssertTrue(page.contains((code == "de" ? "„" : "“") + T(key) + (code == "de" ? "“" : "”")), code + ": " + T(key))
            }
        }
    }

    /// Das iPhone-Backup sichert die Akte mit: Kein Text sagt „nur auf diesem iPhone“.
    func testNoTextClaimsOnlyThisPhone() throws {
        let claims = ["nur auf diesem iphone", "only on this iphone", "uniquement sur cet iphone", "solo en este iphone", "solo su questo iphone",
                      "alleen op deze iphone", "tylko na tym iphonie", "apenas neste iphone"]
        var texts = [Bundle.main.object(forInfoDictionaryKey: "NSCameraUsageDescription") as? String ?? ""]
        XCTAssertFalse(texts[0].isEmpty)
        for code in AppLang.codes {
            let folder = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            for table in ["Localizable", "InfoPlist"] {
                let all = try XCTUnwrap(NSDictionary(contentsOfFile: folder + "/" + table + ".strings") as? [String: String], code + " " + table)
                texts += all.values
            }
        }
        for text in texts { for claim in claims { XCTAssertFalse(text.lowercased().contains(claim), text) } }
    }

    // MARK: „Erledigt“ bei der nächsten Frist

    /// Der Knopf steht sichtbar auf „Fristen“ (am gezeichneten Bild gelesen), nicht nur unter langem Drücken.
    func testDoneIsVisibleAtTheNextDeadline() async throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
        }
        let store = DocStore(root: root), nav = AppNav()
        try add(store, "Reisepass Jana")
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 2
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = UIHostingController(rootView: DeadlinesView().environment(store).environment(nav))
        window.isHidden = false
        defer { window.isHidden = true }
        try await Task.sleep(for: .seconds(1))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let reading = await TextRecognizer.read(pages: [image])
        let text = reading.texts.joined(separator: "\n")
        XCTAssertTrue(text.contains("Reisepass"), text)
        XCTAssertTrue(text.contains(T("deadline.markDone")), text)
        store.finish(try XCTUnwrap(store.docs.first))
        XCTAssertTrue(store.upcoming().isEmpty)
        XCTAssertEqual(store.doneDeadlines.count, 1, "zurückholen geht weiter unten")
    }
}

/// Nachprüfung 27.12.2026 (N5–N10): unterbrochenes Sichern und Ablegen, Doppeltipp, Dateiname beim Teilen, Reihenfolge, Schreibweisen des Datums.
@MainActor
final class InterruptionTests: XCTestCase {
    private var root: URL!
    private var inbox: URL!
    private let fm = FileManager.default

    override func setUp() async throws {
        root = fm.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        inbox = fm.temporaryDirectory.appendingPathComponent("inbox-" + UUID().uuidString)
    }

    override func tearDown() async throws {
        try? fm.removeItem(at: root)
        try? fm.removeItem(at: inbox)
    }

    private struct Full: Error {}

    private func pages(_ n: Int) -> [UIImage] { (1...n).map { scanImage(["SEITE \($0)"]) } }

    private func pending() -> [ScanInbox.Pending] { ScanInbox.pending(in: inbox) }

    /// Sichert, bis nach `count` Seiten nichts mehr geht. Auf der Platte liegt danach dasselbe wie nach dem Ende der App an dieser Stelle.
    private func save(_ images: [UIImage], id: UUID = UUID(), stopAfter count: Int) -> Bool {
        var written = 0
        return ScanInbox.save(.images(images), id: id, in: inbox) { data, url in
            guard written < count else { throw Full() }
            try ScanInbox.write(data, to: url)
            written += 1
        }
    }

    // MARK: N5

    /// Abbruch nach jeder einzelnen Seite: nie weniger Seiten ohne Hinweis, und keine gesicherte Seite geht verloren.
    func testStopAfterEveryPageIsReported() throws {
        let images = pages(5)
        for count in 0..<5 {
            ScanInbox.clear(in: inbox)
            let id = UUID()
            XCTAssertFalse(save(images, id: id, stopAfter: count))
            let found = pending()
            XCTAssertEqual(found.map(\.id), [id])
            XCTAssertEqual(found.first?.source.pageCount, count)
            XCTAssertEqual(found.first?.gap, ScanInbox.Gap(saved: count, total: 5), "nach \(count) Seiten")
            // Nächster Start: dieselben Seiten, derselbe Hinweis, auch beim zweiten Mal.
            let offered = Recovery.next(in: DocStore(root: root), inbox: pending())
            XCTAssertEqual(offered?.id, id)
            XCTAssertEqual(offered?.gap, ScanInbox.Gap(saved: count, total: 5))
            XCTAssertEqual(offered?.source.pageCount, count)
        }
        ScanInbox.clear(in: inbox)
        XCTAssertTrue(save(images, stopAfter: 5))
        XCTAssertEqual(pending().first?.source.pageCount, 5)
        XCTAssertNil(pending().first?.gap, "vollständig: kein Hinweis")
    }

    /// Alle Seiten geschrieben, App vor dem letzten Schritt beendet: vollständig, kein Hinweis.
    func testStopBeforeTheLastStepIsComplete() throws {
        let id = UUID()
        XCTAssertTrue(save(pages(3), id: id, stopAfter: 3))
        try fm.moveItem(at: inbox.appendingPathComponent(id.uuidString), to: inbox.appendingPathComponent(id.uuidString + ".teil"))
        XCTAssertEqual(pending().first?.source.pageCount, 3)
        XCTAssertNil(pending().first?.gap)
    }

    /// Speicher bei einer Seite in der Mitte voll: Die übrigen werden trotzdem gesichert, und die Lücke wird gesagt.
    func testFullStorageKeepsTheOtherPages() throws {
        var n = 0
        let whole = ScanInbox.save(.images(pages(4)), in: inbox) { data, url in
            n += 1
            if n == 2 { throw Full() }
            try ScanInbox.write(data, to: url)
        }
        XCTAssertFalse(whole)
        XCTAssertEqual(pending().first?.gap, ScanInbox.Gap(saved: 3, total: 4))
    }

    /// Seite fehlt, ist kaputt oder abgeschnitten: 2 von 3, die Dateien bleiben liegen.
    func testMissingOrBrokenPageIsReported() throws {
        let id = UUID()
        let folder = inbox.appendingPathComponent(id.uuidString)
        let last = folder.appendingPathComponent("page-003-of-003.jpg")
        let damages: [(String, (URL) throws -> Void)] = [
            ("fehlt", { try FileManager.default.removeItem(at: $0) }),
            ("kaputt", { try Data("kein Bild".utf8).write(to: $0) }),
            ("leer", { try Data().write(to: $0) }),
            ("abgeschnitten", { url in
                let data = try Data(contentsOf: url)
                try data.prefix(data.count / 2).write(to: url)
            })
        ]
        for (name, damage) in damages {
            ScanInbox.clear(in: inbox)
            XCTAssertTrue(save(pages(3), id: id, stopAfter: 3))
            try damage(last)
            XCTAssertEqual(pending().first?.gap, ScanInbox.Gap(saved: 2, total: 3), name)
            XCTAssertEqual(try fm.contentsOfDirectory(atPath: folder.path).count, name == "fehlt" ? 2 : 3, name)
        }
    }

    /// Seiten aus früheren Fassungen (ohne Gesamtzahl): bleiben erhalten, mit Hinweis.
    func testOldPagesAreKept() throws {
        try fm.createDirectory(at: inbox, withIntermediateDirectories: true)
        for n in 1...2 {
            let data = try XCTUnwrap(scanImage(["ALT \(n)"]).jpegData(compressionQuality: 0.9))
            try data.write(to: inbox.appendingPathComponent("page-00\(n).jpg"))
        }
        let first = try XCTUnwrap(pending().first)
        XCTAssertEqual(first.source.pageCount, 2)
        XCTAssertEqual(first.gap, ScanInbox.Gap(saved: 2, total: nil))
        XCTAssertEqual(pending().map(\.id), [first.id], "beim nächsten Start dasselbe Papier")
    }

    /// Ein neues Papier verdrängt ein unterbrochenes nicht; geräumt wird nur das abgelegte.
    func testSeveralWaitingPapers() async throws {
        let one = UUID(), two = UUID()
        XCTAssertFalse(save(pages(3), id: one, stopAfter: 1))
        XCTAssertTrue(save(pages(2), id: two, stopAfter: 2))
        XCTAssertEqual(Set(pending().map(\.id)), [one, two])
        let left = await ScanInbox.waiting(filed: [two], in: inbox)
        XCTAssertEqual(left.map(\.id), [one])
        XCTAssertEqual(left.first?.gap, ScanInbox.Gap(saved: 1, total: 3))
    }

    /// App gleich nach dem Ablegen beendet: Das Papier erscheint nicht noch einmal.
    func testFiledPaperIsNotOfferedAgain() throws {
        let store = DocStore(root: root), id = UUID()
        XCTAssertTrue(save(pages(1), id: id, stopAfter: 1))
        try store.add(Doc(id: id, title: "Pass", kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["x"]), pdf: linePDF(["x"]))
        XCTAssertNil(Recovery.next(in: DocStore(root: root), inbox: pending()))
    }

    /// Der Hinweis nennt in jeder Sprache beide Zahlen.
    func testGapTextNamesBothNumbers() {
        inEveryLanguage { code in
            let text = ScanInbox.Gap(saved: 7, total: 20).text
            XCTAssertTrue(text.contains("7") && text.contains("20"), code + ": " + text)
            for key in ["inbox.gap.unknown", "inbox.gap.body", "inbox.rescan", "inbox.keep", "order.title", "order.body", "inbox.unsaved",
                        "inbox.lost.body", "inbox.gap.unknown.body", "order.up", "order.down"] {
                XCTAssertNotEqual(T(key), key, code)
            }
        }
    }

    // MARK: N10

    private func doc(_ title: String, id: UUID = UUID()) -> Doc {
        Doc(id: id, title: title, kind: .passport, folder: .ids, pageCount: 1, pageTexts: ["x"])
    }

    /// PDF geschrieben, App vor dem Verzeichnis beendet: Beim Start erscheint sie zum Ablegen und bleibt liegen, bis der Nutzer entscheidet.
    func testOrphanIsOfferedAndFiled() throws {
        let first = DocStore(root: root), id = UUID()
        try first.add(doc("Pass"), pdf: linePDF(["PASS"]))
        let pdf = linePDF(["VERGESSEN"])
        try pdf.write(to: first.pdfURL(id))
        // Dasselbe Papier liegt auch noch unvollständig in der Zwischenablage; die ganze PDF geht vor.
        XCTAssertFalse(save(pages(3), id: id, stopAfter: 1))

        let store = DocStore(root: root)
        XCTAssertFalse(store.isUnreadable)
        XCTAssertEqual(store.docs.count, 1)
        XCTAssertEqual(store.orphans, [id])
        let offered = try XCTUnwrap(Recovery.next(in: store, inbox: pending()))
        XCTAssertEqual(offered.id, id)
        XCTAssertNil(offered.gap)
        guard case .pdf(let data) = offered.source else { return XCTFail("PDF fehlt") }
        XCTAssertEqual(data, pdf)
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(id).path))

        try store.add(doc("Vergessen", id: id), pdf: data)
        XCTAssertEqual(store.docs.count, 2)
        XCTAssertTrue(store.orphans.isEmpty)
        XCTAssertNil(Recovery.next(in: store, inbox: pending()))
        store.dropOrphan(id)
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(id).path), "abgelegt: nicht mehr zu verwerfen")
    }

    /// Schon beim allerersten Papier: Die Akte gilt nicht als unlesbar, und scheitert das Ablegen noch einmal, bleibt die PDF.
    func testOrphanOfTheFirstPaper() throws {
        let first = DocStore(root: root), id = UUID()
        try first.add(doc("Pass"), pdf: linePDF(["PASS"]))
        let saved = try XCTUnwrap(first.docs.first)
        first.delete(saved)
        try linePDF(["ERSTES"]).write(to: first.pdfURL(id))
        let store = DocStore(root: root)
        XCTAssertFalse(store.isUnreadable)
        XCTAssertEqual(store.orphans, [id])
        // Verzeichnis nicht zu schreiben.
        try fm.removeItem(at: store.indexURL)
        try fm.createDirectory(at: store.indexURL, withIntermediateDirectories: true)
        XCTAssertThrowsError(try store.add(doc("Erstes", id: id), pdf: linePDF(["ERSTES"])))
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(id).path), "das einzige Exemplar")
    }

    /// Das Verzeichnis entsteht vor der ersten PDF.
    func testIndexComesBeforeTheFirstPDF() throws {
        let store = DocStore(root: root), id = UUID()
        // Statt der PDF ein Ordner: Ihr Schreiben scheitert, so weit kommt die App auch, wenn sie hier endet.
        try fm.createDirectory(at: store.pdfURL(id).appendingPathComponent("x"), withIntermediateDirectories: true)
        XCTAssertThrowsError(try store.add(doc("Erstes", id: id), pdf: linePDF(["ERSTES"])))
        XCTAssertTrue(fm.fileExists(atPath: store.indexURL.path))
        XCTAssertFalse(DocStore(root: root).isUnreadable)
    }

    /// Verworfen: weg. Gelöscht, aber die PDF blieb liegen: Sie erscheint nicht wieder, sondern verschwindet beim nächsten Lesen.
    func testDiscardedAndDeletedDoNotComeBack() throws {
        let store = DocStore(root: root), id = UUID()
        let saved = try store.add(doc("Pass"), pdf: linePDF(["PASS"]))
        try linePDF(["X"]).write(to: store.pdfURL(id))
        store.dropOrphan(id)
        XCTAssertFalse(fm.fileExists(atPath: store.pdfURL(id).path))

        store.delete(saved)
        // Stand auf der Platte, wenn das Entfernen der Datei gescheitert wäre.
        try linePDF(["PASS"]).write(to: store.pdfURL(for: saved))
        XCTAssertTrue(store.orphans.isEmpty)
        let next = DocStore(root: root)
        XCTAssertFalse(fm.fileExists(atPath: next.pdfURL(for: saved).path))
        XCTAssertNil(Recovery.next(in: next, inbox: []))
        next.setHousehold("Berger")
        XCTAssertNil(next.index.trashed, "gemerkt nur, solange es nötig ist")
    }

    /// „Neu aufbauen“ nennt PDFs, die sich nicht öffnen lassen, und löscht sie nicht.
    func testRebuildReportsUnreadablePDFs() throws {
        let first = DocStore(root: root), id = UUID()
        try first.add(doc("Pass"), pdf: linePDF(["PASS"]))
        try Data("kaputt".utf8).write(to: first.pdfURL(id))
        try Data("{ kaputt".utf8).write(to: first.indexURL)
        let store = DocStore(root: root)
        try store.rebuild()
        XCTAssertEqual(store.docs.count, 1)
        XCTAssertEqual(store.unopened, 1)
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(id).path))
    }

    // MARK: N6

    /// Doppeltipp auf „Erledigt“: Unter dem zweiten Tipp steht schon die nächste Frist. Nur die erste ist erledigt.
    func testDoubleTapFinishesOnlyOne() throws {
        let store = DocStore(root: root)
        for (title, days) in [("Eins", 10), ("Zwei", 20), ("Drei", 30)] {
            var paper = doc(title)
            paper.deadline = Deadline(kind: .expires, date: Calendar.current.date(byAdding: .day, value: days, to: .now)!, certainty: .sure)
            try store.add(paper, pdf: linePDF([title]))
        }
        store.finish(try XCTUnwrap(store.upcoming(from: .now).first), at: 100)
        store.finish(try XCTUnwrap(store.upcoming(from: .now).first), at: 100.2)
        XCTAssertEqual(store.doneDeadlines.map(\.title), ["Eins"])
        // Ein eigener, späterer Tipp zählt.
        store.finish(try XCTUnwrap(store.upcoming(from: .now).first), at: 101.5)
        XCTAssertEqual(Set(store.doneDeadlines.map(\.title)), ["Eins", "Zwei"])
    }

    // MARK: N7

    /// Geteilt wird eine Kopie mit dem Namen des Papiers, derselbe Inhalt; danach ist sie weg.
    func testSharedFileIsNamedLikeThePaper() throws {
        let store = DocStore(root: root), pdf = linePDF(["REISEPASS"])
        let saved = try store.add(doc("Reisepass, Jana: 2026/27"), pdf: pdf)
        let copy = try PaperShare.copy(saved, from: store.pdfURL(for: saved))
        XCTAssertEqual(copy.lastPathComponent, "Reisepass, Jana- 2026-27.pdf")
        XCTAssertEqual(try Data(contentsOf: copy), pdf)
        PaperShare.clear()
        XCTAssertFalse(fm.fileExists(atPath: copy.path))
        XCTAssertTrue(fm.fileExists(atPath: store.pdfURL(for: saved).path))

        XCTAssertEqual(PaperShare.fileName("Vertrag.pdf"), "Vertrag.pdf")
        XCTAssertEqual(PaperShare.fileName(" .. "), "PDF.pdf")
        XCTAssertEqual(PaperShare.fileName("Umowa najmu Łódź"), "Umowa najmu Łódź.pdf")
        let long = try store.add(doc(String(repeating: "👨‍👩‍👧‍👦", count: 90)), pdf: pdf)
        let longCopy = try PaperShare.copy(long, from: store.pdfURL(for: long))
        XCTAssertTrue(fm.fileExists(atPath: longCopy.path))
        Cleanup.sharedCopies()
        XCTAssertFalse(fm.fileExists(atPath: longCopy.path))
        XCTAssertThrowsError(try PaperShare.copy(doc("Fehlt"), from: store.pdfURL(UUID())))
    }

    // MARK: N8 und die Seiten der PDF

    /// Umstellen ändert die Reihenfolge der Seiten, sonst nichts.
    func testReorderedPagesStayComplete() {
        let images = pages(3)
        var list = PageOrderView.numbered(images)
        list.move(fromOffsets: IndexSet(integer: 2), toOffset: 0)
        XCTAssertEqual(list.map(\.id), [2, 0, 1])
        XCTAssertTrue(zip(list.map(\.image), [images[2], images[0], images[1]]).allSatisfy { $0 === $1 })
    }

    /// Die Seite zeigt die gewählten Fotos nummeriert (am gezeichneten Bild gelesen).
    func testOrderPageShowsNumbers() async throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
        }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 2
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = UIHostingController(rootView: PageOrderView(images: pages(3), onDone: { _ in }, onClose: {}))
        window.isHidden = false
        defer { window.isHidden = true }
        try await Task.sleep(for: .seconds(1))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let text = await TextRecognizer.recognize(image)
        for word in [T("order.title"), T("order.page", 1), T("order.page", 2), T("order.page", 3)] { XCTAssertTrue(text.contains(word), word + " fehlt in: " + text) }
    }

    /// Drei Seiten, die zweite als gedrehtes Foto: In der PDF stehen sie in derselben Reihenfolge und aufrecht, auch nach dem Sichern.
    func testPDFKeepsOrderAndOrientation() async throws {
        let names = ["ALPHA", "BRAVO", "CHARLIE"]
        var images = names.map { scanImage([$0 + " SEITE"]) }
        images[1] = turned(images[1])
        XCTAssertEqual(images[1].imageOrientation, .right)
        XCTAssertTrue(ScanInbox.save(.images(images), in: inbox))
        let source = try XCTUnwrap(pending().first).source
        let pdf = try XCTUnwrap(PDFDocument(data: source.pdfData()))
        XCTAssertEqual(pdf.pageCount, 3)
        for (i, name) in names.enumerated() {
            let page = try XCTUnwrap(pdf.page(at: i))
            let lines = await TextRecognizer.lines(in: PDFMaker.image(of: page, width: 1240))
            let line = try XCTUnwrap(lines.first { $0.text.uppercased().contains(name) }, "Seite \(i + 1): \(lines.map(\.text))")
            XCTAssertLessThan(line.box.maxY, 0.2, "steht oben")
            XCTAssertLessThan(line.box.minX, 0.2, "beginnt links")
            XCTAssertGreaterThan(line.box.width * PDFMaker.a4.width, line.box.height * PDFMaker.a4.height, "läuft waagrecht")
        }
    }

    /// Dasselbe Bild, wie es eine gedreht gehaltene Kamera liefert: Bildpunkte liegen quer, die Ausrichtung steht daneben.
    private func turned(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: image.size.height, height: image.size.width)
        let raw = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ctx.cgContext.translateBy(x: 0, y: size.height)
            ctx.cgContext.rotate(by: -.pi / 2)
            image.draw(at: .zero)
        }
        return raw.cgImage.map { UIImage(cgImage: $0, scale: 1, orientation: .right) } ?? image
    }

    // MARK: N9

    private func date(_ line: String) -> Date? { DeadlineFinder.find(pages: [line], now: day(2026, 12, 14))?.date }

    func testDatesWithDayEndings() {
        let lines = ["Gültig bis 1. März 2039", "Valable jusqu'au 1er mars 2039", "Valid until 1st March 2039", "Valid until March 1st, 2039",
                     "Valid until 1st of March 2039", "Valido fino al 1° marzo 2039", "Valido fino al 1º marzo 2039", "Válido hasta 1.º de marzo de 2039",
                     "Válido até 1º de março de 2039", "Geldig tot 1e maart 2039", "Ważny do 1 marca 2039"]
        for line in lines { XCTAssertEqual(date(line), day(2039, 3, 1), line) }
        XCTAssertEqual(date("Valid until 2nd March 2039"), day(2039, 3, 2))
        XCTAssertEqual(date("Valid until 3rd March 2039"), day(2039, 3, 3))
        XCTAssertEqual(date("Valid until 24th March 2039"), day(2039, 3, 24))
    }

    /// Zweisprachige Ausweise: beide Monate nennen denselben.
    func testDatesWithTwoMonthNames() {
        let months = [("MAR/MARS", 3), ("MÄR/MAR", 3), ("ENE/JAN", 1), ("GEN/JAN", 1), ("FEV/FEB", 2), ("MAA/MAR", 3), ("PAŹ/OCT", 10), ("JUIL/JUL", 7),
                      ("AUG / AUG", 8)]
        for (month, number) in months {
            let line = "Date of expiry 03 " + month + " 2039"
            XCTAssertEqual(date(line), day(2039, number, 3), line)
        }
    }

    /// Lieber kein Datum als ein falsches: verschiedene Monate, Tage, die es nicht gibt, und Kürzel, die Wörter sind.
    func testUnclearDatesAreNotGuessed() {
        for line in ["Date of expiry 03 MAR/APR 2039", "Date of expiry 03 MAR/MARS/APR 2039", "Date of expiry 03 MAR/MARS 80", "Date of expiry 03 MAR/MARS 20 39",
                     "Valable jusqu'au 3 mars, 2000 euros", "Valid until February the 31st, 2039", "Valid until 31st February 2039", "Gültig bis 31. Februar 2039", "Valable jusqu'au 32 mars 2039",
                     "Gültig bis sie 2039"] {
            XCTAssertNil(date(line), line)
        }
    }

    // MARK: N11

    /// Speicher voll, bevor eine Seite gesichert ist: beim Start „0 von 20“ statt Schweigen, auch bei einer PDF.
    func testNothingSavedIsReported() throws {
        let one = UUID(), two = UUID()
        XCTAssertFalse(save(Array(repeating: scanImage(["SEITE"]), count: 20), id: one, stopAfter: 0))
        XCTAssertFalse(ScanInbox.save(.pdf(linePDF(["PDF"])), id: two, in: inbox) { _, _ in throw Full() })
        XCTAssertEqual(pending().first { $0.id == one }?.gap, ScanInbox.Gap(saved: 0, total: 20))
        XCTAssertEqual(pending().first { $0.id == two }?.gap, ScanInbox.Gap(saved: 0, total: 1))
        ScanInbox.clear(two, in: inbox)
        let offered = try XCTUnwrap(Recovery.next(in: DocStore(root: root), inbox: pending()))
        XCTAssertEqual(offered.id, one)
        XCTAssertEqual(offered.source.pageCount, 0)
        XCTAssertEqual(offered.gap?.body, T("inbox.lost.body"))
        ScanInbox.clear(one, in: inbox)
        XCTAssertTrue(pending().isEmpty, "nach dem Schließen nicht noch einmal")
    }

    /// Die einzige Seite ist kaputt: 0 von 1.
    func testOnlyPageBrokenIsReported() throws {
        let id = UUID()
        XCTAssertTrue(save(pages(1), id: id, stopAfter: 1))
        try Data("kaputt".utf8).write(to: inbox.appendingPathComponent(id.uuidString).appendingPathComponent("page-001-of-001.jpg"))
        XCTAssertEqual(pending().first?.gap, ScanInbox.Gap(saved: 0, total: 1))
    }

    private func secure(_ intake: Intake, _ images: [UIImage], id: UUID, store: DocStore) async {
        await withCheckedContinuation { continuation in
            intake.secure(.images(images), id: id, store: store) { continuation.resume() }
        }
    }

    /// Scheitert das Sichern, weiß „Ablegen“ es sofort; gelingt es, steht dort nichts.
    func testFailedSavingIsKnownAtOnce() async {
        let store = DocStore(root: root), id = UUID()
        let full = Intake(dir: inbox) { _, _ in throw Full() }
        await secure(full, pages(2), id: id, store: store)
        XCTAssertEqual(full.unsaved, [id])
        full.filed(id, store: store)
        XCTAssertTrue(full.unsaved.isEmpty)
        let good = Intake(dir: inbox)
        await secure(good, pages(2), id: id, store: store)
        XCTAssertTrue(good.unsaved.isEmpty)
    }

    // MARK: N12

    /// 7 von 20 gerettet, „Ablegen“, App vor dem Verzeichnis beendet: Die PDF hat auch nur 7 Seiten, der Hinweis bleibt.
    func testPDFOfTheRestKeepsTheNotice() throws {
        let id = UUID(), store = DocStore(root: root)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        let images = Array(repeating: scanImage(["SEITE"]), count: 20)
        XCTAssertFalse(save(images, id: id, stopAfter: 7))
        // „Ablegen“ mit dem Rest: erst der Vermerk, dann die PDF.
        Intake(dir: inbox).acceptRest(id)
        XCTAssertEqual(pending().first?.gap, ScanInbox.Gap(saved: 7, total: 20))
        try PDFMaker.pdf(from: Array(images.prefix(7))).write(to: store.pdfURL(id))
        let offered = try XCTUnwrap(Recovery.next(in: store, inbox: pending()))
        XCTAssertEqual(offered.source.pageCount, 7)
        XCTAssertEqual(offered.gap, ScanInbox.Gap(saved: 7, total: 20))
        // Gegenprobe: Die PDF ist ganz.
        try PDFMaker.pdf(from: images).write(to: store.pdfURL(id))
        let whole = try XCTUnwrap(Recovery.next(in: store, inbox: pending()))
        XCTAssertEqual(whole.source.pageCount, 20)
        XCTAssertNil(whole.gap)
    }

    // MARK: N13

    /// „Neu scannen“ bei vollem Speicher: Ist das neue Papier abgelegt, wartet auch das alte nicht mehr, weder als Seiten noch als PDF.
    func testRescanWithFullStorageLeavesNothingBehind() async throws {
        let store = DocStore(root: root), old = UUID(), new = UUID()
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        XCTAssertFalse(save(pages(5), id: old, stopAfter: 2))
        try PDFMaker.pdf(from: pages(2)).write(to: store.pdfURL(old))
        let intake = Intake(dir: inbox) { _, _ in throw Full() }
        intake.replacing = old
        await secure(intake, pages(5), id: new, store: store)
        XCTAssertTrue(store.orphans.contains(old), "bleibt, bis das neue abgelegt ist")
        try store.add(doc("Neu", id: new), pdf: linePDF(["NEU"]))
        intake.filed(new, store: store)
        let left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertTrue(left.isEmpty)
        XCTAssertNil(Recovery.next(in: store, inbox: left))
    }

    /// Gelingt das Sichern, geht das alte sofort. Wird das neue nach einem Fehler verworfen, bleibt das alte.
    func testRescanKeepsTheOldUntilTheNewIsSafe() async {
        let store = DocStore(root: root), old = UUID(), new = UUID()
        XCTAssertFalse(save(pages(3), id: old, stopAfter: 1))
        let full = Intake(dir: inbox) { _, _ in throw Full() }
        full.replacing = old
        await secure(full, pages(3), id: new, store: store)
        full.discarded(new, store: store)
        var left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertEqual(left.map(\.id), [old])
        let good = Intake(dir: inbox)
        good.replacing = old
        await secure(good, pages(3), id: new, store: store)
        left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertEqual(left.map(\.id), [new])
    }

    // MARK: N14

    /// Abgelegt, gelöscht und mit derselben Kennung wieder abgelegt: Der nächste Start lässt die PDF liegen.
    func testFiledAgainAfterDeletingKeepsThePDF() throws {
        let store = DocStore(root: root, inbox: inbox), id = UUID()
        let saved = try store.add(doc("Pass", id: id), pdf: linePDF(["PASS"]))
        store.delete(saved)
        try store.add(doc("Pass", id: id), pdf: linePDF(["PASS"]))
        XCTAssertFalse(store.index.trashed?.contains(id) ?? false)
        let next = DocStore(root: root, inbox: inbox)
        XCTAssertEqual(next.docs.map(\.id), [id])
        XCTAssertTrue(fm.fileExists(atPath: next.pdfURL(id).path))
        // Ein Verzeichnis, in dem beides steht, kostet auch keine PDF.
        var both = next.index
        both.trashed = [id]
        try JSONEncoder().encode(both).write(to: next.indexURL)
        XCTAssertTrue(fm.fileExists(atPath: DocStore(root: root, inbox: inbox).pdfURL(id).path))
    }

    /// Löschen räumt auch die Zwischenablage dieses Papiers, nicht die der anderen.
    func testDeletingClearsWaitingPages() async throws {
        let store = DocStore(root: root, inbox: inbox), id = UUID(), other = UUID()
        XCTAssertTrue(save(pages(1), id: id, stopAfter: 1))
        XCTAssertTrue(save(pages(1), id: other, stopAfter: 1))
        store.delete(try store.add(doc("Pass", id: id), pdf: linePDF(["PASS"])))
        let left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertEqual(left.map(\.id), [other])
    }

    // MARK: N15

    func testPagesMoveWithoutDragging() async {
        let list = PageOrderView.numbered(pages(3))
        XCTAssertEqual(PageOrderView.moved(list, 2, by: -1).map(\.id), [0, 2, 1])
        XCTAssertEqual(PageOrderView.moved(list, 0, by: 1).map(\.id), [1, 0, 2])
        XCTAssertEqual(PageOrderView.moved(list, 0, by: -1).map(\.id), [0, 1, 2], "oben ist Schluss")
        XCTAssertEqual(PageOrderView.moved(list, 2, by: 1).map(\.id), [0, 1, 2])
        // Vorgelesen wird, was auf der Seite steht.
        let line = await PageOrderView.firstLine(of: scanImage(["12", "MIETVERTRAG", "Berger"]))
        XCTAssertEqual(line.uppercased(), "MIETVERTRAG")
        let page = PageOrderView.Page(id: 0, image: list[0].image, line: line)
        XCTAssertTrue(page.spoken(2).hasPrefix(T("order.page", 2)) && page.spoken(2).hasSuffix(line))
    }

    /// Die Auswahl ist schon vor dem Umstellen gesichert. Danach gilt die neue Reihenfolge, und es bleibt ein Papier.
    func testReorderedPagesReplaceTheFirstOrder() async throws {
        let id = UUID(), images = ["ALPHA", "BRAVO"].map { scanImage([$0 + " SEITE"]) }
        XCTAssertTrue(save(images, id: id, stopAfter: 2))
        // Neu sichern scheitert: Die erste Fassung bleibt ganz und erscheint nur einmal.
        XCTAssertFalse(save([images[1], images[0]], id: id, stopAfter: 1))
        XCTAssertEqual(pending().map(\.source.pageCount), [2])
        XCTAssertNil(pending().first?.gap)
        XCTAssertTrue(save([images[1], images[0]], id: id, stopAfter: 2))
        let found = pending()
        XCTAssertEqual(found.map(\.id), [id])
        guard case .images(let saved)? = found.first?.source, let first = saved.first else { return XCTFail("Seiten fehlen") }
        let text = await TextRecognizer.recognize(first)
        XCTAssertTrue(text.uppercased().contains("BRAVO"), text)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: inbox.path), [id.uuidString])
    }

    // MARK: N16

    /// Übernahme nach einer Seite abgebrochen: Es bleibt ein Papier mit allen Seiten.
    func testInterruptedAdoptionStaysOnePaper() throws {
        try fm.createDirectory(at: inbox, withIntermediateDirectories: true)
        for n in 1...3 {
            let data = try XCTUnwrap(scanImage(["ALT \(n)"]).jpegData(compressionQuality: 0.9))
            try data.write(to: inbox.appendingPathComponent("page-00\(n).jpg"))
        }
        var moved = 0
        ScanInbox.adoptOldPages(in: inbox) { from, to in
            guard moved < 1 else { throw Full() }
            try FileManager.default.moveItem(at: from, to: to)
            moved += 1
        }
        let found = pending()
        XCTAssertEqual(found.map(\.source.pageCount), [3])
        XCTAssertEqual(found.first?.gap, ScanInbox.Gap(saved: 3, total: nil))
        XCTAssertEqual(found.first?.gap?.body, T("inbox.gap.unknown.body"), "nicht „verloren“")
    }

    /// iPhone gerade gesperrt: Nichts gilt als verloren, nichts wird gelöscht, und danach ist alles da.
    func testLockedPagesAreNotLost() {
        XCTAssertTrue(save(pages(3), stopAfter: 3))
        XCTAssertTrue(ScanInbox.save(.pdf(linePDF(["PDF"])), in: inbox))
        let locked = ScanInbox.pending(in: inbox) { _ in throw CocoaError(.fileReadNoPermission) }
        XCTAssertTrue(locked.isEmpty)
        // Sperrt es mitten im Laden, ist das auch keine Lücke.
        let half = ScanInbox.pending(in: inbox) { url in
            if url.lastPathComponent == "page-003-of-003.jpg" { throw CocoaError(.fileReadNoPermission) }
            return try Data(contentsOf: url)
        }
        XCTAssertEqual(half.map(\.source.pageCount), [1])
        XCTAssertEqual(pending().map(\.source.pageCount).sorted(), [1, 3])
        XCTAssertTrue(pending().allSatisfy { $0.gap == nil })
    }

    // MARK: N17

    func testMoreWaysToWriteADate() {
        for line in ["Valid until 1 March, 2039", "Valid until 1st March, 2039", "Valid until March the 1st, 2039", "Válido hasta 1 de marzo del 2039",
                     "Gültig bis 1.März 2039", "Date of expiry 01 MAR/MARS/MRZ 2039", "Date of expiry 01 MAR/MARS 39"] {
            XCTAssertEqual(date(line), day(2039, 3, 1), line)
        }
    }

    // MARK: Funde aus den Fotos

    /// „Fristen“: Bis die Fundstelle gefunden ist, steht in der Zeile schon das Papier, kein leeres Blatt. Ohne Fundstelle bleibt es dabei.
    func testDeadlinePreviewIsNeverEmpty() async throws {
        let store = DocStore(root: root)
        let saved = try store.add(doc("Garantie"), pdf: PDFMaker.pdf(from: [scanImage(["GARANTIE", "Gültig bis 14.04.2039"])]))
        let url = store.pdfURL(for: saved)
        var steps: [Bool] = []
        await PageThumbs.preview(for: url, quote: "Gültig bis 14.04.2039", page: 1, isDark: false, isEmpty: true) { _, isSpot in steps.append(isSpot) }
        XCTAssertEqual(steps, [false, true])
        steps = []
        await PageThumbs.preview(for: url, quote: "Gültig bis 14.04.2039", page: 1, isDark: false, isEmpty: true) { _, isSpot in steps.append(isSpot) }
        XCTAssertEqual(steps, [true], "schon gezeichnet: ohne Umweg")
        let missing = await PageThumbs.spot(for: url, quote: "steht nirgends auf dem Papier", page: 1, isDark: false)
        XCTAssertNotNil(missing)
    }

    /// Unter jeder Mappe steht, was an dem Tag geschieht, auch wenn es zwei Zeilen braucht (am gezeichneten Bild gelesen, Französisch).
    func testFolderNamesTheKindOfDeadline() async throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("fr", forKey: AppLang.key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
        }
        let tile = TileDeadline(kind: Deadline.Kind.cancelBy.shortLabel, day: "15 févr")
            .font(.system(size: 15)).foregroundStyle(Color.black)
            .frame(width: 165, alignment: .leading).padding(20).background(Color.white)
        let renderer = ImageRenderer(content: tile)
        renderer.scale = 4
        let image = try XCTUnwrap(renderer.uiImage)
        let text = TextFold.fold(await TextRecognizer.recognize(image))
        XCTAssertTrue(text.contains("resiliable") && text.contains("15"), text)
    }

    // MARK: R1–R5

    private func folder(_ name: String) -> URL { inbox.appendingPathComponent(name) }

    private func words(_ pending: ScanInbox.Pending?) async -> [String] {
        guard case .images(let images)? = pending?.source else { return [] }
        var out: [String] = []
        for image in images { out.append(await TextRecognizer.recognize(image).uppercased()) }
        return out
    }

    /// App-Ende, während die alte Reihenfolge schon halb gelöscht war: Die neue liegt ganz daneben und gilt, ohne Hinweis.
    func testHalfDeletedOldOrderGivesWay() async throws {
        let id = UUID(), images = ["ALPHA", "BRAVO", "CHARLIE"].map { scanImage([$0 + " SEITE"]) }
        for lost in 1...3 {
            ScanInbox.clear(in: inbox)
            XCTAssertTrue(save(images.reversed(), id: id, stopAfter: 3))
            try fm.moveItem(at: folder(id.uuidString), to: folder(id.uuidString + ".3.teil"))
            let other = UUID()
            XCTAssertTrue(save(images, id: other, stopAfter: 3))
            try fm.moveItem(at: folder(other.uuidString), to: folder(id.uuidString))
            for n in 1...lost { try fm.removeItem(at: folder(id.uuidString).appendingPathComponent("page-00\(n)-of-003.jpg")) }
            let found = pending()
            XCTAssertEqual(found.map(\.id), [id], "\(lost) gelöscht")
            XCTAssertNil(found.first?.gap, "\(lost) gelöscht")
            let texts = await words(found.first)
            XCTAssertEqual(texts.count, 3)
            XCTAssertTrue(texts.first?.contains("CHARLIE") ?? false, "\(texts)")
        }
    }

    /// Was schon zum Löschen umbenannt ist, kommt nach einem Abbruch nicht mit Lücke wieder.
    func testDiscardedFolderDoesNotComeBack() throws {
        let id = UUID()
        XCTAssertTrue(save(pages(2), id: id, stopAfter: 2))
        try fm.moveItem(at: folder(id.uuidString), to: folder(id.uuidString + "." + UUID().uuidString + ".weg"))
        XCTAssertTrue(pending().isEmpty)
        XCTAssertTrue(try fm.contentsOfDirectory(atPath: inbox.path).isEmpty, "geräumt")
    }

    func testShortBirthYearIsNoDeadline() {
        for text in ["Date of birth\nDate of expiry\n01 AUG/AOÛT 45\n14 JAN/JAN 33", "Geburtsdatum\nGültig bis\n01.08.45",
                     "Date of birth\nDate de naissance\nDate of expiry\nDate d'expiration\n01 AUG/AOÛT 45\n14 JAN/JAN 33"] {
            XCTAssertNil(date(text), text)
        }
        XCTAssertEqual(date("Date of birth\nDate of expiry\n14.01.2033"), day(2033, 1, 14), "volle Jahreszahl")
        XCTAssertEqual(date("Date of birth 01.02.1980\nDate of expiry\n14 JAN/JAN 33"), day(2033, 1, 14), "Geburtsdatum steht schon da")
    }

    /// „12.08.64“ ist ein Geburtstag und nie der 12.08.2064, „31.12.98“ liegt lange zurück.
    func testShortYearOfLastCenturyIsNotInTheFuture() {
        let now = day(2026, 12, 14)
        XCTAssertTrue(DateScan.scan("geboren am 12.08.64", now: now).isEmpty)
        XCTAssertEqual(DateScan.scan("vertrag vom 31.12.98", now: now).map(\.date), [day(1998, 12, 31)])
        XCTAssertTrue(DateScan.scan("hu 02/64", allowMonthYearShort: true, now: now).isEmpty)
        XCTAssertEqual(DateScan.scan("hu 02/27", allowMonthYearShort: true, now: now).map(\.date), [day(2027, 2, 28)])
        XCTAssertEqual(DateScan.scan("bis 03.03.39", now: now).map(\.date), [day(2039, 3, 3)])
        XCTAssertNil(date("Gültig bis 31.12.98"))
    }

    func testNumberWithUnitIsNoYear() {
        for line in ["Kündbar bis 3. März, 2030 Uhr", "Valable jusqu'au 3 mars, 2040 francs"] { XCTAssertNil(date(line), line) }
        XCTAssertEqual(date("Gültig bis 3. März, 2039 hier"), day(2039, 3, 3))
    }

    /// Neu gescannt bei vollem Speicher, abgelegt und vor dem Räumen beendet: Nach dem Neustart wartet nichts, auch keine PDF des alten Papiers.
    func testReplacedPaperIsForgottenAfterARestart() async throws {
        let store = DocStore(root: root), old = UUID(), new = UUID()
        try store.add(doc("Neu", id: new), pdf: linePDF(["NEU"]))
        try PDFMaker.pdf(from: pages(2)).write(to: store.pdfURL(old))
        XCTAssertFalse(save(pages(5), id: old, stopAfter: 2))
        let full = Intake(dir: inbox) { _, _ in throw Full() }
        full.replacing = old
        await secure(full, pages(5), id: new, store: store)
        let offered = await Recovery.offer(in: DocStore(root: root), dir: inbox)
        XCTAssertNil(offered)
        XCTAssertTrue(DocStore(root: root).orphans.isEmpty)
        XCTAssertEqual(DocStore(root: root).docs.map(\.id), [new])
    }

    /// Vor dem Ablegen beendet, vom neuen Scan ist keine Seite da: Es wartet nur das alte Papier, nicht dasselbe zweimal.
    func testEmptyRescanDoesNotWaitTwice() async {
        let store = DocStore(root: root), old = UUID(), new = UUID()
        XCTAssertFalse(save(pages(3), id: old, stopAfter: 1))
        let full = Intake(dir: inbox) { _, _ in throw Full() }
        full.replacing = old
        await secure(full, pages(3), id: new, store: store)
        let left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertEqual(left.map(\.id), [old])
    }

    /// „Ablegen“ mit geretteten Seiten vermerkt das, bevor die PDF entsteht; danach ist die Zwischenablage leer.
    func testFilingTheRestLeavesItsMarkFirst() async throws {
        let id = UUID(), store = DocStore(root: root), intake = Intake(dir: inbox)
        XCTAssertFalse(save(pages(3), id: id, stopAfter: 2))
        // Ein Verzeichnis, das sich nicht lesen lässt: Das Ablegen scheitert nach dem Vermerk.
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        try Data("kaputt".utf8).write(to: store.indexURL)
        XCTAssertThrowsError(try intake.file(doc("Pass", id: id), pdf: linePDF(["PASS"]), isRest: true, store: DocStore(root: root)))
        XCTAssertEqual(pending().first?.isAccepted, true)
        try fm.removeItem(at: store.indexURL)
        try intake.file(doc("Pass", id: id), pdf: linePDF(["PASS"]), isRest: true, store: store)
        XCTAssertEqual(store.docs.map(\.id), [id])
        let left = await ScanInbox.waiting(filed: [], in: inbox)
        XCTAssertTrue(left.isEmpty)
    }
}

/// Dritte Designrunde 28.12.2026 (E1–E8), gemessen am gezeichneten Bild.
@MainActor
final class ThirdDesignTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
    }

    override func tearDown() async throws { try? FileManager.default.removeItem(at: root) }

    /// Zeichnet eine Ansicht bildschirmfüllend und wartet, bis `isReady` stimmt (höchstens 20 s).
    private func shot(_ view: some View, isDark: Bool = false, until isReady: (UIImage) async -> Bool) async throws -> UIImage {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 2
        window.overrideUserInterfaceStyle = isDark ? .dark : .light
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        defer { window.isHidden = true }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        var image = UIImage()
        for _ in 0..<20 {
            try await Task.sleep(for: .seconds(1))
            image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
                window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
            }
            if await isReady(image) { break }
        }
        return image
    }

    private func read(_ image: UIImage) async -> String { await TextRecognizer.read(pages: [image]).texts.joined(separator: "\n") }

    private func speak(_ code: String) {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set(code, forKey: AppLang.key)
        addTeardownBlock {
            if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
        }
    }

    private func contrast(_ one: Color, _ two: Color, isDark: Bool) -> Double {
        func light(_ color: Color) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)).getRed(&r, green: &g, blue: &b, alpha: &a)
            let parts = [r, g, b].map { v in v <= 0.03928 ? Double(v) / 12.92 : pow((Double(v) + 0.055) / 1.055, 2.4) }
            return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
        }
        let values = [light(one), light(two)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    // MARK: E1

    /// Im Dunkeln: Der Streifen auf dem Papier bleibt hell, der frei stehende ist dunkel.
    func testLensIsLightOnPaperInTheDark() async throws {
        let quote = try XCTUnwrap(DemoPaper.quote(.liability)), data = DemoPaper.pdf(.liability)
        let hit = await QuoteLocator.find(.draft(data), quote: quote, page: 1)
        let found = try XCTUnwrap(hit)
        let width: CGFloat = 240, lens: CGFloat = 258
        for (frame, isPaper) in [(FoundLayout.Frame.page(lens: lens), true), (.line, false)] {
            let layout = FoundLayout.make(found.sheet, line: found.line.size, rows: found.rows, frame: frame, width: width)
            let view = FoundLine(source: .draft(data), quote: quote, frame: frame, width: width)
                .frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.black).ignoresSafeArea()
            /// Rechts neben der Zeile, vor der Klammer.
            func tone(_ image: UIImage) -> Double {
                let top = (image.size.height - (isPaper ? layout.height : layout.lens.height)) / 2
                let y = top + (isPaper ? layout.upper + layout.air : 0) + layout.lens.height / 2
                let x = image.size.width / 2 + layout.lens.width / 2 - 14
                let place = CGRect(x: (x - 2) * 3, y: (y - 2) * 3, width: 12, height: 12)
                guard let part = image.cgImage?.cropping(to: place), let ground = QuoteLocator.ground(of: UIImage(cgImage: part)) else { return 0 }
                return Double(ground.reduce(0, +) / 3)
            }
            let image = try await shot(view, isDark: true) { isPaper ? tone($0) > 0.93 : (0.08...0.3).contains(tone($0)) }
            if isPaper { XCTAssertGreaterThan(tone(image), 0.93) } else { XCTAssertTrue((0.08...0.3).contains(tone(image)), "\(tone(image))") }
        }
    }

    // MARK: E2

    /// Dieselbe Handlung heißt in „Fristen“ wie auf dem Papier, und die Rechnung steht dort nicht doppelt.
    func testNextDeadlineSaysWhatItDoes() async throws {
        speak("de")
        let end = Calendar.current.date(byAdding: .day, value: 150, to: .now) ?? .now
        let line = "Kündigungsfrist 3 Monate zum " + end.numeric
        let deadline = try XCTUnwrap(DeadlineFinder.find(pages: [line])?.deadline)
        XCTAssertEqual(deadline.kind.doneButton, deadline.kind.doneTitle)
        let sum = try XCTUnwrap(deadline.reckoning?.sum())
        let store = DocStore(root: root)
        try store.add(Doc(title: "Hausrat", kind: .contents, folder: .insurance, pageCount: 1, pageTexts: [line], deadline: deadline), pdf: linePDF([line]))
        var text = ""
        _ = try await shot(DeadlinesView().environment(store).environment(AppNav())) { image in
            text = await self.read(image)
            return text.contains("3 Monate zum")
        }
        XCTAssertTrue(text.contains(T("deadline.setCancelled")), text)
        XCTAssertFalse(text.contains(sum.replacingOccurrences(of: "\u{00A0}", with: " ")), text)
    }

    /// Text und Knopf stehen nur nebeneinander, wenn kein Wort getrennt wird; sonst rückt der Knopf darunter.
    func testStepBreaksBeforeWordsDo() {
        let title = "Als gekündigt markieren"
        XCTAssertTrue(Typo.fits("Erinnerung am 18. Januar", beside: title, width: 362))
        XCTAssertFalse(Typo.fits("Erinnerung am 18. Januar", beside: title, width: 240))
    }

    // MARK: E3

    /// Die feste Bedingung am Kaufknopf nennt beim Abo in jeder Sprache Betrag, Zeitraum und Verlängerung.
    func testConditionNamesAmountPeriodAndRenewal() {
        let words: [String: [String]] = [
            "de": ["verlängert", "jahr"], "en": ["renews", "year"], "fr": ["renouvelé", "année"], "es": ["renueva", "año"],
            "it": ["rinnova", "anno"], "pt": ["renova", "anos"], "nl": ["verlengd", "jaar"], "pl": ["odnawia", "roku"]
        ]
        for (code, needed) in words {
            speak(code)
            let text: String = AccessOffer(kind: .yearly, price: "9,99 €").condition
            XCTAssertTrue(text.contains("9,99 €"), code)
            for word in needed { XCTAssertTrue(text.lowercased().contains(word), "\(code): \(word)") }
            XCTAssertFalse(AccessOffer(kind: .lifetime, price: "19,99 €").condition.lowercased().contains(needed[0]), code)
        }
        speak("de")
    }

    /// Auswahlkreise gibt es nur, wo danach ein Knopf bestätigt: Bezahlseite und „Für wen“ in der Notfallmappe.
    func testCirclesOnlyWhereAButtonConfirms() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views")
        let files = try FileManager.default.contentsOfDirectory(at: views, includingPropertiesForKeys: nil)
        let used = try files.filter { try String(contentsOf: $0, encoding: .utf8).contains("RadioMark(") }.map(\.lastPathComponent).sorted()
        XCTAssertEqual(used, ["EmergencyView.swift", "FullAccessView.swift"])
    }

    // MARK: E4

    /// Wozu die Mappe da ist, welche Papiere fehlen und wie viele Seiten es sind, steht da, ohne etwas anzutippen.
    func testBinderNamesWhatIsMissing() async throws {
        speak("de")
        let store = DocStore(root: root)
        try store.add(Doc(title: "Personalausweis Jana", kind: .idCard, folder: .ids, pageCount: 1, pageTexts: ["x"]), pdf: linePDF(["AUSWEIS"]))
        let missing = store.missingKinds(in: EmergencyBinder.Recipient.family.folders)
        var text = ""
        _ = try await shot(EmergencyView().environment(store).environment(AppRecipe.core()).environment(AppNav())) { image in
            text = await self.read(image)
            return text.contains("Familie")
        }
        XCTAssertTrue(text.contains("für Ihre Familie"), text)
        XCTAssertTrue(text.contains("Familie, "), text)
        let first = try XCTUnwrap(missing.first?.title)
        XCTAssertTrue(text.contains(first), first + " fehlt in: " + text)
    }

    /// Mit vier Seiten daneben ist das Titelblatt fast halb so breit wie der Bildschirm.
    func testCoverIsLargeEnough() {
        let fit = PageFit.make(4, total: 353, widest: (353 * 0.476).rounded())
        XCTAssertEqual(fit.cover, 168, accuracy: 1)
        XCTAssertEqual(fit.columns, 2)
        XCTAssertEqual(fit.rows, 2)
    }

    // MARK: E5

    func testHandlesAreVisibleAndOrderIsKept() {
        XCTAssertGreaterThanOrEqual(contrast(Palette.sub, Palette.paper, isDark: false), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(Palette.sub, Palette.paper, isDark: true), 4.5)
        let list = PageOrderView.numbered((1...3).map { scanImage(["SEITE \($0)"]) })
        XCTAssertEqual(PageOrderView.ordered(list, by: [2, 0, 1]).map(\.id), [2, 0, 1])
        XCTAssertEqual(PageOrderView.ordered(list, by: [2, 0]).map(\.id), [2, 0, 1], "keine Seite geht verloren")
    }

    // MARK: E6

    /// Die rote Zeile nennt das Papier; auch bei langem Namen bleibt ihr Ende.
    func testMissingLineNamesThePaper() throws {
        func paper(_ title: String) -> Doc { Doc(title: title, kind: .carInsurance, folder: .car, pageCount: 1, pageTexts: ["x"]) }
        inEveryLanguage { code in
            let one = MissingLine.text([paper("Kfz-Versicherung, Tarno")])
            XCTAssertTrue(one.hasPrefix("Kfz-Versicherung"), code + ": " + one)
            XCTAssertFalse(one.contains("Tarno") || one.contains("%"), code + ": " + one)
            let two = MissingLine.text([paper("A"), paper("B")])
            XCTAssertTrue(two.hasPrefix(T("me.papers", count: 2)), code + ": " + two)
            let end = one.dropFirst("Kfz-Versicherung".count)
            let long = MissingLine.text([paper(String(repeating: "Lang", count: 20))])
            XCTAssertTrue(long.hasSuffix(end) && long.count < 60, code + ": " + long)
        }
        XCTAssertGreaterThanOrEqual(contrast(Palette.warn, Palette.paper, isDark: false), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(Palette.warn, Palette.paper, isDark: true), 4.5)
    }

    // MARK: E7

    /// Die Restzeit steht auf dem Start in jeder Sprache da, auch neben einem langen Namen.
    func testTimeLeftIsAlwaysThere() async throws {
        let store = DocStore(root: root)
        let date = Calendar.current.date(byAdding: .day, value: 38, to: .now) ?? .now
        let deadline = Deadline(kind: .cancelBy, date: date, certainty: .manual)
        for code in AppLang.codes {
            speak(code)
            let doc = Doc(title: "Assurance habitation", kind: .contents, folder: .insurance, pageCount: 1, pageTexts: ["x"], deadline: deadline)
            let head = DeadlineHead(doc: doc, deadline: deadline, today: .now, hasTimeLeft: true, isCompact: true, size: 60)
                .environment(store).frame(width: 335, alignment: .leading).padding(20).background(Color.white)
            let renderer = ImageRenderer(content: head)
            renderer.scale = 3
            let image = try XCTUnwrap(renderer.uiImage)
            let text = TextFold.fold(await read(image))
            let word = try XCTUnwrap(timeLeftText(38).split(separator: " ").max { $0.count < $1.count })
            XCTAssertTrue(text.contains(TextFold.fold(String(word))), code + ": " + word + " fehlt in: " + text)
        }
    }

    // MARK: E8

    /// Eine schon gezeichnete Seite steht sofort da; der Stapel nach dem Ablegen kennt das Papier darunter.
    func testDrawnPagesAreThereAtOnce() async throws {
        let store = DocStore(root: root)
        let saved = try store.add(Doc(title: "A", kind: .other, folder: .home, pageCount: 1, pageTexts: ["x"]), pdf: linePDF(["A"]))
        let source = PaperSource.file(store.pdfURL(for: saved))
        XCTAssertNil(PageThumbs.known(source, pixels: 760))
        _ = await PageThumbs.page(for: source, pixels: 760)
        XCTAssertNotNil(PageThumbs.known(source, pixels: 760))
        XCTAssertEqual(store.newest(except: UUID())?.id, saved.id)
        XCTAssertNil(store.newest(except: saved.id))
    }

    /// Nach dem Ablegen ist das Papier vom ersten Bild an zu sehen, nicht erst, wenn die Fundstelle gefunden ist.
    func testPaperIsNeverBlankWhileSearching() async throws {
        let page = scanImage(["VERSICHERUNGSSCHEIN"])
        let view = FoundLine(source: .draft(linePDF(["Gültig bis 14.04.2039"])), quote: "Gültig bis 14.04.2039", frame: .page(lens: 258), width: 240, waiting: page)
        let renderer = ImageRenderer(content: view.padding(20).background(Color.white))
        renderer.scale = 4
        let text = await read(try XCTUnwrap(renderer.uiImage))
        XCTAssertTrue(text.uppercased().contains("VERSICHERUNG"), text)
    }
}

/// Kalender außerhalb Gregorianisch, Person entfernen mit Rückgängig, begonnene Eingaben.
final class TopPassTests: XCTestCase {
    func testDatesStayGregorianOnIslamicPhone() {
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = .current
        XCTAssertEqual(AppLang.calendar(device: islamic).identifier, .gregorian)
        XCTAssertEqual(AppLang.calendar(device: islamic).timeZone, islamic.timeZone)
        XCTAssertTrue(day(2027, 9, 30).text(.dateTime.year(), device: islamic).contains("2027"))
    }

    @MainActor
    func testRemovedPersonComesBackWithPapers() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = DocStore(root: root, inbox: root.appendingPathComponent("inbox", isDirectory: true))
        store.addPerson("Jana")
        store.addPerson("Tobias")
        let jana = try XCTUnwrap(store.people.first)
        let paper = try store.add(Doc(title: "Pass", kind: .passport, folder: .ids, personID: jana.id, pageCount: 1, pageTexts: []),
                                  pdf: linePDF(["Pass"]))
        let removed = try XCTUnwrap(store.removePerson(jana))
        XCTAssertNil(store.docs.first { $0.id == paper.id }?.personID)
        XCTAssertTrue(store.restorePerson(removed))
        XCTAssertEqual(store.people.map(\.name), ["Jana", "Tobias"])
        XCTAssertEqual(store.docs.first { $0.id == paper.id }?.personID, jana.id)
    }

    func testDeadlineSheetKnowsUnsavedChanges() {
        let start = Deadline(kind: .expires, date: day(2027, 5, 1), certainty: .manual, leadDays: 90, remind: true)
        XCTAssertFalse(Deadline.isDraftChanged(from: start, kind: .expires, date: nineOClock(2027, 5, 1), leadDays: 90, remind: true))
        XCTAssertTrue(Deadline.isDraftChanged(from: start, kind: .expires, date: day(2027, 5, 2), leadDays: 90, remind: true))
        XCTAssertTrue(Deadline.isDraftChanged(from: start, kind: .expires, date: day(2027, 5, 1), leadDays: 28, remind: true))
    }
}
