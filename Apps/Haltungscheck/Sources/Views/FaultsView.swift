import SwiftUI
import SwiftData
import PhotoCore

/// Korrekturen: offene Fehler aus den jüngsten Aufnahmen mit Merksatz und Übung, darunter behobene Fehler.
struct FaultsView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @Query(sort: \DrillLog.date, order: .reverse) private var drills: [DrillLog]

    let onCheck: (Exercise?) -> Void

    @State private var filter = "all"
    @State private var saveFailed = false

    private var open: [FaultStatus] {
        ProgressMath.openFaults(checks).filter { filter == "all" || $0.exercise == filter }
    }
    private var fixed: [FaultStatus] {
        ProgressMath.fixedFaults(checks).filter { filter == "all" || $0.exercise == filter }
    }
    /// Jüngste Aufnahme je gezeigter Übung (nach Filter).
    private var latestShown: [TechniqueCheck] {
        ProgressMath.latestPerExercise(checks).filter { filter == "all" || $0.exercise == filter }
    }
    private var openState: VideoHonesty.OpenState {
        VideoHonesty.openState(openCount: open.count, latestSources: latestShown.map(\.source))
    }
    private var showsVideoLimits: Bool {
        latestShown.contains { $0.source == VideoHonesty.videoSource }
    }
    /// Behoben nur aus Foto-Auswertungen; aus dem Video nur „im letzten Video im Zielbereich“ (keine Entwarnung).
    private var fixedPhoto: [FaultStatus] { fixed.filter { VideoHonesty.mayShowAsFixed(source: $0.source) } }
    private var fixedVideo: [FaultStatus] { fixed.filter { !VideoHonesty.mayShowAsFixed(source: $0.source) } }
    private var exercisesWithChecks: [String] {
        Exercise.allCases.map(\.rawValue).filter { raw in checks.contains { $0.exercise == raw } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if checks.isEmpty {
                        TechniqueEmpty(exercise: .squat, title: T("faults.empty.title"),
                                       message: Features.aiPhotoCheck ? T("faults.empty.body") : T("faults.empty.body.video"),
                                       action: T("train.first.cta"), onAction: { onCheck(nil) })
                    } else {
                        filterBar
                        Text(T("faults.intro")).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                        SectionHeader(T("faults.open"), trailing: "\(open.count)")
                        if showsVideoLimits {
                            // Grenze der Video-Prüfung immer sichtbar, sobald Video-Ergebnisse gezeigt werden (A12).
                            Text(T("video.limits"))
                                .font(Brand.font(.footnote))
                                .foregroundStyle(Brand.muted)
                        }
                        switch openState {
                        case .photoNothingOpen:
                            Card {
                                Text(T("faults.none"))
                                    .font(Brand.font(.body, weight: .medium))
                                    .foregroundStyle(Brand.ink)
                            }
                        case .videoNoDeviation:
                            // Kein grünes „Keine offenen Fehler“: Das Video schätzt nur Winkel (Freigabe-Befund A12).
                            Card {
                                Text(T("video.noDeviation"))
                                    .font(Brand.font(.subheadline))
                                    .foregroundStyle(Brand.muted)
                            }
                        case .hasOpenFaults:
                            EmptyView()
                        }
                        ForEach(open) { status in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Text(Exercise.title(for: status.exercise))
                                    if status.seen > 1 {
                                        Text("·")
                                        Text(T("faults.seen", status.seen))
                                    }
                                    Spacer()
                                    Button(T("faults.recheck")) { onCheck(Exercise(rawValue: status.exercise)) }
                                        .font(Brand.font(.subheadline, weight: .medium))
                                        .foregroundStyle(Brand.ink)
                                        .frame(minHeight: 44)
                                }
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(Brand.muted)
                                FaultCard(fault: status.fault,
                                          estimated: status.fromVideo,
                                          drilledToday: ProgressMath.drilledToday(drills, exercise: status.exercise, code: status.fault.code),
                                          onDrill: { log(status) })
                            }
                        }
                        if !fixedVideo.isEmpty {
                            SectionHeader(T("faults.fixed.video"), trailing: "\(fixedVideo.count)")
                            Card {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(T("faults.fixed.video.d")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                                    ForEach(fixedVideo) { status in
                                        HStack(spacing: 12) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(status.fault.title).font(Brand.font(.subheadline, weight: .semibold))
                                                Text(Exercise.title(for: status.exercise)).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        if !fixedPhoto.isEmpty {
                            SectionHeader(T("faults.fixed"), trailing: "\(fixedPhoto.count)")
                            Card {
                                VStack(alignment: .leading, spacing: 12) {
                                    ForEach(fixedPhoto) { status in
                                        HStack(spacing: 12) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(status.fault.title).font(Brand.font(.subheadline, weight: .semibold))
                                                Text(Exercise.title(for: status.exercise)).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .screenBackground()
            .saveFailedAlert($saveFailed)
            .navigationTitle(T("tab.faults"))
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("all", title: T("faults.filter.all"))
                ForEach(exercisesWithChecks, id: \.self) { raw in
                    chip(raw, title: Exercise.title(for: raw))
                }
            }
        }
    }

    private func chip(_ id: String, title: String) -> some View {
        let active = filter == id
        return Button {
            Haptics.tick()
            filter = id
        } label: {
            Text(title)
                .font(Brand.font(.subheadline, weight: .medium))
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .foregroundStyle(active ? Brand.page : Brand.ink)
                .background(active ? Brand.ink : Brand.surface2, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func log(_ status: FaultStatus) {
        context.insert(DrillLog(exercise: status.exercise, faultCode: status.fault.code))
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Leere Seite der Technik-Prüfung: die gezeichnete Haltung statt eines Symbols, ein Satz, ein Knopf.
struct TechniqueEmpty: View {
    let exercise: Exercise
    let title: String
    let message: String
    let action: String
    let onAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            BodyFigureView(figure: .standard(exercise))
                .frame(width: 180, height: 240)
                .frame(maxWidth: .infinity)
            Text(title)
                .font(Brand.heading(.title))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(action, action: onAction)
                .buttonStyle(MainButtonStyle())
                .padding(.top, 8)
        }
        .padding(.top, 12)
    }
}
