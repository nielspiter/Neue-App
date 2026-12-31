import SwiftUI
import SwiftData
import PhotoCore

/// Menü unten: Lesen, Mappe, Wörterbuch, Ich. Eigene Leiste, damit Foto-Knopf und Leiste zusammen eine ruhige Fläche bilden.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @SceneStorage("zeilenweise.tab") private var tab = RootTab.home.rawValue
    /// Schon einmal geöffnete Bereiche bleiben stehen, wie sie waren.
    @State private var visited: Set<RootTab> = []
    @State private var showScan = false
    @State private var showLimit = false
    /// Gelesene Seite, die beim letzten Mal nicht mehr in die Mappe kam.
    @State private var draft: PageDraft?
    @State private var offersDraft = false
    @State private var openedDraft: PageDraft?
    /// Neue Gestaltung (nur in Testversionen): eine Seite statt des Hinweisfensters.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onLanguageChange: () -> Void

    private var selected: RootTab { RootTab(rawValue: tab) ?? .home }

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(RootTab.allCases) { item in
                    if item == selected || visited.contains(item) {
                        content(item)
                            .opacity(item == selected ? 1 : 0)
                            .allowsHitTesting(item == selected)
                            .accessibilityHidden(item != selected)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            RootBar(selected: selected) { visited.insert(selected); visited.insert($0); tab = $0.rawValue }
        }
        .background(Ink.desk.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            // Reste eines abgebrochenen Teilens vom letzten Mal.
            ExportFolder.clear()
            offerDraft()
            if let sample = ScreenshotSupport.sampleDraft { offer(sample) }
        }
        .limitAlert($showLimit)
        .background {
            Color.clear.alert(T("draft.title"), isPresented: $offersDraft, presenting: draft) { found in
                Button(T("draft.open")) { openedDraft = found }
                Button(T("result.close.discard"), role: .destructive) { DraftStore.clear() }
            } message: { found in
                Text([found.reading.title, T("draft.text"), found.missing > 0 ? T("draft.missing") : ""].filter { !$0.isEmpty }.joined(separator: "\n"))
            }
        }
        .fullScreenCover(item: $openedDraft) { found in
            if isBold {
                DraftOfferScreen(draft: found, onSaved: { tab = RootTab.home.rawValue }, onClose: { openedDraft = nil })
            } else {
                DraftScreen(draft: found, onSaved: { tab = RootTab.home.rawValue }, onClose: { openedDraft = nil })
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanScreen(
                countsAsScan: { output in
                    // Probe-Auswertungen zeigen das Beispiel und kosten nichts.
                    guard AppRecipe.counts(output, isDemo: core.analysis.isDemo) else { return false }
                    // Im Abo zählt die App selbst (der Kern zählt nur Gratis- und Paket-Seiten).
                    if core.purchases.hasAccess { PageAllowance.record(output.fingerprint, month: .own, pack: .own) }
                    return true
                },
                onClose: { showScan = false }
            ) { scan in
                AnyView(ResultScreen(scan: scan, onSaved: { tab = RootTab.home.rawValue }, onOffers: { showScan = false; core.offerPaywallSoon() }))
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            scan()
        }
    }

    /// Nach einem Neustart: die Lesung anbieten, die noch nicht in der Mappe liegt.
    @discardableResult
    private func offerDraft() -> Bool {
        guard !ScreenshotSupport.isShot, !showScan, openedDraft == nil, let found = DraftStore.load() else { return false }
        offer(found)
        return true
    }

    private func offer(_ found: PageDraft) {
        if isBold {
            openedDraft = found
        } else {
            draft = found
            offersDraft = true
        }
    }

    @ViewBuilder private func content(_ item: RootTab) -> some View {
        switch item {
        case .home: HomeView(onScan: scan)
        case .folder: FolderView(onScan: scan)
        case .dictionary: DictionaryView()
        case .me: MeView(onLanguageChange: onLanguageChange)
        }
    }

    /// Im Abo sind 300 Seiten im Monat enthalten, danach gelten gekaufte Paket-Seiten. Sind auch die verbraucht, öffnet sich statt
    /// der Kamera ein Hinweis mit dem nächsten Termin; ohne Abo und ohne freie Seite die Bezahlseite.
    private func scan() {
        switch ScanStep.next(hasDraft: offerDraft(), isBlocked: PageAllowance.isBlocked(core), canScan: core.gate.canScan) {
        case .offerDraft: break
        case .showLimit: showLimit = true
        case .paywall: core.isPaywallPresented = true
        case .camera: showScan = true
        }
    }
}

enum RootTab: String, CaseIterable, Identifiable {
    case home, folder, dictionary, me
    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return T("tab.home")
        case .folder: return T("tab.folder")
        case .dictionary: return T("tab.dictionary")
        case .me: return T("tab.me")
        }
    }
}

/// Menüleiste: Zeichen und Name, gewählt in Schwarz und kräftig. Bei sehr großer Schrift nur Zeichen, etwas größer.
private struct RootBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let selected: RootTab
    let onSelect: (RootTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(RootTab.allCases) { item in
                let isOn = item == selected
                Button { onSelect(item) } label: {
                    VStack(spacing: 5) {
                        symbol(item, isOn)
                        Text(item.title).font(.system(size: 12, weight: isOn ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(isOn ? Ink.text : Ink.muted)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                // Lange drücken zeigt den Namen groß, wie bei der Leiste von iOS.
                .accessibilityShowsLargeContentViewer { Text(item.title) }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
    }

    @ViewBuilder private func symbol(_ item: RootTab, _ isOn: Bool) -> some View {
        let weight: Font.Weight = isOn ? .semibold : .regular
        Group {
            switch item {
            case .home: LinesSymbol(isStrong: isOn)
            case .folder: Image(systemName: "folder").font(.system(size: 20, weight: weight))
            case .dictionary: Image(systemName: "book.closed").font(.system(size: 20, weight: weight))
            case .me: Image(systemName: "person").font(.system(size: 20, weight: weight))
            }
        }
        .frame(height: 24)
    }
}

/// Zeichen für „Lesen“: Streifen und Zeile im Wechsel, wie auf der Leseseite.
private struct LinesSymbol: View {
    let isStrong: Bool

    var body: some View {
        let line: CGFloat = isStrong ? 2 : 1.6
        VStack(spacing: 2.6) {
            RoundedRectangle(cornerRadius: 1).strokeBorder(lineWidth: line).frame(width: 21, height: 6)
            Capsule().frame(width: 15, height: line)
            RoundedRectangle(cornerRadius: 1).strokeBorder(lineWidth: line).frame(width: 21, height: 6)
        }
    }
}

extension MonthlyPages {
    static var own: MonthlyPages { MonthlyPages(store: .keychain) }
}

extension PackPages {
    static var own: PackPages { PackPages(store: .keychain) }
}

extension PageAllowance {
    /// Abo aktiv, Monatsmenge verbraucht und keine Paket-Seite mehr übrig.
    @MainActor
    static func isBlocked(_ core: CoreServices) -> Bool {
        isBlocked(hasPlan: core.purchases.hasAccess, month: .own, packLeft: PackPages.own.left(of: core.gate.paidScansLeft))
    }
}

private extension View {
    /// Hinweis, wenn die Monatsmenge verbraucht ist, mit dem nächsten Termin.
    func limitAlert(_ isPresented: Binding<Bool>) -> some View {
        alert(T("limit.title", MonthlyPages.limit), isPresented: isPresented) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("limit.text", MonthlyPages.own.renewal.dayAndMonth))
        }
    }
}

/// Frisches Ergebnis im Foto-Ablauf: Lesung zeilenweise, „In die Mappe“ legt die Seite ab.
struct ResultScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    let scan: ScanResult<HandwritingReading>
    let onSaved: () -> Void
    /// Schließen und die Bezahlseite zeigen.
    let onOffers: () -> Void
    @State private var target = TargetLanguage.current
    @State private var isSaved = false
    @State private var asksToClose = false
    @State private var asksToRetake = false
    @State private var showsLimit = false
    @State private var isDrafted = false
    /// Das iPhone konnte die offene Seite nicht zwischensichern.
    @State private var isUnsafe = false

    var body: some View {
        ReadingView(reading: shown.reading, images: images, sampleID: sampleID, target: shown.language,
                    onClose: { if isSaved { scan.close() } else { asksToClose = true } },
                    onSave: save, onRetake: retake, onSavedChange: { isSaved = $0 },
                    onEdits: { if !DraftStore.update($0) { isUnsafe = true } })
            .draftAlert($isUnsafe)
            // Sofort sichern: Beendet iOS die App im Hintergrund, bleibt die gelesene Seite erhalten.
            .task {
                guard !scan.isDemo, !ScreenshotSupport.isShot, !isDrafted, !isSaved else { return }
                isDrafted = true
                let isSafe = await DraftStore.begin(reading: shown.reading, language: shown.language, images: images)
                if !isSafe, !isSaved { isUnsafe = true }
            }
            .confirmationDialog(T("result.close.title"), isPresented: $asksToClose, titleVisibility: .visible) {
                Button(T("result.close.discard"), role: .destructive) { DraftStore.clear(); scan.close() }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("result.close.text"))
            }
            // Ein zweiter Dialog an derselben Ansicht würde den ersten verdecken.
            .background {
                Color.clear.confirmationDialog(T("result.close.title"), isPresented: $asksToRetake, titleVisibility: .visible) {
                    // Ohne freie Seite führt der Weg über die Angebote.
                    Button(T("result.close.retake"), role: .destructive) { DraftStore.clear(); if core.gate.canScan { scan.retake() } else { onOffers() } }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: {
                    Text(T("result.close.text"))
                }
            }
            .limitAlert($showsLimit)
    }

    /// Eine Probe-Auswertung zeigt das Beispiel mit seinem eigenen Bild, in der gewählten Zielsprache.
    private var sampleID: String { scan.isDemo ? Samples.ids[0] : "" }
    private var images: [UIImage] { scan.isDemo ? [Samples.image(sampleID)].compactMap { $0 } : scan.images }
    private var shown: (reading: HandwritingReading, language: String) {
        scan.isDemo ? LineTranslator.sampleReading(Samples.localized(scan.output), in: target) : (reading: scan.output, language: target)
    }

    private func retake() {
        switch RetakeStep.next(isSaved: isSaved, isBlocked: PageAllowance.isBlocked(core)) {
        // Gesichert, aber keine Seite mehr frei: zu den Angeboten.
        case .retake where !core.gate.canScan: onOffers()
        case .ask: asksToRetake = true
        case .retake: scan.retake()
        // Das Ergebnis bleibt offen: Es darf nicht verloren gehen, nur weil keine neue Seite mehr frei ist.
        case .showLimit: showsLimit = true
        }
    }

    private func save(_ edits: PageEdits) -> SavedDocument? {
        let document = SavedDocument(reading: shown.reading, pages: images.compactMap(DraftStore.jpeg), targetLanguage: shown.language, edits: edits)
        document.sampleID = sampleID
        guard document.file(in: context) else { return nil }
        document.celebrate(edits, context: context, badges: badges, core: core)
        onSaved()
        return document
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab folder`, `-shotOpen YES -shotWord YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-shotWord YES`: in der Lesung gleich das Wort-Detail des ersten unsicheren Worts öffnen.
    static var opensWord: Bool { UserDefaults.standard.bool(forKey: "shotWord") }
    /// `-shotFacts YES`: in der Lesung gleich „Namen und Daten“ öffnen.
    static var opensFacts: Bool { UserDefaults.standard.bool(forKey: "shotFacts") }
    /// `-shotEdit YES`: „Zeile ändern“ der ersten unsicheren Zeile öffnen.
    static var opensEditor: Bool { UserDefaults.standard.bool(forKey: "shotEdit") }
    /// `-shotPhoto YES`: das Originalfoto öffnen.
    static var opensPhoto: Bool { UserDefaults.standard.bool(forKey: "shotPhoto") }
    /// `-shotOpen YES`: vom Start aus die zuletzt gelesene Seite öffnen („Weiterlesen“), mit `-shotSample aarau` dieses Beispiel.
    static var opensPage: Bool { UserDefaults.standard.bool(forKey: "shotOpen") }
    static var sampleToOpen: String { UserDefaults.standard.string(forKey: "shotSample") ?? "wilhelm" }
    /// `-shotTranslation fr`: Übersetzung in dieser Sprache zeigen; `modern`: die heutige Schreibweise.
    static var translation: String? { UserDefaults.standard.string(forKey: "shotTranslation") }
    /// `-shotLine 8`: „Fanny an Wilhelm“ ist bis zu dieser Zeile gelesen, sonst bis Zeile 10.
    static var lastLine: Int { max(0, UserDefaults.standard.integer(forKey: "shotLine")) }
    /// `-shotLinePhoto YES`: die Zeilen als Foto statt als freigestellte Tinte zeigen.
    static var showsLinePhoto: Bool { UserDefaults.standard.bool(forKey: "shotLinePhoto") }
    /// `-shotSettings YES`: „Rechtliches“ öffnen, ganz unten.
    static var opensSettings: Bool { UserDefaults.standard.bool(forKey: "shotSettings") }
    /// `-shotCredits YES`: „Bildnachweise“ öffnen.
    static var opensCredits: Bool { UserDefaults.standard.bool(forKey: "shotCredits") }
    /// `-shotPaper YES`: auf „Lesen“ in der neuen Gestaltung die Zeilen aus dem Foto dazu zeigen.
    static var showsPaper: Bool { UserDefaults.standard.bool(forKey: "shotPaper") }
    /// `-shotEnd YES`: Bezahlseite gleich ganz nach unten rollen.
    static var scrollsToEnd: Bool { UserDefaults.standard.bool(forKey: "shotEnd") }

    /// `-shotDraft YES`: „Fanny an Wilhelm“ als Seite, die noch nicht in der Mappe liegt.
    static var sampleDraft: PageDraft? {
        guard isShot, UserDefaults.standard.bool(forKey: "shotDraft"), let reading = Samples.reading("wilhelm") else { return nil }
        let pages: [Data] = [Samples.image("wilhelm")].compactMap { $0 }.compactMap { DraftStore.jpeg($0) }
        return PageDraft(id: "shot", reading: reading, language: Samples.language, edits: PageEdits(), pages: pages)
    }

    /// Die größte sichtbare Liste ganz nach unten rollen.
    static func scrollDown() async {
        try? await Task.sleep(for: .milliseconds(1200))
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        func lists(_ view: UIView) -> [UIScrollView] {
            view.subviews.flatMap { lists($0) } + [view as? UIScrollView].compactMap { $0 }
        }
        guard let list = windows.flatMap({ lists($0) }).filter({ $0 is UICollectionView && $0.window != nil && !$0.isHidden })
            .max(by: { $0.contentSize.height < $1.contentSize.height }) else { return }
        // Zweimal: Beim ersten Mal kennt die Liste die Höhe der unteren Zeilen noch nicht.
        for _ in 0..<2 {
            list.setContentOffset(CGPoint(x: 0, y: max(0, list.contentSize.height - list.bounds.height + list.adjustedContentInset.bottom)), animated: false)
            try? await Task.sleep(for: .milliseconds(300))
        }
    }

    /// Beim Fotografieren keine Bewegung abwarten.
    nonisolated static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    /// `-seedDemo YES`: die vier Beispiele als gespeicherte Seiten, „Fanny an Wilhelm“ zuletzt gelesen bis Zeile 10. Sie ersetzen vorhandene
    /// Beispiele, eigene Seiten bleiben. Fotos ohne `-seedDemo` zeigen die App ohne Seiten: Dann werden alte Beispiele entfernt.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard isShot else { return }
        for old in (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? [] where !old.sampleID.isEmpty { context.delete(old) }
        if UserDefaults.standard.bool(forKey: "seedDemo") { seed(context: context) }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? []
        Achievements.evaluate(documents: all, badges: badges)
        badges.justUnlocked = nil
    }

    static func seed(context: ModelContext, now: Date = .now) {
        for (index, source) in Samples.sources().enumerated() {
            let photo = source.images().compactMap { ImagePrep.uploadJPEG($0, fine: true) }
            let document = SavedDocument(reading: source.page.reading, pages: photo, targetLanguage: source.page.baseLanguage)
            document.sampleID = source.sampleID
            // Wer einen Beispielbrief schrieb, ist keine Person der eigenen Familie.
            document.person = ""
            document.createdAt = now.addingTimeInterval(-86_400 * Double(index + 1))
            document.lastOpened = document.createdAt
            if index == 0 { document.lastLine = lastLine > 0 ? lastLine : 10 }
            context.insert(document)
        }
    }
}
