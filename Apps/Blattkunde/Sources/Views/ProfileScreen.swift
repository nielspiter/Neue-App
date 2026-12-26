import SwiftUI
import SwiftData
import PhotoCore

/// Profil: oben, was im Garten den eigenen Haushalt betrifft, dann der Haushalt selbst, Erinnerungen, Sprache, Abzeichen;
/// Abo, Datenschutz und Löschen kommen vom Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Household.remindersKey) private var reminders = false
    @AppStorage(Household.reminderHourKey) private var reminderHour = 8
    @Query private var cases: [DoctorCase]
    @Query(sort: \Specimen.number) private var specimens: [Specimen]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var household = Set(Household.members)
    @AppStorage(Household.revisionKey) private var householdRevision = 0
    /// iOS verbietet Mitteilungen (Blattkunde-P4): Hinweis mit Weg in die Einstellungen statt still „aus“.
    @State private var notificationsBlocked = false
    /// Hinweis mit „×“ geschlossen; erscheint wieder, wenn man Erinnerungen erneut einschaltet und iOS sie verbietet.
    @State private var hintDismissed = false
    @Environment(\.scenePhase) private var scenePhase
    /// Linker Rand der Listenzeilen, gemessen am Titel (je nach iPhone 16 oder 20): Fotos und Hinweis halten denselben.
    @State private var edge: CGFloat = 20

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    // Eigene Zeile mit dem Einzug der Liste: So steht der Titel genau über den Schaltern darunter.
                    summaryTitle
                        .listRowSeparator(.hidden)
                        .listRowBackground(Herb.sheet)
                    if !check.plants.isEmpty {
                        summaryPhotos
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .listRowBackground(Herb.sheet)
                    }
                }
                Section {
                    memberToggle("kids", T("q.household.kids"))
                    memberToggle("dog", T("q.household.dog"))
                    memberToggle("cat", T("q.household.cat"))
                } header: {
                    if Household.hasMembers { Text(T("q.household.title")) }
                } footer: {
                    Text(T("profile.household.footer"))
                }
                .listRowBackground(Herb.sheet)
                Section {
                    Toggle(T("profile.reminders"), isOn: $reminders)
                        .tint(Herb.jade)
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
                            .listRowInsets(EdgeInsets(top: 8, leading: edge, bottom: 8, trailing: edge))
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
                    if reminders { Text(T("profile.reminders.footer")) }
                }
                .listRowBackground(Herb.sheet)
                Section {
                    LanguagePicker()
                }
                .listRowBackground(Herb.sheet)
                Section {
                    // Zugeklappt eine Zeile mit dem Stand; die ganze Liste einen Tipp tiefer.
                    DisclosureGroup {
                        BadgeList(store: badges)
                    } label: {
                        HStack {
                            Text(T("profile.badges"))
                            Spacer(minLength: 8)
                            Text(verbatim: "\(badges.all.filter { badges.isUnlocked($0.id) }.count)/\(badges.all.count)")
                                .foregroundStyle(Herb.mute)
                                .monospacedDigit()
                        }
                    }
                    .tint(Herb.mute)
                }
                .listRowBackground(Herb.sheet)
                Section {
                    Text(T("profile.note"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .listRowBackground(Herb.sheet)
            }
            .listStyle(.grouped)
            // Ein Grund wie in den Reitern (Blattkunde-D9); unten Platz für die Menüleiste, nichts darunter abgeschnitten (D8).
            .scrollContentBackground(.hidden)
            .background(Herb.sheet.ignoresSafeArea())
            .contentMargins(.top, 0, for: .scrollContent)
            .contentMargins(.bottom, 110, for: .scrollContent)
            .toolbar(.hidden, for: .navigationBar)
            .task { await checkNotifications() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await checkNotifications() } }
            }
        }
    }

    /// „2 giftige Pflanzen im Garten“ mit den zwei wichtigsten Fotos, groß; alle Namen stehen unten bei Kindern, Hund und Katze.
    private var check: HouseholdCheck {
        HouseholdCheck(garden: specimens.filter(\.inGarden), members: householdRevision >= 0 ? Household.members : [])
    }

    private var summaryTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            PageTitle(check.title)
            if let detail = check.detail {
                Text(detail).font(HerbFont.scaled(17)).foregroundStyle(Herb.mute).fixedSize(horizontal: false, vertical: true)
            }
        }
        .background {
            GeometryReader { box in
                Color.clear.onChange(of: box.frame(in: .global).minX, initial: true) { _, x in
                    if (8...40).contains(x) { edge = x }
                }
            }
        }
    }

    @ViewBuilder private var summaryPhotos: some View {
        let plants = check.plants
        if typeSize.isAccessibilitySize {
            VStack(spacing: 2) { ForEach(plants.prefix(2)) { tile($0, inset: edge).frame(height: 260) } }
        } else {
            HStack(spacing: 2) { ForEach(plants.prefix(2)) { tile($0, inset: $0.id == plants.first?.id ? edge : 14) } }.frame(height: 240)
        }
    }

    private func tile(_ plant: Specimen, inset: CGFloat) -> some View {
        ShieldTile(name: plant.displayName, photo: PhotoCache.image(plant.currentPhoto), toxicity: plant.analysis?.shownToxicity ?? .unknown,
                   inset: inset)
    }

    /// Verbietet iOS Mitteilungen, darf der Schalter nie „an“ zeigen; der Hinweis erklärt, wo man es erlaubt.
    @MainActor private func checkNotifications() async {
        let blocked = ReminderAccess.showsHint(promise: await ReminderAccess.promise())
        notificationsBlocked = blocked
        if blocked && reminders { reminders = false }
        if !blocked { UserDefaults.standard.set(false, forKey: Household.blockedKey) }
    }

    /// Welche Gartenpflanzen für dieses Mitglied giftig oder unbekannt sind; nichts davon, dann keine Zeile.
    private func caution(_ id: String) -> String? {
        guard household.contains(id) else { return nil }
        let names = HouseholdCheck(garden: specimens.filter(\.inGarden), members: [id]).plants.map { plant in
            // Die Überschrift zählt nur giftige Pflanzen; „unbekannt“ steht darum hier ausdrücklich dabei.
            let isRisk = Household.isRisk(plant.analysis?.shownToxicity ?? .unknown, members: [id])
            return isRisk ? plant.displayName : "\(plant.displayName) (\(ToxicLevel.unknown.label))"
        }
        return names.isEmpty ? nil : T("profile.member.caution", PlantLanguage.list(names))
    }

    private func memberToggle(_ id: String, _ title: String) -> some View {
        Toggle(isOn: Binding(
            get: { household.contains(id) },
            set: { on in
                if on { household.insert(id); household.remove("none") } else { household.remove(id) }
                var answers = OnboardingStore.load()
                answers.values["household"] = household.isEmpty ? "none" : household.sorted().joined(separator: ",")
                OnboardingStore.save(answers)
                householdRevision += 1
            }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if let line = caution(id) {
                    Text(line).font(HerbFont.scaled(15)).foregroundStyle(Herb.warn).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .tint(Herb.jade)
    }

    @MainActor private func rescheduleAll() async {
        await Watering.scheduleAll(context: context)
    }

    private func deleteAll() {
        // Auch alle Mitteilungen (geplante und schon angezeigte) und die Einstellungen der App (Blattkunde-P5).
        Watering.cancelAllReminders(cases: cases)
        Household.eraseSettings()
        try? context.deleteEach(Specimen.self)
        try? context.deleteEach(DoctorCase.self)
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

/// Abzeichen als Zeilen: Zeichen, Name, Erklärung; noch nicht verdiente blass mit Schloss.
struct BadgeList: View {
    let store: BadgeStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(store.all) { badge in
                let unlocked = store.isUnlocked(badge.id)
                HStack(spacing: 14) {
                    Image(systemName: unlocked ? badge.systemImage : "lock")
                        .font(.system(size: 17))
                        .foregroundStyle(unlocked ? Herb.onJade : Herb.mute)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(unlocked ? Herb.jade : Herb.card))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(badge.title).font(HerbFont.scaled(17)).foregroundStyle(unlocked ? Herb.ink : Herb.mute)
                        Text(badge.detail).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(unlocked ? "\(badge.title). \(badge.detail)" : "\(badge.title), \(T("badge.locked")). \(badge.detail)")
            }
        }
        .padding(.vertical, 6)
    }
}
