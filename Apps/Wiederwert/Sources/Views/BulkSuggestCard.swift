import SwiftUI
import PhotoCore

/// WW-0113: Vorschlag im Stapel, mehrere Ladenhüter-Preise auf einmal anzupassen. Zwei Wege: ansehen oder „Nicht jetzt“.
struct BulkSuggestCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let count: Int
    let onOpen: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("bulkSuggest.title", count)).textRole(.bodyStrong).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("bulkSuggest.body", Selling.staleDays)).textRole(.body).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            // WW-0125: Hauptknopf der neuen Oberfläche, „Nicht jetzt“ als ruhiger Textknopf; bei größter Schrift untereinander.
            let layout = LargeType.stacks(dynamicTypeSize)
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: style.spacing.s))
                : AnyLayout(HStackLayout(spacing: style.spacing.m))
            layout {
                Button(action: onOpen) { Text(T("bulkSuggest.open")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                TextButton(T("bulkSuggest.later"), strong: false, action: onDismiss)
                    .frame(minHeight: PremiumMetrics.tapTarget)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
