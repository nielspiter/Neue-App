import SwiftUI
import Combine
import PhotoCore

/// Reiter der eigenen Menüleiste.
enum Reiter: String, CaseIterable {
    case pult, pieces, tools, diary

    var symbol: String {
        switch self {
        case .pult: return "music.note"
        case .pieces: return "music.note.list"
        case .tools: return "metronome"
        case .diary: return "book"
        }
    }

    /// Das Zeichen in der Leiste; das Metronom ist selbst gezeichnet, dasselbe wie beim Üben.
    @MainActor @ViewBuilder
    func icon(_ size: CGFloat, isOn: Bool) -> some View {
        if self == .tools { MetronomeIcon(size: size + 3, line: isOn ? 2 : 1.6) } else { Image(systemName: symbol).font(.system(size: size, weight: isOn ? .medium : .regular)) }
    }

    var title: String {
        switch self {
        case .pult: return T("tab.pult")
        case .pieces: return T("tab.pieces")
        case .tools: return T("tab.tools")
        case .diary: return T("tab.diary")
        }
    }
}

/// Wege, die jede Seite öffnen kann.
struct Nav {
    var show: @MainActor (Reiter) -> Void = { _ in }
    var practice: @MainActor (PracticeTarget) -> Void = { _ in }
    var open: @MainActor (Piece) -> Void = { _ in }
    var edit: @MainActor (Piece) -> Void = { _ in }
    var add: @MainActor () -> Void = {}
    /// Ohne Zwischenfrage: gleich zur Kamera oder gleich von Hand anlegen.
    var scan: @MainActor () -> Void = {}
    var blank: @MainActor () -> Void = {}
    var profile: @MainActor () -> Void = {}
}

private struct NavKey: EnvironmentKey {
    static let defaultValue = Nav()
}

extension EnvironmentValues {
    var nav: Nav {
        get { self[NavKey.self] }
        set { self[NavKey.self] = newValue }
    }
}

/// Hauptbereich: Pult · Stücke · Werkzeuge · Tagebuch. Üben, Stück und Profil öffnen sich als ganze Seite.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PieceStore.self) private var store
    @Environment(TakeRecorder.self) private var recorder
    @State private var tab: Reiter = .pult
    @State private var cover: Cover?
    @State private var choosing = false
    /// Nach dem Schließen des Auswahl-Blatts: erst dann nimmt iOS das nächste Vollbild an.
    @State private var next: Cover?
    @State private var damaged = false
    #if DEBUG
    /// Nur für Bildschirmfotos: Das Vollbild ist wirklich da.
    @State private var isCoverShown = false
    #endif
    @MainActor private static var didPrepare = false
    /// Nur für Bildschirmfotos: leere Fläche, bis die gewünschte Seite offen ist. Leere Bilder überspringt `scripts/screenshots.sh`,
    /// so entsteht kein Foto der Seite darunter.
    @State private var waitsForShot = !RootView.didPrepare && ["practice", "whole", "sheet", "piece", "date", "editor", "new", "profile", "reading", "rejected", "offline"]
        .contains(UserDefaults.standard.string(forKey: "shotOpen") ?? "")

    enum Cover: Identifiable {
        case scan, profile
        case practice(PracticeTarget)
        case piece(UUID)
        /// Ganzes Blatt, nur für Bildschirmfotos direkt geöffnet.
        case sheet(UUID, UUID?)
        case editor(Piece, isNew: Bool)
        /// „Foto wird gelesen“ und ihre Fehlerseiten, nur für Bildschirmfotos direkt geöffnet.
        case reading(ReadingPage.Stand)

        var id: String {
            switch self {
            case .scan: return "scan"
            case .profile: return "profile"
            case .practice(let target): return "practice-\(target.id)"
            case .piece(let id): return "piece-\(id)"
            case .sheet(let id, _): return "sheet-\(id)"
            case .editor(let piece, _): return "editor-\(piece.id)"
            case .reading: return "reading"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            page.frame(maxWidth: .infinity, maxHeight: .infinity)
            if store.saveFailed { SaveBar().pultMargins().pultFooter() }
            if case .session? = store.removed { RemovedBar().pultMargins().pultFooter() }
            TabLeiste(selection: $tab)
        }
        .opacity(waitsForShot ? 0 : 1)
        .pultBackground()
        .environment(\.nav, nav)
        .sheet(isPresented: $choosing, onDismiss: openNext) {
            AddMenu { choice in
                next = choice
                choosing = false
            }
        }
        .fullScreenCover(item: $cover) { item in
            coverView(item).environment(\.nav, nav)
                #if DEBUG
                .onAppear { isCoverShown = true }
                #endif
        }
        .modifier(DayChange(store: store))
        .onChange(of: tab) { _, _ in store.forgetRemoved() }
        .onChange(of: cover?.id) { _, page in if page != nil { store.forgetRemoved() } }
        .reviewPrompt(core: core, isBusy: cover != nil)
        // Öffnet die Kamera für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "shotScan") {
                // Erst rechnen, dann öffnen: Sonst stand die Ergebnis-Seite auf dem Foto noch mitten im Übergang.
                Task {
                    await SheetResultView.rehearse()
                    present(.scan)
                }
                return
            }
            #endif
            cover = .scan
        }
        .onAppear(perform: prepare)
        .alert(T("damaged.title"), isPresented: $damaged) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("damaged.text"))
        }
    }

    @ViewBuilder
    private var page: some View {
        switch tab {
        case .pult: PultView()
        case .pieces: PiecesView()
        case .tools: ToolsView()
        case .diary: DiaryView()
        }
    }

    private var nav: Nav {
        Nav(
            show: { tab = $0 },
            practice: openPractice,
            open: { cover = .piece($0.id) },
            edit: { cover = .editor($0, isNew: false) },
            add: add,
            scan: { open(.scan) },
            blank: { open(.editor(PieceEditor.blank(), isNew: true)) },
            profile: { cover = .profile }
        )
    }

    private func openPractice(_ target: PracticeTarget) {
        if let piece = store.piece(target.pieceID), let section = piece.section(target.sectionID) ?? piece.nextSection ?? piece.sections.first {
            _ = store.cropPicture(piece, section)
        }
        cover = .practice(target)
    }

    private var limitReached: Bool { PieceLimit.isReached(own: store.ownPieces.count, plus: core.purchases.hasAccess) }

    /// Neues Stück. Die Grenze steht ehrlich vor der Eingabe: Ist weder ein Platz noch ein Gratis-Foto frei, kommt gleich die
    /// Bezahlseite. Mit freiem Foto darf das neue Stück am Ende das bisherige ersetzen.
    private func add() {
        if limitReached && !core.gate.canScan { core.isPaywallPresented = true } else { choosing = true }
    }

    private func openNext() {
        guard let next else { return }
        self.next = nil
        open(next)
    }

    /// Öffnet einen der beiden Wege zu einem neuen Stück; ist er ohne Plus nicht frei, die Bezahlseite.
    private func open(_ wish: Cover) {
        switch wish {
        case .scan where !core.gate.canScan: core.isPaywallPresented = true
        case .editor(_, isNew: true) where limitReached: core.isPaywallPresented = true
        default: cover = wish
        }
    }

    @ViewBuilder
    private func coverView(_ item: Cover) -> some View {
        switch item {
        case .scan: NotesScanFlow(onClose: { cover = nil }, onAdopted: { tab = .pult })
        case .profile: ProfileScreen()
        case .practice(let target): PracticeView(target: target)
        case .piece(let id): PieceDetailView(pieceID: id)
        case .sheet(let id, let section): SheetViewer(pieceID: id, sectionID: section)
        case .reading(let state):
            ReadingPage(images: [DemoContent.photo].compactMap { $0 }, state: state, onClose: { cover = nil }, onRetry: {}, onRetake: { cover = nil })
        case .editor(let piece, let isNew):
            PieceEditor(piece: piece, isNew: isNew) { edited in
                if isNew { store.add(edited) } else { store.update(edited) }
                if isNew { tab = .pult }
            }
        }
    }

    /// Beispielstück beim ersten Start; Startargumente für Bildschirmfotos (`screenshots.txt`, erklärt in `APP.md`).
    private func prepare() {
        recorder.onTake = { store.addTake($0) }
        store.removeOrphanTakes()
        guard !Self.didPrepare else {
            // Nach „Alles löschen“ beginnt die App von vorn, mit dem Beispiel.
            store.insertExampleIfNeeded()
            return
        }
        Self.didPrepare = true
        damaged = store.loaded == .damaged
        let values = UserDefaults.standard
        if values.bool(forKey: "seedDemo") { store.seedDemo(second: values.string(forKey: "startTab") == "pieces", variant: values.string(forKey: "shotDemo") ?? "") }
        if values.string(forKey: "demo") == "leer", values.object(forKey: "shotStage") != nil { store.deleteAll() } else { store.insertExampleIfNeeded() }
        if let start = values.string(forKey: "startTab"), let t = Reiter(rawValue: start) { tab = t }
        #if DEBUG
        guard let target = values.string(forKey: "shotOpen") else { return }
        // Erst wenn der Hauptbereich steht: Ein Blatt mitten im Aufbau blieb auf langsamen Rechnern hängen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { shotOpen(target) }
        #endif
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: öffnet ein Vollbild und sieht nach, ob es wirklich kam. Auf langsamen Rechnern verwirft iOS eines, das
    /// kommt, bevor das Fenster fertig ist; dann blieb der Schirm leer.
    private func present(_ item: Cover, tries: Int = 6) {
        // Ohne Hochfahren: Ein stockendes Bild mitten in der Bewegung sähe für die Aufnahme fertig aus.
        func set(_ next: Cover?) {
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { cover = next }
        }
        set(item)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            guard !isCoverShown, tries > 1 else { return }
            set(nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { present(item, tries: tries - 1) }
        }
    }

    private func shotOpen(_ target: String) {
        let piece = store.todayPiece
        switch target {
        case "sheet": if let piece { present(.sheet(piece.id, piece.nextSection?.id)) }
        case "practice", "whole":
            guard let piece else { return }
            let section = piece.nextSection ?? piece.sections.first
            if let section { _ = store.cropPicture(piece, section) }
            present(.practice(PracticeTarget(pieceID: piece.id, sectionID: section?.id, isWhole: target == "whole")))
        case "piece", "date": if let piece { present(.piece(piece.id)) }
        case "editor": if let piece { present(.editor(piece, isNew: false)) }
        case "new": present(.editor(PieceEditor.blank(), isNew: true))
        case "profile": present(.profile)
        case "add": choosing = true
        case "reading": present(.reading(.running))
        case "rejected": present(.reading(.rejected))
        case "offline": present(.reading(.failed(text: AnalysisError.offline.errorDescription ?? "", canRetry: true)))
        default: break
        }
    }
    #endif
}

/// Wie viele eigene Stücke ohne Plus gehen (das Beispiel zählt nicht).
enum PieceLimit {
    static func isReached(own: Int, plus: Bool) -> Bool { !plus && own >= AppRecipe.freePieces }
}

/// Hält „heute“ aktuell: beim Zurückkommen, um Mitternacht, bei neuer Uhrzeit oder Zeitzone.
private struct DayChange: ViewModifier {
    let store: PieceStore
    @Environment(\.scenePhase) private var phase

    func body(content: Content) -> some View {
        content
            .onChange(of: phase) { _, new in if new == .active { store.refreshDay() } }
            .onReceive(note(UIApplication.significantTimeChangeNotification)) { _ in store.refreshDay() }
            .onReceive(note(.NSSystemTimeZoneDidChange)) { _ in store.refreshDay() }
    }

    private func note(_ name: Notification.Name) -> some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
    }
}

/// Eigene Menüleiste: vier Reiter, der gewählte blau.
struct TabLeiste: View {
    @Binding var selection: Reiter
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Reiter.allCases, id: \.self) { tab in
                let on = tab == selection
                Button {
                    if !on { Haptics.tick() }
                    selection = tab
                } label: {
                    VStack(spacing: 4) {
                        tab.icon(large ? 24 : 20, isOn: on).frame(height: large ? 28 : 24)
                        if !large {
                            Text(tab.title).font(Stil.text(.caption2, weight: on ? .medium : .regular)).lineLimit(1).fixedSize()
                                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        }
                    }
                    .foregroundStyle(on ? Stil.accent : Stil.muted)
                    .frame(maxWidth: .infinity, minHeight: large ? 48 : 43, alignment: .top)
                    .padding(.top, 9)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Label { Text(tab.title) } icon: { tab.icon(24, isOn: on) } }
                .accessibilityIdentifier("tab-" + tab.rawValue)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, Stil.isSmall ? 6 : 0)
        .background(alignment: .top) { Hairline() }
        .background(Stil.paper.ignoresSafeArea(edges: .bottom))
    }
}

/// Neues Stück: fotografieren oder ohne Foto anlegen.
struct AddMenu: View {
    @Environment(\.dismiss) private var dismiss
    let choose: (RootView.Cover) -> Void

    var body: some View {
        PultSheet(onClose: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                PultTitle(T("add.manual.title"))
                row("camera", T("scan.button"), T("add.scan.sub")) { choose(.scan) }
                Hairline()
                row("pencil.line", T("add.manual"), T("add.manual.sub")) { choose(.editor(PieceEditor.blank(), isNew: true)) }
            }
        }
    }

    private func row(_ symbol: String, _ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 18) {
                Image(systemName: symbol).font(.system(size: 21)).foregroundStyle(Stil.accent).frame(width: 26, height: 26)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).stil()
                    Text(sub).stil(.subheadline, .regular, Stil.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
