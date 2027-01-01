import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import UserNotifications
import PhotoCore

/// Plan › „App und Daten“ (Navigationskarte Fassung 3, Teil B5 und F Schritt 1–2): eigene Seite hinter der beschrifteten
/// Taste oben rechts auf „Plan“. Oben die Suche über alle Einstellungen, darunter die Gruppen Hilfe, Erinnerungen,
/// Verbindungen, Darstellung und Deine Daten; danach die Abschnitte des Kerns (Abo, Datenschutz und Zustimmung,
/// Alle Daten löschen, Sprache, Rechtliches). Die Zeilen kommen aus dem Routenvertrag (`FunctionRoute`), ebenso die Suche.
struct AppDataScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    /// Pfad des Stapels, in dem diese Seite liegt (`PageSteps`).
    @Environment(PageSteps.self) private var steps: PageSteps?
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    @AppStorage("gain.reminders.weight") private var weightReminder = false
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false

    @State private var query = ScreenshotSupport.settingsSearch ?? ""
    @State private var sheetPage: SettingsPage?

    /// Gruppen von „App und Daten“, die GainPlate selbst füllt (das Abo kommt aus dem Kern).
    private let groups: [SettingsIndex.Area] = [.help, .reminders, .connections, .display, .logging, .data]

    private var audience: SettingsAudience { SettingsAudience.current(plan: planStore.plan) }

    var body: some View {
        Group {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                    Section {
                        PurposeHeader(text: T("plan3.data.purpose"))
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 12, trailing: 12))
                    }
                    ForEach(groups) { area in
                        groupSection(area)
                    }
                    // Abo (Bezahlmodell 30.11.2026): was Premium enthält und „Gutschein einlösen“, direkt über dem
                    // Abo-Block des Kerns (Kaufen, Wiederherstellen, Kündigen).
                    PremiumSubscriptionSection()
                }
            } else {
                results
            }
        }
        // Paket P7 (Nr. 37): Die Einstellungen des Kerns von hier aus in der lesbaren Spalte, ohne den Kern zu ändern.
        .gpReadableWidth(groupedBackground: true)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("plan3.search.prompt"))
        .navigationTitle(T("plan3.data.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $sheetPage) { page in
            SettingsDestination(page: page, anchor: nil)
        }
        .onAppear(perform: openForScreenshot)
    }

    // MARK: Gruppen

    @ViewBuilder
    private func groupSection(_ area: SettingsIndex.Area) -> some View {
        // „Sicherung einlesen“ (`AD-SICH-EIN`) hat keine eigene Zeile: es öffnet sich aus „Sicherung“ (B5 Gruppe 7).
        let pages: [SettingsPage] = SettingsIndex.pages(in: area, for: audience).filter { $0 != .appData && $0 != .restore }
        if !pages.isEmpty {
            Section {
                ForEach(pages) { page in
                    if page == .todayLayout {
                        // Fertige Zeile aus dem Umbau „Heute“ (TodayCustomizeSheet.swift).
                        TodayCustomizeEntry()
                    } else {
                        pageRow(page)
                    }
                }
            } header: {
                Text(area.title)
            }
        }
    }

    private func pageRow(_ page: SettingsPage) -> some View {
            Button {
                open(page, anchor: nil)
            } label: {
                HStack {
                    PurposeRow(title: page.title, purpose: page.purpose, systemImage: page.symbol)
                    Image(systemName: page.opensAsSheet ? "rectangle.portrait.on.rectangle.portrait" : "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
    }

    // MARK: Suche

    private var results: some View {
        let hits: [FunctionRoute] = SettingsIndex.search(query, for: audience)
        return List {
            if hits.isEmpty {
                Text(T("plan3.search.none"))
                    .foregroundStyle(Color.surfaceSecondary)
            } else {
                Section {
                    ForEach(hits) { route in
                        Button {
                            jump(to: route)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(route.title).foregroundStyle(.primary)
                                Text(route.path)
                                    .font(.footnote)
                                    .foregroundStyle(Color.surfaceSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                } footer: {
                    Text(T("plan3.search.footer"))
                }
            }
        }
    }

    private func jump(to route: FunctionRoute) {
        if route.editor == .appData {
            // Steht auf dieser Seite (Abschnitte des Kerns): Suche schließen, Seite zeigen.
            query = ""
            return
        }
        open(route.editor, anchor: route.anchor)
    }

    private func open(_ page: SettingsPage, anchor: String?) {
        if page.opensAsSheet {
            sheetPage = page
        } else {
            steps?.open(.settings(SettingsRoute(page: page, anchor: anchor)))
        }
    }

    /// Nur Bildschirmfotos: gleich in eine Unterseite (`-showBackup`, `-showHealth`, `-showSources`, `-showHelpCenter`,
    /// `-shotPremiumOverview` für „Was Premium enthält“, Bild 16e).
    private func openForScreenshot() {
        if UserDefaults.standard.bool(forKey: "shotPremiumOverview") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { steps?.open(.premiumOverview) }
            return
        }
        guard let page = ScreenshotSupport.appDataPage else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { open(page, anchor: nil) }
    }

    // MARK: Alle Daten löschen

    private func deleteAll() {
        guard AppDataScreen.deleteAllData(context: context, planStore: planStore, badges: badges) else {
            // Der Kern beginnt gleich danach den Fragebogen; es ist aber noch alles da, also zurück in die App.
            Task { @MainActor in UserDefaults.standard.set(FirstStart.coreStageDone, forKey: FirstStart.coreStageKey) }
            return
        }
        mealReminders = false
        weightReminder = false
        exclusionsRaw = ""
        ideasPaused = false
    }

    /// Der eine Löschweg (auch vom neuen Profil benutzt, `NewProfileView`).
    /// `false`: Es ging nicht und die Meldung steht da; dann ist alles noch vorhanden.
    static func deleteAllData(context: ModelContext, planStore: PlanStore, badges: BadgeStore) -> Bool {
        // Offenes „Rückgängig“ zuerst abschließen: Es griffe danach auf Gelöschtes zu oder holte einen Eintrag zurück.
        UndoBar.shared.commitPending()
        MealUndo.shared.pending = nil
        // Jede gespeicherte Art aus `GainPlateStore.modelTypes`, auch die von einer Tagessumme ersetzten Einträge
        // (`ReplacedMeal`) und jede künftige Art (F9: nichts bleibt zurück).
        guard GainPlateStore.deleteAll(in: context) else {
            SaveTrouble.tell()
            return false
        }
        DiaryClipboard.shared.clear()
        TimeSuggestions.resetHidden()
        ProgressPhotoFiles.standard.removeAll()
        // P4: gesicherte Foto-Auswertungen und offene Karten auf „Heute“.
        PendingStore.standard.removeAll()
        Task { @MainActor in PendingMeals.shared.removeAll() }
        GainWidgetValues.clear(GainWidget.store)
        GainWidget.clearExtras(GainWidget.store)
        WatchLink.clear()
        // Paket P7: wartende Widget-Knöpfe, letzte Mahlzeit und Wasser im Widget.
        WidgetActionStore.clear(WidgetActionStore.groupDefaults)
        // GP-0344: alle gespeicherten Werte der App (feste Liste und Präfix-Fegen, Ausnahmen in `AppDataWipe`), dazu die
        // lesbaren Export-Dateien im Zwischenordner (CSV, Berichte, Sicherungsdatei, geteilte Lebensmittel).
        DepthTestLog.clear()
        RestoreNotice.clear()
        AppDataWipe.wipe(defaults: UserDefaults.standard)
        AppDataWipe.removeTemporaryExports()
        planStore.plan = nil
        badges.reset()
        Reminders.cancel(MealReminders.ids + [MealReminders.weightID] + MealReminders.afterPauseMealIDs + MealReminders.afterPauseWeightIDs
                         + [WeeklyDigest.notificationID])
        // GP-0372: schon zugestellte Mitteilungen (Wochenbericht mit Zahlen) und die Live-Aktivität auf dem Sperrbildschirm
        // gehen mit, ebenso zwischengespeicherte Antworten der Lebensmittel-Suche.
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Z2LiveActivity.endAll()
        URLCache.shared.removeAllCachedResponses()
        return true
    }
}

/// Ziel eines Sprungs: Seite und fester Anker darin.
struct SettingsRoute: Hashable, Identifiable {
    let page: SettingsPage
    var anchor: String? = nil
    var id: String { page.rawValue + "#" + (anchor ?? "") }
}

/// Der eine Bearbeitungsort je Seite (`FunctionRoute.editor`). Seiten mit eigener Navigation bekommen hier keine zweite.
struct SettingsDestination: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    let page: SettingsPage
    let anchor: String?

    static var tomorrow: Date {
        let today: Date = Calendar.app.startOfDay(for: .now)
        return Calendar.app.date(byAdding: .day, value: 1, to: today) ?? today
    }

    static var yesterday: Date {
        let today: Date = Calendar.app.startOfDay(for: .now)
        return Calendar.app.date(byAdding: .day, value: -1, to: today) ?? today
    }

    var body: some View {
        // D77: alle Unterseiten des Profils bekommen auf der neuen Oberfläche denselben Seitenhintergrund.
        content.surfaceFormBackground()
    }

    @ViewBuilder
    private var content: some View {
        switch page {
        case .appData: AppDataScreen()
        case .helpCenter: HelpCenterView()
        case .edHelp: EDHelpPage()
        case .sources: SourcesMethodsView()
        case .reminders: RemindersSettingsView()
        case .health: HealthSettingsView()
        case .watch: WatchInfoView()
        case .widgets:
            SimpleSettingsPage(page: .widgets) {
                // GP-0154 (D306): Stufe 2 mit Vorschau und „Wie hinzufügen?“; Stufe 1 bleibt die bisherige Seite.
                if Z2WidgetsPage.isOn() {
                    Z2WidgetsPageView()
                } else {
                    Section { WidgetShowcase() }
                }
                WidgetNumbersSection()
            }
        case .siri: SimpleSettingsPage(page: .siri) { Section { ShortcutsInfo() } }
        // Fertige Seite aus TodayCustomizeSheet.swift (Umbau „Heute“), hier als Unterseite.
        case .todayLayout: TodayCustomizeSheet(asSheet: false)
        case .units: SimpleSettingsPage(page: .units) { UnitsSettingsSection() }
        case .export:
            SimpleSettingsPage(page: .export) {
                // D264 (GP-0094): nur Stufe 2: was in der Datei steht und dass sie auf dem Gerät erstellt wird.
                if Z2ExportCard.isOn() {
                    Section {
                        Z2ExportCardView()
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                    }
                }
                Section {
                    ExportOptions(meals: meals, weights: weights)
                } footer: {
                    Text(T("export.footer"))
                }
                // Bericht fürs Arztgespräch (G-A11): eine Seite als PDF, nur auf Tipp.
                DoctorReportSection(meals: meals, weights: weights)
            }
        case .backup: SimpleSettingsPage(page: .backup) { BackupSection() }
        case .goalEditor: GoalEditorView()
        case .dailyTargets: DailyTargetsView(focus: anchor)
        case .program: ProgramScreen()
        case .training: TrainingDaysView()
        case .goalMode: GoalModeView()
        case .goalHistory: GoalHistoryView(filter: GoalTimeline.Filter.from(anchor: anchor))
        case .goalFine: GoalFineTuneView(focus: anchor.flatMap(GoalFineTuneView.Focus.init(rawValue:)))
        // Premium „Besser planen“: Wochenplan mit Einkaufsliste und festen Mahlzeiten (`PremiumGate`).
        case .weekPlan: PremiumLocked(feature: .weekPlan) { WeekPlanView(initialTab: 0) }
        case .recipes: PremiumLocked(feature: .weekPlan) { WeekPlanView(initialTab: 2) }
        case .shopping: PremiumLocked(feature: .weekPlan) { WeekPlanView(initialTab: 1) }
        case .exclusions: FoodExclusionView()
        case .myFoods: OwnFoodsScreen(filter: OwnLibrary.Filter.from(anchor: anchor))
        case .foodFine: FoodFineTuneView()
        case .trackedMeasures: TrackedMeasuresView()
        // Stammplatz Fortschritt › Körper (ProgressAreas.swift); von hier nur verknüpft.
        case .bodySettings: BodySettingsPage()
        case .diaryDisplay: DiarySettingsSheet()
        case .fewNumbers: FewNumbersView()
        // Der eine Gewichtseditor (FS-WIEG) als Blatt, z. B. aus der Suche („früher wiegen“).
        case .weighIn: WeightEntrySheet(initial: weights.last?.kg ?? 70)
        // F7/F8/F9: Seiten aus Tag und Planung, Datenblatt und der eine Import.
        case .fixedMeals: PremiumLocked(feature: .weekPlan) { FixedMealsView() }
        case .planMeal: PlanMealEditor(route: .new(from: .settings, day: SettingsDestination.tomorrow, slotID: nil))
        // „Nichts gegessen“ gibt es nur rückblickend: der Stand öffnet für gestern (V2).
        case .diaryState: DayStatusSheet(day: SettingsDestination.yesterday)
        case .diarySum: DaySummarySheet(day: Calendar.app.startOfDay(for: .now))
        case .dataSheet: DataSheetView()
        case .restore: BackupImportFlow(mode: .running)
        // Entschieden 30.11.2026: Profilname (34) und Eintrage-Einstellungen mit dem Alkohol-Schalter (33).
        case .profileName: ProfileNameView()
        case .logSettings: LogSettingsView()
        }
    }
}

/// Einfache Seite der Ebene 3: Zweck-Zeile oben, darunter die Abschnitte.
struct SimpleSettingsPage<Content: View>: View {
    @Environment(\.theme) private var theme
    let page: SettingsPage
    @ViewBuilder let content: () -> Content

    var body: some View {
        List {
            Section {
                // GP-0371 (P17): Luft oben und unten, damit die Listenzeile keine Unterlängen abschneidet.
                PurposeHeader(text: page.purpose)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 8, trailing: 4))
            }
            content()
        }
        // GP-0372: ruhigere, gleichmäßige Abstände; vorher lagen zwischen den Karten fast leere Drittel.
        .listSectionSpacing(.compact)
        .tint(theme.accent)
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// App und Daten › Erinnerungen und Mitteilungen: Mittag und Abend, Wiegen (vorher ein Abschnitt im Profil).
/// Seit 2.12.2026 mit eigenen Uhrzeiten, Wiege-Tag und Pause (Soll G-A20).
struct RemindersSettingsView: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    @AppStorage("gain.reminders.weight") private var weightReminder = false
    @AppStorage(ReminderTimes.lunchKey) private var lunchMinutes = ReminderTimes.defaultLunch
    @AppStorage(ReminderTimes.dinnerKey) private var dinnerMinutes = ReminderTimes.defaultDinner
    @AppStorage(ReminderTimes.weighDayKey) private var weighDay = ReminderTimes.defaultWeighDay
    @AppStorage(ReminderTimes.weighHourKey) private var weighHour = ReminderTimes.defaultWeighHour
    @State private var pausedUntil: Date? = ReminderTimes.pausedUntil()
    @State private var suggestions: [AppetiteTimes.Suggestion] = AppetiteTimes.suggestions()

    private var paused: Bool { (pausedUntil ?? .distantPast) > .now }
    /// GP-0370 (P10): Antwort von iOS; nil, solange nicht gefragt wurde.
    @State private var authorized: Bool?
    @AppStorage(WeeklyDigest.enabledKey) private var digestOn = WeeklyDigest.enabledDefault
    @Environment(\.scenePhase) private var phase
    private var anyReminderOn: Bool { mealReminders || weightReminder || digestOn || Z2StoreShots.remindersBlocked() }

    var body: some View {
        page
            .task(id: anyReminderOn) { authorized = await allowed() }
            .onChange(of: phase) { _, now in
                if now == .active { Task { authorized = await allowed() } }
            }
    }

    /// Nur eine echte Ablehnung zählt; solange iOS noch nicht gefragt hat, steht kein Hinweis.
    private func allowed() async -> Bool {
        if Z2StoreShots.remindersBlocked() { return false }
        if case .none = await Reminders.promise() { return false }
        return true
    }

    private var page: some View {
        SimpleSettingsPage(page: .reminders) {
            if Z2NotificationsOff.shows(anyReminderOn: anyReminderOn, authorized: authorized) { Z2NotificationsOffSection() }
            if NewSurface.isOn {
                // D89: Vorschau wie im Foto-Ergebnis (D48), damit klar ist, was ankommt.
                Section {
                    ReminderPreviewCard(weighOnly: weightReminder && !mealReminders)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            Group {
            if Z2ReminderCards.isOn() {
                // D280 (Stufe 2): dieselben Werte und Planung, nur als Karten.
                Z2ReminderCardsSection(
                    mealReminders: $mealReminders, weightReminder: $weightReminder,
                    lunchMinutes: $lunchMinutes, dinnerMinutes: $dinnerMinutes,
                    weighDay: $weighDay, weighHour: $weighHour,
                    onMealsChanged: { on in Task { await updateMealReminders(on) } },
                    onWeightChanged: { on in Task { await updateWeightReminder(on) } })
            } else {
            Section {
                Toggle(T("profile.rem.meals"), isOn: $mealReminders)
                    .onChange(of: mealReminders) { _, on in
                        Task { await updateMealReminders(on) }
                    }
                if mealReminders {
                    DatePicker(T("rem6.lunch"), selection: timeBinding($lunchMinutes), displayedComponents: .hourAndMinute)
                    DatePicker(T("rem6.dinner"), selection: timeBinding($dinnerMinutes), displayedComponents: .hourAndMinute)
                    // D97: wann die nächste kommt (nur Anzeige, nicht während einer Pause).
                    if NewSurface.isOn && !paused && authorized != false {
                        let next: Date = ReminderTimes.nextMeal(lunch: lunchMinutes, dinner: dinnerMinutes)
                        Text(T("ns.rem.next", next.shown(.dateTime.weekday(.wide).hour().minute())))
                            .font(.footnote)
                            .foregroundStyle(Color.surfaceSecondary)
                    }
                }
                // Schutzfall: keine Wiege-Mitteilungen (V3); die Wahl bleibt gespeichert.
                if ProtectionGate.shows(.notifyWeigh, GateState.current(plan: planStore.plan)) {
                    Toggle(T("profile.rem.weight"), isOn: $weightReminder)
                        .onChange(of: weightReminder) { _, on in
                            Task { await updateWeightReminder(on) }
                        }
                    if weightReminder {
                        Picker(T("rem6.weighDay"), selection: $weighDay) {
                            ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { day in
                                Text(Calendar.app.weekdaySymbols[day - 1]).tag(day)
                            }
                        }
                        Picker(T("rem6.weighHour"), selection: $weighHour) {
                            ForEach(5...22, id: \.self) { hour in
                                Text(ReminderTimes.date(fromMinutes: hour * 60).shown(date: .omitted, time: .shortened))
                                    .tag(hour)
                            }
                        }
                    }
                }
            } footer: {
                Text(T("profile.reminders.footer") + " " + T("prot4.rem.defaults"))
            }
            }
            }
            .onChange(of: lunchMinutes) { _, _ in rescheduleMeals() }
            .onChange(of: dinnerMinutes) { _, _ in rescheduleMeals() }
            .onChange(of: weighDay) { _, _ in rescheduleWeight() }
            .onChange(of: weighHour) { _, _ in rescheduleWeight() }
            // Paket P5 (Nr. 30): Wochenbericht als Mitteilung, ab Werk aus.
            WeeklyDigestSection()
            // Persönliche Appetit-Zeiten (G-A21): Vorschlag aus „ging leicht“, übernommen nur auf Tipp.
            if mealReminders, AppetiteTimes.applies(CareStatus.current(plan: planStore.plan)), !suggestions.isEmpty {
                Section {
                    ForEach(suggestions) { suggestion in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T(suggestion.slot == .lunch ? "app6.suggest.lunch" : "app6.suggest.dinner",
                                   ReminderTimes.date(fromMinutes: suggestion.minutes).shown(date: .omitted, time: .shortened),
                                   String(suggestion.count)))
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("app6.apply")) {
                                if suggestion.slot == .lunch { lunchMinutes = suggestion.minutes } else { dinnerMinutes = suggestion.minutes }
                                Haptics.success()
                                suggestions = AppetiteTimes.suggestions()
                            }
                        }
                    }
                } header: {
                    Text(T("app6.suggest.header"))
                } footer: {
                    Text(T("app6.suggest.footer"))
                }
            }
            if mealReminders || weightReminder {
                Section {
                    if paused, let pausedUntil {
                        Text(T("rem6.paused", pausedUntil.shown(.dateTime.weekday(.wide).day().month(.wide).hour().minute())))
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("rem6.resume")) { setPause(nil) }
                    } else {
                        Button(T("rem6.pause.day")) { setPause(.untilTomorrow) }
                        Button(T("rem6.pause.week")) { setPause(.week) }
                    }
                } header: {
                    Text(T("rem6.pause"))
                } footer: {
                    Text(T("rem6.pause.footer"))
                }
            }
        }
    }

    private func timeBinding(_ minutes: Binding<Int>) -> Binding<Date> {
        Binding(get: { ReminderTimes.date(fromMinutes: minutes.wrappedValue) },
                set: { minutes.wrappedValue = ReminderTimes.minutes(from: $0) })
    }

    private func setPause(_ length: ReminderTimes.PauseLength?) {
        if let length { ReminderTimes.pause(length) } else { ReminderTimes.resume() }
        withAnimation { pausedUntil = ReminderTimes.pausedUntil() }
        Haptics.tick()
        rescheduleMeals()
        rescheduleWeight()
    }

    private func rescheduleMeals() {
        guard mealReminders else { return }
        Task { await MealReminders.set(true, plan: planStore.plan) }
    }

    private func rescheduleWeight() {
        guard weightReminder else { return }
        Task {
            guard await Reminders.isAuthorized() else { return }
            let gate = GateState.current(plan: planStore.plan)
            if ProtectionGate.weighReminderActive(stored: true, gate) { await MealReminders.scheduleWeight(plan: planStore.plan) }
        }
    }

    private func updateMealReminders(_ on: Bool) async {
        if !(await MealReminders.set(on, plan: planStore.plan)) { mealReminders = false }
    }

    private func updateWeightReminder(_ on: Bool) async {
        Reminders.cancel([MealReminders.weightID] + MealReminders.afterPauseWeightIDs)
        guard on else { return }
        guard await Reminders.requestPermission() else {
            weightReminder = false
            return
        }
        await MealReminders.scheduleWeight(plan: planStore.plan)
    }
}

/// App und Daten › Verbindungen › Apple Watch: was die Uhr kann und welche Werte zwischen iPhone und Uhr gehen.
struct WatchInfoView: View {
    var body: some View {
        SimpleSettingsPage(page: .watch) {
            Section {
                Text(T("devsync.watch"))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            } footer: {
                Text(T("plan3.data.watch.footer"))
            }
        }
    }
}
