import SwiftUI
import SwiftData
import PhotoCore

/// Was vor der Kamera gewählt wurde.
struct ScanRequest: Identifiable {
    let id = UUID()
    var tool: Tool
    var style: Style?
    var budget: Budget
    var swapItem: String
    /// Stil aus einem Inspirationsfoto übernehmen (zweites Foto, Video-Nachprüfung Empfehlung 3).
    var styleFromPhoto = false
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRoom.createdAt, order: .reverse) private var rooms: [SavedRoom]
    @State private var tab = "ideas"
    /// Werkzeug, für das gerade Stil und Budget gewählt werden.
    @State private var choosing: Tool?
    @State private var scan: ScanRequest?
    @State private var openRoom: SavedRoom?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "ideas", title: T("tab.ideas"), systemImage: "lightbulb") {
                    IdeasView(rooms: rooms, onTool: { choosing = $0 }, onOpen: open)
                },
                ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "square.grid.2x2") {
                    RoomsView(rooms: rooms, openRoom: $openRoom, onNew: { choosing = .room })
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "flag") {
                    PlanTab(rooms: rooms, onOpen: open, onNew: { choosing = .room })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { choosing = .room }
        )
        .badgeCelebration(store: badges)
        .sheet(item: $choosing) { tool in
            StylePickerView(tool: tool) { request in
                choosing = nil
                scan = request
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(item: $scan) { request in
            ScanFlowView<InteriorProposal, AnyView>(
                config: AppRecipe.scanConfig(tool: request.tool, style: request.style, budget: request.budget, swapItem: request.swapItem, styleFromPhoto: request.styleFromPhoto),
                countsAsScan: { $0.isUsable },
                onClose: { scan = nil }
            ) { result in
                AnyView(ProposalView(
                    photo: Self.storePhoto(result.isDemo) ?? result.image, proposal: result.output, isDemo: result.isDemo && !Self.isScreenshotRun, request: request,
                    onRetake: result.retake,
                    onSave: { room in
                        result.close()
                        Achievements.evaluate(rooms: rooms, badges: badges)
                        open(room)
                    }
                ))
            }
        }
        .reviewPrompt(core: core, isBusy: scan != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Bildschirmfoto „Ergebnis“ (-shotScan YES): direkt zum Beispiel-Ergebnis, ohne Stil-Auswahl davor.
            if UserDefaults.standard.bool(forKey: "shotScan") {
                scan = ScanRequest(tool: .room, style: .japandi, budget: .medium, swapItem: "")
            } else {
                choosing = .room
            }
        }
        .onChange(of: rooms.count) { _, _ in Achievements.evaluate(rooms: rooms, badges: badges) }
        .task { prepareScreenshotRun() }
    }

    /// Nur für automatische Bildschirmfotos: `-startTab rooms|plan|profile` öffnet einen Reiter,
    /// `-seedDemo YES` legt drei Beispielräume aus `DemoProposal.json` an (nur wenn noch keine Räume da sind).
    private func prepareScreenshotRun() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), ["ideas", "rooms", "plan", "profile"].contains(start) { tab = start }
        guard defaults.bool(forKey: "seedDemo"), rooms.isEmpty,
              let url = Bundle.main.url(forResource: "DemoProposal", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let proposal = try? JSONDecoder().decode(InteriorProposal.self, from: data) else { return }
        // Letzter Wert: Preisfaktor je Beispielraum, damit nicht alle Räume dieselbe Spanne zeigen (Blindtest 5).
        let samples: [(String, Style, Int, Set<Int>, Double, Double)] = [
            (T("demo.room.1"), .japandi, 800, [0, 1], 0, 1.0),
            (T("demo.room.2"), .scandinavian, 500, [], 2, 0.6),
            (T("demo.room.3"), .minimal, 300, [0], 5, 0.35)
        ]
        for (name, style, budget, done, daysAgo, factor) in samples {
            var scaled = proposal
            scaled.changes = proposal.changes.map { change in
                var c = change
                c.priceMin = Int((Double(change.priceMin) * factor / 10).rounded()) * 10
                c.priceMax = Int((Double(change.priceMax) * factor / 10).rounded()) * 10
                return c
            }
            let room = SavedRoom(name: name, tool: .room, style: style, budget: budget, photo: nil, proposal: scaled)
            room.done = done
            room.createdAt = Date().addingTimeInterval(-86_400 * (daysAgo + 1))
            room.editedAt = Date().addingTimeInterval(-86_400 * daysAgo)
            context.insert(room)
        }
        try? context.save()
    }

    /// Automatische Store-Bildschirmfotos (`-shotScan YES`): ein eigenes gezeichnetes Beispiel-Wohnzimmer statt des
    /// leeren Simulator-Kamerabilds, ohne Demo-Etikett (die echte App zeigt das Foto des Nutzers und kein Etikett).
    private static var isScreenshotRun: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    private static func storePhoto(_ isDemo: Bool) -> UIImage? {
        guard isDemo, isScreenshotRun else { return nil }
        return UIImage(named: "DemoRoom")
    }

    private func open(_ room: SavedRoom) {
        tab = "rooms"
        openRoom = room
    }
}
