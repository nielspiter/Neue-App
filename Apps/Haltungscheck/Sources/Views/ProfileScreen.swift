import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Plan, Übungsauswahl, Erinnerungen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(WorkoutSession.self) private var session
    @AppStorage(TechniqueReminders.drillKey) private var drillReminder = false
    @AppStorage(TechniqueReminders.recheckKey) private var recheckReminder = false
    /// Anstrengung (RPE) je Satz erfassen, Standard aus (Soll 6b).
    @AppStorage(RPE.storageKey) private var rpeOn = false
    @Query(sort: \TechniqueCheck.date) private var checks: [TechniqueCheck]
    /// Gewichts-Einheit für Anzeige und Eingabe; gespeichert bleibt kg.
    @AppStorage(WeightUnit.storageKey) private var unitRaw = WeightUnit.defaultUnit.rawValue
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var exportURL: URL?
    @State private var remindersBlocked = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                displaySection
                RestSettingsSection()
                rpeSection
                planSection
                remindersSection
                exportSection
                safetySection
                lookSection
            }
            // Heißt so wie der Weg dorthin („Ich → Einstellungen“), Freigabe vierte Runde.
            .navigationTitle(T("me.settings"))
        }
    }

    /// Sprache und Einheit; beides wirkt sofort überall.
    private var displaySection: some View {
        Section {
            NavigationLink { LanguageScreen() } label: { LabeledContent(T("me.language"), value: languageName) }
            Picker(T("me.unit"), selection: $unitRaw) {
                ForEach(WeightUnit.allCases) { unit in
                    Text(unit.symbol).tag(unit.rawValue)
                }
            }
        }
    }

    private var languageName: String {
        AppLanguage.all.first { $0.code == AppLanguage.effective }?.name ?? ""
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = planStore.plan {
            Section {
                LabeledContent(T("profile.experience"), value: plan.experienceTitle)
                Stepper(value: Binding(
                    get: { plan.sessionsPerWeek },
                    set: { planStore.plan?.sessionsPerWeek = $0 }
                ), in: 1...7) {
                    LabeledContent(T("profile.sessions"), value: T("profile.sessions.value", plan.sessionsPerWeek))
                }
                ForEach(Exercise.allCases) { exercise in
                    Toggle(isOn: Binding(
                        get: { plan.exercises.contains(exercise) },
                        set: { on in
                            guard var list = planStore.plan?.exercises else { return }
                            if on {
                                if !list.contains(exercise) { list.append(exercise) }
                            } else if list.count > 1 {
                                list.removeAll { $0 == exercise }
                            }
                            planStore.plan?.exercises = list
                        }
                    )) {
                        Text(exercise.title)
                    }
                }
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                }
            } header: {
                Text(T("profile.plan"))
            } footer: {
                Text(T("profile.plan.footer"))
            }
        }
    }

    private var rpeSection: some View {
        Section {
            Toggle(T("rpe.setting"), isOn: $rpeOn)
        } footer: {
            Text(T("rpe.setting.footer"))
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.drill"), isOn: $drillReminder)
                .onChange(of: drillReminder) { _, on in
                    Task { await updateDrillReminder(on) }
                }
            Toggle(T("profile.rem.recheck"), isOn: $recheckReminder)
                .onChange(of: recheckReminder) { _, on in
                    Task { await updateRecheckReminder(on) }
                }
            if remindersBlocked {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("profile.rem.blocked")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        Link(T("rest.denied.open"), destination: url).font(Brand.font(.footnote))
                    }
                }
            }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
        .task(id: scenePhase) { await checkReminders() }
    }

    private var exportSection: some View {
        Section {
            NavigationLink { BackupScreen() } label: { Text(T("backup.title")) }
            if let exportURL {
                ShareLink(item: exportURL) {
                    Text(T("profile.export"))
                }
            } else {
                Text(T("profile.export.empty")).foregroundStyle(Brand.muted)
            }
        } header: {
            Text(T("profile.export.header"))
        } footer: {
            Text(T("profile.export.footer"))
        }
        .task(id: checks.count) { exportURL = ExportFile.writeCSV(checks) }
    }

    private var safetySection: some View {
        Section {
            Text(T("profile.safety.1"))
            Text(T("profile.safety.2"))
            Text(Features.aiPhotoCheck ? T("profile.safety.3") : T("profile.safety.3.video"))
        } header: {
            Text(T("profile.safety"))
        }
        .font(Brand.font(.footnote))
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    @ViewBuilder
    private var lookSection: some View {
        if LookVariant.isTestBuild {
            Section {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { look in
                        Text(look.title).tag(look.rawValue)
                    }
                }
            }
        }
    }

    /// Schalter nie auf „an“ lassen, wenn iOS die Mitteilungen inzwischen gesperrt hat.
    private func checkReminders() async {
        guard scenePhase == .active else { return }
        remindersBlocked = await RestAlert.permission() == .denied
        guard remindersBlocked else { return }
        drillReminder = false
        recheckReminder = false
    }

    private func updateDrillReminder(_ on: Bool) async {
        Reminders.cancel([TechniqueReminders.drillID])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            drillReminder = false
            remindersBlocked = true
            return
        }
        await TechniqueReminders.scheduleDrill()
    }

    private func updateRecheckReminder(_ on: Bool) async {
        Reminders.cancel([TechniqueReminders.recheckID])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            recheckReminder = false
            remindersBlocked = true
            return
        }
        await TechniqueReminders.scheduleRecheck()
    }

    private func deleteAll() {
        try? context.deleteEach(TechniqueCheck.self)
        try? context.deleteEach(DrillLog.self)
        // Tagebuch: Trainings, Routinen, eigene Übungen, Körpergewicht und ein laufendes Training.
        try? context.deleteEach(Workout.self)
        try? context.deleteEach(Routine.self)
        try? context.deleteEach(CustomLift.self)
        try? context.deleteEach(BodyMeasure.self)
        session.discard()
        try? context.save()
        planStore.plan = nil
        badges.reset()
        drillReminder = false
        recheckReminder = false
        TechniqueReminders.removeAll()
        ShareFolder.clear()
        exportURL = nil
        AppSettings.reset()
        AppLanguage.applyToCore()
    }
}
