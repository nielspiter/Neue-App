import XCTest
@testable import Restitu

/// Bordkarte, Prüfung, Akten-Schritte, Katalog, Erinnerungen und Anschreiben.
final class RestituTests: XCTestCase {
    private func pad(_ s: String, _ n: Int) -> String { s.padding(toLength: n, withPad: " ", startingAt: 0) }

    private var samplePass: String {
        "M1" + pad("MUSTERMANN/ERIKA MS", 20) + "E" + pad("X7KQ2P", 7) + "FRA" + "LIS" + pad("LH", 3) + "01172" + "318" + "Y" + "012A" + pad("0042", 5) + "1" + "00"
    }

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    // MARK: Bordkarte

    func testParsesBoardingPass() throws {
        XCTAssertEqual(samplePass.count, 60)
        let p = try XCTUnwrap(BoardingPassParser.parse(samplePass))
        XCTAssertEqual(p.passengerName, "Erika Mustermann")
        XCTAssertEqual(p.bookingCode, "X7KQ2P")
        XCTAssertEqual(p.from, "FRA")
        XCTAssertEqual(p.to, "LIS")
        XCTAssertEqual(p.carrier, "LH")
        XCTAssertEqual(p.flightNumber, "1172")
        XCTAssertEqual(p.flight, "LH 1172")
        XCTAssertEqual(p.dayOfYear, 318)
    }

    func testBoardingPassDateIsTheNearestDay() throws {
        let p = try XCTUnwrap(BoardingPassParser.parse(samplePass))
        // Tag 318 = 14. Nov. (2026); am 10. Jan. 2027 liegt der Tag im Vorjahr am nächsten.
        let d = try XCTUnwrap(p.date(now: date(2027, 1, 10), calendar: cal))
        XCTAssertEqual(cal.component(.year, from: d), 2026)
        XCTAssertEqual(cal.component(.month, from: d), 11)
        XCTAssertEqual(cal.component(.day, from: d), 14)
    }

    func testRejectsOtherBarcodes() {
        XCTAssertNil(BoardingPassParser.parse("https://example.com"))
        XCTAssertNil(BoardingPassParser.parse(String(repeating: "X", count: 60)))
    }

    func testDisplayName() {
        XCTAssertEqual(BoardingPassParser.displayName("MUELLER/HANS PETER MR"), "Hans Peter Mueller")
        XCTAssertEqual(BoardingPassParser.displayName("SOLO"), "Solo")
    }

    // MARK: Prüfung

    func testCheckFromBoardingPassGives400ForFrankfurtLisbon() throws {
        var input = CheckInput()
        input.apply(try XCTUnwrap(BoardingPassParser.parse(samplePass)), now: date(2026, 12, 14))
        input.disruption = .delay
        input.delayMinutes = 220
        input.cause = .airlineFault
        let a = try XCTUnwrap(input.assess())
        XCTAssertEqual(a.low, 400)
        XCTAssertEqual(a.high, 400)
        let c = input.makeCase(a)
        XCTAssertEqual(c.counterparty, "Lufthansa")
        XCTAssertEqual(c.reference, "LH 1172")
        XCTAssertEqual(c.kind, .flight)
        XCTAssertEqual(c.claimAmount, 400)
        XCTAssertEqual(c.stage, .draft)
    }

    func testCheckNeedsDistanceForUnknownAirports() {
        var input = CheckInput()
        input.from = "XXX"; input.to = "YYY"; input.carrier = "LH"; input.delayMinutes = 240
        XCTAssertNil(input.assess())
        input.distanceKm = 1000
        XCTAssertNil(input.assess(), "die Lage in der EU wird gefragt, nicht angenommen")
        input.departsEU = .yes; input.arrivesEU = .yes
        XCTAssertEqual(input.assess()?.high, 250)
    }

    func testRailCheckNeedsPrice() {
        var input = CheckInput()
        input.mode = .rail
        input.fromCountry = "DE"; input.toCountry = "DE"
        input.delayMinutes = 130
        XCTAssertNil(input.assess())
        input.ticketPrice = 89.90
        XCTAssertEqual(input.assess()?.high ?? 0, 44.95, accuracy: 0.001)
    }

    /// Lauf 2 D6: kein doppelter Name („LUFTHANSA Lufthansa“), wenn der Name statt des Codes eingetippt wurde.
    func testFlightLabelHasNoDuplicateName() {
        XCTAssertEqual(Carriers.flightLabel("LH", "1172"), "Lufthansa LH 1172")
        XCTAssertEqual(Carriers.flightLabel("Lufthansa", "1172"), "Lufthansa 1172")
        XCTAssertEqual(Carriers.flightLabel("zz", "9"), "ZZ 9")
        XCTAssertEqual(Carriers.name("Lufthansa"), "Lufthansa")
        XCTAssertTrue(Carriers.isEU("Lufthansa"))
        XCTAssertTrue(Carriers.isEU("ryanair"))
        XCTAssertFalse(Carriers.isEU("Emirates"))
        XCTAssertFalse(Carriers.isEU("Unbekannte Airline"))
        var input = CheckInput()
        input.carrier = "Lufthansa"; input.flightNumber = "1172"; input.from = "FRA"; input.to = "LIS"; input.delayMinutes = 220
        let c = input.makeCase(input.assess()!)
        XCTAssertEqual(c.counterparty, "Lufthansa")
        XCTAssertEqual(c.reference, "1172")
    }

    func testEUCarrierList() {
        XCTAssertTrue(Carriers.isEU("lh"))
        XCTAssertTrue(Carriers.isEU("FR"))
        XCTAssertFalse(Carriers.isEU("EK"))
        XCTAssertEqual(Carriers.name("AF"), "Air France")
        XCTAssertEqual(Carriers.name("zz"), "ZZ")
    }

    // MARK: Akte und Fristen

    func testCaseStepsAndDeadlines() {
        // Die Akte rechnet mit dem Kalender des iPhones; deshalb hier derselbe Kalender (sonst Zeitzonen-Versatz auf dem Prüfrechner).
        let cur = Calendar.current
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cur.date(from: DateComponents(year: y, month: m, day: d))! }
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        XCTAssertNil(c.activeDeadline)
        c.markSent(day(2026, 11, 14))
        XCTAssertEqual(c.stage, .waitingFirst)
        XCTAssertEqual(Deadlines.daysLeft(until: c.activeDeadline!, now: day(2026, 12, 10), calendar: cur), 4)
        c.markReminded(day(2026, 12, 15))
        XCTAssertEqual(c.stage, .waitingSecond)
        XCTAssertEqual(Deadlines.daysLeft(until: c.activeDeadline!, now: day(2026, 12, 15), calendar: cur), 14)
        c.markPaid(amount: 400, day(2026, 12, 20))
        XCTAssertFalse(c.isOpen)
        XCTAssertNil(c.activeDeadline)
    }

    func testLedgerRecovered() {
        let a = CaseFile(kind: .rail, counterparty: "DB"); a.markPaid(amount: 22.48, date(2026, 3, 5))
        let b = CaseFile(kind: .flight, counterparty: "FR"); b.markPaid(amount: 400, date(2026, 6, 1))
        let old = CaseFile(kind: .flight, counterparty: "X"); old.markPaid(amount: 250, date(2025, 6, 1))
        let open = CaseFile(kind: .flight, counterparty: "LH"); open.markSent(date(2026, 11, 14))
        let all = [a, b, old, open]
        XCTAssertEqual(Ledger.recovered(all, year: 2026, calendar: cal), 422.48, accuracy: 0.001)
        XCTAssertEqual(Ledger.byDeadline(all).first?.counterparty, "LH")
    }

    func testFreeLimit() {
        XCTAssertTrue(Ledger.canAdd(openCount: 0, hasAccess: false))
        XCTAssertFalse(Ledger.canAdd(openCount: 1, hasAccess: false))
        XCTAssertTrue(Ledger.canAdd(openCount: 5, hasAccess: true))
    }

    // MARK: Katalog

    func testCatalogDecodesAndGroups() throws {
        let json = """
        [{"id":"a","kind":"energy","title":"T","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true},
         {"id":"b","kind":"data","title":"U","plaintiff":"vzbv","defendant":"Y","affected":"…","court":"OLG",
          "source":"https://www.vzbv.de","verified":true,"remedy":false}]
        """
        let list = ProceedingCatalog.decode(Data(json.utf8))
        XCTAssertEqual(list.count, 2)
        let groups = ProceedingCatalog.grouped(list)
        XCTAssertEqual(groups.map(\.0), [.data, .energy])
    }

    func testCatalogCountryFilterAndOrder() {
        let json = """
        [{"id":"c","kind":"telecom","title":"C","plaintiff":"vzbv","defendant":"Z","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true,"registration":"closed"},
         {"id":"a","kind":"energy","title":"A","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true,"country":"at","registration":"soon"},
         {"id":"b","kind":"data","title":"B","plaintiff":"vzbv","defendant":"Y","affected":"…","court":"OLG","caseNumber":"3 VKl 1/25",
          "source":"https://www.vzbv.de","verified":false,"remedy":false,"country":"DE","registration":"open","asOf":"2026-12-17"}]
        """
        let list = ProceedingCatalog.decode(Data(json.utf8))
        XCTAssertEqual(list.count, 3)
        XCTAssertEqual(ProceedingCatalog.countries(list), ["AT", "DE"])
        XCTAssertEqual(ProceedingCatalog.filtered(list, country: nil).map(\.id), ["b", "a", "c"])
        XCTAssertEqual(ProceedingCatalog.filtered(list, country: "DE").map(\.id), ["b", "c"])
        XCTAssertEqual(list.first { $0.id == "c" }?.countryCode, "DE")
        XCTAssertEqual(list.first { $0.id == "b" }?.caseNumber, "3 VKl 1/25")
    }

    func testBundledCatalogHasSourceForEveryEntry() {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        XCTAssertFalse(list.isEmpty)
        XCTAssertGreaterThanOrEqual(list.count, 7)
        XCTAssertEqual(Set(list.map(\.id)).count, list.count)
        for p in list {
            XCTAssertTrue(p.source.absoluteString.hasPrefix("https://"), p.id)
            XCTAssertNotNil(p.registration, p.id)
            XCTAssertNotNil(p.asOf.flatMap(ProceedingCatalog.day), p.id)
        }
    }

    /// Sammelklagen-P2: jeder Eintrag mit Registerlink und Prüfdatum; berichtigte Angaben laut Prüfbericht 21.12.2026.
    func testBundledCatalogHasRegisterLinkAndCorrections() throws {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        for p in list {
            let link = try XCTUnwrap(p.register, p.id)
            XCTAssertEqual(link.host, "www.bundesjustizamt.de", p.id)
            // Mit dem Register verglichen sind alle außer 1&1 (steht dort noch nicht), Stand 24.12.2026.
            XCTAssertEqual(p.verified, p.id != "vzbv-1und1-preiserhoehung", p.id)
        }
        func entry(_ id: String) throws -> Proceeding { try XCTUnwrap(list.first { $0.id == id }, id) }
        let hanse = try entry("vzbv-hansewerk-fernwaerme")
        XCTAssertEqual(hanse.court, "Schleswig-Holsteinisches Oberlandesgericht")
        XCTAssertEqual(hanse.caseNumber, "5 VKl 1/23")
        XCTAssertFalse(hanse.remedy)
        let avacon = try entry("vzbv-avacon-fernwaerme")
        XCTAssertEqual(avacon.court, "Oberlandesgericht Celle")
        XCTAssertEqual(avacon.caseNumber, "13 VKl 1/25")
        XCTAssertEqual(avacon.openSince, "2026-01-09")
        XCTAssertEqual(try entry("vzbv-debeka-stornoabzug").registrationState, .open)
        XCTAssertEqual(try entry("vzbv-meta-datenleck-2021").caseNumber, "11 VKl 1/24")
        let vodafone = try entry("vzbv-vodafone-preiserhoehung")
        XCTAssertNotEqual(vodafone.registrationState, .closed)
        XCTAssertEqual(vodafone.caseNumber, "I-12 VKl 1/23")
        XCTAssertEqual(vodafone.procedureKind, .both)
        for id in ["vzbv-neusw-fernwaerme", "vzbv-avacon-fernwaerme", "vzbv-hansewerk-fernwaerme", "vzbv-debeka-stornoabzug", "vzbv-meta-datenleck-2021"] {
            XCTAssertEqual(try entry(id).procedureKind, .muster, id)
            XCTAssertFalse(try entry(id).remedy, "\(id): Musterfeststellung verspricht keinen direkten Ausgleich")
        }
        // Jede Quelle führt zur Seite genau dieser Klage, nicht zur Übersicht.
        for p in list { XCTAssertNotEqual(p.source.absoluteString, "https://www.vzbv.de/sammelklagen", p.id) }
    }

    /// Sammelklagen-P6: Klagentexte in allen 8 Sprachen.
    func testBundledCatalogIsTranslated() {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        for p in list {
            for lang in AppLang.codes where lang != "de" {
                let t = p.i18n?[lang]
                XCTAssertFalse((t?.title ?? "").isEmpty, "\(p.id) \(lang)")
                XCTAssertFalse((t?.affected ?? "").isEmpty, "\(p.id) \(lang)")
                XCTAssertNotEqual(p.localTitle(lang), p.title, "\(p.id) \(lang)")
            }
            XCTAssertEqual(p.localTitle("de"), p.title)
        }
    }

    /// Sammelklagen-P4: Dateiform mit Stand, ältere Listenform, neuerer Stand gewinnt, „älter als 30 Tage“.
    func testCatalogSnapshotFreshnessAndNewer() throws {
        let entry = """
        {"id":"a","kind":"energy","title":"T","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
         "source":"https://www.vzbv.de","verified":false,"remedy":true,"asOf":"2026-11-01"}
        """
        let wrapped = try XCTUnwrap(ProceedingCatalog.snapshot(Data("{\"updated\":\"2026-12-21\",\"proceedings\":[\(entry)]}".utf8)))
        let plain = try XCTUnwrap(ProceedingCatalog.snapshot(Data("[\(entry)]".utf8)))
        XCTAssertEqual(wrapped.proceedings.count, 1)
        XCTAssertEqual(wrapped.updated, ProceedingCatalog.day("2026-12-21"))
        XCTAssertEqual(plain.updated, ProceedingCatalog.day("2026-11-01"))
        XCTAssertNil(ProceedingCatalog.snapshot(Data("{\"updated\":\"2026-12-21\",\"proceedings\":[]}".utf8)))
        XCTAssertNil(ProceedingCatalog.snapshot(Data("<html>404</html>".utf8)))
        XCTAssertEqual(ProceedingCatalog.newer(plain, wrapped), wrapped)
        XCTAssertEqual(ProceedingCatalog.newer(wrapped, plain), wrapped)
        XCTAssertEqual(ProceedingCatalog.newer(nil, plain), plain)
        let updated = try XCTUnwrap(wrapped.updated)
        XCTAssertFalse(ProceedingCatalog.isStale(updated, now: updated.addingTimeInterval(29 * 86_400)))
        XCTAssertTrue(ProceedingCatalog.isStale(updated, now: updated.addingTimeInterval(31 * 86_400)))
        XCTAssertTrue(ProceedingCatalog.isStale(nil))
        XCTAssertEqual(ProceedingCatalog.remoteURL.host, "nielspiter.github.io", "feste Adresse, kein Arbeitszweig")
        XCTAssertNil(ProceedingCatalog.remoteURL.query, "keine Angaben über den Nutzer in der Adresse")
    }

    func testBundledCatalogHasDate() throws {
        let snapshot = try XCTUnwrap(ProceedingCatalog.loadSnapshot(bundle: Bundle(for: CaseFile.self)))
        XCTAssertEqual(snapshot.updated, ProceedingCatalog.day("2026-12-24"))
    }

    // MARK: Verbandsklage-Akte (Sammelklagen-P1)

    private func proceedingCase() -> (CaseFile, Proceeding?) {
        let p = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self)).first { $0.id == "vzbv-hansewerk-fernwaerme" }
        let c = CaseFile(kind: .proceeding, counterparty: "HanseWerk Natur GmbH", reference: p?.title ?? "Fernwärme HanseWerk")
        c.proceedingID = "vzbv-hansewerk-fernwaerme"
        c.passengerName = "Erika Mustermann"
        c.address = "Musterweg 1, 24103 Kiel"
        return (c, p)
    }

    func testRegisteredProceedingHasNoDeadline() {
        let (c, _) = proceedingCase()
        XCTAssertEqual(CaseFlow.actions(c).first, .openRegister)
        XCTAssertTrue(CaseFlow.actions(c).contains(.markRegistered))
        XCTAssertFalse(CaseFlow.actions(c).contains(.letter))
        c.markRegistered(date(2026, 12, 1))
        XCTAssertEqual(c.stage, .registered)
        XCTAssertNil(c.activeDeadline)
        XCTAssertTrue(c.isOpen)
        // Auch der allgemeine Schritt „gesendet“ startet bei einer Verbandsklage keine Zahlfrist.
        let (d, _) = proceedingCase()
        d.markSent(date(2026, 12, 1))
        XCTAssertEqual(d.stage, .registered)
        XCTAssertNil(d.activeDeadline)
        XCTAssertNil(d.sentAt)
        XCTAssertTrue(ReminderPlanner.plans(cases: [c, d], calendar: cal).isEmpty)
        XCTAssertTrue(Ledger.byDeadline([c, d]).isEmpty)
    }

    func testRegistrationFieldsCarryRegisterData() {
        let (c, p) = proceedingCase()
        let fields = RegistrationFields.fields(c, p)
        let values = fields.map(\.value)
        XCTAssertTrue(values.contains("Erika Mustermann"))
        XCTAssertTrue(values.contains("Musterweg 1, 24103 Kiel"))
        XCTAssertTrue(values.contains("HanseWerk Natur GmbH"))
        XCTAssertTrue(values.contains("5 VKl 1/23"))
        XCTAssertTrue(values.contains("Schleswig-Holsteinisches Oberlandesgericht"))
        let text = RegistrationFields.text(c, p)
        XCTAssertTrue(text.contains("5 VKl 1/23"))
        XCTAssertFalse(text.contains("[IBAN"))
    }

    /// Kein Text einer Verbandsklage-Akte spricht von Zahlung oder Konto – in allen 8 Sprachen und in jedem Stand.
    func testProceedingTextsHaveNoPaymentWordsInAllLanguages() {
        let forbidden: [String: [String]] = [
            "de": ["zahlen", "zahlung", "konto"], "en": ["pay", "account"], "fr": ["payer", "payez", "paiement", "compte"],
            "es": ["pagar", "pague", "pago", "cuenta"], "it": ["pagare", "paghi", "pagamento", "conto"],
            "pt": ["pagar", "pague", "pagamento", "conta"], "nl": ["betalen", "betaling", "rekening"],
            "pl": ["zapłać", "zapłac", "zapłat", "konto", "rachunek"]
        ]
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        for lang in AppLang.codes {
            defaults.set(lang, forKey: AppLang.key)
            XCTAssertNotEqual(T("reg.open"), "reg.open", "Texte für \(lang) nicht geladen")
            let (c, p) = proceedingCase()
            var texts = RegistrationFields.screenTexts(c, p)
            c.markRegistered(date(2026, 12, 1))
            texts += RegistrationFields.screenTexts(c, p)
            c.markRejected(date(2026, 12, 2))
            texts += RegistrationFields.screenTexts(c, p)
            // Alle Texte zu Verfahren und Anmeldung (proc.*, reg.*) dieser Sprache.
            if let url = AppLang.bundle.url(forResource: "Localizable", withExtension: "strings"),
               let table = NSDictionary(contentsOf: url) as? [String: String] {
                let keyed = table.filter { $0.key.hasPrefix("proc.") || $0.key.hasPrefix("reg.") }
                XCTAssertGreaterThan(keyed.count, 40, lang)
                texts += keyed.values
            } else {
                XCTFail("Localizable.strings für \(lang) fehlt")
            }
            XCTAssertGreaterThan(texts.count, 20)
            for text in texts {
                for word in forbidden[lang] ?? [] {
                    XCTAssertFalse(text.lowercased().contains(word), "\(lang): „\(text)“ enthält „\(word)“")
                }
            }
        }
    }

    /// Nachprüfung Lauf 2, Befund 1: Verbandsklage-Akten älterer Fassungen (Stand „wartet“) haben keine Frist und werden umgestellt.
    func testLegacyProceedingCasesLoseDeadlineAndMigrate() {
        let sent = CaseFile(kind: .proceeding, counterparty: "HanseWerk Natur GmbH")
        sent.stage = .waitingFirst
        sent.sentAt = date(2026, 11, 1)
        XCTAssertNil(sent.activeDeadline)
        XCTAssertTrue(ReminderPlanner.plans(cases: [sent], calendar: cal).isEmpty)
        XCTAssertTrue(Ledger.byDeadline([sent]).isEmpty)
        XCTAssertTrue(sent.migrateLegacyProceeding())
        XCTAssertEqual(sent.stage, .registered)
        XCTAssertEqual(sent.registeredAt, date(2026, 11, 1))
        XCTAssertNil(sent.sentAt)

        let reminded = CaseFile(kind: .proceeding, counterparty: "Vodafone")
        reminded.stage = .waitingSecond
        reminded.remindedAt = date(2026, 11, 20)
        XCTAssertNil(reminded.activeDeadline)
        XCTAssertTrue(reminded.migrateLegacyProceeding())
        XCTAssertEqual(reminded.stage, .registered)

        let never = CaseFile(kind: .proceeding, counterparty: "Debeka")
        never.stage = .waitingFirst
        XCTAssertTrue(never.migrateLegacyProceeding())
        XCTAssertEqual(never.stage, .draft)

        let flight = CaseFile(kind: .flight, counterparty: "Lufthansa")
        flight.markSent(date(2026, 11, 1))
        XCTAssertFalse(flight.migrateLegacyProceeding())
        XCTAssertEqual(flight.stage, .waitingFirst)
        XCTAssertNotNil(flight.activeDeadline)
        let registered = CaseFile(kind: .proceeding, counterparty: "X")
        registered.markRegistered(date(2026, 11, 1))
        XCTAssertFalse(registered.migrateLegacyProceeding())
    }

    /// Nachprüfung Lauf 2, Befund 3: ein kaputter Eintrag verwirft nicht die ganze Datei.
    func testCatalogSkipsBadEntries() throws {
        func item(_ id: String, kind: String = "energy", registration: String = "open", source: String = "https://www.vzbv.de") -> String {
            """
            {"id":"\(id)","kind":"\(kind)","title":"T","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
             "source":"\(source)","verified":false,"remedy":true,"registration":"\(registration)","asOf":"2026-12-01"}
            """
        }
        let entries = [item("good1"), item("badKind", kind: "spaceflight"), item("badReg", registration: "maybe"),
                       item("badSource", source: ""), item("httpSource", source: "http://example.com"), item("good2", kind: "data")]
        let wrapped = try XCTUnwrap(ProceedingCatalog.snapshot(Data("{\"updated\":\"2026-12-21\",\"proceedings\":[\(entries.joined(separator: ","))]}".utf8)))
        XCTAssertEqual(wrapped.proceedings.map(\.id), ["good1", "good2"])
        let plain = try XCTUnwrap(ProceedingCatalog.snapshot(Data("[\(entries.joined(separator: ","))]".utf8)))
        XCTAssertEqual(plain.proceedings.map(\.id), ["good1", "good2"])
        XCTAssertNil(ProceedingCatalog.snapshot(Data("[\(item("x", kind: "nope"))]".utf8)))
        let dup = try XCTUnwrap(ProceedingCatalog.snapshot(Data("[\(item("same")),\(item("same", kind: "data")),\(item("other"))]".utf8)))
        XCTAssertEqual(dup.proceedings.map(\.id), ["same", "other"])
        XCTAssertEqual(dup.proceedings.first?.kind, .energy)
    }

    /// Texttabelle des Kerns für eine Sprache (aus dem Ressourcen-Paket von PhotoCore in der App).
    private func coreTable(_ lang: String) -> [String: String]? {
        let bundles = (Bundle.main.urls(forResourcesWithExtension: "bundle", subdirectory: nil) ?? []).compactMap(Bundle.init(url:))
            + Bundle.allBundles + Bundle.allFrameworks
        for bundle in bundles {
            guard let url = bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang),
                  let table = NSDictionary(contentsOf: url) as? [String: String], table["paywall.trialNote"] != nil else { continue }
            return table
        }
        return nil
    }

    /// Nachprüfung Lauf 3/4: Jeder Kern-Text, den Restitu zeigen kann (Bezahlseite, Test, Profil, Fehler), ist in jeder
    /// Sprache förmlich – wirksam ist der Text der App (`CoreTextsFormal`), sonst der des Kerns.
    func testCoreTextOverridesAreFormal() throws {
        let informal: [String: String] = [
            "de": #"\b(du|dich|dir|dein\w*)\b"#,
            "fr": #"\b(tu|ton|ta|tes|toi|te)\b"#,
            "es": #"\b(tú|tu|tus|te)\b"#,
            "it": #"\b(tu|ti|tuo|tua|tuoi|tue)\b"#,
            "pt": #"\b(tu|teu|tua|teus|tuas|te)\b"#,
            "nl": #"\b(je|jij|jouw)\b"#,
            "pl": #"(\b(ci|ty|twój|twoje|twoja|twoich|twoją|cię|tobie|spróbuj|wybierz|sprawdź)\b|\w+(isz|esz)\b)"#
        ]
        let prefixes = ["paywall.", "trial.", "settings.", "common.", "plan.", "period."]
        XCTAssertGreaterThanOrEqual(CoreTextsFormal.texts(for: "de").count, 40)
        for lang in AppLang.codes {
            let overrides = CoreTextsFormal.texts(for: lang)
            XCTAssertNotNil(overrides["settings.privacy.body"], lang)
            let core = try XCTUnwrap(coreTable(lang), "Kern-Texte \(lang) nicht gefunden")
            let shown = core.keys.filter { key in prefixes.contains(where: key.hasPrefix) || key == "error.offline" || key == "error.server" }
            XCTAssertGreaterThan(shown.count, 50, lang)
            for key in shown {
                let text = overrides[key] ?? core[key] ?? ""
                if let pattern = informal[lang] {
                    XCTAssertNil(text.range(of: pattern, options: [.regularExpression, .caseInsensitive]), "\(lang) \(key): \(text)")
                }
            }
            for (key, text) in overrides where key != "settings.privacy.body" {
                XCTAssertNotNil(core[key], "\(lang): \(key) gibt es im Kern nicht")
                if let pattern = informal[lang] {
                    XCTAssertNil(text.range(of: pattern, options: [.regularExpression, .caseInsensitive]), "\(lang) \(key): \(text)")
                }
            }
        }
    }

    // MARK: Abschließen nach Fristende (Sammelklagen-P5)

    func testOverdueCaseCanBeClosed() {
        let cur = Calendar.current
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cur.date(from: DateComponents(year: y, month: m, day: d))! }
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        c.markSent(day(2026, 10, 1))
        let late = day(2026, 12, 20)
        XCTAssertTrue(CaseFlow.isOverdue(c, now: late))
        let first = CaseFlow.actions(c, now: late)
        XCTAssertEqual(first.first, .remind)
        XCTAssertTrue(first.contains(.paid))
        XCTAssertTrue(first.contains(.rejected))
        c.markReminded(day(2026, 11, 1))
        let second = CaseFlow.actions(c, now: late)
        XCTAssertEqual(second.first, .conciliation)
        XCTAssertTrue(second.contains(.paid))
        XCTAssertTrue(second.contains(.rejected))
        c.markPaid(amount: 400, late)
        XCTAssertFalse(c.isOpen)
        XCTAssertEqual(CaseFlow.actions(c, now: late), [])
        let early = CaseFile(kind: .flight, counterparty: "Lufthansa")
        early.markSent(day(2026, 12, 10))
        XCTAssertEqual(CaseFlow.actions(early, now: day(2026, 12, 20)), [.paid, .rejected])
    }

    // MARK: Ball im Feld (Restitu-D1)

    /// Nachprüfung Lauf 4: „25 % des …“ wird nie formatiert (T ohne Argumente), Texte mit Platzhaltern haben kein loses „%“.
    func testPercentSignsAreSafe() throws {
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        let placeholder = try NSRegularExpression(pattern: #"%(\d+\$)?[@dfs]|%%"#)
        for lang in AppLang.codes {
            defaults.set(lang, forKey: AppLang.key)
            for key in ["why.rail.25", "why.rail.50", "why.bus.50", "paywall.sub"] {
                let text = T(key)
                XCTAssertTrue(text.contains("%"), "\(lang) \(key)")
                XCTAssertFalse(text.contains("%%"), "\(lang) \(key)")
                XCTAssertNil(text.range(of: #"%(\d+\$)?[@dfs]"#, options: .regularExpression), "\(lang) \(key) darf keinen Platzhalter haben")
            }
            let url = try XCTUnwrap(AppLang.bundle.url(forResource: "Localizable", withExtension: "strings"))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for (key, text) in table where text.range(of: #"%(\d+\$)?[@dfs]"#, options: .regularExpression) != nil {
                let ns = text as NSString
                let rest = placeholder.stringByReplacingMatches(in: text, range: NSRange(location: 0, length: ns.length), withTemplate: "")
                XCTAssertFalse(rest.contains("%"), "\(lang) \(key): loses Prozentzeichen in einem formatierten Text")
            }
        }
    }

    /// Ein- und Mehrzahl in allen 8 Sprachen: „1 Akte“, „1 entry“.
    func testPluralTexts() {
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        XCTAssertEqual(PluralRule.category(1, language: "en"), "one")
        XCTAssertEqual(PluralRule.category(0, language: "fr"), "one")
        XCTAssertEqual(PluralRule.category(7, language: "pl"), "other")
        for lang in AppLang.codes {
            defaults.set(lang, forKey: AppLang.key)
            for key in ["me.open", "me.done", "case.reasons"] {
                for n in [1, 2] {
                    let text = TPlural(key, count: n, n)
                    XCTAssertFalse(text.contains(key), "\(lang) \(key)")
                    XCTAssertTrue(text.contains("\(n)"), "\(lang) \(key)")
                }
            }
        }
        defaults.set("en", forKey: AppLang.key)
        XCTAssertEqual(TPlural("case.reasons", count: 1, 1), "1 reason")
        XCTAssertEqual(TPlural("case.reasons", count: 4, 4), "4 reasons")
        defaults.set("de", forKey: AppLang.key)
        XCTAssertEqual(TPlural("me.open", count: 1, 1), "1\u{00A0}Akte offen")
        XCTAssertEqual(TPlural("me.open", count: 2, 2), "2\u{00A0}Akten offen")
    }

    /// Lauf 6: Gründe haben eine Art; einschränkende Gründe bekommen keinen Haken.
    func testReasonKinds() {
        for key in ReasonKind.limiting { XCTAssertNotEqual(T(key), key, key) }
        XCTAssertEqual(ReasonKind.of("why.flight.over3h"), .met)
        XCTAssertEqual(ReasonKind.of("why.flight.band400"), .met)
        XCTAssertEqual(ReasonKind.of("why.flight.under3h"), .limit)
        XCTAssertEqual(ReasonKind.of("why.cause.unknown"), .limit)
        XCTAssertEqual(ReasonKind.of("why.flight.outOfScope"), .limit)
        var input = CheckInput()
        input.carrier = "EK"; input.from = "JFK"; input.to = "DXB"; input.delayMinutes = 300
        let r = input.assess()
        XCTAssertEqual(r?.reasonKeys, ["why.flight.outOfScope"])
        XCTAssertFalse(r?.reasonKeys.contains("why.flight.scope") ?? true)
    }

    /// Lauf 6: Zeile in der Kehre nur mit echten Angaben.
    func testRouteLine() {
        let f = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        f.origin = "FRA"; f.destination = "LIS"
        XCTAssertEqual(LeadSentence.routeLine(f), "LH 1172 · FRA → LIS")
        f.destination = ""
        XCTAssertEqual(LeadSentence.routeLine(f), "LH 1172")
        XCTAssertEqual(LeadSentence.routeLine(CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH")), "")
        XCTAssertEqual(LeadSentence.routeLine(CaseFile(kind: .rail, counterparty: "DB", reference: "ICE 123")), "ICE 123")
        XCTAssertEqual(LeadSentence.routeLine(CaseFile(kind: .bus, counterparty: "Flix")), "")
    }

    /// „Sie fordern 400 €.“ Glatte Beträge ohne Cent, krumme mit; Briefe und Listen (`money()`) bleiben genau.
    func testSmoothAmountsHaveNoCentsInSentences() {
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        for code in AppLang.codes {
            defaults.set(code, forKey: AppLang.key)
            XCTAssertFalse(400.0.moneyInSentence.contains("00,") || 400.0.moneyInSentence.contains(".00"), code)
            XCTAssertEqual(400.0.moneyInSentence.filter(\.isNumber), "400", code)
            XCTAssertEqual(84.9.moneyInSentence, 84.9.money(), code)
            XCTAssertEqual(250.01.moneyInSentence, 250.01.money(), code)
            XCTAssertEqual(400.0.money().filter(\.isNumber), "40000", code)
        }
        defaults.set("de", forKey: AppLang.key)
        XCTAssertEqual(400.0.moneyInSentence, "400\u{00A0}€")
        XCTAssertTrue(LeadSentence.spoken(party: "Lufthansa", days: 4, amount: 400).contains("400\u{00A0}€"))
    }

    /// Lauf 6: Vorlesetext der Frist-Kehre am ersten Tag, nach Fristende und bei Frist 2.
    func testDeadlineAccessibility() {
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        defaults.set("de", forKey: AppLang.key)
        let end = Date.now.addingTimeInterval(30 * 86_400)
        XCTAssertTrue(DeadlineSpan.a11y(total: 30, elapsed: 0, end: end, isReminder: false, overdue: false).hasPrefix("Brief heute gesendet"))
        XCTAssertTrue(DeadlineSpan.a11y(total: 14, elapsed: 0, end: end, isReminder: true, overdue: false).hasPrefix("Erinnerung heute gesendet"))
        XCTAssertTrue(DeadlineSpan.a11y(total: 30, elapsed: 30, end: end, isReminder: false, overdue: true).hasPrefix("Frist seit"))
        XCTAssertTrue(DeadlineSpan.a11y(total: 30, elapsed: 26, end: end, isReminder: false, overdue: false).hasPrefix("Frist: Tag\u{00A0}26 von 30"))
        XCTAssertFalse(DeadlineSpan.a11y(total: 30, elapsed: 0, end: end, isReminder: false, overdue: false).contains("Tag 0"))
    }

    /// Lauf 5 D1: Frist-Kehre verhältnisgleich – ein Stück je Fristtag, verstrichene Tage gefüllt, „heute“ an der Grenze.
    func testDeadlineIsProportional() throws {
        let cur = Calendar.current
        let today = cur.startOfDay(for: .now)
        func day(_ n: Int) -> Date { cur.date(byAdding: .day, value: n, to: today)! }
        // Beispielfall der Bildschirmfotos: Brief vor 26 Tagen, Frist 1 (30 Tage) → 26 von 30, noch 4 Tage.
        let lh = CaseFile(kind: .flight, counterparty: "Lufthansa")
        lh.markSent(day(-26))
        let d = try XCTUnwrap(DeadlineSpan.days(lh))
        XCTAssertEqual(d.total, 30)
        XCTAssertEqual(d.elapsed, 26)
        XCTAssertEqual(Deadlines.daysLeft(until: lh.activeDeadline!), d.total - d.elapsed)
        XCTAssertEqual(DeadlineSpan(file: lh)?.left, 4)
        XCTAssertEqual(BandRule.doneShare(left: 4), 26.0 / 30.0, accuracy: 0.0001)
        // Frist 2: 14 Tage, im selben Maßstab.
        lh.markReminded(day(-3))
        let second = try XCTUnwrap(DeadlineSpan.days(lh))
        XCTAssertEqual(second.total, 14)
        XCTAssertEqual(second.elapsed, 3)
        // Überfällig: alles gefüllt, nie mehr als die Frist.
        let late = CaseFile(kind: .rail, counterparty: "DB")
        late.markSent(day(-45))
        XCTAssertEqual(try XCTUnwrap(DeadlineSpan.days(late)).elapsed, 30)
        XCTAssertEqual(DeadlineSpan(file: late)?.left, -1)
        XCTAssertEqual(BandRule.openDays(left: -1), 0)
        // Ohne laufende Frist kein Band (Entwurf, Verbandsklage, erledigt).
        XCTAssertNil(DeadlineSpan.days(CaseFile(kind: .flight, counterparty: "X")))
        let proceeding = CaseFile(kind: .proceeding, counterparty: "Y")
        proceeding.markRegistered(day(-2))
        XCTAssertNil(DeadlineSpan.days(proceeding))
        for n in 0...30 {
            let c = CaseFile(kind: .flight, counterparty: "Z")
            c.markSent(day(-n))
            let x = try XCTUnwrap(DeadlineSpan.days(c))
            XCTAssertEqual(x.elapsed, n, "\(n)")
            // Am letzten Tag bleibt die Spitze hell.
            XCTAssertEqual(DeadlineSpan(file: c).map { BandRule.openDays(left: $0.left) }, max(30 - n, 1), "\(n)")
        }
    }

    // MARK: Erinnerungen und Anschreiben

    func testReminderPlans() {
        let c = CaseFile(kind: .flight, counterparty: "LH", reference: "LH 1172")
        c.markSent(date(2026, 11, 14))
        let draft = CaseFile(kind: .flight, counterparty: "FR")
        draft.travelDate = date(2026, 5, 1)
        let plans = ReminderPlanner.plans(cases: [c, draft], calendar: cal)
        XCTAssertEqual(plans.count, 2)
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("restitu.due.") })
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("restitu.lim.") })
    }

    func testLetterContainsFactsAndAmount() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.origin = "FRA"; c.destination = "LIS"; c.amountLow = 400; c.amountHigh = 400
        c.travelDate = date(2026, 11, 14); c.passengerName = "Erika Mustermann"
        let text = LetterBuilder.full(c)
        XCTAssertTrue(text.contains("LH 1172"))
        XCTAssertTrue(text.contains("FRA"))
        XCTAssertTrue(text.contains("Erika Mustermann"))
        XCTAssertTrue(text.contains("400"))
        XCTAssertEqual(LetterBuilder.fields(c).count, 4)
    }

    func testLetterNamesTheDisruptionPrecisely() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.reasonKeys = ["why.flight.scope", "why.flight.over3h"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.delay")
        c.reasonKeys = ["why.flight.scope", "why.flight.cancelShortNotice"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.cancel")
        c.reasonKeys = ["why.flight.denied"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.denied")
    }

    // MARK: Gestaltung 25.12.2026 (Brief, Fristen-Reihenfolge, Bezahlseite)

    func testPlaceComesFromTheAddress() {
        XCTAssertEqual(LetterBuilder.place("Musterweg 1, 60311 Frankfurt am Main"), "Frankfurt am Main")
        XCTAssertEqual(LetterBuilder.place("ul. Prosta 1\n00-838 Warszawa"), "Warszawa")
        XCTAssertEqual(LetterBuilder.place("Rua A 1, 1000-001 Lisboa"), "Lisboa")
        XCTAssertEqual(LetterBuilder.place("Dorfstraße 12"), "", "ohne Postleitzahl kein erfundener Ort")
    }

    func testLetterSheetAndTextAreTheSameLetter() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.origin = "FRA"; c.destination = "LIS"; c.travel = date(2026, 11, 15)
        c.disruptionRaw = Disruption.delay.rawValue; c.delayMinutes = 220
        c.amountLow = 400; c.amountHigh = 400; c.sourceKey = "src.eu261"
        c.passengerName = "Erika Mustermann"; c.address = "Musterweg 1, 60311 Frankfurt am Main"
        let sent = date(2026, 11, 29)
        let parts = LetterBuilder.parts(c, now: sent)
        XCTAssertEqual(parts.sender, ["Erika Mustermann", "Musterweg 1", "60311 Frankfurt am Main"])
        XCTAssertTrue(parts.placeAndDate.hasPrefix("Frankfurt am Main, "))
        XCTAssertEqual(parts.text, LetterBuilder.full(c, now: sent))
        XCTAssertNil(LetterBuilder.sentParts(c, reminder: false), "noch nichts verschickt")
        c.letterText = parts.text
        c.markSent(sent)
        XCTAssertEqual(LetterBuilder.sentParts(c, reminder: false), parts)
        c.letterText = "Mein eigener Wortlaut"
        XCTAssertNil(LetterBuilder.sentParts(c, reminder: false), "gespeicherter Wortlaut geht vor")
    }

    func testCityNamesFollowTheLanguage() {
        for (code, row) in CityNames.table { XCTAssertEqual(row.count, 8, code) }
        XCTAssertEqual(CityNames.name("LIS", language: "de"), "Lissabon")
        XCTAssertEqual(CityNames.name("LIS", language: "pt"), "Lisboa")
        XCTAssertNil(CityNames.name("XXX", language: "de"))
    }

    @MainActor
    func testAgendaShowsEveryOpenCaseOnce() {
        let now = date(2026, 12, 25)
        func sent(_ name: String, _ day: Date) -> CaseFile {
            let c = CaseFile(kind: .flight, counterparty: name)
            c.markSent(day)
            return c
        }
        let late = sent("Spät", date(2026, 12, 20)), early = sent("Früh", date(2026, 12, 1))
        let draft = CaseFile(kind: .rail, counterparty: "Entwurf")
        let paid = sent("Bezahlt", date(2026, 11, 1))
        paid.markPaid(amount: 10, date(2026, 11, 20))
        let agenda = Agenda([late, draft, paid, early], now: now) { _ in nil }
        XCTAssertEqual(agenda.lead?.counterparty, "Früh")
        XCTAssertEqual(agenda.yours.map(\.counterparty), ["Entwurf"])
        XCTAssertEqual(agenda.later.map(\.counterparty), ["Spät"])
    }

    /// Die Rechnung auf der Bezahlseite (zwei Fälle, 800 €) zieht Provision und Abopreis wirklich ab.
    func testPlusBill() {
        XCTAssertEqual(PlusBill.withPortal, 560, accuracy: 0.001)
        XCTAssertEqual(PlusBill.withPlus(yearly: 19.99), 780.01, accuracy: 0.001)
    }

    func testChargeLineNamesDayAndPrice() {
        let trial = PlusPlan(id: "y", isYearly: true, price: "19,99 €", trialDays: 7)
        let line = trial.chargeLine(now: date(2026, 12, 27), calendar: cal) // weit genug nach Neujahr, damit die Zeitzone des Rechners nichts ändert
        XCTAssertTrue(line.contains("2027"), line)
        XCTAssertTrue(line.contains("19,99 €"), line)
        let monthly = PlusPlan(id: "m", isYearly: false, price: "2,99 €")
        XCTAssertFalse(monthly.chargeLine().contains("%"))
        XCTAssertNotEqual(trial.button, monthly.button)
        XCTAssertNotEqual(trial.chargeLine(), PlusPlan(id: "t", isYearly: false, price: "19,99 €", trialDays: 7).chargeLine())
    }

    /// „30 %“, „4 Tage“ und „Nr. 261“ brechen nie um.
    func testNumbersStayWithTheirUnit() throws {
        for lang in AppLang.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["deadlines.days", "common.hm", "why.flight.band400"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertTrue(text.contains("\u{00A0}"), "\(lang) \(key): \(text)")
            }
        }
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
