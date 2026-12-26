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

    @State private var images: [UIImage] = ScreenshotSupport.showsReview ? [ScreenshotSupport.livePicture] : []
    @State private var isAnalyzing = ScreenshotSupport.opensAnalysis
    @State private var isSaving = false
    @State private var saveFailed = false
    /// Linie des ersten Fotos, gleich nach der Aufnahme berechnet (nur auf dem iPhone).
    @State private var outline: BodyOutline?
    @State private var outlineReady = false

    var body: some View {
        Group {
            if isAnalyzing {
                analysis
            } else {
                CheckInCamera(
                    images: $images,
                    lastOutline: previous?.outline,
                    check: outlineReady ? ShotCheck(outline: outline, last: previous?.outline) : nil,
                    isSaving: isSaving,
                    onAnalyze: { isAnalyzing = true },
                    onSaveOnly: { Task { await saveOnly() } },
                    onClose: onClose
                )
            }
        }
        .task(id: images.first.map { ObjectIdentifier($0) }) {
            outline = nil
            outlineReady = false
            guard let front = images.first else { return }
            let found = ScreenshotSupport.showsReview ? ScreenshotSupport.liveOutline : await OutlineVision.outline(from: front)
            guard !Task.isCancelled else { return }
            outline = found
            outlineReady = true
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .privacyShield()
    }

    private var analysis: some View {
        ScanFlowView<PhysiqueAnalysis, CheckInResultView>(
            config: AppRecipe.scanConfig(plan: planStore.plan, previous: previous),
            presetImages: images,
            countsAsScan: { $0.isUsable },
            // Keine Auswertung möglich: Das Foto lässt sich trotzdem behalten.
            fallback: ScanFallback(title: T("camera.saveOnly")) { _ in Task { await saveOnly() } },
            // Die App hat eine eigene Kamera: „Neues Foto“ führt dorthin, nicht in die des Kerns.
            onPresetRetake: retake,
            // Zustimmung abgelehnt, Bezahlseite geschlossen oder Fehler: zurück zu den Fotos.
            onClose: { if images.isEmpty { onClose() } else { isAnalyzing = false } }
        ) { scan in
            CheckInResultView(
                images: ScreenshotSupport.opensAnalysis ? [ScreenshotSupport.livePicture] : scan.images,
                analysis: scan.output, isDemo: scan.isDemo,
                onDone: onClose,
                onRetake: retake,
                onSaveOnly: { Task { await saveOnly() } },
                knownOutline: outline,
                canReanalyze: scan.canReanalyze, reanalyze: scan.reanalyze
            )
        }
    }

    private func retake() {
        images = []
        isAnalyzing = false
    }

    private func saveOnly() async {
        guard !isSaving, let front = images.first else { return }
        isSaving = true
        defer { isSaving = false }
        let line: BodyOutline?
        if outlineReady { line = outline } else { line = await OutlineVision.outline(from: front) }
        do {
            try CheckInStore.add(images: images, outline: line, analysis: nil, in: context)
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
