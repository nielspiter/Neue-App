import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“ (Entwurf Profil-B1): Wecker, Schlafprotokoll, Erinnerung, Abo, Datenschutz und Hilfe.
/// Eigene Liste statt `CoreSettingsView`, weil dessen Datenschutz-Teil eine Foto- und KI-Übertragung beschreibt,
/// die es in Nachtbuch nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.reminderKey) private var reminder = false
    @AppStorage(AlarmSettings.reminderHourKey) private var reminderHour = 22
    @AppStorage(AlarmSettings.reminderMinuteKey) private var reminderMinute = 45
    @AppStorage(AppSprache.key) private var language = ""
    @State private var showAlarm = false
    @State private var protocolURL: URL?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @Environment(\.openURL) private var openURL

    private var finishedFacts: [NightFacts] { nights.filter { $0.wakeTime != nil }.map(\.facts) }

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 22
                reminderMinute = parts.minute ?? 45
                scheduleReminder()
            }
        )
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { showAlarm = true } label: {
                        row("alarm", T("profile.alarm"), T("profile.alarm.value", SleepMath.clockText(minutesOfDay: hour * 60 + minute),
                                                              window == 0 ? T("window.off.short") : T("window.minutes", window)))
                    }
                    Button { showAlarm = true } label: {
                        row("bell", T("settings.sound"), T("settings.sound.name"))
                    }
                    Button { showAlarm = true } label: {
                        row("zzz", T("profile.snooze"), T("profile.snooze.value", snooze))
                    }
                    Toggle(isOn: $reminder) {
                        Label(T("profile.reminder"), systemImage: "moon.zzz")
                    }
                    .onChange(of: reminder) { _, _ in scheduleReminder() }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text(T("profile.section.alarm"))
                }
                Section {
                    if core.purchases.hasAccess {
                        if let protocolURL {
                            ShareLink(item: protocolURL) {
                                Label(T("profile.pdf.share"), systemImage: "square.and.arrow.up")
                            }
                        } else {
                            Text(T("profile.pdf.empty")).foregroundStyle(.secondary)
                        }
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.pdf.locked"), systemImage: "lock")
                        }
                    }
                } header: {
                    Text(T("profile.section.pdf"))
                } footer: {
                    Text(T("profile.pdf.footer"))
                }
                Section {
                    if core.purchases.isPremium {
                        Label(T("profile.sub.active"), systemImage: "checkmark.seal").foregroundStyle(Palette.sage)
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.sub.get"), systemImage: "moon.stars")
                        }
                    }
                    Button { showManage = true } label: {
                        Label(T("profile.sub.manage"), systemImage: "creditcard")
                    }
                    Button {
                        Task {
                            let ok = await core.purchases.restore()
                            restoreMessage = ok ? T("profile.restore.ok") : T("profile.restore.none")
                        }
                    } label: {
                        Label(T("profile.restore"), systemImage: "arrow.clockwise")
                    }
                } header: {
                    Text(T("profile.section.sub"))
                } footer: {
                    Text(T("profile.sub.footer"))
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
                    Label(T("profile.private"), systemImage: "lock.shield")
                        .foregroundStyle(.secondary)
                    Button { openURL(core.config.legal.privacy) } label: {
                        Label(T("profile.privacy"), systemImage: "hand.raised")
                    }
                    Button { openURL(core.config.legal.terms) } label: {
                        Label(T("profile.terms"), systemImage: "doc.plaintext")
                    }
                    if let support = core.config.legal.support {
                        Button { openURL(support) } label: {
                            Label(T("profile.help"), systemImage: "questionmark.circle")
                        }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("profile.delete"), systemImage: "trash")
                    }
                } header: {
                    Text(T("profile.section.privacy"))
                } footer: {
                    Text(T("profile.disclaimer"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.ground)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .confirmationDialog(T("profile.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("profile.delete"), role: .destructive, action: deleteAll)
            }
            .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.done")) { restoreMessage = nil }
            }
            .navigationTitle(T("tab.me"))
        }
        .sheet(isPresented: $showAlarm) { AlarmSettingsSheet() }
        .onAppear(perform: makeProtocol)
        .onChange(of: nights.count) { _, _ in makeProtocol() }
    }

    private func row(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack {
            Label(title, systemImage: symbol).foregroundStyle(Palette.ink)
            Spacer()
            Text(value).foregroundStyle(.secondary)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
        }
    }

    private func makeProtocol() {
        let facts = finishedFacts
        protocolURL = facts.isEmpty ? nil : SleepProtocol.file(facts)
    }

    private func scheduleReminder() {
        let id = "nacht.reminder"
        guard reminder else {
            Reminders.cancel([id])
            return
        }
        Task {
            _ = await Reminders.requestPermission()
            await Reminders.scheduleDaily(id: id, hour: reminderHour, minute: reminderMinute,
                                          title: T("reminder.title"), body: T("reminder.body"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Night.self)
        try? context.save()
        Reminders.cancel(["nacht.reminder"])
        AlarmEngine.cancelBackup()
    }
}
