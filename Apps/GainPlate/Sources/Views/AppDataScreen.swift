import SwiftUI
import SwiftData
import UniformTypeIdentifiers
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
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    @AppStorage("gain.reminders.weight") private var weightReminder = false
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false

    @State private var query = ScreenshotSupport.settingsSearch ?? ""
    @State private var target: SettingsRoute?
    @State private var sheetPage: SettingsPage?

    /// Gruppen von „App und Daten“, die GainPlate selbst füllt (das Abo kommt aus dem Kern).
    private let groups: [SettingsIndex.Area] = [.help, .reminders, .connections, .display, .data]

    private var audience: SettingsAudience { SettingsAudience.current(plan: planStore.plan) }

    var body: some View {
        Group {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                    Section {
                        PurposeHeader(text: T("plan3.data.purpose"))
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                    }
                    ForEach(groups) { area in
                        groupSection(area)
                    }
                }
            } else {
                results
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("plan3.search.prompt"))
        .navigationTitle(T("plan3.data.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $target) { route in
            SettingsDestination(page: route.page, anchor: route.anchor)
        }
        .sheet(item: $sheetPage) { page in
            SettingsDestination(page: page, anchor: nil)
        }
        .onAppear(perform: openForScreenshot)
    }

    // MARK: Gruppen

    @ViewBuilder
    private func groupSection(_ area: SettingsIndex.Area) -> some View {
        let pages: [SettingsPage] = SettingsIndex.pages(in: area, for: audience).filter { $0 != .appData }
        if !pages.isEmpty {
            Section {
                ForEach(pages) { page in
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
            } header: {
                Text(area.title)
            }
        }
    }

    // MARK: Suche

    private var results: some View {
        let hits: [FunctionRoute] = SettingsIndex.search(query, for: audience)
        return List {
            if hits.isEmpty {
                Text(T("plan3.search.none"))
                    .foregroundStyle(.secondary)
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
                                    .foregroundStyle(.secondary)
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
            target = SettingsRoute(page: page, anchor: anchor)
        }
    }

    /// Nur Bildschirmfotos: gleich in eine Unterseite (`-showBackup`, `-showHealth`, `-showSources`, `-showHelpCenter`).
    private func openForScreenshot() {
        guard target == nil, let page = ScreenshotSupport.appDataPage else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { open(page, anchor: nil) }
    }

    // MARK: Alle Daten löschen

    private func deleteAll() {
        try? context.delete(model: Meal.self)
        try? context.delete(model: WeightEntry.self)
        try? context.delete(model: BodyMeasure.self)
        try? context.delete(model: ProgressPhoto.self)
        try? context.delete(model: OwnDish.self)
        try? context.delete(model: FavoriteMeal.self)
        try? context.delete(model: BodyFatEntry.self)
        try? context.delete(model: CycleDay.self)
        try? context.delete(model: OwnFood.self)
        try? context.delete(model: PlannedMeal.self)
        DiaryClipboard.shared.clear()
        TimeSuggestions.resetHidden()
        ProgressPhotoFiles.standard.removeAll()
        try? context.save()
        GainWidgetValues.clear(GainWidget.store)
        GainWidget.clearExtras(GainWidget.store)
        WatchLink.clear()
        // Auch Wochenplan-Tausch, Einkaufs-Häkchen, Wochen-Abgleich und die einmalige Erinnerungsfrage.
        // Dazu die Ausschlüsse und die Antworten „War gestern vollständig eingetragen?“.
        var storedKeys: [String] = ["gain.week.swaps", "gain.shopping.checked", "gain.reminders.asked", WeeklyCheck.storageKey,
         FoodExclusion.storageKey, DayCompleteness.storageKey, TodayIdeas.pausedKey, TodayIdeas.skipDayKey,
         BodyMath.trackedKey, BodyMath.cycleEnabledKey,
         HealthOfferCard.dismissedKey, GoalHistory.storageKey, WeeklyCheckSettings.storageKey,
         ExpenditureSettings.storageKey] + PlanSetup.Keys.all + HealthSettings.allKeys + Units.allKeys
        // Tagesnotizen, Hinweise und Darstellung des Tagebuchs (Welle 3).
        storedKeys += [DayNotes.storageKey]
        storedKeys += HelpTips.resettableKeys
        storedKeys += DiaryPrefs.allLayoutKeys
        storedKeys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        planStore.plan = nil
        badges.reset()
        mealReminders = false
        weightReminder = false
        exclusionsRaw = ""
        ideasPaused = false
        Reminders.cancel(["gain.lunch", "gain.dinner", "gain.weight"])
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

    var body: some View {
        switch page {
        case .appData: AppDataScreen()
        case .helpCenter: HelpCenterView()
        case .edHelp: HelpResourcesView()
        case .sources: SourcesMethodsView()
        case .reminders: RemindersSettingsView()
        case .health: HealthSettingsView()
        case .watch: WatchInfoView()
        case .widgets: SimpleSettingsPage(page: .widgets) { Section { WidgetShowcase() } }
        case .siri: SimpleSettingsPage(page: .siri) { Section { ShortcutsInfo() } }
        case .todayLayout: TodayCustomizeSheet()
        case .units: SimpleSettingsPage(page: .units) { UnitsSettingsSection() }
        case .export:
            SimpleSettingsPage(page: .export) {
                Section {
                    ExportOptions(meals: meals, weights: weights)
                } footer: {
                    Text(T("export.footer"))
                }
            }
        case .backup: SimpleSettingsPage(page: .backup) { BackupSection() }
        case .goalEditor: GoalEditorView()
        case .dailyTargets: DailyTargetsView()
        case .program: ProgramScreen()
        case .training: TrainingDaysView()
        case .goalMode: GoalModeView()
        case .goalHistory: GoalHistoryView()
        case .goalFine: GoalFineTuneView(focus: anchor.flatMap(GoalFineTuneView.Focus.init(rawValue:)))
        case .weekPlan: WeekPlanView(initialTab: 0)
        case .recipes: WeekPlanView(initialTab: 2)
        case .shopping: WeekPlanView(initialTab: 1)
        case .exclusions: FoodExclusionView()
        case .myFoods: MyFoodsView()
        case .foodFine: FoodFineTuneView()
        case .trackedMeasures: TrackedMeasuresView()
        case .bodySettings: BodySettingsScreen()
        case .diaryDisplay: DiarySettingsSheet()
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
                PurposeHeader(text: page.purpose)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            content()
        }
        .tint(theme.accent)
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// App und Daten › Erinnerungen und Mitteilungen: Mittag und Abend, Wiegen (vorher ein Abschnitt im Profil).
struct RemindersSettingsView: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    @AppStorage("gain.reminders.weight") private var weightReminder = false

    var body: some View {
        SimpleSettingsPage(page: .reminders) {
            Section {
                Toggle(T("profile.rem.meals"), isOn: $mealReminders)
                    .onChange(of: mealReminders) { _, on in
                        Task { await updateMealReminders(on) }
                    }
                Toggle(T("profile.rem.weight"), isOn: $weightReminder)
                    .onChange(of: weightReminder) { _, on in
                        Task { await updateWeightReminder(on) }
                    }
            } footer: {
                Text(T("profile.reminders.footer"))
            }
        }
    }

    private func updateMealReminders(_ on: Bool) async {
        if !(await MealReminders.set(on, plan: planStore.plan)) { mealReminders = false }
    }

    private func updateWeightReminder(_ on: Bool) async {
        Reminders.cancel([MealReminders.weightID])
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

/// Fortschritt › Körper › Einstellungen: welche Maße, Zyklus an oder aus (vorher im Profil, Altweg D-28).
struct BodySettingsScreen: View {
    var body: some View {
        SimpleSettingsPage(page: .bodySettings) {
            BodySettingsSection()
        }
    }
}

/// Zeile auf „Fortschritt“ zu den Körper-Einstellungen (einziger Eingriff in die Fortschritt-Seite).
struct BodySettingsLink: View {
    @Environment(\.theme) private var theme

    var body: some View {
        NavigationLink {
            BodySettingsScreen()
        } label: {
            HStack {
                PurposeRow(title: SettingsPage.bodySettings.title, purpose: SettingsPage.bodySettings.purpose,
                           systemImage: SettingsPage.bodySettings.symbol)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(uiColor: .secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// „Vorhandene Sicherung einlesen“ beim ersten Start (Urteil zur Karte, Aufgabe e): derselbe Import wie unter
/// App und Daten › Sicherung, ohne erst in die App zu gehen. Die Sicherung ersetzt den eben erstellten Plan.
struct BackupImportButton: View {
    @Environment(\.theme) private var theme
    @State private var showImporter = false
    @State private var importFile: BackupSection.ImportedBackup?
    @State private var importError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                showImporter = true
            } label: {
                Label(T("plan3.start.restore"), systemImage: "arrow.down.doc")
                    .font(.subheadline.weight(.semibold))
            }
            .tint(theme.accent)
            Text(importError ?? T("plan3.start.restore.d"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(item: $importFile) { file in BackupRestoreSheet(file: file.data) }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.gainplateBackup, .data]) { result in
            importError = nil
            guard case .success(let url) = result else { return }
            let scoped: Bool = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            if let data = try? Data(contentsOf: url) {
                importFile = BackupSection.ImportedBackup(data: data)
            } else {
                importError = T("bk9.error.read")
            }
        }
    }
}
