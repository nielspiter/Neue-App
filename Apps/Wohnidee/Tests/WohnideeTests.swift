import UIKit
import XCTest
@testable import Wohnidee

@MainActor
final class WohnideeTests: XCTestCase {
    private func demo() throws -> InteriorProposal {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "DemoProposal", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoProposal", withExtension: "json"))
        return try JSONDecoder().decode(InteriorProposal.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesAndSums() throws {
        let p = try demo()
        XCTAssertTrue(p.isUsable)
        XCTAssertEqual(p.changes.count, 5)
        XCTAssertEqual(p.totalMin, 330)
        XCTAssertEqual(p.totalMax, 630)
        XCTAssertEqual(p.keeps.count, 3)
    }

    func testRoomProgressAndNextStep() throws {
        let p = try demo()
        let room = SavedRoom(name: "Wohnzimmer", tool: .room, style: .japandi, budget: 500, photo: nil, proposal: p)
        XCTAssertEqual(room.stepCount, 6)
        XCTAssertEqual(room.nextIndex, 0)
        room.done = [0, 1]
        XCTAssertEqual(room.doneRaw, "0,1")
        XCTAssertEqual(room.nextIndex, 2)
        XCTAssertFalse(room.isFinished)
        room.done = Set(0..<5)
        room.afterPhoto = Data([1])
        XCTAssertTrue(room.isFinished)
        XCTAssertEqual(room.progress, 1, accuracy: 0.001)
    }

    func testToolsAndStylesMatchProxy() {
        // Gleiche Kennungen wie proxy/src/recipes/interior.ts (TOOLS, STYLES).
        XCTAssertEqual(Tool.allCases.map(\.rawValue), ["room", "exterior", "garden", "color", "swap"])
        XCTAssertEqual(Style.allCases.count, 16)
        XCTAssertEqual(Budget.allCases.map(\.rawValue), [100, 200, 300, 500, 800, 1000, 1500, 2000, 0])
    }

    func testEveryLanguageHasAllKeys() throws {
        let base = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let keys = try XCTUnwrap(NSDictionary(contentsOfFile: base + "/Localizable.strings")).allKeys.count
        for language in AppLanguage.all.map(\.code) {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let dict = try XCTUnwrap(NSDictionary(contentsOfFile: path + "/Localizable.strings"), language)
            XCTAssertEqual(dict.count, keys, language)
        }
    }

    func testHexColourParsing() {
        XCTAssertNotEqual(InteriorProposal.Swatch(name: "", hex: "#9DAA8F", use: "").color, .gray)
        XCTAssertEqual(InteriorProposal.Swatch(name: "", hex: "kaputt", use: "").color, .gray)
    }

    // MARK: Schritte, Ausgaben, Einkauf

    private func change(_ title: String, _ low: Int, _ high: Int) -> InteriorProposal.Change {
        InteriorProposal.Change(title: title, kind: "decor", detail: "", diy: true, priceMin: low, priceMax: high, minutes: 10)
    }

    private func planRoom() -> SavedRoom {
        let room = SavedRoom.manual(name: "Flur", kind: "hallway", budget: 300, photo: nil)
        room.addStep(change("Streichen", 40, 60))
        room.addStep(change("Lampe", 100, 80))
        room.addStep(change("Aufräumen", 0, 0))
        return room
    }

    func testOldStepsWithoutOwnEntriesStillLoad() throws {
        let old = #"{"title":"A","kind":"paint","detail":"","diy":true,"price_min":1,"price_max":2,"minutes":3}"#
        let step = try JSONDecoder().decode(InteriorProposal.Change.self, from: Data(old.utf8))
        XCTAssertNil(step.paid)
        XCTAssertFalse(step.isBought)
        var edited = step
        edited.paid = 25
        edited.bought = true
        edited.note = "Regal 80 cm"
        XCTAssertEqual(try JSONDecoder().decode(InteriorProposal.Change.self, from: JSONEncoder().encode(edited)), edited)
    }

    func testManualRoomStepsAndTicks() {
        let room = planRoom()
        XCTAssertEqual(room.proposal?.changes.count, 3)
        XCTAssertTrue(room.toggleStep(0))
        XCTAssertTrue(room.toggleStep(2))
        room.removeStep(at: 1)
        // Der Haken von „Aufräumen“ rückt mit.
        XCTAssertEqual(room.done, [0, 1])
        XCTAssertFalse(room.toggleStep(1))
        XCTAssertEqual(room.done, [0])
        XCTAssertEqual(SavedRoom.manual(name: "", kind: "facade", budget: 0, photo: nil).tool, .exterior)
    }

    func testSpendingAndOpenCost() {
        let room = planRoom()
        XCTAssertEqual(room.paidTotal, 0)
        // Vertauschte Preise zählen richtig herum: 40 + 80 bis 60 + 100.
        XCTAssertEqual(room.openCost.min, 120)
        XCTAssertEqual(room.openCost.max, 160)
        var lamp = change("Lampe", 80, 100)
        lamp.paid = 95
        lamp.bought = true
        room.replaceStep(at: 1, with: lamp)
        XCTAssertEqual(room.paidTotal, 95)
        XCTAssertEqual(room.openCost.max, 60)
        XCTAssertEqual(StepEditor.amount("1 250 €"), 1250)
        XCTAssertEqual(StepEditor.amount("99999999999"), 1_000_000)
        XCTAssertNil(StepEditor.amount(""))
    }

    func testShoppingListKeepsOnlyOpenPurchases() {
        let room = planRoom()
        XCTAssertEqual(ShoppingList.open([room]).map(\.change.title), ["Streichen", "Lampe"])
        room.toggleStep(0)
        XCTAssertEqual(ShoppingList.open([room]).map(\.change.title), ["Lampe"])
        var lamp = change("Lampe", 80, 100)
        lamp.bought = true
        room.replaceStep(at: 1, with: lamp)
        XCTAssertTrue(ShoppingList.open([room]).isEmpty)
        XCTAssertEqual(ShoppingList.bought([room]).count, 1)
        XCTAssertTrue(ShoppingList.text(ShoppingList.bought([room])).hasPrefix("Flur\n• Lampe"))
    }

    func testStartShowsTheRoomInProgress() {
        let finished = planRoom()
        finished.done = [0, 1, 2]
        finished.afterPhoto = Data([1])
        let open = planRoom()
        open.editedAt = Date(timeIntervalSinceNow: -5000)
        XCTAssertEqual(IdeasView.current([finished, open])?.id, open.id)
        XCTAssertEqual(IdeasView.current([finished])?.id, finished.id)
        XCTAssertNil(IdeasView.current([]))
    }

    // MARK: Farbprobe

    /// Helle Wand, rechts ein dunkler Schrank.
    private func wall() -> PixelImage {
        let width = 80, height = 60
        var data: [UInt8] = []
        for _ in 0..<height {
            for x in 0..<width { data += x < 50 ? [225, 225, 225, 255] : [70, 50, 40, 255] }
        }
        return PixelImage(width: width, height: height, rgba: data)
    }

    func testPaintFillsTheWallAndStopsAtFurniture() throws {
        let draft = PaintDraft(hex: "#9DAA8F", name: "Salbei", points: [PaintPoint(x: 0.2, y: 0.5)])
        let result = try XCTUnwrap(WallPaint.preview(of: wall(), draft: draft))
        func pixel(_ x: Int, _ y: Int) -> [UInt8] { Array(result.rgba[(y * 80 + x) * 4..<(y * 80 + x) * 4 + 3]) }
        XCTAssertEqual(Int(pixel(20, 30)[0]), 0x9D, accuracy: 3)
        XCTAssertEqual(Int(pixel(20, 30)[2]), 0x8F, accuracy: 3)
        XCTAssertEqual(pixel(70, 30), [70, 50, 40])
    }

    func testPaintCanLeaveAnAreaOutAndNeedsAValidColour() {
        let point = PaintPoint(x: 0.2, y: 0.5)
        let kept = WallPaint.mask(in: wall(), points: [point, PaintPoint(x: 0.2, y: 0.5, keeps: true)], tolerance: 30)
        XCTAssertEqual(kept.max(), 0)
        XCTAssertNil(WallPaint.preview(of: wall(), draft: PaintDraft(hex: "kaputt", name: "", points: [point])))
        XCTAssertNil(WallPaint.preview(of: wall(), draft: PaintDraft(hex: "#FFFFFF", name: "")))
    }

    func testPaintNeedRoundsUp() {
        // 10 m × 2,5 m minus 3 m² = 22 m²; zwei Anstriche bei 7 m² je Liter = 6,29 l, aufgerundet 6,5 l.
        let need = PaintNeed(wallLength: 1000, height: 250, halfOpenings: 6)
        XCTAssertEqual(need.area, 22, accuracy: 0.001)
        XCTAssertEqual(need.litres, 6.5, accuracy: 0.001)
        XCTAssertEqual(PaintNeed(wallLength: 100, height: 200, halfOpenings: 80).litres, 0)
    }

    func testPaintColoursHaveCodesAndNoDoubles() {
        let own = [InteriorProposal.Swatch(name: "Salbei", hex: "#A9B7A0", use: ""), InteriorProposal.Swatch(name: "?", hex: "x", use: "")]
        let colors = PaintColor.choices(own)
        XCTAssertEqual(colors.count, 8)
        XCTAssertTrue(colors.allSatisfy { WallPaint.rgb($0.hex) != nil })
    }

    // MARK: Stellprobe

    func testFurnitureStaysInsideAndReportsGaps() throws {
        var plan = RoomPlan()
        let sofa = plan.add(.sofa)
        plan.move(sofa, x: -500, y: 0)
        let item = try XCTUnwrap(plan.items.first)
        XCTAssertEqual(item.rect.minX, 0)
        XCTAssertEqual(item.rect.minY, 0)
        XCTAssertEqual(plan.gaps(of: sofa), RoomPlan.Gaps(left: 0, right: 180, top: 0, bottom: 360))
        XCTAssertTrue(plan.conflicts.isEmpty)
    }

    func testOverlapAndBlockedDoorAreConflicts() {
        var plan = RoomPlan()
        let sofa = plan.add(.sofa)
        let table = plan.add(.coffee)
        XCTAssertEqual(plan.conflicts, [sofa, table])
        plan.move(table, x: 200, y: 60)
        XCTAssertTrue(plan.conflicts.isEmpty)
        let door = plan.add(.door)
        XCTAssertTrue(plan.conflicts.isEmpty)
        plan.move(table, x: 200, y: 420)
        XCTAssertEqual(plan.conflicts, [table, door])
        // Ein Teppich steht niemandem im Weg.
        let rug = plan.add(.rug)
        XCTAssertFalse(plan.conflicts.contains(rug))
    }

    func testResizeKeepsOpeningsInTheWall() throws {
        var plan = RoomPlan()
        plan.add(.door)
        plan.resize(width: 300, length: 300)
        XCTAssertEqual(try XCTUnwrap(plan.items.first).y, 300)
        XCTAssertEqual(try JSONDecoder().decode(RoomPlan.self, from: JSONEncoder().encode(plan)), plan)
    }

    // MARK: Übertragung, Sprache, Bilder

    func testOnlyListedValuesAreSent() {
        var request = ScanRequest(tool: .swap, style: .loft, budget: 200, swapItem: " Sofa ", kind: "living", wish: String(repeating: "a", count: 400))
        let values = AppRecipe.scanContext(request, housing: "rent")
        XCTAssertEqual(Set(values.keys), ["tool", "budget", "style", "swap_item", "room", "wish", "housing"])
        XCTAssertEqual(values["swap_item"], "Sofa")
        XCTAssertEqual(values["wish"]?.count, 200)
        request.styleFromPhoto = true
        request.tool = .garden
        request.wish = "  "
        let garden = AppRecipe.scanContext(request, housing: "own")
        XCTAssertEqual(Set(garden.keys), ["tool", "budget", "style_source"])
    }

    func testEveryStyleHasItsOwnPicture() {
        for style in Style.allCases { XCTAssertNotNil(UIImage(named: style.imageName), style.rawValue) }
        XCTAssertNotNil(UIImage(named: "DemoBefore"))
        XCTAssertNotNil(UIImage(named: "DemoRoom"))
    }

    func testOwnFontIsInstalled() {
        XCTAssertNotNil(UIFont(name: Grundriss.regularFont, size: 17))
        XCTAssertNotNil(UIFont(name: Grundriss.strongFont, size: 17))
    }

    func testExampleExistsInEveryLanguage() throws {
        let german = try demo()
        for language in AppLanguage.all.map(\.code) where language != "de" {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoProposal-\(language)", withExtension: "json"), language)
            let example = try JSONDecoder().decode(InteriorProposal.self, from: Data(contentsOf: url))
            XCTAssertEqual(example.totalMax, german.totalMax, language)
            XCTAssertNotEqual(example.idea, german.idea, language)
        }
    }

    func testGeneratedKeysExist() {
        // Zusammengesetzte Schlüssel findet die Textprüfung nicht: hier einzeln nachsehen.
        for title in PlanKind.allCases.map(\.title) { XCTAssertFalse(title.hasPrefix("plan2d."), title) }
        for title in RoomKind.all.map(RoomKind.title) { XCTAssertFalse(title.hasPrefix("room.kind."), title) }
        for color in PaintColor.choices([]) { XCTAssertFalse(color.name.hasPrefix("colour."), color.name) }
        for style in Style.allCases { XCTAssertFalse(style.materials.hasPrefix("style."), style.rawValue) }
    }

    func testChosenLanguageAlsoAppliesToDeleteAll() {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        AppLanguage.select("pl")
        XCTAssertEqual(AppLanguage.current, "pl")
        XCTAssertEqual(T("common.save"), "Zapisz")
        AppLanguage.select("")
        XCTAssertNil(AppLanguage.chosen)
    }

    func testBeforeAfterPictureIsSquare() throws {
        let photo = try XCTUnwrap(UIImage(named: "DemoBefore"))
        let result = BeforeAfterImage.make(before: photo, after: photo, side: 200)
        XCTAssertEqual(result.size, CGSize(width: 200, height: 200))
    }
}
