import SwiftUI
import SwiftData
import PhotoCore

/// Tagesleiste oben im Tagebuch: Mo–So der gewählten Woche mit kleinem Füllstand, darunter die vier Tageswerte
/// „gegessen / Ziel“. Wischen oder Pfeile wechseln die Woche (Vorlage MacroFactor, Bild 21/22).
struct DiaryDayStrip: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(DiaryPrefs.noNegativeKey) private var noNegative = true
    /// Wochenleiste oder nur ein Tag mit Pfeilen (Abgleich Nr. 104).
    @AppStorage(DiaryPrefs.stripKey) private var stripMode = DiaryPrefs.stripWeek
    @Binding var selectedDay: Date
    let meals: [Meal]
    let plan: GainPlan?
    /// Vorab eingetragene Einträge (zählen nirgends mit; hier nur als Markierung und eigene Zeile).
    var planned: [PlannedMeal] = []

    private var calendar: Calendar { DiaryWeek.calendar }
    private var today: Date { calendar.startOfDay(for: .now) }
    private var mealIDs: Set<UUID> { Set(meals.map(\.id)) }
    /// Vorplanen: so weit voraus lassen sich Tage wählen.
    private var lastDay: Date { DiaryPlanning.lastDay(calendar: calendar) }
    private var protected: Bool { Protection(plan: plan).isActive }

    var body: some View {
        let week = DiaryWeek.days(containing: selectedDay)
        VStack(spacing: 10) {
            if stripMode == DiaryPrefs.stripDay {
                singleDayRow
            } else {
                weekRow(week)
            }
            dayValues
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    let dx = value.translation.width
                    guard abs(dx) > 50, abs(dx) > abs(value.translation.height) else { return }
                    if stripMode == DiaryPrefs.stripDay {
                        changeDay(dx < 0 ? 1 : -1)
                    } else {
                        change(weeks: dx < 0 ? 1 : -1)
                    }
                }
        )
    }

    /// Kompakte Leiste: ein Tag mit Pfeilen links und rechts.
    private var singleDayRow: some View {
        HStack(spacing: 8) {
            Button { changeDay(-1) } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("plan3.day.prev"))
            VStack(spacing: 2) {
                Text(selectedDay.shown(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(GPText.section.font)
                if DiaryPlanning.isFutureDay(selectedDay) {
                    Text(T("plan3.futureDay"))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                } else if calendar.isDate(selectedDay, inSameDayAs: today) {
                    Text(T("diary.today"))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            Button { changeDay(1) } label: {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .disabled(selectedDay >= lastDay)
            .accessibilityLabel(T("plan3.day.next"))
        }
    }

    private func changeDay(_ days: Int) {
        let moved = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: selectedDay)) ?? selectedDay
        withAnimation(.snappy) { selectedDay = min(moved, lastDay) }
    }

    private func weekRow(_ week: [Date]) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 2) {
                Button { change(weeks: -1) } label: {
                    Image(systemName: "chevron.left").frame(width: 28, height: 44)
                }
                .accessibilityLabel(T("diary.week.prev"))
                ForEach(week, id: \.self) { day in
                    chip(day)
                }
                Button { change(weeks: 1) } label: {
                    Image(systemName: "chevron.right").frame(width: 28, height: 44)
                }
                .disabled(week.contains { $0 >= lastDay })
                .accessibilityLabel(T("diary.week.next"))
            }
            .font(.footnote.weight(.semibold))
        }
    }

    private func change(weeks: Int) {
        withAnimation(.snappy) { selectedDay = DiaryWeek.shift(selectedDay, weeks: weeks, latest: lastDay) }
    }

    private func chip(_ day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: selectedDay)
        let isToday = calendar.isDate(day, inSameDayAs: today)
        let eaten = meals.on(day, calendar: calendar)
        let target = plan?.kcalTarget(on: day) ?? 0
        let isFuture = day > today
        let hasPlanned = DiaryPlanning.hasOpenPlan(on: day, items: planned, mealIDs: mealIDs, calendar: calendar)
        return Button {
            withAnimation(.snappy) { selectedDay = day }
        } label: {
            VStack(spacing: 3) {
                Text(day.shown(.dateTime.weekday(.abbreviated)))
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                Text(day.shown(.dateTime.day()))
                    .font(.subheadline.weight(isToday ? .bold : .semibold))
                    .monospacedDigit()
                if isFuture {
                    // Später Tag: nur ein Ring, wenn etwas geplant ist. Geplantes füllt keinen Balken (zählt nicht).
                    Circle()
                        .strokeBorder(Color.secondary.opacity(hasPlanned ? 0.8 : 0.25), style: StrokeStyle(lineWidth: 1, dash: [1.5, 1.5]))
                        .frame(width: 6, height: 6)
                } else {
                    fill(eaten: eaten, target: target)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color(uiColor: .tertiarySystemFill) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isToday ? Color.primary.opacity(0.6) : Color.secondary.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(day > lastDay)
        .opacity(day > lastDay ? 0.4 : (isFuture ? 0.75 : 1))
        .accessibilityLabel(isFuture ? T("plan3.chip.a11y", day.shown(date: .complete, time: .omitted)) : chipLabel(day, eaten: eaten))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Kleiner Füllstand. In Schutzfällen nur ein Punkt „eingetragen“, kein Balken, der zum Vollmachen drängt (G-14).
    @ViewBuilder
    private func fill(eaten: [Meal], target: Double) -> some View {
        if protected || target <= 0 {
            Circle()
                .fill(eaten.isEmpty ? Color.clear : Color.secondary)
                .overlay(Circle().strokeBorder(Color.secondary.opacity(0.4), lineWidth: eaten.isEmpty ? 1 : 0))
                .frame(width: 5, height: 5)
        } else {
            let share = DiaryWeek.fillShare(total: eaten.totals.kcal, target: target)
            Capsule()
                .fill(Color.secondary.opacity(0.2))
                .frame(width: 22, height: 4)
                .overlay(alignment: .leading) {
                    Capsule().fill(GPNutrient.kcal.color).frame(width: 22 * share, height: 4)
                }
        }
    }

    private func chipLabel(_ day: Date, eaten: [Meal]) -> String {
        let date = day.shown(date: .complete, time: .omitted)
        guard !eaten.isEmpty else { return T("diary.chip.empty", date) }
        return T("diary.chip.a11y", date, ApproxDisplay.kcalNumber(eaten.totals.kcal, estimate: eaten.hasEstimates))
    }

    /// Vier Tageswerte „gegessen / Ziel“, „ca.“ solange Schätzungen drin sind. Bei großer Schrift zwei Spalten.
    private var dayValues: some View {
        let eaten = meals.on(selectedDay, calendar: calendar)
        let totals = eaten.totals
        let estimates: Bool = eaten.hasEstimates
        let kcalShown: String = ApproxDisplay.kcalNumber(totals.kcal, estimate: estimates)
        let proteinShown: String = ApproxDisplay.gramsNumber(totals.protein, estimate: eaten.hasProteinEstimates)
        let fatShown: String = ApproxDisplay.gramsNumber(totals.fat, estimate: estimates)
        let carbsShown: String = ApproxDisplay.gramsNumber(totals.carbs, estimate: estimates)
        let columns = typeSize >= .xLarge ? 2 : 4
        return VStack(alignment: .leading, spacing: 6) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: columns), alignment: .leading, spacing: 6) {
                value(T("macro.kcal"), eaten: kcalShown, target: plan?.kcalTarget(on: selectedDay), total: totals.kcal)
                value(T("macro.protein"), eaten: proteinShown, target: plan?.proteinTarget(on: selectedDay), total: totals.protein)
                value(T("macro.fat"), eaten: fatShown, target: plan?.fatTarget(on: selectedDay), total: totals.fat)
                value(T("macro.carbsShort"), eaten: carbsShown, target: plan?.carbsTarget(on: selectedDay), total: totals.carbs)
            }
            if let note = eaten.missingNote {
                Text(note)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let line = restLine(eaten: eaten) {
                Text(line)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Weg zur Nährstoff-Übersicht dieses Tags, mit den angehefteten Nährstoffen.
            if !eaten.isEmpty {
                DiaryNutrientLink(day: selectedDay, meals: eaten)
            }
            plannedLine
        }
    }

    /// Geplantes am gewählten Tag: eigene Zeile, nie in den vier Werten darüber. Summe nur ohne Schutzfall und
    /// nie gegen das Ziel; im Schutzfall nur die Zahl der Einträge.
    @ViewBuilder
    private var plannedLine: some View {
        // Offene Vorkommen (auch wöchentliche); erledigte und entfallene nicht. Positionen ohne Werte zählen nie mit.
        let dayPlanned = DiaryPlanning.occurrences(on: selectedDay, items: planned, mealIDs: mealIDs, calendar: calendar)
            .filter { $0.state != .skipped }
        if !dayPlanned.isEmpty {
            let previews = dayPlanned.filter { $0.item.hasValues }.map { $0.item.preview() }
            let text: String = {
                guard Protection.showsPlannedSums(plan: plan), !previews.isEmpty else { return T("plan3.strip.count", dayPlanned.count) }
                return T("plan3.strip.sum", dayPlanned.count,
                         ApproxDisplay.kcalNumber(previews.totals.kcal, estimate: previews.hasEstimates))
            }()
            Label(text, systemImage: "calendar.badge.clock")
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func value(_ title: String, eaten: String, target: Double?, total: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .lineLimit(1)
            Text(target.map { "\(eaten) / \($0.whole)" } ?? eaten)
                .font(GPText.caption.font)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let target, target > 0, !protected {
                Capsule()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 3)
                    .overlay(alignment: .leading) {
                        GeometryReader { geo in
                            Capsule().fill(GPNutrient.kcal.color)
                                .frame(width: geo.size.width * DiaryWeek.fillShare(total: total, target: target), height: 3)
                        }
                    }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Rest bis zum Kalorienziel, nie genauer als die Schätzung. In Schutzfällen keine Restzahl (wie auf „Heute“).
    private func restLine(eaten: [Meal]) -> String? {
        guard let plan, !protected, !eaten.isEmpty else { return nil }
        let target = plan.kcalTarget(on: selectedDay)
        guard target > 0 else { return nil }
        let totals = eaten.totals
        if eaten.hasEstimates {
            let span = eaten.kcalSpan
            switch NextStepState.make(total: totals.kcal, low: span.low, high: span.high, target: target) {
            case .open:
                switch NextStepState.remaining(target: target, total: totals.kcal, low: span.low, high: span.high, hasEstimates: true) {
                case .about(let kcal): return T("diary.rest.about", kcal.whole)
                case .range: return T("diary.rest.about", max(ApproxDisplay.kcal(target - totals.kcal), ApproxDisplay.kcalFineStep).whole)
                }
            case .likely: return T("diary.reachedLikely")
            case .reached:
                // Mit Schätzungen keine Minuszahl: sie wäre genauer, als die Spanne es hergibt.
                return T("diary.reached")
            }
        }
        let rest = DiaryTimeline.rest(target: target, total: totals.kcal, noNegative: noNegative)
        if rest > 0 { return T("diary.rest.open", rest.whole) }
        if rest == 0 { return T("diary.reached") }
        return T("diary.rest.over", (-rest).whole)
    }
}

/// Zeitleiste eines Tages: Stunden im eingestellten Bereich, je Stunde ein „+“, Stundensumme und Einträge als Karten.
/// Geplante Einträge (spätere Tage oder noch nicht bestätigt) stehen in einem eigenen Block oben und zählen nirgends mit.
struct DiaryTimelineView: View {
    @AppStorage(DiaryPrefs.startHourKey) private var startHour = DiaryPrefs.defaultStartHour
    @AppStorage(DiaryPrefs.endHourKey) private var endHour = DiaryPrefs.defaultEndHour
    @AppStorage(DiaryPrefs.timestampsKey) private var showTimestamps = true
    @AppStorage(DiaryPrefs.hourSumsKey) private var showHourSums = true
    @AppStorage(DiaryPrefs.handKey) private var hand = DiaryPrefs.handRight
    @AppStorage(DiaryPrefs.showThumbsKey) private var showThumbs = true
    @AppStorage(DiaryPrefs.showOriginKey) private var showOrigin = true
    @AppStorage(DiaryPrefs.showProteinKey) private var showProtein = true
    let day: Date
    let meals: [Meal]
    let onAdd: (Int) -> Void
    let onEdit: (Meal) -> Void
    let onMove: (Meal) -> Void
    let onYesterday: (Meal) -> Void
    let onDelete: (Meal) -> Void
    /// Planpositionen dieses Tags (V2): eigene Zeilen „Geplant: …“, zählen nie als gegessen.
    var occurrences: [PlanOccurrence] = []
    var showsPlanNumbers = true
    var onEatPlanned: (PlanOccurrence) -> Void = { _ in }
    var onSkipPlanned: (PlanOccurrence) -> Void = { _ in }
    var onReopenPlanned: (PlanOccurrence) -> Void = { _ in }
    var onEditPlanned: (PlanOccurrence) -> Void = { _ in }
    /// Auswahl-Modus: `nil` = aus; sonst die ausgewählten Einträge.
    var selection: Set<UUID>? = nil
    var onToggle: (Meal) -> Void = { _ in }
    var onCopy: (Meal) -> Void = { _ in }
    var onCopyHour: (Int) -> Void = { _ in }
    var onRepeat: (Meal) -> Void = { _ in }

    private var leftHanded: Bool { hand == DiaryPrefs.handLeft }

    var body: some View {
        let dayMeals = DayStatusRules.visible(meals.on(day))
        let summaries = dayMeals.filter(\.isDaySummary)
        let regular = dayMeals.filter { !$0.isDaySummary }.sorted { $0.date < $1.date }
        let buckets = DiaryTimeline.buckets(dates: regular.map(\.date))
        let hours = DiaryTimeline.hours(range: DiaryTimeline.clampedRange(start: startHour, end: endHour), entryHours: Array(buckets.keys))
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(occurrences) { occurrence in
                    PlannedOccurrenceRow(occurrence: occurrence, showsNumbers: showsPlanNumbers,
                                         onEat: { onEatPlanned(occurrence) }, onSkip: { onSkipPlanned(occurrence) },
                                         onReopen: { onReopenPlanned(occurrence) }, onEdit: { onEditPlanned(occurrence) })
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.secondary.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        )
                }
                ForEach(summaries) { meal in
                    card(meal)
                }
                ForEach(hours, id: \.self) { hour in
                    let items = (buckets[hour] ?? []).map { regular[$0] }
                    hourRow(hour, items: items)
                    ForEach(items) { meal in
                        card(meal)
                            .padding(.leading, 24)
                    }
                }
            }
            .padding(16)
        }
    }

    private func hourRow(_ hour: Int, items: [Meal]) -> some View {
        let label = DiaryTimeline.date(on: day, hour: hour).shown(date: .omitted, time: .shortened)
        return HStack(spacing: 8) {
            // Zeit antippen: hier eintragen oder die Einträge dieser Stunde kopieren.
            Menu {
                Button { onAdd(hour) } label: { Label(T("diary.addAt", label), systemImage: "plus") }
                if !items.isEmpty {
                    Button { onCopyHour(hour) } label: { Label(T("plan3.copyHour"), systemImage: "doc.on.doc") }
                }
            } label: {
                // Uhrzeit mit Pfeil: zeigt, dass sich hier ein Menü öffnet (Befund 5 der Bildschirmfotos Welle 2–4).
                HStack(spacing: 3) {
                    Text(label)
                        .monospacedDigit()
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.bold))
                }
                .font(GPText.caption.font)
                .foregroundStyle(.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.secondary.opacity(0.15)))
            }
            .accessibilityLabel(T("plan3.fix.hourMenu.a11y", label))
            // Beschriftet statt nur „+“: sagt, was der Knopf tut.
            Button { onAdd(hour) } label: {
                Label(T("plan3.fix.addHere"), systemImage: "plus")
                    .font(GPText.caption.font)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.secondary.opacity(0.15)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("diary.addAt", label))
            Spacer(minLength: 8)
            if showHourSums && !items.isEmpty {
                let totals = items.totals
                let kcalShown: String = ApproxDisplay.kcalNumber(totals.kcal, estimate: items.hasEstimates)
                let proteinShown: String = ApproxDisplay.gramsNumber(totals.protein, estimate: items.hasProteinEstimates)
                Text(T("diary.hourSum", kcalShown, proteinShown))
                    .font(GPText.caption.font)
                    .monospacedDigit()
                    .foregroundStyle(Color.surfaceSecondary)
            }
        }
        .frame(minHeight: 36)
    }

    private func card(_ meal: Meal) -> some View {
        let selecting = selection != nil
        let isSelected = selection?.contains(meal.id) ?? false
        return HStack(alignment: .top, spacing: 12) {
            if selecting && !meal.isDaySummary {
                SelectionMark(isOn: isSelected)
            }
            if leftHanded && !selecting { editMenu(meal) }
            if meal.isDaySummary {
                Image(systemName: meal.isFastingDay ? "moon" : "sum")
                    .font(.title3)
                    .foregroundStyle(Color.surfaceSecondary)
                    .frame(width: 36, height: 36)
            } else if showThumbs {
                MealThumb(data: meal.photo, size: 36)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(meal.name)
                    .font(GPText.section.font)
                    .fixedSize(horizontal: false, vertical: true)
                if showTimestamps && !meal.isDaySummary {
                    Text(meal.date.shown(date: .omitted, time: .shortened))
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
                }
                if showOrigin { OriginLabel(meal: meal) }
                if !selecting && !meal.isDaySummary && DiaryMove.suggestsYesterday(meal.date) {
                    Button(T("diary.move.yesterdayShort")) { onYesterday(meal) }
                        .font(GPText.caption.font)
                        .buttonStyle(.bordered).tint(Color.primary)
                        .controlSize(.mini)
                        .padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                KcalValue(meal: meal)
                if showProtein { ProteinValue(meal: meal) }
            }
            if !leftHanded && !selecting { editMenu(meal) }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(isSelected ? Color.accentColor.opacity(0.6) : Color.clear, lineWidth: 1.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if selecting && !meal.isDaySummary { onToggle(meal) }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func editMenu(_ meal: Meal) -> some View {
        Menu {
            Button { onEdit(meal) } label: { Label(T("diary.edit"), systemImage: "pencil") }
            if !meal.isDaySummary {
                Button { onRepeat(meal) } label: { Label(T("plan3.repeat"), systemImage: "arrow.counterclockwise") }
                Button { onCopy(meal) } label: { Label(T("plan3.copy"), systemImage: "doc.on.doc") }
                Button { onMove(meal) } label: { Label(T("diary.move"), systemImage: "clock.arrow.circlepath") }
                if DiaryMove.suggestsYesterday(meal.date) {
                    Button { onYesterday(meal) } label: { Label(T("diary.move.yesterday"), systemImage: "arrow.uturn.backward") }
                }
            }
            Button(role: .destructive) { onDelete(meal) } label: { Label(T("common.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "pencil")
                .font(.caption.weight(.bold))
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.secondary.opacity(0.15)))
        }
        .accessibilityLabel(T("diary.edit"))
    }
}

/// Kalender zum Springen auf einen Tag (eigene Fassung fürs Tagebuch).
struct DiaryDayPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var day: Date
    @State private var picked: Date

    init(day: Binding<Date>) {
        _day = day
        _picked = State(initialValue: day.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                DatePicker(T("diary.calendar.pick"), selection: $picked, in: ...DiaryPlanning.lastMoment(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(.horizontal, 16)
            }
            .navigationTitle(T("diary.calendar.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("diary.today")) { choose(.now) }
                        .disabled(Calendar.app.isDateInToday(day))
                }
            }
            .onChange(of: picked) { _, newValue in choose(newValue) }
        }
    }

    private func choose(_ date: Date) {
        day = Calendar.app.startOfDay(for: date)
        dismiss()
    }
}

/// Einstellungen des Tagebuchs (Zahnrad).
struct DiarySettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(DiaryPrefs.viewKey) private var viewMode = DiaryPrefs.meals
    @AppStorage(DiaryPrefs.startHourKey) private var startHour = DiaryPrefs.defaultStartHour
    @AppStorage(DiaryPrefs.endHourKey) private var endHour = DiaryPrefs.defaultEndHour
    @AppStorage(DiaryPrefs.timestampsKey) private var showTimestamps = true
    @AppStorage(DiaryPrefs.hourSumsKey) private var showHourSums = true
    @AppStorage(DiaryPrefs.noNegativeKey) private var noNegative = true

    var body: some View {
        NavigationStack {
            Form {
                Section(T("diary.settings.view")) {
                    Picker(T("diary.settings.view"), selection: $viewMode) {
                        Text(T("diary.view.meals")).tag(DiaryPrefs.meals)
                        Text(T("diary.view.timeline")).tag(DiaryPrefs.timeline)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                // Darstellung mit Vorschau (Abgleich Nr. 101, 104, 106, 107): jede Änderung sofort an der Beispielzeile.
                DiaryLayoutSettings()
                // Mahlzeitenplätze umbenennen, verschieben, eigene anlegen (E-38).
                MealSlotsSettings()
                // Ziele je Mahlzeit (P3 Nr. 18): ab Werk aus, im Schutzfall nicht angeboten.
                if !GateState.current(plan: planStore.plan).protection {
                    Section {
                        NavigationLink {
                            MealGoalsView()
                        } label: {
                            Label(T("p3.goals.title"), systemImage: "target")
                        }
                    } footer: {
                        Text(T("p3.goals.link.footer"))
                    }
                }
                Section {
                    Stepper(value: $startHour, in: 0...max(endHour - 1, 0)) {
                        LabeledContent(T("diary.settings.from"), value: hourText(startHour))
                    }
                    Stepper(value: $endHour, in: min(startHour + 1, 23)...23) {
                        LabeledContent(T("diary.settings.to"), value: hourText(endHour))
                    }
                    Toggle(T("diary.settings.timestamps"), isOn: $showTimestamps)
                    Toggle(T("diary.settings.hourSums"), isOn: $showHourSums)
                } header: {
                    Text(T("diary.settings.timeline"))
                } footer: {
                    Text(T("diary.settings.timeline.hint"))
                }
                Section {
                    Toggle(T("diary.settings.noNegative"), isOn: $noNegative)
                } footer: {
                    Text(T("diary.settings.noNegative.hint"))
                }
            }
            .navigationTitle(T("diary.settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }

    private func hourText(_ hour: Int) -> String {
        DiaryTimeline.date(on: .now, hour: hour).shown(date: .omitted, time: .shortened)
    }
}

/// Eintrag auf einen anderen Tag oder eine andere Uhrzeit legen.
struct DiaryMoveSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var date: Date
    @State private var dayAsk = DayAsk()

    init(meal: Meal) {
        self.meal = meal
        _date = State(initialValue: meal.date)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(meal.name)
                    DatePicker(T("diary.move.when"), selection: $date)
                } footer: {
                    Text(T("diary.move.hint"))
                }
                if DiaryMove.suggestsYesterday(meal.date) {
                    Section {
                        Button {
                            move(to: DiaryMove.toYesterday(meal.date))
                        } label: {
                            Label(T("diary.move.yesterday"), systemImage: "arrow.uturn.backward")
                        }
                    } footer: {
                        Text(T("diary.move.yesterday.hint"))
                    }
                }
            }
            .navigationTitle(T("diary.move"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { move(to: date) }
                }
            }
            .dayAsk(dayAsk)
        }
        .presentationDetents([.medium, .large])
    }

    private func move(to date: Date) {
        dayAsk.move(meal, to: date, in: context) { dismiss() }
    }
}

/// Eintrag bearbeiten (`TB-EIN`): die gewohnte Einzelansicht in einem Blatt. „Speichern“ schließt zum Tag des
/// Eintrags (auch wenn er verschoben wurde) und hebt ihn kurz hervor.
struct DiaryEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let meal: Meal

    var body: some View {
        NavigationStack {
            MealDetailView(meal: meal)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) {
                            EntryService(context: context).save()
                            DiaryFocus.shared.show(day: meal.date, highlight: [meal.id])
                            Haptics.success()
                            dismiss()
                        }
                    }
                }
        }
    }
}

/// Tagessumme (`TB-SUM`, Vorlage MacroFactor Bild 29): kcal, freiwillig Eiweiß/Fett/KH. Nie addieren: Einzelne
/// Einträge des Tags werden ersetzt („Ersetzt 5 Einträge“), bleiben aber gesichert und lassen sich zurückholen.
/// „Nichts gegessen“ und „unvollständig“ stehen im Erfassungsstand (`TB-STAND`).
struct DaySummarySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query private var replacedStore: [ReplacedMeal]
    @State private var day: Date
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var fat: Double?
    @State private var carbs: Double?
    /// Tagesnotiz (Abgleich Nr. 113): hier mit eintragbar, gezeigt im Tagebuch unter dem Tag.
    @AppStorage(DayNotes.storageKey) private var notesRaw = ""
    @State private var note = ""
    @State private var confirmReplace = false
    @State private var showStatus = false
    /// Stand beim Öffnen; weicht die Eingabe davon ab, fragt „Abbrechen“ nach.
    @State private var start: String?

    private let onSaved: () -> Void

    init(day: Date, onSaved: @escaping () -> Void = {}) {
        _day = State(initialValue: day)
        self.onSaved = onSaved
    }

    private var entry: DaySummaryEntry {
        DaySummaryEntry(day: day, kcal: kcal ?? 0, protein: protein ?? 0, fat: fat ?? 0, carbs: carbs ?? 0)
    }

    private var entered: String { "\(entry.kcal)|\(entry.protein)|\(entry.fat)|\(entry.carbs)|\(note)" }
    private var hasChanges: Bool { start != nil && start != entered }
    private var dayMeals: [Meal] { DayStatusRules.visible(meals.on(day)) }
    private var replaceable: [Meal] { DaySummaryRules.replaceable(dayMeals) }
    private var stored: [ReplacedMeal] { DaySummaryRules.replaced(on: day, in: replacedStore) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("diary.summary.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    Text(T("book4.sum.purpose"))
                }
                Section(T("detail.values")) {
                    numberField(T("macro.kcal"), value: $kcal, unit: "kcal")
                    numberField(T("macro.protein"), value: $protein, unit: "g")
                    numberField(T("macro.fat"), value: $fat, unit: "g")
                    numberField(T("macro.carbs"), value: $carbs, unit: "g")
                }
                if !replaceable.isEmpty {
                    Section {
                        Label(T("book4.sum.replaces", replaceable.count), systemImage: "arrow.triangle.swap")
                    } footer: {
                        Text(T("book4.sum.replaces.d"))
                    }
                }
                if !stored.isEmpty && dayMeals.contains(where: \.isDaySummary) {
                    Section {
                        Button {
                            DaySummaryRules.restoreEntries(on: day, dayMeals: meals.on(day), stored: replacedStore, context: context)
                            Haptics.success()
                            dismiss()
                        } label: {
                            Label(T("book4.sum.restore", stored.count), systemImage: "arrow.uturn.backward")
                        }
                    } footer: {
                        Text(T("book4.sum.restore.d"))
                    }
                }
                Section {
                    Button {
                        showStatus = true
                    } label: {
                        Label(T("book4.stand.title"), systemImage: "checklist")
                    }
                } footer: {
                    Text(T("book4.sum.stand.d"))
                }
                Section {
                    TextField(T("plan3.note.placeholder"), text: $note, axis: .vertical)
                        .lineLimit(2...5)
                } header: {
                    Text(T("plan3.note.title"))
                } footer: {
                    Text(T("plan3.note.purpose"))
                }
            }
            .onAppear {
                note = DayNotes.note(for: day, in: notesRaw) ?? ""
                prefill()
                start = entered
            }
            .onChange(of: day) { _, newDay in
                note = DayNotes.note(for: newDay, in: notesRaw) ?? ""
                prefill()
            }
            .sheet(isPresented: $showStatus) {
                DayStatusSheet(day: day)
            }
            .confirmationDialog(T("book4.sum.replaces", replaceable.count), isPresented: $confirmReplace, titleVisibility: .visible) {
                Button(T("book4.sum.replaceConfirm")) { save() }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("book4.sum.replaces.d"))
            }
            .keepsDraft(hasChanges)
            .navigationTitle(T("diary.summary.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        if replaceable.isEmpty { save() } else { confirmReplace = true }
                    }
                    .disabled(!entry.isValid)
                }
            }
        }
    }

    /// „Summe anpassen“: eine schon gespeicherte Summe des Tags steht in den Feldern.
    private func prefill() {
        guard let existing = meals.on(day).first(where: { $0.isDaySummary && !DayStatusRules.isNothingMarker($0) }) else { return }
        kcal = existing.kcal
        protein = existing.protein > 0 ? existing.protein : nil
        fat = existing.fat > 0 ? existing.fat : nil
        carbs = existing.carbs > 0 ? existing.carbs : nil
    }

    private func numberField(_ title: String, value: Binding<Double?>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Color.surfaceSecondary)
        }
    }

    private func save() {
        let entry = self.entry
        guard entry.isValid else { return }
        let outcome = DaySummaryRules.save(entry, dayMeals: meals.on(day), context: context)
        notesRaw = DayNotes.setting(note, for: entry.day, in: notesRaw)
        var marks: [String: Bool?] = [:]
        marks.updateValue(outcome.previousMark, forKey: DayCompleteness.dayKey(entry.day))
        // Ein „Rückgängig“ holt die ersetzten Einträge und den vorigen Stand zurück.
        MealUndo.shared.registerBooking([outcome.summary], slotName: "", removed: outcome.removed, marks: marks,
                                        replacedIDs: outcome.replacedIDs)
        if !UndoBar.isActive() { Haptics.success() }  // GP-0085 (D255): Stufe 2 meldet das Speichern über Z2Haptics
        onSaved()
        dismiss()
    }
}
