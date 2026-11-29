import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf: 4-Wochen-Technikplan als Zeitleiste, Fortschritt je Übung, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date) private var checks: [TechniqueCheck]
    @Query(sort: \DrillLog.date) private var drills: [DrillLog]

    let onCheck: (Exercise?) -> Void

    private var exercises: [Exercise] {
        let mine = planStore.plan?.exercises ?? []
        let checked = Exercise.allCases.filter { ex in checks.contains { $0.exercise == ex.rawValue } }
        return mine + checked.filter { !mine.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    totals
                    SectionHeader(T("progress.exercises"))
                    ForEach(exercises) { exercise in
                        NavigationLink {
                            ExerciseDetailView(exercise: exercise, onCheck: onCheck)
                        } label: {
                            ExerciseProgressCard(exercise: exercise, checks: checks.filter { $0.exercise == exercise.rawValue })
                        }
                        .buttonStyle(.plain)
                    }
                    if let plan = planStore.plan {
                        SectionHeader(T("progress.plan"), trailing: T("progress.plan.until", plan.blockEnd.formatted(.dateTime.day().month(.abbreviated))))
                        RoadmapView(steps: roadmapSteps(plan))
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
        }
    }

    private var totals: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(checks.count)", label: T("progress.checks"), systemImage: "camera.viewfinder")
            StatTile(value: "\(drills.count)", label: T("progress.drills"), systemImage: "repeat")
            StatTile(value: "\(ProgressMath.fixedFaults(checks).count)", label: T("progress.fixed"), systemImage: "checkmark.seal")
        }
    }

    private func roadmapSteps(_ plan: TechniquePlan) -> [RoadmapStep] {
        let flags = PlanProgress.flags(plan: plan, checks: checks, drills: drills)
        let states = PlanProgress.states(flags.list)
        let missing = plan.exercises.first { ex in !checks.contains { $0.exercise == ex.rawValue } }
        let recheck = ProgressMath.latestPerExercise(checks).last?.exercise
        let titles: [(String, String, String?, (() -> Void)?)] = [
            (T("road.1"), T("road.1.d"), T("road.1.cta"), { onCheck(missing) }),
            (T("road.2"), T("road.2.d", plan.drillGoal), nil, nil),
            (T("road.3"), T("road.3.d"), T("road.3.cta"), { onCheck(recheck.flatMap(Exercise.init(rawValue:))) }),
            (T("road.4"), T("road.4.d"), nil, nil),
            (T("road.5"), T("road.5.d"), nil, nil)
        ]
        return titles.enumerated().map { index, item in
            RoadmapStep(id: "step\(index)", title: item.0, detail: item.1, state: states[index],
                        actionTitle: item.2, action: item.3)
        }
    }
}

/// Karte je Übung: letzte Punktzahl, Veränderung, kleiner Verlauf.
struct ExerciseProgressCard: View {
    @Environment(\.theme) private var theme
    let exercise: Exercise
    let checks: [TechniqueCheck]

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: exercise.symbol).foregroundStyle(theme.accent).font(.title3)
                    Text(exercise.title).font(theme.font(.headline))
                    Spacer()
                    if let stats = ProgressMath.stats(for: exercise.rawValue, in: checks) {
                        if stats.count > 1 {
                            if stats.fewerThanStart != 0 {
                                Text(stats.fewerThanStart > 0 ? T("result.fewer", stats.fewerThanStart) : T("result.more", -stats.fewerThanStart))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(stats.fewerThanStart > 0 ? Color.green : Color.orange)
                            }
                        }
                        FaultCountBadge(count: stats.last, size: 34)
                    }
                    Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
                }
                if checks.count >= 2 {
                    Chart(checks) { check in
                        LineMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.faults"), check.faultCount))
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(theme.accent)
                        PointMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.faults"), check.faultCount))
                            .foregroundStyle(theme.accent)
                    }
                    .chartYScale(domain: 0...3)
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)
                    .frame(height: 60)
                } else if checks.isEmpty {
                    Text(T("progress.notYet")).font(.caption).foregroundStyle(.secondary)
                } else {
                    Text(T("progress.oneMore")).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Fortschritt einer Übung: Verlauf, Kennzahlen, häufigste Fehler, alle Aufnahmen.
struct ExerciseDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var allChecks: [TechniqueCheck]

    let exercise: Exercise
    let onCheck: (Exercise?) -> Void
    @State private var editing: TechniqueCheck?

    private var checks: [TechniqueCheck] { allChecks.filter { $0.exercise == exercise.rawValue } }

    struct FaultCount: Identifiable {
        var id: String { title }
        let title: String
        let count: Int
    }

    private var frequentFaults: [FaultCount] {
        var counts: [String: (String, Int)] = [:]
        for check in checks {
            for fault in check.analysis?.faults ?? [] {
                counts[fault.code] = (counts[fault.code]?.0 ?? fault.title, (counts[fault.code]?.1 ?? 0) + 1)
            }
        }
        return counts.values.map { FaultCount(title: $0.0, count: $0.1) }.sorted { $0.count > $1.count }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let stats = ProgressMath.stats(for: exercise.rawValue, in: allChecks) {
                    HStack(spacing: 10) {
                        StatTile(value: "\(stats.last)", label: T("detail.last"), systemImage: "camera.viewfinder")
                        StatTile(value: "\(stats.fewest)", label: T("detail.fewest"), systemImage: "star.fill")
                        StatTile(value: stats.fewerThanStart > 0 ? "−\(stats.fewerThanStart)" : "\(-stats.fewerThanStart)",
                                 label: T("detail.delta"), systemImage: "arrow.down.right")
                    }
                    if checks.count >= 2 {
                        Card {
                            Chart(checks) { check in
                                AreaMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.faults"), check.faultCount))
                                    .foregroundStyle(theme.accent.opacity(0.15))
                                    .interpolationMethod(.catmullRom)
                                LineMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.faults"), check.faultCount))
                                    .foregroundStyle(theme.accent)
                                    .interpolationMethod(.catmullRom)
                                PointMark(x: .value(T("chart.date"), check.date), y: .value(T("chart.faults"), check.faultCount))
                                    .foregroundStyle(theme.accent)
                            }
                            .chartYScale(domain: 0...3)
                            .frame(height: 190)
                        }
                    }
                    if checks.count >= 2, let first = checks.last, let latest = checks.first {
                        SectionHeader(T("detail.compare"))
                        HStack(spacing: 10) {
                            compareTile(first, label: T("detail.compare.first"))
                            compareTile(latest, label: T("detail.compare.latest"))
                        }
                    }
                    if !frequentFaults.isEmpty {
                        SectionHeader(T("detail.frequent"))
                        Card {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(frequentFaults) { item in
                                    HStack {
                                        Text(item.title).font(theme.font(.subheadline))
                                        Spacer()
                                        Text(T("detail.times", item.count)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    SectionHeader(T("detail.history"))
                    ForEach(checks) { check in
                        historyRow(check)
                    }
                } else {
                    Card {
                        EmptyStateView(systemImage: exercise.symbol, title: T("detail.empty.title"), message: exercise.checkpoint,
                                       actionTitle: T("detail.empty.cta"), action: { onCheck(exercise) })
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .screenBackground()
        .navigationTitle(exercise.title)
        .sheet(item: $editing) { check in
            DiaryEditor(check: check).presentationDetents([.medium])
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { onCheck(exercise) } label: { Image(systemName: "camera.fill") }
                    .accessibilityLabel(T("detail.empty.cta"))
            }
        }
    }

    /// Vorher und nachher nebeneinander, mit den gespeicherten Gelenkpunkten.
    private func compareTile(_ check: TechniqueCheck, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let data = check.photo, let image = UIImage(data: data) {
                PoseOverlayImage(image: image, pose: check.pose, results: [])
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(label).font(.caption.weight(.bold)).foregroundStyle(theme.accent)
                    Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                FaultCountBadge(count: check.faultCount, size: 38)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .cardSurface()
    }

    private func historyRow(_ check: TechniqueCheck) -> some View {
        HStack(spacing: 12) {
            if let data = check.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 56, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(theme.font(.subheadline, weight: .semibold))
                    if check.source == "video" {
                        Label(T("detail.video"), systemImage: "video.fill").font(.caption2.weight(.bold)).foregroundStyle(theme.accent)
                    }
                }
                Text(check.analysis?.sortedFaults.first?.title ?? T("result.noFaults"))
                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                if check.anglesTotal > 0 {
                    Text(T("result.hits", check.anglesInside, check.anglesTotal)).font(.caption2).foregroundStyle(.secondary)
                }
                if !check.load.isEmpty || !check.note.isEmpty {
                    Text([check.load, check.note].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.caption2).foregroundStyle(theme.accent).lineLimit(2)
                }
            }
            Spacer()
            FaultCountBadge(count: check.faultCount, size: 44)
        }
        .padding(12)
        .cardSurface()
        .contentShape(Rectangle())
        .onTapGesture { editing = check }
        .accessibilityAction(named: T("diary.edit")) { editing = check }
        .contextMenu {
            Button { editing = check } label: {
                Label(T("diary.edit"), systemImage: "square.and.pencil")
            }
            Button(role: .destructive) {
                context.delete(check)
                try? context.save()
            } label: {
                Label(T("common.delete"), systemImage: "trash")
            }
        }
    }
}

/// Tagebuch je Aufnahme: Gewicht oder Wiederholungen und eine Notiz. Bleibt auf dem iPhone.
struct DiaryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var check: TechniqueCheck

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("diary.load.placeholder"), text: $check.load)
                } header: {
                    Text(T("diary.load"))
                }
                Section {
                    TextField(T("diary.note.placeholder"), text: $check.note, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text(T("diary.note"))
                } footer: {
                    Text(T("diary.footer"))
                }
            }
            .navigationTitle(check.date.formatted(date: .abbreviated, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
