import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Haushalt für die Gift-Hervorhebung ganz oben (Entwurf), dann Sprache (9 zur Wahl), Gieß-Erinnerung, Abzeichen; Abo, Datenschutz und Löschen kommen vom Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Household.remindersKey) private var reminders = false
    @AppStorage(Household.reminderHourKey) private var reminderHour = 8
    @Query private var cases: [DoctorCase]
    @State private var household = Set(Household.members)
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    /// iOS verbietet Mitteilungen (Blattkunde-P4): Hinweis mit Weg in die Einstellungen statt still „aus“.
    @State private var notificationsBlocked = false
    /// Hinweis mit „×“ geschlossen; erscheint wieder, wenn man Erinnerungen erneut einschaltet und iOS sie verbietet.
    @State private var hintDismissed = false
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
                // Ohne eigene Überschrift (die Zeile heißt schon „Sprache“): So enden die Abzeichen über der Menüleiste (D14).
                Section {
                    LanguagePicker()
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
                                    if step.showsHint { hintDismissed = false }
                                }
                                await rescheduleAll()
                            }
                        }
                    if notificationsBlocked && !hintDismissed {
                        NotificationsBlockedHint(onDismiss: { hintDismissed = true })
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
        let blocked = ReminderAccess.showsHint(promise: await ReminderAccess.promise())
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
                householdRevision += 1
            }
        ))
        .tint(Herb.violet)
    }

    @MainActor private func rescheduleAll() async {
        await Watering.scheduleAll(context: context)
    }

    private func deleteAll() {
        // Auch alle Mitteilungen (geplante und schon angezeigte) und die Einstellungen der App (Blattkunde-P5).
        Watering.cancelAllReminders(cases: cases)
        Household.eraseSettings()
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

    /// Nur für Bildschirmfotos (`-shotNotifDenied YES`): tut so, als hätte iOS Mitteilungen verboten (Blattkunde-P4).
    static var simulatesDenied: Bool { UserDefaults.standard.bool(forKey: "shotNotifDenied") }

    /// Was iOS für Mitteilungen erlaubt; beim Bildschirmfoto-Startargument „verboten“.
    static func promise() async -> Reminders.Promise {
        if simulatesDenied { return .none }
        return await Reminders.promise()
    }
}

/// Abzeichen als kleine Herbarblätter (Blattkunde-D10) in EINER Reihe zu fünf (Blattkunde-D14): Der Abschnitt ist flach genug,
/// dass er über der Menüleiste endet, statt halb darunter zu liegen. Ab großer Schrift eine Zeile je Abzeichen mit Erklärung.
/// Kein `minimumScaleFactor` in der Liste: Damit blieb das Profil im Simulator leer (Lauf 3, Foto-Lauf 50985178715).
struct BadgeSheets: View {
    let store: BadgeStore
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize > .xLarge {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(store.all) { badge in
                    let unlocked = store.isUnlocked(badge.id)
                    HStack(spacing: 14) {
                        BadgeLeaf(symbol: badge.systemImage, unlocked: unlocked)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(badge.title).font(HerbFont.scaled(15, weight: .medium)).foregroundStyle(unlocked ? Herb.ink : Herb.mute)
                            Text(badge.detail).font(HerbFont.text(13)).foregroundStyle(Herb.mute)
                        }
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(badge, unlocked))
                }
            }
            .padding(.vertical, 6)
        } else {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4, alignment: .top), count: 5), alignment: .center, spacing: 8) {
                ForEach(store.all) { badge in
                    let unlocked = store.isUnlocked(badge.id)
                    VStack(spacing: 6) {
                        BadgeLeaf(symbol: badge.systemImage, unlocked: unlocked)
                        Text(badge.title)
                            .font(HerbFont.scaled(11, weight: .medium))
                            .foregroundStyle(unlocked ? Herb.ink : Herb.mute)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(badge, unlocked))
                }
            }
            .padding(.vertical, 6)
        }
    }

    private func spoken(_ badge: Badge, _ unlocked: Bool) -> String {
        unlocked ? "\(badge.title). \(badge.detail)" : "\(badge.title), \(T("badge.locked")). \(badge.detail)"
    }
}

/// Ein Abzeichen: verdient als weißes Blatt mit Papierstreifen, sonst gestrichelt mit Schloss.
private struct BadgeLeaf: View {
    let symbol: String
    let unlocked: Bool

    var body: some View {
        let sheet = ZStack {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(unlocked ? Herb.paper : Herb.sheet)
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(unlocked ? Herb.paperLine : Herb.line, style: StrokeStyle(lineWidth: 1, dash: unlocked ? [] : [4, 3]))
            Image(systemName: unlocked ? symbol : "lock")
                .font(.system(size: unlocked ? 15 : 11, weight: .regular))
                .foregroundStyle(unlocked ? Herb.violet : Herb.mute)
        }
        .frame(width: 30, height: 36)
        if unlocked { sheet.tapedCorners(width: 16, height: 5) } else { sheet }
    }
}
