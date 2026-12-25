import SwiftUI
import SwiftData
import PhotoCore

/// Merkt sich den offenen Bereich, damit ein Sprachwechsel nicht auf die erste Seite zurückspringt.
@MainActor
enum LastTab {
    static var id = "home"
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var tab = LastTab.id
    @State private var showScan = false
    /// Raum, für den gerade fotografiert wird.
    @State private var scanRoom: Room?
    @State private var homeRoom: Room?
    @State private var listRoom: Room?
    @State private var item: Item?
    @State private var filter: ItemFilter = .all
    @State private var showClaim = false
    /// Raum, dessen neue Sachen im Grundriss einmal hereinkommen.
    @State private var fresh: UUID?

    var body: some View {
        TabShell(
            tabs: tabs,
            selection: $tab,
            scanLabel: T("scan.button"),
            // Jede Seite hat ihren eigenen Hauptknopf; ein schwebender dazu wäre doppelt.
            hidesScanButtonOn: ["home", "rooms", "check", "profile"],
            // Die Hauptknöpfe stehen in den Seiten fest unten, also über der Leiste.
            reservesBarInStacks: true,
            onScan: { startScan(nil) }
        )
        .onAppear(perform: start)
        .onChange(of: tab) { _, new in LastTab.id = new }
        .sheet(item: $item) { item in ItemPager(items: [item], start: item) }
        .fullScreenCover(isPresented: $showScan, onDismiss: { scanRoom = nil }) { scanFlow }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Kein Raum vorgegeben: Das Ergebnis ordnet den Raum nach dem Foto zu.
            startScan(nil)
        }
    }

    private var tabs: [ShellTab] {
        [
            ShellTab(id: "home", title: T("tab.home"), systemImage: "square.split.bottomrightquarter") {
                NavigationStack {
                    HomeView(fresh: fresh, onScan: { startScan($0) }, onOpen: { homeRoom = $0 }, onItem: { item = $0 },
                             onCheckList: { openList(.check) }, onInsurance: { tab = "check" }, onClaim: openClaim)
                        .navigationDestination(item: $homeRoom) { room in
                            RoomDetailView(room: room, onScan: { startScan(room) })
                        }
                }
            },
            ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "list.bullet") {
                NavigationStack {
                    RoomsView(filter: $filter, onOpen: { listRoom = $0 })
                        .navigationDestination(item: $listRoom) { room in
                            RoomDetailView(room: room, onScan: { startScan(room) })
                        }
                }
            },
            ShellTab(id: "check", title: T("tab.check"), systemImage: "doc.text") {
                NavigationStack { CheckView(showClaim: $showClaim, onValuables: { openList(.valuables) }) }
            },
            ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                NavigationStack { ProfileScreen() }
            }
        ]
    }

    private var scanFlow: some View {
        ScanFlowView<InventoryAnalysis, RoomResultView>(
            config: AppRecipe.scanConfig(room: scanRoom),
            countsAsScan: { $0.isUsable },
            onClose: { showScan = false }
        ) { scan in
            RoomResultView(
                images: scan.images, analysis: scan.output, isDemo: scan.isDemo, target: scanRoom,
                onRetake: scan.retake,
                onDone: { room in
                    scan.close()
                    if let room { landed(room) }
                }
            )
        }
    }

    private func start() {
        let kinds = Household.chosenRooms(OnboardingStore.load())
        if ScreenshotSupport.isEmptyRun { ScreenshotSupport.clear(context: context) }
        RoomSetup.ensureRooms(context: context, kinds: kinds)
        RoomSetup.translateNames(RoomSetup.all(context))
        if let start = ScreenshotSupport.startTab { tab = start }
        ScreenshotSupport.seedIfRequested(context: context)
        let rooms = RoomSetup.all(context)
        if UserDefaults.standard.bool(forKey: "openRoom") {
            let fullest = rooms.max { $0.items.count < $1.items.count }
            if tab == "rooms" { listRoom = fullest } else { homeRoom = fullest }
        }
        if UserDefaults.standard.bool(forKey: "openItem") { item = rooms.flatMap(\.items).first { $0.hasReceipt } }
    }

    private func startScan(_ room: Room?) {
        scanRoom = room
        showScan = true
    }

    /// Nach dem Übernehmen zurück zum Grundriss: Dort kommen die neuen Sachen in ihren Raum.
    private func landed(_ room: Room) {
        homeRoom = nil
        listRoom = nil
        tab = "home"
        fresh = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { fresh = room.id }
    }

    private func openList(_ filter: ItemFilter) {
        self.filter = filter
        listRoom = nil
        tab = "rooms"
    }

    private func openClaim() {
        tab = "check"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { showClaim = true }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab rooms -openRoom YES -openItem YES -seedEmpty YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["rooms": "living,kitchen,bedroom,office"]))
        UserDefaults.standard.set(45_000.0, forKey: Household.insuredKey)
    }

    static func demoAnalysis() -> InventoryAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoInventory", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(InventoryAnalysis.self, from: data)
    }

    static var isEmptyRun: Bool { UserDefaults.standard.bool(forKey: "seedEmpty") }

    static func clear(context: ModelContext) {
        for room in RoomSetup.all(context) { context.delete(room) }
        try? context.save()
        UserDefaults.standard.removeObject(forKey: RoomSetup.createdKey)
    }

    /// Beispielbild für ein Stück: Ausschnitt aus dem gezeichneten Zimmer.
    private static func picture(_ entry: DetectedItem) -> Data? {
        guard let room = UIImage(named: "demo-scan") ?? file(), let x = entry.spotX, let y = entry.spotY else { return nil }
        return Photo.crop(room, spotX: x, spotY: y)
    }

    private static func file() -> UIImage? {
        Bundle.main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Item>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        let rooms = (try? context.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
        func room(_ kind: RoomKind) -> Room {
            if let found = rooms.first(where: { $0.kind == kind }) { return found }
            let new = Room(kind: kind)
            context.insert(new)
            return new
        }
        let calendar = Calendar.current
        func monthsAgo(_ months: Int) -> Date { calendar.date(byAdding: .month, value: -months, to: .now) ?? .now }

        // Wohnzimmer: Liste aus dem Beispiel-Ergebnis, zwei Stücke mit Beleg.
        let living = room(.living)
        living.lastScanAt = calendar.date(byAdding: .day, value: -2, to: .now)
        if let data = file().flatMap({ Photo.small($0) }) {
            let overview = RoomPhoto(data: data)
            context.insert(overview)
            overview.room = living
        }
        for (index, detected) in demo.items.enumerated() {
            let item = Item(detected: detected, photo: picture(detected))
            if index == 0 {
                item.purchasePrice = 1_290
                item.purchaseDate = monthsAgo(30)
                item.receipt = DemoArt.receipt(seed: 1)
            }
            if index == 1 {
                item.purchasePrice = 849
                item.purchaseDate = monthsAgo(14)
                item.serial = "SN-55X-0042"
                item.receipt = DemoArt.receipt(seed: 2)
            }
            context.insert(item)
            item.room = living
        }

        // Arbeitszimmer: von Hand eingetragen, eigener Neuwert.
        let office = room(.office)
        office.lastScanAt = calendar.date(byAdding: .day, value: -1, to: .now)
        let laptop = Item(name: T("demo.laptop"), category: .electronics)
        laptop.brandModel = "Notebook 14\""
        laptop.ownNewValue = 1_199
        laptop.purchasePrice = 1_249
        laptop.purchaseDate = monthsAgo(8)
        context.insert(laptop)
        laptop.room = office
        let desk = Item(name: T("demo.desk"), category: .furniture)
        desk.aiLow = 380
        desk.aiHigh = 520
        desk.aiConfidence = "medium"
        context.insert(desk)
        desk.room = office

        // Schlafzimmer: Ring als Wertsache, ohne Beleg.
        let bedroom = room(.bedroom)
        let ring = Item(name: T("demo.ring"), category: .jewelryWatches)
        ring.aiLow = 600
        ring.aiHigh = 1_400
        ring.aiConfidence = "low"
        ring.aiValuable = true
        context.insert(ring)
        ring.room = bedroom

        try? context.save()
    }
}

/// Gezeichneter Beispiel-Beleg für Bildschirmfotos.
enum DemoArt {
    static func receipt(seed: Int) -> Data? {
        let size = CGSize(width: 360, height: 560)
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            UIColor(white: 0.97, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(white: 0.55, alpha: 1).setFill()
            for row in 0..<14 {
                let width = CGFloat(120 + ((row * 37 + seed * 13) % 180))
                ctx.fill(CGRect(x: 30, y: 50 + CGFloat(row) * 32, width: width, height: 9))
            }
            UIColor(white: 0.25, alpha: 1).setFill()
            ctx.fill(CGRect(x: 200, y: 500, width: 130, height: 16))
        }
        return image.jpegData(compressionQuality: 0.8)
    }
}
