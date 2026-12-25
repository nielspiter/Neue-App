import SwiftUI
import UIKit

/// Der Beispielhund und die Beispielkatze (Resources/Samples/LIZENZEN.md). Die Punkte sind von Hand gesetzt, nicht erkannt:
/// Begrüßung und Bildschirmfotos sehen damit auf jedem Gerät gleich aus. Bello schaut in die Kamera, seine rechte Seite ist links im Bild.
enum DemoPet {
    static func data(_ name: String, _ ending: String = "jpg") -> Data? {
        Bundle.main.url(forResource: name, withExtension: ending).flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ name: String, _ ending: String = "jpg") -> UIImage? { data(name, ending).flatMap { UIImage(data: $0) } }

    static let dogAnchors: PetAnchors = {
        func at(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 731, y: y / 960) }
        return PetAnchors(
            aspect: 731.0 / 960.0,
            subject: PhotoBox(x: 205.0 / 731.0, y: 45.0 / 960.0, width: 390.0 / 731.0, height: 880.0 / 960.0),
            head: PhotoBox(x: 228.0 / 731.0, y: 40.0 / 960.0, width: 289.0 / 731.0, height: 190.0 / 960.0),
            points: [
                "eye.right": at(283, 98), "eye.left": at(372, 102), "ear.right": at(244, 162), "ear.left": at(480, 150),
                "mouth": at(345, 214), "nose": at(272, 146), "paw.right": at(236, 885), "paw.left": at(405, 900),
                "leg": at(262, 745), "belly": at(518, 622)
            ])
    }()

    static let catAnchors = PetAnchors(
        aspect: 799.0 / 960.0, subject: .full,
        head: PhotoBox(x: 110.0 / 799.0, y: 80.0 / 960.0, width: 640.0 / 799.0, height: 640.0 / 960.0), points: [:])

    static func portrait(_ species: Species) -> Portrait? {
        if species == .cat { return data("demo-katze").map { Portrait(photo: $0, cutout: nil, anchors: catAnchors) } }
        return data("demo-hund").map { Portrait(photo: $0, cutout: data("demo-hund-frei", "webp"), anchors: dogAnchors) }
    }

    /// Nur für die Frage „Worauf achten?“: Punkte von Hand auf dem Katzenfoto. Sie schaut in die Kamera, ihre linke Seite ist rechts im Bild.
    static func catLook() -> PetLook? {
        guard let photo = image("demo-katze") else { return nil }
        var anchors = catAnchors
        anchors.points = [
            "eye.left": PhotoPoint(x: 492.0 / 799.0, y: 462.0 / 960.0), "ear.right": PhotoPoint(x: 245.0 / 799.0, y: 170.0 / 960.0),
            "mouth": PhotoPoint(x: 352.0 / 799.0, y: 645.0 / 960.0)
        ]
        return PetLook(image: photo, isCutout: false, anchors: anchors)
    }

    static func dogLook() -> PetLook? { portrait(.dog).flatMap { PetLook($0) } }
}
