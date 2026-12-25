import SwiftUI
import UIKit

/// Der Beispielhund und die Beispielkatze (Resources/Samples/LIZENZEN.md). Die Punkte sind von Hand gesetzt, nicht erkannt:
/// Begrüßung und Bildschirmfotos sehen damit auf jedem Gerät gleich aus. Bello sitzt uns zugewandt, seine rechte Seite ist links im Bild.
enum DemoPet {
    static func data(_ name: String, _ ending: String = "jpg") -> Data? {
        Bundle.main.url(forResource: name, withExtension: ending).flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ name: String, _ ending: String = "jpg") -> UIImage? { data(name, ending).flatMap { UIImage(data: $0) } }

    static let dogAnchors: PetAnchors = {
        func at(_ x: Double, _ y: Double) -> PhotoPoint { PhotoPoint(x: x / 1000, y: y / 1313) }
        return PetAnchors(
            aspect: 1000.0 / 1313.0,
            subject: PhotoBox(x: 59.0 / 1000.0, y: 132.0 / 1313.0, width: 835.0 / 1000.0, height: 1058.0 / 1313.0),
            head: PhotoBox(x: 340.0 / 1000.0, y: 132.0 / 1313.0, width: 357.0 / 1000.0, height: 268.0 / 1313.0),
            points: [
                "eye.right": at(530, 223), "eye.left": at(650, 226), "ear.right": at(404, 240), "ear.left": at(684, 266),
                "mouth": at(600, 380), "nose": at(635, 272), "paw.right": at(484, 1082), "paw.left": at(862, 1090),
                "leg": at(780, 940), "belly": at(250, 860)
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
