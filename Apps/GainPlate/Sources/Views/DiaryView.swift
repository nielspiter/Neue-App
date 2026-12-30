import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch (`TB`): oben die Tagesleiste mit den vier Tageswerten und der Erfassungsstand in Worten, darunter der
/// gewählte Tag nach Mahlzeitenplätzen (Frühstück, Mittag …) mit „+“ je Platz und den Planzeilen „Geplant: …“, oder
/// wahlweise die Zeitleiste nach Stunden. Alle Tage als Liste stehen im Kalender (Umschalter „Tagesliste“).
/// Navigationskarte 4.1, F6/F7: „+“ übergibt Tag und Platz; an künftigen Tagen öffnet es den Planungs-Editor.
struct DiaryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @State private var dayAsk = DayAsk()
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @Query private var favorites: [FavoriteMeal]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(DiaryPrefs.viewKey) private var viewMode = DiaryPrefs.meals
    @AppStorage(DayNotes.storageKey) private var notesRaw = ""
    @AppStorage(DiaryPrefs.showThumbsKey) private var showThumbs = true
    @AppStorage(DiaryPrefs.showOriginKey) private var showOrigin = true
    @AppStorage(DiaryPrefs.showProteinKey) private var showProtein = true
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(MealGoals.enabledKey) private var mealGoalsOn = false
    @AppStorage(MealGoals.kcalSharesKey) private var mealGoalsKcalRaw = ""
    @AppStorage(MealGoals.proteinSharesKey) private var mealGoalsProteinRaw = ""
    let onScan: () -> Void

    @State private var selectedDay = Calendar.app.startOfDay(for: .now)
    /// Der Tag, auf dem das Tagebuch zuletzt „heute“ war: ändert sich der Kalendertag (App blieb offen), springt es auf heute.
    @State private var openedToday = Calendar.app.startOfDay(for: .now)
    @State private var showCalendar = false
    @State private var showSettings = false
    @State private var summaryDay: SheetDay?
    @State private var moving: Meal?
    @State private var editing: Meal?
    /// Auswahl-Modus: `nil` = aus.
    @State private var selection: Set<UUID>?
    @State private var showPaste = false
    @State private var repeating: Meal?
    @State private var noteDay: NoteDay?
    @State private var screenshotApplied = false
    /// Mehrere ausgewählte Einträge auf einen anderen Tag oder eine andere Uhrzeit legen (G-27).
    @State private var showMoveMany = false
    /// „+“ an einem Platz (heute, frühere Tage) oder „Gegessen eintragen“ an einer Planzeile.
    @State private var addTarget: AddTarget?
    /// „+“ an einem künftigen Tag, „Mahlzeit einplanen“ oder eine Planzeile ändern.
    @State private var planTarget: PlanEditorRoute?
    /// Rückweg aus dem Planungs-Editor (G-44): Platz, dessen Planzeile kurz hervorgehoben ist.
    @State private var planHighlight: String?
    @State private var showStatus = false
    @State private var showDayEdit = false
    @State private var showNutrients = false
    @State private var showFixedMeals = false
    /// Plätze, die mehr als drei Einträge ganz zeigen („weitere anzeigen“).
    @State private var expandedSlots: Set<String> = []
    /// Nur Bildschirmfotos: zu dieser Zeile rollen (Aufgabe d, Abendzeile am Samstag).
    @State private var scrollTarget: String?

    /// Tag für das Notiz-Blatt (eigener Typ, damit `.sheet(item:)` ihn nimmt).
    struct NoteDay: Identifiable {
        let day: Date
        var id: Date { day }
    }

    /// Blatt „Eintragen“ mit Tag, Platz und gegebenenfalls Planposition.
    struct AddTarget: Identifiable {
        let id = UUID()
        let day: Date
        let slotID: String?
        var planItemID: UUID? = nil
        var planDay: Date? = nil
        var portion: PortionDraft? = nil
    }

    /// Einträge pro Platz, bevor „weitere anzeigen“ kommt.
    static let visiblePerSlot = 3

    private var slots: [MealSlotDef] { MealSlots.decode(slotsRaw) }
    private var mealIDs: Set<UUID> { Set(meals.map(\.id)) }
    private var isSelecting: Bool { selection != nil }
    private var isFutureDay: Bool { DiaryPlanning.isFutureDay(selectedDay) }
    private var rawDayMeals: [Meal] { meals.on(selectedDay) }
    private var dayMeals: [Meal] { DayStatusRules.visible(rawDayMeals) }
    private var dayStatus: DayStatus {
        DayStatusRules.status(dayMeals: rawDayMeals, mark: DayCompleteness.mark(for: selectedDay))
    }
    private var occurrences: [PlanOccurrence] {
        DiaryPlanning.occurrences(on: selectedDay, items: planned, mealIDs: mealIDs)
    }
    private var showsPlanNumbers: Bool { Protection.showsPlannedSums(plan: planStore.plan) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DiaryDayStrip(selectedDay: $selectedDay, meals: meals, plan: planStore.plan, planned: planned)
                if !isFutureDay { statusLine }
                if let note = DayNotes.note(for: selectedDay, in: notesRaw) {
                    DayNoteLine(text: note) { noteDay = NoteDay(day: selectedDay) }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                }
                Divider()
                if !meals.isEmpty && !isSelecting && !isFutureDay {
                    DiaryTipCard()
                }
                content
                    .frame(maxHeight: .infinity)
            }
            // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite, die Leiste unten ebenso.
            .gpReadableWidth()
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar.gpReadableWidth() }
            .screenBackground()
            .navigationTitle(T("tab.diary"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .dayAsk(dayAsk)
            .sheet(isPresented: $showCalendar) {
                DiaryCalendarSheet(day: $selectedDay, startInList: ScreenshotSupport.calendarList)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showSettings) {
                DiarySettingsSheet()
            }
            .sheet(item: $summaryDay) { target in
                DaySummarySheet(day: target.day)
            }
            .sheet(item: $moving) { meal in
                DiaryMoveSheet(meal: meal)
            }
            .sheet(item: $editing) { meal in
                DiaryEditSheet(meal: meal)
            }
            .sheet(item: $repeating) { meal in
                RepeatTodaySheet(meal: meal)
            }
            .sheet(item: $noteDay) { item in
                DayNoteSheet(day: item.day)
            }
            .sheet(item: $addTarget) { target in
                QuickAddView(day: target.day, slotID: target.slotID, planItemID: target.planItemID,
                             planDay: target.planDay, initialPortion: target.portion)
            }
            .sheet(item: $planTarget) { target in
                PlanMealEditor(route: target, existing: planned.first { $0.id == target.existingID }) { back in
                    returnFromPlanEditor(back)
                }
            }
            .sheet(isPresented: $showPaste) {
                DiaryPasteSheet(initialDay: selectedDay)
            }
            .sheet(isPresented: $showMoveMany) {
                DiaryMoveManySheet(meals: meals.filter { (selection ?? []).contains($0.id) }, initialDay: selectedDay) {
                    withAnimation { selection = nil }
                }
            }
            .sheet(isPresented: $showStatus) {
                DayStatusSheet(day: selectedDay)
            }
            .sheet(isPresented: $showDayEdit) {
                DayEditSheet(day: selectedDay,
                             onSelect: { startSelecting() },
                             onCopy: { copyDay(selectedDay) },
                             onPaste: { showPaste = true },
                             onNote: { noteDay = NoteDay(day: selectedDay) })
            }
            .sheet(isPresented: $showNutrients) {
                NavigationStack {
                    NutrientOverviewView(day: selectedDay)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button(T("common.close")) { showNutrients = false }
                            }
                        }
                }
            }
            .sheet(isPresented: $showFixedMeals) {
                NavigationStack {
                    // Feste Mahlzeiten gehören zum Wochenplan (Premium „Besser planen“, `PremiumGate`).
                    PremiumLocked(feature: .weekPlan) { FixedMealsView() }
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button(T("common.close")) { showFixedMeals = false }
                            }
                        }
                }
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                let today = Calendar.app.startOfDay(for: .now)
                if DiaryDayRollover.shouldJump(openedToday: openedToday, now: .now) {
                    selectedDay = today
                }
                openedToday = today
            }
            .onChange(of: meals.isEmpty, initial: true) { _, empty in
                if !empty { applyScreenshotState() }
            }
            // „Ansehen“ in der Leiste und „Speichern“ in `TB-EIN`: zum Tag springen, Eintrag hervorheben oder öffnen.
            .onChange(of: DiaryFocus.shared.requestedDay, initial: true) { _, day in
                guard let day else { return }
                DiaryFocus.shared.requestedDay = nil
                withAnimation(.snappy) { selectedDay = Calendar.app.startOfDay(for: day) }
            }
            .onChange(of: DiaryFocus.shared.openEntryID, initial: true) { _, id in
                guard let id else { return }
                DiaryFocus.shared.openEntryID = nil
                if let meal = meals.first(where: { $0.id == id }) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { editing = meal }
                }
            }
            .task(id: DiaryFocus.shared.highlighted) {
                guard !DiaryFocus.shared.highlighted.isEmpty else { return }
                // Nur Bildschirmfotos (`-holdBars YES`): die Hervorhebung bleibt stehen.
                if ScreenshotSupport.holdsBars { return }
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                guard !Task.isCancelled else { return }
                withAnimation { DiaryFocus.shared.highlighted = [] }
            }
        }
    }

    // MARK: Kopf und Menü

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button { showCalendar = true } label: {
                Image(systemName: "calendar")
            }
            .accessibilityLabel(T("diary.calendar.title"))
            Menu {
                Section {
                    menuButton(T("book4.menu.day"), T("book4.menu.day.d"), "square.and.pencil") { showDayEdit = true }
                    if !isFutureDay {
                        menuButton(T("book4.stand.title"), T("book4.menu.stand.d"), "checklist") { showStatus = true }
                        menuButton(T("diary.summary.title"), T("book4.menu.sum.d"), "sum") { summaryDay = SheetDay(day: selectedDay) }
                        menuButton(T("book4.menu.nutrients"), T("book4.menu.nutrients.d"), "list.bullet.rectangle") { showNutrients = true }
                    }
                }
                Section {
                    menuButton(T("book4.plan.title"), T("book4.menu.plan.d"), "calendar.badge.plus") {
                        planTarget = .new(from: .diary, day: nextPlanDay, slotID: nil)
                    }
                    menuButton(T("book4.fest.title"), T("book4.menu.fest.d"), "repeat") { showFixedMeals = true }
                }
                Section {
                    menuButton(T("book4.menu.layout"), T("book4.menu.layout.d"), "slider.horizontal.3") { showSettings = true }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel(T("diary.more"))
        }
    }

    /// Menü-Eintrag mit Zeile „wozu“ darunter.
    private func menuButton(_ title: String, _ detail: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label {
                Text(title)
                Text(detail)
            } icon: {
                Image(systemName: symbol)
            }
        }
    }

    /// Erfassungsstand in Worten (nicht nur Farbe), antippbar (`TB-STAND`); bei einer Lücke „Nachtragen“ oder
    /// „Unvollständig lassen“.
    private var statusLine: some View {
        let status = dayStatus
        let gap = DayStatusRules.hasGap(status: status, day: selectedDay)
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                showStatus = true
            } label: {
                HStack(spacing: 6) {
                    Label(status.title, systemImage: status.symbol)
                        .font(.footnote.weight(.semibold))
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.surfaceSecondary)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(status.isKnown ? Color.primary : Color.surfaceSecondary)
                .frame(minHeight: 32)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("book4.stand.hint"))
            if gap {
                HStack(spacing: 8) {
                    Button(T("book4.gap.add")) {
                        addTarget = AddTarget(day: selectedDay, slotID: nil)
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                    Button(T("book4.gap.leave")) {
                        DayStatusRules.apply(.incomplete, day: selectedDay, dayMeals: rawDayMeals, context: context)
                        Haptics.tick()
                    }
                    .buttonStyle(.bordered)
                    .tint(.secondary)
                }
                .font(GPText.caption.font)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    /// Unten: während der Auswahl die Auswahl-Leiste, sonst die Zwischenablage, solange etwas kopiert ist.
    @ViewBuilder
    private var bottomBar: some View {
        if let selection {
            DiarySelectionBar(count: selection.count,
                              onCopy: { copySelection() },
                              onMove: { showMoveMany = true },
                              onDelete: { deleteSelection() },
                              onDone: { withAnimation { self.selection = nil } })
        } else {
            VStack(spacing: 0) {
                if !DiaryClipboard.shared.isEmpty {
                    DiaryClipboardBar(label: DiaryClipboard.shared.label,
                                      onPaste: { showPaste = true },
                                      onClear: { withAnimation { DiaryClipboard.shared.clear() } })
                }
                // Suchen und Strichcode direkt im Tagebuch (G-25), für den gewählten Tag. Spätere Tage plant man vor.
                if !isFutureDay {
                    TodayQuickEntryBar(day: selectedDay)
                        .background(.bar)
                }
            }
        }
    }

    // MARK: Inhalt

    @ViewBuilder
    private var content: some View {
        if viewMode == DiaryPrefs.timeline {
            DiaryTimelineView(
                day: selectedDay,
                meals: meals,
                onAdd: { hour in add(hour: hour) },
                onEdit: { editing = $0 },
                onMove: { moving = $0 },
                onYesterday: { moveToYesterday($0) },
                onDelete: { MealUndo.shared.delete($0, in: context) },
                occurrences: occurrences,
                showsPlanNumbers: showsPlanNumbers,
                onEatPlanned: { eat($0) },
                onSkipPlanned: { skip($0) },
                onReopenPlanned: { reopen($0) },
                onEditPlanned: { editPlan($0) },
                selection: selection,
                onToggle: { toggle($0) },
                onCopy: { copy([$0]) },
                onCopyHour: { hour in copyHour(hour) },
                onRepeat: { repeating = $0 }
            )
        } else {
            slotList
        }
    }

    /// Der gewählte Tag nach Plätzen. Je Platz höchstens drei Einträge, dann „weitere anzeigen“.
    private var slotList: some View {
        let list = slots
        let visible = dayMeals
        let summaries = visible.filter(\.isDaySummary)
        let regular = visible.filter { !$0.isDaySummary }.sorted { $0.date < $1.date }
        let plans = occurrences
        return ScrollViewReader { reader in
        List {
            if meals.isEmpty && planned.isEmpty {
                Section {
                    EmptyStateView(systemImage: "book.closed.fill", title: T("diary.empty.title"), message: T("diary.empty.body"),
                                   actionTitle: T("next.scan"), action: onScan)
                        .listRowBackground(Color.clear)
                }
            }
            if !summaries.isEmpty {
                Section {
                    ForEach(summaries) { meal in row(meal) }
                } header: {
                    Text(T("book4.day.summary")).textCase(nil)
                }
            }
            ForEach(list) { slot in
                let slotMeals = regular.filter { MealSlots.resolvedID(slotID: $0.slotID, date: $0.date, in: list) == slot.id }
                let slotPlans = plans.filter { MealSlots.resolvedID(slotID: $0.item.slotID, date: $0.item.date, in: list) == slot.id }
                slotSection(slot, meals: slotMeals, plans: slotPlans)
            }
            // Paket P4: Bewegung des Tages (nie im Schutzfall, ändert das Tagesziel nicht).
            ExerciseDiarySection(day: selectedDay)
            if !regular.isEmpty {
                Section {
                    EmptyView()
                } footer: {
                    dayFooter(visible)
                }
            }
        }
        .listStyle(.insetGrouped)
        // Solange „Eingetragen … · Rückgängig“ unten steht, bleibt darüber Platz: die Zeile liegt nie dahinter.
        .contentMargins(.bottom, DiaryScrollRule.bottomMargin(undoBarShown: MealUndo.shared.pending != nil),
                        for: .scrollContent)
        .onChange(of: scrollTarget) { _, target in
            guard let target else { return }
            withAnimation { reader.scrollTo(target, anchor: .center) }
        }
        // Nach Buchen oder Berichtigen: die ganze Zeile ins Bild, im oberen Drittel (Gegenlesen Aufgaben-2, Rang 1).
        .onChange(of: DiaryFocus.shared.highlighted, initial: true) { _, ids in
            scrollToHighlighted(ids, reader: reader)
        }
        }
    }

    /// Rollt zur ersten hervorgehobenen Zeile des gewählten Tags; steht sie hinter „weitere anzeigen“, erst aufklappen.
    private func scrollToHighlighted(_ ids: Set<UUID>, reader: ScrollViewProxy) {
        guard !ids.isEmpty else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let visible: [Meal] = dayMeals.filter { !$0.isDaySummary }
            guard let target = DiaryScrollRule.target(highlighted: ids, dayMeals: visible) else { return }
            let slotID: String = MealSlots.resolvedID(slotID: target.slotID, date: target.date, in: slots)
            let inSlot: [Meal] = visible.filter { MealSlots.resolvedID(slotID: $0.slotID, date: $0.date, in: slots) == slotID }
            if DiaryScrollRule.needsExpand(target, slotMeals: inSlot, visiblePerSlot: Self.visiblePerSlot) {
                expandedSlots.insert(slotID)
            }
            let anchor = UnitPoint(x: 0.5, y: DiaryScrollRule.anchorY)
            withAnimation(.snappy) { reader.scrollTo(target.id, anchor: anchor) }
        }
    }

    private func slotSection(_ slot: MealSlotDef, meals slotMeals: [Meal], plans: [PlanOccurrence]) -> some View {
        let expanded = expandedSlots.contains(slot.id)
        let shown = expanded ? slotMeals : Array(slotMeals.prefix(Self.visiblePerSlot))
        let hidden = slotMeals.count - shown.count
        return Section {
            ForEach(shown) { meal in row(meal).id(meal.id) }
                .onDelete { offsets in
                    // Gelöscht, aber einige Sekunden „Rückgängig“ (G-18).
                    MealUndo.shared.delete(offsets.map { shown[$0] }, in: context)
                }
            if hidden > 0 {
                Button(T("book4.slot.more", hidden)) {
                    withAnimation { _ = expandedSlots.insert(slot.id) }
                }
                .font(.footnote.weight(.semibold))
            }
            ForEach(plans) { occurrence in
                PlannedOccurrenceRow(occurrence: occurrence, showsNumbers: showsPlanNumbers,
                                     onEat: { eat(occurrence) }, onSkip: { skip(occurrence) },
                                     onReopen: { reopen(occurrence) }, onEdit: { editPlan(occurrence) })
                    .id("planrow-" + slot.id)
                    .listRowBackground(planHighlight == slot.id ? Color(uiColor: .tertiarySystemFill) : nil)
            }
        } header: {
            slotHeader(slot, meals: slotMeals)
        }
    }

    /// Ziele je Mahlzeit (P3 Nr. 18) für den gewählten Tag; nil, wenn aus, ohne Plan oder ohne Zahlen (Schutzfall,
    /// zahlenarme Ansicht).
    private var mealGoals: [MealGoalGroup: MealGoal]? {
        guard mealGoalsOn, let plan = planStore.plan,
              MealGoals.isShown(enabled: mealGoalsOn, state: GateState.current(plan: plan)) else { return nil }
        let day: DayMacros = plan.targets(on: selectedDay)
        return MealGoals.goals(dayKcal: day.kcal, dayProtein: day.protein,
                               kcalShares: MealGoals.decode(mealGoalsKcalRaw),
                               proteinShares: MealGoals.decode(mealGoalsProteinRaw))
    }

    /// Zeile unter dem Platz-Namen: gegessen und Ziel der Mahlzeit. Zwischendurch zählt alle Plätze außer Frühstück,
    /// Mittag und Abend zusammen.
    private func mealGoalLine(_ slot: MealSlotDef) -> String? {
        guard let goals = mealGoals else { return nil }
        let group: MealGoalGroup = MealGoalGroup.of(slotID: slot.id)
        guard let goal = goals[group].map(MealGoals.rounded) else { return nil }
        let entries: [(slotID: String, kcal: Double, protein: Double)] = dayMeals.filter { !$0.isDaySummary }.map {
            (slotID: MealSlots.resolvedID(slotID: $0.slotID, date: $0.date, in: slots), kcal: $0.kcal, protein: $0.protein)
        }
        let eaten: MealGoal = MealGoals.eaten(entries)[group] ?? MealGoal(kcal: 0, protein: 0)
        let had: String = Units.energyText(eaten.kcal)
        let target: String = Units.energyText(goal.kcal)
        if group == .snack { return T("p3.goal.line.snack", had, target, eaten.protein.whole, goal.protein.whole) }
        return T("p3.goal.line", had, target, eaten.protein.whole, goal.protein.whole)
    }

    private func slotHeader(_ slot: MealSlotDef, meals slotMeals: [Meal]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            slotHeaderRow(slot, meals: slotMeals)
            if let line = mealGoalLine(slot) {
                Text(line)
                    .font(GPText.caption.font)
                    .monospacedDigit()
                    .foregroundStyle(Color.surfaceSecondary)
                    .textCase(nil)
            }
        }
    }

    private func slotHeaderRow(_ slot: MealSlotDef, meals slotMeals: [Meal]) -> some View {
        let title = MealSlots.title(slot)
        return HStack(spacing: 8) {
            Text(title)
            if !slotMeals.isEmpty {
                Text(slotMeals.kcalTotalText)
                    .monospacedDigit()
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Spacer()
            Button {
                add(slot: slot)
            } label: {
                Image(systemName: "plus")
                    .font(.footnote.weight(.bold))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.surfaceSecondary.opacity(0.15)))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .disabled(isSelecting)
            .accessibilityLabel(isFutureDay ? T("book4.slot.plan.a11y", title) : T("book4.slot.add.a11y", title))
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.primary)
        .textCase(nil)
    }

    @ViewBuilder
    private func row(_ meal: Meal) -> some View {
        let isHighlighted = DiaryFocus.shared.highlighted.contains(meal.id)
        if let selection {
            Button {
                toggle(meal)
            } label: {
                HStack(spacing: 8) {
                    if !meal.isDaySummary { SelectionMark(isOn: selection.contains(meal.id)) }
                    rowLabel(meal)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(meal.isDaySummary)
            .accessibilityAddTraits(selection.contains(meal.id) ? .isSelected : [])
        } else {
            Button {
                editing = meal
            } label: {
                rowLabel(meal)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .listRowBackground(isHighlighted ? Color(uiColor: .tertiarySystemFill) : nil)
            .swipeActions(edge: .leading) {
                if !meal.isDaySummary {
                    if DiaryMove.suggestsYesterday(meal.date) {
                        Button {
                            moveToYesterday(meal)
                        } label: {
                            Label(T("diary.move.yesterdayShort"), systemImage: "arrow.uturn.backward")
                        }
                        .tint(.indigo)
                    }
                    Button {
                        dayAsk.log(meal.repeated(), in: context)
                    } label: {
                        Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                    }
                    .tint(theme.accent)
                    // Portion merken: erscheint dann mit Stern unter „Oft gegessen“ auf „Heute“.
                    favoriteButton(for: meal, favorites: favorites, in: context)
                        .tint(.yellow)
                }
            }
            .contextMenu {
                if !meal.isDaySummary {
                    // „Heute wieder“: Kopie für heute mit wählbarer Menge; das Original bleibt.
                    Button { repeating = meal } label: { Label(T("plan3.repeat"), systemImage: "arrow.counterclockwise") }
                    // Menge vom servierten Teller direkt ändern (Alles, ¾, Hälfte, ¼): Werte, Platz- und Tagessumme,
                    // „Heute“ und Wochenblick rechnen mit, die erledigte Planzeile bleibt erledigt.
                    Menu {
                        ForEach(ServedShare.choices, id: \.self) { value in
                            Button(ServedShare.title(value)) { setShare(value, of: meal) }
                                .disabled(abs(ServedShare.nearest(meal.servedShare) - value) < 0.001)
                        }
                    } label: {
                        Label(T("rob.diary.share"), systemImage: "chart.pie")
                    }
                    Button { copy([meal]) } label: { Label(T("plan3.copy"), systemImage: "doc.on.doc") }
                    Button { startSelecting(with: meal) } label: { Label(T("plan3.select"), systemImage: "checkmark.circle") }
                    Button { moving = meal } label: { Label(T("diary.move"), systemImage: "clock.arrow.circlepath") }
                    if DiaryMove.suggestsYesterday(meal.date) {
                        Button { moveToYesterday(meal) } label: { Label(T("diary.move.yesterday"), systemImage: "arrow.uturn.backward") }
                    }
                } else {
                    Button { summaryDay = SheetDay(day: meal.date) } label: { Label(T("book4.conflict.adjustSum"), systemImage: "sum") }
                }
                Button(role: .destructive) { MealUndo.shared.delete(meal, in: context) } label: { Label(T("common.delete"), systemImage: "trash") }
            }
        }
    }

    private func rowLabel(_ meal: Meal) -> some View {
        // Große Schrift: Werte unter den Namen, damit nichts Silbe für Silbe umbricht.
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
        let amount = BookingAmount.text(meal)
        return layout {
            HStack(spacing: 12) {
                if meal.isDaySummary {
                    Image(systemName: "sum")
                        .font(.title3)
                        .foregroundStyle(Color.surfaceSecondary)
                        .frame(width: 44, height: 44)
                } else if showThumbs {
                    MealThumb(data: meal.photo, size: 44)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.name).fixedSize(horizontal: false, vertical: true)
                    if !meal.isDaySummary {
                        let time = meal.date.shown(date: .omitted, time: .shortened)
                        Text(amount.isEmpty ? time : "\(time) · \(amount)").font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    }
                    if showOrigin { OriginLabel(meal: meal) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            VStack(alignment: typeSize >= .xxLarge ? .leading : .trailing, spacing: 2) {
                KcalValue(meal: meal)
                if showProtein { ProteinValue(meal: meal) }
            }
        }
    }

    // MARK: Eintragen und Planen

    /// „+“ an einem Platz: heute und frühere Tage → Eintragen mit Tag und Platz; künftige Tage → Planungs-Editor.
    private func add(slot: MealSlotDef) {
        if isFutureDay {
            planTarget = .new(from: .diary, day: selectedDay, slotID: slot.id)
        } else {
            addTarget = AddTarget(day: selectedDay, slotID: slot.id)
        }
    }

    /// „+“ einer Stunde in der Zeitleiste: Platz dieser Stunde, Uhrzeit wird im Kopf gewählt.
    private func add(hour: Int) {
        let slot = MealSlots.slot(forHour: hour, in: slots)
        add(slot: slot)
    }

    /// „Gegessen eintragen“: Eintragen mit Tag, Platz und Planposition; mit Werten gleich die Portion zum Bestätigen.
    private func eat(_ occurrence: PlanOccurrence) {
        let item = occurrence.item
        let slotID = MealSlots.resolvedID(slotID: item.slotID, date: item.date, in: slots)
        var target = AddTarget(day: occurrence.day, slotID: slotID, planItemID: item.id, planDay: occurrence.day)
        if item.hasValues {
            target.portion = PortionDraft(meal: item.values.makeMeal(at: occurrence.time))
        }
        addTarget = target
    }

    /// „Entfällt“: nur dieses Vorkommen, mit „Rückgängig“.
    private func skip(_ occurrence: PlanOccurrence) {
        let reopen = DiaryPlanning.skip(occurrence.item, day: occurrence.day, context: context)
        MealUndo.shared.registerSkipped(occurrence.item.name, reopen: reopen)
        Haptics.tick()
    }

    private func reopen(_ occurrence: PlanOccurrence) {
        DiaryPlanning.reopen(occurrence.item, day: occurrence.day, context: context)
        Haptics.tick()
    }

    private func editPlan(_ occurrence: PlanOccurrence) {
        planTarget = .edit(from: .diary, occurrence: occurrence)
    }

    /// Rückweg nach „Speichern“ im Planungs-Editor (G-44): Tagebuch am gespeicherten Tag, die Planzeile des Platzes
    /// sichtbar und einige Sekunden hervorgehoben. Abbrechen ruft dies nie auf (der Tag bleibt, wie er war).
    private func returnFromPlanEditor(_ back: PlanEditorReturn) {
        guard case .diary(let day, let slotID) = back else { return }
        withAnimation(.snappy) { selectedDay = day }
        planHighlight = slotID
        scrollLater("planrow-" + slotID)
        if ScreenshotSupport.holdsBars { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { if planHighlight == slotID { planHighlight = nil } }
        }
    }

    /// Nächster Tag zum Einplanen: der gewählte, wenn er schon in der Zukunft liegt, sonst morgen.
    private var nextPlanDay: Date {
        if isFutureDay { return selectedDay }
        return Calendar.app.date(byAdding: .day, value: 1, to: Calendar.app.startOfDay(for: .now)) ?? selectedDay
    }

    // MARK: Auswahl, Kopieren, Einfügen

    private func startSelecting(with meal: Meal? = nil) {
        let start: Set<UUID> = meal.map { Set([$0.id]) } ?? Set<UUID>()
        withAnimation { selection = start }
        Haptics.tick()
    }

    private func toggle(_ meal: Meal) {
        guard var current = selection, !meal.isDaySummary else { return }
        if current.contains(meal.id) { current.remove(meal.id) } else { current.insert(meal.id) }
        selection = current
        Haptics.tick()
    }

    private func copy(_ items: [Meal], label: String? = nil) {
        let copyable = DiaryCopy.copyable(items)
        guard !copyable.isEmpty else { return }
        let text = label ?? (copyable.count == 1 ? copyable[0].name : T("plan3.clip.entries", copyable.count))
        withAnimation { DiaryClipboard.shared.copy(copyable, label: text) }
        Haptics.success()
    }

    private func copySelection() {
        let ids = selection ?? []
        copy(meals.filter { ids.contains($0.id) })
        withAnimation { selection = nil }
    }

    private func deleteSelection() {
        let ids = selection ?? []
        let chosen = meals.filter { ids.contains($0.id) }
        withAnimation { selection = nil }
        guard !chosen.isEmpty else { return }
        MealUndo.shared.delete(chosen, in: context)
    }

    private func copyHour(_ hour: Int) {
        let label = DiaryTimeline.date(on: selectedDay, hour: hour).shown(date: .omitted, time: .shortened)
        copy(DiaryCopy.hour(hour, on: selectedDay, in: meals),
             label: T("plan3.clip.hour", selectedDay.shown(.dateTime.weekday(.abbreviated).day().month()), label))
    }

    private func copyDay(_ day: Date) {
        copy(DiaryCopy.day(day, in: meals), label: T("plan3.clip.day", day.shown(.dateTime.weekday(.abbreviated).day().month())))
    }

    private func moveToYesterday(_ meal: Meal) {
        dayAsk.move(meal, to: DiaryMove.toYesterday(meal.date), in: context) { Haptics.success() }
    }

    /// Anteil vom servierten Teller aus dem Menü der Zeile: gleiche Rechnung wie in der Einzelansicht (`ServedShare`).
    private func setShare(_ share: Double, of meal: Meal) {
        withAnimation(.snappy) { ServedShare.apply(share, to: meal) }
        EntryService(context: context).save()
        Haptics.success()
    }

    /// Nur Bildschirmfotos (`-diaryPlanned YES`, `-diarySelect YES`, `-diaryPaste YES`, `-shotDiary …`); einmal, sobald
    /// Einträge da sind.
    private func applyScreenshotState() {
        guard !screenshotApplied else { return }
        screenshotApplied = true
        if ScreenshotSupport.diaryShowsPlanned {
            selectedDay = Calendar.app.date(byAdding: .day, value: 1, to: Calendar.app.startOfDay(for: .now)) ?? selectedDay
        }
        if ScreenshotSupport.diarySelects {
            let today = DiaryCopy.day(.now, in: meals)
            selection = Set(today.prefix(2).map(\.id))
            if ScreenshotSupport.diaryMoves {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showMoveMany = true }
            }
        }
        if ScreenshotSupport.diaryPastes {
            DiaryClipboard.shared.copy(DiaryCopy.day(.now, in: meals),
                                       label: T("plan3.clip.day", Date.now.shown(.dateTime.weekday(.abbreviated).day().month())))
            showPaste = true
        }
        // `-openCalendar YES`: Kalender offen; seit Navigationskarte Fassung 3 nur noch im Tagebuch (D-24).
        if ScreenshotSupport.opensCalendar {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showCalendar = true }
        }
        applyBookingScreenshot()
    }

    /// Folgen zu den fünf Aufgaben (`-taskShot`, TaskScreenshots.swift): Tag, Blatt oder Eintrag wie nach dem Tipp.
    private func applyTaskScreenshot(_ shot: String) {
        let calendar = Calendar.app
        let today: Date = calendar.startOfDay(for: .now)
        // Aufgabe d: alle Bilder am selben Tag (Prüfer 2.12.2026).
        let restaurantDay: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            switch shot {
            case "a-plus", "a-portion":
                // „+“ an Mittag von heute.
                addTarget = AddTarget(day: today, slotID: "lunch")
            case "a-detail":
                editing = TaskShots.entryA(in: meals)
            case "b-edit", "b-detail":
                editing = TaskShots.entryB(in: meals)
            case "d-editor":
                // „Mahlzeit einplanen“ für den Abend: der Planungs-Editor mit „Restaurant“, am Tag der Folge.
                selectedDay = restaurantDay
                planTarget = .new(from: .diary, day: restaurantDay, slotID: "dinner", name: TaskShots.restaurantName)
            case "d-planned", "d-day", "d-skip":
                selectedDay = restaurantDay
                scrollLater("planrow-dinner")
            case "d-eat":
                selectedDay = restaurantDay
                let found: [PlanOccurrence] = DiaryPlanning.occurrences(on: restaurantDay, items: planned, mealIDs: mealIDs)
                if let occurrence = found.first(where: { $0.item.name == TaskShots.restaurantName }) { eat(occurrence) }
            case "d-booked":
                selectedDay = restaurantDay
            case "d-undone":
                selectedDay = restaurantDay
                scrollLater("planrow-dinner")
            case "g-diary-editor":
                // G-44: „+“ am Abend von morgen öffnet den einen Planungs-Editor (Einstieg Tagebuch).
                let day: Date = TaskDays.planDay(now: .now, calendar: calendar)
                selectedDay = day
                planTarget = .new(from: .diary, day: day, slotID: "dinner", name: TaskShots.restaurantName)
            case "g-diary-saved":
                // Rückweg nach „Speichern“ aus dem Tagebuch: derselbe Tag, die Abendzeile markiert.
                let day: Date = TaskDays.planDay(now: .now, calendar: calendar)
                returnFromPlanEditor(.diary(day: day, slotID: "dinner"))
            case "e-diary":
                let day: Date = TaskShots.historicalDay
                selectedDay = day
                editing = meals.on(day).sorted { $0.date < $1.date }.first
            default:
                break
            }
        }
    }

    private func scrollLater(_ id: String) {
        // Erst leeren: dieselbe Zeile ein zweites Mal ansteuern löst sonst kein Rollen aus.
        scrollTarget = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { scrollTarget = id }
    }

    /// Bilder 13a–13k (Navigationskarte 4.1, F6/F7): welches Blatt gleich offen ist.
    private func applyBookingScreenshot() {
        if let shot = ScreenshotSupport.taskShot { applyTaskScreenshot(shot) }
        guard let target = ScreenshotSupport.diaryShot else { return }
        let yesterday = Calendar.app.date(byAdding: .day, value: -1, to: Calendar.app.startOfDay(for: .now)) ?? selectedDay
        let tomorrow = nextPlanDay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            switch target {
            case "status":
                selectedDay = yesterday
                showStatus = true
            case "dayEdit":
                showDayEdit = true
            case "planEditor":
                planTarget = .new(from: .diary, day: tomorrow, slotID: "dinner", name: T("book4.shot.restaurant"))
            case "editEntry":
                editing = DayStatusRules.visible(meals.on(.now)).first { !$0.isDaySummary }
            case "editPhoto":
                // Bild 17c: eine Foto-Schätzung mit Eiweiß-Spanne und eigener Eiweiß-Stufe.
                editing = DayStatusRules.visible(meals.on(.now)).first { $0.origin == .photo && $0.isEstimate }
            case "layout":
                showSettings = true
            case "planRow":
                selectedDay = yesterday
            case "addSlot":
                addTarget = AddTarget(day: yesterday, slotID: "dinner")
            case "summary":
                summaryDay = SheetDay(day: yesterday)
            case "fixed":
                showFixedMeals = true
            case "tomorrow":
                selectedDay = tomorrow
            default:
                break
            }
        }
    }

    /// Unter dem Tag: erreicht oder wie viel fehlte, Eiweiß, und wie weit die Schätzungen den Tag offenlassen.
    @ViewBuilder
    private func dayFooter(_ meals: [Meal]) -> some View {
        let totals = meals.totals
        // Zahlenarm und Schutzfall: keine Summen, kein Rest (Schutzmatrix V3, „Tagebuch: Summen“).
        if let plan = planStore.plan, EntryNumbers.inRows(plan: plan, fewNumbers: fewNumbers) {
            let verdict = DayVerdict(meals: meals, kcalTarget: plan.kcalTarget(on: meals.first?.date ?? .now))
            VStack(alignment: .leading, spacing: 4) {
                Label(verdict.text, systemImage: verdict.symbol)
                    .foregroundStyle(verdict.reached ? AnyShapeStyle(.primary) : AnyShapeStyle(Color.surfaceSecondary))
                    .fontWeight(verdict.reached ? .semibold : .regular)
                if meals.hasEstimates {
                    // Tagessumme mit Schätzungen: eine Zahl mit „ca.“ (Entscheidung Niels 2.12.2026).
                    Text(T("one.diary.eaten", ApproxDisplay.kcal(totals.kcal).whole))
                }
                if meals.hasProteinEstimates {
                    Text(T("one.diary.protein", ApproxDisplay.protein(totals.protein).whole,
                           plan.proteinTarget(on: meals.first?.date ?? .now).whole))
                } else {
                    Text(T("diary.protein", totals.protein.whole, plan.proteinTarget(on: meals.first?.date ?? .now).whole))
                }
                if let note = meals.missingNote { Text(note) }
            }
            .font(GPText.caption.font)
            .foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Einzelne Mahlzeit ansehen und Werte korrigieren.
/// „Wie ging diese Mahlzeit?“ in der Einzelansicht (G-A21). Ohne Antwort bleibt alles wie es ist.
struct AppetiteAnswerSection: View {
    let mealDate: Date
    @State private var answer: Int = 0

    var body: some View {
        Section {
            Picker(T("app6.question"), selection: $answer) {
                Text(T("app6.none")).tag(0)
                Text(T("app6.easy")).tag(1)
                Text(T("app6.hard")).tag(2)
            }
            .pickerStyle(.segmented)
            .onChange(of: answer) { _, value in
                AppetiteTimes.set(value == 0 ? nil : value == 1, for: mealDate)
                Haptics.tick()
            }
        } header: {
            Text(T("app6.question"))
        } footer: {
            Text(T("app6.footer"))
        }
        .onAppear {
            if let easy = AppetiteTimes.answer(for: mealDate) { answer = easy ? 1 : 2 }
        }
    }
}

struct MealDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @State private var dayAsk = DayAsk()
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @Bindable var meal: Meal
    /// Neue Oberfläche: Lesezeichen in der Kopfzeile (Branchenstandard „Speichern“), Liste aus `FavoriteMeal`.
    @Query private var favorites: [FavoriteMeal]
    /// Anteil beim Öffnen: „Bisher: Hälfte vom servierten Teller“, damit eine Berichtigung ihren Bezug zeigt.
    @State private var shareAtOpen: Double = 0
    /// D266 (Stufe 2): Blatt „Auf anderen Tag kopieren“.
    @State private var showCopyToDay = false
    /// GP-0131 (Nr. 74, Stufe 2): Stand beim Öffnen für die Plakette am Kopf und den Bezug „Portion“.
    @State private var kcalAtOpen: Double?
    @State private var gramsAtOpen: Double?

    /// Schutzmatrix V3, Zeile „Eintrag“: im Schutzfall Name und Menge, keine Werte; zahlenarm „Werte auf Tippen“,
    /// also hier in der geöffneten Ansicht sichtbar.
    private var showsNumbers: Bool {
        EntryNumbers.inDetail(plan: planStore.plan, fewNumbers: fewNumbers)
    }

    /// Geschätzte Energie für den ganzen servierten Teller (Foto-Schätzung mit Anteil). Bleibt bei jeder Berichtigung
    /// des Anteils gleich, weil Werte und Anteil zusammen umgerechnet werden (`ServedShare.apply`).
    private var servedPlateText: String? {
        guard meal.isEstimate, meal.servedShare > 0, meal.servedShare < 0.99 else { return nil }
        let whole: Double = meal.kcal / meal.servedShare
        // Neue Oberfläche: nur gerundet, das eine „ca.“ steht am Schätzwert darüber (Prüfliste P3).
        return NewSurface.isOn ? ApproxDisplay.itemKcalText(whole) : ApproxDisplay.kcalText(whole, estimate: true)
    }

    /// Fußzeile des Anteils: vorher und jetzt, immer bezogen auf das, was serviert war.
    private var shareFooter: String {
        let now: Double = ServedShare.nearest(meal.servedShare)
        guard shareAtOpen > 0 else { return T("book4.share.d") }
        let before: Double = ServedShare.nearest(shareAtOpen)
        if abs(before - now) < 0.001 { return T("astra1.share.before", ServedShare.title(before)) }
        return T("astra1.share.change", ServedShare.title(before), ServedShare.title(now))
    }

    var body: some View {
        ScrollViewReader { proxy in
        Form {
            if let data = meal.photo, let image = UIImage(data: data) {
                Section {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(height: 200).frame(maxWidth: .infinity).clipped()
                        .listRowInsets(EdgeInsets())
                }
            }
            // Neue Oberfläche: oben eine Übersicht wie im Leitbild (D27): große Kalorienzahl, drei Nährwerte.
            if NewSurface.isOn && showsNumbers {
                Section {
                    // D55 (Leitbild Nr. 63): Antippen der Zahl führt zu den Feldern unter „Werte“.
                    Button {
                        withAnimation { proxy.scrollTo("values", anchor: .top) }
                    } label: {
                        if Z2EntryAmount.isOn() {
                            // GP-0131 (Nr. 74): Plakette mit der Änderung seit dem Öffnen.
                            NewMealSummaryHeader(kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat,
                                                 isEstimate: meal.isEstimate,
                                                 kcalDelta: Z2EntryAmount.kcalDelta(now: meal.kcal, atOpen: kcalAtOpen),
                                                 missing: meal.missingMacros)
                        } else {
                            NewMealSummaryHeader(meal: meal)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("ns.detail.editValues"))
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                } footer: {
                    // D86: bei Einträgen von einem anderen Tag gleich sehen, zu welchem Tag sie gehören.
                    if !Calendar.app.isDateInToday(meal.date) {
                        Text(T("ns.detail.dayLine", meal.date.shown(date: .complete, time: .omitted)))
                    }
                }
            }
            // DA-Z2-0016: Gesundheitswert je Mahlzeit (nur Stufe 2; nie im Schutzfall, nie zahlenarm, nicht für Tages-Summen).
            if Z2MealScore.isAvailable(.entryValues, gate: GateState.current(plan: planStore.plan)),
               let input = Z2MealScore.input(meal), let result = Z2MealScore.score(input) {
                Section {
                    Z2MealScoreCard(result: result, inForm: true)
                }
            }
            Section {
                Label(meal.originText, systemImage: meal.originSymbol)
                // GP-0235 (A13): KI-Dienst wie im Foto-Ergebnis.
                if let source = Z2EntrySource.line(isEstimate: meal.isEstimate) {
                    Text(source)
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if showsNumbers {
                    originNumbers
                }
            } header: {
                Text(T("detail.origin"))
            } footer: {
                Text(originFooter)
            }
            Section(T("detail.values")) {
                TextField(T("result.name"), text: $meal.name)
                if showsNumbers {
                    valueRows
                }
            }
            .id("values")
            // Eine Bezugsgröße (Gegenlesen Aufgaben-2, Bild 19e): der Anteil vom servierten Teller. Andere Mengen
            // (Gramm, relativ zum jetzigen Eintrag) stehen eingeklappt unter „Andere Menge“; gespeichert wird oben.
            if !meal.isDaySummary {
                // Anteil von serviert (V1, G-25): was davon gegessen wurde; Werte gehen mit.
                Section {
                    Picker(T("book4.share.title"), selection: Binding(
                        get: { ServedShare.nearest(meal.servedShare) },
                        set: { share in
                            let before = MealSnapshot(meal)
                            ServedShare.apply(share, to: meal)
                            EntryService(context: context).save()
                            // D199: Stufe 2 bietet nach dem Ändern „Menge geändert · Rückgängig“ an.
                            UndoBar.mealAmountChanged(meal, before: before)
                        }
                    )) {
                        ForEach(ServedShare.choices, id: \.self) { value in
                            Text(ServedShare.title(value)).tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text(T("astra2.share.header"))
                } footer: {
                    Text(shareFooter)
                }
                .id("share")
            }
            // „Rest fotografieren“ (G-A1): nur bei Foto-Schätzungen.
            if !meal.isDaySummary && meal.origin == .photo && meal.photo != nil {
                LeftoverPhotoSection(meal: meal)
            }
            // Tag und Uhrzeit (G-26, G-27); die Menge in Gramm steht unter „Andere Menge“.
            MealWhenAmountSection(meal: meal, showsAmount: false)
            // Persönliche Appetit-Zeiten (G-A21): freiwillig, nur auf dem Weg „wenig Appetit“, nie im Schutzfall.
            if !meal.isDaySummary, AppetiteTimes.applies(CareStatus.current(plan: planStore.plan)) {
                AppetiteAnswerSection(mealDate: meal.date)
            }
            // GP-0131 (Nr. 74, nur Stufe 2): Menge mit Umschalter Portion / g / oz.
            if !meal.isDaySummary && Z2EntryAmount.isOn() {
                Z2EntryAmountSection(meal: meal, gramsAtOpen: gramsAtOpen)
            }
            if !meal.isDaySummary {
                OtherAmountSection(meal: meal)
            }
            if showsNumbers {
                MealNutrientsSection(meal: meal)
            }
            if !meal.items.isEmpty {
                Section(T("result.items")) {
                    ForEach(meal.items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            if showsNumbers {
                                Text(itemText(item)).foregroundStyle(Color.surfaceSecondary).font(GPText.body.font)
                            }
                        }
                    }
                }
            }
            // D275: nur Stufe 2, „Merken“ als sichtbare Zeile, Rückgängig in der einen Leiste.
            Z2EntrySaveSection(meal: meal)
            // D310: nur Stufe 2, Teilen über das iOS-Teilen-Blatt.
            Z2EntryShareSection(meal: meal)
            // Eine Tagessumme gehört zu genau einem Tag; sie ein zweites Mal einzutragen, ergäbe keinen Sinn.
            if !meal.isDaySummary {
                Section {
                    Button {
                        dayAsk.log(meal.repeated(), in: context) { _ in dismiss() }
                    } label: {
                        Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                    }
                } footer: {
                    Text(T("meal.again.hint"))
                }
            }
            // D266: nur Stufe 2 und nur für echte Einträge; Rückgängig in der einen Leiste.
            if Z2EntryCopy.isOffered(for: meal) {
                Section {
                    Button {
                        showCopyToDay = true
                    } label: {
                        Label(T("z2.copy.action"), systemImage: "doc.on.doc")
                            .frame(minHeight: 44, alignment: .leading)
                    }
                }
            }
            Section {
                Button(T("common.delete"), role: .destructive) {
                    // Erst schließen, dann löschen; „Rückgängig“ steht danach einige Sekunden unten (G-18).
                    let target = meal
                    dismiss()
                    MealUndo.shared.delete(target, in: context)
                }
            }
        }
        .onAppear {
            if shareAtOpen == 0 { shareAtOpen = meal.servedShare }
            if kcalAtOpen == nil { kcalAtOpen = meal.kcal }
            if gramsAtOpen == nil { gramsAtOpen = meal.amountGrams }
            // Nur Bildschirmfotos (`-shotDetail share`): gleich beim Anteil (Aufgabe b).
            if ScreenshotSupport.detailAnchor == "share" {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { proxy.scrollTo("share", anchor: .center) }
            }
            // `-shotShare 0.75`: Anteil wie nach einem Tipp berichtigt (echte Änderung, Aufgabe b).
            if let share = ScreenshotSupport.shareShot, abs(meal.servedShare - share) > 0.001 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    ServedShare.apply(share, to: meal)
                    EntryService(context: context).save()
                }
            }
        }
        .surfaceFormBackground()
        }
        .sheet(isPresented: $showCopyToDay) { Z2CopyToDaySheet(meal: meal) }
        .dayAsk(dayAsk)
        .navigationTitle(meal.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if NewSurface.isOn {
                ToolbarItem(placement: .topBarTrailing) {
                    let saved: Bool = Favorites.isFavorite(meal, in: favorites)
                    Button {
                        Favorites.toggle(meal, favorites: favorites, in: context)
                    } label: {
                        Image(systemName: saved ? "bookmark.fill" : "bookmark")
                    }
                    .accessibilityLabel(saved ? T(Stage2Wording.key("ns.detail.unsave")) : T(Stage2Wording.key("ns.detail.save")))
                }
            }
        }
    }

    /// Fußzeile der Herkunft: im Schutzfall und zahlenarm ohne Hinweis auf eine eigene Kalorienzahl.
    private var originFooter: String {
        if !showsNumbers { return T("gp2.detail.calm") }
        return meal.isEstimate ? T("detail.origin.estimate") : T("detail.origin.fixed")
    }

    /// Schätzwerte der Herkunft: eine Zahl mit „ca.“, ohne Sicherheitsstufe (Prüfer 2.12.2026, Punkt 1).
    @ViewBuilder
    private var originNumbers: some View {
        if meal.isEstimate {
            LabeledContent(T("detail.span"), value: meal.kcalText)
                .monospacedDigit()
        }
        // Ursprüngliche Schätzung für den ganzen Teller bleibt sichtbar (Urteil Aufgaben-1, Aufgabe b).
        if let servedPlateText {
            LabeledContent(T("astra1.detail.servedPlate"), value: servedPlateText)
                .monospacedDigit()
        }
        if meal.proteinIsEstimate {
            // Neue Oberfläche: das eine „ca.“ steht an den Kalorien (Prüfliste P3), Eiweiß nur gerundet.
            LabeledContent(T("detail.proteinSpan"),
                           value: NewSurface.isOn ? ApproxDisplay.tileGramsText(meal.protein) : meal.proteinText)
                .monospacedDigit()
            // Nur „sehr grob“ wird benannt, wenn das Eiweiß gröber ist als die Kalorien.
            if meal.proteinVeryRoughAlone {
                Text(T("gp2.protein.rough"))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Felder unter „Werte“: bei einer Schätzung gerundet und mit „ca.“ (Prüfer 2.12.2026, Punkt 3). Erst eine
    /// geänderte Zahl gilt als von dir bestätigt; Antippen allein ändert nichts.
    @ViewBuilder
    private var valueRows: some View {
        // Eigene Kalorienzahl = vom Nutzer bestätigt: dann gilt sie ohne Spanne, überall.
        numberRow(T("macro.kcal"), value: kcalBinding, unit: "kcal", approx: meal.isEstimate)
        // Eigene Eiweißzahl gilt ohne Spanne: beide Enden auf den neuen Wert.
        numberRow(T("macro.protein"), value: proteinBinding, unit: "g", approx: meal.proteinIsEstimate)
        numberRow(T("macro.carbs"), value: carbsBinding, unit: "g", approx: meal.isEstimate)
        numberRow(T("macro.fat"), value: fatBinding, unit: "g", approx: meal.isEstimate)
        // D245: nur Stufe 2 und nur, wenn der Eintrag von den Ursprungswerten abweicht.
        if Z2EntryDetail.isOn() && Z2EntryDetail.canReset(meal) {
            Button {
                Z2EntryDetail.resetToOrigin(meal)
            } label: {
                Label(T("ns.detail.resetOrigin"), systemImage: "arrow.uturn.backward")
                    .frame(minHeight: 44, alignment: .leading)
            }
        }
    }

    private var kcalBinding: Binding<Double> {
        let meal: Meal = self.meal
        return Binding<Double>(
            get: { ApproxDisplay.fieldValue(meal.kcal, estimate: meal.isEstimate, isKcal: true) },
            set: { (entered: Double) in
                let shown: Double = ApproxDisplay.fieldValue(meal.kcal, estimate: meal.isEstimate, isKcal: true)
                guard ApproxDisplay.fieldChanged(entered, shown: shown) else { return }
                let before = MealSnapshot(meal)
                defer { Z2EntryDetail.valuesChanged(meal, before: before) }
                meal.kcal = entered
                meal.confirmed = true
            }
        )
    }

    private var proteinBinding: Binding<Double> {
        let meal: Meal = self.meal
        return Binding<Double>(
            get: { ApproxDisplay.fieldValue(meal.protein, estimate: meal.proteinIsEstimate, isKcal: false) },
            set: { (entered: Double) in
                let shown: Double = ApproxDisplay.fieldValue(meal.protein, estimate: meal.proteinIsEstimate, isKcal: false)
                guard ApproxDisplay.fieldChanged(entered, shown: shown) else { return }
                let before = MealSnapshot(meal)
                defer { Z2EntryDetail.valuesChanged(meal, before: before) }
                meal.protein = entered
                meal.proteinLow = entered
                meal.proteinHigh = entered
            }
        )
    }

    private var carbsBinding: Binding<Double> {
        let meal: Meal = self.meal
        return Binding<Double>(
            get: { ApproxDisplay.fieldValue(meal.carbs, estimate: meal.isEstimate, isKcal: false) },
            set: { (entered: Double) in
                let shown: Double = ApproxDisplay.fieldValue(meal.carbs, estimate: meal.isEstimate, isKcal: false)
                guard ApproxDisplay.fieldChanged(entered, shown: shown) else { return }
                let before = MealSnapshot(meal)
                defer { Z2EntryDetail.valuesChanged(meal, before: before) }
                meal.carbs = entered
            }
        )
    }

    private var fatBinding: Binding<Double> {
        let meal: Meal = self.meal
        return Binding<Double>(
            get: { ApproxDisplay.fieldValue(meal.fat, estimate: meal.isEstimate, isKcal: false) },
            set: { (entered: Double) in
                let shown: Double = ApproxDisplay.fieldValue(meal.fat, estimate: meal.isEstimate, isKcal: false)
                guard ApproxDisplay.fieldChanged(entered, shown: shown) else { return }
                let before = MealSnapshot(meal)
                defer { Z2EntryDetail.valuesChanged(meal, before: before) }
                meal.fat = entered
            }
        )
    }

    /// Posten: „ca. 120 g · ca. 300 kcal“ bei einer Schätzung, sonst die festen Zahlen.
    private func itemText(_ item: MealItem) -> String {
        if meal.isEstimate && NewSurface.isOn {
            // Neue Oberfläche: gerundet wie die große Zahl, ohne weiteres „ca.“ (Prüfliste P3).
            return "\(ApproxDisplay.amount(item.grams).whole) g · " + ApproxDisplay.itemKcalText(item.kcal)
        }
        if meal.isEstimate {
            let grams: String = T("one.g", ApproxDisplay.amount(item.grams).whole)
            return grams + " · " + ApproxDisplay.kcalText(item.kcal)
        }
        return "\(item.grams.whole) g · " + Units.energyText(item.kcal)
    }

    private func numberRow(_ title: String, value: Binding<Double>, unit: String, approx: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            if approx && !NewSurface.isOn {
                Text(T("gp2.ca")).foregroundStyle(Color.surfaceSecondary)
            }
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Color.surfaceSecondary)
        }
    }
}

/// Herkunft einer Mahlzeit in einer Zeile, gleich im Tagebuch und auf „Heute“: kurz und je Wert (G-A7), z. B.
/// „Foto-Schätzung · mittel“, „Etikett“ oder „kcal: eigener Wert · Eiweiß: Foto-Schätzung“. Die lange Fassung steht
/// in der Einzelansicht.
struct OriginLabel: View {
    let meal: Meal

    var body: some View {
        Label(meal.originShort, systemImage: meal.originSymbol)
            .font(GPText.caption.font)
            .foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kalorien einer Mahlzeit: „ca. 750 kcal“ bei einer Schätzung, sonst die feste Zahl.
/// Zahlenarm und im Schutzfall ohne Zahl (Schutzmatrix V3, „Tagebuch“ und „Eintrag“: Name und Menge).
struct KcalValue: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    let meal: Meal
    var emphasized = false

    var body: some View {
        if EntryNumbers.inRows(plan: planStore.plan, fewNumbers: fewNumbers) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(meal.kcalText)
                    .font(emphasized ? GPText.section.font : GPText.body.font)
                    .monospacedDigit()
                    .foregroundStyle(emphasized ? .primary : .secondary)
                    .multilineTextAlignment(.trailing)
            }
            .fixedSize()
        }
    }
}

/// Eiweiß einer Mahlzeit kurz: „ca. 50 g Eiweiß“ bei einer Schätzung, sonst die feste Zahl (Messlatte Nr. 37).
/// Ruhig grau statt in der Akzentfarbe: eine unsichere Zahl soll nicht stärker leuchten als die Kalorien (Prüfung 30.11.).
struct ProteinValue: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    let meal: Meal

    var body: some View {
        if EntryNumbers.inRows(plan: planStore.plan, fewNumbers: fewNumbers) {
            Text("\(meal.proteinCompact) \(T("macro.proteinShort"))")
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .monospacedDigit()
                .accessibilityLabel(meal.proteinIsEstimate ? T("one.a11y.protein", ApproxDisplay.protein(meal.protein).whole) : "\(meal.protein.whole) g \(T("macro.proteinShort"))")
        }
    }
}

/// Urteil über einen Tag: Ziel erreicht oder wie viel fehlte. Mit Schätzungen nur „erreicht“, wenn auch das
/// untere Ende der Spanne reicht; liegt nur die Mitte drüber, heißt es „wahrscheinlich erreicht“.
struct DayVerdict {
    let reached: Bool
    let text: String
    let symbol: String

    init(meals: [Meal], kcalTarget: Double) {
        let total = meals.totals.kcal
        let low = meals.kcalSpan.low
        if kcalTarget <= 0 {
            reached = false; text = ""; symbol = "circle"
        } else if low >= kcalTarget {
            reached = true; text = T("diary.reached"); symbol = "checkmark.seal.fill"
        } else if total >= kcalTarget {
            reached = false; text = T("diary.reachedLikely"); symbol = "checkmark.seal"
        } else if meals.hasEstimates {
            // Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026).
            let open: Double = max(ApproxDisplay.kcal(kcalTarget - total), ApproxDisplay.kcalFineStep)
            reached = false; text = T("one.diary.missing", open.whole); symbol = "circle.dashed"
        } else {
            reached = false; text = T("diary.missing", (kcalTarget - total).whole, Int((total / kcalTarget * 100).rounded())); symbol = "circle.dashed"
        }
    }
}
