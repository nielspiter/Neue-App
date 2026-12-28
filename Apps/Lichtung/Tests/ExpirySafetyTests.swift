import UIKit
import XCTest
@testable import Lichtung

/// Lichtung-P1: „Sicher weg“ darf nie falsch sein. Beispiel-Screenshots als Text und als gezeichnetes Bild durch Apples Texterkennung.
final class ExpirySafetyTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Vienna")!; return c }()
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }
    private func eval(_ text: String, _ captured: Date) -> ExpiryFinding? { ExpiryParser.evaluate(text: text, captured: captured, calendar: cal) }

    struct Sample { let text: String; let y: Int; let m: Int; let d: Int }

    /// Abgelaufen, das Datum muss gelesen werden. Ob es auch „sicher“ heißt, prüfen `sure` und `GegenbeispieleTests`: seit dem dritten
    /// Durchgang gilt das nur noch für Bordkarten und Sitzplatz-Tickets, die die App vollständig versteht.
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

    /// Gegenbeispiele des Nachprüfers und selbst gesuchte (22.12.2026): Es gilt noch etwas, was ein einfacher Blick auf das erste
    /// Datum übersieht. Keines davon darf vorausgewählt werden, auch nicht lange danach.
    static let stillValid: [String] = [
        // Hin und zurück
        "Zugticket\nHinfahrt 18.10.2026\nRückfahrt 25.10.2026\n€ 59,80",
        "Zugticket\nHinfahrt 18.10.26\nRückfahrt 25.10.26 € 59,80",
        "Bahnticket\nHin- und Rückfahrt\nHinfahrt 18.10.2026",
        "Billet train\nDépart 18/10/2026\nAller-retour",
        "Boarding pass\nFlight LX 40\nDeparture 18 October 2026\nTrip 1 of 2",
        // Amerikanisch oder europäisch
        "Concert ticket\nDoors 10/12/2026", "Concert ticket\nDoors 10.12.2026", "Concert ticket\nDoors 10-12-2026",
        // Mehrere Tage, mehrere Fahrten
        "Festival Ticket\nEinlass 18.10.2026\n3-Tages-Ticket", "Ticket gültig ab 18.10.2026\n6 Tage", "Parkticket\nBeginn 18.10.2026\n72 h",
        "Hotel\nReservierung\nAnreise 18.10.2026\n5 Nächte", "10er-Karte\nEintrittskarte\nEinlass 18.10.2026",
        "Wochenkarte Ticket\nBeginn 18.10.2026", "Theater Saison 2026/27\nEintrittskarte Vorstellung 18.10.2026",
        // Verlegt, abgesagt, zweites Datum in anderer Schreibweise
        "Konzert\nEinlass 18.10.2026\nverschoben, neuer Termin folgt", "Konzert\nEinlass 18.10.2026\nabgesagt, Erstattung läuft",
        "Museum Ticket\nEinlass 18.10.2026\nZusatztermin 25/10", "Train ticket\nDeparture 25 Oct 27",
        // Gutscheine: Geldwert, zwei Fristen, Monat ohne Tag
        "Gutschein 50 €\nGuthaben gültig bis 31.10.2026", "Gutschein\ngültig bis 31.10.2026\ngültig bis 12/2026",
        "Gutschein\ngültig bis 31.10.2026\ngültig bis 1212026", "Gift card\nValid until 31 October 2026",
        // „ab“ ist keine Frist
        "Paketshop\nAbholcode 418-22\nabholbereit ab 18.10.2026",
        // Erinnerung an einen alten Termin, kein Ticket
        "Flug nach Wien\n8. März 2014 war der Flug",
    ]

    func testStillValidIsNeverSure() {
        for text in Self.stillValid {
            XCTAssertNotEqual(eval(text, day(2026, 10, 1))?.isSure, true, text)
        }
    }

    /// Beispiel a der Nachprüfung: Der Preis in der nächsten Zeile darf das Rückfahrt-Datum nicht verdrängen.
    func testReturnDateSurvivesPriceInNextLine() {
        let f = eval("Zugticket\nHinfahrt 18.10.2026\nRückfahrt 25.10.2026\n€ 59,80", day(2026, 10, 1))
        XCTAssertEqual(f?.expiresOn, day(2026, 10, 25))
        XCTAssertFalse(f!.isExpired(now: day(2026, 10, 19), calendar: cal))
        XCTAssertFalse(f!.isSure)
        // Auch ohne Preis: zwei Tage sind nie sicher, aber der spätere zählt.
        let plain = eval("Zugticket\nHinfahrt 18.10.2026\nRückfahrt 25.10.2026", day(2026, 10, 1))
        XCTAssertEqual(plain?.expiresOn, day(2026, 10, 25))
        XCTAssertEqual(plain?.isSure, false)
    }

    /// Beispiel b: 04/03/2027 kann der 3. April sein.
    func testUSDateWithoutKnownWordUsesLaterDay() {
        let f = eval("Concert ticket\nDoors 04/03/2027", day(2027, 1, 10))
        XCTAssertEqual(f?.expiresOn, day(2027, 4, 3))
        XCTAssertFalse(f!.isSure)
    }

    /// Gezeigt wird das Datum, das im Bild steht; die 7 Tage Puffer bleiben im Hintergrund (Fehler 10).
    func testParcelShowsDateFromImage() {
        let f = eval("Paketshop Kirchengasse\nAbholcode 418-22\nabholbereit bis 20.11.2026", day(2026, 11, 12))
        XCTAssertEqual(f?.readDate, day(2026, 11, 20))
        XCTAssertEqual(f?.expiresOn, day(2026, 11, 27))
        let item = LibItem(id: "p", bytes: 1, date: nil, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1, isScreenshot: true)
        // Angezeigt wird in der Zeitzone des Geräts, darum hier mit dessen Kalender.
        let read = DemoLibrary.date(2026, 11, 20), buffered = DemoLibrary.date(2026, 11, 27)
        let shot = ExpiredShot(item: item, kind: .parcelCode, expiresOn: buffered, dateFromText: true, confidence: 0.9, headline: "", readDate: read)
        XCTAssertTrue(shot.reasonText.contains(Fmt.dayMonth(read)), shot.reasonText)
        XCTAssertFalse(shot.reasonText.contains(Fmt.dayMonth(buffered)), shot.reasonText)
    }

    func testClearlyExpiredSamples() {
        for s in Self.expired {
            let captured = cal.date(byAdding: .day, value: -10, to: day(s.y, s.m, s.d))!
            let f = eval(s.text, captured)
            XCTAssertEqual(f?.expiresOn, day(s.y, s.m, s.d), s.text)
            if let kind = f?.kind, [ScreenshotKind.voucher, .parcelCode, .reservation].contains(kind) { XCTAssertEqual(f?.isSure, false, s.text) }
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

    /// Von Anfang bis Ende: gezeichneter Screenshot → Apples Texterkennung → Ablauf. SOLL V1: ≥ 80 % Datum richtig, 0 falsch sicher.
    /// Im Simulator dauert ein Bild rund 15 Sekunden (28.12.2026: 146 Bilder, 36 Minuten), darum hier sechs: feste Grenzfälle und eines mit
    /// festem Startwert. Alle Sätze prüfen die Tests darüber als Text. Alle Bilder: `TEST_RUNNER_LICHTUNG_ALLE_BILDER=1 xcodebuild test …`.
    func testDrawnScreenshotsThroughTextRecognition() throws {
        let counter = Self.traps + Self.stillValid + GegenbeispieleTests.reviewer + GegenbeispieleTests.own.sorted { $0.key < $1.key }.flatMap(\.value)
        let isFull = ProcessInfo.processInfo.environment["LICHTUNG_ALLE_BILDER"] != nil
        // Deutsch und Englisch, Datum in Ziffern und in Worten.
        let expired = isFull ? Self.expired : Array(Self.expired.prefix(2))
        // Ein Ticket mit Ziffern, eines mit Monatsnamen.
        let clear = isFull ? GegenbeispieleTests.clear : [GegenbeispieleTests.clear[2], GegenbeispieleTests.clear[4]]
        // Hin- und Rückfahrt mit Preis, dazu ein ausgelostes Gegenbeispiel.
        let mustStay = isFull ? counter : [Self.stillValid[0], counter[Self.drawnPick(of: counter.count, seed: 20_261_228)]]

        var wrong: [String] = []
        for (i, s) in expired.enumerated() {
            let captured = cal.date(byAdding: .day, value: -10, to: day(s.y, s.m, s.d))!
            let text = LibraryScanner.recognizeText(draw(s.text)) ?? ""
            if i == 0, !text.lowercased().contains("bordkarte") { return XCTFail("Texterkennung liefert im Simulator nichts") }
            if eval(text, captured)?.expiresOn != day(s.y, s.m, s.d) { wrong.append(text) }
        }
        XCTAssertGreaterThanOrEqual(Double(expired.count - wrong.count) / Double(expired.count), 0.8, "Nicht erkannt: \(wrong)")
        // Klare Tickets sollen auch nach der Texterkennung noch erkannt werden, sonst wäre „sicher vorbei“ immer leer.
        let sure = clear.filter { eval(LibraryScanner.recognizeText(draw($0)) ?? "", day(2026, 10, 1))?.isSure == true }
        XCTAssertGreaterThanOrEqual(sure.count, clear.count / 2, "Nur erkannt: \(sure)")
        for sample in mustStay {
            let text = LibraryScanner.recognizeText(draw(sample)) ?? ""
            XCTAssertFalse(text.isEmpty, "Nichts gelesen: \(sample)")
            for captured in [day(2026, 9, 28), day(2026, 10, 1)] { XCTAssertNotEqual(eval(text, captured)?.isSure, true, "Falsch sicher: \(text)") }
        }
    }

    /// Fester Startwert statt `random`: Jeder Lauf zeichnet dasselbe Bild.
    static func drawnPick(of count: Int, seed: UInt64) -> Int {
        var z = seed &+ 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return Int((z ^ (z >> 31)) % UInt64(count))
    }

    private func draw(_ text: String) -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 1000, height: 1100)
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
