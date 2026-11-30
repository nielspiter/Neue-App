import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Profil: Rhythmus, Routine bearbeiten, Erinnerungen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query private var logs: [CareLog]
    @AppStorage("haarbild.reminders.check") private var checkReminder = false
    @AppStorage("haarbild.reminders.care") private var careReminder = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                planSection
                routineSection
                remindersSection
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = planStore.plan {
            Section {
                Picker(T("profile.rhythm"), selection: Binding(
                    get: { plan.rhythmWeeks },
                    set: { value in
                        planStore.plan?.rhythmWeeks = value
                        if checkReminder { Task { await updateCheckReminder(true) } }
                    }
                )) {
                    Text(T("q.rhythm.4")).tag(4)
                    Text(T("q.rhythm.6")).tag(6)
                    Text(T("q.rhythm.8")).tag(8)
                }
                LabeledContent(T("profile.scale"), value: plan.expectedScale == .none ? T("profile.scale.auto") : plan.expectedScale.title)
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                }
            } header: {
                Text(T("profile.plan"))
            }
        }
    }

    @ViewBuilder
    private var routineSection: some View {
        if let plan = planStore.plan {
            Section {
                ForEach(plan.routine) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                        Text(item.isDaily ? T("care.daily") : T("care.perWeek", item.timesPerWeek))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                .onDelete { offsets in
                    planStore.plan?.routine.remove(atOffsets: offsets)
                }
                Button(T("profile.routine.reset")) {
                    planStore.plan?.routine = HairPlan.baseRoutine(hairType: plan.hairType, washes: plan.washesPerWeek,
                                                                  concern: plan.concern, currentCare: plan.currentCare, sex: plan.sex)
                }
            } header: {
                Text(T("profile.routine"))
            } footer: {
                Text(T("profile.routine.footer"))
            }
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.check"), isOn: $checkReminder)
                .onChange(of: checkReminder) { _, on in
                    Task { await updateCheckReminder(on) }
                }
            Toggle(T("profile.rem.care"), isOn: $careReminder)
                .onChange(of: careReminder) { _, on in
                    Task { await updateCareReminder(on) }
                }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
    }

    /// Einmalige Erinnerung am Tag des nächsten Checks, vormittags (Tageslicht).
    private func updateCheckReminder(_ on: Bool) async {
        Reminders.cancel(["haarbild.check"])
        guard on, let plan = planStore.plan else { return }
        guard await Reminders.requestPermission() else {
            checkReminder = false
            return
        }
        let next = plan.nextCheck(after: checks.first?.date)
        let days = max(HairMath.daysUntil(next), 1)
        await Reminders.scheduleOnce(id: "haarbild.check", afterDays: days, hour: 10, title: "Haarbild", body: T("rem.check"))
    }

    private func updateCareReminder(_ on: Bool) async {
        Reminders.cancel(CareReminder.ids())
        guard on else { return }
        guard await Reminders.requestPermission() else {
            careReminder = false
            return
        }
        let doneToday = logs.contains { Calendar.current.isDateInToday($0.date) }
        await CareReminder.refresh(doneToday: doneToday)
    }

    private func deleteAll() {
        try? context.delete(model: HairCheck.self)
        try? context.delete(model: CareLog.self)
        try? context.delete(model: Treatment.self)
        try? context.save()
        planStore.plan = nil
        badges.reset()
        checkReminder = false
        careReminder = false
        Reminders.cancel(["haarbild.check"] + CareReminder.ids())
        HairWidgetValues.clear(HairWidget.store)
    }
}
