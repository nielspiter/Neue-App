import XCTest
import SwiftUI
import UIKit
import PDFKit
@testable import Hausakte

/// Teilen an Folenda (FM1), Seiten nachträglich ändern (FM2), Ausweis auf einem Blatt (FM3).
@MainActor
final class PageEditTests: XCTestCase {
    private var root: URL!
    private let fm = FileManager.default

    override func setUp() async throws {
        root = fm.temporaryDirectory.appendingPathComponent("akte-seiten-" + UUID().uuidString)
    }

    override func tearDown() async throws { try? fm.removeItem(at: root) }

    /// PDF mit Textebene, je Eintrag eine Seite.
    private func pdf(_ pages: [String]) -> Data {
        UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
            for text in pages {
                ctx.beginPage()
                (text as NSString).draw(at: CGPoint(x: 60, y: 80), withAttributes: [.font: UIFont.systemFont(ofSize: 15)])
            }
        }
    }

    private func texts(_ url: URL) -> [String] {
        guard let pdf = PDFDocument(url: url) else { return [] }
        return (0..<pdf.pageCount).map { pdf.page(at: $0)?.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    }

    private let lease = "Mietvertrag Seite eins mit Text"
    private let rules = "Hausordnung Seite zwei mit Text"
    private let extra = "Nachtrag Garage Seite drei mit Text"

    private func filed(_ store: DocStore, _ pages: [String], deadline: Deadline? = nil) throws -> Doc {
        try store.add(Doc(title: "Mietvertrag", kind: .lease, folder: .home, pageCount: pages.count, pageTexts: pages, deadline: deadline), pdf: pdf(pages))
    }

    private func open(_ store: DocStore, _ doc: Doc) throws -> PageDraft { PageDraft(try XCTUnwrap(PDFDocument(url: store.pdfURL(for: doc)))) }

    // MARK: Seiten ändern

    /// 1 Seite + 1 Seite = 2 Seiten in der PDF; die Suche findet den Text der neuen Seite, die bestätigte Frist bleibt.
    func testAddedPageIsInThePDFAndFound() async throws {
        let store = DocStore(root: root)
        let deadline = Deadline(kind: .cancelBy, date: .now.addingTimeInterval(86_400 * 400), quote: lease, page: 1, line: 1, certainty: .checked)
        let doc = try filed(store, [lease], deadline: deadline)
        var draft = try open(store, doc)
        XCTAssertFalse(draft.isChanged)
        draft.append(try XCTUnwrap(PDFDocument(data: pdf([extra]))))
        XCTAssertTrue(draft.isChanged)
        XCTAssertEqual(draft.origins, [0, nil])
        let saved = try store.setPages(of: doc.id, pdf: try draft.data(), origins: draft.origins, rereads: draft.needsReading)
        XCTAssertTrue(saved.needsText, "wird auch nach einem Neustart noch gelesen")
        XCTAssertEqual(texts(store.pdfURL(for: saved)), [lease, extra])
        await store.readText(of: doc.id)
        let now = try XCTUnwrap(store.docs.first)
        XCTAssertFalse(now.needsText)
        XCTAssertEqual(now.pageCount, 2)
        XCTAssertEqual(store.search("Garage").map(\.id), [doc.id])
        XCTAssertEqual(now.deadline, deadline)
        XCTAssertEqual(now.title, doc.title)
        XCTAssertEqual(DocStore(root: root).docs, store.docs)
    }

    /// Bearbeiten ohne „Sichern“ und ein gescheitertes Sichern lassen Datei und Verzeichnis unverändert.
    func testCancelAndFailureLeaveTheOriginal() throws {
        let store = DocStore(root: root)
        let doc = try filed(store, [lease, rules])
        let before = try Data(contentsOf: store.pdfURL(for: doc)), index = try Data(contentsOf: store.indexURL)
        var draft = try open(store, doc)
        draft.remove(0)
        draft.turn(1)
        _ = try draft.data()
        XCTAssertEqual(try Data(contentsOf: store.pdfURL(for: doc)), before)
        XCTAssertThrowsError(try store.setPages(of: doc.id, pdf: Data("kaputt".utf8), origins: [1], rereads: false))
        XCTAssertThrowsError(try store.setPages(of: doc.id, pdf: pdf([rules]), origins: [1, 0], rereads: false), "Seitenzahl passt nicht")
        XCTAssertEqual(store.docs, [doc])
        XCTAssertEqual(try Data(contentsOf: store.pdfURL(for: doc)), before)
        XCTAssertEqual(try Data(contentsOf: store.indexURL), index)
    }

    /// Lässt sich das Verzeichnis nicht schreiben, gilt weiter die alte Fassung, und die neue Datei bleibt nicht liegen.
    func testUnwritableIndexKeepsTheOldVersion() throws {
        let store = DocStore(root: root)
        let doc = try filed(store, [lease, rules])
        try fm.removeItem(at: store.indexURL)
        try fm.createDirectory(at: store.indexURL.appendingPathComponent("x"), withIntermediateDirectories: true)
        XCTAssertThrowsError(try store.setPages(of: doc.id, pdf: pdf([rules, lease]), origins: [1, 0], rereads: false))
        XCTAssertEqual(store.docs, [doc])
        XCTAssertEqual(texts(store.pdfURL(for: doc)), [lease, rules])
        XCTAssertFalse(fm.fileExists(atPath: root.appendingPathComponent(Doc.fileName(doc.id, 1)).path))
    }

    /// Umordnen, dann zurückholen: beide Richtungen, auch nach einem Neustart. Die Fundstelle wandert mit ihrer Seite.
    func testReorderAndRestore() throws {
        let store = DocStore(root: root)
        let deadline = Deadline(kind: .cancelBy, date: .now.addingTimeInterval(86_400 * 400), quote: rules, page: 2, line: 1, certainty: .sure)
        let doc = try filed(store, [lease, rules], deadline: deadline)
        var draft = try open(store, doc)
        draft.pages = PageOrderView.moved(draft.pages, 1, by: -1)
        XCTAssertFalse(draft.needsReading, "der Text ist schon da")
        let moved = try store.setPages(of: doc.id, pdf: try draft.data(), origins: draft.origins, rereads: draft.needsReading)
        XCTAssertEqual(moved.pageTexts, [rules, lease])
        XCTAssertEqual(moved.deadline?.page, 1)
        XCTAssertEqual(texts(store.pdfURL(for: moved)), [rules, lease])
        let next = DocStore(root: root)
        XCTAssertEqual(next.docs, [moved])
        let back = try next.restorePrevious(of: doc.id)
        XCTAssertEqual(texts(next.pdfURL(for: back)), [lease, rules])
        XCTAssertEqual(back.pageTexts, [lease, rules])
        XCTAssertEqual(back.deadline, deadline)
        let again = try next.restorePrevious(of: doc.id)
        XCTAssertEqual(texts(next.pdfURL(for: again)), [rules, lease])
        next.dropPrevious(of: doc.id)
        XCTAssertNil(next.docs.first?.previous)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: root.path).filter { $0.hasSuffix(".pdf") }, [again.fileName])
        XCTAssertThrowsError(try next.restorePrevious(of: doc.id))
    }

    /// Die Seite mit der Fundstelle ist weg: Das Datum bleibt, eine Textstelle wird nicht mehr behauptet. Zurückholen bringt sie wieder.
    func testRemovedPageKeepsTheDeadline() throws {
        let store = DocStore(root: root)
        let deadline = Deadline(kind: .cancelBy, date: .now.addingTimeInterval(86_400 * 400), quote: rules, page: 2, line: 1, certainty: .checked)
        let doc = try filed(store, [lease, rules], deadline: deadline)
        var draft = try open(store, doc)
        draft.remove(1)
        draft.remove(0)
        XCTAssertEqual(draft.pages.map(\.id), [0], "die letzte Seite bleibt")
        let cut = try store.setPages(of: doc.id, pdf: try draft.data(), origins: draft.origins, rereads: draft.needsReading)
        XCTAssertEqual(cut.pageCount, 1)
        XCTAssertEqual(cut.deadline?.date, deadline.date)
        XCTAssertNil(cut.deadline?.quote)
        XCTAssertTrue(store.search("Hausordnung").isEmpty)
        store.setDone(cut, true, now: .now)
        let back = try store.restorePrevious(of: doc.id)
        XCTAssertEqual(back.deadline?.quote, rules)
        XCTAssertEqual(back.deadline?.isDone, true, "der Haken von inzwischen bleibt")
        store.delete(back)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: root.path).filter { $0.hasSuffix(".pdf") }, [], "auch die vorherige Fassung ist weg")
    }

    func testTurnedPageIsStoredTurned() throws {
        let store = DocStore(root: root)
        let doc = try filed(store, [lease])
        var draft = try open(store, doc)
        draft.turn(0)
        XCTAssertEqual(draft.pages[0].image.imageOrientation, .right)
        XCTAssertTrue(draft.needsReading)
        let pdf = try XCTUnwrap(PDFDocument(data: try draft.data()))
        XCTAssertEqual(pdf.page(at: 0)?.rotation, 90)
        for _ in 0..<3 { draft.turn(0) }
        XCTAssertFalse(draft.isChanged, "viermal gedreht ist wie vorher")
    }

    /// Ein Neuaufbau nimmt die gültige (jüngste) Fassung; Reste eines abgebrochenen Sicherns räumt der nächste Start.
    func testRebuildAndStrayVersions() throws {
        let store = DocStore(root: root)
        let doc = try filed(store, [lease])
        try pdf([extra]).write(to: root.appendingPathComponent(Doc.fileName(doc.id, 7)))
        XCTAssertEqual(texts(DocStore(root: root).pdfURL(for: doc)), [lease])
        XCTAssertFalse(fm.fileExists(atPath: root.appendingPathComponent(Doc.fileName(doc.id, 7)).path))
        let saved = try store.setPages(of: doc.id, pdf: pdf([lease, rules]), origins: [0, nil], rereads: true)
        try fm.removeItem(at: store.indexURL)
        let broken = DocStore(root: root)
        XCTAssertTrue(broken.isUnreadable)
        try broken.rebuild()
        XCTAssertEqual(broken.docs.map(\.pageCount), [2])
        XCTAssertEqual(broken.docs.first?.fileName, saved.fileName)
    }

    /// Verzeichnisse aus früheren Fassungen kennen `revision` und `previous` nicht.
    func testOldIndexStaysReadable() throws {
        let doc = Doc(title: "Alt", kind: .lease, folder: .home, pageCount: 1, pageTexts: ["x"])
        let data = try JSONEncoder().encode(doc)
        let json = try XCTUnwrap(String(data: data, encoding: .utf8))
        XCTAssertFalse(json.contains("revision"))
        let back = try JSONDecoder().decode(Doc.self, from: data)
        XCTAssertEqual(back.fileName, doc.id.uuidString + ".pdf")
    }

    // MARK: Teilen an Folenda

    /// Die App meldet PDFs und Bilder an; iOS gibt ihr eine Kopie.
    func testAppIsOfferedForPDFsAndImages() throws {
        let types = try XCTUnwrap(Bundle.main.object(forInfoDictionaryKey: "CFBundleDocumentTypes") as? [[String: Any]])
        let all = types.flatMap { $0["LSItemContentTypes"] as? [String] ?? [] }
        XCTAssertTrue(all.contains("com.adobe.pdf") && all.contains("public.jpeg"))
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "LSSupportsOpeningDocumentsInPlace") as? Bool, false)
    }

    /// Eine geteilte PDF kommt mit allen Seiten an; danach geht nur die Kopie, nie eine Datei an einem anderen Ort.
    func testSharedPDFArrivesWhole() throws {
        let inbox = root.appendingPathComponent("Inbox", isDirectory: true)
        try fm.createDirectory(at: inbox, withIntermediateDirectories: true)
        let copy = inbox.appendingPathComponent("Vertrag.pdf"), original = root.appendingPathComponent("Vertrag.pdf")
        try pdf([lease, rules, extra]).write(to: copy)
        try pdf([lease]).write(to: original)
        let nav = AppNav()
        nav.openDoc = Doc(title: "Offen", kind: .lease, folder: .home, pageCount: 1, pageTexts: [])
        nav.receive(copy)
        nav.receive(copy)
        XCTAssertEqual(nav.incoming, [copy], "einmal, auch bei doppelter Meldung")
        XCTAssertNil(nav.openDoc, "macht Platz für die Ablegen-Seite")
        nav.receive(try XCTUnwrap(URL(string: "https://example.com/x.pdf")))
        XCTAssertEqual(nav.incoming.count, 1)
        XCTAssertEqual(try PageSource.read(copy).pageCount, 3)
        Incoming.remove(copy, in: inbox)
        Incoming.remove(original, in: inbox)
        XCTAssertFalse(fm.fileExists(atPath: copy.path))
        XCTAssertTrue(fm.fileExists(atPath: original.path))
    }

    func testIncomingFileWaitsForOpenEdits() {
        let nav = AppNav()
        nav.openDoc = Doc(title: "Offen", kind: .lease, folder: .home, pageCount: 1, pageTexts: [])
        nav.hold(UUID(), true)
        nav.receive(URL(fileURLWithPath: "/tmp/a.pdf"))
        XCTAssertNotNil(nav.openDoc)
        XCTAssertEqual(nav.incoming.count, 1)
    }

    /// Frist, Kontakte, Export: Jedes offene Blatt hält die Datei zurück, bis auch das letzte zu ist. Verloren geht weder sie noch die Eingabe.
    func testIncomingFileWaitsForEverySheet() {
        let nav = AppNav(), deadline = UUID(), contacts = UUID()
        XCTAssertTrue(nav.hasRoom)
        nav.hold(deadline, true)
        nav.hold(contacts, true)
        nav.receive(URL(fileURLWithPath: "/tmp/a.pdf"))
        nav.hold(deadline, false)
        XCTAssertFalse(nav.hasRoom, "kein Laufzettel über einem offenen Blatt")
        nav.hold(contacts, false)
        XCTAssertTrue(nav.hasRoom)
        XCTAssertEqual(nav.incoming.count, 1, "wartet noch")
        XCTAssertNotEqual(T("incoming.waiting"), "incoming.waiting")
    }

    /// Ein Blatt meldet sich selbst an und wieder ab.
    func testOpenSheetHoldsIncomingByItself() async throws {
        let nav = AppNav()
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: Text("Frist").holdsIncoming().environment(nav))
        window.isHidden = false
        for _ in 0..<50 where nav.holds.isEmpty { try await Task.sleep(for: .milliseconds(100)) }
        XCTAssertFalse(nav.hasRoom)
        window.rootViewController = UIViewController()
        for _ in 0..<50 where !nav.holds.isEmpty { try await Task.sleep(for: .milliseconds(100)) }
        XCTAssertTrue(nav.hasRoom)
        window.isHidden = true
    }

    // MARK: Ausweis auf einem Blatt

    private func card(_ color: UIColor, width: CGFloat = 1070) -> UIImage {
        let size = CGSize(width: width, height: 675)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            color.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// 2 Seiten → 1 A4-Seite, jede Karte 85,6 mm breit (am gezeichneten Blatt gemessen).
    func testBothSidesInOriginalSize() throws {
        let two = PDFMaker.pdf(from: [card(.systemTeal), card(.systemOrange)])
        let sheet = try XCTUnwrap(CardSheet.pdf(from: try XCTUnwrap(PDFDocument(data: two))))
        let pdf = try XCTUnwrap(PDFDocument(data: sheet))
        XCTAssertEqual(pdf.pageCount, 1)
        let page = try XCTUnwrap(pdf.page(at: 0))
        XCTAssertEqual(page.bounds(for: .mediaBox).width, PDFMaker.a4.width, accuracy: 1)
        let drawn = try XCTUnwrap(PDFMaker.image(of: page, width: 595).cgImage)
        let gray = try XCTUnwrap(PaperHead.measured(drawn))
        let millimeter = CGFloat(gray.cols) / 210
        for half in [0..<(gray.rows / 2), (gray.rows / 2)..<gray.rows] {
            let box = try XCTUnwrap(PaperHead.box(gray.values, cols: gray.cols, rows: half, darkerThan: 252))
            XCTAssertEqual(box.width / millimeter, 85.6, accuracy: 1)
            XCTAssertEqual(box.height / millimeter, 54, accuracy: 1.5)
        }
    }

    /// Kein Ausweis, nur eine Seite oder ein Brief: nichts, statt eine Größe zu raten.
    func testNoCardNoSheet() throws {
        func sheet(_ images: [UIImage]) throws -> Data? { CardSheet.pdf(from: try XCTUnwrap(PDFDocument(data: PDFMaker.pdf(from: images)))) }
        XCTAssertNil(try sheet([card(.systemTeal)]))
        XCTAssertNil(try sheet([card(.systemTeal), card(.systemTeal, width: 675)]))
        let letter = try XCTUnwrap(PDFDocument(data: pdf([lease, rules])))
        XCTAssertNil(CardSheet.pdf(from: letter))
    }
}
