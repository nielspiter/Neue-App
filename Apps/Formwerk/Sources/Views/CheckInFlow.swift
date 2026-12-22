import SwiftData
import SwiftUI
import PhotoCore

/// Kompletter Check-in: eigene Kamera, dann Zustimmung und Auswertung über den Kern, dann das Ergebnis.
/// Bricht jemand die Auswertung ab (oder lehnt ab), bleiben die Fotos da und lassen sich ohne KI speichern.
struct CheckInFlow: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context

    let previous: CheckIn?
    let onClose: () -> Void

    @State private var images: [UIImage] = []
    @State private var isAnalyzing = ScreenshotSupport.opensAnalysis
    @State private var isSaving = false
    @State private var saveFailed = false

    var body: some View {
        Group {
            if isAnalyzing {
                analysis
            } else {
                CheckInCamera(
                    images: $images,
                    references: AppRecipe.referenceImages(from: previous),
                    isSaving: isSaving,
                    onAnalyze: { isAnalyzing = true },
                    onSaveOnly: { Task { await saveOnly() } },
                    onClose: onClose
                )
            }
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .privacyShield()
    }

    private var analysis: some View {
        ScanFlowView<PhysiqueAnalysis, CheckInResultView>(
            config: AppRecipe.scanConfig(plan: planStore.plan, previous: previous),
            presetImages: images,
            countsAsScan: { $0.isUsable },
            // Zustimmung abgelehnt, Bezahlseite geschlossen oder Fehler: zurück zu den Fotos.
            onClose: { if images.isEmpty { onClose() } else { isAnalyzing = false } }
        ) { scan in
            CheckInResultView(
                images: ScreenshotSupport.opensAnalysis ? [ScreenshotSupport.livePicture] : scan.images,
                analysis: scan.output, isDemo: scan.isDemo,
                onDone: onClose,
                onRetake: {
                    images = []
                    isAnalyzing = false
                },
                canReanalyze: scan.canReanalyze, reanalyze: scan.reanalyze
            )
        }
    }

    private func saveOnly() async {
        guard !isSaving, let front = images.first else { return }
        isSaving = true
        defer { isSaving = false }
        let outline = await OutlineVision.outline(from: front)
        do {
            try CheckInStore.add(images: images, outline: outline, analysis: nil, in: context)
        } catch {
            saveFailed = true
            return
        }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        await CheckInReminder.reschedule(plan: planStore.plan, last: .now, asks: false)
        onClose()
    }
}
