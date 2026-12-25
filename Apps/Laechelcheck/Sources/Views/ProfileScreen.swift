import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Zahnarzt-Termin, Foto-Takt, Putz-Erinnerung, Export, Abzeichen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @Query private var diary: [StainEntry]

    @State private var lastVisit = DentistPlan.lastVisit ?? .now
    @State private var knowsVisit = DentistPlan.lastVisit != nil
    @State private var months = DentistPlan.intervalMonths
    @State private var photoDays = PhotoRhythm.intervalDays
    @AppStorage("laechelcheck.brush.reminders") private var brushReminders = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Toggle(T("profile.dentist.known"), isOn: $knowsVisit)
                    if knowsVisit {
                        DatePicker(T("profile.dentist.last"), selection: $lastVisit, in: ...Date.now, displayedComponents: .date)
                        Picker(T("profile.dentist.every"), selection: $months) {
                            Text(T("profile.months", 6)).tag(6)
                            Text(T("profile.months", 12)).tag(12)
                        }
                        if let due = DentistPlan.nextDue(lastVisit: lastVisit, months: months) {
                            KeyValueRow(T("profile.dentist.next"), value: due.formatted(.dateTime.month(.wide).year()),
                                        systemImage: "calendar.badge.clock")
                        }
                    }
                } header: {
                    Text(T("profile.dentist"))
                } footer: {
                    Text(T("profile.dentist.footer"))
                }
                .onChange(of: knowsVisit) { _, _ in saveDentist() }
                .onChange(of: lastVisit) { _, _ in saveDentist() }
                .onChange(of: months) { _, _ in saveDentist() }

                Section {
                    Picker(T("profile.photo.rhythm"), selection: $photoDays) {
                        Text(T("profile.photo.weekly")).tag(7)
                        Text(T("profile.photo.biweekly")).tag(14)
                        Text(T("profile.photo.monthly")).tag(28)
                    }
                    .onChange(of: photoDays) { _, value in
                        PhotoRhythm.intervalDays = value
                        if let last = checks.first?.date { Task { await PhotoRhythm.schedule(after: last) } }
                    }
                    Toggle(T("profile.brush.reminders"), isOn: $brushReminders)
                        .onChange(of: brushReminders) { _, on in Task { await setBrushReminders(on) } }
                } header: {
                    Text(T("profile.reminders"))
                } footer: {
                    Text(T("profile.reminders.footer"))
                }

                Section {
                    let answers = OnboardingStore.load()
                    KeyValueRow(T("profile.goal"), value: Self.goalText(answers), systemImage: "target")
                    KeyValueRow(T("profile.habits"), value: Self.habitsText(answers), systemImage: "cup.and.saucer.fill")
                    ShareLink(item: HistoryExport.csv(checks), preview: SharePreview(T("export.title"))) {
                        Label(T("export.action"), systemImage: "square.and.arrow.up")
                    }
                    .disabled(checks.isEmpty)
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.you"))
                } footer: {
                    Text(T("export.footer"))
                }

                Section {
                    BadgeGrid(store: badges).padding(.vertical, 6)
                } header: {
                    Text(T("profile.badges", badges.unlocked.count, badges.all.count))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func saveDentist() {
        DentistPlan.lastVisit = knowsVisit ? lastVisit : nil
        DentistPlan.intervalMonths = months
        Achievements.evaluate(checks: checks, diary: diary, badges: badges)
        Task {
            if knowsVisit, await Reminders.requestPermission() { await DentistPlan.scheduleReminder() }
            else { Reminders.cancel([DentistPlan.reminderID]) }
        }
    }

    private func setBrushReminders(_ on: Bool) async {
        Reminders.cancel(BrushLog.reminderIDs)
        guard on, await Reminders.requestPermission() else { return }
        for (slot, id) in zip(BrushLog.Slot.allCases, BrushLog.reminderIDs) {
            await Reminders.scheduleDaily(id: id, hour: slot.reminderHour, minute: 0,
                                          title: T("reminder.brush.title"), body: T("reminder.brush.\(slot.rawValue)"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: SmileCheck.self)
        try? context.delete(model: StainEntry.self)
        try? context.save()
        badges.reset()
        BrushLog.reset()
        DentistPlan.reset()
        WhiteningPlan.reset()
        Reminders.cancel(BrushLog.reminderIDs + [PhotoRhythm.reminderID])
        brushReminders = false
        knowsVisit = false
    }

    static func goalText(_ answers: OnboardingAnswers) -> String {
        let value = answers["goal"] ?? ""
        return ["whitening", "stains", "care", "curious"].contains(value) ? T("q.goal.\(value)") : T("profile.unknown")
    }

    static func habitsText(_ answers: OnboardingAnswers) -> String {
        let list = answers.list("habits").compactMap { StainKind(rawValue: $0)?.title }
        return list.isEmpty ? T("q.habits.none") : list.joined(separator: ", ")
    }
}
