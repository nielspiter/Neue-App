import SwiftUI
import PhotosUI
import VisionKit
import PhotoCore

/// Gescannte Seiten auf dem Weg zum Laufzettel.
struct ScannedPages: Identifiable {
    let id = UUID()
    let images: [UIImage]
}

/// Hauptbereich (SOLL.md P1): flache Leiste Akte · Fristen · [Scannen] · Notfallmappe · Ich, Scannen beschriftet in der Mitte.
/// Eigene Leiste, weil `TabShell` des Kerns den Foto-Ablauf mit KI-Auswertung startet; hier öffnet Scannen die
/// Dokumentkamera von VisionKit (SOLL.md P3) und danach den Laufzettel.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DocStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var nav = AppNav()
    @State private var showCamera = false
    @State private var showPicker = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var scanned: ScannedPages?
    @State private var locked = UserDefaults.standard.bool(forKey: Prefs.lockKey)
    @State private var wasInBackground = false
    @AppStorage(Prefs.lockKey) private var lockEnabled = false
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @MainActor private static var didSeed = false
    private static let barHeight: CGFloat = 64

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .archive: ArchiveView()
                case .deadlines: DeadlinesView()
                case .emergency: EmergencyView()
                case .me: MeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.paper.ignoresSafeArea())
            // Platz für die Leiste, damit nichts verdeckt wird (Leiste 64 pt + Luft).
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: Self.barHeight + 8) }

            bar
        }
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .environment(nav)
        .overlay { if locked { LockView(onUnlock: unlock) } }
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCamera { images in
                showCamera = false
                if !images.isEmpty { receive(images) }
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 10, matching: .images)
        .onChange(of: pickerItems) { _, items in loadPicked(items) }
        .fullScreenCover(item: $scanned) { pages in
            FilingView(pages: pages.images) {
                ScanInbox.clear()
                scanned = nil
            }
                .environment(store)
                .environment(core)
                .environment(nav)
        }
        .sheet(item: $nav.openDoc) { doc in
            NavigationStack { DocumentView(docID: doc.id) }
                .environment(store)
                .environment(nav)
        }
        .reviewPrompt(core: core, isBusy: scanned != nil || showCamera)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, want in
            guard want else { return }
            core.wantsImmediateScan = false
            startScan()
        }
        .onChange(of: nav.scanRequest) { _, _ in startScan() }
        .onChange(of: store.docs) { _, docs in replan(docs) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                wasInBackground = true
                if lockEnabled { locked = true }
            }
            if phase == .active, wasInBackground {
                wasInBackground = false
                if locked { unlock() }
            }
        }
    }

    /// Flache weiße Leiste mit Haarlinie oben; Scannen als Amethyst-Kreis in der Mitte (Entwurf „Klammer“).
    private var bar: some View {
        HStack(alignment: .center, spacing: 0) {
            tabButton(.archive, T("tab.archive"), .shelf)
            tabButton(.deadlines, T("tab.deadlines"), .deadlines)
            Button(action: startScan) {
                GlyphView(glyph: .scan, size: 24, weight: 2)
                    .foregroundStyle(Palette.onTab)
                    .frame(width: 54, height: 54)
                    .background(Palette.tab, in: Circle())
                    .shadow(color: Palette.tab.opacity(0.25), radius: 8, x: 0, y: 4)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.scan"))
            .accessibilityIdentifier("scanButton")
            tabButton(.emergency, T("tab.emergency"), .emergency)
            tabButton(.me, T("tab.me"), .person)
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .frame(height: Self.barHeight)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ title: String, _ glyph: Glyph) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                GlyphView(glyph: glyph, size: 24)
                Text(title).font(Typo.text(11, .medium, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(on ? Palette.tab : Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Scannen (Tipp 1 von höchstens 4, SOLL.md P2). Ohne Dokumentkamera (Simulator) aus Fotos wählen.
    private func startScan() {
        guard store.canAdd(hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        if UserDefaults.standard.bool(forKey: "seedDemo") { return }
        if VNDocumentCameraViewController.isSupported {
            showCamera = true
        } else {
            pickerItems = []
            showPicker = true
        }
    }

    private func loadPicked(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        Task {
            var images: [UIImage] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    images.append(image)
                }
            }
            pickerItems = []
            if !images.isEmpty { receive(images) }
        }
    }

    /// Seiten zuerst sichern, dann den Laufzettel öffnen.
    private func receive(_ images: [UIImage]) {
        ScanInbox.save(images)
        scanned = ScannedPages(images: images)
    }

    private func unlock() {
        Task {
            if await AppLock.unlock() { locked = false }
        }
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: store)
        }
        if locked { unlock() }
        if !defaults.bool(forKey: "seedDemo"), scanned == nil {
            let pending = ScanInbox.load()
            if !pending.isEmpty { scanned = ScannedPages(images: pending) }
        }
        replan(store.docs)
    }

    private func replan(_ docs: [Doc]) {
        Task { await ReminderPlanner.refresh(docs: docs) }
    }
}

/// Sperrbildschirm (Face ID / Code). Zeigt nichts von der Akte.
struct LockView: View {
    let onUnlock: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            BrandMark(size: 44)
            Text(AppBrand.displayName).font(Typo.title).foregroundStyle(Palette.ink)
            Text(T("lock.title")).font(Typo.text(17)).foregroundStyle(Palette.sub).multilineTextAlignment(.center)
            Spacer()
            Button(T("lock.unlock"), action: onUnlock).buttonStyle(.slab).padding(.horizontal, 20)
            Spacer().frame(height: 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.ignoresSafeArea())
    }
}

/// VisionKit-Dokumentkamera: mehrseitig, Kanten erkennen, gerade ziehen, Filter (SOLL.md P3).
struct DocumentCamera: UIViewControllerRepresentable {
    let onFinish: ([UIImage]) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFinish: ([UIImage]) -> Void

        init(onFinish: @escaping ([UIImage]) -> Void) { self.onFinish = onFinish }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            let images = (0..<scan.pageCount).map { scan.imageOfPage(at: $0) }
            onFinish(images)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onFinish([])
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            onFinish([])
        }
    }
}
