import UIKit
import XCTest
@testable import Notenpult

/// Eine leere Seite, `width` breit bei 80 Höhe, damit man sie an ihrer Form wiedererkennt; in der Größe eines kleinen Fotos.
private func blankPage(_ width: CGFloat) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let size = CGSize(width: width * 10, height: 800)
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        UIColor.white.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

private func shape(_ image: UIImage) -> Int { Int((image.size.width / image.size.height * 80).rounded()) }

// MARK: - Verbinden, teilen, noch einmal verbinden

@MainActor
final class JoinedSectionsTests: XCTestCase {
    private var folder = FileManager.default.temporaryDirectory

    override func setUp() async throws { folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true) }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    /// Vier Abschnitte zu acht Takten, alle auf derselben Seite markiert.
    private func piece() -> Piece {
        var piece = Piece.manual(title: "Test", bars: 32, timeSignature: "4/4", target: 80)
        piece.isStraight = true
        for i in piece.sections.indices { piece.sections[i].area = area(i) }
        return piece
    }

    private func area(_ i: Int) -> PhotoArea { PhotoArea(pageIndex: 0, top: 0.1 + 0.2 * Double(i), bottom: 0.28 + 0.2 * Double(i)) }

    /// Sichern, App neu starten, laden.
    private func reloaded(_ piece: Piece) throws -> Piece {
        let store = PieceStore(folder: folder)
        if store.piece(piece.id) == nil { store.add(piece) } else { store.update(piece) }
        return try XCTUnwrap(PieceStore(folder: folder).piece(piece.id))
    }

    /// Läuft der Abschnitt mit, wenn auf seinem Ausschnitt so viele Takte zu sehen sind, wie er hat?
    private func follows(_ piece: Piece, _ i: Int) -> Bool {
        let bars = piece.sections[i].bars
        let line = StaffLine(pitch: 0.01, left: 0, right: 1, bars: (1..<bars).map { Double($0) / Double(bars) }, free: [], ink: [])
        let read = [SheetStaves(systems: [0...1], left: 0, right: 1, lines: [line])]
        return SheetStaves.barsToFollow(read, expected: bars, isStraight: piece.isStraight(in: piece.sections[i])) == bars
    }

    /// N1, Ablauf A: teilen, die neue Hälfte markieren, verbinden, noch einmal verbinden.
    func testSplitMarkedAndJoinedTwice() throws {
        for reloads in [false, true] {
            var piece = self.piece()
            let first = piece.sections[0].id
            piece.split(first, after: 4)
            piece.sections[1].mark(PhotoArea(pageIndex: 0, top: 0.2, bottom: 0.28))
            piece.mergeWithNext(first)
            XCTAssertEqual(piece.sections[0].barsText, T("section.bars", 1, 8))
            XCTAssertTrue(follows(piece, 0), "1–8 und 5–8 zeigen zusammen genau 1–8")
            if reloads { piece = try reloaded(piece) }
            piece.mergeWithNext(first)
            XCTAssertEqual([piece.sections[0].fromBar, piece.sections[0].toBar], [1, 16])
            XCTAssertTrue(follows(piece, 0))
            if reloads { piece = try reloaded(piece) }
            piece.mergeWithNext(first)
            piece.mergeWithNext(first)
            XCTAssertEqual(piece.sections.count, 1)
            XCTAssertTrue(follows(piece, 0), "Alle 32 Takte sind zu sehen")
            XCTAssertEqual(piece.sections[0].area, PhotoArea(pageIndex: 0, top: area(0).top, bottom: area(3).bottom))
            piece.mergeWithNext(first)
            XCTAssertEqual(piece.sections.count, 1, "Nach dem letzten kommt keiner mehr")
        }
    }

    /// N1, Ablauf B: Grenze verschieben, den zweiten neu markieren, verbinden, noch einmal verbinden.
    func testMovedMarkedAndJoinedTwice() throws {
        for reloads in [false, true] {
            var piece = self.piece()
            let first = piece.sections[0].id
            piece.setEnd(first, bar: 6)
            piece.sections[1].mark(PhotoArea(pageIndex: 0, top: 0.24, bottom: 0.48))
            piece.mergeWithNext(first)
            XCTAssertTrue(follows(piece, 0), "1–8 und 7–16 zeigen zusammen 1–16")
            if reloads { piece = try reloaded(piece) }
            piece.mergeWithNext(first)
            XCTAssertEqual([piece.sections[0].fromBar, piece.sections[0].toBar], [1, 24])
            XCTAssertTrue(follows(piece, 0))
        }
    }

    /// Fehlt zwischen den Ausschnitten ein Takt, ist unbekannt, was zu sehen ist. Das bleibt so, auch als zweiter Abschnitt, nach dem Laden
    /// und nach Teilen und Verbinden, bis neu markiert wird.
    func testMissingBarStaysUnknownAndNeverCrashes() throws {
        for reloads in [false, true] {
            var piece = self.piece()
            // Der dritte endet bei 22 und wird so markiert; danach reicht er wieder bis 24, der Ausschnitt zeigt aber nur 17–22.
            piece.setEnd(piece.sections[2].id, bar: 22)
            piece.sections[2].mark(area(2))
            piece.setEnd(piece.sections[2].id, bar: 24)
            piece.sections[3].mark(area(3))
            let third = piece.sections[2].id
            piece.mergeWithNext(third)
            XCTAssertFalse(follows(piece, 2), "23 und 24 sind auf keinem Ausschnitt")
            if reloads { piece = try reloaded(piece) }
            XCTAssertFalse(piece.sections[2].showsItsBars)

            var again = piece
            again.split(third, after: 24)
            again.mergeWithNext(third)
            XCTAssertFalse(follows(again, 2), "Rückgängig und noch einmal")

            // Das Unbekannte steht einmal im zweiten und einmal im ersten Abschnitt.
            let second = piece.sections[1].id, first = piece.sections[0].id
            piece.mergeWithNext(second)
            XCTAssertFalse(follows(piece, 1))
            if reloads { piece = try reloaded(piece) }
            piece.mergeWithNext(first)
            XCTAssertEqual(piece.sections.count, 1)
            XCTAssertFalse(follows(piece, 0))
            piece.sections[0].mark(PhotoArea(pageIndex: 0, top: 0.1, bottom: 0.9))
            XCTAssertTrue(follows(piece, 0), "neu markiert")
        }
    }

    /// Was frühere Fassungen gespeichert haben können: eine leere oder unvollständige Liste. Sie bleibt lesbar und führt nie zum Absturz.
    func testStoredEmptyListsStayReadable() throws {
        for stored in ["[]", "[3]", "[9,2]", "[1,2,3]"] {
            for at in [0, 1] {
                let data = try JSONEncoder().encode(self.piece())
                var plain = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
                var sections = try XCTUnwrap(plain["sections"] as? [[String: Any]])
                sections[at]["areaBars"] = try JSONSerialization.jsonObject(with: Data(stored.utf8))
                plain["sections"] = sections
                var piece = try JSONDecoder().decode(Piece.self, from: try JSONSerialization.data(withJSONObject: plain))
                XCTAssertFalse(piece.sections[at].showsItsBars)
                let first = piece.sections[0].id
                piece.mergeWithNext(first)
                piece.mergeWithNext(first)
                XCTAssertFalse(follows(piece, 0), "\(stored) im Abschnitt \(at)")
                piece.split(first, after: 8)
                piece.mergeWithNext(first)
                XCTAssertEqual([piece.sections[0].fromBar, piece.sections[0].toBar], [1, 24])
            }
        }
    }

    /// Jede Reihenfolge aus Teilen, Verbinden, Grenze verschieben, Markieren und Neuladen: nie ein Absturz, die Takte bleiben lückenlos.
    func testAnyOrderOfChangesKeepsTheBarsTogether() throws {
        var state: UInt64 = 7
        func roll(_ count: Int) -> Int {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((state >> 33) % UInt64(count))
        }
        for _ in 0..<150 {
            var piece = self.piece()
            for _ in 0..<25 {
                let i = roll(piece.sections.count), section = piece.sections[i]
                switch roll(5) {
                case 0: piece.split(section.id, after: section.fromBar + roll(section.bars))
                case 1: piece.mergeWithNext(section.id)
                case 2: piece.setEnd(section.id, bar: section.fromBar + roll(12))
                case 3: piece.sections[i].mark(area(roll(4)))
                default: piece = try JSONDecoder().decode(Piece.self, from: try JSONEncoder().encode(piece))
                }
                XCTAssertEqual(piece.sections.first?.fromBar, 1)
                for (a, b) in zip(piece.sections, piece.sections.dropFirst()) { XCTAssertEqual(a.toBar + 1, b.fromBar) }
                XCTAssertTrue(piece.sections.allSatisfy { $0.fromBar <= $0.toBar })
            }
        }
    }

    /// Gelesene Abschnitte können sich überschneiden: Verbinden verliert keinen Takt, und keine Grenze rutscht vor den Anfang.
    func testOverlappingSectionsKeepTheirBars() {
        var piece = self.piece()
        piece.sections[1].fromBar = 5
        piece.sections[1].toBar = 6
        var moved = piece
        moved.sections[0].fromBar = 6
        moved.setEnd(moved.sections[0].id, bar: 8)
        XCTAssertTrue(moved.sections.allSatisfy { $0.fromBar <= $0.toBar })
        var direct = piece
        direct.mergeWithNext(direct.sections[0].id)
        XCTAssertEqual(direct.sections[0].toBar, 8)

        // Der Weg der App: Das Blatt des Abschnitts sichert erst, mit unverändertem Ende, und verbindet dann.
        var edited = piece.sections[0]
        edited.label = "Thema"
        piece.apply(edited)
        XCTAssertEqual(piece.sections[0].label, "Thema")
        XCTAssertEqual(piece.sections[0].barsText, T("section.bars", 1, 8), "Umbenennen kürzt nichts")
        piece.mergeWithNext(edited.id)
        XCTAssertEqual(piece.sections[0].barsText, T("section.bars", 1, 8))

        // Ein geändertes Ende gilt.
        edited.toBar = 7
        piece.apply(edited)
        XCTAssertEqual(piece.sections[0].toBar, 7)
    }

    /// Liefert die Auswertung einen Abschnitt in einem anderen, wird er beim Anlegen entwirrt: Jeder Takt liegt in genau einem, und „−“
    /// springt nicht mehr.
    func testNestedSectionsAreUntangled() throws {
        func read(_ list: [(Int, Int)]) throws -> Piece {
            var analysis = try SheetMusicFixture.analysis()
            analysis.totalBars = 16
            analysis.sections = list.enumerated().map { i, bars in
                .init(fromBar: bars.0, toBar: bars.1, label: "", difficulty: 2, startBpm: 50, tip: "", page: 1, yTop: 10 + 20 * i, yBottom: 28 + 20 * i)
            }
            return Piece.from(analysis)
        }
        for list in [[(1, 8), (5, 6), (9, 16)], [(1, 16), (5, 6), (9, 12)], [(1, 8), (1, 3), (9, 16)], [(1, 8), (1, 8), (9, 16)], [(1, 8), (1, 10), (3, 4), (11, 16)]] {
            let piece = try read(list)
            for bar in 1...16 { XCTAssertEqual(piece.sections.filter { $0.contains(bar: bar) }.count, 1, "\(list), Takt \(bar)") }
            XCTAssertTrue(piece.sections.allSatisfy { $0.fromBar <= $0.toBar })
        }
        var piece = try read([(1, 8), (5, 6), (9, 16)])
        XCTAssertEqual(piece.sections.map(\.barsText), [T("section.bars", 1, 4), T("section.bars", 5, 8), T("section.bars", 9, 16)])
        XCTAssertEqual(piece.sections[1].area, PhotoArea(page: 1, top: 10, bottom: 28), "Der größere Ausschnitt zeigt auch Takt 7 und 8")
        XCTAssertFalse(follows(piece, 0))
        XCTAssertFalse(follows(piece, 1))
        var edited = piece.sections[0]
        edited.toBar -= 1
        piece.apply(edited)
        XCTAssertEqual(piece.sections.map(\.barsText), [T("section.bars", 1, 3), T("section.bars", 4, 8), T("section.bars", 9, 16)])
        XCTAssertEqual(try read([(1, 8), (8, 16)]).sections.map(\.barsText), [T("section.bars", 1, 8), T("section.bars", 8, 16)], "Ein geteilter Takt an der Grenze ist echt")
    }

    /// Stehen andere Takte da, als der Abschnitt hat, sagt es die Seite, und nur dann.
    func testOtherBarsAreNamed() {
        var piece = self.piece()
        XCTAssertNil(piece.sections[1].shownText)
        piece.split(piece.sections[0].id, after: 4)
        XCTAssertNil(piece.sections[1].shownText, "Ohne Ausschnitt ist nichts zu sehen")
        piece.mergeWithNext(piece.sections[1].id)
        XCTAssertEqual(piece.sections[1].shownText, T("sheet.shows", T("section.bars", 9, 16)))
        piece.sections[1].mark(area(1))
        XCTAssertNil(piece.sections[1].shownText, "Neu markiert")
        piece.setEnd(piece.sections[1].id, bar: 12)
        XCTAssertEqual(piece.sections[1].shownText, T("sheet.shows", T("section.bars", 5, 16)))
    }

    /// Quer sagt die Leiste beides: dass Zeilen nicht erkannt sind und dass kein Metronom klickt.
    func testLandscapeNamesBoth() throws {
        let both = try XCTUnwrap(PracticeLandscape.restingText(T("sheet.unsure"), isClickless: true))
        XCTAssertTrue(both.contains(T("sheet.unsure")))
        XCTAssertTrue(both.contains(T("practice.noClick")))
        XCTAssertEqual(PracticeLandscape.restingText(nil, isClickless: true), T("practice.noClick"))
        XCTAssertEqual(PracticeLandscape.restingText(T("sheet.unsure"), isClickless: false), T("sheet.unsure"))
        XCTAssertNil(PracticeLandscape.restingText(nil, isClickless: false))
    }

    /// Ohne eigenen Ausschnitt behält der verbundene Abschnitt den des nächsten, und die Noten laufen nicht mit, weil vorn Takte fehlen.
    func testJoiningKeepsTheOnlyArea() throws {
        for reloads in [false, true] {
            var piece = self.piece()
            piece.split(piece.sections[0].id, after: 4)
            let half = piece.sections[1].id
            XCTAssertNil(piece.sections[1].area)
            piece.mergeWithNext(half)
            if reloads { piece = try reloaded(piece) }
            XCTAssertEqual(piece.sections[1].barsText, T("section.bars", 5, 16))
            XCTAssertEqual(piece.sections[1].area, area(1))
            XCTAssertFalse(piece.sections[1].showsItsBars)
            XCTAssertFalse(follows(piece, 1))
        }
    }

    /// „Früher gegen heute“ vergleicht nur Aufnahmen derselben Takte; nach dem Verbinden sind noch beide da.
    func testOnlyTheSameBarsAreCompared() throws {
        let store = PieceStore(folder: folder)
        var piece = self.piece()
        store.add(piece)
        let ids = piece.sections.map(\.id), start = Date(timeIntervalSince1970: 1_000_000)
        func add(_ day: Double, _ id: UUID, _ bpm: Int) {
            store.addTake(Take(date: start.addingTimeInterval(day * 86_400), pieceID: piece.id, sectionID: id, bpm: bpm, fileName: "\(bpm).m4a", seconds: 5))
        }
        add(0, ids[0], 60)
        add(1, ids[1], 61)
        piece.mergeWithNext(ids[0])
        store.update(piece)
        var list = PieceStore(folder: folder).takeList(pieceID: piece.id, sectionID: ids[0])
        XCTAssertEqual(list.map(\.bars), [[9, 16], [1, 8]])
        XCTAssertEqual(list.map { TakeRow.barsText($0) }, [T("section.bars", 9, 16), T("section.bars", 1, 8)])
        XCTAssertNil(TakePair(list), "Takte 1–8 gegen 9–16 ist kein Vergleich")
        add(2, ids[0], 70)
        XCTAssertNil(TakePair(store.takeList(pieceID: piece.id, sectionID: ids[0])))
        add(3, ids[0], 71)
        list = store.takeList(pieceID: piece.id, sectionID: ids[0])
        XCTAssertEqual(list.count, 4)
        XCTAssertEqual(TakePair(list)?.earlier.bpm, 70)
        XCTAssertEqual(TakePair(list)?.latest.bpm, 71)
    }

    /// Aufnahmen aus einer älteren Fassung haben keine Takte dabei: Sie bekommen die ihres Abschnitts, bevor er sich ändert.
    func testOlderTakesLearnTheirBars() throws {
        let store = PieceStore(folder: folder), piece = self.piece()
        store.add(piece)
        store.addTake(Take(date: Date(), pieceID: piece.id, sectionID: piece.sections[1].id, bpm: 60, fileName: "alt.m4a", seconds: 5))
        var file = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: store.fileURL)) as? [String: Any])
        var takes = try XCTUnwrap(file["takes"] as? [[String: Any]])
        XCTAssertNotNil(takes[0].removeValue(forKey: "bars"))
        file["takes"] = takes
        try JSONSerialization.data(withJSONObject: file).write(to: store.fileURL)
        let again = PieceStore(folder: folder)
        XCTAssertEqual(again.loaded, .ok)
        XCTAssertEqual(again.takes.map(\.bars), [[9, 16]])
    }

    /// Aufnahmen eines verbundenen oder weggefallenen Abschnitts bleiben zu finden.
    func testTakesFollowTheirBars() throws {
        let store = PieceStore(folder: folder)
        var piece = self.piece()
        store.add(piece)
        let ids = piece.sections.map(\.id)
        for (i, id) in ids.enumerated() { store.addTake(Take(date: Date(), pieceID: piece.id, sectionID: id, bpm: 60 + i, fileName: "\(i).m4a", seconds: 5)) }
        store.addTake(Take(date: Date(), pieceID: piece.id, sectionID: nil, bpm: 80, fileName: "ganz.m4a", seconds: 5))
        piece.mergeWithNext(ids[0])
        piece.setTotalBars(20)
        store.update(piece)
        let after = PieceStore(folder: folder)
        XCTAssertEqual(Set(after.takeList(pieceID: piece.id, sectionID: ids[0]).map(\.bpm)), [60, 61])
        XCTAssertEqual(Set(after.takeList(pieceID: piece.id, sectionID: ids[2]).map(\.bpm)), [62, 63], "Der vierte fiel weg, der dritte ist jetzt der letzte")
        XCTAssertEqual(after.wholeTakes(pieceID: piece.id).map(\.bpm), [80])
    }

    /// Nach der Auswertung geändert, während das Blatt noch gerichtet wird: Die neue Lage sagt weiter, welche Takte sie zeigt.
    func testStraightenedAreasKnowTheirBars() {
        let read = self.piece()
        var ready = read
        for i in ready.sections.indices { ready.sections[i].area?.top += 0.01 }
        var same = read
        same.takeAreas(from: ready)
        XCTAssertEqual(same.sections, ready.sections)

        var moved = read
        moved.setEnd(moved.sections[0].id, bar: 7)
        moved.setEnd(moved.sections[1].id, bar: 15)
        moved.takeAreas(from: ready)
        XCTAssertEqual(moved.sections[1].area, ready.sections[1].area)
        XCTAssertFalse(follows(moved, 1), "8–15, aber zu sehen ist 9–16")
        XCTAssertTrue(follows(moved, 3))

        var joined = read
        joined.mergeWithNext(joined.sections[0].id)
        joined.takeAreas(from: ready)
        XCTAssertEqual(joined.sections[0].area?.bottom, ready.sections[1].area?.bottom)
        XCTAssertTrue(follows(joined, 0))
    }

    /// Das Blatt wird fertig gerichtet, während „Ändern“ offen ist: „Sichern“ behält die Änderung und die neuen Lagen.
    func testEditingDuringStraighteningKeepsTheNewAreas() {
        let read = self.piece()
        var ready = read
        for i in ready.sections.indices { ready.sections[i].area?.top += 0.01 }
        var changed = read
        changed.title = "Neu"
        let saved = SheetResultView.edited(changed, straightened: ready)
        XCTAssertEqual(saved.title, "Neu")
        XCTAssertEqual(saved.sections.map(\.area), ready.sections.map(\.area))
        XCTAssertEqual(SheetResultView.edited(changed, straightened: nil), changed)
    }

    /// 23 Minuten im Tagebuch: „−“ führt auf 20, nicht auf 15.
    func testDiaryMinutesStepToTheNextFive() {
        XCTAssertEqual(EntrySheet.minutes(23, step: -1), 20)
        XCTAssertEqual(EntrySheet.minutes(23, step: 1), 25)
        XCTAssertEqual(EntrySheet.minutes(20, step: -1), 15)
        XCTAssertEqual(EntrySheet.minutes(20, step: 1), 25)
        XCTAssertEqual(EntrySheet.minutes(3, step: -1), 5)
        XCTAssertEqual(EntrySheet.minutes(600, step: 1), 600)
    }
}

// MARK: - Nie eine leere Notenfläche

@MainActor
final class MissingPageTests: XCTestCase {
    private var folder = FileManager.default.temporaryDirectory

    override func setUp() async throws { folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true) }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    /// Drei Seiten (50, 60, 70 breit), auf jeder ein Abschnitt; die Datei der ersten fehlt.
    private func broken() throws -> (store: PieceStore, id: UUID) {
        let store = PieceStore(folder: folder), piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.addPages([blankPage(50), blankPage(60), blankPage(70)], to: piece.id)
        for i in 0..<3 { store.setArea(PhotoArea(pageIndex: i, top: 0.1, bottom: 0.5), pieceID: piece.id, sectionID: piece.sections[i].id) }
        let files = try XCTUnwrap(store.piece(piece.id)?.photoFiles)
        XCTAssertEqual(files.count, 3)
        try FileManager.default.removeItem(at: store.pagesFolder.appendingPathComponent(files[0]))
        return (store, piece.id)
    }

    /// N2: Beim Durchspielen sind die zwei übrigen Seiten zu sehen, sofort als Foto und danach fertig gerechnet.
    func testRemainingPagesAreShown() async throws {
        let (store, id) = try broken(), piece = try XCTUnwrap(store.piece(id))
        let stored = store.storedPages(of: piece), pages = stored.map(\.number)
        XCTAssertEqual(pages, [1, 2])
        XCTAssertEqual(stored.map { shape($0.photo) }, [60, 70])
        let waiting = await PlainSheet.waiting(stored.map(\.photo))
        let before = store.sheetsToShow(of: piece, pages: pages) { waiting }
        XCTAssertFalse(before.isReady)
        XCTAssertEqual(before.sheets.map { shape($0.light) }, [60, 70], "Bis zum Ergebnis steht das Foto da")
        XCTAssertEqual(before.sheets[0].start(0.3), 0.3)
        await store.preparePlainSheets(of: piece, pages: pages)
        let after = store.sheetsToShow(of: piece, pages: pages) { [] }
        XCTAssertTrue(after.isReady)
        XCTAssertEqual(after.sheets.count, 2)
    }

    /// Wer schon gerollt hat, dem wird das Foto nicht unter den Fingern getauscht; das Anlegen allein zählt nicht als Rollen.
    func testOnlyTheOwnMoveCounts() {
        let place = RollPlace(), view = PhotoRollView(zoom: 5)
        view.frame = CGRect(x: 0, y: 0, width: 345, height: 300)
        view.show([SheetSketch().image], start: 0.3, place: place)
        view.layoutIfNeeded()
        XCTAssertNotNil(place.top)
        XCTAssertFalse(place.isMoved)
        view.scrollViewDidEndZooming(view, with: nil, atScale: 1)
        XCTAssertTrue(place.isMoved)
    }

    /// Fehlt eine Datei, bekommt eine neue Seite ihren Platz, und jeder Abschnitt bleibt auf seiner Seite.
    func testNewPageTakesThePlaceOfTheMissingOne() throws {
        let (store, id) = try broken()
        store.addPages([blankPage(80), blankPage(90)], to: id)
        let piece = try XCTUnwrap(store.piece(id))
        XCTAssertEqual(store.storedPages(of: piece).map { shape($0.photo) }, [60, 70, 80, 90])
        XCTAssertEqual(piece.photoFiles?.count, 4)
        XCTAssertEqual(piece.sections.map { $0.area?.pageIndex }, [nil, 0, 1])
    }

    /// Das Foto vor dem Richten geht mit der fehlenden Seite: Nach dem Löschen des Stücks liegt nichts mehr da.
    func testNothingStaysBehindOfAMissingPage() throws {
        let store = PieceStore(folder: folder)
        var piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.attachPhotos([blankPage(50)], originals: [blankPage(55)], to: &piece)
        store.add(piece)
        let names = { try FileManager.default.contentsOfDirectory(atPath: store.pagesFolder.path) }
        XCTAssertEqual(try names().count, 2)
        try FileManager.default.removeItem(at: store.pagesFolder.appendingPathComponent(try XCTUnwrap(piece.photoFiles?.first)))
        XCTAssertEqual(try names().filter { $0.hasSuffix("-original.jpg") }.count, 1)
        store.addPages([blankPage(60)], to: piece.id)
        XCTAssertEqual(store.piece(piece.id)?.photoFiles?.count, 1)
        store.delete(piece.id)
        XCTAssertEqual(try names(), [])
    }

    /// Ließ sich eine von zwei Seiten nicht speichern, zeigt kein Abschnitt auf die falsche.
    func testUnsavedPageTakesItsAreasAlong() {
        let store = PieceStore(folder: folder)
        var piece = Piece.manual(title: "Test", bars: 16, timeSignature: "4/4", target: 80)
        for i in 0..<2 { piece.sections[i].area = PhotoArea(pageIndex: i, top: 0.1, bottom: 0.5) }
        store.attachPhotos([UIImage(), blankPage(60)], to: &piece)
        XCTAssertEqual(piece.photoFiles?.count, 1)
        XCTAssertEqual(store.storedPages(of: piece).map { shape($0.photo) }, [60])
        XCTAssertEqual(piece.sections.map { $0.area?.pageIndex }, [nil, 0])
    }
}
