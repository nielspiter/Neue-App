import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var tab: String
    @State private var showScan = false
    /// Arbeitskopie und gespeicherte Arbeit über eine Rückfrage hinweg (Rotstift-P2).
    @State private var draft = ResultDraft()
    /// Vor dem Auslösen gewählt: mehrere Seiten oder Lösungsblatt. Gilt für diese Arbeit und, bei „Nächste Arbeit“, für die folgende.
    @State private var morePages = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "doc.text") {
                    page { HomeView(onScan: { showScan = true }) }
                },
                ShellTab(id: "folder", title: T("tab.folder"), systemImage: "folder") {
                    page { FolderView(onScan: { showScan = true }) }
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "chart.line.uptrend.xyaxis") {
                    page { ProgressScreen(onScan: { showScan = true }) }
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    page { ProfileScreen() }
                }
            ],
            selection: $tab,
            scanLabel: T("home.scan"),
            onScan: { showScan = true }
        )
        // Ab den Bedienungshilfe-Größen zeigt die Leiste nur noch Zeichen. Ihre Wörter bleiben hier stehen, in der größten
        // normalen Schrift; die Seiten selbst bekommen in `page` wieder die eingestellte Größe.
        .environment(\.dynamicTypeSize, min(typeSize, .xxxLarge))
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        // `morePages` ausdrücklich mitgeben, damit die offene Kamera dem Umschalten folgt.
        .fullScreenCover(isPresented: $showScan) { [morePages] in
            ScanFlowView<CorrectionAnalysis, AnyView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), morePages: morePages, onMorePages: { self.morePages.toggle() }),
                countsAsScan: { $0.isUsable },
                onClose: { draft.reset(); showScan = false; self.morePages = false }
            ) { scan in
                AnyView(CorrectionResultView(
                    images: ScreenshotSupport.shotImages ?? scan.images,
                    // Antwort auf eine Rückfrage: nur die Antwort kommt dazu, Entscheidungen und Punkte bleiben.
                    analysis: draft.shownAnalysis(for: scan.output, question: scan.question, captureID: scan.captureID,
                                                   images: scan.isDemo ? [] : scan.images),
                    captureID: scan.captureID,
                    draft: draft,
                    isDemo: scan.isDemo && !ScreenshotSupport.showsAsk,
                    onRetake: scan.retake,
                    question: ScreenshotSupport.shotQuestion ?? scan.question,
                    asksLeft: scan.reanalysesLeft,
                    onAsk: scan.ask,
                    onDone: { saved in
                        if saved { tab = "home" }
                        draft.reset()
                        scan.close()
                    },
                    onNext: {
                        // Mehrere Arbeiten am Stück: schließen und gleich wieder die Kamera öffnen.
                        tab = "home"
                        draft.reset()
                        scan.close()
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(600))
                            // Ein Klassensatz hat meist gleich viele Seiten: Wahl der vorigen Arbeit behalten.
                            self.morePages = morePages
                            showScan = true
                        }
                    },
                    // Beispiel-Modus mit eigenem Foto: Die Positionen gehören zum Beispielblatt, also keine Zeichen aufs Foto.
                    showsMarks: !scan.isDemo || ScreenshotSupport.shotImages != nil
                )
                // Neue Antwort (Rückfrage): Ansicht neu aufbauen, mit der Arbeitskopie aus `draft` und der neuen Antwort.
                .id(scan.question ?? ""))
            }
        }
        // An anderer Stelle weitergemacht: „Rückgängig“ hat ausgedient.
        .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
        .onChange(of: showScan) { _, open in if open { UndoCenter.shared.clear() } }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private func page<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ShellBarAware(content: content)
            .overlay(alignment: .bottom) { AboveBar() }
            .environment(\.dynamicTypeSize, typeSize)
    }
}

/// Rollender Inhalt läuft bis an die Menüleiste und blendet davor weich aus: kein leerer weißer Streifen, keine harte Kante.
/// Über dem sicheren Bereich nicht höher als der Rand unter dem festen Hauptknopf (12), damit er nie verdeckt wird.
private struct AboveBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Der Kern hält unten mindestens 72 Punkte frei, seine Leiste ist bei einer Zeile Schrift aber niedriger. Um diesen Rest
    /// reicht der Inhalt noch unter den sicheren Bereich.
    private var below: CGFloat { typeSize >= .xxLarge ? 14 : 22 }

    var body: some View {
        LinearGradient(colors: [Color.ground.opacity(0), Color.ground], startPoint: .top, endPoint: .bottom)
            .frame(height: 12 + below)
            .offset(y: below)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab folder`).
@MainActor
enum ScreenshotSupport {
    static var showsRedaction: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        false
        #endif
    }
    /// `-shotAudience child`: Ergebnis gleich in der Kinder-Ansicht zeigen.
    static var audience: Audience? { UserDefaults.standard.string(forKey: "shotAudience").flatMap(Audience.init(rawValue:)) }
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Fünf gesäte Arbeiten haben die Gratis-Korrekturen verbraucht: Dann soll das Bild auch das sagen.
    static func freeLeft(_ real: Int) -> Int {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "seedDemo") ? 0 : real
        #else
        real
        #endif
    }

    /// Beispiel-Ergebnisse passend zu den künstlichen Heftseiten: Rechnen (mit einer Aufgabe zum Prüfen) und ein
    /// englischer Text mit Fehlern. `-shotDemo text` wählt den Text.
    static var demoName: String { UserDefaults.standard.string(forKey: "shotDemo") == "text" ? "DemoText" : "DemoRechnen" }

    /// Beispieldaten in der Sprache der App: Die Vorlagen sind deutsch, `DemoSprachen.json` ersetzt ihre Sätze.
    static func data(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        let code = AppSprache.code
        guard code != "de",
              let tableURL = Bundle.main.url(forResource: "DemoSprachen", withExtension: "json"),
              let tableData = try? Data(contentsOf: tableURL),
              let tables = try? JSONDecoder().decode([String: [String: String]].self, from: tableData),
              let table = tables[code],
              let object = try? JSONSerialization.jsonObject(with: data) else { return data }
        return (try? JSONSerialization.data(withJSONObject: translated(object, table))) ?? data
    }

    private static func translated(_ value: Any, _ table: [String: String]) -> Any {
        if let text = value as? String { return table[text] ?? text }
        if let list = value as? [Any] { return list.map { translated($0, table) } }
        if let object = value as? [String: Any] { return object.mapValues { translated($0, table) } }
        return value
    }

    static func load(_ name: String) -> CorrectionAnalysis? {
        data(name).flatMap { try? JSONDecoder().decode(CorrectionAnalysis.self, from: $0) }
    }

    static func demo() -> CorrectionAnalysis? { load("DemoRechnen") }

    /// `-shotDecide correct|wrong|unreadable`: offene Stellen im Beispiel so entscheiden, als hätte ein Erwachsener
    /// aufs Blatt geschaut. Belegbilder für den Abnahmetest (144 überall richtig, 124 überall falsch, unlesbar gesperrt).
    static func decided(_ data: Data?) -> Data? {
        guard let data, let mode = UserDefaults.standard.string(forKey: "shotDecide"),
              var analysis = try? JSONDecoder().decode(CorrectionAnalysis.self, from: data) else { return data }
        for index in analysis.tasksToCheck {
            switch mode {
            case "correct": analysis.tasks[index].decide(correct: true)
            case "wrong": analysis.tasks[index].decide(correct: false)
            case "exclude": analysis.tasks[index].exclude()
            default: analysis.tasks[index].markUnreadable()
            }
        }
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    /// Beispiel-Ergebnis nur für Bildschirmfotos (`-shotScan YES`). Ohne Adresse des KI-Dienstes gibt es sonst eine ehrliche
    /// Meldung (`AnalysisError.notConfigured`): nie ein Beispiel als Ergebnis des eigenen Fotos, nichts gezählt, nichts gespeichert.
    static var demoResult: Data? { isShotScan ? decided(data(demoName)) : nil }

    static var isShotScan: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    /// Bei `-shotScan` das passende Heftfoto statt der Farbfläche des Kerns zeigen.
    static var shotImage: UIImage? {
        guard isShotScan else { return nil }
        guard demoName != "DemoText" else { return bundleImage("demo-englisch") }
        // Noch nicht entschieden: das Blatt mit der unklaren Ziffer. Entschieden: das Blatt, auf dem die 2 klar zu lesen ist.
        return bundleImage(UserDefaults.standard.string(forKey: "shotDecide") == nil ? "demo-lesung" : "demo-rechnen")
    }

    /// Wie `shotImage`, mit `-shotPages 2` zwei Seiten (Beleg für „alle Seiten im Vergleich“, Rotstift-P1).
    static var shotImages: [UIImage]? {
        guard let first = shotImage else { return nil }
        guard UserDefaults.standard.integer(forKey: "shotPages") >= 2,
              let second = bundleImage(demoName == "DemoText" ? "demo-aufsatz" : "demo-englisch") else { return [first] }
        return [first, second]
    }

    private static func bundleImage(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    }

    /// `-shotCloseAsk YES`: im Ergebnis gleich die Rückfrage beim Schließen zeigen (Rotstift-P7).
    static var asksOnClose: Bool { isShotScan && UserDefaults.standard.bool(forKey: "shotCloseAsk") }

    /// `-shotDetail YES`: in der Mappe gleich die neueste Arbeit öffnen (Knopf „Blatt ansehen“, Rotstift-P4).
    static var opensDetail: Bool { UserDefaults.standard.bool(forKey: "shotDetail") }

    /// `-shotReading YES`: auf „Heute“ gleich die unsichere Stelle öffnen.
    static var opensReading: Bool { UserDefaults.standard.bool(forKey: "shotReading") }

    /// `-shotWork done`: statt der neuesten die ganz nachbereitete Arbeit öffnen (Bild des Abschlusses).
    static func detail(from corrections: [Correction]) -> Correction? {
        UserDefaults.standard.string(forKey: "shotWork") == "done"
            ? corrections.first { FollowUp.isComplete($0) } : corrections.first
    }

    /// `-shotAsk YES`: Ergebnis mit beantworteter Rückfrage zeigen.
    static var showsAsk: Bool { isShotScan && UserDefaults.standard.bool(forKey: "shotAsk") }
    static var shotQuestion: String? { showsAsk ? T("shot.ask.question") : nil }

    /// `-shotEnd YES`: Seite am unteren Ende zeigen (zweites Bild bei großer Schrift).
    static var showsEnd: Bool { UserDefaults.standard.bool(forKey: "shotEnd") }

    /// `-shotFocus tasks|text|ask|answer`: im Ergebnis zu diesem Teil rollen.
    static var focus: String? { UserDefaults.standard.string(forKey: "shotFocus") }

    /// `-shotOpen collection|sheet|bogen`: Fehler-Sammlung, Übungsblatt oder Korrekturbogen gleich öffnen.
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    /// Eine Beispielarbeit: Auswertung und Blatt gehören zusammen (jede Zahl steht genau so auf dem Foto).
    struct Sample {
        let analysis: String
        let photo: String
        let daysAgo: Int
        /// Erledigte Schritte der Nachbereitung (0 bis 4).
        let steps: Int
    }

    /// Eine Geschichte über 17 Tage, in allen Sprachen gleich (Erklärungen übersetzt `DemoSprachen.json`):
    /// ohne den freien Text 15 von 22 richtig, sieben Fehler.
    static let samples: [Sample] = [
        Sample(analysis: "DemoRechnen", photo: "demo-lesung", daysAgo: 0, steps: 0),
        Sample(analysis: "DemoDiktat", photo: "demo-diktat", daysAgo: 3, steps: 2),
        Sample(analysis: "DemoReihe", photo: "demo-reihe", daysAgo: 6, steps: 2),
        Sample(analysis: "DemoAddition", photo: "demo-addition", daysAgo: 13, steps: 4),
        Sample(analysis: "DemoText", photo: "demo-englisch", daysAgo: 17, steps: 4)
    ]

    /// Schon einmal gesät in diesem Programmlauf (die Saat darf eine laufende Sitzung nie zurücksetzen).
    private static var didSeed = false

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        // Rotstift-D30: Die Bildschirmfotos laufen nacheinander auf derselben Installation. Früher blieben Änderungen
        // eines Bildes (z. B. „ohne Wertung“ aus 4j) für die folgenden stehen, so glich 5-mappe dem Bild 5d und 3-heute
        // zeigte andere Zeilen als 9-heute-dunkel. Jetzt beginnt jedes Bild mit `-seedDemo` mit frischer, gleicher Saat.
        #if DEBUG
        // `-shotEmpty YES`: ganz ohne Arbeiten (sonst zeigte „Heute leer“ die Saat des vorigen Bildes).
        if UserDefaults.standard.bool(forKey: "shotEmpty"), !didSeed {
            didSeed = true
            try? context.deleteEach(Correction.self)
            try? context.save()
            return
        }
        #endif
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !didSeed else { return }
        didSeed = true
        try? context.deleteEach(Correction.self)
        try? context.save()
        for sample in samples {
            guard var analysis = load(sample.analysis) else { continue }
            // `-shotDecided YES`: Die offene Stelle der heutigen Arbeit ist entschieden (124 gelesen, also falsch).
            let decided = sample.daysAgo == 0 && UserDefaults.standard.bool(forKey: "shotDecided")
            if decided { for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: false) } }
            // Beleg für „nicht gewertet“ in der Mappe: die heutige Arbeit ohne die unlesbare Aufgabe werten.
            if sample.daysAgo == 0, UserDefaults.standard.string(forKey: "shotDecide") == "exclude" {
                for index in analysis.tasksToCheck { analysis.tasks[index].exclude() }
            }
            // Entschieden gehört dazu das Blatt, auf dem die 2 klar zu lesen ist.
            let name = decided ? "demo-rechnen" : sample.photo
            let photo = Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
            let correction = Correction(analysis: analysis, photo: photo, learner: .hare, pages: photo.map { [$0] } ?? [])
            correction.createdAt = Calendar.current.date(byAdding: .day, value: -sample.daysAgo, to: .now) ?? .now
            if sample.steps >= 1 || decided { correction.discussedAt = correction.createdAt }
            if sample.steps >= 2 { correction.understoodAt = correction.createdAt }
            if sample.steps >= 3 { correction.practiceDone = Set(0..<analysis.practice.count) }
            if sample.steps >= 4 { correction.repeatedAt = correction.createdAt }
            context.insert(correction)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        badges.justUnlocked = nil
    }
}
