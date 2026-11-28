import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Technik-Checks: Foto mit Skelett und Winkeln, Punkte, Merksatz, Winkel mit Zielbereich, Fehlerliste.
struct TechniqueResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let images: [UIImage]
    let analysis: TechniqueAnalysis
    let chosen: Exercise
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var shownImage: UIImage?
    @State private var detection: PoseDetector.Detection?
    @State private var detecting = true
    @State private var saved = false
    @State private var celebrate = false

    private var exercise: Exercise { Exercise(rawValue: analysis.exercise) ?? chosen }
    private var results: [AngleResult] {
        TechniqueMath.combine(analysis: analysis, measured: detection.map { AngleMath.measure($0.pose, aspect: $0.aspect) } ?? [:],
                              exercise: exercise)
    }
    private var previous: TechniqueCheck? { checks.first { $0.exercise == exercise.rawValue } }
    private var bestBefore: Int? { checks.filter { $0.exercise == exercise.rawValue }.map(\.score).max() }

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
                    if detection == nil, !detecting {
                        Text(T("result.noPose")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                if !analysis.sortedFaults.isEmpty, !analysis.painFlag {
                    SectionHeader(T("result.faults"), trailing: "\(analysis.sortedFaults.count)")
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

    private var hero: some View {
        Card {
            HStack(spacing: 16) {
                ScoreRing(score: analysis.clampedScore, size: 86)
                VStack(alignment: .leading, spacing: 6) {
                    Label(exercise.title, systemImage: exercise.symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.accent)
                    Text(localized(TechniqueMath.gradeKey(analysis.clampedScore))).font(theme.heading(.title2))
                    if !analysis.summary.isEmpty {
                        Text(analysis.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 6) {
                        InfoPill(confidenceText, systemImage: "scope")
                        if let previous {
                            let delta = analysis.clampedScore - previous.score
                            InfoPill(T("result.delta", delta >= 0 ? "+\(delta)" : "\(delta)"),
                                     systemImage: delta >= 0 ? "arrow.up.right" : "arrow.down.right",
                                     tint: delta >= 0 ? .green : .orange)
                        }
                    }
                }
            }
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
            Text(analysis.mainCue).font(theme.heading(.title3)).foregroundStyle(theme.onAccent)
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
            }
            HStack(spacing: 18) {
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
        let isNewBest = bestBefore.map { analysis.clampedScore > $0 } ?? false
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
}
