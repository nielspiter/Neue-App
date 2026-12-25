import SwiftUI
import SwiftData
import PhotoCore

/// Ich: die eigene Linie mit dem Wert, den „Zahlen ausblenden“ wegnimmt, darunter Schutz der Fotos,
/// die 12 Wochen mit den Foto-Terminen, Erinnerung, Rhythmus, Hilfe und Premium.
/// Ziel und Fragebogen sowie Sprache, Export, Datenschutz und Löschen liegen je eine Seite tiefer.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(AppLock.self) private var lock
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @AppStorage(CheckInReminder.storageKey) private var checkInReminder = false
    @AppStorage(TrainingReminder.storageKey) private var trainingReminder = false
    @AppStorage(PhotoVault.backupKey) private var inBackup = false

    /// Was iOS wirklich geplant hat; `nil` = nichts.
    @State private var plannedDate: Date?
    @State private var notAllowed = false
    @State private var lockFailed = false

    var body: some View {
        NavigationStack {
            FormPage(title: nil) {
                header
                rows
                notes
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .alert(T("lock.failed"), isPresented: $lockFailed) { Button(T("common.ok")) {} }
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

    @ViewBuilder
    private var header: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                PageTitle(T("me.title"))
                Text(T("me.sub")).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            }
        } else {
            let story = LineStory(checkIns.reversed())
            ZStack(alignment: .topLeading) {
                GeometryReader { geo in
                    let place = FigurePlace(height: 640, axisX: geo.size.width - 94, crownY: 6)
                    if let story {
                        GapFigure(first: story.first, newest: story.newest, sides: story.sides, place: place, lineWidth: 2.8)
                    } else {
                        TemplateFigure(place: place)
                    }
                }
                .frame(height: 221)
                .fadesOut(bottom: 70)
                .overlay(alignment: .topTrailing) {
                    // Mitte der Figur liegt 94 Punkte vom Rand.
                    if let story { shoulderValue(story).frame(width: 100).padding(.trailing, 44).padding(.top, 120) }
                }
                VStack(alignment: .leading, spacing: 8) {
                    PageTitle(T("me.title")).frame(maxWidth: 200, alignment: .leading)
                    Text(T("me.sub")).font(.subheadline).foregroundStyle(Ink.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 140, alignment: .leading)
                }
                .padding(.top, 6)
            }
            // Lange Sprachen und große Schrift dürfen den Kopf höher machen.
            .frame(minHeight: 221, alignment: .top)
        }
    }

    /// So wirkt „Zahlen ausblenden“: Der Schalter darunter nimmt diesen Wert weg, die Linie bleibt.
    @ViewBuilder
    private func shoulderValue(_ story: LineStory) -> some View {
        if planStore.plan?.hideBodyFat != true, let change = story.comparison?.shoulders, !change.isSame {
            VStack(spacing: 0) {
                Text(change.text).font(.title2.weight(.semibold)).monospacedDigit().foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
                Text(change.word(.shoulders)).font(.footnote).foregroundStyle(Ink.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([T("measure.shoulders"), change.text, change.word(.shoulders)].joined(separator: " "))
        }
    }

    /// Die 12 Wochen mit den Foto-Terminen: Ein anderer Abstand setzt die langen Marken um.
    @ViewBuilder
    private func tape(_ plan: BodyPlan) -> some View {
        if !plan.isOver() {
            WeekTape(plan: plan, done: plan.doneDates(checkIns: checkIns.map(\.date)), now: .now, showsDates: true)
                .padding(.top, 24)
                .padding(.bottom, 8)
        }
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(spacing: 0) {
            if let plan = planStore.plan {
                row {
                    Toggle(T("profile.hide"), isOn: Binding(
                        get: { plan.hideBodyFat },
                        set: { planStore.plan?.hideBodyFat = $0 }
                    ))
                }
            }
            row { Toggle(T("profile.lock"), isOn: Binding(get: { lock.isOn }, set: { on in
                Task { if !(await lock.set(on)) { lockFailed = true } }
            })) }
            row { Toggle(T("profile.backup"), isOn: $inBackup) }
            if let plan = planStore.plan {
                tape(plan)
                row { rhythmMenu(plan) }
            }
            row { Toggle(T("profile.rem.checkin"), isOn: $checkInReminder) }
            if notAllowed { denied }
            if let plan = planStore.plan {
                row { trainingMenu(plan) }
            }
            row { NavigationLink { HelpResourcesView().toolbar(.visible, for: .navigationBar) } label: { line(T("me.help"), "") }.buttonStyle(.plain) }
            row { premium }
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
                Text(T("q.rhythm.1")).tag(1)
                Text(T("q.rhythm.2")).tag(2)
                Text(T("q.rhythm.4")).tag(4)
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
                ForEach(1...7, id: \.self) { Text(T("me.times", $0)).tag($0) }
            }
        } label: {
            line(T("profile.training"), T("me.times", plan.trainingDays))
        }
    }

    /// Mit Abo führt die Zeile zur Verwaltung, sonst zur Bezahlseite. Der Preis kommt von Apple oder fehlt.
    @ViewBuilder
    private var premium: some View {
        if core.purchases.hasAccess {
            NavigationLink { settings } label: { line(T("me.premium"), T("me.premium.on")) }.buttonStyle(.plain)
        } else {
            Button { core.isPaywallPresented = true } label: {
                line(T("me.premium"), core.purchases.yearly.map { T("pay.perYear", $0.displayPrice) } ?? "")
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
                row { Toggle(T("profile.rem.training"), isOn: $trainingReminder) }
                if notAllowed { denied }
            }
            .toggleStyle(.form)
            .font(.body)
            .foregroundStyle(Ink.text)
            if !notAllowed { Text(reminderText).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true) }
            Button(T("profile.redo")) { OnboardingStore.reset() }.buttonStyle(.formText)
        }
        .navigationTitle(T("me.goal"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private var settings: some View {
        CoreSettingsView(
            layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .health, .help, .legal]),
            onDeleteAllData: deleteAll
        ) {
            Section {
                LanguagePicker()
                ShareLink(item: CheckInExport.make(checkIns: checkIns, measures: measures, hidesBodyFat: planStore.plan?.hideBodyFat ?? false),
                          preview: SharePreview("Formwerk.csv")) {
                    Text(T("export.button"))
                }
                .disabled(checkIns.isEmpty && measures.isEmpty)
            } footer: {
                Text(T("export.footer"))
            }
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
        CheckInStore.deleteEverything(in: context)
        badges.reset()
        checkInReminder = false
        trainingReminder = false
        inBackup = false
        lock.reset()
        Reminders.cancel([CheckInReminder.id] + TrainingReminder.allIDs)
        // Auch die Merker der Bewegungen und der ersten Seite: Danach beginnt alles wie beim ersten Start.
        for key in [SelfTimer.key, WelcomeView.key, "formwerk.ghost", "formwerk.shown.home", "formwerk.shown.result"] { UserDefaults.standard.removeObject(forKey: key) }
        planStore.reset()
    }
}
