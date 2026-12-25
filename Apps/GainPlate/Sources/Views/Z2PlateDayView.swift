import SwiftUI
import UIKit

/// GP-0374: der große Teller auf „Heute“. Ein Stück antippen öffnet seine Mahlzeit, alles andere die Tagesübersicht.
struct Z2PlateDayView: View {
    let plate: Z2PlateDay
    var photos: [UUID: UIImage] = [:]
    var onOpenMeal: (UUID) -> Void
    var onOpenDay: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    static let standardSide: CGFloat = 261

    /// 261 pt; bei Bedienungshilfen-Schriftgrößen die ganze Breite der Seite (höchstens 353).
    static func side(isAccessibilitySize: Bool, screen: CGFloat = UIScreen.main.bounds.width) -> CGFloat {
        let room: CGFloat = max(screen - 40, 200)
        return min(isAccessibilitySize ? 353 : standardSide, room)
    }

    var body: some View {
        let side: CGFloat = Self.side(isAccessibilitySize: typeSize.isAccessibilitySize)
        Z2PlateRing(plate: plate, side: side, photos: photos, showsWords: true, largeWords: typeSize.isAccessibilitySize)
            .contentShape(Circle())
            .gesture(SpatialTapGesture().onEnded { tap in
                if let id = Self.meal(at: tap.location, plate: plate, side: side) {
                    onOpenMeal(id)
                } else {
                    onOpenDay()
                }
            })
    }

    /// Mahlzeit unter dem Finger: von der Mitte bis zum Rand des Porzellans.
    static func meal(at point: CGPoint, plate: Z2PlateDay, side: CGFloat) -> UUID? {
        plate.hit(point: point, side: side, ringWidth: side / 2, slack: 0)
    }
}
