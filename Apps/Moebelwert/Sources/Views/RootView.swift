import SwiftUI
import SwiftData
import PhotoCore

/// Holt das bekannte Wissen des Nutzers in den nächsten Scan (z. B. "Stempel: Thonet").
@Observable
final class ScanRequest {
    var knownFacts = ""
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "bench"
    @State private var showScan = false
    @State private var request = ScanRequest()

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "bench", title: T("tab.bench"), systemImage: "hammer") {
                    BenchView(onScan: scan, onShowPieces: { tab = "pieces" })
                },
                ShellTab(id: "pieces", title: T("tab.pieces"), systemImage: "square.grid.2x2") {
                    PiecesView(onScan: scan)
                },
                ShellTab(id: "guide", title: T("tab.guide"), systemImage: "book.closed") {
                    GuideView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { scan() }
        )
        .environment(request)
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: { request.knownFacts = "" }) {
            ScanFlowView<FurnitureAppraisal, AppraisalResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), knownFacts: request.knownFacts),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                AppraisalResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "pieces" }
                        scan.close()
                    }
                )
            }
            .environment(request)
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private func scan(knownFacts: String = "") {
        request.knownFacts = knownFacts
        showScan = true
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab pieces`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func demo() -> FurnitureAppraisal? {
        guard let url = Bundle.main.url(forResource: "DemoPiece", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(FurnitureAppraisal.self, from: data)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Piece>())) ?? 0) == 0,
              let demo = demo() else { return }
        // Erfundene Beispielstücke, keine echten Hersteller.
        let samples: [(String, Double, Decision, String)] = [
            (demo.piece.title, demo.value.asIs.typical, .open, ""),
            (T("seed.chair"), 90, .refresh, "1950er"),
            (T("seed.cabinet"), 40, .keep, "um 1900"),
            (T("seed.lamp"), 120, .sell, "1970er"),
            (T("seed.table"), 260, .sold, "1960er")
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.piece.title = sample.0
            if !sample.3.isEmpty { analysis.piece.era = sample.3 }
            let f = sample.1 / max(demo.value.asIs.typical, 1)
            func scaled(_ e: PriceEstimate) -> PriceEstimate {
                PriceEstimate(low: e.low * f, typical: e.typical * f, high: e.high * f, currency: e.currency)
            }
            analysis.value = ValueLadder(asIs: scaled(demo.value.asIs), refreshed: scaled(demo.value.refreshed), restored: scaled(demo.value.restored),
                                        dealerAsking: scaled(demo.value.dealerAsking))
            let piece = Piece(analysis: analysis, photo: nil, photoCount: index == 0 ? 3 : 1)
            piece.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            piece.decision = sample.2
            if index == 0 { piece.width = 160; piece.height = 78; piece.depth = 45 }
            if sample.2 == .sold { piece.soldPrice = 240; piece.soldAt = piece.createdAt }
            context.insert(piece)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        Achievements.evaluate(pieces: all, badges: badges)
        badges.justUnlocked = nil
    }
}
