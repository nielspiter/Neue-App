import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Ich: der nächste Termin, darunter schlichte Zeilen. Pflege und Datenschutz haben eigene Seiten.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query private var logs: [CareLog]
    @AppStorage(CheckReminder.enabledKey) private var checkReminder = true
    @AppStorage(CareReminder.enabledKey) private var careReminder = false
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var notificationsBlocked = false
    @State private var path: [Page] = []

    let now: Date

    private enum Page: Hashable { case care, data, progress }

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
                case .progress: ProgressPage()
                }
            }
        }
        .tint(Ink.text)
        .task(id: scenePhase) { notificationsBlocked = await Reminders.promise() == .none }
        .onAppear {
            switch ScreenshotSupport.profilePage {
            case "care": path = [.care]
            case "data": path = [.data]
            case "progress": path = [.care, .progress]
            default: break
            }
        }
    }

    // MARK: Nächster Termin

    /// Oben steht der nächste Termin, darunter der Stand im halben Jahr. Die Fotos dazu stehen auf „Heute“.
    private func head(_ plan: HairPlan) -> some View {
        let half = HalfYear(plan: plan, checks: checks, now: now)
        let last = HairMath.lastCheck(checks)
        let next = plan.nextCheck(after: HairMath.scheduleDate(checks))
        let days = HairMath.daysUntil(next, now: now)
        let isDue = last == nil || days <= 0
        return VStack(alignment: .leading, spacing: 4) {
            Text(headTitle(hasCheck: last != nil, isDue: isDue, days: days)).headline()
            if !isDue { Text(next.longDay).font(.body).foregroundStyle(Ink.text) }
            Text(T("profile.sub", half.done, half.dates.count, plan.currentEnd(now: now).dayMonth))
                .font(.body).foregroundStyle(Ink.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Ink.margin)
        .padding(.bottom, 8)
    }

    private func headTitle(hasCheck: Bool, isDue: Bool, days: Int) -> String {
        guard hasCheck else { return T("today.first.title") }
        return isDue ? T("road.due") : T("today.new", days)
    }

    // MARK: Zeilen

    /// Eine Liste mit je einer Linie: was den Takt bestimmt, was man mitnimmt oder bezahlt, die App selbst.
    private var rows: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                if let plan = planStore.plan { rhythmRow(plan) }
                toggle(T("profile.rem.check"), isOn: $checkReminder)
                    .onChange(of: checkReminder) { _, on in Task { await update(asking: on) } }
                if let plan = planStore.plan { careRow(plan) }
                careToggle
                blockedNote
            }
            VStack(spacing: 0) {
                ReportRow(value: "PDF")
                planRow
            }
            VStack(spacing: 0) {
                languageRow
                if LookVariant.isTestBuild { lookRow }
                Button { OnboardingStore.reset() } label: { LinkRow(title: T("profile.redo")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("profile.redo")
                NavigationLink(value: Page.data) { LinkRow(title: T("profile.data")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("profile.data")
                Hairline()
            }
        }
    }

    private static let rhythms = [4, 6, 8]

    /// Der Takt als Halbjahr: ein Streifen je Check. So sieht man, was „alle 6 Wochen“ bedeutet.
    @ViewBuilder private func rhythmRow(_ plan: HairPlan) -> some View {
        if typeSize.isAccessibilitySize {
            Menu {
                Picker(T("profile.rhythm"), selection: Binding(
                    get: { plan.rhythmWeeks },
                    set: { planStore.plan?.rhythmWeeks = $0 }
                )) {
                    ForEach(Self.rhythms, id: \.self) { Text(T("profile.rhythm.weeks", $0)).tag($0) }
                }
            } label: {
                LinkRow(title: T("profile.rhythm"), value: T("profile.rhythm.weeks", plan.rhythmWeeks), symbol: "chevron.up.chevron.down", line: false)
            }
            .accessibilityIdentifier("profile.rhythm")
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("profile.rhythm")).font(.body).foregroundStyle(Ink.text)
                HStack(alignment: .top, spacing: 14) {
                    ForEach(Self.rhythms, id: \.self) { rhythmChoice($0, isOn: plan.rhythmWeeks == $0) }
                }
            }
            .padding(.top, 14)
            .padding(.bottom, 8)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("profile.rhythm")
        }
    }

    private func rhythmChoice(_ weeks: Int, isOn: Bool) -> some View {
        Button {
            Haptics.tick()
            planStore.plan?.rhythmWeeks = weeks
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 2) {
                    ForEach(0...(HairPlan.blockWeeks / weeks), id: \.self) { _ in
                        Rectangle().fill(isOn ? Ink.text : Ink.line)
                    }
                }
                .frame(height: 18)
                Text(T("profile.rhythm.weeks", weeks))
                    .font(.subheadline.weight(isOn ? .semibold : .regular))
                    .foregroundStyle(isOn ? Ink.text : Ink.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("profile.rhythm.weeks", weeks))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func careRow(_ plan: HairPlan) -> some View {
        NavigationLink(value: Page.care) {
            LinkRow(title: T("profile.care"), value: T("profile.care.steps", plan.routine.count))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.care")
    }

    private var planRow: some View {
        Button {
            // Mit Abo führt die Zeile zum Verwalten und Kündigen, sonst zur Bezahlseite.
            if core.purchases.hasAccess { path = [.data] } else { core.isPaywallPresented = true }
        } label: {
            LinkRow(title: T("profile.plan"), value: planValue)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.plan")
    }

    private var languageRow: some View {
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
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung von „Heute“.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            LinkRow(title: T("look.title"), value: chosen.title, symbol: "chevron.up.chevron.down")
        }
        .accessibilityIdentifier("profile.lookVariant")
    }

    private var planValue: String {
        if core.purchases.hasAccess { return T("profile.plan.active") }
        // Gemachte von allen, wie oben beim halben Jahr.
        return T("free.count", AppRecipe.freeUsed(core), core.gate.freeScans)
    }

    @ViewBuilder private var careToggle: some View {
        toggle(T("profile.rem.care"), isOn: $careReminder)
            .onChange(of: careReminder) { _, on in Task { await update(asking: on) } }
        if careReminder {
            Text(T("profile.reminders.footer") + " " + T("profile.reminders.later")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 14)
        }
    }

    @ViewBuilder private var blockedNote: some View {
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
                // Der Schalter zeichnet 2 Punkt breiter, als er misst; so schließt er mit der Linie ab.
                .padding(.trailing, 2)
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
        await CheckReminder.refresh(plan: planStore.plan, lastCheck: HairMath.scheduleDate(checks))
        await CareReminder.refresh(doneToday: logs.contains { $0.isOn(CoreClock.now) })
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
            // Es ist noch alles da: Plan, Abzeichen und Erinnerungen bleiben auch.
            context.rollback()
            Sicherungsfehler.zeigen(T("profile.deleteFailed"))
            return
        }
        planStore.plan = nil
        badges.reset()
        PhotoCache.removeAll()
        AnswerCache.clear()
        HairReport.removeOldFiles()
        LocalData.clearSettings()
        Reminders.cancel(CheckReminder.ids() + CareReminder.ids())
        HairWidgetValues.clear(HairWidget.store)
    }
}

/// Einstellungen, die „Alle Daten löschen“ auf den Anfang zurücksetzt.
enum LocalData {
    static func clearSettings(_ defaults: UserDefaults = .standard) {
        // Schlüssel entfernen statt auf „aus“ setzen: Sonst bliebe die Check-Erinnerung nach einem Neubeginn stumm.
        for key in [CheckReminder.enabledKey, CareReminder.enabledKey, Welcome.seenKey, LookVariant.storageKey,
                    PlanStore.brokenKey] { defaults.removeObject(forKey: key) }
    }
}

/// Antworten der KI, die der Kern je Foto auf dem iPhone zwischenlagert (`ResultCache`, dort nicht öffentlich). Wer einen Check
/// oder ein Foto löscht, soll auch davon nichts zurücklassen. Es werden alle entfernt, weil sie keinem Check zugeordnet sind.
enum AnswerCache {
    static var folder: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func clear(in folder: URL? = folder) {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Eigener Stand: drei Zahlen und die Abzeichen als schlichte Liste.
struct ProgressPage: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query private var checks: [HairCheck]
    @Query private var logs: [CareLog]

    /// „Gleich geblieben“ steht nur da, solange es stimmt.
    private func isReached(_ badge: Badge) -> Bool {
        badges.isUnlocked(badge.id) && (badge.id != "steady" || Achievements.isSteady(checks))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let plan = planStore.plan {
                    let half = HalfYear(plan: plan, checks: checks, now: CoreClock.now)
                    PairRow(title: T("progress.checks"), value: T("count.of", half.done, half.dates.count))
                }
                PairRow(title: T("progress.streak"), value: T("progress.days", Streaks.compute(dates: logs.map { $0.localDay() }).best))
                if let plan = planStore.plan {
                    PairRow(title: T("progress.since"), value: plan.startDate.mediumDay)
                }
                Hairline()
                Text(T("progress.badges")).sectionTitle().padding(.top, 32).padding(.bottom, 14)
                ForEach(badges.all) { badge in
                    let isReached = self.isReached(badge)
                    Hairline()
                    HStack(alignment: .top, spacing: 14) {
                        HairMark()
                            .stroke(isReached ? Ink.text : Ink.line,
                                    style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 20, height: 17)
                            .padding(.top, 3)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("badge.\(badge.id)")).font(.body.weight(isReached ? .semibold : .regular))
                                .foregroundStyle(isReached ? Ink.text : Ink.muted)
                            Text(T("badge.\(badge.id).d")).font(.subheadline).foregroundStyle(Ink.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        if isReached {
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
