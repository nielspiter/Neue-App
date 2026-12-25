import SwiftUI

/// GP-0370/GP-0371: der große Teller auf „Heute“ (`Z2PlateRing`) mit der Zahl in der Mitte: „Verbleibend“, „im Sollbereich“ oder
/// „über dem Sollbereich“. Ein Stück antippen öffnet seine Mahlzeit, die Mitte die Tagesübersicht.
struct Z2PlateDayView: View {
    let plate: Z2PlateDay
    let number: String
    let label: String
    var photos: [UUID: Data] = [:]
    /// Tag im Sollbereich: grüner Rand und grüne Zeile.
    var isFulfilled: Bool = false
    var onOpenMeal: (UUID) -> Void
    var onOpenDay: () -> Void

    static let side: CGFloat = 272
    static let ringWidth: CGFloat = 42
    static let photoSize: CGFloat = 22
    @ScaledMetric(relativeTo: .largeTitle) private var bigNumber: CGFloat = 52
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ZStack {
            Z2PlateRing(plate: plate, side: Self.side, ringWidth: Self.ringWidth, photos: photos, photoSize: Self.photoSize,
                        isFulfilled: isFulfilled)
            VStack(spacing: 0) {
                Text(number)
                    .font(.system(size: bigNumber, weight: .regular, design: style.numberDesign))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                Text(label)
                    .font(.subheadline)
                    .fontWeight(isFulfilled ? .semibold : .regular)
                    .foregroundColor(isFulfilled ? style.balanceGood.color : style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: Self.side - 2 * Self.ringWidth - style.spacing.l)
        }
        .frame(width: Self.side, height: Self.side)
        .contentShape(Circle())
        .gesture(SpatialTapGesture().onEnded { tap in
            if let id = plate.hit(point: tap.location, side: Self.side, ringWidth: Self.ringWidth) {
                onOpenMeal(id)
            } else {
                onOpenDay()
            }
        })
        .padding(Z2PlateRing.outset(side: Self.side))
    }
}
