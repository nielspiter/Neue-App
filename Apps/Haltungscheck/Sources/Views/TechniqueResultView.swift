import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Technik-Checks: Foto mit Skelett und Winkeln, Punkte, Merksatz, Winkel mit Zielbereich, Fehlerliste.
struct TechniqueResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let images: [UIImage]
    let analysis: TechniqueAnalysis
    let chosen: Exercise
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void
    /// Rückfrage zum Ergebnis (aus dem Kern): gestellte Frage und Weg, eine neue zu stellen.
    var question: String? = nil
    var onAsk: ((String) -> Void)?
    /// Falsche Übung erkannt oder gewählt: Ablauf schließen und Übung neu wählen.
    var onOtherExercise: (() -> Void)?

    @State private var shownImage: UIImage?
    @State private var detection: PoseDetector.Detection?
    @State private var detecting = true
    @State private var saved = false
    @State private var celebrate = false
    @State private var reminderSet = false
    @State private var draftQuestion = ""
    /// Fehlerbilder der vorherigen Foto-Aufnahme, beim Öffnen festgehalten (nach dem Speichern wäre es sonst diese).
    @State private var previousFaults: Int?

    private var exercise: Exercise { Exercise(rawValue: analysis.exercise) ?? chosen }
    private var results: [AngleResult] {
        TechniqueMath.combine(analysis: analysis, measured: detection.map { AngleMath.measure($0.pose, aspect: $0.aspect) } ?? [:],
                              exercise: exercise)
    }
    private var previous: TechniqueCheck? { checks.first { $0.exercise == exercise.rawValue } }
    /// Vorherige Foto-Aufnahme derselben Übung (Video-Messungen benennen Fehler anders).
    private var previousPhoto: TechniqueCheck? { checks.first { $0.exercise == exercise.rawValue && $0.source == "photo" } }

    var body: some View {
        ZStack {
            if analysis.isUsable {
                content
            } else {
                unusable
            }
            if celebrate { ConfettiView() }
        }
        .screenBackground()
        .task {
            previousFaults = previousPhoto?.faultCount
            if isDemo {
                let pose = DemoArt.pose(for: exercise)
                shownImage = DemoArt.image(pose: pose)
                detection = PoseDetector.Detection(pose: pose, aspect: DemoArt.aspect)
            } else {
                shownImage = images[0]
                detection = await PoseDetector.detect(images[0])
            }
            detecting = false
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: images[0]).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text(issueTitle).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.issue == "looks_underage" ? T("issue.underage.d") : T("issue.generic.d"))
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if !analysis.safetyNote.isEmpty {
                Text(analysis.safetyNote).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            Text(T("result.notCounted")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            if analysis.issue != "looks_underage" {
                Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            }
            Button(T("common.close"), action: onDone).buttonStyle(.secondary)
        }
        .padding(28)
    }

    private var issueTitle: String {
        switch analysis.issue {
        case "no_person": return T("issue.no_person")
        case "several_people": return T("issue.several")
        case "looks_underage": return T("issue.underage")
        case "too_dark": return T("issue.dark")
        case "body_cut_off": return T("issue.cut")
        case "no_exercise": return T("issue.no_exercise")
        default: return T("issue.view")
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                photo
                if exercise == .squat, let depth = TechniqueMath.squatDepth(knee: results.first { $0.joint == .knee }?.degrees) {
                    DepthLine(depth: depth)
                }
                if !isDemo, images.count > 1 { extraPhotos }
                if analysis.painFlag {
                    PainCard(text: analysis.safetyNote.isEmpty ? T("pain.result") : analysis.safetyNote)
                }
                hero
                if !analysis.mainCue.isEmpty { cueCard }
                if exercise.rawValue != chosen.rawValue {
                    InfoPill(T("result.otherExercise", exercise.title), systemImage: "arrow.triangle.swap")
                }
                if !results.isEmpty {
                    SectionHeader(T("result.angles"), trailing: hitsText)
                    Card {
                        VStack(alignment: .leading, spacing: 18) {
                            ForEach(results) { AngleRow(result: $0) }
                        }
                    }
                } else if !detecting {
                    // Keine sichere Messung: keine Gradzahlen, nur die Einschätzung in Worten (Bauvorgabe F3).
                    Label(analysis.view == "side" ? T("result.noPose") : T("result.notSide"), systemImage: "angle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if !analysis.sortedFaults.isEmpty, !analysis.painFlag {
                    SectionHeader(T("result.faults"), trailing: T("result.faults.kind"))
                    ForEach(Array(analysis.sortedFaults.enumerated()), id: \.offset) { index, fault in
                        FaultCard(fault: fault, index: index + 1)
                    }
                } else if analysis.sortedFaults.isEmpty {
                    Card {
                        Label(T("result.noFaults"), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(.green)
                    }
                }
                askCard
                if !analysis.strengths.isEmpty {
                    SectionHeader(T("result.strengths"))
                    FlowLayout(spacing: 8) {
                        ForEach(analysis.strengths, id: \.self) { Chip($0, systemImage: "hand.thumbsup.fill") }
                    }
                }
                if !analysis.changeVsPrevious.isEmpty, previous != nil {
                    Card {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("result.change")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                                Text(analysis.changeVsPrevious).font(theme.font(.subheadline))
                            }
                        } icon: {
                            Image(systemName: "arrow.left.arrow.right").foregroundStyle(theme.accent)
                        }
                    }
                }
                if isDemo { DemoPill() }
                Text(T("result.estimate")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var hitsText: String? {
        let hits = TechniqueMath.hits(results)
        return hits.total > 0 ? T("result.hits", hits.inside, hits.total) : nil
    }

    private var photo: some View {
        ZStack {
            if let shownImage {
                PoseOverlayImage(image: shownImage, pose: detection?.pose, results: results)
            } else {
                Color.secondary.opacity(0.1).frame(height: 320)
            }
            if detecting {
                ProgressView().tint(.white)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 380)
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .padding(.top, 12)
    }

    /// Rückfrage zum Ergebnis, z. B. „Warum ist das ein Problem?“. Dieselben Fotos, keine weitere Gratis-Auswertung.
    @ViewBuilder private var askCard: some View {
        if let question, let answer = analysis.answer, !answer.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 6) {
                    Label(question, systemImage: "questionmark.bubble.fill")
                        .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    Text(answer).font(theme.font(.subheadline))
                }
            }
        }
        if let onAsk, !isDemo, !analysis.painFlag {
            HStack(spacing: 8) {
                TextField(T("result.ask.placeholder"), text: $draftQuestion)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.send)
                    .onSubmit { send(onAsk) }
                Button { send(onAsk) } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.title2).foregroundStyle(theme.accent)
                }
                .disabled(draftQuestion.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel(T("result.ask.send"))
            }
        }
    }

    private func send(_ onAsk: (String) -> Void) {
        let text = draftQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draftQuestion = ""
        onAsk(text)
    }

    /// Startposition und Blick von vorn klein unter dem Hauptfoto (Messlatte V4: Start und tiefster Punkt getrennt).
    private var extraPhotos: some View {
        HStack(spacing: 10) {
            ForEach(Array(images.dropFirst().enumerated()), id: \.offset) { index, image in
                VStack(alignment: .leading, spacing: 4) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 96, height: 128)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    Text(index == 0 ? T("scan.extra.start") : T("scan.extra.front"))
                        .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var hero: some View {
        Card {
            HStack(alignment: .top, spacing: 16) {
                FaultCountBadge(count: analysis.sortedFaults.count, size: 64)
                VStack(alignment: .leading, spacing: 6) {
                    Label(exercise.title, systemImage: exercise.symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.accent)
                    Text(analysis.sortedFaults.isEmpty ? T("result.clean") : T("result.toImprove", analysis.sortedFaults.count))
                        .font(theme.heading(.title2))
                    if !analysis.summary.isEmpty {
                        Text(analysis.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    FlowLayout(spacing: 6) {
                        InfoPill(T("result.judged", phaseText), systemImage: "camera.metering.spot")
                        InfoPill(confidenceText, systemImage: "scope")
                        if let plan = planStore.plan {
                            // Die Erfahrung aus dem Fragebogen steuert, wie die KI erklärt (Messlatte A18).
                            InfoPill(T("result.forLevel", plan.experienceTitle), systemImage: "person.fill.checkmark")
                        }
                        if let previousFaults {
                            let fewer = previousFaults - analysis.sortedFaults.count
                            if fewer != 0 {
                                InfoPill(fewer > 0 ? T("result.fewer", fewer) : T("result.more", -fewer),
                                         systemImage: fewer > 0 ? "arrow.down.right" : "arrow.up.right",
                                         tint: fewer > 0 ? .green : .orange)
                            }
                        }
                    }
                }
            }
        }
    }

    /// Welcher Moment beurteilt wurde (ein Foto zeigt nie die ganze Bewegung).
    private var phaseText: String {
        switch analysis.phase {
        case "start": return T("phase.start")
        case "bottom": return T("phase.bottom")
        case "middle": return T("phase.middle")
        case "top": return T("phase.top")
        case "hold": return T("phase.hold")
        default: return T("phase.unclear")
        }
    }

    private var confidenceText: String {
        switch analysis.confidence {
        case "high": return T("confidence.high")
        case "low": return T("confidence.low")
        default: return T("confidence.medium")
        }
    }

    private var cueCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("result.cue")).font(.caption.weight(.bold)).foregroundStyle(theme.onAccent.opacity(0.85))
            HStack(alignment: .top) {
                Text(analysis.mainCue).font(theme.heading(.title3)).foregroundStyle(theme.onAccent)
                Spacer(minLength: 8)
                Button {
                    CueSpeaker.shared.speak(analysis.mainCue)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.2), in: Circle())
                }
                .accessibilityLabel(T("result.speak"))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if analysis.isUsable {
                Button(saved ? T("result.saved") : T("result.save"), action: save)
                    .buttonStyle(.primary)
                    .disabled(saved)
                if saved, !analysis.painFlag {
                    Button {
                        Task { await scheduleRecheck() }
                    } label: {
                        Label(reminderSet ? T("result.remind.set") : T("result.remind"),
                              systemImage: reminderSet ? "bell.badge.fill" : "bell")
                    }
                    .buttonStyle(.secondary)
                    .disabled(reminderSet)
                }
            }
            HStack(spacing: 18) {
                if analysis.isUsable {
                    ShareLink(item: ExportFile.summary(exercise: exercise, analysis: analysis)) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel(T("result.share"))
                }
                if let onOtherExercise {
                    Button(T("result.otherExercise.change"), action: onOtherExercise)
                }
                Button(T("result.retake"), action: onRetake)
                Button(saved ? T("common.done") : T("common.close"), action: onDone)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        guard !saved else { return }
        let thumb = shownImage.flatMap { ImagePrep.resized($0, maxSide: 1200).jpegData(compressionQuality: 0.8) }
        let check = TechniqueCheck(exercise: exercise.rawValue, photo: thumb, analysis: analysis,
                                   pose: detection?.pose, poseAspect: detection?.aspect ?? 0, hits: TechniqueMath.hits(results))
        let isNewBest = previousFaults.map { analysis.sortedFaults.count < $0 } ?? false
        context.insert(check)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        saved = true
        Haptics.success()
        if isNewBest {
            core.notePositiveMoment()
            celebrate = true
        }
    }

    /// Erinnerung in einer Woche: dieselbe Übung neu prüfen (Messlatte A14).
    private func scheduleRecheck() async {
        guard await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: "haltungscheck.recheck.\(exercise.rawValue)", afterDays: 7,
                                     title: "Haltungscheck", body: T("rem.recheckOne", exercise.title))
        reminderSet = true
        Haptics.success()
    }
}
