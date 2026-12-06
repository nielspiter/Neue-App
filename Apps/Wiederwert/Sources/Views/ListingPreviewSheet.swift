import SwiftUI
import UIKit

/// Paket WW-0006 (Bauplan WW-5): Blatt „So sieht dein Inserat aus“. Nur Anzeige; geteilt wird erst mit dem Knopf.
/// Alle Werte kommen aus `SurfaceStyle.current`, der Inhalt aus `ListingPreview` (= `HandoverPayload`).
struct ListingPreviewSheet: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let preview: ListingPreview
    let onShare: () -> Void
    let onBack: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("preview.title"))
                    .font(.title3.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: style.spacing.s + style.spacing.xs) {
                    if let data = preview.photo, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
                            .accessibilityLabel(T("preview.photo"))
                    }
                    Text(preview.title)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(preview.priceText ?? T("preview.noPrice"))
                        .font(.headline)
                        .foregroundColor(style.accentText.color)
                    Text(preview.text)
                        .font(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                if NewSurface.isOn, let fee = preview.feeNote {
                    Text(fee)
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("preview.hint", preview.platform.name))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: style.spacing.s + style.spacing.xs) {
                    Button(action: onShare) {
                        Label(T("result.handover", preview.platform.name), systemImage: "square.and.arrow.up")
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2).multilineTextAlignment(.center)
                    }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    Button(action: onBack) {
                        Label(T("preview.back"), systemImage: "pencil")
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                }
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.l)
        }
        .background(style.background.color.ignoresSafeArea())
    }
}
