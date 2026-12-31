import PhotoCore
import UIKit
import XCTest
@testable import Notenpult

/// Spitzenplan 30.12.2026: Nichts geht still verloren, Gelöschtes kommt zurück, jedes Datum zählt gregorianisch.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")
    private let files = FileManager.default

    override func setUp() async throws {
        folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    override func tearDown() async throws { try? files.removeItem(at: folder) }

    private func session(_ minutes: Int, day: Double = 0) -> PracticeSession {
        PracticeSession(date: Date(timeIntervalSince1970: 1_790_000_000 + day * 86_400), minutes: minutes, pieceID: nil, pieceTitle: "", sectionID: nil,
                        sectionLabel: "", bpm: 0, note: "")
    }

    /// Kein Platz (hier: an der Stelle des Ordners liegt eine Datei): Die App sagt es, behält alles und sichert beim nächsten Versuch.
    func testFailedSavingIsToldAndMadeUpFor() throws {
        try Data("x".utf8).write(to: folder)
        let store = PieceStore(folder: folder)
        XCTAssertFalse(store.saveFailed)
        store.addSession(session(12))
        XCTAssertTrue(store.saveFailed)
        XCTAssertEqual(store.sessions.count, 1)
        try files.removeItem(at: folder)
        store.refreshDay()
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [12])
    }

    /// War die Datei beim Start nicht zu lesen, kommt das inzwischen Eingetragene dazu, statt überschrieben zu werden.
    func testEntriesWhileTheFileWasLockedStay() throws {
        let other = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? files.removeItem(at: other) }
        let before = PieceStore(folder: other)
        before.addSession(session(30, day: -1))
        // Ein Ordner statt der Datei lässt sich nicht lesen.
        let file = folder.appendingPathComponent("notenpult.json")
        try files.createDirectory(at: file, withIntermediateDirectories: true)
        let store = PieceStore(folder: folder)
        XCTAssertEqual(store.loaded, .locked)
        store.addSession(session(10))
        XCTAssertTrue(store.saveFailed)
        try files.removeItem(at: file)
        try files.copyItem(at: before.fileURL, to: file)
        store.refreshDay()
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [10, 30])
    }

    private func page() -> PreparedPage {
        PreparedPage(UIGraphicsImageRenderer(size: CGSize(width: 60, height: 80)).image { $0.fill(CGRect(x: 0, y: 0, width: 60, height: 80)) })
    }

    /// `true` = im Ordner lässt sich nichts mehr anlegen oder verschieben, die Unterordner bleiben offen.
    private func lock(_ isLocked: Bool) throws {
        try files.setAttributes([.posixPermissions: isLocked ? 0o555 : 0o755], ofItemAtPath: folder.path)
    }

    /// Die Fotos gehen erst, wenn der Stand ohne das Stück gesichert ist: Bis dahin steht es nach einem Neustart ganz da.
    func testPhotosStayUntilTheDeletionIsSaved() throws {
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        XCTAssertTrue(store.addPages([page()], to: piece.id))
        try lock(true)
        defer { try? lock(false) }
        store.delete(piece.id)
        XCTAssertTrue(store.saveFailed)
        let again = PieceStore(folder: folder)
        XCTAssertEqual(again.storedPages(of: try XCTUnwrap(again.piece(piece.id))).count, 1)
        try lock(false)
        store.save()
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(try files.contentsOfDirectory(atPath: store.pagesFolder.path), [])
    }

    func testPageThatCannotBeStoredIsTold() throws {
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        // An der Stelle des Ordners liegt eine Datei.
        try Data("x".utf8).write(to: store.pagesFolder)
        XCTAssertFalse(store.addPages([page()], to: piece.id))
        XCTAssertTrue((store.piece(piece.id)?.photoFiles ?? []).isEmpty)
    }

    /// Lässt sich eine beschädigte Datei nicht beiseitelegen, wird sie auch nicht überschrieben.
    func testDamagedFileThatCannotMoveIsNotOverwritten() throws {
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("notenpult.json"), rescued = file.appendingPathExtension("defekt")
        try Data("kaputt".utf8).write(to: file)
        try lock(true)
        defer { try? lock(false) }
        let store = PieceStore(folder: folder)
        XCTAssertEqual(store.loaded, .locked)
        store.addSession(session(10))
        XCTAssertTrue(store.saveFailed)
        XCTAssertEqual(try Data(contentsOf: file), Data("kaputt".utf8))
        try lock(false)
        store.refreshDay()
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(try Data(contentsOf: rescued), Data("kaputt".utf8))
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [10])
        // Ein zweites Mal beschädigt: Die erste gerettete Datei bleibt liegen.
        try Data("noch einmal".utf8).write(to: file)
        XCTAssertEqual(PieceStore(folder: folder).loaded, .damaged)
        XCTAssertEqual(try Data(contentsOf: rescued), Data("kaputt".utf8))
    }

    func testDeletedEntryComesBackToItsPlace() {
        let store = PieceStore(folder: folder)
        for (day, minutes) in [(0.0, 10), (-1.0, 20), (-2.0, 30)] { store.addSession(session(minutes, day: day)) }
        store.deleteSession(store.sessions[1].id)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [10, 30])
        store.undoRemove()
        XCTAssertNil(store.removed)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [10, 20, 30])
        store.undoRemove()
        XCTAssertEqual(store.sessions.count, 3, "Nur einmal zurückholen")
    }

    /// Die Tondatei bleibt, solange „Rückgängig“ dasteht, und geht danach.
    func testDeletedTakeKeepsItsFileUntilTheOfferEnds() throws {
        let store = PieceStore(folder: folder)
        try files.createDirectory(at: store.takesFolder, withIntermediateDirectories: true)
        func take(_ name: String) throws -> Take {
            try Data("Ton".utf8).write(to: store.takesFolder.appendingPathComponent(name))
            return Take(date: Date(timeIntervalSince1970: 1_790_000_000), pieceID: UUID(), sectionID: nil, bpm: 80, fileName: name, seconds: 5)
        }
        func exists(_ name: String) -> Bool { files.fileExists(atPath: store.takesFolder.appendingPathComponent(name).path) }
        let first = try take("a.m4a"), second = try take("b.m4a")
        store.addTake(first)
        store.addTake(second)
        store.deleteTake(first.id)
        XCTAssertTrue(exists("a.m4a"))
        store.undoRemove()
        XCTAssertEqual(store.takes.count, 2)
        XCTAssertTrue(exists("a.m4a"))
        store.deleteTake(first.id)
        store.deleteTake(second.id)
        XCTAssertFalse(exists("a.m4a"), "Das Angebot gilt nur dem zuletzt Gelöschten")
        XCTAssertTrue(exists("b.m4a"))
        store.forgetRemoved()
        XCTAssertFalse(exists("b.m4a"))
        XCTAssertTrue(PieceStore(folder: folder).takes.isEmpty)
    }

    /// Beim Verlassen der App steht die Einheit im Tagebuch, bei „Fertig“ wird daraus kein zweiter Eintrag.
    func testPracticeIsKeptOnceWhenLeavingAndFinishing() {
        let store = PieceStore(folder: folder), id = UUID()
        store.keepSession(nil, id: id)
        XCTAssertTrue(store.sessions.isEmpty)
        store.keepSession(session(5), id: id)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [5])
        store.keepSession(session(9), id: id)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [9])
        store.keepSession(nil, id: id)
        XCTAssertTrue(store.sessions.isEmpty)
        XCTAssertNil(store.removed)
    }

    func testTappingTwiceAddsOnePiece() {
        let store = PieceStore(folder: folder), piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.add(piece)
        XCTAssertEqual(store.pieces.count, 1)
    }

    /// Die getippte Taktzahl gilt, bevor das Blatt eines Abschnitts aufgeht.
    func testTypedBarsSurviveEditingASection() throws {
        var piece = Piece.manual(title: "Test", bars: 32, timeSignature: "4/4", target: 80)
        piece = try XCTUnwrap(PieceEditor.typed("40", in: piece, isNew: false))
        var first = piece.sections[0]
        first.label = "Thema"
        piece.apply(first)
        XCTAssertEqual(piece.totalBars, 40)
        XCTAssertEqual(piece.sections.last?.toBar, 40)
        XCTAssertNil(PieceEditor.typed("40", in: piece, isNew: false))
        XCTAssertNil(PieceEditor.typed("", in: piece, isNew: false))
    }

    /// Auch wenn das iPhone islamisch zählt, steht das gregorianische Jahr da.
    func testDatesAreGregorian() throws {
        let day = try XCTUnwrap(TextLanguage.calendar.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        var style = Date.FormatStyle.dateTime.day().month(.wide).year()
        style.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertTrue(day.local(style).contains("2026"), day.local(style))
        XCTAssertTrue(day.local(date: .long, time: .omitted).contains("2026"))
    }

    /// Texte des Kerns (Kamera, Zustimmung) wechseln sofort mit der Sprache der App.
    func testCoreTextsFollowTheChosenLanguage() {
        let before = UserDefaults.standard.string(forKey: AppSprache.key)
        defer {
            UserDefaults.standard.set(before, forKey: AppSprache.key)
            AppSprache.applyToCore()
        }
        var texts: Set<String> = []
        for language in ["de", "fr", "pl"] {
            UserDefaults.standard.set(language, forKey: AppSprache.key)
            AppSprache.applyToCore()
            texts.insert(CoreText.current("consent.title"))
        }
        XCTAssertEqual(texts.count, 3)
    }
}
