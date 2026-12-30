import UIKit
import XCTest
import PhotoCore
import SwiftData
@testable import Wohnidee

/// Auch der Kern hat ein `AppLanguage`; gemeint ist hier das der App.
private typealias AppLanguage = Wohnidee.AppLanguage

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
        XCTAssertEqual(p.totalMin, 370)
        XCTAssertEqual(p.totalMax, 710)
        XCTAssertEqual(p.keeps.count, 3)
    }

    func testRoomProgressAndNextStep() throws {
        let p = try demo()
        let room = SavedRoom(name: "Wohnzimmer", tool: .room, style: .japandi, budget: 500, photo: nil, proposal: p)
        XCTAssertEqual(room.stepCount, 5)
        XCTAssertEqual(room.nextIndex, 0)
        room.done = [0, 1]
        XCTAssertEqual(room.doneRaw, "0,1")
        XCTAssertEqual(room.nextIndex, 2)
        XCTAssertFalse(room.isFinished)
        room.done = Set(0..<5)
        room.afterPhoto = Data([1])
        XCTAssertTrue(room.isFinished)
        XCTAssertEqual(room.done.count, room.stepCount)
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

    func testShoppingIsSortedByKindWithSizeOrNote() {
        let room = SavedRoom.manual(name: "Bad", kind: "bathroom", budget: 0, photo: nil)
        for (title, kind) in [("Lampe", "light"), ("Eimer Farbe", "paint"), ("Regal", "furniture"), ("Leuchte", "light")] {
            room.addStep(InteriorProposal.Change(title: title, kind: kind, detail: "80 cm", diy: true, priceMin: 5, priceMax: 9, minutes: 0))
        }
        let parts = ShoppingList.grouped(ShoppingList.open([room]))
        XCTAssertEqual(parts.map(\.group), [.paint, .furniture, .light])
        XCTAssertEqual(parts.last?.entries.map(\.change.title), ["Lampe", "Leuchte"])
        XCTAssertEqual(ShoppingGroup(kind: "layout"), .other)
        var shelf = room.proposal?.changes[2] ?? change("", 0, 0)
        shelf.note = "90 cm"
        room.replaceStep(at: 2, with: shelf)
        XCTAssertEqual(ShoppingList.open([room]).map(\.size), ["80 cm", "80 cm", "90 cm", "80 cm"])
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

    /// Bild der App oder eines der gerechneten Prüfbilder aus `Tests/Bilder`.
    private func picture(_ name: String) throws -> UIImage {
        if let url = Bundle(for: Self.self).url(forResource: name, withExtension: "jpg") { return try XCTUnwrap(UIImage(contentsOfFile: url.path), name) }
        return try XCTUnwrap(UIImage(named: name), name)
    }

    /// Deckkraft an Stellen eines Beispielbilds, in Anteilen von Breite und Höhe.
    private func coverage(_ name: String, _ taps: [PaintPoint], tolerance: Double = WallPaint.defaultTolerance) throws -> (at: (Double, Double) -> Int, share: Double) {
        let pixels = try XCTUnwrap(PixelImage(try picture(name)), name)
        let mask = WallPaint.mask(in: pixels, points: taps, tolerance: tolerance)
        let share = Double(mask.filter { $0 > 127 }.count) / Double(max(mask.count, 1))
        return ({ x, y in Int(mask[Int(y * Double(pixels.height)) * pixels.width + Int(x * Double(pixels.width))]) }, share)
    }

    func testWhiteWallDoesNotSpillOntoCeilingAndSideWalls() throws {
        let result = try coverage("Schlafzimmer-gerechnet", [PaintPoint(x: 0.4, y: 0.25)])
        for (x, y) in [(0.4, 0.25), (0.3, 0.4), (0.6, 0.3), (0.7, 0.4), (0.75, 0.3)] {
            XCTAssertGreaterThan(result.at(x, y), 200, "Wand \(x) \(y)")
        }
        // Decke, linke Wand, rechte Wand, Bett, Boden.
        for (x, y) in [(0.5, 0.05), (0.1, 0.3), (0.95, 0.4), (0.5, 0.6), (0.3, 0.9)] {
            XCTAssertLessThan(result.at(x, y), 50, "Daneben \(x) \(y)")
        }
        XCTAssertGreaterThan(result.share, 0.2)
        XCTAssertLessThan(result.share, 0.34)
    }

    func testColouredWallIsCoveredUpToTheFurniture() throws {
        let taps = [PaintPoint(x: 0.30, y: 0.30), PaintPoint(x: 0.24, y: 0.62), PaintPoint(x: 0.735, y: 0.60)]
        let result = try coverage("Wohnzimmer-gerechnet", taps)
        // Auch dicht neben Bild, Sofa und Kommode bleibt nichts von der alten Farbe.
        for (x, y) in [(0.25, 0.22), (0.3, 0.5), (0.6, 0.3), (0.85, 0.3), (0.42, 0.37), (0.495, 0.37), (0.22, 0.62), (0.735, 0.6)] {
            XCTAssertGreaterThan(result.at(x, y), 200, "Wand \(x) \(y)")
        }
        // Decke, beide Seitenwände, Sofa, Wandbild, Kommode, Boden behalten ihre Farbe.
        for (x, y) in [(0.5, 0.12), (0.18, 0.35), (0.93, 0.45), (0.5, 0.6), (0.455, 0.37), (0.83, 0.65), (0.3, 0.8)] {
            XCTAssertLessThan(result.at(x, y), 50, "Daneben \(x) \(y)")
        }
        XCTAssertLessThan(result.share, 0.32)
    }

    /// Dinge vor einer farbigen Wand behalten ihre Farbe, und zwischen Sofa und Kommode bleibt kein Rest der alten.
    func testThingsInFrontOfAColouredWallKeepTheirColour() throws {
        // Ein einziger Tipp genügt, wie im Vorschlag.
        let result = try coverage("Wohnzimmer-gerechnet", [PaintPoint(x: 0.56, y: 0.33)])
        for (x, y) in [(0.735, 0.6), (0.755, 0.6), (0.22, 0.62), (0.85, 0.3)] {
            XCTAssertGreaterThan(result.at(x, y), 200, "Wand \(x) \(y)")
        }
        // Steckdose, Karton, Buch, Hefte im Korb.
        for (x, y) in [(0.742, 0.633), (0.83, 0.523), (0.79, 0.505), (0.295, 0.64)] {
            XCTAssertLessThan(result.at(x, y), 50, "Gegenstand \(x) \(y)")
        }
        // Die blaue Decke auf dem Bett gehört nicht zur weißen Wand.
        let bed = try coverage("Schlafzimmer-gerechnet", [PaintPoint(x: 0.4, y: 0.25)])
        XCTAssertLessThan(bed.at(0.35, 0.62), 50)
    }

    /// Fotografiertes Zimmer mit Holzboden, Korb und Decke, alle gelblich wie die Wand: Gefärbt wird trotzdem nur die Wand.
    func testPhotographedRoomKeepsFloorAndBasket() throws {
        for taps in [[PaintPoint(x: 0.52, y: 0.36)], [PaintPoint(x: 0.30, y: 0.30), PaintPoint(x: 0.24, y: 0.62), PaintPoint(x: 0.735, y: 0.60)]] {
            let result = try coverage("DemoBefore", taps)
            for (x, y) in [(0.25, 0.22), (0.3, 0.5), (0.6, 0.3), (0.85, 0.3), (0.22, 0.62), (0.735, 0.6)] {
                XCTAssertGreaterThan(result.at(x, y), 200, "Wand \(x) \(y)")
            }
            // Decke, beide Seitenwände, Sofa, Bild, Kommode, Holzboden links, Korb.
            for (x, y) in [(0.5, 0.12), (0.15, 0.4), (0.93, 0.45), (0.5, 0.6), (0.455, 0.37), (0.83, 0.65), (0.1, 0.78), (0.18, 0.76), (0.29, 0.69)] {
                XCTAssertLessThan(result.at(x, y), 50, "Daneben \(x) \(y)")
            }
            XCTAssertGreaterThan(result.share, 0.22)
            XCTAssertLessThan(result.share, 0.29)
        }
    }

    /// Messpunkte im fotografierten Wohnzimmer, mit einem und mit drei Tipps: Möbel, Steckdose, Leiste und Korb bleiben frei.
    func testWallMaskLeavesFurnitureSocketSkirtingAndBasketAlone() throws {
        for taps in [[PaintPoint(x: 0.52, y: 0.36)], [PaintPoint(x: 0.30, y: 0.30), PaintPoint(x: 0.24, y: 0.62), PaintPoint(x: 0.735, y: 0.60)]] {
            let result = try coverage("DemoBefore", taps)
            // Auch die Wand im Schatten zwischen Sofa und Kommode wird gefärbt.
            for (x, y) in [(0.745, 0.58), (0.755, 0.64), (0.21, 0.62), (0.69, 0.35), (0.352, 0.52), (0.6, 0.49)] {
                XCTAssertGreaterThan(result.at(x, y), 150, "Wand \(x) \(y)")
            }
            // Kommodenseite oben, Mitte, unten; Steckdose, Fußleiste rechts und links.
            for (x, y) in [(0.767, 0.56), (0.767, 0.62), (0.767, 0.68), (0.74, 0.632), (0.745, 0.703), (0.23, 0.677)] {
                XCTAssertLessThan(result.at(x, y), 50, "Möbel oder Leiste \(x) \(y)")
            }
            // Decke auf der Lehne, Korb, Kästchen, gelber Buchrücken.
            for (x, y) in [(0.345, 0.60), (0.29, 0.72), (0.835, 0.527), (0.79, 0.51)] {
                XCTAssertLessThan(result.at(x, y), 50, "Gegenstand \(x) \(y)")
            }
        }
    }

    /// Die Wandecke links reißt im Foto kurz vor der Fußleiste ab: Dort darf keine Farbe auf die Nachbarwand laufen.
    func testPaintStaysOnItsWallWhereTheCornerFadesOut() throws {
        let result = try coverage("DemoBefore", [PaintPoint(x: 0.52, y: 0.36)])
        for (x, y) in [(0.181, 0.653), (0.17, 0.665), (0.19, 0.63)] { XCTAssertLessThan(result.at(x, y), 50, "Nachbarwand \(x) \(y)") }
        XCTAssertGreaterThan(result.at(0.21, 0.64), 150)
    }

    /// Weiße Wand im Tageslicht: Zimmerdecke, Fensterrahmen, Heizkörper, Tür und Lampe bleiben frei.
    func testPaleWallStopsAtCeilingWindowRadiatorAndDoor() throws {
        let result = try coverage("DemoBedroom", [PaintPoint(x: 0.1, y: 0.35)])
        for (x, y) in [(0.1, 0.35), (0.3, 0.17), (0.56, 0.45), (0.55, 0.6)] {
            XCTAssertGreaterThan(result.at(x, y), 200, "Wand \(x) \(y)")
        }
        for (x, y) in [(0.3, 0.05), (0.8, 0.04), (0.5, 0.1), (0.35, 0.22), (0.35, 0.62), (0.03, 0.6), (0.62, 0.06), (0.7, 0.5), (0.6, 0.8)] {
            XCTAssertLessThan(result.at(x, y), 50, "Daneben \(x) \(y)")
        }
        XCTAssertLessThan(result.share, 0.3)
    }

    /// Ein heller Fleck, wo früher ein Bild hing, scheint durch den neuen Anstrich nicht mehr durch.
    func testNewPaintCoversAnOldPatch() throws {
        let photo = try XCTUnwrap(PixelImage(try picture("DemoBefore")))
        let result = try XCTUnwrap(WallPaint.preview(of: photo, draft: PaintDraft(hex: "#9DAA8F", name: "", points: [PaintPoint(x: 0.52, y: 0.36)])))
        func light(_ image: PixelImage, _ xs: ClosedRange<Double>, _ ys: ClosedRange<Double>) -> Double {
            var sum = 0.0
            var count = 0.0
            for y in Int(ys.lowerBound * Double(image.height))..<Int(ys.upperBound * Double(image.height)) {
                for x in Int(xs.lowerBound * Double(image.width))..<Int(xs.upperBound * Double(image.width)) {
                    let i = (y * image.width + x) * 4
                    sum += 0.299 * Double(image.rgba[i]) + 0.587 * Double(image.rgba[i + 1]) + 0.114 * Double(image.rgba[i + 2])
                    count += 1
                }
            }
            return sum / max(count, 1)
        }
        // Rand des Flecks gegen die Wand gleich darüber.
        func step(_ image: PixelImage) -> Double { light(image, 0.665...0.705, 0.323...0.333) - light(image, 0.665...0.705, 0.301...0.312) }
        XCTAssertGreaterThan(step(photo), 4)
        XCTAssertLessThan(step(result), step(photo) * 0.65)
    }

    /// Der Regler zeigt den gefärbten Anteil am Foto.
    func testPaintReportsItsShareOfThePhoto() throws {
        let draft = PaintDraft(hex: "#9DAA8F", name: "Salbei", points: [PaintPoint(x: 0.2, y: 0.5)])
        let result = try XCTUnwrap(WallPaint.result(of: wall(), draft: draft))
        // 50 von 80 Spalten sind Wand.
        XCTAssertEqual(result.share, 0.625, accuracy: 0.05)
        XCTAssertEqual(WallPaint.share(of: []), 0)
        XCTAssertNil(WallPaint.result(of: wall(), draft: PaintDraft(hex: "#9DAA8F", name: "")))
    }

    /// Ein dunkler Gegenstand in fast derselben Farbe, der an die farbige Wand stößt, bleibt ungefärbt.
    func testDarkThingInTheWallColourStaysUnpainted() throws {
        let width = 200, height = 150
        var data: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width {
                if y >= 110 {
                    data += [90, 90, 95, 255]
                } else if y >= 106, (80..<120).contains(x) {
                    data += [92, 80, 44, 255]
                } else {
                    data += [230, 200, 112, 255]
                }
            }
        }
        let image = PixelImage(width: width, height: height, rgba: data)
        let mask = WallPaint.mask(in: image, points: [PaintPoint(x: 0.3, y: 0.3)], tolerance: WallPaint.defaultTolerance)
        XCTAssertGreaterThan(mask[40 * width + 100], 200)
        XCTAssertGreaterThan(mask[107 * width + 40], 200)
        XCTAssertLessThan(mask[108 * width + 100], 50)
        XCTAssertLessThan(mask[130 * width + 100], 50)
    }

    /// Ein Bildpunkt halb Wand, halb Schrank wird halb neue Farbe, halb Schrank: kein Saum in alter Farbe.
    func testMixedEdgePixelGetsNoRimOfTheOldColour() {
        let width = 20, height = 9
        let wall: [UInt8] = [220, 200, 120, 255], chest: [UInt8] = [60, 40, 40, 255], half: [UInt8] = [140, 120, 80, 255]
        var data: [UInt8] = []
        for _ in 0..<height { for x in 0..<width { data += x < 10 ? wall : (x == 10 ? half : chest) } }
        let mask: [UInt8] = (0..<(width * height)).map { $0 % width < 10 ? 255 : 0 }
        let out = WallPaint.painted(PixelImage(width: width, height: height, rgba: data), mask: mask, red: 100, green: 160, blue: 200)
        func pixel(_ x: Int) -> [Int] { (0..<3).map { Int(out.rgba[(4 * width + x) * 4 + $0]) } }
        for (value, expected) in zip(pixel(5), [100, 160, 200]) { XCTAssertEqual(value, expected, accuracy: 2) }
        for (value, expected) in zip(pixel(10), [80, 100, 120]) { XCTAssertEqual(value, expected, accuracy: 2) }
        XCTAssertEqual(pixel(12), [60, 40, 40])
        XCTAssertEqual(pixel(18), [60, 40, 40])
    }

    /// Eine dunkle graue Fuge zwischen gelber Wand und grauem Sofa bleibt grau: kein farbiger Saum.
    func testGreyJointBesideAColouredWallStaysGrey() {
        let width = 20, height = 9
        let wall: [UInt8] = [220, 200, 120, 255], sofa: [UInt8] = [130, 130, 130, 255], joint: [UInt8] = [70, 70, 70, 255]
        var data: [UInt8] = []
        for _ in 0..<height { for x in 0..<width { data += x < 10 ? wall : (x == 10 ? joint : sofa) } }
        let mask: [UInt8] = (0..<(width * height)).map { $0 % width < 11 ? 255 : 0 }
        let out = WallPaint.painted(PixelImage(width: width, height: height, rgba: data), mask: mask, red: 100, green: 160, blue: 200)
        for channel in 0..<3 { XCTAssertEqual(Int(out.rgba[(4 * width + 10) * 4 + channel]), 70, accuracy: 6) }
    }

    func testProposalShowsItsOwnWallColour() throws {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            let draft = try XCTUnwrap(DemoProposal.proposal?.wallDraft, language)
            XCTAssertEqual(draft.hex, "#9DAA8F", language)
            XCTAssertEqual(draft.points.count, 1)
        }
        var proposal = try demo()
        let photo = try XCTUnwrap(UIImage(named: "DemoBefore"))
        XCTAssertNotNil(WallPaint.automatic(for: proposal, photo: photo))
        // Weiße Wand: Der Nutzer tippt selbst, statt eine unsaubere Fläche zu sehen.
        XCTAssertNil(WallPaint.automatic(for: proposal, photo: try picture("Schlafzimmer-gerechnet")))
        proposal.changes[0].spot = PhotoSpot(x: -1, y: -1)
        XCTAssertNil(proposal.wallDraft)
        proposal.changes.removeFirst()
        XCTAssertNil(proposal.wallDraft)
    }

    func testKeepingAPlaceDoesNotRemoveTheWall() throws {
        let taps = [PaintPoint(x: 0.4, y: 0.25), PaintPoint(x: 0.49, y: 0.22, keeps: true)]
        let result = try coverage("Schlafzimmer-gerechnet", taps)
        XCTAssertLessThan(result.at(0.49, 0.22), 50)
        XCTAssertGreaterThan(result.at(0.3, 0.4), 200)
        XCTAssertGreaterThan(result.at(0.7, 0.4), 200)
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

    func testExamplePlanMatchesThePhoto() throws {
        let plan = Seed.plan()
        XCTAssertTrue(plan.conflicts.isEmpty)
        // Fenster links in der Wand, Sofa an der Rückwand, kein Sessel, runder Couchtisch.
        let window = try XCTUnwrap(plan.items.first { $0.kind == .window })
        XCTAssertEqual(window.x, 0)
        XCTAssertTrue(window.turned)
        let sofa = try XCTUnwrap(plan.items.first { $0.kind == .sofa })
        XCTAssertLessThan(sofa.rect.minY, 20)
        XCTAssertFalse(plan.items.contains { $0.kind == .armchair })
        let table = try XCTUnwrap(plan.items.first { $0.kind == .coffee })
        XCTAssertEqual(table.width, table.depth)
        XCTAssertEqual(try XCTUnwrap(plan.items.first { $0.kind == .door }).y, plan.length)
    }

    // MARK: Beispielräume für Bildschirmfotos

    func testSeedsReplaceWhatWasThere() throws {
        let container = try ModelContainer(for: SavedRoom.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(planRoom())
        Seed.replace(with: Seed.demo(), in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedRoom>()), 2)
        Seed.replace(with: Seed.finished(), in: context)
        let finished = try context.fetch(FetchDescriptor<SavedRoom>())
        XCTAssertEqual(finished.count, 1)
        XCTAssertTrue(finished.first?.isFinished ?? false)
        XCTAssertGreaterThan(finished.first?.budgetStand.left ?? 0, 0)
        Seed.replace(with: [], in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedRoom>()), 0)
    }

    func testExampleRoomShowsWhatIsDone() throws {
        let living = try XCTUnwrap(Seed.demo().first)
        XCTAssertEqual(living.done, [0, 1])
        XCTAssertEqual(living.paidTotal, 160)
        // Erledigte Schritte sind im neuen Foto zu sehen; darum keine Farbprobe mehr.
        XCTAssertNotNil(living.currentPhoto)
        XCTAssertNil(living.previewPhoto)
        XCTAssertEqual(Seed.demo(showsColourTest: true).first?.paint?.points.count, 3)
    }

    func testProgressPhotoKeepsTheFirstPhotoAndTheShoppingNote() {
        let room = SavedRoom.manual(name: "Bad", kind: "bathroom", budget: 0, photo: Data([1]))
        room.addStep(spotted("Wand streichen", 40, 60, 1, 1, kind: "paint"))
        room.applyPaint(PaintDraft(hex: "#9DAA8F", name: "Salbei", points: [PaintPoint(x: 0.1, y: 0.1)]), preview: Data([2]))
        room.updateProgress(photo: Data([3]))
        XCTAssertEqual(room.photo, Data([1]))
        XCTAssertEqual(room.currentPhoto, Data([3]))
        XCTAssertNil(room.previewPhoto)
        XCTAssertEqual(room.paint?.points, [])
        XCTAssertEqual(room.proposal?.changes[0].note, "Salbei · #9DAA8F")
    }

    // MARK: Übertragung, Sprache, Bilder

    /// „Das bleibt so“: Schritte dieser Art erscheinen weder im Vorschlag noch auf der Einkaufsliste, egal wie oft.
    func testKeptPartsNeverAppearInTheSteps() throws {
        let proposal = try demo()
        for keep in Keep.allCases {
            var value = proposal
            var extra = try XCTUnwrap(value.changes.first)
            extra.kind = keep.changeKind
            value.changes.append(extra)
            let kept = value.keeping([keep])
            XCTAssertFalse(kept.changes.contains { $0.kind == keep.changeKind }, keep.rawValue)
            XCTAssertTrue(kept.keeps.contains(keep.title))
            XCTAssertEqual(kept.totalMax, kept.changes.reduce(0) { $0 + $1.high })
            XCTAssertEqual(kept.keeping([keep]), kept)
        }
        XCTAssertEqual(proposal.keeping([]), proposal)
    }

    func testNothingLeftDoesNotCount() throws {
        var proposal = try demo()
        proposal.changes = proposal.changes.map { change in
            var copy = change
            copy.kind = "floor"
            return copy
        }
        let kept = proposal.keeping([.floor])
        XCTAssertFalse(kept.isUsable)
        XCTAssertEqual(kept.photoProblem, InteriorProposal.nothingLeft)
    }

    func testKeepChoicesAndWish() {
        XCTAssertEqual(Keep.options(for: .room), [.floor, .wall, .furniture])
        XCTAssertEqual(Keep.options(for: .swap), [])
        XCTAssertEqual(Keep.toggle(.wall, in: [.floor], tool: .color), [.wall])
        XCTAssertEqual(Keep.toggle(.wall, in: [.floor], tool: .room), [.floor, .wall])
        XCTAssertEqual(Keep.toggle(.floor, in: [.floor], tool: .room), [])
        XCTAssertEqual(Keep.wish([], "Pflanzen"), "Pflanzen")
        XCTAssertEqual(Keep.wish([.wall, .floor], ""), "Do not change or replace: floor, wall colour.")
        var request = ScanRequest(wish: " Pflanzen ")
        request.keeps = [.furniture]
        XCTAssertEqual(AppRecipe.scanContext(request, housing: nil)["wish"], "Do not change or replace: all furniture. Pflanzen")
    }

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
        for style in Style.allCases {
            XCTAssertNotNil(UIImage(named: style.imageName), style.rawValue)
            XCTAssertNotNil(UIImage(named: style.tileName), style.rawValue)
        }
        for name in Beispielraum.names + ["DemoBedroom", "DemoKitchen"] { XCTAssertNotNil(UIImage(named: name), name) }
    }

    /// Je Schritt ein Bild, alle im selben Ausschnitt, damit beim Umschalten nichts springt.
    func testExampleRoomHasOnePictureForEveryStep() throws {
        XCTAssertEqual(Beispielraum.last, try demo().changes.count)
        let first = try XCTUnwrap(Beispielraum.image(after: 0))
        for step in 0...Beispielraum.last { XCTAssertEqual(Beispielraum.image(after: step)?.size, first.size, "\(step)") }
        XCTAssertNil(Beispielraum.image(after: Beispielraum.last + 1))
        XCTAssertEqual(first.size.width / first.size.height, 4.0 / 3, accuracy: 0.01)
    }

    /// Der Schattenstreifen rechts neben dem Bild gehört zur Wand, das Bild selbst nicht.
    func testShadowBesideAPictureIsPainted() throws {
        let wall = try coverage("Wohnzimmer-gerechnet", [PaintPoint(x: 0.52, y: 0.36)])
        XCTAssertGreaterThan(wall.at(0.4875, 0.37), 127)
        XCTAssertLessThan(wall.at(0.44, 0.37), 60)
    }

    func testExamplePiecesMatchTheStepsInEveryLanguage() throws {
        for language in AppLanguage.all.map(\.code) {
            let name = language == "de" ? "DemoProposal" : "DemoProposal-\(language)"
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), language)
            let example = try JSONDecoder().decode(InteriorProposal.self, from: Data(contentsOf: url))
            XCTAssertEqual(example.changes.map { Musterstueck.passend(zu: $0, room: example.room.kind) }, [nil, .vorhang, .tisch, .leuchte, .pflanze], language)
        }
    }

    /// Lieber kein Bild als ein falsches: anderes Material, andere Möbel, draußen und im Bad steht kein Beispielstück im Foto.
    func testExamplePieceNeedsAClearMatch() {
        func piece(_ title: String, _ kind: String, room: String? = "living") -> Musterstueck? {
            let change = InteriorProposal.Change(title: title, kind: kind, detail: "", diy: true, priceMin: 0, priceMax: 0, minutes: 0)
            return Musterstueck.passend(zu: change, room: room)
        }
        XCTAssertEqual(piece("Runder Couchtisch", "furniture"), .tisch)
        XCTAssertNil(piece("Couchtisch aus Glas", "furniture"))
        XCTAssertNil(piece("Neues Sofa", "furniture"))
        XCTAssertNil(piece("Stehlampe aus Messing", "light"))
        XCTAssertNil(piece("Kleine Kräuter am Fenster", "plants"))
        XCTAssertNil(piece("Große Pflanze", "plants", room: "garden"))
        XCTAssertNil(piece("Heller Vorhang", "textile", room: "bathroom"))
        XCTAssertNil(piece("Runder Couchtisch", "furniture", room: nil))
    }

    /// Der kleine Ausschnitt liegt ganz im Bild und zeigt die Stelle, an der sein Schritt passiert.
    func testExamplePieceShowsItsPlaceInTheFinishedRoom() throws {
        let image = try XCTUnwrap(Beispielraum.image(after: Beispielraum.last)).size
        for change in try demo().changes {
            guard let piece = Musterstueck.passend(zu: change, room: "living") else { continue }
            let half = piece.crop.side * image.height / 2
            let area = CGRect(x: piece.crop.x * image.width - half, y: piece.crop.y * image.height - half, width: half * 2, height: half * 2)
            XCTAssertTrue(CGRect(origin: .zero, size: image).contains(area), piece.rawValue)
            let spot = try XCTUnwrap(change.spot)
            XCTAssertTrue(area.contains(CGPoint(x: CGFloat(spot.x) / 100 * image.width, y: CGFloat(spot.y) / 100 * image.height)), piece.rawValue)
        }
    }

    /// Die Stelle der Vorhänge liegt auf dem Stoff und nicht unter dem Schließen-Knopf; neben der Pflanze bleibt die Leuchte frei.
    func testExampleSpotsKeepClearOfButtonAndLamp() throws {
        let image = try XCTUnwrap(Beispielraum.image(after: Beispielraum.last)).size
        let changes = try demo().changes
        let curtain = try XCTUnwrap(changes.first { $0.kind == "textile" }?.spot), plant = try XCTUnwrap(changes.first { $0.kind == "plants" }?.spot)
        for width in [375, 393, 440] as [CGFloat] {
            let small = CGSize(width: width, height: 300)
            let place = SpotMap.position(curtain, image: image, frame: small)
            XCTAssertFalse(RaumFoto.controls(width).contains { $0.insetBy(dx: -7, dy: -7).contains(place) }, "\(width)")
            let frame = CGSize(width: width, height: 336)
            let anchor = SpotMap.anchor(showing: plant, image: image, frame: frame, inset: 44), area = SpotMap.fill(image, frame, anchor)
            let things = Beispielraum.keepsFree(after: 5).map {
                CGRect(x: area.minX + area.width * $0.minX, y: area.minY + area.height * $0.minY, width: area.width * $0.width, height: area.height * $0.height)
            }
            let disc = SpotMap.discs(for: [SpotMap.position(plant, image: image, frame: frame, anchor: anchor)], reach: 71, radius: 23, frame: frame,
                                     blocked: RaumFoto.controls(width) + things, isBeside: true)[0]
            XCTAssertFalse(things.contains { $0.intersects(CGRect(x: disc.x - 23, y: disc.y - 23, width: 46, height: 46)) }, "\(width)")
        }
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

    // MARK: Schritte im Foto

    private func spotted(_ title: String, _ low: Int, _ high: Int, _ x: Int, _ y: Int, kind: String = "decor") -> InteriorProposal.Change {
        InteriorProposal.Change(title: title, kind: kind, detail: "", diy: true, priceMin: low, priceMax: high, minutes: 10, spot: PhotoSpot(x: x, y: y))
    }

    func testSpotSurvivesSavingAndMinusOneMeansNotVisible() throws {
        let step = spotted("Lampe", 1, 2, 70, 10)
        XCTAssertEqual(try JSONDecoder().decode(InteriorProposal.Change.self, from: JSONEncoder().encode(step)).spot, PhotoSpot(x: 70, y: 10))
        XCTAssertFalse(PhotoSpot(x: -1, y: -1).isVisible)
        XCTAssertFalse(PhotoSpot(x: 50, y: 101).isVisible)
        XCTAssertTrue(PhotoSpot(x: 0, y: 100).isVisible)
    }

    func testEveryExampleStepHasItsPlaceInEveryLanguage() throws {
        let german = try demo().changes.map(\.spot)
        XCTAssertTrue(german.allSatisfy { $0?.isVisible ?? false })
        for language in AppLanguage.all.map(\.code) where language != "de" {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoProposal-\(language)", withExtension: "json"), language)
            XCTAssertEqual(try JSONDecoder().decode(InteriorProposal.self, from: Data(contentsOf: url)).changes.map(\.spot), german, language)
        }
    }

    func testSpotMapsIntoCroppedPhotoAndBack() {
        // Hochfoto 300 × 400 in einem Quadrat 300: oben und unten fehlen je 50 Punkte.
        let image = CGSize(width: 300, height: 400)
        let frame = CGSize(width: 300, height: 300)
        let middle = SpotMap.position(PhotoSpot(x: 50, y: 50), image: image, frame: frame)
        XCTAssertEqual(middle.x, 150, accuracy: 0.01)
        XCTAssertEqual(middle.y, 150, accuracy: 0.01)
        XCTAssertEqual(SpotMap.position(PhotoSpot(x: 0, y: 25), image: image, frame: frame).y, 50, accuracy: 0.01)
        for spot in [PhotoSpot(x: 20, y: 30), PhotoSpot(x: 80, y: 77)] {
            XCTAssertEqual(SpotMap.spot(at: SpotMap.position(spot, image: image, frame: frame), image: image, frame: frame), spot)
        }
        XCTAssertEqual(SpotMap.spot(at: CGPoint(x: -20, y: 900), image: image, frame: frame), PhotoSpot(x: 0, y: 100))
    }

    /// Der gewählte Schritt steht nie am Rand oder außerhalb des Ausschnitts; mittige Stellen verschieben nichts.
    func testCropMovesOnlyAsFarAsTheStepNeeds() {
        let image = CGSize(width: 1200, height: 900)
        let frame = CGSize(width: 393, height: 452)
        let middle = SpotMap.anchor(showing: PhotoSpot(x: 48, y: 72), image: image, frame: frame, inset: 44)
        XCTAssertEqual(middle.x, 0.5, accuracy: 0.001)
        XCTAssertEqual(middle.y, 0.5, accuracy: 0.001)
        XCTAssertEqual(SpotMap.anchor(showing: nil, image: image, frame: frame, inset: 44), SpotMap.center)
        for x in [0, 14, 83, 100] {
            let spot = PhotoSpot(x: x, y: 50)
            let anchor = SpotMap.anchor(showing: spot, image: image, frame: frame, inset: 44)
            XCTAssertTrue((0...1).contains(anchor.x))
            let place = SpotMap.position(spot, image: image, frame: frame, anchor: anchor)
            XCTAssertTrue((-0.1...393.1).contains(place.x), "\(x)")
            if (14...83).contains(x) { XCTAssertTrue((43.9...349.1).contains(place.x), "\(x)") }
        }
    }

    /// Die Nummer steht oben im Bild über der Stelle, unten darunter, und weicht Uhr und Knöpfen aus.
    func testNumberAvoidsTheClockAndButtons() {
        let frame = CGSize(width: 393, height: 336)
        let blocked = RaumFoto.controls(frame.width)
        func disc(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            SpotMap.disc(for: CGPoint(x: x, y: y), reach: 32, radius: 14, frame: frame, blocked: blocked)
        }
        XCTAssertEqual(disc(200, 120).y, 88)
        XCTAssertEqual(disc(188, 242).y, 274)
        // Unter der Uhr und neben dem runden Knopf ist kein Platz: auf die andere Seite.
        XCTAssertEqual(disc(270, 84).y, 116)
        XCTAssertEqual(disc(30, 140).y, 172)
        // Ganz unten bleibt die Nummer im Bild.
        XCTAssertEqual(disc(200, 330).y, 298)
    }

    /// Keine Nummer liegt auf der Stelle eines anderen Schritts; allein steht sie neben ihrer Stelle, auf der Seite mit mehr Platz.
    func testNumbersLeaveOtherSpotsFree() {
        let frame = CGSize(width: 393, height: 336)
        // Die übliche Lage der unteren Nummer (darüber) läge genau auf der oberen Stelle.
        let points = [CGPoint(x: 200, y: 150), CGPoint(x: 200, y: 182)]
        let discs = SpotMap.discs(for: points, reach: 32, radius: 14, frame: frame)
        XCTAssertEqual(discs[0], CGPoint(x: 200, y: 118))
        for (index, disc) in discs.enumerated() {
            for (other, point) in points.enumerated() where other != index {
                XCTAssertGreaterThan(hypot(disc.x - point.x, disc.y - point.y), 21)
            }
        }
        XCTAssertEqual(SpotMap.discs(for: [CGPoint(x: 330, y: 190)], reach: 71, radius: 23, frame: frame, isBeside: true), [CGPoint(x: 259, y: 190)])
        XCTAssertEqual(SpotMap.discs(for: [CGPoint(x: 60, y: 190)], reach: 71, radius: 23, frame: frame, isBeside: true), [CGPoint(x: 131, y: 190)])
    }

    func testMarkersNeverHideEachOther() {
        let frame = CGSize(width: 390, height: 290)
        let points = [CGPoint(x: 100, y: 100), CGPoint(x: 100, y: 100), CGPoint(x: 104, y: 102), CGPoint(x: 389, y: 1)]
        let places = SpotMap.spread(points, distance: 38, frame: frame, inset: 24)
        for first in places.indices {
            XCTAssertTrue(CGRect(x: 24, y: 24, width: 342, height: 242).insetBy(dx: -0.1, dy: -0.1).contains(places[first]))
            for second in places.indices where second > first {
                let dx = places[first].x - places[second].x
                let dy = places[first].y - places[second].y
                XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), 34)
            }
        }
        // Weit auseinander: nichts verschiebt sich.
        let far = [CGPoint(x: 60, y: 60), CGPoint(x: 200, y: 200)]
        XCTAssertEqual(SpotMap.spread(far, distance: 38, frame: frame, inset: 24), far)
    }

    // MARK: Budgetstrecke

    private func total(_ band: BandLayout, gap: CGFloat = 2) -> CGFloat {
        let parts = band.widths.count + (band.rest > 0 ? 1 : 0)
        return band.widths.reduce(0, +) + band.rest + gap * CGFloat(parts - 1)
    }

    func testBandFillsTheWidthAndLeavesTheRestOfTheBudget() {
        let band = BandLayout([85, 75, 300, 160, 80], budget: 800, total: 353)
        XCTAssertEqual(band.widths.count, 5)
        XCTAssertEqual(total(band), 353, accuracy: 0.01)
        XCTAssertGreaterThan(band.rest, 40)
        XCTAssertNil(band.budgetMark)
        XCTAssertTrue(band.widths.allSatisfy { $0 >= 25.99 })
        XCTAssertGreaterThan(band.widths[2], band.widths[3])
    }

    func testBandWithoutBudgetOrOverBudgetHasNoRest() {
        let free = BandLayout([100, 300, 0], budget: 0, total: 353)
        XCTAssertEqual(free.rest, 0)
        XCTAssertEqual(total(free), 353, accuracy: 0.01)
        XCTAssertEqual(free.widths[2], 26, accuracy: 0.01)
        let over = BandLayout([300, 300], budget: 400, total: 353)
        XCTAssertEqual(over.rest, 0)
        XCTAssertEqual(over.budgetMark ?? 0, 353 * 400 / 600, accuracy: 0.01)
    }

    func testBandWithManyOrFreeStepsNeverGetsTooWide() {
        let many = BandLayout(Array(repeating: 100, count: 30), budget: 5000, total: 300)
        XCTAssertEqual(many.widths.count, 30)
        XCTAssertLessThanOrEqual(total(many), 300.01)
        let free = BandLayout([0, 0], budget: 0, total: 303)
        XCTAssertEqual(free.widths[0], free.widths[1], accuracy: 0.01)
        XCTAssertEqual(total(free), 303, accuracy: 0.01)
        XCTAssertTrue(BandLayout([], budget: 100, total: 300).widths.isEmpty)
    }

    func testBudgetCountsPaidPlannedAndLeft() throws {
        var changes = try demo().changes
        for (index, paid) in [(0, 85), (1, 75)] {
            changes[index].paid = paid
            changes[index].bought = true
        }
        let stand = BudgetStand(changes: changes, done: [0, 1], budget: 800)
        XCTAssertEqual(stand.paid, 160)
        XCTAssertEqual(stand.openLow, 270)
        XCTAssertEqual(stand.openHigh, 540)
        XCTAssertEqual(stand.left, 100)
        XCTAssertEqual(stand.leftText, T("money.atLeast", 100.euro))
        XCTAssertNil(stand.overText)
        let tight = BudgetStand(changes: changes, done: [0, 1], budget: 500)
        XCTAssertNil(tight.left)
        XCTAssertEqual(tight.overText, T("money.upTo", 200.euro))
        let open = BudgetStand(changes: changes, done: [0, 1], budget: 0)
        XCTAssertNil(open.leftText)
        XCTAssertNil(open.overText)
    }

    /// Das helle Ende der Strecke ist genau das, was laut Zeile darunter mindestens übrig bleibt.
    func testBandRestMatchesTheLineBelow() throws {
        var changes = try demo().changes
        for (index, paid) in [(0, 85), (1, 75)] { changes[index].paid = paid }
        let stand = BudgetStand(changes: changes, done: [0, 1], budget: 800)
        let band = BandLayout(changes.map(BandLayout.value), budget: 800, total: 1000)
        XCTAssertEqual(Double(band.rest) / 1000 * 800, Double(stand.left ?? 0), accuracy: 6)
        XCTAssertEqual(stand.paidLine, T("money.paid.of", 160.euro, 800.euro))
        XCTAssertEqual(stand.restLine, T("money.left.sum", T("money.atLeast", 100.euro)))
    }

    /// Erledigt ohne Preis: Die Schätzung zählt weiter, sonst sähe das Budget zu gut aus.
    func testDoneWithoutPriceStillUsesTheEstimate() throws {
        let changes = try demo().changes
        let stand = BudgetStand(changes: changes, done: Set(0..<5), budget: 800)
        XCTAssertEqual(stand.paid, 0)
        XCTAssertEqual(stand.openHigh, 0)
        XCTAssertEqual(stand.left, 90)
        XCTAssertEqual(stand.leftText, T("money.atLeast", 90.euro))
        XCTAssertNil(stand.plannedLine)
        XCTAssertEqual(BudgetStand(changes: changes, done: Set(0..<5), budget: 600).overText, T("money.upTo", 110.euro))
    }

    func testTickingAsksOnceForThePrice() {
        let room = planRoom()
        XCTAssertTrue(room.asksForPrice(0))
        // Kostenloses und Schritte, die es nicht gibt: keine Frage.
        XCTAssertFalse(room.asksForPrice(2))
        XCTAssertFalse(room.asksForPrice(9))
        room.recordPrice(StepEditor.amount("52 €"), at: 0)
        XCTAssertFalse(room.asksForPrice(0))
        XCTAssertEqual(room.paidTotal, 52)
        // Leer gelassen: gekauft, aber ohne Betrag.
        room.recordPrice(StepEditor.amount(""), at: 1)
        XCTAssertEqual(room.paidTotal, 52)
        XCTAssertTrue(room.proposal?.changes[1].isBought ?? false)
        XCTAssertNil(room.proposal?.changes[1].paid)
        room.recordPrice(10, at: 9)
        XCTAssertEqual(room.stepCount, 3)
    }

    /// Das Blatt „Was hat es gekostet?“ zeigt vor dem Abhaken genau den Stand, der danach gilt, und ändert selbst nichts.
    func testPricePreviewMatchesTheResult() {
        for amount in [52, nil] as [Int?] {
            let room = planRoom()
            let preview = BudgetStand(changes: room.changes(paying: amount, at: 0), done: room.done.union([0]), budget: room.budget)
            XCTAssertNil(room.proposal?.changes[0].paid)
            XCTAssertFalse(room.proposal?.changes[0].isBought ?? true)
            room.recordPrice(amount, at: 0)
            room.toggleStep(0)
            XCTAssertEqual(preview, room.budgetStand)
        }
        XCTAssertEqual(planRoom().changes(paying: 5, at: 9).count, 3)
    }

    func testSingularAndPlural() {
        XCTAssertEqual(stepsText(1), T("done.steps.one"))
        XCTAssertTrue(stepsText(5).contains("5"))
    }

    /// Der Stil steht nur im Titel, wenn einer gewählt war.
    func testProposalTitleIsHonest() {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            let title = proposalTitle(steps: 5, style: .japandi)
            XCTAssertTrue(title.contains("5") && title.contains(Style.japandi.title), title)
            XCTAssertFalse(proposalTitle(steps: 5, style: nil).contains(Style.japandi.title), language)
            XCTAssertNotEqual(proposalTitle(steps: 1, style: nil), T("result.steps.room", 1), language)
        }
        AppLanguage.select("de")
        XCTAssertEqual(proposalTitle(steps: 5, style: .japandi), "5 Schritte zu Japandi")
        XCTAssertEqual(proposalTitle(steps: 1, style: .japandi), "1 Schritt zu Japandi")
    }

    func testIntroComesOnceBeforeTheFirstQuestion() {
        XCTAssertTrue(EinstiegView.isDue(stage: 0, isSeen: false))
        XCTAssertFalse(EinstiegView.isDue(stage: 0, isSeen: true))
        XCTAssertFalse(EinstiegView.isDue(stage: 2, isSeen: false))
        XCTAssertTrue(FrageView.isDue(stage: 0))
        XCTAssertFalse(FrageView.isDue(stage: 2))
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["housing"])
    }

    func testStartFollowsThePickedStep() {
        let room = planRoom()
        XCTAssertEqual(IdeasView.focus(room, picked: nil), 0)
        XCTAssertEqual(IdeasView.focus(room, picked: 2), 2)
        XCTAssertEqual(IdeasView.focus(room, picked: 9), 0)
        room.done = [0, 1, 2]
        XCTAssertNil(IdeasView.focus(room, picked: nil))
    }

    // MARK: Von der Farbprobe zum Einkauf

    func testColourPreviewWritesTheShoppingNote() {
        let room = SavedRoom.manual(name: "Bad", kind: "bathroom", budget: 0, photo: nil)
        room.addStep(spotted("Lampe", 20, 30, 1, 1))
        room.addStep(spotted("Wand streichen", 40, 60, 1, 1, kind: "paint"))
        var draft = PaintDraft(hex: "#9daa8f", name: "Salbei")
        room.applyPaint(draft, preview: Data([1]))
        XCTAssertEqual(room.proposal?.changes[1].note, "Salbei · #9DAA8F")
        XCTAssertNil(room.proposal?.changes[0].note)
        XCTAssertNotNil(room.previewPhoto)
        draft.litres = 3.5
        room.applyPaint(draft, preview: Data([1]))
        XCTAssertTrue(room.proposal?.changes[1].note?.contains(3.5.short) ?? false)
        XCTAssertTrue(ShoppingList.text(ShoppingList.open([room])).contains("#9DAA8F"))
        room.applyPaint(nil, preview: nil)
        XCTAssertNil(room.proposal?.changes[1].note)
        XCTAssertNil(room.previewPhoto)
    }

    func testColourPreviewKeepsTheUsersOwnNote() {
        let room = SavedRoom.manual(name: "Bad", kind: "bathroom", budget: 0, photo: nil)
        var step = spotted("Wand", 40, 60, 1, 1, kind: "paint")
        step.note = "Rest im Keller"
        room.addStep(step)
        room.applyPaint(PaintDraft(hex: "#FFFFFF", name: "Weiß"), preview: Data([1]))
        XCTAssertEqual(room.proposal?.changes[0].note, "Rest im Keller")
    }

    func testOldColourPreviewStillLoads() throws {
        let old = ##"{"hex":"#112233","name":"A","points":[{"x":0.1,"y":0.2,"keeps":false}],"tolerance":30}"##
        let draft = try JSONDecoder().decode(PaintDraft.self, from: Data(old.utf8))
        XCTAssertNil(draft.litres)
        XCTAssertEqual(draft.points.count, 1)
    }

    // MARK: Vorschlag, Summe, fertiger Raum

    func testPhotoWithoutRoomIsNotUsable() throws {
        var proposal = try demo()
        XCTAssertTrue(proposal.isUsable)
        proposal.isSpace = false
        XCTAssertFalse(proposal.isUsable)
        proposal.isSpace = true
        proposal.changes = []
        XCTAssertFalse(proposal.isUsable)
    }

    func testPriceRangeText() {
        XCTAssertEqual(InteriorProposal.rangeText(0, 0), T("price.free"))
        XCTAssertEqual(InteriorProposal.rangeText(50, 50), 50.euro)
        // Das Euro-Zeichen steht nur einmal, in jeder Sprache.
        let text = InteriorProposal.rangeText(50, 80)
        XCTAssertEqual(text.filter { $0 == "€" }.count, 1)
        XCTAssertTrue(text.contains("50") && text.contains("80") && text.contains("–"))
    }

    func testRoomIsOnlyFinishedWithAllStepsAndAfterPhoto() {
        let room = planRoom()
        room.afterPhoto = Data([1])
        XCTAssertFalse(room.isFinished)
        for index in 0..<3 { room.toggleStep(index) }
        XCTAssertTrue(room.isFinished)
        XCTAssertNotNil(room.finishedAt)
        room.addStep(change("Noch etwas", 5, 5))
        XCTAssertFalse(room.isFinished)
        XCTAssertNil(room.finishedAt)
    }

    func testFinishingARoomUnlocksTheBadge() {
        let badges = BadgeStore(badges: AppRecipe.badges)
        badges.reset()
        defer { badges.reset() }
        let room = planRoom()
        Achievements.evaluate(rooms: [room], badges: badges)
        XCTAssertTrue(badges.unlocked.isEmpty)
        room.done = [0, 1, 2]
        room.afterPhoto = Data([1])
        Achievements.evaluate(rooms: [room], badges: badges)
        XCTAssertTrue(badges.isUnlocked("first_step"))
        XCTAssertTrue(badges.isUnlocked("finished"))
        XCTAssertFalse(badges.isUnlocked("first_idea"))
    }

    // MARK: Bezahlseite und Ansprache

    func testPaywallSaysPriceDayRenewalAndCancelling() {
        XCTAssertEqual(AppRecipe.benefits.count, 3)
        XCTAssertNil(AppRecipe.config.subscriptions.weeklyID)
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        AppLanguage.select("de")
        let day = Date(timeIntervalSince1970: 1_798_200_000) // 25. Dezember 2026
        let trial = EtapioPaywall.Offer(id: "j", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7).terms(now: day)
        XCTAssertTrue(trial.contains("1.\u{00A0}Januar"), trial)
        let plain = EtapioPaywall.Offer(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0).terms(now: day)
        XCTAssertTrue(plain.contains("heute"), plain)
        for text in [trial, plain] {
            XCTAssertTrue(text.contains("€"))
            XCTAssertTrue(text.contains("Verlängert sich automatisch"))
            XCTAssertTrue(text.contains("kündbar"))
        }
    }

    func testTheOfferComesOnceAndOnlyAfterTheFirstOwnProposal() {
        XCTAssertTrue(ErstesAngebot.isDue(sawOwnResult: true, hasAccess: false, isShown: false, isScreenshot: false))
        XCTAssertFalse(ErstesAngebot.isDue(sawOwnResult: false, hasAccess: false, isShown: false, isScreenshot: false))
        XCTAssertFalse(ErstesAngebot.isDue(sawOwnResult: true, hasAccess: true, isShown: false, isScreenshot: false))
        XCTAssertFalse(ErstesAngebot.isDue(sawOwnResult: true, hasAccess: false, isShown: true, isScreenshot: false))
        XCTAssertFalse(ErstesAngebot.isDue(sawOwnResult: true, hasAccess: false, isShown: false, isScreenshot: true))
        XCTAssertTrue(AllesLoeschen.keys.contains(ErstesAngebot.key))
    }

    func testColourRowsShowUseAndCode() {
        let swatch = InteriorProposal.Swatch(name: "Salbei", hex: "#aabbaa", use: "Wand")
        XCTAssertEqual(FarbStreifen.detail(swatch), "Wand · #AABBAA")
    }

    func testTheSubscriptionHasOneNameInEveryLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            for key in ["paywall.pending.message", "settings.premiumActive", "settings.cancel.help",
                        "onboarding.price", "onboarding.price.trial", "onboarding.price.free"] {
                let text = CoreText.current(key)
                XCTAssertTrue(text.contains("Etapio Plus"), "\(language) \(key)")
                XCTAssertFalse(text.contains("Premium"), "\(language) \(key)")
            }
            // Die Platzhalter müssen zum Kern passen, sonst stürzt der Einstieg ab.
            for mark in ["%1$d", "%2$@", "%3$@", "%4$d"] { XCTAssertTrue(CoreText.current("onboarding.price.trial").contains(mark), language) }
        }
    }

    func testRestoreAnswers() {
        XCTAssertNil(RestoreAnswer.of(.restored))
        XCTAssertNil(RestoreAnswer.of(.cancelled))
        XCTAssertNotNil(RestoreAnswer.of(.notFound))
        XCTAssertNotNil(RestoreAnswer.of(.unreachable))
    }

    func testGermanCoreTextsUseTheFormalAddress() throws {
        let informal = try NSRegularExpression(pattern: "\\b([Dd]u|[Dd]ein\\w*|[Dd]ir|[Dd]ich)\\b")
        for (key, text) in CoreWording.formal {
            XCTAssertEqual(informal.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text)), 0, key)
        }
        XCTAssertNil(CoreWording.texts(for: "fr")["consent.title"])
    }

    // MARK: Rückgängig und Kalender

    private func threeSteps() -> SavedRoom {
        let room = SavedRoom.manual(name: "Raum", kind: "living", budget: 500, photo: nil)
        for title in ["A", "B", "C"] {
            room.addStep(InteriorProposal.Change(title: title, kind: "decor", detail: "", diy: true, priceMin: 1, priceMax: 2, minutes: 0))
        }
        return room
    }

    func testADeletedStepReturnsToItsPlaceWithItsTicks() {
        let room = threeSteps()
        room.toggleStep(1)
        room.toggleStep(2)
        SchrittPapierkorb.shared.delete(at: 1, in: room)
        XCTAssertEqual(room.proposal?.changes.map(\.title), ["A", "C"])
        XCTAssertEqual(room.done, [1])
        SchrittPapierkorb.shared.restore(to: room)
        XCTAssertEqual(room.proposal?.changes.map(\.title), ["A", "B", "C"])
        XCTAssertEqual(room.done, [1, 2])
        XCTAssertNil(SchrittPapierkorb.shared.eintrag)
    }

    func testUndoBelongsOnlyToItsOwnRoom() {
        let room = threeSteps()
        let other = threeSteps()
        SchrittPapierkorb.shared.delete(at: 0, in: room)
        SchrittPapierkorb.shared.restore(to: other)
        XCTAssertEqual(other.stepCount, 3)
        XCTAssertNotNil(SchrittPapierkorb.shared.eintrag)
        SchrittPapierkorb.shared.clear()
    }

    func testARemovedPieceReturnsToItsPlace() {
        var plan = RoomPlan()
        let first = plan.add(.sofa)
        plan.add(.table)
        let before = plan
        guard let removed = plan.remove(first) else { return XCTFail() }
        XCTAssertEqual(plan.items.count, 1)
        plan.restore(removed.item, at: removed.index)
        XCTAssertEqual(plan, before)
    }

    func testTheChargeDayStaysGregorianOnAForeignCalendar() {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        AppLanguage.select("de")
        let day = Date(timeIntervalSince1970: 1_798_200_000) // 25. Dezember 2026
        let text = EtapioPaywall.Offer.chargeDay(now: day, trialDays: 7, device: Calendar(identifier: .islamicUmmAlQura))
        XCTAssertTrue(text.contains("Januar"), text)
    }
}
