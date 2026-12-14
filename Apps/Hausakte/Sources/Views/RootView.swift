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
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 66) }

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

    /// Flache Leiste mit 2-px-Linie oben; Scannen als beschrifteter Graphit-Block in der Mitte (Entwurf „Registratur“).
    private var bar: some View {
        HStack(alignment: .top, spacing: 0) {
            tabButton(.archive, T("tab.archive"), .shelf)
            tabButton(.deadlines, T("tab.deadlines"), .deadlines)
            Button(action: startScan) {
                VStack(spacing: 1) {
                    GlyphView(glyph: .scan, size: 22, weight: 2)
                    Text(T("tab.scan")).font(Typo.text(13, .bold, .caption)).lineLimit(1).minimumScaleFactor(0.7)
                }
                .foregroundStyle(Palette.onInk)
                .frame(width: 92, height: 50)
                .background(Palette.ink, in: RoundedRectangle(cornerRadius: Palette.radius))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 2)
            .accessibilityLabel(T("tab.scan"))
            .accessibilityIdentifier("scanButton")
            tabButton(.emergency, T("tab.emergency"), .emergency)
            tabButton(.me, T("tab.me"), .person)
        }
        .padding(.horizontal, 6)
        .padding(.top, 7)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.ink).frame(height: Palette.rule) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ title: String, _ glyph: Glyph) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                GlyphView(glyph: glyph, size: 22)
                Text(title).font(Typo.text(11.5, .bold, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.bottom, 1)
                    .overlay(alignment: .bottom) { Rectangle().fill(on ? Palette.tab : .clear).frame(height: 2) }
            }
            .foregroundStyle(on ? Palette.ink : Palette.sub)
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
            Rectangle().fill(Palette.tab).frame(width: 40, height: 6)
            Text(AppBrand.displayName.uppercased()).font(Typo.head(44)).foregroundStyle(Palette.ink)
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
