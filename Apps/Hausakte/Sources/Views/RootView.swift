import SwiftUI
import Combine
import AVFoundation
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import PhotoCore

/// Seiten oder PDF auf dem Weg zum Laufzettel.
struct ScannedPages: Identifiable {
    /// Kennung des Papiers, auch in der Zwischenablage (`ScanInbox`) und später in der Akte.
    var id = UUID()
    let source: PageSource
    /// Nach einem Abbruch fehlen Seiten.
    var gap: ScanInbox.Gap?
    /// Mehrere Fotos ausgewählt: Zuerst zeigt eine Seite die Reihenfolge.
    var asksOrder = false
}

/// Hinweise beim Scannen und Einlesen.
enum ScanNotice: String, Identifiable {
    case cameraDenied, cameraFailed, unreadable, locked, notLoaded
    var id: String { rawValue }

    var title: String {
        switch self {
        case .cameraDenied: return T("camera.denied.title")
        case .cameraFailed: return T("camera.failed")
        case .unreadable: return T("import.failed")
        case .locked: return T("import.locked")
        case .notLoaded: return T("import.notLoaded")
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
    /// „Nächstes Papier scannen“ nach dem Ablegen: Die Kamera öffnet sich, sobald die Seite zu ist.
    @State private var scanNext = false
    /// „Neu scannen“ bei fehlenden Seiten: Die alten bleiben, bis die neuen gesichert sind.
    @State private var scanAgain = false
    @State private var intake = Intake()
    /// Unterbrochen, bevor eine einzige Seite gesichert war: Es bleibt nur der Hinweis.
    @State private var lost: ScannedPages?
    @State private var isLoadingPhotos = false
    @State private var notice: ScanNotice?
    /// Lücke in einer Mappe, für die gerade gescannt wird; `nil` beim gewöhnlichen Scannen.
    @State private var expected: DocKind?
    /// Mappe, in die das nächste Papier soll, wenn sein Text nichts verrät.
    @State private var hint: Folder?
    /// Die Bezahlseite steht da, weil eine geteilte Datei über die Gratis-Grenze ginge.
    @State private var isIncomingBlocked = false
    @State private var wasInBackground = false
    /// Zeitzone beim letzten Lesen: Fristen sind Kalendertage und werden für die neue Zone neu gelesen.
    @State private var zone = TimeZone.current.identifier
    @AppStorage(Prefs.lockKey) private var lockEnabled = false
    #if DEBUG
    @MainActor private static var didSeed = false
    #endif
    private static let barHeight: CGFloat = 64
    private let guardian = LockGuard.shared

    var body: some View {
        offering
            .modifier(Notices(notice: $notice, isCovered: scanned != nil || nav.openDoc != nil, onPhotos: pickPhotos, onFiles: pickFile))
            .modifier(LostNotice(lost: $lost, onClose: { intake.discarded($0, store: store) }, onRescan: { nav.request = .scan }))
            .reviewPrompt(core: core, isBusy: scanned != nil || showCamera)
            .onAppear(perform: start)
            .onChange(of: core.wantsImmediateScan, initial: true) { _, want in
                guard want else { return }
                core.wantsImmediateScan = false
                intake.replacing = nil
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

    /// Ist ein Fenster zu, das im Weg war, erscheint ein wartendes Papier.
    private var offering: some View {
        flows
            .onChange(of: store.isUnreadable) { _, isUnreadable in if !isUnreadable { offerPending() } }
            .onChange(of: notice) { _, notice in if notice == nil { offerPending() } }
            .onChange(of: lost?.id) { _, id in if id == nil { offerPending() } }
            .onChange(of: core.isPaywallPresented) { _, isOpen in if !isOpen { paywallClosed() } }
            .onChange(of: nav.incoming) { _, files in if !files.isEmpty { offerPending() } }
            .onChange(of: guardian.isLocked) { _, isLocked in if !isLocked, !nav.incoming.isEmpty { offerPending() } }
            .onChange(of: nav.holds.isEmpty) { _, isEmpty in if isEmpty { offerAfterPicking() } }
            .onChange(of: showPicker) { _, isOpen in if !isOpen { offerAfterPicking() } }
            .onChange(of: showFiles) { _, isOpen in if !isOpen { offerAfterPicking() } }
    }

    /// Bildschirme samt Kamera, Einlesen, Laufzettel und offenem Papier.
    private var flows: some View {
        screens
            .fullScreenCover(isPresented: $showCamera, onDismiss: cameraClosed) {
                DocumentCamera { result in
                    showCamera = false
                    switch result {
                    case .pages(let images): if !images.isEmpty { receive(ScannedPages(source: .images(images))) }
                    case .failed: notice = .cameraFailed
                    }
                }
                .ignoresSafeArea()
            }
            .photosPicker(isPresented: $showPicker, selection: $pickerItems, maxSelectionCount: 10, selectionBehavior: .ordered, matching: .images)
            .onChange(of: pickerItems) { _, items in loadPicked(items) }
            .fileImporter(isPresented: $showFiles, allowedContentTypes: [.pdf, .image]) { result in
                switch result {
                case .success(let url): importFile(url)
                case .failure: notice = .notLoaded
                }
            }
            .fullScreenCover(item: $scanned, onDismiss: filingClosed) { pages in
                FilingFlow(pages: pages, expected: expected, folderHint: hint, onOrdered: { intake.secure($0, id: pages.id, store: store) },
                           onNext: { scanNext = true; closeFiling() },
                           onRescan: { intake.replacing = pages.id; scanAgain = true; scanned = nil }, onClose: closeFiling)
                .showsWaitingFile()
                .environment(store)
                .environment(core)
                .environment(nav)
                .environment(intake)
                .dynamicTypeSize(...Typo.largest)
            }
            .sheet(item: $nav.openDoc, onDismiss: offerPending) { doc in
                DocumentView(docID: doc.id)
                    .showsWaitingFile()
                    .environment(store)
                    .environment(nav)
                    .dynamicTypeSize(...Typo.largest)
            }
    }

    /// Abgelegt oder verworfen.
    private func closeFiling() {
        if let id = scanned?.id { intake.discarded(id, store: store) }
        scanned = nil
    }

    private func filingClosed() {
        if scanNext {
            scanNext = false
            nav.request = .scan
        } else if scanAgain {
            scanAgain = false
            startScan()
        } else {
            offerPending()
        }
    }

    private func cameraClosed() {
        guard scanned == nil else { return }
        // Nicht neu gescannt: Die alten Seiten erscheinen wieder.
        offerPending()
    }

    /// Auswahl oder ein anderes Blatt zu. Die Auswahl selbst kann einen Moment später kommen, ein Blatt braucht ihn zum Schließen.
    private func offerAfterPicking() {
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            offerPending()
        }
    }

    /// Nichts anderes ist offen.
    private var isFree: Bool {
        scanned == nil && lost == nil && notice == nil && nav.hasRoom && !isLoadingPhotos && !scanNext && !scanAgain
            && !showCamera && !showPicker && !showFiles && !core.isPaywallPresented && !core.wantsImmediateScan
    }

    /// Eine geteilte Datei: derselbe Weg wie „PDF oder Bild aus „Dateien““, mit derselben Gratis-Grenze.
    private func takeIncoming(_ url: URL) {
        guard mayAdd() else {
            isIncomingBlocked = true
            return
        }
        nav.incoming.removeAll { $0 == url }
        intake.replacing = nil
        expected = nil
        hint = nil
        importFile(url) { Incoming.remove(url) }
    }

    /// Ohne Kauf bleibt die geteilte Datei draußen; das Original liegt weiter in der anderen App.
    private func paywallClosed() {
        if isIncomingBlocked {
            isIncomingBlocked = false
            if !store.canAdd(hasAccess: core.purchases.hasAccess) {
                nav.incoming.forEach { Incoming.remove($0) }
                nav.incoming = []
            }
        }
        offerPending()
    }

    /// Geteilte Dateien, dann Papiere, deren Ablegen unterbrochen wurde, eines nach dem anderen zeigen.
    private func offerPending() {
        guard !AppClock.isDemo, isFree, !store.isUnreadable else { return }
        if let url = nav.incoming.first {
            // Erst entsperren, dann einlesen.
            if !guardian.isLocked { takeIncoming(url) }
            return
        }
        Task {
            let found = await Recovery.offer(in: store)
            guard isFree else { return }
            intake.replacing = nil
            guard let next = found else { return }
            if next.source.pageCount == 0 { lost = next } else { scanned = next }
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
            .coversStatusBar()

            bar
        }
        // Zusätzlich zum Sperrfenster: Auch die App darunter zeigt nichts.
        .overlay { if guardian.isLocked { LockView(onUnlock: guardian.unlock) } }
    }

    private func phaseChanged(_ phase: ScenePhase) {
        if phase == .background {
            wasInBackground = true
            if lockEnabled { guardian.lock() }
            // Kopien, bei denen die App vor dem Einlesen endete.
            if nav.incoming.isEmpty { Incoming.clear() }
        }
        if phase == .active, wasInBackground {
            wasInBackground = false
            guardian.unlock()
            // Verzeichnis war im gesperrten iPhone vielleicht nicht lesbar; Erlaubnis kann sich geändert haben.
            let now = TimeZone.current.identifier
            if store.isUnreadable || now != zone { store.reload() }
            zone = now
            nav.refreshDay()
            replan()
            // Auch die gesicherten Seiten waren im gesperrten iPhone nicht lesbar.
            offerPending()
            Task { await nav.refreshReminders() }
        }
    }

    private func handle(_ request: AppNav.Request?) {
        guard let request else { return }
        nav.request = nil
        intake.replacing = nil
        expected = nav.expected
        nav.expected = nil
        hint = nav.hint
        nav.hint = nil
        switch request {
        case .scan: startScan()
        case .photos: pickPhotos()
        case .files: pickFile()
        }
    }

    /// Fünf gleiche Fünftel, auf jeder Seite dieselbe Leiste. Scannen ist überall der eine violette Knopf.
    private var bar: some View {
        HStack(alignment: .top, spacing: 0) {
            tabButton(.archive, T("tab.archive"), .shelf)
            tabButton(.deadlines, T("tab.deadlines"), .deadlines)
            scanButton
            tabButton(.emergency, T("tab.emergency.short"), .emergency, spoken: T("tab.emergency"))
            tabButton(.me, T("tab.me"), .person)
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        .frame(height: Self.barHeight, alignment: .top)
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hairline() }
    }

    private var scanButton: some View {
        Menu {
            Button { nav.request = .scan } label: { Label(T("import.camera"), systemImage: "camera") }
            Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
            Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
        } label: {
            VStack(spacing: 4) {
                GlyphView(glyph: .scan, size: 22, weight: 2.1)
                    .foregroundStyle(Palette.onTab)
                    .frame(width: 60, height: 32)
                    .background(Palette.tab, in: Capsule())
                    .padding(.vertical, -4)
                barLabel(T("tab.scan"), on: false)
            }
            .padding(.top, 3)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .contentShape(Rectangle())
        } primaryAction: {
            nav.request = .scan
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("tab.scan"))
        .accessibilityIdentifier("scanButton")
    }

    /// Die Leiste wächst nicht mit; beim langen Drücken zeigt iOS den Namen groß.
    private func barLabel(_ title: String, on: Bool) -> some View {
        Text(title).font(Typo.fixed(11, on ? .semibold : .medium))
            .foregroundStyle(on ? Palette.ink : Palette.sub)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 2)
    }

    private func tabButton(_ tab: AppNav.Tab, _ title: String, _ glyph: Glyph, spoken: String? = nil) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                GlyphView(glyph: glyph, size: 24, weight: on ? 2.1 : 1.7)
                    .foregroundStyle(on ? Palette.ink : Palette.sub)
                barLabel(title, on: on)
            }
            .padding(.top, 3)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken ?? title)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Text(spoken ?? title) }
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
        if AppClock.isDemo { return }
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
        isLoadingPhotos = true
        Task {
            defer { isLoadingPhotos = false }
            var images: [UIImage] = []
            var hasLoaded = true
            for item in items {
                guard let data = try? await item.loadTransferable(type: Data.self) else {
                    hasLoaded = false
                    continue
                }
                if let image = UIImage(data: data) { images.append(image) }
            }
            pickerItems = []
            // Lieber sagen, dass etwas fehlt, als ein Papier mit fehlenden Seiten ablegen.
            guard images.count == items.count else {
                notice = hasLoaded ? .unreadable : .notLoaded
                return
            }
            // Mehrere Fotos zeigen zuerst ihre Reihenfolge; gesichert sind sie da schon.
            receive(ScannedPages(source: .images(images), asksOrder: images.count > 1))
        }
    }

    /// `done`: Die Seiten sind gesichert oder die Datei ist nicht zu gebrauchen.
    private func importFile(_ url: URL, done: (() -> Void)? = nil) {
        do {
            receive(ScannedPages(source: try PageSource.read(url)), done: done)
        } catch PageSource.ReadError.locked {
            notice = .locked
            done?()
        } catch PageSource.ReadError.notLoaded {
            notice = .notLoaded
            done?()
        } catch {
            notice = .unreadable
            done?()
        }
    }

    /// Seiten zuerst sichern, dann den Laufzettel öffnen.
    private func receive(_ pages: ScannedPages, done: (() -> Void)? = nil) {
        intake.secure(pages.source, id: pages.id, store: store, done: done)
        scanned = pages
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        #if DEBUG
        if AppClock.isDemo, !Self.didSeed {
            Self.didSeed = true
            // Immer frisch: Eine Beispiel-Akte von einem früheren Start (andere Sprache, anderer Stand) wird ersetzt.
            store.wipe()
            if defaults.string(forKey: "shotScreen") != "leer" { DemoData.seed(into: store) }
            showForPhoto(defaults.string(forKey: "shotScreen"))
        }
        #endif
        // Vor dem Anbieten: Eine geteilte Datei wartet, bis entsperrt ist.
        guardian.start(enabled: lockEnabled)
        offerPending()
        nav.refreshDay()
        // Reste vom letzten Teilen (App dabei beendet) entfernen.
        if scanned == nil, defaults.string(forKey: "shotScreen") != "export" { Cleanup.sharedCopies() }
        replan()
        Task {
            await ShotSignal.during {
                await nav.refreshReminders()
                await store.recognizePending()
            }
        }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos der CI: Startargument `-shotScreen papier|ablegen|abgelegt|name|sperre|leer` (weitere in den Ansichten) mit der
    /// Beispiel-Akte.
    private func showForPhoto(_ name: String?) {
        switch name {
        case "papier", "seiten": nav.openDoc = store.upcoming(from: AppClock.now).first
        case "ablegen", "abgelegt", "name": scanned = ScannedPages(source: .images([DemoPaper.scan(.liability)]))
        case "reihenfolge":
            let kinds: [DemoPaper.Kind] = [.lease, .handover, .liability]
            scanned = ScannedPages(source: .images(kinds.map { DemoPaper.scan($0) }), asksOrder: true)
        case "luecke", "luecketext":
            scanned = ScannedPages(source: .images([DemoPaper.scan(.liability)]), gap: ScanInbox.Gap(saved: 7, total: 20))
        case "verloren": lost = ScannedPages(source: .images([]), gap: ScanInbox.Gap(saved: 0, total: 20))
        case "ungesichert":
            let pages = ScannedPages(source: .images([DemoPaper.scan(.liability)]))
            intake.showUnsaved(pages.id)
            scanned = pages
        case "sperre":
            // Papier offen und gesperrt: Es darf nur das Sperrbild zu sehen sein.
            nav.openDoc = store.upcoming(from: AppClock.now).first
            guardian.authenticate = { false }
            Task {
                try? await Task.sleep(for: .seconds(1))
                guardian.lock()
            }
        default: break
        }
    }
    #endif

    private func replan() {
        Task { await ReminderPlanner.refresh(store: store) }
    }
}

/// Solange diese Ansicht offen ist (und `isOn` gilt), wartet eine geteilte Datei: Nichts Angefangenes geht verloren.
private struct IncomingHold: ViewModifier {
    let isOn: Bool
    @Environment(AppNav.self) private var nav: AppNav?
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { nav?.hold(id, isOn) }
            .onChange(of: isOn) { _, new in nav?.hold(id, new) }
            .onDisappear { nav?.hold(id, false) }
    }
}

/// „Eine geteilte Datei wartet“ am oberen Rand eines offenen Blatts, damit niemand glaubt, sie sei nicht angekommen.
private struct WaitingFile: ViewModifier {
    @Environment(AppNav.self) private var nav: AppNav?

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            if nav?.incoming.isEmpty == false {
                VStack(spacing: 0) {
                    Text(T("incoming.waiting")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20).padding(.vertical, 10)
                    Hairline()
                }
                .background(Palette.card.ignoresSafeArea(edges: .top))
            }
        }
    }
}

extension View {
    /// Für den Inhalt eines Blatts: hält geteilte Dateien zurück und sagt, dass sie warten.
    func holdsIncoming() -> some View { modifier(IncomingHold(isOn: true)).showsWaitingFile() }
    /// Für Rückfragen und Blätter von iOS, in denen kein eigener Hinweis stehen kann.
    func holdsIncoming(when isOn: Bool) -> some View { modifier(IncomingHold(isOn: isOn)) }
    func showsWaitingFile() -> some View { modifier(WaitingFile()) }
    /// Für Bildschirme über den Reitern (Papier, Abgelegt): sagt, wenn sich eine Änderung nicht sichern ließ.
    func tellsSaveFailed() -> some View { modifier(SaveFailedNotice()) }
}

/// Hinweise zu Kamera, Einlesen und Speichern an einer Stelle.
private struct Notices: ViewModifier {
    @Binding var notice: ScanNotice?
    /// Ein Papier oder der Laufzettel liegt darüber: Dort steht der Hinweis selbst, hier käme er nicht durch.
    let isCovered: Bool
    let onPhotos: () -> Void
    let onFiles: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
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
            .alert(T("store.unopened", count: store.unopened), isPresented: Binding(get: { store.unopened > 0 }, set: { if !$0 { store.unopened = 0 } })) {
                Button(T("common.close"), role: .cancel) {}
            }
            .modifier(SaveFailedNotice(isCovered: isCovered))
    }
}

/// „Die Änderung wurde nicht gespeichert.“ Immer auf dem Bildschirm, der gerade oben liegt.
private struct SaveFailedNotice: ViewModifier {
    var isCovered = false
    @Environment(DocStore.self) private var store

    func body(content: Content) -> some View {
        content.alert(T("store.saveFailed"), isPresented: Binding(get: { store.saveFailed && !isCovered }, set: { if !$0, !isCovered { store.saveFailed = false } })) {
            Button(T("common.close"), role: .cancel) {}
        }
    }
}

/// „0 von 20 Seiten gerettet“: Das Papier muss noch einmal gescannt werden.
private struct LostNotice: ViewModifier {
    @Binding var lost: ScannedPages?
    let onClose: (UUID) -> Void
    let onRescan: () -> Void

    func body(content: Content) -> some View {
        content.alert(lost?.gap?.text ?? "", isPresented: Binding(get: { lost != nil }, set: { if !$0 { lost = nil } }), presenting: lost) { pages in
            Button(T("inbox.rescan")) {
                onClose(pages.id)
                onRescan()
            }
            Button(T("common.close"), role: .cancel) { onClose(pages.id) }
        } message: { pages in
            Text(pages.gap?.body ?? "")
        }
    }
}

/// Sperrbildschirm: ein großes Blatt, auf dem nur steht, dass die Akte gesperrt ist und wo die Papiere liegen. Die Klammer ist hier
/// geschlossen und damit das Schloss. Zeigt nichts aus der Akte. Beim Entsperren hebt sich das Blatt ab.
struct LockView: View {
    let onUnlock: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var unlockTitle: String {
        switch AppLock.method {
        case .faceID: return T("lock.faceID")
        case .touchID: return T("lock.touchID")
        case .code: return T("lock.code")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            lockedPage
            Spacer(minLength: 20)
            Button(unlockTitle, action: onUnlock).buttonStyle(.slab).padding(.bottom, 4)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.ignoresSafeArea())
        .dynamicTypeSize(...Typo.largest)
    }

    private var lockedPage: some View {
        let isLarge = typeSize.isAccessibilitySize
        let isOpening = LockGuard.shared.isOpening
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        // Auf kleinen iPhones kleiner, damit Blatt und Knopf immer zusammen zu sehen sind.
        let width = isLarge ? Typo.contentWidth : min(300, ((Typo.screen.height - 260) / Paper.ratio).rounded())
        return VStack(alignment: .leading, spacing: 0) {
            BracketLock(width: isLarge ? 48 : 40)
            Spacer(minLength: 24)
            Text(T("lock.title")).font(Typo.fitting(T("lock.title"), isLarge ? 26 : 30, .semibold, .title2, inset: isLarge ? 96 : Typo.contentWidth + 100 - width))
                .tracking(-0.4)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("lock.local")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .padding(isLarge ? 26 : 30)
        .fixedSize(horizontal: false, vertical: isLarge)
        .frame(width: width, alignment: .leading)
        .frame(height: isLarge ? nil : (width * Paper.ratio).rounded())
        // Der Schatten gehört nur zum Blatt: An der ganzen Ansicht bekämen ihn auch Schrift und Schloss.
        .background { shape.fill(Palette.card).shadow(color: .black.opacity(0.06), radius: 7, y: 4) }
        .overlay(shape.strokeBorder(Palette.hair, lineWidth: 1))
        .offset(y: isOpening && !reduceMotion ? -28 : 0)
        .opacity(isOpening ? 0 : 1)
        .animation(.easeOut(duration: 0.24), value: isOpening)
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
