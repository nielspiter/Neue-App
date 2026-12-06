import SwiftUI
import UIKit
import PhotoCore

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
                    // WW-0026 (Leitfaden Frage 15): nur die vier Textrollen (vorher Titel 3 mit 20 pt).
                    .textRole(.title)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundColor(style.primaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: style.spacing.cozy) {
                    if NewSurface.isOn, preview.photos.count > 1 {
                        let labels = ResultForm.photoLabels(count: preview.photos.count)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: style.spacing.s) {
                                ForEach(Array(preview.photos.enumerated()), id: \.offset) { index, data in
                                    if let image = UIImage(data: data) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: 220)
                                            .clipShape(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
                                            .accessibilityLabel(index < labels.count ? labels[index] : T("preview.photo"))
                                    }
                                }
                            }
                        }
                    } else if let data = preview.photo, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: style.thumbnailRadius, style: .continuous))
                            .accessibilityLabel(T("preview.photo"))
                    }
                    Text(preview.title)
                        .textRole(.bodyStrong)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(preview.priceText ?? T("preview.noPrice"))
                        .textRole(.bodyStrong)
                        .foregroundColor(style.accentText.color)
                    Text(preview.text)
                        .textRole(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                if NewSurface.isOn, let fee = preview.feeNote {
                    Text(fee)
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("preview.hint", preview.platform.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: style.spacing.cozy) {
                    SurfacePrimaryButton(action: onShare) {
                        Label(T("result.handover", preview.platform.name), systemImage: "square.and.arrow.up")
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2).multilineTextAlignment(.center)
                    }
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
