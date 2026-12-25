import SwiftUI
import SwiftData
import UIKit
import UniformTypeIdentifiers
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(AppLang.key) private var language = ""
    @Query private var cases: [LetterCase]

    @State private var tab = "home"
    @State private var showScan = false
    @State private var session = ResultSession()
    /// Seiten aus einem PDF statt der Kamera.
    @State private var pdfPages: [UIImage] = []
    @State private var importAfterScan = false
    @State private var showImporter = false
    @State private var pdfFailed = false
    @State private var pdfLeftOut = 0

    private var tabs: [BarTab] {
        [
            BarTab(id: "home", title: T("tab.home"), symbol: "tray"),
            BarTab(id: "letters", title: T("tab.letters"), symbol: "folder"),
            BarTab(id: "help", title: T("tab.help"), symbol: "questionmark.circle"),
            BarTab(id: "profile", title: T("tab.profile"), symbol: "person")
        ]
    }

    var body: some View {
        BarShell(tabs: tabs, selection: $tab, scanLabel: T("scan.button"), showsScan: !(tab == "home" && cases.isEmpty), onScan: { showScan = true }) { id in
            page(id).id(language)
        }
        .tint(Palette.blue)
        .overlay(alignment: .top) {
            if !showScan, let badge = badges.justUnlocked {
                BadgeSlip(badge: badge) { badges.justUnlocked = nil }
            }
        }
        .animation(.easeOut(duration: 0.3), value: badges.justUnlocked?.id)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .task {
            // Erinnerungen an den Stand der Briefe angleichen (z. B. nachträglich erlaubt).
            for item in cases where item.modelContext != nil && !item.isClosed { await ReminderPlan.sync(item) }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: scanClosed) { scanFlow }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.pdf]) { result in
            guard case .success(let url) = result else { return }
            open(url)
        }
        .alert(T("pdf.failed.title"), isPresented: $pdfFailed) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("pdf.failed.body"))
        }
        .alert(T("pdf.long.title"), isPresented: Binding(get: { pdfLeftOut > 0 }, set: { if !$0 { pdfLeftOut = 0 } })) {
            Button(T("pdf.long.ok")) { showScan = true }
            Button(T("common.cancel"), role: .cancel) { pdfPages = [] }
        } message: {
            Text(T("pdf.long.body", PDFPages.limit, pdfLeftOut))
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    @ViewBuilder
    private func page(_ id: String) -> some View {
        switch id {
        case "letters": LettersView()
        case "help": HelpView()
        case "profile": ProfileScreen()
        default: HomeView(onScan: { showScan = true }, onImport: { showImporter = true }, onShowAll: { tab = "letters" })
        }
    }

    private var scanFlow: some View {
        ScanFlowView<LetterAnalysis, AnyView>(
            config: AppRecipe.scanConfig(onPDF: {
                importAfterScan = true
                showScan = false
            }),
            presetImages: pdfPages,
            countsAsScan: { $0.isUsable },
            onClose: { showScan = false }
        ) { scan in
            AnyView(
                LetterResultView(
                    images: scan.images, output: scan.output, isDemo: scan.isDemo, captureID: scan.captureID, session: session,
                    onRetake: scan.retake, question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask, onClose: scan.close
                )
                .id(scan.question ?? "")
            )
        }
    }

    private func scanClosed() {
        pdfPages = []
        guard importAfterScan else { return }
        importAfterScan = false
        showImporter = true
    }

    private func open(_ url: URL) {
        guard let result = PDFPages.load(url) else {
            pdfFailed = true
            return
        }
        pdfPages = result.images
        if result.leftOut > 0 { pdfLeftOut = result.leftOut } else { showScan = true }
    }
}

struct BarTab: Identifiable, Equatable {
    let id: String
    let title: String
    let symbol: String
}

/// Leiste unten: vier Wörter und die Kamera. Das Wort der offenen Seite ist angestrichen wie der Satz im Brief.
struct BarShell<Page: View>: View {
    let tabs: [BarTab]
    @Binding var selection: String
    let scanLabel: String
    let showsScan: Bool
    let onScan: () -> Void
    @ViewBuilder let page: (String) -> Page
    @State private var visited: Set<String> = []
    @State private var keyboardShown = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Besuchte Bereiche bleiben erhalten: Ein offener Brief ist nach einem Blick in die Hilfe noch da.
                ForEach(tabs) { tab in
                    if tab.id == selection || visited.contains(tab.id) {
                        page(tab.id)
                            .opacity(tab.id == selection ? 1 : 0)
                            .allowsHitTesting(tab.id == selection)
                            .accessibilityHidden(tab.id != selection)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !keyboardShown { bar }
        }
        .background(Palette.surface.ignoresSafeArea())
        .onChange(of: selection, initial: true) { _, new in visited.insert(new) }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardShown = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardShown = false }
    }

    private var bar: some View {
        VStack(spacing: 0) {
            Perforation()
            HStack(spacing: 0) {
                ForEach(tabs.prefix(2)) { item($0) }
                if showsScan {
                    Button {
                        Haptics.tap()
                        onScan()
                    } label: {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Palette.onInk)
                            .frame(width: 56, height: 56)
                            .background(Palette.button, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(scanLabel)
                    .padding(.horizontal, 8)
                }
                ForEach(tabs.dropFirst(2)) { item($0) }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
        .background(Palette.surface.ignoresSafeArea(edges: .bottom))
    }

    private func item(_ tab: BarTab) -> some View {
        let isOn = tab.id == selection
        return Button { selection = tab.id } label: {
            Text(tab.title)
                .font(.post(fixed: 15, strong: isOn))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? Palette.ink : Palette.soft)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(isOn ? Palette.markText : Color.clear)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
        .accessibilityShowsLargeContentViewer {
            Label(tab.title, systemImage: tab.symbol)
        }
    }
}

/// Nur für Bildschirmfotos (`-shotBottom YES`): rollt die Seite ganz nach unten.
struct ShotScroller: View {
    var body: some View {
        Color.clear.task {
            guard UserDefaults.standard.bool(forKey: "shotBottom") else { return }
            try? await Task.sleep(for: .milliseconds(1500))
            for _ in 0..<4 {
                scrollAll()
                try? await Task.sleep(for: .milliseconds(300))
            }
        }
    }

    @MainActor
    private func scrollAll() {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        for window in windows { scroll(window) }
    }

    @MainActor
    private func scroll(_ view: UIView) {
        if let list = view as? UIScrollView, list.contentSize.height > list.bounds.height {
            let bottom = list.contentSize.height + list.adjustedContentInset.bottom - list.bounds.height
            list.setContentOffset(CGPoint(x: list.contentOffset.x, y: max(bottom, 0)), animated: false)
        }
        view.subviews.forEach(scroll)
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab letters`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-shotAsk YES`: Nachfragen auch im Beispiel zeigen (sonst nur bei echten Briefen).
    static var showsAsk: Bool { UserDefaults.standard.bool(forKey: "shotAsk") }
    /// `-shotFocus ask|facts`: im Ergebnis zu diesem Teil rollen.
    static var focus: String? { UserDefaults.standard.string(forKey: "shotFocus") }
    /// `-shotOpen YES`: den Steuerbescheid aus dem Beispiel öffnen.
    static var opensLetter: Bool { UserDefaults.standard.bool(forKey: "shotOpen") }

    /// Dasselbe Beispiel wie im Ergebnis (gleiches Briefdatum), damit Start, Liste und Ergebnis dieselbe Frist zeigen.
    static func demoAnalysis() -> LetterAnalysis? {
        guard let data = BriefklarApp.demoData() else { return nil }
        return try? JSONDecoder().decode(LetterAnalysis.self, from: data)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<LetterCase>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        /// Tag in so vielen Tagen, wie er im Brief gedruckt wäre.
        func printed(_ days: Int) -> String {
            let day = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
            return day.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE")))
        }
        // (Absender, Art, Betreff, Frist in Tagen, Art der Frist, Satz im Brief, erledigt)
        let samples: [(String, String, String, Int?, String, String, Bool)] = [
            (demo.sender.name, demo.sender.kind, demo.subject, nil, "pay", "", false),
            ("Jobcenter Musterstadt", "job_center", T("demo.s2"), 4, "appear",
             "Bitte kommen Sie am \(printed(4)) um 10:30 Uhr in unser Haus, Zimmer 214.", false),
            ("Hausverwaltung Muster", "landlord", T("demo.s3"), 33, "pay", "Bitte überweisen Sie den Betrag bis zum \(printed(33)).", false),
            ("Krankenkasse Muster", "health_insurance", T("demo.s4"), nil, "none", "", false),
            ("Stadtwerke Musterstadt", "utility", T("demo.s5"), -12, "pay", "Zahlen Sie den Abschlag bis zum \(printed(-12)).", true)
        ]
        let photo = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.sender.name = sample.0
            analysis.sender.kind = sample.1
            analysis.subject = sample.2
            if index > 0 {
                analysis.otherDeadlinesRaw = nil
                analysis.deadline.kind = sample.4
                analysis.deadline.quote = sample.5
                analysis.deadline.basis = sample.3 == nil ? "none" : "fixed_date"
                analysis.deadline.isEstimated = false
                analysis.deadline.action = ""
                analysis.deadline.description = ""
                analysis.inOneSentenceRaw = nil
                if let days = sample.3, let day = Calendar.current.date(byAdding: .day, value: days, to: .now) {
                    analysis.deadline.date = Letters.dayString(day)
                }
            }
            // Der Steuerbescheid ist derselbe Brief wie im Ergebnis: Frist gerechnet und offen, bis der Ankunftstag bestätigt ist.
            let item = LetterCase(analysis: analysis, pages: index == 0 ? [photo].compactMap { $0 } : [])
            item.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3 - 1, to: .now) ?? .now
            if index == 0 { item.completedSteps = 1 }
            if sample.6 { item.closedAt = Calendar.current.date(byAdding: .day, value: -14, to: .now) }
            context.insert(item)
        }
        try? context.save()
        Achievements.evaluate(cases: (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [], badges: badges)
        badges.justUnlocked = nil
    }
}
