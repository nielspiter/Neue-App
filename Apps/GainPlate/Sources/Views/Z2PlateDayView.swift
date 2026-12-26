import SwiftUI
import UIKit

/// GP-0374: der große Teller auf „Heute“. Ein Stück antippen öffnet seine Mahlzeit, alles andere die Tagesübersicht.
struct Z2PlateDayView: View {
    let plate: Z2PlateDay
    var photos: [UUID: UIImage] = [:]
    var onOpenMeal: (UUID) -> Void
    var onOpenDay: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    static let standardSide: CGFloat = 280
    static let largeSide: CGFloat = 286
    /// In den drei größten Stufen: Darunter stehen im ersten Bild noch „Zielbereich“ und seine Grenzen.
    static let largestSide: CGFloat = 184

    /// Was auf „Heute“ in üblicher Schrift außer dem Teller ins erste Bild gehört: Kopf, Woche, Zahl, Satz, Nährwerte und Leiste.
    static let besidesPlate: CGFloat = 572

    /// 280 pt, in der Ecke links oben steht der Zielbereich; bei Bedienungshilfen-Schriftgrößen 286, in den größten 184. GP-0379: Auf niedrigen
    /// Bildschirmen kleiner (nie unter 200), damit Eiweiß, Kohlenhydrate und Fett noch im ersten Bild stehen.
    static func side(isAccessibilitySize: Bool, isLargest: Bool = false, screen: CGSize = UIScreen.main.bounds.size) -> CGFloat {
        let room: CGFloat = max(screen.width - 40, 200)
        guard !isAccessibilitySize else { return min(isLargest ? largestSide : largeSide, room) }
        return min(standardSide, room, max(screen.height - besidesPlate, 200))
    }

    var body: some View {
        // Größte Schrift: Worte in 15 pt auf dem Teller wären dort unlesbar; sie stehen darunter.
        let side: CGFloat = Self.side(isAccessibilitySize: typeSize.isAccessibilitySize, isLargest: typeSize >= .accessibility3)
        Z2PlateRing(plate: plate, side: side, photos: photos, showsWords: !typeSize.isAccessibilitySize)
            .contentShape(Circle())
            .gesture(SpatialTapGesture().onEnded { tap in
                if let id = Self.meal(at: tap.location, plate: plate, side: side) {
                    onOpenMeal(id)
                } else {
                    onOpenDay()
                }
            })
    }

    /// Ende der feinen Linie am Zielbogen, bezogen auf den Teller: die Außenkante der Kapsel in ihrer Mitte. `nil` ohne
    /// Zielbereich, über ihm (dann zeigt kein Bogen mehr auf ihn) oder wenn er nicht oben links liegt.
    static func bandPoint(plate: Z2PlateDay, side: CGFloat) -> CGPoint? {
        guard let start = plate.bandStart, let end = plate.bandEnd, plate.level != .over else { return nil }
        let turn: Double = (start + end) / 2
        guard turn > 0.75, turn < 1 else { return nil }
        let half: CGFloat = side / 2
        return Z2PlateRing.point(turn: turn, distance: half * 0.915 + Z2PlateRing.rimWidth(side: side) * 0.62, middle: half)
    }

    /// Mahlzeit unter dem Finger: von der Mitte bis zum Rand des Porzellans.
    static func meal(at point: CGPoint, plate: Z2PlateDay, side: CGFloat) -> UUID? {
        plate.hit(point: point, side: side, ringWidth: side / 2, slack: 0)
    }
}
