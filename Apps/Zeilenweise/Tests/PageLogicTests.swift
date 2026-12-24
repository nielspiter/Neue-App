import PDFKit
import PhotoCore
import SwiftData
import SwiftUI
import XCTest
@testable import Zeilenweise

/// Gewählte Lesart, Handänderung, Verschiebung, Übersetzung: Was der Nutzer ändert, steht überall gleich da.
@MainActor
final class PageLogicTests: XCTestCase {
    private func demo() throws -> HandwritingReading { try XCTUnwrap(ScreenshotSupport.demoReading()) }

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
        XCTAssertEqual(Genealogy.events(of: "Johann Weyer", in: [saved]).first?.event.date, "1843-03-19")
    }

    func testPagesFromOlderVersionsKeepTheirChoices() throws {
        let page = try demo()
        let line = page.lines[3]
        let old = SavedDocument(reading: page, pages: [], targetLanguage: "en")
        old.editsData = nil
        old.chosenReadings = ["1-4|Paradeplatz": "Paradiesplatz"]
        XCTAssertTrue(try XCTUnwrap(old.page).modern(line).contains("Paradiesplatz"))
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
        let url = try XCTUnwrap(PDFExport.make(page: stored, strips: nil, layers: layers, language: "en"))
        let pdf = try XCTUnwrap(PDFDocument(url: url)?.string)
        XCTAssertTrue(pdf.contains("Das Essen ist schlecht."), pdf)
        XCTAssertTrue(pdf.contains("The food is bad."), pdf)
        ExportFolder.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        text.reset(line)
        XCTAssertEqual(text.modern(line), line.modern)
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
        XCTAssertGreaterThan(try brightness(XCTUnwrap(strips.photo(of: line))), 200)
        text.move(line, to: 0.5, withLinesBelow: false)
        await strips.prepare(page.lines, in: text)
        XCTAssertLessThan(try brightness(XCTUnwrap(strips.photo(of: line))), 50)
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
        XCTAssertEqual(open.count, 9)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Relay.self]
        let client = AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
                                    session: URLSession(configuration: configuration))
        Relay.bodies = []
        let found = try await LineTranslator.translate(open, from: "de", to: "fr", client: client, isSample: false, isSwitchedOn: true)
        XCTAssertEqual(Relay.bodies.first?["app"] as? String, "zeilenweise_uebersetzen")
        XCTAssertEqual((Relay.bodies.first?["images"] as? [String])?.count, 0, "Es geht kein Foto hinaus")
        XCTAssertEqual((Relay.bodies.first?["context"] as? [String: String])?["target_language"], "fr")
        XCTAssertEqual(found.count, 9)
        text.store(found.mapValues { LineTranslation(text: $0.text, source: String($0.source.dropLast(37))) }, language: "fr")
        let now = text.line(page.lines[2], language: "fr")
        XCTAssertTrue(now.translation.hasPrefix("FR Wir sind gestern"), now.translation)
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
        XCTAssertEqual(french.reading.lines[1].translation, LineTranslator.samples["fr"]?["Liebe Mutter!"])
        XCTAssertEqual(LineTranslator.sampleReading(page, in: "de").language, "en")
    }

    func testSampleTranslationsMatchTheSamplePage() async throws {
        let page = try demo()
        let text = PageText(page, baseLanguage: "en")
        let client = AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data())
        for code in AppLang.codes {
            let lines = page.lines.map { LineTranslator.Line(id: $0.id, text: text.modern($0)) }
            let found = try await LineTranslator.translate(lines, from: "de", to: code, client: client, isSample: true, isSwitchedOn: true)
            XCTAssertEqual(found.count, 9, code)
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

    func testLegendUsesTheSingular() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        func line(_ number: Int, _ legibility: Legibility) -> ReadLine {
            ReadLine(page: 1, line: number, top: 0, bottom: 0.1, original: "a", modern: "a", translation: "", legibility: legibility)
        }
        AppLang.choose("it")
        XCTAssertEqual(LegibilityRuler.legend([line(1, .sure), line(2, .sure), line(3, .unsure)]), "sicure: 2 · incerta: 1")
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
        page.lines = []
        page.people = [Person(name: "Anna", role: "", uncertain: false)]
        page.events = [("Anna", "Husum"), ("Anna", "Kiel"), ("Anna", "Kiel"), ("Johanna Petersen", "Flensburg")].map {
            LifeEvent(kind: "residence", person: $0.0, date: "", place: $0.1, quote: "", uncertain: false)
        }
        let saved = SavedDocument(reading: page, pages: [], targetLanguage: "en")
        let events = Genealogy.events(of: "Anna", in: [saved])
        XCTAssertEqual(events.map(\.event.place), ["Husum", "Kiel"])
        XCTAssertFalse(Genealogy.listText(name: "Anna", events: events).contains("  "), "Kein Loch, wo das Datum fehlt")
    }

    func testTextStopsGrowingBeforeWordsBreak() {
        XCTAssertEqual(Typo.largest(17), 34)
        XCTAssertEqual(Typo.largest(32), 36)
        XCTAssertEqual(Typo.largest(13), 26)
    }
}

/// Lesestand und Leselineal an der echten Ansicht und am echten Beispielbild.
@MainActor
final class ReadingViewTests: XCTestCase {
    private func demo() throws -> HandwritingReading { try XCTUnwrap(ScreenshotSupport.demoReading()) }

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
        var image = try XCTUnwrap(UIImage(named: "demo-feldpost.jpg"))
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
        let view = NavigationStack {
            ReadingView(reading: reading, images: document.images, isDemo: false, document: document, target: "en", desk: desk)
        }
        .environment(core)
        .environment(BadgeStore(badges: AppRecipe.badges))
        .environment(\.theme, AppRecipe.theme)
        .modelContainer(container)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 760))
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        window.layoutIfNeeded()
        // Warten, bis alle Zeilen freigestellt sind; bis dahin kann die Seite noch wachsen.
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

    /// Vier Seiten mit langen Zeilen: Sie wachsen erst beim Freistellen, also nach dem ersten Sprung zur gemerkten Zeile.
    func testReadingPositionOnFourthPageWithLongLines() async throws {
        var reading = try demo()
        reading.lines = (1...4).flatMap { page in
            (1...30).map { line in
                let text = "Seite \(page) Zeile \(line) wir sind gestern abend spät in der großen Kaserne angekommen und schreiben"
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
        XCTAssertEqual(ReadingRow.slots(of: line.uncertainWords[0], in: line, count: 5), [0])
        XCTAssertEqual(ReadingRow.slots(of: line.uncertainWords[1], in: line, count: 5), [3])
        XCTAssertNotEqual(WordFocus(line: line, word: line.uncertainWords[0]).id, WordFocus(line: line, word: line.uncertainWords[1]).id)
        var reading = try demo()
        reading.lines = [line]
        let marks = PageText(reading, baseLanguage: "en").marks(line, .modern)
        XCTAssertEqual(marks.map { ReadingRow.printSlots(of: $0, in: line.modern, count: 5) }, [[0], [3]])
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

    func testPhotoSwitchShowsTheOriginalCut() async throws {
        let reading = try demo()
        let line = reading.lines[3]
        let strips = PageStrips(pages: [try XCTUnwrap(UIImage(named: "demo-feldpost.jpg"))])
        await strips.prepare([line], in: PageText(reading, baseLanguage: "en"))
        XCTAssertNotNil(strips.ink(of: line))
        strips.showsPhotos = true
        XCTAssertNil(strips.ink(of: line))
        guard case .photo = strips.state(of: line) else { return XCTFail("Foto erwartet") }
        // Flache Zeilen stehen auf mehreren Reihen, ohne dass etwas fehlt.
        let parts = PhotoStrip.parts(size: CGSize(width: 1200, height: 80), width: 327)
        XCTAssertGreaterThan(parts.count, 1)
        XCTAssertEqual(parts.first?.lowerBound, 0)
        XCTAssertEqual(parts.last?.upperBound, 1)
        for (one, next) in zip(parts, parts.dropFirst()) { XCTAssertGreaterThan(one.upperBound, next.lowerBound) }
    }

    // MARK: D1 / D3 – Tinte und Leselineal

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
        let photo = try XCTUnwrap(UIImage(named: "demo-feldpost.jpg"))
        let strip = try XCTUnwrap(LineGeometry.strip(of: photo, top: line.top, bottom: line.bottom))
        return try XCTUnwrap(InkMask.make(from: strip, text: line.original))
    }

    func testWordsOfTheSampleLineAreFoundWhereTheyAre() throws {
        let line = try demo().lines[3]
        let ink = try inkLine(line)
        // Von Hand am Beispielbild gemessen (Bildbreite 1200).
        let expected: [(CGFloat, CGFloat)] = [(86, 129), (150, 279), (298, 392), (411, 456), (475, 564), (574, 783), (801, 875), (895, 1187)]
        XCTAssertEqual(ink.words.count, expected.count)
        for (word, want) in zip(ink.words, expected) {
            XCTAssertEqual(word.start * 1200 / ink.width, want.0, accuracy: 25)
            XCTAssertEqual(word.end * 1200 / ink.width, want.1, accuracy: 25)
        }
    }

    func testRulerLeavesHalfTheLineAsHandwriting() throws {
        let line = try demo().lines[3]
        let ink = try inkLine(line)
        let now = PageText(try demo(), baseLanguage: "en").line(line, language: "en")
        let layout = ReadingRow.layout(ink: ink, line: line, now: now, open: line.uncertainWords, showsOriginal: false, width: 327)
        let halves = layout.rows.indices.map { layout.passed(row: $0, progress: layout.half) }
        let printed = halves.reduce(0, +)
        XCTAssertGreaterThanOrEqual(printed, 2)
        XCTAssertLessThanOrEqual(printed, 6)
        for index in layout.rows.indices {
            let row = layout.rows[index]
            XCTAssertGreaterThanOrEqual(row.fontSize, 15)
            for passed in 0...row.slots.count {
                let places = layout.places(row: index, passed: passed)
                XCTAssertFalse(places.contains { $0.isPrint && line.uncertainWords[0].text == Words.bare(layout.printed[$0.slot]) }, "Unsicheres bleibt Handschrift")
                // Druck und stehen gebliebene Handschrift überdecken sich nie und bleiben im Bild.
                for (one, next) in zip(places, places.dropFirst()) { XCTAssertLessThan(one.end, next.x) }
                XCTAssertLessThanOrEqual(places.last?.end ?? 0, layout.width)
            }
        }
    }
}
