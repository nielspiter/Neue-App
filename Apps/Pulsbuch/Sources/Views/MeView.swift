import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil „Ich“ (Entwurf Profil-A1): Gruppen Messen, Daten, Konto. Eigene Ansicht statt `CoreSettingsView`, weil dessen
/// Datenschutz-Block von Fotos und KI spricht – Pulsbuch überträgt nichts.
struct MeView: View {
    @Environment(\.dismiss) private var dismissSettings
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Reading.date) private var readings: [Reading]
    @State private var plan = ReminderPlan.load()
    @State private var target = TargetRange.load()
    @State private var editTarget = false
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("me.morning"), isOn: $plan.morningOn)
                    if plan.morningOn { timePicker(T("me.morning.time"), hour: $plan.morningHour, minute: $plan.morningMinute) }
                    Toggle(T("me.evening"), isOn: $plan.eveningOn)
                    if plan.eveningOn { timePicker(T("me.evening.time"), hour: $plan.eveningHour, minute: $plan.eveningMinute) }
                    Button { editTarget = true } label: {
                        HStack {
                            Text(T("me.target")).foregroundStyle(.primary)
                            Spacer()
                            Text(target?.text ?? T("me.target.none")).foregroundStyle(Color.readableSecondary)
                        }
                    }
                } header: { Text(T("me.measure")) } footer: { Text(T("me.selfentered")) }
                Section(T("me.language.section")) {
                    LanguagePicker()
                }
                Section(T("me.data")) {
                    ShareLink(item: DoctorReport.file(Data(Insights.csv(readings.map(\.value)).utf8), name: T("report.file.csv"))) {
                        Label(T("me.export"), systemImage: "square.and.arrow.up")
                    }
                    Label(T("me.health.later"), systemImage: "heart")
                        .foregroundStyle(Color.readableSecondary)
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("me.delete"), systemImage: "trash")
                    }
                }
                Section {
                    if core.purchases.hasAccess {
                        Label(T("me.premium.active"), systemImage: "checkmark.seal.fill").foregroundStyle(AppRecipe.theme.accent)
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
            .navigationTitle(T("settings.open"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismissSettings() } }
            }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .onChange(of: plan) { _, newValue in
                newValue.save()
                Task { await newValue.schedule() }
            }
            .sheet(isPresented: $editTarget, onDismiss: { target = TargetRange.load() }) { TargetEditor() }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    try? context.delete(model: Reading.self)
                    try? context.save()
                }
            }
        }
    }

    private func timePicker(_ title: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(bySettingHour: hour.wrappedValue, minute: minute.wrappedValue, second: 0, of: .now) ?? .now },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour.wrappedValue = c.hour ?? 7
                minute.wrappedValue = c.minute ?? 30
            }), displayedComponents: .hourAndMinute)
    }
}

/// Eigenen Zielbereich eintragen (vom Arzt genannt). Ab Werk leer; keine Vorgabe aus Leitlinien.
struct TargetEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var on = TargetRange.load() != nil
    @State private var sys = TargetRange.load()?.systolicBelow ?? 135
    @State private var dia = TargetRange.load()?.diastolicBelow ?? 85

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("target.use"), isOn: $on)
                    if on {
                        Stepper(value: $sys, in: 100...180, step: 5) { Text(T("target.sys", sys)) }
                        Stepper(value: $dia, in: 60...110, step: 5) { Text(T("target.dia", dia)) }
                    }
                } footer: { Text(T("target.footer")) }
            }
            .navigationTitle(T("me.target"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        TargetRange.save(on ? TargetRange(systolicBelow: sys, diastolicBelow: dia) : nil)
                        dismiss()
                    }
                }
            }
        }
    }
}
