import SwiftUI
import UIKit

/// GP-0374: der große Teller auf „Heute“. Ein Stück antippen öffnet seine Mahlzeit, alles andere die Tagesübersicht.
struct Z2PlateDayView: View {
    let plate: Z2PlateDay
    var photos: [UUID: UIImage] = [:]
    var onOpenMeal: (UUID) -> Void
    var onOpenDay: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    static let standardSide: CGFloat = 232
    static let largeSide: CGFloat = 286

    /// 232 pt, links davon ist Platz für den Zielbereich; bei Bedienungshilfen-Schriftgrößen 286.
    static func side(isAccessibilitySize: Bool, screen: CGFloat = UIScreen.main.bounds.width) -> CGFloat {
        let room: CGFloat = max(screen - 40, 200)
        return min(isAccessibilitySize ? largeSide : standardSide, room)
    }

    var body: some View {
        // Größte Schrift: Worte in 15 pt auf dem Teller wären dort unlesbar; sie stehen darunter.
        let side: CGFloat = Self.side(isAccessibilitySize: typeSize.isAccessibilitySize)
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

    /// So weit steht der Teller rechts der Mitte, damit links der Zielbereich Platz hat.
    static let shift: CGFloat = 12.5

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
