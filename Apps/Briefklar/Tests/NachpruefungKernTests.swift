import XCTest
@testable import PhotoCore
@testable import Briefklar

/// Punkte der Nachprüfung vom 28.12.2026, die den Kern benutzen: Dienst ohne Adresse, Schwärzen, Datenblatt, Zwischenspeicher.
@MainActor
final class NachpruefungKernTests: XCTestCase {
    private func emptyDefaults() throws -> UserDefaults {
        let name = "nachpruefung.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        addTeardownBlock { defaults.removePersistentDomain(forName: name) }
        return defaults
    }

    // MARK: N3 Ohne Adresse des Dienstes nie der Beispielbrief

    func testWithoutServiceNoExampleIsShownAsOwnResult() throws {
        let defaults = try emptyDefaults()
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        var config = AppRecipe.config
        config.proxy = ProxyConfig(baseURL: nil, sharedSecret: "")
        let core = AppRecipe.makeCore(defaults: defaults, config: config)
        XCTAssertFalse(core.analysis.isDemo)
        XCTAssertFalse(AppRecipe.canExplain(core), "die Meldung kommt vor der Kamera, nichts wird gezählt")
        config.proxy = ProxyConfig(baseURL: URL(string: "https://example.com"), sharedSecret: "")
        XCTAssertTrue(AppRecipe.canExplain(AppRecipe.makeCore(defaults: defaults, config: config)))
        // Nur die automatischen Bildschirmfotos bekommen das Beispiel.
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.demoResult(defaults: defaults))
    }

    // MARK: N8 Versicherungsnummern

    func testInsuranceNumbersAreCovered() {
        let config = RedactionConfig(keywords: AppRecipe.redactedWords, searchedTopShare: 1, hint: "")
        let box = CGRect(x: 0.1, y: 0.2, width: 0.5, height: 0.02)
        for line in ["Versicherungsnummer 65 170839 J 003", "Versicherungs-Nr.: 65 170839 J 003", "Vers.-Nr. 65170839J003", "VSNR 65170839J003",
                     "KV-Nr. A123456789", "KVNR: A123456789", "Krankenversichertennummer A123456789", "SV-Nr. 1234 010180", "SVNR 1234 010180",
                     "AHV-Nr. 756.1234.5678.97", "AHV Nr. 756.1234.5678.97", "Versicherten-Nr. A123456789", "geboren am 1.1.1980", "Geburtsdatum: 1.1.1980",
                     "Date de naissance 1.1.1980", "Sozialversicherungsnummer 1234 010180", "Rentenversicherungsnummer 65 170839 J 003"] {
            XCTAssertEqual(Redaction.rects(from: [(line, box)], config: config).count, 1, line)
        }
        for line in ["Aktenzeichen 123/456/7890", "Kundennummer 4711", "IBAN DE89 3704 0044 0532 0130 00", "Sozialversicherungsbeiträge 412,00 €",
                     "Rechtsbehelfsbelehrung", "Bitte zahlen Sie bis 14.12.2026"] {
            XCTAssertTrue(Redaction.rects(from: [(line, box)], config: config).isEmpty, line)
        }
    }

    /// Briefkopf mit zwei Spalten: links Anschrift und Versichertennummer, rechts Datum und Aktenzeichen. Der Balken reicht bis zum rechten Rand.
    /// Steht das Briefdatum in derselben Zeile, ist es verdeckt: Dann fragt die App nach (`Covered`), und der Hinweis am Foto nennt das Wegtippen.
    func testLetterheadBarsLeaveDeadlinesReadable() throws {
        let config = RedactionConfig(keywords: AppRecipe.redactedWords, searchedTopShare: 1, hint: "")
        func left(_ y: Double) -> CGRect { CGRect(x: 0.08, y: y, width: 0.32, height: 0.014) }
        func right(_ y: Double) -> CGRect { CGRect(x: 0.62, y: y, width: 0.28, height: 0.014) }
        let sender = ("Krankenkasse Muster", CGRect(x: 0.08, y: 0.05, width: 0.3, height: 0.02))
        let address = [("Erika Beispiel", left(0.16)), ("Musterweg 5", left(0.18)), ("12345 Musterstadt", left(0.20))]
        let body = [("Der Widerspruch ist innerhalb eines Monats nach Bekanntgabe einzulegen.", CGRect(x: 0.08, y: 0.52, width: 0.8, height: 0.014)),
                    ("Bitte zahlen Sie 412,00 € bis zum 14.12.2026.", CGRect(x: 0.08, y: 0.56, width: 0.6, height: 0.014)),
                    ("IBAN DE89 3704 0044 0532 0130 00", CGRect(x: 0.08, y: 0.60, width: 0.5, height: 0.014))]
        func covered(_ lines: [(String, CGRect)]) -> [String] {
            let bars = Redaction.rects(from: lines, config: config, year: 2026)
            return lines.filter { line in bars.contains { $0.intersects(line.1.insetBy(dx: 0.002, dy: line.1.height * 0.4)) } }.map(\.0)
        }
        // Eigene Zeilen: Nur die Versichertennummer liegt unter dem Balken.
        let apart = [sender] + address + [("Datum: 20.11.2026", right(0.16)), ("Aktenzeichen: 123/456", right(0.18)),
                                          ("Versichertennummer: A123456789", left(0.30))] + body
        XCTAssertEqual(covered(apart), ["Versichertennummer: A123456789"])
        // Dieselbe Zeile: Das Briefdatum neben der Versichertennummer bleibt frei (Kern-Paket 1), das Aktenzeichen neben dem Geburtsdatum ist verdeckt.
        // Frist, Betrag und IBAN im Text bleiben frei.
        let level = [sender] + address + [("Versichertennummer: A123456789", left(0.30)), ("Datum: 20.11.2026", right(0.30)),
                                          ("Geburtsdatum: 1.1.1980", left(0.33)), ("Aktenzeichen: 123/456", right(0.33))] + body
        XCTAssertEqual(covered(level), ["Versichertennummer: A123456789", "Geburtsdatum: 1.1.1980", "Aktenzeichen: 123/456"])
        // Deshalb nennt der Hinweis am Foto in jeder Sprache den Ausweg.
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for (language, word) in ["de": "tippe ihn weg", "en": "tap it", "fr": "touchez-la", "es": "tócala", "it": "toccala", "pt": "toque nela", "nl": "tik hem dan weg", "pl": "dotknij go"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            XCTAssertTrue(T("redact.own.hint").contains(word), language)
        }
    }

    /// N22: Steht in der Zeile „Anschrift:“ oder „Adresse:“, bleibt sie samt Frist, Betrag und Termin lesbar.
    func testDeadlinesBesideAddressWordsStayReadable() {
        let config = RedactionConfig(keywords: AppRecipe.redactedWords, searchedTopShare: 1, hint: "")
        for line in ["Der Widerspruch ist bis 14.12.2026 zu richten an folgende Anschrift:", "Bitte schicken Sie das Formular bis spätestens 14.12.2026 an die Adresse:",
                     "Überweisen Sie 412,00 € bis 14.12.2026. Kontoinhaber, Adresse: Stadtkasse", "Termin am 14.12.2026 um 9 Uhr, Adresse: Rathausplatz 1",
                     "Datum: 14.12.2026, 9:00 Uhr, Anschrift: Gericht, Saal 3", "E-Mail-Adresse: amt@stadt.de Frist: 14.12.2026",
                     "Send the appeal by 14.12.2026 to this address:", "Envoyez le recours avant le 14.12.2026 à cette adresse :", "Envíe el recurso antes del 14.12.2026 a la siguiente dirección:",
                     "Inviare il ricorso entro il 14.12.2026 al seguente indirizzo:", "Envie o recurso até 14.12.2026 para a seguinte morada:",
                     "Stuur het bezwaar vóór 14.12.2026 naar dit adres:", "Odwołanie proszę wysłać do 14.12.2026 na adres:"] {
            XCTAssertTrue(Redaction.rects(from: [(line, CGRect(x: 0.1, y: 0.2, width: 0.7, height: 0.014))], config: config, year: 2026).isEmpty, line)
        }
        // Dafür sagt der Hinweis am Foto in jeder Sprache, dass man Name und Adresse selbst abdeckt.
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for (language, word) in ["de": "Name und Adresse", "en": "name and address", "fr": "nom et adresse", "es": "nombre y dirección", "it": "nome e indirizzo", "pt": "nome e morada", "nl": "naam en adres", "pl": "nazwisku i adresie"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            XCTAssertTrue(T("redact.own.hint").contains(word), language)
        }
    }

    // MARK: Kern-Paket 2

    /// Fristen und Warnungen kommen nie aus einer gemerkten Antwort, und kein Text sagt etwas anderes.
    func testAnswersAreNeverReused() {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for (language, word) in ["de": "zwischengespeichert", "en": "cached", "fr": "en mémoire", "es": "resultados guardados", "it": "in memoria", "pt": "em memória", "nl": "tijdelijk bewaard", "pl": "zapisane wyniki"] {
            UserDefaults.standard.set(language, forKey: AppLang.key)
            XCTAssertFalse(T("settings.delete.message").contains(word), language)
        }
    }

    /// Beträge folgen der Sprache des Textes, nicht dem Land des iPhones.
    func testAmountsFollowTheTextLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(Letters.shortMoney(34.99).hasPrefix("34,99"))
        UserDefaults.standard.set("en", forKey: AppLang.key)
        XCTAssertTrue(Letters.shortMoney(34.99).contains("34.99"))
        UserDefaults.standard.set("pt", forKey: AppLang.key)
        XCTAssertTrue(Letters.shortMoney(34.99).hasPrefix("34,99"))
        XCTAssertEqual(AppLang.numbers, TextLanguage.numbers(language: "pt", device: .current))
    }

    // MARK: K1 Datenblatt für Apple

    func testPrivacyManifestNamesDeviceIDAndFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let apis = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(reasons?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
        let data = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(data.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
    }

    // MARK: K12 Löschen nennt, was bleibt

    func testDeleteQuestionNamesWhatStays() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(T("settings.delete.message").contains("Gerätekennung"))
        XCTAssertTrue(T("settings.delete.message").contains("Gratis-Briefe"))
    }

    // MARK: K13 Zwischenspeicher

    func testOldCachedResultsAreRemovedAtStart() throws {
        XCTAssertEqual(StaleResults.folder, ResultCache.directory)
        XCTAssertEqual(StaleResults.maxAge, ResultCache.maxAge)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        ResultCache.store(Data("{}".utf8), for: "alt", in: folder)
        ResultCache.store(Data("{}".utf8), for: "neu", in: folder)
        let old = folder.appendingPathComponent("alt.json")
        try FileManager.default.setAttributes([.modificationDate: Date.now.addingTimeInterval(-15 * 24 * 3600)], ofItemAtPath: old.path)
        StaleResults.prune(in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: old.path))
        XCTAssertNotNil(ResultCache.load("neu", in: folder))
    }
}
