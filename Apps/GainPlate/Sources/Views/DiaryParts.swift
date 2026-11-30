import SwiftUI
import SwiftData
import PhotoCore

/// Tagesleiste oben im Tagebuch: Mo–So der gewählten Woche mit kleinem Füllstand, darunter die vier Tageswerte
/// „gegessen / Ziel“. Wischen oder Pfeile wechseln die Woche (Vorlage MacroFactor, Bild 21/22).
struct DiaryDayStrip: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(DiaryPrefs.noNegativeKey) private var noNegative = true
    @Binding var selectedDay: Date
    let meals: [Meal]
    let plan: GainPlan?

    private var calendar: Calendar { DiaryWeek.calendar }
    private var today: Date { calendar.startOfDay(for: .now) }
    private var protected: Bool { Protection(plan: plan).isActive }

    var body: some View {
        let week = DiaryWeek.days(containing: selectedDay)
        VStack(spacing: 10) {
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
                .disabled(week.contains { $0 >= today })
                .accessibilityLabel(T("diary.week.next"))
            }
            .font(.footnote.weight(.semibold))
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
                    change(weeks: dx < 0 ? 1 : -1)
                }
        )
    }

    private func change(weeks: Int) {
        withAnimation(.snappy) { selectedDay = DiaryWeek.shift(selectedDay, weeks: weeks) }
    }

    private func chip(_ day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: selectedDay)
        let isToday = calendar.isDate(day, inSameDayAs: today)
        let eaten = meals.on(day, calendar: calendar)
        let target = plan?.kcalTarget(on: day) ?? 0
        return Button {
            withAnimation(.snappy) { selectedDay = day }
        } label: {
            VStack(spacing: 3) {
                Text(day.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(day.formatted(.dateTime.day()))
                    .font(.subheadline.weight(isToday ? .bold : .semibold))
                    .monospacedDigit()
                fill(eaten: eaten, target: target)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? theme.accent.opacity(0.18) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isToday ? theme.accent.opacity(0.6) : Color.secondary.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(day > today)
        .opacity(day > today ? 0.4 : 1)
        .accessibilityLabel(chipLabel(day, eaten: eaten))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Kleiner Füllstand. In Schutzfällen nur ein Punkt „eingetragen“, kein Balken, der zum Vollmachen drängt (G-14).
    @ViewBuilder
    private func fill(eaten: [Meal], target: Double) -> some View {
        if protected || target <= 0 {
            Circle()
                .fill(eaten.isEmpty ? Color.clear : theme.accent)
                .overlay(Circle().strokeBorder(Color.secondary.opacity(0.4), lineWidth: eaten.isEmpty ? 1 : 0))
                .frame(width: 5, height: 5)
        } else {
            let share = DiaryWeek.fillShare(total: eaten.totals.kcal, target: target)
            Capsule()
                .fill(Color.secondary.opacity(0.2))
                .frame(width: 22, height: 4)
                .overlay(alignment: .leading) {
                    Capsule().fill(theme.accent).frame(width: 22 * share, height: 4)
                }
        }
    }

    private func chipLabel(_ day: Date, eaten: [Meal]) -> String {
        let date = day.formatted(date: .complete, time: .omitted)
        guard !eaten.isEmpty else { return T("diary.chip.empty", date) }
        let approx = eaten.hasEstimates ? "≈" : ""
        return T("diary.chip.a11y", date, approx + eaten.totals.kcal.whole)
    }

    /// Vier Tageswerte „gegessen / Ziel“, „≈“ solange Schätzungen drin sind. Bei großer Schrift zwei Spalten.
    private var dayValues: some View {
        let eaten = meals.on(selectedDay, calendar: calendar)
        let totals = eaten.totals
        let approx = eaten.hasEstimates ? "≈" : ""
        let proteinApprox = eaten.hasProteinEstimates ? "≈" : ""
        let columns = typeSize >= .xLarge ? 2 : 4
        return VStack(alignment: .leading, spacing: 6) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: columns), alignment: .leading, spacing: 6) {
                value(T("macro.kcal"), eaten: approx + totals.kcal.whole, target: plan?.kcalTarget(on: selectedDay), total: totals.kcal)
                value(T("macro.protein"), eaten: proteinApprox + totals.protein.whole, target: plan?.proteinTarget(on: selectedDay), total: totals.protein)
                value(T("macro.fat"), eaten: approx + totals.fat.whole, target: plan?.fatTarget(on: selectedDay), total: totals.fat)
                value(T("macro.carbsShort"), eaten: approx + totals.carbs.whole, target: plan?.carbsTarget(on: selectedDay), total: totals.carbs)
            }
            if let line = restLine(eaten: eaten) {
                Text(line)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Weg zur Nährstoff-Übersicht dieses Tags, mit den angehefteten Nährstoffen.
            if !eaten.isEmpty {
                DiaryNutrientLink(day: selectedDay, meals: eaten)
            }
        }
    }

    private func value(_ title: String, eaten: String, target: Double?, total: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(target.map { "\(eaten) / \($0.whole)" } ?? eaten)
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let target, target > 0, !protected {
                Capsule()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 3)
                    .overlay(alignment: .leading) {
                        GeometryReader { geo in
                            Capsule().fill(theme.accent.opacity(0.8))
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
                case .range(low: let low, high: let high): return T("diary.rest.range", low.whole, high.whole)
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
struct DiaryTimelineView: View {
    @AppStorage(DiaryPrefs.startHourKey) private var startHour = DiaryPrefs.defaultStartHour
    @AppStorage(DiaryPrefs.endHourKey) private var endHour = DiaryPrefs.defaultEndHour
    @AppStorage(DiaryPrefs.timestampsKey) private var showTimestamps = true
    @AppStorage(DiaryPrefs.hourSumsKey) private var showHourSums = true
    let day: Date
    let meals: [Meal]
    let onAdd: (Int) -> Void
    let onEdit: (Meal) -> Void
    let onMove: (Meal) -> Void
    let onYesterday: (Meal) -> Void
    let onDelete: (Meal) -> Void

    var body: some View {
        let dayMeals = meals.on(day)
        let summaries = dayMeals.filter(\.isDaySummary)
        let regular = dayMeals.filter { !$0.isDaySummary }.sorted { $0.date < $1.date }
        let buckets = DiaryTimeline.buckets(dates: regular.map(\.date))
        let hours = DiaryTimeline.hours(range: DiaryTimeline.clampedRange(start: startHour, end: endHour), entryHours: Array(buckets.keys))
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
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
        let label = DiaryTimeline.date(on: day, hour: hour).formatted(date: .omitted, time: .shortened)
        return HStack(spacing: 8) {
            Text(label)
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.secondary.opacity(0.15)))
            Button { onAdd(hour) } label: {
                Image(systemName: "plus")
                    .font(.caption.weight(.bold))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.secondary.opacity(0.15)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("diary.addAt", label))
            Spacer(minLength: 8)
            if showHourSums && !items.isEmpty {
                let totals = items.totals
                let approx = items.hasEstimates ? "≈" : ""
                let proteinApprox = items.hasProteinEstimates ? "≈" : ""
                Text(T("diary.hourSum", approx + totals.kcal.whole, proteinApprox + totals.protein.whole))
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minHeight: 36)
    }

    private func card(_ meal: Meal) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if meal.isDaySummary {
                Image(systemName: meal.isFastingDay ? "moon" : "sum")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 36, height: 36)
            } else {
                MealThumb(data: meal.photo, size: 36)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(meal.name)
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if showTimestamps && !meal.isDaySummary {
                    Text(meal.date.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                OriginLabel(meal: meal)
                if !meal.isDaySummary && DiaryMove.suggestsYesterday(meal.date) {
                    Button(T("diary.move.yesterdayShort")) { onYesterday(meal) }
                        .font(.caption.weight(.semibold))
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                        .padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                KcalValue(meal: meal)
                ProteinValue(meal: meal)
            }
            Menu {
                Button { onEdit(meal) } label: { Label(T("diary.edit"), systemImage: "pencil") }
                if !meal.isDaySummary {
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
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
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
                DatePicker(T("diary.calendar.pick"), selection: $picked, in: ...Date.now, displayedComponents: .date)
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
                        .disabled(Calendar.current.isDateInToday(day))
                }
            }
            .onChange(of: picked) { _, newValue in choose(newValue) }
        }
    }

    private func choose(_ date: Date) {
        day = Calendar.current.startOfDay(for: date)
        dismiss()
    }
}

/// Einstellungen des Tagebuchs (Zahnrad).
struct DiarySettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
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
        DiaryTimeline.date(on: .now, hour: hour).formatted(date: .omitted, time: .shortened)
    }
}

/// Eintrag auf einen anderen Tag oder eine andere Uhrzeit legen.
struct DiaryMoveSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var date: Date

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
                            meal.date = DiaryMove.toYesterday(meal.date)
                            try? context.save()
                            dismiss()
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
                    Button(T("common.save")) {
                        meal.date = date
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Eintrag aus der Zeitleiste bearbeiten: die gewohnte Einzelansicht in einem Blatt.
struct DiaryEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let meal: Meal

    var body: some View {
        NavigationStack {
            MealDetailView(meal: meal)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.close")) { dismiss() }
                    }
                }
        }
    }
}

/// „Tag nachträglich als Summe eintragen“ (Vorlage MacroFactor Bild 29): kcal, freiwillig Eiweiß/Fett/KH,
/// Schalter „Fastentag“ und „Tag unvollständig“. Die Antwort zur Vollständigkeit geht an `DayCompleteness`.
struct DaySummarySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @State private var day: Date
    @State private var kcal: Double?
    @State private var protein: Double?
    @State private var fat: Double?
    @State private var carbs: Double?
    @State private var fasting = false
    @State private var incomplete = false

    init(day: Date) {
        _day = State(initialValue: day)
    }

    private var entry: DaySummaryEntry {
        DaySummaryEntry(day: day, kcal: kcal ?? 0, protein: protein ?? 0, fat: fat ?? 0, carbs: carbs ?? 0,
                        fasting: fasting, incomplete: incomplete)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("diary.summary.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    Text(T("diary.summary.hint"))
                }
                Section(T("detail.values")) {
                    numberField(T("macro.kcal"), value: $kcal, unit: "kcal")
                    numberField(T("macro.protein"), value: $protein, unit: "g")
                    numberField(T("macro.fat"), value: $fat, unit: "g")
                    numberField(T("macro.carbs"), value: $carbs, unit: "g")
                }
                Section {
                    if DaySummaryEntry.offersFasting(plan: planStore.plan) {
                        Toggle(T("diary.summary.fasting"), isOn: $fasting)
                    }
                    Toggle(T("diary.summary.incomplete"), isOn: $incomplete)
                } footer: {
                    Text(incomplete ? T("diary.summary.incomplete.hint") : (fasting ? T("diary.summary.fasting.hint") : T("diary.summary.complete.hint")))
                }
            }
            .onChange(of: fasting) { _, on in if on { incomplete = false } }
            .onChange(of: incomplete) { _, on in if on { fasting = false } }
            .navigationTitle(T("diary.summary.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(!entry.isValid)
                }
            }
        }
    }

    private func numberField(_ title: String, value: Binding<Double?>, unit: String) -> some View {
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

    private func save() {
        let entry = self.entry
        guard entry.isValid else { return }
        context.insert(entry.makeMeal())
        DayCompleteness.mark(entry.day, complete: entry.completeMark)
        try? context.save()
        Haptics.success()
        dismiss()
    }
}
