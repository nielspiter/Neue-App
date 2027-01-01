import AVFoundation
import Observation
import PhotoCore
import SwiftUI
import UIKit
import XCTest
@testable import Notenpult

// MARK: - Ersatz für Mikrofon und Tonausgabe

@MainActor
private final class FakeCapture: TakeCapture {
    var permission: AVAudioApplication.recordPermission = .granted
    var seconds: Double = 12
    var answers = true
    var fails = false
    private(set) var starts = 0
    private(set) var stops = 0
    struct Broken: Error {}

    func askPermission() async -> Bool { answers }

    func start(_ url: URL) throws {
        if fails { throw Broken() }
        starts += 1
        try Data("Ton".utf8).write(to: url)
    }

    func stop() { stops += 1 }
}

@MainActor
private final class FakeClick: ClickOutput {
    var onReset: (() -> Void)?
    var fails = false
    /// Uhr des Tons, im Test von Hand gestellt.
    var heardSeconds: Double?
    private(set) var bars: [[Float]] = []
    private(set) var stops = 0
    struct Broken: Error {}

    func play(_ bar: [Float]) throws {
        if fails { throw Broken() }
        bars.append(bar)
    }

    func stop() { stops += 1 }
}

private func tempFolder() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true) }

private func interrupt(_ kind: AVAudioSession.InterruptionType) {
    NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil, userInfo: [AVAudioSessionInterruptionTypeKey: kind.rawValue])
}

// MARK: - Aufnahme

@MainActor
final class TakeRecorderTests: XCTestCase {
    private var folder = tempFolder()

    override func setUp() async throws { folder = tempFolder() }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    private func newPiece(_ store: PieceStore) -> Piece {
        let piece = Piece.manual(title: "Test", bars: 16, timeSignature: "4/4", target: 100)
        store.add(piece)
        return piece
    }

    func testFinishWhileRecordingKeepsTheTake() async throws {
        let store = PieceStore(folder: folder), capture = FakeCapture()
        let recorder = TakeRecorder(capture: capture)
        recorder.onTake = { store.addTake($0) }
        let piece = newPiece(store)
        await recorder.startRecording(in: store.takesFolder, for: TakeContext(pieceID: piece.id, sectionID: piece.sections[0].id, bpm: 60))
        XCTAssertEqual(recorder.status, .recording)
        XCTAssertTrue(KeepAwake.isOn, "Während der Aufnahme bleibt das Bild an")
        recorder.stopAll()  // „Fertig“ auf der Übe-Seite
        let take = try XCTUnwrap(store.takeList(pieceID: piece.id, sectionID: piece.sections[0].id).first)
        XCTAssertEqual(take.bpm, 60)
        XCTAssertEqual(take.seconds, 12)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.takesFolder.appendingPathComponent(take.fileName).path))
        XCTAssertEqual(PieceStore(folder: folder).takes.count, 1, "steht auch auf der Platte")
    }

    func testCallDuringRecordingKeepsTheTake() async {
        let store = PieceStore(folder: folder)
        let recorder = TakeRecorder(capture: FakeCapture())
        recorder.onTake = { store.addTake($0) }
        let piece = newPiece(store)
        await recorder.startRecording(in: store.takesFolder, for: TakeContext(pieceID: piece.id, sectionID: nil, bpm: 60))
        interrupt(.began)
        XCTAssertEqual(recorder.status, .idle)
        XCTAssertEqual(store.takes.count, 1)
    }

    func testMissingRecordingIsTold() {
        let recorder = TakeRecorder(capture: FakeCapture())
        let take = Take(date: Date(), pieceID: UUID(), sectionID: nil, bpm: 60, fileName: "fehlt.m4a", seconds: 5)
        recorder.play(take, in: folder)
        XCTAssertTrue(recorder.playFailed)
        XCTAssertNil(recorder.playingID)
    }

    /// Fotos aus iCloud ohne Netz: Was fehlt, wird gesagt, auch wenn die übrigen da sind.
    func testPhotosThatDidNotLoadAreTold() {
        XCTAssertNil(SheetViewer.problem(missing: 0, isSaved: true))
        XCTAssertEqual(SheetViewer.problem(missing: 1, isSaved: true), T("sheet.add.failed"))
        XCTAssertEqual(SheetViewer.problem(missing: 2, isSaved: false), T("sheet.add.failed.many") + " " + T("save.failed"))
    }

    func testAccidentalTapLeavesNothingBehind() async throws {
        let store = PieceStore(folder: folder), capture = FakeCapture()
        capture.seconds = 0.4
        let recorder = TakeRecorder(capture: capture)
        recorder.onTake = { store.addTake($0) }
        let piece = newPiece(store)
        await recorder.startRecording(in: store.takesFolder, for: TakeContext(pieceID: piece.id, sectionID: nil, bpm: 60))
        XCTAssertNil(recorder.stopRecording())
        XCTAssertTrue(store.takes.isEmpty)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: store.takesFolder.path).isEmpty)
    }

    func testDeniedAndFailingMicrophoneAreShown() async {
        let capture = FakeCapture()
        let recorder = TakeRecorder(capture: capture)
        let context = TakeContext(pieceID: UUID(), sectionID: nil, bpm: 60)
        capture.permission = .denied
        await recorder.startRecording(in: folder, for: context)
        XCTAssertEqual(recorder.status, .denied)
        capture.permission = .undetermined
        capture.answers = false
        await recorder.startRecording(in: folder, for: context)
        XCTAssertEqual(recorder.status, .denied)
        capture.permission = .granted
        capture.fails = true
        await recorder.startRecording(in: folder, for: context)
        XCTAssertEqual(recorder.status, .failed)
        XCTAssertEqual(capture.starts, 0)
    }

    func testOrphanFilesAreRemovedButKnownOnesStay() async throws {
        let store = PieceStore(folder: folder)
        let recorder = TakeRecorder(capture: FakeCapture())
        recorder.onTake = { store.addTake($0) }
        let piece = newPiece(store)
        await recorder.startRecording(in: store.takesFolder, for: TakeContext(pieceID: piece.id, sectionID: nil, bpm: 60))
        let take = try XCTUnwrap(recorder.stopRecording())
        try Data("Rest".utf8).write(to: store.takesFolder.appendingPathComponent("verwaist.m4a"))
        let again = PieceStore(folder: folder)
        again.removeOrphanTakes()
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: store.takesFolder.path), [take.fileName])
    }

    func testPairComparesOldestWithNewest() {
        let id = UUID(), base = Date(timeIntervalSince1970: 1_000_000)
        func take(_ day: Double, _ bpm: Int) -> Take { Take(date: base.addingTimeInterval(day * 86_400), pieceID: id, sectionID: nil, bpm: bpm, fileName: "", seconds: 3) }
        XCTAssertNil(TakePair([take(0, 60)]))
        let pair = TakePair([take(2, 72), take(5, 84), take(0, 60)])
        XCTAssertEqual(pair?.earlier.bpm, 60)
        XCTAssertEqual(pair?.latest.bpm, 84)
    }

    func testWaveComesFromTheRecording() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("ton.wav")
        try DemoSound.wav(seconds: 4, bpm: 60).write(to: url)
        let bars = TakeWave.bars(url, count: 40)
        XCTAssertEqual(bars.count, 40)
        XCTAssertEqual(bars.max() ?? 0, 1, accuracy: 0.0001)
        // Jeder Ton klingt ab: Der Anfang eines Schlags ist lauter als sein Ende.
        XCTAssertGreaterThan(bars[10], bars[19])
        XCTAssertEqual(TakeWave.bars(folder.appendingPathComponent("fehlt.wav")), [])
        XCTAssertEqual(TakeWave.normalized([0, 0]), [0, 0])
    }
}

// MARK: - Metronom

@MainActor
final class MetronomeTests: XCTestCase {
    func testStartPlaysOneBarAndKeepsTheScreenOn() {
        let click = FakeClick(), metronome = Metronome(output: click)
        metronome.setBpm(120)
        metronome.setBeats(3)
        metronome.start()
        XCTAssertTrue(metronome.isRunning)
        XCTAssertTrue(KeepAwake.isOn)
        XCTAssertEqual(click.bars.last?.count, 3 * 22_050)
        metronome.setBpm(60)
        XCTAssertEqual(click.bars.last?.count, 3 * 44_100, "Neues Tempo klingt sofort")
        metronome.stop()
        XCTAssertFalse(metronome.isRunning)
        XCTAssertFalse(KeepAwake.isOn)
        XCTAssertEqual(click.stops, 1)
    }

    func testFailureIsShownInsteadOfSilentRunning() {
        let click = FakeClick(), metronome = Metronome(output: click)
        click.fails = true
        metronome.start()
        XCTAssertFalse(metronome.isRunning)
        XCTAssertTrue(metronome.hasFailed)
        click.fails = false
        metronome.start()
        XCTAssertTrue(metronome.isRunning)
        XCTAssertFalse(metronome.hasFailed)
        metronome.stop()
    }

    func testAfterACallTheButtonShowsTheTruth() {
        let metronome = Metronome(output: FakeClick())
        metronome.start()
        interrupt(.began)
        XCTAssertFalse(metronome.isRunning)
        interrupt(.ended)
        XCTAssertFalse(metronome.isRunning)
    }

    func testChangedOutputStartsAgain() {
        let click = FakeClick(), metronome = Metronome(output: click)
        metronome.start()
        click.onReset?()
        XCTAssertTrue(metronome.isRunning)
        XCTAssertEqual(click.bars.count, 2)
        metronome.stop()
        click.onReset?()
        XCTAssertEqual(click.bars.count, 2, "Nach Stopp startet nichts von selbst")
    }

    func testTapTempoSetsTheMetronome() {
        let metronome = Metronome(output: FakeClick())
        metronome.tap(at: 1)
        metronome.tap(at: 1.5)
        XCTAssertEqual(metronome.bpm, 120)
    }

    func testScreenStaysOnUntilTheLastReasonIsGone() {
        KeepAwake.set(.practice, true)
        KeepAwake.set(.metronome, true)
        KeepAwake.set(.metronome, false)
        XCTAssertTrue(KeepAwake.isOn)
        KeepAwake.set(.practice, false)
        XCTAssertFalse(KeepAwake.isOn)
    }
}

// MARK: - Die Note springt mit dem Klick (Design-Prüfung 28, D1)

@MainActor
final class BeatTests: XCTestCase {
    /// Die Note fragt die Uhr des Tons: Steht der Ton, steht sie, egal wie viel Zeit vergeht.
    func testNoteFollowsTheSoundAndNoOtherClock() async throws {
        let click = FakeClick(), metronome = Metronome(output: click)
        metronome.setBpm(120)
        metronome.setBeats(4)
        XCTAssertNil(metronome.moment)
        metronome.start()
        XCTAssertNil(metronome.moment, "Noch ist nichts zu hören")
        // Bluetooth: Der Ton ist unterwegs, aber noch nicht da.
        click.heardSeconds = -0.15
        XCTAssertEqual(metronome.moment, BeatMoment(beat: 0, share: 0))
        for (heard, beat) in [(0.0, 0), (0.49, 0), (0.51, 1), (1.01, 2), (1.6, 3), (2.01, 0), (601.01, 2)] {
            click.heardSeconds = heard
            XCTAssertEqual(metronome.moment?.beat, beat, "\(heard) s")
        }
        let before = metronome.moment
        try await Task.sleep(nanoseconds: 60_000_000)
        XCTAssertEqual(metronome.moment, before, "Kein eigener Zeitgeber")
        metronome.stop()
        XCTAssertNil(metronome.moment)
    }

    /// Bei krummen Tempi zählt die wirkliche Länge der Schleife: Auch nach einer halben Stunde kein Versatz.
    func testNoteStaysOnTheClickForHalfAnHour() {
        for bpm in [73, 97, 211] {
            let beatSeconds = Double(ClickSound.bar(bpm: bpm, beats: 3).count / 3) / ClickSound.sampleRate
            let clicks = Int(1800 / beatSeconds)
            XCTAssertEqual(BeatMoment(heard: (Double(clicks) + 0.01) * beatSeconds, bpm: bpm, beats: 3).beat, clicks % 3, "\(bpm)")
        }
    }

    /// Mit dem Klick steht sie auf dem Strich, davor springt sie; mit „Bewegung reduzieren“ wechselt sie ohne Sprung.
    func testNoteLandsExactlyOnTheClick() {
        let g = BeatLineGeometry(count: 4, size: CGSize(width: 345, height: 180))
        let leap = BeatLineGeometry.leap(bpm: 80)
        let first = g.foot(nil, leap: leap), third = g.foot(BeatMoment(beat: 2, share: 0), leap: leap)
        XCTAssertEqual(first.x, g.line(0).x)
        XCTAssertEqual(third.x, g.line(2).x)
        XCTAssertEqual(first.y, third.y, "Alle Striche auf einer Höhe: Höhe heißt nur Tempo")
        let landing = g.foot(BeatMoment(beat: 1, share: 0.9999), leap: leap)
        XCTAssertEqual(landing.x, third.x, accuracy: 0.1)
        XCTAssertEqual(landing.y, third.y, accuracy: 0.1)
        let flying = g.foot(BeatMoment(beat: 1, share: 1 - leap / 2), leap: leap)
        XCTAssertEqual(third.y - flying.y, 14, accuracy: 0.01)
        XCTAssertEqual(g.foot(BeatMoment(beat: 1, share: 0.99), leap: 0), g.foot(BeatMoment(beat: 1, share: 0), leap: 0))
        // Nach dem letzten Schlag zurück auf den ersten Strich.
        XCTAssertEqual(g.foot(BeatMoment(beat: 3, share: 0.9999), leap: leap).x, first.x, accuracy: 0.1)
        for bpm in [30, 120, 240] { XCTAssertLessThanOrEqual(BeatLineGeometry.leap(bpm: bpm), 0.5) }
    }

    /// Ein bis sechzehn Schläge, auch im schmalen Platz beim Durchspielen: eine Reihe, nichts ragt hinaus, Zahlen stoßen nicht aneinander.
    func testLineFitsForEveryMeter() {
        for (width, digits) in [(CGFloat(345), CGFloat(20)), (327, 20), (129, 15)] {
            for count in 1...16 {
                let g = BeatLineGeometry(count: count, size: CGSize(width: width, height: 180), digits: digits)
                XCTAssertGreaterThanOrEqual(g.line(0).x - g.lineWidth / 2, -0.01)
                XCTAssertLessThanOrEqual(g.line(count - 1).x + g.lineWidth / 2, width + 0.01)
                XCTAssertEqual(Set((0..<count).map { g.line($0).y }).count, 1)
                XCTAssertTrue(g.showsDigit(0))
                let shown = (0..<count).filter { g.showsDigit($0) }.map { g.digit($0).x }
                for (a, b) in zip(shown, shown.dropFirst()) { XCTAssertGreaterThan(b - a, 11, "\(count) Schläge auf \(width)") }
                // Die Note bleibt im Bild, auch im Sprung.
                XCTAssertGreaterThanOrEqual(g.foot(nil, leap: 0).y - g.noteHeight - g.hop, 0)
            }
        }
        XCTAssertEqual(BeatLineGeometry(count: 4, size: CGSize(width: 345, height: 180)).lineWidth, 78.75)
        XCTAssertEqual(BeatLineGeometry(count: 12, size: CGSize(width: 345, height: 400), tallest: 150).noteHeight, 104.45, accuracy: 0.1)
    }
}

// MARK: - Folge auf dem Knopf (D2), Stimmgerät (D5)

@MainActor
final class VerdictTests: XCTestCase {
    override func setUp() async throws { UserDefaults.standard.set("de", forKey: AppSprache.key) }
    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AppSprache.key) }

    /// Der Knopf verspricht genau das Tempo, das nach dem Tippen gilt.
    func testButtonsNameTheTempoThatFollows() throws {
        let folder = tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.setCurrent(76, pieceID: piece.id, sectionID: piece.sections[0].id)
        func text() -> VerdictText { VerdictText(store.piece(piece.id)!.ladder(for: store.piece(piece.id)!.sections[0]), store.piece(piece.id)!.sections[0].state) }
        func bpm() -> Int { store.piece(piece.id)!.sections[0].state.currentBpm }
        XCTAssertEqual(text().clean, "weiter mit Tempo 80")
        XCTAssertEqual(text().again, "bleibt bei Tempo 76")
        store.record(clean: false, pieceID: piece.id, sectionID: piece.sections[0].id)
        XCTAssertEqual(bpm(), 76)
        XCTAssertEqual(text().again, "zurück auf Tempo 72")
        store.record(clean: false, pieceID: piece.id, sectionID: piece.sections[0].id)
        XCTAssertEqual(bpm(), 72)
        for _ in 0..<2 { store.record(clean: true, pieceID: piece.id, sectionID: piece.sections[0].id) }
        XCTAssertEqual(bpm(), 80)
        XCTAssertEqual(text().clean, "Abschnitt sitzt")
        // Am Start geht es nicht tiefer, auch nicht beim zweiten Mal.
        let low = SectionState(status: .shaky, currentBpm: 48, againInRow: 1)
        XCTAssertEqual(VerdictText(TempoLadder(start: 48, target: 80), low).again, "bleibt bei Tempo 48")
    }

    /// Der Punkt steht immer an der echten Stelle; „Stimmt.“ heißt: Er liegt ganz in der Zielfläche.
    func testTunerWordAndPointAgree() {
        for width in [CGFloat(327), 345] {
            for cents in stride(from: -50.0, through: 50, by: 1) {
                let inside = abs(CentScale.offset(cents, width: width)) + CentScale.point / 2 <= CentScale.goal(width) + 0.001
                XCTAssertEqual(CentScale.word(cents) == "Stimmt.", inside, "\(cents)")
            }
            XCTAssertGreaterThan(CentScale.offset(4, width: width), 0, "Er rastet nicht ein")
            XCTAssertEqual(CentScale.offset(-90, width: width), -(width / 2 - 14), accuracy: 0.001)
        }
        XCTAssertEqual(CentScale.word(4), "Stimmt.")
        XCTAssertEqual(CentScale.word(12), "Etwas zu hoch")
        XCTAssertEqual(CentScale.word(-12), "Etwas zu tief")
        XCTAssertEqual(CentScale.word(-40), "Zu tief")
        XCTAssertEqual([4.2, -34, 0.3].map(CentScale.signed), ["+4", "\u{2212}34", "0"])
    }
}

// MARK: - Papier in der Farbe der Seite (D4)

@MainActor
final class SheetPaperTests: XCTestCase {
    /// Gezeichnetes Notensystem: fünf Linien, ein Taktstrich, ein Notenkopf; rechts dunkler wie bei Licht von links.
    private func sheet(paper: CGFloat, ink: CGFloat, noise: Int = 0) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        var seed: UInt64 = 7
        return UIGraphicsImageRenderer(size: CGSize(width: 1000, height: 500), format: format).image { context in
            for x in stride(from: 0, to: 1000, by: 20) {
                let light = paper * (1 - 0.15 * CGFloat(x) / 1000)
                UIColor(white: light, alpha: 1).setFill()
                context.fill(CGRect(x: x, y: 0, width: 20, height: 500))
                UIColor(white: light * ink / paper, alpha: 1).setFill()
                for line in 0..<5 { context.fill(CGRect(x: x, y: 200 + line * 20, width: 20, height: 2)) }
            }
            UIColor(white: ink * 0.95, alpha: 1).setFill()
            context.fill(CGRect(x: 300, y: 200, width: 3, height: 82))
            context.cgContext.fillEllipse(in: CGRect(x: 500, y: 232, width: 26, height: 18))
            guard noise > 0 else { return }
            for _ in 0..<200_000 {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                UIColor(white: seed >> 60 > 7 ? 1 : 0, alpha: CGFloat(noise) / 100).setFill()
                context.fill(CGRect(x: Int(seed >> 33 % 1000), y: Int(seed >> 40 % 500), width: 2, height: 2))
            }
        }
    }

    private func gray(_ image: UIImage) throws -> GrayMap { try XCTUnwrap(GrayMap(try XCTUnwrap(image.cgImage), width: 1000)) }

    /// Auch blasser Druck behält jede Linie über die ganze Breite, und keine wird schwächer als auf dem Foto.
    func testEveryStaffLineSurvivesEvenInPalePrint() throws {
        for ink in [CGFloat(0.15), 0.5, 0.72] {
            let photo = sheet(paper: 0.93, ink: ink)
            let page = try XCTUnwrap(SheetPaper.page(photo), "Druck \(ink)")
            let old = try gray(photo), light = try gray(page.light), dark = try gray(page.dark)
            for line in 0..<5 {
                for x in stride(from: 20, to: 980, by: 40) where abs(x - 300) > 12 && abs(x - 513) > 40 {
                    func contrast(_ map: GrayMap) -> Int {
                        let y = 200 + line * 20
                        return abs(Int(map.pixels[y * 1000 + x]) - Int(map.pixels[(y + 10) * 1000 + x]))
                    }
                    XCTAssertGreaterThanOrEqual(contrast(light), contrast(old), "Linie \(line), \(x)")
                    XCTAssertGreaterThan(contrast(dark), 60, "dunkel, Linie \(line), \(x)")
                }
            }
        }
    }

    /// Der Grund ist genau die Farbe der Seite, hell und dunkel: Keine Blattkante bleibt sichtbar.
    func testPaperTakesTheColourOfThePage() throws {
        let page = try XCTUnwrap(SheetPaper.page(sheet(paper: 0.93, ink: 0.2)))
        let light = try gray(page.light), dark = try gray(page.dark)
        for x in [5, 400, 995] {
            for y in [5, 120, 490] {
                XCTAssertGreaterThanOrEqual(light.pixels[y * 1000 + x], 253)
                XCTAssertLessThan(dark.pixels[y * 1000 + x], 30)
            }
        }
    }

    /// Fast unsichtbarer Druck oder starkes Rauschen: lieber das Foto unverändert.
    func testUnsurePaperKeepsThePhoto() {
        XCTAssertNil(SheetPaper.page(sheet(paper: 0.93, ink: 0.9)), "Druck kaum dunkler als Papier")
        XCTAssertNil(SheetPaper.page(sheet(paper: 0.93, ink: 0.75, noise: 25)), "Rauschen so stark wie der Druck")
        let blank = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 200)).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 300, height: 200)) }
        XCTAssertNil(SheetPaper.page(blank), "leeres Blatt")
        let photo = sheet(paper: 0.93, ink: 0.2)
        XCTAssertTrue(SheetPicture(photo).photo === photo, "Das Foto selbst bleibt")
    }

    func testExampleSheetHasACleanPage() throws {
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        XCTAssertNotNil(SheetPaper.page(ready.photos[0]))
        for section in ready.piece.sections {
            XCTAssertNotNil(SheetPaper.page(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(section.area)))))
        }
    }
}

// MARK: - Original (K2), alles löschen (K3)

@MainActor
final class OriginalAndDeletionTests: XCTestCase {
    private var folder = tempFolder()

    override func setUp() async throws { folder = tempFolder() }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    private func files(_ store: PieceStore) -> [String] { ((try? FileManager.default.contentsOfDirectory(atPath: store.pagesFolder.path)) ?? []).sorted() }

    /// Foto vom Tisch: gerichtet gespeichert, das Original liegt daneben und geht mit der Seite.
    func testOriginalIsKeptAndGoesWithItsPage() throws {
        let store = PieceStore(folder: folder), photo = try XCTUnwrap(DemoContent.photo)
        let plain = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 80)).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 60, height: 80)) }
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.addPages([photo, plain], to: piece.id)
        var saved = try XCTUnwrap(PieceStore(folder: folder).piece(piece.id))
        XCTAssertEqual(saved.photoFiles?.count, 2)
        XCTAssertTrue(store.hasOriginal(of: saved, page: 0))
        XCTAssertFalse(store.hasOriginal(of: saved, page: 1), "Nicht gerichtet: Die Seite ist das Original")
        let original = try XCTUnwrap(store.original(of: saved, page: 0)), page = try XCTUnwrap(store.photo(of: saved, page: 0))
        XCTAssertEqual(original.size.width / original.size.height, photo.size.width / photo.size.height, accuracy: 0.01)
        // Auf dem Original ist in der Ecke noch der Tisch zu sehen, auf der gerichteten Seite nur Papier.
        func corner(_ image: UIImage) throws -> UInt8 { try XCTUnwrap(GrayMap(try XCTUnwrap(image.cgImage), width: 300)).pixels[2 * 300 + 2] }
        XCTAssertLessThan(try corner(original), 120)
        XCTAssertGreaterThan(try corner(page), 180)
        XCTAssertEqual(files(store).count, 3)
        // Tauschen: Das Original bleibt bei seiner Seite.
        store.swapPages(0, 1, of: piece.id)
        saved = try XCTUnwrap(store.piece(piece.id))
        XCTAssertFalse(store.hasOriginal(of: saved, page: 0))
        XCTAssertTrue(store.hasOriginal(of: saved, page: 1))
        store.removePage(1, of: piece.id)
        XCTAssertEqual(files(store).count, 1)
        store.addPages([photo], to: piece.id)
        XCTAssertEqual(files(store).count, 3)
        store.delete(piece.id)
        XCTAssertEqual(files(store), [])
    }

    func testAnalysedPhotoKeepsItsOriginalToo() throws {
        let store = PieceStore(folder: folder), photo = try XCTUnwrap(DemoContent.photo)
        var piece = DemoContent.etude(now: Date(), practiced: false)
        let ready = SheetStraightener.prepare([photo], piece: piece)
        store.attachPhotos(ready.photos, originals: [photo], to: &piece)
        XCTAssertTrue(store.hasOriginal(of: piece, page: 0))
        // Ist das Foto unverändert, wird es nicht doppelt gespeichert.
        store.attachPhotos([photo], originals: [photo], to: &piece)
        XCTAssertFalse(store.hasOriginal(of: piece, page: 0))
    }

    /// Danach steht kein Schlüssel der App mehr da, auch nicht die Sprache, und jede eigene Mitteilung ist abbestellt.
    func testDeletingEverythingLeavesNoKeyNoFileAndNoNotice() throws {
        let values = UserDefaults.standard, domain = try XCTUnwrap(Bundle.main.bundleIdentifier)
        let kept = values.persistentDomain(forName: domain) ?? [:]
        defer { values.setPersistentDomain(kept, forName: domain) }
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.addPages([try XCTUnwrap(DemoContent.photo)], to: piece.id)
        for key in DataEraser.keys + ["core.stage", "core.onboarding.index", "core.onboarding.answers", "core.aiConsent.service"] { values.set("x", forKey: key) }
        values.set("fr", forKey: AppSprache.key)
        AppSprache.applyToSystem("fr")
        XCTAssertNotNil(values.persistentDomain(forName: domain)?["AppleLanguages"])
        var cancelled: [String] = []
        let tuner = TunerEngine()
        tuner.setA4(442)
        DataEraser.erase(store, tuner: tuner) { cancelled += $0 }
        CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil).resetOnboarding()
        let own = ["app.", "core.", "demo.", "profile.", "reminder.", "tuner.", "AppleLanguages"]
        let left = (values.persistentDomain(forName: domain) ?? [:]).keys.filter { key in own.contains { key.hasPrefix($0) } }
        XCTAssertEqual(left.sorted(), [])
        XCTAssertEqual(AppSprache.chosen, "")
        XCTAssertEqual(tuner.a4, NoteMath.defaultA4)
        XCTAssertEqual(cancelled, [PracticeReminder.id])
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
        XCTAssertTrue(PieceStore(folder: folder).pieces.isEmpty)
    }
}

// MARK: - Stück ohne Foto, Abschnitte

@MainActor
final class PieceEditingTests: XCTestCase {
    private func newPiece(_ bars: Int = 32) -> Piece { Piece.manual(title: "Menuett", bars: bars, timeSignature: "3/4", target: 100) }

    func testManualPieceCanBePractisedAtOnce() {
        let folder = tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder), piece = newPiece()
        store.add(piece)
        XCTAssertEqual(piece.sections.map(\.fromBar), [1, 9, 17, 25])
        XCTAssertEqual(piece.sections.map(\.toBar), [8, 16, 24, 32])
        XCTAssertEqual(piece.beatsPerBar, 3)
        XCTAssertEqual(store.todayPiece?.id, piece.id)
        XCTAssertEqual(store.record(clean: true, pieceID: piece.id, sectionID: piece.sections[0].id)?.currentBpm, 64)
    }

    func testSplitCoversTheSameBars() {
        var piece = newPiece()
        piece.sections[1].state.currentBpm = 80
        piece.split(piece.sections[1].id, after: 12)
        XCTAssertEqual(piece.sections.map(\.toBar), [8, 12, 16, 24, 32])
        XCTAssertEqual(piece.sections[2].fromBar, 13)
        XCTAssertEqual(piece.sections[2].state.currentBpm, 80, "Beide Hälften behalten das Tempo")
        XCTAssertEqual(Set(piece.sections.map(\.id)).count, 5)
        piece.split(piece.sections[0].id, after: 8)
        XCTAssertEqual(piece.sections.count, 5, "Am letzten Takt gibt es nichts zu teilen")
    }

    func testMergeTakesTheWeakerState() {
        var piece = newPiece()
        piece.sections[0].state = SectionState(status: .clean, currentBpm: 100)
        piece.sections[1].state = SectionState(status: .shaky, currentBpm: 72)
        piece.mergeWithNext(piece.sections[0].id)
        XCTAssertEqual(piece.sections.map(\.toBar), [16, 24, 32])
        XCTAssertEqual(piece.sections[0].state.status, .shaky)
        XCTAssertEqual(piece.sections[0].state.currentBpm, 72)
    }

    func testMovingTheEndNeverLeavesAGap() {
        var piece = newPiece()
        piece.setEnd(piece.sections[0].id, bar: 10)
        XCTAssertEqual(piece.sections[1].fromBar, 11)
        piece.setEnd(piece.sections[0].id, bar: 99)
        XCTAssertEqual(piece.sections[0].toBar, 15, "Dem nächsten bleibt ein Takt")
        XCTAssertEqual(piece.sections[1].fromBar, 16)
        piece.setEnd(piece.sections[3].id, bar: 40)
        XCTAssertEqual(piece.totalBars, 40)
    }

    func testNewLengthKeepsPractisedSections() {
        var piece = newPiece()
        piece.sections[0].state = SectionState(status: .clean, currentBpm: 100)
        piece.setTotalBars(20)
        XCTAssertEqual(piece.sections.map(\.toBar), [8, 16, 20])
        XCTAssertEqual(piece.sections[0].state.status, .clean)
        piece.setTotalBars(30)
        XCTAssertEqual(piece.sections.last?.toBar, 30)
    }

    func testTempoByHandMovesTheLadder() {
        var piece = newPiece()
        let id = piece.sections[0].id
        piece.setCurrent(48, sectionID: id)
        XCTAssertEqual(piece.sections[0].startBpm, 48, "Unter dem Start beginnt die Leiter tiefer")
        piece.setCurrent(400, sectionID: id)
        XCTAssertEqual(piece.sections[0].state.currentBpm, 100, "Nie über das Ziel")
        piece.sections[0].state.status = .clean
        piece.setCurrent(90, sectionID: id)
        XCTAssertEqual(piece.sections[0].state.status, .shaky)
    }

    func testFreeLimitCountsOwnPiecesOnly() {
        XCTAssertFalse(PieceLimit.isReached(own: 0, plus: false))
        XCTAssertTrue(PieceLimit.isReached(own: 1, plus: false))
        XCTAssertFalse(PieceLimit.isReached(own: 9, plus: true))
    }

    func testMarkedAreaStaysOnTheSheet() {
        let area = PhotoArea(pageIndex: 0, top: 0.2, bottom: 0.5)
        XCTAssertEqual(area.moved(top: -1).top, 0)
        XCTAssertEqual(area.moved(top: 0.9).top, 0.46, accuracy: 0.0001)
        XCTAssertEqual(area.moved(bottom: 2).bottom, 1)
        XCTAssertEqual(area.moved(bottom: 0.1).bottom, 0.24, accuracy: 0.0001)
    }
}

// MARK: - Üben und Tagebuch

@MainActor
final class PracticeLogTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_790_000_000)

    func testClockStopsInTheBackground() {
        var clock = PracticeClock(start: start)
        clock.pause(at: start.addingTimeInterval(300))
        XCTAssertEqual(clock.minutes(at: start.addingTimeInterval(7_200)), 5)
        clock.resume(at: start.addingTimeInterval(7_200))
        clock.resume(at: start.addingTimeInterval(7_260))
        XCTAssertEqual(clock.minutes(at: start.addingTimeInterval(7_320)), 7)
    }

    func testDiaryNamesTheMostPractisedSection() throws {
        let piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 100)
        let a = piece.sections[0].id, b = piece.sections[1].id
        let passes = [PracticePass(clean: true, bpm: 60, sectionID: b), PracticePass(clean: false, bpm: 64, sectionID: b), PracticePass(clean: true, bpm: 60, sectionID: a)]
        let session = try XCTUnwrap(PracticeLog.session(piece: piece, passes: passes, lastSection: a, minutes: 0, note: " gut ", date: start))
        XCTAssertEqual(session.sectionID, b)
        XCTAssertEqual(session.minutes, 1)
        XCTAssertEqual(session.note, "gut")
    }

    func testJustLookingLeavesNoEntry() {
        let piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 100)
        XCTAssertNil(PracticeLog.session(piece: piece, passes: [], lastSection: nil, minutes: 0, note: "  ", date: start))
    }

    func testGoalDaysAndGroups() {
        func session(_ day: Double, _ minutes: Int) -> PracticeSession {
            PracticeSession(date: start.addingTimeInterval(day * 86_400), minutes: minutes, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: "")
        }
        let sessions = [session(0, 12), session(0, 10), session(-1, 5), session(-2, 30)]
        let week = DiaryMath.week(sessions, now: start)
        XCTAssertEqual(week.reached(20), 2)
        XCTAssertEqual(DiaryMath.minutes(sessions, on: start), 22)
        XCTAssertEqual(DiaryMath.days(sessions).map { $0.items.count }, [2, 1, 1])
        XCTAssertEqual(DiaryMath.streak(sessions, now: start), 3)
    }

    func testEditingAnEntryIsSaved() {
        let folder = tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        var session = PracticeSession(date: start, minutes: 10, pieceID: nil, pieceTitle: "", sectionID: nil, sectionLabel: "", bpm: 0, note: "")
        store.addSession(session)
        session.minutes = 25
        store.updateSession(session)
        XCTAssertEqual(PieceStore(folder: folder).sessions.map(\.minutes), [25])
        store.deleteSession(session.id)
        XCTAssertTrue(PieceStore(folder: folder).sessions.isEmpty)
    }

    func testReminderIsOnlyOnWhenItCanCome() {
        XCTAssertEqual(PracticeReminder.outcome(wanted: true, allowed: true), .on)
        XCTAssertEqual(PracticeReminder.outcome(wanted: true, allowed: false), .denied)
        XCTAssertEqual(PracticeReminder.outcome(wanted: false, allowed: true), .off)
    }
}

// MARK: - Tageswechsel und Speicher

@MainActor
final class StoreSafetyTests: XCTestCase {
    private var folder = tempFolder()

    override func setUp() async throws { folder = tempFolder() }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    func testMidnightRedrawsPagesThatShowToday() {
        let store = PieceStore(folder: folder)
        var clock = Date(timeIntervalSince1970: 1_790_000_000)
        store.now = { clock }
        let before = store.today
        let redrawn = expectation(description: "Seiten mit „heute“ zeichnen neu")
        withObservationTracking { _ = store.today } onChange: { redrawn.fulfill() }
        clock = clock.addingTimeInterval(86_400)
        store.refreshDay()
        wait(for: [redrawn], timeout: 1)
        XCTAssertEqual(store.today.timeIntervalSince(before), 86_400)
    }

    func testPerformanceDayIsStoredAtNoon() throws {
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        let late = try XCTUnwrap(Calendar.current.date(bySettingHour: 23, minute: 50, second: 0, of: Date(timeIntervalSince1970: 1_790_000_000)))
        store.setPerformance(late, for: piece.id)
        let stored = try XCTUnwrap(store.piece(piece.id)?.performanceDate)
        XCTAssertEqual(Calendar.current.component(.hour, from: stored), 12)
        XCTAssertTrue(Calendar.current.isDate(stored, inSameDayAs: late))
    }

    func testDamagedFileIsKeptBesideTheNewOne() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("notenpult.json")
        try Data("kaputt".utf8).write(to: file)
        let store = PieceStore(folder: folder)
        XCTAssertEqual(store.loaded, .damaged)
        XCTAssertTrue(store.pieces.isEmpty)
        try FileManager.default.createDirectory(at: store.takesFolder, withIntermediateDirectories: true)
        try Data("Ton".utf8).write(to: store.takesFolder.appendingPathComponent("alt.m4a"))
        store.removeOrphanTakes()
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.takesFolder.appendingPathComponent("alt.m4a").path), "Aufnahmen nicht wegräumen")
        store.add(Piece.manual(title: "Neu", bars: 8, timeSignature: "4/4", target: 80))
        XCTAssertEqual(try Data(contentsOf: file.appendingPathExtension("defekt")), Data("kaputt".utf8))
        XCTAssertEqual(PieceStore(folder: folder).pieces.count, 1)
    }

    /// So schrieb die erste Fassung der App (ohne Lage, ohne Fotos).
    func testFileFromTheFirstVersionStillOpens() throws {
        let json = """
        {"version":1,"selectedPieceID":"11111111-1111-1111-1111-111111111111","takes":[],"sessions":[
          {"id":"33333333-3333-3333-3333-333333333333","date":"2026-12-01T17:00:00Z","minutes":20,"pieceTitle":"Alt","sectionLabel":"","bpm":72,"note":"","isTeacherNote":false}],
         "pieces":[{"id":"11111111-1111-1111-1111-111111111111","title":"Alt","composer":"","instrument":"","key":"","timeSignature":"4/4","tempoMarking":"",
          "printedBpm":0,"totalBars":8,"level":"unknown","hardSpots":[],"targetBpm":96,"firstStep":"","createdAt":"2026-12-01T10:00:00Z","isExample":false,
          "sections":[{"id":"22222222-2222-2222-2222-222222222222","fromBar":1,"toBar":8,"label":"","difficulty":3,"startBpm":60,"tip":"",
           "state":{"status":"shaky","currentBpm":72,"againInRow":0,"cleanPasses":2}}]}]}
        """
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(json.utf8).write(to: folder.appendingPathComponent("notenpult.json"))
        let store = PieceStore(folder: folder)
        XCTAssertEqual(store.loaded, .ok)
        XCTAssertEqual(store.todayPiece?.sections.first?.state.currentBpm, 72)
        XCTAssertEqual(store.sessions.first?.minutes, 20)
    }

    func testAddedPagesStayWithThePiece() throws {
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        store.add(piece)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 80)).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 60, height: 80)) }
        store.addPages([image], to: piece.id)
        store.addPages([image, image], to: piece.id)
        let reloaded = try XCTUnwrap(PieceStore(folder: folder).piece(piece.id))
        XCTAssertEqual(reloaded.photoFiles?.count, 3)
        XCTAssertNotNil(store.photo(of: reloaded, page: 2))
        store.setArea(PhotoArea(pageIndex: 1, top: 0.2, bottom: 0.4), pieceID: piece.id, sectionID: piece.sections[0].id)
        XCTAssertEqual(PieceStore(folder: folder).piece(piece.id)?.sections[0].area?.pageIndex, 1)
    }

    func testDeleteAllRemovesEveryFile() {
        let store = PieceStore(folder: folder)
        store.add(Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80))
        store.deleteAll()
        XCTAssertTrue(store.pieces.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }
}

// MARK: - Mikrofon im Hintergrund (N1), Uhr (K7)

@MainActor
final class BackgroundTests: XCTestCase {
    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: "shotOpen") }

    /// Geht die App nach hinten oder wird gesperrt, ist das Mikrofon frei; auch ein Anruf schaltet es dort nicht wieder ein.
    func testTunerLetsGoOfTheMicrophoneInTheBackground() {
        // Beispiel-Anzeige statt echtem Mikrofon, sonst fragt der Simulator nach der Erlaubnis.
        UserDefaults.standard.set("tuner", forKey: "shotOpen")
        let tuner = TunerEngine()
        tuner.start()
        XCTAssertEqual(tuner.status, .listening)
        XCTAssertTrue(KeepAwake.isOn)
        NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        XCTAssertEqual(tuner.status, .idle)
        XCTAssertNil(tuner.reading)
        XCTAssertFalse(KeepAwake.isOn)
        interrupt(.ended)
        XCTAssertEqual(tuner.status, .idle)
        // Zurück auf der offenen Seite hört es wieder.
        tuner.start()
        XCTAssertEqual(tuner.status, .listening)
        // Anruf, dann Sperre, dann Anrufende: bleibt aus.
        interrupt(.began)
        NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        interrupt(.ended)
        XCTAssertEqual(tuner.status, .idle)
    }

    /// Metronom und eine bewusst gestartete Aufnahme laufen dagegen weiter.
    func testMetronomeAndRecordingContinueInTheBackground() async {
        let folder = tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let metronome = Metronome(output: FakeClick())
        let recorder = TakeRecorder(capture: FakeCapture())
        metronome.start()
        await recorder.startRecording(in: folder, for: TakeContext(pieceID: UUID(), sectionID: nil, bpm: 60))
        NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        XCTAssertTrue(metronome.isRunning)
        XCTAssertEqual(recorder.status, .recording)
        XCTAssertNotNil(recorder.recordingStarted)
        metronome.stop()
        recorder.stopAll()
        XCTAssertNotNil(metronome.stoppedAt)
        XCTAssertNotNil(recorder.stoppedAt)
        XCTAssertNil(recorder.recordingStarted)
    }

    func testClockStopsWhenACallSilencesTheMetronomeInTheBackground() {
        let t = Date(timeIntervalSince1970: 1_000_000)
        var clock = PracticeClock(start: t)
        // Nach 5 Minuten verstummt, erst nach einer Stunde zurück.
        clock.comeBack(at: t.addingTimeInterval(3600), silentSince: t.addingTimeInterval(300))
        XCTAssertEqual(clock.minutes(at: t.addingTimeInterval(3600)), 5)
        XCTAssertEqual(clock.minutes(at: t.addingTimeInterval(3660)), 6)
        var playing = PracticeClock(start: t)
        playing.comeBack(at: t.addingTimeInterval(1200), silentSince: nil)
        XCTAssertEqual(playing.minutes(at: t.addingTimeInterval(1200)), 20, "Das Metronom lief durch")
    }
}

// MARK: - Notenwert des Tempos (N3)

@MainActor
final class TempoUnitTests: XCTestCase {
    /// Punktierte Viertel = 60 in 6/8: zwei Klicks je Takt, einer je Sekunde.
    func testSixEightInDottedQuartersClicksTwicePerBar() {
        var piece = Piece.manual(title: "Barcarole", bars: 16, timeSignature: "6/8", target: 60)
        XCTAssertEqual(piece.tempoUnit, .dottedQuarter)
        XCTAssertEqual(piece.beatsPerBar, 2)
        let click = FakeClick(), metronome = Metronome(output: click)
        metronome.setBeats(piece.beatsPerBar)
        metronome.setBpm(piece.targetBpm)
        metronome.start()
        XCTAssertEqual(click.bars.last?.count, 2 * 44_100)
        metronome.stop()
        piece.tempoUnit = .eighth
        XCTAssertEqual(piece.beatsPerBar, 6)
    }

    func testClicksPerBar() {
        let expected: [(String, TempoUnit, Int?)] = [
            ("6/8", .dottedQuarter, 2), ("9/8", .dottedQuarter, 3), ("12/8", .dottedQuarter, 4), ("3/8", .dottedQuarter, 1), ("3/8", .eighth, 3),
            ("2/2", .half, 2), ("4/4", .quarter, 4), ("C", .quarter, 4), ("¢", .half, 2), ("3/4", .dottedHalf, 1), ("5/4", .half, nil), ("3/4", .dottedQuarter, 2),
            ("frei", .quarter, nil)
        ]
        for (meter, unit, count) in expected { XCTAssertEqual(Meter.clicks(meter, unit: unit), count, "\(meter) \(unit)") }
        XCTAssertEqual(Meter.usualUnit("12/8"), .dottedQuarter)
        XCTAssertEqual(Meter.usualUnit("3/8"), .eighth)
        XCTAssertEqual(Meter.usualUnit("2/2"), .half)
    }

    /// Ältere Stücke ohne Notenwert klicken genau wie bisher, und die Datei bleibt lesbar.
    func testOldPieceWithoutUnitKeepsItsClicks() throws {
        var piece = Piece.manual(title: "Alt", bars: 8, timeSignature: "6/8", target: 180)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(piece)) as? [String: Any])
        XCTAssertEqual(json["tempoUnit"] as? String, "dotted_quarter")
        json["tempoUnit"] = nil
        piece = try JSONDecoder().decode(Piece.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(piece.tempoUnit)
        XCTAssertEqual(piece.beatsPerBar, 6)
        XCTAssertEqual(piece.clickUnit, .eighth)
        XCTAssertEqual(piece.targetBpm, 180)
    }

    /// Das Feld der Auswertung kommt an; fehlt es (älterer Proxy) oder passt es nicht zum Takt, gilt das bisherige Verhalten.
    func testAnalysisCarriesTheUnit() throws {
        func piece(_ unit: String) throws -> Piece {
            let json = """
            {"is_sheet_music": true, "time_signature": "6/8", "tempo_bpm": 60, "total_bars": 16\(unit)}
            """
            return Piece.from(try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(json.utf8)))
        }
        XCTAssertEqual(try piece(", \"tempo_unit\": \"dotted_quarter\"").beatsPerBar, 2)
        XCTAssertEqual(try piece(", \"tempo_unit\": \"unknown\"").beatsPerBar, 6)
        XCTAssertEqual(try piece(", \"tempo_unit\": \"half\"").beatsPerBar, 6)
        XCTAssertEqual(try piece("").beatsPerBar, 6)
    }

    func testChangingTheMeterPicksItsUsualUnit() {
        var piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        piece.setMeter("9/8")
        XCTAssertEqual(piece.beatsPerBar, 3)
        piece.setMeter("5/4")
        XCTAssertEqual(piece.beatsPerBar, 5)
    }

    /// K5: Andere Note, gleiches Tempo. Hin und zurück kommt dasselbe heraus, und die Grenzen des Metronoms gelten.
    func testOtherUnitKeepsTheSpeed() {
        var piece = Piece.manual(title: "Barcarole", bars: 16, timeSignature: "6/8", target: 60)
        piece.printedBpm = 60
        piece.setCurrent(48, sectionID: piece.sections[0].id)
        let before = piece
        /// Dauer eines Takts in Sekunden.
        func bar(_ p: Piece) -> Double { Double(p.beatsPerBar) * 60 / Double(p.targetBpm) }
        let seconds = bar(piece)
        piece.setUnit(.eighth)
        XCTAssertEqual(piece.targetBpm, 180)
        XCTAssertEqual(piece.printedBpm, 180)
        XCTAssertEqual(piece.sections[0].state.currentBpm, 144)
        XCTAssertEqual(piece.beatsPerBar, 6)
        XCTAssertEqual(bar(piece), seconds, accuracy: 0.001)
        piece.setUnit(.dottedQuarter)
        XCTAssertEqual(piece, before)
        // Über die Grenze hinaus gibt es diese Note nicht; gekappt wird nie.
        piece.setTarget(100)
        XCTAssertEqual(piece.conflict(with: .eighth), 300)
        let fast = piece
        piece.setUnit(.eighth)
        XCTAssertEqual(piece, fast)
        var slow = Piece.manual(title: "Langsam", bars: 8, timeSignature: "4/4", target: 72)
        slow.setCurrent(43, sectionID: slow.sections[0].id)
        XCTAssertEqual(slow.conflict(with: .half), 22, "Die Zahl, die am weitesten draußen liegt")
        let before43 = slow
        slow.setUnit(.half)
        XCTAssertEqual(slow, before43)
        XCTAssertNil(slow.conflict(with: .eighth))
    }

    /// K1: Hin und zurück kommt genau derselbe Stand heraus, auch bei krummen Zahlen; eigene Änderungen dazwischen gelten.
    func testUnitSwitchComesBackExactly() {
        var piece = Piece.manual(title: "Barcarole", bars: 16, timeSignature: "6/8", target: 79)
        piece.setCurrent(47, sectionID: piece.sections[0].id)
        piece.setUnit(.eighth)
        piece.setTarget(200)
        piece.setCurrent(142, sectionID: piece.sections[1].id)
        let before = piece
        var units = UnitSwitch()
        units.set(.dottedQuarter, on: &piece)
        XCTAssertEqual(piece.targetBpm, 67)
        piece.title = "Anders"
        units.set(.eighth, on: &piece)
        XCTAssertEqual(piece.targetBpm, 200, "Ohne Gedächtnis wären es 201")
        XCTAssertEqual(piece.sections, before.sections)
        XCTAssertEqual(piece.title, "Anders")
        units.set(.dottedQuarter, on: &piece)
        piece.setTarget(71)
        units.set(.eighth, on: &piece)
        XCTAssertEqual(piece.targetBpm, 213, "Eigene Änderung gilt")
        // Altes Stück ohne Notenwert: zurückgestellt ist es wieder genau das alte.
        var old = Piece.manual(title: "Alt", bars: 8, timeSignature: "6/8", target: 180)
        old.tempoUnit = nil
        let untouched = old
        var again = UnitSwitch()
        again.set(.dottedQuarter, on: &old)
        XCTAssertEqual(old.targetBpm, 60)
        again.set(.eighth, on: &old)
        XCTAssertEqual(old, untouched)
    }

    /// Dieselbe Taktart oder dieselbe Note noch einmal gewählt: nichts ändert sich, auch nicht bei alten Stücken.
    func testChoosingTheSameAgainChangesNothing() {
        var old = Piece.manual(title: "Alt", bars: 8, timeSignature: "6/8", target: 180)
        old.tempoUnit = nil
        let before = old
        old.setMeter("6/8")
        XCTAssertEqual(old, before)
        XCTAssertEqual(old.beatsPerBar, 6)
        old.setUnit(.eighth)
        XCTAssertEqual(old.targetBpm, 180)
        XCTAssertEqual(old.sections, before.sections)
    }

    /// Überschriften trennen „Nr. 1“ und „1. Satz“ nicht; der gespeicherte Titel bleibt, wie er ist.
    func testHeadlineKeepsNumbersTogether() {
        var piece = PieceEditor.blank()
        piece.title = "Sonatine op. 36 Nr. 1, 1. Satz"
        XCTAssertEqual(piece.headline, "Sonatine op.\u{00A0}36 Nr.\u{00A0}1, 1.\u{00A0}Satz")
        XCTAssertEqual(piece.displayTitle, "Sonatine op. 36 Nr. 1, 1. Satz")
    }

    /// K1: Bei einem neuen Stück zieht der Start mit dem Ziel mit; selbst Eingestelltes bleibt.
    func testStartFollowsTheTargetOfANewPiece() {
        var piece = PieceEditor.blank()
        let own = piece.sections[1].id
        piece.setCurrent(40, sectionID: own)
        piece.setTargetOfNew(160)
        XCTAssertEqual(piece.sections[0].startBpm, 96)
        XCTAssertEqual(piece.sections[0].state.currentBpm, 96)
        XCTAssertEqual(piece.section(own)?.state.currentBpm, 40)
        XCTAssertEqual(piece.targetBpm, 160)
    }
}

// MARK: - Blatt gerade richten (D2)

@MainActor
final class SheetStraightenerTests: XCTestCase {
    /// Gezeichnetes Foto: dunkler Tisch, leicht gedrehtes Blatt, darauf Balken als „Notensysteme“ bei 20–30 % und 60–75 % der Blatthöhe.
    private func photo(turn: CGFloat, table: CGFloat = 0.2) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 900, height: 1200), format: format).image { context in
            UIColor(white: table, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 900, height: 1200))
            let cg = context.cgContext
            cg.translateBy(x: 450, y: 600)
            cg.rotate(by: turn)
            UIColor(white: 0.96, alpha: 1).setFill()
            context.fill(CGRect(x: -350, y: -500, width: 700, height: 1000))
            UIColor.black.setFill()
            for (top, bottom) in [(0.20, 0.30), (0.60, 0.75)] {
                context.fill(CGRect(x: -300, y: -500 + 1000 * top, width: 600, height: 1000 * (bottom - top)))
            }
        }
    }

    /// Wo die Balken auf dem Foto stehen, gemessen in der Blattmitte wie eine Angabe der Auswertung.
    private func area(_ top: Double, _ bottom: Double, turn: CGFloat) -> PhotoArea {
        func y(_ share: Double) -> Double { (600 + (-500 + 1000 * share) * Double(cos(turn))) / 1200 }
        return PhotoArea(pageIndex: 0, top: y(top), bottom: y(bottom))
    }

    func testTurnedSheetIsStraightenedAndTheTableIsGone() throws {
        for turn in [CGFloat(-0.05), 0.02, 0.06] {
            let result = try XCTUnwrap(SheetStraightener.straighten(photo(turn: turn)), "Drehung \(turn)")
            XCTAssertEqual(result.image.size.width / result.image.size.height, 0.7, accuracy: 0.02)
            let map = try XCTUnwrap(GrayMap(try XCTUnwrap(result.image.cgImage), width: 200))
            for x in [0, map.width - 1] { for y in [0, map.height - 1] { XCTAssertGreaterThan(map.pixels[y * map.width + x], 200, "Tisch in der Ecke") } }
        }
    }

    /// Die Klammer zeigt nach dem Richten auf dieselben Takte wie vorher.
    func testAreasMoveWithTheSheet() throws {
        for turn in [CGFloat(-0.05), 0.03, 0.06] {
            let mapping = try XCTUnwrap(SheetStraightener.straighten(photo(turn: turn))).mapping
            let first = mapping.area(area(0.20, 0.30, turn: turn)), second = mapping.area(area(0.60, 0.75, turn: turn))
            XCTAssertEqual(first.top, 0.20, accuracy: 0.012)
            XCTAssertEqual(first.bottom, 0.30, accuracy: 0.012)
            XCTAssertEqual(second.top, 0.60, accuracy: 0.012)
            XCTAssertEqual(second.bottom, 0.75, accuracy: 0.012)
        }
    }

    func testMappingThereAndBack() throws {
        let corners = SheetCorners(points: [CGPoint(x: 0.1, y: 0.05), CGPoint(x: 0.92, y: 0.09), CGPoint(x: 0.88, y: 0.95), CGPoint(x: 0.06, y: 0.9)])
        let mapping = try XCTUnwrap(SheetMapping(corners))
        for (sheet, photo) in zip([CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 1)], corners.points) {
            let out = mapping.toPhoto(sheet)
            XCTAssertEqual(out.x, photo.x, accuracy: 0.0001)
            XCTAssertEqual(out.y, photo.y, accuracy: 0.0001)
        }
        for p in [CGPoint(x: 0.3, y: 0.2), CGPoint(x: 0.8, y: 0.7)] {
            let back = mapping.toSheet(mapping.toPhoto(p))
            XCTAssertEqual(back.x, p.x, accuracy: 0.0001)
            XCTAssertEqual(back.y, p.y, accuracy: 0.0001)
        }
    }

    /// Unsichere Lage: Das Foto bleibt genau, wie es ist.
    func testUnclearPhotosStayUntouched() {
        XCTAssertNil(SheetStraightener.straighten(photo(turn: 0.02, table: 0.93)), "heller Tisch")
        XCTAssertNil(SheetStraightener.straighten(photo(turn: 0.6)), "zu schief")
        let plain = UIGraphicsImageRenderer(size: CGSize(width: 600, height: 800)).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 600, height: 800)) }
        XCTAssertNil(SheetStraightener.straighten(plain), "Blatt füllt das Bild")
        var piece = Piece.manual(title: "Test", bars: 8, timeSignature: "4/4", target: 80)
        piece.sections[0].area = PhotoArea(pageIndex: 0, top: 0.2, bottom: 0.4)
        let ready = SheetStraightener.prepare([plain], piece: piece)
        XCTAssertTrue(ready.photos[0] === plain)
        XCTAssertEqual(ready.piece.sections[0].area, piece.sections[0].area)
    }

    /// Kanten rücken in den weißen Zwischenraum: Nie wird ein System durchgeschnitten.
    func testEdgesMoveIntoTheWhiteSpace() {
        var rows = [Double](repeating: 0, count: 100)
        for i in 20..<30 { rows[i] = 0.5 }
        for i in 60..<75 { rows[i] = 0.5 }
        let ink = SheetInk(rows: rows)
        let area = ink.whole(PhotoArea(pageIndex: 0, top: 0.22, bottom: 0.72))
        XCTAssertLessThan(area.top, 0.2)
        XCTAssertGreaterThanOrEqual(area.bottom, 0.75)
        // Zu viel Weiß fällt weg: knapp an die eigenen Noten heran, ohne sie zu berühren.
        let free = ink.whole(PhotoArea(pageIndex: 0, top: 0.1, bottom: 0.5))
        XCTAssertEqual(free.top, 0.19, accuracy: 0.0001)
        XCTAssertEqual(free.bottom, 0.31, accuracy: 0.0001)
    }

    /// Das Beispielblatt: gerade gerichtet, und jede der vier Klammern umfasst genau zwei ganze Notenzeilen.
    func testExampleSheetIsReady() throws {
        let photo = try XCTUnwrap(DemoContent.photo)
        let ready = SheetStraightener.prepare([photo], piece: DemoContent.etude(now: Date(), practiced: true))
        XCTAssertFalse(ready.photos[0] === photo)
        let areas = ready.piece.sections.compactMap(\.area)
        XCTAssertEqual(areas.count, 4)
        for (a, b) in zip(areas, areas.dropFirst()) { XCTAssertLessThan(a.bottom, b.top + 0.001) }
        let ink = try XCTUnwrap(SheetInk(ready.photos[0], margin: 1))
        for edge in areas.flatMap({ [$0.top, $0.bottom] }) {
            XCTAssertLessThan(ink.rows[min(ink.rows.count - 1, Int((edge * Double(ink.rows.count)).rounded()))], 0.01, "\(edge)")
        }
        for area in areas {
            let crop = try XCTUnwrap(SectionCrop.crop(ready.photos[0], area)?.cgImage)
            XCTAssertEqual(SheetStaves(try XCTUnwrap(GrayMap(crop, width: 900))).systems.count, 2, "\(area)")
        }
    }

    // MARK: Karte und Seiten

    func testCardShowsWholeBracketsWithinItsLimit() {
        var piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 80)
        piece.sections[0].area = PhotoArea(pageIndex: 0, top: 0.1, bottom: 0.4)
        piece.sections[1].area = PhotoArea(pageIndex: 0, top: 0.38, bottom: 0.7)
        piece.sections[2].area = PhotoArea(pageIndex: 1, top: 0.1, bottom: 0.4)
        for limit in [CGFloat(200), 300, 900] {
            let layout = SheetCardLayout(image: CGSize(width: 1000, height: 1400), staves: SheetStaves(systems: [], left: 0.06, right: 0.96), sections: piece.sections, page: 0, width: 390, limit: limit)
            XCTAssertLessThanOrEqual(layout.height, limit + 0.5)
            XCTAssertEqual(layout.left + 0.06 * layout.imageWidth, 90, accuracy: 0.01, "Notenlinien beginnen rechts neben den Klammern")
            if limit == 900 { XCTAssertEqual(layout.left + 0.96 * layout.imageWidth, 366, accuracy: 0.01, "und enden an der Textkante") }
            XCTAssertEqual(layout.marks.count, 2, "nur die Abschnitte dieser Seite")
            for mark in layout.marks {
                XCTAssertGreaterThanOrEqual(mark.top, 0)
                XCTAssertLessThanOrEqual(mark.top + mark.height, layout.height + 0.5)
            }
        }
    }

    func testRemovingAndSwappingPagesMovesTheBrackets() throws {
        let folder = tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        let piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 80)
        store.add(piece)
        func page(_ width: CGFloat) -> UIImage {
            UIGraphicsImageRenderer(size: CGSize(width: width, height: 80)).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: width, height: 80)) }
        }
        store.addPages([page(50), page(60), page(70)], to: piece.id)
        for (i, page) in [0, 1, 2].enumerated() { store.setArea(PhotoArea(pageIndex: page, top: 0.1, bottom: 0.5), pieceID: piece.id, sectionID: piece.sections[i].id) }
        func ratios() -> [Int] {
            let p = store.piece(piece.id)!
            return (0..<(p.photoFiles?.count ?? 0)).compactMap { store.photo(of: p, page: $0) }.map { Int(($0.size.width / $0.size.height * 80).rounded()) }
        }
        func areas() -> [Int?] { store.piece(piece.id)!.sections.map { $0.area?.pageIndex } }
        XCTAssertEqual(ratios(), [50, 60, 70])
        store.swapPages(0, 2, of: piece.id)
        XCTAssertEqual(ratios(), [70, 60, 50])
        XCTAssertEqual(areas(), [2, 1, 0])
        store.removePage(1, of: piece.id)
        XCTAssertEqual(ratios(), [70, 50])
        XCTAssertEqual(areas(), [1, nil, 0])
        // Danach passt wieder eine neue Seite dazu, ohne eine alte zu überschreiben.
        store.addPages([page(90)], to: piece.id)
        XCTAssertEqual(ratios(), [70, 50, 90])
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: store.pagesFolder.path).count, 3)
    }

    /// K8: Umbenannt und gleich verbunden: Der neue Name bleibt.
    func testRenamedSectionKeepsItsNameWhenMerged() {
        var piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 80)
        piece.sections[0].label = "Anfang"
        piece.mergeWithNext(piece.sections[0].id)
        XCTAssertEqual(piece.sections[0].label, "Anfang")
        XCTAssertEqual(piece.sections[0].toBar, 16)
    }
}

// MARK: - Darstellung und Abo

@MainActor
final class PresentationTests: XCTestCase {
    func testLadderClimbsInsideItsFrame() {
        for count in [1, 2, 9, 40] {
            let g = LadderGeometry(count: count, size: CGSize(width: 340, height: 160))
            let points = (0..<count).map { g.center($0) }
            for (a, b) in zip(points, points.dropFirst()) {
                XCTAssertGreaterThan(b.x, a.x)
                XCTAssertLessThan(b.y, a.y)
            }
            XCTAssertTrue(points.allSatisfy { $0.x - g.lineWidth / 2 >= -0.5 && $0.x + g.lineWidth / 2 <= 340.5 && $0.y > 0 && $0.y < 160 })
        }
    }

    /// Die Treppe beginnt genau an der Textkante und endet am rechten Rand; die Note bleibt auf jeder Stufe im Bild.
    func testLadderFillsItsWidth() {
        for (height, note) in [(CGFloat(180), CGFloat(52)), (100, 46), (74, 40)] {
            let g = LadderGeometry(count: 15, size: CGSize(width: 345, height: height), noteHeight: note)
            XCTAssertEqual(g.center(0).x - g.lineWidth / 2, 0, accuracy: 0.01)
            XCTAssertEqual(g.center(14).x + g.lineWidth / 2, 345, accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(g.foot(14).y - g.note, 0, "Auch ganz oben ragt der Hals nicht hinaus")
            XCTAssertGreaterThan(g.center(0).y, g.center(14).y)
            XCTAssertLessThan(g.center(0).y + 21, height, "„Start“ und „Ziel“ stehen darunter")
        }
        XCTAssertEqual(LadderGeometry(count: 1, size: CGSize(width: 345, height: 100)).lineWidth, 345, accuracy: 0.01)
    }

    func testPlanTableShowsWeeksAndSections() throws {
        var piece = DemoContent.etude(now: Date(timeIntervalSince1970: 1_790_000_000), practiced: true)
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        let table = try XCTUnwrap(PlanTable(piece, now: now))
        XCTAssertEqual(table.columns.map(\.bars), ["9–16", "17–24", "25–32"])
        XCTAssertTrue(try XCTUnwrap(table.rows.first).isCurrent)
        XCTAssertEqual(table.rows.count, WeekPlan.weeks(piece, from: now).filter { !$0.isBuffer }.count)
        XCTAssertTrue(try XCTUnwrap(table.rows.last).bpms.allSatisfy { $0 == piece.targetBpm }, "In der letzten Übe-Woche ist das Zieltempo erreicht")
        let end = WeekPlan.weeks(piece, from: now)[0].end.local(.dateTime.day().month(.abbreviated))
        XCTAssertTrue(try XCTUnwrap(table.rows.first).date.contains(end), "Die Zeile nennt das Ende der Woche")
        for (a, b) in zip(table.rows, table.rows.dropFirst()) {
            for (x, y) in zip(a.bpms, b.bpms) { XCTAssertLessThanOrEqual(x, y) }
        }
        piece.performanceDate = Calendar.current.date(byAdding: .day, value: 5, to: now)
        XCTAssertNil(PlanTable(piece, now: now), "Unter zwei Wochen gilt der Tagesplan")
    }

    func testBandFillsItsWidthAndNeverMore() {
        let few = SectionBand.widths([8, 7, 8, 8, 7], in: 340)
        XCTAssertEqual(few.reduce(0, +) + 4 * 5, 340, accuracy: 0.01)
        XCTAssertGreaterThan(few[0], few[1])
        let many = SectionBand.widths([Int](repeating: 4, count: 40), in: 340)
        XCTAssertLessThanOrEqual(many.reduce(0, +) + 39 * 5, 340.01)
        XCTAssertTrue(SectionBand.widths([], in: 340).isEmpty)
    }

    func testPlanEndsWithThePerformance() throws {
        var piece = Piece.manual(title: "Test", bars: 24, timeSignature: "4/4", target: 100)
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        XCTAssertTrue(PlanText.lines(piece, now: now).isEmpty)
        piece.performanceDate = Calendar.current.date(byAdding: .day, value: 5, to: now)
        let days = PlanText.lines(piece, now: now)
        XCTAssertEqual(days.count, 6)
        XCTAssertTrue(try XCTUnwrap(days.first).isNow)
        XCTAssertTrue(try XCTUnwrap(days.last).isGoal)
        piece.performanceDate = Calendar.current.date(byAdding: .day, value: 28, to: now)
        XCTAssertEqual(PlanText.lines(piece, now: now).count, 5, "Vier Wochen und der Auftritt")
    }

    func testTrialReminderComesTwoDaysBeforeTheEnd() throws {
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        let yearly = try XCTUnwrap(Tarif.samples(AppRecipe.config.subscriptions).first)
        XCTAssertEqual(yearly.trialDays, 7)
        XCTAssertEqual(yearly.reminderDay, 5)
        let reminder = try XCTUnwrap(yearly.reminder(from: now))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: reminder, to: yearly.firstCharge(from: now)).day, 2)
        XCTAssertTrue(yearly.notification(from: now).contains(T("premium.manage")), "nennt den Weg zum Kündigen")
        XCTAssertTrue(yearly.terms(from: now).contains(yearly.price))
        let monthly = try XCTUnwrap(Tarif.samples(AppRecipe.config.subscriptions).last)
        XCTAssertNil(monthly.reminderDay)
    }

    func testPaywallPromisesOnlyWhatPlusAdds() {
        XCTAssertEqual(AppRecipe.paywall.benefits.count, 3)
        XCTAssertEqual(AppRecipe.paywall.benefits.first?.freeValue, "\(AppRecipe.freePieces)")
    }

    func testExampleShowsItsNotes() throws {
        let piece = DemoContent.etude(now: Date(), practiced: false)
        let photo = try XCTUnwrap(DemoContent.photo)
        for section in piece.sections { XCTAssertNotNil(SectionCrop.crop(photo, try XCTUnwrap(section.area))) }
        XCTAssertTrue(piece.isExample)
    }

    func testBackgroundSoundAndFontsAreRegistered() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String], ["audio"])
        for weight in [Font.Weight.light, .regular, .medium, .semibold] { XCTAssertNotNil(UIFont(name: NotenpultStyle.face(weight), size: 12)) }
    }
}

// MARK: - Querformat

@MainActor
final class TurnTests: XCTestCase {
    /// Quer nur, solange Noten offen sind; danach ist alles wieder hochkant.
    func testOnlyOpenNotesMayTurn() {
        var rule = TurnRule()
        XCTAssertEqual(rule.mask, .portrait)
        rule.tapped(landscape: true)
        XCTAssertEqual(rule.mask, .portrait, "Ohne Noten hilft auch Tippen nicht")
        rule.open(true)
        XCTAssertEqual(rule.mask, [.portrait, .landscape])
        rule.tapped(landscape: true)
        rule.open(false)
        XCTAssertEqual(rule.mask, .portrait)
        rule.open(true)
        XCTAssertEqual(rule.mask, [.portrait, .landscape], "Der alte Wunsch ist vergessen")
    }

    /// Angetippt bleibt es quer, auch mit Ausrichtungssperre, bis das iPhone wirklich gedreht und wieder aufgerichtet wird.
    func testTappingWinsOverTheLock() {
        var rule = TurnRule()
        rule.open(true)
        rule.tapped(landscape: true)
        XCTAssertEqual(rule.mask, .landscape)
        for flat in [UIDeviceOrientation.faceUp, .portrait, .unknown] { rule.device(flat) }
        XCTAssertEqual(rule.mask, .landscape, "Das iPhone lag noch nie quer")
        rule.device(.landscapeLeft)
        XCTAssertEqual(rule.mask, .landscape)
        rule.device(.portrait)
        XCTAssertEqual(rule.mask, [.portrait, .landscape])
        rule.tapped(landscape: false)
        rule.device(.landscapeRight)
        XCTAssertEqual(rule.mask, .portrait, "„Verkleinern“ gilt, auch wenn das iPhone noch quer liegt")
        rule.device(.portrait)
        XCTAssertEqual(rule.mask, [.portrait, .landscape])
    }

    /// Die Maske, nach der iOS fragt, und die Info.plist: Start, Kamera und Bezahlseite sind immer hochkant.
    func testAppStartsUprightAndReturnsToIt() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "UISupportedInterfaceOrientations") as? [String], ["UIInterfaceOrientationPortrait"])
        let delegate = PultDelegate()
        XCTAssertEqual(delegate.application(.shared, supportedInterfaceOrientationsFor: nil), .portrait)
        Drehung.open(true)
        XCTAssertEqual(delegate.application(.shared, supportedInterfaceOrientationsFor: nil), [.portrait, .landscape])
        Drehung.open(false)
        XCTAssertEqual(delegate.application(.shared, supportedInterfaceOrientationsFor: nil), .portrait)
    }

    private func demoPage() throws -> SheetPicture {
        SheetPicture(SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true)).photos[0])
    }

    /// Doppelt so groß wie hochkant: iPhone mit Aussparung mindestens das Doppelte, kleines iPhone fast (16 Rand auf jeder Seite).
    func testLandscapeNotesAreTwiceAsLarge() {
        let staves = SheetStaves(systems: [0...1], left: 0.05, right: 0.97), image = CGSize(width: 2000, height: 600)
        func scale(_ width: CGFloat, _ margin: CGFloat) -> CGFloat { StripLayout(image: image, staves: staves, range: 0...1, width: width, margin: margin).image.width }
        let normal = LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59), isSmall: false)
        XCTAssertEqual(normal.margin, 0)
        XCTAssertEqual(normal.bottom, 3)
        XCTAssertGreaterThan(scale(734, normal.margin) / scale(393, 24), 2.1)
        let small = LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true)
        XCTAssertEqual(small.margin, 16)
        XCTAssertGreaterThan(scale(667, small.margin) / scale(375, 24), 1.94)
    }

    /// Durchspielen: hochkant das ganze Blatt, quer immer zwei ganze Zeilen, jede genau einmal.
    func testPlayingThroughNeedsNoScrolling() throws {
        let page = try demoPage()
        XCTAssertEqual(page.staves.systems.count, 8, "Acht Zeilen, ohne den Titel")
        XCTAssertGreaterThan(page.staves.systems[0].lowerBound, 0.05)
        XCTAssertEqual(page.staves.right - page.staves.left, 0.92, accuracy: 0.03)
        let whole = StripLayout(image: page.size, staves: page.staves, range: SheetPaging.whole(page.staves), width: 375, margin: 24, limit: 363)
        XCTAssertLessThanOrEqual(whole.height, 363.01)
        for m in [LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59), isSmall: false),
                  LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true)] {
            let stretches = m.stretches([page])
            XCTAssertEqual(stretches.map(\.lines), [1...2, 3...4, 5...6, 7...8])
            XCTAssertGreaterThanOrEqual(m.barHeight(stretches, [page]), LandscapeMeasures.leastBar)
        }
    }

    /// Mehrere Seiten: Eine Stelle reicht nie über die Seite hinaus, die Zeilen zählen durch; eine zu hohe Zeile steht allein.
    func testStretchesCountAcrossPages() {
        func staves(_ count: Int) -> SheetStaves { SheetStaves(systems: (0..<count).map { Double($0) / 10...(Double($0) + 0.8) / 10 }, left: 0, right: 1) }
        let pages = [SheetPaging.Page(staves: staves(3), height: 1000), SheetPaging.Page(staves: staves(2), height: 1000)]
        let out = SheetPaging.stretches(pages, limit: 200)
        XCTAssertEqual(out.map(\.page), [0, 0, 1])
        XCTAssertEqual(out.map(\.lines), [1...2, 3...3, 4...5])
        XCTAssertEqual(SheetPaging.stretches(pages, limit: 20).count, 5)
    }

    /// Zu hoch für den Platz: kleiner und mittig, nie abgeschnitten.
    func testStripShrinksInsteadOfCutting() {
        let staves = SheetStaves(systems: [0...1], left: 0.1, right: 0.9)
        let free = StripLayout(image: CGSize(width: 1000, height: 500), staves: staves, range: 0...1, width: 393, margin: 24)
        XCTAssertEqual(free.origin.x + 0.1 * free.image.width, 24, accuracy: 0.01)
        XCTAssertEqual(free.origin.x + 0.9 * free.image.width, 369, accuracy: 0.01)
        let tight = StripLayout(image: CGSize(width: 1000, height: 500), staves: staves, range: 0...1, width: 393, margin: 24, limit: 100)
        XCTAssertEqual(tight.height, 100, accuracy: 0.01)
        XCTAssertEqual(tight.origin.x + tight.image.width / 2, 393 / 2, accuracy: 0.01)
    }

    /// Ohne erkennbare Notenlinien gilt das ganze Bild als eine Zeile.
    func testUnclearNotesStayWhole() {
        let map = GrayMap(width: 200, height: 100, pixels: [UInt8](repeating: 240, count: 20_000))
        XCTAssertEqual(SheetStaves(map), SheetStaves(systems: [0...1], left: 0, right: 1))
    }
}

// MARK: - Ganz durchspielen, Auswertung, Beispiel

@MainActor
final class WholePieceTests: XCTestCase {
    private var folder = tempFolder()

    override func setUp() async throws { folder = tempFolder() }
    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    /// Durchspielen schreibt Takte und Tempo ins Tagebuch und ändert keinen Abschnitt.
    func testPlayingThroughIsLoggedWithoutASection() throws {
        let piece = DemoContent.etude(now: Date(), practiced: true)
        let session = try XCTUnwrap(PracticeLog.session(piece: piece, passes: [], lastSection: piece.sections[0].id, minutes: 6, note: "", date: Date(), wholeBpm: 112))
        XCTAssertNil(session.sectionID)
        XCTAssertEqual(session.bpm, 112)
        XCTAssertTrue(session.sectionLabel.contains("1–32"))
        // Wer danach doch einen Abschnitt beurteilt, findet den im Tagebuch.
        let pass = PracticePass(clean: true, bpm: 76, sectionID: piece.sections[1].id)
        XCTAssertEqual(PracticeLog.session(piece: piece, passes: [pass], lastSection: nil, minutes: 6, note: "", date: Date(), wholeBpm: 112)?.sectionID, piece.sections[1].id)
    }

    func testWholeIsOfferedWhenEverythingIsClean() {
        var piece = DemoContent.etude(now: Date(), practiced: true)
        XCTAssertFalse(piece.isDone)
        for i in piece.sections.indices { piece.sections[i].state = SectionState(status: .clean, currentBpm: 120) }
        XCTAssertTrue(piece.isDone)
        piece.sections = []
        XCTAssertFalse(piece.isDone)
    }

    func testTakesOfTheWholePieceStayApart() {
        let store = PieceStore(folder: folder), piece = Piece.manual(title: "Test", bars: 16, timeSignature: "4/4", target: 80)
        store.add(piece)
        store.addTake(Take(date: Date(), pieceID: piece.id, sectionID: nil, bpm: 80, fileName: "a", seconds: 9))
        store.addTake(Take(date: Date(), pieceID: piece.id, sectionID: piece.sections[0].id, bpm: 60, fileName: "b", seconds: 9))
        XCTAssertEqual(store.wholeTakes(pieceID: piece.id).map(\.bpm), [80])
        XCTAssertEqual(store.takeList(pieceID: piece.id, sectionID: piece.sections[0].id).map(\.bpm), [60])
    }

    /// Wer das frühere Beispiel schon hat, behält es genau so.
    func testAnOlderExampleStaysUntouched() throws {
        let store = PieceStore(folder: folder)
        var old = Piece.manual(title: "Sonatine op. 36 Nr. 1, 1. Satz", composer: "Muzio Clementi", bars: 38, timeSignature: "4/4", target: 120)
        old.isExample = true
        store.add(old)
        let values = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let next = PieceStore(folder: folder)
        next.insertExampleIfNeeded(defaults: values)
        XCTAssertEqual(next.pieces.map(\.title), [old.title])
        XCTAssertEqual(next.pieces[0].sections, old.sections)
        let fresh = PieceStore(folder: tempFolder())
        fresh.insertExampleIfNeeded(defaults: values)
        XCTAssertEqual(fresh.pieces.first?.totalBars, 32)
        XCTAssertEqual(fresh.pieces.first?.composer, "")
        XCTAssertNotNil(fresh.pieces.first?.photoFiles)
        try? FileManager.default.removeItem(at: fresh.folder)
    }

    /// Jede schwere Stelle des Beispiels liegt in ihrem Abschnitt, und jeder Tipp nennt nur Takte daraus.
    func testExampleFitsItsNotes() {
        let piece = DemoContent.etude(now: Date(), practiced: false)
        XCTAssertEqual(piece.sections.map { [$0.fromBar, $0.toBar] }, [[1, 8], [9, 16], [17, 24], [25, 32]])
        XCTAssertEqual(piece.sections.map { piece.spots(in: $0).map(\.bar) }, [[], [11], [17], [30]])
        XCTAssertTrue(piece.sections[3].tip.contains("30"))
    }

    /// Abbruch und „Neues Foto“ führen zur Kamera zurück; das Schließen des Kerns nach der Übergabe schließt nicht die Seite.
    func testHandoverLeadsBackToTheCamera() throws {
        let handover = ScanHandover()
        XCTAssertTrue(handover.closes(), "Schließen an der Kamera schließt")
        let scan = PendingScan<SheetMusicAnalysis>.restored(id: UUID(), images: [], started: Date(), output: try SheetMusicFixture.demo())
        handover.take(scan)
        XCTAssertFalse(handover.closes())
        XCTAssertTrue(handover.closes(), "nur dieses eine Mal")
        XCTAssertEqual(handover.pending?.id, scan.id)
        XCTAssertNil(ReadingPage.Stand(scan.state), "Fertig: das Ergebnis statt der Lese-Seite")
        handover.drop()
        XCTAssertNil(handover.pending)
    }

    func testReadingPageNamesTheReason() {
        XCTAssertEqual(ReadingPage.Stand(.running), .running)
        XCTAssertEqual(ReadingPage.Stand(.rejected(ScanRejection(tip: ""))), .rejected)
        guard case .failed(let text, let canRetry)? = ReadingPage.Stand(.failed(.offline)) else { return XCTFail("kein Netz") }
        XCTAssertFalse(text.isEmpty)
        XCTAssertTrue(canRetry)
        guard case .failed(_, let retries)? = ReadingPage.Stand(.failed(.notConfigured)) else { return XCTFail("nicht eingerichtet") }
        XCTAssertFalse(retries)
    }

    /// Name und Takte trennen sich am letzten Punkt; so bricht nie „9–|16“.
    func testSectionNameSplitsAtTheBars() {
        XCTAssertEqual(SectionName.parts("Läufe · Takte 9–16")?.bars, "Takte 9–16")
        XCTAssertEqual(SectionName.parts("A · B · Takte 9–16")?.name, "A · B")
        XCTAssertNil(SectionName.parts("Takte 9–16"))
        XCTAssertGreaterThan(TextFit.lines("Präludium und Fuge Nr. 2 c-Moll BWV 847 aus dem Wohltemperierten Klavier", 28, width: 290), 2)
        XCTAssertEqual(TextFit.lines("Etüde in C", 28, width: 290), 1)
        XCTAssertEqual(TextFit.oneLine("Sauber im Zieltempo 120. Dieser Abschnitt sitzt.", 17, width: 327), "Sauber im Zieltempo 120.")
        XCTAssertEqual(TextFit.oneLine("Gut. Weiter mit Tempo 80.", 17, width: 327), "Gut. Weiter mit Tempo 80.")
    }
}
