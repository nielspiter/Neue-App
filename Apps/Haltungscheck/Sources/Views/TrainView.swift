import SwiftUI
import SwiftData
import PhotoCore

/// Start: die zwei Wege (Foto oder Video), Fokus-Korrektur für heute, Wochenziel und die eigenen Übungen.
struct TrainView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @Query(sort: \DrillLog.date, order: .reverse) private var drills: [DrillLog]

    let onCheck: (Exercise?) -> Void
    let onShowFaults: () -> Void

    private var plan: TechniquePlan? { planStore.plan }
    private var myExercises: [Exercise] { plan?.exercises ?? [.squat, .pushup, .plank] }
    private var others: [Exercise] { Exercise.allCases.filter { !myExercises.contains($0) } }
    private var focus: FaultStatus? { ProgressMath.openFaults(checks).first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    waysCard
                    if plan?.painCaution == true {
                        PainCard(text: T("pain.onboarding"))
                    }
                    if let focus {
                        focusCard(focus)
                    } else {
                        firstCard
                    }
                    weekCard
                    SectionHeader(T("train.mine"))
                    ForEach(myExercises) { exerciseRow($0) }
                    if !others.isEmpty {
                        SectionHeader(T("train.more"))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(others) { exercise in
                                    Button { onCheck(exercise) } label: {
                                        Label(exercise.title, systemImage: exercise.symbol)
                                            .font(theme.font(.subheadline, weight: .semibold))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 10)
                                            .cardSurface()
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("tab.train"))
        }
    }

    private var header: some View {
        Text(T("train.greeting"))
            .font(theme.font(.subheadline))
            .foregroundStyle(.secondary)
    }

    /// Beide Wege gleich sichtbar: Foto mit KI-Fehlerliste oder Video, das auf dem iPhone bleibt (Bauvorgabe P1).
    private var waysCard: some View {
        HStack(alignment: .top, spacing: 10) {
            wayTile(T("way.photo"), detail: T("way.photo.d"), symbol: "camera.fill", filled: true)
            wayTile(T("way.video"), detail: T("way.video.d"), symbol: "video.fill", filled: false)
        }
    }

    private func wayTile(_ title: String, detail: String, symbol: String, filled: Bool) -> some View {
        Button { onCheck(nil) } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(filled ? theme.onAccent : theme.accent)
                    .frame(width: 40, height: 40)
                    .background(filled ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Circle())
                Text(title).font(theme.font(.headline)).foregroundStyle(.primary)
                Text(detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
            .cardSurface()
        }
        .buttonStyle(.plain)
    }

    private var firstCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(theme.accent)
                Text(T("train.first.title")).font(theme.heading(.title3))
                Text(T("train.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(T("train.first.cta")) { onCheck(myExercises.first) }
                    .buttonStyle(.primary)
            }
        }
    }

    private func focusCard(_ focus: FaultStatus) -> some View {
        let done = ProgressMath.drilledToday(drills, exercise: focus.exercise, code: focus.fault.code)
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(T("train.focus"), systemImage: "scope")
                    .font(.caption.weight(.bold))
                Spacer()
                Text(Exercise.title(for: focus.exercise)).font(.caption.weight(.semibold))
            }
            .foregroundStyle(theme.onAccent.opacity(0.85))
            Text(focus.fault.title).font(theme.heading(.title2)).foregroundStyle(theme.onAccent)
            if !focus.fault.cue.isEmpty {
                Text("„\(focus.fault.cue)“").font(theme.font(.body, weight: .semibold)).foregroundStyle(theme.onAccent)
            }
            if !focus.fault.drill.isEmpty {
                Label(focus.fault.drill, systemImage: "figure.cooldown")
                    .font(theme.font(.subheadline))
                    .foregroundStyle(theme.onAccent.opacity(0.9))
            }
            HStack(spacing: 10) {
                Button {
                    logDrill(focus)
                } label: {
                    Label(done ? T("faults.drilled") : T("faults.drill"), systemImage: done ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.white.opacity(done ? 0.18 : 0.95), in: Capsule())
                        .foregroundStyle(done ? theme.onAccent : theme.accent)
                }
                .disabled(done)
                Button(T("train.focus.all"), action: onShowFaults)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.onAccent)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }

    private var weekCard: some View {
        let goal = plan?.weeklyDrillGoal ?? 3
        let done = ProgressMath.drillsThisWeek(drills)
        return Card {
            HStack(spacing: 14) {
                ProgressRing(progress: min(Double(done) / Double(max(goal, 1)), 1), lineWidth: 8)
                    .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("train.week", min(done, goal), goal)).font(theme.font(.headline))
                    Text(done >= goal ? T("train.week.done") : T("train.week.body"))
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func exerciseRow(_ exercise: Exercise) -> some View {
        let own = checks.filter { $0.exercise == exercise.rawValue }
        let last = own.first
        let openCount = last?.codes.count ?? 0
        return Button {
            onCheck(exercise)
        } label: {
            HStack(spacing: 14) {
                if let last {
                    FaultCountBadge(count: last.faultCount, size: 52)
                } else {
                    Image(systemName: exercise.symbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 52, height: 52)
                        .background(theme.accent.opacity(0.12), in: Circle())
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(exercise.title).font(theme.font(.headline)).foregroundStyle(.primary)
                    Group {
                        if let last {
                            Text(T("train.row.last", last.date.formatted(.relative(presentation: .named)), openCount))
                        } else {
                            Text(T("train.row.new"))
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "camera.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.accent, in: Circle())
                    .accessibilityHidden(true)
            }
            .padding(14)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("train.row.a11y", exercise.title))
    }

    private func logDrill(_ focus: FaultStatus) {
        context.insert(DrillLog(exercise: focus.exercise, faultCode: focus.fault.code))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        Haptics.success()
    }
}
