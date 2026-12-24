import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Reiter „Plan“ (vorher „Profil“; Navigationskarte Fassung 3, Teil B5 und F Schritt 1): „Wohin will ich, und was esse
/// ich dafür?“. Oben der Kopf „Mein Ziel“ (Zielgewicht, Tempo, voraussichtliches Datum, Zustand) mit der einen
/// Hauptaktion „Ziel und Tempo ändern“, die Tagesziele der Woche als Säulen und „Heute essen“ aus dem Wochenplan.
/// Darunter die Gruppen „Mein Ziel“ und „Mein Essen“. Alles rund um die App liegt hinter der beschrifteten Taste
/// „App und Daten“ oben rechts. Im Schutzfall steht die Hilfe als erste Karte.
struct PlanScreen: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""
    @AppStorage(PlanSetup.Keys.effort) private var effort = 0
    @AppStorage(PlanSetup.Keys.cheap) private var cheapOnly = false
    @AppStorage(PlanSetup.Keys.same) private var sameEveryDay = false
    @AppStorage(PlanSetup.Keys.seed) private var seed = 0
    @AppStorage("gain.week.swaps") private var swapsRaw = ""
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var showHelp = false
    @State private var showAppData = false
    /// Unterseite aus dem Kopf oder einer Zeile (ein Ziel je Seite, `SettingsDestination`).
    @State private var target: SettingsRoute?

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                List {
                    if let plan = planStore.plan {
                        if Protection.showsSafetyNote(plan: plan) {
                            // Schutzfall (Gegenlesen Aufgaben-2, Abschnitt 3 und Rang 5): ein Kopf mit einer Begründung
                            // und einer Hilfeaktion, ohne Abzeichen („Zunehmen“) und ohne zweite Hilfetaste.
                            protectedHeadSection(plan)
                        } else {
                            headSection(plan)
                        }
                        if Protection.allowsFoodSuggestions(plan: plan) { todayFoodSection(plan) }
                        goalGroup(plan)
                        foodGroup
                    } else {
                        Section {
                            Text(T("plan3.screen.noPlan")).foregroundStyle(Color.surfaceSecondary)
                        }
                        foodGroup
                    }
                    // Nur Test-Fassung: zur nahen Fassung wechseln (`TestSurfaceSwitch`).
                    if DepthTestLog.isAvailable && !NewSurface.released {
                        Section { TestSurfaceSwitch() }
                    }
                }
                // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
                .gpReadableWidth(groupedBackground: true)
                .onAppear {
                    // `-scrollTo food|goals` (Bild 23d: Gruppe „Mein Ziel“ mit „Tagesziele“ im Schutzfall).
                    guard let id = ScreenshotSupport.scrollTarget, id == "food" || id == "goals" else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(id, anchor: .top) }
                }
            }
            // Links und Zeilen neutral; Orange nur an der einen Hauptaktion des Kopfs (Etappe 2).
            .tint(Color.primary)
            .navigationTitle(T("tab.profile"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    // Beschriftet statt eines Personen-Symbols (Altweg D-9).
                    // Sichtbar beschriftet (Urteil Aufgaben-1, B5/D-9): ein `Label` zeigt in der Leiste nur das Symbol.
                    Button {
                        showAppData = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "gearshape")
                            Text(T("plan3.data.title"))
                        }
                        .font(GPText.section.font)
                    }
                    .accessibilityLabel(T("plan3.data.title"))
                    .accessibilityHint(T("plan3.data.purpose"))
                }
            }
            .navigationDestination(isPresented: $showAppData) { AppDataScreen() }
            .navigationDestination(item: $target) { route in
                SettingsDestination(page: route.page, anchor: route.anchor)
            }
            .sheet(isPresented: $showHelp) {
                NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
            }
            .onAppear(perform: openForScreenshot)
            // Direktlink auf eine Seite unter Plan (F5), schon von der Schutzprüfung freigegeben.
            // (`TabRouter` ist beobachtbar; der Wechsel kommt auch nach einem Kaltstart an.)
            .onChange(of: TabRouter.shared.requestedSettings, initial: true) { _, route in
                guard let route else { return }
                TabRouter.shared.requestedSettings = nil
                target = route
            }
        }
    }

    private func open(_ page: SettingsPage, anchor: String? = nil) {
        target = SettingsRoute(page: page, anchor: anchor)
    }

    /// Nur Bildschirmfotos: gleich eine Unterseite öffnen (Startargumente in `ScreenshotSupport`).
    private func openForScreenshot() {
        if ScreenshotSupport.opensAppData {
            showAppData = true
        } else if let route = ScreenshotSupport.planRoute {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { target = route }
        }
    }

    // MARK: Schutzfall

    /// Im Schutzfall der Kopf als erste Karte (Grundsatz 7 der Karte): „Mein Ziel“ ohne Zielrichtung, eine Begründung
    /// in Worten und die eine Hilfeaktion. Danach direkt die Gruppen mit den verfügbaren Planfunktionen.
    private func protectedHeadSection(_ plan: GainPlan) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan3.goal.group")).font(GPText.section.font)
                Text(PlanProtectionText.reason(Protection(plan: plan)))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    showHelp = true
                } label: {
                    Text(T("prot4.plan.help")).frame(maxWidth: .infinity)
                }
                .surfacePrimaryButton()
            }
            .padding(.vertical, 6)
        }
    }

    // MARK: Kopf „Mein Ziel“

    private var checkSettings: WeeklyCheckSettings { WeeklyCheckSettings.decode(checkSettingsData) }

    /// Zentrale Schutzprüfung (F5) für den Kopf.
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    /// Zustand des Kopfs (B5): je Zustand eine Hauptaktion.
    private func headState(_ plan: GainPlan) -> PlanHeadState {
        PlanHeadState.make(protection: Protection(plan: plan).isActive, paused: checkSettings.isPaused(now: .now),
                           locked: plan.isGoalLocked, maintaining: plan.isMaintaining,
                           defining: plan.isDefining && ProtectionGate.shows(.defineMode, gate),
                           losing: plan.isLosing)
    }

    /// Hauptaktion des Kopfs je Zustand: zunehmen/halten „Ziel ändern“, Pause „Pause beenden“, gesperrt
    /// „Sperre ansehen“, Schutzfall „Hilfe und Unterstützung“.
    private func mainAction(_ plan: GainPlan) -> some View {
        let head: PlanHeadState = headState(plan)
        return Button {
            switch head {
            case .protection: showHelp = true
            case .paused: endPause()
            case .locked, .defining: open(.goalMode)
            case .gaining, .maintaining, .losing: open(.goalEditor)
            }
        } label: {
            Text(T(head.actionKey)).frame(maxWidth: .infinity)
        }
        .surfacePrimaryButton()
    }

    /// „Pause beenden“: der Wochen-Abgleich prüft wieder; sonst ändert sich nichts.
    private func endPause() {
        var settings = checkSettings
        settings.pausedUntil = nil
        checkSettingsData = settings.encoded
        Haptics.success()
    }

    private func headSection(_ plan: GainPlan) -> some View {
        let state: String = GoalModeText.short(plan) ?? T(plan.goal.buildsMuscle ? "all1.head.state.build" : "plan3.head.state.gain")
        // D92: Tempo mit der gewählten Einheit („0,3 kg“ oder „0,66 lb“); beim Halten nur das Zeichen.
        let pace: String = plan.isMaintaining ? Units.massSymbol : PlanRevealUnits.paceText(plan.weeklyGainKg)
        // Richtung im Text: „+0,3“ beim Aufbau, „−0,4“ beim Abnehmen, „±0“ beim Halten.
        let paceKey: String = plan.isLosing || plan.isDefining ? "all1.head.paceValue.lose"
            : plan.isMaintaining ? "all1.head.paceValue.hold" : "plan3.head.paceValue"
        let shownPace: String = plan.isDefining ? PlanRevealUnits.paceText(abs(plan.checkedPacePerWeek)) : pace
        // Kein Fälligkeitsgefühl im Schutzfall: dort ohne Datum; zahlenarm ohne Datum (V3, Prognose).
        let showsDate: Bool = ProtectionGate.showsNumbers(.forecast, gate) && (plan.currentPhase == .gain || plan.isLosing) && plan.weeksToGoal > 0
        let numbers: Bool = PlanPreviewRows.headShowsNumbers(gate)
        let wordsKey: String = PlanPreviewRows.headWordsKey(state: gate, maintaining: plan.isMaintaining,
                                                            defining: plan.isDefining, losing: plan.isLosing)
        let date: String = plan.goalDate.formatted(.dateTime.month(.wide).year())
        let recomp: Bool = RecompGoal.isActive(plan)
        return Section {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("plan3.goal.group")).font(GPText.section.font)
                    Spacer(minLength: 8)
                    GPTag(text: state)
                }
                // Körperumbau (ohne Schutzfall): die Zeile zum Ziel, Eiweiß zuerst.
                if recomp {
                    Text(T("recomp.line")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if numbers {
                    HStack(alignment: .top, spacing: 12) {
                        if recomp { headValue(T("macro.protein"), "\(plan.proteinTarget(on: .now).whole) g") }
                        headValue(T("plan3.head.target"), Units.massText(plan.targetWeight))
                        headValue(T("plan3.head.pace"), T(paceKey, shownPace))
                        if showsDate { headValue(T("plan3.head.date"), date) }
                    }
                } else {
                    // Zahlenarm (V3): Ziel in Worten; im Schutzfall ohne Trend und ohne Wertung (`PlanPreviewRows`).
                    Text(T(wordsKey))
                        .font(GPText.body.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
                mainAction(plan)
            }
            .padding(.vertical, 6)
            if numbers { weekBars(plan) }
        }
    }

    private func headValue(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            Text(value)
                .font(GPText.section.font)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Tagesziele dieser Woche als Säulen Mo–So; Trainingstage dunkler. Weiter: „So sieht deine Woche jetzt aus“.
    private func weekBars(_ plan: GainPlan) -> some View {
        let week = WeekBudget.week(of: .now, plan: plan)
        let days: [(date: Date, kcal: Double)] = week.days
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("plan3.head.week")).font(GPText.section.font)
            Chart {
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    let training: Bool = plan.isTrainingDay(day.date)
                    BarMark(x: .value("Tag", day.date, unit: .day), y: .value("kcal", day.kcal))
                        .foregroundStyle(GPNutrient.kcal.color.opacity(training ? 0.85 : 0.35))
                        .cornerRadius(4)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                }
            }
            .chartYAxis(.hidden)
            .frame(height: 90)
            .accessibilityLabel(T("plan3.head.week.a11y", week.total.whole))
            // Nur, wenn diese Woche wirklich dunklere Säulen hat (im Programm je Wochentag gibt es keinen Zuschlag).
            if days.contains(where: { plan.isTrainingDay($0.date) }) {
                Text(T("plan3.head.week.training")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            Button {
                open(.dailyTargets)
            } label: {
                Label(T("plan3.head.week.link"), systemImage: "arrow.right")
                    .font(GPText.section.font)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }

    // MARK: Heute essen

    /// „Heute essen“ aus dem Wochenplan (nie im Schutzfall: dort schlägt GainPlate kein Essen vor).
    private func todayFoodSection(_ plan: GainPlan) -> some View {
        let setup = PlanSetup(effort: effort, cheapOnly: cheapOnly, sameEveryDay: sameEveryDay, seed: seed)
        let base = WeekPlan.make(kcalTarget: plan.kcalTarget, appetite: plan.appetite, setup: setup, losing: plan.isLosing)
        let swaps: [String: String] = WeekPlan.swaps(from: swapsRaw, weekKey: base.key)
        let week = WeekPlan.make(kcalTarget: plan.kcalTarget, appetite: plan.appetite, swaps: swaps,
                                 targetOn: { (date: Date) -> Double in plan.kcalTarget(on: date) }, setup: setup,
                                 losing: plan.isLosing)
        let index: Int? = week.dayIndex(of: .now)
        let dishes: [PlanDish] = index.map { week.days[$0].dishes } ?? []
        return Section {
            if dishes.isEmpty {
                Text(T("plan3.today.none")).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
            } else {
                ForEach(dishes) { dish in
                    LabeledContent(PlanText.slotTitle(dish.slot)) {
                        Text(PlanText.dishName(dish.id))
                            .multilineTextAlignment(.trailing)
                    }
                    .font(GPText.body.font)
                }
            }
            Button {
                open(.weekPlan)
            } label: {
                Label(T("plan3.today.link"), systemImage: "arrow.right")
                    .font(GPText.section.font)
            }
            .buttonStyle(.borderless)
        } header: {
            Text(T("plan3.today.title"))
        } footer: {
            Text(T("plan3.today.footer"))
        }
    }

    // MARK: Gruppen

    /// Zeile einer Gruppe: Titel, Zweck-Zeile, rechts der Stand.
    private func row(_ page: SettingsPage, value: String? = nil, title: String? = nil, purpose: String? = nil) -> some View {
        Button {
            open(page)
        } label: {
            HStack {
                PurposeRow(title: title ?? page.title, purpose: purpose ?? page.purpose, systemImage: page.symbol, value: value)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func goalGroup(_ plan: GainPlan) -> some View {
        // Vorschauzeile wie die Zielseite gefiltert (V3): ohne Zahlen im Schutzfall und zahlenarm.
        let goalValue: String? = PlanPreviewRows.goalValue(targetKg: plan.targetWeight, weeklyGainKg: plan.displayPace,
                                                           state: gate)
        let trainingDays: Int = (plan.trainingWeekdays ?? []).count
        let trainingValue: String? = trainingText(plan, days: trainingDays)
        return Section {
            row(.goalEditor, value: goalValue)
            row(.dailyTargets, value: plan.style.title)
            row(.training, value: trainingValue)
            row(.goalMode, value: GoalModeText.short(plan))
            row(.goalHistory)
            // Keine Zahl als Ankündigung (Urteil zur Karte): der Inhalt wird benannt.
            row(.goalFine)
        } header: {
            Text(T("plan3.goal.group"))
                .id("goals")
        } footer: {
            Text(T("plan3.goal.group.d"))
        }
    }

    /// Stand der Trainingstage für die Zeile; im manuellen Programm keiner (dort gibt es keinen Zuschlag).
    private func trainingText(_ plan: GainPlan, days: Int) -> String? {
        if plan.style == .manual { return nil }
        let extra: Double = plan.trainingExtraKcal ?? 0
        if days == 0 || extra <= 0 { return T("plan3.goal.training.off") }
        if days == 1 { return T("plan3.goal.training.one") }
        return T("plan3.goal.training.value", days)
    }

    private var foodGroup: some View {
        let excluded: Int = FoodExclusion.decode(exclusionsRaw).count
        return Section {
            // Reihenfolge laut B5 „Mein Essen“.
            row(.weekPlan)
            row(.recipes)
            row(.shopping)
            // F7/F8: „Feste Mahlzeiten · einmal oder jede Woche“ (`PL-FEST`, Aufgabe d erster Weg).
            row(.fixedMeals)
            // Pflege eigener Speisen unter Plan (`PL-EIG`); beim Eintragen nur Auswahl.
            row(.myFoods)
            // Inhalt nennen statt zählen (D-30): kein „3 ausgeschlossen“ in der Zeile.
            row(.exclusions, value: excluded > 0 ? T("prot4.food.excludedOn") : nil)
            row(.foodFine)
        } header: {
            Text(T("plan3.food.group"))
                .id("food")
        } footer: {
            Text(T("plan3.food.group.d"))
        }
    }
}

extension ScreenshotSupport {
    /// `-settingsSearch Körperfett`: „App und Daten“ ist offen, die Suche mit diesem Begriff gefüllt (Bild 10c).
    nonisolated static var settingsSearch: String? { UserDefaults.standard.string(forKey: "settingsSearch") }
    /// `-showAppData YES`: „App und Daten“ gleich offen (Bild 10b).
    nonisolated static var showsAppData: Bool { UserDefaults.standard.bool(forKey: "showAppData") }
    /// Unterseite von „App und Daten“ für Bilder: `-showBackup` (9f), `-showHealth` (7h), `-showSources` (6b),
    /// `-showHelpCenter` (8g).
    nonisolated static var appDataPage: SettingsPage? {
        let d = UserDefaults.standard
        if d.bool(forKey: "showBackup") || d.string(forKey: "shotRestore") != nil { return .backup }
        if d.bool(forKey: "showHealth") { return .health }
        if d.bool(forKey: "showSources") { return .sources }
        if d.bool(forKey: "showHelpCenter") { return .helpCenter }
        // Bilder 15e, 15f: `-adPage profileName|logSettings`.
        if let page = appDataPageArgument { return page }
        return nil
    }
    nonisolated static var opensAppData: Bool {
        showsAppData || appDataPage != nil || settingsSearch != nil
    }
    /// Unterseite von „Plan“ für Bilder: Ziel und Tempo (7i), Zielverlauf (7i), Wochenbudget und Abgleich (7j, in
    /// „Feineinstellungen zum Ziel“), Halten und Sperre (9j), Programm (6c/6d), Wochenplan (3e, 3f, 3k–3m),
    /// `-showGoalFine` (10d), `-showExclusions` (10f), `-showMyFoods` (10g).
    nonisolated static var planRoute: SettingsRoute? {
        let d = UserDefaults.standard
        if d.bool(forKey: "showGoal") { return SettingsRoute(page: .goalEditor) }
        if d.bool(forKey: "showGoalHistory") { return SettingsRoute(page: .goalHistory) }
        if d.bool(forKey: "showBudget") { return SettingsRoute(page: .goalFine, anchor: "budget") }
        if d.bool(forKey: "showCheckSettings") { return SettingsRoute(page: .goalFine, anchor: "check") }
        if d.bool(forKey: "showGoalFine") { return SettingsRoute(page: .goalFine) }
        if d.bool(forKey: "showGoalMode") { return SettingsRoute(page: .goalMode) }
        if d.bool(forKey: "showProgram") { return SettingsRoute(page: .program) }
        if d.bool(forKey: "showWeekPlan") {
            // `-weekTab 1|2`: Einkauf oder Rezepte (gleiche Zahlen wie in `WeekPlanView`).
            let tab: Int = d.integer(forKey: "weekTab")
            let page: SettingsPage = tab == 1 ? .shopping : (tab == 2 ? .recipes : .weekPlan)
            return SettingsRoute(page: page)
        }
        if d.bool(forKey: "showExclusions") { return SettingsRoute(page: .exclusions) }
        if d.bool(forKey: "showMyFoods") {
            // `-ownFilter dishes|favorites` (Bilder 14f, 14g): Filter in `PL-EIG`.
            return SettingsRoute(page: .myFoods, anchor: d.string(forKey: "ownFilter"))
        }
        if d.bool(forKey: "showFixedMeals") { return SettingsRoute(page: .fixedMeals) }
        if d.bool(forKey: "showTargets") { return SettingsRoute(page: .dailyTargets, anchor: d.string(forKey: "targetsFocus")) }
        if d.bool(forKey: "showGoalHistoryFilter") {
            return SettingsRoute(page: .goalHistory, anchor: d.string(forKey: "historyFilter"))
        }
        // Bilder 15b–15d: `-planPage <Seite> -planAnchor <Abschnitt>`.
        if let route = planPageRoute { return route }
        return nil
    }
}

/// Erinnerung an Mittag und Abend: im Profil schaltbar und (ohne Schutzfall) einmal nach der ersten Mahlzeit angeboten.
/// Die Texte kommen aus `Protection.reminderText`: in Schutzfällen ruhig, ohne „was dir noch fehlt“ (G-A18).
enum MealReminders {
    static let ids = ["gain.lunch", "gain.dinner"]
    static let weightID = "gain.weight"
    /// Einzelne Termine nach einer Pause: so viele Tage Essens-Erinnerungen und Wiege-Termine, bis die App wieder offen
    /// war (zusammen unter Apples Grenze von 64 geplanten Mitteilungen).
    static let afterPauseDays = 14
    static let afterPauseMealIDs: [String] = (0..<(afterPauseDays * 2)).map { "gain.afterPause.meal.\($0)" }
    static let afterPauseWeightIDs: [String] = (0..<2).map { "gain.afterPause.weight.\($0)" }

    /// Mittag und Abend der ersten Tage nach dem Pausen-Ende (abwechselnd, in Tagesreihenfolge).
    static func afterPauseDates(from end: Date, minutes: [Int], calendar: Calendar = .current) -> [Date] {
        let first: Date = calendar.startOfDay(for: end)
        var out: [Date] = []
        for day in 0..<afterPauseDays {
            guard let date = calendar.date(byAdding: .day, value: day, to: first) else { continue }
            for value in minutes.prefix(2) {
                if let at = calendar.date(bySettingHour: value / 60, minute: value % 60, second: 0, of: date), at >= end {
                    out.append(at)
                } else {
                    out.append(.distantPast)
                }
            }
        }
        // Termine vor dem Pausen-Ende entfallen; die Plätze bleiben, damit Mittag und Abend zu ihren Texten passen.
        return out
    }

    /// Die nächsten zwei Wiege-Termine ab dem Pausen-Ende.
    static func afterPauseWeighDates(from end: Date, calendar: Calendar = .current) -> [Date] {
        var out: [Date] = []
        var search: Date = end
        let parts = DateComponents(hour: ReminderTimes.weighHour(), minute: 0, weekday: ReminderTimes.weighDay())
        while out.count < afterPauseWeightIDs.count,
              let next = calendar.nextDate(after: search, matching: parts, matchingPolicy: .nextTime) {
            out.append(next)
            search = next
        }
        return out
    }

    /// Gibt zurück, ob die Erinnerungen jetzt an sind (ohne Erlaubnis für Mitteilungen: aus).
    @discardableResult
    static func set(_ on: Bool, plan: GainPlan?) async -> Bool {
        Reminders.cancel(ids + afterPauseMealIDs)
        guard on else { return false }
        guard await Reminders.requestPermission() else { return false }
        // Pause (G-A20): die Wahl bleibt an. Bis zum Ende der Pause kommt nichts; danach kommen die Erinnerungen von
        // selbst wieder, auch wenn die App nicht geöffnet wird (einzelne Termine ab dem Pausen-Ende, beim nächsten
        // Öffnen ersetzt durch die täglichen).
        if let end = ReminderTimes.pausedUntil(), end > .now {
            for (index, date) in afterPauseDates(from: end, minutes: [ReminderTimes.lunch(), ReminderTimes.dinner()]).enumerated() {
                await Reminders.scheduleOnce(id: afterPauseMealIDs[index], at: date, title: AppName.display,
                                             body: text(index % 2 == 0 ? .lunch : .dinner, plan: plan))
            }
            return true
        }
        let lunch = ReminderTimes.parts(ReminderTimes.lunch())
        let dinner = ReminderTimes.parts(ReminderTimes.dinner())
        await Reminders.scheduleDaily(id: ids[0], hour: lunch.hour, minute: lunch.minute, title: AppName.display,
                                      body: text(.lunch, plan: plan))
        await Reminders.scheduleDaily(id: ids[1], hour: dinner.hour, minute: dinner.minute, title: AppName.display,
                                      body: text(.dinner, plan: plan))
        return true
    }

    static func scheduleWeight(plan: GainPlan?) async {
        Reminders.cancel([weightID] + afterPauseWeightIDs)
        if let end = ReminderTimes.pausedUntil(), end > .now {
            for (index, date) in afterPauseWeighDates(from: end).enumerated() {
                await Reminders.scheduleOnce(id: afterPauseWeightIDs[index], at: date, title: AppName.display,
                                             body: text(.weight, plan: plan))
            }
            return
        }
        await Reminders.scheduleWeekly(id: weightID, weekday: ReminderTimes.weighDay(), hour: ReminderTimes.weighHour(),
                                       title: AppName.display, body: text(.weight, plan: plan))
    }

    /// Text je Zustand (G-31): Schutzfall und Pause ruhig, wenig Appetit sanft, sonst gewohnt. Gleiche Regel wie
    /// Widget, Uhr, Siri und Abzeichen (`CareRules`).
    static func text(_ reminder: Protection.Reminder, plan: GainPlan?) -> String {
        T(CareRules.reminderKey(reminder, state: CareState.current(plan: plan)))
    }

    /// Schon geplante Erinnerungen mit dem passenden Text neu planen (beim Start und wenn sich der Schutzfall ändert,
    /// z. B. nach einem neuen Fragebogen). Fragt nie neu nach Erlaubnis.
    /// Seit F5 über die zentrale Schutzprüfung: Wiege-Erinnerungen wirken im Schutzfall nicht (die Wahl bleibt
    /// gespeichert und gilt nach dem Schutzende wieder); Essens-Erinnerungen nur, wenn ausdrücklich gewählt, dann neutral.
    static func refresh(plan: GainPlan?) async {
        guard await Reminders.isAuthorized() else { return }
        let defaults = UserDefaults.standard
        let gate: GateState = GateState.current(plan: plan, defaults: defaults)
        let meals: Bool = defaults.bool(forKey: ProtectionDefaults.mealRemindersKey)
        if ProtectionGate.mealReminderActive(stored: meals, gate) { await set(true, plan: plan) }
        Reminders.cancel([weightID] + afterPauseWeightIDs)
        let weight: Bool = defaults.bool(forKey: ProtectionDefaults.weightReminderKey)
        if ProtectionGate.weighReminderActive(stored: weight, gate) {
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
                        .font(GPText.section.font)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(on ? Color.primary : Color(uiColor: .tertiarySystemFill), in: Circle())
                        .foregroundStyle(on ? Color(uiColor: .systemBackground) : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}
