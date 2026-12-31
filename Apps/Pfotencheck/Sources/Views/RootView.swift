import SwiftUI
import SwiftData
import UIKit
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Pet> { $0.passedAt == nil }, sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]

    /// Liegt in der App, damit ein Sprachwechsel im Profil nicht auf Start zurückspringt.
    @Binding var tab: String
    @State private var setup: SetupRequest?
    @State private var session = CheckSession()
    /// Die Kamera öffnet erst, wenn das Blatt mit den Fragen ganz zu ist.
    @State private var startAfterSetup = false
    @State private var showScan = false
    /// Früherer Check derselben Stelle, beim Start festgehalten (der neue Check soll sich nicht selbst vergleichen).
    @State private var previous: HealthCheck?

    var body: some View {
        TabView(selection: $tab) {
            HomeView(onCheck: begin)
                .offersUndo()
                .quietTabBar()
                .tabItem { Label(T("tab.home"), systemImage: "pawprint") }
                .tag("home")
            HistoryView(onCheck: begin)
                .offersUndo()
                .quietTabBar()
                .tabItem { Label(T("tab.history"), systemImage: "folder") }
                .tag("history")
            EmergencyView()
                .quietTabBar()
                .tabItem { Label { Text(T("tab.emergency")) } icon: { Image(uiImage: Self.emergencyIcon) } }
                .tag("emergency")
            ProfileScreen()
                .quietTabBar()
                .tabItem { Label(T("tab.profile"), systemImage: "person") }
                .tag("profile")
        }
        .tellsWhenNotSaved()
        .onAppear {
            if let start = ScreenshotSupport.prepare(context: context, badges: badges) { tab = start }
            if !ScreenshotSupport.isRunning { CareReminders.refresh(context) }
            openSetupForShot()
        }
        .fullScreenCover(item: $setup, onDismiss: {
            guard startAfterSetup else { return }
            startAfterSetup = false
            showScan = true
        }) { request in
            CheckSetupView(request: request, onStart: { prepared in
                session = prepared
                previous = previousCheck(for: prepared)
                startAfterSetup = true
                setup = nil
            }, onCancel: { setup = nil })
        }
        .fullScreenCover(isPresented: $showScan) { scanFlow }
        // Keine Frage nach einer Bewertung, solange ein Tier dringend zum Tierarzt soll.
        .reviewPrompt(core: core, isBusy: showScan || setup != nil || checks.contains { $0.isOpen && $0.urgency >= .today })
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Für Bildschirmfotos: Beispiel-Check direkt zeigen, sonst erst die Kurz-Abfrage.
            if UserDefaults.standard.bool(forKey: "shotScan") {
                // Ohne Kennung: Die Beispieltiere entstehen erst jetzt, `pet(for:)` nimmt dann das erste.
                session = CheckSession(area: .paw, side: .right)
                // Bildschirmfotos: `open` = Notiz, die die App nicht versteht; `denied` = Gefahrenwort, auf Nachfrage verneint.
                switch UserDefaults.standard.string(forKey: "shotResult") {
                case "open":
                    session.note = T("result.shot.note")
                    session.noteAnswered = true
                case "denied":
                    session.note = T("setup.note.shot.open")
                    session.noteAnswered = true
                // `noneGift` = kein Tier erkannt, aber Gift angekreuzt.
                case "noneGift": session.flags = ["poison"]
                default: break
                }
                previous = nil
                showScan = true
            } else {
                setup = SetupRequest()
            }
        }
    }

    /// Wer einen neuen Check beginnt, hat sich entschieden: „Rückgängig machen“ hat ausgedient.
    private func begin(_ request: SetupRequest) {
        UndoCenter.shared.clear()
        setup = request
    }

    private var scanFlow: some View {
        ScanFlowView<PetCheckAnalysis, CheckResultView>(
            config: AppRecipe.scanConfig(session: session, pet: pet(for: session), previous: previous),
            // Unbrauchbare Fotos, Kontrollfotos und Fotos bei Warnzeichen zählen nicht als Gratis-Check.
            countsAsScan: { Triage.countsAsCheck($0, isFollowUp: Triage.isFree(session)) },
            onClose: { showScan = false }
        ) { scan in
            CheckResultView(
                images: ScreenshotSupport.shotImages ?? scan.images,
                analysis: scan.output.withoutMedication,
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

    /// Rotes Kreuz in der Leiste: findet man auch ohne zu lesen.
    private static let emergencyIcon: UIImage = {
        let symbol = UIImage(systemName: "cross.case.fill") ?? UIImage()
        return symbol.withTintColor(Palette.uiDynamic(0xCC2B2B, 0xFF6F68), renderingMode: .alwaysOriginal)
    }()

    private func pet(for session: CheckSession) -> Pet? {
        pets.first { $0.id == session.petID } ?? (session.petID == nil ? pets.first : nil)
    }

    /// Der Check, zu dem dieses Kontrollfoto gehört, sonst der letzte an derselben Stelle.
    private func previousCheck(for session: CheckSession) -> HealthCheck? {
        if let original = session.followUpOf { return checks.first { $0.id == original } }
        let key = SpotKey(id: UUID(), followUpOf: nil, area: session.area, side: session.side, point: session.spot, photo: session.photoSpot)
        return checks.first { $0.petID == session.petID && Spots.same($0.spotKey, key) }
    }

    /// Bildschirmfotos der Kurz-Abfrage: `-shotSetup what|flags|general|note|emergency`.
    private func openSetupForShot() {
        guard UserDefaults.standard.string(forKey: "shotSetup") != nil, setup == nil else { return }
        setup = SetupRequest(area: .paw, side: .right)
    }
}

/// Womit die Kurz-Abfrage startet (z. B. ein Kontrollfoto für eine bestimmte Stelle).
struct SetupRequest: Identifiable {
    let id = UUID()
    var petID: UUID?
    var area: BodyArea?
    var side: BodySide?
    var spot: CGPoint?
    var photoSpot: PhotoSpot?
    /// Kontrollfoto zu diesem Check.
    var followUpOf: UUID?

    init(petID: UUID? = nil, area: BodyArea? = nil, side: BodySide? = nil, spot: CGPoint? = nil, photoSpot: PhotoSpot? = nil) {
        self.petID = petID
        self.area = area
        self.side = side
        self.spot = spot
        self.photoSpot = photoSpot
    }

    /// Kontrollfoto: Tier und Stelle stehen schon fest.
    init(followUp check: HealthCheck) {
        petID = check.petID
        area = check.area
        side = check.side
        spot = check.spot
        photoSpot = check.photoSpot
        followUpOf = check.id
    }
}
