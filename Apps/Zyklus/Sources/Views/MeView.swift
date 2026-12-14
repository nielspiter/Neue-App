import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Entwurf Profil-B1): Ziel als Umschalter, übliche Längen mit Plus/Minus, Erinnerungen als Schalter,
/// Sprache, Daten, Abo, Hinweise. Eigene Ansicht statt `CoreSettingsView`, weil dessen Datenschutz-Block von Fotos und
/// KI spricht – Zyklusbuch überträgt nichts.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var plan = ReminderPlan.load()
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("me.goal"), selection: $settings.goal) {
                        Text(T("q.goal.track")).tag(CycleSettings.Goal.track)
                        Text(T("q.goal.conceive")).tag(CycleSettings.Goal.conceive)
                    }
                    .pickerStyle(.segmented)
                } header: { Text(T("me.goal")) }

                Section(T("me.cycle")) {
                    Stepper(value: $settings.usualCycle, in: 21...45) { row(T("me.usualCycle"), T("hist.days", settings.usualCycle)) }
                    Stepper(value: $settings.usualPeriod, in: 2...10) { row(T("me.usualPeriod"), T("hist.days", settings.usualPeriod)) }
                    if FertileWindow.enabled { Toggle(T("me.showFertile"), isOn: $settings.showFertile) }
                    if settings.paused { Button(T("paused.resume")) { settings.paused = false } }
                }

                Section {
                    Toggle(T("me.rem.period"), isOn: $plan.periodSoon)
                    if FertileWindow.enabled, settings.showFertile { Toggle(T("me.rem.fertile"), isOn: $plan.fertile) }
                    Toggle(T("me.rem.pill"), isOn: $plan.pill)
                    if plan.pill { timePicker(T("me.rem.pill.time"), hour: $plan.pillHour, minute: $plan.pillMinute) }
                } header: { Text(T("me.reminders")) } footer: { Text(T("me.reminders.footer")).textRole(.note) }

                Section(T("me.language")) {
                    Picker(T("me.language"), selection: $language) {
                        ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
                    }
                }

                Section(T("me.data")) {
                    ShareLink(item: CycleReport.file(Data(CycleReport.csv(logs: logs.map(\.value)).utf8), name: T("report.file.csv"))) {
                        Label(T("me.export"), systemImage: "square.and.arrow.up")
                    }
                    Label(T("me.health.later"), systemImage: "heart").foregroundStyle(Color.readableSecondary)
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("me.delete"), systemImage: "trash") }
                }

                Section {
                    if core.purchases.hasAccess {
                        Label(T("me.premium.active"), systemImage: "checkmark.seal.fill").foregroundStyle(Palette.garnet)
                    } else {
                        Button { core.isPaywallPresented = true } label: { Label(T("me.premium.get"), systemImage: "sparkles") }
                    }
                    Button(T("me.manage")) { showManage = true }
                    Button(T("me.restore")) {
                        Task { restoreNote = await core.purchases.restore() ? T("me.restore.ok") : T("me.restore.none") }
                    }
                    if let restoreNote { Text(restoreNote).textRole(.note).foregroundStyle(Color.readableSecondary) }
                } header: { Text(T("me.account")) }

                Section {
                    Text(T("me.privacy.body")).textRole(.note)
                    Button(T("me.privacy.link")) { openURL(core.config.legal.privacy) }
                    Button(T("me.terms")) { openURL(core.config.legal.terms) }
                    if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
                } header: { Text(T("me.privacy")) } footer: {
                    Text(T("disclaimer.long")).textRole(.note)
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.me"))
            .manageSubscriptionsSheet(isPresented: $showManage)
            .onChange(of: settings) { _, s in
                s.save()
                reschedule()
            }
            .onChange(of: plan) { _, p in
                p.save()
                reschedule()
            }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    Diary.deleteAll(in: context)
                    Reminders.cancel(ReminderPlan.ids)
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(Color.readableSecondary)
        }
    }

    private func reschedule() {
        let f = CycleMath.forecast(periods: Diary.periodSpans(logs), today: .now,
                                   usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
        let p = plan, s = settings
        Task { await p.schedule(forecast: f, settings: s) }
    }

    private func timePicker(_ title: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(bySettingHour: hour.wrappedValue, minute: minute.wrappedValue, second: 0, of: .now) ?? .now },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour.wrappedValue = c.hour ?? 20
                minute.wrappedValue = c.minute ?? 0
            }), displayedComponents: .hourAndMinute)
    }
}
