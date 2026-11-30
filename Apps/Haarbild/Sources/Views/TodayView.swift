import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Start: Pflege-Routine für heute, Kalenderblatt mit dem nächsten Check, letzter Stand als Kopfkarte.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \CareLog.date, order: .reverse) private var logs: [CareLog]

    let onCheck: () -> Void
    let onTimeline: () -> Void

    private var plan: HairPlan? { planStore.plan }
    private var latest: HairCheck? { checks.first { !$0.isImported } }
    private var routine: [CareItem] { plan?.routine ?? [] }

    /// Für das Startbildschirm-Widget: nächster Check und heute Abgehaktes, gleiche Rechnung wie die Karten hier.
    private var widgetValues: HairWidgetValues? {
        guard let plan else { return nil }
        let doneToday = Set(logs.filter { Calendar.current.isDateInToday($0.date) }.map(\.itemID))
        return HairWidgetValues(nextCheck: plan.nextCheck(after: latest?.date),
                                routineDone: routine.filter { doneToday.contains($0.id) }.count,
                                routineTotal: routine.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    greeting
                    calendarCard
                    if let reason = latest?.analysis.flatMap({ $0.seeDoctor ? $0.doctorReason : nil }) {
                        DoctorCard(text: reason.isEmpty ? T("doctor.generic") : reason)
                    } else if plan?.suggestsDoctor == true {
                        DoctorCard(text: T("doctor.sudden"))
                    }
                    if let latest {
                        snapshot(latest)
                    }
                    routineCard
                    MedicalDisclaimer(text: T("disclaimer")).padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: widgetValues, initial: true) { _, values in values?.write(to: HairWidget.store) }
        }
    }

    private var greeting: some View {
        VStack(spacing: 4) {
            Text(Date.now.longDay)
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            Text(T("today.hello"))
                .font(theme.heading(.title))
                .multilineTextAlignment(.center)
            if !core.purchases.hasAccess {
                InfoPill(T("today.free", core.gate.freeScansLeft), systemImage: "camera.aperture", tint: .secondary)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }

    /// Kalenderblatt: Tag des nächsten Checks groß, daneben Countdown und Knopf.
    private var calendarCard: some View {
        let next = plan?.nextCheck(after: latest?.date) ?? .now
        let days = HairMath.daysUntil(next)
        let due = latest == nil || days <= 0
        return Card(padding: 0) {
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    Text(next.formatted(.dateTime.month(.abbreviated)).uppercased())
                        .font(.caption.weight(.bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(theme.gradient)
                    Text(due ? "✓" : next.formatted(.dateTime.day()))
                        .font(.system(size: 46, weight: .semibold, design: theme.fontDesign))
                        .monospacedDigit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Text(due ? T("today.now") : next.formatted(.dateTime.weekday(.abbreviated)))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }
                .frame(width: 96)
                .background(Color.secondary.opacity(0.06))

                VStack(alignment: .leading, spacing: 8) {
                    Text(T("today.next")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    Text(latest == nil ? T("today.first.title") : due ? T("today.due.title") : T("today.wait.title", days))
                        .font(theme.heading(.title3))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(latest == nil ? T("today.first.d") : due ? T("today.due.d") : T("today.wait.d", plan?.rhythmWeeks ?? 4))
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Kein eigener Knopf: der schwebende Haar-Check-Knopf unten ist der einzige Hauptknopf.
                    if due {
                        Label(T("today.due.hint"), systemImage: "arrow.down")
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .padding(.top, 2)
                    }
                }
                .padding(16)
                Spacer(minLength: 0)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var routineCard: some View {
        let progress = HairMath.weekProgress(routine: routine, logs: logs)
        let streak = Streaks.compute(dates: logs.map(\.date)).current
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("today.routine")).font(theme.heading(.headline))
                        Text(T("today.routine.week", Int((progress * 100).rounded())))
                            .font(theme.font(.caption))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if streak > 1 {
                        InfoPill(T("today.streak", streak), systemImage: "flame.fill", tint: theme.accentSecondary)
                    }
                }
                ProgressView(value: progress)
                    .tint(theme.accent)
                    .accessibilityLabel(T("today.routine"))
                if routine.isEmpty {
                    Text(T("today.routine.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                ForEach(routine) { item in
                    CareRow(item: item,
                            doneThisWeek: logs.count(for: item.id, inWeekOf: .now),
                            doneToday: logs.doneToday(item.id)) {
                        toggle(item)
                    }
                    if item.id != routine.last?.id { Divider() }
                }
            }
        }
    }

    private func snapshot(_ check: HairCheck) -> some View {
        Button(action: onTimeline) {
            Card {
                HStack(spacing: 16) {
                    ZonePhoto(data: check.photo, cornerRadius: 14)
                        .frame(width: 72, height: 96)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("today.last", check.date.shortDay)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        if let analysis = check.analysis {
                            VerdictText(verdict: HairMath.verdict(from: checks.filter { $0.date < check.date }.latestReliable?.analysis, to: analysis))
                                .font(.system(.title3, design: theme.fontDesign).weight(.semibold))
                                .foregroundStyle(theme.gradient)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if let analysis = check.analysis, analysis.hasStage {
                            InfoPill(T("today.stage", analysis.hairScale.title, analysis.stageText), systemImage: "chart.bar.xaxis", tint: theme.accent)
                        }
                        Label(T("today.last.open"), systemImage: "square.2.layers.3d")
                            .font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("today.last.hint"))
    }

    private func toggle(_ item: CareItem) {
        if let existing = logs.first(where: { $0.itemID == item.id && Calendar.current.isDateInToday($0.date) }) {
            context.delete(existing)
            try? context.save()
            let stillDone = logs.contains { $0 !== existing && Calendar.current.isDateInToday($0.date) }
            Task { await CareReminder.refresh(doneToday: stillDone) }
            return
        }
        let before = HairMath.weekProgress(routine: routine, logs: logs)
        let log = CareLog(itemID: item.id)
        context.insert(log)
        try? context.save()
        Haptics.success()
        if before < 1, HairMath.weekProgress(routine: routine, logs: logs + [log]) >= 1 {
            core.notePositiveMoment()
        }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
        // Heute abgehakt: heute Abend keine Erinnerung mehr.
        Task { await CareReminder.refresh(doneToday: true) }
    }
}
