import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch: oben die Tagesleiste Mo–So mit den vier Tageswerten, darunter wahlweise alle Tage mit Summen
/// (Standard) oder die Zeitleiste des gewählten Tags nach Stunden. Einstellungen über das Zahnrad.
/// Welle 3: Auswahl mehrerer Einträge, Kopieren und Einfügen (auch auf mehrere Tage), Vorplanen für spätere Tage
/// (zählt erst nach „Gegessen“), Tagesnotiz und „Heute wieder“.
struct DiaryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \PlannedMeal.date) private var planned: [PlannedMeal]
    @Query private var favorites: [FavoriteMeal]
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(DiaryPrefs.viewKey) private var viewMode = DiaryPrefs.meals
    @AppStorage(DayNotes.storageKey) private var notesRaw = ""
    @AppStorage(DiaryPrefs.showThumbsKey) private var showThumbs = true
    @AppStorage(DiaryPrefs.showOriginKey) private var showOrigin = true
    @AppStorage(DiaryPrefs.showProteinKey) private var showProtein = true
    let onScan: () -> Void

    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var showCalendar = false
    @State private var showSettings = false
    @State private var showSummary = false
    @State private var moving: Meal?
    @State private var editing: Meal?
    /// „+“ einer Stunde: Eintragen-Blatt öffnen, danach bekommen die neuen Einträge diese Stunde.
    @State private var showQuickAdd = false
    @State private var pendingHour: Int?
    @State private var pendingDay = Date()
    @State private var knownIDs: Set<UUID> = []
    /// Auswahl-Modus: `nil` = aus.
    @State private var selection: Set<UUID>?
    @State private var showPaste = false
    @State private var repeating: Meal?
    @State private var noteDay: NoteDay?
    /// Vorplanen: Blatt „Eintragen“ für einen späteren Zeitpunkt.
    @State private var planAt: PlanAt?
    @State private var screenshotApplied = false
    /// Mehrere ausgewählte Einträge auf einen anderen Tag oder eine andere Uhrzeit legen (G-27).
    @State private var showMoveMany = false

    /// Tag für das Notiz-Blatt (eigener Typ, damit `.sheet(item:)` ihn nimmt).
    struct NoteDay: Identifiable {
        let day: Date
        var id: Date { day }
    }

    struct PlanAt: Identifiable {
        let date: Date
        var id: Date { date }
    }

    private var days: [(day: Date, meals: [Meal], planned: [PlannedMeal])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        let groupedPlanned = Dictionary(grouping: planned) { calendar.startOfDay(for: $0.date) }
        let keys = Set(grouped.keys).union(groupedPlanned.keys)
        return keys.sorted(by: >).map { ($0, grouped[$0] ?? [], groupedPlanned[$0] ?? []) }
    }

    private var isSelecting: Bool { selection != nil }
    private var isFutureDay: Bool { DiaryPlanning.isFutureDay(selectedDay) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DiaryDayStrip(selectedDay: $selectedDay, meals: meals, plan: planStore.plan, planned: planned)
                if let note = DayNotes.note(for: selectedDay, in: notesRaw) {
                    DayNoteLine(text: note) { noteDay = NoteDay(day: selectedDay) }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                }
                Divider()
                if isFutureDay && !isSelecting {
                    FutureDayBar { planAt = PlanAt(date: defaultPlanTime(on: selectedDay)) }
                    Divider()
                } else if !meals.isEmpty && !isSelecting {
                    DiaryTipCard()
                }
                content
                    .frame(maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
            .screenBackground()
            .navigationTitle(T("tab.diary"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .sheet(isPresented: $showCalendar) {
                DiaryDayPickerSheet(day: $selectedDay)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showSettings) {
                DiarySettingsSheet()
            }
            .sheet(isPresented: $showSummary) {
                DaySummarySheet(day: selectedDay)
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
            .sheet(item: $planAt) { item in
                QuickAddView(planDate: item.date)
            }
            .sheet(isPresented: $showPaste) {
                DiaryPasteSheet(initialDay: selectedDay)
            }
            .sheet(isPresented: $showMoveMany) {
                DiaryMoveManySheet(meals: meals.filter { (selection ?? []).contains($0.id) }, initialDay: selectedDay) {
                    withAnimation { selection = nil }
                }
            }
            .sheet(isPresented: $showQuickAdd, onDismiss: applyPendingHour) {
                QuickAddView()
            }
            .onChange(of: meals.isEmpty, initial: true) { _, empty in
                if !empty { applyScreenshotState() }
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button { showCalendar = true } label: {
                Image(systemName: "calendar")
            }
            .accessibilityLabel(T("diary.calendar.title"))
            Button { showSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
            }
            .accessibilityLabel(T("diary.settings.title"))
            Menu {
                Section {
                    Button { startSelecting() } label: {
                        Label(T("plan3.select"), systemImage: "checkmark.circle")
                    }
                    Button { copyDay(selectedDay) } label: {
                        Label(T("plan3.copyDay"), systemImage: "doc.on.doc")
                    }
                    .disabled(DiaryCopy.day(selectedDay, in: meals).isEmpty)
                    if !DiaryClipboard.shared.isEmpty {
                        Button { showPaste = true } label: {
                            Label(T("plan3.pasteHere"), systemImage: "doc.on.clipboard")
                        }
                    }
                }
                Section {
                    Button { noteDay = NoteDay(day: selectedDay) } label: {
                        Label(T("plan3.note.title"), systemImage: "note.text")
                    }
                    Button { planAt = PlanAt(date: defaultPlanTime(on: nextPlanDay)) } label: {
                        Label(T("plan3.planAhead"), systemImage: "calendar.badge.plus")
                    }
                    if !isFutureDay {
                        Button { showSummary = true } label: {
                            Label(T("diary.summary.title"), systemImage: "sum")
                        }
                    }
                }
                Picker(T("diary.settings.view"), selection: $viewMode) {
                    Label(T("diary.view.meals"), systemImage: "list.bullet").tag(DiaryPrefs.meals)
                    Label(T("diary.view.timeline"), systemImage: "clock").tag(DiaryPrefs.timeline)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel(T("diary.more"))
        }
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

    @ViewBuilder
    private var content: some View {
        if viewMode == DiaryPrefs.timeline {
            DiaryTimelineView(
                day: selectedDay,
                meals: meals,
                onAdd: { hour in add(at: hour) },
                onEdit: { editing = $0 },
                onMove: { moving = $0 },
                onYesterday: { moveToYesterday($0) },
                onDelete: { MealUndo.shared.delete($0, in: context) },
                planned: planned,
                selection: selection,
                onToggle: { toggle($0) },
                onCopy: { copy([$0]) },
                onCopyHour: { hour in copyHour(hour) },
                onRepeat: { repeating = $0 },
                onConfirmPlanned: { confirm($0) },
                onDeletePlanned: { removePlanned($0) }
            )
        } else if meals.isEmpty && planned.isEmpty {
            EmptyStateView(systemImage: "book.closed.fill", title: T("diary.empty.title"), message: T("diary.empty.body"), actionTitle: T("next.scan"), action: onScan)
        } else {
            mealList
        }
    }

    private var mealList: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(days, id: \.day) { entry in
                    Section {
                        ForEach(entry.meals) { meal in
                            row(meal)
                        }
                        .onDelete { offsets in
                            // Gelöscht, aber einige Sekunden „Rückgängig“ (G-18).
                            MealUndo.shared.delete(offsets.map { entry.meals[$0] }, in: context)
                        }
                        // Geplantes: eigene Zeilen, zählt weder in der Kopfzeile noch im Urteil darunter.
                        ForEach(entry.planned) { item in
                            PlannedEntryRow(item: item, onConfirm: { confirm($0) }, onDelete: { removePlanned($0) })
                        }
                    } header: {
                        if entry.meals.isEmpty {
                            plannedHeader(entry.day)
                        } else {
                            dayHeader(entry.day, meals: entry.meals)
                        }
                    } footer: {
                        VStack(alignment: .leading, spacing: 6) {
                            if !entry.meals.isEmpty { dayFooter(entry.meals) }
                            if let note = DayNotes.note(for: entry.day, in: notesRaw) {
                                DayNoteLine(text: note) { noteDay = NoteDay(day: entry.day) }
                            }
                        }
                    }
                    .id(entry.day)
                }
            }
            .onChange(of: selectedDay) { _, day in
                withAnimation { proxy.scrollTo(Calendar.current.startOfDay(for: day), anchor: .top) }
            }
        }
    }

    @ViewBuilder
    private func row(_ meal: Meal) -> some View {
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
            NavigationLink {
                MealDetailView(meal: meal)
            } label: {
                rowLabel(meal)
            }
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
                        repeatMeal(meal, in: context)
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
                    Button { copy([meal]) } label: { Label(T("plan3.copy"), systemImage: "doc.on.doc") }
                    Button { startSelecting(with: meal) } label: { Label(T("plan3.select"), systemImage: "checkmark.circle") }
                    Button { moving = meal } label: { Label(T("diary.move"), systemImage: "clock.arrow.circlepath") }
                    if DiaryMove.suggestsYesterday(meal.date) {
                        Button { moveToYesterday(meal) } label: { Label(T("diary.move.yesterday"), systemImage: "arrow.uturn.backward") }
                    }
                }
                Button(role: .destructive) { MealUndo.shared.delete(meal, in: context) } label: { Label(T("common.delete"), systemImage: "trash") }
            }
        }
    }

    private func rowLabel(_ meal: Meal) -> some View {
        // Große Schrift: Werte unter den Namen, damit nichts Silbe für Silbe umbricht.
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            HStack(spacing: 12) {
                if meal.isDaySummary {
                    Image(systemName: meal.isFastingDay ? "moon" : "sum")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 44)
                } else if showThumbs {
                    MealThumb(data: meal.photo, size: 44)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.name).fixedSize(horizontal: false, vertical: true)
                    if !meal.isDaySummary {
                        Text(meal.date.formatted(date: .omitted, time: .shortened)).font(.caption).foregroundStyle(.secondary)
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
        let label = DiaryTimeline.date(on: selectedDay, hour: hour).formatted(date: .omitted, time: .shortened)
        copy(DiaryCopy.hour(hour, on: selectedDay, in: meals),
             label: T("plan3.clip.hour", selectedDay.formatted(.dateTime.weekday(.abbreviated).day().month()), label))
    }

    private func copyDay(_ day: Date) {
        copy(DiaryCopy.day(day, in: meals), label: T("plan3.clip.day", day.formatted(.dateTime.weekday(.abbreviated).day().month())))
    }

    // MARK: Vorplanen

    /// Nächster Tag zum Vorplanen: der gewählte, wenn er schon in der Zukunft liegt, sonst morgen.
    private var nextPlanDay: Date {
        if isFutureDay { return selectedDay }
        return Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now)) ?? selectedDay
    }

    /// Vorschlag für die Uhrzeit beim Vorplanen: gleiche Uhrzeit wie jetzt, auf die volle Stunde.
    private func defaultPlanTime(on day: Date) -> Date {
        DiaryTimeline.date(on: day, hour: Calendar.current.component(.hour, from: .now))
    }

    private func confirm(_ item: PlannedMeal) {
        guard let meal = DiaryPlanning.confirm(item, in: context) else { return }
        Haptics.success()
        // Gleiche Leiste wie nach jedem Eintragen: einige Sekunden „Rückgängig“.
        MealUndo.shared.registerSaved([meal])
    }

    private func removePlanned(_ item: PlannedMeal) {
        withAnimation { context.delete(item) }
        try? context.save()
    }

    /// „+“ einer Stunde: das gewohnte Eintragen-Blatt; was dort neu dazukommt, landet danach in dieser Stunde.
    /// An einem späteren Tag: Blatt im Vorplan-Modus, das Ergebnis zählt erst nach „Gegessen“.
    private func add(at hour: Int) {
        if isFutureDay {
            planAt = PlanAt(date: DiaryTimeline.date(on: selectedDay, hour: hour))
            return
        }
        knownIDs = Set(meals.map(\.id))
        pendingDay = selectedDay
        pendingHour = hour
        showQuickAdd = true
    }

    private func applyPendingHour() {
        guard let hour = pendingHour else { return }
        pendingHour = nil
        let all = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let target = DiaryTimeline.date(on: pendingDay, hour: hour)
        for meal in all where !knownIDs.contains(meal.id) {
            meal.date = target
        }
        knownIDs = []
        try? context.save()
    }

    private func moveToYesterday(_ meal: Meal) {
        withAnimation(.snappy) { meal.date = DiaryMove.toYesterday(meal.date) }
        try? context.save()
        Haptics.success()
    }

    /// Nur Bildschirmfotos (`-diaryPlanned YES`, `-diarySelect YES`, `-diaryPaste YES`); einmal, sobald Einträge da sind.
    private func applyScreenshotState() {
        guard !screenshotApplied else { return }
        screenshotApplied = true
        if ScreenshotSupport.diaryShowsPlanned {
            selectedDay = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now)) ?? selectedDay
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
                                       label: T("plan3.clip.day", Date.now.formatted(.dateTime.weekday(.abbreviated).day().month())))
            showPaste = true
        }
        // `-openCalendar YES`: Kalender offen; seit Navigationskarte Fassung 3 nur noch im Tagebuch (D-24).
        if ScreenshotSupport.opensCalendar {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showCalendar = true }
        }
    }

    /// Kopf eines Tags nur mit Geplantem: Datum und „geplant“, keine Summe gegen das Ziel.
    private func plannedHeader(_ day: Date) -> some View {
        HStack {
            Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
            Spacer()
            Label(T("plan3.header"), systemImage: "calendar.badge.clock")
                .labelStyle(.titleAndIcon)
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.secondary)
        .textCase(nil)
    }

    /// Tag als Werkzeug: geplant (Ziel) gegen erreicht, mit Spanne, solange Schätzungen drin sind (Lehre 6 und 1).
    private func dayHeader(_ day: Date, meals: [Meal]) -> some View {
        let totals = meals.totals
        let target = planStore.plan?.kcalTarget(on: day) ?? 0
        let approx = meals.hasEstimates ? "≈" : ""
        return ViewThatFits(in: .horizontal) {
            HStack {
                Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
                Spacer()
                Text(target > 0 ? T("diary.ofTarget", approx + totals.kcal.whole, target.whole) : "\(approx)\(totals.kcal.whole) kcal")
                    .monospacedDigit()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(day.formatted(.dateTime.weekday(.abbreviated).day().month()))
                Text(target > 0 ? T("diary.ofTarget", approx + totals.kcal.whole, target.whole) : "\(approx)\(totals.kcal.whole) kcal")
                    .monospacedDigit()
            }
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.primary)
        .textCase(nil)
    }

    /// Unter jedem Tag: erreicht oder wie viel fehlte, Eiweiß, und wie weit die Schätzungen den Tag offenlassen.
    @ViewBuilder
    private func dayFooter(_ meals: [Meal]) -> some View {
        let totals = meals.totals
        if meals.contains(where: \.isFastingDay) {
            // Fastentag: bekannt und vollständig, ohne „unter Ziel“ (neutral, kein Urteil).
            Label(T("diary.summary.fastingDay"), systemImage: "moon")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else if let plan = planStore.plan {
            let verdict = DayVerdict(meals: meals, kcalTarget: plan.kcalTarget(on: meals.first?.date ?? .now))
            VStack(alignment: .leading, spacing: 4) {
                Label(verdict.text, systemImage: verdict.symbol)
                    .foregroundStyle(verdict.reached ? AnyShapeStyle(theme.accent) : AnyShapeStyle(.secondary))
                    .fontWeight(verdict.reached ? .semibold : .regular)
                if meals.hasEstimates {
                    let span = meals.kcalSpan
                    Text(T("diary.eaten", span.low.whole, span.high.whole, totals.kcal.whole))
                }
                if meals.hasProteinEstimates {
                    let protein = meals.proteinSpan
                    Text(T("diary.proteinSpan", protein.low.whole, protein.high.whole,
                           plan.proteinTarget(on: meals.first?.date ?? .now).whole))
                } else {
                    Text(T("diary.protein", totals.protein.whole, plan.proteinTarget(on: meals.first?.date ?? .now).whole))
                }
                // Antwort auf „War gestern vollständig eingetragen?“: Der Tag zählt im Wochen-Abgleich nicht (G-A3).
                if let first = meals.first,
                   DayCompleteness.load()[DayCompleteness.dayKey(first.date)] == false {
                    Label(T("diary.incomplete"), systemImage: "questionmark.circle")
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Einzelne Mahlzeit ansehen und Werte korrigieren.
struct MealDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var meal: Meal

    var body: some View {
        Form {
            if let data = meal.photo, let image = UIImage(data: data) {
                Section {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(height: 200).frame(maxWidth: .infinity).clipped()
                        .listRowInsets(EdgeInsets())
                }
            }
            Section {
                Label(meal.originText, systemImage: meal.originSymbol)
                if meal.isEstimate {
                    let span = meal.kcalSpan
                    LabeledContent(T("detail.span"), value: T("kcal.span", span.low.whole, span.high.whole))
                        .monospacedDigit()
                }
                if meal.proteinIsEstimate {
                    LabeledContent(T("detail.proteinSpan"), value: meal.proteinText)
                        .monospacedDigit()
                }
            } header: {
                Text(T("detail.origin"))
            } footer: {
                Text(meal.isEstimate ? T("detail.origin.estimate") : T("detail.origin.fixed"))
            }
            Section(T("detail.values")) {
                TextField(T("result.name"), text: $meal.name)
                // Eigene Kalorienzahl = vom Nutzer bestätigt: dann gilt sie ohne Spanne, überall.
                numberRow(T("macro.kcal"), value: Binding(
                    get: { meal.kcal },
                    set: { meal.kcal = $0; meal.confirmed = true }
                ), unit: "kcal")
                // Eigene Eiweißzahl gilt ohne Spanne: beide Enden auf den neuen Wert.
                numberRow(T("macro.protein"), value: Binding(
                    get: { meal.protein },
                    set: { meal.protein = $0; meal.proteinLow = $0; meal.proteinHigh = $0 }
                ), unit: "g")
                numberRow(T("macro.carbs"), value: $meal.carbs, unit: "g")
                numberRow(T("macro.fat"), value: $meal.fat, unit: "g")
            }
            // Tag, Uhrzeit und Menge in Gramm getrennt (G-26, G-27).
            MealWhenAmountSection(meal: meal)
            if !meal.isDaySummary {
                // Menge berichtigen (G-18): alle Werte, Spanne und Posten auf einmal, z. B. doch nur die Hälfte gegessen.
                Section {
                    HStack(spacing: 8) {
                        ForEach(Meal.correctionFactors, id: \.self) { factor in
                            Button {
                                Haptics.tick()
                                withAnimation(.snappy) { meal.scaleAmount(by: factor) }
                                try? context.save()
                            } label: {
                                Text(PortionScale.label(factor))
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(Color.secondary.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("detail.amount.a11y", PortionScale.label(factor)))
                        }
                    }
                } header: {
                    Text(T("detail.amount"))
                } footer: {
                    Text(T("detail.amount.footer"))
                }
            }
            MealNutrientsSection(meal: meal)
            if !meal.items.isEmpty {
                Section(T("result.items")) {
                    ForEach(meal.items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text("\(item.grams.whole) g · " + Units.energyText(item.kcal)).foregroundStyle(.secondary).font(.subheadline)
                        }
                    }
                }
            }
            Section {
                Button {
                    repeatMeal(meal, in: context)
                    dismiss()
                } label: {
                    Label(T("meal.again"), systemImage: "arrow.counterclockwise")
                }
            } footer: {
                Text(T("meal.again.hint"))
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
        .navigationTitle(meal.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func numberRow(_ title: String, value: Binding<Double>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(.secondary)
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
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kalorien einer Mahlzeit: Spanne bei einer Schätzung, sonst die feste Zahl.
struct KcalValue: View {
    let meal: Meal
    var emphasized = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(meal.kcalText)
                .font(emphasized ? .subheadline.weight(.bold) : .subheadline)
                .monospacedDigit()
                .foregroundStyle(emphasized ? .primary : .secondary)
                .multilineTextAlignment(.trailing)
            if meal.isEstimate {
                Text(T("kcal.counted", meal.kcal.whole))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .fixedSize()
    }
}

/// Eiweiß einer Mahlzeit kurz: „38–66 g Eiweiß“ bei einer Schätzung, sonst die feste Zahl (Messlatte Nr. 37).
/// Ruhig grau statt in der Akzentfarbe: eine unsichere Zahl soll nicht stärker leuchten als die Kalorien (Prüfung 30.11.).
struct ProteinValue: View {
    let meal: Meal

    var body: some View {
        Text("\(meal.proteinCompact) \(T("macro.proteinShort"))")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .accessibilityLabel(meal.proteinIsEstimate ? T("protein.a11y.span", meal.proteinSpan.low.whole, meal.proteinSpan.high.whole) : "\(meal.protein.whole) g \(T("macro.proteinShort"))")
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
            // Eine Spanne, kein zweites „1.340“ mit anderer Bedeutung (Urteil Runde 1, Punkt 5).
            let high = meals.kcalSpan.high
            reached = false; text = T("diary.missingSpan", max(kcalTarget - high, 0).whole, (kcalTarget - low).whole); symbol = "circle.dashed"
        } else {
            reached = false; text = T("diary.missing", (kcalTarget - total).whole, Int((total / kcalTarget * 100).rounded())); symbol = "circle.dashed"
        }
    }
}
