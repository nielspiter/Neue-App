import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf: 4-Wochen-Technikplan als Zeitleiste, Fortschritt je Übung, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.dynamicTypeSize) private var typeSize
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
                        SectionHeader(T("progress.plan"), trailing: T("progress.plan.until", plan.blockEnd.formatted(.appDateTime.day().month(.abbreviated).locale(AppLanguage.locale))))
                        RoadmapView(steps: roadmapSteps(plan))
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    BadgeRows(store: badges)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// „Behoben“ groß: die stärkste Zahl der App (Urteil Runde 1, Nr. 7). Darunter klein Aufnahmen und Übungen.
    /// Aus Videos heißt es nie „behoben“, nur „zuletzt im Zielbereich“ (`VideoHonesty.mayShowAsFixed`).
    private var totals: some View {
        let fixed = ProgressMath.fixedFaults(checks)
        let estimated = !Features.aiPhotoCheck || fixed.contains { !VideoHonesty.mayShowAsFixed(source: $0.source) }
        return VStack(spacing: 10) {
            Card {
                AdaptiveStack(spacing: 16) {
                    Text("\(fixed.count)")
                        .font(Brand.big(56))
                        .foregroundStyle(Brand.ink)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(estimated ? T("faults.fixed.video") : T("progress.fixed.big")).font(Brand.heading(.title3))
                        Text(fixed.isEmpty ? (estimated ? T("progress.fixed.none.video") : T("progress.fixed.none")) : fixed.prefix(3).map(\.fault.title).joined(separator: ", "))
                            .font(Brand.font(.footnote))
                            .foregroundStyle(Brand.muted)
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    }
                    Spacer(minLength: 0)
                }
            }
            AdaptiveStack {
                StatTile(value: "\(checks.count)", label: T("progress.checks"))
                StatTile(value: "\(drills.count)", label: T("progress.drills"))
            }
        }
    }

    private func roadmapSteps(_ plan: TechniquePlan) -> [RoadmapStep] {
        let flags = PlanProgress.flags(plan: plan, checks: checks, drills: drills)
        let states = PlanProgress.states(flags.list)
        let missing = plan.exercises.first { ex in !checks.contains { $0.exercise == ex.rawValue } }
        let recheck = ProgressMath.latestPerExercise(checks).last?.exercise
        let titles: [(String, String, String?, (() -> Void)?)] = [
            (T("road.1"), Features.aiPhotoCheck ? T("road.1.d") : T("road.1.d.video"), T("road.1.cta"), { onCheck(missing) }),
            (T("road.2"), T("road.2.d", plan.drillGoal), nil, nil),
            (T("road.3"), T("road.3.d"), T("road.3.cta"), { onCheck(recheck.flatMap(Exercise.init(rawValue:))) }),
            (Features.aiPhotoCheck ? T("road.4") : T("faults.fixed.video"), Features.aiPhotoCheck ? T("road.4.d") : T("faults.fixed.video.d"), nil, nil),
            (T("road.5"), T("road.5.d"), nil, nil)
        ]
        return titles.enumerated().map { index, item in
            RoadmapStep(id: "step\(index)", title: item.0, detail: item.1, state: states[index],
                        actionTitle: item.2, action: item.3)
        }
    }
}

/// Säulen je Aufnahme: Höhe = Zahl der Fehlerbilder, Zahl über jeder Säule. Kleiner werdende Säulen = besser.
struct FaultBars: View {
    /// Älteste zuerst.
    let checks: [TechniqueCheck]
    let height: CGFloat
    let showsAxis: Bool

    var body: some View {
        Chart(Array(checks.enumerated()), id: \.offset) { index, check in
            BarMark(x: .value(T("chart.date"), String(index)), y: .value(T("chart.faults"), check.faultCount), width: .ratio(0.6))
                .foregroundStyle(check.faultCount == 0 ? Brand.oldArc : Brand.ink)
                .cornerRadius(6)
                .annotation(position: .top, spacing: 2) {
                    Text("\(check.faultCount)").font(Brand.font(.caption, weight: .medium)).foregroundStyle(Brand.muted)
                }
        }
        .chartYScale(domain: 0...4)
        .chartXAxis {
            AxisMarks(values: checks.indices.map { String($0) }) { value in
                AxisValueLabel {
                    if let index = value.as(String.self).flatMap(Int.init), checks.indices.contains(index) {
                        Text(checks[index].date.formatted(.appDateTime.day().month(.abbreviated).locale(AppLanguage.locale)))
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, 1, 2, 3]) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .chartXAxis(showsAxis ? .visible : .hidden)
        .chartYAxis(showsAxis ? .visible : .hidden)
        .chartYAxisLabel(position: .leading) {
            if showsAxis { Text(T("chart.faults")) }
        }
        .frame(height: height)
        .accessibilityLabel(T("chart.a11y", checks.map { "\($0.faultCount)" }.joined(separator: ", ")))
    }
}

/// Karte je Übung: letzte Punktzahl, Veränderung, kleiner Verlauf.
struct ExerciseProgressCard: View {
    let exercise: Exercise
    let checks: [TechniqueCheck]

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    BodyFigureView(figure: .standard(exercise), showsFloor: false).frame(width: 60, height: 60)
                    Text(exercise.title).font(Brand.font(.headline))
                    Spacer()
                    if let stats = ProgressMath.stats(for: exercise.rawValue, in: checks) {
                        if stats.count > 1 {
                            if stats.fewerThanStart != 0 {
                                Text(stats.fewerThanStart > 0 ? T("progress.fewer", stats.fewerThanStart) : T("progress.more", -stats.fewerThanStart))
                                    .font(Brand.font(.caption, weight: .bold))
                                    .foregroundStyle(stats.fewerThanStart > 0 ? Brand.ink : Brand.muted)
                            }
                        }
                        FaultCountBadge(count: stats.last, size: 34)
                    }
                    Image(systemName: "chevron.right").font(Brand.font(.caption, weight: .bold)).foregroundStyle(Brand.steel)
                }
                if checks.count >= 2 {
                    FaultBars(checks: checks, height: 70, showsAxis: false)
                    Text(T("chart.caption")).font(Brand.font(.caption2)).foregroundStyle(Brand.muted)
                } else if checks.isEmpty {
                    Text(T("progress.notYet")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                } else {
                    Text(T("progress.oneMore")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                }
            }
        }
    }
}

/// Fortschritt einer Übung: Verlauf, Kennzahlen, häufigste Fehler, alle Aufnahmen.
struct ExerciseDetailView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var allChecks: [TechniqueCheck]

    let exercise: Exercise
    let onCheck: (Exercise?) -> Void
    @State private var editing: TechniqueCheck?
    /// Aufnahme, nach deren Löschen gefragt wird. Der Tag steht als Text dabei: Nach dem Löschen wird nichts mehr aus ihr gelesen.
    @State private var deleting: Doomed?

    private struct Doomed {
        let check: TechniqueCheck
        let day: String
    }
    @State private var saveFailed = false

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
                    AdaptiveStack(spacing: 10) {
                        StatTile(value: "\(stats.last)", label: T("detail.last"))
                        StatTile(value: "\(stats.fewest)", label: T("detail.fewest"))
                        StatTile(value: stats.fewerThanStart > 0 ? "−\(stats.fewerThanStart)" : "\(-stats.fewerThanStart)",
                                 label: T("detail.delta"))
                    }
                    if checks.count >= 2 {
                        Card {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("chart.title")).font(Brand.font(.subheadline, weight: .semibold))
                                FaultBars(checks: Array(checks.reversed()), height: 180, showsAxis: true)
                                Text(T("chart.caption")).font(Brand.font(.caption2)).foregroundStyle(Brand.muted)
                            }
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
                                        Text(item.title).font(Brand.font(.subheadline))
                                        Spacer()
                                        Text(T("detail.times", item.count)).font(Brand.font(.caption, weight: .semibold)).foregroundStyle(Brand.muted)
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
                    TechniqueEmpty(exercise: exercise, title: T("detail.empty.title"),
                                   message: Features.aiPhotoCheck ? exercise.checkpoint : T("setup.3.video"),
                                   action: T("detail.empty.cta"), onAction: { onCheck(exercise) })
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
        .confirmationDialog(T("check.delete.q"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                            titleVisibility: .visible, presenting: deleting) { item in
            Button(T("common.delete"), role: .destructive) { remove(item.check) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { item in
            Text(T("check.delete.msg", item.day))
        }
        .saveFailedAlert($saveFailed)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { onCheck(exercise) } label: { Image(systemName: Features.aiPhotoCheck ? "camera.fill" : "video.fill") }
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
                    Text(label).font(Brand.font(.caption, weight: .bold)).foregroundStyle(Brand.ink)
                    Text(check.date.text(date: .abbreviated, time: .omitted)).font(Brand.font(.caption2)).foregroundStyle(Brand.muted)
                }
                Spacer()
                FaultCountBadge(count: check.faultCount, size: 38)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Tipp auf die Zeile bearbeitet die Notiz; die drei Punkte bearbeiten oder löschen.
    private func historyRow(_ check: TechniqueCheck) -> some View {
        HStack(spacing: 4) {
            Button { editing = check } label: { historyLabel(check) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("diary.edit"))
            Menu {
                Button { editing = check } label: { Label(T("diary.edit"), systemImage: "square.and.pencil") }
                Button(role: .destructive) {
                    deleting = Doomed(check: check, day: check.date.text(date: .abbreviated, time: .omitted))
                } label: { Label(T("common.delete"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(Brand.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("lifts.options", check.date.text(date: .abbreviated, time: .omitted)))
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Brand.line).frame(height: 1) }
    }

    private func historyLabel(_ check: TechniqueCheck) -> some View {
        HStack(spacing: 12) {
            if let data = check.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 56, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(check.date.text(date: .abbreviated, time: .omitted)).font(Brand.font(.subheadline, weight: .semibold))
                    if check.source == "video" {
                        Text(T("detail.video")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                    }
                }
                Text(check.analysis?.sortedFaults.first?.title ?? T(check.source == VideoHonesty.videoSource ? "video.noDeviation" : "result.noFaults"))
                    .font(Brand.font(.caption)).foregroundStyle(Brand.muted).fixedSize(horizontal: false, vertical: true)
                if check.anglesTotal > 0 {
                    // Herkunft auch im Verlauf: Winkel stammen aus der Messung auf dem iPhone (Nr. 37).
                    Text(T("history.hits", check.anglesInside, check.anglesTotal)).font(Brand.font(.caption2)).foregroundStyle(Brand.muted)
                }
                if !check.load.isEmpty || !check.note.isEmpty {
                    Text([check.load, check.note].filter { !$0.isEmpty }.joined(separator: ", "))
                        .font(Brand.font(.caption2)).foregroundStyle(Brand.ink).lineLimit(2)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            FaultCountBadge(count: check.faultCount, size: 44)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Mit dem Bild ist die Aufnahme endgültig weg, deshalb wird hier gefragt.
    private func remove(_ check: TechniqueCheck) {
        ListMotion.run {
            context.delete(check)
            saveFailed = !context.saveOrRestore()
        }
    }
}

/// Tagebuch je Aufnahme: Gewicht oder Wiederholungen und eine Notiz. Bleibt auf dem iPhone.
struct DiaryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var check: TechniqueCheck
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(WeightUnit.current == .lb ? T("diary.load.placeholder.lb") : T("diary.load.placeholder"), text: $check.load)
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
            .saveFailedAlert($saveFailed)
            .navigationTitle(check.date.text(date: .abbreviated, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        // Ohne `rollback`: Was getippt ist, bleibt im Feld und lässt sich noch einmal sichern.
                        do {
                            try context.save()
                            dismiss()
                        } catch {
                            saveFailed = true
                        }
                    }
                }
            }
        }
    }
}

/// Meilensteine als Zeilen: erreicht in Tinte mit Haken, offen in Grau.
struct BadgeRows: View {
    let store: BadgeStore

    var body: some View {
        VStack(spacing: 0) {
            ForEach(store.all) { badge in
                let done = store.isUnlocked(badge.id)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(badge.title)
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(done ? Brand.ink : Brand.muted)
                        Text(badge.detail)
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if done {
                        Image(systemName: "checkmark").foregroundStyle(Brand.ink).accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { Rectangle().fill(Brand.line).frame(height: 1) }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(done ? .isSelected : [])
            }
        }
    }
}
