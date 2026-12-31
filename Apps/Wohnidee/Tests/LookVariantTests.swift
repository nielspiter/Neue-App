import CoreGraphics
import PhotoCore
import XCTest
@testable import Wohnidee

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Anordnung der Preisschilder im Foto.
@MainActor
final class LookVariantTests: XCTestCase {
    private let photo = CGSize(width: 1536, height: 1152)
    private let air = CGSize(width: 420, height: 408)
    private let spots = [PhotoSpot(x: 56, y: 43), PhotoSpot(x: 11, y: 42), PhotoSpot(x: 50, y: 75), PhotoSpot(x: 66, y: 23), PhotoSpot(x: 83, y: 56)]

    private func clock(_ frame: CGSize, _ height: CGFloat) -> [CGRect] {
        [CGRect(x: 0, y: 0, width: frame.width, height: height), CGRect(x: 0, y: height, width: frame.width * 0.52, height: 54)]
    }

    private func sizes(_ order: Int) -> [CGSize] {
        let number = CGSize(width: 26, height: 26)
        return order == 0 ? [CGSize(width: 188, height: 50), CGSize(width: 140, height: 38), number] : [CGSize(width: 118, height: 30), number]
    }

    private func wishes(_ points: [CGPoint]) -> [PreisAnordnung.Wunsch] {
        points.enumerated().map { PreisAnordnung.Wunsch(index: $0.offset, point: $0.element, sizes: sizes($0.offset)) }
    }

    private func check(_ places: [PreisAnordnung.Platz], frame: CGSize, blocked: [CGRect]) {
        let field = CGRect(origin: .zero, size: frame)
        for place in places {
            XCTAssertTrue(field.contains(place.rect), "\(place.index) ragt hinaus")
            XCTAssertFalse(blocked.contains { $0.intersects(place.rect) }, "\(place.index) liegt auf Uhr oder Name")
            for other in places {
                XCTAssertFalse(place.rect.contains(other.point), "\(place.index) verdeckt Stelle \(other.index)")
                guard other.index != place.index else { continue }
                XCTAssertFalse(place.rect.intersects(other.rect), "\(place.index) und \(other.index) überlappen")
                XCTAssertFalse(PreisAnordnung.hits(other.rect, from: place.point, to: place.end), "Strich \(place.index) läuft durch \(other.index)")
            }
        }
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(AllesLoeschen.keys.contains(LookVariant.storageKey), "„Alles löschen“ stellt zurück")
    }

    /// Beispielzimmer auf iPhone Air und SE: alle fünf Stellen im Ausschnitt, alle Schilder frei.
    func testExampleRoomShowsAllStepsWithoutOverlap() throws {
        for (frame, top) in [(air, CGFloat(68)), (CGSize(width: 375, height: 250), CGFloat(20))] {
            let anchor = PreisAnordnung.anchor(spots: spots, selected: spots[2], image: photo, frame: frame)
            let points: [CGPoint] = spots.map { SpotMap.position($0, image: photo, frame: frame, anchor: anchor) }
            let field = CGRect(origin: .zero, size: frame)
            XCTAssertTrue(points.allSatisfy { field.contains($0) }, "\(frame)")
            // Der gewählte Schritt zuerst.
            let order: [CGPoint] = [points[2], points[3], points[4], points[0], points[1]]
            let places = try XCTUnwrap(PreisAnordnung.places(wishes(order), frame: frame, blocked: clock(frame, top)))
            XCTAssertEqual(places.count, 5)
            check(places, frame: frame, blocked: clock(frame, top))
        }
    }

    /// Der gewählte Tisch: Das Schild steht daneben, nicht auf Platte, Beinen oder Sofa, und das zur Kommode nicht auf der Sofaecke.
    func testPriceStandsBesideTheFurniture() throws {
        let anchor = PreisAnordnung.anchor(spots: spots, selected: spots[2], image: photo, frame: air)
        let area = SpotMap.fill(photo, air, anchor)
        let furniture: [CGRect] = Beispielraum.furniture(after: 2).map {
            CGRect(x: area.minX + area.width * $0.minX, y: area.minY + area.height * $0.minY, width: area.width * $0.width, height: area.height * $0.height)
        }
        let points: [CGPoint] = spots.map { SpotMap.position($0, image: photo, frame: air, anchor: anchor) }
        for isKnown in [true, false] {
            let wishes: [PreisAnordnung.Wunsch] = [2, 3, 4].map { index in
                let guess: [CGRect] = PreisAnordnung.likelyFurniture(area, around: index == 2 ? points[index] : nil)
                return PreisAnordnung.Wunsch(index: index, point: points[index], sizes: sizes(index == 2 ? 0 : index), avoid: isKnown ? furniture : guess)
            }
            let places = try XCTUnwrap(PreisAnordnung.places(wishes, frame: air, blocked: clock(air, 68)))
            check(places, frame: air, blocked: clock(air, 68))
            XCTAssertLessThan(PreisAnordnung.covered(places[0].rect, furniture), 0.15, "Tisch, bekannt: \(isKnown)")
            XCTAssertLessThan(places[0].variant, 2, "mit Preis")
            XCTAssertLessThan(PreisAnordnung.covered(places[2].rect, [furniture[0]]), 0.05, "Sofaecke, bekannt: \(isKnown)")
        }
    }

    /// Die fertig gestrichene Wand ist kein Gegenstand: kein Haken im Foto, außer sie ist gewählt.
    func testNoTickOnABareWall() throws {
        let changes = try XCTUnwrap(DemoProposal.proposal).changes
        XCTAssertEqual(changes[0].kind, "paint")
        XCTAssertEqual(PreisMarken.hidden(changes, done: [0, 1], selected: 2), [0])
        XCTAssertEqual(PreisMarken.hidden(changes, done: [0, 1], selected: 0), [])
        XCTAssertEqual(PreisMarken.hidden(changes, done: [], selected: 2), [])
    }

    /// Dicht beieinander: Jede Anordnung ist frei, oder es gibt keine, dann stehen im Foto nur Nummern.
    func testCrowdedPhotoNeverOverlaps() {
        for step in stride(from: CGFloat(4), through: 60, by: 8) {
            let points: [CGPoint] = (0..<6).map { CGPoint(x: 180 + CGFloat($0 % 3) * step, y: 220 + CGFloat($0 / 3) * step) }
            guard let places = PreisAnordnung.places(wishes(points), frame: air, blocked: clock(air, 68)) else { continue }
            check(places, frame: air, blocked: clock(air, 68))
        }
        let same: [CGPoint] = Array(repeating: CGPoint(x: 200, y: 200), count: 12)
        XCTAssertNil(PreisAnordnung.places(wishes(same), frame: CGSize(width: 160, height: 120), blocked: []), "kein Platz: Rückfall auf Nummern")
    }

    func testNoSpotsMeansNoLabels() {
        XCTAssertEqual(PreisAnordnung.places([], frame: air, blocked: []), [])
        let hidden = PreisAnordnung.anchor(spots: [PhotoSpot(x: -1, y: -1)], selected: nil, image: photo, frame: air)
        XCTAssertEqual(hidden, SpotMap.center)
    }

    /// Passen nicht alle Stellen nebeneinander, bleibt der gewählte Schritt im Bild.
    func testSelectedStepStaysVisibleInNarrowCrop() {
        let frame = CGSize(width: 300, height: 500)
        let wide = [PhotoSpot(x: 3, y: 50), PhotoSpot(x: 97, y: 50)]
        for spot in wide {
            let anchor = PreisAnordnung.anchor(spots: wide, selected: spot, image: photo, frame: frame)
            let point = SpotMap.position(spot, image: photo, frame: frame, anchor: anchor)
            XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(point))
        }
    }
}
