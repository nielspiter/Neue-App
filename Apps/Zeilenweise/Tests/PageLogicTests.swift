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
        old.chosenReadings = [PageText.key(line, line.uncertainWords[0]): "Paradiesplatz"]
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
        let found = try await LineTranslator.translate(open, from: "de", to: "fr", client: client, isSample: false)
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

    func testSampleTranslationsMatchTheSamplePage() async throws {
        let page = try demo()
        let text = PageText(page, baseLanguage: "en")
        let client = AnalysisClient(appID: "zeilenweise", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data())
        for code in AppLang.codes {
            let lines = page.lines.map { LineTranslator.Line(id: $0.id, text: text.modern($0)) }
            let found = try await LineTranslator.translate(lines, from: "de", to: code, client: client, isSample: true)
            XCTAssertEqual(found.count, 9, code)
        }
    }

    func testLineKeysGoThereAndBack() {
        for index in 0..<LineTranslator.batch { XCTAssertEqual(LineTranslator.index(of: LineTranslator.key(index)), index) }
        XCTAssertNil(LineTranslator.index(of: "a1"))
    }

    // MARK: Monatsmenge

    func testMonthlyPagesCountOnceAndStopAtTheLimit() throws {
        let store = try XCTUnwrap(UserDefaults(suiteName: "zeilenweise.test.\(UUID().uuidString)"))
        var day = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 5, day: 30, hour: 12)))
        let pages = MonthlyPages(store: store, now: { day })
        pages.note("a"); pages.note("a")
        XCTAssertEqual(pages.used, 1, "Dieselbe Seite aus dem Zwischenspeicher zählt einmal")
        for i in 1..<MonthlyPages.limit { pages.note("p\(i)") }
        XCTAssertEqual(pages.used, MonthlyPages.limit)
        XCTAssertTrue(pages.isUsedUp)
        XCTAssertEqual(Calendar(identifier: .gregorian).component(.month, from: pages.renewal), 6)
        day = day.addingTimeInterval(3 * 86400)
        XCTAssertEqual(pages.used, 0)
        XCTAssertFalse(pages.isUsedUp)
    }

    // MARK: Sprache der Kern-Texte

    func testCoreTextsFollowTheChosenLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        AppLang.choose("fr")
        let french = CoreWording.texts(for: AppLang.effective)
        XCTAssertGreaterThan(french.count, 200)
        XCTAssertEqual(french["settings.delete.message"], T("core.settings.delete.message"))
        AppLang.choose("de")
        let german = CoreWording.texts(for: AppLang.effective)
        XCTAssertEqual(german["consent.control.title"], "Sie entscheiden")
        XCTAssertNotEqual(german["consent.agree"], french["consent.agree"])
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

    private func show(_ reading: HandwritingReading, page: Int, line: Int) async throws -> Stage {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let photo = try XCTUnwrap(UIImage(named: "demo-feldpost.jpg")?.jpegData(compressionQuality: 0.8))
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
        try await wait(2.5)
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
            let left = ink.words[row.slots.lowerBound].start
            for passed in 0...row.slots.count {
                let words = layout.print(row: index, passed: passed)
                XCTAssertFalse(words.contains { line.uncertainWords[0].text == Words.bare(layout.printed[$0.slot]) }, "Unsicheres bleibt Handschrift")
                // Druck und stehen gebliebene Handschrift überdecken sich nicht.
                for (one, next) in zip(words, words.dropFirst()) {
                    XCTAssertLessThanOrEqual(one.x + RulerLayout.width(of: layout.printed[one.slot], size: row.fontSize), next.x + 1)
                }
                let nextInk = row.slots.dropFirst(passed).first ?? row.slots.first { layout.kept.contains($0) }
                if let last = words.last, let nextInk, nextInk > last.slot {
                    let end = last.x + RulerLayout.width(of: layout.printed[last.slot], size: row.fontSize)
                    XCTAssertLessThanOrEqual(end, (ink.words[nextInk].start - left) * row.scale + 2)
                }
            }
        }
    }
}
