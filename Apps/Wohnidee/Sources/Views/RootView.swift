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
    /// Was so bleiben soll, wie es ist.
    var keeps: Set<Keep> = []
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

/// Wann nach dem ersten Vorschlag das Angebot erscheint. Der Kern tut das nur für Apps mit Plan-Seite, darum hier.
enum ErstesAngebot {
    /// Derselbe Merker wie im Kern; „Alle Daten löschen“ entfernt ihn mit.
    static let key = "core.firstOfferShown"

    static func isDue(sawOwnResult: Bool, hasAccess: Bool, isShown: Bool, isScreenshot: Bool) -> Bool {
        sawOwnResult && !hasAccess && !isShown && !isScreenshot
    }
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRoom.createdAt, order: .reverse) private var allRooms: [SavedRoom]
    /// Der Vorschlag, der gerade offen ist: schon gesichert, aber noch nicht bestätigt.
    @State private var entwurf = VorschlagEntwurf()
    @State private var tab = "ideas"
    @State private var choosing: ChooseRequest?
    /// Gewählt, aber die Auswahl ist noch nicht ganz geschlossen.
    @State private var chosen: ScanRequest?
    @State private var scan: ScanRequest?
    @State private var openRoom: SavedRoom?
    @State private var addsManualRoom = false
    /// Im offenen Analyse-Ablauf stand ein eigener, brauchbarer Vorschlag.
    @State private var sawOwnResult = false
    /// Nach dem Schließen des Ablaufs gleich wieder zur Auswahl vor der Kamera (neue Gestaltung).
    @State private var choosesAgain = false
    /// Nur bei automatischen Bildschirmfotos.
    @State private var waitsForShot = Bildlauf.waits

    /// Alle Räume ohne den gerade offenen Vorschlag.
    private var rooms: [SavedRoom] {
        guard let open = entwurf.room else { return allRooms }
        return allRooms.filter { $0.id != open.id }
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "ideas", title: T("tab.ideas"), systemImage: "house") {
                    IdeasView(rooms: rooms, onNew: chooseNew, onManual: { addsManualRoom = true }, onOpen: open, onToggle: toggle, onChange: saveChanges,
                              onProgressPhoto: { room, data, keepsSpots in
                                  room.updateProgress(photo: data, keepsSpots: keepsSpots)
                                  Speicher.sichern(context)
                              })
                },
                ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "square.grid.2x2") {
                    RoomsView(rooms: rooms, openRoom: $openRoom, onNew: chooseNew, onManual: { addsManualRoom = true },
                              onRestyle: { choosing = ChooseRequest(room: $0) }, onDelete: delete)
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "checklist") {
                    PlanTab(rooms: rooms, onOpen: open, onNew: chooseNew)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen(rooms: rooms, onDeleteAll: deleteAll)
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Jede Seite hat ihren eigenen einen Hauptknopf; ein zweiter Knopf in der Leiste entfällt.
            hidesScanButtonOn: ["ideas", "rooms", "plan", "profile"],
            // Der Hauptknopf steht in der Seite fest unten, also über der Leiste.
            reservesBarInStacks: true,
            onScan: chooseNew
        )
        .badgeCelebration(store: badges)
        .fullScreenCover(item: $choosing, onDismiss: startChosen) { choice in
            StylePickerView(room: choice.room) { request in
                chosen = request
                choosing = nil
            }
        }
        .sheet(isPresented: $addsManualRoom) {
            ManualRoomSheet(takenNames: rooms.map(\.name)) { room in
                context.insert(room)
                Speicher.sichern(context)
                open(room)
            }
        }
        .fullScreenCover(item: $scan, onDismiss: {
            entwurf.release()
            offerAfterFirstResult()
            if choosesAgain {
                choosesAgain = false
                chooseNew()
            }
        }) { request in
            ScanFlowView<InteriorProposal, AnyView>(
                config: AppRecipe.scanConfig(request),
                presetImages: request.photo.map { [$0] } ?? [],
                // Erst sichern, dann zählen: Ein Vorschlag, der nicht gesichert werden konnte, verbraucht nichts.
                countsAsScan: {
                    let proposal = $0.keeping(request.keeps)
                    return proposal.isUsable && (Self.isScreenshotRun || entwurf.keep(proposal, request: request, in: context))
                },
                onClose: { scan = nil }
            ) { result in
                AnyView(resultView(result, request).environment(\.theme, AppRecipe.theme))
            }
            // Auf dem schwarzen Grund der Kamera wäre der schwarze Knopf der App nicht zu sehen.
            .environment(\.theme, AppRecipe.cameraTheme)
        }
        .reviewPrompt(core: core, isBusy: scan != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Bildschirmfoto „Ergebnis“ (-shotScan YES): direkt zum Beispiel-Ergebnis, ohne Stil-Auswahl davor.
            if Self.isScreenshotRun {
                scan = ScanRequest(style: .japandi, budget: BeispielZimmer.budget, keeps: Self.shotKeeps)
            } else {
                chooseNew()
            }
        }
        .onChange(of: rooms.count) { _, _ in Achievements.evaluate(rooms: rooms, badges: badges) }
        .task { prepareScreenshotRun() }
        .overlay { if waitsForShot { Grundriss.bg.ignoresSafeArea() } }
        .onReceive(NotificationCenter.default.publisher(for: Bildlauf.ready)) { _ in waitsForShot = false }
        .task {
            // Kommt kein Blatt, bleibt das Foto trotzdem nicht leer.
            guard waitsForShot else { return }
            try? await Task.sleep(for: .seconds(6))
            waitsForShot = false
        }
    }

    private func resultView(_ result: ScanResult<InteriorProposal>, _ request: ScanRequest) -> some View {
        let proposal = Self.shotProposal(result.output.keeping(request.keeps))
        return ProposalView(
            photo: Self.storePhoto(result.isDemo) ?? result.image, proposal: proposal, isDemo: result.isDemo && !Self.isScreenshotRun,
            showsExampleGoal: result.isDemo,
            photoIsExample: Self.storePhoto(result.isDemo) != nil,
            request: request,
            onRetake: {
                // Ein unbrauchbares neues Ergebnis nimmt dem Nutzer den Vorschlag davor nicht weg.
                if proposal.isUsable { entwurf.discard(in: context) } else { entwurf.release() }
                result.retake()
            },
            onClose: {
                // Wie bei „Neues Foto“: Ein unbrauchbares Ergebnis löscht den Vorschlag davor nicht.
                if proposal.isUsable { entwurf.discard(in: context) } else { entwurf.release() }
                result.close()
            },
            onCorrect: result.canReanalyze && !result.isDemo ? result.reanalyze : nil,
            onSave: { paint, preview, adds in
                if entwurf.room == nil { _ = entwurf.keep(proposal, request: request, in: context) }
                entwurf.add(photo: result.image, in: context)
                guard let room = entwurf.finish(paint: paint, preview: preview, adds: adds, in: context) else { return false }
                result.close()
                open(room)
                return true
            },
            onChooseAgain: {
                entwurf.release()
                choosesAgain = true
                result.close()
            }
        )
        .onAppear {
            if !result.isDemo && proposal.isUsable { sawOwnResult = true }
            if !Self.isScreenshotRun { entwurf.add(photo: result.image, in: context) }
        }
    }

    // MARK: Wege

    private func chooseNew() { choosing = ChooseRequest() }

    private func startChosen() {
        guard let chosen else { return }
        scan = chosen
        self.chosen = nil
    }

    /// Einmal, gleich nach dem ersten eigenen Vorschlag: die Bezahlseite, jederzeit zu schließen.
    private func offerAfterFirstResult() {
        let defaults = UserDefaults.standard
        let isDue = ErstesAngebot.isDue(sawOwnResult: sawOwnResult, hasAccess: core.purchases.hasAccess,
                                        isShown: defaults.bool(forKey: ErstesAngebot.key), isScreenshot: Self.isScreenshotRun)
        sawOwnResult = false
        guard isDue else { return }
        defaults.set(true, forKey: ErstesAngebot.key)
        Task { @MainActor in
            // Warten, bis der Analyse-Ablauf ganz geschlossen ist.
            try? await Task.sleep(for: .seconds(1))
            // Wer inzwischen wieder fotografiert, wird nicht unterbrochen.
            if !core.purchases.hasAccess, scan == nil, choosing == nil { core.isPaywallPresented = true }
        }
    }

    private func toggle(_ room: SavedRoom, _ index: Int) {
        // Erledigter Schritt = gelungener Moment; die Bewertungsbitte kommt so erst nach echtem Fortschritt.
        if room.toggleStep(index) {
            Haptics.success()
            core.notePositiveMoment()
        }
        saveChanges()
    }

    private func saveChanges() {
        Speicher.sichern(context)
        Achievements.evaluate(rooms: rooms, badges: badges)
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
            Speicher.sichern(context)
        }
    }

    private func deleteAll() {
        openRoom = nil
        Task { @MainActor in
            // Wie beim einzelnen Raum: erst schließen, dann löschen.
            try? await Task.sleep(for: .milliseconds(600))
            AllesLoeschen.run(context: context, badges: badges, core: core)
        }
    }

    // MARK: Bildschirmfotos

    /// Nur für automatische Bildschirmfotos: `-startTab rooms|plan|profile` öffnet einen Reiter. `-seedDemo YES` legt zwei
    /// Beispielräume an, `-seedDone YES` einen fertigen Raum, `-seedEmpty YES` keinen; alle drei löschen vorher, was da ist, damit
    /// jedes Foto denselben Stand zeigt. `-shotOpen raum` öffnet den Raum (`farbe`, `stellprobe`, `schritt`, `erledigt` zusätzlich
    /// das jeweilige Blatt, siehe `RoomDetailView`), `-shotStart ansehen|bezahlt` ein Blatt der Startseite (`IdeasView`),
    /// `-shotPick YES` die Auswahl vor der Kamera. `-seedPaint YES` legt einen Raum von Hand ohne Streich-Schritt an: mit `-shotOpen farbliste`
    /// fragt die Farbprobe nach der Einkaufsliste, mit `-shotOpen bedarf` ist die Menge nur angenommen, ohne beides steht sie auf der Liste.
    private func prepareScreenshotRun() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), ["ideas", "rooms", "plan", "profile"].contains(start) { tab = start }
        let shot = defaults.string(forKey: "shotOpen") ?? ""
        if defaults.bool(forKey: "seedEmpty") { Seed.replace(with: [], in: context) }
        if defaults.bool(forKey: "seedDone") { Seed.replace(with: Seed.finished(), in: context) }
        #if DEBUG
        if let state = defaults.string(forKey: "seedStart") { Seed.replace(with: Seed.start(state), in: context) }
        #endif
        if defaults.bool(forKey: "seedPaint") { Seed.replace(with: Seed.ownWall(shot: shot), in: context) }
        if defaults.bool(forKey: "seedDemo") {
            Seed.replace(with: Seed.demo(showsColourTest: shot == "farbe"), in: context)
            // Zum Beispiel gehört ein genutzter Gratisvorschlag.
            if core.gate.freeScansUsed == 0 { core.gate.recordSuccessfulScan() }
        }
        if defaults.bool(forKey: "shotManual") { addsManualRoom = true }
        if defaults.bool(forKey: "shotPick") { chooseNew() }
        guard !shot.isEmpty else { return }
        let all = (try? context.fetch(FetchDescriptor<SavedRoom>())) ?? []
        if let room = all.max(by: { $0.lastWorkedAt < $1.lastWorkedAt }) { open(room) }
    }

    /// Automatische Store-Bildschirmfotos (`-shotScan YES`): ein Beispiel-Wohnzimmer (mit KI erzeugt, im Store als Beispiel beschriften) statt des
    /// leeren Simulator-Kamerabilds, ohne Demo-Etikett (die echte App zeigt das Foto des Nutzers und kein Etikett).
    private static var isScreenshotRun: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    private static func storePhoto(_ isDemo: Bool) -> UIImage? {
        guard isDemo, isScreenshotRun else { return nil }
        #if DEBUG
        return UIImage(named: "DemoBefore").map { ProblemFoto.photo($0) }
        #else
        return UIImage(named: "DemoBefore")
        #endif
    }

    /// `-shotProblem …`: dieselbe Seite ohne brauchbaren Vorschlag, nur beim Entwickeln.
    private static func shotProposal(_ real: InteriorProposal) -> InteriorProposal {
        #if DEBUG
        return isScreenshotRun ? ProblemFoto.proposal(real) : real
        #else
        return real
        #endif
    }

    private static var shotKeeps: Set<Keep> {
        #if DEBUG
        return ProblemFoto.problem == .keeps ? [.wall, .furniture] : []
        #else
        return []
        #endif
    }
}
