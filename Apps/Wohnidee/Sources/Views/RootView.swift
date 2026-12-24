import SwiftUI
import SwiftData
import PhotoCore

/// Was vor der Kamera gewählt wurde.
struct ScanRequest: Identifiable {
    let id = UUID()
    var tool: Tool = .room
    var style: Style?
    /// Budget in Euro, 0 = frei.
    var budget: Int = Budget.medium.rawValue
    var swapItem = ""
    /// Stil aus einem Vorbild-Foto übernehmen (zweites Foto).
    var styleFromPhoto = false
    /// Raumart, wenn der Nutzer sie vorgibt; sonst erkennt sie die Auswertung.
    var kind: String?
    var wish = ""
    /// Schon vorhandenes Foto (anderer Stil für denselben Raum): keine neue Aufnahme nötig.
    var photo: UIImage?
    /// Stellprobe des vorhandenen Raums; gilt für den neuen Vorschlag weiter.
    var layoutData: Data?
}

/// Öffnet die Auswahl vor der Kamera; mit `room` für einen anderen Stil mit demselben Foto.
struct ChooseRequest: Identifiable {
    let id = UUID()
    var room: SavedRoom?
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRoom.createdAt, order: .reverse) private var rooms: [SavedRoom]
    @State private var tab = "ideas"
    @State private var choosing: ChooseRequest?
    /// Gewählt, aber die Auswahl ist noch nicht ganz geschlossen.
    @State private var chosen: ScanRequest?
    @State private var scan: ScanRequest?
    @State private var openRoom: SavedRoom?
    @State private var addsManualRoom = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "ideas", title: T("tab.ideas"), systemImage: "house") {
                    IdeasView(rooms: rooms, onNew: chooseNew, onManual: { addsManualRoom = true }, onOpen: open)
                },
                ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "square.grid.2x2") {
                    RoomsView(rooms: rooms, openRoom: $openRoom, onNew: chooseNew, onManual: { addsManualRoom = true },
                              onRestyle: { choosing = ChooseRequest(room: $0) }, onDelete: delete)
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "flag") {
                    PlanTab(rooms: rooms, onOpen: open, onNew: chooseNew)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen(rooms: rooms, onDeleteAll: deleteAll)
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: chooseNew
        )
        .badgeCelebration(store: badges)
        .sheet(item: $choosing, onDismiss: startChosen) { choice in
            StylePickerView(room: choice.room) { request in
                chosen = request
                choosing = nil
            }
        }
        .sheet(isPresented: $addsManualRoom) {
            ManualRoomSheet { room in
                context.insert(room)
                try? context.save()
                open(room)
            }
        }
        .fullScreenCover(item: $scan) { request in
            ScanFlowView<InteriorProposal, AnyView>(
                config: AppRecipe.scanConfig(request),
                presetImages: request.photo.map { [$0] } ?? [],
                countsAsScan: { $0.isUsable },
                onClose: { scan = nil }
            ) { result in
                AnyView(resultView(result, request))
            }
        }
        .reviewPrompt(core: core, isBusy: scan != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Bildschirmfoto „Ergebnis“ (-shotScan YES): direkt zum Beispiel-Ergebnis, ohne Stil-Auswahl davor.
            if Self.isScreenshotRun {
                scan = ScanRequest(style: .japandi)
            } else {
                chooseNew()
            }
        }
        .onChange(of: rooms.count) { _, _ in Achievements.evaluate(rooms: rooms, badges: badges) }
        .task { prepareScreenshotRun() }
    }

    private func resultView(_ result: ScanResult<InteriorProposal>, _ request: ScanRequest) -> some View {
        ProposalView(
            photo: Self.storePhoto(result.isDemo) ?? result.image, proposal: result.output, isDemo: result.isDemo && !Self.isScreenshotRun,
            request: request,
            onRetake: result.retake,
            onCorrect: result.canReanalyze && !result.isDemo ? result.reanalyze : nil,
            onSave: { room in
                result.close()
                open(room)
            }
        )
    }

    // MARK: Wege

    private func chooseNew() { choosing = ChooseRequest() }

    private func startChosen() {
        guard let chosen else { return }
        scan = chosen
        self.chosen = nil
    }

    private func open(_ room: SavedRoom) {
        tab = "rooms"
        openRoom = room
    }

    /// Erst die Raum-Ansicht schließen, dann löschen: Eine offene Ansicht darf keinen gelöschten Raum mehr lesen.
    private func delete(_ room: SavedRoom) {
        openRoom = nil
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            context.delete(room)
            try? context.save()
        }
    }

    private func deleteAll() {
        openRoom = nil
        for room in rooms { context.delete(room) }
        try? context.save()
        badges.reset()
        AppLanguage.select("")
    }

    // MARK: Bildschirmfotos

    /// Nur für automatische Bildschirmfotos: `-startTab rooms|plan|profile` öffnet einen Reiter, `-seedDemo YES` legt drei
    /// Beispielräume an (nur wenn noch keine da sind), `-shotOpen raum` öffnet den ersten davon
    /// (`farbe`, `stellprobe`, `schritt` zusätzlich das jeweilige Blatt, siehe `RoomDetailView`).
    private func prepareScreenshotRun() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), ["ideas", "rooms", "plan", "profile"].contains(start) { tab = start }
        if defaults.bool(forKey: "seedDemo"), rooms.isEmpty { seedRooms() }
        if defaults.bool(forKey: "shotManual") { addsManualRoom = true }
        guard let shot = defaults.string(forKey: "shotOpen"), !shot.isEmpty else { return }
        let all = (try? context.fetch(FetchDescriptor<SavedRoom>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        if let room = all.first(where: { $0.previewPhoto != nil }) ?? all.first { open(room) }
    }

    private func seedRooms() {
        guard let proposal = DemoProposal.proposal else { return }
        // Letzter Wert: Preisfaktor je Beispielraum, damit nicht alle Räume dieselbe Spanne zeigen.
        let samples: [(String, Style, Int, Set<Int>, Double, Double)] = [
            (T("demo.room.1"), .japandi, 800, [0, 1], 0, 1.0),
            (T("demo.room.2"), .scandinavian, 500, [], 2, 0.6),
            (T("demo.room.3"), .minimal, 300, [0], 5, 0.35)
        ]
        for (position, sample) in samples.enumerated() {
            let (name, style, budget, done, daysAgo, factor) = sample
            var scaled = proposal
            scaled.changes = proposal.changes.enumerated().map { index, change in
                var c = change
                c.priceMin = Int((Double(change.priceMin) * factor / 10).rounded()) * 10
                c.priceMax = Int((Double(change.priceMax) * factor / 10).rounded()) * 10
                if done.contains(index), c.isPurchase {
                    c.bought = true
                    c.paid = c.high - 5
                }
                return c
            }
            let room = SavedRoom(name: name, tool: .room, style: style, budget: budget, photo: nil, proposal: scaled)
            room.done = done
            room.createdAt = Date().addingTimeInterval(-86_400 * (daysAgo + 1))
            room.editedAt = Date().addingTimeInterval(-86_400 * daysAgo)
            if position == 0 { Self.fillShowcase(room) }
            context.insert(room)
        }
        try? context.save()
    }

    /// Erster Beispielraum mit gezeichnetem Foto, echter Farbprobe und Stellprobe.
    private static func fillShowcase(_ room: SavedRoom) {
        if let image = UIImage(named: "DemoBefore") {
            let draft = PaintDraft(hex: "#9DAA8F", name: room.proposal?.palette.first { $0.hex == "#9DAA8F" }?.name ?? "",
                                   points: [PaintPoint(x: 0.36, y: 0.09), PaintPoint(x: 0.2, y: 0.62)])
            room.photo = image.jpegData(compressionQuality: 0.85)
            room.paint = draft
            if let pixels = PixelImage(image, maxSide: 900) {
                room.previewPhoto = WallPaint.preview(of: pixels, draft: draft)?.uiImage?.jpegData(compressionQuality: 0.85)
            }
        }
        var plan = RoomPlan()
        plan.add(.window)
        plan.add(.door)
        let pieces: [(PlanKind, Int, Int)] = [(.rug, 200, 190), (.sofa, 200, 55), (.coffee, 200, 170), (.armchair, 60, 200), (.shelf, 350, 420)]
        for (kind, x, y) in pieces {
            let id = plan.add(kind)
            plan.move(id, x: x, y: y)
        }
        if let door = plan.items.first(where: { $0.kind == .door }) { plan.move(door.id, x: 90, y: plan.length) }
        room.layout = plan
    }

    /// Automatische Store-Bildschirmfotos (`-shotScan YES`): ein eigenes gezeichnetes Beispiel-Wohnzimmer statt des
    /// leeren Simulator-Kamerabilds, ohne Demo-Etikett (die echte App zeigt das Foto des Nutzers und kein Etikett).
    private static var isScreenshotRun: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    private static func storePhoto(_ isDemo: Bool) -> UIImage? {
        guard isDemo, isScreenshotRun else { return nil }
        return UIImage(named: "DemoBefore")
    }
}
