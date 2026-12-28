import PDFKit
import PhotoCore
import SwiftData
import SwiftUI
import XCTest
@testable import Zeilenweise

/// Gewählte Lesart, Handänderung, Verschiebung, Übersetzung: Was der Nutzer ändert, steht überall gleich da.
@MainActor
final class PageLogicTests: XCTestCase {
    private func demo() throws -> HandwritingReading { try XCTUnwrap(Samples.reading("wilhelm")) }

    private func reading(_ json: String) throws -> HandwritingReading {
        try JSONDecoder().decode(HandwritingReading.self, from: Data(json.utf8))
    }

    // MARK: P2 – Lesart

    func testReadingNeverChangesPartOfALongerWord() throws {
        let page = try reading(#"""
        {"lines":[{"page":1,"line":1,"top":0.1,"bottom":0.2,"original":"Hansens Haus kaufte Hans von Hansen","modern":"Hansens Haus kaufte Hans von Hansen",
        "translation":"x","legibility":"unsure","uncertain_words":[{"text":"Hans","readings":[{"text":"Haus","confidence":"low"}],"term":""}]}]}
        """#)
        let line = page.lines[0]
        var text = PageText(page, baseLanguage: "en")
        text.choose("Jens", line: line, word: line.uncertainWords[0])
        XCTAssertEqual(text.original(line), "Hansens Haus kaufte Jens von Hansen")
        XCTAssertEqual(text.modern(line), "Hansens Haus kaufte Jens von Hansen")
    }

    func testNthPlaceAndSeparateModernSpelling() throws {
        let page = try reading(#"""
        {"lines":[{"page":1,"line":1,"top":0.1,"bottom":0.2,"original":"der Sohn der Thuer, der alten","modern":"der Sohn der Tür, der alten","translation":"x",
        "legibility":"unsure","uncertain_words":[
        {"text":"der","text_original":"der","nth_original":3,"text_modern":"der","nth_modern":3,"readings":[{"text":"den","modern":"den","confidence":"low"}],"term":""},
        {"text":"Thuer","text_original":"Thuer","nth_original":1,"text_modern":"Tür","nth_modern":1,"readings":[{"text":"Thier","modern":"Tier","confidence":"low"}],"term":""}]}]}
        """#)
        let line = page.lines[0]
        var text = PageText(page, baseLanguage: "en")
        text.choose("den", line: line, word: line.uncertainWords[0])
        text.choose("Thier", line: line, word: line.uncertainWords[1])
        XCTAssertEqual(text.original(line), "der Sohn der Thier, den alten")
        XCTAssertEqual(text.modern(line), "der Sohn der Tier, den alten")
        XCTAssertTrue(text.line(line, language: "en").translationIsStale)
    }

    func testChosenNameAndDateReachTheEvent() throws {
        let page = try reading(#"""
        {"title":"Taufe Johann Meyer","lines":[
        {"page":1,"line":1,"top":0.1,"bottom":0.2,"original":"den 14. Martii Johann Meyer","modern":"den 14. März Johann Meyer","translation":"x","legibility":"unsure",
        "uncertain_words":[{"text":"Meyer","readings":[{"text":"Weyer","confidence":"medium"}],"term":""},{"text":"14","readings":[{"text":"19","confidence":"low"}],"term":""}]}],
        "people":[{"name":"Johann Meyer","role":"","uncertain":false}],
        "events":[{"kind":"baptism","person":"Johann Meyer","date":"1843-03-14","place":"Meyerhof","quote":"","uncertain":false,"page":1,"line":1}]}
        """#)
        let line = page.lines[0]
        var text = PageText(page, baseLanguage: "en")
        text.choose("Weyer", line: line, word: line.uncertainWords[0])
        text.choose("19", line: line, word: line.uncertainWords[1])
        XCTAssertEqual(text.events.first?.person, "Johann Weyer")
        XCTAssertEqual(text.events.first?.date, "1843-03-19")
        XCTAssertEqual(text.events.first?.place, "Meyerhof", "Wortteil im Ort bleibt")
        XCTAssertEqual(text.mainPerson, "Johann Weyer")
        XCTAssertEqual(text.renamed(page.title), "Taufe Johann Weyer")
        let saved = SavedDocument(reading: page, pages: [], targetLanguage: "en", edits: text.edits)
        XCTAssertEqual(saved.person, "Johann Weyer")
        let fact = try XCTUnwrap(FactList.facts(of: XCTUnwrap(saved.page), person: "Johann Weyer").first { $0.title.hasPrefix("Meyerhof") })
        XCTAssertTrue(fact.title.contains("19"), fact.title)
        XCTAssertTrue(fact.isUncertain, "Das Jahr steht nicht in der Zeile")
    }

    func testPagesFromOlderVersionsKeepTheirChoices() throws {
        let page = try demo()
        let old = SavedDocument(reading: page, pages: [], targetLanguage: "en")
        old.editsData = nil
        old.chosenReadings = ["1-8|Heister": "Meister"]
        XCTAssertTrue(try XCTUnwrap(old.page).modern(page.lines[7]).contains("Meister"))
    }

    // MARK: P4 / P5 – Zeile ändern und verschieben

    func testHandEditShowsInFolderCopyAndPDF() throws {
        let page = try demo()
        let line = page.lines[4]
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let document = SavedDocument(reading: page, pages: [], targetLanguage: "en")
        container.mainContext.insert(document)
        var text = try XCTUnwrap(document.page)
        text.correct(line, original: "Das Essen ist schlecht", modern: "Das Essen ist schlecht.", translation: "The food is bad.", language: "en")
        document.apply(text.edits)
        try container.mainContext.save()

        let stored = try XCTUnwrap(ModelContext(container).fetch(FetchDescriptor<SavedDocument>()).first?.page)
        let now = stored.line(line, language: "en")
        XCTAssertEqual(now.modern, "Das Essen ist schlecht.")
        XCTAssertFalse(now.translationIsStale)
        XCTAssertTrue(now.isEdited)
        let layers = PageText.Layers(original: false, modern: true, translation: true)
        XCTAssertTrue(stored.plainText(title: "T", layers: layers, language: "en", footer: "f").contains("Das Essen ist schlecht."))
        let url = try XCTUnwrap(PDFExport.make(page: stored, title: "T", strips: nil, layers: layers, language: "en"))
        let pdf = try XCTUnwrap(PDFDocument(url: url)?.string)
        XCTAssertTrue(pdf.contains("Das Essen ist schlecht."), pdf)
        XCTAssertTrue(pdf.contains("The food is bad."), pdf)
        ExportFolder.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        text.reset(line)
        XCTAssertEqual(text.modern(line), line.modern)
    }

    /// Ausschnitte laden erst nach dem Anzeigen. Wird die Seite dazwischen gelöscht, darf die App nicht abstürzen.
    func testDeletedPageStillShownDoesNotCrash() async throws {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let photo = try XCTUnwrap(Samples.sources().first?.images().first?.jpegData(compressionQuality: 0.5))
        let document = SavedDocument(reading: try demo(), pages: [photo], targetLanguage: "en")
        document.person = "Fanny"
        container.mainContext.insert(document)
        try container.mainContext.save()
        let source = try XCTUnwrap(PageSource(document))
        XCTAssertEqual(source.images().count, 1)
        XCTAssertTrue(source.subtitle.contains("Fanny"))

        CutStore.clear()
        container.mainContext.delete(document)
        try container.mainContext.save()
        XCTAssertNil(source.saved)
        XCTAssertTrue(source.images().isEmpty)
        XCTAssertFalse(source.subtitle.contains("Fanny"))
        _ = source.shown
        let line = try XCTUnwrap(source.page.reading.lines.first)
        let cut = await CutStore.cut(source, [line])
        XCTAssertNil(cut)
    }

    func testMovedStripIsSavedAndCutElsewhere() throws {
        let page = try demo()
        let line = page.lines[3]
        let document = SavedDocument(reading: page, pages: [], targetLanguage: "en")
        var text = try XCTUnwrap(document.page)
        text.move(line, to: 0.03, withLinesBelow: true)
        document.apply(text.edits)
        let stored = try XCTUnwrap(document.page)
        XCTAssertEqual(stored.position(line).top, line.top + 0.03, accuracy: 0.0001)
        XCTAssertEqual(stored.position(page.lines[4]).top, page.lines[4].top + 0.03, accuracy: 0.0001)
        XCTAssertEqual(stored.position(page.lines[2]).top, page.lines[2].top, accuracy: 0.0001)
        text.move(line, to: 5, withLinesBelow: false)
        XCTAssertLessThanOrEqual(text.position(line).bottom, 1.0001)
    }

    /// Der verschobene Streifen zeigt wirklich eine andere Stelle des Fotos.
    func testMovedStripShowsAnotherPartOfThePhoto() async throws {
        let size = CGSize(width: 200, height: 1000)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill(); ctx.fill(CGRect(origin: .zero, size: size))
            UIColor.black.setFill(); ctx.fill(CGRect(x: 0, y: 500, width: 200, height: 500))
        }
        func brightness(_ image: UIImage) throws -> UInt8 {
            var pixel: [UInt8] = [128]
            let cg = try XCTUnwrap(image.cgImage)
            pixel.withUnsafeMutableBytes { raw in
                CGContext(data: raw.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(),
                          bitmapInfo: CGImageAlphaInfo.none.rawValue)?.draw(cg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            }
            return pixel[0]
        }
        var page = try demo()
        page.lines = [ReadLine(page: 1, line: 1, top: 0.2, bottom: 0.3, original: "a", modern: "a", translation: "", legibility: .sure)]
        let line = page.lines[0]
        var text = PageText(page, baseLanguage: "en")
        let strips = PageStrips(pages: [photo])
        await strips.prepare(page.lines, in: text)
        XCTAssertGreaterThan(try brightness(XCTUnwrap(strips.cut(of: line)?.image)), 200)
        text.move(line, to: 0.5, withLinesBelow: false)
        await strips.prepare(page.lines, in: text)
        XCTAssertLessThan(try brightness(XCTUnwrap(strips.cut(of: line)?.image)), 50)
    }

    // MARK: P6 – Übersetzung

    private final class Relay: URLProtocol {
        static var bodies: [[String: Any]] = []
        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            var data = Data()
            if let stream = request.httpBodyStream {
                stream.open()
                var buffer = [UInt8](repeating: 0, count: 4096)
                while case let n = stream.read(&buffer, maxLength: 4096), n > 0 { data.append(buffer, count: n) }
                stream.close()
            }
            let body = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
            Self.bodies.append(body)
            let context = body["context"] as? [String: String] ?? [:]
            let lines = context.filter { $0.key.hasPrefix("line_") }.map { ["key": String($0.key.dropFirst(5)), "translation": "FR " + $0.value] }
            let answer = (try? JSONSerialization.data(withJSONObject: ["result": ["lines": lines]])) ?? Data()
            client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: answer)
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}
    }

    func testPageSwitchesFromEnglishToFrench() async throws {
        let page = try demo()
        var text = PageText(page, baseLanguage: "en")
        XCTAssertTrue(text.untranslated(in: "en").isEmpty)
        let open = text.untranslated(in: "fr").map { LineTranslator.Line(id: $0.id, text: text.modern($0) + " \(UUID().uuidString)") }
        XCTAssertEqual(open.count, 14)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Relay.self]
        let client = AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
                                    session: URLSession(configuration: configuration))
        Relay.bodies = []
        let found = try await LineTranslator.translate(open, from: "de", to: "fr", client: client, isSample: false, isSwitchedOn: true)
        XCTAssertEqual(Relay.bodies.first?["app"] as? String, "zeilenweise_uebersetzen")
        XCTAssertEqual((Relay.bodies.first?["images"] as? [String])?.count, 0, "Es geht kein Foto hinaus")
        XCTAssertEqual((Relay.bodies.first?["context"] as? [String: String])?["target_language"], "fr")
        XCTAssertEqual(found.count, 14)
        text.store(found.mapValues { LineTranslation(text: $0.text, source: String($0.source.dropLast(37))) }, language: "fr")
        let now = text.line(page.lines[2], language: "fr")
        XCTAssertTrue(now.translation.hasPrefix("FR mir nicht bestimmt"), now.translation)
        XCTAssertFalse(now.translationIsStale)
        XCTAssertEqual(text.line(page.lines[2], language: "en").translation, page.lines[2].translation)
    }

    private func relayClient(consent: AIService? = nil) -> AnalysisClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Relay.self]
        Relay.bodies = []
        return AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
                              consentService: consent, session: URLSession(configuration: configuration))
    }

    /// Der Schalter ist aus (Ja des Inhabers fehlt): nichts wird verschickt und nichts angeboten.
    func testNothingIsSentWhileTheSwitchIsOff() async throws {
        XCTAssertFalse(LineTranslator.isSwitchedOn, "Einschalten nur mit dem Ja des Inhabers")
        let client = relayClient()
        let lines = [LineTranslator.Line(id: "1-1", text: "Liebe Mutter \(UUID().uuidString)")]
        do {
            _ = try await LineTranslator.translate(lines, from: "de", to: "fr", client: client, isSample: false)
            XCTFail("hätte abbrechen müssen")
        } catch { XCTAssertEqual(error as? LineTranslator.Problem, .switchedOff) }
        XCTAssertTrue(Relay.bodies.isEmpty)
        let page = PageText(try demo(), baseLanguage: "en")
        XCTAssertEqual(LineTranslator.languages(for: page), ["en"], "Nur die Übersetzung aus der Lesung ist wählbar")
        XCTAssertEqual(LineTranslator.languages(for: page, isSwitchedOn: true).count, AppLang.codes.count - 1)
    }

    func testNothingIsSentWithoutConsent() async throws {
        let service = AIService(name: "Testdienst \(UUID().uuidString)", privacy: URL(string: "https://example.invalid")!)
        let client = relayClient(consent: service)
        let lines = [LineTranslator.Line(id: "1-1", text: "Liebe Mutter \(UUID().uuidString)")]
        do {
            _ = try await LineTranslator.translate(lines, from: "de", to: "fr", client: client, isSample: false, isSwitchedOn: true)
            XCTFail("hätte abbrechen müssen")
        } catch {
            guard case AnalysisError.consentMissing = error else { return XCTFail("\(error)") }
        }
        XCTAssertTrue(Relay.bodies.isEmpty)
    }

    /// Der Vermittler kürzt jeden Wert auf 300 Zeichen: Längere Zeilen gehen darum in Stücken hinaus.
    func testLongLinesAreTranslatedCompletely() async throws {
        let long = (0..<90).map { "Wort\($0)" }.joined(separator: " ") + " " + UUID().uuidString
        XCTAssertGreaterThan(long.count, 600)
        let found = try await LineTranslator.translate([LineTranslator.Line(id: "1-1", text: long), LineTranslator.Line(id: "1-2", text: "Ende")],
                                                       from: "de", to: "fr", client: relayClient(), isSample: false, isSwitchedOn: true)
        let context = try XCTUnwrap(Relay.bodies.first?["context"] as? [String: String])
        XCTAssertTrue(context.values.allSatisfy { $0.count <= 300 })
        XCTAssertEqual(found["1-1"]?.text.replacingOccurrences(of: "FR ", with: ""), long)
        XCTAssertEqual(found["1-2"]?.text, "FR Ende")
    }

    func testSamplePageSpeaksTheChosenLanguage() throws {
        let page = try demo()
        let french = LineTranslator.sampleReading(page, in: "fr")
        XCTAssertEqual(french.language, "fr")
        XCTAssertEqual(french.reading.lines[0].translation, LineTranslator.samples["fr"]?[page.lines[0].modern])
        XCTAssertEqual(LineTranslator.sampleReading(page, in: "de").language, "en")
    }

    func testSampleTranslationsMatchTheSamplePage() async throws {
        let page = try demo()
        let text = PageText(page, baseLanguage: "en")
        let client = AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data())
        for code in AppLang.codes {
            let lines = page.lines.map { LineTranslator.Line(id: $0.id, text: text.modern($0)) }
            let found = try await LineTranslator.translate(lines, from: "de", to: code, client: client, isSample: true, isSwitchedOn: true)
            XCTAssertEqual(found.count, 14, code)
        }
    }

    func testLineKeysGoThereAndBack() {
        for index in 0..<LineTranslator.batch { XCTAssertEqual(LineTranslator.index(of: LineTranslator.key(index)), index) }
        XCTAssertNil(LineTranslator.index(of: "a1"))
    }

    // MARK: P13 – überall dieselbe Aussage

    private func texts(_ code: String) throws -> [String: String] {
        let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
        let url = try XCTUnwrap(bundle.url(forResource: "Localizable", withExtension: "strings"))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    func testPrivacyTextsSayTheSameInEveryLanguage() throws {
        let country = ["de": "Land", "en": "country", "fr": "pays", "es": "país", "it": "Paese", "pt": "país", "nl": "land", "pl": "kraj"]
        let briefly = ["de": "kurz vorhalten", "en": "briefly", "fr": "brièvement", "es": "brevemente", "it": "per breve tempo", "pt": "breves instantes",
                       "nl": "kort bewaren", "pl": "krótko przechowywać"]
        for code in AppLang.codes {
            let all = try texts(code)
            for key in ["q.welcome.foot", "scan.privacy", "me.data.text", "core.settings.privacy.body"] {
                XCTAssertTrue(try XCTUnwrap(all[key]).contains(try XCTUnwrap(briefly[code])), "\(code) \(key): Der Dienst kann Anfragen kurz vorhalten")
            }
            for key in ["consent.note", "me.data.text", "core.settings.privacy.body"] {
                XCTAssertTrue(try XCTUnwrap(all[key]).contains(try XCTUnwrap(country[code])), "\(code) \(key): Das Land geht mit")
            }
            // Solange der Schalter aus ist, verspricht kein sichtbarer Text ein Neu-Übersetzen.
            let renew = try XCTUnwrap(all["translation.renew"]).lowercased()
            for (key, text) in all where !key.hasPrefix("translation.") { XCTAssertFalse(text.lowercased().contains(renew), "\(code) \(key)") }
        }
    }

    func testPrivacyManifestNamesEverythingSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let types = try XCTUnwrap(NSDictionary(contentsOf: url)?["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let names = Set(types.compactMap { $0["NSPrivacyCollectedDataType"] as? String })
        XCTAssertEqual(names, ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"])
        // Einstellungen und Dateizeiten (Zwischenspeicher der Auswertungen), jeweils mit dem erlaubten Grund.
        let used = try XCTUnwrap(NSDictionary(contentsOf: url)?["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: used.compactMap { item in
            (item["NSPrivacyAccessedAPIType"] as? String).map { ($0, item["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []) }
        })
        XCTAssertEqual(reasons, ["NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1"], "NSPrivacyAccessedAPICategoryFileTimestamp": ["C617.1"]])
    }

    // MARK: Sprache der Kern-Texte

    func testCoreTextsFollowTheChosenLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system); CoreWording.apply() }
        AppLang.choose("fr")
        CoreWording.apply()
        XCTAssertEqual(CoreText.current("settings.delete.message"), T("core.settings.delete.message"))
        XCTAssertEqual(CoreText.current("settings.privacy.body"), T("core.settings.privacy.body"))
        let french = CoreText.current("consent.agree")
        AppLang.choose("de")
        CoreWording.apply()
        XCTAssertEqual(CoreText.current("consent.control.title"), "Sie entscheiden")
        XCTAssertNotEqual(CoreText.current("consent.agree"), french)
        // Die Erinnerung kommt zwei Tage vor Testende und darf darum nicht „morgen“ sagen.
        XCTAssertTrue(CoreText.current("trial.notification").hasPrefix("Ihr Gratis-Test endet bald"))
    }

    func testUnknownPhoneLanguageFallsBackToEnglish() {
        XCTAssertEqual(AppLang.best(of: ["sv-SE", "pl-PL"]), "pl")
        XCTAssertEqual(AppLang.best(of: ["sv-SE"]), "en")
        XCTAssertEqual(AppLang.best(of: ["de-AT", "en"]), "de")
    }

    func testCountsUseTheSingular() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        for code in AppLang.codes {
            AppLang.choose(code)
            for key in ["reading.unsure", "reading.illegible", "reading.doubtful", "folder.pages", "folder.samples", "me.free", "me.pages.pack"] {
                let one = T(key + ".one")
                XCTAssertTrue(one.contains("1") && !one.contains("%"), "\(code) \(key)")
                XCTAssertTrue(T(key, 7).contains("7"), "\(code) \(key)")
            }
        }
    }

    // MARK: Löschen

    func testDeletingEverythingLeavesNoPagesOrChoices() throws {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container.mainContext.insert(SavedDocument(reading: try demo(), pages: [], targetLanguage: "en"))
        try container.mainContext.save()
        let name = "zeilenweise.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("fr", forKey: TargetLanguage.key)
        defaults.set(true, forKey: "zeilenweise.rulerUsed")
        try Data("x".utf8).write(to: XCTUnwrap(ExportFolder.file(named: "rest.pdf")))
        AppData.deleteAll(context: container.mainContext, badges: BadgeStore(badges: AppRecipe.badges), defaults: defaults)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<SavedDocument>()), 0)
        XCTAssertNil(defaults.string(forKey: TargetLanguage.key))
        XCTAssertFalse(defaults.bool(forKey: "zeilenweise.rulerUsed"))
        XCTAssertFalse(FileManager.default.fileExists(atPath: ExportFolder.url.path))
    }

    // MARK: Namen & Daten

    func testFactsWithoutDateStaySeparateByPlace() throws {
        var page = try demo()
        page.lines = ["Anna in Husum", "Anna in Kiel, Johanna Petersen in Flensburg"].enumerated().map { index, text in
            ReadLine(page: 1, line: index + 1, top: 0.1 * Double(index), bottom: 0.1 * Double(index) + 0.08, original: text, modern: text, translation: "", legibility: .sure)
        }
        page.people = [Person(name: "Anna", role: "", uncertain: false)]
        page.events = [("Anna", "Husum"), ("Anna", "Kiel"), ("Anna", "Kiel"), ("Johanna Petersen", "Flensburg")].map {
            LifeEvent(kind: "residence", person: $0.0, date: "", place: $0.1, quote: "", uncertain: false)
        }
        let facts = FactList.facts(of: PageText(page, baseLanguage: "en"), person: "Anna")
        XCTAssertEqual(facts.map(\.title), ["Anna", "Husum", "Kiel"])
        XCTAssertEqual(facts.map(\.line.line), [1, 1, 2])
        XCTAssertFalse(FactList.listText(title: "Anna", facts: facts).contains("  "), "Kein Loch, wo das Datum fehlt")
    }

    func testTextStopsGrowingBeforeWordsBreak() {
        XCTAssertEqual(Typo.largest(17), 34)
        XCTAssertEqual(Typo.largest(32), 36)
        XCTAssertEqual(Typo.largest(13), 26)
    }
}

/// Lesestand und Streifen an der echten Ansicht und am echten Beispielbild.
@MainActor
final class ReadingViewTests: XCTestCase {
    private func demo() throws -> HandwritingReading { try XCTUnwrap(Samples.reading("wilhelm")) }

    // MARK: P3 – Lesestand

    func testTrackerIgnoresOpeningAndFindsTheTopLine() {
        var tracker = ReadingTracker()
        let frames = (1...9).map { LineFrame(id: "1-\($0)", top: CGFloat($0) * 50, bottom: CGFloat($0) * 50 + 50) }
        XCTAssertNil(tracker.line(offset: 400, frames: frames), "Vor dem Einrasten zählt nichts")
        tracker.settle(at: 0)
        XCTAssertNil(tracker.line(offset: 5, frames: frames))
        let moved = frames.map { LineFrame(id: $0.id, top: $0.top - 250, bottom: $0.bottom - 250) }
        XCTAssertEqual(tracker.line(offset: 250, frames: moved), "1-5")
    }

    private struct Stage {
        let window: UIWindow
        let scroll: UIScrollView
        let desk: ReadingDesk
        let document: SavedDocument
        let container: ModelContainer
    }

    private func wait(_ seconds: TimeInterval) async throws { try await Task.sleep(for: .seconds(seconds)) }

    private func show(_ reading: HandwritingReading, page: Int, line: Int, photoWidth: CGFloat? = nil) async throws -> Stage {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var image = try XCTUnwrap(UIImage(named: "beispiel-wilhelm.jpg"))
        if let photoWidth {
            let size = CGSize(width: photoWidth, height: photoWidth * image.size.height / image.size.width)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let source = image
            image = UIGraphicsImageRenderer(size: size, format: format).image { _ in source.draw(in: CGRect(origin: .zero, size: size)) }
        }
        let photo = try XCTUnwrap(image.jpegData(compressionQuality: 0.8))
        let document = SavedDocument(reading: reading, pages: [Data](repeating: photo, count: reading.pageCount), targetLanguage: "en")
        document.lastPage = page
        document.lastLine = line
        container.mainContext.insert(document)
        let desk = ReadingDesk()
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil)
        let view = ReadingView(reading: reading, images: document.images, document: document, target: "en", onClose: {}, desk: desk)
        .environment(core)
        .environment(BadgeStore(badges: AppRecipe.badges))
        .environment(\.theme, AppRecipe.theme)
        .modelContainer(container)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 760))
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        window.layoutIfNeeded()
        // Warten, bis alle Streifen geschnitten sind.
        for _ in 0..<240 where !desk.isComplete { try await wait(0.25) }
        XCTAssertTrue(desk.isComplete)
        try await wait(0.5)
        let scroll = try XCTUnwrap(Self.scrollView(in: window))
        return Stage(window: window, scroll: scroll, desk: desk, document: document, container: container)
    }

    private static func scrollView(in view: UIView) -> UIScrollView? {
        if let scroll = view as? UIScrollView, scroll.contentSize.height > scroll.bounds.height { return scroll }
        return view.subviews.lazy.compactMap { scrollView(in: $0) }.first
    }

    private func scroll(_ stage: Stage, to id: String) async throws {
        let top = try XCTUnwrap(stage.desk.snapshot.frames.first { $0.id == id }?.top)
        stage.scroll.setContentOffset(CGPoint(x: 0, y: stage.scroll.contentOffset.y + top), animated: false)
        try await wait(0.5)
    }

    func testOpeningKeepsTheLineAndScrollingToLineFiveSavesIt() async throws {
        let stage = try await show(demo(), page: 1, line: 3)
        XCTAssertEqual(stage.document.lastLineID, "1-3", "Öffnen allein ändert den Lesestand nicht")
        try await scroll(stage, to: "1-5")
        XCTAssertEqual(stage.document.lastPage, 1)
        XCTAssertEqual(Double(stage.document.lastLine), 5, accuracy: 1)
        stage.window.isHidden = true
    }

    func testReadingPositionOnSecondPage() async throws {
        var reading = try demo()
        reading.lines += reading.lines.map { line in var copy = line; copy.page = 2; return copy }
        let stage = try await show(reading, page: 2, line: 2)
        XCTAssertEqual(stage.document.lastLineID, "2-2")
        let top = try XCTUnwrap(stage.desk.snapshot.frames.first { $0.id == "2-2" }?.top)
        XCTAssertEqual(top, 0, accuracy: 60, "Die gemerkte Zeile steht beim Öffnen oben")
        try await scroll(stage, to: "2-5")
        XCTAssertEqual(stage.document.lastPage, 2)
        XCTAssertEqual(Double(stage.document.lastLine), 5, accuracy: 1)
        stage.window.isHidden = true
    }

    /// Vier Seiten mit langen Zeilen, die unter dem Streifen umbrechen. Jede ist ein eigener Satz, sonst stünden mehrere in einem Block.
    func testReadingPositionOnFourthPageWithLongLines() async throws {
        var reading = try demo()
        reading.lines = (1...4).flatMap { page in
            (1...30).map { line in
                let text = "Seite \(page) Zeile \(line) wir sind gestern abend spät in der großen Kaserne angekommen und schreiben."
                return ReadLine(page: page, line: line, top: Double(line - 1) / 31, bottom: Double(line) / 31 + 0.01, original: text, modern: text,
                                translation: "", legibility: .sure)
            }
        }
        XCTAssertTrue(reading.lines.allSatisfy { $0.original.count > 70 })
        let stage = try await show(reading, page: 4, line: 10, photoWidth: 500)
        XCTAssertEqual(stage.document.lastLineID, "4-10", "Öffnen allein ändert den Lesestand nicht")
        let top = try XCTUnwrap(stage.desk.snapshot.frames.sorted { $0.top < $1.top }.first { ($0.top + $0.bottom) / 2 >= 0 }?.id)
        XCTAssertTrue(["4-9", "4-10", "4-11"].contains(top), "Oben steht \(top)")
        try await scroll(stage, to: "4-14")
        XCTAssertEqual(stage.document.lastPage, 4)
        XCTAssertEqual(Double(stage.document.lastLine), 14, accuracy: 1)
        stage.window.isHidden = true
    }

    // MARK: P8 – antippen

    func testEachOfTheSameWordsHasItsOwnPlace() throws {
        func word(_ nth: Int) -> UncertainWord {
            UncertainWord(text: "N.", readings: [], term: "", textOriginal: "N.", nthOriginal: nth, textModern: "N.", nthModern: nth)
        }
        let line = ReadLine(page: 1, line: 1, top: 0.1, bottom: 0.2, original: "N. N. und N. Meyer", modern: "N. N. und N. Meyer", translation: "",
                            legibility: .unsure, uncertainWords: [word(1), word(3)])
        let slots = line.uncertainWords.map { word in PageText.place(word, of: line, in: .original).map { Words.slots(of: $0, in: line.original) } }
        XCTAssertEqual(slots, [0..<1, 3..<4])
        XCTAssertNotEqual(WordFocus(line: line, word: line.uncertainWords[0]).id, WordFocus(line: line, word: line.uncertainWords[1]).id)
        var reading = try demo()
        reading.lines = [line]
        let marks = PageText(reading, baseLanguage: "en").marks(line, .modern)
        XCTAssertEqual(marks.map(\.range), [0..<2, 10..<12])
    }

    // MARK: P14 – Foto, wenn das Freistellen schadet

    /// Papier 215 mit senkrechten Strichen; `ink`: Helligkeit der Striche.
    private func paper(ink: UInt8, _ change: (inout [UInt8], Int, Int) -> Void = { _, _, _ in }) -> [UInt8]? {
        let width = 400, height = 80
        var gray = [UInt8](repeating: 215, count: width * height)
        change(&gray, width, height)
        for y in 25..<60 { for x in stride(from: 40, to: 360, by: 40) { for d in 0..<4 { gray[y * width + x + d] = min(gray[y * width + x + d], ink) } } }
        return InkMask.alpha(&gray, width: width, height: height)
    }

    func testPaleInkIsStrongOrShownAsPhoto() {
        // 7 % Kontrast: 215 → 200. Früher kam hier ein blasser Rest heraus.
        if let mask = paper(ink: 200) { XCTAssertGreaterThan(mask[40 * 400 + 41], 200) }
        XCTAssertNil(paper(ink: 210), "Unter 6 %: Foto")
        XCTAssertNotNil(paper(ink: 70))
    }

    func testStainsAndRuledPaperShowThePhoto() {
        XCTAssertNil(paper(ink: 110) { gray, width, _ in for y in 10..<70 { for x in 120..<260 { gray[y * width + x] = 150 } } }, "Fleck")
        XCTAssertNil(paper(ink: 110) { gray, width, _ in for y in 61..<63 { for x in 0..<width { gray[y * width + x] = 150 } } }, "Hilfslinie")
    }

    /// Gezeigt wird die Tinte; der Ausschnitt aus dem Foto ist trotzdem immer da.
    func testInkIsShownAndThePhotoStaysAvailable() async throws {
        let reading = try demo()
        let line = reading.lines[7]
        let text = PageText(reading, baseLanguage: "en")
        XCTAssertFalse(text.edits.showsPhoto)
        let strips = PageStrips(pages: [try XCTUnwrap(UIImage(named: "beispiel-wilhelm.jpg"))])
        let early = strips.aspect(of: line, in: text)
        await strips.prepare([line], in: text)
        let cut = try XCTUnwrap(strips.cut(of: line))
        XCTAssertNil(strips.ink(of: line))
        XCTAssertFalse(strips.isInkFinished(line))
        await strips.prepareInk([line], in: text)
        XCTAssertTrue(strips.isInkFinished(line))
        XCTAssertNotNil(strips.ink(of: line))
        XCTAssertNotNil(strips.cut(of: line))
        // Die Höhe steht schon vor dem Schneiden fest.
        XCTAssertEqual(early, cut.aspect, accuracy: 0.4)
        XCTAssertEqual(strips.aspect(of: line, in: text), cut.aspect)
        // „Heister“ lässt sich im Streifen markieren.
        let spot = try XCTUnwrap(strips.place(of: 1..<2, in: line))
        XCTAssertEqual(spot.lowerBound, 132 / 1200, accuracy: 0.03)
        XCTAssertEqual(spot.upperBound, 371 / 1200, accuracy: 0.03)
        XCTAssertNil(strips.place(of: 90..<91, in: line))
    }

    // MARK: Zuschnitt an der Tinte

    /// Zeile von 60 bis 120 (Höhe 60): eigene Unterlänge ganz, Strich der Zeile darüber und Bogen der Zeile darunter nicht.
    func testNeighbourStrokesAreSeparated() {
        let width = 200, height = 180
        var mask = [UInt8](repeating: 0, count: width * height)
        func fill(_ xs: Range<Int>, _ ys: Range<Int>) { for y in ys { for x in xs { mask[y * width + x] = 1 } } }
        fill(40..<44, 70..<135)
        fill(80..<84, 20..<76)
        fill(120..<150, 116..<120)
        // Zwei Zeilen, die sich berühren: ein Strich durch beide.
        fill(170..<174, 75..<175)
        let parts = LineInk.split(mask, width: width, height: height, upper: 60, lower: 120, size: 60)
        XCTAssertEqual(parts.own[134 * width + 41], 1, "Unterlänge ganz")
        XCTAssertEqual(parts.own[72 * width + 81], 0)
        XCTAssertEqual(parts.foreign[72 * width + 81], 1, "Strich von oben")
        XCTAssertEqual(parts.foreign[118 * width + 130], 1, "Bogen der nächsten Zeile")
        XCTAssertEqual(parts.own[90 * width + 171], 1)
        XCTAssertEqual(parts.foreign[170 * width + 171], 1)
    }

    /// Ein Tintenpunkt weit neben der Schrift gehört nicht zur Zeile, der Punkt am Satzende schon.
    func testLoneDotIsNotPartOfTheLine() {
        let width = 400, height = 180
        var mask = [UInt8](repeating: 0, count: width * height)
        func fill(_ xs: Range<Int>, _ ys: Range<Int>) { for y in ys { for x in xs { mask[y * width + x] = 1 } } }
        fill(40..<200, 80..<100)
        fill(215..<221, 94..<100)
        fill(300..<306, 88..<94)
        let parts = LineInk.split(mask, width: width, height: height, upper: 60, lower: 120, size: 60)
        XCTAssertEqual(parts.own[96 * width + 217], 1, "Satzpunkt")
        XCTAssertEqual(parts.own[90 * width + 302], 0, "Tintenpunkt")
        XCTAssertEqual(parts.foreign[90 * width + 302], 1)
    }

    /// Fehlt nach dem Freistellen ein Teil der Schrift, steht dort das Foto.
    func testMissingInkShowsThePhoto() {
        let width = 160, height = 10
        var keep = [UInt8](repeating: 0, count: width * height)
        for y in 2..<8 { for x in 0..<width { keep[y * width + x] = 255 } }
        XCTAssertTrue(InkMask.isVisible(keep, keep: keep, width: width))
        XCTAssertFalse(InkMask.isVisible([UInt8](repeating: 0, count: width * height), keep: keep, width: width))
        var partly = keep
        for y in 0..<height { for x in 60..<120 { partly[y * width + x] = 40 } }
        XCTAssertFalse(InkMask.isVisible(partly, keep: keep, width: width))
    }

    func testEverySampleLineIsCutAlongItsInk() throws {
        for id in Samples.ids {
            let photo = try XCTUnwrap(Samples.image(id)?.cgImage)
            for line in try XCTUnwrap(Samples.reading(id)).lines {
                let found = try XCTUnwrap(LineInk.find(in: photo, top: line.top, bottom: line.bottom), "\(id) \(line.line)")
                let share = (found.bottom - found.top) / (line.bottom - line.top)
                XCTAssertGreaterThan(share, 1.3, "\(id) \(line.line)")
                XCTAssertLessThan(share, 2, "\(id) \(line.line)")
                XCTAssertEqual(found.columns.count, LineInk.maxWidth)
            }
        }
    }

    /// Alle Beispielzeilen lassen sich sauber freistellen, in voller Schärfe und ohne den dunklen Seitenrand.
    func testEverySampleLineShowsOnlyItsInk() throws {
        for id in Samples.ids {
            let photo = try XCTUnwrap(Samples.image(id))
            for line in try XCTUnwrap(Samples.reading(id)).lines {
                let cut = try XCTUnwrap(PaperCut.make(from: photo, top: line.top, bottom: line.bottom))
                let ink = try XCTUnwrap(InkMask.clean(from: cut), "\(id) \(line.line)")
                XCTAssertGreaterThanOrEqual(ink.width, cut.image.size.width)
                XCTAssertEqual(ink.width / ink.height, cut.aspect, accuracy: 0.3)
            }
        }
    }

    /// Ein Strich des Nachbarworts, der in das Wort hineinragt, bleibt weg; die eigene Oberlänge bleibt ganz.
    func testWordIsCutWithoutItsNeighbours() throws {
        let width = 300, height = 60
        var apart = [UInt8](repeating: 0, count: width * height)
        for y in 5..<50 { for x in 150..<200 { apart[y * width + x] = 255 } }
        for y in 10..<14 { for x in 80..<146 { apart[y * width + x] = 255 } }
        let clean = try XCTUnwrap(InkWordCut.make(apart, width: width, height: height, from: 140, to: 200))
        XCTAssertEqual(clean.width, 54, "Nur der eigene Strich mit zwei Bildpunkten Luft")
        XCTAssertEqual(clean.height, 49)
    }

    func testWindowStaysInsideThePhoto() {
        XCTAssertEqual(LineGeometry.window(from: 40, to: 60, least: 40, limit: 200), 30...70)
        XCTAssertEqual(LineGeometry.window(from: 0, to: 20, least: 40, limit: 200), 0...40)
        XCTAssertEqual(LineGeometry.window(from: 180, to: 200, least: 40, limit: 200), 160...200)
    }

    /// Die groß gezeigte Zeile beginnt bei der Schrift und weiß, wo sie endet.
    func testInkEndsAreKnown() {
        var cut = LineCut(image: UIImage(), paper: .white)
        XCTAssertEqual(cut.inkStart, 0)
        XCTAssertEqual(cut.inkEnd, 1)
        cut.columns = [nil, 0.2...0.8, nil, 0.3...0.6, nil]
        XCTAssertEqual(cut.inkStart, 0.2, accuracy: 0.001)
        XCTAssertEqual(cut.inkEnd, 0.8, accuracy: 0.001)
    }

    /// Ein Fleck am Rand ist kein Schriftanfang. Ein schmaler Buchstabe dicht vor dem nächsten schon.
    func testSpecksAreNotTheStartOfTheWriting() throws {
        var cut = LineCut(image: UIImage(), paper: .white)
        var columns = [ClosedRange<Double>?](repeating: nil, count: 1000)
        for i in Array(30..<34) + Array(400..<600) + Array(980..<985) { columns[i] = 0.2...0.8 }
        cut.columns = columns
        XCTAssertEqual(cut.inkStart, 0.4, accuracy: 0.001)
        XCTAssertEqual(cut.inkEnd, 0.6, accuracy: 0.001)
        for i in 340..<345 { columns[i] = 0.2...0.8 }
        cut.columns = columns
        XCTAssertEqual(cut.inkStart, 0.34, accuracy: 0.001)

        // Der Brief aus Aarau beginnt rechts oben mit Ort und Datum.
        for id in Samples.ids {
            let photo = try XCTUnwrap(Samples.image(id))
            for line in try XCTUnwrap(Samples.reading(id)).lines {
                let made = try XCTUnwrap(PaperCut.make(from: photo, top: line.top, bottom: line.bottom))
                if line.original.hasPrefix("Aarau den 6") { XCTAssertGreaterThan(made.inkStart, 0.4) }
                XCTAssertLessThan(made.inkStart, made.inkEnd, "\(id) \(line.line)")
            }
        }
    }

    // MARK: D1 – Tinte und Wortstellen

    func testPaperDisappearsAndInkStays() throws {
        let width = 400, height = 80
        // Papier mit Schatten von links nach rechts, darauf senkrechte Striche.
        var gray = (0..<width * height).map { i in UInt8(215 - (i % width) / 8) }
        for y in 25..<60 { for x in stride(from: 40, to: 360, by: 40) { for d in 0..<4 { gray[y * width + x + d] = 70 } } }
        let mask = try XCTUnwrap(InkMask.alpha(&gray, width: width, height: height))
        XCTAssertEqual(mask[10 * width + 200], 0, "Papier ist durchsichtig")
        XCTAssertEqual(mask[40 * width + 22], 0)
        XCTAssertGreaterThan(mask[40 * width + 41], 230, "Tinte deckt")
        XCTAssertGreaterThan(mask[40 * width + 321], 230)
    }

    private func inkLine(_ line: ReadLine) throws -> InkLine {
        let photo = try XCTUnwrap(UIImage(named: "beispiel-wilhelm.jpg"))
        let strip = try XCTUnwrap(LineGeometry.strip(of: photo, top: line.top, bottom: line.bottom))
        return try XCTUnwrap(InkMask.make(from: strip, text: line.original))
    }

    func testWordsOfTheSampleLineAreFoundWhereTheyAre() throws {
        let line = try demo().lines[7]
        let ink = try inkLine(line)
        // Von Hand am Beispielbild gemessen (Bildbreite 1200).
        let expected: [(CGFloat, CGFloat)] = [(46, 110), (132, 371), (401, 569), (590, 724), (750, 821), (865, 895), (917, 1024), (1039, 1200)]
        XCTAssertEqual(ink.words.count, expected.count)
        for (word, want) in zip(ink.words, expected) {
            XCTAssertEqual(word.start * 1200 / ink.width, want.0, accuracy: 30)
            XCTAssertEqual(word.end * 1200 / ink.width, want.1, accuracy: 30)
        }
    }

    /// Der Ausschnitt zeigt das ganze Wort und reicht nie in das Nachbarwort.
    func testClipShowsExactlyTheWord() throws {
        let line = try demo().lines[7]
        let ink = try inkLine(line)
        let size = CGSize(width: ink.width, height: ink.height)
        let part = SourceClip.part(1..<2, ink: ink, size: size)
        XCTAssertLessThanOrEqual(part.lowerBound, ink.words[1].start)
        XCTAssertGreaterThanOrEqual(part.upperBound, ink.words[1].end)
        XCTAssertGreaterThan(part.lowerBound, ink.words[0].end)
        XCTAssertLessThan(part.upperBound, ink.words[2].start)
        XCTAssertEqual(SourceClip.part(1..<2, ink: nil, size: size), 0..<size.width, "Ohne Wortstellen die ganze Zeile")
        XCTAssertGreaterThan(SourceClip.part(90..<91, ink: ink, size: size).upperBound, ink.words[6].end, "Unbekannter Platz: ganze Zeile")
    }
}
