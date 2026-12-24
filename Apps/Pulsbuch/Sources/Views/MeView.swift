import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Einstellungen: Erinnerungen, Ziel, Personen, Apple Health, Sprache, Daten, Premium, Datenschutz. Eigene Ansicht statt
/// `CoreSettingsView`, weil dort von Fotos und KI die Rede ist; TensiNote überträgt nichts.
struct MeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Reading.date) private var readings: [Reading]

    @State private var plan = ReminderPlan.load()
    @State private var remindersDenied = false
    @State private var editTarget = false
    @State private var showGuide = false
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?
    @State private var isRestoring = false
    @State private var table: SharedFile?
    @State private var failure: String?
    @State private var newName = ""
    @State private var askName = false
    @State private var removing: Person?
    @AppStorage(HealthSync.readKey) private var healthRead = false
    @AppStorage(HealthSync.writeKey) private var healthWrite = false
    @State private var healthNote: String?

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                Form {
                    measureSection
                    peopleSection
                    if HealthSync.isAvailable { healthSection }
                    Section { LanguagePicker() }
                    dataSection
                    premiumSection.id("premium")
                    privacySection
                }
                .scrollContentBackground(.hidden)
                .background(Praxis.paper)
                .task {
                    // Nur für automatische Bildschirmfotos: unteren Teil zeigen.
                    guard UserDefaults.standard.string(forKey: "shotScroll") == "bottom" else { return }
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    proxy.scrollTo("premium", anchor: .top)
                }
            }
            .tint(Praxis.accent)
            .navigationTitle(T("settings.open"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .manageSubscriptionsSheet(isPresented: $showManage)
            .onChange(of: plan) { _, newValue in
                newValue.save()
                ReminderScheduler.apply(ask: true)
                Task { await checkPermission(after: 1) }
            }
            .task { await checkPermission(after: 0) }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                // Zurück aus den iPhone-Einstellungen: Erlaubnis neu prüfen (`RootView` holt die Erinnerungen nach).
                Task { await checkPermission(after: 0) }
            }
            .sheet(isPresented: $editTarget) { TargetEditor(person: people.active) }
            .sheet(isPresented: $showGuide) { MeasuringGuideView() }
            .sheet(item: $table, onDismiss: ShareFiles.clear) { file in
                ShareSheet(url: file.url) { _ in table = nil }.presentationDetents([.medium, .large])
            }
            .confirmationDialog(T("people.remove.confirm", removing?.title ?? ""), isPresented: isRemoving, titleVisibility: .visible) {
                Button(T("people.remove"), role: .destructive) { if let removing { remove(removing) } }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .alert(T("people.add"), isPresented: $askName) {
                TextField(T("report.name"), text: $newName)
                Button(T("common.cancel"), role: .cancel) {}
                Button(T("people.add.confirm")) { people.add(name: newName) }
            }
            .alert(failure ?? "", isPresented: hasFailure) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
    }

    private var isRemoving: Binding<Bool> { Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }) }
    private var hasFailure: Binding<Bool> { Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }) }

    // MARK: Messen

    private var measureSection: some View {
        Section {
            Toggle(T("me.morning"), isOn: $plan.morningOn)
            if plan.morningOn { timePicker(T("me.morning.time"), hour: $plan.morningHour, minute: $plan.morningMinute) }
            Toggle(T("me.evening"), isOn: $plan.eveningOn)
            if plan.eveningOn { timePicker(T("me.evening.time"), hour: $plan.eveningHour, minute: $plan.eveningMinute) }
            if remindersDenied, plan.isOn {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("me.reminders.denied"))
                    Button(T("me.reminders.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .frame(minHeight: 44)
                }
            }
            Button { editTarget = true } label: {
                ViewThatFits(in: .horizontal) {
                    HStack { targetLabel; Spacer(minLength: 12); targetValue }
                    VStack(alignment: .leading, spacing: 4) { targetLabel; targetValue }
                }
            }
            Button(T("guide.open")) { showGuide = true }.foregroundStyle(Praxis.ink)
        } header: { Text(T("me.measure")) } footer: {
            if people.hasSeveral { Text(T("me.target.person", people.active.title)) }
        }
    }

    private var targetLabel: some View { Text(T("me.target")).foregroundStyle(Praxis.ink) }
    private var targetValue: some View {
        Text(people.active.target?.text ?? T("me.target.none")).foregroundStyle(Praxis.mute)
    }

    private func timePicker(_ title: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(bySettingHour: hour.wrappedValue, minute: minute.wrappedValue, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour.wrappedValue = parts.hour ?? 7
                minute.wrappedValue = parts.minute ?? 30
            }), displayedComponents: .hourAndMinute)
    }

    private func checkPermission(after seconds: UInt64) async {
        if seconds > 0 { try? await Task.sleep(nanoseconds: seconds * 1_000_000_000) }
        if case .none = await Reminders.promise() { remindersDenied = true } else { remindersDenied = false }
    }

    // MARK: Personen

    private var peopleSection: some View {
        Section {
            ForEach(people.list) { person in
                Button { people.select(person.id) } label: {
                    HStack {
                        Text(person.title).foregroundStyle(Praxis.ink)
                        Spacer()
                        if person.id == people.activeID, people.hasSeveral {
                            Image(systemName: "checkmark").foregroundStyle(Praxis.accent)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityAddTraits(person.id == people.activeID ? .isSelected : [])
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    if !person.isMain { Button(T("people.remove")) { removing = person }.tint(.red) }
                }
                .contextMenu {
                    if !person.isMain { Button(T("people.remove"), role: .destructive) { removing = person } }
                }
            }
            Button(T("people.add")) {
                if core.purchases.hasAccess {
                    newName = ""
                    askName = true
                } else {
                    openPaywall()
                }
            }
        } header: { Text(T("people.title")) } footer: { Text(T("people.footer")) }
    }

    private func remove(_ person: Person) {
        guard deleteReadings(readings.filter { $0.person == person.id }) else { return }
        people.remove(person.id)
    }

    // MARK: Apple Health

    private var healthSection: some View {
        Section {
            Toggle(T("health.read"), isOn: Binding(get: { healthRead }, set: { on in
                healthRead = on
                healthNote = nil
                guard on else { return }
                Task {
                    guard await HealthSync.askToRead() else {
                        healthRead = false
                        healthNote = T("health.failed")
                        return
                    }
                    let count = await HealthSync.importNew(into: context)
                    healthNote = count > 0 ? T("health.imported", TN("count.readings", count)) : T("health.nothing")
                }
            }))
            Toggle(T("health.write"), isOn: Binding(get: { healthWrite }, set: { on in
                healthWrite = on
                healthNote = nil
                guard on else { return }
                Task {
                    guard await HealthSync.askToWrite() else {
                        healthWrite = false
                        healthNote = T("health.write.denied")
                        return
                    }
                }
            }))
            if let healthNote { Text(healthNote).foregroundStyle(Praxis.mute) }
        } header: { Text(verbatim: "Apple Health") } footer: { Text(T("health.footer")) }
    }

    // MARK: Daten

    private var dataSection: some View {
        Section {
            Button(T("me.export"), action: export).disabled(readings.isEmpty)
            Button(T("me.delete"), role: .destructive) { confirmDelete = true }
                .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("me.delete"), role: .destructive) { deleteEverything() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: { Text(T("me.delete.detail")) }
        } header: { Text(T("me.data")) } footer: { Text(T("me.backup")) }
    }

    private func export() {
        let groups = people.list.map { person in
            Insights.ExportGroup(name: person.title, readings: readings.filter { $0.person == person.id }.map(\.value))
        }
        do {
            table = SharedFile(url: try ShareFiles.write(Data(Insights.csv(groups).utf8), name: T("report.file.csv")))
        } catch {
            failure = T("report.failed")
        }
    }

    /// Löscht einzeln statt im Ganzen, damit offene Listen sofort stimmen. `false`, wenn es nicht geklappt hat.
    private func deleteReadings(_ items: [Reading]) -> Bool {
        for item in items { context.delete(item) }
        do {
            try context.save()
            return true
        } catch {
            context.rollback()
            failure = T("me.delete.failed")
            return false
        }
    }

    /// Alles, was TensiNote auf diesem iPhone gespeichert hat: Messungen, Personen, Ziele, Erinnerungen, Abzeichen, Schalter,
    /// Berichte und die Antworten vom Anfang. Danach beginnt die App wie neu.
    private func deleteEverything() {
        guard deleteReadings(readings) else { return }
        ReminderScheduler.cancelAll()
        UserDefaults.standard.removeObject(forKey: ReminderPlan.key)
        HealthSync.reset()
        ShareFiles.clear()
        people.reset()
        badges.reset()
        dismiss()
        // Erst das Blatt schließen, dann zurück zur Begrüßung.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            core.resetOnboarding()
        }
    }

    // MARK: Premium

    private var premiumSection: some View {
        Section {
            if core.purchases.hasAccess {
                Label(T("me.premium.active"), systemImage: "checkmark").foregroundStyle(Praxis.ink)
            } else {
                Button(T("me.premium.get")) { openPaywall() }
            }
            Button(T("me.manage")) { showManage = true }
            Button(T("me.restore"), action: restore).disabled(isRestoring)
            if let restoreNote { Text(restoreNote).foregroundStyle(Praxis.mute) }
        } header: { Text(verbatim: "Premium") } footer: { Text(T("paywall.free")) }
    }

    /// Die Bezahlseite gehört dem Kern und liegt hinter diesem Blatt: erst schließen, dann öffnen.
    private func openPaywall() {
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            core.isPaywallPresented = true
        }
    }

    private func restore() {
        isRestoring = true
        restoreNote = nil
        Task {
            switch await core.purchases.restorePurchases() {
            case .restored: restoreNote = T("me.restore.ok")
            case .notFound: restoreNote = T("me.restore.none")
            case .unreachable: restoreNote = T("me.restore.unreachable")
            case .cancelled: restoreNote = nil
            }
            isRestoring = false
        }
    }

    // MARK: Datenschutz

    private var privacySection: some View {
        Section {
            Text(T("me.privacy.body")).foregroundStyle(Praxis.ink)
            Button(T("me.privacy.link")) { openURL(core.config.legal.privacy) }
            Button(T("me.terms")) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support { Button(T("me.support")) { openURL(support) } }
        } header: { Text(T("me.privacy")) } footer: { Text(T("disclaimer.long")) }
    }
}

/// Eigenen Zielbereich eintragen (vom Arzt genannt). Ab Werk leer; keine Vorgabe der App.
struct TargetEditor: View {
    let person: Person
    @Environment(\.dismiss) private var dismiss
    @Environment(People.self) private var people
    @State private var on: Bool
    @State private var upper: Int
    @State private var lower: Int

    init(person: Person) {
        self.person = person
        _on = State(initialValue: person.target != nil)
        _upper = State(initialValue: person.target?.systolicBelow ?? 130)
        _lower = State(initialValue: person.target?.diastolicBelow ?? 80)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("target.use"), isOn: $on)
                    if on {
                        Stepper(value: $upper, in: 100...180, step: 5) { Text(T("target.sys", upper)) }
                        Stepper(value: $lower, in: 60...min(110, upper - 10), step: 5) { Text(T("target.dia", lower)) }
                    }
                } footer: { Text(T("target.footer")) }
            }
            .scrollContentBackground(.hidden)
            .background(Praxis.paper)
            .tint(Praxis.accent)
            .onChange(of: upper) { _, value in lower = min(lower, value - 10) }
            .navigationTitle(T("me.target"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        people.setTarget(on ? TargetRange(systolicBelow: upper, diastolicBelow: lower) : nil, for: person.id)
                        dismiss()
                    }
                }
            }
        }
    }
}
