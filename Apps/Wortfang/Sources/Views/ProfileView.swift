import SwiftUI
import PhotoCore

/// „Ich“: Lernsprache, Minuten am Tag, Erinnerung, Sprache der App, Abo, Datenblatt und die Einstellungen des Kerns.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 10
    @AppStorage(Erinnerung.enabledKey) private var reminder = false
    @AppStorage(Erinnerung.hourKey) private var reminderHour = 19
    @AppStorage(Erinnerung.minuteKey) private var reminderMinute = 0

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 19
                reminderMinute = parts.minute ?? 0
                Erinnerung.planen()
            }
        )
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(selection: $target) {
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(Lernsprache.name(code)).tag(code)
                        }
                    } label: {
                        Label(T("profile.target"), systemImage: "character.bubble")
                    }
                    Picker(selection: $minutes) {
                        ForEach([5, 10, 15, 20], id: \.self) { value in
                            Text(T("q.minutes.value", value)).tag(value)
                        }
                    } label: {
                        Label(T("profile.minutes"), systemImage: "clock")
                    }
                    Toggle(isOn: $reminder) {
                        Label(T("profile.reminder"), systemImage: "bell")
                    }
                    .onChange(of: reminder) { _, on in
                        if on {
                            Task {
                                let allowed = await Reminders.requestPermission()
                                if !allowed { reminder = false }
                                Erinnerung.planen()
                            }
                        } else {
                            Erinnerung.planen()
                        }
                    }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text(T("profile.section.learn"))
                } footer: {
                    Text(T("profile.learn.footer", store.streak(now: CoreClock.now)))
                }

                Section {
                    Picker(selection: $language) {
                        Text(T("language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    } label: {
                        Label(T("profile.section.language"), systemImage: "globe")
                    }
                } header: {
                    Text(T("profile.section.language"))
                } footer: {
                    Text(T("profile.language.footer"))
                }

                Section {
                    if core.purchases.hasAccess {
                        Label(T("profile.sub.active"), systemImage: "checkmark.seal")
                            .foregroundStyle(Stil.akzent)
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.sub.get"), systemImage: "star")
                        }
                        Text(T("profile.sub.free", core.gate.freeScansLeft))
                            .textRole(.note)
                            .foregroundStyle(Stil.leise)
                    }
                    NavigationLink {
                        CoreSettingsView(onDeleteAllData: { store.deleteAll() }) { EmptyView() }
                            .navigationTitle(T("profile.settings"))
                    } label: {
                        Label(T("profile.settings"), systemImage: "gearshape")
                    }
                } header: {
                    Text(T("profile.section.sub"))
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("datasheet.leaves")).textRole(.bodyStrong)
                        Text(T("datasheet.leaves.body")).textRole(.note).foregroundStyle(Stil.leise)
                        Text(T("datasheet.stays")).textRole(.bodyStrong).padding(.top, 4)
                        Text(T("datasheet.stays.body")).textRole(.note).foregroundStyle(Stil.leise)
                        Text(T("datasheet.device")).textRole(.bodyStrong).padding(.top, 4)
                        Text(T("datasheet.device.body")).textRole(.note).foregroundStyle(Stil.leise)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 4)
                } header: {
                    Text(T("profile.section.data"))
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("tab.me"))
        }
    }
}

/// Tägliche Erinnerung an die Runde (lokal auf dem iPhone, ohne Schuld-Sätze, SOLL Abschnitt 8).
enum Erinnerung {
    static let id = "wortfang.daily"
    static let enabledKey = "reminder.enabled"
    static let hourKey = "reminder.hour"
    static let minuteKey = "reminder.minute"

    static func planen(defaults: UserDefaults = .standard) {
        Reminders.cancel([id])
        guard defaults.bool(forKey: enabledKey) else { return }
        let hour = defaults.object(forKey: hourKey) as? Int ?? 19
        let minute = defaults.object(forKey: minuteKey) as? Int ?? 0
        let title = T("reminder.title")
        let body = T("reminder.body")
        Task { await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: title, body: body) }
    }
}
