import SwiftData
import SwiftUI
import PhotoCore

/// Kompletter Check-in: eigene Kamera, dann Zustimmung und Auswertung über den Kern, dann das Ergebnis.
/// Bricht jemand die Auswertung ab (oder lehnt ab), bleiben die Fotos da und lassen sich ohne KI speichern.
struct CheckInFlow: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context

    /// Alle gespeicherten Check-ins, ältester zuerst.
    let checkIns: [CheckIn]
    let onClose: () -> Void

    @State private var images: [UIImage] = ScreenshotSupport.showsReview ? [ScreenshotSupport.livePicture] : []
    @State private var isAnalyzing = ScreenshotSupport.opensAnalysis
    @State private var isSaving = false
    @State private var saveFailed = false
    /// Neigung, Bildwinkel und Tag des Fotos von vorn.
    @State private var shot = ScreenshotSupport.showsReview
        ? FrontShot(pitch: ScreenshotSupport.capture.pitch, taken: .now) : FrontShot()
    /// Linie des ersten Fotos, gleich nach der Aufnahme berechnet (nur auf dem iPhone).
    @State private var line: BodyOutline?
    @State private var outlineReady = false
    /// Kennung der Kleidung; `nil` = Frage noch offen.
    @State private var outfit: String?
    /// Kopien mit verdecktem Kopf: Nur sie gehen zur Auswertung.
    @State private var covered: [UIImage] = []
    @State private var isCovering = false
    @State private var coverFailed = false

    private var plan: BodyPlan? { planStore.plan }
    private var care: Care? { Care.needed(plan: plan, checkIns: checkIns) }
    private var date: Date { shot.taken ?? .now }
    private var earlier: [BodyPhoto] { checkIns.filter { $0.date < date }.map(\.bodyPhoto) }
    /// Nur Fotos mit brauchbarer Linie taugen als „dasselbe wie am …“.
    private var outfits: [OutfitOption] { OutfitOption.options(from: checkIns.map(\.bodyPhoto)) }
    /// Linie samt Neigung, Höhe und Kleidung, wie sie gespeichert wird.
    private var outline: BodyOutline? {
        guard var line else { return nil }
        line.capture = shot.capture(outline: line, outfit: outfit)
        return line
    }
    /// Ein altes Foto aus der Mediathek verschiebt den nächsten Termin nicht.
    private var newestDate: Date { max(date, checkIns.last?.date ?? date) }

    var body: some View {
        Group {
            if isAnalyzing {
                analysis
            } else {
                CheckInCamera(
                    images: $images,
                    shot: $shot,
                    startOutline: startOutline,
                    check: outlineReady ? ShotCheck(outline: outline, date: date, earlier: earlier) : nil,
                    clothes: ClothesQuestion(options: outlineReady && line != nil ? outfits : [], answer: outfit, onAnswer: answer),
                    isMinorPhoto: plan?.mayBeMinor(on: date) == true,
                    careText: care?.pauses == true ? care?.text : nil,
                    isSaving: isSaving || isCovering,
                    onAnalyze: { Task { await analyze() } },
                    onSaveOnly: { Task { await saveOnly() } },
                    onClose: onClose
                )
            }
        }
        .task(id: images.first.map { ObjectIdentifier($0) }) {
            line = nil
            outfit = nil
            outlineReady = false
            guard let front = images.first else { return }
            let found = ScreenshotSupport.showsReview ? ScreenshotSupport.liveOutline : await OutlineVision.outline(from: front)
            guard !Task.isCancelled else { return }
            line = found
            // Beim ersten Foto gibt es nichts zu fragen: Diese Kleidung ist ab jetzt die eine.
            if outfits.isEmpty { outfit = OutfitOption.newID() }
            if ScreenshotSupport.answersOutfit { outfit = ScreenshotSupport.capture.outfit }
            outlineReady = true
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .alert(T("face.failed"), isPresented: $coverFailed) { Button(T("common.ok")) {} } message: { Text(T("face.failed.d")) }
        .privacyShield()
    }

    /// Schablone in der Kamera: das Startbild, mit dem das neue Foto verglichen wird.
    private var startOutline: BodyOutline? {
        let series = PhotoSeries(checkIns)
        return series.target.flatMap { series.photos[$0].outline } ?? checkIns.last?.outline
    }

    /// - Parameter option: `nil` = andere Kleidung.
    private func answer(_ option: OutfitOption?) {
        guard let option else {
            outfit = OutfitOption.newID()
            return
        }
        if let known = option.outfit {
            outfit = known
            return
        }
        // Älteres Foto ohne Kennung: Beide bekommen jetzt dieselbe.
        let id = OutfitOption.newID()
        checkIns.last { $0.date == option.date }?.setOutfit(id)
        try? context.save()
        outfit = id
    }

    /// Erst den Kopf verdecken, dann auswerten. Lässt er sich nicht finden, geht nichts hinaus.
    private func analyze() async {
        guard !isCovering, care?.pauses != true else { return }
        isCovering = true
        defer { isCovering = false }
        guard let ready = await FaceCover.cover(images) else {
            coverFailed = true
            return
        }
        guard !images.isEmpty else { return }
        covered = ready
        isAnalyzing = true
    }

    private var analysis: some View {
        ScanFlowView<PhysiqueAnalysis, CheckInResultView>(
            config: AppRecipe.scanConfig(plan: planStore.plan, previous: checkIns.last),
            presetImages: covered,
            countsAsScan: { $0.isUsable },
            // Keine Auswertung möglich: Das Foto lässt sich trotzdem behalten.
            fallback: ScanFallback(title: T("camera.saveOnly")) { _ in Task { await saveOnly() } },
            // Die App hat eine eigene Kamera: „Neues Foto“ führt dorthin, nicht in die des Kerns.
            onPresetRetake: retake,
            // Zustimmung abgelehnt, Bezahlseite geschlossen oder Fehler: zurück zu den Fotos.
            onClose: { if images.isEmpty { onClose() } else { isAnalyzing = false } }
        ) { scan in
            CheckInResultView(
                // Gezeigt und gespeichert wird das eigene Foto, nicht die Kopie mit verdecktem Kopf.
                images: ScreenshotSupport.opensAnalysis ? [ScreenshotSupport.livePicture] : images.isEmpty ? scan.images : images,
                analysis: scan.output, isDemo: scan.isDemo,
                onDone: onClose,
                onRetake: retake,
                onSaveOnly: { Task { await saveOnly() } },
                date: date,
                knownOutline: outline,
                canReanalyze: scan.canReanalyze, reanalyze: scan.reanalyze
            )
        }
    }

    private func retake() {
        images = []
        covered = []
        shot = FrontShot()
        isAnalyzing = false
    }

    private func saveOnly() async {
        guard !isSaving, let front = images.first else { return }
        isSaving = true
        defer { isSaving = false }
        let last = newestDate, day = date
        if !outlineReady { line = await OutlineVision.outline(from: front) }
        do {
            try CheckInStore.add(images: images, date: day, outline: outline, analysis: nil, in: context)
        } catch {
            saveFailed = true
            return
        }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        await CheckInReminder.reschedule(plan: planStore.plan, last: last, asks: false)
        onClose()
    }
}
