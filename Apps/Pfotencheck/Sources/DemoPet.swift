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
            "eye.right": at(397, 190), "eye.left": at(546, 183), "ear.right": at(290, 176), "ear.left": at(628, 174),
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
}
