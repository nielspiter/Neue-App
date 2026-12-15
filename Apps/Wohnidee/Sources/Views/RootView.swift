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
                    photo: result.image, proposal: result.output, isDemo: result.isDemo, request: request,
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
            choosing = .room
        }
        .onChange(of: rooms.count) { _, _ in Achievements.evaluate(rooms: rooms, badges: badges) }
    }

    private func open(_ room: SavedRoom) {
        tab = "rooms"
        openRoom = room
    }
}
