import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Heute: das Urteil zuerst, darunter das Haarfeld, ein Knopf und die Routine zum Abhaken.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \CareLog.date, order: .reverse) private var logs: [CareLog]
    @State private var openStep: String?

    let now: Date
    let onCheck: () -> Void
    let onCompare: () -> Void

    private var plan: HairPlan? { planStore.plan }
    private var latest: HairCheck? { HairMath.lastCheck(checks) }
    private var routine: [CareItem] { plan?.routine ?? [] }
    private var nextCheck: Date { plan?.nextCheck(after: latest?.date) ?? now }
    private var daysLeft: Int { HairMath.daysUntil(nextCheck, now: now) }
    private var isDue: Bool { latest == nil || daysLeft <= 0 }

    /// Für das Startbildschirm-Widget: nächster Check und heute Abgehaktes, gleiche Rechnung wie hier.
    private var widgetValues: HairWidgetValues? {
        guard plan != nil else { return nil }
        return HairWidgetValues(nextCheck: nextCheck,
                                routineDone: routine.filter { logs.doneToday($0.id, now: now) }.count,
                                routineTotal: routine.count)
    }

    var body: some View {
        let story = latest.flatMap { HairMath.story(of: $0, in: checks) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(now.longDay).font(.subheadline).foregroundStyle(Ink.muted)
                Text(story?.verdict.title ?? T("today.first.title")).headline().padding(.top, 6)
                LiveHaarfeld(levels: story?.levels ?? [:], previous: story?.previous ?? [:])
                    .id(latest?.id)
                    .padding(.top, 26)
                if let story {
                    ZoneLevels(levels: story.levels).padding(.top, 12)
                    ChangeKey(story: story).padding(.top, 12)
                }
                doctorNote.padding(.top, 24)
                nextStep.padding(.top, 28)
                routineList.padding(.top, 28)
                Text(T("disclaimer")).font(.footnote).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .inkPage()
        .onChange(of: widgetValues, initial: true) { _, values in values?.write(to: HairWidget.store) }
        // Am neuen Tag steht im Widget sonst noch der Stand von gestern.
        .onChange(of: now) { _, _ in widgetValues?.write(to: HairWidget.store) }
    }

    @ViewBuilder private var doctorNote: some View {
        if let analysis = latest?.analysis, analysis.seeDoctor {
            DoctorNote(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
        } else if plan?.suggestsDoctor == true {
            DoctorNote(text: T("doctor.sudden"))
        }
    }

    // MARK: Nächster Schritt

    private var nextStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(nextLine).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if isDue {
                Button(latest == nil ? T("today.first.cta") : T("today.due.cta"), action: onCheck)
                    .buttonStyle(InkButton(signal: true))
                    .accessibilityIdentifier("today.check")
                if latest != nil { quietButton(compareTitle, id: "today.compare", action: onCompare) }
            } else {
                Button(compareTitle, action: onCompare)
                    .buttonStyle(InkButton())
                    .accessibilityIdentifier("today.compare")
                quietButton(T("today.early"), id: "today.check", action: onCheck)
            }
            if !core.purchases.hasAccess {
                Text(T("today.free", core.gate.freeScansLeft)).font(.subheadline).foregroundStyle(Ink.muted)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func quietButton(_ title: String, id: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(InkTextButton())
            .frame(maxWidth: .infinity)
            .accessibilityIdentifier(id)
    }

    private var compareTitle: String {
        checks.count >= 2 ? T("today.compare") : T("today.open")
    }

    private var nextLine: String {
        if latest == nil { return T("today.first.d") }
        if daysLeft <= 0 { return T("today.due.d") }
        return T("today.wait", daysLeft)
    }

    // MARK: Routine

    @ViewBuilder private var routineList: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("today.routine")).sectionTitle().padding(.bottom, 10)
            if routine.isEmpty {
                Text(T("today.routine.empty")).font(.body).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(routine) { item in
                CareRow(item: item,
                        doneThisWeek: logs.count(for: item.id, inWeekOf: now),
                        doneToday: logs.doneToday(item.id, now: now),
                        isOpen: openStep == item.id,
                        onToggle: { toggle(item) },
                        onOpen: { openStep = openStep == item.id ? nil : item.id })
            }
        }
    }

    private func toggle(_ item: CareItem) {
        let calendar = Calendar.current
        let moment = CoreClock.now
        let done = logs.filter { $0.itemID == item.id && calendar.isDate($0.date, inSameDayAs: moment) }
        if !done.isEmpty {
            done.forEach { context.delete($0) }
            try? context.save()
            let stillDone = logs.contains { log in
                calendar.isDate(log.date, inSameDayAs: moment) && !done.contains { $0 === log }
            }
            Task { await CareReminder.refresh(doneToday: stillDone) }
            return
        }
        let before = HairMath.weekProgress(routine: routine, logs: logs, now: moment)
        let log = CareLog(date: moment, itemID: item.id)
        context.insert(log)
        try? context.save()
        Haptics.success()
        if before < 1, HairMath.weekProgress(routine: routine, logs: logs + [log], now: moment) >= 1 {
            core.notePositiveMoment()
        }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
        // Heute abgehakt: heute Abend keine Erinnerung mehr.
        Task { await CareReminder.refresh(doneToday: true) }
    }
}
