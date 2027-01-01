import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Einstellungen: oben das eigene Ziel als zwei Obergrenzen, darunter Zeilen mit Thema und Stand (gefüllter Strich = an,
/// leerer Umriss = aus), dahinter je eine kurze Seite. Eigene Ansicht statt `CoreSettingsView`,
/// weil dort von Fotos und KI die Rede ist; TensiNote überträgt nichts.
struct MeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes
    @Environment(UndoCenter.self) private var undo
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Reading.date) private var stored: [Reading]
    /// Nach dem Löschen (Person entfernen, alles löschen) zeichnet die Seite neu, bevor die Datenbank die Liste erneuert hat.
    private var readings: [Reading] { stored.alive }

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
    @State private var editsPeople = false
    @State private var medication: Medication?
    @AppStorage(HealthSync.readKey) private var healthRead = false
    @AppStorage(HealthSync.writeKey) private var healthWrite = false
    @State private var healthNote: String?
    /// Der erste Abgleich läuft: noch nicht „nichts gefunden“ sagen.
    @State private var healthBusy = false
    @State private var path: [Page] = []
    @State private var showsOffer = false
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    enum Page: String, Hashable { case reminders, people, medications, health, language, premium, privacy }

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
            home.navigationDestination(for: Page.self) { destination($0) }
        }
        .tint(Praxis.ink)
        .onAppear {
            // Nur für automatische Bildschirmfotos: gleich eine Unterseite zeigen.
            if let page = UserDefaults.standard.string(forKey: "shotPage").flatMap(Page.init(rawValue:)) { path = [page] }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .offerCover($showsOffer)
    }

    private var home: some View {
        VStack(spacing: 0) {
            SheetHead(title: T("settings.open")) { EmptyView() } trailing: {
                Button { dismiss() } label: { PillLabel(text: T("common.done")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settings.close")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    goal
                    SettingGroup {
                        link(.reminders, T("me.reminders")) { remindersValue }
                        SettingLine()
                        Button { showGuide = true } label: { SettingRow(title: T("guide.open")) { EmptyView() } }
                            .accessibilityIdentifier("settings.guide")
                    }
                    SettingGroup {
                        link(.people, T("people.title")) { state(people.hasSeveral ? "\(people.list.count)" : people.active.title) }
                        SettingLine()
                        link(.medications, T("meds.title")) { state(medications.isEmpty ? "" : "\(medications.count)") }
                        if HealthSync.isAvailable {
                            SettingLine()
                            link(.health, "Apple Health") { status(healthRead || healthWrite, on: T("me.on"), off: T("me.off")) }
                        }
                        SettingLine()
                        link(.language, T("me.language")) { state(LanguageChoice.ownName(LanguageChoice.effective)) }
                    }
                    SettingGroup {
                        link(.premium, T("premium.name")) {
                            status(core.purchases.hasAccess, on: T("me.premium.on"), off: T("me.premium.off"))
                        }
                        SettingLine()
                        link(.privacy, T("me.data")) { EmptyView() }
                    }
                    NotADoctorLine()
                    if LookVariant.isTestBuild { lookChoice }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookChoice: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("look.title")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .frame(minHeight: 44)
            .accessibilityIdentifier("settings.look")
        }
    }

    private func link<Value: View>(_ page: Page, _ title: String, @ViewBuilder value: () -> Value) -> some View {
        let shown = value()
        return Button { path.append(page) } label: { SettingRow(title: title) { shown } }
            .accessibilityIdentifier("settings.\(page.rawValue)")
    }

    private func state(_ text: String) -> some View { Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.mute) }

    /// Gefüllter Strich = an. „Aus“ hat kein Zeichen: Das blasse Zeichen heißt überall nur „hier kommt noch etwas“.
    private func status(_ isOn: Bool, on: String, off: String) -> some View {
        HStack(spacing: 8) {
            if isOn { StrokeGlyph(kind: .single, color: Praxis.data) }
            state(isOn ? on : off)
        }
    }

    /// Kleine Striche mit Uhrzeit, morgens dunkel, abends blaugrau, oder „aus“.
    @ViewBuilder
    private var remindersValue: some View {
        if plan.isOn {
            HStack(spacing: 14) {
                ForEach([Daypart.morning, .evening], id: \.self) { part in
                    if let time = plan.timeText(part) {
                        HStack(spacing: 7) {
                            StrokeGlyph(kind: .single, color: part.color)
                            state(time)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(part.title) \(time)")
                    }
                }
            }
        } else {
            status(false, on: "", off: T("me.off"))
        }
    }

    // MARK: Mein Ziel

    /// Kleine Zeilen unter dem Ziel: wessen es ist und wofür es gilt. Leer, wenn es nichts zu sagen gibt.
    static func goalNote(_ person: Person, hasSeveral: Bool) -> String {
        [hasSeveral ? T("me.target.person", person.title) : "", person.homeTarget != nil ? T("me.goal.note") : ""]
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    private var goal: some View {
        let target = people.active.target
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text(T("me.goal")).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 36)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Button { editTarget = true } label: { PillLabel(text: target == nil ? T("me.goal.add") : T("entry.change")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settings.goal")
            }
            if let target {
                GoalFigure(target: target)
            } else {
                HStack(spacing: 24) {
                    GhostBar(width: 22, height: 132)
                    Text(T("me.goal.none")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let target, target.isAboveHomeLimit { PracticeGoalNote(target: target) }
            let note = Self.goalNote(people.active, hasSeveral: people.hasSeveral)
            if !note.isEmpty {
                Text(note)
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Unterseiten

    @ViewBuilder
    private func destination(_ page: Page) -> some View {
        switch page {
        case .reminders: subpage(T("me.reminders")) { form { reminderSection } }
        case .people:
            subpage(T("people.title"), content: { peoplePage }, action: {
                if people.hasSeveral {
                    Button { editsPeople.toggle() } label: { PillLabel(text: editsPeople ? T("common.done") : T("people.edit")) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("people.edit")
                }
            })
        case .medications:
            subpage(T("meds.title")) {
                VStack(spacing: 0) {
                    form { medicationSection }
                    UndoBar()
                }
            }
        case .health: subpage("Apple Health") { form { healthSection } }
        case .language: subpage(T("me.language")) { form { languageSection } }
        case .premium: subpage(T("premium.name")) { form { premiumSection } }
        case .privacy: subpage(T("me.data")) { form { privacySection; dataSection } }
        }
    }

    private func subpage<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        subpage(title, content: content, action: { EmptyView() })
    }

    private func subpage<Content: View, Action: View>(_ title: String, @ViewBuilder content: () -> Content,
                                                      @ViewBuilder action: () -> Action) -> some View {
        let page = content()
        let extra = action()
        return VStack(spacing: 0) {
            SheetHead(title: title) {
                BackButton { if !path.isEmpty { path.removeLast() } }
                    .accessibilityIdentifier("settings.back")
            } trailing: { extra }
            page
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func form<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let sections = content()
        return Form { Group { sections }.listRowBackground(Praxis.card) }
            .font(Praxis.text(17))
            .scrollContentBackground(.hidden)
            .background(Praxis.paper)
    }

    private var languageSection: some View {
        Section {
            ForEach([""] + LanguageChoice.codes, id: \.self) { code in
                Button { language = code } label: {
                    HStack(spacing: 12) {
                        Text(code.isEmpty ? T("me.language.system") : LanguageChoice.ownName(code)).foregroundStyle(Praxis.ink)
                        Spacer(minLength: 0)
                        if code == language {
                            Image(systemName: "checkmark").font(Praxis.text(17, .semibold, max: 28)).foregroundStyle(Praxis.ink)
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(code == language ? .isSelected : [])
            }
        }
    }

    /// Alle Blätter und Rückfragen liegen außen, damit sie auch von den Unterseiten aus erscheinen.
    private var dialogs: some View {
        pages
            .sheet(isPresented: $editTarget) { TargetEditor(person: people.active) }
            .sheet(item: $medication) { entry in
                MedicationSheet(medication: entry, isNew: !medications.contains { $0.id == entry.id },
                                onSave: { people.save($0, for: people.activeID) },
                                onRemove: { removeMedication(entry.id) })
            }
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

    private var isRemoving: Binding<Bool> { Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }) }
    private var hasFailure: Binding<Bool> { Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }) }

    // MARK: Erinnerungen

    private var reminderSection: some View {
        Section {
            Toggle(T("me.morning"), isOn: $plan.morningOn).tint(Praxis.action)
            if plan.morningOn { timePicker(T("me.morning.time"), hour: $plan.morningHour, minute: $plan.morningMinute) }
            Toggle(T("me.evening"), isOn: $plan.eveningOn).tint(Praxis.action)
            if plan.eveningOn { timePicker(T("me.evening.time"), hour: $plan.eveningHour, minute: $plan.eveningMinute) }
            if remindersDenied, plan.isOn {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("me.reminders.denied"))
                    Button(T("me.reminders.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .font(Praxis.text(17, .semibold))
                    .frame(minHeight: 44)
                }
            }
        }
    }

    private func timePicker(_ title: String, hour: Binding<Int>, minute: Binding<Int>) -> some View {
        DatePicker(title, selection: Binding(
            get: { Calendar.current.date(bySettingHour: hour.wrappedValue, minute: minute.wrappedValue, second: 0, of: AppClock.now) ?? AppClock.now },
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

    /// Je Person ihre letzte Messung, alle Striche auf einer Skala.
    private var peoplePage: some View {
        let latest = Dictionary(grouping: readings, by: \.person).compactMapValues { all in
            all.max { first, second in first.date < second.date }?.value
        }
        let spans = people.list.compactMap { person in latest[person.id].map { $0.systolic - $0.diastolic } }
        let span = spans.max() ?? 48
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(people.list) { person in
                    PersonCard(person: person, last: latest[person.id], unit: PersonCard.height / CGFloat(max(span, 48)),
                               isShown: person.id == people.activeID,
                               onSelect: { people.select(person.id) },
                               onRemove: editsPeople && !person.isMain ? { removing = person } : nil)
                }
                addPerson
                Text(T("people.footer")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 10)
            .padding(.bottom, 32)
        }
        .onChange(of: people.hasSeveral) { _, several in if !several { editsPeople = false } }
    }

    private var addPerson: some View {
        Button {
            if core.purchases.hasAccess {
                newName = ""
                askName = true
            } else {
                showsOffer = true
            }
        } label: {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("people.add")).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 34)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 18) {
                    GhostBar(width: 16)
                    Text(T("people.add.text")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
                }
                if !core.purchases.hasAccess {
                    HStack(spacing: 12) {
                        Text(T("people.premium")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        Chevron()
                    }
                }
            }
            .padding(20)
            // Leerer Rahmen: noch leer.
            .overlay { RoundedRectangle(cornerRadius: Praxis.radius).inset(by: 1).stroke(Praxis.dusk, style: Praxis.ghost) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("people.add")
    }

    private func remove(_ person: Person) {
        do {
            try ReadingStore.remove(person, people: people, notes: notes, in: context)
            undo.clear()
        } catch {
            failure = T("me.delete.failed")
        }
    }

    // MARK: Medikamente

    private var medications: [Medication] { people.active.medications ?? [] }

    private func removeMedication(_ id: String) {
        let owner = people.activeID
        guard let place = medications.firstIndex(where: { $0.id == id }) else { return }
        let old = medications[place]
        let everyone = people
        everyone.removeMedication(id, for: owner)
        undo.propose(T("undo.meds", old.name)) { everyone.restore(old, at: place, for: owner) }
    }

    /// Liste der angezeigten Person. Nur Aufschreiben: keine Prüfung, keine Deutung, keine Empfehlung.
    private var medicationSection: some View {
        Section {
            ForEach(medications) { entry in
                Button { medication = entry } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.name).foregroundStyle(Praxis.ink)
                            let details = [entry.dose, entry.sinceDate.map { T("meds.since.date", $0.shown(date: .numeric, time: .omitted)) } ?? ""]
                                .filter { !$0.isEmpty }.joined(separator: " · ")
                            if !details.isEmpty { Text(details).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        Chevron()
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Button(T("meds.add")) { medication = Medication() }
                .foregroundStyle(Praxis.ink)
                .accessibilityIdentifier("meds.add")
        } header: {
            if people.hasSeveral { Text(T("people.shown", people.active.title)) }
        } footer: { Text(T("meds.footer")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
    }

    // MARK: Apple Health

    private var healthSection: some View {
        Section {
            Toggle(T("health.read"), isOn: Binding(get: { healthRead }, set: { on in
                healthRead = on
                healthNote = nil
                guard on else { return }
                healthBusy = true
                Task {
                    defer { healthBusy = false }
                    guard await HealthSync.askToRead() else {
                        healthRead = false
                        healthNote = T("health.failed")
                        return
                    }
                    // Beim Schließen der Apple-Abfrage beginnt die Startseite schon einen Abgleich, vielleicht noch ohne Erlaubnis.
                    // Deshalb darauf warten und selbst lesen.
                    let count = await HealthSync.importNew(into: context, waits: true)
                    guard healthRead else { return }
                    // Kam nichts Neues, sagt die Zeile darunter, was schon da ist oder wo der Zugriff steht.
                    healthNote = Self.importNote(count: count, problem: HealthSync.activity.problem)
                }
            }))
            .tint(Praxis.action)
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
            .tint(Praxis.action)
            if let healthNote { Text(healthNote).foregroundStyle(Praxis.mute) }
            if healthWrite, let missing = Self.writeNote(mayWrite: HealthSync.mayWrite, isRunning: HealthSync.outbox.isRunning,
                                                          pending: HealthSync.outbox.pending.count) {
                Text(missing).foregroundStyle(Praxis.ink)
                    .accessibilityIdentifier("health.pending")
            }
            if healthRead, healthBusy || HealthSync.activity.isReading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("health.reading")).foregroundStyle(Praxis.mute)
                }
                .accessibilityElement(children: .combine)
            } else if healthRead {
                if let summary = HealthImportSummary(readings) {
                    Text(summary.text()).foregroundStyle(Praxis.ink)
                        .accessibilityIdentifier("health.status")
                } else if healthNote == nil {
                    // Apple verrät nicht, ob der Zugriff erlaubt ist: Ist nichts angekommen, steht hier der Weg dorthin.
                    Text(T("health.nothing")).foregroundStyle(Praxis.mute)
                }
            }
        } footer: { Text(T("health.footer")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
    }

    /// Was die Übernahme gebracht hat oder woran sie scheiterte. `nil`: nichts Neues.
    static func importNote(count: Int, problem: HealthActivity.Problem?) -> String? {
        if count > 0 { return T("health.imported", TN("count.readings", count)) }
        switch problem {
        case .unread: return T("health.failed")
        case .unsaved: return T("entry.failed.message")
        case nil: return nil
        }
    }

    /// Warum eigene Einträge nicht in Apple Health ankommen. `nil`: Alles ist dort, oder es geht gerade hinaus.
    static func writeNote(mayWrite: Bool, isRunning: Bool, pending: Int) -> String? {
        if !mayWrite { return T("health.write.denied") }
        guard pending > 0, !isRunning else { return nil }
        return T("health.pending", TN("count.readings", pending))
    }

    // MARK: Daten

    @ViewBuilder
    private var dataSection: some View {
        Section {
            Button { export() } label: { Text(T("me.export")).foregroundStyle(readings.isEmpty ? Praxis.mute : Praxis.ink) }
                .disabled(readings.isEmpty)
        } footer: { Text(T("me.backup")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
        Section {
            Button(T("me.delete"), role: .destructive) { confirmDelete = true }
                .foregroundStyle(Praxis.delete)
                .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("me.delete"), role: .destructive) { deleteEverything() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: { Text(T("me.delete.detail")) }
        }
    }

    private func export() {
        let groups = ReadingStore.exportGroups(people.list, readings: readings)
        do {
            table = SharedFile(url: try ShareFiles.write(Data(TableRegion.adapted(Insights.csv(groups)).utf8), name: T("report.file.csv")))
        } catch {
            failure = T("report.failed")
        }
    }

    /// Alles, was TensiNote auf diesem iPhone gespeichert hat: Messungen, Personen, Ziele, Erinnerungen, Abzeichen, Schalter,
    /// Berichte, die gewählte Sprache und die Antworten vom Anfang. Danach beginnt die App wie neu.
    private func deleteEverything() {
        do {
            try ReadingStore.eraseEverything(people: people, badges: badges, notes: notes, in: context)
        } catch {
            failure = T("me.delete.failed")
            return
        }
        undo.clear()
        // Vor dem Schließen gemerkt: Danach gibt es diese Seite nicht mehr.
        let services = core
        ReminderScheduler.cancelAll()
        dismiss()
        // Erst das Blatt schließen, dann zurück zur Begrüßung.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            services.resetOnboarding()
            ReadingStore.eraseStart()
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
        } footer: { Text(T("paywall.free")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
    }

    private func restore() {
        isRestoring = true
        restoreNote = nil
        let purchases = core.purchases
        Task {
            switch await purchases.restorePurchases() {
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
        } footer: { Text(T("disclaimer.long")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
    }
}

/// Zeilen eines Themas, direkt auf der Seite zwischen feinen Linien.
private struct SettingGroup<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .overlay(alignment: .top) { SettingLine() }
            .overlay(alignment: .bottom) { SettingLine() }
    }
}

private struct SettingLine: View {
    var body: some View { Rectangle().fill(Praxis.line).frame(height: 1) }
}

/// Zeile: links das Thema, rechts der Stand in Grau. Passt beides nicht nebeneinander, steht der Stand darunter.
private struct SettingRow<Value: View>: View {
    let title: String
    @ViewBuilder var value: Value

    var body: some View {
        HStack(spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) { name; Spacer(minLength: 12); value }.lineLimit(1)
                VStack(alignment: .leading, spacing: 4) { name; value }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Chevron()
        }
        .padding(.vertical, 8)
        .frame(minHeight: 54)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(title).font(Praxis.text(17)).foregroundStyle(Praxis.ink).multilineTextAlignment(.leading)
    }
}

/// Das eigene Ziel als zwei Obergrenzen: in jedem Zielbereich seine Zahl.
private struct GoalFigure: View {
    let target: TargetRange
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 20) {
            GoalLimit(value: target.systolicBelow, size: 50, name: isLarge ? nil : T("value.top"))
            GoalLimit(value: target.diastolicBelow, size: 50, name: isLarge ? nil : T("value.bottom"))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(target.text)
    }
}

/// Eine Person mit ihrer letzten Messung. Gewählt ist, wessen Werte die App zeigt.
private struct PersonCard: View {
    static let height: CGFloat = 122
    let person: Person
    let last: ReadingValue?
    let unit: CGFloat
    let isShown: Bool
    let onSelect: () -> Void
    let onRemove: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onSelect) { card }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(isShown ? [.isButton, .isSelected] : .isButton)
            if let onRemove {
                Button(T("people.remove"), action: onRemove)
                    .font(Praxis.text(17, .semibold))
                    .foregroundStyle(Praxis.delete)
                    .buttonStyle(.plain)
                    .frame(minHeight: 44)
                    .accessibilityLabel("\(T("people.remove")), \(person.title)")
            }
        }
        .padding(20)
        .overlay {
            RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(isShown ? Praxis.ink : Praxis.line, lineWidth: isShown ? 2 : 1)
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 20) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) { name.lineLimit(1); Spacer(minLength: 0); shown.lineLimit(1) }
                VStack(alignment: .leading, spacing: 2) { name; shown }
            }
            if dynamicTypeSize.isAccessibilitySize {
                figure
                caption
            } else {
                HStack(alignment: .bottom, spacing: 12) {
                    figure
                    Spacer(minLength: 0)
                    caption.multilineTextAlignment(.leading)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var name: some View {
        Text(person.title).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 34)).foregroundStyle(Praxis.ink)
    }

    @ViewBuilder
    private var shown: some View {
        if isShown { Text(T("people.active")).font(Praxis.text(17, max: 28)).foregroundStyle(Praxis.mute) }
    }

    @ViewBuilder
    private var figure: some View {
        if let last {
            SpanNumbers(mean: Average(systolic: last.systolic, diastolic: last.diastolic), size: 60, height: Self.height, width: 16, gap: 18,
                        unit: unit, part: last.daypart, target: person.homeTarget)
        } else {
            GhostBar(width: 16, height: Self.height)
        }
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(last.map { TodayView.when($0.date, now: AppClock.now) } ?? T("today.empty.title"))
            if let target = person.target { Text(T("people.goal", "\(target.systolicBelow)/\(target.diastolicBelow)")) }
        }
        .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Medikament aufschreiben oder ändern: Name, Dosis und seit wann, alles freier Text des Nutzers.
struct MedicationSheet: View {
    let isNew: Bool
    let onSave: (Medication) -> Void
    let onRemove: () -> Void
    @Environment(\.dismiss) private var dismiss
    private let original: Medication
    @State private var entry: Medication
    @State private var hasSince: Bool
    @State private var since: Date

    init(medication: Medication, isNew: Bool, onSave: @escaping (Medication) -> Void, onRemove: @escaping () -> Void) {
        self.isNew = isNew
        self.onSave = onSave
        self.onRemove = onRemove
        original = medication
        _entry = State(initialValue: medication)
        _hasSince = State(initialValue: medication.sinceDate != nil)
        _since = State(initialValue: medication.sinceDate ?? AppClock.now)
    }

    private var hasChanges: Bool {
        if entry.name != original.name || entry.dose != original.dose { return true }
        return (hasSince ? Person.born(since) : nil) != original.since
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("meds.name"), text: $entry.name).accessibilityIdentifier("meds.name")
                    TextField(T("meds.dose"), text: $entry.dose).accessibilityIdentifier("meds.dose")
                    Toggle(T("meds.since"), isOn: $hasSince).tint(Praxis.action)
                    if hasSince {
                        DatePicker(T("meds.since"), selection: $since, in: ...AppClock.now, displayedComponents: .date)
                            .datePickerStyle(.wheel).labelsHidden()
                    }
                } footer: { Text(T("meds.footer")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
                if !isNew {
                    Section {
                        Button(T("people.remove"), role: .destructive) {
                            onRemove()
                            dismiss()
                        }
                        .foregroundStyle(Praxis.delete)
                    }
                }
            }
            .font(Praxis.text(17))
            .scrollContentBackground(.hidden)
            .background(Praxis.paper)
            // Eine Wischgeste nimmt nichts Eingetipptes mit; „Abbrechen“ und „Fertig“ stehen oben.
            .interactiveDismissDisabled(hasChanges)
            .navigationTitle(isNew ? T("meds.add") : T("meds.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        entry.since = hasSince ? Person.born(since) : nil
                        onSave(entry)
                        dismiss()
                    }
                    .disabled(entry.cleaned == nil)
                }
            }
        }
        .tint(Praxis.ink)
    }
}

/// Eigenes Ziel eintragen (vom Arzt genannt). Ab Werk leer; keine Vorgabe der App.
struct TargetEditor: View {
    let person: Person
    /// Eigener Umgang mit dem Ergebnis (Frage am Anfang); sonst wird das Ziel der Person gesetzt.
    var onDone: ((TargetRange) -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var on: Bool
    @State private var upper: Int
    @State private var lower: Int
    /// Nur für genau diese Zahlen: Wer sie ändert, bestätigt neu.
    @State private var isConfirmed: Bool

    init(person: Person, onDone: ((TargetRange) -> Void)? = nil) {
        self.person = person
        self.onDone = onDone
        _on = State(initialValue: person.target != nil || onDone != nil)
        let start = Self.start(person.target)
        _upper = State(initialValue: start.systolicBelow)
        _lower = State(initialValue: start.diastolicBelow)
        _isConfirmed = State(initialValue: person.target?.forHome == true && person.target?.numbers == start.numbers)
    }

    /// Eine Wischgeste nimmt ein geändertes Ziel nicht still mit.
    private var hasChanges: Bool {
        let start = Self.start(person.target)
        if upper != start.systolicBelow || lower != start.diastolicBelow { return true }
        if onDone == nil, on != (person.target != nil) { return true }
        return isConfirmed != (person.target?.forHome == true && person.target?.numbers == start.numbers)
    }

    static let uppers = 100...180
    /// Der untere Wert bleibt mindestens 10 unter dem oberen. Die Spanne ist nie leer, auch nicht bei einem ungewöhnlichen gespeicherten Ziel.
    static func lowers(_ upper: Int) -> ClosedRange<Int> { 60...Swift.max(60, Swift.min(110, upper - 10)) }

    /// Womit die Seite beginnt: das gespeicherte Ziel, in die einstellbaren Grenzen gerückt.
    static func start(_ target: TargetRange?) -> TargetRange {
        let upper = Swift.min(Swift.max(target?.systolicBelow ?? 130, uppers.lowerBound), uppers.upperBound)
        let range = lowers(upper)
        return TargetRange(systolicBelow: upper, diastolicBelow: Swift.min(Swift.max(target?.diastolicBelow ?? 80, range.lowerBound), range.upperBound))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if onDone == nil { Toggle(T("target.use"), isOn: $on).tint(Praxis.action) }
                    if on {
                        Stepper(value: $upper, in: Self.uppers, step: 5) { limit(upper, T("value.top"), spoken: T("target.sys", upper)) }
                        Stepper(value: $lower, in: Self.lowers(upper), step: 5) { limit(lower, T("value.bottom"), spoken: T("target.dia", lower)) }
                        let chosen = TargetRange(systolicBelow: upper, diastolicBelow: lower)
                        if chosen.isAboveHomeLimit { PracticeGoalConfirm(target: chosen, isConfirmed: $isConfirmed) }
                    }
                } header: {
                    Text(T("q.target.home")).font(Praxis.text(17)).foregroundStyle(Praxis.ink).textCase(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 8)
                } footer: { Text(T("target.footer")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
            }
            .font(Praxis.text(17))
            .scrollContentBackground(.hidden)
            .background(Praxis.paper)
            .tint(Praxis.ink)
            .onChange(of: upper) { _, value in
                lower = Swift.min(lower, Self.lowers(value).upperBound)
                isConfirmed = false
            }
            .onChange(of: lower) { _, _ in isConfirmed = false }
            .interactiveDismissDisabled(hasChanges)
            .navigationTitle(T("me.goal"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        let target = TargetRange(systolicBelow: upper, diastolicBelow: lower).confirmed(isConfirmed)
                        if let onDone { onDone(target) } else { people.setTarget(on ? target : nil, for: person.id) }
                        dismiss()
                    }
                }
            }
        }
    }

    /// Wie überall: ein Zielbereich, darin die Zahl, unter der eine Messung liegen soll. Größte Schrift: der Satz, er bricht sauber um.
    @ViewBuilder
    private func limit(_ value: Int, _ name: String, spoken: String) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            Text(spoken)
        } else {
            GoalLimit(value: value, size: 40, name: name)
                .padding(.vertical, 8)
                .padding(.trailing, 12)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
        }
    }
}
