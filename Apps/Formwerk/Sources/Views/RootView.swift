import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich mit eigener, flacher Menüleiste: vier gleich breite Plätze, die Kamera liegt als Knopf im Inhalt.
struct RootView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case home, compare, progress, profile
        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: return T("tab.home")
            case .compare: return T("tab.compare")
            case .progress: return T("tab.progress")
            case .profile: return T("tab.profile")
            }
        }

        /// Nur für die große Anzeige beim Gedrückthalten; in der Leiste stehen die eigenen Zeichen (`TabGlyph`).
        var symbol: String {
            switch self {
            case .home: return "house"
            case .compare: return "arrow.left.and.right"
            case .progress: return "chart.bar"
            case .profile: return "person"
            }
        }
    }

    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    /// `false` = Der Speicher ließ sich nicht öffnen; das steht dann oben auf jeder Seite.
    let isPersistent: Bool

    @State private var tab = Tab.home
    @State private var showScan = false
    @State private var confirmEarly = false
    /// Der heutige Tag für alle Seiten. Ohne Auffrischen stünde nach Mitternacht noch „1 Tag“ da.
    @State private var today = Date.now
    @AppStorage(FormLanguage.key) private var language = ""

    var body: some View {
        layout
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .now }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in today = .now }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                today = .now
                Task { await refreshReminders() }
            }
            // Neuer, gelöschter oder eingelesener Check-in: Termin und Erinnerung ziehen mit.
            .onChange(of: checkIns.first?.date) { _, _ in
                today = .now
                Task { await refreshReminders() }
            }
            .onChange(of: language) { _, _ in Task { await refreshReminders() } }
            .task {
                ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
                if let start = ScreenshotSupport.startTab.flatMap(Tab.init(rawValue:)) { tab = start }
                await refreshReminders()
                await CheckInStore.bringUpToDate(in: context)
            }
            .task { await ScreenshotSupport.scrollIfRequested() }
    }

    private var layout: some View {
        VStack(spacing: 0) {
            if !isPersistent {
                Text(T("store.failed"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Ink.text)
                    .padding(.horizontal, FormLayout.margin)
                    .padding(.vertical, 8)
            }
            // Nach einem Sprachwechsel zeichnen sich Seite und Menüleiste neu.
            page.id(language).frame(maxWidth: .infinity, maxHeight: .infinity)
            bar.id(language)
        }
        .background(Ink.ground.ignoresSafeArea())
        .badgeCelebration(store: badges)
        .tellsWhenNotSaved()
        .confirmationDialog(T("early.title"), isPresented: $confirmEarly, titleVisibility: .visible) {
            Button(T("early.go")) { showScan = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("early.body"))
        }
        .fullScreenCover(isPresented: $showScan) {
            CheckInFlow(checkIns: checkIns.reversed(), onClose: { showScan = false })
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Öffnet den Ablauf für Bildschirmfotos (`-shotScan YES`, `-shotCameraPreview YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    @ViewBuilder
    private var page: some View {
        switch tab {
        case .home: HomeView(now: today, onCheckIn: requestScan, onCompare: { tab = .compare })
        case .compare: CompareView(onCheckIn: requestScan)
        case .progress: ProgressScreen(now: today, onCheckIn: requestScan)
        case .profile: ProfileScreen()
        }
    }

    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 0) {
                ForEach(Tab.allCases) { item in
                    Button { tab = item } label: {
                        VStack(spacing: 2) {
                            TabGlyph(tab: item)
                                .stroke(style: StrokeStyle(lineWidth: item == tab ? 2.2 : 1.8, lineCap: .round, lineJoin: .round))
                                .frame(width: 24, height: 24)
                            Text(item.title).font(.system(size: 11, weight: item == tab ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(item == tab ? Ink.text : Ink.sub)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item == tab ? .isSelected : [])
                    // Beschriftung wächst nicht mit; gedrückt halten zeigt sie bei großer Schrift groß.
                    .accessibilityShowsLargeContentViewer {
                        Label(item.title, systemImage: item.symbol)
                    }
                }
            }
        }
        .background(Ink.ground.ignoresSafeArea(edges: .bottom))
    }

    /// Ein Check-in wenige Tage nach dem letzten zeigt kaum Veränderung: kurz nachfragen, nicht verbieten.
    private func requestScan() {
        if CheckInMath.isTooSoon(last: checkIns.first?.date) {
            confirmEarly = true
        } else {
            showScan = true
        }
    }

    /// Erinnerungen nach Rückkehr in die App neu setzen, ohne nach der Erlaubnis zu fragen.
    private func refreshReminders() async {
        await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date, asks: false)
        await TrainingReminder.reschedule(plan: planStore.plan, asks: false)
    }
}

/// Die vier Zeichen der Leiste aus einer Hand: Haus, zwei Körperseiten, wachsende Striche, Person.
struct TabGlyph: Shape {
    let tab: RootView.Tab

    func path(in rect: CGRect) -> Path {
        // Gezeichnet auf einem Feld von 22 × 22.
        let unit = min(rect.width, rect.height) / 22
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * unit, y: rect.minY + y * unit) }
        var path = Path()
        switch tab {
        case .home:
            path.move(to: p(3.5, 10))
            path.addLine(to: p(11, 3.8))
            path.addLine(to: p(18.5, 10))
            path.addLine(to: p(18.5, 17.2))
            path.addQuadCurve(to: p(17.2, 18.5), control: p(18.5, 18.5))
            path.addLine(to: p(4.8, 18.5))
            path.addQuadCurve(to: p(3.5, 17.2), control: p(3.5, 18.5))
            path.closeSubpath()
        case .compare:
            path.move(to: p(8.6, 3))
            path.addCurve(to: p(5, 11), control1: p(8.8, 6), control2: p(5, 6.6))
            path.addCurve(to: p(7.4, 19), control1: p(5, 15.4), control2: p(7.6, 15.6))
            path.move(to: p(13.4, 3))
            path.addCurve(to: p(17, 11), control1: p(13.2, 6), control2: p(17, 6.6))
            path.addCurve(to: p(14.6, 19), control1: p(17, 15.4), control2: p(14.4, 15.6))
        case .progress:
            path.move(to: p(3, 17.5))
            path.addLine(to: p(19, 17.5))
            for (x, top) in [(5.0, 14.5), (9.0, 11.5), (13.0, 9.0), (17.0, 5.0)] as [(CGFloat, CGFloat)] {
                path.move(to: p(x, 17.5))
                path.addLine(to: p(x, top))
            }
        case .profile:
            path.addEllipse(in: CGRect(origin: p(7.4, 3.6), size: CGSize(width: 7.2 * unit, height: 7.2 * unit)))
            path.move(to: p(3.8, 18.8))
            path.addCurve(to: p(11, 12.8), control1: p(4.4, 14.8), control2: p(7.2, 12.8))
            path.addCurve(to: p(18.2, 18.8), control1: p(14.8, 12.8), control2: p(17.6, 14.8))
        }
        return path
    }
}
