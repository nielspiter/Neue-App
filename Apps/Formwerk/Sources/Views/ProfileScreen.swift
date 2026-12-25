import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Plan, Schutz der Fotos, Erinnerungen, Sprache und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(AppLock.self) private var lock
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @AppStorage(CheckInReminder.storageKey) private var checkInReminder = false
    @AppStorage(TrainingReminder.storageKey) private var trainingReminder = false
    @AppStorage(PhotoVault.backupKey) private var inBackup = false

    /// Was iOS wirklich geplant hat; `nil` = nichts.
    @State private var plannedDate: Date?
    @State private var notAllowed = false
    @State private var lockFailed = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(
                layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .health, .help, .legal]),
                onDeleteAllData: deleteAll
            ) {
                planSection
                protectionSection
                remindersSection
                Section {
                    LanguagePicker()
                    ShareLink(item: CheckInExport.make(checkIns: checkIns, measures: measures, hidesBodyFat: planStore.plan?.hideBodyFat ?? false),
                              preview: SharePreview("Formwerk.csv")) {
                        Text(T("export.button"))
                    }
                    .disabled(checkIns.isEmpty && measures.isEmpty)
                } footer: {
                    Text(T("export.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Ink.ground.ignoresSafeArea())
            .navigationTitle(T("tab.profile"))
        }
        .alert(T("lock.failed"), isPresented: $lockFailed) { Button(T("common.ok")) {} }
        .task { await refresh() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await refresh() } }
        }
        .onChange(of: checkInReminder) { _, on in
            Task { await updateCheckInReminder(on) }
        }
        .onChange(of: trainingReminder) { _, on in
            Task { await updateTrainingReminder(on) }
        }
        .onChange(of: inBackup) { _, _ in PhotoVault.applyBackupChoice() }
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = planStore.plan {
            Section {
                LabeledContent(T("profile.goal"), value: plan.effectiveGoal.title)
                Stepper(value: Binding(
                    get: { plan.trainingDays },
                    set: { days in
                        planStore.plan?.trainingDays = days
                        Task { await TrainingReminder.reschedule(plan: planStore.plan, asks: false) }
                    }
                ), in: 1...7) {
                    LabeledContent(T("profile.training"), value: "\(plan.trainingDays)×")
                }
                Picker(T("profile.rhythm"), selection: Binding(
                    get: { plan.rhythmWeeks },
                    set: { weeks in
                        planStore.plan?.rhythmWeeks = weeks
                        Task { await refresh() }
                    }
                )) {
                    Text(T("q.rhythm.1")).tag(1)
                    Text(T("q.rhythm.2")).tag(2)
                    Text(T("q.rhythm.4")).tag(4)
                }
                Toggle(T("profile.hide"), isOn: Binding(
                    get: { plan.hideBodyFat },
                    set: { planStore.plan?.hideBodyFat = $0 }
                ))
                Button(T("profile.redo")) { OnboardingStore.reset() }
            } header: {
                Text(T("profile.plan"))
            } footer: {
                Text(T("profile.hide.footer"))
            }
        }
    }

    private var protectionSection: some View {
        Section {
            Toggle(T("profile.lock"), isOn: Binding(get: { lock.isOn }, set: { on in
                Task { if !(await lock.set(on)) { lockFailed = true } }
            }))
            Toggle(T("profile.backup"), isOn: $inBackup)
        } header: {
            Text(T("profile.protection"))
        } footer: {
            Text(inBackup ? T("profile.backup.on") : T("profile.backup.off"))
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.checkin"), isOn: $checkInReminder)
            Toggle(T("profile.rem.training"), isOn: $trainingReminder)
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(reminderText)
        }
    }

    /// Nur versprechen, was iOS wirklich geplant hat.
    private var reminderText: String {
        if notAllowed { return T("profile.rem.denied") }
        var lines: [String] = []
        if checkInReminder, let plannedDate { lines.append(T("profile.rem.planned", plannedDate.weekdayDay)) }
        if trainingReminder, let plan = planStore.plan {
            lines.append(T("profile.rem.training.days", TrainingReminder.dayNames(for: plan.trainingDays)))
        }
        return lines.isEmpty ? T("profile.rem.footer") : lines.joined(separator: "\n")
    }

    /// Erinnerungen nach dem heutigen Stand neu setzen und ablesen, was geplant ist.
    private func refresh() async {
        let allowed = await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date, asks: false)
        let trainingAllowed = await TrainingReminder.reschedule(plan: planStore.plan, asks: false)
        // Mitteilungen in iOS abgeschaltet: Der Schalter zeigt dann nicht weiter „an“.
        if !allowed { checkInReminder = false }
        if !trainingAllowed { trainingReminder = false }
        if !allowed || !trainingAllowed { notAllowed = true }
        plannedDate = await CheckInReminder.scheduledDate()
    }

    private func updateCheckInReminder(_ on: Bool) async {
        if await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date) {
            if on { notAllowed = false }
        } else {
            checkInReminder = false
            notAllowed = true
        }
        plannedDate = await CheckInReminder.scheduledDate()
    }

    private func updateTrainingReminder(_ on: Bool) async {
        if await TrainingReminder.reschedule(plan: planStore.plan) {
            if on { notAllowed = false }
        } else {
            trainingReminder = false
            notAllowed = true
        }
    }

    private func deleteAll() {
        CheckInStore.deleteEverything(in: context)
        badges.reset()
        checkInReminder = false
        trainingReminder = false
        inBackup = false
        lock.reset()
        Reminders.cancel([CheckInReminder.id] + TrainingReminder.allIDs)
        for key in [SelfTimer.key, "formwerk.ghost"] { UserDefaults.standard.removeObject(forKey: key) }
        planStore.reset()
    }
}
