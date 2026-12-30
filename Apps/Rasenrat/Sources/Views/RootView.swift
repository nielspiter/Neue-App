import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(CareReminders.storageKey) private var remindersOn = false
    @Environment(\.scenePhase) private var scenePhase

    @State private var tab = "lawn"
    @State private var mode: CheckMode = .lawn
    /// Stelle der Prüfung (leer = ganzer Rasen) und ob es eine Nachkontrolle einer gespeicherten Stelle ist.
    @State private var spot = ""
    @State private var isFollowUp = false
    @State private var showScan = false

    private static let tabIDs: Set<String> = ["lawn", "calendar", "weeds", "profile"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "lawn", title: T("tab.lawn"), systemImage: "leaf") {
                    LawnHomeView(onScan: { start($0, spot: $1) }).offersUndo()
                },
                ShellTab(id: "calendar", title: T("tab.calendar"), systemImage: "calendar") {
                    CareCalendarView(onScan: { start($0, spot: $1) }).offersUndo()
                },
                ShellTab(id: "weeds", title: T("tab.weeds"), systemImage: "camera.macro") {
                    WeedsView(onScan: { start($0, spot: $1) }).offersUndo()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.lawn"),
            // Jeder Bereich hat seinen eigenen, eindeutigen Knopf; ein zweiter Kamera-Knopf wäre doppelt.
            hidesScanButtonOn: Self.tabIDs,
            reservesBarInStacks: true,
            onScan: { start(.lawn, spot: "") }
        )
        .badgeCelebration(store: badges)
        .tellsWhenNotSaved()
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            #if DEBUG
            // Nur für Bildschirmfotos (`-shotUndo YES`): die Zeile nach dem Löschen eines Befunds.
            if UserDefaults.standard.bool(forKey: "shotUndo") { UndoCenter.shared.propose(T("undo.check")) {} }
            #endif
        }
        .fullScreenCover(isPresented: $showScan) { scanFlow }
        // Erinnerungen folgen dem Plan: beim Start, beim Zurückkommen und nach jeder Änderung.
        .task(id: reminderStamp) {
            guard remindersOn, scenePhase != .background else { return }
            let book = LawnBook(checks: checks, marks: marks, entries: entries, stand: stand)
            await CareReminders.refresh(book.reminders())
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            start(.lawn, spot: DemoPhoto.isSeeded ? T("demo.spot") : "")
        }
    }

    private var reminderStamp: String {
        guard remindersOn else { return "" }
        let found = checks.map { "\($0.id)\($0.spot)\($0.answerRaw)\($0.fedAgain)" } + marks.map(\.key) + entries.map { "\($0.id)" }
        return "\(stand) \(scenePhase == .background) \(Heute.year)-\(Heute.month) \(found.joined())"
    }

    private var scanFlow: some View {
        ScanFlowView<LawnAnalysis, CheckResultView>(
            config: AppRecipe.scanConfig(mode: mode, profile: LawnProfile(answers: OnboardingStore.load()), isFollowUp: isFollowUp),
            countsAsScan: { $0.isUsable && !isFollowUp },
            onClose: { showScan = false }
        ) { scan in
            CheckResultView(
                image: scan.image, analysis: scan.output.cleaned, mode: mode, initialSpot: spot, isDemo: scan.isDemo,
                onRetake: scan.retake,
                onDone: { destination in
                    if let destination { tab = destination }
                    scan.close()
                }
            )
        }
    }

    private func start(_ picked: CheckMode, spot name: String) {
        // Wer ein neues Foto beginnt, hat sich entschieden.
        UndoCenter.shared.clear()
        mode = picked
        spot = picked == .weed ? "" : name
        isFollowUp = !spot.isEmpty && checks.contains { $0.spot.lowercased() == spot.lowercased() }
        showScan = true
    }
}
