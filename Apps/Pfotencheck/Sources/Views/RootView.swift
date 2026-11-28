import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]

    @State private var tab = "home"
    @State private var setup: SetupRequest?
    @State private var session = CheckSession()
    @State private var showScan = false
    /// Früherer Check desselben Bereichs, beim Start festgehalten (der neue Check soll sich nicht selbst vergleichen).
    @State private var previous: HealthCheck?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "pawprint") {
                    HomeView(onCheck: { startSetup($0) })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "folder") {
                    HistoryView(onCheck: { startSetup($0) })
                },
                ShellTab(id: "emergency", title: T("tab.emergency"), systemImage: "cross.case") {
                    EmergencyView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("check.new"),
            onScan: { startSetup(SetupRequest()) }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.prepare(context: context, badges: badges) { tab = start }
        }
        .sheet(item: $setup) { request in
            CheckSetupView(request: request, onStart: { prepared in
                setup = nil
                session = prepared
                previous = previousCheck(for: prepared)
                // Kurz warten, bis das Blatt geschlossen ist, dann die Kamera öffnen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { showScan = true }
            }, onCancel: { setup = nil })
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<PetCheckAnalysis, CheckResultView>(
                config: AppRecipe.scanConfig(session: session, pet: pet(for: session), previous: previous),
                // Unbrauchbare Fotos und Kontrollfotos zu einem früheren Check zählen nicht als Gratis-Check.
                countsAsScan: { Triage.countsAsCheck($0, isFollowUp: session.followUpOf != nil) },
                onClose: { showScan = false }
            ) { scan in
                CheckResultView(
                    images: ScreenshotSupport.shotImages ?? scan.images,
                    analysis: scan.output,
                    session: session,
                    pet: pet(for: session),
                    previous: previous,
                    isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { goToHistory in
                        if goToHistory { tab = "history" }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || setup != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Für Bildschirmfotos: Beispiel-Check direkt zeigen, sonst erst die Kurz-Abfrage.
            if UserDefaults.standard.bool(forKey: "shotScan") {
                session = CheckSession(petID: pets.first?.id, area: .skin)
                previous = nil
                showScan = true
            } else {
                startSetup(SetupRequest())
            }
        }
    }

    private func startSetup(_ request: SetupRequest) {
        setup = request
    }

    private func pet(for session: CheckSession) -> Pet? {
        pets.first { $0.id == session.petID } ?? (session.petID == nil ? pets.first : nil)
    }

    /// Letzter Check desselben Bereichs beim selben Tier, für den Vergleich.
    private func previousCheck(for session: CheckSession) -> HealthCheck? {
        checks.first { $0.petID == session.petID && $0.areaRaw == session.area.rawValue }
    }
}

/// Womit die Kurz-Abfrage startet (z. B. ein Kontrollfoto für einen bestimmten Bereich).
struct SetupRequest: Identifiable {
    let id = UUID()
    var petID: UUID?
    var area: BodyArea?
    /// Kontrollfoto zu diesem Check.
    var followUpOf: UUID?
}
