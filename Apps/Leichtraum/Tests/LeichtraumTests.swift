import XCTest
import PhotoCore
@testable import Leichtraum

final class LeichtraumTests: XCTestCase {
    private func load(_ name: String) throws -> DeclutterPlan {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(DeclutterPlan.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let plan = try load("DemoPlan")
        XCTAssertTrue(plan.isUsable)
        XCTAssertEqual(plan.space.kind, "bedroom")
        XCTAssertFalse(plan.space.hiddenNote.isEmpty)
        XCTAssertEqual(plan.items.count, 8)
        // Der Mensch entscheidet: zu Beginn ist nichts entschieden.
        XCTAssertTrue(plan.items.allSatisfy { $0.decision == nil })
        XCTAssertTrue(plan.items.contains { !$0.sure })
        // Die erste Aufgabe ist die kürzeste.
        XCTAssertEqual(plan.tasks.first?.minutesMax, plan.tasks.map(\.minutesMax).min())
        XCTAssertTrue(plan.tasks.allSatisfy { !$0.why.isEmpty })
    }

    func testAfterDemoHasChangesAndNoTasks() throws {
        let after = try load("DemoAfter")
        XCTAssertTrue(after.isUsable)
        XCTAssertTrue(after.tasks.isEmpty)
        XCTAssertEqual(after.changes.count, 3)
    }

    func testBadPhotoIsNotUsable() throws {
        let json = #"{"is_space":false,"photo_problem":"too_dark","space":{"name":"","kind":"other","summary":"Zu dunkel.","hidden_note":""},"zones":[],"tasks":[],"items":[],"changes":[],"storage_tip":"","encouragement":""}"#
        let plan = try JSONDecoder().decode(DeclutterPlan.self, from: Data(json.utf8))
        XCTAssertFalse(plan.isUsable)
        XCTAssertEqual(plan.photoProblem, "too_dark")
    }

    /// Neben „10 Minuten starten“ steht das Limit immer als „höchstens …“, in jeder Sprache mit eigenem Wort.
    func testLimitSaysAtMost() throws {
        XCTAssertEqual(TimeText.most(15), T("limit.most") + " " + TimeText.limit(15))
        XCTAssertTrue(TimeText.most(60).hasSuffix(T("limit.hour")))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let folder = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: folder), language)
            XCTAssertNotEqual(bundle.localizedString(forKey: "limit.most", value: nil, table: nil), "limit.most", language)
        }
    }

    // MARK: Geschaffte Zonen

    func testZoneIsGoneOnlyWhenAllItsTasksAreDone() {
        let zones = [Zone(name: "A"), Zone(name: "B"), Zone(name: "C")]
        var tasks = [PlanTask(title: "1", zone: "A", isDone: true), PlanTask(title: "2", zone: "A"), PlanTask(title: "3", zone: "B", isDone: true)]
        XCTAssertEqual(Tally.goneZones(zones: zones, tasks: tasks), ["B"])
        tasks[1].isDone = true
        // Alles erledigt: Auch die Zone ohne eigene Aufgabe ist geschafft.
        XCTAssertEqual(Tally.goneZones(zones: zones, tasks: tasks), ["A", "B", "C"])
        XCTAssertEqual(Tally.goneZones(zones: zones, tasks: []), [])
    }

    func testZoneOrderFollowsTasks() {
        let zones = [Zone(name: "A"), Zone(name: "B"), Zone(name: "C")]
        let tasks = [PlanTask(title: "1", zone: "B"), PlanTask(title: "2", zone: "A"), PlanTask(title: "3", zone: "B")]
        XCTAssertEqual(Tally.zoneOrder(zones: zones, tasks: tasks), ["B", "A", "C"])
    }

    /// Zeigt das Nachher-Foto eine schon abgehakte Aufgabe noch, wird sie wieder offen (sie ging früher verloren).
    func testAfterPhotoReopensTasks() {
        let tasks = [PlanTask(title: "1", zone: "A", isDone: true), PlanTask(title: "2", zone: "A", isDone: true)]
        let merged = Tally.merge(tasks, left: [PlanTask(title: "2", zone: "A"), PlanTask(title: "3", zone: "B")])
        XCTAssertEqual(merged.map(\.title), ["1", "2", "3"])
        XCTAssertEqual(merged.map(\.isDone), [true, false, false])
    }

    // MARK: Lage im Foto

    func testStackedZonesBecomeBandsWithoutGaps() {
        let zones = [Zone(name: "Boden", box: PhotoBox(left: 0, top: 0.63, width: 1, height: 0.37)),
                     Zone(name: "Regal", box: PhotoBox(left: 0, top: 0, width: 1, height: 0.33)),
                     Zone(name: "Stuhl", box: PhotoBox(left: 0, top: 0.34, width: 1, height: 0.29))]
        let layout = ZoneLayout.of(zones)
        guard case .bands(let bands) = layout else { return XCTFail("keine Streifen") }
        XCTAssertEqual(bands.map(\.zone), ["Regal", "Stuhl", "Boden"])
        XCTAssertEqual(bands.map(\.height).reduce(0, +), 1, accuracy: 0.0001)
        XCTAssertEqual(layout.place(of: "Regal"), .top)
        XCTAssertEqual(layout.place(of: "Stuhl"), .middle)
        XCTAssertEqual(layout.place(of: "Boden"), .bottom)
        XCTAssertEqual(layout.place(of: "Keller"), .unknown)
    }

    /// Im Beispiel folgen die Flächen den Gegenständen; das Regal ist die rechte Spalte.
    func testDemoZonesFollowTheThings() throws {
        for name in ["DemoPlan", "DemoPlan-en"] {
            let zones = try load(name).zones
            XCTAssertTrue(zones.allSatisfy { $0.outline != nil }, name)
            let layout = ZoneLayout.of(zones)
            guard case .boxes = layout else { return XCTFail("keine Flächen") }
            XCTAssertEqual(zones.map { layout.place(of: $0.name) }, [.bottom, .right, .left], name)
            let back = try JSONDecoder().decode([Zone].self, from: JSONEncoder().encode(zones))
            XCTAssertEqual(back.map(\.outline), zones.map(\.outline), name)
            XCTAssertEqual(back.map(\.label), zones.map(\.label), name)
            XCTAssertEqual(back.map(\.band), zones.map(\.band), name)
            // Auf „Heute“ und „Räume“ sind es gerade Streifen.
            guard case .bands(let bands) = ZoneLayout.of(zones.map(\.flat)) else { return XCTFail("keine Streifen") }
            XCTAssertEqual(bands.map(\.zone), [zones[1].name, zones[2].name, zones[0].name], name)
        }
    }

    /// Im Einstieg bleibt das Bett neben dem leeren Boden stehen, im nahen Ausschnitt verschwindet sein Rest.
    func testClosedFloorAlsoFillsTheCorner() throws {
        let zones = try load("DemoPlan").zones
        let floor = zones[0]
        XCTAssertNotEqual(floor.outline?.last, [0, 100])
        XCTAssertEqual(floor.closed.outline?.last, [0, 100])
        XCTAssertEqual(floor.closed.outline?.first, floor.outline?.first)
        XCTAssertEqual(zones[1].closed, zones[1], "reicht nicht bis zum unteren Rand")
    }

    /// Im Beispiel steht im nahen Ausschnitt das aufgeräumte Foto, davor nur noch das, was offen ist.
    @MainActor func testDoneZonesShowTheTidyPhoto() throws {
        for name in ["DemoPlan", "DemoPlan-en"] {
            let space = Space(plan: try load(name), photo: nil)
            XCTAssertNil(space.tidy(), "noch nichts geschafft")
            let chair = space.zones[2]
            space.tasks = space.tasks.map { var task = $0; task.isDone = task.zone != chair.name; return task }
            let tidy = try XCTUnwrap(space.tidy())
            XCTAssertEqual(tidy.open.map(\.name), [chair.name])
            XCTAssertEqual(tidy.open[0].outline, chair.keep)
            XCTAssertNotEqual(chair.keep, chair.outline)
            // Beide Fotos sind deckungsgleich: gleiches Format.
            let before = try XCTUnwrap(Demo.image(.cornerBefore))
            XCTAssertEqual(tidy.image.size.width / tidy.image.size.height, before.size.width / before.size.height, accuracy: 0.002)
            // Eigene Räume haben kein aufgeräumtes Foto.
            space.zones = space.zones.map { Zone(name: $0.name, box: $0.box) }
            XCTAssertNil(space.tidy())
        }
    }

    /// Eine Liste zeigt nur dann freie Dinge, wenn sich alle sauber freistellen lassen.
    func testListsShowOneKindOfPicture() async throws {
        let all = try load("DemoPlan").items
        let clean = all.filter { Cutouts.bundled($0) != nil }
        XCTAssertFalse(clean.isEmpty)
        let some = await Cutouts.allClean(clean.map { (item: $0, photo: nil) })
        XCTAssertTrue(some)
        let mixed = await Cutouts.allClean(all.map { (item: $0, photo: nil) })
        XCTAssertFalse(mixed)
    }

    /// Ablauf und leere Seiten: Der Boden ist aufgeräumt, Regal und Stuhl sind noch voll.
    @MainActor func testWelcomeShowsTheTidyFloor() throws {
        let tidy = try XCTUnwrap(Demo.floorDone)
        XCTAssertEqual(tidy.open.count, 2)
        // Mitte des Kartons und des grauen Pullovers: nichts davon bleibt stehen.
        let whole = CGRect(x: 0, y: 0, width: 100, height: 100)
        for point in [CGPoint(x: 74, y: 82), CGPoint(x: 36, y: 79.6)] {
            for zone in tidy.open {
                XCTAssertFalse(ZoneShape(zone: zone, whole: whole).path(in: whole).contains(point), zone.name)
            }
        }
    }

    /// Ist das Regal geschafft, endet der Streifen des Stuhls davor.
    func testStripLeavesOutDoneNeighbours() throws {
        let zones = try load("DemoPlan").zones
        XCTAssertNil(Tally.reach("Stuhl", zones: zones, gone: []))
        XCTAssertNil(Tally.reach("Stuhl", zones: zones, gone: ["Boden"]))
        let reach = try XCTUnwrap(Tally.reach("Stuhl", zones: zones, gone: ["Boden", "Regal"]))
        XCTAssertEqual(reach.left, 0, accuracy: 0.0001)
        XCTAssertEqual(reach.width, 0.69, accuracy: 0.0001)
    }

    /// Jedes Ding liegt mit seiner Mitte in der Fläche seiner Zone, sonst verschwände es mit der falschen.
    func testDemoItemsLieInTheirZone() throws {
        let plan = try load("DemoPlan")
        let whole = CGRect(x: 0, y: 0, width: 1000, height: 1000)
        for item in plan.items {
            let box = try XCTUnwrap(item.box)
            let middle = CGPoint(x: 1000 * (box.left + box.width / 2), y: 1000 * (box.top + box.height / 2))
            for zone in plan.zones {
                let isInside = ZoneShape(zone: zone, whole: whole).path(in: whole).contains(middle)
                XCTAssertEqual(isInside, zone.name == item.zone, "\(item.name) in \(zone.name)")
            }
        }
    }

    func testSignsStayInThePhoto() throws {
        let size = CGSize(width: 393, height: 480)
        let whole = CGRect(origin: .zero, size: size)
        for zone in try load("DemoPlan").zones {
            let spot = ZoneSpot.sign(zone, whole: whole, size: size)
            XCTAssertGreaterThanOrEqual(spot.x, 0)
            XCTAssertLessThanOrEqual(spot.x + spot.width, size.width)
            XCTAssertGreaterThanOrEqual(spot.width, ZoneSpot.room - 0.01)
            XCTAssertEqual(spot.isTrailing, zone.name == "Regal")
        }
    }

    /// In größter Schrift bekommt jedes Schild mehr Platz, außer zwei Schilder stünden dann übereinander.
    func testSignsGrowWithTheType() throws {
        let size = CGSize(width: 393, height: 480)
        let whole = CGRect(origin: .zero, size: size)
        XCTAssertGreaterThan(ZoneSpot.largeRoom(try load("DemoPlan").zones, whole: whole, size: size), ZoneSpot.room)
        let pair = [Zone(name: "L", box: PhotoBox(left: 0, top: 0, width: 0.5, height: 1)),
                    Zone(name: "R", box: PhotoBox(left: 0.5, top: 0, width: 0.5, height: 1))]
        XCTAssertEqual(ZoneSpot.largeRoom(pair, whole: whole, size: size), ZoneSpot.room)
    }

    func testBrokenOutlineIsIgnored() throws {
        let zone = try JSONDecoder().decode(Zone.self, from: Data(#"{"name":"A","outline":[[1,2],[3]],"label":[1]}"#.utf8))
        XCTAssertNil(zone.outline)
        XCTAssertNil(zone.label)
    }

    func testZonesSideBySideBecomeBoxes() {
        let left = Zone(name: "L", box: PhotoBox(left: 0, top: 0, width: 0.4, height: 1))
        let right = Zone(name: "R", box: PhotoBox(left: 0.5, top: 0.1, width: 0.5, height: 0.8))
        let layout = ZoneLayout.of([left, right])
        guard case .boxes(let placed) = layout else { return XCTFail("keine Rechtecke") }
        XCTAssertEqual(placed.count, 2)
        XCTAssertEqual(layout.place(of: "L"), .left)
        XCTAssertEqual(layout.place(of: "R"), .right)
    }

    /// Fehlt die Lage oder überlappen die Zonen, bleibt das ganze Foto stehen.
    func testUnknownOrOverlappingZonesShowWholePhoto() {
        let box = PhotoBox(left: 0, top: 0, width: 1, height: 0.6)
        XCTAssertEqual(ZoneLayout.of([Zone(name: "A", box: box), Zone(name: "B")]), .whole)
        XCTAssertEqual(ZoneLayout.of([Zone(name: "A", box: box), Zone(name: "B", box: PhotoBox(left: 0, top: 0.3, width: 1, height: 0.7))]), .whole)
        XCTAssertEqual(ZoneLayout.of([]), .whole)
        XCTAssertEqual(ZoneLayout.whole.place(of: "A"), .unknown)
    }

    func testOldZonesWithoutPlaceStillLoad() throws {
        let zone = try JSONDecoder().decode(Zone.self, from: Data(#"{"name":"A","note":""}"#.utf8))
        XCTAssertNil(zone.box)
        // Die KI schickt lauter Nullen, wenn sie den Ort nicht kennt.
        let empty = try JSONDecoder().decode(Zone.self, from: Data(#"{"name":"A","note":"","left":0,"top":0,"width":0,"height":0}"#.utf8))
        XCTAssertNil(empty.box)
    }

    func testPlaceSurvivesSaving() throws {
        let zone = Zone(name: "A", note: "n", box: PhotoBox(left: 0.1, top: 0.2, width: 0.3, height: 0.4))
        let back = try JSONDecoder().decode(Zone.self, from: JSONEncoder().encode(zone))
        let box = try XCTUnwrap(back.box)
        XCTAssertEqual(box.left, 0.1, accuracy: 0.0001)
        XCTAssertEqual(box.top, 0.2, accuracy: 0.0001)
        XCTAssertEqual(box.width, 0.3, accuracy: 0.0001)
        XCTAssertEqual(box.height, 0.4, accuracy: 0.0001)
    }

    func testTallPhotoIsCroppedInTheMiddle() {
        let crop = PhotoCrop(size: CGSize(width: 100, height: 300))
        XCTAssertEqual(crop.ratio, PhotoCrop.tallest, accuracy: 0.0001)
        XCTAssertEqual(crop.start * 2 + crop.share, 1, accuracy: 0.0001)
        let all = crop.visible(top: 0, height: 1)
        XCTAssertEqual(all.top, 0, accuracy: 0.0001)
        XCTAssertEqual(all.height, 1, accuracy: 0.0001)
        XCTAssertEqual(PhotoCrop(size: CGSize(width: 300, height: 200)).share, 1, accuracy: 0.0001)
    }

    func testFocusFillsTheFrame() {
        let frame = CGSize(width: 393, height: 230)
        for box in [PhotoBox(left: 0, top: 0, width: 0.1, height: 0.1), PhotoBox(left: 0.9, top: 0.9, width: 0.1, height: 0.1), PhotoBox(left: 0, top: 0, width: 1, height: 1)] {
            let crop = FocusCrop(photo: CGSize(width: 900, height: 1100), box: box, frame: frame)
            XCTAssertLessThanOrEqual(crop.offset.x, 0.01)
            XCTAssertLessThanOrEqual(crop.offset.y, 0.01)
            XCTAssertGreaterThanOrEqual(crop.offset.x + crop.size.width, frame.width - 0.01)
            XCTAssertGreaterThanOrEqual(crop.offset.y + crop.size.height, frame.height - 0.01)
        }
    }

    /// Das kleine Bild eines Dings füllt sein Quadrat und zeigt die Mitte des Dings.
    func testThumbFillsItsSquare() {
        let photo = CGSize(width: 800, height: 977)
        let boxes: [PhotoBox?] = [nil, PhotoBox(left: 0, top: 0, width: 0.05, height: 0.05), PhotoBox(left: 0.95, top: 0.95, width: 0.05, height: 0.05),
                                  PhotoBox(left: 0.3, top: 0.4, width: 0.1, height: 0.5)]
        for box in boxes {
            let crop = ThumbCrop(photo: photo, box: box, side: 56)
            XCTAssertLessThanOrEqual(crop.offset.x, 0.01)
            XCTAssertLessThanOrEqual(crop.offset.y, 0.01)
            XCTAssertGreaterThanOrEqual(crop.offset.x + crop.size.width, 55.99)
            XCTAssertGreaterThanOrEqual(crop.offset.y + crop.size.height, 55.99)
        }
        let middle = ThumbCrop(photo: photo, box: PhotoBox(left: 0.45, top: 0.45, width: 0.1, height: 0.1), side: 56)
        XCTAssertEqual(middle.offset.x + middle.size.width / 2, 28, accuracy: 0.01)
        XCTAssertEqual(middle.offset.y + middle.size.height / 2, 28, accuracy: 0.01)
    }

    /// Die Beispieldinge haben alle eine Lage, sonst zeigte „Losgelassen“ nur den ganzen Raum.
    func testDemoItemsHaveAPlace() throws {
        for name in ["DemoPlan", "DemoDrawer", "DemoPlan-en", "DemoDrawer-en"] {
            XCTAssertTrue(try load(name).items.allSatisfy { $0.box != nil }, name)
        }
    }

    /// Jedes Beispielding hat einen Freisteller (oder bewusst keinen: `cutout` ist leer), der zu seiner Lage passt, und behält ihn beim Speichern.
    func testDemoItemsHaveACutout() throws {
        let demos: [(String, Demo.Photo)] = [("DemoPlan", .cornerBefore), ("DemoDrawer", .drawerBefore), ("DemoPlan-en", .cornerBefore), ("DemoDrawer-en", .drawerBefore)]
        for (name, photo) in demos {
            let size = try XCTUnwrap(Demo.image(photo)).size
            for item in try load(name).items {
                if item.cutout == "" {
                    XCTAssertNil(Cutouts.bundled(item), item.name)
                    continue
                }
                let cutout = try XCTUnwrap(Cutouts.bundled(item), item.name)
                let wide = cutout.box.width * Double(size.width), tall = cutout.box.height * Double(size.height)
                let drawn = Double(cutout.image.size.width / cutout.image.size.height)
                XCTAssertEqual(drawn * tall / wide, 1, accuracy: 0.06, item.name)
                let saved = try JSONDecoder().decode(PlanItem.self, from: JSONEncoder().encode(item))
                XCTAssertEqual(saved.cutout, item.cutout)
            }
        }
    }

    // MARK: Freistellen

    /// Raster 10 mal 10 mit einem gefüllten Rechteck.
    private func grid(_ xs: Range<Int>, _ ys: Range<Int>, label: UInt8 = 1) -> LabelGrid {
        var values = [UInt8](repeating: 0, count: 100)
        for y in ys { for x in xs { values[y * 10 + x] = label } }
        return LabelGrid(width: 10, height: 10, values: values)
    }

    func testCutoutTakesTheThingInTheMiddle() {
        let inner = PhotoBox(left: 0.1, top: 0.1, width: 0.8, height: 0.8)
        XCTAssertEqual(grid(2..<8, 3..<7, label: 2).things(in: inner), [2])
        XCTAssertEqual(grid(2..<8, 3..<7, label: 2).frame(of: [2]), PhotoBox(left: 0.1, top: 0.2, width: 0.8, height: 0.6))
    }

    /// Nichts gefunden, zu klein, am Rand abgeschnitten oder nur ein Rechteck: dann bleibt es beim Ausschnitt.
    func testCutoutFallsBack() {
        let inner = PhotoBox(left: 0.1, top: 0.1, width: 0.8, height: 0.8)
        XCTAssertTrue(grid(0..<0, 0..<0).things(in: inner).isEmpty)
        XCTAssertTrue(grid(4..<5, 4..<5).things(in: inner).isEmpty)
        XCTAssertTrue(grid(0..<10, 3..<10).things(in: inner).isEmpty)
        XCTAssertTrue(grid(1..<9, 1..<9).things(in: inner).isEmpty)
    }

    /// Ein Haken aus zwei dünnen Zipfeln ist nur ein Bruchstück und bleibt ein Ausschnitt.
    func testFragmentIsNoCutout() {
        var values = [UInt8](repeating: 0, count: 100)
        for i in 1..<9 { values[10 + i] = 1; values[i * 10 + 1] = 1 }
        let hook = LabelGrid(width: 10, height: 10, values: values)
        XCTAssertLessThan(hook.solidity(of: [1]), LabelGrid.wholeThing)
        XCTAssertTrue(hook.things(in: PhotoBox(left: 0.1, top: 0.1, width: 0.8, height: 0.8)).isEmpty)
        XCTAssertEqual(grid(2..<8, 3..<7).solidity(of: [1]), 1, accuracy: 0.0001)
    }

    /// Freigestellt ist im Beispiel nur, was ganz zu sehen ist. Halb verdeckte Dinge sind ein rechteckiger Ausschnitt.
    func testDemoCutoutsShowWholeThings() throws {
        for name in ["DemoPlan", "DemoDrawer", "DemoPlan-en", "DemoDrawer-en"] {
            for item in try load(name).items {
                guard let cutout = Cutouts.bundled(item) else { continue }
                let grid = try alphaGrid(cutout.image)
                XCTAssertGreaterThanOrEqual(grid.solidity(of: [1]), LabelGrid.wholeThing, item.name)
            }
        }
        let shirt = try XCTUnwrap(try load("DemoPlan").items.first { $0.name == "Hellblaues Sweatshirt" })
        XCTAssertNil(Cutouts.bundled(shirt))
        XCTAssertNotNil(shirt.box)
    }

    /// Die Deckkraft eines Freistellers als Raster: 1 = Ding, 0 = leer.
    private func alphaGrid(_ image: UIImage) throws -> LabelGrid {
        let picture = try XCTUnwrap(image.cgImage)
        let width = picture.width, height = picture.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let info = CGImageAlphaInfo.premultipliedLast.rawValue
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) else { return false }
            context.draw(picture, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        XCTAssertTrue(isDrawn)
        let values: [UInt8] = (0..<(width * height)).map { index in pixels[index * 4 + 3] > 127 ? 1 : 0 }
        return LabelGrid(width: width, height: height, values: values)
    }

    /// Die Kante rückt immer etwas nach innen, bei großen Dingen höchstens vier Bildpunkte.
    func testCutoutEdgeMovesInwards() {
        XCTAssertEqual(Cutouts.edgeInset(longest: 50), 1, accuracy: 0.0001)
        XCTAssertEqual(Cutouts.edgeInset(longest: 500), 3, accuracy: 0.0001)
        XCTAssertEqual(Cutouts.edgeInset(longest: 5000), 4, accuracy: 0.0001)
    }

    /// Kleine Fotos werden nicht weiter vergrößert, als sie scharf bleiben.
    func testFocusStaysSharp() {
        XCTAssertEqual(FocusCrop.nearest(pixels: 1200, width: 400, display: 3), 2.1, accuracy: 0.001)
        XCTAssertEqual(FocusCrop.nearest(pixels: 4000, width: 400, display: 3), 2.5, accuracy: 0.001)
        XCTAssertEqual(FocusCrop.nearest(pixels: 300, width: 400, display: 3), 1, accuracy: 0.001)
        XCTAssertEqual(ThumbCrop.closest(pixels: 1024, side: 96, display: 3), 0.1875, accuracy: 0.0001)
        XCTAssertEqual(ThumbCrop.closest(pixels: 4000, side: 48, display: 3), 0.11, accuracy: 0.0001)
        let box = PhotoBox(left: 0.4, top: 0.4, width: 0.1, height: 0.1)
        let crop = FocusCrop(photo: CGSize(width: 1024, height: 1250), box: box, frame: CGSize(width: 400, height: 208), nearest: 1.7)
        XCTAssertEqual(crop.size.width, 680, accuracy: 0.01)
    }

    /// In „Räume“ füllt jedes Foto seine Kachel, auch ein breites.
    func testTilesAreFilled() {
        let tile = CGSize(width: 200, height: 244)
        XCTAssertEqual(TileFill.width(ratio: 1.22, tile: tile), 200, accuracy: 0.01)
        XCTAssertEqual(TileFill.width(ratio: 1, tile: tile), 244, accuracy: 0.01)
        // Flache Fächer lassen dem Foto mindestens drei Fünftel.
        XCTAssertEqual(TileFill.shelf(tile: 480, done: 2), 44, accuracy: 0.01)
        XCTAssertEqual(TileFill.shelf(tile: 244, done: 4), 24.4, accuracy: 0.01)
        XCTAssertEqual(TileFill.shelf(tile: 244, done: 0), 0)
    }

    func testLimitIsSpokenAsChosen() {
        XCTAssertEqual(TimeText.spoken(60), T("limit.hour"))
        XCTAssertEqual(TimeText.spoken(15), T("minutes.many", 15))
        XCTAssertNotEqual(T("intro.s3", TimeText.spoken(5)), T("intro.s3", TimeText.spoken(60)))
    }

    func testCloseUpFramesWhatIsLeft() {
        let zone = Zone(name: "A", box: PhotoBox(left: 0, top: 0.3, width: 1, height: 0.4))
        let items = [PlanItem(name: "1", zone: "A", box: PhotoBox(left: 0.2, top: 0.3, width: 0.1, height: 0.1)),
                     PlanItem(name: "2", zone: "A", box: PhotoBox(left: 0.4, top: 0.4, width: 0.1, height: 0.1)),
                     PlanItem(name: "3", zone: "A", decision: .trash, isDone: true, box: PhotoBox(left: 0.9, top: 0.4, width: 0.1, height: 0.1))]
        let near = Tally.closeUp(zone, items: items)
        XCTAssertEqual(near?.left ?? 0, 0.2, accuracy: 0.0001)
        XCTAssertEqual(near?.width ?? 0, 0.3, accuracy: 0.0001)
        XCTAssertEqual(near?.height ?? 0, 0.4, accuracy: 0.0001)
        // Eine schmale Zone ist selbst der Ausschnitt.
        let chair = PhotoBox(left: 0.2, top: 0.3, width: 0.3, height: 0.4)
        XCTAssertEqual(Tally.closeUp(Zone(name: "A", box: chair), items: items), chair)
        XCTAssertNil(Tally.closeUp(zone, items: []))
        XCTAssertNil(Tally.closeUp(Zone(name: "A"), items: items))
    }

    // MARK: Texte

    func testLongWordsShrinkInsteadOfBreaking() {
        XCTAssertEqual(TitleFit.size("Räume", wanted: 42, width: 353), 42)
        XCTAssertLessThan(TitleFit.size("Aufbewahrungsschränkchen", wanted: 56, width: 300), 56)
    }

    func testSentences() {
        XCTAssertEqual(TimeText.sentence("weil es schnell geht"), "Weil es schnell geht.")
        XCTAssertEqual(TimeText.sentence("Fertig!"), "Fertig!")
        XCTAssertEqual(TimeText.sentence("  "), "")
        let task = PlanTask(title: "T", zone: "", why: "weil es schnell geht", minutesMin: 5, minutesMax: 10)
        XCTAssertTrue(TimeText.timed(task).hasSuffix(", weil es schnell geht."))
        XCTAssertEqual(TimeText.timed(PlanTask(title: "T", zone: "")), TimeText.range(PlanTask(title: "T", zone: "")))
    }

    func testTermsNameAmountAndInterval() {
        let yearly = PlanLine(id: "y", isYearly: true, price: "26,99 €", perMonth: "2,25 €", trialDays: 7)
        XCTAssertTrue(yearly.terms(now: .now).contains("26,99 €"))
        XCTAssertTrue(yearly.renewalLine.contains("26,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        XCTAssertTrue(yearly.terms(now: .now).contains(T("paywall.renews.year")))
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertTrue(monthly.terms(now: .now).contains(T("paywall.first.today", "5,99 €")))
        XCTAssertTrue(monthly.terms(now: .now).contains(T("paywall.renews.month")))
    }

    // MARK: Beispiele

    func testDemoFilesMatchInBothLanguages() throws {
        for name in ["DemoPlan", "DemoAfter", "DemoDrawer"] {
            let german = try load(name), english = try load(name + "-en")
            XCTAssertEqual(german.tasks.map(\.minutesMax), english.tasks.map(\.minutesMax), name)
            XCTAssertEqual(german.items.map(\.suggestion), english.items.map(\.suggestion), name)
            XCTAssertEqual(german.zones.map(\.box), english.zones.map(\.box), name)
            XCTAssertEqual(german.changes.count, english.changes.count, name)
        }
        // Die Bezahlseite nennt für den Beispiel-Schublade 35 Minuten.
        XCTAssertEqual(try load("DemoDrawer").tasks.map(\.minutesMax).reduce(0, +), 35)
    }

    func testDemoPhotosExist() {
        for photo in [Demo.Photo.cornerBefore, .cornerAfter, .drawerBefore, .drawerAfter] {
            XCTAssertNotNil(Demo.image(photo), photo.rawValue)
        }
    }

    func testAfterPhotoIsAlwaysFree() throws {
        let space = Space(plan: try load("DemoPlan"), photo: nil)
        XCTAssertTrue(AppRecipe.scanConfig(answers: OnboardingAnswers(), after: space).isFreeOfCharge)
        XCTAssertFalse(AppRecipe.scanConfig(answers: OnboardingAnswers()).isFreeOfCharge)
    }

    // MARK: Entscheiden

    func testDecidingTwiceTakesItBack() throws {
        let space = Space(plan: try load("DemoPlan"), photo: nil)
        let item = try XCTUnwrap(space.items.first)
        space.decide(item.id, .donate)
        XCTAssertEqual(space.items.first?.decision, .donate)
        XCTAssertEqual(space.items.first?.isWaiting, true)
        space.toggleDone(itemID: item.id)
        XCTAssertEqual(space.items.first?.isGone, true)
        // Umentscheiden: noch nicht ausgeführt.
        space.decide(item.id, .sell)
        XCTAssertEqual(space.items.first?.isGone, false)
        space.decide(item.id, .sell)
        XCTAssertNil(space.items.first?.decision)
        space.decide(item.id, .trash)
        space.restore(item)
        XCTAssertEqual(space.items.first, item)
    }

    func testLetGoCountsOnlyDoneNonKeep() {
        let items = [
            PlanItem(name: "A", zone: "z", decision: .donate, isDone: true),
            PlanItem(name: "B", zone: "z", decision: .keep, isDone: true),
            PlanItem(name: "C", zone: "z", decision: .trash),
            PlanItem(name: "D", zone: "z", isDone: true)
        ]
        XCTAssertEqual(Tally.letGo(items), 1)
        XCTAssertEqual(items.filter(\.isGone).map(\.name), ["A"])
        XCTAssertEqual(items.filter(\.isWaiting).map(\.name), ["C"])
    }

    func testOddValuesAreCleaned() throws {
        let json = #"{"name":"X","zone":"","sure":true,"question":"","suggestion":"burn","reason":"","worth_a_look":false}"#
        let item = try JSONDecoder().decode(PlanItem.self, from: Data(json.utf8))
        XCTAssertEqual(item.suggestion, .keep)
        XCTAssertNil(item.decision)
        let task = try JSONDecoder().decode(PlanTask.self, from: Data(#"{"title":"T","zone":"z","why":"","minutes_min":200,"minutes_max":3,"steps":[]}"#.utf8))
        XCTAssertEqual(task.minutesMin, 3)
        XCTAssertEqual(task.minutesMax, 60)
        XCTAssertFalse(task.isDone)
    }

    func testGentleStreakAllowsOneRestDay() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 28, hour: 12))!
        func day(_ back: Int) -> Date { calendar.date(byAdding: .day, value: -back, to: now)! }
        XCTAssertEqual(Tally.gentleStreak([day(0), day(1), day(3), day(4)], now: now, calendar: calendar), 4)
        XCTAssertEqual(Tally.gentleStreak([day(0), day(3)], now: now, calendar: calendar), 1)
        // Heute noch nichts getan bricht die Serie nicht.
        XCTAssertEqual(Tally.gentleStreak([day(1), day(2)], now: now, calendar: calendar), 2)
        XCTAssertEqual(Tally.gentleStreak([], now: now, calendar: calendar), 0)
    }

    func testDecisionSurvivesSaving() throws {
        var items = try load("DemoPlan").items
        items[0].decision = .trash
        items[0].isDone = true
        let back = try JSONDecoder().decode([PlanItem].self, from: JSONEncoder().encode(items))
        XCTAssertEqual(back[0].decision, .trash)
        XCTAssertTrue(back[0].isDone)
        XCTAssertNil(back[1].decision)
    }
}
