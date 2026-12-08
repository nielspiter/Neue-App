import SwiftUI
import PhotoCore

/// GP-0188: leerer Zustand der Karte „Soll und Ist“. Gleiche Überschrift, ein Satz, Farben und Maße nur aus `SurfaceStyle`.
struct Z2PlanCourseWaitingCard: View {
    let missing: Int
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp182.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(Z2PlanCourseWaiting.line(missing: missing))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}
