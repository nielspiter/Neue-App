import SwiftUI
import UIKit
import PhotoCore

/// Paket WW-0007 (Bauplan WW-6): eigene Seite nach der Übergabe, nur hinter `NewSurface.isOn`.
/// Sie sagt ehrlich „Übergeben, noch nicht online“ und bietet drei Knöpfe. „Online“ setzt allein der Nutzer
/// mit „Ja, ist online“; nichts hier setzt es von selbst. Alle Werte kommen aus `SurfaceStyle.current`.
struct AfterSharePage: View {
    let image: UIImage
    let platformName: String
    /// Stand des abgelegten Teils (`nil`, falls keins da ist).
    let stage: SaleStage?
    /// Gibt es ein weiteres offenes Teil im Stapel?
    let hasNextOpen: Bool
    let canUndo: Bool
    let onOnline: () -> Void
    let onNextOpen: () -> Void
    let onKeepScanning: () -> Void
    let onUndo: () -> Void
    let onBack: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(spacing: style.spacing.l) {
                VStack(spacing: style.spacing.m) {
                    StackDropMark(image: image)
                    Text(T(AfterShare.titleKey(stage: stage)))
                        // WW-0026 (Leitfaden Frage 15): nur die vier Textrollen (vorher Titel 2 mit 22 pt).
                        .textRole(.title)
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T(AfterShare.bodyKey(stage: stage), platformName))
                        .textRole(.body)
                        .foregroundColor(style.secondaryText.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .surfaceCard()

                VStack(spacing: style.spacing.cozy) {
                    if AfterShare.canMarkOnline(stage: stage) {
                        SurfacePrimaryButton(action: onOnline) {
                            Label(T(AfterShare.PageAction.isOnline.titleKey), systemImage: AfterShare.PageAction.isOnline.systemImage)
                        }
                    }
                    Button(action: onNextOpen) {
                        Label(T(AfterShare.PageAction.nextOpen.titleKey), systemImage: AfterShare.PageAction.nextOpen.systemImage)
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    .disabled(!hasNextOpen)
                    .accessibilityHint(hasNextOpen ? "" : T("afterShare.next.hint"))
                    .opacity(hasNextOpen ? 1 : 0.5)
                    Button(action: onKeepScanning) {
                        Label(T(AfterShare.PageAction.keepScanning.titleKey), systemImage: AfterShare.PageAction.keepScanning.systemImage)
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                    if !hasNextOpen {
                        Text(T("afterShare.noNext"))
                            .textRole(.note)
                            .foregroundColor(style.secondaryText.color)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                VStack(spacing: style.spacing.s) {
                    Button(T("afterShare.back"), action: onBack)
                        .textRole(.bodyStrong)
                        .foregroundColor(style.accentText.color)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                    if canUndo {
                        Button(T("result.undo"), action: onUndo)
                            .textRole(.bodyStrong)
                            .foregroundColor(style.accentText.color)
                            .frame(minHeight: PremiumMetrics.tapTarget)
                            .accessibilityHint(T("result.undo.hint"))
                    }
                }
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.l)
        }
        .background(style.background.color.ignoresSafeArea())
    }
}
