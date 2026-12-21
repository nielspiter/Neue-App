import XCTest
@testable import Hausrunde

/// Aufzeichnung mit vorgegebener Uhr: Auto-Pause, Lücken, Zwischenstand, Freigabe.
@MainActor
final class RecorderTests: XCTestCase {
    private var clock = Date(timeIntervalSince1970: 1_800_000_000)
    private var meters = 0.0
    private let degPerMeter = 1.0 / 111_195.0

    override func setUp() async throws {
        clock = Date(timeIntervalSince1970: 1_800_000_000)
        meters = 0
        RunDraft.clear()
    }

    private func recorder(_ access: Recorder.Access = .ready) -> Recorder {
        let r = Recorder()
        r.forcedAccess = access
        r.now = { [weak self] in self?.clock ?? Date() }
        return r
    }

    private func fix(speed: Double) -> Recorder.Fix {
        Recorder.Fix(lat: 47.99 + meters * degPerMeter, lon: 7.85, alt: nil, accuracy: 5, speed: speed, time: clock)
    }

    /// Läuft `seconds` Sekunden mit 3,2 m/s, ein Punkt je Sekunde.
    private func run(_ r: Recorder, seconds: Int) {
        for _ in 0..<seconds {
            clock += 1
            meters += 3.2
            r.handle([fix(speed: 3.2)])
            r.onTick()
        }
    }

    func testAmpelstoppOhneNeuePunkteZaehltNicht() {
        let r = recorder()
        XCTAssertTrue(r.start(sport: .run, target: nil, candidates: []))
        run(r, seconds: 60)
        clock += 1
        r.handle([fix(speed: 0.1)])
        // 60 s kein einziger Punkt, nur der Sekundentakt.
        for _ in 0..<60 { clock += 1; r.onTick() }
        XCTAssertEqual(r.phase, .autoPaused)
        run(r, seconds: 60)
        XCTAssertEqual(r.phase, .running)
        XCTAssertEqual(r.moving, 120, accuracy: 6)
        XCTAssertNotNil(r.finish())
    }

    func testStillstandZaehltAuchOhneSekundentaktNicht() {
        let r = recorder()
        r.start(sport: .run, target: nil, candidates: [])
        run(r, seconds: 60)
        clock += 1
        r.handle([fix(speed: 0)])
        clock += 60
        run(r, seconds: 60)
        XCTAssertEqual(r.moving, 120, accuracy: 6)
        r.discard()
    }

    func testGebuendeltePunkteBehaltenIhreZeit() {
        let r = recorder()
        r.start(sport: .run, target: nil, candidates: [])
        var fixes: [Recorder.Fix] = []
        for _ in 0..<30 { clock += 1; meters += 3.2; fixes.append(fix(speed: 3.2)) }
        r.handle(fixes)
        XCTAssertEqual(r.points.last?.time ?? 0, 30, accuracy: 1)
        XCTAssertEqual(r.points.first?.time ?? 99, 1, accuracy: 1)
        r.discard()
    }

    func testAbgebrocheneEinheitIstNochDa() {
        let r = recorder()
        r.start(sport: .run, target: nil, candidates: [])
        run(r, seconds: 120)
        // App beendet: ein neuer Recorder kennt nur die Datei.
        let draft = RunDraft.load()
        XCTAssertEqual(draft?.distance ?? 0, r.distance, accuracy: 60)
        XCTAssertGreaterThan(draft?.points.count ?? 0, 50)
        guard let draft else { return }

        clock += 3600
        let second = recorder()
        XCTAssertTrue(second.resume(from: draft, candidates: []))
        XCTAssertEqual(second.moving, draft.moving, accuracy: 1, "die Zeit dazwischen zählt nicht")
        run(second, seconds: 30)
        let result = second.finish()
        XCTAssertGreaterThan(result?.distance ?? 0, draft.distance + 50)
        XCTAssertNotNil(RunDraft.load(), "bleibt bis zum Speichern gesichert")
        r.discard()
        XCTAssertNil(RunDraft.load())
    }

    func testOhneFreigabeLaeuftKeineUhr() {
        let r = recorder(.denied)
        XCTAssertFalse(r.start(sport: .run, target: nil, candidates: []))
        XCTAssertFalse(r.isActive)
        XCTAssertFalse(recorder(.reduced).start(sport: .run, target: nil, candidates: []))
        let asks = recorder(.ask)
        asks.start(sport: .run, target: nil, candidates: [])
        clock += 20
        XCTAssertEqual(asks.moving, 0, "vor der Antwort zählt nichts")
        asks.discard()
    }

    func testAndereStreckeVerlaesstDieVorgewaehlteRunde() {
        let shape = stride(from: 0.0, through: 3000, by: 25).map { GeoPoint(lat: 47.99, lon: 7.85 + $0 * degPerMeter, time: $0 / 3) }
        let target = RouteTarget(id: UUID(), name: "Ost", sport: .run, length: 3000, shape: shape, best: shape, bestTime: 1000)
        let r = recorder()
        r.start(sport: .run, target: target, candidates: [])
        run(r, seconds: 200)
        XCTAssertNil(r.target)
        r.discard()
    }

    func testRennenPunktAufDerRunde() {
        let pts = stride(from: 0.0, through: 1000, by: 10).map { GeoPoint(lat: 47.99 + $0 * degPerMeter, lon: 7.85) }
        XCTAssertEqual(pts[0].distance(to: RouteRace.point(at: 455, on: pts)), 455, accuracy: 1)
        XCTAssertEqual(RouteRace.point(at: 5000, on: pts), pts.last)
        XCTAssertEqual(RouteRace.point(at: -5, on: pts), pts.first)
        XCTAssertEqual(Units.gapPlain(-10), "10 s")
        XCTAssertEqual(Units.gapPlain(65), "1:05")
    }

    func testUhrLaeufeWerdenMitUeberlappungGesucht() {
        let last = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(last.timeIntervalSince(HealthLink.importStart(last: last, now: last)), 7 * 86_400, accuracy: 1)
        XCTAssertEqual(last.timeIntervalSince(HealthLink.importStart(last: nil, now: last)), 90 * 86_400, accuracy: 1)
    }

    func testWocheInNewYork() {
        var cal = WeekBand.isoCalendar
        XCTAssertEqual(cal.timeZone, .current)
        cal.timeZone = TimeZone(identifier: "America/New_York")!
        let evening = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 20))!
        let band = WeekBand.make(entries: [(date: evening, km: 5)], weekOf: evening, goalKm: 20, calendar: cal)
        XCTAssertEqual(band.kmPerDay[0], 5)
        XCTAssertEqual(band.missing, 15, accuracy: 0.01)
    }

    func testBeispielStreckeHatIhreLaenge() {
        let line = DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200)
        XCTAssertEqual(RouteMath.length(DemoData.timed(line, secPerKm: 143)), 11_200, accuracy: 60)
    }
}
