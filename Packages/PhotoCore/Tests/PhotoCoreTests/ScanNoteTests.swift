import SwiftUI
import XCTest
@testable import PhotoCore

/// Die Notiz aus der Kamera kommt in voller Länge beim Ergebnis der App an (`ScanResult.userDescription`).
@MainActor
final class ScanNoteTests: XCTestCase {
    private final class Probe {
        var results: [ScanResult<Int>] = []
    }

    private struct Page: View {
        let scan: ScanResult<Int>
        let probe: Probe

        var body: some View { Color.white.onAppear { probe.results.append(scan) } }
    }

    private func services() -> CoreServices {
        let config = AppConfig(
            id: "scan-note", displayName: "X", theme: .default, freeScans: 3,
            subscriptions: SubscriptionConfig(yearlyID: "y"),
            legal: LegalLinks(privacy: URL(string: "https://example.com")!, terms: LegalLinks.appleStandardTerms),
            proxy: ProxyConfig(baseURL: nil, sharedSecret: "")
        )
        return CoreServices(config: config, paywall: PaywallContent(headline: "H", benefits: []), demoResult: Data("7".utf8))
    }

    /// Zeigt den Ablauf in einem Fenster und wartet, bis so viele Ergebnis-Seiten erschienen sind.
    private func wait(for count: Int, _ probe: Probe) async throws {
        for _ in 0..<100 where probe.results.count < count { try await Task.sleep(nanoseconds: 100_000_000) }
        XCTAssertGreaterThanOrEqual(probe.results.count, count, "Ergebnis-Seite nicht erschienen")
    }

    private func window(_ view: some View) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        window.layoutIfNeeded()
        return window
    }

    func testExistingCallsStayValidAndDefaultIsNil() {
        let result = ScanResult<Int>(images: [], output: 1, isDemo: false, close: {}, retake: {}, corrections: [:], reanalysesLeft: 0,
                                     reanalyze: { _ in }, question: nil, ask: { _ in }, captureID: UUID(), depth: nil)
        XCTAssertNil(result.userDescription)
        XCTAssertNil(PendingScan<Int>(id: UUID(), images: []) { .done(1) }.userDescription)
        XCTAssertNil(PendingScan<Int>.restored(id: UUID(), images: [], started: Date(), output: 1).userDescription)
    }

    func testNoteIsTrimmedButNeverCut() {
        XCTAssertNil(ScanFlowView<Int, EmptyView>.note(" \n "))
        let long = String(repeating: "Vorspeise ", count: 60) + "Nussallergie"
        XCTAssertEqual(ScanFlowView<Int, EmptyView>.note("  " + long + "\n"), long)
    }

    /// Im Hintergrund fertig geworden, danach Neuauswertung und Rückfrage: Die Notiz bleibt dabei.
    func testNoteReachesTheResultAndSurvivesReanalysis() async throws {
        let core = services()
        let hadConsent = core.hasAIConsent
        core.giveAIConsent()
        defer { if !hadConsent { core.withdrawAIConsent() } }
        let note = String(repeating: "x", count: 400) + " Nussallergie"
        let pending = PendingScan<Int>(id: UUID(), images: [ImagePrep.placeholder(color: .red)], userDescription: note) { .done(5) }
        pending.start()
        await pending.finished()
        let probe = Probe()
        let shown = window(ScanFlowView<Int, Page>(
            config: ScanFlowConfig(title: "t", tips: [], analyzingSteps: ["s"]), resuming: pending, onClose: {}
        ) { Page(scan: $0, probe: probe) }.environment(core))
        defer { shown.isHidden = true }
        try await wait(for: 1, probe)
        XCTAssertEqual(probe.results.first?.output, 5)
        XCTAssertEqual(probe.results.first?.userDescription, note)
        probe.results.first?.reanalyze(["Marke": "A"])
        try await wait(for: 2, probe)
        XCTAssertEqual(probe.results.last?.output, 7)
        XCTAssertEqual(probe.results.last?.userDescription, note)
        probe.results.last?.ask("Warum?")
        try await wait(for: 3, probe)
        XCTAssertEqual(probe.results.last?.question, "Warum?")
        XCTAssertEqual(probe.results.last?.userDescription, note)
    }

    /// Die freiwillige Prüfung mit Notiz gilt statt der einfachen; ohne sie zählt es wie bisher.
    func testCountingCanUseTheNote() async throws {
        let core = services()
        let hadConsent = core.hasAIConsent
        core.giveAIConsent()
        defer { if !hadConsent { core.withdrawAIConsent() } }
        for (counts, usesNote, expected) in [(true, true, 0), (false, false, 0), (true, false, 1)] {
            let probe = Probe()
            var notes: [String?] = []
            let withNote: ((Int, String?) -> Bool)? = usesNote ? { _, note in
                notes.append(note)
                return false
            } : nil
            let before = core.positiveMoments
            let shown = window(ScanFlowView<Int, Page>(
                config: ScanFlowConfig(title: "t", tips: [], analyzingSteps: ["s"], checksPhotoQuality: false, isFreeOfCharge: true, context: { ["description": " Zöliakie "] }),
                presetImages: [ImagePrep.placeholder(color: .red)], countsAsScan: { _ in counts }, countsWithNote: withNote, onClose: {}
            ) { Page(scan: $0, probe: probe) }.environment(core))
            defer { shown.isHidden = true }
            try await wait(for: 1, probe)
            XCTAssertEqual(core.positiveMoments - before, expected)
            XCTAssertEqual(notes, usesNote ? ["Zöliakie"] : [])
        }
    }

    /// Foto aus der Mediathek oder vorgegeben, ohne Notiz: `nil`.
    func testNoNoteIsNil() async throws {
        let core = services()
        let hadConsent = core.hasAIConsent
        core.giveAIConsent()
        defer { if !hadConsent { core.withdrawAIConsent() } }
        let probe = Probe()
        let shown = window(ScanFlowView<Int, Page>(
            config: ScanFlowConfig(title: "t", tips: [], analyzingSteps: ["s"], checksPhotoQuality: false, isFreeOfCharge: true),
            presetImages: [ImagePrep.placeholder(color: .red)], onClose: {}
        ) { Page(scan: $0, probe: probe) }.environment(core))
        defer { shown.isHidden = true }
        try await wait(for: 1, probe)
        XCTAssertNil(probe.results.first?.userDescription)
    }
}
