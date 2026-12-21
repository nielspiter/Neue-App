import UIKit
import XCTest
@testable import Lichtung

/// Lichtung-P1: „Sicher weg“ darf nie falsch sein. Beispiel-Screenshots als Text und als gezeichnetes Bild durch Apples Texterkennung.
final class ExpirySafetyTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Vienna")!; return c }()
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }
    private func eval(_ text: String, _ captured: Date) -> ExpiryFinding? { ExpiryParser.evaluate(text: text, captured: captured, calendar: cal) }

    struct Sample { let text: String; let y: Int; let m: Int; let d: Int }

    /// Wirklich abgelaufen und eindeutig: Datum steht bei Flug, Einlass, „gültig bis“ …
    static let expired: [Sample] = [
        Sample(text: "Bordkarte\nFlug OS 231\nVIE nach BER\n03.11.2026\nGate C36", y: 2026, m: 11, d: 3),
        Sample(text: "Boarding pass\nFlight BA 117\nDeparture 3 November 2026\nSeat 14A", y: 2026, m: 11, d: 3),
        Sample(text: "Carte d'embarquement\nVol AF 1234\nDépart 05/03/2026 14:20", y: 2026, m: 3, d: 5),
        Sample(text: "Tarjeta de embarque\nVuelo IB 3204\nSalida 3 noviembre 2026", y: 2026, m: 11, d: 3),
        Sample(text: "Stadthalle Wien\nKonzert\nEinlass 12.05.2026 19:00\nReihe 7", y: 2026, m: 5, d: 12),
        Sample(text: "Admission ticket\nDoors open May 12, 2026\nSeat 22", y: 2026, m: 5, d: 12),
        Sample(text: "Billet concert\nle 3 mars 2026\nOuverture 20h", y: 2026, m: 3, d: 3),
        Sample(text: "Museum Eintrittskarte\n22.08.2026\n2 Erwachsene", y: 2026, m: 8, d: 22),
        Sample(text: "Packstation 105\nAbholcode 4471\nLagerfrist bis 12.10.2026", y: 2026, m: 10, d: 19),
        Sample(text: "Paketshop Kirchengasse\nAbholcode 418-22\nabholbereit bis 20.11.2026", y: 2026, m: 11, d: 27),
        Sample(text: "Gutschein Buchhandlung\n20 % Rabatt\neinlösbar bis 31.10.2026", y: 2026, m: 10, d: 31),
        Sample(text: "Voucher 15 off\nValid until 31 October 2026", y: 2026, m: 10, d: 31),
        Sample(text: "Hotel Bergen\nReservierung\nAnreise 04.11.2026\nAbreise 06.11.2026", y: 2026, m: 11, d: 6),
        Sample(text: "Fahrkarte Wien Graz\nHinfahrt 18.10.2026\nZugbindung", y: 2026, m: 10, d: 18),
    ]

    /// Fallen: Preise, Kaufdaten, Versionen, Werbung, Wörter mitten im Wort. Davon darf keine als sicher gelten.
    static let traps: [String] = [
        "Konzertkarte\nPreis 12.10 EUR", "Konzertkarte Preis 12.10. EUR", "Ticket 1.10 CHF", "Ticket\n1 Mail",
        "Konzert Stadthalle\nBuchungsdatum 01.10.2026\nBestellnummer 4711",
        "Ticket gekauft am 01.10.2026", "Order placed 3 October 2026\nTicket confirmation",
        "Rechnung Ticket\nTotal 12.10.2026 € 45,00", "iOS 17.1. ist da\nTicket öffnen",
        "Gutschein\nAngebot vom 01.10.2026", "Support-Ticket 8812\nerstellt am 03.10.2026",
        "Flight status\nUpdated 3 Oct 2026", "3 out of 5 tickets left\nonly 1 may be used",
        "Boarding pass\nDate 12/10/2026",
    ]

    func testClearlyExpiredSamples() {
        for s in Self.expired {
            let captured = cal.date(byAdding: .day, value: -10, to: day(s.y, s.m, s.d))!
            let f = eval(s.text, captured)
            XCTAssertEqual(f?.expiresOn, day(s.y, s.m, s.d), s.text)
            XCTAssertEqual(f?.isSure, true, s.text)
        }
    }

    func testPricesPurchaseDatesAndVersionsAreNeverSure() {
        for text in Self.traps {
            XCTAssertNotEqual(eval(text, day(2026, 9, 28))?.isSure, true, text)
        }
    }

    func testPriceIsNoDate() {
        XCTAssertTrue(ExpiryParser.dates(in: "Konzertkarte Preis 12.10 EUR", captured: day(2026, 9, 1), calendar: cal).isEmpty)
        XCTAssertTrue(ExpiryParser.dates(in: "Ticket 1.10 CHF", captured: day(2026, 9, 1), calendar: cal).isEmpty)
        XCTAssertTrue(ExpiryParser.dates(in: "1 Mail", captured: day(2026, 9, 1), calendar: cal).isEmpty)
        XCTAssertEqual(ExpiryParser.dates(in: "Termin am 3. Mai", captured: day(2026, 4, 1), calendar: cal), [day(2026, 5, 3)])
    }

    func testKeywordsNeedWordBoundaries() {
        XCTAssertEqual(ExpiryParser.classify("We investigate and navigate"), .other)
        XCTAssertEqual(ExpiryParser.classify("Potpourri"), .other)
        XCTAssertEqual(ExpiryParser.classify("Gate C36"), .boardingPass)
        XCTAssertEqual(ExpiryParser.classify("Konzertticket"), .ticket)
    }

    /// Nur ein Kaufdatum: Es gilt die vorsichtige Faustregel, nichts wird vorausgewählt.
    func testPurchaseDateOnlyFallsBackToEstimate() {
        let f = eval("Konzert Stadthalle\nGekauft am 01.10.2026", day(2026, 10, 1))
        XCTAssertEqual(f?.dateFromText, false)
        XCTAssertEqual(f?.isSure, false)
    }

    /// Der spätere Termin zählt, das Kaufdatum nicht.
    func testLaterEventWins() {
        let f = eval("Konzert\nGekauft am 01.10.2026\nEinlass 12.05.2027 19:00", day(2026, 10, 1))
        XCTAssertEqual(f?.expiresOn, day(2027, 5, 12))
        XCTAssertFalse(f!.isExpired(now: day(2026, 12, 22), calendar: cal))
    }

    func testAmbiguousUSDateUsesLaterDayAndIsNotSure() {
        let f = eval("Boarding pass\nFlight BA 117\nDate 12/10/2026", day(2026, 10, 1))
        XCTAssertEqual(f?.expiresOn, day(2026, 12, 10))
        XCTAssertEqual(f?.isSure, false)
    }

    /// Von Anfang bis Ende: gezeichneter Screenshot → Apples Texterkennung → Ablauf. SOLL V1: ≥ 80 % richtig, 0 falsch sicher.
    func testDrawnScreenshotsThroughTextRecognition() throws {
        guard let probe = LibraryScanner.recognizeText(draw("Bordkarte Wien")), probe.lowercased().contains("bordkarte") else {
            return XCTFail("Texterkennung liefert im Simulator nichts")
        }
        var right = 0
        var wrong: [String] = []
        for s in Self.expired {
            let captured = cal.date(byAdding: .day, value: -10, to: day(s.y, s.m, s.d))!
            let text = LibraryScanner.recognizeText(draw(s.text)) ?? ""
            let f = eval(text, captured)
            if f?.expiresOn == day(s.y, s.m, s.d), f?.isSure == true { right += 1 } else { wrong.append(text) }
        }
        XCTAssertGreaterThanOrEqual(Double(right) / Double(Self.expired.count), 0.8, "Nicht erkannt: \(wrong)")
        for trap in Self.traps {
            let text = LibraryScanner.recognizeText(draw(trap)) ?? ""
            XCTAssertNotEqual(eval(text, day(2026, 9, 28))?.isSure, true, "Falsch sicher: \(text)")
        }
    }

    private func draw(_ text: String) -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 1000, height: 900)
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            var y: CGFloat = 60
            for line in text.split(separator: "\n") {
                (String(line) as NSString).draw(at: CGPoint(x: 60, y: y), withAttributes: [
                    .font: UIFont.systemFont(ofSize: 54, weight: .medium), .foregroundColor: UIColor.black,
                ])
                y += 110
            }
        }.cgImage!
    }
}
