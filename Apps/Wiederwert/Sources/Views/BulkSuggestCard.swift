import SwiftUI
import PhotoCore

/// WW-0113: Vorschlag im Stapel, mehrere Ladenhüter-Preise auf einmal anzupassen. Zwei Wege: ansehen oder „Nicht jetzt“.
struct BulkSuggestCard: View {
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
            HStack(spacing: style.spacing.m) {
                Button(T("bulkSuggest.open"), action: onOpen)
                    .buttonStyle(.borderedProminent)
                Button(T("bulkSuggest.later"), action: onDismiss)
                    .buttonStyle(.borderless)
            }
            .frame(minHeight: PremiumMetrics.tapTarget)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
