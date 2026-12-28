import SwiftUI
import SwiftData
import PhotoCore

/// „Heute“ (Navigationskarte Fassung 3, B1, mit dem Urteil zur Karte): wie steht mein Tag?
/// Fester Kern: Tageskarte, die eine neutrale Eintrag-Zeile, höchstens EIN situativer nächster Schritt (Abgleich bereit,
/// heute wiegen oder die Frage nach gestern) und die letzten Mahlzeiten mit „Alle im Tagebuch“. Darunter nur, was in
/// „Übersicht anpassen“ an ist („Dein Tag“, „Oft gegessen“; Wochenplan, Gewohnheiten und Bilanz ab Werk aus).
/// Heute zeigt nur heute: frühere Tage und der Kalender liegen im Tagebuch (D-24), Woche und Bilanz auf „Meine Woche“
/// (D-4). Einziger farbiger Foto-Zugang ist der Mittelknopf der Menüleiste (Grundsatz 6); alles hier ist neutral.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query private var favorites: [FavoriteMeal]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    /// Bleibt für `RootView`; auf „Heute“ gibt es keine zweite Foto-Taste mehr (der Mittelknopf öffnet die Kamera).
    let onScan: () -> Void
    /// Bleibt für `RootView`; „Anders eintragen“ steht jetzt in der Eintrag-Zeile (D-25).
    let onQuickAdd: () -> Void

    @State private var showMyWeek = false
    @State private var showWeight = false
    /// Teil „Wochenplan“ (zuschaltbar) und Bildschirmfotos (`-showWeekPlan YES`). Stammplatz ist Plan › Mein Essen.
    @State private var showWeekPlan = false
    /// Nur für Bildschirmfotos (`-openCustomize YES`); Stammplatz ist App und Daten › Darstellung (`TodayCustomizeEntry`).
    @State private var showCustomize = false
    @AppStorage(TodayLayout.storageKey) private var layoutRaw = ""
    /// Paket P5: Kacheln auf „Heute“ (ab Werk aus).
    @AppStorage(TodayTileConfig.enabledKey) private var tilesOn = false
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    /// N6: Eine geänderte Gesundheits-Angabe rechnet den Abgleich sofort neu.
    @AppStorage(LoseHealthCheck.storageKey) private var healthAnswer = ""
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @AppStorage(ProgressDefaults.streaksKey) private var streaksShown = false
    // F5: zentrale Schutzprüfung und Werkseinstellungen V4.
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(ProtectionDefaults.weightReminderKey) private var weightReminder = ProtectionDefaults.weightReminder
    @AppStorage(ProtectionDefaults.balanceKey) private var balanceStored = ProtectionDefaults.balance
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false
    @AppStorage(TodayIdeas.skipDayKey) private var ideasSkippedDay = ""
    /// Geplante Mahlzeiten (nur lesen): Schritt 2 „Gegessen eintragen“; gebucht wird im Tagebuch.
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @State private var showHelp = false
    @State private var router = TabRouter.shared
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    /// „Gegessen eintragen“ für eine fällige Planposition: dasselbe Blatt wie im Tagebuch (`DiaryView.eat`), mit
    /// Tag, Platz, Planpositions-ID und vorbelegter Portion (V1/V2). Gebucht wird erst dort.
    @State private var eatTarget: DiaryView.AddTarget?

    private var layout: TodayLayout { TodayLayout.decode(layoutRaw) }

    /// Zentrale Schutzprüfung (Schritt 0): Schutzfall, wenig Appetit, zahlenarm, Pause, Sperre.
    private var gate: GateState {
        GateState(status: CareStatus(plan: planStore.plan, paused: checkSettings.isPaused(now: .now),
                                     goalLocked: !checkSettings.adjustsTarget),
                  fewNumbersChosen: fewNumbers, planLocked: planStore.plan?.isGoalLocked ?? false)
    }
    /// Heute zeigt immer heute (kein Blättern mehr, D-24).
    private var day: Date { Calendar.current.startOfDay(for: .now) }
    private var todayMeals: [Meal] { meals.on(day) }
    private var kcalTarget: Double { DayTargets.make(plan: planStore.plan, on: day).kcal }
    private var proteinTarget: Double { DayTargets.make(plan: planStore.plan, on: day).protein }
    private var streak: Int { Streaks.compute(dates: meals.map(\.date)).current }
    /// Profilname (34): nur für die Anrede, liegt nur auf diesem iPhone (`AD-NAME`).
    @AppStorage(ProfileName.storageKey) private var profileName = ""

    /// Für das Startbildschirm-Widget: immer der heutige Tag.
    private var widgetValues: GainWidgetValues {
        GainWidgetValues(todayMeals: meals.on(.now), kcalTarget: planStore.plan?.kcalTarget(on: .now) ?? 2500,
                          proteinTarget: planStore.plan?.proteinTarget(on: .now) ?? 120)
    }

    /// Ziele der nächsten sieben Tage nach Wochentag, fürs Widget nach Mitternacht.
    private var weekdayTargets: [Int: Double] {
        guard let plan = planStore.plan else { return [:] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var targets: [Int: Double] = [:]
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            targets[calendar.component(.weekday, from: day)] = plan.kcalTarget(on: day, calendar: calendar)
        }
        return targets
    }

    /// Eiweiß-Ziele der nächsten sieben Tage nach Wochentag (Programm mit eigenen Zielen je Tag).
    private var weekdayProteinTargets: [Int: Double] {
        guard let plan = planStore.plan else { return [:] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var targets: [Int: Double] = [:]
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            targets[calendar.component(.weekday, from: day)] = plan.proteinTarget(on: day, calendar: calendar)
        }
        return targets
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: GPSpace.section) {
                    VStack(alignment: .leading, spacing: GPSpace.tight) {
                        if !ProfileName.clean(profileName).isEmpty {
                            Text(T("dec5.name.greeting", ProfileName.clean(profileName)))
                                .font(GPText.title.font)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        PurposeHeader(text: T("casc3.today.purpose"))
                    }
                    // Abnehmen von selbst beendet (am Ziel oder an der Untergrenze): ruhige Meldung, keine Feier.
                    LoseEndedCard()
                    // Paket P9: eine Schutzregel hat etwas von selbst geändert (Zielgewicht, Definieren, Schutzfall).
                    SafetyNoticeCard()
                    TargetNoticeCard()
                    // Abnehmen: mehrere Tage unter der Untergrenze, ruhig und mit Hilfe (Auflage 6).
                    if let plan = planStore.plan,
                       LoseRules.showsUnderFloorHint(plan: plan, meals: meals, marks: DayCompleteness.load(),
                                                     currentKg: weights.first?.kg ?? plan.startWeight) {
                        UnderFloorHintCard(maintenanceKcal: GoalModes.maintenanceKcal(
                            plan: plan, currentKg: weights.first?.kg ?? plan.startWeight))
                    }
                    if router.showsNeutralNotice {
                        DeepLinkNoticeRow { router.showsNeutralNotice = false }
                    }
                    // F9: nach dem Einlesen einer Sicherung „Eingelesen: Tagebuch bis …“.
                    RestoreNoticeRow()
                    // Fester Kern: lässt sich nicht abschalten. Tageskarte nach der Schutzprüfung (V3).
                    TodayDayCard(dayMeals: todayMeals, plan: planStore.plan, day: day,
                                 onOpenWeek: { showMyWeek = true },
                                 display: ProtectionGate.display(.todayDayCard, gate),
                                 protection: gate.protection)
                    // Paket P5 (Nr. 25, 26): frei gestaltete Kacheln, ab Werk aus (`TodayTilesEditor`).
                    if tilesOn || P5Shots.tiles {
                        TodayTilesSection(meals: meals, todayMeals: todayMeals, weights: weights,
                                          plan: planStore.plan, gate: gate)
                            .id("p5tiles")
                    }
                    TodayQuickEntryBar(showsOther: true, inline: true)
                    lastEntryRow.id("lastEntry")
                    if let situation {
                        situationView(situation).id("situation")
                    }
                    // Zuschaltbare Teile (ab Werk aus) in der Reihenfolge aus „Heute anpassen“.
                    ForEach(shownSections) { section in
                        sectionView(section).id(section.rawValue)
                    }
                    MedicalDisclaimer()
                }
                .padding(.horizontal, GPSpace.outer)
                .padding(.top, GPSpace.tight)
                .padding(.bottom, GPSpace.section)
                // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
                .gpReadableWidth()
            }
            .navigationDestination(isPresented: $showMyWeek) { MyWeekView() }
            .navigationDestination(isPresented: $showWeekPlan) { PremiumLocked(feature: .weekPlan) { WeekPlanView() } }
            .sheet(isPresented: $showCustomize) {
                TodayCustomizeSheet()
                    .presentationDetents([.large])
            }
            .sheet(item: $eatTarget) { target in
                QuickAddView(day: target.day, slotID: target.slotID, planItemID: target.planItemID,
                             planDay: target.planDay, initialPortion: target.portion)
            }
            .sheet(isPresented: $showWeight) {
                WeightEntrySheet(initial: weights.first?.kg ?? planStore.plan?.startWeight ?? 70)
            }
            .sheet(isPresented: $showHelp) {
                NavigationStack { EDHelpPage().toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button(T("common.close")) { showHelp = false } }
                } }
            }
            .onChange(of: widgetValues, initial: true) { _, values in values.write(to: GainWidget.store) }
            .onChange(of: weekdayTargets, initial: true) { _, targets in GainWidget.writeWeekdayTargets(targets, to: GainWidget.store) }
            .onChange(of: weekdayProteinTargets, initial: true) { _, targets in
                GainWidget.writeWeekdayProteinTargets(targets, to: GainWidget.store)
            }
            .onAppear {
                applyScreenshotState()
                if let target = ScreenshotSupport.scrollTarget {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { reader.scrollTo(target, anchor: .top) }
                }
            }
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            // Paket P5 (Nr. 30): Wochenbericht beim Verlassen der App neu planen (nur, wenn eingeschaltet).
            .weeklyDigestRefresh(meals: meals, weights: weights, plan: planStore.plan)
        }
    }

    /// Nur Bildschirmfotos. Kurz warten, bis die Navigation steht; sofortiges Öffnen ließ Seiten leer.
    private func applyScreenshotState() {
        if ScreenshotSupport.showsWeekPlan {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { showWeekPlan = true }
        }
        if ScreenshotSupport.opensCustomize {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showCustomize = true }
        }
        if ScreenshotSupport.opensMyWeek {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showMyWeek = true }
        }
    }

    // MARK: Der eine situative nächste Schritt

    private var checkSettings: WeeklyCheckSettings { WeeklyCheckSettings.decode(checkSettingsData) }

    /// Abgleich bereit: fällig und mit Ergebnis (gleiche Rechnung wie auf „Fortschritt“). Nie im Schutzfall.
    private var checkReady: Bool {
        guard let plan = planStore.plan, Protection.allowsGoalSuggestion(plan: plan),
              FastLossRaiseNote.recent(plan: plan) == nil else { return false }
        let settings = checkSettings
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        let basis = ExpenditureSettings.decode(expSettingsData).weights(list)
        let incomplete = DayCompleteness.incompleteDays(DayCompleteness.load())
        let mealDates: [Date] = meals.map(\.date)
        let check = WeeklyCheck.evaluate(plan: plan, weights: basis, mealDates: mealDates,
                                         incompleteDays: incomplete, settings: settings,
                                         healthFlag: healthAnswer == LoseHealthCheck.applies,
                                         protectionKg: TargetPriority.weightKg(plan: plan, weights: list))
        let due = settings.isDue(lastHandled: weeklyHandled)
        return TodaySituation.checkReady(kind: check?.kind, isDue: due, plan: plan)
    }

    private var weighDue: Bool {
        let dates: [Date] = weights.map(\.date)
        return WeighDay.isDue(now: .now, weighIns: dates, settings: checkSettings, plan: planStore.plan)
    }

    /// Gestern-Frage: gleiche Regel wie `YesterdayCheckCard` (nie im Schutzfall, nur einmal).
    private var asksYesterday: Bool {
        guard let plan = planStore.plan else { return false }
        let list: [(date: Date, kcal: Double)] = meals.map { (date: $0.date, kcal: $0.kcal) }
        let day = DayCompleteness.dayToAsk(meals: list, target: { plan.kcalTarget(on: $0) },
                                           marks: DayCompleteness.load(),
                                           protected: Protection(plan: plan).isActive)
        return day != nil
    }

    /// Heute geplante Mahlzeit, deren Uhrzeit gekommen ist (B1 Schritt 2), auch ein Vorkommen einer wöchentlichen Reihe.
    /// Erledigte und entfallene Vorkommen zählen nicht.
    private var dueOccurrence: PlanOccurrence? {
        let mealIDs: Set<UUID> = Set(meals.map(\.id))
        let list: [PlanOccurrence] = DiaryPlanning.occurrences(on: day, items: planned, mealIDs: mealIDs)
        // Nur Bildschirmfotos (`-todaySituation plannedMeal`): die Uhrzeit spielt keine Rolle.
        let forced: Bool = ScreenshotSupport.todaySituation == .plannedMeal
        let soon: Date = forced ? Date.distantFuture : Date.now.addingTimeInterval(3600)
        return list.first { $0.state == .due && $0.time <= soon }
    }

    private var duePlanned: PlannedMeal? { dueOccurrence?.item }

    /// „Gegessen eintragen“ wie im Tagebuch (`DiaryView.eat`): Platz aus der Planung, Portion vorbelegt, wenn Werte da sind.
    private func eat(_ occurrence: PlanOccurrence) {
        let item: PlannedMeal = occurrence.item
        let slots: [MealSlotDef] = MealSlots.decode(slotsRaw)
        let slotID: String = MealSlots.resolvedID(slotID: item.slotID, date: item.date, in: slots)
        var target = DiaryView.AddTarget(day: occurrence.day, slotID: slotID, planItemID: item.id, planDay: occurrence.day)
        if item.hasValues {
            target.portion = PortionDraft(meal: item.values.makeMeal(at: occurrence.time))
        }
        eatTarget = target
    }

    /// Ideen heute an (nicht pausiert, nicht „Heute nichts vorschlagen“, nicht im Schutzfall).
    private var ideasAvailable: Bool {
        TodayIdeas.shows(paused: ideasPaused, skippedDay: ideasSkippedDay, protection: Protection(plan: planStore.plan))
    }

    /// Wiegetag nur, wenn die Wiegeerinnerung eingeschaltet ist (B1 Schritt 4) und der Schutz es erlaubt.
    private var weighStepDue: Bool {
        weightReminder && weighDue && ProtectionGate.shows(.weighStep, gate)
    }

    private var situationInputs: TodaySituation.Inputs {
        let state: GateState = gate
        var inputs = TodaySituation.Inputs()
        inputs.protection = state.protection
        inputs.plannedDue = duePlanned != nil
        inputs.askYesterday = asksYesterday && ProtectionGate.shows(.yesterdayQuestion, state)
        inputs.weighDue = weighStepDue
        inputs.nothingLogged = todayMeals.isEmpty
        inputs.ideasAvailable = ideasAvailable && ProtectionGate.shows(.ideas, state)
        inputs.ideaCardShown = shownSections.contains(.nextStep)
        inputs.numberFree = state.numberFree
        return inputs
    }

    private var situation: TodaySituation? {
        if let forced = ScreenshotSupport.todaySituation {
            return isAllowed(forced) ? forced : TodaySituation.pick(situationInputs)
        }
        return TodaySituation.pick(situationInputs)
    }

    /// Schutz geht auch beim Bildschirmfoto vor: im Schutzfall nur die Hilfe.
    private func isAllowed(_ situation: TodaySituation) -> Bool {
        let state: GateState = gate
        if state.protection { return situation == .help }
        switch situation {
        case .weeklyCheck: return false
        case .weighIn: return ProtectionGate.shows(.weighStep, state)
        case .yesterday: return ProtectionGate.shows(.yesterdayQuestion, state)
        case .idea: return ProtectionGate.shows(.ideas, state) && !state.numberFree
        case .help, .plannedMeal, .firstMeal: return true
        }
    }

    /// Zuschaltbare Teile, die erscheinen: an, vom Schutz erlaubt; die Bilanz nur mit eingeschaltetem Bilanz-Modul.
    private var shownSections: [TodayLayout.Section] {
        let balanceOn: Bool = ProtectionGate.balanceOn(stored: balanceStored, gate)
        return layout.shownSections(plan: planStore.plan).filter { $0 != .balance || balanceOn }
    }

    @ViewBuilder
    private func situationView(_ situation: TodaySituation) -> some View {
        switch situation {
        case .help:
            situationRow(icon: "heart.text.square", title: T("prot4.step.help"), detail: T("prot4.step.help.d")) {
                showHelp = true
            }
        case .plannedMeal:
            // „Gegessen eintragen“ öffnet dasselbe Blatt wie die Planzeile im Tagebuch (V2); „Entfällt“ bleibt dort.
            situationRow(icon: "calendar.badge.clock",
                         title: T("prot4.step.planned", duePlanned?.name ?? ""),
                         detail: T("own4.step.planned.d")) {
                if let occurrence = dueOccurrence {
                    eat(occurrence)
                } else {
                    TabRouter.shared.requestedTab = TabRouter.diaryTab
                }
            }
        case .firstMeal:
            situationRow(icon: "plus.circle", title: T("prot4.step.first"), detail: T("prot4.step.first.d")) {
                ShortcutRouter.shared.request = .quickAdd
            }
        case .idea:
            // Die Ideenkarte als Schritt (mit „Heute nichts vorschlagen“ gleich gewichtet, E-07).
            ideaCard
        case .weeklyCheck:
            EmptyView()
        case .weighIn:
            situationRow(icon: "scalemass", title: T("casc3.weigh.title"), detail: T("casc3.weigh.d")) {
                showWeight = true
            }
        case .yesterday:
            // G-A3: einmal ruhig fragen, ob gestern vollständig eingetragen ist.
            YesterdayCheckCard(meals: meals)
        }
    }

    /// Ruhige Zeile ohne Zahl und ohne Farbe; ein Tipp führt zum Stammplatz.
    private func situationRow(icon: String, title: String, detail: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            Haptics.tap()
        } label: {
            GPLinkRow(systemImage: icon, title: title, detail: detail)
                .gpCard(vertical: GPSpace.row)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Zuschaltbare Teile

    /// „Dein Tag“ (Ideen): als zuschaltbarer Teil oder als situativer Schritt 6, nie beides.
    private var ideaCard: some View {
        TodayNextStepCard(meals: todayMeals, kcalTarget: kcalTarget, proteinTarget: proteinTarget,
                          appetite: planStore.plan?.appetite,
                          // Serien sind offen (A 3) und erscheinen nicht.
                          streak: ProgressDefaults.showsStreak(enabled: streaksShown, plan: planStore.plan) ? streak : 0,
                          onScan: nil,
                          protection: Protection(plan: planStore.plan),
                          withinBudget: (planStore.plan?.currentPhase ?? .gain) != .gain)
    }

    @ViewBuilder
    private func sectionView(_ section: TodayLayout.Section) -> some View {
        switch section {
        case .meals:
            VStack(alignment: .leading, spacing: GPSpace.row) {
                mealsSection
                // Wasser mit einem Tipp (E-33): nur eingeschaltet, nie im Schutzfall, nie eine Aufforderung.
                WaterTodayRow()
            }
        case .nextStep:
            // Zahlenarm: die Karte nennt Restzahlen, darum nur ohne zahlenarme Ansicht (V3).
            if ProtectionGate.showsNumbers(.ideas, gate) {
                ideaCard
            }
        case .frequent:
            FrequentMealsRow(meals: meals, showsNumbers: Protection.showsQuickPickNumbers(plan: planStore.plan)
                             && ProtectionGate.showsNumbers(.entryHits, gate))
        case .weekPlan:
            weekPlanCard
        case .habits:
            HabitsCard(meals: meals, plan: planStore.plan)
        case .balance:
            // Nur mit eingeschaltetem Bilanz-Modul (`shownSections`), nie im Schutzfall.
            VStack(alignment: .leading, spacing: GPSpace.tight) {
                GPSectionTitle(T("layout.page.balance"))
                BalanceSummaryView(meals: meals, plan: planStore.plan)
                    .gpCard()
            }
        }
    }

    /// Zuschaltbarer Einstieg in den Wochenplan (Stammplatz Plan › Mein Essen). Neutral, ohne Farbe.
    private var weekPlanCard: some View {
        Button {
            showWeekPlan = true
        } label: {
            GPLinkRow(systemImage: "cart", title: T("week.card.title"), detail: T("week.card.body"))
                .gpCard(vertical: GPSpace.row)
        }
        .buttonStyle(.plain)
    }

    // MARK: Letzter Eintrag (Kern)

    /// „Mittag · Nudeln mit Hähnchen · Im Tagebuch prüfen“ → der Eintrag (`TB-EIN`). Ohne Eintrag heute keine Zeile;
    /// dann ist „Erste Mahlzeit eintragen“ der situative Schritt.
    @ViewBuilder private var lastEntryRow: some View {
        if let last = todayMeals.max(by: { $0.date < $1.date }) {
            NavigationLink {
                MealDetailView(meal: last)
            } label: {
                HStack(spacing: GPSpace.row) {
                    Image(systemName: "checkmark.circle")
                        .foregroundStyle(Color.surfaceSecondary)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(MealSlot(date: last.date).title + " · " + last.name)
                            .font(GPText.section.font)
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                        Text(T("prot4.last.check")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: PremiumMetrics.tapTarget)
                .gpCard(vertical: GPSpace.row)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Mahlzeiten heute (zuschaltbar)

    /// Die letzten drei Mahlzeiten von heute; alles Weitere im Tagebuch (Stammplatz zum Prüfen und Berichtigen).
    private var mealsSection: some View {
        let shown = TodayMealsPreview.latest(todayMeals, date: { $0.date })
        // Kein Zähler im Titel (D-30).
        let firstID: UUID? = shown.first?.id
        return VStack(alignment: .leading, spacing: GPSpace.tight) {
            GPSectionTitle(T("today.meals"))
            if todayMeals.isEmpty {
                EmptyStateView(systemImage: "fork.knife", title: T("today.empty.title"), message: T("casc3.today.empty"))
                    .gpCard()
            } else {
                // Gruppierte Liste (Etappe 2): eine ruhige Fläche, Zeilen mit Trennlinien statt einzelner Karten.
                VStack(spacing: 0) {
                ForEach(shown) { meal in
                    if meal.id != firstID { GroupedDivider() }
                    NavigationLink {
                        MealDetailView(meal: meal)
                    } label: {
                        MealRow(meal: meal)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            repeatMeal(meal, in: context)
                        } label: {
                            Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                        }
                        favoriteButton(for: meal, favorites: favorites, in: context)
                        Button(role: .destructive) {
                            EntryService(context: context).removeMealWithoutSave(meal)
                        } label: {
                            Label(T("common.delete"), systemImage: "trash")
                        }
                    }
                }
                GroupedDivider()
                allInDiaryButton(hidden: TodayMealsPreview.hiddenCount(total: todayMeals.count))
                }
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
            }
        }
    }

    /// Weiter: „Alle im Tagebuch“ wechselt auf den Reiter Tagebuch (heutiger Tag).
    private func allInDiaryButton(hidden: Int) -> some View {
        Button {
            TabRouter.shared.requestedTab = TabRouter.diaryTab
            Haptics.tap()
        } label: {
            HStack(spacing: GPSpace.tight) {
                Text(hidden > 0 ? T("casc3.meals.allMore", hidden) : T("casc3.meals.all"))
                    .font(GPText.body.font)
                Spacer(minLength: GPSpace.tight)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, GPSpace.outer)
            .padding(.vertical, GPSpace.row)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Tageszeit einer Mahlzeit, aus der Uhrzeit (kein Extra-Tipper beim Eintragen).
enum MealSlot: CaseIterable {
    case breakfast, lunch, afternoon, dinner, late

    init(date: Date, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 4..<11: self = .breakfast
        case 11..<15: self = .lunch
        case 15..<18: self = .afternoon
        case 18..<22: self = .dinner
        default: self = .late
        }
    }

    var title: String {
        switch self {
        case .breakfast: return T("slot.breakfast")
        case .lunch: return T("slot.lunch")
        case .afternoon: return T("slot.afternoon")
        case .dinner: return T("slot.dinner")
        case .late: return T("slot.late")
        }
    }
}

extension View {
    /// Gleiche Mahlzeit noch einmal eintragen, mit heutiger Uhrzeit (Messlatte B1.3).
    @MainActor
    func repeatMeal(_ meal: Meal, in context: ModelContext) {
        // Herkunft, Spanne und Bestätigung wandern mit (`Meal.repeated`): eine wiederholte Schätzung bleibt eine Schätzung.
        EntryService(context: context).repeatMeal(meal)
        Haptics.success()
    }
}

/// Zeile einer Mahlzeit in der gruppierten Liste (Etappe 2): Bild links, Name, Uhrzeit und Herkunft in der Mitte,
/// gezählter Wert rechts. Ohne eigene Karte; die Fläche gibt die Liste.
struct MealRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let meal: Meal

    var body: some View {
        // Große Schrift: Werte unter den Namen statt daneben, sonst bricht der Name Silbe für Silbe um.
        let stacked: Bool = typeSize >= .xxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: GPSpace.tight)) : AnyLayout(HStackLayout(spacing: GPSpace.row))
        layout {
            HStack(spacing: GPSpace.row) {
                MealThumb(data: meal.photo, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.name).font(GPText.body.font)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(meal.date.formatted(date: .omitted, time: .shortened))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    OriginLabel(meal: meal)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            VStack(alignment: stacked ? .leading : .trailing, spacing: 2) {
                KcalValue(meal: meal, emphasized: true)
                ProteinValue(meal: meal)
            }
        }
        .padding(.horizontal, GPSpace.outer)
        .padding(.vertical, GPSpace.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Eigene Fläche, damit die Vorschau des Kontextmenüs nicht durchsichtig ist (gleiche Farbe wie die Liste).
        .background(Color.cardBackground)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Vorschaubild einer Mahlzeit: derselbe Ausschnitt wie im Ergebnis. Ohne Foto eine neutrale Fläche (kein Orange).
struct MealThumb: View {
    let data: Data?
    var size: CGFloat = 54

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    Color(uiColor: .tertiarySystemFill)
                    Image(systemName: "fork.knife").foregroundStyle(Color.surfaceSecondary)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
    }
}
