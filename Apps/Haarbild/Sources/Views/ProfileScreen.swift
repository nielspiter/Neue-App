import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Ich: Rhythmus, Routine, Erinnerungen, Sprache, eigener Stand und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query private var logs: [CareLog]
    @AppStorage(CheckReminder.enabledKey) private var checkReminder = true
    @AppStorage(CareReminder.enabledKey) private var careReminder = false
    @AppStorage(AppLang.key) private var language = ""
    @State private var notificationsBlocked = false
    @State private var deleteFailed = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal, .health]),
                             onDeleteAllData: deleteAll) {
                Group {
                    planSection
                    routineSection
                    remindersSection
                    languageSection
                }
                .listRowBackground(Ink.sheet)
            }
            .scrollContentBackground(.hidden)
            .background(Ink.page.ignoresSafeArea())
            .tint(Ink.text)
            .navigationTitle(T("tab.profile"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .task(id: scenePhase) { notificationsBlocked = await Reminders.promise() == .none }
        .alert(T("profile.deleteFailed"), isPresented: $deleteFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = planStore.plan {
            Section {
                Picker(T("profile.rhythm"), selection: Binding(
                    get: { plan.rhythmWeeks },
                    set: { planStore.plan?.rhythmWeeks = $0 }
                )) {
                    ForEach([4, 6, 8], id: \.self) { Text(T("profile.rhythm.weeks", $0)).tag($0) }
                }
                NavigationLink(T("progress.title")) { ProgressPage() }
                Button(T("profile.redo")) { OnboardingStore.reset() }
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
                        Text(item.shownTitle)
                        Text(item.isDaily ? T("care.daily") : T("care.perWeek", item.timesPerWeek))
                            .font(.subheadline).foregroundStyle(Ink.muted)
                    }
                    .accessibilityElement(children: .combine)
                }
                .onDelete { offsets in planStore.plan?.routine.remove(atOffsets: offsets) }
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
                .onChange(of: checkReminder) { _, on in Task { await update(asking: on) } }
            Toggle(T("profile.rem.care"), isOn: $careReminder)
                .onChange(of: careReminder) { _, on in Task { await update(asking: on) } }
            if notificationsBlocked, checkReminder || careReminder {
                Text(T("profile.rem.blocked")).font(.subheadline).foregroundStyle(Ink.text)
                Button(T("profile.rem.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
        .tint(Ink.muted)
    }

    private var languageSection: some View {
        Section {
            Picker(T("profile.language"), selection: Binding(get: { language }, set: { AppLang.choose($0) })) {
                Text(T("profile.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
            }
            .accessibilityIdentifier("profile.language")
        }
    }

    /// Erinnerungen neu stellen; beim Einschalten vorher um Erlaubnis fragen.
    private func update(asking: Bool) async {
        if asking, planStore.plan != nil { _ = await Reminders.requestPermission() }
        notificationsBlocked = await Reminders.promise() == .none
        await CheckReminder.refresh(plan: planStore.plan, lastCheck: HairMath.lastCheck(checks)?.date)
        await CareReminder.refresh(doneToday: logs.contains { Calendar.current.isDateInToday($0.date) })
    }

    /// Löscht alles, was Haarbild angelegt hat: Checks mit Fotos, Protokoll, Behandlungen, Plan, Abzeichen,
    /// Erinnerungen, Widget-Werte und Berichte. Die Sprachwahl bleibt.
    private func deleteAll() {
        do {
            // Einzeln löschen, damit auch die außerhalb der Datenbank liegenden Fotos sicher mitgehen.
            for item in try context.fetch(FetchDescriptor<HairCheck>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<CareLog>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<Treatment>()) { context.delete(item) }
            try context.save()
        } catch {
            deleteFailed = true
        }
        planStore.plan = nil
        badges.reset()
        PhotoCache.removeAll()
        HairReport.removeOldFiles()
        LocalData.clearSettings()
        Reminders.cancel([CheckReminder.id] + CareReminder.ids())
        HairWidgetValues.clear(HairWidget.store)
    }
}

/// Einstellungen, die „Alle Daten löschen“ auf den Anfang zurücksetzt.
enum LocalData {
    static func clearSettings(_ defaults: UserDefaults = .standard) {
        // Schlüssel entfernen statt auf „aus“ setzen: Sonst bliebe die Check-Erinnerung nach einem Neubeginn stumm.
        for key in [CheckReminder.enabledKey, CareReminder.enabledKey] { defaults.removeObject(forKey: key) }
    }
}

/// Eigener Stand: drei Zahlen und die Abzeichen als schlichte Liste.
struct ProgressPage: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query private var checks: [HairCheck]
    @Query private var logs: [CareLog]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PairRow(title: T("progress.checks"), value: "\(checks.filter { !$0.isImported }.count)")
                PairRow(title: T("progress.streak"), value: T("progress.days", Streaks.compute(dates: logs.map(\.date)).best))
                if let plan = planStore.plan {
                    PairRow(title: T("progress.since"), value: plan.startDate.mediumDay)
                }
                Hairline()
                Text(T("progress.badges")).sectionTitle().padding(.top, 32).padding(.bottom, 14)
                ForEach(badges.all) { badge in
                    Hairline()
                    HStack(alignment: .top, spacing: 14) {
                        HairMark()
                            .stroke(badges.isUnlocked(badge.id) ? Ink.text : Ink.line,
                                    style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 20, height: 17)
                            .padding(.top, 3)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("badge.\(badge.id)")).font(.body.weight(badges.isUnlocked(badge.id) ? .semibold : .regular))
                                .foregroundStyle(badges.isUnlocked(badge.id) ? Ink.text : Ink.muted)
                            Text(T("badge.\(badge.id).d")).font(.subheadline).foregroundStyle(Ink.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        if badges.isUnlocked(badge.id) {
                            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                                .accessibilityLabel(T("progress.reached"))
                        }
                    }
                    .padding(.vertical, 13)
                    .accessibilityElement(children: .combine)
                }
                Hairline()
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Ink.page.ignoresSafeArea())
        .navigationTitle(T("progress.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
