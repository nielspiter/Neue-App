import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false
    /// Raum, für den gerade fotografiert wird.
    @State private var scanRoom: Room?
    @State private var openRoom: Room?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "house") {
                    HomeView(onScan: { startScan($0) }, onOpen: { open($0) }, onCheck: { tab = "check" })
                },
                ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "square.split.2x2") {
                    RoomsView(openRoom: $openRoom, onScan: { startScan($0) })
                },
                ShellTab(id: "check", title: T("tab.check"), systemImage: "shield.lefthalf.filled") {
                    CheckView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Kein schwebender Knopf über Inhalt: Übersicht und Räume haben „Raum erfassen“ oben in der Leiste,
            // der Raum selbst seinen eigenen Knopf; Versicherung und Profil brauchen keinen.
            hidesScanButtonOn: ["home", "rooms", "check", "profile"],
            onScan: { startScan(nil) }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            RoomSetup.ensureRooms(context: context, kinds: Household.chosenRooms(OnboardingStore.load()))
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if UserDefaults.standard.bool(forKey: "openRoom") {
                let all = (try? context.fetch(FetchDescriptor<Room>())) ?? []
                openRoom = all.max { $0.items.count < $1.items.count }
            }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: { scanRoom = nil }) {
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
                        if let room { open(room) }
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Kein Raum vorgegeben: Das Ergebnis ordnet den Raum nach dem Foto zu (sonst stand „Küche“ über einem Sofa).
            startScan(nil)
        }
    }

    private func startScan(_ room: Room?) {
        scanRoom = room
        showScan = true
    }

    private func open(_ room: Room) {
        tab = "rooms"
        openRoom = room
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab rooms -openRoom YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["rooms": "living,kitchen,bedroom,office", "insured": "45000"]))
        UserDefaults.standard.set(45_000.0, forKey: Household.insuredKey)
    }

    static func demoAnalysis() -> InventoryAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoInventory", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(InventoryAnalysis.self, from: data)
    }

    /// Freies Beispielfoto aus Resources/DemoPhotos (nur Beispiel und Bildschirmfotos), Herkunft in LIZENZEN.md dort.
    static func demoPhoto(_ name: String) -> Data? {
        let url = Bundle.main.url(forResource: name, withExtension: "jpg")
            ?? Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "DemoPhotos")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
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

        // Wohnzimmer: Liste aus dem Beispiel-Ergebnis zum echten Beispielfoto, zwei Stücke mit Beleg.
        // Wie in der App selbst bekommt jeder Eintrag aus dem Raumfoto dieses Foto.
        let roomPhoto = demoPhoto("demo-scan").flatMap(UIImage.init(data:)).flatMap { Photo.small($0) }
        let living = room(.living)
        living.lastScanAt = calendar.date(byAdding: .day, value: -2, to: .now)
        for (index, detected) in demo.items.enumerated() {
            let item = Item(detected: detected, photo: roomPhoto ?? DemoArt.item(detected.kind, seed: index))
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
        laptop.photo = demoPhoto("demo-schreibtisch") ?? DemoArt.item(.electronics, seed: 7)
        context.insert(laptop)
        laptop.room = office
        let desk = Item(name: T("demo.desk"), category: .furniture)
        desk.aiLow = 380
        desk.aiHigh = 520
        desk.aiConfidence = "medium"
        desk.photo = demoPhoto("demo-schreibtisch") ?? DemoArt.item(.furniture, seed: 8)
        context.insert(desk)
        desk.room = office
        let shelf = Item(name: T("demo.shelf"), category: .furniture)
        shelf.aiLow = 250
        shelf.aiHigh = 500
        shelf.aiConfidence = "medium"
        shelf.photo = demoPhoto("demo-regal") ?? DemoArt.item(.furniture, seed: 3)
        context.insert(shelf)
        shelf.room = office

        // Schlafzimmer: Ring als Wertsache, ohne Beleg.
        let bedroom = room(.bedroom)
        let ring = Item(name: T("demo.ring"), category: .jewelryWatches)
        ring.aiLow = 600
        ring.aiHigh = 1_400
        ring.aiConfidence = "low"
        ring.aiValuable = true
        ring.photo = demoPhoto("demo-ring") ?? DemoArt.item(.jewelryWatches, seed: 9)
        context.insert(ring)
        ring.room = bedroom
        let lamp = Item(name: T("demo.lamp"), category: .decor)
        lamp.purchasePrice = 89
        lamp.purchaseDate = monthsAgo(40)
        lamp.photo = demoPhoto("demo-stehlampe") ?? DemoArt.item(.decor, seed: 4)
        context.insert(lamp)
        lamp.room = bedroom

        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Room>())) ?? []
        Achievements.evaluate(rooms: all, badges: badges)
        badges.evaluate("checked", when: true)
        badges.justUnlocked = nil
    }
}

/// Gezeichnete Beispielbilder für Bildschirmfotos, damit keine echten Fotos nötig sind.
enum DemoArt {
    static func item(_ category: ItemCategory, seed: Int) -> Data? {
        let size = CGSize(width: 400, height: 400)
        let hues: [CGFloat] = [0.58, 0.08, 0.33, 0.75, 0.12, 0.5, 0.95, 0.62, 0.15, 0.45]
        let hue = hues[abs(seed) % hues.count]
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            UIColor(hue: hue, saturation: 0.18, brightness: 0.95, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let config = UIImage.SymbolConfiguration(pointSize: 190, weight: .regular)
            if let symbol = UIImage(systemName: category.symbol, withConfiguration: config)?
                .withTintColor(UIColor(hue: hue, saturation: 0.55, brightness: 0.45, alpha: 1), renderingMode: .alwaysOriginal) {
                let rect = CGRect(x: (size.width - symbol.size.width) / 2, y: (size.height - symbol.size.height) / 2,
                                  width: symbol.size.width, height: symbol.size.height)
                symbol.draw(in: rect)
            }
        }
        return image.jpegData(compressionQuality: 0.8)
    }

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
