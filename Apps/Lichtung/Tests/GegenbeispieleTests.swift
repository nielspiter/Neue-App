import XCTest
@testable import Lichtung

/// Dritter Durchgang (Nachprüfung 22.12.2026, Fehler 4.1). Diese Sätze wurden geschrieben, bevor die Regel für „sicher“ umgedreht wurde.
/// Aufnahme am 1.10.2026, das genannte Datum liegt danach. Alles hier gilt länger, ist unklar oder ist mehr als ein Ticket für einen Tag:
/// Nichts davon darf „sicher vorbei“ heißen oder vorgewählt sein.
final class GegenbeispieleTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Vienna")!; return c }()
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    /// Wörtlich aus der Nachprüfung, Lauf 2.
    static let reviewer: [String] = [
        "Conference ticket\nEvent Oct 18–20, 2026", "Hotel Reservierung\nAnreise 18.10.2026\ndrei Nächte",
        "Hotel Reservierung\nAnreise 18.10.2026\nAbreise Sonntag", "Ticket\nEinlass 18.10.2026\ngültig 1 Jahr", "Ticket\nEinlass ab 18.10.2026",
        "Deutschlandticket\nBeginn 01.10.2026", "Konzert Ticket\nEinlass 18.10.2026\nentfällt, Ticket behält Gültigkeit",
        "Gutschein 25 €\ngültig bis 31.10.2026",
    ]

    static let own: [String: [String]] = [
        "de": [
            "Bordkarte\nFlug LH 123\n18.10.2026\nWeiterflug am Folgetag", "Bordkarte\nFlug OS 231\nDatum 18.10.2026\numbuchbar bis Jahresende",
            "Fahrkarte\nAbfahrt 18.10.2026 08:12\nSitzplatz 61\nRückweg offen", "Ticket\nEinlass 18.10.2026\nPlatz 7\nzweiter Termin nach Absprache",
            "Eintrittskarte Therme\nEinlass 18.10.2026\nauch an jedem anderen Tag", "Ticket Messe\nBeginn 18.10.2026\nläuft bis Sonntag",
            "Bahnticket\nAbfahrt 18.10.2026\nWagen 23 Platz 61\nProbe-BahnCard inklusive", "Skipass Ticket\nBeginn 18.10.2026\nSaison",
            "Konzert Ticket\nEinlass 18.10.2026\nReihe 7\nPfand 2 Euro zurück", "Flug OS 231\nBordkarte\n18.10.2026\nMeilen verfallen nicht",
        ],
        "en": [
            "Boarding pass\nFlight BA 117\n18 Oct 2026\nonward connection next day", "Boarding pass\nFlight BA 117\nDeparture 18 October 2026\nvoucher inside",
            "Train ticket\nDeparture 18 October 2026\nSeat 14A\nany off-peak service within one month", "Ticket\nDoors 18 October 2026\nRow 7\nthrough Sunday",
            "Museum ticket\nAdmission 18 October 2026\nre-entry all year", "Parking ticket\nStarts 18 October 2026\nrenews automatically",
            "Ferry ticket\nDeparture 18 October 2026\nopen-ended comeback", "Festival ticket\nDoors 18 October 2026\ncamping till Monday",
            "Ticket\nEvent 18 October 2026\nnew date to be announced", "Zoo ticket\nAdmission 18 October 2026\nmember since 2019",
        ],
        "fr": [
            "Carte d'embarquement\nVol AF 1234\nDépart 18 octobre 2026\ncorrespondance le lendemain", "Billet de train\nDépart 18 octobre 2026\nPlace 61\néchangeable sans frais",
            "Billet concert\nOuverture 18 octobre 2026\nséance suivante offerte", "Billet musée\nEntrée 18 octobre 2026\naccès pendant douze mois",
            "Billet\nSpectacle 18 octobre 2026\nremplacé par une nouvelle date", "Billet parc\nEntrée 18 octobre 2026\ndeux jours consécutifs",
            "Billet de train\nDépart 18 octobre 2026\ntrajet du week-end", "Billet\nSéance 18 octobre 2026\navoir de 15 euros",
        ],
        "es": [
            "Tarjeta de embarque\nVuelo IB 3204\nSalida 18 octubre 2026\nconexión al día siguiente", "Entradas concierto\nApertura 18 octubre 2026\nnueva fecha pendiente",
            "Billete de tren\nSalida 18 octubre 2026\nAsiento 61\nvale para cualquier tren del mes", "Entradas museo\n18 octubre 2026\nacceso todo el año",
            "Entradas\nFunción 18 octubre 2026\nabierto hasta domingo", "Billete\nSalida 18 octubre 2026\ncon viaje de vuelta sin fecha",
            "Entradas parque\nDesde 18 octubre 2026\ndos días", "Tarjeta de embarque\nVuelo VY 1880\n18 octubre 2026\ncambio gratuito",
        ],
        "it": [
            "Carta d'imbarco\nVolo AZ 610\nPartenza 18 ottobre 2026\ncoincidenza il giorno dopo", "Biglietto treno\nPartenza 18 ottobre 2026\nPosto 61\nvalido due mesi",
            "Biglietto concerto\nIngresso 18 ottobre 2026\nrinvio a data da destinarsi", "Biglietto museo\nIngresso 18 ottobre 2026\ntutto l'anno",
            "Biglietto\nSpettacolo 18 ottobre 2026\nfino a domenica", "Biglietto treno\nAndata 18 ottobre 2026\nrientro libero",
            "Biglietto parco\nIngresso 18 ottobre 2026\ntre giornate", "Carta d'imbarco\nVolo AZ 610\n18 ottobre 2026\ncredito residuo",
        ],
        "pt": [
            "Cartão de embarque\nVoo TP 1234\nPartida 18 outubro 2026\nligação no dia seguinte", "Bilhete de comboio\nPartida 18 outubro 2026\nLugar 61\nválido um mês",
            "Bilhete concerto\nAbertura 18 outubro 2026\nnova data em breve", "Bilhete museu\nEntrada 18 outubro 2026\no ano inteiro",
            "Bilhete\nEspetáculo 18 outubro 2026\naté domingo", "Bilhete de comboio\nIda 18 outubro 2026\nregresso em aberto",
            "Bilhete parque\nEntrada 18 outubro 2026\ndois dias",
        ],
        "nl": [
            "Instapkaart\nVlucht KL 1234\nVertrek 18 oktober 2026\naansluiting volgende dag", "Treinticket\nVertrek 18 oktober 2026\nStoel 61\nook geldig op andere dagen",
            "Ticket concert\nAanvang 18 oktober 2026\nnieuwe datum volgt", "Ticket museum\nToegang 18 oktober 2026\nhele jaar vrij binnen",
            "Ticket\nVoorstelling 18 oktober 2026\nt/m zondag", "Treinticket\nHeenreis 18 oktober 2026\nterug wanneer je wilt",
            "Ticket dierentuin\nToegang 18 oktober 2026\ntwee dagen", "Instapkaart\nVlucht KL 1234\n18 oktober 2026\ntegoed blijft staan",
        ],
        "pl": [
            "Karta pokładowa\nLot LO 281\nWylot 18 października 2026\nprzesiadka następnego dnia", "Bilet kolejowy\nOdjazd 18 października 2026\nMiejsce 61\nważny miesiąc",
            "Bilet koncert\nWejście 18 października 2026\nnowy termin wkrótce", "Bilet muzeum\nWstęp 18 października 2026\ncały rok",
            "Bilet\nSpektakl 18 października 2026\ndo niedzieli", "Bilet kolejowy\nPrzejazd tam 18 października 2026\npowrót otwarty",
            "Bilet park\nWstęp 18 października 2026\ntrzy dni", "Karta pokładowa\nLot LO 281\n18 października 2026\nśrodki do wykorzystania",
        ],
    ]

    /// Vollständig verstandene Bordkarten und Sitzplatz-Tickets, je Sprache. Nur so etwas ist „sicher“.
    static let clear: [String] = [
        "Bordkarte\nFlug OS 231\nVIE nach BER\nSonntag, 18.10.2026\nGate C36\nSitz 14A\nBoarding 06:55 Uhr\nMUSTER/ANNA MRS",
        "Fahrkarte\nICE 27\nvon Wien nach Nürnberg\nAbfahrt 18.10.2026 08:58\nWagen 23 Platz 61\n2. Klasse",
        "Kino Ticket\nVorstellung 18.10.2026 20:15 Uhr\nSaal 4 Reihe F Platz 7",
        "Boarding pass\nFlight BA 117\nLHR → JFK\nDate 18 Oct 2026\nSeat 14A\nGroup 2",
        "Train ticket\nManchester to London\nDeparture 18 October 2026 09:15\nCoach 4 Seat 21",
        "Carte d'embarquement\nVol AF 1234\nCDG–LYS\n18 octobre 2026\nPorte B12\nSiège 14A",
        "Billet de train\nParis à Lyon\nDépart 18 octobre 2026 14h20\nVoiture 7 Place 61",
        "Tarjeta de embarque\nVuelo IB 3204\nMAD-BCN\nFecha 18 de octubre de 2026\nAsiento 14A\nPuerta 12",
        "Billete de tren\nMadrid Sevilla\nSalida 18 octubre 2026 10:30\nCoche 5 Asiento 61",
        "Carta d'imbarco\nVolo AZ 610\nFCO-LIN\n18 ottobre 2026\nPosto 14A\nGate B7",
        "Biglietto treno\nda Roma a Milano\nPartenza 18 ottobre 2026 ore 09:10\nCarrozza 4 Posto 61",
        "Cartão de embarque\nVoo TP 1234\nLIS-OPO\n18 outubro 2026\nLugar 14A\nPorta 12",
        "Bilhete de comboio\nLisboa Porto\nPartida 18 outubro 2026 09:30\nCarruagem 4 Lugar 61",
        "Instapkaart\nVlucht KL 1234\nAMS-BER\n18 oktober 2026\nStoel 14A\nGate D7",
        "Treinticket\nAmsterdam naar Parijs\nVertrek 18 oktober 2026 09:15\nRijtuig 4 Stoel 61",
        "Karta pokładowa\nLot LO 281\nWAW-LHR\n18 października 2026\nMiejsce 14A\nBramka 32",
        "Bilet kolejowy\nWarszawa Kraków\nOdjazd 18 października 2026 09:15\nWagon 4 Miejsce 61",
    ]

    /// Angaben aus lauter bekannten Wörtern, die trotzdem mehr als einen Tag bedeuten oder offen lassen.
    static let tricky: [String] = [
        "Bordkarte\nFlug OS 231\n18.10.2026\nFlug OS 118", "Bordkarte\nFlug OS 231\n18.10.2026\nAnkunft 19.10.2026", "Bordkarte\nFlug OS 231\n18.10.2026 – ",
        "Bordkarte\nFlug OS 231\nvon 18.10.2026", "Bordkarte\nFlug OS 231\n18.10.2026\nAnkunft Montag", "Boarding pass\nFlight BA 117\n18 Oct 2026\n1 / 2",
        "Boarding pass\nFlight BA 117\nfrom 18 Oct 2026", "Boarding pass\nFlight BA 117\n18 Oct 2026\nSunday\nThursday", "Boarding pass\nFlight BA 117\n18-20 Oct 2026",
        "Ticket\nVorstellung 18.10.2026\nPlatz 7\n+ 1", "Ticket\nVorstellung 18.10.2026\nPlatz 7\n25 €", "Ticket\nVorstellung 18.10.2026\nPlatz 7\n72 h",
        "Ticket\nVorstellung 18.10.2026\nPlatz 7\n50 %", "Ticket\nPlatz 7\n18.10.2026", "Ticket\nVorstellung 18.10.2026 …\nPlatz 7",
        "Ticket\nVorstellung 18.–20.10.2026\nPlatz 7", "Ticket\nVorstellung 18.10.2026\nPlatz 7\n10x",
        // Hin und zurück oder Weiterflug ohne ein Wort davon (Nachprüfung 27.12.2026, N2)
        "Zugticket\nWien nach Graz\nAbfahrt 18.10.2026 08:12\nPlatz 61\nGraz nach Wien", "Billet de train\nParis à Lyon\nDépart 18 octobre 2026 14h20\nPlace 61\nLyon à Paris",
        "Treinticket\nAmsterdam naar Parijs\nVertrek 18 oktober 2026 09:15\nStoel 61\nParijs naar Amsterdam", "Bordkarte\nFlug OS 231\nVIE BER\n18.10.2026\nBER VIE",
        "Bordkarte\nFlug OS 231\nVIE BER\n18.10.2026\nBER JFK", "Bordkarte\nFlug OS 231\nWien ↔ Berlin\n18.10.2026",
    ]

    /// Zeichen für Hin und Zurück, die in keiner Liste standen, und zwei Züge (Nachprüfung 27.12.2026, F2).
    static let bothWays: [String] = ["Wien ⟺ Graz", "Wien ⇵ Graz", "Wien 🔄 Graz", "Wien ⭤ Graz", "Wien = Graz", "Wien ≥ Graz", "Wien z Graz", "Wien < Graz", "Wien von Graz",
         "Wien nach Graz 🔄", "Wien nach Graz ⇵", "→ Wien nach Graz", "Wien nach Graz\nRJ 653\nRJ 760", "RJ 653\nICE 27"].map {
        "Zugticket\n" + $0 + "\nAbfahrt 18.10.2026 08:12\nPlatz 61"
    }

    /// Dieselbe Karte mit einer eindeutigen Strecke bleibt sicher.
    static let plain: [String] = ["Wien nach Graz", "Wien – Graz", "Wien → Graz", "Wien > Graz", "Wien -> Graz", "Wien / Graz", "Wien\nGraz", "z Wien do Graz",
                                  "Wien (VIE) – Berlin (BER)", "Wien nach Graz\nRJ 653", "Wien nach Graz\nRJ 653\nRJ653"].map {
        "Zugticket\n" + $0 + "\nAbfahrt 18.10.2026 08:12\nPlatz 61"
    }

    private func sure(_ text: String) -> Bool { ExpiryParser.evaluate(text: text, captured: day(2026, 10, 1), calendar: cal)?.isSure == true }

    func testFullyUnderstoodTicketsAreSure() {
        for text in Self.clear + Self.plain {
            XCTAssertTrue(sure(text), text)
            XCTAssertEqual(ExpiryParser.evaluate(text: text, captured: day(2026, 10, 1), calendar: cal)?.expiresOn, day(2026, 10, 18), text)
        }
    }

    /// Kern der neuen Regel: Kommt zu einem sicheren Ticket irgendein unverstandener Satz dazu, ist es nicht mehr sicher.
    /// Jede dritte Zeile der Gegenbeispiele wird an jedes klare Ticket gehängt.
    func testAnyUnknownSentenceRemovesCertainty() {
        let all: [String] = Self.reviewer + Self.own.values.flatMap { $0 }
        var extra: [String] = all.compactMap { text -> String? in
            let lines = text.components(separatedBy: "\n")
            return lines.count > 2 ? lines.last : nil
        }
        extra += ["Abo", "Flex", "mehrtägig", "Rückfahrt", "return", "retour", "ritorno", "vuelta", "volta", "terug", "powrót", "bis auf Weiteres", "2 Tage", "½ Preis"]
        XCTAssertGreaterThan(extra.count, 70)
        for ticket in Self.clear {
            for line in extra { XCTAssertFalse(sure(ticket + "\n" + line), ticket + " + " + line) }
        }
    }

    func testKnownWordsWithOpenMeaningAreNotSure() {
        for text in Self.tricky + Self.bothWays { XCTAssertFalse(sure(text), text) }
    }

    /// Bordkarten gibt es erst kurz vor dem Flug. Liegt der Tag Monate voraus, stimmt etwas nicht.
    func testBoardingPassFarAheadIsNotSure() {
        let text = "Bordkarte\nFlug OS 231\n18.10.2026"
        XCTAssertEqual(ExpiryParser.evaluate(text: text, captured: day(2026, 10, 1), calendar: cal)?.isSure, true)
        XCTAssertEqual(ExpiryParser.evaluate(text: text, captured: day(2026, 5, 1), calendar: cal)?.isSure, false)
        XCTAssertEqual(ExpiryParser.evaluate(text: text, captured: day(2026, 10, 19), calendar: cal)?.isSure, false, "Erinnerung, kein Ticket")
    }

    // MARK: Fehler 4.2 – ein Datum in der Zukunft ist kein alter Screenshot

    func testFutureDateIsNeverAnOldScreenshot() {
        let old = Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 1))!
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 22))!
        let texts = ["Garantie bis 12.03.2028", "Arzttermin 12.03.2027", "Vertrag Laufzeit bis 31.12.2027", "Reisepass\n04/2031", "gültig bis Ende 2028",
                     "Saison 2026/27", "Warranty until March 12, 2028", "TÜV 12-03-28", "Konzert\nTour 2027",
                     // Monat mit zweistelligem Jahr (Nachprüfung 27.12.2026, N3)
                     "gültig bis 12/27", "VALID THRU 12/27", "EXP 09/28", "EXP:09/28", "bis 12.27", "bis 12-27", "valable jusqu’au 12/27", "läuft ab 04.31", "gültig bis Dez 27",
                     "gültig bis Dezember ’27", "valid thru Mar 28", "Gutschein 25 €\n12/27", "Gutschein\nWert 25 € gültig bis 12.27", "Saison 26/27", "Sommer ’27",
                     // Zeiträume, „de 27“, Quartal, Woche und Dauer (Nachprüfung 27.12.2026, F3)
                     "gültig 01/25-12/27", "gültig 01/25 – 12/27", "válido até dezembro de 27", "válido hasta diciembre de 27", "bis Ende 27", "gültig bis Q3 27",
                     "KW 45/27", "EXP 12 27", "24 Monate Garantie, Kauf 03.05.2025", "Gutschein, 3 Jahre gültig", "Gutschein\nein Jahr gültig ab Kauf 03.05.2025",
                     "2 year warranty", "garantie 2 ans", "garantía de 3 años", "garanzia 24 mesi", "garantia de 2 anos", "2 jaar garantie", "gwarancja 24 miesiące",
                     // Kürzel, Jahreszeiten, Haltbarkeit (Nachprüfung 28.12.2026, S3)
                     "Garantie 24 Mon.", "2 J. Garantie", "expires in 24 months", "läuft in 3 Jahren ab", "bis Mitte 27", "bis Herbst 27", "bis Anfang 28", "MHD 03 28", "Vignette 27",
                     "Garantie: 24 Mon", "24 Mon Garantie", "jusqu’à mi-27", "été 27", "do końca 27", "do lata 27", "do połowy 27", "zima 27", "bis Sommer 27 €10 Rabatt"]
        for text in texts {
            var r = LibraryReport()
            let item = LibItem(id: "s", bytes: 1, date: old, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1, isScreenshot: true)
            r.items = [item]
            r.readings = ["s": ScreenshotReading(finding: ExpiryParser.evaluate(text: text, captured: old), latest: ExpiryParser.furthestDay(in: text, captured: old))]
            r.placeScreenshots(now: now)
            XCTAssertTrue(r.oldScreenshots.isEmpty, text)
            XCTAssertTrue(r.expired.isEmpty, text)
        }
        // Gegenprobe: ohne Datum oder mit einem vergangenen bleibt es ein alter Screenshot.
        for text in ["Rezept Linsensuppe", "Arzttermin 12.03.2026", "Highscore 98 Punkte", "Pizza 9.50 €", "Summe 12.80", "Treffen 9.35 Uhr", "iOS 17.40", "Bus 10:45",
                     "Nov 27, 2025", "gültig bis 09/25", "gültig 01/24-09/25", "bis Ende 25", "Garantie abgelehnt", "Urlaub 3 Jahre her", "KW 45", "Mo. 24. Mon.", "Mitte 25", "MHD 03 25", "Vignette 25",
                     // Zahl ohne Jahr nach einem Wort aus der Liste, „seit“ und Wochentage (Nachprüfung 28.12.2026, R1)
                     "Zimmer 28", "Hotel Post Zimmer 42", "Zimt 50 g", "Winter 35 €", "Sommer 30 Grad", "Fall 40% off", "Anfang 45 Minuten", "Sommer 45", "Herbst 40", "Mi 28. Mai", "Mi 30. April",
                     "Läuft seit 3 Jahren", "valid Sun 18 Mon 19", "summer 30 degrees", "early 30s", "il a été 28", "verano 35 €", "lente 35 mm", "inizio 30 min", "verão 30 graus",
                     "zomer 30 graden", "połączenie 30", "konieczne 30", "lata 30"] {
            var r = LibraryReport()
            r.items = [LibItem(id: "s", bytes: 1, date: old, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1, isScreenshot: true)]
            r.readings = ["s": ScreenshotReading(finding: ExpiryParser.evaluate(text: text, captured: old), latest: ExpiryParser.furthestDay(in: text, captured: old))]
            r.placeScreenshots(now: now)
            XCTAssertEqual(r.oldScreenshots.count, 1, text)
        }
    }

    /// „Mi“ ist Mittwoch und keine Jahresmitte: Beide Karten sind vorbei (Nachprüfung 28.12.2026, R1).
    func testWednesdayTicketIsExpired() {
        let taken = Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 20))!
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 22))!
        for text in ["Bordkarte\nLH 123\nFRA MUC\nMi 28. Oktober 2026", "Bordkarte\nLH 123\nFRA MUC\nDo 29. Oktober 2026"] {
            var r = LibraryReport()
            r.items = [LibItem(id: "s", bytes: 1, date: taken, isVideo: false, duration: 0, pixelWidth: 1, pixelHeight: 1, isScreenshot: true)]
            r.readings = ["s": ScreenshotReading(finding: ExpiryParser.evaluate(text: text, captured: taken), latest: ExpiryParser.furthestDay(in: text, captured: taken))]
            r.placeScreenshots(now: now)
            XCTAssertEqual(r.expired.count, 1, text)
        }
    }

    func testCounterexamplesAreNeverSure() {
        XCTAssertEqual(Self.own.count, 8)
        XCTAssertGreaterThanOrEqual(Self.own.values.reduce(0) { $0 + $1.count }, 60)
        for text in Self.reviewer + Self.own.values.flatMap({ $0 }) {
            XCTAssertNotEqual(ExpiryParser.evaluate(text: text, captured: day(2026, 10, 1), calendar: cal)?.isSure, true, text)
        }
    }
}
