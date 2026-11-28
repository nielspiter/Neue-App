import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]

    @State private var tab = "lawn"
    @State private var showModePicker = false
    @State private var mode: CheckMode = .lawn
    /// Stelle der Prüfung (leer = ganzer Rasen) und ob es eine Nachkontrolle einer gespeicherten Stelle ist.
    @State private var spot = ""
    @State private var isFollowUp = false
    @State private var showScan = false
    /// Letzte Rasen-Prüfung beim Start festgehalten (der neue Check soll sich nicht mit sich selbst vergleichen).
    @State private var previous: LawnCheck?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "lawn", title: T("tab.lawn"), systemImage: "leaf") {
                    LawnHomeView(onScan: { start($0, spot: $1) }, onShowCalendar: { tab = "calendar" })
                },
                ShellTab(id: "calendar", title: T("tab.calendar"), systemImage: "calendar") {
                    CareCalendarView()
                },
                ShellTab(id: "weeds", title: T("tab.weeds"), systemImage: "camera.macro") {
                    WeedsView(onScan: { start(.weed, spot: "") })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { showModePicker = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .sheet(isPresented: $showModePicker) {
            ModePickerSheet { picked in
                showModePicker = false
                // Kurz warten, bis das Blatt geschlossen ist, dann die Kamera öffnen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { start(picked, spot: "") }
            }
            .presentationDetents([.height(420)])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<LawnAnalysis, CheckResultView>(
                config: AppRecipe.scanConfig(mode: mode, spot: spot, profile: LawnProfile(answers: OnboardingStore.load()), previous: previous),
                // Nachkontrollen einer gespeicherten Stelle kosten keine Gratis-Auswertung.
                countsAsScan: { $0.isUsable && !isFollowUp },
                onClose: { showScan = false }
            ) { scan in
                CheckResultView(
                    image: scan.image, analysis: scan.output.cleaned, mode: mode, initialSpot: spot,
                    previous: previous, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { destination in
                        if let destination { tab = destination }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showModePicker)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            start(.lawn, spot: "")
        }
    }

    private func start(_ picked: CheckMode, spot name: String) {
        mode = picked
        spot = picked == .weed ? "" : name
        isFollowUp = !spot.isEmpty && checks.contains { $0.spot.lowercased() == spot.lowercased() }
        // Vergleich nur mit derselben Stelle (oder dem ganzen Rasen).
        previous = picked == .weed ? nil : checks.first { $0.countsForTraits && $0.spot.lowercased() == spot.lowercased() }
        showScan = true
    }
}

/// Auswahl vor der Kamera: ganzen Rasen prüfen oder ein Unkraut bestimmen.
struct ModePickerSheet: View {
    @Environment(\.theme) private var theme
    let onPick: (CheckMode) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("mode.title")).font(theme.heading(.title3))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 22)
            option(.lawn, symbol: "square.grid.3x3.fill", title: T("mode.lawn"), detail: T("mode.lawn.d"))
            option(.weed, symbol: "camera.macro", title: T("mode.weed"), detail: T("mode.weed.d"))
            Label(T("mode.privacy"), systemImage: "lock.fill")
                .font(theme.font(.caption)).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .screenBackground()
    }

    private func option(_ mode: CheckMode, symbol: String, title: String, detail: String) -> some View {
        Button {
            Haptics.tap()
            onPick(mode)
        } label: {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 56, height: 56)
                    .background(mode == .lawn ? theme.accent : theme.accentSecondary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(theme.heading(.headline)).foregroundStyle(.primary)
                    Text(detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
    }
}
