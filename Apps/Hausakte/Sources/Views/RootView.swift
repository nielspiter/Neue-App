import SwiftUI
import Combine
import AVFoundation
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import PhotoCore

/// Seiten oder PDF auf dem Weg zum Laufzettel.
struct ScannedPages: Identifiable {
    let id = UUID()
    let source: PageSource
}

/// Hinweise beim Scannen und Einlesen.
enum ScanNotice: String, Identifiable {
    case cameraDenied, cameraFailed, unreadable, locked
    var id: String { rawValue }

    var title: String {
        switch self {
        case .cameraDenied: return T("camera.denied.title")
        case .cameraFailed: return T("camera.failed")
        case .unreadable: return T("import.failed")
        case .locked: return T("import.locked")
        }
    }
}

/// Hauptbereich (SOLL.md P1): flache Leiste Akte · Fristen · [Scannen] · Notfallmappe · Ich, Scannen beschriftet in der Mitte.
/// Eigene Leiste, weil `TabShell` des Kerns den Foto-Ablauf mit KI-Auswertung startet; hier öffnet Scannen die
/// Dokumentkamera von VisionKit (SOLL.md P3) und danach den Laufzettel. Langes Drücken auf Scannen (oder „Einlesen“ auf
/// „Akte“) nimmt vorhandene Fotos und PDFs.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DocStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @Bindable var nav: AppNav
    @State private var showCamera = false
    @State private var showPicker = false
    @State private var showFiles = false
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var scanned: ScannedPages?
    @State private var notice: ScanNotice?
    /// Lücke in einer Mappe, für die gerade gescannt wird; `nil` beim gewöhnlichen Scannen.
    @State private var expected: DocKind?
    @State private var wasInBackground = false
    /// Zeitzone beim letzten Lesen: Fristen sind Kalendertage und werden für die neue Zone neu gelesen.
    @State private var zone = TimeZone.current.identifier
    @AppStorage(Prefs.lockKey) private var lockEnabled = false
    @MainActor private static var didSeed = false
    private static let barHeight: CGFloat = 64
    private let guardian = LockGuard.shared

    var body: some View {
        flows
            .modifier(Notices(notice: $notice, onPhotos: pickPhotos, onFiles: pickFile))
            .reviewPrompt(core: core, isBusy: scanned != nil || showCamera)
            .onAppear(perform: start)
            .onChange(of: core.wantsImmediateScan, initial: true) { _, want in
                guard want else { return }
                core.wantsImmediateScan = false
                startScan()
            }
            .onChange(of: nav.request) { _, request in handle(request) }
            .onChange(of: store.docs) { _, _ in replan() }
            .onChange(of: scenePhase) { _, phase in phaseChanged(phase) }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
                nav.refreshDay()
                replan()
            }
    }

    /// Bildschirme samt Kamera, Einlesen, Laufzettel und offenem Papier.
    private var flows: some View {
        screens
            .fullScreenCover(isPresented: $showCamera) {
                DocumentCamera { result in
                    showCamera = false
                    switch result {
                    case .pages(let images): if !images.isEmpty { receive(.images(images)) }
                    case .failed: notice = .cameraFailed
                    }
                }
                .ignoresSafeArea()
            }
            .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 10, matching: .images)
            .onChange(of: pickerItems) { _, items in loadPicked(items) }
            .fileImporter(isPresented: $showFiles, allowedContentTypes: [.pdf, .image]) { result in
                if case .success(let url) = result { importFile(url) }
            }
            .fullScreenCover(item: $scanned) { pages in
                FilingView(source: pages.source, expected: expected) {
                    ScanInbox.queue.async { ScanInbox.clear() }
                    scanned = nil
                }
                .environment(store)
                .environment(core)
                .environment(nav)
                .dynamicTypeSize(...Typo.largest)
            }
            .sheet(item: $nav.openDoc) { doc in
                NavigationStack { DocumentView(docID: doc.id) }
                    .environment(store)
                    .environment(nav)
                    .dynamicTypeSize(...Typo.largest)
            }
    }

    private var screens: some View {
        // Die Leiste steht unter dem Inhalt, nicht darüber: So ist auf jeder Seite auch das Ende ganz zu sehen.
        VStack(spacing: 0) {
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
            .coversStatusBar(nav.tab == .archive && nav.isFolderOpen ? Palette.folderFront : Palette.paper)

            bar
        }
        // Zusätzlich zum Sperrfenster: Auch die App darunter zeigt nichts.
        .overlay { if guardian.isLocked { LockView(onUnlock: guardian.unlock) } }
    }

    private func phaseChanged(_ phase: ScenePhase) {
        if phase == .background {
            wasInBackground = true
            if lockEnabled { guardian.lock() }
        }
        if phase == .active, wasInBackground {
            wasInBackground = false
            guardian.unlock()
            // Verzeichnis war im gesperrten iPhone vielleicht nicht lesbar; Erlaubnis kann sich geändert haben.
            let now = TimeZone.current.identifier
            if store.isUnreadable || now != zone { store.load() }
            zone = now
            nav.refreshDay()
            replan()
        }
    }

    private func handle(_ request: AppNav.Request?) {
        guard let request else { return }
        nav.request = nil
        expected = nav.expected
        nav.expected = nil
        switch request {
        case .scan: startScan()
        case .photos: pickPhotos()
        case .files: pickFile()
        }
    }

    /// Flache weiße Leiste mit Haarlinie oben; Scannen als Amethyst-Kreis in der Mitte (Entwurf „Klammer“).
    private var bar: some View {
        HStack(alignment: .center, spacing: 0) {
            tabButton(.archive, T("tab.archive"), .shelf)
            tabButton(.deadlines, T("tab.deadlines"), .deadlines)
            Menu {
                Button { nav.request = .scan } label: { Label(T("import.camera"), systemImage: "camera") }
                Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
                Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
            } label: {
                GlyphView(glyph: .scan, size: 24, weight: 2)
                    .foregroundStyle(Palette.onTab)
                    .frame(width: 54, height: 54)
                    .background(Palette.tab, in: Circle())
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            } primaryAction: {
                nav.request = .scan
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.scan"))
            .accessibilityIdentifier("scanButton")
            tabButton(.emergency, T("tab.emergency.short"), .emergency, spoken: T("tab.emergency"))
            tabButton(.me, T("tab.me"), .person)
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .frame(height: Self.barHeight)
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ title: String, _ glyph: Glyph, spoken: String? = nil) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                GlyphView(glyph: glyph, size: 24)
                Text(title).font(Typo.capped(11, limit: 14, .medium, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(on ? Palette.tab : Palette.quiet)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken ?? title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Gratis-Grenze vor jedem neuen Papier (Scannen und Einlesen gleich).
    private func mayAdd() -> Bool {
        if store.canAdd(hasAccess: core.purchases.hasAccess) { return true }
        core.isPaywallPresented = true
        return false
    }

    /// Scannen (Tipp 1 von höchstens 4, SOLL.md P2). Ohne Dokumentkamera (Simulator) aus Fotos wählen.
    private func startScan() {
        guard mayAdd() else { return }
        if UserDefaults.standard.bool(forKey: "seedDemo") { return }
        guard VNDocumentCameraViewController.isSupported else {
            pickPhotos()
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .denied, .restricted: notice = .cameraDenied
        default: showCamera = true
        }
    }

    private func pickPhotos() {
        guard mayAdd() else { return }
        pickerItems = []
        showPicker = true
    }

    private func pickFile() {
        guard mayAdd() else { return }
        showFiles = true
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
            // Lieber sagen, dass etwas fehlt, als ein Papier mit fehlenden Seiten ablegen.
            if images.count == items.count { receive(.images(images)) } else { notice = .unreadable }
        }
    }

    private func importFile(_ url: URL) {
        do {
            receive(try PageSource.read(url))
        } catch PageSource.ReadError.locked {
            notice = .locked
        } catch {
            notice = .unreadable
        }
    }

    /// Seiten zuerst sichern, dann den Laufzettel öffnen.
    private func receive(_ source: PageSource) {
        ScanInbox.queue.async { ScanInbox.save(source) }
        scanned = ScannedPages(source: source)
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo") {
            if !Self.didSeed {
                Self.didSeed = true
                // Fotos mit und ohne abgelaufene Frist brauchen je eine frische Beispiel-Akte.
                if defaults.bool(forKey: "shotOverdue") == store.overdue().isEmpty { store.wipe() }
                if defaults.string(forKey: "shotScreen") == "leer" { store.wipe() } else { DemoData.seed(into: store) }
                showForPhoto(defaults.string(forKey: "shotScreen"))
            }
        } else if scanned == nil, let pending = ScanInbox.load() {
            scanned = ScannedPages(source: pending)
        }
        nav.refreshDay()
        guardian.start(enabled: lockEnabled)
        // Reste vom letzten Teilen (App dabei beendet) entfernen.
        if scanned == nil, defaults.string(forKey: "shotScreen") != "export" { Cleanup.sharedCopies() }
        replan()
        Task { await store.recognizePending() }
    }

    /// Nur für Bildschirmfotos der CI: Startargument `-shotScreen papier|ablegen|sperre|leer` (weitere in den Ansichten) mit der Beispiel-Akte.
    private func showForPhoto(_ name: String?) {
        switch name {
        case "name":
            // Ein Scan mit verlesenem Firmennamen: Er darf nicht von selbst im Titel stehen.
            scanned = ScannedPages(source: .images([DemoPaper.scan(issuer: "Nordsem Versicherung Af")]))
        case "papier": nav.openDoc = store.upcoming().first
        case "ablegen": scanned = ScannedPages(source: .images([DemoPaper.scan()]))
        case "sperre":
            // Papier offen und gesperrt: Es darf nur das Sperrbild zu sehen sein.
            nav.openDoc = store.upcoming().first
            guardian.authenticate = { false }
            Task {
                try? await Task.sleep(for: .seconds(1))
                guardian.lock()
            }
        default: break
        }
    }

    private func replan() {
        Task { await ReminderPlanner.refresh(store: store) }
    }
}

/// Hinweise zu Kamera, Einlesen und Speichern an einer Stelle.
private struct Notices: ViewModifier {
    @Binding var notice: ScanNotice?
    let onPhotos: () -> Void
    let onFiles: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
        @Bindable var store = store
        content
            .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
                   presenting: notice) { item in
                if item == .cameraDenied, let url = URL(string: UIApplication.openSettingsURLString) {
                    Button(T("camera.settings")) { openURL(url) }
                }
                if item == .cameraDenied || item == .cameraFailed {
                    Button(T("import.photos"), action: onPhotos)
                    Button(T("import.files"), action: onFiles)
                }
                Button(T("common.close"), role: .cancel) {}
            } message: { item in
                if item == .cameraDenied { Text(T("camera.denied.body")) }
            }
            .alert(T("store.saveFailed"), isPresented: $store.saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            }
    }
}

/// Sperrbildschirm (Face ID / Code). Zeigt nichts von der Akte.
struct LockView: View {
    let onUnlock: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            FolderStage(visible: 22, backTop: 0) { EmptyView() } front: {
                BrandMark(size: 46).frame(maxWidth: .infinity, minHeight: 138)
            }
            .frame(width: 216)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 14)
            .accessibilityHidden(true)
            Text(AppBrand.displayName).font(Typo.title).foregroundStyle(Palette.ink)
            Text(T("lock.title")).font(Typo.text(17)).foregroundStyle(Palette.sub).multilineTextAlignment(.center)
            Spacer()
            Button(T("lock.unlock"), action: onUnlock).buttonStyle(.slab).padding(.horizontal, 20)
            Spacer().frame(height: 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.ignoresSafeArea())
        .dynamicTypeSize(...Typo.largest)
    }
}

/// VisionKit-Dokumentkamera: mehrseitig, Kanten erkennen, gerade ziehen, Filter (SOLL.md P3).
struct DocumentCamera: UIViewControllerRepresentable {
    enum Outcome { case pages([UIImage]), failed }
    let onFinish: (Outcome) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFinish: (Outcome) -> Void

        init(onFinish: @escaping (Outcome) -> Void) { self.onFinish = onFinish }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            let images = (0..<scan.pageCount).map { scan.imageOfPage(at: $0) }
            onFinish(.pages(images))
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onFinish(.pages([]))
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            onFinish(.failed)
        }
    }
}
