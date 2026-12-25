import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Einstellungen auf einer Seite: links das Thema, rechts der Stand, dahinter je eine kurze Seite. Eigene Ansicht statt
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
    @State private var path: [Page] = []
    @State private var showsOffer = false

    enum Page: String, Hashable { case reminders, people, health, premium, privacy }

    var body: some View {
        dialogs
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
    }

    private var pages: some View {
        NavigationStack(path: $path) {
            Form {
                measureLinks
                Section {
                    link(.people, T("people.title"), people.hasSeveral ? "\(people.list.count)" : people.active.title)
                    if HealthSync.isAvailable { link(.health, "Apple Health", healthRead || healthWrite ? T("me.on") : T("me.off")) }
                    LanguagePicker()
                }
                Section {
                    link(.premium, "Premium", core.purchases.hasAccess ? T("me.on") : "")
                    link(.privacy, T("me.privacy"), "")
                }
                dataSection
            }
            .page(T("settings.open"))
            .navigationDestination(for: Page.self) { destination($0) }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
        .tint(Praxis.accent)
        .onAppear {
            // Nur für automatische Bildschirmfotos: gleich eine Unterseite zeigen.
            if let page = UserDefaults.standard.string(forKey: "shotPage").flatMap(Page.init(rawValue:)) { path = [page] }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .offerCover($showsOffer)
    }

    private var measureLinks: some View {
        Section {
            link(.reminders, T("me.reminders"), remindersValue)
            Button { editTarget = true } label: {
                SettingRow(title: T("me.target"), value: people.active.target?.text ?? T("me.target.none"), opens: true)
            }
            Button { showGuide = true } label: { SettingRow(title: T("guide.open"), value: "", opens: true) }
        } footer: {
            if people.hasSeveral { Text(T("me.target.person", people.active.title)) }
        }
    }

    @ViewBuilder
    private func destination(_ page: Page) -> some View {
        switch page {
        case .reminders: Form { reminderSection }.page(T("me.reminders"))
        case .people: Form { peopleSection }.page(T("people.title"))
        case .health: Form { healthSection }.page("Apple Health")
        case .premium: Form { premiumSection }.page("Premium")
        case .privacy: Form { privacySection }.page(T("me.privacy"))
        }
    }

    /// Alle Blätter und Rückfragen liegen außen, damit sie auch von den Unterseiten aus erscheinen.
    private var dialogs: some View {
        pages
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

    private func link(_ page: Page, _ title: String, _ value: String) -> some View {
        NavigationLink(value: page) { SettingRow(title: title, value: value) }
            .accessibilityIdentifier("settings.\(page.rawValue)")
    }

    /// „7:30 · 19:30“ oder „aus“.
    private var remindersValue: String {
        let times = [plan.timeText(.morning), plan.timeText(.evening)].compactMap { $0 }
        return times.isEmpty ? T("me.off") : times.joined(separator: " · ")
    }

    private var isRemoving: Binding<Bool> { Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }) }
    private var hasFailure: Binding<Bool> { Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }) }

    // MARK: Erinnerungen

    private var reminderSection: some View {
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
        }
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
                HStack(spacing: 12) {
                    Button { people.select(person.id) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark").font(Praxis.text(17, .semibold, max: 28)).foregroundStyle(Praxis.accent)
                                .opacity(person.id == people.activeID ? 1 : 0)
                            Text(person.title).foregroundStyle(Praxis.ink)
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(person.id == people.activeID ? .isSelected : [])
                    if !person.isMain {
                        Button(T("people.remove")) { removing = person }
                            .buttonStyle(.plain)
                            .foregroundStyle(.red)
                            .frame(minHeight: 44)
                    }
                }
            }
            Button(T("people.add")) {
                if core.purchases.hasAccess {
                    newName = ""
                    askName = true
                } else {
                    showsOffer = true
                }
            }
        } footer: { Text(T("people.footer")) }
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
        } footer: { Text(T("health.footer")) }
    }

    // MARK: Daten

    @ViewBuilder
    private var dataSection: some View {
        Section {
            Button { export() } label: { Text(T("me.export")).foregroundStyle(readings.isEmpty ? Praxis.mute : Praxis.ink) }
                .disabled(readings.isEmpty)
        } footer: { Text(T("me.backup")) }
        Section {
            Button(T("me.delete"), role: .destructive) { confirmDelete = true }
                .foregroundStyle(.red)
                .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("me.delete"), role: .destructive) { deleteEverything() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: { Text(T("me.delete.detail")) }
        }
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
                Button(T("me.premium.get")) { showsOffer = true }
            }
            Button(T("me.manage")) { showManage = true }
            Button(T("me.restore"), action: restore).disabled(isRestoring)
            if let restoreNote { Text(restoreNote).foregroundStyle(Praxis.mute) }
        } footer: { Text(T("paywall.free")) }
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
        } footer: { Text(T("disclaimer.long")) }
    }
}

private extension View {
    /// Gemeinsamer Rahmen der Einstellungsseiten.
    func page(_ title: String) -> some View {
        scrollContentBackground(.hidden)
            .background(Praxis.paper)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

/// Zeile: links das Thema, rechts der Stand in Grau. Passt beides nicht nebeneinander, steht der Stand darunter.
private struct SettingRow: View {
    let title: String
    let value: String
    /// Öffnet ein Blatt statt einer Unterseite: Pfeil selbst zeichnen, damit alle Zeilen gleich aussehen.
    var opens = false

    var body: some View {
        HStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack { name; Spacer(minLength: 12); state }
                VStack(alignment: .leading, spacing: 4) { name; state }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if opens {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color(uiColor: .tertiaryLabel))
                    .accessibilityHidden(true)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(title).foregroundStyle(Praxis.ink) }

    @ViewBuilder
    private var state: some View {
        if !value.isEmpty { Text(value).foregroundStyle(Praxis.mute) }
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
