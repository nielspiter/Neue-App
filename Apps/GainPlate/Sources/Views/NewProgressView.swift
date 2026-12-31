import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Schlanke „Fortschritt“-Seite der neuen Oberfläche (Paket P12): Gewicht mit Kurve und Zielmonat, Kalorien der Woche,
/// Serie und, nur wenn es heute einen gibt, der Wochen-Vorschlag des lernenden Verbrauchs. Aussehen nur über
/// `SurfaceStyle.current`. Die alte Seite (`ProgressScreen`) bleibt für Fassung 1 bestehen.
/// Schutzfall und zahlenarme Ansicht: keine Gewichtszahlen, keine Kurve, keine Kalorien-Balken (`ProtectionGate`);
/// dort steht die ruhige Gewichtskarte der alten Seite (`WeightHeaderCard`).
struct NewProgressView: View {
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 40 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big40: CGFloat = 40
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    /// N6: Eine geänderte Gesundheits-Angabe rechnet den Abgleich sofort neu.
    @AppStorage(LoseHealthCheck.storageKey) private var healthAnswer = ""
    /// GP-0336: löst das Neuzeichnen aus, wenn der Vorschau-Schalter „Fünf Messstreifen“ umgelegt wird.
    @AppStorage(Z2PreviewFlags.measureStripsKey) private var previewMeasureStrips = false
    /// GP-0004: Diagrammhöhen wachsen mit der Schrift (Achsenbeschriftung bleibt ganz sichtbar).
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showWeight = false
    @State private var showWeightLog = false
    /// GP-0060 (D230): Seite „Was der BMI sagt“, nur Stufe 2 und nie im Schutzfall.
    @State private var showBmiExplain = false
    /// D63: 0 = diese Woche, 1 = letzte, 2 und 3 = vor 2 und 3 Wochen.
    @State private var weeksBack: Int = 0
    @State private var weightRange: NewProgressSummary.WeightRange = .quarter
    /// GP-0351 (Vorschau): Ziel und „Alle Zahlen“ ohne Sollbereich; der Wert löst das Neuzeichnen aus.
    @AppStorage(Z2PreviewFlags.progressGoalKey) private var previewProgressGoal = false
    /// GP-0355 Stufe 3: Archiv-Schalter „Bisherige Fortschritt-Seite“ und „Training“ (ab Werk aus); lösen das Neuzeichnen aus.
    @AppStorage(Z2Archive.Item.progressPage.key) private var archiveProgressPage = false
    @AppStorage(Z2Archive.Item.training.key) private var archiveTraining = false
    /// GP-0356: Fortschritt in der Reihenfolge aus Video 10 (Testversion 139) nur noch über das Archiv.
    @AppStorage(Z2Archive.Item.progressTen.key) private var archiveProgressTen = false

    /// „Gestaltung zum Testen“ (`LookVariant`), nur in Testfassungen.
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookVariant) }

    private var style: SurfaceStyle { SurfaceStyle.current }

    /// GP-0370: Wochen-Abgleich aufgeklappt.
    @State private var showsCheck = false
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    private var summary: NewProgressSummary {
        NewProgressSummary.make(plan: planStore.plan, weights: weights, meals: meals, gate: gate,
                                checkSettings: WeeklyCheckSettings.decode(checkSettingsData),
                                expenditure: ExpenditureSettings.decode(expSettingsData),
                                weeklyHandled: weeklyHandled,
                                incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()),
                                weeksBack: weeksBack, dayTargets: dayTargetBook,
                                healthFlag: healthAnswer == LoseHealthCheck.applies)
    }

    /// GP-0350: Tagesziel je Tag (`Z2DayTargets`), nur für die neue Zählung (neue Oberfläche, Stufe 2); sonst wie bisher.
    private var dayTargetBook: Z2DayTargets.Book? {
        Z2OneCount.mode() != nil ? Z2DayTargets.load() : nil
    }

    /// GP-0350: Tagesziel eines Tages für den Monat, wie es an dem Tag galt.
    private func monthTarget(_ day: Date, book: Z2DayTargets.Book?) -> Double {
        guard let book, let plan = planStore.plan else { return DayTargets.make(plan: planStore.plan, on: day).kcal }
        return Z2DayTargets.target(on: day, plan: plan, book: book, rangeOn: Z2TargetRange.isOn())
    }

    var body: some View {
        let data: NewProgressSummary = summary
        NavigationStack {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Z2PageTitle(T("tab.progress"))
                        .padding(.bottom, -style.spacing.s)
                    // GP-0355 Stufe 3 (Video 10.12., H25–H30): ab Werk Ziel → Verlauf Gewicht → Verlauf Kalorien. Die
                    // bisherige Seite (alle Karten darunter, bis „Alle Zahlen“) kommt über Archiv → „Bisherige
                    // Fortschritt-Seite“ zurück; der Text darunter ist bewusst nicht eingerückt (unverändert).
                    if tenOn {
                        tenContent(data)
                    } else {
                    // GP-0300: Ziel und Sollbereich oben (nur mit Schalter, bis Niels die Grenzen bestätigt).
                    // GP-0343 (H5): Zähler und Schnitt aus der bewerteten Woche (wie Kalender und Wochenbericht).
                    if data.showsWeekNumbers, let range = targetRange {
                        let rated: Z2ProgressBoard.RatedWeek = ratedWeek(data, range: range)
                        Z2GoalRangeSummaryCard(range: range, approaching: Z2ProgressBoard.approaching(
                                                   thisWeek: rated.average,
                                                   lastWeek: lastWeekAverage(), range: range))
                    } else if data.showsWeekNumbers, let goal = targetGoal(data) {
                        // GP-0351 (Vorschau, Punkt 5c): Ziel mit Tagesziel, wenn der Sollbereich aus ist.
                        Z2TargetGoalSummaryCard(summary: goal)
                    }
                    let strips: Bool = measureStripsOn(data)
                    if strips {
                        // GP-0336 (Vorschau „Fünf Messstreifen“): eine Karte statt Wegkarte, Bilanz und BMI-Karte
                        // (Veränderungen nach Zeitraum bleiben, weil die Streifen nur „seit dem Start“ zeigen).
                        measureStripsCard(data).id(Z2StoreShots.stripsScrollID)
                    }
                    if data.showsWeightNumbers {
                        // GP-0295 (Soll-Video, Paket 5): Gewichtsweg Start → jetzt → Ziel als Strecke, vor der Kurve.
                        if !strips, Z2ProgressBoard.isOn(), let journey = Z2ProgressBoard.journey(
                            startKg: planStore.plan?.startWeight, currentKg: data.currentKg, goalKg: data.goalKg,
                            progress: data.goalProgress) {
                            // GP-0324: Vorschau „Gewichtsstrecke“ (Satz B) statt der bisherigen Wegkarte.
                            if Z2PreviewFlags.weightStrip() {
                                Z2WeightStripCard(journey: journey)
                            } else {
                                Z2WeightJourneyCard(journey: journey)
                            }
                        }
                        weightCard(data)
                        let changes = data.changes()
                        if !changes.isEmpty { changesCard(changes) }
                        let energy = energyChanges()
                        if !energy.isEmpty {
                            // GP-0324: Leisten um die Mitte gehören zum Aussehen „Tiefgrün und Salbei“ (GP-0297).
                            Group {
                                if Z2Look.current() == .deepGreen { Z2EnergyChangesCard(changes: energy) } else { energyCard(energy) }
                            }
                            .id("energy")
                        }
                        // GP-0295: Energiebilanz Ø zugeführt gegen geschätzten Verbrauch.
                        if !strips, Z2ProgressBoard.isOn(), data.showsWeekNumbers, let balance = Z2ProgressBoard.balance(
                            averageIntake: weekAverage(data), expenditure: currentExpenditure()) {
                            Z2EnergyBalanceCard(balance: balance)
                        }
                    } else {
                        // Schutzfall und zahlenarm: die ruhige Karte der alten Seite, ohne Zahl und ohne Kurve.
                        WeightHeaderCard()
                    }
                    // GP-0182 (Masterplan Nr. 1, E14): Soll und Ist mit schraffiertem Abstand, nur Stufe 2 und mit Prognose-Zahlen.
                    if Z2PlanCourse.isOn(), let course = Z2PlanCourse.model(
                        plan: planStore.plan, weights: weights.map { (date: $0.date, kg: $0.kg) },
                        showsNumbers: data.showsWeightNumbers && ProtectionGate.showsNumbers(.forecast, gate), now: .now) {
                        Z2PlanCourseCard(model: course)
                    } else if Z2PlanCourse.isOn(), let missing = Z2PlanCourseWaiting.missing(
                        plan: planStore.plan, weights: weights.map { (date: $0.date, kg: $0.kg) },
                        showsNumbers: data.showsWeightNumbers && ProtectionGate.showsNumbers(.forecast, gate)) {
                        // GP-0188: leerer Zustand statt nichts, bis zwei Wiegungen seit dem Start da sind.
                        Z2PlanCourseWaitingCard(missing: missing)
                    }
                    // GP-0180: Training eintragen hier statt im Plus-Blatt (Masterplan Nr. 1, E13), nur Stufe 2.
                    // GP-0355 (H30): Bewegung bleibt vorerst außen vor; die Karte nur mit Archiv-Schalter „Training“.
                    if archiveTraining, Z2TrainingEntry.shows(on: Z2TrainingEntry.isOn(), gate: gate) {
                        Z2TrainingEntryCard(showsKcal: ExerciseRules.showsKcal(gate))
                    }
                    // GP-0295: Tageskalorien Soll gegen Ist als Leisten je Tag (Stufe 2), sonst die bisherige Wochenkarte.
                    if data.showsWeekCard {
                        if data.showsWeekNumbers, let range = targetRange {
                            // GP-0300: Tageskalorien mit Sollband, danach Kalorien im Monat in acht Stufen.
                            // GP-0343 (H5): Leisten je Tag mit derselben Wertung; der Kalender mit denselben Regeln.
                            Z2KcalBandWeekCard(week: data.week, range: range, rated: ratedWeek(data, range: range))
                            Z2MonthLevelsCard(days: Z2ProgressBoard.monthDays(
                                // GP-0350: dieselbe gerundete Zahl je Tag wie Karte und Woche.
                                month: .now, eatenByDay: Z2ProgressBoard.shownByDay(meals),
                                range: range, today: .now, neutralToday: Z2TargetRange.neutralToday(),
                                history: Z2RangeHistory.load(),
                                // GP-0349: Tag mit Tagesziel über dem Bereich neutral wie die Karte, Schutztage nie.
                                // GP-0350: jeder Tag gegen sein damaliges Tagesziel.
                                targetOn: { [book = dayTargetBook] in monthTarget($0, book: book) },
                                protectionDays: Z2OneCount.protectionDays(),
                                incomplete: DayCompleteness.incompleteDays(DayCompleteness.load())), month: .now)
                                .id(Z2StoreShots.monthScrollID)
                        } else if Z2ProgressBoard.isOn(), data.showsWeekNumbers {
                            // GP-0349: „im Tagesziel“ nur nach `Z2ProgressBoard.targetWeek` (wie Wochenbericht, Ringe).
                            Z2KcalWeekCard(week: data.week, isBudget: Z2OneCount.isBudget(planStore.plan),
                                           counted: targetWeek(data))
                        } else {
                            weekCard(data)
                        }
                    }
                    if !strips, let bmi = data.bmi {
                        if Z2ProgressBoard.isOn() {
                            Z2BmiScaleCard(bmi: bmi, onExplain: Z2BmiExplain.isAvailable(gate: gate) ? { showBmiExplain = true } : nil)
                        } else {
                            bmiCard(bmi)
                        }
                    }
                    // Fortschrittsfotos wie im Leitbild (D29), nie im Schutzfall; Fotos bleiben nur auf dem iPhone.
                    if ProtectionGate.shows(.bodyPhotos, gate) { ProgressPhotosCard() }
                    // GP-0171: Körperwerte (Taille, Körperfett) mit Weg zum Bereich „Körper“, nur Stufe 2.
                    if Z2BodyValues.isOn() { Z2BodyValuesCard(gate: gate).id(Z2StoreShots.bodyScrollID) }
                    if SurfaceStyle.isStage2() {
                        // Stufe 2 (D196): Tage mit Einträgen statt Serie, ohne Kauf und ohne Zurückholen.
                        if let days = data.recentEntryDays { daysWithEntriesCard(days) }
                    } else if NewProgressSummary.showsStreaks, let days = data.streak {
                        streakCard(days)
                    }
                    // GP-0040 (D211): ruhiger Wochenrückblick, nur Stufe 2, nur am Wochenende, ohne Mitteilung.
                    if WeekReview.isAvailable(), WeekReview.shows(now: .now) || ScreenshotSupport.showsWeekReviewAnyDay {
                        WeekReviewCard(content: WeekReview.content(
                            meals: meals, weights: weights.map { (date: $0.date, kg: $0.kg) }, plan: planStore.plan,
                            state: gate,
                            // GP-0352: neue Zählung: dieselben gezählten Tage wie Wochenkarte und Wochenbericht.
                            mode: Z2OneCount.mode(), targetRange: targetRange, history: Z2RangeHistory.load(),
                            dayTargets: dayTargetBook,
                            incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()),
                            protectionDays: Z2OneCount.protectionDays(), now: .now))
                    }
                    if data.hasSuggestion { WeeklyCheckCard() }
                    // GP-0183 (Masterplan Nr. 1, E15): Zähler bis zum ersten Wochen-Abgleich, nur Stufe 2.
                    if Z2FirstCheck.isOn(), let first = Z2FirstCheck.state(
                        hasPlan: planStore.plan != nil, weighIns: weights.map(\.date), alreadyHandled: weeklyHandled > 0,
                        numberFree: gate.numberFree, now: .now) {
                        Z2FirstCheckCard(state: first)
                    }
                    // GP-0173: weitere Auswertungen der alten Seite (Verbrauch, Alltag, Rückblick, Weg), nur Stufe 2.
                    if Z2MoreAreas.isOn() { Z2MoreAreasCard(gate: gate) }
                    // GP-0300: am Ende alle Zahlen als Tabelle.
                    if data.showsWeekNumbers, data.showsWeightNumbers, let range = targetRange {
                        Z2AllNumbersCard(rows: allNumbers(data, range: range))
                    } else if data.showsWeekNumbers, data.showsWeightNumbers, let goal = targetGoal(data) {
                        // GP-0351 (Vorschau, Punkt 5e): „Alle Zahlen“ mit dem Tagesziel, wenn der Sollbereich aus ist.
                        Z2AllNumbersCard(rows: targetNumbers(data, goal: goal))
                    }
                    } // Ende der bisherigen Seite (Archiv „Bisherige Fortschritt-Seite“).
                }
                .padding(.horizontal, style.pageMargin)
                .padding(.vertical, style.spacing.m)
                // Die letzte Zeile steht am Ende über dem Auslauf.
                .padding(.bottom, style.spacing.xl)
                .gpReadableWidth()
            }
            .background(style.background.color)
            .z2BottomFade()
            .surfaceStatusBarCover()
            .toolbar(.hidden, for: .navigationBar)
            .progressDestinations()
            .onAppear {
                // D72: nur Bildschirmfotos (`-scrollTo energy`): Karte „Änderungen im Energieverbrauch“ ins Bild holen.
                // GP-0261: ebenso `-scrollTo body` für die Körperwerte-Karte (Store-Bild 7).
                if let target = Z2StoreShots.progressScrollID(ScreenshotSupport.scrollTarget) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { proxy.scrollTo(target, anchor: .top) }
                }
            }
            }
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: weights.last?.kg ?? planStore.plan?.startWeight ?? 70)
        }
        // D128: nur Bildschirmfotos (`-showWeighIns YES`): „Alle Wiegungen“ gleich offen.
        .task {
            if ScreenshotSupport.showsWeighIns { showWeightLog = true }
            if summary.bmi != nil, Z2BmiExplain.opensAtStart(gate: gate) { showBmiExplain = true }
            // D137: nur Bildschirmfotos (`-shotNewWeight YES`): Gewicht-eintragen-Blatt gleich offen.
            if UserDefaults.standard.bool(forKey: "shotNewWeight") { showWeight = true }
        }
        .sheet(isPresented: $showWeightLog) {
            NavigationStack { WeightLogView() }
        }
        .sheet(isPresented: $showBmiExplain) {
            if let bmi = summary.bmi, Z2BmiExplain.isAvailable(gate: gate) { Z2BmiExplainView(bmi: bmi) }
        }
    }

    // MARK: GP-0355 Stufe 3: Fortschritt ab Werk (Video 10.12., H25–H30)

    /// Neue Reihenfolge an (neue Oberfläche, Stufe 2, Archiv-Schalter „Bisherige Fortschritt-Seite“ aus).
    private var tenOn: Bool {
        _ = archiveProgressPage
        return Z2ProgressTen.isOn()
    }

    /// H25: 1) Ziel, 2) Verlauf Gewicht (mit Veränderungen und BMI), 3) Verlauf Kalorien (mit Schnitt und Energiebilanz),
    /// dann Fortschrittsfotos. Im Schutzfall und zahlenarm die ruhige Karte ohne Zahl, keine Kurven.
    /// GP-0356 (Auswahl des Inhabers 13.12., Punkt 5): ab Werk die Auswahl (`auswahlContent`); die Seite aus Video 10
    /// (`videoTenContent`) nur noch mit dem Archiv-Schalter „Fortschritt aus Video 10“.
    @ViewBuilder
    private func tenContent(_ data: NewProgressSummary) -> some View {
        if archiveProgressTen {
            videoTenContent(data)
        } else {
            auswahlContent(data)
        }
    }

    @ViewBuilder
    private func videoTenContent(_ data: NewProgressSummary) -> some View {
        let forecast: Bool = data.showsWeightNumbers && ProtectionGate.showsNumbers(.forecast, gate)
        if data.showsWeightNumbers {
            // 1) Ziel: wie weit noch (H27: der Weg ist groß, das aktuelle Gewicht ein Haltepunkt).
            if let goal = Z2ProgressTen.goal(from: Z2ProgressBoard.journey(
                startKg: planStore.plan?.startWeight, currentKg: data.currentKg, goalKg: data.goalKg,
                progress: data.goalProgress)) {
                Z2GoalWayCard(goal: goal, month: forecast ? data.targetMonth : nil)
            }
            // 2) Verlauf Gewicht.
            Z2WeightTenCard(data: data, plan: planStore.plan, showsForecast: forecast,
                            onAdd: { showWeight = true }, onLog: { showWeightLog = true },
                            nextWeighLine: nextWeighText)
            let changes = data.changes()
            if !changes.isEmpty { changesCard(changes) }
            if let bmi = data.bmi {
                Z2BmiScaleCard(bmi: bmi, onExplain: Z2BmiExplain.isAvailable(gate: gate) ? { showBmiExplain = true } : nil)
            }
        } else {
            // Schutzfall und zahlenarm: die ruhige Karte der alten Seite, ohne Zahl und ohne Kurve.
            WeightHeaderCard()
        }
        // 3) Verlauf Kalorien.
        if data.showsWeekNumbers {
            let byDay: [Date: Double] = Z2ProgressBoard.shownByDay(meals)
            let excluded: Set<String> = Z2OneCount.excludedDays()
            Z2CaloriesTenCard(byDay: byDay, excluded: excluded,
                              firstDate: Z2ProgressTen.firstDate(weights: Array(byDay.keys), planStart: planStore.plan?.startDate),
                              baseline: Z2ProgressTen.baseline(records: GoalHistory.load(), plan: planStore.plan))
            Z2EnergyOverviewCard(weeks: Z2ProgressTen.weekBalances(byDay: byDay, excluded: excluded, mid: expenditureMid()),
                                 changes: energyChanges())
                .id("energy")
        } else if data.showsWeekCard {
            // Zahlenarm: nur, an welchen Tagen etwas eingetragen ist (wie bisher).
            weekCard(data)
        }
        // Fortschrittsfotos (H29: Gewicht und Foto zusammen; ein Foto lässt sich auch beim Wiegen anhängen), nie im
        // Schutzfall; die Fotos bleiben auf dem iPhone und gehen nie zur Auswertung.
        if ProtectionGate.shows(.bodyPhotos, gate) { ProgressPhotosCard() }
        if data.hasSuggestion { WeeklyCheckCard() }
        // H30: Training nur mit Archiv-Schalter.
        if archiveTraining, Z2TrainingEntry.shows(on: Z2TrainingEntry.isOn(), gate: gate) {
            Z2TrainingEntryCard(showsKcal: ExerciseRules.showsKcal(gate))
        }
    }

    // MARK: GP-0356 Fortschritt nach der Auswahl vom 13.12.

    /// GP-0376: Woche in Tellern, Gewicht mit Weg zum Ziel, drei Wochen Kalorien auf einem Maßstab, die Woche im Schnitt mit
    /// BMI, dann Fortschrittsfotos, am Ende „Alle Zahlen“. Säulen, Monatsfelder und Messstreifen zeigten dieselben Tage noch
    /// dreimal; sie stehen nur noch auf der bisherigen Seite (Archiv). Der Zielbereich steht im Band und in „Alle Zahlen“,
    /// geändert wird er unter Profil und auf „Heute“. Schutzfall und zahlenarm: wie bisher ohne Zahlen und ohne Kurven.
    @ViewBuilder
    private func auswahlContent(_ data: NewProgressSummary) -> some View {
        // GP-0375: zuerst die Woche in Tellern, dann das Gewicht. Neue Gestaltung: Das Gewicht führt, die Woche folgt leiser.
        if !isBold { weekPlates(data) }
        if data.showsWeightNumbers {
            Z2WeightHeadline(data: data, changeKg: changeSinceStart(data), plan: planStore.plan,
                             showsForecast: ProtectionGate.showsNumbers(.forecast, gate), isLead: isBold,
                             mealPhoto: isBold ? newestMealPhoto : nil,
                             onAdd: { showWeight = true })
                .padding(.bottom, style.spacing.m)
        }
        if isBold { weekPlates(data) }
        if data.showsWeekNumbers, let range = targetRange {
            let days: [Z2ProgressBoard.MonthDay] = plateDays(range)
            if days.contains(where: { $0.position != nil }) {
                Z2DaysInBand(days: days, range: range)
                    .id(Z2StoreShots.monthScrollID)
                    .padding(.bottom, style.spacing.m)
            }
        } else if data.showsWeekNumbers, let goal = targetGoal(data) {
            Z2TargetGoalSummaryCard(summary: goal)
        }
        // Ohne Zielbereich bleibt die Wochenkarte, zahlenarm die ruhige Karte mit Tagen statt Zahlen.
        if data.showsWeekCard, !(data.showsWeekNumbers && targetRange != nil) {
            if data.showsWeekNumbers {
                Z2KcalWeekCard(week: data.week, isBudget: Z2OneCount.isBudget(planStore.plan), counted: targetWeek(data))
            } else {
                weekCard(data)
            }
        }
        if data.showsWeightNumbers {
            let eaten: Double? = stripAverage(data)
            let balance: Z2ProgressBoard.Balance? = stripBalance(data)
            if Z2WeekAverageRows.hasContent(eaten: eaten, balance: balance, bmi: data.bmi) {
                let parts: [Z2WeekPlate.Part] = weekParts(data, average: eaten)
                Z2WeekAverageRows(eaten: eaten, balance: balance, goal: targetRange?.goal, bmi: data.bmi, parts: parts,
                                  plate: Z2WeekPlate.plate(parts, goal: targetRange?.high ?? stripTarget(data) ?? eaten ?? 0,
                                                           low: targetRange?.low, high: targetRange?.high),
                                  photos: weekPhotos(parts), range: targetRange,
                                  showsBalance: targetRange == nil && targetGoal(data) == nil,
                                  onExplainBmi: Z2BmiExplain.isAvailable(gate: gate) ? { showBmiExplain = true } : nil)
                    .id(Z2StoreShots.stripsScrollID)
                    .padding(.bottom, style.spacing.m)
            }
        } else {
            // Schutzfall und zahlenarm: die ruhige Karte der alten Seite, ohne Zahl und ohne Kurve.
            WeightHeaderCard()
        }
        if ProtectionGate.shows(.bodyPhotos, gate) { ProgressPhotosCard() }
        if data.hasSuggestion { WeeklyCheckCard() }
        // GP-0370 (P4): ohne Vorschlag eine Zeile mit dem nächsten Termin; Antippen zeigt den Abgleich.
        if !data.hasSuggestion, planStore.plan != nil, ProtectionGate.showsNumbers(.weeklyCheck, gate) {
            if showsCheck { WeeklyCheckCard() } else { Z2WeeklyCheckLine { Z2Motion.change { showsCheck = true } } }
        }
        if archiveTraining && Z2TrainingEntry.shows(on: Z2TrainingEntry.isOn(), gate: gate) {
            Z2TrainingEntryCard(showsKcal: ExerciseRules.showsKcal(gate))
        }
        // Alle Wiegungen, Zeiträume und geplanter Weg (Video 10, H26) bleiben erreichbar, zugeklappt.
        if data.showsWeightNumbers {
            Z2Fold(title: T("gp355c.weight.title")) {
                Z2WeightTenCard(data: data, plan: planStore.plan,
                                showsForecast: data.showsWeightNumbers && ProtectionGate.showsNumbers(.forecast, gate),
                                onAdd: { showWeight = true }, onLog: { showWeightLog = true },
                                nextWeighLine: nextWeighText, isEmbedded: true)
            }
            .padding(.horizontal, style.spacing.m)
            .background(style.card.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
        }
        // Am Ende alle Zahlen (Statistik bleibt).
        if data.showsWeekNumbers, data.showsWeightNumbers, let range = targetRange {
            Z2AllNumbersCard(rows: allNumbers(data, range: range))
        } else if data.showsWeekNumbers, data.showsWeightNumbers, let goal = targetGoal(data) {
            Z2AllNumbersCard(rows: targetNumbers(data, goal: goal))
        }
        // GP-0370 (P4): Verbrauch, Alltag (Wasser, Schritte), Rückblick und Abzeichen hatten hier keinen Weg mehr; die
        // Bezahlseite verspricht die Auswertungen.
        if Z2MoreAreas.isOn() { Z2MoreAreasCard(gate: gate).id(Z2StoreShots.areasScrollID) }
    }

    // MARK: GP-0375 Tage als Teller

    @ViewBuilder
    private func weekPlates(_ data: NewProgressSummary) -> some View {
        if data.showsWeekNumbers, let range = targetRange {
            let days: [Z2ProgressBoard.MonthDay] = plateDays(range)
            let week: [Z2ProgressBoard.MonthDay] = days.filter { isThisWeek($0.date) }
            let count: (inside: Int, rated: Int) = Z2ProgressBoard.monthSummary(week)
            Z2WeekPlates(days: plateDates(week, range: range, fillsWeek: true), inside: count.inside, rated: count.rated, isQuiet: isBold)
                .padding(.bottom, style.spacing.m)
        }
    }

    /// Das jüngste Foto einer Mahlzeit, klein gerechnet wie auf den Tellern.
    private var newestMealPhoto: UIImage? {
        // Nur die letzten zwei Wochen: Alte Fotos müssen dafür nicht gelesen werden.
        let now: Date = .now
        let since: Date = now.addingTimeInterval(-14 * 86_400)
        let recent: [Meal] = meals.filter { $0.date >= since && $0.date <= now }.sorted { $0.date > $1.date }
        let newest: Meal? = recent.first { $0.photo != nil }
        return newest.flatMap { Z2PlateImages.image(id: $0.id, data: $0.photo) }
    }

    private var plateCalendar: Calendar { Z2CalendarZoom.calendar() }

    private func isThisWeek(_ day: Date) -> Bool {
        Z2ProgressBoard.calendarWeek(weeksAgo: 0, today: .now, calendar: plateCalendar)?.contains(day) ?? false
    }

    /// Diese Kalenderwoche bis heute und die zwei davor, gewertet wie „Kalorien im Monat“.
    private func plateDays(_ range: Z2TargetRange.Range) -> [Z2ProgressBoard.MonthDay] {
        let cal: Calendar = plateCalendar
        guard let first = Z2ProgressBoard.calendarWeek(weeksAgo: 2, today: .now, calendar: cal),
              let last = Z2ProgressBoard.calendarWeek(weeksAgo: 0, today: .now, calendar: cal) else { return [] }
        return Z2ProgressBoard.days(in: DateInterval(start: first.start, end: last.end), eatenByDay: Z2ProgressBoard.shownByDay(meals),
                                    range: range, today: .now, neutralToday: Z2TargetRange.neutralToday(),
                                    history: Z2RangeHistory.load(),
                                    targetOn: { [book = dayTargetBook] in monthTarget($0, book: book) },
                                    protectionDays: Z2OneCount.protectionDays(),
                                    incomplete: DayCompleteness.incompleteDays(DayCompleteness.load()), calendar: cal)
    }

    /// `fillsWeek`: kommende Tage der Woche als leere Teller dazu.
    private func plateDates(_ days: [Z2ProgressBoard.MonthDay], range: Z2TargetRange.Range, fillsWeek: Bool = false) -> [Z2PlateDate] {
        guard let first = days.first?.date, let last = days.last?.date else { return [] }
        let cal: Calendar = plateCalendar
        let end: Date = cal.date(byAdding: .day, value: 1, to: last) ?? last
        let byDay: [Date: [Meal]] = Dictionary(grouping: meals.filter { $0.date >= first && $0.date < end }) { cal.startOfDay(for: $0.date) }
        let history: [Z2RangeHistory.Entry] = Z2RangeHistory.load()
        var out: [Z2PlateDate] = days.map { day in
            let isToday: Bool = cal.isDateInToday(day.date)
            let mark: Z2DayMark = Z2DayMark.make(meals: byDay[cal.startOfDay(for: day.date)] ?? [],
                                                 level: Z2MonthLevelsCard.level(day.position),
                                                 range: Z2RangeHistory.pastRange(on: day.date, in: history) ?? range,
                                                 target: planStore.plan?.kcalTarget ?? 0)
            return Z2PlateDate(date: day.date, mark: mark, isFuture: false, isToday: isToday, spoken: plateSpoken(day, mark: mark, isToday: isToday))
        }
        guard fillsWeek else { return out }
        var next: Date = end
        while out.count < 7 {
            out.append(Z2PlateDate(date: next, mark: nil, isFuture: true, isToday: false, spoken: ""))
            guard let after = cal.date(byAdding: .day, value: 1, to: next) else { break }
            next = after
        }
        return out
    }

    private func plateSpoken(_ day: Z2ProgressBoard.MonthDay, mark: Z2DayMark, isToday: Bool) -> String {
        let name: String = day.date.shown(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale))
        guard let eaten = day.eaten else { return name + ", " + T("gp300.progress.cell.none") }
        guard let key = mark.wordKey(isToday: isToday) else { return name + ", " + Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(eaten)) }
        return name + ", " + Z2Units.sentence("gp300.progress.cell.a11y", Z2Balance.energy(eaten), T(key))
    }

    /// Gerechneter Verbrauch (Mitte der Spanne) zu einem Zeitpunkt, wie für „Änderungen im Energieverbrauch“.
    private func expenditureMid() -> (Date) -> Double? {
        let logged = IntakeDay.make(meals: meals, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        let intake = NewProgressSummary.showsEnergySample ? NewProgressSummary.energySampleIntake(logged) : logged
        let basis = ExpenditureSettings.decode(expSettingsData)
            .filter(intake: intake, weights: weights.map { (date: $0.date, kg: $0.kg) })
        return { date in Expenditure.fromData(intake: basis.intake, weights: basis.weights, now: date).estimate?.mid }
    }

    // MARK: Gewicht

    private func weightCard(_ data: NewProgressSummary) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("np12.weight.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            if let kg = data.currentKg {
                Text(Units.massText(kg))
                    .font(.system(size: gp214Big40, weight: .bold))
                    .z2NumberLine(minScale: 0.6)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            } else {
                // D84: leerer Zustand mit Symbol wie auf Heute (D83).
                emptyLine(symbol: "scalemass", text: T("np12.weight.none"))
            }
            if let goal = data.goalKg {
                Text(NewProgressSummary.goalLine(goal: goal, current: data.currentKg))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            if let month = data.targetMonth {
                Text(T("np12.weight.expected", month.shown(.dateTime.month(.wide).year())))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let progress = data.goalProgress {
                // Weg zum Ziel als Balken (Branchenstandard), am Trend gemessen.
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    ProgressView(value: progress)
                        .tint(style.kcalAccent.color)
                        .accessibilityHidden(true)
                    Text(T("ns.goal.progress", "\(Int((progress * 100).rounded()))"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
                .accessibilityElement(children: .combine)
            }
            weightChart(data)
            Button { showWeight = true } label: {
                Label(T("weight.add"), systemImage: "scalemass")
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            nextWeighLine
            if !weights.isEmpty {
                // D32: alle Wiegungen (berichtigen, löschen, nachtragen) wie die Gewichtsverlauf-Seite im Leitbild.
                Button { showWeightLog = true } label: {
                    Text(T("ns.weight.history"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    @ViewBuilder private func weightChart(_ data: NewProgressSummary) -> some View {
        let shown: [NewProgressSummary.WeightPoint] = data.rangePoints(weightRange)
        if Z2WeightHistory.isOn() {
            // GP-0123 (D285, nur Stufe 2): Chips Woche/Monat/Jahr/Alles, Wiegungen und geglätteter Trend.
            Z2WeightHistoryView(data: data, showsGoal: ProtectionGate.showsNumbers(.forecast, gate))
        } else {
        if data.weightPoints.count >= 2 {
            Picker(T("ns.range.title"), selection: $weightRange) {
                ForEach(NewProgressSummary.WeightRange.allCases) { r in Text(T(r.titleKey)).tag(r) }
            }
            .pickerStyle(.segmented)
        }
        if shown.count >= 2 {
            Chart(shown) { point in
                LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color)
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color)
                    .symbolSize(20)
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: NewTypeScaling.chartHeight(base: 140, size: typeSize))
            .accessibilityHidden(true)
            if let change = data.rangeChange(weightRange) {
                // Veränderung im gewählten Zeitraum (Branchenstandard), ohne Wertung.
                Text(T("ns.range.change", Units.massText(change, signed: true)))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    // D103: Diagramm ist für VoiceOver ausgeblendet; diese Zeile nennt Zeitraum, Veränderung und letzten Wert.
                    .accessibilityLabel(T("ns.range.a11y", T(weightRange.titleKey),
                                          Units.massText(change, signed: true),
                                          Units.massText(shown.last?.kg ?? 0)))
            }
        } else {
            Text(T("np12.weight.chart.empty"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        }
    }

    /// GP-0355: derselbe Satz als Text für die neue Gewichtskarte.
    private var nextWeighText: String {
        let weekday: Int = ReminderTimes.weighDay()
        let days: Int = ReminderTimes.daysUntilWeighDay(from: .now, weekday: weekday)
        let name: String = Calendar.app.weekdaySymbols[(weekday - 1) % 7]
        return days == 0 ? T("ns.weigh.today") : days == 1 ? T("ns.weigh.tomorrow", name) : T("ns.weigh.next", name, days)
    }

    /// D51: Wiegetag aus den Erinnerungen (ab Werk Montag), ohne Druck formuliert.
    private var nextWeighLine: some View {
        let weekday: Int = ReminderTimes.weighDay()
        let days: Int = ReminderTimes.daysUntilWeighDay(from: .now, weekday: weekday)
        let name: String = Calendar.app.weekdaySymbols[(weekday - 1) % 7]
        return Text(days == 0 ? T("ns.weigh.today") : days == 1 ? T("ns.weigh.tomorrow", name) : T("ns.weigh.next", name, days))
            .font(.footnote)
            .foregroundColor(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Gewichtsveränderungen (D50)

    private func changesCard(_ changes: [(days: Int?, kg: Double)]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("ns.changes.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            ForEach(Array(changes.enumerated()), id: \.offset) { offset, item in
                if offset > 0 { Divider() }
                Z2TwoPart(minGap: style.spacing.s) {
                    Text(item.days.map { T("ns.changes.days", $0) } ?? T("ns.changes.all"))
                        .foregroundColor(style.primaryText.color)
                } trailing: {
                    Text(Units.massText(item.kg, signed: true))
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
                .font(.subheadline)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(NewProgressSummary.a11yChangeLine(
                    period: item.days.map { T("ns.changes.days", $0) } ?? T("ns.changes.all"), kg: item.kg))
            }
            Text(T("ns.changes.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    // MARK: Energieverbrauch (D68)

    /// Stände des gerechneten Verbrauchs heute und vor 3 bis 90 Tagen (nur aus Waage und Tagebuch, nie aus der Formel).
    private func energyChanges() -> [(days: Int, kcal: Double)] {
        let logged = IntakeDay.make(meals: meals, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        // D72: nur Bildschirmfotos (`-shotEnergy YES`): Beispieltage nur im Speicher, damit die Karte im Fotolauf erscheint.
        let intake = NewProgressSummary.showsEnergySample ? NewProgressSummary.energySampleIntake(logged) : logged
        let basis = ExpenditureSettings.decode(expSettingsData)
            .filter(intake: intake, weights: weights.map { (date: $0.date, kg: $0.kg) })
        return NewProgressSummary.energyChanges { date in
            Expenditure.fromData(intake: basis.intake, weights: basis.weights, now: date).estimate?.mid
        }
    }

    // MARK: GP-0336 Fünf Messstreifen (Vorschau)

    /// Nur mit Schalter, nur wo Gewichtszahlen gezeigt werden (nie im Schutzfall) und nur mit mindestens einem Wert.
    private func measureStripsOn(_ data: NewProgressSummary) -> Bool {
        _ = previewMeasureStrips
        guard Z2PreviewFlags.measureStrips(), data.showsWeightNumbers else { return false }
        return Z2MeasureStripsCard.hasContent(journey: stripJourney(data), averageEaten: stripAverage(data),
                                              balance: stripBalance(data), bmi: data.bmi)
    }

    private func stripJourney(_ data: NewProgressSummary) -> Z2ProgressBoard.Journey? {
        Z2ProgressBoard.journey(startKg: planStore.plan?.startWeight, currentKg: data.currentKg, goalKg: data.goalKg,
                                progress: data.goalProgress)
    }

    /// GP-0354: derselbe Schnitt wie Sollbereich-Karte, Wochenkarte und Bilanz (`weekAverage`: bewertete Woche bzw.
    /// Woche im Tagesziel, ohne unvollständige Tage und Schutztage), nicht ein eigener Schnitt.
    private func stripAverage(_ data: NewProgressSummary) -> Double? {
        data.showsWeekNumbers ? weekAverage(data) : nil
    }

    // MARK: GP-0386 Die Woche als ein Teller

    /// Mahlzeiten genau der Tage, aus denen der Schnitt kommt, nach Tageszeit.
    private func weekParts(_ data: NewProgressSummary, average: Double?) -> [Z2WeekPlate.Part] {
        guard let average, average > 0 else { return [] }
        let dates: [Date] = targetRange.map { range in ratedWeek(data, range: range).ratedDays.map { $0.date } }
            ?? targetWeek(data).ratedDays.map { $0.date }
        let cal: Calendar = .app
        let days: Set<Date> = Set(dates.map { cal.startOfDay(for: $0) })
        guard let first = days.min() else { return [] }
        let entries: [Z2WeekPlate.Entry] = meals
            .filter { $0.date >= first && days.contains(cal.startOfDay(for: $0.date)) }
            .map { Z2WeekPlate.Entry(id: $0.id, kind: TodayTimeGroups.kind(for: $0.date, calendar: cal), kcal: $0.kcal, name: $0.name) }
        return Z2WeekPlate.parts(entries, average: average)
    }

    /// Das Foto zu jedem Stück (`Z2WeekPlate.picture`); ohne Foto bleibt das Stück glatt.
    private func weekPhotos(_ parts: [Z2WeekPlate.Part]) -> [UUID: UIImage] {
        let ids: Set<UUID> = Set(parts.map { $0.id })
        var out: [UUID: UIImage] = [:]
        for meal in meals where ids.contains(meal.id) { out[meal.id] = Z2PlateImages.image(id: meal.id, data: meal.photo) }
        return out
    }

    private func stripBalance(_ data: NewProgressSummary) -> Z2ProgressBoard.Balance? {
        guard data.showsWeekNumbers else { return nil }
        return Z2ProgressBoard.balance(averageIntake: weekAverage(data), expenditure: currentExpenditure())
    }

    /// GP-0354: Strich „Tagesziel“ mit derselben Zahl wie „Heute“ und „Ziel und Tagesziel“ (`Z2DayTargets` und
    /// Zuschlag aus Apple Health), nur ohne Sollbereich und nur mit Wochenzahlen.
    private func stripTarget(_ data: NewProgressSummary) -> Double? {
        guard data.showsWeekNumbers, targetRange == nil, let plan = planStore.plan else { return nil }
        return Z2DayTargets.target(on: .now, plan: plan, book: dayTargetBook ?? .empty, rangeOn: false)
            + Z2Activity.goalBonus(day: .now, gate: gate)
    }

    private func measureStripsCard(_ data: NewProgressSummary) -> some View {
        Z2MeasureStripsCard(journey: stripJourney(data), averageEaten: stripAverage(data),
                            range: data.showsWeekNumbers ? targetRange : nil,
                            target: stripTarget(data),
                            balance: stripBalance(data), bmi: data.bmi,
                            onExplainBmi: Z2BmiExplain.isAvailable(gate: gate) ? { showBmiExplain = true } : nil)
    }

    // MARK: GP-0300 Sollbereich

    private var targetRange: Z2TargetRange.Range? {
        guard Z2TargetRange.isOn() else { return nil }
        // GP-0343 (H2): das neuere von letzter Wiegung und Rechen-Gewicht (Wiegungen hier aufsteigend sortiert).
        return Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.last),
                                     protection: gate.protection)
    }

    /// GP-0343 (H5): die bewertete Woche, EINZIGE Quelle für Zähler, Schnitt, Bilanz, Leisten und Tabelle.
    private func ratedWeek(_ data: NewProgressSummary, range: Z2TargetRange.Range) -> Z2ProgressBoard.RatedWeek {
        // GP-0349: unvollständige Tage und Schutztage zählen nie.
        Z2ProgressBoard.ratedWeek(data.week, range: range, history: Z2RangeHistory.load(),
                                  incomplete: Z2OneCount.excludedDays(),
                                  neutralToday: Z2TargetRange.neutralToday())
    }

    /// GP-0349: die Woche „im Tagesziel“ (Sollbereich aus), EINZIGE Quelle für Zähler und Schnitt der Wochenkarte.
    private func targetWeek(_ data: NewProgressSummary) -> Z2ProgressBoard.TargetWeek {
        Z2ProgressBoard.targetWeek(data.week, isBudget: Z2OneCount.isBudget(planStore.plan),
                                   incomplete: Z2OneCount.excludedDays(), neutralToday: Z2TargetRange.neutralToday())
    }

    /// Wochenschnitt für die Energiebilanz: mit Sollbereich aus der bewerteten Woche, sonst aus der Woche „im Tagesziel“
    /// (GP-0349: derselbe Schnitt wie auf der Wochenkarte).
    private func weekAverage(_ data: NewProgressSummary) -> Double? {
        guard let range = targetRange else { return targetWeek(data).average }
        return ratedWeek(data, range: range).average
    }

    /// Schnitt der Tage mit Einträgen in den sieben Tagen vor der gewählten Woche (GP-0343: ohne unvollständige Tage;
    /// GP-0349: ohne Schutztage). GP-0352 (Bündel 11, Punkt 4): folgt `weeksBack` wie die Woche selbst.
    private func lastWeekAverage(calendar: Calendar = .app) -> Double? {
        Z2ProgressBoard.weekBeforeAverage(byDay: Z2ProgressBoard.shownByDay(meals, calendar: calendar),
                                          excluded: Z2OneCount.excludedDays(), weeksBack: weeksBack, today: .now,
                                          calendar: calendar)
    }

    /// GP-0372: „seit dem Start“ überall gleich: heute minus Startgewicht des Plans, wie im Messstreifen. Der geglättete
    /// Verlauf ergab daneben eine andere Zahl (+1,5 gegen +1,8 kg).
    private func changeSinceStart(_ data: NewProgressSummary) -> Double? {
        data.changeSinceStart(startKg: planStore.plan?.startWeight)
    }

    private func allNumbers(_ data: NewProgressSummary, range: Z2TargetRange.Range) -> [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = [
            (T("gp300.goal.need"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(range.need))),
            (T("gp300.goal.range"), Z2Units.sentence("gp300.numbers.range", Z2Balance.energy(range.low), Z2Balance.energy(range.high))),
        ]
        // GP-0343 (H5): dieselbe bewertete Woche wie oben.
        let rated: Z2ProgressBoard.RatedWeek = ratedWeek(data, range: range)
        if let average = rated.average {
            rows.append((T("gp295.balance.intake"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(average))))
        }
        // GP-0371 (P18): weder „0 von 0“ noch „0 von 5“; die Zeile steht ab dem ersten Tag im Bereich.
        if rated.inside > 0 {
            rows.append((T("gp300.numbers.daysIn"), T("gp300.numbers.daysValue", rated.inside, rated.ratedCount)))
        }
        if let spent = currentExpenditure() {
            rows.append((T("gp295.balance.spent"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(spent))))
        }
        if let balance = stripBalance(data) {
            let rest: (key: String, value: String) = Z2WeekAverageRows.difference(balance, goal: targetRange?.goal)
            rows.append((T(rest.key), rest.value))
        }
        if let kg = data.currentKg { rows.append((T("gp295.journey.now"), Units.massText(kg))) }
        if let goal = data.goalKg { rows.append((T("gp295.journey.goal"), Units.massText(goal))) }
        if let change = changeSinceStart(data) {
            rows.append((T("gp300.numbers.change"), Units.massText(change, signed: true)))
        }
        if let bmi = data.bmi { rows.append((T("ns.bmi.title"), bmi.formatted(.number.precision(.fractionLength(1))))) }
        return rows
    }

    // MARK: GP-0351 Ziel ohne Sollbereich (Vorschau)

    /// Ziel mit Tagesziel aus derselben Woche „im Tagesziel“ wie die Wochenkarte (`targetWeek`); nil ohne Schalter,
    /// mit Sollbereich, ohne Plan oder ohne Tagesziel.
    private func targetGoal(_ data: NewProgressSummary) -> Z2TargetProgress.Summary? {
        _ = previewProgressGoal
        guard Z2PreviewFlags.progressGoal(), let plan = planStore.plan else { return nil }
        // GP-0350: Tagesziel heute wie für die Woche (`Z2DayTargets`, ohne Sollbereich).
        // GP-0352 (Bündel 11, Punkt 6): dieselbe Zahl wie „Heute“, also mit dem Zuschlag aus Apple Health (GP-0116,
        // `Z2Activity.goalBonus`; ab Werk 0, solange `Z2Activity.addsToGoal` aus ist).
        let target: Double = Z2DayTargets.target(on: .now, plan: plan, book: dayTargetBook ?? .empty, rangeOn: false)
            + Z2Activity.goalBonus(day: .now, gate: gate)
        return Z2TargetProgress.summary(plan: plan, week: targetWeek(data), target: target,
                                        isBudget: Z2OneCount.isBudget(plan), lastWeekAverage: lastWeekAverage(),
                                        protection: gate.protection)
    }

    /// „Alle Zahlen“ ohne Sollbereich: dieselben Zeilen wie `allNumbers`, statt Bedarf und Bereich das Tagesziel.
    private func targetNumbers(_ data: NewProgressSummary, goal: Z2TargetProgress.Summary) -> [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = [
            (T("gp351.numbers.target"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(goal.target))),
        ]
        if let average = goal.average {
            rows.append((T("gp295.balance.intake"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(average))))
        }
        // GP-0371 (P18): wie oben erst ab dem ersten Tag im Ziel.
        if goal.inTarget > 0 {
            rows.append((T("gp351.numbers.daysIn"), T("gp300.numbers.daysValue", goal.inTarget, goal.rated)))
        }
        if let spent = currentExpenditure() {
            rows.append((T("gp295.balance.spent"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(spent))))
        }
        if let balance = stripBalance(data) {
            let rest: (key: String, value: String) = Z2WeekAverageRows.difference(balance, goal: targetRange?.goal)
            rows.append((T(rest.key), rest.value))
        }
        if let kg = data.currentKg { rows.append((T("gp295.journey.now"), Units.massText(kg))) }
        if let goalKg = data.goalKg { rows.append((T("gp295.journey.goal"), Units.massText(goalKg))) }
        if let change = changeSinceStart(data) {
            rows.append((T("gp300.numbers.change"), Units.massText(change, signed: true)))
        }
        if let bmi = data.bmi { rows.append((T("ns.bmi.title"), bmi.formatted(.number.precision(.fractionLength(1))))) }
        return rows
    }

    /// GP-0295: geschätzter Verbrauch heute (Mitte der Spanne), wie für „Änderungen im Energieverbrauch“.
    private func currentExpenditure() -> Double? {
        let logged = IntakeDay.make(meals: meals, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        let intake = NewProgressSummary.showsEnergySample ? NewProgressSummary.energySampleIntake(logged) : logged
        let basis = ExpenditureSettings.decode(expSettingsData)
            .filter(intake: intake, weights: weights.map { (date: $0.date, kg: $0.kg) })
        return Expenditure.fromData(intake: basis.intake, weights: basis.weights, now: .now).estimate?.mid
    }

    private func energyCard(_ changes: [(days: Int, kcal: Double)]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("ns.energy.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            ForEach(Array(changes.enumerated()), id: \.offset) { offset, item in
                if offset > 0 { Divider() }
                Z2TwoPart(minGap: style.spacing.s) {
                    Text(T("ns.changes.days", item.days))
                        .foregroundColor(style.primaryText.color)
                } trailing: {
                    Text(NewProgressSummary.energyText(item.kcal))
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
                .font(.subheadline)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(NewProgressSummary.energyA11yLine(period: T("ns.changes.days", item.days), kcal: item.kcal))
            }
            Text(T("ns.energy.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    // MARK: BMI

    private func bmiCard(_ bmi: Double) -> some View {
        let band: Int = NewProgressSummary.bmiBand(bmi)
        let names: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("ns.bmi.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            Z2XxlStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Text(bmi.formatted(.number.precision(.fractionLength(1))))
                    .font(.title.weight(.bold)).monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                Text(T(names[band]))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
            }
            HStack(spacing: 3) {
                ForEach(0..<4, id: \.self) { index in
                    Capsule()
                        .fill(index == band ? style.kcalAccent.color : style.cardBorder.color)
                        .frame(height: 6)
                }
            }
            .accessibilityHidden(true)
            Text(T("ns.bmi.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            // GP-0060 (D230): Zugang zur kleinen Erklärseite, nur Stufe 2, nie im Schutzfall.
            if Z2BmiExplain.isAvailable(gate: gate) {
                Button { showBmiExplain = true } label: {
                    Text(T("z2.bmi.link"))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                .foregroundColor(style.primaryText.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    // MARK: Woche

    private func weekCard(_ data: NewProgressSummary) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(data.showsWeekNumbers ? T("ns.week.cardTitle") : T("np12.week.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            if data.showsWeekNumbers {
                // D72: Erklärsatz unter den Titel, Umschalter direkt über das Diagramm, wie der Zeitraum-Umschalter der
                // Gewichtskarte (gleicher Abstand `spacing.s` zum Diagramm).
                Text(T("np12.week.sub"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Picker(T("np12.week.title"), selection: $weeksBack) {
                    Text(T("ns.week.this")).tag(0)
                    Text(T("ns.week.last")).tag(1)
                    Text(T("ns.week.ago2")).tag(2)
                    Text(T("ns.week.ago3")).tag(3)
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(T("ns.week.pickerA11y"))
                if data.week.contains(where: { $0.hasEntries }) {
                    weekChart(data)
                } else {
                    // D84: ohne Eintrag in dieser Woche kein leeres Diagramm, sondern ein Satz mit Symbol.
                    emptyLine(symbol: "chart.bar", text: T("ns.week.empty"))
                }
                Z2XxlStack(spacing: style.spacing.m) {
                    ForEach([SurfaceMacro.protein, .carbs, .fat], id: \.self) { macro in
                        HStack(spacing: style.spacing.xs) {
                            Circle().fill(style.accent(for: macro).color).frame(width: 8, height: 8)
                            Text(macroTitle(macro)).font(.caption).foregroundColor(style.secondaryText.color)
                        }
                    }
                }
                .accessibilityHidden(true)
                if let average = data.weekAverage {
                    Text(Z2Units.weekAverageText(average, on: Z2Units.isOn()))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                }
            } else {
                Text(T("np12.week.calm"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                calmDays(data)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// D281 (Stufe 2): Diagrammwerte in der gewählten Energie-Einheit; sonst kcal wie bisher.
    private func energyValue(_ kcal: Double) -> Double { Z2Units.isOn() ? Z2Units.chartEnergy(kcal) : kcal }

    private func dayLabel(_ date: Date) -> String {
        date.shown(.dateTime.weekday(.abbreviated))
    }

    private func weekChart(_ data: NewProgressSummary) -> some View {
        Chart {
            // Gestapelt nach Nährwert wie im Leitbild (D28): Eiweiß, Kohlenhydrate, Fett in kcal.
            ForEach(data.week) { day in
                ForEach(stack(day), id: \.macro) { part in
                    BarMark(x: .value("Tag", dayLabel(day.date)), y: .value("kcal", energyValue(part.kcal)))
                        .foregroundStyle(style.accent(for: part.macro).color.opacity(day.isToday ? 1 : 0.8))
                }
            }
            ForEach(data.week) { day in
                LineMark(x: .value("Tag", dayLabel(day.date)), y: .value("Ziel", energyValue(day.target)),
                         series: .value("Reihe", "ziel"))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            }
        }
        .chartYScale(domain: 0...(energyValue(data.weekMax) * 1.1))
        .frame(height: NewTypeScaling.chartHeight(base: 160, size: typeSize))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("np12.week.title"))
        // D18: eine gesprochene Zeile je Tag („Montag, 2.100 von 2.800 kcal“).
        .accessibilityValue(data.week.map { day in
            NewProgressSummary.a11yDayLine(day, weekday: day.date.shown(.dateTime.weekday(.wide)),
                                           energy: Z2Units.isOn() ? Units.energy : nil)
        }.joined(separator: ". "))
    }

    private struct StackPart { let macro: SurfaceMacro; let kcal: Double }

    /// Anteile eines Tages in kcal (Eiweiß und Kohlenhydrate 4, Fett 9 kcal je Gramm).
    private func stack(_ day: NewProgressSummary.DayBar) -> [StackPart] {
        [StackPart(macro: .protein, kcal: day.protein * 4), StackPart(macro: .carbs, kcal: day.carbs * 4),
         StackPart(macro: .fat, kcal: day.fat * 9)]
    }

    private func macroTitle(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    /// Ohne Zahlen: nur Punkte, an welchen Tagen etwas eingetragen ist.
    /// D84: Symbol im ruhigen Kästchen plus ein Satz, für leere Karten.
    private func emptyLine(symbol: String, text: String) -> some View {
        HStack(alignment: .top, spacing: style.spacing.m) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundColor(style.secondaryText.color)
                .frame(width: 44, height: 44)
                .background(style.background.color, in: RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func calmDays(_ data: NewProgressSummary) -> some View {
        HStack(spacing: style.spacing.s) {
            ForEach(data.week) { day in
                VStack(spacing: style.spacing.xs) {
                    Image(systemName: day.hasEntries ? "circle.fill" : "circle")
                        .foregroundColor(day.hasEntries ? style.kcalAccent.color : style.secondaryText.color)
                    Text(dayLabel(day.date))
                        .font(.caption2)
                        .foregroundColor(style.secondaryText.color)
                }
                .frame(maxWidth: .infinity)
            }
        }
        // GP-0080 (D250): sieben Spalten passen bei den größten Schriften nicht; Stufe 2 begrenzt die Schrift hier.
        .dynamicTypeSize(Z2XxlLayout.cappedRange(stage2: SurfaceStyle.isStage2()))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("np12.week.calm"))
    }

    // MARK: Tage mit Einträgen (Stufe 2)

    private func daysWithEntriesCard(_ days: Int) -> some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: "checkmark.circle")
                .font(.title2)
                .foregroundColor(style.kcalAccent.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(Z2EmptyStates.showsDaysEmptyHint(days: days) ? T("s2.days.empty") : T("s2.days.title", days, DaysWithEntries.windowDays))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(T("s2.days.note"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    // MARK: Serie

    private func streakCard(_ days: Int) -> some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: "flame")
                .font(.title2)
                .foregroundColor(style.kcalAccent.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("np12.streak.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(days == 0 ? T("np12.streak.none") : days == 1 ? T("np12.streak.one") : T("np12.streak.many", days))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
