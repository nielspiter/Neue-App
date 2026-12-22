import SwiftUI
import UIKit

/// GP-0370: zeichnet `Z2PlateDay`. Mitte: die große Zahl „Verbleibend“ (bzw. „Über dem Tagesziel“). Ein Stück antippen öffnet
/// seine Mahlzeit, die Mitte die Tagesübersicht. Farben nur aus `SurfaceStyle`, kein Verlauf.
struct Z2PlateDayView: View {
    let plate: Z2PlateDay
    let number: String
    let label: String
    var photos: [UUID: Data] = [:]
    var onOpenMeal: (UUID) -> Void
    var onOpenDay: () -> Void

    static let side: CGFloat = 256
    static let ringWidth: CGFloat = 30
    static let photoSize: CGFloat = 26
    static let bandWidth: CGFloat = 4
    @ScaledMetric(relativeTo: .largeTitle) private var bigNumber: CGFloat = 48
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ZStack {
            // Tellerrand (noch frei)
            ring(from: 0, to: 1).stroke(style.cardBorder.color, lineWidth: Self.ringWidth)
            ForEach(plate.segments) { segment in
                let gap: Double = segment.length > 0.016 ? 0.004 : 0
                ring(from: segment.start, to: segment.end - gap)
                    .stroke(style.accent(for: .protein).color.opacity(0.42), lineWidth: Self.ringWidth)
                ring(from: segment.start, to: min(segment.proteinEnd, segment.end - gap))
                    .stroke(style.accent(for: .protein).color, lineWidth: Self.ringWidth)
            }
            // Sollbereich: schmaler grüner Bogen an der Innenkante
            if let start = plate.bandStart, let end = plate.bandEnd {
                Circle()
                    .inset(by: Self.ringWidth + Self.bandWidth * 1.5)
                    .trim(from: start, to: end)
                    .stroke(style.balanceGood.color, style: StrokeStyle(lineWidth: Self.bandWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            ForEach(plate.photoSegments(diameter: Self.photoSize, side: Self.side, ringWidth: Self.ringWidth)) { segment in
                if let data = photos[segment.id], let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: Self.photoSize, height: Self.photoSize)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(style.card.color, lineWidth: 2))
                        .position(Z2PlateDay.position(of: segment.middle, side: Self.side, ringWidth: Self.ringWidth))
                }
            }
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
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: Self.side - 2 * Self.ringWidth - 6 * Self.bandWidth - style.spacing.l)
        }
        .frame(width: Self.side, height: Self.side)
        .z2FillAnimation(value: plate)
        .contentShape(Circle())
        .gesture(SpatialTapGesture().onEnded { tap in
            if let id = plate.hit(point: tap.location, side: Self.side, ringWidth: Self.ringWidth) {
                onOpenMeal(id)
            } else {
                onOpenDay()
            }
        })
    }

    private func ring(from start: Double, to end: Double) -> some Shape {
        Circle()
            .inset(by: Self.ringWidth / 2)
            .trim(from: start, to: max(end, start))
            .rotation(.degrees(-90))
    }
}
