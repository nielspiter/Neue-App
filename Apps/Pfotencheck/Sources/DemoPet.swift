import SwiftUI
import UIKit

/// Der Beispielhund und die Beispielkatze (Resources/Samples/LIZENZEN.md). Die Punkte sind von Hand gesetzt, nicht erkannt:
/// Begrüßung und Bildschirmfotos sehen damit auf jedem Gerät gleich aus. Beide sitzen uns zugewandt, ihre rechte Seite ist links im Bild.
enum DemoPet {
    static func data(_ name: String, _ ending: String = "jpg") -> Data? {
        Bundle.main.url(forResource: name, withExtension: ending).flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ name: String, _ ending: String = "jpg") -> UIImage? { data(name, ending).flatMap { UIImage(data: $0) } }

    private static func at(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 1024, y: y / 1536) }

    private static func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> PhotoBox {
        PhotoBox(x: x / 1024, y: y / 1536, width: width / 1024, height: height / 1536)
    }

    static let dogAnchors = PetAnchors(
        aspect: 1024.0 / 1536.0, subject: box(236, 68, 646, 1399), head: box(232, 64, 450, 312),
        points: [
            "eye.right": at(397, 190), "eye.left": at(546, 183), "ear.right": at(290, 176), "ear.left": at(615, 165),
            "mouth": at(507, 345), "nose": at(507, 290), "paw.right": at(365, 1428), "paw.left": at(499, 1432),
            "leg": at(365, 1090), "belly": at(665, 960)
        ])

    static let catAnchors = PetAnchors(
        aspect: 1024.0 / 1536.0, subject: box(207, 36, 667, 1441), head: box(205, 30, 393, 420),
        points: [
            "eye.right": at(347, 281), "eye.left": at(492, 279), "ear.right": at(272, 125), "ear.left": at(544, 125),
            "mouth": at(430, 410), "nose": at(431, 367), "paw.right": at(358, 1420), "paw.left": at(456, 1420),
            "leg": at(345, 1180), "belly": at(700, 900)
        ])

    static func portrait(_ species: Species) -> Portrait? {
        let name = species == .cat ? "demo-katze" : "demo-hund"
        return data(name).map {
            Portrait(photo: $0, cutout: data(name + "-frei", "webp"), anchors: species == .cat ? catAnchors : dogAnchors)
        }
    }

    static func catLook() -> PetLook? { portrait(.cat).flatMap { PetLook($0) } }
    static func dogLook() -> PetLook? { portrait(.dog).flatMap { PetLook($0) } }

    // MARK: Handyfotos

    /// Wo nichts am Tier markiert wird (Profil, Tierwahl, Einstieg), stehen gewöhnliche Handyfotos: der Hund auf dem Sofa.
    static func sofaLook() -> PetLook? {
        func px(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 1536, y: y / 1024) }
        let head = PhotoBox(x: 437.0 / 1536, y: 40.0 / 1024, width: 560.0 / 1536, height: 371.0 / 1024)
        let points: [String: PhotoPoint] = [
            "eye.right": px(647, 183), "eye.left": px(821, 170), "ear.right": px(521, 165), "ear.left": px(920, 155),
            "nose": px(775, 300), "mouth": px(775, 370), "paw.right": px(320, 935), "paw.left": px(505, 930)
        ]
        return photoLook("demo-sofa", PetAnchors(aspect: 1536.0 / 1024, subject: .full, head: head, points: points))
    }

    /// Begrüßung und leere Akte: Der Hund zeigt die Unterseite der linken Pfote. Der Ring sitzt genau auf der geröteten Haut.
    static func pawLook() -> PetLook? {
        let points: [String: PhotoPoint] = ["paw.left": PhotoPoint(x: 745.0 / 1024, y: 745.0 / 1224)]
        return photoLook("demo-pfote-ganz", PetAnchors(aspect: 1024.0 / 1224, subject: .full, head: nil, points: points))
    }

    /// Die Katze am Fenster. Der Kopf-Rahmen hat Luft über den Ohren, damit kein Kreis sie beschneidet.
    static func windowLook() -> PetLook? {
        func px(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 1040, y: y / 780) }
        let head = PhotoBox(x: 150.0 / 1040, y: 136.0 / 780, width: 328.0 / 1040, height: 328.0 / 780)
        let points: [String: PhotoPoint] = [
            "eye.right": px(275, 329), "eye.left": px(371, 326), "ear.right": px(209, 215), "ear.left": px(415, 215),
            "nose": px(326, 393), "mouth": px(326, 425)
        ]
        return photoLook("demo-katze-fenster", PetAnchors(aspect: 1040.0 / 780, subject: .full, head: head, points: points))
    }

    /// Neue Gestaltung von „Start“, nur für Bildschirmfotos. Offene Stelle: Der Hund zeigt die Unterseite der linken Pfote, dieselbe Seite wie auf
    /// dem Kontrollfoto und ebenso fast abgeheilt (`demo-pfote-ganz-kontrolle`). Nichts offen: der Hund auf dem Sofa.
    static func boldPortrait(isCalm: Bool) -> Portrait? {
        if isCalm {
            guard let photo = data("demo-sofa"), let anchors = sofaLook()?.anchors else { return nil }
            return Portrait(photo: photo, cutout: nil, anchors: anchors)
        }
        func px(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 1024, y: y / 1224) }
        let head = PhotoBox(x: 50.0 / 1024, y: 205.0 / 1224, width: 645.0 / 1024, height: 435.0 / 1224)
        let points: [String: PhotoPoint] = [
            "eye.right": px(280, 374), "eye.left": px(500, 369), "ear.right": px(111, 375), "ear.left": px(626, 370),
            "nose": px(437, 525), "mouth": px(437, 598), "paw.left": px(745, 745)
        ]
        let anchors = PetAnchors(aspect: 1024.0 / 1224, subject: .full, head: head, points: points)
        return data("demo-pfote-ganz-kontrolle").map { Portrait(photo: $0, cutout: nil, anchors: anchors) }
    }

    /// Seitenverkehrt: Aus der rechten Beispielpfote wird die linke.
    static func mirrored(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        return UIGraphicsImageRenderer(size: image.size, format: format).image { renderer in
            renderer.cgContext.translateBy(x: image.size.width, y: 0)
            renderer.cgContext.scaleBy(x: -1, y: 1)
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    /// Der Kopf mit Luft rundum, für den kleinen runden Ausschnitt; `roundFace` ergibt genau das ganze Bild.
    static func portraitLook() -> PetLook? {
        let head = PhotoBox(x: 0.1, y: 0.1, width: 0.8, height: 0.8)
        return photoLook("demo-hund-kopf", PetAnchors(aspect: 1, subject: .full, head: head, points: [:]))
    }

    private static func photoLook(_ name: String, _ anchors: PetAnchors) -> PetLook? {
        image(name).map { PetLook(image: $0, isCutout: false, anchors: anchors) }
    }

    /// Gesichter der Beispieltiere, nach Kennung ihres Fotos. Nur `ScreenshotSupport` trägt hier etwas ein, sonst leer.
    static var faces: [String: PetLook] = [:]

    /// Bild für den bisherigen Aufbau, nach Kennung des Fotos: Fällt die neue Gestaltung zurück (iPhone SE mit Termin), steht dort wieder der
    /// große freigestellte Hund. Auch hier trägt nur `ScreenshotSupport` etwas ein, sonst leer.
    static var usual: [String: PetLook] = [:]
}
