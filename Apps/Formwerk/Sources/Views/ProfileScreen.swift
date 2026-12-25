import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Plan, Anzeige der Zahlen, Erinnerungen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @AppStorage(CheckInReminder.storageKey) private var checkInReminder = false
    @AppStorage("formwerk.reminders.training") private var trainingReminder = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                planSection
                remindersSection
                Section {
                    ShareLink(item: CheckInExport.make(checkIns: checkIns), preview: SharePreview("Formwerk.csv")) {
                        Label(T("export.button"), systemImage: "square.and.arrow.up")
                    }
                    .disabled(checkIns.isEmpty)
                } footer: {
                    Text(T("export.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = planStore.plan {
            Section {
                LabeledContent(T("profile.goal"), value: plan.goal.title)
                Stepper(value: Binding(
                    get: { plan.trainingDays },
                    set: { planStore.plan?.trainingDays = $0 }
                ), in: 1...7) {
                    LabeledContent(T("profile.training"), value: T("profile.training.value", plan.trainingDays))
                }
                Picker(T("profile.rhythm"), selection: Binding(
                    get: { plan.rhythmWeeks },
                    set: { planStore.plan?.rhythmWeeks = $0 }
                )) {
                    Text(T("q.rhythm.1")).tag(1)
                    Text(T("q.rhythm.2")).tag(2)
                    Text(T("q.rhythm.4")).tag(4)
                }
                Toggle(T("profile.hide"), isOn: Binding(
                    get: { plan.hideBodyFat },
                    set: { planStore.plan?.hideBodyFat = $0 }
                ))
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                }
            } header: {
                Text(T("profile.plan"))
            } footer: {
                Text(T("profile.hide.footer"))
            }
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.checkin"), isOn: $checkInReminder)
                .onChange(of: checkInReminder) { _, on in
                    Task { await updateCheckInReminder(on) }
                }
            Toggle(T("profile.rem.training"), isOn: $trainingReminder)
                .onChange(of: trainingReminder) { _, on in
                    Task { await updateTrainingReminder(on) }
                }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
    }

    private func updateCheckInReminder(_ on: Bool) async {
        // Am Tag des nächsten Termins im eigenen Rhythmus, nicht pauschal jeden Sonntag.
        let ok = await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date)
        if !ok { checkInReminder = false }
    }

    private func updateTrainingReminder(_ on: Bool) async {
        Reminders.cancel(["formwerk.training"])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            trainingReminder = false
            return
        }
        await Reminders.scheduleDaily(id: "formwerk.training", hour: 18, minute: 0, title: "Formwerk", body: T("rem.training"))
    }

    private func deleteAll() {
        try? context.delete(model: CheckIn.self)
        try? context.delete(model: Workout.self)
        try? context.save()
        planStore.plan = nil
        badges.reset()
        checkInReminder = false
        trainingReminder = false
        Reminders.cancel(["formwerk.checkin", "formwerk.training"])
    }
}
