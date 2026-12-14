import SwiftUI
import PhotoCore

/// Profil: Kern-Profil (Abo, Datenschutz, Hilfe) mit den Einstellungen der App davor:
/// Instrument, tägliche Erinnerung, Kammerton, Sprache.
struct ProfileScreen: View {
    @Environment(PieceStore.self) private var store
    @Environment(TunerEngine.self) private var tuner
    @AppStorage(Instrument.key) private var instrument = Instrument.piano.rawValue
    @AppStorage(AppRecipe.minutesKey) private var minutes = 20
    @AppStorage(ProfileScreen.reminderKey) private var reminder = false
    @AppStorage(ProfileScreen.reminderHourKey) private var reminderHour = 18
    @AppStorage(ProfileScreen.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage(AppSprache.key) private var language = ""

    static let reminderKey = "reminder.on"
    static let reminderHourKey = "reminder.hour"
    static let reminderMinuteKey = "reminder.minute"
    static let reminderID = "notenpult.daily"

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderHour = parts.hour ?? 18
                reminderMinute = parts.minute ?? 0
                scheduleReminder()
            }
        )
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.instrument"), selection: $instrument) {
                        ForEach(Instrument.allCases) { item in
                            Text(item.title).tag(item.rawValue)
                        }
                    }
                    Stepper(T("profile.minutes", minutes), value: $minutes, in: 5...120, step: 5)
                } header: {
                    Text(T("profile.section.practice"))
                } footer: {
                    Text(T("profile.instrument.footer"))
                }

                Section {
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, _ in scheduleReminder() }
                    if reminder {
                        DatePicker(T("profile.reminder.time"), selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text(T("profile.section.reminder"))
                }

                Section {
                    Stepper(value: Binding(get: { tuner.a4 }, set: { tuner.setA4($0) }), in: NoteMath.a4Range, step: 1) {
                        Text(T("tuner.a4.value", Int(tuner.a4.rounded())))
                    }
                } header: {
                    Text(T("tuner.a4"))
                } footer: {
                    Text(T("profile.a4.footer"))
                }

                Section {
                    Picker(T("profile.language"), selection: $language) {
                        Text(T("language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    }
                    .onChange(of: language) { _, code in AppSprache.applyToSystem(code) }
                } header: {
                    Text(T("profile.language"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func scheduleReminder() {
        guard reminder else {
            Reminders.cancel([Self.reminderID])
            return
        }
        let hour = reminderHour, minute = reminderMinute
        Task {
            _ = await Reminders.requestPermission()
            await Reminders.scheduleDaily(id: Self.reminderID, hour: hour, minute: minute,
                                          title: T("reminder.title"), body: T("reminder.body"))
        }
    }

    private func deleteAll() {
        store.deleteAll()
        Reminders.cancel([Self.reminderID])
        reminder = false
    }
}

/// Seite nach dem Fragebogen: der persönliche Übe-Plan in drei Schritten.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var minutes: Int { answers.int("minutes") ?? 20 }
    private var instrument: String {
        Instrument(rawValue: answers["instrument"] ?? "")?.title ?? T("instrument.other")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PultLabel(T("plan.page.label"))
                PultTitle(T("plan.page.title", minutes))
                    .padding(.top, 6)
                Text(T("plan.page.sub", instrument))
                    .font(Stil.text(.body))
                    .foregroundStyle(Stil.muted)
                    .padding(.top, 6)
                DeskEdge().padding(.top, 14)

                step(1, T("plan.page.s1.title"), T("plan.page.s1.text"))
                step(2, T("plan.page.s2.title"), T("plan.page.s2.text"))
                LadderView(ladder: TempoLadder(start: 64, target: 96), state: SectionState(status: .shaky, currentBpm: 76), height: 64)
                    .padding(.top, 12)
                step(3, T("plan.page.s3.title"), T("plan.page.s3.text"))

                Text(T("plan.page.free"))
                    .font(Stil.text(.footnote))
                    .foregroundStyle(Stil.muted)
                    .padding(.top, Stil.gap)
                Button(T("plan.page.go"), action: onContinue)
                    .buttonStyle(.pult)
                    .padding(.top, 12)
            }
            .pultMargins()
            .padding(.vertical, 24)
        }
        .pultBackground()
    }

    private func step(_ number: Int, _ title: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)")
                .font(Stil.figure(.title2))
                .foregroundStyle(Stil.accent)
                .frame(width: 24, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Stil.text(.body, weight: .semibold)).foregroundStyle(Stil.ink)
                Text(text).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, Stil.gap)
        .accessibilityElement(children: .combine)
    }
}
