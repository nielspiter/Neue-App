import SwiftUI
import PhotoCore

/// Menüleiste (SOLL.md Abschnitt 3): Pult · Stücke · [Foto] · Tagebuch · Profil.
/// Metronom und Stimmgerät liegen als Leiste auf dem Pult, Üben öffnet sich als ganze Seite.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PieceStore.self) private var store
    @State private var tab = "pult"
    @State private var showScan = false
    @State private var practice: PracticeTarget?
    @State private var tool: PultTool?
    @MainActor private static var didPrepare = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "pult", title: T("tab.pult"), systemImage: "music.note") {
                    PultView(onScan: { showScan = true }, onPractice: { practice = $0 }, onTool: { tool = $0 })
                },
                ShellTab(id: "pieces", title: T("tab.pieces"), systemImage: "music.note.list") {
                    PiecesView(onScan: { showScan = true }, onPractice: { practice = $0 })
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            scanTitle: T("scan.short"),
            onScan: { showScan = true }
        )
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<SheetMusicAnalysis, AnyView>(
                config: AppRecipe.scanConfig(),
                // Unbrauchbare Fotos (keine Noten erkannt) kosten keine Gratis-Auswertung.
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("reject.title"), tip: T("reject.tip"))
                },
                onClose: { showScan = false }
            ) { scan in
                AnyView(SheetResultView(scan: scan) { _ in
                    scan.close()
                    tab = "pult"
                })
            }
        }
        .fullScreenCover(item: $practice) { target in
            PracticeView(target: target)
        }
        .sheet(item: $tool) { tool in
            ToolSheet(tool: tool)
                .presentationDetents([.medium, .large])
        }
        .reviewPrompt(core: core, isBusy: showScan || practice != nil)
        // Pflicht: öffnet die Kamera direkt nach dem Einstieg und für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
    }

    /// Beispielstück beim ersten Start; Startargumente für Bildschirmfotos:
    /// `-seedDemo YES` (Übe-Stand und Tagebuch), `-startTab pieces|diary|profile`, `-shotOpen practice|metronome|tuner|piece`,
    /// `-shotDiary progress` (Tagebuch auf „Fortschritt“).
    private func prepare() {
        guard !Self.didPrepare else { return }
        Self.didPrepare = true
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "seedDemo") { store.seedDemo() }
        store.insertExampleIfNeeded()
        if let start = defaults.string(forKey: "startTab") { tab = start }
        switch defaults.string(forKey: "shotOpen") {
        case "practice":
            if let piece = store.todayPiece { practice = PracticeTarget(pieceID: piece.id, sectionID: piece.nextSection?.id) }
        case "metronome":
            tool = .metronome
        case "tuner":
            tool = .tuner
        default:
            break
        }
    }
}
