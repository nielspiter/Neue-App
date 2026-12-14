import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Profil: Geburtstermin, Ernährung, Erinnerung an Folsäure und Jod, Abzeichen, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Pregnancy.dueKey) private var dueRaw: Double = 0
    @AppStorage(Pregnancy.dietKey) private var diet = "mixed"
    @AppStorage(Pregnancy.toxoKey) private var toxo = "unknown"
    @AppStorage(SupplementLog.reminderKey) private var reminder = false
    @AppStorage(SupplementLog.reminderHourKey) private var reminderHour = 8
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.system.rawValue
    @State private var confirmEnd = false

    private var dueBinding: Binding<Date> {
        Binding(
            get: { dueRaw > 0 ? Date(timeIntervalSince1970: dueRaw) : Pregnancy.dueDate(fromWeek: 12) },
            set: { dueRaw = Calendar.current.startOfDay(for: $0).timeIntervalSince1970 }
        )
    }

    private var dueRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -14, to: .now) ?? .now
        let end = calendar.date(byAdding: .day, value: 290, to: .now) ?? .now
        return start...end
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    DatePicker(T("profile.due"), selection: dueBinding, in: dueRange, displayedComponents: .date)
                    if dueRaw > 0 {
                        let progress = Pregnancy.progress(due: Date(timeIntervalSince1970: dueRaw))
                        LabeledContent(T("profile.week"), value: Pregnancy.label(week: progress.week, day: progress.day))
                    }
                    Picker(T("profile.diet"), selection: $diet) {
                        Text(T("diet.mixed")).tag("mixed")
                        Text(T("diet.pescetarian")).tag("pescetarian")
                        Text(T("diet.vegetarian")).tag("vegetarian")
                        Text(T("diet.vegan")).tag("vegan")
                    }
                    Picker(T("profile.toxo"), selection: $toxo) {
                        Text(T("toxo.unknown")).tag("unknown")
                        Text(T("toxo.immune")).tag("immune")
                        Text(T("toxo.not_immune")).tag("not_immune")
                    }
                } header: {
                    Text(T("profile.pregnancy"))
                } footer: {
                    Text(T("profile.due.footer") + " " + T("profile.toxo.footer"))
                }
                Section {
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in updateReminder(on) }
                    if reminder {
                        Picker(T("profile.reminder.time"), selection: $reminderHour) {
                            ForEach([6, 7, 8, 9, 12, 18, 20, 21], id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }
                        .onChange(of: reminderHour) { _, _ in updateReminder(true) }
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.care"))
                } footer: {
                    Text(T("profile.reminder.footer"))
                }
                Section {
                    Picker(T("profile.language"), selection: $language) {
                        ForEach(AppLanguage.allCases) { Text($0.nativeName).tag($0.rawValue) }
                    }
                } header: {
                    Text(T("profile.language.header"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    BadgeGrid(store: badges)
                } header: {
                    Text(T("profile.badges"))
                }
                Section {
                    Button(T("profile.end"), role: .destructive) { confirmEnd = true }
                } footer: {
                    Text(T("profile.end.footer"))
                }
            }
            .confirmationDialog(T("profile.end.q"), isPresented: $confirmEnd, titleVisibility: .visible) {
                Button(T("profile.end.keep")) { endPregnancy(deleteData: false) }
                Button(T("profile.end.delete"), role: .destructive) { endPregnancy(deleteData: true) }
            } message: {
                Text(T("profile.end.msg"))
            }
            .scrollContentBackground(.hidden)
            .background(Pass.background.ignoresSafeArea())
            .tint(Pass.ink)
            .navigationTitle(T("tab.profile"))
        }
    }

    private func updateReminder(_ on: Bool) {
        Task {
            if on {
                await SupplementLog.schedule(hour: reminderHour)
            } else {
                Reminders.cancel([SupplementLog.reminderID])
            }
        }
    }

    /// Schwangerschaft beenden (Geburt oder Verlust): Termin weg, Erinnerungen aus; auf Wunsch alle Einträge löschen.
    private func endPregnancy(deleteData: Bool) {
        if deleteData {
            deleteAll()
        } else {
            reminder = false
            Reminders.cancel([SupplementLog.reminderID])
            UserDefaults.standard.removeObject(forKey: Pregnancy.dueKey)
            dueRaw = 0
        }
        OnboardingStore.reset()
    }

    private func deleteAll() {
        try? context.delete(model: FoodCheck.self)
        try? context.delete(model: CaffeineEntry.self)
        try? context.delete(model: KickSession.self)
        try? context.delete(model: Contraction.self)
        try? context.delete(model: HealthValue.self)
        try? context.delete(model: SymptomLog.self)
        try? context.delete(model: Appointment.self)
        try? context.delete(model: ListItem.self)
        try? context.delete(model: BumpPhoto.self)
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        try? context.save()
        badges.reset()
        reminder = false
        Reminders.cancel([SupplementLog.reminderID])
        let defaults = UserDefaults.standard
        [Pregnancy.dueKey, Pregnancy.dietKey, Pregnancy.toxoKey, SupplementLog.key, SupplementLog.reminderHourKey].forEach { defaults.removeObject(forKey: $0) }
    }
}
