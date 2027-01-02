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
    @Environment(ClaimBook.self) private var claim
    @State private var tab = LastTab.id
    @State private var showScan = false
    /// Raum, für den gerade fotografiert wird.
    @State private var scanRoom: Room?
    @State private var homeRoom: Room?
    @State private var listRoom: Room?
    @State private var item: Item?
    @State private var filter: ItemFilter = .all
    @State private var showClaim = false
    /// Raum, dessen Sachen gerade übernommen wurden: Darüber liegt die Seite „Raum erfasst“.
    @State private var finished: Room?
    /// Nach einer gescheiterten Auswertung von Hand weiter: Das Blatt öffnet erst, wenn die Kamera zu ist.
    @State private var byHand = false
    @State private var handRoom: Room?
    /// Jede neue Aufnahme bekommt einen eigenen Ablauf, auch ohne das Fenster zu schließen.
    @State private var run = 0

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
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            scanRoom = nil
            finished = nil
            if byHand {
                byHand = false
                addByHand()
            }
        }) { scanCover }
        .reviewPrompt(core: core, isBusy: showScan)
        // Angetippte Garantie-Erinnerung öffnet ihre Sache, nach der Kamera, falls die gerade offen ist.
        .onChange(of: ReminderTap.shared.itemID, initial: true) { _, _ in openReminded() }
        .onChange(of: showScan) { _, open in if !open { openReminded() } }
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
                    HomeView(onScan: { startScan($0) }, onOpen: { homeRoom = $0 }, onItem: { item = $0 },
                             onCheckList: { openList(.check) }, onInsurance: { tab = "check" }, onClaim: openClaim)
                        .navigationDestination(item: $homeRoom) { room in
                            RoomDetailView(room: room, onScan: { startScan(room) })
                        }
                }
            },
            ShellTab(id: "rooms", title: T("tab.rooms"), systemImage: "list.bullet") {
                NavigationStack {
                    RoomsView(filter: $filter, onScan: { startScan($0) }, onOpen: { listRoom = $0 })
                        .navigationDestination(item: $listRoom) { room in
                            RoomDetailView(room: room, onScan: { startScan(room) })
                        }
                }
            },
            ShellTab(id: "check", title: T("tab.check"), systemImage: "doc.text") {
                NavigationStack {
                    CheckView(showClaim: $showClaim, onCheckList: { openList(.check) }, onValuables: { openList(.valuables) })
                }
            },
            ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                NavigationStack { ProfileScreen() }
            }
        ]
    }

    /// Kamera und Ergebnis, danach der eingerichtete Raum.
    @ViewBuilder private var scanCover: some View {
        if let finished {
            RoomDoneView(room: finished, hasNext: nextRoom != nil, onNext: {
                scanRoom = nextRoom
                run += 1
                withAnimation(.easeInOut(duration: 0.25)) { self.finished = nil }
            }, onHome: { showScan = false })
            .id(finished.id)
            .transition(.opacity)
        } else {
            scanFlow.id(run).transition(.opacity)
        }
    }

    /// Erster Raum ohne Sachen, in der Reihenfolge des Grundrisses.
    private var nextRoom: Room? { RoomSetup.firstEmpty(RoomSetup.all(context)) }

    private var scanFlow: some View {
        ScanFlowView<InventoryAnalysis, RoomResultView>(
            config: AppRecipe.scanConfig(room: scanRoom),
            countsAsScan: { $0.isUsable },
            fallback: ScanFallback(title: T("roomdetail.manual")) { _ in continueByHand() },
            onClose: { showScan = false }
        ) { scan in
            RoomResultView(
                images: ScreenshotSupport.shown(scan.images), analysis: ScreenshotSupport.shown(scan.output), isDemo: scan.isDemo, target: scanRoom,
                onRetake: scan.retake,
                onByHand: continueByHand,
                onDone: { room in
                    if let room { landed(room) } else { scan.close() }
                }
            )
        }
    }

    /// Kamera schließen; das Blatt für die Sache öffnet danach (`onDismiss`).
    private func continueByHand() {
        handRoom = scanRoom
        byHand = true
        showScan = false
    }

    /// Leere Sache im gewählten Raum, sonst im ersten; bleibt sie leer, verschwindet sie wieder (`ItemEditView.store`).
    private func addByHand() {
        let rooms = RoomSetup.all(context)
        let room = handRoom.flatMap { $0.isGone ? nil : $0 } ?? RoomSetup.firstEmpty(rooms) ?? rooms.first
        handRoom = nil
        guard let room else { return }
        let new = Item(name: "", category: .other)
        context.insert(new)
        new.room = room
        item = new
    }

    private func start() {
        let kinds = Household.chosenRooms(OnboardingStore.load())
        if ScreenshotSupport.isEmptyRun || ScreenshotSupport.isDemoRun {
            ScreenshotSupport.clear(context: context)
            claim.set(nil)
        }
        RoomSetup.ensureRooms(context: context, kinds: kinds)
        RoomSetup.translateNames(RoomSetup.all(context))
        if let start = ScreenshotSupport.startTab { tab = start }
        ScreenshotSupport.seedIfRequested(context: context)
        let rooms = RoomSetup.all(context)
        if UserDefaults.standard.bool(forKey: "openRoom") {
            let fullest = rooms.max { $0.items.count < $1.items.count }
            if tab == "rooms" { listRoom = fullest } else { homeRoom = fullest }
        }
        if UserDefaults.standard.bool(forKey: "shotDone") {
            finished = rooms.first { $0.kind == .living }
            showScan = finished != nil
        }
        if UserDefaults.standard.bool(forKey: "openItem") { item = rooms.flatMap(\.items).first { $0.hasReceipt } }
    }

    private func openReminded() {
        guard !showScan, let id = ReminderTap.shared.itemID else { return }
        ReminderTap.shared.itemID = nil
        if let found = RoomSetup.all(context).flatMap(\.items).first(where: { $0.id == id }) { item = found }
    }

    private func startScan(_ room: Room?) {
        scanRoom = room
        showScan = true
    }

    /// Nach dem Übernehmen: Die Sachen kommen in ihren Raum. Dahinter liegt schon der Grundriss.
    private func landed(_ room: Room) {
        homeRoom = nil
        listRoom = nil
        tab = "home"
        withAnimation(.easeInOut(duration: 0.25)) { finished = room }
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab rooms -openRoom YES -openItem YES -shotDone YES -seedEmpty YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["rooms": shotRooms ?? "living,kitchen,bedroom,office"]))
        UserDefaults.standard.set(45_000.0, forKey: Household.insuredKey)
        UserDefaults.standard.set(Date.now.addingTimeInterval(-5 * 86_400), forKey: BackupFile.lastBackupKey)
    }

    /// `-shotRooms living,kitchen`: andere Räume als im Beispiel, für ein sehr kleines oder großes Zuhause.
    nonisolated static var shotRooms: String? { UserDefaults.standard.string(forKey: "shotRooms") }

    /// `-shotNothing YES` (nur in Entwicklungs-Fassungen, zusammen mit `-shotScan YES`): Auf dem Foto war kein Hausrat zu erkennen.
    private static var showsNothing: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotNothing")
        #else
        return false
        #endif
    }

    /// `-shotFound one|open|unsure|many|long|photos` (nur in Entwicklungs-Fassungen, zusammen mit `-shotScan YES`): andere Funde als im Beispiel.
    private static var shotFound: String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotFound")
        #else
        return nil
        #endif
    }

    /// `-shotSheet details` (nur in Entwicklungs-Fassungen, mit `-lookVariant bold`): Blatt zu einer Sache gleich offen.
    static var shotSheet: String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotSheet")
        #else
        return nil
        #endif
    }

    /// Das Beispiel-Ergebnis, abgewandelt für die Sonderfälle der Ergebnis-Seite.
    static func varied(_ found: InventoryAnalysis, as kind: String) -> InventoryAnalysis {
        var out = found
        switch kind {
        case "one":
            out.items = Array(found.items.prefix(1))
        case "open":
            // Nichts ist sicher erkannt, also auch nichts vorab ausgewählt.
            for index in out.items.indices where out.items[index].confidence == "high" { out.items[index].confidence = "medium" }
        case "unsure":
            for index in out.items.indices { out.items[index].confidence = "low" }
        case "many":
            // 25 Sachen, so viele wie die Auswertung höchstens nennt, gleichmäßig über das Foto verteilt.
            guard !found.items.isEmpty else { return found }
            out.items = (0..<25).map { number in
                var entry: DetectedItem = found.items[number % found.items.count]
                entry.spotX = 80 + (number % 5) * 200
                entry.spotY = 100 + (number / 5) * 190
                return entry
            }
        case "long":
            let names = ["Geschirrspülmaschinenbesteckkorb", "Hochleistungsstandmixer mit Glasbehälter und Zubehör", "Kaffeevollautomat mit Milchaufschäumer"]
            for index in out.items.indices where index < names.count { out.items[index].name = names[index] }
        case "photos":
            // Zweites Foto (`shown`): das Sofa noch einmal, aus der Nähe.
            for index in out.items.indices { out.items[index].spotPhoto = 1 }
            if var sofa = found.items.first {
                sofa.spotPhoto = 2
                sofa.spotX = 500
                sofa.spotY = 430
                out.items.append(sofa)
            }
        default:
            break
        }
        return out
    }

    static func shown(_ found: InventoryAnalysis) -> InventoryAnalysis {
        if let kind = shotFound { return varied(found, as: kind) }
        guard showsNothing else { return found }
        var empty = found
        empty.isHousehold = false
        empty.items = []
        empty.note = ""
        return empty
    }

    /// Dazu passt nur ein Bild ohne Sachen: ein Stück Wand aus dem Beispielzimmer.
    static func shown(_ taken: [UIImage]) -> [UIImage] {
        if shotFound == "photos", let first = taken.first {
            let near: UIImage? = Bundle.main.path(forResource: "demo-sofa", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
            return [first, near ?? first]
        }
        guard showsNothing, let room = file(), let wall = Photo.crop(room, spotX: 520, spotY: 290, share: 0.26).flatMap(UIImage.init(data:)) else {
            return taken
        }
        return [wall]
    }

    static var isEmptyRun: Bool { UserDefaults.standard.bool(forKey: "seedEmpty") }
    static var isDemoRun: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Vor jedem Beispiel: Was ein früherer Lauf hinterlassen hat, kommt weg, auch ohne neue Installation.
    static func clear(context: ModelContext) {
        for room in RoomSetup.all(context) { context.delete(room) }
        for item in (try? context.fetch(FetchDescriptor<Item>())) ?? [] { context.delete(item) }
        try? context.save()
        UserDefaults.standard.removeObject(forKey: RoomSetup.createdKey)
        UserDefaults.standard.removeObject(forKey: ChangeLog.key)
        guard isEmptyRun else { return }
        // Ein leerer Lauf nach einem Beispiel-Lauf zeigt sonst dessen Versicherungssumme und Sicherung.
        UserDefaults.standard.removeObject(forKey: Household.insuredKey)
        UserDefaults.standard.removeObject(forKey: BackupFile.lastBackupKey)
    }

    /// Beispielbild für ein Stück: Ausschnitt aus dem gezeichneten Zimmer.
    private static func picture(_ entry: DetectedItem) -> Data? {
        // Das Sofa steht schon in der Liste: wie im Leben mit einer eigenen, früheren Aufnahme.
        if UserDefaults.standard.bool(forKey: "shotTwin"), entry.piece == .sofa,
           let own = Bundle.main.path(forResource: "demo-sofa", ofType: "jpg").flatMap({ UIImage(contentsOfFile: $0) }) {
            return Photo.small(own)
        }
        guard let room = UIImage(named: "demo-scan") ?? file(), let x = entry.spotX, let y = entry.spotY else { return nil }
        return Photo.crop(room, spotX: x, spotY: y, share: entry.photoShare, wide: true)
    }

    private static func file() -> UIImage? {
        Bundle.main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    static func seedIfRequested(context: ModelContext) {
        guard isDemoRun, let demo = DemoInventory.analysis() else { return }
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
        // Das Beispiel-Ergebnis zeigt dieselben Sachen: Für sein Bild ist das Wohnzimmer noch leer, mit `-shotTwin YES` steht das Sofa schon da.
        let defaults = UserDefaults.standard
        let listed = !defaults.bool(forKey: "shotScan") ? demo.items.count : (defaults.bool(forKey: "shotTwin") ? 1 : 0)
        for (index, detected) in demo.items.prefix(listed).enumerated() {
            let item = Item(detected: detected, photo: picture(detected))
            if index == 0 {
                item.setReceiptTotal(1_290)
                item.purchaseDate = monthsAgo(30)
                item.receipt = DemoArt.receipt(seed: 1)
            }
            if index == 1 {
                item.setReceiptTotal(849)
                item.purchaseDate = monthsAgo(14)
                item.serial = "SN-55X-0042"
                item.receipt = DemoArt.receipt(seed: 2)
            }
            context.insert(item)
            item.room = living
        }

        if let only = shotRooms, !only.contains("office") || !only.contains("bedroom") {
            try? context.save()
            return
        }

        // Arbeitszimmer: von Hand eingetragen, eigener Neuwert.
        let office = room(.office)
        office.lastScanAt = calendar.date(byAdding: .day, value: -1, to: .now)
        let laptop = Item(name: T("demo.laptop"), category: .electronics)
        laptop.brandModel = "Notebook 14\""
        laptop.ownNewValue = 1_199
        laptop.purchasePrice = 1_249
        laptop.purchaseDate = monthsAgo(8)
        laptop.shapeRaw = Furniture.laptop.rawValue
        context.insert(laptop)
        laptop.room = office
        let desk = Item(name: T("demo.desk"), category: .furniture)
        desk.aiLow = 300
        desk.aiHigh = 650
        desk.shapeRaw = Furniture.desk.rawValue
        desk.aiConfidence = "medium"
        context.insert(desk)
        desk.room = office

        // Schlafzimmer: Bett, Kommode und ein Ring als Wertsache, ohne Beleg.
        let bedroom = room(.bedroom)
        let bed = Item(name: T("demo.bed"), category: .furniture)
        bed.aiLow = 700
        bed.aiHigh = 1_200
        bed.aiConfidence = "high"
        bed.shapeRaw = Furniture.bed.rawValue
        context.insert(bed)
        bed.room = bedroom
        let dresser = Item(name: T("demo.dresser"), category: .furniture)
        dresser.aiLow = 500
        dresser.aiHigh = 950
        dresser.aiConfidence = "medium"
        dresser.shapeRaw = Furniture.dresser.rawValue
        context.insert(dresser)
        dresser.room = bedroom
        let ring = Item(name: T("demo.ring"), category: .jewelryWatches)
        ring.aiLow = 600
        ring.aiHigh = 1_400
        ring.aiConfidence = "low"
        ring.aiValuable = true
        ring.shapeRaw = Furniture.jewelry.rawValue
        context.insert(ring)
        ring.room = bedroom

        try? context.save()
    }
}

/// Die mitgelieferte Beispiel-Auswertung in der gewählten Sprache (Vorführ-Betrieb und Bildschirmfotos).
/// Zahlen und Orte stehen in `DemoInventory.json`, Namen und Begründungen in den Sprachdateien (`demo.item.1` und so weiter).
enum DemoInventory {
    /// Begründungen der Beispiel-Sachen; daran sind sie in der Liste zu erkennen.
    static var reasons: Set<String> { Set((1...7).map { T("demo.reason.\($0)") }) }

    static func raw() -> InventoryAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoInventory", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(InventoryAnalysis.self, from: data)
    }

    static func analysis() -> InventoryAnalysis? {
        guard var out = raw() else { return nil }
        for index in out.items.indices {
            out.items[index].name = T("demo.item.\(index + 1)")
            out.items[index].reason = T("demo.reason.\(index + 1)")
            if !out.items[index].serialHint.isEmpty { out.items[index].serialHint = T("demo.serial") }
        }
        out.missedHint = T("demo.missed")
        return out
    }

    /// Als Antwort für den Kern, im selben Format wie vom Dienst.
    static func data() -> Data? { analysis().flatMap { try? JSONEncoder().encode($0) } }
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
