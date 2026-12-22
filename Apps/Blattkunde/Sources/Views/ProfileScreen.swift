import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Haushalt für die Gift-Hervorhebung ganz oben (Entwurf), dann Sprache (9 zur Wahl), Gieß-Erinnerung, Abzeichen; Abo, Datenschutz und Löschen kommen vom Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Household.remindersKey) private var reminders = false
    @AppStorage(Household.reminderHourKey) private var reminderHour = 8
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @State private var household = Set(Household.members)
    /// iOS verbietet Mitteilungen (Blattkunde-P4): Hinweis mit Weg in die Einstellungen statt still „aus“.
    @State private var notificationsBlocked = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    memberToggle("kids", T("q.household.kids"))
                    memberToggle("dog", T("q.household.dog"))
                    memberToggle("cat", T("q.household.cat"))
                } header: {
                    Text(T("profile.household"))
                } footer: {
                    Text(T("profile.household.footer"))
                }
                Section {
                    LanguagePicker()
                } header: {
                    Text(T("profile.language.header"))
                }
                Section {
                    Toggle(T("profile.reminders"), isOn: $reminders)
                        .tint(Herb.violet)
                        .onChange(of: reminders) { _, on in
                            Task {
                                // Einschalten fragt jedes Mal neu; verbietet iOS es, steht ein ehrlicher Hinweis darunter.
                                if on {
                                    let granted = await Reminders.requestPermission()
                                    let step = ReminderAccess.afterToggle(granted: granted)
                                    reminders = step.remindersOn
                                    notificationsBlocked = step.showsHint
                                }
                                await rescheduleAll()
                            }
                        }
                    if notificationsBlocked {
                        NotificationsBlockedHint()
                            .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                    }
                    if reminders {
                        Picker(T("profile.reminders.hour"), selection: $reminderHour) {
                            ForEach([7, 8, 9, 12, 18, 19, 20], id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }
                        .onChange(of: reminderHour) { _, _ in Task { await rescheduleAll() } }
                    }
                } header: {
                    Text(T("profile.reminders.header"))
                } footer: {
                    Text(T("profile.reminders.footer"))
                }
                Section {
                    BadgeSheets(store: badges)
                } header: {
                    Text(T("profile.badges"))
                }
                Section {
                    Text(T("profile.note"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            // Ein Grund wie in den Reitern (Blattkunde-D9); unten Platz für die Menüleiste, nichts darunter abgeschnitten (D8).
            .scrollContentBackground(.hidden)
            .background(Herb.sheet.ignoresSafeArea())
            .contentMargins(.bottom, 110, for: .scrollContent)
            .navigationTitle(T("tab.profile"))
            .task { await checkNotifications() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await checkNotifications() } }
            }
        }
    }

    /// Verbietet iOS Mitteilungen, darf der Schalter nie „an“ zeigen; der Hinweis erklärt, wo man es erlaubt.
    @MainActor private func checkNotifications() async {
        let blocked = ReminderAccess.showsHint(promise: await Reminders.promise())
        notificationsBlocked = blocked
        if blocked && reminders { reminders = false }
        if !blocked { UserDefaults.standard.set(false, forKey: Household.blockedKey) }
    }

    private func memberToggle(_ id: String, _ title: String) -> some View {
        Toggle(title, isOn: Binding(
            get: { household.contains(id) },
            set: { on in
                if on { household.insert(id); household.remove("none") } else { household.remove(id) }
                var answers = OnboardingStore.load()
                answers.values["household"] = household.isEmpty ? "none" : household.sorted().joined(separator: ",")
                OnboardingStore.save(answers)
            }
        ))
        .tint(Herb.violet)
    }

    @MainActor private func rescheduleAll() async {
        for specimen in specimens { await Watering.schedule(for: specimen) }
    }

    private func deleteAll() {
        // Alle Erinnerungen mit löschen: Gießen/Düngen je Pflanze und die Nachkontrolle je Fall (Blattkunde-P5).
        Reminders.cancel(specimens.flatMap { Watering.reminderIDs($0.number) } + cases.map { "pflanzen.recheck.\($0.number)" })
        try? context.delete(model: Specimen.self)
        try? context.delete(model: DoctorCase.self)
        try? context.save()
        badges.reset()
    }
}

/// Mitteilungs-Erlaubnis (Blattkunde-P4), getestet in BlattkundeTests.
enum ReminderAccess {
    /// Nach dem Einschalten im Profil: erlaubt → an; verboten → aus und Hinweis mit Weg in die Einstellungen.
    static func afterToggle(granted: Bool) -> (remindersOn: Bool, showsHint: Bool) { (granted, !granted) }

    /// Hinweis zeigen, solange iOS Mitteilungen verbietet.
    static func showsHint(promise: Reminders.Promise) -> Bool { promise == .none }
}

/// Abzeichen als kleine Herbarblätter 56 pt (Blattkunde-D10) statt Verlaufskreise; Namen in zwei Zeilen, nichts abgeschnitten (D8).
struct BadgeSheets: View {
    let store: BadgeStore

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
                  alignment: .center, spacing: 16) {
            ForEach(store.all) { badge in
                let unlocked = store.isUnlocked(badge.id)
                VStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(unlocked ? Herb.paper : Herb.sheet)
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(unlocked ? Herb.paperLine : Herb.line,
                                          style: StrokeStyle(lineWidth: 1, dash: unlocked ? [] : [4, 3]))
                        Image(systemName: unlocked ? badge.systemImage : "lock")
                            .font(.system(size: unlocked ? 22 : 15, weight: .regular))
                            .foregroundStyle(unlocked ? Herb.violet : Herb.mute)
                    }
                    .frame(width: 48, height: 56)
                    .modifier(TapeIf(on: unlocked))
                    Text(badge.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(unlocked ? Herb.ink : Herb.mute)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(unlocked ? "\(badge.title). \(badge.detail)" : "\(badge.title), \(T("badge.locked")). \(badge.detail)")
            }
        }
        .padding(.vertical, 8)
    }
}

/// Papierstreifen nur auf verdienten Abzeichen.
private struct TapeIf: ViewModifier {
    let on: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if on { content.tapedCorners(width: 16) } else { content }
    }
}
