import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Ich: das eigene Halbjahr als Streifen, darunter schlichte Zeilen. Pflege und Datenschutz haben eigene Seiten.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query private var logs: [CareLog]
    @AppStorage(CheckReminder.enabledKey) private var checkReminder = true
    @AppStorage(CareReminder.enabledKey) private var careReminder = false
    @AppStorage(AppLang.key) private var language = ""
    @State private var notificationsBlocked = false
    @State private var deleteFailed = false
    @State private var path: [Page] = []

    let now: Date

    private enum Page: Hashable { case care, data }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let plan = planStore.plan { head(plan) }
                    rows
                        .padding(.horizontal, Ink.margin)
                        .padding(.top, 8)
                }
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .inkPage()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .care: CarePage()
                case .data: settings
                }
            }
        }
        .tint(Ink.text)
        .task(id: scenePhase) { notificationsBlocked = await Reminders.promise() == .none }
        .onAppear {
            switch ScreenshotSupport.profilePage {
            case "care": path = [.care]
            case "data": path = [.data]
            default: break
            }
        }
        .alert(T("profile.deleteFailed"), isPresented: $deleteFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    // MARK: Halbes Jahr

    private func head(_ plan: HairPlan) -> some View {
        let half = HalfYear(plan: plan, checks: checks, now: now)
        let zone = half.zone(preferring: .crown)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("profile.title")).headline()
                Text(T("profile.sub", half.done, half.dates.count, plan.currentEnd(now: now).dayMonth))
                    .font(.body).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Ink.margin)
            StripBand(images: half.images(zone), zone: zone, height: 120).padding(.top, 14)
        }
    }

    // MARK: Zeilen

    @ViewBuilder private var rows: some View {
        VStack(spacing: 0) {
            if let plan = planStore.plan {
                Menu {
                    Picker(T("profile.rhythm"), selection: Binding(
                        get: { plan.rhythmWeeks },
                        set: { planStore.plan?.rhythmWeeks = $0 }
                    )) {
                        ForEach([4, 6, 8], id: \.self) { Text(T("profile.rhythm.weeks", $0)).tag($0) }
                    }
                } label: {
                    LinkRow(title: T("profile.rhythm"), value: T("profile.rhythm.weeks", plan.rhythmWeeks), symbol: "chevron.up.chevron.down", line: false)
                }
                .accessibilityIdentifier("profile.rhythm")
                NavigationLink(value: Page.care) {
                    LinkRow(title: T("profile.care"), value: T("profile.care.steps", plan.routine.count))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.care")
            }
            reminders
            ReportRow(value: "PDF")
            Button {
                // Mit Abo führt die Zeile zum Verwalten und Kündigen, sonst zur Bezahlseite.
                if core.purchases.hasAccess { path = [.data] } else { core.isPaywallPresented = true }
            } label: {
                LinkRow(title: T("profile.plan"), value: planValue)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("profile.plan")
            Menu {
                Picker(T("profile.language"), selection: Binding(get: { language }, set: { AppLang.choose($0) })) {
                    Text(T("profile.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                LinkRow(title: T("profile.language"),
                        value: AppLang.codes.contains(language) ? AppLang.nativeName(language) : T("profile.language.system"),
                        symbol: "chevron.up.chevron.down")
            }
            .accessibilityIdentifier("profile.language")
            Button { OnboardingStore.reset() } label: { LinkRow(title: T("profile.redo")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.redo")
            NavigationLink(value: Page.data) { LinkRow(title: T("profile.data")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.data")
            Hairline()
        }
    }

    private var planValue: String {
        if core.purchases.hasAccess { return T("profile.plan.active") }
        // Wie viele noch frei sind, nicht wie viele gemacht: Oben steht schon, wie viele Checks es insgesamt gibt.
        return T("today.free", core.gate.freeScansLeft)
    }

    @ViewBuilder private var reminders: some View {
        toggle(T("profile.rem.check"), isOn: $checkReminder)
            .onChange(of: checkReminder) { _, on in Task { await update(asking: on) } }
        toggle(T("profile.rem.care"), isOn: $careReminder)
            .onChange(of: careReminder) { _, on in Task { await update(asking: on) } }
        if careReminder {
            Text(T("profile.reminders.footer")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 14)
        }
        if notificationsBlocked, checkReminder || careReminder {
            VStack(alignment: .leading, spacing: 0) {
                Hairline()
                Text(T("profile.rem.blocked")).font(.subheadline).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                Button(T("profile.rem.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(InkTextButton())
                .padding(.bottom, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func toggle(_ title: String, isOn: Binding<Bool>) -> some View {
        VStack(spacing: 0) {
            Hairline()
            Toggle(title, isOn: isOn)
                .font(.body)
                .foregroundStyle(Ink.text)
                .tint(Ink.toggle)
                .padding(.vertical, 8)
                .frame(minHeight: 51)
        }
    }

    // MARK: Daten und Datenschutz

    private var settings: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.subscription, .privacy, .help, .legal, .health]),
                         onDeleteAllData: deleteAll) { EmptyView() }
            .scrollContentBackground(.hidden)
            .background(Ink.page.ignoresSafeArea())
            .navigationTitle(T("profile.data"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
    }

    /// Erinnerungen neu stellen; beim Einschalten vorher um Erlaubnis fragen.
    private func update(asking: Bool) async {
        if asking, planStore.plan != nil { _ = await Reminders.requestPermission() }
        notificationsBlocked = await Reminders.promise() == .none
        await CheckReminder.refresh(plan: planStore.plan, lastCheck: HairMath.lastCheck(checks)?.date)
        await CareReminder.refresh(doneToday: logs.contains { Calendar.current.isDateInToday($0.date) })
    }

    /// Löscht alles, was Haarbild angelegt hat: Checks mit Fotos, Protokoll, Behandlungen, Plan, Abzeichen,
    /// Erinnerungen, Widget-Werte und Berichte. Die Sprachwahl bleibt.
    private func deleteAll() {
        do {
            // Einzeln löschen, damit auch die außerhalb der Datenbank liegenden Fotos sicher mitgehen.
            for item in try context.fetch(FetchDescriptor<HairCheck>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<CareLog>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<Treatment>()) { context.delete(item) }
            try context.save()
        } catch {
            deleteFailed = true
        }
        planStore.plan = nil
        badges.reset()
        PhotoCache.removeAll()
        HairReport.removeOldFiles()
        LocalData.clearSettings()
        Reminders.cancel([CheckReminder.id] + CareReminder.ids())
        HairWidgetValues.clear(HairWidget.store)
    }
}

/// Einstellungen, die „Alle Daten löschen“ auf den Anfang zurücksetzt.
enum LocalData {
    static func clearSettings(_ defaults: UserDefaults = .standard) {
        // Schlüssel entfernen statt auf „aus“ setzen: Sonst bliebe die Check-Erinnerung nach einem Neubeginn stumm.
        for key in [CheckReminder.enabledKey, CareReminder.enabledKey, Welcome.seenKey] { defaults.removeObject(forKey: key) }
    }
}

/// Pflege: die Schritte der Routine und der eigene Stand.
struct CarePage: View {
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        List {
            if let plan = planStore.plan {
                Section {
                    ForEach(plan.routine) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.shownTitle)
                            Text(item.isDaily ? T("care.daily") : T("care.perWeek", item.timesPerWeek))
                                .font(.subheadline).foregroundStyle(Ink.muted)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    .onDelete { offsets in planStore.plan?.routine.remove(atOffsets: offsets) }
                    Button(T("profile.routine.reset")) {
                        planStore.plan?.routine = HairPlan.baseRoutine(hairType: plan.hairType, washes: plan.washesPerWeek,
                                                                      concern: plan.concern, currentCare: plan.currentCare, sex: plan.sex)
                    }
                    .fontWeight(.medium)
                } header: {
                    Text(T("profile.routine"))
                } footer: {
                    Text(T("profile.routine.footer")).font(.footnote).foregroundStyle(Ink.muted)
                }
                .listRowBackground(Ink.page)
            }
            Section {
                NavigationLink { ProgressPage() } label: { Text(T("progress.title")) }
            }
            .listRowBackground(Ink.page)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .foregroundStyle(Ink.text)
        .background(Ink.page.ignoresSafeArea())
        .navigationTitle(T("profile.care"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

/// Eigener Stand: drei Zahlen und die Abzeichen als schlichte Liste.
struct ProgressPage: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query private var checks: [HairCheck]
    @Query private var logs: [CareLog]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PairRow(title: T("progress.checks"), value: "\(checks.filter { !$0.isImported }.count)")
                PairRow(title: T("progress.streak"), value: T("progress.days", Streaks.compute(dates: logs.map(\.date)).best))
                if let plan = planStore.plan {
                    PairRow(title: T("progress.since"), value: plan.startDate.mediumDay)
                }
                Hairline()
                Text(T("progress.badges")).sectionTitle().padding(.top, 32).padding(.bottom, 14)
                ForEach(badges.all) { badge in
                    Hairline()
                    HStack(alignment: .top, spacing: 14) {
                        HairMark()
                            .stroke(badges.isUnlocked(badge.id) ? Ink.text : Ink.line,
                                    style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 20, height: 17)
                            .padding(.top, 3)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("badge.\(badge.id)")).font(.body.weight(badges.isUnlocked(badge.id) ? .semibold : .regular))
                                .foregroundStyle(badges.isUnlocked(badge.id) ? Ink.text : Ink.muted)
                            Text(T("badge.\(badge.id).d")).font(.subheadline).foregroundStyle(Ink.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        if badges.isUnlocked(badge.id) {
                            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                                .accessibilityLabel(T("progress.reached"))
                        }
                    }
                    .padding(.vertical, 13)
                    .accessibilityElement(children: .combine)
                }
                Hairline()
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Ink.page.ignoresSafeArea())
        .navigationTitle(T("progress.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
