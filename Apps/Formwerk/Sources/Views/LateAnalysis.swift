import SwiftData
import SwiftUI
import PhotoCore

/// Welche gespeicherten Check-ins sich nachträglich auswerten lassen und womit.
enum LateAnalysis {
    /// Ohne KI gespeichert oder eingelesen, und auch die Kamera würde diesen Menschen auswerten.
    static func isOffered(for checkIn: CheckIn, plan: BodyPlan?) -> Bool {
        guard checkIn.analysisData == nil, let plan = self.plan(for: checkIn, plan) else { return false }
        return Care.allowsAssessment(plan: plan) && !plan.mayBeMinor(on: checkIn.date)
    }

    /// Der Plan mit dem Gewicht vom Tag des Fotos, falls es eingetragen ist.
    static func plan(for checkIn: CheckIn, _ plan: BodyPlan?) -> BodyPlan? {
        guard var plan else { return nil }
        if checkIn.weightKg > 0 { plan.weightKg = checkIn.weightKg }
        return plan
    }

    /// Das Gewicht von heute gehört nicht zu einem alten Foto: Dann geht keines mit.
    static func knowsWeight(for checkIn: CheckIn, now: Date = .now) -> Bool {
        checkIn.weightKg > 0 || now.timeIntervalSince(checkIn.date) < 28 * 86_400
    }

    /// Gespeicherte Fotos mit ihrer Seite. Fehlt eine Datei, zählt nur das Foto von vorn: Sonst hieße der Rücken „Seite“.
    static func photos(of checkIn: CheckIn) -> [(side: PhotoSide, image: UIImage)] {
        guard let front = checkIn.photoData.flatMap({ UIImage(data: $0) }) else { return [] }
        let extras = checkIn.extraPhotoData.compactMap { UIImage(data: $0) }
        var result: [(side: PhotoSide, image: UIImage)] = [(side: .front, image: front)]
        guard checkIn.extraFileNames.isEmpty || extras.count == checkIn.extraFileNames.count else { return result }
        for (side, image) in zip([PhotoSide.side, .back], extras) { result.append((side: side, image: image)) }
        return result
    }
}

/// „Jetzt auswerten“ für einen gespeicherten Check-in: derselbe Weg wie nach der Kamera (Kopf verdecken, „Das wird geschickt“,
/// Zustimmung, Auswertung). Das Ergebnis kommt an denselben Eintrag.
struct LateAnalysisFlow: View {
    @Environment(PlanStore.self) private var planStore

    let checkIn: CheckIn
    /// Alle gespeicherten Check-ins, ältester zuerst.
    let checkIns: [CheckIn]
    let onClose: () -> Void

    @State private var photos: [(side: PhotoSide, image: UIImage)] = []
    @State private var sent: [PhotoSide] = []
    /// Kopien mit verdecktem Kopf: Nur sie gehen zur Auswertung.
    @State private var covered: [UIImage] = []
    @State private var refusal: Refusal?
    @State private var isAnalyzing = false
    /// „Neues Foto“ führt in die Kamera und wird ein eigener Check-in.
    @State private var takesNewPhoto = false

    private struct Refusal {
        let side: PhotoSide
        let problem: HeadProblem
    }

    var body: some View {
        Group {
            if takesNewPhoto {
                CheckInFlow(checkIns: checkIns, onClose: onClose)
            } else if isAnalyzing {
                analysis
            } else if !covered.isEmpty {
                SendPreview(images: covered, onSend: { isAnalyzing = true }, onBack: onClose)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Ink.ground.ignoresSafeArea())
                    .overlay(alignment: .topTrailing) {
                        CloseButton(action: onClose).padding(.horizontal, FormLayout.margin).padding(.top, 9)
                    }
            }
        }
        .task {
            guard photos.isEmpty else { return }
            photos = LateAnalysis.photos(of: checkIn)
            guard !photos.isEmpty else { return onClose() }
            await cover(photos.map(\.side))
        }
        .alert(T("face.failed"), isPresented: Binding(get: { refusal != nil }, set: { if !$0 { refusal = nil } }), presenting: refusal) { found in
            Button(T("face.retake")) { takesNewPhoto = true }
            // Ohne das Foto von vorn gibt es keine Auswertung; Seite und Rücken sind freiwillig.
            if found.side != .front { Button(T("face.without")) { Task { await cover(sent.filter { $0 != found.side }) } } }
            Button(T("common.cancel"), role: .cancel, action: onClose)
        } message: { found in
            Text(found.side.title + ": " + found.problem.advice(for: found.side) + " " + T("late.nothing"))
        }
        .privacyShield()
    }

    /// Ist ein Kopf nicht sicher verdeckt, geht nichts hinaus.
    private func cover(_ sides: [PhotoSide]) async {
        guard LateAnalysis.isOffered(for: checkIn, plan: planStore.plan) else { return onClose() }
        sent = sides
        let chosen = photos.filter { sides.contains($0.side) }
        guard chosen.first?.side == .front else { return onClose() }
        switch await FaceCover.cover(chosen) {
        case .refused(let side, let problem):
            refusal = Refusal(side: side, problem: problem)
        case .ready(let copies):
            guard copies.count == chosen.count else { return onClose() }
            covered = copies
        }
    }

    private var analysis: some View {
        ScanFlowView<PhysiqueAnalysis, CheckInResultView>(
            config: AppRecipe.scanConfig(plan: LateAnalysis.plan(for: checkIn, planStore.plan), previous: nil, sides: sent,
                                         day: checkIn.date, knowsWeight: LateAnalysis.knowsWeight(for: checkIn)),
            presetImages: covered,
            countsAsScan: { $0.isUsable },
            onPresetRetake: { takesNewPhoto = true },
            onClose: onClose
        ) { scan in
            CheckInResultView(
                // Gezeigt wird das eigene Foto, nicht die Kopie mit verdecktem Kopf.
                images: photos.map(\.image),
                analysis: scan.output, isDemo: scan.isDemo,
                onDone: onClose,
                onRetake: { takesNewPhoto = true },
                onSaveOnly: onClose,
                date: checkIn.date,
                knownOutline: checkIn.outline,
                stored: checkIn,
                canReanalyze: scan.canReanalyze, reanalyze: scan.reanalyze
            )
        }
    }
}
