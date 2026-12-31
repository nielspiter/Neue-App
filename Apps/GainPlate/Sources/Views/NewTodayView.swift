import SwiftUI
import SwiftData
import PhotoCore

/// Schlankes „Heute“ der neuen Oberfläche (Paket P3): Kopf mit Datum, eine Karte mit Kalorien (Zahl, gegessen, Ziel, Ring),
/// drei Nährwert-Kacheln, darunter „Heute eingetragen“. Aussehen nur über `SurfaceStyle.current`.
/// Schutzfall und zahlenarme Ansicht: wie auf der alten Tageskarte keine Zahlen (`ProtectionGate`).
struct NewTodayView: View {
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 44 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big44: CGFloat = 44
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 32
    /// Öffnet das Blatt „Eintragen“ (wie der Mittelknopf); für den Knopf im leeren Zustand.
    var onAdd: (() -> Void)? = nil
    /// GP-0374: leerer Teller am ersten Tag: derselbe Weg wie der runde Fotoknopf.
    var onCamera: (() -> Void)? = nil
    /// GP-0371 (P12): meldet den gewählten Tag (nil = heute), damit jeder Eintragen-Weg auf diesem Tag bucht.
    var onDayChange: ((Date?) -> Void)? = nil
    /// P4: Foto-Auswertungen im Hintergrund (Karten oben in „Heute eingetragen“) und Öffnen einer fertigen.
    var pendingMeals: PendingMeals? = nil
    var onOpenPending: ((PendingScan<MealAnalysis>) -> Void)? = nil
    /// GP-0266: fertige Karte gleich eintragen (öffnet die Ergebnis-Seite mit Buchungsauftrag).
    var onBookPending: ((PendingScan<MealAnalysis>) -> Void)? = nil
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    /// Gespeicherte Mahlzeiten (Lesezeichen), damit ein Foto-Gericht ohne Zutaten gemerkt werden kann (Durchklick P7).
    @Query private var favorites: [FavoriteMeal]
    @Query(sort: \ExerciseEntry.date) private var exercises: [ExerciseEntry]
    /// GP-0300: letzte Wiegung für den Tagesbedarf des Sollbereichs.
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    /// GP-0370 (P3): geplante und feste Mahlzeiten des gewählten Tags.
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @State private var planTarget: PlanEditorRoute?
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(P8Start.basicsSeenKey) private var basicsSeen = false
    @AppStorage(Z2StartReminders.askedKey) private var remindersAsked = false
    @AppStorage("gain.reminders.meals") private var mealReminders = false

    private var style: SurfaceStyle { SurfaceStyle.current }
    @AppStorage(NewSurfacePrefs.kcalShowsEatenKey) private var showsEatenBig = false
    /// Gewählter Tag der Wochenleiste; `nil` = heute.
    @State private var selectedDay: Date?
    /// Blatt „Tagesübersicht“ (D30, Leitbild „Tagesscore“ ohne Punktzahl): Antippen des Rings.
    @State private var showsDaySheet = false
    /// GP-0321: „Sollbereich ändern“ an der Karte (Vorschau „Startseite Platz 1“).
    @State private var showsGoalRange = false
    @AppStorage(Z2PreviewFlags.homeKey) private var previewHomeOld = false
    /// GP-0353: Heute-Auswahl der Vorschau (Bisher / Platz 1 / Woche ganz oben); die Werte lösen das Neuzeichnen aus.
    @AppStorage(Z2PreviewFlags.homeVariantKey) private var previewHomeVariant = ""
    private var previewHome: Bool { _ = (previewHomeOld, previewHomeVariant); return Z2PreviewFlags.home() }
    private var weekOnTop: Bool { _ = (previewHomeOld, previewHomeVariant); return Z2PreviewFlags.weekOnTop() }
    /// GP-0351 (Vorschau): Nährwerte als eigenes Feld 2 auch ohne Sollbereich; der Wert löst das Neuzeichnen aus.
    @AppStorage(Z2PreviewFlags.macroFieldKey) private var previewMacroField = false
    private var macroFieldShown: Bool { _ = previewMacroField; return Z2PreviewFlags.macroField() }
    @AppStorage(Z2PreviewFlags.weekBarsKey) private var previewWeekBarsLegacy = false
    @AppStorage(Z2PreviewFlags.weekStyleKey) private var previewWeekStyleRaw = ""
    /// GP-0334: Wochenleiste der Vorschau (Bisher / Balken / Kapseln).
    @AppStorage(Z2PreviewFlags.fewerRingsKey) private var previewFewerRings = false
    /// GP-0354: nur Stufe 2; dieselbe Leiste unter dem Kopf und „Woche ganz oben“ (Form und Lage sind getrennt wählbar).
    private var previewWeekStyle: Z2PreviewFlags.WeekStyle {
        guard isStage2 else { return .standard }
        return Z2PreviewFlags.effectiveWeekStyle(Z2PreviewFlags.weekStyle(raw: previewWeekStyleRaw, legacyBars: previewWeekBarsLegacy),
                                          fewerRings: previewFewerRings)
    }
    private var previewWeekBars: Bool { previewWeekStyle == .bars }
    /// GP-0292: Kalender auf „Heute“ an Ort und Stelle (Woche = Leiste, Monat und Jahr aufgeklappt).
    @State private var calendarZoom: Z2CalendarZoom.Zoom = .week
    @State private var calendarAnchor: Date = .now
    /// GP-0378: sichtbare Höhe der Seite; der offene Kalender füllt sie, der Tag beginnt erst darunter.
    @State private var pageHeight: CGFloat = 0
    /// GP-0382, GP-0385: Abstand der Überschrift „Gegessen“ zur Kopfzeile ohne den Zusatzabstand, am Bildschirm gemessen, und
    /// ihre Höhe (`firstMealPush`).
    @State private var eatenDistance: CGFloat = 0
    @State private var eatenHeight: CGFloat = 0
    @State private var listMarks = Z2ListMarks()
    /// GP-0355 (Video 10.12.): archivierte Teile (ab Werk aus, Bereich „Archiv“ im Profil, `Z2Archive`); die Werte lösen
    /// das Neuzeichnen aus.
    @AppStorage(Z2Archive.Item.streak.key) private var archiveStreak = false
    @AppStorage(Z2Archive.Item.balanceCard.key) private var archiveBalanceCard = false
    /// „Gestaltung zum Testen“ (`LookVariant`), nur in Testfassungen.
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookVariant) }
    @AppStorage(Z2Archive.Item.dayStatus.key) private var archiveDayStatus = false
    @AppStorage(Z2Archive.Item.todayIdeas.key) private var archiveTodayIdeas = false
    /// GP-0355f (Nachtrag 11): Trainings-Zeilen auf „Heute“ in Stufe 2 nur mit Archiv-Schalter „Training“.
    @AppStorage(Z2Archive.Item.training.key) private var archiveTraining = false
    /// GP-0175: Serie auf „Heute“ ausgeblendet.
    @AppStorage(Z2StreakSwitch.hiddenKey) private var streakHidden = false
    /// GP-0309: einmaliger Hinweis, wenn der Sollbereich die bisherige Karte ersetzt (kein Sprung ohne Erklärung).
    @AppStorage(Z2RangeIntro.seenKey) private var rangeIntroSeen = false
    /// GP-0312: Tagesziel einmal in den Sollbereich rücken (nur geführter Aufbau, nie im Schutzfall).
    @AppStorage(Z2TargetRange.syncedKey) private var rangeTargetSynced = false
    /// GP-0343 (H3): Meldung nach der Angleichung, bis sie bestätigt ist.
    @AppStorage(Z2TargetRange.syncNoteKey) private var rangeSyncNote = false
    private var day: Date { NewTodayWeek.chosenDay(selectedDay) }
    /// D189: Wasser-Karte nur, wenn „Wasser erfassen“ eingeschaltet ist.
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    private var isToday: Bool { Calendar.app.isDateInToday(day) }
    /// GP-0371: an einem künftigen Tag wird geplant, nicht eingetragen (wie das kleine Plus je Mahlzeit).
    private var dayAdd: (() -> Void)? { Z2MealGroups.showsPlus(day: day) ? onAdd : nil }
    /// D108: gelöschte Mahlzeit bleibt 5 Sekunden zurückholbar, bevor sie wirklich entfernt wird.
    @State private var pendingMealRemoval: Meal?
    /// D135: nur Bildschirmfotos (`-shotNewDetail YES`): erste Mahlzeit des Tages gleich im Detail offen.
    @State private var shotMeal: Meal?
    /// GP-0159 (D311): „Bearbeiten“ per Wischen (nur Stufe 2) öffnet den Eintrag im Detail, wo die Werte änderbar sind.
    @State private var editMeal: Meal?
    /// Eine Rückfrage für „Nochmal“ und „Gegessen“, wenn der Tag schon eine Summe hat oder „Nichts gegessen“ heißt.
    @State private var dayAsk = DayAsk()
    /// GP-0125 (D287): Plus an einer Mahlzeit öffnet „Eintragen“ mit diesem Platz.
    @State private var mealAdd: Z2MealGroups.AddTarget?
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    /// D110: dasselbe für Training.
    @State private var pendingExerciseRemoval: ExerciseEntry?
    /// D199: bei Stufe 2 blendet die eine Rückgängig-Leiste (`UndoBar`) gelöschte Einträge bis zum Ablauf aus.
    private var visibleMeals: [Meal] { meals.filter { $0 !== pendingMealRemoval && !UndoBar.shared.hides($0) } }
    private var todayMeals: [Meal] { visibleMeals.on(day) }
    /// GP-0116: bei „Ja“ wächst das Kalorienziel um die verbrannten Kalorien aus Apple Health (begrenzt, nie im Schutzfall).
    private var summary: NewTodaySummary {
        NewTodaySummary.make(plan: planStore.plan, meals: visibleMeals, day: day, extraKcal: Z2Activity.goalBonus(day: day, gate: gate),
                             kcalTarget: pastDayTarget, dayMacros: pastDayMacros)
    }
    /// GP-0350: ein vergangener Tag zeigt sein damaliges Tagesziel (`Z2DayTargets`), wie Ringe und Zählung; heute, spätere
    /// Tage, Stufe 1 und alte Oberfläche wie bisher (`nil`).
    private var pastDayTarget: Double? {
        guard Z2OneCount.mode() != nil, let plan = planStore.plan,
              Calendar.app.startOfDay(for: day) < Calendar.app.startOfDay(for: .now) else { return nil }
        return Z2DayTargets.target(on: day, plan: plan, book: Z2DayTargets.load(), rangeOn: Z2TargetRange.isOn())
    }
    /// GP-0350c (R4): die Nährwert-Ziele eines vergangenen Tages, wie sie an dem Tag galten (`Z2DayTargets.macros`);
    /// dieselbe Regel wie `pastDayTarget`. nil = heutiger Plan (auch für Tage, die ohne Nährwerte festgehalten sind).
    private var pastDayMacros: Z2DayTargets.Macros? {
        guard Z2OneCount.mode() != nil, planStore.plan != nil,
              Calendar.app.startOfDay(for: day) < Calendar.app.startOfDay(for: .now) else { return nil }
        return Z2DayTargets.macros(on: day, book: Z2DayTargets.load(), rangeOn: Z2TargetRange.isOn())
    }
    /// GP-0350: Schutz-Bremse des gezeigten Tages; für vergangene Tage nur, was festgehalten ist.
    private var dayBraked: Bool {
        guard Z2OneCount.mode() != nil else { return Z2TargetRange.brakeRaised(plan: planStore.plan) }
        return Z2DayTargets.braked(on: day, plan: planStore.plan, book: Z2DayTargets.load())
    }
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }
    private var showsNumbers: Bool { ProtectionGate.display(.todayDayCard, gate).showsNumbers }
    private var rowsShowNumbers: Bool { EntryNumbers.inRows(gate) }

    var body: some View {
        NavigationStack {
            // GP-0370: nur für Bildschirmfotos (`-scrollTo planned`).
            ScrollViewReader { proxy in
            List {
                if Z2TodayHead.isOn() {
                    // GP-0298 (Rückmeldung Niels 9.12., Teil 1): Kopf, darunter die Wochenleiste (Tag wählen, für den man
                    // einträgt), dann die Foto-Karten.
                    // GP-0346 (Video „Mein Film 7“, Paket 1): eine Kopfzeile mit „Heute“ und Datum links, Kalender-Symbol und
                    // GainPlate-Zeichen rechts; die eigene Datumszeile unter der Leiste entfällt.
                    // GP-0353 (Vorschau „Platz 1, Woche ganz oben“): dieselbe Wochenleiste (bzw. der aufgeklappte Kalender)
                    // über der Kopfzeile; Vorlese-Reihenfolge folgt der Anzeige, weil jede Zeile ihr eigener Listeneintrag ist.
                    if weekOnTop {
                        calendarRow
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                    topBar
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    if !weekOnTop {
                        calendarRow
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                    if Z2CardBook.isOn() { pendingCards }
                } else {
                    headerWithStreak
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    // GP-0276: In Stufe 2 stehen Foto-Karten gleich unter dem Kopf, damit „Ins Tagebuch eintragen“ nach dem Foto
                    // ohne Scrollen sichtbar ist (Hauptweg 3 Tipps); sonst wie bisher unter der Liste.
                    if Z2CardBook.isOn() { pendingCards }
                    calendarRow
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // Eintrag von Uhr oder Widget, der auf eine Entscheidung wartet.
                HeldMealsCard()
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                // Schutz-Hinweis wie auf der alten Seite (z. B. nach geänderten Angaben, Definieren ausgeschaltet).
                SafetyNoticeCard()
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                TargetNoticeCard()
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                // FM1: Grundlagen erst nach der ersten Mahlzeit.
                // Nicht auf Bildschirmfotos (`-shotStage`), die zeigen die gewohnte Seite.
                if !P8Start.screenshotRun, P8Start.offersBasicsLater(on: Z2Start.isOn(), basicsSeen: basicsSeen, hasMeal: !visibleMeals.isEmpty) {
                    BasicsAfterMealRow()
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if !P8Start.screenshotRun,
                   Z2StartReminders.offersOnToday(on: Z2Start.isOn(), asked: remindersAsked, remindersOn: mealReminders,
                                                  plan: planStore.plan, hasMeal: !visibleMeals.isEmpty) {
                    RemindersAfterMealRow()
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if showsNumbers, Z2Balance.isOn() {
                    // GP-0291 (Soll-Video 9.12.): Kalorien-Bilanz statt Ring; Wasser und weitere Nährwerte nur, wenn der
                    // Schalter `Z2Balance.hidesExtras` aus ist (dann als Wisch-Seiten wie bisher).
                    Group {
                        if Z2Balance.hidesExtras() {
                            calorieCard
                        } else {
                            NewTodayPages(meals: todayMeals, showsWater: NewWaterAmounts.showsCard(protectionShows: ProtectionGate.shows(.waterSteps, gate), waterOn: waterOn), isToday: isToday,
                                          day: day, showsTargets: ProtectionGate.showsNumbers(.nutrients, gate)) {
                                calorieCard
                            }
                        }
                    }
                    .id(Z2StoreShots.intakeScrollID)
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                } else if showsNumbers {
                    // Wisch-Karten wie im Leitbild (D22): Kalorien + Makros, weitere Nährwerte, Wasser.
                    NewTodayPages(meals: todayMeals, showsWater: NewWaterAmounts.showsCard(protectionShows: ProtectionGate.shows(.waterSteps, gate), waterOn: waterOn), isToday: isToday,
                                  day: day, showsTargets: ProtectionGate.showsNumbers(.nutrients, gate)) {
                        VStack(spacing: style.spacing.s) {
                            kcalCard
                            macroTiles
                        }
                    }
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                } else {
                    kcalCard
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if let pendingMeals, pendingMeals.expiredCount > 0 {
                    // Ruhiger Hinweis: eine gesicherte Foto-Auswertung lag zu lange ungeöffnet (Prüfer-Bedingung, 7 Tage).
                    HStack(alignment: .top, spacing: style.spacing.s) {
                        Text(T("ns.pending.expired"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Button {
                            pendingMeals.expiredCount = 0
                        } label: {
                            Image(systemName: "xmark")
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(style.secondaryText.color)
                                .frame(width: 32, height: 32)
                                // GP-0213: Tippfläche mindestens 44 pt, das Symbol bleibt klein.
                                .frame(minWidth: Z2TodayRobust.minTap, minHeight: Z2TodayRobust.minTap)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("ns.pending.remove"))
                    }
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // GP-0056: nur Bildschirmfotos (`-shotErrorState offline|photo`): Fehlerkarte ohne echte Auswertung.
                if !isBold, let sample = Z2ErrorStates.shotPhotoError() {
                    pendingRow(image: Z2ErrorStates.sampleImage(), card: .failed, error: sample, onOpen: {}, onRetry: {}, onRemove: {})
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // GP-0112 (D282): nur Bildschirmfotos (`-shotErrorState running`): Karte „Wird ausgewertet“ ohne echte Auswertung.
                if Z2ErrorStates.shotsRunningCard() {
                    pendingRow(image: Z2ErrorStates.sampleImage(), card: .running, error: nil, onOpen: {}, onRetry: {}, onRemove: {})
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if !Z2CardBook.isOn() { pendingCards }
                // Training in derselben Liste wie im Leitbild (D26). Ändert das Tagesziel nicht (Entscheidung offen).
                // GP-0355f (Nachtrag 11): in Stufe 2 ab Werk im Archiv (`Z2Archive.Item.training`); Schutzregel bleibt.
                if ExerciseRules.showsSection(gate), Z2Archive.showsTodayTraining(stage2: isStage2, switchOn: archiveTraining) {
                    ForEach(ExerciseRules.entries(exercises, on: day).filter { $0 !== pendingExerciseRemoval && !UndoBar.shared.hides($0) }) { entry in
                        ExerciseRow(entry: entry, showsKcal: ExerciseRules.showsKcal(gate))
                            .foregroundColor(style.primaryText.color)
                            .surfaceCard()
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeExerciseLater(entry)
                                } label: {
                                    Text(T("common.delete"))
                                }
                            }
                    }
                }
                if pendingMealRemoval != nil || pendingExerciseRemoval != nil {
                    mealUndoRow
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if todayMeals.isEmpty && (pendingMeals?.scans.isEmpty ?? true) {
                    // Leerer Zustand mit einem Satz und einem Knopf (Branchenstandard).
                    // D83: als Karte mit Symbol, wie die übrigen Karten auf Heute (GP-0143: gemeinsame Karte).
                    // GP-0374: am ersten Tag trägt der leere Teller selbst den Satz und den Weg zur Kamera.
                    if isFirstDay, showsNumbers, let dayAdd {
                        Button(T("gp374.first.other"), action: dayAdd)
                            .font(.body.weight(.semibold))
                            .foregroundColor(style.accentTint.color)
                            .buttonStyle(.borderless)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    } else {
                        Z2EmptyStateCard(symbol: "fork.knife", sentence: T(Z2EmptyStates.todayKey(stage2: isStage2)),
                                         buttonTitle: dayAdd == nil ? nil : T("ns.today.add"), buttonSymbol: "plus", action: dayAdd)
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                } else if !todayMeals.isEmpty {
                    // GP-0374: eine Liste „Gegessen“ mit der Summe; die Tageszeit steht in jeder Zeile (vorher eine Überschrift
                    // je Tageszeit). Ein Eintrag für eine bestimmte Tageszeit: Plus in der Überschrift.
                    eatenHeader
                        .id(Z2StoreShots.eatenScrollID)
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    ForEach(isStage2 ? eatenMeals : todayMeals) { meal in mealEntry(meal) }
                }
                plannedRows
                largeTypeRows
                // GP-0294 (Soll-Video, Ergänzung): „Mahlzeit eintragen“ auf Heute, zusätzlich zum Foto-Knopf.
                if Z2Balance.isOn(), Z2MealGroups.showsPlus(day: day), !isFirstDay, let onAdd {
                    // GP-0373: davor, was um diese Zeit oft gegessen wird, mit einem Plus.
                    Z2TodayQuick(meals: visibleMeals, dayMeals: todayMeals,
                                 plannedNames: isStage2 ? plannedToday.map(\.item.name) : [],
                                 isToday: isToday, showsNumbers: rowsShowNumbers,
                                 allowsSuggestion: Protection.allowsFoodSuggestions(plan: planStore.plan), action: onAdd)
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // GP-0172: Erfassungsstand nur an vergangenen Tagen (Stufe 2), öffnet `DayStatusSheet`.
                // GP-0355 (Video 10.12., D12): ab Werk im Archiv (`Z2Archive.Item.dayStatus`).
                if archiveDayStatus, Z2DayStatusLink.shows(day: day, now: .now, on: isStage2) {
                    Z2DayStatusRow(day: day, dayMeals: todayMeals)
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // GP-0119: Ideen unter der Eintragsliste (nur Stufe 2, heute, nie im Schutzfall; Regel `NewTodayIdeas`).
                // GP-0355 (Video 10.12., E13): ab Werk im Archiv (`Z2Archive.Item.todayIdeas`).
                if archiveTodayIdeas {
                    NewTodayIdeasCard(allMeals: meals, dayMeals: todayMeals, isToday: isToday, stage2: isStage2,
                                      showsNumbers: rowsShowNumbers)
                }
                Z2BottomRoom()
            }
            .listStyle(.plain)
            .dayAsk(dayAsk)
            .coordinateSpace(name: Self.listSpace)
            // GP-0372: einzeilige Überschriften ohne die übliche Mindesthöhe von 44 pt; Knöpfe bringen ihre Höhe selbst mit.
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background(style.background.color)
            .z2BottomFade(height: Z2FirstMealRow.fade)
            // Beim Rollen läuft der Teller unter der Uhrzeit weich aus, statt hart abzubrechen.
            .overlay(alignment: .top) {
                LinearGradient(colors: [style.background.color, style.background.color.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 20)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .surfaceStatusBarCover()
            .z2OnHeight { pageHeight = $0 }
            .toolbar(.hidden, for: .navigationBar)
            .onDisappear { commitMealRemoval(); commitExerciseRemoval() }
            .onAppear {
                // GP-0371: nur Bildschirmfotos (`-shotDaysAgo 1`): „Gestern“ gewählt.
                if selectedDay == nil, let shot = Z2StoreShots.chosenDay() { selectedDay = shot }
                onDayChange?(selectedDay)
            }
            .onChange(of: selectedDay) { _, new in onDayChange?(new) }
            .navigationDestination(item: $shotMeal) { meal in MealDetailView(meal: meal) }
            .navigationDestination(item: $editMeal) { meal in MealDetailView(meal: meal) }
            .navigationDestination(isPresented: $showsGoalRange) { Z2GoalRangeView() }
            .task {
                if UserDefaults.standard.bool(forKey: "shotNewDetail"), shotMeal == nil { shotMeal = todayMeals.first }
                if let shot = Z2StoreShots.todayScroll(ScreenshotSupport.scrollTarget) {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo(shot.id, anchor: shot.anchor)
                }
                // GP-0349: Schutztage merken, damit sie später in keiner Zählung auftauchen.
                Z2OneCount.noteProtectionDay(protection: gate.protection)
            }
            .sheet(item: $mealAdd) { target in
                QuickAddView(day: target.day, slotID: target.slotID, planItemID: target.planItemID, planDay: target.planDay)
            }
            .sheet(item: $planTarget) { route in
                PlanMealEditor(route: route, existing: planned.first { $0.id == route.existingID })
            }
            .sheet(isPresented: $showsDaySheet) {
                NewDaySheet(summary: summary, plan: planStore.plan,
                            micros: Z2TileVariant.current()?.showsMicrosInDaySheet == true
                                ? Z2TileVariant.slimMicros(NewTodayMicros.make(meals: todayMeals)) : nil,
                            dayBraked: dayBraked,
                            isRunningDay: isToday && Z2TargetRange.neutralToday(),
                            range: targetRange)
                    .presentationDetents([.medium, .large])
            }
            }
        }
    }

    // MARK: Rückgängig nach Löschen (D108)

    // MARK: GP-0291 Kalorien-Bilanz

    /// Schritte und Verbrauch aus Apple Health nur wie die bisherigen Karten (Stufe 2, Health da, nicht im Schutzfall).
    private var balanceReadsHealth: Bool {
        Z2Activity.showsCards(active: Z2Activity.isActive(), healthAvailable: HealthBridge.isAvailable, gate: gate)
    }

    private var balanceValues: Z2Balance.Values {
        let store: Z2ActivityStore = Z2ActivityStore.shared
        let dayExercises: [ExerciseEntry] = ExerciseRules.showsSection(gate)
            ? ExerciseRules.entries(exercises, on: day).filter { $0 !== pendingExerciseRemoval && !UndoBar.shared.hides($0) }
            : []
        return Z2Balance.values(summary: summary, exercises: dayExercises,
                                healthBurned: balanceReadsHealth ? store.burnedKcal(on: day) : nil,
                                steps: balanceReadsHealth ? store.stepCount(on: day) : nil,
                                showsKcal: Z2Activity.showsBurned(gate))
    }

    /// GP-0300: Sollbereich (nur mit Schalter, bis Niels die Grenzen bestätigt).
    private var targetRange: Z2TargetRange.Range? {
        guard Z2TargetRange.isOn() else { return nil }
        // GP-0302: ein Tag vor der letzten Neu-Berechnung behält den Bereich, der damals galt.
        if let past = Z2RangeHistory.pastRange(on: day, in: Z2RangeHistory.load()) { return past }
        // GP-0343 (H2): das neuere von letzter Wiegung und Rechen-Gewicht („Ziel neu berechnen“).
        return Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first),
                                     protection: gate.protection)
    }

    /// GP-0355 (Video 10.12., C8–C10): ab Werk „Zugeführt / Verbleibend“ und darunter die Nährwerte als eigene Anzeige;
    /// der Archiv-Schalter holt die bisherige Karte zurück (Bilanz-Formen A bis F bzw. Sollbereich-Karte).
    @ViewBuilder private var calorieCard: some View {
        if archiveBalanceCard {
            balanceCard
        } else {
            intakeCard
        }
    }

    private var intakeCard: some View {
        VStack(spacing: style.spacing.m) {
            // GP-0343 (H3): Meldung nach der Angleichung an den Sollbereich (nur mit eingeschaltetem Sollbereich).
            if rangeSyncNote {
                Z2RangeSyncNoteCard { Z2Motion.change { rangeSyncNote = false } }
            }
            Z2IntakeCard(values: Z2Intake.values(summary: summary), plate: dayPlate, range: targetRange, photos: platePhotos,
                         planned: plannedForPlate, reachesProtein: reachesProtein, isFirstDay: isFirstDay,
                         onOpenMeal: { id in editMeal = todayMeals.first { $0.id == id } }, onCamera: onCamera,
                         onOpenDay: { showsDaySheet = true }, isBold: isBold)
            // GP-0374: am ersten Tag gibt es noch nichts zu vergleichen; die Richtwerte stehen in der Tagesübersicht.
            // GP-0376: auch in größter Schrift gleich nach dem Satz, vor der Liste. GP-0379: Eiweiß, Kohlenhydrate
            // und Fett stehen alle im ersten Bild (Video 10.12., C9); antippen öffnet die Tagesübersicht.
            if !isFirstDay {
                Button { showsDaySheet = true } label: { Z2MacroInfoCard(summary: summary, isBrief: true) }
                    .buttonStyle(.plain)
            }
        }
        // Mit Sollbereich (Vorschau) rückt das Tagesziel wie bisher einmal in den Bereich; „Verbleibend“ rechnet danach.
        .onAppear {
            if let range = targetRange { syncTarget(range) }
        }
    }

    /// GP-0375: bei Bedienungshilfen-Schriftgrößen unter Gegessenem und Geplantem die Woche als Zeilen mit Zeichen und Wort.
    /// Oben stehen dann gleich Zahl und Teller.
    @ViewBuilder private var largeTypeRows: some View {
        if isStage2, typeSize.isAccessibilitySize {
            if usesDayPlates, !Z2CalendarZoom.isExpanded(calendarZoom) {
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Text(T("gp374.week.title"))
                        .font(.title3.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    weekStrip
                }
                .padding(.top, style.sectionSpacing)
                .id(Z2StoreShots.weekScrollID)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
            }
        }
    }

    /// GP-0374: noch nie etwas eingetragen: ein leerer Teller mit dem Weg zur Kamera statt einer leeren Liste.
    private var isFirstDay: Bool {
        isStage2 && isToday && visibleMeals.isEmpty && plannedToday.isEmpty && (pendingMeals?.scans.isEmpty ?? true)
    }

    /// Geplantes mit Werten, das heute noch offen ist; es steht als Strichlinie auf dem Teller und zählt nicht mit.
    private var openPlanned: [PlanOccurrence] {
        guard isToday else { return [] }
        return plannedToday.filter { Z2PlannedToday.canEat($0.state) && $0.item.hasValues && $0.item.kcal > 0 }
    }

    private var plannedForPlate: [(kcal: Double, kind: TodayTimeGroups.Kind)] {
        openPlanned.map { (kcal: $0.item.kcal, kind: TodayTimeGroups.kind(for: $0.item.date)) }
    }

    /// GP-0376: Das Geplante bringt auch das Eiweiß ans Ziel; nur, wo Nährwerte mit Zielen gezeigt werden.
    private var reachesProtein: Bool {
        guard ProtectionGate.showsNumbers(.nutrients, gate) else { return false }
        return Z2Intake.plannedReachesProtein(eaten: summary.eatenAmount(.protein),
                                              planned: openPlanned.reduce(0) { $0 + $1.item.protein },
                                              goal: summary.targetAmount(.protein))
    }

    /// GP-0370 (D1/D2): der Tag als Teller, Mahlzeiten in der Reihenfolge des Tages.
    private var dayPlate: Z2PlateDay? {
        let values: Z2Intake.Values = Z2Intake.values(summary: summary)
        let portions: [Z2PlateDay.Portion] = todayMeals.sorted { $0.date < $1.date }.map { meal in
            Z2PlateDay.Portion(id: meal.id, name: NewTodayRows.displayName(meal.name, date: meal.date), kcal: meal.kcal,
                               protein: meal.protein)
        }
        let range: Z2TargetRange.Range? = targetRange
        return Z2PlateDay.make(portions: portions, shownEaten: values.eaten, goal: values.goal, low: range?.low, high: range?.high,
                               planned: openPlanned.map { occurrence in
                                   // Auf dem Stück steht „Abendessen geplant“, nicht der Name des Gerichts.
                                   Z2PlateDay.Portion(id: occurrence.item.id,
                                                      name: T(TodayTimeGroups.kind(for: occurrence.item.date).titleKey),
                                                      kcal: occurrence.item.kcal,
                                                      protein: occurrence.item.protein)
                               })
    }

    private var platePhotos: [UUID: UIImage] {
        var out: [UUID: UIImage] = [:]
        for meal in todayMeals {
            if let image = Z2PlateImages.image(id: meal.id, data: meal.photo) { out[meal.id] = image }
        }
        for occurrence in openPlanned {
            if let image = Z2PlateImages.image(id: occurrence.item.id, data: occurrence.item.photo) { out[occurrence.item.id] = image }
        }
        return out
    }

    // MARK: GP-0370 Geplantes

    private var plannedToday: [PlanOccurrence] {
        guard !planned.isEmpty else { return [] }
        return DiaryPlanning.occurrences(on: day, items: planned, mealIDs: Set(meals.map(\.id)))
    }

    /// Geplantes für den gewählten Tag, vor dem, was schon eingetragen ist.
    @ViewBuilder private var plannedRows: some View {
        if isStage2, !plannedToday.isEmpty {
            Text(T("plan3.block.title"))
                .id(Z2StoreShots.plannedScrollID)
                .font(.title3.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .padding(.top, style.sectionSpacing)
                .accessibilityAddTraits(.isHeader)
                .z2RowClear(space: Self.listSpace, barTop: pageHeight, fade: Z2FirstMealRow.fade)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
            ForEach(plannedToday) { occurrence in
                Z2PlannedRow(occurrence: occurrence, showsNumbers: rowsShowNumbers,
                             onEat: { eatPlanned(occurrence) }, onSkip: { skipPlanned(occurrence) },
                             onReopen: { DiaryPlanning.reopen(occurrence.item, day: occurrence.day, context: context) },
                             onEdit: { planTarget = .edit(from: .diary, occurrence: occurrence) })
                    .z2RowClear(space: Self.listSpace, barTop: pageHeight, fade: Z2FirstMealRow.fade, inset: Z2FirstMealRow.nameInset)
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
            }
        }
    }

    /// Mit Werten sofort als Mahlzeit eintragen; nur mit Namen („Restaurant“) öffnet „Eintragen“ für diese Planposition.
    private func eatPlanned(_ occurrence: PlanOccurrence) {
        let item: PlannedMeal = occurrence.item
        if let meal = DiaryPlanning.eaten(item, day: occurrence.day, in: context) {
            dayAsk.log(meal, planItemID: item.id, planDay: occurrence.day, in: context)
            return
        }
        let slotID: String = MealSlots.resolvedID(slotID: item.slotID, date: item.date, in: MealSlots.decode(slotsRaw))
        mealAdd = Z2MealGroups.AddTarget(day: occurrence.day, slotID: slotID, planItemID: item.id, planDay: occurrence.day)
    }

    private func skipPlanned(_ occurrence: PlanOccurrence) {
        let reopen = DiaryPlanning.skip(occurrence.item, day: occurrence.day, context: context)
        MealUndo.shared.registerSkipped(occurrence.item.name, reopen: reopen)
        Haptics.tick()
    }

    @ViewBuilder private var balanceCard: some View {
        if let range = targetRange {
            // Feld 1: Kalorien gegen den Sollbereich; Feld 2: Nährwerte nur zur Orientierung.
            VStack(spacing: style.spacing.s) {
                if !rangeIntroSeen {
                    Z2RangeIntroCard { Z2Motion.change { rangeIntroSeen = true } }
                }
                // GP-0343 (H3): einmalige, ruhige Meldung, wenn das Tagesziel in den Bereich gerückt wurde.
                if rangeSyncNote {
                    Z2RangeSyncNoteCard { Z2Motion.change { rangeSyncNote = false } }
                }
                Z2RangeCard(range: range, eaten: balanceValues.eaten, hasEstimates: summary.hasEstimates,
                            isRunningDay: isToday && Z2TargetRange.neutralToday(),
                            targetKcal: summary.targets.kcal,
                            targetBraked: dayBraked,
                            showsCapsule: previewHome) { showsDaySheet = true }
                if previewHome {
                    Button {
                        showsGoalRange = true
                    } label: {
                        Label(T("gp321.editRange"), systemImage: "slider.horizontal.3")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(style.primaryText.color)
                }
                Z2MacroInfoCard(summary: summary)
            }
            .onAppear { syncTarget(range) }
        } else {
            balanceOnlyCard
        }
    }

    private func syncTarget(_ range: Z2TargetRange.Range) {
        // GP-0344: Entscheidung in `Z2TargetRange.syncStep` (testbar). Ein aus der Sicherung wiederhergestellter Merker
        // verhindert eine zweite Änderung des wiederhergestellten Tagesziels.
        guard let step = Z2TargetRange.syncStep(plan: planStore.plan, range: range, protection: gate.protection,
                                                alreadySynced: rangeTargetSynced, isToday: isToday) else { return }
        rangeTargetSynced = true
        guard let next = step.plan else { return }
        planStore.pendingReason = .kcal
        planStore.plan = next
        // GP-0343 (H3): nie still; Tempo ist in `synced` schon passend gesetzt. Die Karte steht in `balanceCard`, aus der
        // diese Angleichung aufgerufen wird (`step.showsNote`).
        rangeSyncNote = true
    }

    private var balanceOnlyCard: some View {
        // GP-0351 (Vorschau „Nährwerte als eigenes Feld“): Feld 1 Bilanz ohne Nährwerte, darunter Feld 2 nur zur
        // Orientierung (dieselbe Karte wie mit Sollbereich). Ohne Schalter wie bisher.
        let separate: Bool = macroFieldShown
        return VStack(spacing: style.spacing.s) {
            Z2BalanceCard(values: balanceValues, variant: Z2Balance.variant(), onOpenDay: { showsDaySheet = true },
                          showsMacros: !separate)
            if separate {
                Z2MacroInfoCard(summary: summary)
            }
        }
        .task(id: HealthMerge.dayKey(day)) {
            guard balanceReadsHealth else { return }
            await Z2ActivityStore.shared.load(day: day)
        }
    }

    private var mealUndoRow: some View {
        HStack {
            Text(pendingExerciseRemoval != nil ? T("ns.today.exerciseRemoved") : T("ns.today.mealRemoved"))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
            Spacer(minLength: style.spacing.s)
            Button(T("ns.saved.undo")) {
                Z2Motion.change { pendingMealRemoval = nil; pendingExerciseRemoval = nil }
            }
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.borderless)
        }
        .surfaceCard()
    }

    private func removeMealLater(_ meal: Meal) {
        commitMealRemoval()
        commitExerciseRemoval()
        // D199: Stufe 2 nutzt die eine Leiste unten (8 Sekunden) statt der Zeile in der Liste.
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater([meal], text: T("ns.today.mealRemoved"), in: context) }
            return
        }
        Z2Motion.change { pendingMealRemoval = meal }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if pendingMealRemoval === meal { commitMealRemoval() }
        }
    }

    private func commitMealRemoval() {
        guard let meal = pendingMealRemoval else { return }
        pendingMealRemoval = nil
        EntryService(context: context).removeAndSave(meal)
    }

    private func removeExerciseLater(_ entry: ExerciseEntry) {
        commitMealRemoval()
        commitExerciseRemoval()
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater([entry], text: T("ns.today.exerciseRemoved"), in: context) }
            return
        }
        Z2Motion.change { pendingExerciseRemoval = entry }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if pendingExerciseRemoval === entry { commitExerciseRemoval() }
        }
    }

    private func commitExerciseRemoval() {
        guard let entry = pendingExerciseRemoval else { return }
        pendingExerciseRemoval = nil
        context.delete(entry)
        SaveTrouble.save(context)
    }

    private var rowInsets: EdgeInsets {
        EdgeInsets(top: style.spacing.s, leading: Self.margin, bottom: style.spacing.s, trailing: Self.margin)
    }

    /// Seitenrand wie auf allen Hauptseiten.
    private static let margin: CGFloat = 20

    /// Mahlzeiten in der Reihenfolge des Tages, eine Liste ohne Karten (GP-0374).
    private var eatenMeals: [Meal] { todayMeals.sorted { $0.date < $1.date } }

    /// Steht die Mahlzeit am Anfang oder Ende der Liste? (Die Linie steht nur zwischen den Zeilen.)
    private func groupEdge(_ meal: Meal) -> (first: Bool, last: Bool) {
        let list: [Meal] = isStage2 ? eatenMeals : todayMeals
        return (list.first?.id == meal.id, list.last?.id == meal.id)
    }

    private func segmentInsets(isFirst: Bool, isLast: Bool) -> EdgeInsets {
        EdgeInsets(top: 0, leading: Self.margin, bottom: isLast ? style.spacing.s : 0, trailing: Self.margin)
    }

    // MARK: Kopf

    /// Alter Kopf (GP-0293): gilt nur ohne `Z2TodayHead`; mit dem neuen Kopf steht alles in `topBar`.
    private var header: some View {
        HStack(alignment: .top, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(isToday ? T("today.today") : day.shown(.dateTime.weekday(.wide)))
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                Text(day.shown(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            // GP-0181 (Masterplan Nr. 1, E11): ganzer Kalender (Woche, Monat, Jahr) leicht einblenden, nur Stufe 2.
            // GP-0293 (Soll-Video, Paket 1): vorläufiges GainPlate-Zeichen rechts oben; das endgültige Logo entscheidet Niels.
            // Bei Bedienungshilfen-Schriftgrößen braucht die Überschrift den Platz; das Zeichen ist nur Schmuck.
            if Z2Balance.isOn(), !typeSize.isAccessibilitySize {
                Z2HeaderMark()
            }
            if calendarOn {
                Button {
                    Z2Motion.change {
                        if !Z2CalendarZoom.isExpanded(calendarZoom) { calendarAnchor = day }
                        calendarZoom = Z2CalendarZoom.nextInline(calendarZoom)
                    }
                } label: {
                    Image(systemName: calendarZoom == .year ? "calendar.badge.minus" : "calendar")
                        .font(.title3)
                        .foregroundColor(style.primaryText.color)
                        .frame(minWidth: 44, minHeight: 44)
                        // GP-0279 (Bedienhilfen-Prüfung 9.12.: „Hit area is too small“): ganze 44×44 antippbar, nicht nur das Symbol.
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(calendarZoom == .year ? T("gp292.collapse") : T("gp292.expand"))
                .accessibilityHint(T("gp292.expand.hint"))
            }
        }
        // GP-0261: nur Bildschirmfotos (`-shotCalendarZoom month`): Kalender gleich aufgeklappt, nur Stufe 2.
        .onAppear {
            if calendarOn, let shot = Z2StoreShots.calendarZoom() {
                calendarAnchor = day
                calendarZoom = shot
            }
        }
    }

    // MARK: GP-0298 Kopf: Wortmarke, Kalender-Symbol, Wochenleiste

    /// Wochenleiste oder aufgeklappter Monat/Jahr an Ort und Stelle (GP-0292/0298).
    /// GP-0355 (Video 10.12., B5–B7): mit dem neuen Kopf darunter eine Zeile „Heute“ (zurück zum heutigen Tag).
    /// GP-0378 (Auswahl des Inhabers 13.12., Punkt 2): Aus der Woche wird hier der Monat, kein eigenes Blatt. Der Rest der Seite
    /// rutscht ganz unter den sichtbaren Bereich, damit unter dem Kalender nichts angeschnitten steht.
    @ViewBuilder private var calendarRow: some View {
        if isCalendarOpen {
            // Aufgeklappt ohne eigenes Fenster; Tag wählen passiert hier.
            VStack(spacing: style.spacing.m) {
                Z2CalendarPanel(dates: visibleMeals.map(\.date), selected: day, zoom: $calendarZoom,
                                anchor: $calendarAnchor, inline: Z2TodayHead.isOn(),
                                marks: isStage2 ? calendarMarks : nil, titleOutside: Z2TodayHead.isOn()) { picked in
                    applyCalendar(Z2TodayCalendar.picked(picked, in: calendarState, today: .now,
                                                         calendar: Z2CalendarZoom.calendar()))
                }
                // GP-0381: unter dem Monat der angetippte Tag; der Kalender bleibt bis „OK“ offen.
                if Z2TodayHead.isOn(), isStage2, calendarZoom == .month {
                    Z2CalendarDay(title: isToday ? T("gp355.today") : day.shown(.dateTime.weekday(.wide).day().month(.wide)),
                                  energy: calendarDayEnergy, meals: eatenMeals, showsNumbers: rowsShowNumbers,
                                  plate: showsNumbers ? dayPlate : nil, photos: platePhotos) { editMeal = $0 }
                }
                if Z2TodayHead.isOn() { calendarActions }
            }
            .frame(minHeight: Z2TodayHead.isOn() ? pageHeight : 0, alignment: .top)
        } else if calendarOn, Z2TodayHead.isOn() {
            VStack(spacing: style.spacing.xs) {
                // Größte Schrift: die Woche steht als Zeilen unter der Liste (`largeTypeRows`).
                if !(usesDayPlates && typeSize.isAccessibilitySize) { weekStrip }
                calendarActions
            }
        } else {
            weekStrip
        }
    }

    private var calendarDayEnergy: String? {
        guard rowsShowNumbers, !todayMeals.isEmpty else { return nil }
        return T("nt3.row.kcal", ApproxDisplay.kcalNumber(todayMeals.totals.kcal, estimate: todayMeals.hasEstimates))
    }

    /// Monat oder Jahr sind an Ort und Stelle aufgeklappt.
    private var isCalendarOpen: Bool { calendarOn && Z2CalendarZoom.isExpanded(calendarZoom) }

    /// GP-0355: heutiger Stand des aufklappbaren Kalenders als Modell (`Z2TodayCalendar`).
    private var calendarState: Z2TodayCalendar.State {
        Z2TodayCalendar.State(selectedDay: selectedDay, month: calendarAnchor, isOpen: Z2CalendarZoom.isExpanded(calendarZoom))
    }

    /// Übernimmt einen neuen Stand: gewählter Tag, angezeigter Monat, auf oder zu (zu = Wochenleiste).
    private func applyCalendar(_ next: Z2TodayCalendar.State) {
        Z2Motion.change {
            selectedDay = next.selectedDay
            calendarAnchor = next.month
            if !next.isOpen {
                calendarZoom = .week
            } else if !Z2CalendarZoom.isExpanded(calendarZoom) {
                calendarZoom = .month
            }
        }
    }

    /// GP-0355 (B5/B6): „Heute“ (sichtbar, wenn ein anderer Tag gewählt oder ein anderer Monat offen ist). „OK“
    /// steht im Kopf (`calendarDone`).
    /// Eigene Knopf-Form `.borderless`: in einer Listenzeile machen Knöpfe mit der Standard-Form sonst die ganze Zeile zu
    /// einer Tippfläche (Ursache des Kalender-Fehlers aus Video 10, siehe `Z2CalendarPanel`).
    @ViewBuilder private var calendarActions: some View {
        let state: Z2TodayCalendar.State = calendarState
        let cal: Calendar = Z2CalendarZoom.calendar()
        // „Heute“ steht schon als Titel da, wenn der heutige Tag gewählt und sein Monat zu sehen ist: dann kein Knopf dazu.
        let isAlreadyThere: Bool = isToday && cal.isDate(calendarAnchor, equalTo: .now, toGranularity: .month)
        let showsToday: Bool = !isAlreadyThere && Z2TodayCalendar.showsTodayButton(state, today: .now, calendar: cal)
        if showsToday {
            HStack(spacing: style.spacing.s) {
                Button {
                    applyCalendar(Z2TodayCalendar.backToToday(state, today: .now, calendar: cal))
                } label: {
                    Label(T("gp355.today"), systemImage: "arrow.uturn.backward")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .padding(.horizontal, style.spacing.m)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(style.card.color, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.borderless)
                .accessibilityHint(T("gp355.today.hint"))
                Spacer(minLength: 0)
            }
        }
    }

    /// GP-0355 (Video 10.12., B2/B3), GP-0375: eine Kopfzeile. Links der Titel, ganz rechts das Kalender-Symbol als runder
    /// Knopf, bei offenem Kalender daneben „OK“; der Titel nennt dann den Monat oder das Jahr. Die Serie (Blatt) steht nur
    /// noch mit dem Archiv-Schalter neben dem Titel.
    /// Zeichen und Name der App stehen auf „Willkommen“, nicht mehr hier.
    private var topBar: some View {
        HStack(alignment: .center, spacing: style.spacing.s) {
            dateTitle
                .layoutPriority(1)
            Spacer(minLength: 0)
            if calendarOn { calendarToggle }
            if isCalendarOpen { calendarDone }
        }
        .z2OnTop(in: Self.listSpace) { top in
            listMarks.head = top
            settleEatenDistance()
        }
        .onDisappear { listMarks.head = nil }
        .onAppear {
            if calendarOn, let shot = Z2StoreShots.calendarZoom() {
                calendarAnchor = day
                calendarZoom = shot
            }
        }
    }

    /// GP-0378: klappt den Kalender zu, die Wahl bleibt (Video 10.12., B5: „ein deutliches OK oder Schließen“).
    private var calendarDone: some View {
        Button { applyCalendar(Z2TodayCalendar.confirmed(calendarState)) } label: {
            Text(T("gp355.calendar.ok"))
                .font(.body.weight(.semibold))
                .foregroundColor(style.accentTint.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                // In den größten Schriften braucht der Monat den Platz.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityHint(T("gp355.calendar.ok.hint"))
    }

    /// Kalender-Symbol (GP-0356, Auswahl 13.12., Punkt 2): zyklisch Woche → Monat → Jahr → Woche
    /// (`Z2TodayCalendar.nextZoom`), alles an Ort und Stelle.
    private var calendarToggle: some View {
        Button {
            let cal: Calendar = Z2CalendarZoom.calendar()
            switch Z2TodayCalendar.nextZoom(calendarZoom) {
            case .month:
                applyCalendar(Z2TodayCalendar.toggled(calendarState, today: .now, calendar: cal))
            case .year:
                Z2Motion.change { calendarZoom = .year }
            case .week:
                applyCalendar(Z2TodayCalendar.confirmed(calendarState))
            }
        } label: {
            Z2RoundIcon(symbol: Z2TodayCalendar.symbol(calendarZoom), isOn: Z2CalendarZoom.isExpanded(calendarZoom))
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T(Z2TodayCalendar.symbolLabelKey(calendarZoom)))
        .accessibilityHint(T("gp298.calendar.hint"))
    }

    /// Serie sichtbar (Schutz und eigener Schalter wie bisher).
    private var showsStreak: Bool {
        Z2StreakSwitch.shows(streakAllowed: Z2Streak.shows(stage2: Z2Streak.isStage2(), plan: planStore.plan, gate: gate),
                             hidden: streakHidden)
    }

    /// Datum der Kopfzeile; die Serie daneben nur mit dem Archiv-Schalter (GP-0355, B2). Bei größter Schrift darunter.
    private var dateTitle: some View {
        Z2XxlStack(alignment: .center, spacing: style.spacing.s) {
            dayLineText
            if archiveStreak, showsStreak {
                Z2StreakChip(dates: visibleMeals.map(\.date))
            }
        }
    }

    /// GP-0355 (B3): das Datum selbst ist die Überschrift, in der Form des Geräts (`Z2TodayHeader.dateLine`).
    /// Vorgelesen wird „Heute, …“, wenn der heutige Tag gezeigt wird.
    private var dayLineText: some View {
        let line: String = Z2TodayHeader.dateLine(day)
        // GP-0374: „Heute“ groß wie auf allen Hauptseiten; ein anderer Tag mit kurzem Datum. Welcher Tag es ist, zeigt die
        // Wochenleiste darunter; vorgelesen wird immer das ganze Datum.
        // GP-0378: Bei offenem Kalender ist der Titel der gezeigte Monat oder das Jahr; kleiner, damit in den größten Schriften
        // kein Monatsname zerbricht.
        let period: String? = isCalendarOpen ? Z2CalendarPanel.periodTitle(calendarAnchor, zoom: calendarZoom) : nil
        let shown: String = isToday ? T("gp355.today") : day.shown(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        let spoken: String = isToday ? T("gp298.dayLine.today", line) : line
        return Text(period ?? shown)
            .font(.system(size: min(titleSize, period == nil ? 56 : 36), weight: .semibold))
            .foregroundColor(style.primaryText.color)
            // GP-0360 (Design-Prüfung 16.12.): einzeilig, ruhiger Kopf; bei großer Schrift darf es umbrechen.
            .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
            .minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(period ?? spoken)
            .accessibilityAddTraits(.isHeader)
    }

    /// GP-0181: Kalender zum Zoomen und wochenweises Blättern der Leiste, nur Stufe 2.
    private var calendarOn: Bool { Z2CalendarZoom.isOn() }

    /// GP-0181: Wochenleiste um eine Woche verschieben (gleicher Wochentag, nie nach heute).
    private func shiftStrip(_ weeks: Int) {
        guard weeks != 0 else { return }
        let moved: Date = Z2CalendarZoom.shiftWeek(day, by: weeks, today: .now)
        Z2Motion.change { selectedDay = Calendar.app.isDateInToday(moved) ? nil : moved }
    }

    // MARK: Serie (GP-0117)

    /// Kopf mit dem Serien-Zähler rechts (nur Stufe 2, nie im Schutzfall und in der Pause; Regel in `Z2Streak`).
    @ViewBuilder private var headerWithStreak: some View {
        // GP-0175: Serie lässt sich ausblenden (Schalter im Serien-Blatt und unter „Heute anpassen“).
        if Z2StreakSwitch.shows(streakAllowed: Z2Streak.shows(stage2: Z2Streak.isStage2(), plan: planStore.plan, gate: gate),
                                hidden: streakHidden) {
            HStack(alignment: .top, spacing: style.spacing.s) {
                header
                Z2StreakChip(dates: visibleMeals.map(\.date))
            }
        } else {
            header
        }
    }

    // MARK: Wochenleiste

    /// Stufe 2 (D195): Montag zuerst, Kürzel „Mo Di …“, gerundete Zahlen.
    private var isStage2: Bool { SurfaceStyle.isStage2() }

    /// Sieben Tage der Woche; Punkt = Tag hat Einträge, Ring = heute, gefüllt = gewählter Tag. Zeigt keine Zahlen.
    private var weekStrip: some View {
        // D241: Punkt und Ring aller sieben Tage in einem Durchgang über die Einträge.
        // GP-0181: In Stufe 2 folgt die Leiste dem gewählten Tag (blättern per Wischen oder Kalender).
        let days: [Date] = NewTodayWeek.stripDays(containing: calendarOn ? day : .now, stage2: isStage2)
        let info: [Z2OneCount.RingMark] = stripMarks(days)
        return Group {
            if usesDayPlates, typeSize.isAccessibilitySize {
                // GP-0375: die Tage bis heute als Zeilen, der neueste zuletzt; kommende Tage hätten nichts zu zeigen.
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(days.enumerated()), id: \.element) { index, d in
                        if d <= .now { weekDay(d, mark: info[index]) }
                    }
                }
            } else {
                HStack(spacing: usesDayPlates ? 0 : style.spacing.xs) {
                    ForEach(Array(days.enumerated()), id: \.element) { index, d in
                        weekDay(d, mark: info[index])
                    }
                }
                .frame(maxWidth: .infinity)
                // Sieben Kreise passen bei Bedienungshilfen-Schriftgrößen nicht nebeneinander; jeder Tag hat einen eigenen Vorlesetext.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 20).onEnded { value in
            // Große Schrift: dort stehen die Tage untereinander; Wochen blättert der Kalender.
            if calendarOn, !(usesDayPlates && typeSize.isAccessibilitySize) { shiftStrip(Z2CalendarZoom.swipeWeeks(translation: value.translation.width)) }
        })
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("np45.week.a11y"))
        .accessibilityHint(calendarOn ? T("gp181.week.hint") : "")
        .accessibilityAdjustableAction { direction in
            guard calendarOn else { return }
            shiftStrip(direction == .increment ? 1 : -1)
        }
    }

    /// GP-0376: ab Werk Wochentag, Tag und ein Zeichen (die Teller der Woche stehen im Fortschritt); Balken und Kapseln nur in
    /// der Vorschau.
    private var usesDayPlates: Bool { isStage2 && previewWeekStyle == .standard }

    @ViewBuilder
    private func weekDayPlate(_ d: Date, mark: Z2OneCount.RingMark, selected: Bool, today: Bool) -> some View {
        let shown: Z2DayMark? = dayMarks([d], withPlates: typeSize.isAccessibilitySize, rings: [mark])[Calendar.app.startOfDay(for: d)]
        let title: String = NewTodayWeek.weekdayLabel(d) + "\u{00A0}" + d.shown(.dateTime.day())
        if typeSize.isAccessibilitySize {
            Z2DayRow(title: title, mark: shown, isToday: today, isSelected: selected)
        } else {
            VStack(spacing: 2) {
                Text(NewTodayWeek.weekdayLabel(d))
                    .font(.footnote.weight(selected ? .semibold : .regular))
                    .foregroundColor(selected ? style.accentTint.color : style.secondaryText.color)
                Text(d.shown(.dateTime.day()))
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
                    .foregroundColor(selected || today ? style.accentTint.color : style.primaryText.color)
                if isBold {
                    Z2BoldDaySign(mark: shown, isToday: today, progress: showsNumbers ? mark.progress : nil)
                } else {
                    Z2DaySign(mark: shown, side: 15, isToday: today)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: min(style.cardRadius, 16), style: .continuous).fill(Z2PlateTone.accentSoft.color)
                }
            }
            .contentShape(Rectangle())
        }
    }

    /// Tage für Woche, Monat und Jahr: eingetragen, Lage nach der einen Zählung und, wo gebraucht, der Füllstand (ohne Fotos).
    /// Ohne Zahlen (Schutzfall, zahlenarm) nur „eingetragen“, keine Wertung und kein Anteil.
    private func dayMarks(_ days: [Date], withPlates: Bool, rings: [Z2OneCount.RingMark]? = nil) -> [Date: Z2DayMark] {
        let cal: Calendar = .app
        let marks: [Z2OneCount.RingMark] = rings ?? stripMarks(days)
        guard let first = days.min(), let last = days.max(),
              let end = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: last)) else { return [:] }
        let start: Date = cal.startOfDay(for: first)
        let byDay: [Date: [Meal]] = withPlates && showsNumbers
            ? Dictionary(grouping: visibleMeals.filter { $0.date >= start && $0.date < end }) { cal.startOfDay(for: $0.date) } : [:]
        let current: Z2TargetRange.Range? = byDay.isEmpty ? nil : Z2TargetRange.isOn()
            ? Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first), protection: gate.protection)
            : nil
        let history: [Z2RangeHistory.Entry] = byDay.isEmpty ? [] : Z2RangeHistory.load()
        var out: [Date: Z2DayMark] = [:]
        for (index, d) in days.enumerated() where index < marks.count {
            let key: Date = cal.startOfDay(for: d)
            let mark: Z2OneCount.RingMark = marks[index]
            if let list = byDay[key], !list.isEmpty {
                out[key] = Z2DayMark.make(meals: list, level: showsNumbers ? mark.level : nil, range: Z2RangeHistory.pastRange(on: d, in: history) ?? current,
                                          target: planStore.plan?.kcalTarget ?? 0, withPhotos: false)
            } else {
                out[key] = Z2DayMark(has: mark.has, level: showsNumbers ? mark.level : nil, plate: nil)
            }
        }
        return out
    }

    private func calendarMarks(_ days: [Date], _ withPlates: Bool) -> [Date: Z2DayMark] {
        dayMarks(days, withPlates: withPlates)
    }

    /// GP-0349: Ringe nach derselben Zählung wie Fortschritt und Wochenbericht (neue Oberfläche, Stufe 2): voll in der
    /// Akzentfarbe nur „im Sollbereich“ bzw. „im Tagesziel“; darüber, Ziel über dem Bereich oder nicht gewertet grau.
    /// Stufe 1 und ohne Bereich wie bisher (Anteil am Tagesziel).
    private func stripMarks(_ days: [Date]) -> [Z2OneCount.RingMark] {
        let plain: () -> [Z2OneCount.RingMark] = {
            NewTodayWeek.stripInfo(for: days, plan: planStore.plan, meals: meals).map {
                Z2OneCount.RingMark(has: $0.has, progress: $0.progress, neutral: false, countedIn: false)
            }
        }
        guard let mode = Z2OneCount.mode() else { return plain() }
        let range: Z2TargetRange.Range? = mode == .range
            ? Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first),
                                    protection: gate.protection)
            : nil
        if mode == .range, range == nil { return plain() }
        // GP-0350: vergangene Tage gegen ihr damaliges Tagesziel (`Z2DayTargets`, einmal je Inhalt geladen).
        return Z2OneCount.ringMarks(Z2OneCount.bars(for: days, meals: meals, plan: planStore.plan,
                                                    dayTargets: Z2DayTargets.load()), mode: mode, range: range,
                                    history: Z2RangeHistory.load(), excluded: Z2OneCount.excludedDays(),
                                    isBudget: Z2OneCount.isBudget(planStore.plan))
    }

    private func weekDay(_ d: Date, mark: Z2OneCount.RingMark) -> some View {
        let has: Bool = mark.has
        let progress: Double = mark.progress
        let selected: Bool = Calendar.app.isDate(d, inSameDayAs: day)
        let today: Bool = Calendar.app.isDateInToday(d)
        let name: String = d.shown(.dateTime.weekday(.wide).day().month(.wide))
        let base: String = today ? T("np45.day.today", name) : (has ? T("np45.day.entries", name) : T("np45.day.none", name))
        // GP-0349: der Begriff der gültigen Zählung auch beim Vorlesen (nur Tage, die so zählen; nie im Schutzfall).
        let label: String = mark.countedIn && showsNumbers
            ? base + ", " + T(Z2OneCount.mode() == .range ? "gp300.word.inside" : "gp330.zone.in") : base
        let ringColor: Color = mark.neutral ? style.secondaryText.color : style.kcalAccent.color
        return Button {
            selectedDay = today ? nil : d
        } label: {
            if previewWeekStyle == .capsules {
                weekCapsule(d, has: has, selected: selected, today: today)
            } else if usesDayPlates {
                weekDayPlate(d, mark: mark, selected: selected, today: today)
            } else {
                weekDayCircle(d, has: has, progress: progress, selected: selected, today: today, ringColor: ringColor)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityHint(T("ns.week.hint"))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// GP-0334 (Vorschau „Woche als Kapseln“, Kalender Platz 4): hohe Kapsel mit Kürzel, Zahl und Punkt an Tagen mit
    /// Einträgen. Der Punkt heißt nur „eingetragen“, nie „erreicht“; darum auch im Schutzfall ohne Wertung.
    private func weekCapsule(_ d: Date, has: Bool, selected: Bool, today: Bool) -> some View {
        let fg: Color = selected ? style.primaryButtonText.color : style.primaryText.color
        return VStack(spacing: style.spacing.xs) {
            Text(isStage2 ? NewTodayWeek.weekdayLabel(d) : d.shown(.dateTime.weekday(.narrow)))
                .font(.caption2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundColor(selected ? fg : style.secondaryText.color)
            Text(d.shown(.dateTime.day()))
                .font(.system(.subheadline, design: style.numberDesign).weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundColor(fg)
            // Punkt wie in der bisherigen Leiste (nur „eingetragen“); kein Haken, der nach „geschafft“ aussieht.
            Circle()
                .fill(selected ? fg : style.kcalAccent.color)
                .frame(width: 6, height: 6)
                .opacity(has ? 1 : 0)
                .accessibilityHidden(true)
        }
        .padding(.vertical, style.spacing.s)
        .frame(maxWidth: .infinity, minHeight: 64)
        .background(Capsule().fill(selected ? style.primaryButtonFill.color : Color.clear))
        .overlay(Capsule().strokeBorder(today ? style.kcalAccent.color : style.cardBorder.color, lineWidth: today ? 2 : 1))
        .contentShape(Capsule())
    }

    /// `ringColor`: GP-0349 (eine Zählung): Akzentfarbe nur für Tage, die „im Sollbereich“ bzw. „im Tagesziel“ zählen.
    private func weekDayCircle(_ d: Date, has: Bool, progress: Double, selected: Bool, today: Bool,
                               ringColor: Color) -> some View {
        VStack(spacing: style.spacing.xs) {
            Text(isStage2 ? NewTodayWeek.weekdayLabel(d) : d.shown(.dateTime.weekday(.narrow)))
                .font(.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundColor(style.secondaryText.color)
            ZStack {
                Circle()
                    .fill(selected ? style.primaryButtonFill.color : Color.clear)
                Circle()
                    .strokeBorder(today ? style.kcalAccent.color : style.cardBorder.color, lineWidth: today ? 2 : 1)
                // Tagesring: wie weit das Kalorienziel an diesem Tag erreicht ist; nur wo Zahlen gezeigt werden (D254).
                if !previewWeekBars,
                   let ring = Z2WeekRings.ring(stage2: isStage2, showsNumbers: showsNumbers, has: has, progress: progress) {
                    if ring.showsTrack {
                        Circle()
                            .stroke(style.kcalAccent.color.opacity(0.18), lineWidth: 3)
                            .padding(1.5)
                    }
                    if let fill = ring.fill {
                        Circle()
                            .trim(from: 0, to: fill)
                            .stroke(ringColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .padding(1.5)
                    }
                }
                Text(d.shown(.dateTime.day()))
                    .font(.system(.subheadline, design: style.numberDesign).weight(.semibold))
                    .monospacedDigit()
                    .foregroundColor(selected ? style.primaryButtonText.color : style.primaryText.color)
            }
            .frame(width: 36, height: 36)
            // GP-0333 (Vorschau „Wochenleiste mit Balken“): kleiner Balken je Tag statt Ring um die Zahl.
            if previewWeekBars,
               let ring = Z2WeekRings.ring(stage2: isStage2, showsNumbers: showsNumbers, has: has, progress: progress) {
                ZStack(alignment: .leading) {
                    Capsule().fill(ring.showsTrack ? style.cardBorder.color : Color.clear)
                    Capsule().fill(ringColor).frame(width: 24 * (ring.fill ?? 0))
                }
                .frame(width: 24, height: 5)
                .accessibilityHidden(true)
            } else {
                Circle()
                    .fill(has ? style.kcalAccent.color : Color.clear)
                    .frame(width: 6, height: 6)
            }
        }
        // D104: mindestens 44 Punkte hoch antippbar (Apple-Richtwert).
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
    }

    // MARK: Hintergrund-Auswertung (P4)

    @ViewBuilder
    private var pendingCards: some View {
        // Nur Bildschirmfotos: Die neue Gestaltung zeigt die Beispielkarte dort, wo echte Karten stehen.
        if isBold, let sample = Z2ErrorStates.shotPhotoError(), let notice = photoNotice(card: .failed, error: sample) {
            Z2PhotoNoticeCard(image: Z2ErrorStates.sampleImage(), notice: notice, onStep: { _ in }, onRemove: {})
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        }
        if let pendingMeals {
            ForEach(pendingMeals.scans) { pending in
                photoCard(pending, store: pendingMeals)
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
            }
        }
    }

    /// Neue Gestaltung (`LookVariant`): gescheitertes oder abgelehntes Foto als eigene Karte; sonst die bisherige Zeile.
    @ViewBuilder
    private func photoCard(_ pending: PendingScan<MealAnalysis>, store: PendingMeals) -> some View {
        if let notice = photoNotice(card: PendingCard.make(pending.state), error: Self.failure(pending.state)) {
            Z2PhotoNoticeCard(image: pending.images.first, notice: notice, onStep: { step in
                switch step {
                case .retry: store.retry(pending.id)
                case .enterOtherWay: onAdd?()
                case .newPhoto:
                    // Dieses Foto lässt sich nicht verwenden; das neue tritt an seine Stelle.
                    store.remove(pending.id)
                    onCamera?()
                }
            }, onRemove: { store.remove(pending.id) })
        } else {
            pendingCard(pending, store: store)
        }
    }

    private func photoNotice(card: PendingCard, error: AnalysisError?) -> Z2PhotoNotice? {
        guard isBold, Z2ErrorStates.isOn() else { return nil }
        return Z2PhotoNotice.make(card: card, error: error, canTakePhoto: onCamera != nil)
    }

    private static func failure(_ state: PendingScan<MealAnalysis>.State) -> AnalysisError? {
        if case .failed(let reason) = state { return reason }
        return nil
    }

    private func pendingCard(_ pending: PendingScan<MealAnalysis>, store: PendingMeals) -> some View {
        var error: AnalysisError?
        if case .failed(let reason) = pending.state { error = reason }
        // GP-0266: fertige Karte in Stufe 2 mit Werten und „Eintragen“ (Foto = 3 Tipps).
        var summary: String?
        var hint: String?
        if Z2CardBook.isOn(), case .done(let output) = pending.state, output.isFood {
            summary = Z2CardBook.summary(name: output.mealName, total: output.total, showsNumbers: showsNumbers)
            hint = Z2CardBook.hint(total: output.total, showsNumbers: showsNumbers)
        }
        // GP-0270: direkt nur heute, mit Foto von heute und ohne wartendes anderes Ziel.
        let direct: Bool = summary != nil && onBookPending != nil
            && Z2CardBook.offersDirect(started: pending.started, viewingToday: isToday, targetPending: Z2CardBook.targetPending)
            && store.target(for: pending.id) == nil
            // N2: nach einer Reise zählt der Kalendertag der Aufnahme.
            && store.captured(pending.id).map { Calendar.app.isDateInToday($0) } ?? true
        // N2: Foto nicht von eben: Tag, Mahlzeit und Uhrzeit der Aufnahme stehen vor dem Eintragen auf der Karte.
        let target: PendingStore.Target? = store.target(for: pending.id)
        let entryNote: String? = Z2EntryDay.photoNote(day: target?.day, slotID: target?.slotID, captured: store.captured(pending.id))
        return pendingRow(image: pending.images.first, card: PendingCard.make(pending.state), error: error, summary: summary,
                          hint: hint, entryNote: entryNote,
                          onOpen: { onOpenPending?(pending) },
                          onBook: direct ? { onBookPending?(pending) } : nil,
                          onRetry: { store.retry(pending.id) },
                          onRemove: { store.remove(pending.id) })
    }

    private func pendingRow(image: UIImage?, card: PendingCard, error: AnalysisError?, summary: String? = nil, hint: String? = nil,
                            entryNote: String? = nil,
                            onOpen: @escaping () -> Void, onBook: (() -> Void)? = nil, onRetry: @escaping () -> Void,
                            onRemove: @escaping () -> Void) -> some View {
        // GP-0056 (D226): bei einem Fehler in Stufe 2 eigener Text mit klarem nächsten Schritt (`Z2ErrorStates`).
        let kind: Z2ErrorKind? = (card == .failed && Z2ErrorStates.isOn()) ? Z2ErrorStates.kind(for: error ?? .server(retryable: true)) : nil
        return HStack(alignment: .top, spacing: style.spacing.s) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                HStack(spacing: style.spacing.xs) {
                    if card == .running {
                        // GP-0102 (D272): ohne „Bewegung reduzieren“ dreht sich die Anzeige, sonst steht ein ruhiges Zeichen.
                        if Z2AnalysisSteps.isOn() && !Z2AnalysisSteps.spins(reduceMotion: reduceMotion) {
                            Image(systemName: "ellipsis").font(.footnote).foregroundColor(style.secondaryText.color)
                                .accessibilityHidden(true)
                        } else {
                            ProgressView().controlSize(.small)
                        }
                    }
                    Text(T(kind.map { Z2ErrorStates.titleKey($0) } ?? card.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                }
                switch card {
                case .running:
                    Text(T("ns.pending.running.d"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                    if Z2AnalysisSteps.isOn() {
                        // GP-0102 (D272): nur WAS ausgewertet wird, kein „erledigt“, keine Prozentzahl (Fortschritt unbekannt).
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(Z2AnalysisSteps.Step.allCases, id: \.self) { step in
                                Text("• " + T(step.titleKey))
                                    .font(.footnote)
                                    .foregroundColor(style.secondaryText.color)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Z2AnalysisSteps.Step.allCases.map { T($0.titleKey) }.joined(separator: " "))
                        Button(T("z2.analysis.cancel"), action: onRemove)
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                            .frame(minHeight: Z2AnalysisSteps.cancelMinHeight)
                    }
                case .ready:
                    // GP-0266: Werte sichtbar, dann direkt eintragen; „Ansehen und eintragen“ bleibt zum Ändern.
                    if let summary {
                        Text(summary)
                            .font(.footnote)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let entryNote {
                        Text(entryNote)
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if summary != nil, let onBook {
                        Button(T("book4.log"), action: onBook)
                            .buttonStyle(SurfacePrimaryButtonStyle())
                    }
                    Button(T("ns.pending.open"), action: onOpen)
                        .buttonStyle(SurfaceSecondaryButtonStyle())
                    // GP-0271/0276: Einordnung der „ca.“-Zahl wie auf der Ergebnis-Seite, unter den Knöpfen, damit „Eintragen“
                    // bei normaler Schrift ohne Scrollen sichtbar bleibt.
                    if summary != nil, let hint {
                        Text(hint)
                            .font(.caption)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                case .rejected(let tip):
                    Text(tip)
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                case .failed:
                    if let kind {
                        Text(T(Z2ErrorStates.bodyKey(kind)))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(Z2ErrorStates.photoSteps(kind), id: \.self) { step in
                            Button(T(Z2ErrorStates.buttonKey(step))) {
                                if step == .retry { onRetry() } else { onAdd?() }
                            }
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                        }
                    } else {
                        Button(T("ns.pending.retry"), action: onRetry)
                            .buttonStyle(SurfaceSecondaryButtonStyle())
                    }
                }
            }
            Spacer(minLength: 0)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .frame(width: 32, height: 32)
                    // GP-0213: Tippfläche mindestens 44 pt (die Karte selbst öffnet beim Antippen die Auswertung).
                    .frame(minWidth: Z2TodayRobust.minTap, minHeight: Z2TodayRobust.minTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("ns.pending.remove"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .contentShape(Rectangle())
        .onTapGesture { if card == .ready { onOpen() } }
    }

    // MARK: Kalorien-Karte

    @ViewBuilder
    private var kcalCard: some View {
        if showsNumbers {
            kcalContent
        } else {
            calmCard
        }
    }

    /// Ohne Zahlen: nur die Anzahl der Einträge, wie `TodayDayCard.calmContent`.
    private var calmCard: some View {
        let count: Int = todayMeals.count
        let title: String = count == 0 ? T("prot4.today.none") : (count == 1 ? T("prot4.today.one") : T("prot4.today.meals", count))
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(gate.protection ? T("prot4.today.calm.d") : T(Stage2Wording.key("astra1.today.fewNumbers")))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private var kcalContent: some View {
        let s: NewTodaySummary = summary
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2TwoPart(spacing: style.spacing.m, minGap: style.spacing.s) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    // Antippen der großen Zahl wechselt zwischen „übrig“ und „gegessen“ (D23, Leitbild).
                    Button {
                        showsEatenBig.toggle()
                        Haptics.tap()
                    } label: {
                        if showsEatenBig { eatenBig(s) } else { leftText(s) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("ns.kcal.toggle.hint"))
                    if !showsEatenBig {
                        Text(T(NewSurfaceWording.eatenKey(estimate: s.hasEstimates), kcalString(s.eaten.kcal, estimate: s.hasEstimates)))
                            .font(.subheadline)
                            .foregroundColor(style.secondaryText.color)
                    }
                    Text(T("nt3.goal", s.targets.kcal.whole))
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                }
            } trailing: {
                Button { showsDaySheet = true } label: {
                    if Z2Plate.isOn() {
                        // GP-0051: nur mit Startargument -z2Plate YES und Stufe 2; sonst bleibt der Ring.
                        Z2PlateView(slices: Z2Plate.slices(meals: todayMeals, targetKcal: s.targets.kcal))
                    } else {
                        ring(progress: s.kcalProgress)
                    }
                }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("ns.day.title"))
                    .accessibilityValue(Z2Plate.isOn()
                        ? Z2Plate.spoken(eatenKcal: s.eaten.kcal, targetKcal: s.targets.kcal,
                                         slices: Z2Plate.slices(meals: todayMeals, targetKcal: s.targets.kcal))
                        : (Z2Voice.isOn()
                            ? Z2Voice.ringValue(eatenKcal: s.eaten.kcal, targetKcal: s.targets.kcal, estimate: s.hasEstimates)
                            : ""))
                    .accessibilityHint(Z2Voice.isOn() ? T("s2.voice.ring.hint") : "")
            }
            if s.hasEstimates {
                Text(T(NewSurfaceWording.key("one.today.note")))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    /// Große Zahl mit Beschriftung. Bei Halten und Körperumbau „übrig“ (Budget), beim Aufbau „noch bis zum Ziel“.
    @ViewBuilder
    private func leftText(_ s: NewTodaySummary) -> some View {
        switch s.left {
        case .open(let value):
            VStack(alignment: .leading, spacing: 0) {
                Text(Z2Units.isOn() ? Z2Units.energyNumber(value) : value.whole)
                    .font(.system(size: gp214Big44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .z2NumberLine(minScale: 0.6)
                    .foregroundColor(style.primaryText.color)
                Text(bigLabel(T(NewSurfaceWording.leftKey(plan: planStore.plan, budget: s.isBudget))))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
        case .likely:
            Text(s.isBudget ? T("all1.dash.likelyFull") : T("dash.likely"))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        case .reached:
            Text(s.isBudget ? T("all1.dash.full") : T("dash.reached"))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Große Zahl „gegessen“ (Schätzungen gerundet wie überall).
    private func eatenBig(_ s: NewTodaySummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(bigKcalString(s.eaten.kcal, estimate: s.hasEstimates))
                .font(.system(size: gp214Big44, weight: .bold, design: .rounded))
                .monospacedDigit()
                .z2NumberLine(minScale: 0.6)
                .foregroundColor(style.primaryText.color)
            Text(bigLabel(T("ns.kcal.eatenBig")))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
        }
    }

    private func ring(progress: Double) -> some View {
        ZStack {
            Circle().stroke(style.cardBorder.color, lineWidth: 10)
            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(style.kcalAccent.color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .z2FillAnimation(value: progress)
        }
        .frame(width: 84, height: 84)
        .accessibilityHidden(true)
    }

    /// Schätzungen gerundet wie auf der alten Tageskarte, feste Werte unverändert.
    /// D281 (Stufe 2): große Zahl und Beschriftung folgen der gewählten Energie-Einheit; sonst wie bisher.
    private func bigKcalString(_ value: Double, estimate: Bool) -> String {
        guard Z2Units.isOn() else { return kcalString(value, estimate: estimate) }
        return Z2Units.energyNumber(estimate ? ApproxDisplay.kcal(value) : value)
    }

    private func bigLabel(_ text: String) -> String { Z2Units.isOn() ? Z2Units.relabel(text) : text }

    private func kcalString(_ value: Double, estimate: Bool) -> String {
        let shown: Double = estimate ? ApproxDisplay.kcal(value) : value
        return shown.whole
    }

    // MARK: Nährwert-Kacheln

    @ViewBuilder
    private var macroTiles: some View {
        let s: NewTodaySummary = summary
        // D158: Bei Bedienungshilfen-Größen untereinander, sonst werden die Zahlen abgeschnitten.
        switch typeSize.isAccessibilitySize ? TileArrangement.vertical : style.tileArrangement {
        case .horizontal:
            HStack(spacing: style.spacing.s) {
                ForEach(style.macroOrder, id: \.self) { macro in tile(macro, s) }
            }
        case .vertical:
            VStack(spacing: style.spacing.s) {
                ForEach(style.macroOrder, id: \.self) { macro in tile(macro, s) }
            }
        case .grid:
            LazyVGrid(columns: [GridItem(.flexible(), spacing: style.spacing.s),
                                GridItem(.flexible(), spacing: style.spacing.s)],
                      spacing: style.spacing.s) {
                ForEach(style.macroOrder, id: \.self) { macro in tile(macro, s) }
            }
        }
    }

    private func macroName(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    private func tile(_ macro: SurfaceMacro, _ s: NewTodaySummary) -> some View {
        let eaten: String = s.eatenAmount(macro).whole
        // D251: in Stufe 2 liest VoiceOver Schätzungen mit „ca.“ vor.
        let spokenEaten: String = Z2Voice.isOn() ? Z2Voice.number(eaten, estimate: s.hasEstimates) : eaten
        let line: String
        if let target = s.targetAmount(macro) {
            line = T("nt3.tile.of", eaten, target.whole)
        } else {
            line = T("nt3.tile.only", eaten)
        }
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            if let target = s.targetAmount(macro), target > 0 {
                // Kleiner Ring je Nährwert (Branchenstandard): Anteil gegessen am Tagesziel, höchstens voll.
                let share: Double = min(max(s.eatenAmount(macro) / target, 0), 1)
                ZStack {
                    Circle().stroke(style.accent(for: macro).color.opacity(style.ringTrackOpacity(for: macro)), lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: CGFloat(share))
                        .stroke(style.accent(for: macro).color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .z2FillAnimation(value: share)
                }
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
            } else {
                Circle().fill(style.accent(for: macro).color).frame(width: 10, height: 10)
            }
            Text(line)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .z2NumberLine(minScale: 0.7)
                .foregroundColor(style.primaryText.color)
            Text(macroName(macro))
                .font(.caption)
                .z2NumberLine(minScale: 0.7)
                .foregroundColor(style.secondaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        // D157: ein Vorlesetext je Kachel mit „Gramm“ ausgeschrieben.
        .accessibilityLabel(s.targetAmount(macro).map { T("ns.tile.a11y.of", macroName(macro), spokenEaten, $0.whole) }
                            ?? T("ns.tile.a11y.only", macroName(macro), spokenEaten))
    }

    // MARK: Liste

    /// Eine Mahlzeit in der Liste mit allen Wisch- und Druck-Aktionen (unverändert aus der bisherigen Liste).
    @ViewBuilder
    private func mealEntry(_ meal: Meal) -> some View {
                let edge: (first: Bool, last: Bool) = groupEdge(meal)
                // GP-0370: Knopf statt Listen-Verweis: kein Pfeil neben der Karte, sie ist so breit wie alle anderen.
                Button {
                    editMeal = meal
                } label: {
                    mealRow(meal, isFirst: edge.first, isLast: edge.last)
                }
                .buttonStyle(.plain)
                // GP-0373: Mahlzeiten einer Tageszeit stehen als eine Karte zusammen.
                .listRowInsets(segmentInsets(isFirst: edge.first, isLast: edge.last)).listRowSeparator(.hidden).listRowBackground(Color.clear)
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    let saved: Bool = Favorites.isFavorite(meal, in: favorites)
                    Button {
                        Favorites.toggle(meal, favorites: favorites, in: context)
                    } label: {
                        Label(saved ? T(Stage2Wording.key("ns.detail.unsave")) : T(Stage2Wording.key("ns.detail.save")),
                              systemImage: saved ? "bookmark.slash" : "bookmark")
                    }
                    .tint(style.kcalAccent.color)
                    // Dieselbe Mahlzeit gleich noch einmal (Branchenstandard „nochmal eintragen“).
                    Button {
                        dayAsk.log(meal.repeated(), in: context)
                    } label: {
                        Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                    }
                    .tint(style.secondaryText.color)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        removeMealLater(meal)
                    } label: {
                        Text(T("common.delete"))
                    }
                    if Z2TodaySwipe.offersEdit(isStage2: isStage2, meal: meal) {
                        Button {
                            editMeal = meal
                        } label: {
                            Label(T(Z2TodaySwipe.editKey), systemImage: "pencil")
                        }
                        .tint(style.secondaryText.color)
                    }
                }
                // Dieselben Aktionen per langem Drücken, für alle, die das Wischen nicht kennen (D17).
                .contextMenu {
                    let saved: Bool = Favorites.isFavorite(meal, in: favorites)
                    Button {
                        Favorites.toggle(meal, favorites: favorites, in: context)
                    } label: {
                        Label(saved ? T(Stage2Wording.key("ns.detail.unsave")) : T(Stage2Wording.key("ns.detail.save")),
                              systemImage: saved ? "bookmark.slash" : "bookmark")
                    }
                    Button {
                        dayAsk.log(meal.repeated(), in: context)
                    } label: {
                        Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                    }
                    Button(role: .destructive) {
                        removeMealLater(meal)
                    } label: {
                        Label(T("common.delete"), systemImage: "trash")
                    }
                }
    }

    /// GP-0374: „Gegessen“ mit der Summe des Tages. Für eine bestimmte Tageszeit trägt man unter „Mahlzeiten“ ein.
    private var eatenHeader: some View {
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(isStage2 ? T("gp374.list.eaten") : T("nt3.list.title"))
                .font(.title3.weight(.semibold))
                .foregroundColor(style.primaryText.color)
        } trailing: {
            if !sumIsBigNumber,
               let sum = Z2EatenHeader.sumText(kcal: todayMeals.totals.kcal, estimate: todayMeals.hasEstimates, gate: gate) {
                Text(sum)
                    .font(.body)
                    .monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .z2OnHeight { eatenHeight = $0 }
        .z2OnTop(in: Self.listSpace) { [push = firstMealPush] top in
            listMarks.eaten = top - push
            settleEatenDistance()
        }
        .padding(.top, style.spacing.m + firstMealPush)
        .padding(.bottom, Z2FirstMealRow.drop(push: firstMealPush))
    }

    /// Die Tagessumme steht schon als große Zahl oben (`Z2IntakeCard`), dann nicht noch einmal über der Liste.
    private var sumIsBigNumber: Bool {
        guard showsNumbers, Z2Balance.isOn(), !archiveBalanceCard else { return false }
        let values: Z2Intake.Values = Z2Intake.values(Z2Intake.values(summary: summary), range: targetRange)
        return Z2Intake.bigNumberIsEaten(values)
    }

    private static let listSpace = "gp385.today"

    /// Erst wenn beide Zeilen ihre neue Lage gemeldet haben. Beim Rollen bleibt der Abstand gleich; dann zeichnet nichts neu.
    private func settleEatenDistance() {
        DispatchQueue.main.async {
            guard let distance = listMarks.distance, abs(distance - eatenDistance) > 1 else { return }
            eatenDistance = distance
        }
    }

    /// GP-0382: Abstand, damit der Fotoknopf in der Ruhelage nicht auf dem Namen der ersten Mahlzeit liegt. Nur in der üblichen
    /// Anordnung; mit Foto-Karten oder aufgeklapptem Kalender liegt die Liste ohnehin tiefer.
    private var firstMealPush: CGFloat {
        guard isStage2, Z2TodayHead.isOn(), showsNumbers, !typeSize.isAccessibilitySize, !isCalendarOpen,
              pendingMeals?.scans.isEmpty ?? true, eatenDistance > 0, eatenHeight > 0 else { return 0 }
        let rowTop: CGFloat = rowInsets.top + eatenDistance + eatenHeight + rowInsets.bottom
        return Z2FirstMealRow.push(rowTop: rowTop, titleHeight: eatenHeight, gap: rowInsets.bottom, barTop: pageHeight)
    }

    /// GP-0376: die Zahl dunkel, die Einheit grau; die Zeile gilt so auch ohne die Überschrift darüber.
    private static func rowEnergy(_ text: String) -> Text {
        let parts = Z2FigureParts.split(text)
        return Text(verbatim: parts.lead + parts.number).foregroundColor(SurfaceStyle.current.primaryText.color)
            + Text(verbatim: "\u{00A0}" + parts.unit)
    }

    private func mealRow(_ meal: Meal, isFirst: Bool, isLast: Bool) -> some View {
        let large: Bool = typeSize.isAccessibilitySize
        let name: String = NewTodayRows.displayName(meal.name, date: meal.date)
        // GP-0080 (D250): bei größter Schrift in Stufe 2 steht die Kalorienzahl unter dem Namen statt daneben.
        return Z2TwoPart(spacing: style.spacing.s, minGap: style.spacing.s) {
            Z2XxlStack(spacing: style.spacing.m) {
                Z2FoodImage(data: meal.photo, name: name, side: large ? 92 : 40)
                Z2WholeWords.text(name)
                    .font(.body.weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(large ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } trailing: {
            // GP-0371 (D10): „ca.“ vor der geschätzten Zahl statt eines Funkel-Zeichens; ohne Zahlen das Wort.
            if rowsShowNumbers {
                let number: String = ApproxDisplay.kcalNumber(meal.kcal, estimate: NewTodayRows.isEstimated(meal))
                Self.rowEnergy(T("nt3.row.kcal", number))
                    .font(.body)
                    .monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            } else if NewTodayRows.isEstimated(meal) {
                Text(T("pd1.estimated"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
        }
        .surfaceListSegment(isFirst: isFirst, isLast: isLast, height: 50)
        .z2RowClear(space: Self.listSpace, barTop: pageHeight, fade: Z2FirstMealRow.fade, inset: Z2FirstMealRow.nameInset)
        .accessibilityElement(children: .combine)
        // Die Reihenfolge zeigt den Tagesablauf; Tageszeit und Uhrzeit stehen im Eintrag und werden vorgelesen.
        .accessibilityValue(T(TodayTimeGroups.kind(for: meal.date).titleKey) + ", " + meal.date.shown(date: .omitted, time: .shortened))
    }
}

/// Kennzeichen „geschätzt“ in der Liste „Heute eingetragen“: nur Werte aus einer Foto- oder Text-Schätzung
/// (`Meal.isEstimate`), nicht eingetippte, Packungs-, Listen- oder bestätigte Werte.
enum NewTodayRows {
    /// D58 (Stufe-2-Punkt 11): nie „ohne Namen“; fehlt einer, gilt die Mahlzeit nach Tageszeit (`MealSlots`).
    static func displayName(_ name: String, date: Date, slots: [MealSlotDef] = MealSlots.load(),
                            calendar: Calendar = .app) -> String {
        let trimmed: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty else { return trimmed }
        return MealSlots.title(MealSlots.slot(for: date, in: slots, calendar: calendar))
    }

    static func isEstimated(_ meal: Meal) -> Bool { meal.isEstimate }

    struct Macro: Equatable {
        var key: String
        var titleKey: String
        var text: String
    }

    /// Zeile unter dem Namen: Eiweiß, Kohlenhydrate, Fett in g. Bei einer Schätzung gerundet wie die Kacheln.
    static func macros(_ meal: Meal) -> [Macro] {
        func grams(_ value: Double) -> String {
            meal.isEstimate ? ApproxDisplay.tileGramsText(value) : "\(value.whole) g"
        }
        return [
            Macro(key: "protein", titleKey: "macro.protein", text: grams(meal.protein)),
            Macro(key: "carbs", titleKey: "macro.carbs", text: grams(meal.carbs)),
            Macro(key: "fat", titleKey: "macro.fat", text: grams(meal.fat))
        ]
    }
}
