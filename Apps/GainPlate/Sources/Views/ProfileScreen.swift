import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Ziele, Erinnerungen und die gemeinsamen Einstellungen des Kerns.
struct ProfileScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @AppStorage("gain.reminders.meals") private var mealReminders = false
    @AppStorage("gain.reminders.weight") private var weightReminder = false
    /// „Das esse ich nicht“ (G-A19), z. B. „meat,nuts“.
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    /// Ideen auf „Heute“ pausiert (G-19); hier wieder einschalten.
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false
    @State private var showHelp = false
    /// Hinweis, wenn der Trainingstag-Zuschlag die Umverteilung ausgeschaltet hat (G-29).
    @State private var trainingNote: String?
    /// Nur für Bildschirmfotos (`-showSources YES`): „Quellen und Methoden“ gleich offen.
    @State private var showSources = false
    /// Nur für Bildschirmfotos (`-showProgram YES`): „Programm“ gleich offen.
    @State private var showProgram = false
    /// Nur für Bildschirmfotos (`-showHealth YES`): „Apple Health“ gleich offen.
    @State private var showHealth = false
    /// Nur für Bildschirmfotos (`-showGoal`, `-showGoalHistory`, `-showBudget`, `-showCheckSettings`).
    @State private var showGoalScreen = false
    /// Nur für Bildschirmfotos (`-showHelpCenter YES`): „Hilfe und Kontakt“ gleich offen.
    @State private var showHelpCenter = false

    @ViewBuilder private var goalScreenshotDestination: some View {
        if ScreenshotSupport.showsGoalEditor {
            GoalEditorView()
        } else if ScreenshotSupport.showsGoalHistory {
            GoalHistoryView()
        } else if ScreenshotSupport.showsWeekBudget {
            WeekBudgetView()
        } else if ScreenshotSupport.showsGoalMode {
            GoalModeView()
        } else {
            WeeklyCheckSettingsView()
        }
    }

    var body: some View {
        NavigationStack {
            // Eigene Abschnitte zuerst (Ziele, Erinnerungen und Daten), das Abo danach (Urteil Astra 2, Punkt 9).
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                goalsSection
                exclusionsSection
                ideasSection
                remindersSection
                // Körper, Apple Health und Einheiten (Zeilen 159, 166, 168–171, 174 des Abgleichs).
                BodySettingsSection()
                UnitsSettingsSection()
                exportSection
                // Verschlüsselte Sicherung zum Wiederherstellen auf einem neuen iPhone (G-28).
                BackupSection()
                moreSection
            }
            .navigationTitle(T("tab.profile"))
            .navigationDestination(isPresented: $showSources) { SourcesMethodsView() }
            .navigationDestination(isPresented: $showProgram) { ProgramScreen() }
            .navigationDestination(isPresented: $showHealth) { HealthSettingsView() }
            .navigationDestination(isPresented: $showGoalScreen) { goalScreenshotDestination }
            .navigationDestination(isPresented: $showHelpCenter) { HelpCenterView() }
            .onAppear {
                if ScreenshotSupport.showsSources { showSources = true }
                if ScreenshotSupport.showsProgram { showProgram = true }
                if ScreenshotSupport.showsHealth { showHealth = true }
                if ScreenshotSupport.showsHelpCenter { showHelpCenter = true }
                if ScreenshotSupport.showsGoalEditor || ScreenshotSupport.showsGoalHistory
                    || ScreenshotSupport.showsWeekBudget || ScreenshotSupport.showsCheckSettings
                    || ScreenshotSupport.showsGoalMode { showGoalScreen = true }
            }
            .sheet(isPresented: $showHelp) {
                NavigationStack { HelpResourcesView() }
            }
        }
    }

    @ViewBuilder
    private var goalsSection: some View {
        if let plan = planStore.plan {
            Section {
                // Nach einer Zieländerung gilt der Hinweis weiter: im Schutzfall direkt über den Zielen (G-14).
                if Protection.showsSafetyNote(plan: plan) {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Protection(plan: plan).safetyTexts, id: \.self) { text in
                            Text(text).font(.footnote)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Button(T("safety.help")) { showHelp = true }
                            .font(.footnote.weight(.semibold))
                            .buttonStyle(.borderless)
                    }
                    .padding(.vertical, 4)
                }
                // Programm (Geführt, Kooperativ, Manuell) mit Zielen je Wochentag.
                NavigationLink {
                    ProgramScreen()
                } label: {
                    LabeledContent {
                        Text(plan.style.title)
                    } label: {
                        Label(T("program.title"), systemImage: "chart.bar.xaxis")
                    }
                }
                // Im kooperativen und manuellen Programm stehen die Ziele im Programm.
                if plan.style == .guided {
                    Stepper(value: Binding(
                        get: { plan.kcalTarget },
                        set: { planStore.plan?.kcalTarget = $0 }
                    ), in: 1500...6000, step: 50) {
                        LabeledContent(T("macro.kcal"), value: Units.energyText(plan.kcalTarget))
                    }
                    Stepper(value: Binding(
                        get: { plan.proteinTarget },
                        set: { planStore.plan?.proteinTarget = $0 }
                    ), in: 40...300, step: 5) {
                        LabeledContent(T("macro.protein"), value: "\(plan.proteinTarget.whole) g")
                    }
                }
                // Ziel, Budget, Abgleich und Verlauf: jede Zeile sagt, wozu sie da ist (roter Faden).
                NavigationLink {
                    GoalEditorView()
                } label: {
                    PurposeRow(title: T("gx.goal.title"), purpose: T("gx.goal.row"), systemImage: "scope",
                               value: T("gx.goal.rowValue", plan.targetWeight.oneDecimal,
                                        plan.weeklyGainKg.formatted(.number.precision(.fractionLength(0...2)))))
                }
                NavigationLink {
                    GoalModeView()
                } label: {
                    PurposeRow(title: T("g29.title"), purpose: T("g29.row"), systemImage: "lock",
                               value: GoalModeText.short(plan))
                }
                NavigationLink {
                    WeekBudgetView()
                } label: {
                    PurposeRow(title: T("gx.budget.title"), purpose: T("gx.budget.row"), systemImage: "calendar",
                               value: Protection.allowsBudgetShift(plan: plan)
                                   ? (plan.usesWeekShift ? T("gx.budget.rowShifted") : T("gx.budget.rowEven")) : nil)
                }
                NavigationLink {
                    WeeklyCheckSettingsView()
                } label: {
                    PurposeRow(title: T("gx.check.title"), purpose: T("gx.check.row"), systemImage: "arrow.triangle.2.circlepath")
                }
                NavigationLink {
                    GoalHistoryView()
                } label: {
                    PurposeRow(title: T("gx.history.title"), purpose: T("gx.history.row"), systemImage: "clock.arrow.circlepath")
                }
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                }
            } header: {
                Text(T("profile.goals"))
            } footer: {
                if Protection.showsSafetyNote(plan: plan) {
                    Text(T("protect.profile.footer"))
                }
            }
            // Im manuellen Programm gibt es keinen Trainingstag-Zuschlag: die Ziele stehen je Tag fest.
            if plan.style != .manual { trainingSection(plan) }
        }
    }

    /// Trainingstage mit eigenem Ziel (Vorbild MacroFactor). Ruhetage bleiben beim Grundziel.
    private func trainingSection(_ plan: GainPlan) -> some View {
        Section {
            WeekdayPicker(selected: Binding(
                get: { Set(plan.trainingWeekdays ?? []) },
                set: { days in
                    guard let current = planStore.plan else { return }
                    let result = TrainingBudget.settingWeekdays(Array(days), on: current)
                    planStore.plan = result.plan
                    if result.turnedOffShift { trainingNote = T("g29.exclusive.shiftOff") }
                }
            ))
            Stepper(value: Binding(
                get: { plan.trainingExtraKcal ?? 0 },
                set: { kcal in
                    guard let current = planStore.plan else { return }
                    let result = TrainingBudget.settingExtra(kcal, on: current)
                    planStore.plan = result.plan
                    if result.turnedOffShift { trainingNote = T("g29.exclusive.shiftOff") }
                }
            ), in: 0...600, step: 50) {
                LabeledContent(T("training.extra"), value: "+" + Units.energyText(plan.trainingExtraKcal ?? 0))
            }
            // Zuschlag und Umverteilung nie zugleich (G-29): sagen, was eben ausgeschaltet wurde oder gerade gilt.
            if let trainingNote {
                Label(trainingNote, systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if TrainingBudget.shiftActive(plan) && !(plan.trainingWeekdays ?? []).isEmpty {
                Label(T("g29.exclusive.shiftOn"), systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("training.title"))
        } footer: {
            let extra: Double = plan.trainingExtraKcal ?? 0
            let base: Double = plan.kcalTarget
            let active: Bool = !(plan.trainingWeekdays ?? []).isEmpty && extra > 0
            // Zuschlag oben drauf (G-29): kein anderer Tag bekommt deshalb weniger; Umverteilen ist ein eigener Regler.
            Text((active ? T("training.footer.on", (base + extra).whole, base.whole) : T("training.footer.off"))
                 + " " + T("g29.training.onTop"))
        }
    }

    /// Einmal wählen, gilt überall, wo GainPlate etwas vorschlägt (Wochenplan, Auffüll-Idee, Teller aufwerten).
    private var exclusionsSection: some View {
        Section {
            ForEach(FoodExclusion.allCases) { item in
                Toggle(item.title, isOn: Binding(
                    get: { FoodExclusion.decode(exclusionsRaw).contains(item) },
                    set: { on in
                        var chosen = FoodExclusion.decode(exclusionsRaw)
                        if on { chosen.insert(item) } else { chosen.remove(item) }
                        exclusionsRaw = FoodExclusion.encode(chosen)
                    }
                ))
            }
        } header: {
            Text(T("exclude.title"))
        } footer: {
            Text(T("exclude.footer"))
        }
    }

    /// Pause der Essens-Ideen auf „Heute“ (G-19): dort jederzeit über „…“ gesetzt, hier wieder aufgehoben.
    private var ideasSection: some View {
        Section {
            Toggle(T("ideas.profile.toggle"), isOn: Binding(
                get: { !ideasPaused },
                set: { ideasPaused = !$0 }
            ))
        } footer: {
            Text(T("ideas.profile.footer"))
        }
    }

    /// Daten nie einsperren: Export ist immer frei.
    private var exportSection: some View {
        Section {
            ExportOptions(meals: meals, weights: weights)
        } footer: {
            Text(T("export.footer"))
        }
    }

    /// Quellen und Methoden, Widgets, Siri (Funktionsvergleich BULKR): alles in einem Abschnitt der App.
    private var moreSection: some View {
        Group {
            Section {
                // Hilfe und Kontakt (Abgleich Nr. 198, 199): Karte der App, Artikel, Wunsch/Fehler, Einführung.
                NavigationLink {
                    HelpCenterView()
                } label: {
                    PurposeRow(title: T("help3.title"), purpose: T("help3.row"), systemImage: "questionmark.circle")
                }
                NavigationLink {
                    SourcesMethodsView()
                } label: {
                    Label(T("sources.title"), systemImage: "text.book.closed")
                }
            } header: {
                Text(T("profile.more"))
            } footer: {
                Text(T("sources.row.footer"))
            }
            Section {
                WidgetShowcase()
            } header: {
                Text(T("widgets.title"))
            }
            Section {
                ShortcutsInfo()
            } header: {
                Text(T("siri.title"))
            }
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.meals"), isOn: $mealReminders)
                .onChange(of: mealReminders) { _, on in
                    Task { await updateMealReminders(on) }
                }
            Toggle(T("profile.rem.weight"), isOn: $weightReminder)
                .onChange(of: weightReminder) { _, on in
                    Task { await updateWeightReminder(on) }
                }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
    }

    private func updateMealReminders(_ on: Bool) async {
        if !(await MealReminders.set(on, plan: planStore.plan)) { mealReminders = false }
    }

    private func updateWeightReminder(_ on: Bool) async {
        Reminders.cancel(["gain.weight"])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            weightReminder = false
            return
        }
        await MealReminders.scheduleWeight(plan: planStore.plan)
    }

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

/// Erinnerung an Mittag und Abend: im Profil schaltbar und (ohne Schutzfall) einmal nach der ersten Mahlzeit angeboten.
/// Die Texte kommen aus `Protection.reminderText`: in Schutzfällen ruhig, ohne „was dir noch fehlt“ (G-A18).
enum MealReminders {
    static let ids = ["gain.lunch", "gain.dinner"]
    static let weightID = "gain.weight"

    /// Gibt zurück, ob die Erinnerungen jetzt an sind (ohne Erlaubnis für Mitteilungen: aus).
    @discardableResult
    static func set(_ on: Bool, plan: GainPlan?) async -> Bool {
        Reminders.cancel(ids)
        guard on else { return false }
        guard await Reminders.requestPermission() else { return false }
        await Reminders.scheduleDaily(id: ids[0], hour: 13, minute: 0, title: "GainPlate",
                                      body: text(.lunch, plan: plan))
        await Reminders.scheduleDaily(id: ids[1], hour: 19, minute: 30, title: "GainPlate",
                                      body: text(.dinner, plan: plan))
        return true
    }

    static func scheduleWeight(plan: GainPlan?) async {
        await Reminders.scheduleWeekly(id: weightID, weekday: 2, hour: 8, title: "GainPlate",
                                       body: text(.weight, plan: plan))
    }

    /// Text je Zustand (G-31): Schutzfall und Pause ruhig, wenig Appetit sanft, sonst gewohnt. Gleiche Regel wie
    /// Widget, Uhr, Siri und Abzeichen (`CareRules`).
    static func text(_ reminder: Protection.Reminder, plan: GainPlan?) -> String {
        T(CareRules.reminderKey(reminder, state: CareState.current(plan: plan)))
    }

    /// Schon geplante Erinnerungen mit dem passenden Text neu planen (beim Start und wenn sich der Schutzfall ändert,
    /// z. B. nach einem neuen Fragebogen). Fragt nie neu nach Erlaubnis.
    static func refresh(plan: GainPlan?) async {
        guard await Reminders.isAuthorized() else { return }
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "gain.reminders.meals") { await set(true, plan: plan) }
        if defaults.bool(forKey: "gain.reminders.weight") {
            Reminders.cancel([weightID])
            await scheduleWeight(plan: plan)
        }
    }
}

/// Sieben Wochentage zum Antippen, Montag zuerst.
struct WeekdayPicker: View {
    @Environment(\.theme) private var theme
    @Binding var selected: Set<Int>

    /// Kalender-Wochentage (1 = Sonntag), in der Reihenfolge Montag bis Sonntag.
    private let order = [2, 3, 4, 5, 6, 7, 1]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(order, id: \.self) { day in
                let on = selected.contains(day)
                Button {
                    if on { selected.remove(day) } else { selected.insert(day) }
                    Haptics.tick()
                } label: {
                    Text(Calendar.current.veryShortWeekdaySymbols[day - 1])
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(on ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)), in: Circle())
                        .foregroundStyle(on ? AnyShapeStyle(Color.white) : AnyShapeStyle(theme.accent))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}
