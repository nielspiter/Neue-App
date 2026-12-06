import SwiftUI
import PhotoCore

/// GP-0128 (D290, Stufe 2): ehrliche Karte, wenn das Speichern nicht geklappt hat. Sagt, dass nichts gespeichert wurde und
/// dass die Eingaben noch da sind, und bietet „Nochmal“. Farben und Maße nur über `SurfaceStyle`; ohne Wertung.
struct Z2SaveFailedCard: View {
    let onRetry: () -> Void
    @ScaledMetric(relativeTo: .body) private var minTap: CGFloat = 48

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Label(T(Z2SaveGuard.titleKey), systemImage: "exclamationmark.circle")
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T(Z2SaveGuard.bodyKey))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button(T(Z2SaveGuard.retryKey), action: onRetry)
                .buttonStyle(SurfaceSecondaryButtonStyle())
                .frame(minHeight: max(minTap, 44))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .contain)
    }
}
