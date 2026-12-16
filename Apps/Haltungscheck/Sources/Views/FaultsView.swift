import SwiftUI
import SwiftData
import PhotoCore

/// Korrekturen: offene Fehler aus den jüngsten Aufnahmen mit Merksatz und Übung, darunter behobene Fehler.
struct FaultsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @Query(sort: \DrillLog.date, order: .reverse) private var drills: [DrillLog]

    let onCheck: (Exercise?) -> Void

    @State private var filter = "all"

    private var open: [FaultStatus] {
        ProgressMath.openFaults(checks).filter { filter == "all" || $0.exercise == filter }
    }
    private var fixed: [FaultStatus] {
        ProgressMath.fixedFaults(checks).filter { filter == "all" || $0.exercise == filter }
    }
    private var exercisesWithChecks: [String] {
        Exercise.allCases.map(\.rawValue).filter { raw in checks.contains { $0.exercise == raw } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if checks.isEmpty {
                        Card {
                            EmptyStateView(systemImage: "list.bullet.clipboard", title: T("faults.empty.title"),
                                           message: Features.aiPhotoCheck ? T("faults.empty.body") : T("faults.empty.body.video"), actionTitle: T("train.first.cta"),
                                           action: { onCheck(nil) })
                        }
                    } else {
                        filterBar
                        Text(T("faults.intro")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        SectionHeader(T("faults.open"), trailing: "\(open.count)")
                        if open.isEmpty {
                            Card {
                                Label(T("faults.none"), systemImage: "checkmark.seal.fill")
                                    .font(Brand.font(.subheadline, weight: .semibold))
                                    .foregroundStyle(.green)
                            }
                        }
                        ForEach(open) { status in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: Exercise.symbol(for: status.exercise))
                                    Text(Exercise.title(for: status.exercise))
                                    if status.seen > 1 {
                                        Text("·")
                                        Text(T("faults.seen", status.seen))
                                    }
                                    Spacer()
                                    Button(T("faults.recheck")) { onCheck(Exercise(rawValue: status.exercise)) }
                                        .font(.caption.weight(.bold))
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                FaultCard(fault: status.fault,
                                          drilledToday: ProgressMath.drilledToday(drills, exercise: status.exercise, code: status.fault.code),
                                          onDrill: { log(status) })
                            }
                        }
                        if !fixed.isEmpty {
                            SectionHeader(T("faults.fixed"), trailing: "\(fixed.count)")
                            Card {
                                VStack(alignment: .leading, spacing: 12) {
                                    ForEach(fixed) { status in
                                        HStack(spacing: 12) {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green).font(.title3)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(status.fault.title).font(Brand.font(.subheadline, weight: .semibold))
                                                Text(Exercise.title(for: status.exercise)).font(.caption).foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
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
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(active ? theme.onAccent : .primary)
                .background(active ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.12)), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func log(_ status: FaultStatus) {
        context.insert(DrillLog(exercise: status.exercise, faultCode: status.fault.code))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
