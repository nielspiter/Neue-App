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
    @MainActor private static var didPrepare = false
    /// Nur für Bildschirmfotos: leere Fläche, bis die gewünschte Seite offen ist. Leere Bilder überspringt `scripts/screenshots.sh`,
    /// so entsteht kein Foto der Seite darunter.
    @State private var waitsForShot = !RootView.didPrepare && ["practice", "practicing", "takes", "sheet", "piece", "editor", "new", "profile"]
        .contains(UserDefaults.standard.string(forKey: "shotOpen") ?? "")

    enum Cover: Identifiable {
        case scan, profile
        case practice(PracticeTarget)
        case piece(UUID)
        /// Ganzes Blatt, nur für Bildschirmfotos direkt geöffnet.
        case sheet(UUID, UUID?)
        case editor(Piece, isNew: Bool)

        var id: String {
            switch self {
            case .scan: return "scan"
            case .profile: return "profile"
            case .practice(let target): return "practice-\(target.id)"
            case .piece(let id): return "piece-\(id)"
            case .sheet(let id, _): return "sheet-\(id)"
            case .editor(let piece, _): return "editor-\(piece.id)"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            page.frame(maxWidth: .infinity, maxHeight: .infinity)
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
        .fullScreenCover(item: $cover) { item in coverView(item).environment(\.nav, nav) }
        .modifier(DayChange(store: store))
        .reviewPrompt(core: core, isBusy: cover != nil)
        // Öffnet die Kamera für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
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
        switch next {
        case .scan where !core.gate.canScan: core.isPaywallPresented = true
        case .editor(_, isNew: true) where limitReached: core.isPaywallPresented = true
        default: cover = next
        }
    }

    @ViewBuilder
    private func coverView(_ item: Cover) -> some View {
        switch item {
        case .scan: scanFlow
        case .profile: ProfileScreen()
        case .practice(let target): PracticeView(target: target)
        case .piece(let id): PieceDetailView(pieceID: id)
        case .sheet(let id, let section): SheetViewer(pieceID: id, sectionID: section)
        case .editor(let piece, let isNew):
            PieceEditor(piece: piece, isNew: isNew) { edited in
                if isNew { store.add(edited) } else { store.update(edited) }
                if isNew { tab = .pult }
            }
        }
    }

    private var scanFlow: some View {
        ScanFlowView<SheetMusicAnalysis, AnyView>(
            config: AppRecipe.scanConfig(),
            // Unbrauchbare Fotos (keine Noten erkannt) kosten keine Gratis-Auswertung.
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("reject.title"), tip: T("reject.tip"))
            },
            onClose: { cover = nil }
        ) { scan in
            AnyView(SheetResultView(scan: scan) {
                scan.close()
                tab = .pult
            })
        }
    }

    /// Beispielstück beim ersten Start; Startargumente für Bildschirmfotos (`screenshots.txt`):
    /// `-seedDemo YES`, `-startTab pieces|tools|diary`, `-shotOpen practice|practicing|takes|sheet|piece|editor|new|profile|add|entry|tuner`, `-demo leer`.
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
        if values.bool(forKey: "seedDemo") { store.seedDemo(second: values.string(forKey: "startTab") == "pieces") }
        if values.string(forKey: "demo") == "leer", values.object(forKey: "shotStage") != nil { store.deleteAll() } else { store.insertExampleIfNeeded() }
        if let start = values.string(forKey: "startTab"), let t = Reiter(rawValue: start) { tab = t }
        guard let open = values.string(forKey: "shotOpen") else { return }
        // Erst wenn der Hauptbereich steht: Ein Blatt mitten im Aufbau blieb auf langsamen Rechnern hängen.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            // Ohne Hochfahren: Ein stockendes Bild mitten in der Bewegung sähe für die Aufnahme fertig aus.
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { shotOpen(open) }
        }
    }

    private func shotOpen(_ target: String) {
        let piece = store.todayPiece
        switch target {
        case "sheet": if let piece { cover = .sheet(piece.id, piece.nextSection?.id) }
        case "practice", "practicing", "takes": if let piece { openPractice(PracticeTarget(pieceID: piece.id, sectionID: piece.nextSection?.id)) }
        case "piece": if let piece { cover = .piece(piece.id) }
        case "editor": if let piece { cover = .editor(piece, isNew: false) }
        case "new": cover = .editor(PieceEditor.blank(), isNew: true)
        case "profile": cover = .profile
        case "add": choosing = true
        default: break
        }
    }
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

/// Eigene Menüleiste: vier Reiter, der gewählte mit einem Strich wie ein Taktstrich darüber.
struct TabLeiste: View {
    @Binding var selection: Reiter
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Reiter.allCases, id: \.self) { tab in
                let on = tab == selection
                Button {
                    if !on { Haptics.tick() }
                    selection = tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol).font(.system(size: 20, weight: on ? .medium : .regular)).frame(height: 24)
                        if !typeSize.isAccessibilitySize {
                            Text(tab.title).font(Stil.text(.caption2, weight: on ? .medium : .regular)).lineLimit(1).fixedSize()
                                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        }
                    }
                    .foregroundStyle(on ? Stil.accent : Stil.muted)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
                .accessibilityIdentifier("tab-" + tab.rawValue)
            }
        }
        .padding(.top, 10)
        .padding(.horizontal, 8)
        .background(alignment: .top) { Hairline() }
        .background(Stil.paper.ignoresSafeArea(edges: .bottom))
    }
}

/// Neues Stück: fotografieren oder ohne Foto anlegen.
struct AddMenu: View {
    let choose: (RootView.Cover) -> Void
    @State private var height: CGFloat = 220

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                row("camera", T("scan.button"), T("add.scan.sub")) { choose(.scan) }
                Hairline()
                row("pencil.line", T("add.manual"), T("add.manual.sub")) { choose(.editor(PieceEditor.blank(), isNew: true)) }
            }
            .pultMargins()
            .padding(.top, 28)
            .padding(.bottom, 10)
            .background(GeometryReader { geo in
                Color.clear.onAppear { height = geo.size.height }.onChange(of: geo.size.height) { _, new in height = new }
            })
        }
        .scrollBounceBehavior(.basedOnSize)
        .pultBackground()
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
    }

    private func row(_ symbol: String, _ title: String, _ sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 18) {
                Image(systemName: symbol).font(.system(size: 22)).foregroundStyle(Stil.accent).frame(width: 30)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                    Text(sub).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
