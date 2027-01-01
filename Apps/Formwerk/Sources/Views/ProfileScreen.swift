import SwiftUI
import SwiftData
import PhotoCore

/// Ich: eine einheitliche Liste ohne Figur und Zeitleiste. Schutz der Fotos, Rhythmus, Erinnerung, Hilfe und Premium.
/// Ziel und Fragebogen sowie Sprache, Export, Datenschutz und Löschen liegen je eine Seite tiefer.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(AppLock.self) private var lock
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @AppStorage(CheckInReminder.storageKey) private var checkInReminder = false
    @AppStorage(TrainingReminder.storageKey) private var trainingReminder = false
    @AppStorage(PhotoVault.backupKey) private var inBackup = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Was iOS wirklich geplant hat; `nil` = nichts.
    @State private var plannedDate: Date?
    @State private var notAllowed = false
    @State private var lockFailed = false
    @State private var backupFailed = false

    var body: some View {
        NavigationStack {
            FormPage(title: nil) {
                header
                rows
                notes
                if LookVariant.isTestBuild { lookMenu }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .alert(T("lock.failed"), isPresented: $lockFailed) { Button(T("common.ok")) {} }
        .alert(T("profile.backup.failed"), isPresented: $backupFailed) { Button(T("common.ok")) {} }
        .task { await refresh() }
        .task { await core.purchases.loadProducts() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await refresh() } }
        }
        .onChange(of: checkInReminder) { _, on in
            Task { await updateCheckInReminder(on) }
        }
        .onChange(of: trainingReminder) { _, on in
            Task { await updateTrainingReminder(on) }
        }
        .onChange(of: inBackup) { _, _ in PhotoVault.applyBackupChoice() }
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(T("me.title"))
            Text(T("me.sub")).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(spacing: 0) {
            if let plan = planStore.plan {
                row {
                    Toggle(T("profile.hide"), isOn: Binding(
                        get: { plan.hidesNumbers },
                        set: { planStore.plan?.hideBodyFat = $0 }
                    ))
                    // Bei Schwangerschaft und niedrigem Gewicht bleiben Zahlen immer aus.
                    .disabled(plan.pausesAssessment)
                }
            }
            row { Toggle(T("profile.lock"), isOn: Binding(get: { lock.isOn }, set: { on in
                Task { if !(await lock.set(on)) { lockFailed = true } }
            })) }
            // Erst umstellen, dann anzeigen: Sonst verließe man sich auf eine Sicherung, in der die Fotos fehlen.
            row { Toggle(T("profile.backup"), isOn: Binding(get: { inBackup }, set: { on in
                if PhotoVault.applyBackupChoice(on) { inBackup = on } else { backupFailed = true }
            })) }
            if let plan = planStore.plan {
                row { rhythmMenu(plan) }
            }
            row { Toggle(T("profile.rem.checkin"), isOn: $checkInReminder) }
            if notAllowed { denied }
            if let plan = planStore.plan {
                row { trainingMenu(plan) }
            }
            row { NavigationLink { HelpResourcesView().toolbar(.visible, for: .navigationBar) } label: { line(T("me.help"), "") }.buttonStyle(.plain) }
            // Wer zurzeit keine Auswertung bekommt, sieht hier kein Angebot. Ein laufendes Abo bleibt sichtbar, samt Kündigung.
            if core.purchases.hasAccess || Care.allowsAssessment(plan: planStore.plan) { row { premium } }
            row { NavigationLink { goals } label: { line(T("me.goal"), "") }.buttonStyle(.plain) }
            NavigationLink { settings } label: { line(T("me.more"), "") }.buttonStyle(.plain)
        }
        .toggleStyle(.form)
        .font(.body)
        .foregroundStyle(Ink.text)
    }

    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content().padding(.vertical, 6).frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            Hairline()
        }
    }

    /// Name links, Wert und Pfeil rechts.
    private func line(_ title: String, _ value: String) -> some View {
        HStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(title).lineLimit(1)
                    Spacer(minLength: 0)
                    Text(value).font(.subheadline).foregroundStyle(Ink.sub).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    if !value.isEmpty { Text(value).font(.subheadline).foregroundStyle(Ink.sub) }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.sub).accessibilityHidden(true)
        }
        .font(.body)
        .foregroundStyle(Ink.text)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var denied: some View {
        Text(T("profile.rem.denied")).font(.footnote).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 10)
    }

    private func rhythmMenu(_ plan: BodyPlan) -> some View {
        Menu {
            Picker(T("profile.rhythm"), selection: Binding(
                get: { plan.rhythmWeeks },
                set: { weeks in
                    planStore.plan?.rhythmWeeks = weeks
                    Task { await refresh() }
                }
            )) {
                ForEach(plan.rhythmChoices, id: \.self) { Text(T("q.rhythm.\($0)")).tag($0) }
            }
        } label: {
            line(T("profile.rhythm"), T("q.rhythm.\(plan.rhythmWeeks)"))
        }
    }

    private func trainingMenu(_ plan: BodyPlan) -> some View {
        Menu {
            Picker(T("profile.training"), selection: Binding(
                get: { plan.trainingDays },
                set: { days in
                    planStore.plan?.trainingDays = days
                    Task { await TrainingReminder.reschedule(plan: planStore.plan, asks: false) }
                }
            )) {
                ForEach(plan.trainingChoices, id: \.self) { Text(T("me.times", $0)).tag($0) }
            }
        } label: {
            line(T("profile.training"), T("me.times", plan.trainingDays))
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            line(T("look.title"), (LookVariant(rawValue: lookRaw) ?? .classic).title)
        }
    }

    /// Mit Abo führt die Zeile zur Verwaltung, sonst zur Bezahlseite. Der Preis kommt von Apple oder fehlt.
    @ViewBuilder
    private var premium: some View {
        if core.purchases.hasAccess {
            NavigationLink { settings } label: { line(T("me.premium"), T("me.premium.on")) }.buttonStyle(.plain)
        } else {
            Button { core.isPaywallPresented = true } label: {
                line(T("me.premium"), ScreenshotSupport.yearlyPrice(core.purchases).map { T("pay.perYear", $0) } ?? "")
            }
            .buttonStyle(.plain)
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(inBackup ? T("profile.backup.on") : T("profile.backup.off"))
            Text(T("profile.hide.footer"))
            if !notAllowed { Text(reminderText) }
        }
        .font(.footnote)
        .foregroundStyle(Ink.sub)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Unterseiten

    private var goals: some View {
        FormPage(title: nil) {
            VStack(spacing: 0) {
                if let plan = planStore.plan {
                    row {
                        LabeledContent(T("profile.goal")) { Text(plan.effectiveGoal.title).foregroundStyle(Ink.sub) }
                    }
                }
                if let plan = planStore.plan, plan.sex != .male {
                    row {
                        Toggle(T("profile.expecting"), isOn: Binding(
                            get: { plan.isExpecting == true },
                            set: { on in
                                planStore.plan?.isExpecting = on
                                Task { await refresh() }
                            }
                        ))
                    }
                }
                row { Toggle(T("profile.rem.training"), isOn: $trainingReminder) }
                if notAllowed { denied }
            }
            .toggleStyle(.form)
            .font(.body)
            .foregroundStyle(Ink.text)
            if !notAllowed { Text(reminderText).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true) }
            if let care = Care.needed(plan: planStore.plan, checkIns: checkIns) { CareNote(text: care.text) }
            if let plan = planStore.plan, asksFocusWish(plan) { focusWish(plan) }
            Button(T("profile.redo")) { planStore.askAgain() }.buttonStyle(.formText)
        }
        .navigationTitle(T("me.goal"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    /// Der Wunsch steht auf der Startseite nur, bis eine Auswertung Schwerpunkte vorschlägt: Danach änderte er nichts mehr.
    private func asksFocusWish(_ plan: BodyPlan) -> Bool {
        let suggested = checkIns.first { $0.analysisData != nil }?.analysis?.focus ?? []
        return !plan.pausesAssessment && suggested.isEmpty
    }

    private func focusWish(_ plan: BodyPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("q.focus.title")).font(.headline).foregroundStyle(Ink.text)
            Text(T("q.focus.sub")).font(.subheadline).foregroundStyle(Ink.sub)
            ForEach(BodyRegion.selectable, id: \.self) { region in
                ChoiceRow(title: region.title, isOn: plan.focusWish.contains(region.rawValue)) {
                    planStore.plan?.focusWish = plan.focusWish.contains(region.rawValue)
                        ? plan.focusWish.filter { $0 != region.rawValue } : plan.focusWish + [region.rawValue]
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var settings: some View {
        CoreSettingsView(
            layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .health, .help, .legal]),
            onDeleteAllData: deleteAll
        ) {
            Section {
                LanguagePicker()
                ShareLink(item: CheckInExport.make(checkIns: checkIns, measures: measures, hidesBodyFat: planStore.plan?.hidesNumbers ?? true),
                          preview: SharePreview("Formwerk.csv")) {
                    Text(T("export.button"))
                }
                .disabled(checkIns.isEmpty && measures.isEmpty)
            } footer: {
                Text(T("export.footer"))
            }
            BackupSection(isEmpty: checkIns.isEmpty && measures.isEmpty)
        }
        .scrollContentBackground(.hidden)
        .background(Ink.ground.ignoresSafeArea())
        .navigationTitle(T("me.more"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    /// Nur versprechen, was iOS wirklich geplant hat.
    private var reminderText: String {
        var lines: [String] = []
        if checkInReminder, let plannedDate { lines.append(T("profile.rem.planned", plannedDate.weekdayDay)) }
        if trainingReminder, let plan = planStore.plan {
            lines.append(T("profile.rem.training.days", TrainingReminder.dayNames(for: plan.trainingDays)))
        }
        return lines.isEmpty ? T("profile.rem.footer") : lines.joined(separator: "\n")
    }

    /// Erinnerungen nach dem heutigen Stand neu setzen und ablesen, was geplant ist.
    private func refresh() async {
        let allowed = await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date, asks: false)
        let trainingAllowed = await TrainingReminder.reschedule(plan: planStore.plan, asks: false)
        // Mitteilungen in iOS abgeschaltet: Der Schalter zeigt dann nicht weiter „an“.
        if !allowed { checkInReminder = false }
        if !trainingAllowed { trainingReminder = false }
        if !allowed || !trainingAllowed { notAllowed = true }
        plannedDate = await CheckInReminder.scheduledDate()
    }

    private func updateCheckInReminder(_ on: Bool) async {
        if await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date) {
            if on { notAllowed = false }
        } else {
            checkInReminder = false
            notAllowed = true
        }
        plannedDate = await CheckInReminder.scheduledDate()
    }

    private func updateTrainingReminder(_ on: Bool) async {
        if await TrainingReminder.reschedule(plan: planStore.plan) {
            if on { notAllowed = false }
        } else {
            trainingReminder = false
            notAllowed = true
        }
    }

    private func deleteAll() {
        guard CheckInStore.deleteEverything(in: context) else { return }
        badges.reset()
        checkInReminder = false
        trainingReminder = false
        inBackup = false
        lock.reset()
        Reminders.cancel([CheckInReminder.id] + TrainingReminder.allIDs)
        CheckInReminder.clearDelivered()
        // Auch die Merker der Bewegungen und der ersten Seite: Danach beginnt alles wie beim ersten Start.
        for key in [SelfTimer.key, WelcomeView.key, "formwerk.ghost", "formwerk.shown.home", "formwerk.shown.result", CheckInReminder.plannedKey, LookVariant.storageKey] { UserDefaults.standard.removeObject(forKey: key) }
        planStore.reset()
    }
}
