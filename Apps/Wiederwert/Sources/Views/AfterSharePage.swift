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
    /// WW-0048: Plattform für „Foto sichern und Plattform öffnen“. `nil`: Knopf und Hinweise entfallen (wie bisher).
    var platform: ListingPlatform? = nil
    /// WW-0048 (W-13): Pflichtangaben, die der Plattform im Inserat noch fehlen.
    var gaps: [PlatformGap] = []
    /// WW-0048: Mängel als eine Zeile (`Selling.flawsText`); leer ohne Mangel.
    var flawsText: String = ""
    /// WW-0048: Gibt es neben dem Hauptfoto ein weiteres Foto (etwa vom Mangel)?
    var hasExtraPhoto: Bool = false
    /// WW-0076: Kopiert Titel und Text vor dem Öffnen neu (Frist von 10 Minuten beginnt neu).
    var recopy: () -> Void = {}
    /// WW-0048: Ist die Plattform nach „Foto sichern“ wirklich offen? Nur nach gelungenem Sichern.
    @State private var photoMissing = false
    /// WW-0059: ruhiger Hinweis, wenn die App der Plattform fehlt (Webseite geöffnet) oder der Fotozugriff verweigert ist.
    @State private var notice: QuietNotice?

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
                    if let platform {
                        Button { openPlatform(platform) } label: {
                            Label(T("result.open.platform", platform.name), systemImage: "arrow.up.forward.app")
                        }
                        .buttonStyle(SurfaceSecondaryButtonStyle())
                    }
                    // WW-0048: Ohne weiteres offenes Teil entfällt der Knopf (statt ausgegraut zu stehen).
                    if AfterShare.showsNextOpen(hasNextOpen: hasNextOpen) {
                        Button(action: onNextOpen) {
                            Label(T(AfterShare.PageAction.nextOpen.titleKey), systemImage: AfterShare.PageAction.nextOpen.systemImage)
                        }
                        .buttonStyle(SurfaceSecondaryButtonStyle())
                    }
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

                if let notice {
                    QuietNoticeCard(notice: notice, surfaced: true) { action in
                        if action == .openSettings { ShareFailure.openSettings() } else { self.notice = nil }
                    }
                }

                if let platform {
                    VStack(spacing: style.spacing.s) {
                        if photoMissing {
                            Text(T("result.photo.missing", platform.name))
                            Button {
                                Task { await openSellPage(platform) }
                            } label: {
                                Text(T("result.open.withoutPhoto", platform.name)).tapTarget()  // WW-0155
                            }
                            .textRole(.bodyStrong)
                            .foregroundColor(style.accentText.color)
                        }
                        if let key = AfterShare.gapHintKey(gaps: gaps) {
                            Text(T(key, platform.name, Selling.gapText(gaps)))
                        }
                        if AfterShare.showsFlawPhotoHint(flawsText: flawsText, hasExtraPhoto: hasExtraPhoto) {
                            Text(T("handover.flawPhoto", flawsText, platform.name))
                        }
                    }
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: style.spacing.s) {
                    // WW-0155: Tippfläche im Etikett, nicht nur außen herum.
                    Button(action: onBack) { Text(T("afterShare.back")).tapTarget() }
                        .textRole(.bodyStrong)
                        .foregroundColor(style.accentText.color)
                    if canUndo {
                        Button(action: onUndo) { Text(T("result.undo")).tapTarget() }
                            .textRole(.bodyStrong)
                            .foregroundColor(style.accentText.color)
                            .accessibilityHint(T("result.undo.hint"))
                    }
                }
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.l)
        }
        .background(style.background.color.ignoresSafeArea())
    }

    /// Foto in Fotos sichern, die Plattform nur nach gelungenem Sichern öffnen (wie auf der Karte der alten Fassung).
    private func openPlatform(_ platform: ListingPlatform) {
        Task {
            let saved = await Handover.saveToPhotos([image])
            switch AfterShare.afterSave(saved: saved) {
            case .openPlatform:
                photoMissing = false
                await openSellPage(platform)
            case .reportMissing:
                Haptics.warning()
                // WW-0059: Verweigerter Fotozugriff bekommt den Hinweis mit dem Weg in die Einstellungen.
                notice = ShareFailure.afterSaveFailed()?.notice(platformName: platform.name)
                photoMissing = true
                // WW-0153 (A19): ohne eigene Hinweis-Karte (die sich selbst ansagt) die stille Zeile ansagen.
                if notice == nil { Announce.say(T("result.photo.missing", platform.name)) }
            }
        }
    }

    /// WW-0059: Fehlt die App der Plattform, öffnet die Webseite und der Hinweis sagt das. Die Seite hängt an `NewSurface.isOn`.
    private func openSellPage(_ platform: ListingPlatform) async {
        recopy()
        let opened = await PlatformOpening.openOnDevice(platform)
        notice = opened.failure()?.notice(platformName: platform.name)
    }
}
