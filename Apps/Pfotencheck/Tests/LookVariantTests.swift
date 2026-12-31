import CoreGraphics
import PhotoCore
import SwiftUI
import XCTest
@testable import Pfotencheck

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Lage von Foto, Ring und Lupe.
@MainActor
final class LookVariantTests: XCTestCase {
    private let air = CGSize(width: 420, height: 295)
    private let small = CGSize(width: 375, height: 155)
    /// So hoch ist das Bild auf dem iPhone SE etwa, wenn ein Termin offen ist.
    private let shortPhone = CGSize(width: 375, height: 180)

    private func anchors(aspect: Double, head: PhotoBox?) -> PetAnchors {
        PetAnchors(aspect: aspect, subject: .full, head: head, points: [:])
    }

    private func isInside(_ point: CGPoint, _ size: CGSize) -> Bool { CGRect(origin: .zero, size: size).contains(point) }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Beispielfoto mit gezeigter Pfote: Kopf und Stelle im Bild, die Lupe weicht nach links aus und lässt den Ring frei.
    func testPawPictureKeepsHeadAndRingFree() throws {
        let portrait = try XCTUnwrap(DemoPet.boldPortrait(isCalm: false))
        let spot = try XCTUnwrap(portrait.anchors.point(.paw, side: .left))
        let head: CGRect = try XCTUnwrap(portrait.anchors.head).rect
        for (size, diameter) in [(air, CGFloat(184)), (small, CGFloat(130)), (shortPhone, CGFloat(110))] {
            let isRight = BoldStartMath.isRight(portrait.anchors, spot: spot, hasCutout: false, size: size, diameter: diameter)
            XCTAssertFalse(isRight, "rechts läge sie auf der Pfote")
            let place = BoldStartMath.place(portrait.anchors, spot: spot, hasCutout: false, size: size, diameter: diameter, isRight: isRight)
            XCTAssertTrue(isInside(place.ring, size))
            XCTAssertGreaterThan(BoldStartMath.gap(place.ring, place.loupe, diameter: place.diameter), 14)
            let eyes: CGFloat = place.stage.frame.minY + place.stage.frame.height * head.midY
            XCTAssertGreaterThan(eyes, 0, "das Gesicht bleibt im Bild")
            XCTAssertLessThanOrEqual(place.stage.frame.minX, 0.5, "kein leerer Streifen links")
            XCTAssertGreaterThanOrEqual(place.stage.frame.maxX, size.width - 0.5, "kein leerer Streifen rechts")
        }
    }

    /// Nichts offen: Auge oben im Bild, Lupe wie im Entwurf rechts.
    func testCalmPictureHasLoupeOnTheRight() throws {
        let portrait = try XCTUnwrap(DemoPet.boldPortrait(isCalm: true))
        let spot = try XCTUnwrap(portrait.anchors.point(.eye, side: nil))
        let size = CGSize(width: 420, height: 361)
        XCTAssertTrue(BoldStartMath.isRight(portrait.anchors, spot: spot, hasCutout: false, size: size, diameter: 184))
        let place = BoldStartMath.place(portrait.anchors, spot: spot, hasCutout: false, size: size, diameter: 184, isRight: true)
        XCTAssertEqual(place.diameter, 184)
        XCTAssertEqual(place.loupe.x, 308, accuracy: 0.5)
        XCTAssertTrue(isInside(place.ring, size))
    }

    /// Hohes Foto, Kopf ganz oben, Pfote ganz unten: Mit Ausschnitt steht das ganze Tier neben der Lupe.
    func testWholeAnimalWhenHeadAndPawAreFarApart() {
        let spot = PhotoPoint(x: 0.36, y: 0.93)
        let place = BoldStartMath.place(DemoPet.dogAnchors, spot: spot, hasCutout: true, size: air, diameter: 184, isRight: true)
        XCTAssertTrue(place.usesCutout)
        XCTAssertTrue(isInside(place.ring, air))
        XCTAssertGreaterThan(BoldStartMath.gap(place.ring, place.loupe, diameter: place.diameter), 0)
    }

    /// iPhone SE mit Termin: Vom Kopf wäre zu wenig zu sehen. Ohne Ausschnitt gilt der bisherige Aufbau, mit Ausschnitt steht das ganze Tier
    /// neben der Lupe. Auf dem iPhone Air bleibt alles, wie es war.
    func testHeadIsNeverCutOff() throws {
        let portrait = try XCTUnwrap(DemoPet.boldPortrait(isCalm: false))
        let spot = try XCTUnwrap(portrait.anchors.point(.paw, side: .left))
        for size in [small, shortPhone] {
            XCTAssertTrue(BoldStartMath.isTooTight(portrait.anchors, spot: spot, hasCutout: false, size: size))
            XCTAssertFalse(BoldStartMath.isTooTight(portrait.anchors, spot: spot, hasCutout: true, size: size))
            for isRight in [true, false] {
                let place = BoldStartMath.place(portrait.anchors, spot: spot, hasCutout: true, size: size, diameter: 110, isRight: isRight)
                XCTAssertTrue(place.usesCutout)
                XCTAssertEqual(BoldStartMath.headShare(portrait.anchors, frame: place.stage.frame, size: size), 1, accuracy: 0.01)
                XCTAssertEqual(place.loupe.x > size.width / 2, isRight, "die Lupe steht, wo die Beschriftung sie erwartet")
            }
        }
        XCTAssertFalse(BoldStartMath.isTooTight(portrait.anchors, spot: spot, hasCutout: false, size: air))
        XCTAssertFalse(BoldStartMath.place(portrait.anchors, spot: spot, hasCutout: true, size: air, diameter: 184, isRight: false).usesCutout)
    }

    /// Nichts offen: Auge und Kopf passen auch auf dem iPhone SE ganz ins Bild.
    func testCalmPictureKeepsTheNewLookOnSmallPhones() throws {
        let portrait = try XCTUnwrap(DemoPet.boldPortrait(isCalm: true))
        let spot = try XCTUnwrap(portrait.anchors.point(.eye, side: nil))
        for size in [air, small, shortPhone] {
            XCTAssertFalse(BoldStartMath.isTooTight(portrait.anchors, spot: spot, hasCutout: false, size: size))
        }
        let unknown = anchors(aspect: 0.75, head: nil)
        XCTAssertFalse(BoldStartMath.isTooTight(unknown, spot: PhotoPoint(x: 0.5, y: 0.9), hasCutout: false, size: small), "kein Kopf erkannt")
    }

    /// iPhone SE mit Termin: Im bisherigen Aufbau steht der freigestellte Beispielhund groß da, die Pfote liegt unter dem Bild
    /// und erscheint darum als eigenes Foto daneben.
    func testFallbackShowsTheCutOutDog() throws {
        let look = try XCTUnwrap(DemoPet.dogLook())
        XCTAssertTrue(look.isCutout)
        XCTAssertEqual(look.anchors, DemoPet.dogAnchors)
        let paw = try XCTUnwrap(look.anchors.point(.paw, side: .left))
        let size = CGSize(width: 375, height: 250)
        let stage = PhotoStage.head(look.anchors, isCutout: true, in: size)
        XCTAssertGreaterThan(stage.place(paw).y, size.height)
    }

    /// Derselbe Aufbau mit Tierwahl und Lupe: Der Kopf ist ganz zu sehen, der Knopf „Mia“ liegt nicht auf dem Ohr und die Lupe nicht auf dem Gesicht.
    func testFallbackHeadIsClearOfButtonAndLoupe() throws {
        let metrics = BoldStartMetrics(height: 598, isLarge: false)
        let look = try XCTUnwrap(DemoPet.dogLook())
        let head: CGRect = try XCTUnwrap(look.anchors.head).rect
        for height in [CGFloat(176), 200, 230, 280] {
            let size = CGSize(width: 375, height: height)
            let stage = BoldStartMath.besideLoupe(look.anchors, isCutout: true, size: size, diameter: metrics.loupe)
            let frame: CGRect = stage.frame
            let face = CGRect(x: frame.minX + frame.width * head.minX, y: frame.minY + frame.height * head.minY,
                              width: frame.width * head.width, height: frame.height * head.height)
            XCTAssertGreaterThanOrEqual(face.minY, BoldStartMath.headerReach - 0.5, "\(height)")
            XCTAssertLessThanOrEqual(face.maxY, height + 0.5, "\(height)")
            XCTAssertLessThanOrEqual(face.maxX, size.width, "\(height)")
            let loupe: CGPoint = BoldStartMath.loupeCenter(size, diameter: metrics.loupe, isRight: false)
            XCTAssertGreaterThan(face.minX, loupe.x + metrics.loupe / 2, "\(height)")
            XCTAssertGreaterThanOrEqual(frame.minY + frame.height * CGFloat(look.anchors.subject.maxY), height - 0.5, "hängt nicht in der Luft")
        }
    }

    /// Ein Foto ohne Ausschnitt füllt seinen Rahmen unter der Tierwahl.
    func testFallbackPhotoStartsBelowTheButton() {
        let size = CGSize(width: 375, height: 230)
        for head in [nil, PhotoBox(x: 0.3, y: 0.05, width: 0.3, height: 0.25)] {
            let stage = BoldStartMath.besideLoupe(anchors(aspect: 0.75, head: head), isCutout: false, size: size, diameter: 110)
            XCTAssertEqual(stage.clip?.minY, BoldStartMath.headerReach)
            XCTAssertEqual(stage.clip?.maxY, size.height)
        }
    }

    /// Ohne Befund verbindet keine Linie Ring und Lupe: Sie liefe über Hals und Körper.
    func testOnlyFindingsHaveALine() throws {
        let look = try XCTUnwrap(DemoPet.sofaLook())
        let eye = try XCTUnwrap(look.anchors.point(.eye, side: nil))
        var spot = BoldSpot(photo: look, point: eye, color: .gray, name: "", source: "")
        XCTAssertFalse(spot.showsLine)
        spot.detail = look.image
        XCTAssertTrue(spot.showsLine)
    }

    /// Luft zwischen Befund und Überschrift und zwischen der Zeile mit den Gratis-Checks und der Leiste.
    func testRoomAroundHeadingAndFreeLine() {
        let tall = BoldStartMetrics(height: 761, isLarge: false)
        XCTAssertGreaterThanOrEqual(tall.headingTop, 20)
        XCTAssertGreaterThanOrEqual(tall.bottom, 18)
    }

    /// Wo auch immer die Stelle liegt: Der Ring bleibt im Bild und das Foto füllt es ganz, ohne leeren Streifen.
    func testRingAlwaysInsideThePicture() {
        for aspect in [0.5, 0.75, 1.0, 1.5, 2.2] {
            for head in [nil, PhotoBox(x: 0.3, y: 0.05, width: 0.3, height: 0.25)] {
                let anchors = anchors(aspect: aspect, head: head)
                for x in stride(from: 0.02, through: 0.98, by: 0.12) {
                    for y in stride(from: 0.02, through: 0.98, by: 0.12) {
                        for size in [air, small, shortPhone] {
                            let covered = BoldStartMath.cover(anchors, spot: PhotoPoint(x: x, y: y), size: size)
                            let ring: CGPoint = covered.stage.place(PhotoPoint(x: x, y: y))
                            let field = CGRect(origin: .zero, size: size).insetBy(dx: -1, dy: -1)
                            XCTAssertTrue(field.contains(ring), "\(aspect) \(x) \(y)")
                            XCTAssertGreaterThanOrEqual(covered.stage.frame.maxY, size.height - 1)
                            XCTAssertLessThanOrEqual(covered.stage.frame.minY, 1)
                            XCTAssertLessThanOrEqual(covered.stage.frame.minX, 1)
                            XCTAssertGreaterThanOrEqual(covered.stage.frame.maxX, size.width - 1)
                        }
                    }
                }
            }
        }
    }

    /// Der vergrößerte Ausschnitt füllt die Lupe immer ganz.
    func testZoomFillsTheLoupe() {
        let stage = PhotoStage(frame: CGRect(x: 0, y: 0, width: 420, height: 300))
        for x in [0.0, 0.5, 1.0] {
            for y in [0.0, 0.5, 1.0] {
                let frame = BoldStartMath.zoomed(stage, anchors: anchors(aspect: 1.4, head: nil), point: PhotoPoint(x: x, y: y), side: 160)
                XCTAssertLessThanOrEqual(frame.minX, 0)
                XCTAssertLessThanOrEqual(frame.minY, 0)
                XCTAssertGreaterThanOrEqual(frame.maxX, 159.9)
                XCTAssertGreaterThanOrEqual(frame.maxY, 159.9)
            }
        }
    }

    func testMetricsMoveTogetherOnSmallPhones() {
        let small = BoldStartMetrics(height: 598, isLarge: false), tall = BoldStartMetrics(height: 761, isLarge: false)
        XCTAssertTrue(small.isCompact)
        XCTAssertFalse(tall.isCompact)
        XCTAssertEqual(tall.loupe, 184)
        XCTAssertEqual(tall.overhang, 74, accuracy: 0.5)
        XCTAssertLessThan(small.leastPicture, tall.leastPicture)
        // Nur das niedrige iPhone SE wird noch enger, das iPhone mini bleibt, wie es war.
        let mini = BoldStartMetrics(height: 679, isLarge: false)
        XCTAssertTrue(small.isShort)
        XCTAssertFalse(mini.isShort)
        XCTAssertFalse(tall.isShort)
        XCTAssertFalse(BoldStartMetrics(height: 598, isLarge: true).isShort, "große Schrift hat eigene Maße")
        XCTAssertEqual(mini.loupe, 130)
        XCTAssertEqual(mini.bottom, 8)
        XCTAssertLessThan(small.loupe, mini.loupe)
        XCTAssertLessThan(small.leastPicture, mini.leastPicture)
        XCTAssertGreaterThan(small.bottom, mini.bottom)
    }
}
