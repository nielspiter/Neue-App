import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung eines Videos auf dem iPhone: Schlüssel-Position automatisch gefunden, Winkel über die ganze Bewegung,
/// Wiederholungen. Nichts davon verlässt das Gerät.
struct VideoReportView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let movie: URL
    let exercise: Exercise
    let onClose: () -> Void
    let onPhoto: (Exercise) -> Void

    enum Phase {
        case working
        case failed(VideoAnalyzer.Failure)
        case done(VideoAnalyzer.Output)
    }

    @State private var phase: Phase = .working
    @State private var saved = false

    var body: some View {
        NavigationStack {
            Group {
                switch phase {
                case .working: working
                case .failed(let failure): failed(failure)
                case .done(let output): report(output)
                }
            }
            .screenBackground()
            .navigationTitle(exercise.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close"), action: close)
                }
            }
        }
        .task {
            do {
                let output = try await VideoAnalyzer.analyze(url: movie, exercise: exercise)
                withAnimation { phase = .done(output) }
                Haptics.success()
            } catch let failure as VideoAnalyzer.Failure {
                phase = .failed(failure)
                Haptics.warning()
            } catch {
                phase = .failed(.unreadable)
            }
        }
    }

    // MARK: Ablauf

    private var working: some View {
        VStack(spacing: 18) {
            ProgressView().controlSize(.large)
            Text(T("video.working")).font(theme.heading(.title3))
            Text(T("video.working.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func failed(_ failure: VideoAnalyzer.Failure) -> some View {
        VStack(spacing: 18) {
            Image(systemName: "video.slash.fill").font(.system(size: 44)).foregroundStyle(.orange)
            Text(failure == .tooFewFrames ? T("video.fail.pose") : T("video.fail.read")).font(theme.heading(.title3))
                .multilineTextAlignment(.center)
            Text(T("video.fail.tip")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button(T("video.photoInstead")) { onPhoto(exercise) }.buttonStyle(.primary)
            Button(T("common.close"), action: close).buttonStyle(.secondary)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Bericht

    private func results(_ output: VideoAnalyzer.Output) -> [AngleResult] {
        exercise.checks.compactMap { check in
            output.keySample.angles[check.joint].map {
                AngleResult(joint: check.joint, degrees: $0.rounded(), measured: true, check: check, comment: "")
            }
        }
    }

    private func report(_ output: VideoAnalyzer.Output) -> some View {
        let results = results(output)
        let findings = MotionRules.findings(exercise: exercise, key: output.keySample, samples: output.samples)
        let score = MotionRules.score(exercise: exercise, key: output.keySample)
        let key = MotionRules.key(for: exercise)
        let reps = MotionRules.reps(output.samples.compactMap { $0.angles[key.joint] }, smallest: key.smallest)
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PoseOverlayImage(image: output.keyImage, pose: output.keySample.pose, results: results)
                    .frame(maxWidth: .infinity, maxHeight: 380)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        InfoPill(T("video.keyframe", String(format: "%.1f", output.keySample.time)), systemImage: "film")
                            .padding(10)
                    }
                    .padding(.top, 8)

                Card {
                    HStack(spacing: 16) {
                        ScoreRing(score: score, size: 80)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("video.score")).font(theme.heading(.title3))
                            Text(T("video.score.d")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            HStack(spacing: 6) {
                                InfoPill(T("video.frames", output.samples.count), systemImage: "square.stack.3d.down.right")
                                if reps > 0 { InfoPill(T("video.reps", reps), systemImage: "repeat") }
                            }
                        }
                    }
                }

                SectionHeader(T("video.angles"), trailing: T("angle.measured"))
                Card {
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(results) { AngleRow(result: $0) }
                    }
                }

                SectionHeader(T("video.range"))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(exercise.checks, id: \.joint) { check in
                            if let range = MotionRules.range(output.samples, joint: check.joint) {
                                KeyValueRow(check.joint.title, value: T("video.range.value", Int(range.lowerBound.rounded()), Int(range.upperBound.rounded())))
                            }
                        }
                    }
                }

                if findings.isEmpty {
                    Card {
                        Label(T("video.allGood"), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(.green)
                    }
                } else {
                    SectionHeader(T("video.findings"), trailing: "\(findings.count)")
                    ForEach(findings) { finding in
                        Card {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: finding.status.symbol).foregroundStyle(finding.status.color).font(.title3)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(findingTitle(finding)).font(theme.font(.headline))
                                    Text(findingDetail(finding)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                // Die Fehlerliste mit Merksätzen kommt von der KI und braucht ein Foto.
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("video.ai.title"), systemImage: "list.bullet.clipboard").font(theme.heading(.headline))
                        Text(T("video.ai.body", exercise.checkpoint)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        Button(T("video.photoInstead")) { onPhoto(exercise) }.buttonStyle(.secondary)
                    }
                }
                Text(T("video.privacy")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(saved ? T("result.saved") : T("result.save")) {
                save(output, findings: findings, score: score, results: results)
            }
            .buttonStyle(.primary)
            .disabled(saved)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private func findingTitle(_ finding: MotionFinding) -> String {
        T(finding.above ? "video.finding.high" : "video.finding.low", finding.joint.title)
    }

    private func findingDetail(_ finding: MotionFinding) -> String {
        guard let check = finding.check else { return "" }
        return T("video.finding.d", Int(finding.degrees), Int(check.target.lowerBound), Int(min(check.target.upperBound, 180)))
    }

    private func save(_ output: VideoAnalyzer.Output, findings: [MotionFinding], score: Int, results: [AngleResult]) {
        guard !saved else { return }
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise.rawValue, view: "side", phase: "video",
            score: score, confidence: "high", summary: T("video.summary"),
            angles: results.map { AngleReading(joint: $0.joint.rawValue, degrees: $0.degrees, comment: "") },
            faults: findings.map { finding in
                TechniqueFault(code: finding.code, title: findingTitle(finding),
                               severity: finding.status == .fix ? "medium" : "low", bodyPart: "",
                               why: findingDetail(finding), cue: "", drill: "")
            },
            strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let photo = ImagePrep.resized(output.keyImage, maxSide: 1200).jpegData(compressionQuality: 0.8)
        let check = TechniqueCheck(exercise: exercise.rawValue, photo: photo, analysis: analysis, pose: output.keySample.pose,
                                   poseAspect: output.aspect, hits: TechniqueMath.hits(results))
        check.source = "video"
        context.insert(check)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        saved = true
        Haptics.success()
    }

    private func close() {
        try? FileManager.default.removeItem(at: movie)
        onClose()
    }
}
